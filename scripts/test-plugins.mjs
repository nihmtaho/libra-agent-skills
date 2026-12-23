import assert from "node:assert/strict"
import { execFileSync } from "node:child_process"
import { existsSync, mkdirSync, mkdtempSync, rmSync, statSync, symlinkSync, writeFileSync } from "node:fs"
import { tmpdir } from "node:os"
import { dirname, join } from "node:path"
import { fileURLToPath } from "node:url"
import { GROUP_OF } from "../lib/groups.mjs"
import {
  MARKER,
  STALE_MARKER,
  UNPLANNED_MARKER,
  defaultBranch,
  isDirectCommit,
  isMarkdownPath,
  isPlannedEdit,
  commitAll,
  stagedStateWarning,
} from "../lib/guardrails.mjs"
import { loadSkills } from "../lib/skills.mjs"

const root = dirname(dirname(fileURLToPath(import.meta.url)))
let failed = 0

function check(name, condition, detail = "") {
  if (condition) return
  failed += 1
  console.error(`FAIL plugin: ${name}${detail ? ` — ${detail}` : ""}`)
}

const skills = loadSkills(root)
check("30 skills", skills.length === 30, String(skills.length))
check("unique ids", new Set(skills.map((s) => s.id)).size === skills.length)

for (const skill of skills) {
  check(`${skill.id}: prefixed`, skill.id.startsWith("libra-"))
  check(`${skill.id}: name matches directory`, skill.name === skill.id, skill.name)
  check(`${skill.id}: description`, skill.description.length > 10)
  check(`${skill.id}: group`, typeof GROUP_OF[skill.id] === "string", GROUP_OF[skill.id])
  check(`${skill.id}: frontmatter stripped`, !skill.body.startsWith("---"))
  check(`${skill.id}: body starts with H1`, skill.body.startsWith("# "), skill.body.slice(0, 20))
}

check("markdown path", isMarkdownPath("/tmp/x.md") && isMarkdownPath("A.MD") && !isMarkdownPath("/tmp/x.mjs"))
check("marker", MARKER === "<!-- libra:allow-direct-commit -->")

const main = { branch: "main", defaultBranch: "main", gitDoc: "" }
const commit = (command, overrides = {}) => isDirectCommit({ ...main, command, ...overrides })

check("commit on main blocks", commit("git commit -m x"))
check("commit on master blocks", isDirectCommit({ branch: "master", defaultBranch: "master", gitDoc: "", command: "git commit -m x" }))
check("commit on a feature branch passes", !commit("git commit -m x", { branch: "feat/x" }))
check("marker allows the commit", !commit("git commit -m x", { gitDoc: `${MARKER}\n` }))
check("git status passes", !commit("git status"))
check("git log --grep commit passes", !commit("git log --grep commit"))
check("git -C path commit blocks", commit("git -C /repo commit -m x"))
check("chained commit blocks", commit("cd /repo && git commit -m x"))
check("force push blocks", commit("git push --force origin main"))
check("short force push blocks", commit("git push -f origin main"))
check("force-with-lease blocks", commit("git push --force-with-lease origin main"))
check("plain push passes", !commit("git push origin main"))
check("force push to another branch passes", !commit("git push --force origin feature"))

const temp = mkdtempSync(join(tmpdir(), "libra-plugins-"))
try {
  execFileSync("git", ["init", "-q", "-b", "trunk"], { cwd: temp, stdio: "ignore" })
  check("default branch falls back to current", defaultBranch(temp) === "trunk", defaultBranch(temp))
} finally {
  rmSync(temp, { recursive: true, force: true })
}

const hooksDir = join(root, "skills/libra-git-workflow-and-versioning/templates/githooks")
for (const name of ["commit-msg", "pre-commit"]) {
  const file = join(hooksDir, name)
  check(`githooks ${name}: exists`, existsSync(file))
  check(`githooks ${name}: executable`, existsSync(file) && (statSync(file).mode & 0o111) !== 0)
}
check(
  "templates/git.md: exists",
  existsSync(join(root, "skills/libra-git-workflow-and-versioning/templates/git.md")),
)

