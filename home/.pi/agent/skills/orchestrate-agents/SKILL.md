---
name: orchestrate-agents
description: Checklist for an orchestrator that starts and manages 2 or more coding agents in parallel on this Mac (worktrees, rex tabs, stacked PRs). Use before you start parallel agents, when you plan a multi-agent task, or when the machine runs out of memory during one. It covers the RAM budget, the heavy-command lock, briefs, watchers, reviews, device turns, pushes, and cleanup.
---

# Orchestrate agents in parallel

Your first duty is to keep the machine usable for the user. Speed comes second.
Agents that start with no resource rule can use all the RAM. Three full Jest runs at the same time are enough.
The rules for each agent are in `~/.pi/agent/AGENTS.md`. This skill is for the orchestrator.

## 1. Before you start agents

1. Write a plan first, and get the decisions of the user. Agents that work in parallel need one written contract.
   The contract names the shared ids, keys, file paths, and the order of the PRs.
2. Measure: `memory_pressure | tail -1` and `sysctl vm.swapusage`. Do not start agents below 50% free memory.
3. Find other load: `ps -axo rss,command | grep -E "jest|bazel|qemu|Simulator" | grep -v grep`.
4. Decide the number of agents from the RAM budget, not from the number of tasks.
   Budget: 1 GB for each idle agent, and one heavy slot of 6 GB that all agents share.
5. Examine disk space. Each worktree of a JavaScript app needs its own `node_modules`, which can be many GB.
6. Examine the cost. If the pi status line shows `extra usage`, each token costs money.
   Tell the user the number of agents and a cost estimate, and get a decision before you start.

## 2. Setup

1. Run `git fetch`. Start each branch from the remote trunk, not from the local checkout of the user.
2. Give each agent its own git worktree outside the repository folder. Never change the checkout of the user.
3. Make one status folder for the task, with one sub-folder for each agent.
4. Write one common brief and one brief for each agent. Each brief must have:
   - The files that the agent owns, and the files that it must not change.
   - Hard limits: no push, no PR, no `--no-verify`, no device without a turn, no other agents, no question to the user.
   - The resource rules: `heavy` for each heavy command, and `--maxWorkers` for Jest.
   - The status protocol: a `STATUS.md` file, marker files for each phase, and `BLOCKED.md` for a question.
5. Start each agent in its own rex tab, and save the window id and the block id:
   `rex window new NAME -c DIR --focus=false --json -- pi -a --model MODEL --thinking LEVEL --name NAME "Read BRIEF and do phase A."`
6. Send a later instruction with `rex send --submit -b BLOCK 'text'`.
7. If an agent process stops, start it again in the same folder with `pi --continue`. Its changes stay in the worktree.

## 3. Watchers

1. Start an event watcher as a background job. It prints one line for each new marker file, with `wake_on` for that line.
   A watcher wakes you no more than 10 times. Start it again with the list of the events that it already printed.
2. Start a memory watcher. It must wake you when free memory is below 25%.
3. A CI watcher must treat an empty answer of the GitHub API as "unknown". Do not read it as "no failure".
4. Do not report a result from a watcher before you verify it with a direct command.

## 4. Parallel work on a stack of PRs

1. Phase A: each agent starts on the trunk and does the parts that need no other PR.
2. The agent of the bottom PR publishes its contract early (names, props, ids). The others read it.
3. Phase B: each agent rebases onto its parent branch when that branch is ready, then completes its PR.
4. Give each PR a separate reviewer agent. It reads the diff and changes no file. Send its findings to the implementer.
5. Device checks: only one agent uses Metro and a device, or give each agent a different simulator and Metro port.
   Only one agent at a time uses the Android emulator. Use a turn folder: `mkdir` takes the turn, `rmdir` releases it.
6. Each change in a lower PR causes a rebase of each PR above it. Tell the agents the order, one at a time.

## 5. Before a push

1. Ask the user before the first push, unless the user already gave a rule for it.
2. Run the formatter of the repository on the changed files first.
   A pre-push hook can run the formatter. It blocks a push when the formatter changes a file.
3. Run the push through `heavy`, because the pre-push hook runs tests.
4. Write the PR description from the template of the repository. Open the PR as the user decided (draft or not).
5. Link PRs as a stack with `gh stack link PR1 PR2 ...`.

## 6. Facts about GitHub that cost time before

- After a squash merge of a lower PR, the GitHub stack feature rebases the other stack branches on the remote by itself.
  Do not merge the trunk and do not force-push then. Set the local branches equal to the remote branches.
- A gate workflow that a newer event cancels can show a failed check. Examine the newest run before you act.
- An E2E job on staging can fail for reasons outside the code. Read the failure screenshot and the view hierarchy first.
  Run the failed job again one time only after that.
- Each push starts a new review of the review bots. They can open new threads on the new code.

## 7. Review comments

1. List all threads with the GraphQL API (`reviewThreads`). Skip none. Group them by problem.
2. One commit for each problem, with tests. Then one reply on each thread, with the commit hash.
3. Verify the count: threads and replies must be equal.
4. Do not resolve a thread that a different person opened. Do not merge a PR. These are decisions of the user.

## 8. If memory runs out

1. Act first, then report. Find the load: `ps -axo pid,ppid,rss,etime,command | sort -k3 -nr | head -40`.
2. Stop only processes of your own agents. Stop the Jest parent processes first.
3. Jest workers stay alive as orphans. Find them by the worktree path and stop them with `kill -9`.
4. Do not stop a process of a different session. Tell the user about it.
5. Verify with `memory_pressure | tail -1`. Send the resource rules to each agent again.
6. Examine each agent tab. Start an agent again if its process stopped.
7. Tell the user the cause, what you stopped, what you did not stop, and the state now.

## 9. Reports to the user

- Report when an agent has a blocker, when the scope or the visible behaviour changes, and before a push.
- Report the cost when it changes by much, and each failure with its cause.
- Say what you verified and what you did not verify. Give file paths and links.

## 10. Cleanup when the work is complete

1. Copy the records that the user can need (status files, reviews, evidence) into the documentation folder of the task.
2. Close the agent tabs in rex.
3. Remove the worktrees with `git worktree remove`, then the local branches and their remote-tracking refs.
4. If the repository uses Bazel, remove the Bazel output bases of the worktrees. Each one has a `DO_NOT_BUILD_HERE` file with the worktree path.
5. Remove the status folder and the temporary files.
6. Verify: no process of the task runs, no simulator is in the booted state, and no background job runs.
7. Tell the user what you removed and what you kept.
