import { isAbsolute, resolve } from "node:path"
import { readFileSync } from "node:fs"
import {
  isPlannedEdit,
  readProjectDoc,
  readTasks,
  repoRoot,
  unplannedEditMessage,
} from "../../lib/guardrails.mjs"

const input = JSON.parse(readFileSync(0, "utf8"))
const tool = input?.tool_name ?? input?.tool ?? ""
if (!/^(write|edit)$/i.test(tool)) process.exit(0)

const payload = input?.tool_input ?? input?.input ?? {}
const file = payload.file_path ?? payload.path
if (typeof file !== "string" || !file) process.exit(0)

const cwd = input?.cwd ?? process.cwd()
const root = repoRoot(cwd)
if (!root) process.exit(0)

const full = isAbsolute(file) ? file : resolve(cwd, file)
if (isPlannedEdit({ root, file: full, projectDoc: readProjectDoc(root), tasks: readTasks(root) })) process.exit(0)

process.stderr.write(`${unplannedEditMessage()}\n`)
process.exit(2)