const hookTemp = mkdtempSync(join(tmpdir(), "libra-hooks-"))
try {
  const message = join(hookTemp, "message")
  const runCommitMsg = (text, cwd = root) => {
    writeFileSync(message, text)
    try {
      execFileSync(join(hooksDir, "commit-msg"), [message], { stdio: "ignore", cwd })
      return true
    } catch {
      return false
    }
  }
  check("commit-msg accepts a conventional subject", runCommitMsg("feat(scope): add the thing\n"))
  check("commit-msg accepts a breaking marker", runCommitMsg("fix!: drop the old shape\n"))
  check("commit-msg accepts a version in the subject", runCommitMsg("chore(release): 0.5.0\n"))
  check("commit-msg accepts a technical token", runCommitMsg("fix: handle UTF-8 input\n"))
  check("commit-msg accepts a lower-case non-ASCII subject", runCommitMsg("feat: đổi tên trường\n"))
  check("commit-msg accepts a breaking footer", runCommitMsg("feat: add the thing\n\nBREAKING CHANGE: the old shape is gone\n"))
  check("commit-msg rejects a plain subject", !runCommitMsg("update stuff\n"))
  check("commit-msg rejects a trailing period", !runCommitMsg("feat: add the thing.\n"))
  check("commit-msg accepts a merge commit", runCommitMsg("Merge branch 'main'\n"))
  check("commit-msg accepts an amend marker", runCommitMsg("amend! feat: add the thing\n"))
  check("commit-msg rejects a co-author trailer", !runCommitMsg("feat: add the thing\n\nCo-Authored-By: Claude <noreply@anthropic.com>\n"))
  // Isolating case: the merge escape returns before the body rule, so only the
  // trailer block can refuse this message, and a vendor missing from a list too.
  check("commit-msg rejects a co-author in a merge message", !runCommitMsg("Merge branch 'side'\n\nCo-Authored-By: DeepSeek <noreply@deepseek.com>\n"))
  check("commit-msg rejects a case-varied co-author", !runCommitMsg("feat: add the thing\n\nco-authored-by: Mistral <noreply@mistral.ai>\n"))
  check("commit-msg rejects a bulleted co-author", !runCommitMsg("Merge branch 'side'\n\n- Co-Authored-By: Jane <jane@example.com>\n"))
  check("commit-msg rejects a generated-with line", !runCommitMsg("Merge branch 'side'\n\nGenerated with ChatGPT\n"))
  check("commit-msg rejects an auto-generated line", !runCommitMsg("Merge branch 'side'\n\nThis was auto-generated with Claude\n"))
  check("commit-msg rejects a generated-by colon line", !runCommitMsg("Merge branch 'side'\n\nGenerated by: Claude\n"))
  check("commit-msg rejects a bare robot line", !runCommitMsg("Merge branch 'side'\n\n🤖 Claude Code\n"))
  check("commit-msg accepts the robot emoji in a subject", runCommitMsg("feat: add 🤖 emoji support\n"))
  // The raw editor buffer carries a verbose diff and comments that git strips.
  check("commit-msg accepts a verbose commit buffer", runCommitMsg("feat: add the thing\n\n# ------------------------ >8 ------------------------\ndiff --git a/x b/x\n+Co-Authored-By: Claude <noreply@anthropic.com>\n"))
  check("commit-msg accepts a commented trailer", runCommitMsg("feat: add the thing\n\n# Co-Authored-By: Claude <noreply@anthropic.com>\n"))
  check("commit-msg accepts a subject that mentions the trailer", runCommitMsg("feat: reject Co-Authored-By: lines\n"))
  check("commit-msg accepts merge prose mentioning the trailer", runCommitMsg("Merge branch 'side'\n\nThis change rejects Co-Authored-By: lines\n"))
  check("commit-msg rejects an indented co-author", !runCommitMsg("feat: add the thing\n\n   Co-Authored-By: Jane <jane@example.com>\n"))
  check("commit-msg rejects a + bulleted co-author", !runCommitMsg("Merge branch 'side'\n\n+ Co-Authored-By: Jane <jane@example.com>\n"))
  check("commit-msg rejects a quoted co-author", !runCommitMsg("Merge branch 'side'\n\n| Co-Authored-By: Jane <jane@example.com>\n"))
  check("commit-msg rejects an auto_generated line", !runCommitMsg("Merge branch 'side'\n\nThis was auto_generated with Claude\n"))
  // A scissors marker inside a footer must not hide what follows it.
  check("commit-msg rejects a trailer after a fake scissors line", !runCommitMsg("feat: add the thing\n\nBREAKING CHANGE: see ------------------------ >8 ------------------------\nCo-Authored-By: Claude <noreply@anthropic.com>\n"))
  check("commit-msg rejects a body after a fake scissors line", !runCommitMsg("feat: add the thing\n\n--- >8 --- in a sentence\nmore body\n"))
  // Git strips comments by its own core.commentChar, not by a hardcoded '#'.
  const semiRepo = join(hookTemp, "semi")
  mkdirSync(semiRepo, { recursive: true })
  execFileSync("git", ["init", "-q"], { cwd: semiRepo, stdio: "ignore" })
  execFileSync("git", ["config", "core.commentChar", ";"], { cwd: semiRepo, stdio: "ignore" })
  check("commit-msg honours core.commentChar", runCommitMsg("feat: add the thing\n\n; Co-Authored-By: Claude <noreply@anthropic.com>\n", semiRepo))
  check("commit-msg keeps a # line as a body under a ; comment char", !runCommitMsg("feat: add the thing\n\n# this is body\n", semiRepo))
  const xRepo = join(hookTemp, "xchar")
  mkdirSync(xRepo, { recursive: true })
  execFileSync("git", ["init", "-q"], { cwd: xRepo, stdio: "ignore" })
  execFileSync("git", ["config", "core.commentChar", "X"], { cwd: xRepo, stdio: "ignore" })
  check("commit-msg cuts the scissors line of an alphanumeric comment char", runCommitMsg("feat: add the thing\n\nX ------------------------ >8 ------------------------\ndiff --git a/x b/x\n+Co-Authored-By: Claude <noreply@anthropic.com>\n", xRepo))
  check("commit-msg strips an alphanumeric comment", runCommitMsg("feat: add the thing\n\nX Co-Authored-By: Claude <noreply@anthropic.com>\n", xRepo))
  check("commit-msg rejects a trailer hidden in a footer", !runCommitMsg("feat: add the thing\n\nBREAKING CHANGE: Co-Authored-By: Claude <noreply@anthropic.com>\n"))
  check("commit-msg rejects a trailer hidden in a merge footer", !runCommitMsg("Merge branch 'side'\n\nBREAKING CHANGE: Co-Authored-By: Claude <noreply@anthropic.com>\n"))
  check("commit-msg rejects a bulleted robot in a footer", !runCommitMsg("feat: add the thing\n\nBREAKING CHANGE: + 🤖 Claude Code\n"))
  check("commit-msg rejects a footer that starts with the trailer form", !runCommitMsg("feat: add the thing\n\nBREAKING CHANGE: - Co-Authored-By: is the format\n"))
  check("commit-msg accepts a footer that mentions the trailer", runCommitMsg("feat: add the thing\n\nBREAKING CHANGE: this rejects the - Co-Authored-By: format\n"))
  check("commit-msg treats a bare marker as a body", !runCommitMsg("feat: add the thing\n\n------------------------ >8 ------------------------\nmore body\n"))
  check("commit-msg does not cut at a marker inside a sentence", !runCommitMsg("feat: add the thing\n\n# see ------------------------ >8 ------------------------\nCo-Authored-By: Claude <noreply@anthropic.com>\n"))
  const spaceRepo = join(hookTemp, "spacechar")
  mkdirSync(spaceRepo, { recursive: true })
  execFileSync("git", ["init", "-q"], { cwd: spaceRepo, stdio: "ignore" })
  execFileSync("git", ["config", "core.commentString", " "], { cwd: spaceRepo, stdio: "ignore" })
  check("commit-msg cuts a scissors line under a space comment string", runCommitMsg("feat: add the thing\n\n ------------------------ >8 ------------------------\ndiff --git a/x b/x\n+Co-Authored-By: Claude <noreply@anthropic.com>\n", spaceRepo))
  check("commit-msg rejects a body", !runCommitMsg("feat: add the thing\n\nbecause the old one was slow\n"))
  check("commit-msg rejects a tab before the summary", !runCommitMsg("feat: \tAdd the thing\n"))
  check("commit-msg rejects two footers", !runCommitMsg("feat: add the thing\n\nBREAKING CHANGE: a\nBREAKING CHANGE: b\n"))
  check("commit-msg accepts a 72-character subject", runCommitMsg(`feat: ${"a".repeat(66)}\n`))
  check("commit-msg rejects a 73-character subject", !runCommitMsg(`feat: ${"a".repeat(67)}\n`))

  const repo = join(hookTemp, "repo")
  mkdirSync(join(repo, "scripts"), { recursive: true })
  execFileSync("git", ["init", "-q", "-b", "main"], { cwd: repo, stdio: "ignore" })
  const runPreCommit = (env = {}) => {
    try {
      execFileSync(join(hooksDir, "pre-commit"), [], {
        cwd: repo,
        stdio: "ignore",
        env: { ...process.env, ...env },
      })
      return true
    } catch {
      return false
    }
  }
  writeFileSync(join(repo, "scripts/test.sh"), "#!/usr/bin/env bash\nexit 1\n")
  check("pre-commit blocks a failing check", !runPreCommit())
  writeFileSync(join(repo, "scripts/test.sh"), "#!/usr/bin/env bash\nexit 0\n")
  check("pre-commit passes a clean check", runPreCommit())
  execFileSync(
    "git",
    ["-c", "user.email=a@b", "-c", "user.name=a", "commit", "-q", "--allow-empty", "--no-verify", "-m", "chore: init"],
    { cwd: repo, stdio: "ignore" },
  )
  check("pre-commit refuses main once it has a commit", !runPreCommit())
  check("pre-commit allows main with ALLOW_MAIN=1", runPreCommit({ ALLOW_MAIN: "1" }))
  execFileSync("git", ["switch", "-q", "-c", "feat/x"], { cwd: repo, stdio: "ignore" })
  check("pre-commit passes on a feature branch", runPreCommit())

  const prose = ["Never log a password or a", "secret; rotate the token by hand."].join(" ")
  writeFileSync(join(repo, "notes.md"), `${prose}\n`)
  execFileSync("git", ["add", "notes.md"], { cwd: repo, stdio: "ignore" })
  check("pre-commit allows prose about secrets", runPreCommit())
  execFileSync("git", ["reset", "-q", "--", "notes.md"], { cwd: repo, stdio: "ignore" })
  rmSync(join(repo, "notes.md"))

  const valueSecret = ["api_key", "=", '"' + "abcdef123456" + '"'].join(" ")
  writeFileSync(join(repo, "config.env"), `${valueSecret}\n`)
  execFileSync("git", ["add", "config.env"], { cwd: repo, stdio: "ignore" })
  check("pre-commit refuses a value-shaped secret", !runPreCommit())
  execFileSync("git", ["reset", "-q", "--", "config.env"], { cwd: repo, stdio: "ignore" })
  rmSync(join(repo, "config.env"))

  const jsonSecret = '{"token":"' + "abcdef123456" + '"}'
  writeFileSync(join(repo, "secrets.json"), `${jsonSecret}\n`)
  execFileSync("git", ["add", "secrets.json"], { cwd: repo, stdio: "ignore" })
  check("pre-commit refuses a quoted JSON secret key", !runPreCommit())
  execFileSync("git", ["reset", "-q", "--", "secrets.json"], { cwd: repo, stdio: "ignore" })
  rmSync(join(repo, "secrets.json"))

  const knownSecret = ["key =", '"', "AKIA" + "IOSFODNN7EXAMPLE", '"'].join(" ")
  writeFileSync(join(repo, "known.env"), `${knownSecret}\n`)
  execFileSync("git", ["add", "known.env"], { cwd: repo, stdio: "ignore" })
  check("pre-commit refuses a known secret form", !runPreCommit())
  execFileSync("git", ["reset", "-q", "--", "known.env"], { cwd: repo, stdio: "ignore" })
  rmSync(join(repo, "known.env"))
} finally {
  rmSync(hookTemp, { recursive: true, force: true })
}

