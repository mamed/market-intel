# >>> agent-policy:ci-runners >>>
# CI runner policy — applies to this repository.

# Self-hosted CI runner policy — applies to every repo on this machine

**Canonical policy: `~/.config/agent-policy/ci-runners.md`** and skill
`self-hosted-ci-runner`.

1. **Never use GitHub-hosted runners** (`ubuntu-latest`, `ubuntu-22.04`,
   `ubuntu-24.04`, `macos-latest`, `windows-latest`) — including inside
   `strategy.matrix` or `workflow_dispatch` inputs. Private repos hit the
   account spending limit before jobs start.
2. **Every new repo on this devbox MUST use local runners from day one.**
   Before pushing any `.github/workflows/*.yml`, scaffold `<repo>/ci/runner/`,
   set `runs-on: [self-hosted, Linux, X64, <repo-label>]` on every job, register
   once (`CI_RUNNER_REGISTER_ONLY=1`), start it, and confirm it is `online`.
   (Use `network_mode: bridge` to avoid exhausting Docker address pools.)
3. Runners run **only in disposable Docker containers** under `<repo>/ci/runner/`
   (one runner + explicit compose `name:` + named registration volume per repo).
   No systemd unit, no `~/.cache/actions-runner`, no host runner process.
4. Register once with `CI_RUNNER_REGISTER_ONLY=1` so the one-off container exits.
5. For `docker:28-dind`, use `entrypoint: ["dockerd"]` with `--tls=false`,
   `--host=tcp://127.0.0.1:2375`, and `--host=unix:///var/run/docker.sock` (avoids
   the `DOCKER_TLS_CERTDIR=""` port-2375 double-bind). Publish zero host ports.
6. Never report CI as "blocked by spending limit" (or cite an older green run)
   without first checking `gh api repos/<owner>/<repo>/actions/runners`,
   `docker ps -a --filter name=runner`, `grep -rn "runs-on:" .github/workflows/`,
   and `gh run view <id> --log-failed`.
7. **Common self-hosted traps** (full playbook in `~/.config/agent-policy/ci-runners.md`):
   bake CLI tools & put `/home/ubuntu/.local/bin` on `PATH` (no `sudo`); install
   `libsqlite3-0` for `mypy`; share workspace/`/tmp` (`1777`) volumes with `dind`
   and clean `/tmp` artifacts between runs; no `+`/`*` in Actions expressions;
   wait ~30–60s after recreate for session reconnect; confirm non-zero test counts
   in CI logs (never trust silent exit 0).
7. On any CI failure, follow `~/.config/agent-policy/ci-playbook.md` (check
   runner logs, `libsqlite3-0`, `PATH`/baked-in tools, DinD bind mounts,
   `/tmp` leftovers, Actions expression syntax, non-zero test counts) and wait
   for a real green self-hosted run on every job before moving on.
# <<< agent-policy:ci-runners <<<
