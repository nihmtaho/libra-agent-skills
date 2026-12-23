#!/usr/bin/env node
// Full stress benchmark for skill quality conversion and runtime.
// Automated mode uses the same deterministic TF-IDF router as the rank ratchet;
// live mode prepares or grades a stress routing sandbox for a real model run.
// No model calls, no network and no dependencies.

import { existsSync, mkdirSync, mkdtempSync, readFileSync, realpathSync, rmSync, writeFileSync } from "node:fs"
import { tmpdir } from "node:os"
import { dirname, join } from "node:path"
import { fileURLToPath } from "node:url"
import { performance } from "node:perf_hooks"
import { spawnSync } from "node:child_process"
import { loadSkills } from "../../lib/skills.mjs"
import { createRouter } from "../../lib/routing.mjs"

const here = dirname(fileURLToPath(import.meta.url))
const root = join(here, "../..")
const baselinePath = join(here, "baseline.json")
const liveBaselinePath = join(here, "live-baseline.json")
const DEFAULT_LOAD = 10000
const LIVE_METRIC_KEYS = new Set(["overallAccuracy", "mappedConversion", "noneRejection"])

const VARIANT_BUILDERS = {
  prefix: (q) => `Before standup, quick question: ${q}`,
  suffix: (q) => `${q} Please name the one skill that owns this.`,
  long: (q) => `Context: ${q} We have gone back and forth on this twice and I need the right process this time. ${q}`,
  bilingual: (q) => `Mình đang cần gấp: ${q}`,
}

function usage() {
  console.log(`usage: bash evals/stress/run.sh [options]
  (no option)       run the quality and runtime benchmark
  --json            print the benchmark as JSON
  --check           fail when quality falls below evals/stress/baseline.json
  --write-baseline  write the current quality metrics to baseline.json
  --full            also time scripts/test.sh and evals/skills/run.sh --inventory
  --load <n>        load-test request count (default ${DEFAULT_LOAD})
  --prepare [dir]   prepare a live routing sandbox (needs --model and --effort)
  --model <id>      model id recorded in the live sandbox meta.json
  --effort <level>  reasoning effort recorded in the live sandbox meta.json
  --verify <dir>    grade a live routing sandbox
  --elapsed-ms <n>  include live runtime throughput for --verify
  --live-gate <dir> <dir> <dir>  require 3 consecutive live runs above live-baseline.json
  --self-test       prove the metric, baseline and live checks can fail
  --help            show this help`)
}

function die(message, code = 1) {
  console.error(`FAIL ${message}`)
  process.exit(code)
}

function round(value, places = 2) {
  const factor = 10 ** places
  return Math.round(value * factor) / factor
}

function pct(part, whole) {
  return whole === 0 ? 0 : round((part / whole) * 100, 2)
}

function parseArgs(argv) {
  const opts = {
    mode: "benchmark",
    json: false,
    check: false,
    writeBaseline: false,
    full: false,
    load: DEFAULT_LOAD,
    prepareDir: null,
    model: null,
    effort: null,
    verifyDir: null,
    gateDirs: [],
    elapsedMs: null,
    selfTest: false,
  }
  for (let i = 0; i < argv.length; i++) {
    const arg = argv[i]
    switch (arg) {
      case "--help":
      case "-h":
        usage()
        process.exit(0)
      case "--json":
        opts.json = true
        break
      case "--check":
        opts.check = true
        break
      case "--write-baseline":
        opts.writeBaseline = true
        break
      case "--full":
        opts.full = true
        break
      case "--load": {
        const raw = argv[++i]
        const n = Number(raw)
        if (!Number.isInteger(n) || n < 1) die(`--load needs a positive integer, got: ${raw}`)
        opts.load = n
        break
      }
      case "--prepare":
        opts.mode = "prepare"
        if (argv[i + 1] && !argv[i + 1].startsWith("--")) opts.prepareDir = argv[++i]
        break
      case "--model":
        opts.model = argv[++i]
        if (!opts.model) die("--model needs a model id")
        break
      case "--effort":
        opts.effort = argv[++i]
        if (!opts.effort) die("--effort needs a reasoning effort")
        break
      case "--verify":
        opts.mode = "verify"
        opts.verifyDir = argv[++i]
        if (!opts.verifyDir) die("--verify needs a sandbox directory")
        break
      case "--live-gate":
        opts.mode = "live-gate"
        while (argv[i + 1] && !argv[i + 1].startsWith("--")) opts.gateDirs.push(argv[++i])
        break
      case "--elapsed-ms": {
        const raw = argv[++i]
        const n = Number(raw)
        if (!Number.isFinite(n) || n <= 0) die(`--elapsed-ms needs a positive number, got: ${raw}`)
        opts.elapsedMs = n
        break
      }
      case "--self-test":
        opts.selfTest = true
        break
      default:
        die(`unknown argument: ${arg}`)
    }
  }
  return opts
}