const planTemp = mkdtempSync(join(tmpdir(), "libra-plan-"))
try {
  execFileSync("git", ["init", "-q", "-b", "main"], { cwd: planTemp, stdio: "ignore" })
  mkdirSync(join(planTemp, "docs/specs"), { recursive: true })
  mkdirSync(join(planTemp, "docs/tasks"), { recursive: true })
  mkdirSync(join(planTemp, "src"), { recursive: true })
  writeFileSync(join(planTemp, "docs/specs/x.md"), "---\ntitle: x\n---\n# x\n")
  writeFileSync(join(planTemp, "docs/PROJECT.md"), "---\ntitle: x\n---\n# x\n")
  const projectDoc = "---\ntitle: x\n---\n# x\n"
  const taskPath = join(planTemp, "docs/tasks/x.md")
  const task = (text) => [{ path: taskPath, text }]
  const code = join(planTemp, "src/app.js")
  const openTask = "---\nspec: ../specs/x.md\n---\n# x\n\nStopped at: in progress\n"

  check("planned edit: no state file passes", isPlannedEdit({ root: planTemp, file: code, projectDoc: "", tasks: [] }))
  check("planned edit: no task blocks", !isPlannedEdit({ root: planTemp, file: code, projectDoc, tasks: [] }))
  check("planned edit: done task blocks", !isPlannedEdit({ root: planTemp, file: code, projectDoc, tasks: task("---\nspec: ../specs/x.md\n---\nStopped at: done 2026-12-01\n") }))
  check("planned edit: open task passes", isPlannedEdit({ root: planTemp, file: code, projectDoc, tasks: task(openTask) }))
  check("planned edit: missing spec blocks", !isPlannedEdit({ root: planTemp, file: code, projectDoc, tasks: task("---\nspec: ../specs/missing.md\n---\nStopped at: in progress\n") }))
  check("planned edit: docs pass", isPlannedEdit({ root: planTemp, file: join(planTemp, "docs/notes.md"), projectDoc, tasks: [] }))
  check("planned edit: checker copy passes", isPlannedEdit({ root: planTemp, file: join(planTemp, "scripts/check-docs.sh"), projectDoc, tasks: [] }))
  check("planned edit: marker passes", isPlannedEdit({ root: planTemp, file: code, projectDoc: `${projectDoc}${UNPLANNED_MARKER}\n`, tasks: [] }))

  check("state warning: code commit warns", stagedStateWarning({ command: "git commit -m x", projectDoc, staged: ["src/app.js"] }) !== "")
  check("state warning: PROJECT.md silences", stagedStateWarning({ command: "git commit -m x", projectDoc, staged: ["src/app.js", "docs/PROJECT.md"] }) === "")
  check("state warning: docs only silences", stagedStateWarning({ command: "git commit -m x", projectDoc, staged: ["docs/specs/x.md"] }) === "")
  check("state warning: marker silences", stagedStateWarning({ command: "git commit -m x", projectDoc: `${projectDoc}${STALE_MARKER}\n`, staged: ["src/app.js"] }) === "")
  check("state warning: non-commit silences", stagedStateWarning({ command: "git status", projectDoc, staged: ["src/app.js"] }) === "")
  check("state warning: a commit word in a log silences", stagedStateWarning({ command: "git log --grep commit", projectDoc, staged: ["src/app.js"] }) === "")
  check("planned edit: root docs pass", isPlannedEdit({ root: planTemp, file: join(planTemp, "AGENTS.md"), projectDoc, tasks: [] }))
  check("planned edit: githooks pass", isPlannedEdit({ root: planTemp, file: join(planTemp, ".githooks/commit-msg"), projectDoc, tasks: [] }))
  check("planned edit: package.json blocks", !isPlannedEdit({ root: planTemp, file: join(planTemp, "package.json"), projectDoc, tasks: [] }))
  const link = join(planTemp, "link")
  symlinkSync(planTemp, link)
  check("planned edit: a new directory under a symlink blocks", !isPlannedEdit({ root: planTemp, file: join(link, "src/new/deep/app.js"), projectDoc, tasks: [] }))
  const outsideSpec = join(planTemp, "..", `outside-${process.pid}.md`)
  writeFileSync(outsideSpec, "x")
  check("planned edit: a spec outside the repo blocks", !isPlannedEdit({ root: planTemp, file: code, projectDoc, tasks: task(`---\nspec: ${outsideSpec}\n---\nStopped at: in progress\n`) }))
  rmSync(outsideSpec, { force: true })
  mkdirSync(join(planTemp, "docs/specs/dir"))
  check("planned edit: a directory spec blocks", !isPlannedEdit({ root: planTemp, file: code, projectDoc, tasks: task("---\nspec: ../specs/dir\n---\nStopped at: in progress\n") }))
  check("planned edit: a dropped task blocks", !isPlannedEdit({ root: planTemp, file: code, projectDoc, tasks: task("---\nspec: ../specs/x.md\n---\nStopped at: dropped\n") }))
  check("planned edit: a not-started task passes", isPlannedEdit({ root: planTemp, file: code, projectDoc, tasks: task("---\nspec: ../specs/x.md\n---\nStopped at: not started\n") }))
  check("commitAll finds -am", commitAll("git commit -am x"))
  check("commitAll ignores -m", !commitAll("git commit -m x"))
  check("commitAll ignores a commit word in a log", !commitAll("git log --grep commit"))

  const editGuard = join(root, "hooks/guardrails/edit-guard.mjs")
  const runEditGuard = (tool = "Write", key = "file_path") => {
    try {
      execFileSync("node", [editGuard], {
        cwd: planTemp,
        encoding: "utf8",
        stdio: ["pipe", "pipe", "pipe"],
        input: JSON.stringify({ tool_name: tool, cwd: planTemp, tool_input: { [key]: "src/app.js" } }),
      })
      return true
    } catch {
      return false
    }
  }
  check("edit-guard hook blocks an unplanned write", !runEditGuard())
  check("edit-guard hook reads a lowercase tool and the path key", !runEditGuard("write", "path"))
  writeFileSync(taskPath, openTask)
  check("edit-guard hook passes an open task", runEditGuard())
  writeFileSync(join(planTemp, "docs/PROJECT.md"), `${projectDoc}${UNPLANNED_MARKER}\n`)
  rmSync(taskPath)
  check("edit-guard hook passes the marker", runEditGuard())

  writeFileSync(join(planTemp, "docs/PROJECT.md"), projectDoc)
  writeFileSync(join(planTemp, "src/app.js"), "export const x = 1\n")
  execFileSync("git", ["add", "src/app.js"], { cwd: planTemp, stdio: "ignore" })
  execFileSync("git", ["symbolic-ref", "refs/remotes/origin/HEAD", "refs/remotes/origin/main"], { cwd: planTemp, stdio: "ignore" })
  execFileSync("git", ["switch", "-q", "-c", "feat/x"], { cwd: planTemp, stdio: "ignore" })
  const gitGuard = join(root, "hooks/guardrails/git-guard.mjs")
  const runGitGuard = (command = "git commit -m x") =>
    execFileSync("node", [gitGuard], {
      cwd: planTemp,
      encoding: "utf8",
      stdio: ["pipe", "pipe", "pipe"],
      input: JSON.stringify({ cwd: planTemp, tool_input: { command } }),
    })
  check("git-guard warns at commit", runGitGuard().includes("docs/PROJECT.md is unchanged"))
  check("git-guard warning is JSON", JSON.parse(runGitGuard()).systemMessage.includes("docs/PROJECT.md is unchanged"))
  execFileSync("git", ["add", "docs/PROJECT.md"], { cwd: planTemp, stdio: "ignore" })
  check("git-guard is silent with PROJECT.md staged", runGitGuard() === "")
  execFileSync("git", ["reset", "-q"], { cwd: planTemp, stdio: "ignore" })
  execFileSync("git", ["add", "-A"], { cwd: planTemp, stdio: "ignore" })
  execFileSync("git", ["-c", "user.email=t@e", "-c", "user.name=T", "commit", "-qm", "init"], { cwd: planTemp, stdio: "ignore" })
  writeFileSync(join(planTemp, "src/app.js"), "export const x = 2\n")
  check("git-guard warns on commit -am", runGitGuard("git commit -am x").includes("docs/PROJECT.md is unchanged"))
  rmSync(join(planTemp, "src/app.js"))
  execFileSync("git", ["add", "-A"], { cwd: planTemp, stdio: "ignore" })
  check("git-guard warns on a staged deletion", runGitGuard().includes("docs/PROJECT.md is unchanged"))

  const blockRepo = join(planTemp, "block")
  mkdirSync(blockRepo)
  execFileSync("git", ["init", "-q", "-b", "main"], { cwd: blockRepo, stdio: "ignore" })
  let blockCode = 0
  let blockError = ""
  try {
    execFileSync("node", [gitGuard], {
      cwd: blockRepo,
      encoding: "utf8",
      stdio: ["pipe", "pipe", "pipe"],
      input: JSON.stringify({ cwd: blockRepo, tool_input: { command: "git commit -m x" } }),
    })
  } catch (error) {
    blockCode = error.status
    blockError = String(error.stderr ?? "")
  }
  check("git-guard blocks a direct commit", blockCode === 2 && blockError.includes("direct commit"), blockError)
} finally {
  rmSync(planTemp, { recursive: true, force: true })
}

