# The gate of this repository — the same one the CI runs.
# Policy: ~/.config/agent-policy/git-workflow.md
#
# The branch gate of the repository is a syntax gate: every tracked Python
# source under agents/ and scripts/ has to compile. `make test` runs the same
# check locally, so the merge of a branch is gated by the very command the CI
# runs and not by "no test runner detected".

PYTHON ?= python3

.PHONY: test

test:
	@if ! $(PYTHON) -m compileall -q agents scripts; then \
		echo "::error::Syntax error in agents/ or scripts/ - branch gate failed." >&2; \
		exit 1; \
	fi; \
	echo "All Python files under agents/ and scripts/ compiled cleanly."