function readTsv(file, columns) {
  const lines = readFileSync(file, "utf8").split(/\r?\n/).filter((line) => line.trim())
  return lines.map((line, index) => {
    const parts = line.split("\t")
    if (parts.length !== columns) {
      die(`${file}:${index + 1}: expected ${columns} tab-separated fields, got ${parts.length}`)
    }
    return parts
  })
}

function loadBaseCases() {
  return readTsv(join(root, "evals/routing/cases.tsv"), 3).map(([id, request, expected]) => ({
    id,
    category: "base",
    request,
    expected,
  }))
}

function loadStressCases() {
  return readTsv(join(here, "cases.tsv"), 4).map(([id, category, request, expected]) => ({
    id,
    category,
    request,
    expected,
  }))
}

function validateCases(cases, ids) {
  const seen = new Set()
  const known = new Set([...ids, "none"])
  for (const c of cases) {
    if (!c.id || !c.category || !c.request || !c.expected) die(`malformed stress case: ${JSON.stringify(c)}`)
    if (seen.has(c.id)) die(`duplicate stress case id: ${c.id}`)
    seen.add(c.id)
    if (!known.has(c.expected)) die(`stress case ${c.id}: unknown expected skill ${c.expected}`)
  }
}

function makeVariants(cases) {
  const mapped = cases.filter((c) => c.expected !== "none")
  const out = []
  for (const c of mapped) {
    for (const [kind, build] of Object.entries(VARIANT_BUILDERS)) {
      out.push({
        id: `${c.id}-${kind}`,
        category: `variant:${kind}`,
        request: build(c.request),
        expected: c.expected,
      })
    }
  }
  return out
}

function evaluateCases(cases, rank) {
  let scored = 0
  let converted = 0
  let top3 = 0
  const byCategory = new Map()
  const misses = []
  for (const c of cases) {
    const cat = byCategory.get(c.category) ?? { total: 0, scored: 0, converted: 0, top3: 0, none: 0 }
    cat.total++
    if (c.expected === "none") {
      cat.none++
      byCategory.set(c.category, cat)
      continue
    }
    scored++
    const order = rank(c.request)
    const at = order.findIndex((entry) => entry.id === c.expected)
    const ok1 = at === 0
    const ok3 = at >= 0 && at < 3
    if (ok1) converted++
    if (ok3) top3++
    cat.scored++
    if (ok1) cat.converted++
    if (ok3) cat.top3++
    byCategory.set(c.category, cat)
    if (!ok1) {
      misses.push({
        id: c.id,
        expected: c.expected,
        got: order[0]?.id ?? null,
        rank: at + 1,
        score: round(order[0]?.score ?? 0, 4),
      })
    }
  }
  const categories = {}
  for (const [name, cat] of [...byCategory].sort(([a], [b]) => a.localeCompare(b))) {
    categories[name] = {
      total: cat.total,
      scored: cat.scored,
      none: cat.none,
      converted: cat.converted,
      top3: cat.top3,
      conversionRate: pct(cat.converted, cat.scored),
      top3Rate: pct(cat.top3, cat.scored),
    }
  }
  return {
    total: cases.length,
    scored,
    none: cases.length - scored,
    converted,
    top3,
    conversionRate: pct(converted, scored),
    top3Rate: pct(top3, scored),
    categories,
    misses,
  }
}

function evalCoverage() {
  const skills = loadSkills(root)
  const missing = []
  const underTwo = []
  let totalCases = 0
  let totalExpectations = 0
  let minCases = Infinity
  let withTwoPlus = 0
  for (const skill of skills) {
    const file = join(root, "evals/skills", skill.id, "evals.json")
    if (!existsSync(file)) {
      missing.push(skill.id)
      continue
    }
    const data = JSON.parse(readFileSync(file, "utf8"))
    const cases = Array.isArray(data.evals) ? data.evals : []
    const count = cases.length
    totalCases += count
    totalExpectations += cases.reduce((sum, c) => sum + (Array.isArray(c.expectations) ? c.expectations.length : 0), 0)
    minCases = Math.min(minCases, count)
    if (count >= 2) withTwoPlus++
    else underTwo.push(skill.id)
  }
  return {
    skills: skills.length,
    withTwoPlus,
    underTwo,
    missing,
    totalCases,
    totalExpectations,
    minCases: minCases === Infinity ? 0 : minCases,
    avgExpectationsPerCase: totalCases === 0 ? 0 : round(totalExpectations / totalCases, 2),
  }
}