const packed = JSON.parse(
  execFileSync("npm", ["pack", "--dry-run", "--json"], { cwd: root, encoding: "utf8", stdio: ["ignore", "pipe", "pipe"] }),
)
const files = new Set(Object.values(packed)[0].files.map((entry) => entry.path))
for (const skill of skills) check(`${skill.id}: packed`, files.has(`skills/${skill.id}/SKILL.md`))
for (const file of [
  "package.json",
  ".claude-plugin/plugin.json",
  ".claude-plugin/marketplace.json",
  "hooks/hooks.json",
  "hooks/guardrails/md-check.mjs",
  "hooks/guardrails/git-guard.mjs",
  "hooks/guardrails/edit-guard.mjs",
  "lib/skills.mjs",
  "lib/guardrails.mjs",
  "lib/groups.mjs",
  "adapters/opencode/index.ts",
  "adapters/pi/index.ts",
  "scripts/check-docs.sh",
  "skills/libra-git-workflow-and-versioning/templates/githooks/commit-msg",
  "skills/libra-git-workflow-and-versioning/templates/githooks/pre-commit",
  "skills/libra-git-workflow-and-versioning/templates/git.md",
  "skills/libra-ci-cd-and-automation/templates/workflow.yml",
]) {
  check(`packed ${file}`, files.has(file))
}

assert.equal(failed, 0, `${failed} plugin checks failed`)
console.log("plugin tests passed")
