#!/usr/bin/env node
// Rank-1 ratchet over the routing cases, ported from upstream's
// deterministic eval tier: TF-IDF cosine on each skill's name tokens
// (weighted 2x) plus description. No model, no network, no dependencies.
// The suite fails when the rank-1 rate drops below the floor, and a
// built-in flipped case must prove the scorer can go red on every run.

import { readFileSync } from "node:fs"
import { dirname, join } from "node:path"
import { fileURLToPath } from "node:url"
import { loadSkills } from "../lib/skills.mjs"
import { createRouter } from "../lib/routing.mjs"

// shortcut: the floor is the measured baseline (35/39 at #1); it only rises,
// and lowering it needs a line in docs/CONSTRAINTS.md saying why.
const FLOOR = 89

const root = join(dirname(fileURLToPath(import.meta.url)), "..")
const skills = loadSkills(root)
if (!skills.length) throw new Error("no skills found")
const router = createRouter(skills)
const ids = router.ids
const rank = router.rank

function loadCases() {
  return readFileSync(join(root, "evals/routing/cases.tsv"), "utf8")
    .split(/\r?\n/)
    .filter((l) => l.trim())
    .map((l) => l.split("\t"))
    // Negative routing cases name no skill and are owned by test-routing.sh.
    .filter(([, , expected]) => expected !== "none")
    .map(([id, request, expected]) => {
      if (!ids.includes(expected)) throw new Error(`${id}: unknown skill ${expected}`)
      return { id, request, expected }
    })
}

function score(cases) {
  let rank1 = 0
  const misses = []
  for (const c of cases) {
    const order = rank(c.request)
    if (order[0] && order[0].id === c.expected) rank1++
    else misses.push(`${c.id}: ${c.expected} is not #1 (${order[0] ? order[0].id : "nothing"})`)
  }
  return { rank1, misses, total: cases.length }
}

// The grader must be able to fail: flip one case to a skill that cannot rank
// #1 for its words and the scorer must go red.
function selfTest() {
  const cases = loadCases()
  const other = ids.find((i) => i !== cases[0].expected)
  const { misses } = score([{ ...cases[0], expected: other }, ...cases.slice(1)])
  if (misses.length === 0) throw new Error("self-test: a flipped case did not go red")
}

selfTest()
const { rank1, misses, total } = score(loadCases())
const rate = (rank1 / total) * 100
if (rate < FLOOR) {
  for (const m of misses) console.error(`FAIL routing rank ${m}`)
  console.error(`FAIL routing rank rate ${rate.toFixed(1)}% below the floor ${FLOOR}%`)
  process.exit(1)
}
console.log(`routing rank passed (${rank1}/${total} at #1, floor ${FLOOR}%)`)