function latencyBenchmark(rank, requests, count) {
  const warm = Math.min(500, count)
  for (let i = 0; i < warm; i++) rank(requests[i % requests.length])
  const latencies = new Array(count)
  const start = performance.now()
  for (let i = 0; i < count; i++) {
    const one = performance.now()
    rank(requests[i % requests.length])
    latencies[i] = performance.now() - one
  }
  const elapsedMs = performance.now() - start
  latencies.sort((a, b) => a - b)
  const at = (q) => latencies[Math.min(latencies.length - 1, Math.floor(q * latencies.length))] ?? 0
  return {
    requests: count,
    elapsedMs: round(elapsedMs, 3),
    throughputPerSec: round(count / (elapsedMs / 1000), 2),
    p50Ms: round(at(0.5), 4),
    p95Ms: round(at(0.95), 4),
    p99Ms: round(at(0.99), 4),
    minMs: round(latencies[0] ?? 0, 4),
    maxMs: round(latencies[latencies.length - 1] ?? 0, 4),
  }
}

function qualitySummary(result) {
  return {
    baseConversion: result.quality.base.conversionRate,
    baseTop3: result.quality.base.top3Rate,
    stressConversion: result.quality.stress.conversionRate,
    stressTop3: result.quality.stress.top3Rate,
    variantsConversion: result.quality.variants.conversionRate,
    variantsTop3: result.quality.variants.top3Rate,
    skillsWithEvals: result.quality.evalCoverage.withTwoPlus,
    totalEvals: result.quality.evalCoverage.totalCases,
    totalExpectations: result.quality.evalCoverage.totalExpectations,
  }
}

function checkQuality(summary, baseline) {
  const errors = []
  for (const [key, value] of Object.entries(summary)) {
    const floor = baseline[key]
    if (typeof floor !== "number") continue
    if (value < floor) errors.push(`${key}: ${value} < baseline ${floor}`)
  }
  return errors
}

function runTimed(label, cmd, args) {
  const start = performance.now()
  const result = spawnSync(cmd, args, { cwd: root, encoding: "utf8", maxBuffer: 64 * 1024 * 1024 })
  const elapsedMs = performance.now() - start
  return {
    label,
    ok: result.status === 0,
    status: result.status,
    elapsedMs: round(elapsedMs, 2),
    stdout: result.stdout ?? "",
    stderr: result.stderr ?? "",
  }
}

function parsePassLines(output) {
  const lines = output.split(/\r?\n/)
  const markers = [
    "all checks passed",
    "fixtures passed",
    "routing passed",
    "routing rank passed",
    "evals passed",
    "plugin tests passed",
    "install tests passed",
  ]
  return markers.filter((marker) => lines.some((line) => line.startsWith(marker)))
}

function runFull() {
  const suite = runTimed("scripts/test.sh", "bash", ["scripts/test.sh"])
  suite.passLines = parsePassLines(suite.stdout)
  suite.expectedPassLines = 7
  const inventory = runTimed("eval inventory", "bash", ["evals/skills/run.sh", "--inventory"])
  inventory.passed = inventory.ok && inventory.stdout.includes("inventory passed")
  delete suite.stdout
  delete suite.stderr
  delete inventory.stdout
  delete inventory.stderr
  return { suite, inventory }
}

function benchmark(opts) {
  const skills = loadSkills(root)
  if (!skills.length) die("no skills found")
  const startAll = performance.now()

  const routerStart = performance.now()
  const router = createRouter(skills)
  const routerBuildMs = performance.now() - routerStart
  const rank = router.rank

  const base = loadBaseCases()
  const stress = loadStressCases()
  const allCases = [...base, ...stress]
  validateCases(stress, router.ids)
  validateCases(base, router.ids)
  const variants = makeVariants(allCases)

  const corpusStart = performance.now()
  const baseResult = evaluateCases(base, rank)
  const stressResult = evaluateCases(stress, rank)
  const variantResult = evaluateCases(variants, rank)
  const corpusMs = performance.now() - corpusStart

  const coverageStart = performance.now()
  const coverage = evalCoverage()
  const coverageMs = performance.now() - coverageStart

  const mappedRequests = allCases.filter((c) => c.expected !== "none").map((c) => c.request)
  const loadRequests = [...mappedRequests, ...variants.map((c) => c.request)]
  const load = latencyBenchmark(rank, loadRequests, opts.load)
  const totalBenchmarkMs = performance.now() - startAll

  const result = {
    quality: {
      skills: skills.length,
      base: baseResult,
      stress: stressResult,
      variants: variantResult,
      evalCoverage: coverage,
    },
    runtime: {
      routerBuildMs: round(routerBuildMs, 3),
      corpusMs: round(corpusMs, 3),
      evalCoverageMs: round(coverageMs, 3),
      load,
      totalBenchmarkMs: round(totalBenchmarkMs, 2),
    },
  }
  if (opts.full) result.full = runFull()
  return result
}

