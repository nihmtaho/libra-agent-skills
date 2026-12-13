import { execFileSync } from "node:child_process"
import { existsSync, readdirSync, readFileSync, realpathSync, statSync } from "node:fs"
import { dirname, isAbsolute, join, relative, resolve, sep } from "node:path"

export const MARKER = "<!-- libra:allow-direct-commit -->"
export const UNPLANNED_MARKER = "<!-- libra:allow-unplanned-edit -->"
export const STALE_MARKER = "<!-- libra:ignore-stale-state -->"

const ROOT_DOCS = new Set([
  "README.md",
  "AGENTS.md",
  "CLAUDE.md",
  "LICENSE",
  "NOTICE",
  ".gitignore",
  ".gitattributes",
])

function toPosix(path) {
  return path.split(sep).join("/")
}

function relativeTo(root, path) {
  const rel = toPosix(relative(root, path))
  if (rel === ".." || rel.startsWith("../") || isAbsolute(rel)) return null
  return rel
}

function realPath(path) {
  const tail = []
  let current = resolve(path)
  while (true) {
    try {
      return join(realpathSync(current), ...tail.reverse())
    } catch {
      const parent = dirname(current)
      if (parent === current) return resolve(path)
      tail.push(current.split(sep).pop())
      current = parent
    }
  }
}

function isExemptEdit(rel) {
  return (
    rel.startsWith("docs/") ||
    rel.startsWith(".agents/") ||
    rel.startsWith(".claude/") ||
    rel.startsWith(".git/") ||
    rel.startsWith(".githooks/") ||
    rel === "scripts/check-docs.sh" ||
    ROOT_DOCS.has(rel)
  )
}

function isStateRelevant(rel) {
  return !rel.startsWith("docs/") && !rel.startsWith(".agents/") && !rel.startsWith(".claude/") && !ROOT_DOCS.has(rel)
}

