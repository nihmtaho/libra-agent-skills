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

// shortcut: the floor is the measured baseline (34/38 at #1); it only rises,
// and lowering it needs a line in docs/CONSTRAINTS.md saying why.
const FLOOR = 89

const root = join(dirname(fileURLToPath(import.meta.url)), "..")
const skills = loadSkills(root)
const ids = skills.map((s) => s.id)
if (!skills.length) throw new Error("no skills found")

const tokenize = (text) => text.toLowerCase().match(/[a-z0-9]+/g) ?? []

const docs = new Map()
for (const skill of skills) {
  const name = tokenize(skill.name.replace(/-/g, " "))
  const tokens = [...name, ...name, ...tokenize(skill.description)]
  const tf = new Map()
  for (const t of tokens) tf.set(t, (tf.get(t) ?? 0) + 1)
  docs.set(skill.id, tf)
}
const df = new Map()
for (const tf of docs.values())
  for (const t of tf.keys()) df.set(t, (df.get(t) ?? 0) + 1)
const idf = (t) => Math.log(1 + docs.size / (1 + (df.get(t) ?? 0)))

const vec = (tf) => {
  const v = new Map()
  let norm = 0
  for (const [t, c] of tf) {
    const w = (1 + Math.log(c)) * idf(t)
    v.set(t, w)
    norm += w * w
  }
  norm = Math.sqrt(norm) || 1
  for (const [t, w] of v) v.set(t, w / norm)
  return v
}
const docVecs = new Map([...docs].map(([id, tf]) => [id, vec(tf)]))

function rank(request) {
  const tf = new Map()
  for (const t of tokenize(request)) tf.set(t, (tf.get(t) ?? 0) + 1)
  const q = vec(tf)
  return ids
    .map((id) => {
      const d = docVecs.get(id)
      let dot = 0
      for (const [t, w] of q) dot += w * (d.get(t) ?? 0)
      return { id, score: dot }
    })
    .sort((a, b) => b.score - a.score)
}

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