function formatReport(result, baseline, checkErrors) {
  const { quality, runtime, full } = result
  const line = (label, value) => `${label.padEnd(24)} ${value}`
  const out = []
  out.push("Stress benchmark")
  out.push("")
  out.push("Quality")
  out.push(line("base conversion", `${quality.base.conversionRate}% (${quality.base.converted}/${quality.base.scored}), top-3 ${quality.base.top3Rate}%, ${quality.base.none} none unscored`))
  out.push(line("stress conversion", `${quality.stress.conversionRate}% (${quality.stress.converted}/${quality.stress.scored}), top-3 ${quality.stress.top3Rate}%, ${quality.stress.none} none unscored`))
  out.push(line("variant conversion", `${quality.variants.conversionRate}% (${quality.variants.converted}/${quality.variants.scored}), top-3 ${quality.variants.top3Rate}%`))
  out.push(line("eval coverage", `${quality.evalCoverage.withTwoPlus}/${quality.evalCoverage.skills} skills with >=2 cases, ${quality.evalCoverage.totalCases} cases, ${quality.evalCoverage.totalExpectations} expectations`))
  out.push("")
  out.push("Stress conversion by category")
  for (const [name, cat] of Object.entries(quality.stress.categories)) {
    out.push(`  ${name.padEnd(14)} ${cat.conversionRate}% (${cat.converted}/${cat.scored})${cat.none ? `, ${cat.none} none unscored` : ""}`)
  }
  out.push("")
  out.push("Runtime")
  out.push(line("router build", `${runtime.routerBuildMs} ms`))
  out.push(line("corpus grade", `${runtime.corpusMs} ms`))
  out.push(line("eval coverage scan", `${runtime.evalCoverageMs} ms`))
  out.push(line("load test", `${runtime.load.requests} requests, ${runtime.load.throughputPerSec} req/s, p50 ${runtime.load.p50Ms} ms, p95 ${runtime.load.p95Ms} ms, p99 ${runtime.load.p99Ms} ms`))
  out.push(line("benchmark total", `${runtime.totalBenchmarkMs} ms`))
  if (full) {
    out.push("")
    out.push("Full benchmark")
    out.push(line("scripts/test.sh", `${full.suite.ok ? "PASS" : "FAIL"}, ${full.suite.elapsedMs} ms, ${full.suite.passLines.length}/${full.suite.expectedPassLines} pass lines`))
    out.push(line("eval inventory", `${full.inventory.passed ? "PASS" : "FAIL"}, ${full.inventory.elapsedMs} ms`))
  }
  if (baseline) {
    out.push("")
    out.push("Baseline")
    if (checkErrors.length === 0) out.push("  quality floors met")
    else for (const error of checkErrors) out.push(`  FAIL ${error}`)
  }
  if (quality.base.misses.length) {
    out.push("")
    out.push("Base misses")
    for (const miss of quality.base.misses) out.push(`  ${miss.id}: expected ${miss.expected}, got ${miss.got}`)
  }
  if (quality.stress.misses.length) {
    out.push("")
    out.push("Stress misses")
    for (const miss of quality.stress.misses) out.push(`  ${miss.id}: expected ${miss.expected}, got ${miss.got}`)
  }
  return out.join("\n")
}