function frontmatterValue(text, key) {
  const head = /^---\r?\n([\s\S]*?)\r?\n---/.exec(text)
  if (!head) return ""
  const line = new RegExp(`^${key}:[ \\t]*(.*)$`, "m").exec(head[1])
  return line ? line[1].trim().replace(/^["']|["']$/g, "") : ""
}

function stoppedAt(text) {
  const line = /^Stopped at:[ \t]*(.*)$/m.exec(text)
  return line ? line[1].trim().toLowerCase() : ""
}

export function repoRoot(cwd = process.cwd()) {
  try {
    return execFileSync("git", ["rev-parse", "--show-toplevel"], {
      cwd,
      encoding: "utf8",
      stdio: ["ignore", "pipe", "ignore"],
    }).trim()
  } catch {
    return null
  }
}

export function readProjectDoc(root) {
  try {
    return readFileSync(join(root, "docs/PROJECT.md"), "utf8")
  } catch {
    return ""
  }
}

export function readTasks(root) {
  const dir = join(root, "docs/tasks")
  if (!existsSync(dir)) return []
  return readdirSync(dir)
    .filter((name) => name.endsWith(".md"))
    .sort()
    .flatMap((name) => {
      const path = join(dir, name)
      try {
        return [{ path, text: readFileSync(path, "utf8") }]
      } catch {
        return []
      }
    })
}

export function unplannedEditMessage() {
  return (
    "libra: no open spec and task for this edit. Create the branch, then " +
    'docs/specs/<name>.md and docs/tasks/<name>.md with "Stopped at: in progress", ' +
    `or add ${UNPLANNED_MARKER} to docs/PROJECT.md.`
  )
}

/**
 * @param {{ root: string, file: string, projectDoc?: string, tasks?: Array<{ path: string, text: string }> }} input
 */
export function isPlannedEdit({ root, file, projectDoc = "", tasks = [] }) {
  if (!projectDoc) return true
  if (projectDoc.includes(UNPLANNED_MARKER)) return true
  const realRoot = realPath(root)
  const full = realPath(isAbsolute(file) ? file : resolve(root, file))
  const rel = relativeTo(realRoot, full)
  if (rel === null) return true
  if (isExemptEdit(rel)) return true
  return tasks.some((task) => {
    const spec = frontmatterValue(task.text, "spec")
    if (!spec || spec.includes("<")) return false
    const stopped = stoppedAt(task.text)
    if (!stopped || /^(done|dropped)\b/.test(stopped)) return false
    const specPath = realPath(resolve(dirname(task.path), spec))
    if (relativeTo(realRoot, specPath) === null) return false
    try {
      return statSync(specPath).isFile()
    } catch {
      return false
    }
  })
}

export function commitAll(command) {
  return segments(command).some((segment) => {
    const call = gitCall(segment)
    if (call?.subcommand !== "commit") return false
    return call.args.some(
      (arg) => arg === "--all" || (arg.startsWith("-") && !arg.startsWith("--") && arg.slice(1).includes("a")),
    )
  })
}

export function stagedPaths(root, all = false) {
  const list = (args) => {
    try {
      return execFileSync("git", args, {
        cwd: root,
        encoding: "utf8",
        stdio: ["ignore", "pipe", "ignore"],
      })
        .trim()
        .split("\n")
        .filter(Boolean)
    } catch {
      return []
    }
  }
  const staged = list(["diff", "--cached", "--name-only", "--diff-filter=ACMRD"])
  if (!all) return staged
  const unstaged = list(["diff", "--name-only", "--diff-filter=ACMRD"])
  return [...new Set([...staged, ...unstaged])]
}

/**
 * @param {{ command: string, projectDoc?: string, staged?: string[] }} input
 */
export function stagedStateWarning({ command, projectDoc = "", staged = [] }) {
  if (!segments(command).some((segment) => gitCall(segment)?.subcommand === "commit")) return ""
  if (!projectDoc) return ""
  if (projectDoc.includes(STALE_MARKER)) return ""
  if (staged.includes("docs/PROJECT.md")) return ""
  const code = staged.filter(isStateRelevant)
  if (code.length === 0) return ""
  return (
    `libra: ${code.length} changed file(s) outside docs/ but docs/PROJECT.md is unchanged; ` +
    `update it or add ${STALE_MARKER}.`
  )
}

export function shellQuote(value) {
  return `'${String(value).replace(/'/g, `'\\''`)}'`
}

export function isMarkdownPath(file) {
  return typeof file === "string" && /\.md$/i.test(file)
}

function segments(command) {
  return String(command ?? "")
    .split(/&&|\|\||[;|]/)
    .map((part) => part.trim())
    .filter(Boolean)
}

function gitCall(segment) {
  const words = segment.split(/\s+/)
  const git = words.findIndex((word) => word === "git" || word.endsWith("/git"))
  if (git === -1) return null
  let index = git + 1
  while (index < words.length) {
    const word = words[index]
    if (word === "-C" || word === "-c" || word === "--git-dir" || word === "--work-tree") {
      index += 2
      continue
    }
    if (word.startsWith("-")) {
      index += 1
      continue
    }
    return { subcommand: word, args: words.slice(index + 1) }
  }
  return null
}

function isForcePushArg(arg) {
  return arg === "-f" || arg === "--force" || arg === "--force-with-lease" || arg.startsWith("--force-with-lease=")
}

function forcePushes(command, defaultBranch) {
  for (const segment of segments(command)) {
    const call = gitCall(segment)
    if (!call || call.subcommand !== "push") continue
    if (!call.args.some(isForcePushArg)) continue
    const refs = call.args.filter((arg) => !arg.startsWith("-"))
    const refspec = refs[1]
    if (!refspec) return true
    const target = refspec.split(":").pop().split("/").pop()
    if (target === defaultBranch) return true
  }
  return false
}

export function isDirectCommit({ command, branch, defaultBranch, gitDoc }) {
  if (typeof gitDoc === "string" && gitDoc.includes(MARKER)) return false
  if (forcePushes(command, defaultBranch)) return true
  if (branch !== defaultBranch) return false
  return segments(command).some((segment) => gitCall(segment)?.subcommand === "commit")
}

export function defaultBranch(cwd = process.cwd()) {
  const run = (args) =>
    execFileSync("git", args, { cwd, encoding: "utf8", stdio: ["ignore", "pipe", "ignore"] }).trim()
  try {
    return run(["symbolic-ref", "--short", "refs/remotes/origin/HEAD"]).replace(/^origin\//, "")
  } catch {}
  try {
    return run(["branch", "--show-current"])
  } catch {}
  try {
    return run(["rev-parse", "--abbrev-ref", "HEAD"])
  } catch {
    return "main"
  }
}
