# Machine rules for each agent

The user works on this machine, and more than one agent session can run at one time.
Three full Jest runs at the same time can use all the memory. These rules prevent that.
To get the machine size, run `sysctl -n hw.ncpu` (CPU cores) and `sysctl -n hw.memsize` (RAM in bytes).

## Heavy commands

A heavy command uses many CPU cores or many GB of RAM. Run each heavy command through `heavy`:

```sh
heavy npx jest --maxWorkers=35%
heavy yarn lint
heavy git push
```

`heavy` is in `~/.local/bin`. It waits for one lock for the whole machine (`/tmp/heavy.lock`), then it runs the command.
Start a `heavy` command as a background job, and continue with other work while it waits.

Heavy commands are:

- A full test run of a project (Jest, Vitest, pytest with many workers, `bazel test`).
- A type check or a lint of a full project (`tsc`, `yarn lint`, `knip`).
- A build: `bazel`, Gradle, `xcodebuild`, a Docker build.
- `git push` in a repository that has a pre-push hook with tests.

## Tests

1. Never start Jest without `--maxWorkers`. The default is one worker for each CPU core but one.
2. For a few test files, use `--maxWorkers=2`. This does not need `heavy`.
3. For a full run, use `heavy` and `--maxWorkers=35%`. This is about one third of the CPU cores.
4. Run the changed test files while you work. Do a full run one time before you report the work as complete.
5. A test that fails with a timeout while the machine has high load is not a result. Run it again through `heavy`.

## Devices and servers

1. Only one agent at a time uses Metro, an iOS simulator, or an Android emulator.
2. Examine free memory first: `memory_pressure | tail -1`. Do not start a device below 40% free memory.
3. Stop Metro, the simulator, and the emulator when your device work is complete.

## Other rules

- Run `yarn install` with `--mutex network` when a different install can run at the same time.
- Stop only the processes that you started. Tell the user about a heavy process of a different session.
- Before you start more than one agent in parallel, load the `orchestrate-agents` skill.