function livePrepare(dir, model, effort) {
  if (!model || !effort) die("--prepare needs --model and --effort to record run meta.json")
  const sandbox = dir || join(tmpdir(), "libra-stress-live")
  if (existsSync(sandbox)) die(`refusing: ${sandbox} exists; move it aside first`)
  const skills = loadSkills(root)
  const router = createRouter(skills)
  const cases = [...loadBaseCases(), ...loadStressCases()]
  validateCases(cases, router.ids)
  mkdirSync(sandbox, { recursive: true })
  const requests = cases.map((c) => `${c.id}\t${c.request}`).join("\n") + "\n"
  writeFileSync(join(sandbox, "requests.tsv"), requests)
  const descriptions = skills.map((s) => `${s.id}: ${s.description}`).join("\n") + "\n"
  writeFileSync(join(sandbox, "descriptions.txt"), descriptions)
  writeFileSync(join(sandbox, "prompt.md"), readFileSync(join(here, "prompt.md"), "utf8"))
  writeFileSync(join(sandbox, "meta.json"), JSON.stringify({ model, reasoningEffort: effort }, null, 2) + "\n")
  console.log(`sandbox: ${sandbox}`)
  console.log("Work only in this directory; a run that edits the repo is a failed run.")
  console.log("--- prompt ---")
  console.log(readFileSync(join(here, "prompt.md"), "utf8").trim())
  console.log("--- after the run ---")
  console.log(`bash evals/stress/run.sh --verify ${sandbox} --elapsed-ms <elapsed>`)
}

function gradeLive(cases, answers) {
  const byId = new Map()
  for (const line of answers.split(/\r?\n/)) {
    if (!line.trim()) continue
    const parts = line.split("\t")
    if (parts.length !== 2) return { error: `answers.tsv line does not have 2 fields: ${line}` }
    byId.set(parts[0], parts[1].trim())
  }
  let mapped = 0
  let converted = 0
  let noneCases = 0
  let rejected = 0
  let correctTotal = 0
  const mismatches = []
  const byCategory = {}
  for (const c of cases) {
    const answer = byId.get(c.id)
    const cat = byCategory[c.category] ?? { total: 0, correct: 0 }
    cat.total++
    const isNone = c.expected === "none"
    if (isNone) {
      noneCases++
      if (answer === "none") {
        rejected++
        cat.correct++
        correctTotal++
      } else mismatches.push(`${c.id}: expected none, got ${answer ?? "nothing"}`)
    } else {
      mapped++
      if (answer === c.expected) {
        converted++
        cat.correct++
        correctTotal++
      } else mismatches.push(`${c.id}: expected ${c.expected}, got ${answer ?? "nothing"}`)
    }
    byCategory[c.category] = cat
  }
  return {
    total: cases.length,
    mapped,
    converted,
    conversionRate: pct(converted, mapped),
    noneCases,
    rejected,
    rejectionRate: pct(rejected, noneCases),
    correctTotal,
    overallAccuracy: pct(correctTotal, cases.length),
    byCategory,
    mismatches,
  }
}

function liveVerify(dir, elapsedMs, asJson) {
  if (!dir || !existsSync(dir)) die(`no such sandbox: ${dir}`)
  const answersFile = join(dir, "answers.tsv")
  if (!existsSync(answersFile)) die("no answers.tsv was written")
  const cases = [...loadBaseCases(), ...loadStressCases()]
  const result = gradeLive(cases, readFileSync(answersFile, "utf8"))
  if (result.error) die(result.error)
  if (elapsedMs !== null) {
    result.runtime = {
      elapsedMs: round(elapsedMs, 2),
      msPerRequest: round(elapsedMs / result.total, 3),
      requestsPerSec: round(result.total / (elapsedMs / 1000), 2),
    }
  }
  if (asJson) {
    console.log(JSON.stringify(result, null, 2))
  } else {
    console.log(`Live stress: ${result.overallAccuracy}% overall (${result.correctTotal}/${result.total})`)
    console.log(`  mapped conversion: ${result.conversionRate}% (${result.converted}/${result.mapped})`)
    console.log(`  none rejection:    ${result.rejectionRate}% (${result.rejected}/${result.noneCases})`)
    if (result.runtime) console.log(`  runtime:           ${result.runtime.elapsedMs} ms, ${result.runtime.requestsPerSec} req/s`)
    for (const mismatch of result.mismatches) console.log(`FAIL ${mismatch}`)
  }
  process.exit(result.mismatches.length ? 1 : 0)
}

