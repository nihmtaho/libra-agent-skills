# Routing table

| Group | Skill | Entered via | Use when |
|---|---|---|---|
| Project management | libra-start | direct | you need to classify a request or pick a skill |
| Project management | libra-rewrite-request | direct | a long, messy or angry message must be rewritten and confirmed before work |
| Project management | libra-project-status | direct | returning to a project |
| Project management | libra-bootstrap-project | direct | there is no `docs/PROJECT.md` yet |
| Project management | libra-interview-me | direct | a feature request, app improvement or hunch starts; a request is vague, ambiguous, or names a problem but not the concrete change |
| Project management | libra-idea-refine | via interview | the interview left more than one direction |
| Project management | libra-constraint-driven-development | direct | the quality bar must be set or confirmed before a spec |
| Project management | libra-spec-driven-development | direct | the direction and the bar are set |
| Project management | libra-decide | direct | a real choice was made |
| Project management | libra-planning-and-task-breakdown | direct | a spec needs tasks |
| Project management | libra-ci-cd-and-automation | direct | the GitHub issues, PR or Actions habits or CI pipeline are undocumented |
| Build | libra-build | direct | a task is ready to implement |
| Build | libra-test-driven-development | via build | no failing test names the behaviour yet |
| Build | libra-incremental-implementation | via build | a task is too big or too risky to land whole |
| Build | libra-context-engineering | direct or build | the right context is missing |
| Build | libra-source-driven-development | via build | a framework or API fact is unproven |
| Build | libra-doubt-driven-development | via build | a claim no command can check |
| Build | libra-frontend-ui-engineering | via build | a component, layout, responsive or a11y change |
| Build | libra-api-and-interface-design | via build | an endpoint, response shape or error format changes |
| Build | libra-subagent-driven-development | via build | two tasks touch disjoint files |
| Build | libra-debugging-and-error-recovery | direct | something fails, or a performance target has no measured cause |
| Build | libra-failure-guardrails | via debugging-and-error-recovery | a fixed failure must not return |
| Review | libra-code-review-and-quality | build or direct | before claiming anything works, or reviewing the content of a diff |
| Review | libra-pr-review | direct | before merge, a verdict must come from a fresh session bound to the head sha |
| Review | libra-simplify-change | direct | code works but is too complex, or a bulk deletion is requested |
| Ship | libra-git-workflow-and-versioning | direct or build | the git policy is missing or unclear |
| Ship | libra-ship-and-release | direct | a verdict passed and the work should land, or a version is cut from the default branch |
| Documentation | libra-documentation-and-adrs | direct or build | docs may be stale, or a change needs a durable record |
| Documentation | libra-office-docs | direct | Word, Excel or PDF must be read |
| Safety | libra-handling-untrusted-content | direct | text came from outside this repo |

Within Build, `libra-build` runs three stages: enter the task and branch, cook
with the `via build` rows, then pass through `libra-code-review-and-quality`, a
fresh-session `libra-pr-review` and `libra-ship-and-release`. A `PASS` from the same
session is not a review.

## Beyond the set

These seven domains have no libra skill; install the upstream skill ad hoc when a project needs it:

- Security — `npx skills add addyosmani/agent-skills --skill security-and-hardening`
- Observability — `npx skills add addyosmani/agent-skills --skill observability-and-instrumentation`
- Performance audit or optimization — `npx skills add addyosmani/agent-skills --skill performance-optimization`
- Accessibility audit — `npx skills add addyosmani/agent-skills --skill accessibility-engineering`
- Browser testing — `npx skills add addyosmani/agent-skills --skill browser-testing-with-devtools`
- CI/CD depth (deploy, staged rollout, canary) — `npx skills add addyosmani/agent-skills --skill ci-cd-and-automation`
- Deprecation and migration — `npx skills add addyosmani/agent-skills --skill deprecation-and-migration`
