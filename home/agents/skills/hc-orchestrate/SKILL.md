---
name: hc-orchestrate
description: Orchestrate persistent Claude Code worker agents in visible Herdr terminals through the hc (herdr-core) CLI. Use by default for non-trivial repository tasks inside Herdr (HC_TERMINAL_ID is set) that benefit from delegation, parallel investigation, implementation, testing, review, or independent validation, and whenever the user asks for multiple agents, fan-out, peer review, or to spawn or herd agents. Do not use outside Herdr, or from a worker unless nested delegation is explicitly requested.
---

# hc Orchestration

Stay in your own terminal as coordinator. Workers are real Claude Code sessions
in their own Herdr terminals. The user can see them, attach to them, and take
over. Prefer this to hidden subagents when inside Herdr.

## Establish role

- Require `HC_TERMINAL_ID` to be set. If it is not, you are not in Herdr. Stop.
- If your prompt says you are an hc worker, do the bounded assignment, write
  the report, and stop. Do not spawn workers unless the assignment says you may.
- For a non-trivial task, normally delegate at least one independent scope.
  Skip fan-out when the work is trivial, serial, or cheaper to do than to
  specify and verify.

## Design the fleet

Split by independent outcome, not by file count. Every worker prompt states:

- that it is an hc worker and must not spawn agents;
- the exact objective and the bounded file or subsystem scope;
- whether it may edit or must stay read-only;
- required checks and evidence;
- the report path to write when done, then stop;
- to avoid unrelated changes.

Placement:

- Same checkout: read-only research, review, or edits that cannot conflict.
- Worktree: any parallel edit that could conflict. Create it yourself with
  `git worktree add`, then pass `--cwd`. Ask the worker to commit and report
  the hash.
- Other repo: pass that repo as `--cwd`.

## Run the fleet

```sh
RUN=$(mktemp -d -t hc-run)            # one report file per worker lives here

hc run --bg --name api-review --cwd "$PWD" claude \
  "You are an hc worker. Do not spawn agents. <task>. Read-only. \
Write your report to $RUN/api-review.md, then stop."

hc wait --children all --timeout 900  # blocks; never sleep or poll
cat "$RUN"/*.md
```

- `--name`: unique, 1-32 chars of `a-z 0-9 - _`. Use it as the address after.
- `hc wait --children all` ends when no child is working. Use `any` to react
  to the first one. A timeout is only a check-in; the workers keep running.
- Check each child's `status` in the wait output. `blocked` means it wants
  input. Look with `hc read <name> --lines 80`. Answer with
  `hc send <name> "<text>"` only when the answer is clearly authorized,
  otherwise ask the user.
- Follow-up turn: `hc send <name> "<text>" --wait`.
- Stuck worker: `hc interrupt <name>`.
- No report file: fall back to `hc read <name> --lines 200`.
- Workers die when the coordinator's program ends. Pass `--outlive-parent`
  only when the user wants them to survive.
- Flags uncertain: `hc <command> --help`. It is short.

## Preserve chats

Report done ends the turn, not the chat. Leave workers alive so the user can
inspect them or `hc attach <name>`. Tell the user the names.

Do not `hc kill` or `hc rm` workers unless the user asks or they are clearly
disposable. Report any worktrees you left behind.

## Synthesize

Worker output is evidence, not truth. Verify claims against the repository,
resolve disagreements, and run your own final checks. Present one result:
what was integrated, which checks passed, and which terminals or worktrees
remain.