function evaluateLiveGate(dirs, baseline) {
  const errors = []
  const runs = []
  if (!baseline || typeof baseline !== "object" || Array.isArray(baseline) ||
      !Number.isInteger(baseline.runs) || baseline.runs < 1 ||
      typeof baseline.model !== "string" || !baseline.model ||
      typeof baseline.reasoningEffort !== "string" || !baseline.reasoningEffort ||
      !baseline.thresholds || typeof baseline.thresholds !== "object" ||
      Array.isArray(baseline.thresholds)) {
    return { ok: false, errors: ["invalid live baseline"], runs, model: null, reasoningEffort: null, runsRequired: null }
  }
  const thresholdEntries = Object.entries(baseline.thresholds)
  if (thresholdEntries.length === 0) errors.push("invalid live baseline: thresholds are empty")
  for (const [key, floor] of thresholdEntries) {
    if (!LIVE_METRIC_KEYS.has(key)) errors.push(`invalid live baseline threshold: ${key}`)
    else if (typeof floor !== "number" || !Number.isFinite(floor)) errors.push(`invalid live baseline floor for ${key}`)
  }
  if (dirs.length !== baseline.runs) errors.push(`live gate needs ${baseline.runs} consecutive runs, got ${dirs.length}`)
  const cases = [...loadBaseCases(), ...loadStressCases()]
  const seenDirs = new Map()
  for (const dir of dirs) {
    if (!dir || !existsSync(dir)) {
      errors.push(`${dir}: missing run directory`)
      runs.push({ dir, error: "missing directory" })
      continue
    }
    const canonical = realpathSync(dir)
    if (seenDirs.has(canonical)) {
      errors.push(`${dir}: duplicate run directory (same as ${seenDirs.get(canonical)})`)
      runs.push({ dir, error: "duplicate run directory" })
      continue
    }
    seenDirs.set(canonical, dir)
    const metaFile = join(dir, "meta.json")
    if (!existsSync(metaFile)) {
      errors.push(`${dir}: no meta.json was written (needs model ${baseline.model}#${baseline.reasoningEffort})`)
      runs.push({ dir, error: "missing meta.json" })
      continue
    }
    let meta
    try {
      meta = JSON.parse(readFileSync(metaFile, "utf8"))
    } catch (error) {
      errors.push(`${dir}: bad meta.json: ${error.message}`)
      runs.push({ dir, error: "bad meta.json" })
      continue
    }
    if (!meta || typeof meta !== "object" || Array.isArray(meta)) {
      errors.push(`${dir}: bad meta.json: expected a JSON object`)
      runs.push({ dir, error: "bad meta.json" })
      continue
    }
    if (meta.model !== baseline.model || meta.reasoningEffort !== baseline.reasoningEffort) {
      errors.push(`${dir}: meta ${meta.model}#${meta.reasoningEffort} does not match required ${baseline.model}#${baseline.reasoningEffort}`)
      runs.push({ dir, error: "meta mismatch", model: meta.model ?? null, reasoningEffort: meta.reasoningEffort ?? null })
      continue
    }
    const answersFile = join(dir, "answers.tsv")
    if (!existsSync(answersFile)) {
      errors.push(`${dir}: no answers.tsv was written`)
      runs.push({ dir, error: "missing answers.tsv" })
      continue
    }
    const result = gradeLive(cases, readFileSync(answersFile, "utf8"))
    if (result.error) {
      errors.push(`${dir}: ${result.error}`)
      runs.push({ dir, error: result.error })
      continue
    }
    const metrics = {
      overallAccuracy: result.overallAccuracy,
      mappedConversion: result.conversionRate,
      noneRejection: result.rejectionRate,
    }
    for (const [key, floor] of thresholdEntries) {
      if (LIVE_METRIC_KEYS.has(key) && typeof floor === "number" && Number.isFinite(floor) &&
          typeof metrics[key] === "number" && metrics[key] < floor) {
        errors.push(`${dir}: ${key} ${metrics[key]}% < floor ${floor}%`)
      }
    }
    runs.push({
      dir,
      model: meta.model,
      reasoningEffort: meta.reasoningEffort,
      ...metrics,
      correctTotal: result.correctTotal,
      total: result.total,
      mismatches: result.mismatches,
    })
  }
  return {
    ok: errors.length === 0,
    model: baseline.model ?? null,
    reasoningEffort: baseline.reasoningEffort ?? null,
    runsRequired: baseline.runs,
    errors,
    runs,
  }
}

function liveGate(dirs, asJson) {
  if (!existsSync(liveBaselinePath)) die(`missing live baseline: ${liveBaselinePath}`)
  let baseline
  try {
    baseline = JSON.parse(readFileSync(liveBaselinePath, "utf8"))
  } catch (error) {
    die(`bad live baseline: ${error.message}`)
  }
  const result = evaluateLiveGate(dirs, baseline)
  if (asJson) {
    console.log(JSON.stringify(result, null, 2))
  } else {
    console.log(`Live gate: ${result.ok ? "PASS" : "FAIL"} — ${dirs.length}/${result.runsRequired} consecutive runs, ${result.model}#${result.reasoningEffort}`)
    result.runs.forEach((run, index) => {
      if (run.error) {
        console.log(`  ${index + 1}. ${run.dir}: FAIL ${run.error}`)
      } else {
        console.log(`  ${index + 1}. ${run.dir}: overall ${run.overallAccuracy}% (${run.correctTotal}/${run.total}), mapped ${run.mappedConversion}%, none ${run.noneRejection}%`)
      }
    })
    for (const error of result.errors) console.log(`FAIL ${error}`)
  }
  process.exit(result.ok ? 0 : 1)
}

function selfTest() {
  const skills = loadSkills(root)
  const router = createRouter(skills)
  const base = loadBaseCases()
  const first = evaluateCases(base, router.rank)
  if (first.converted === 0) die("self-test: no base case was converted, so the metric cannot be tested")
  const hit = base.find((c) => c.expected !== "none" && router.rank(c.request)[0].id === c.expected)
  const wrongSkill = router.ids.find((id) => id !== hit.expected)
  const flipped = base.map((c) => (c.id === hit.id ? { ...c, expected: wrongSkill } : c))
  if (evaluateCases(flipped, router.rank).converted >= first.converted) {
    die("self-test: flipping a hit did not lower conversion")
  }

  const summary = {
    baseConversion: 100,
    baseTop3: 100,
    stressConversion: 100,
    stressTop3: 100,
    variantsConversion: 100,
    variantsTop3: 100,
    skillsWithEvals: skills.length,
    totalEvals: 1,
    totalExpectations: 1,
  }
  if (checkQuality(summary, { baseConversion: 50 }).length !== 0) die("self-test: a passing baseline failed")
  if (checkQuality({ ...summary, baseConversion: 49 }, { baseConversion: 50 }).length === 0) {
    die("self-test: a failing baseline stayed green")
  }

  const stress = loadStressCases()
  const all = [...base, ...stress]
  const perfect = all.map((c) => `${c.id}\t${c.expected}`).join("\n") + "\n"
  const perfectResult = gradeLive(all, perfect)
  if (perfectResult.overallAccuracy !== 100 || perfectResult.mismatches.length) die("self-test: perfect live answers failed")
  const mappedCase = all.find((c) => c.expected !== "none")
  const wrongAnswer = perfect.replace(`${mappedCase.id}\t${mappedCase.expected}`, `${mappedCase.id}\t${router.ids.find((id) => id !== mappedCase.expected)}`)
  if (gradeLive(all, wrongAnswer).mismatches.length === 0) die("self-test: a wrong live answer stayed green")
  const noneCase = all.find((c) => c.expected === "none")
  const falseConversion = perfect.replace(`${noneCase.id}\tnone`, `${noneCase.id}\t${router.ids[0]}`)
  if (gradeLive(all, falseConversion).mismatches.length === 0) die("self-test: a false out-of-set conversion stayed green")
  if (gradeLive(all, "").mismatches.length === 0) die("self-test: empty answers stayed green")

  const gateBaseline = {
    model: "self-test",
    reasoningEffort: "low",
    runs: 3,
    thresholds: { overallAccuracy: 100, mappedConversion: 100, noneRejection: 100 },
  }
  const gateTemp = mkdtempSync(join(tmpdir(), "libra-live-gate-"))
  try {
    const gateDirs = [1, 2, 3].map((n) => {
      const dir = join(gateTemp, `run-${n}`)
      mkdirSync(dir, { recursive: true })
      writeFileSync(join(dir, "answers.tsv"), perfect)
      writeFileSync(join(dir, "meta.json"), JSON.stringify({ model: "self-test", reasoningEffort: "low" }) + "\n")
      return dir
    })
    if (!evaluateLiveGate(gateDirs, gateBaseline).ok) die("self-test: three perfect live runs did not pass the gate")
    if (evaluateLiveGate(gateDirs.slice(0, 2), gateBaseline).ok) die("self-test: two live runs passed a three-run gate")
    if (evaluateLiveGate([gateDirs[0], gateDirs[0], gateDirs[1]], gateBaseline).ok) die("self-test: duplicate live directories passed the gate")
    const wrongDir = join(gateTemp, "wrong")
    mkdirSync(wrongDir, { recursive: true })
    writeFileSync(join(wrongDir, "answers.tsv"), wrongAnswer)
    writeFileSync(join(wrongDir, "meta.json"), JSON.stringify({ model: "self-test", reasoningEffort: "low" }) + "\n")
    if (evaluateLiveGate([wrongDir, gateDirs[1], gateDirs[2]], gateBaseline).ok) die("self-test: a below-floor live run passed the gate")
    const missingDir = join(gateTemp, "missing")
    mkdirSync(missingDir, { recursive: true })
    if (evaluateLiveGate([missingDir, gateDirs[1], gateDirs[2]], gateBaseline).ok) die("self-test: a missing answers.tsv passed the gate")
    const noMetaDir = join(gateTemp, "no-meta")
    mkdirSync(noMetaDir, { recursive: true })
    writeFileSync(join(noMetaDir, "answers.tsv"), perfect)
    if (evaluateLiveGate([noMetaDir, gateDirs[1], gateDirs[2]], gateBaseline).ok) die("self-test: a run without meta.json passed the gate")
    const wrongMetaDir = join(gateTemp, "wrong-meta")
    mkdirSync(wrongMetaDir, { recursive: true })
    writeFileSync(join(wrongMetaDir, "answers.tsv"), perfect)
    writeFileSync(join(wrongMetaDir, "meta.json"), JSON.stringify({ model: "other", reasoningEffort: "low" }) + "\n")
    if (evaluateLiveGate([wrongMetaDir, gateDirs[1], gateDirs[2]], gateBaseline).ok) die("self-test: a mismatched meta.json passed the gate")
    const nullMetaDir = join(gateTemp, "null-meta")
    mkdirSync(nullMetaDir, { recursive: true })
    writeFileSync(join(nullMetaDir, "answers.tsv"), perfect)
    writeFileSync(join(nullMetaDir, "meta.json"), "null\n")
    const nullMetaResult = evaluateLiveGate([nullMetaDir, gateDirs[1], gateDirs[2]], gateBaseline)
    if (nullMetaResult.ok || !nullMetaResult.errors.some((error) => error.includes("bad meta.json"))) {
      die("self-test: null meta.json was not reported as bad meta.json")
    }
    const unknownThresholdBaseline = {
      ...gateBaseline,
      thresholds: { ...gateBaseline.thresholds, overalAccuracy: 100 },
    }
    if (evaluateLiveGate(gateDirs, unknownThresholdBaseline).ok) {
      die("self-test: an unknown live baseline threshold passed")
    }
    const nonNumericThresholdBaseline = {
      ...gateBaseline,
      thresholds: { ...gateBaseline.thresholds, overallAccuracy: "100" },
    }
    if (evaluateLiveGate(gateDirs, nonNumericThresholdBaseline).ok) {
      die("self-test: a non-numeric live baseline floor passed")
    }
    const emptyThresholdBaseline = { ...gateBaseline, thresholds: {} }
    if (evaluateLiveGate(gateDirs, emptyThresholdBaseline).ok) {
      die("self-test: an empty live baseline threshold set passed")
    }
  } finally {
    rmSync(gateTemp, { recursive: true, force: true })
  }
  console.log("self-test passed")
}

const opts = parseArgs(process.argv.slice(2))

if (opts.selfTest) {
  selfTest()
  process.exit(0)
}
if (opts.mode === "prepare") {
  livePrepare(opts.prepareDir, opts.model, opts.effort)
  process.exit(0)
}
if (opts.mode === "verify") {
  liveVerify(opts.verifyDir, opts.elapsedMs, opts.json)
}
if (opts.mode === "live-gate") {
  liveGate(opts.gateDirs, opts.json)
}

const result = benchmark(opts)
if (opts.writeBaseline) {
  const data = { updated: new Date().toISOString().slice(0, 10), ...qualitySummary(result) }
  writeFileSync(baselinePath, JSON.stringify(data, null, 2) + "\n")
}
let baseline = null
let checkErrors = []
if (opts.check) {
  if (!existsSync(baselinePath)) die(`missing baseline: ${baselinePath}; run --write-baseline first`)
  baseline = JSON.parse(readFileSync(baselinePath, "utf8"))
  checkErrors = checkQuality(qualitySummary(result), baseline)
}
if (opts.json) {
  console.log(JSON.stringify({ ...result, baseline: baseline ? { ...baseline, errors: checkErrors } : null }, null, 2))
} else {
  console.log(formatReport(result, baseline, checkErrors))
}

let failed = checkErrors.length > 0
if (opts.full) {
  if (!result.full.suite.ok || result.full.suite.passLines.length !== 7 || !result.full.inventory.passed) failed = true
}
process.exit(failed ? 1 : 0)
