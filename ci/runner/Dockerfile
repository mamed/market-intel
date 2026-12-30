# Self-hosted CI runner for mamed/market-intel (disposable container).
# Policy: ~/.config/agent-policy/ci-runners.md
FROM ubuntu:26.04

ARG RUNNER_VERSION=2.338.2
ARG RUNNER_SHA256=baebf204307bac6193480852732f0aba2ae97b6c5597c244f4d5558390147c40
ARG TARGET_ARCH=x64

ENV RUNNER_HOME=/runner \
    DEBIAN_FRONTEND=noninteractive

# `make` is part of the image because the branch gate of the repository runs
# `make test` - the very command the local gate runs. Without it the gate
# step of the CI dies with "make: command not found" (exit 127).
RUN apt-get update && apt-get install -y --no-install-recommends \
        ca-certificates curl git gzip jq make tar unzip xz-utils \
        libicu78 libssl3t64 zlib1g libstdc++6 libgcc-s1 libunwind8 \
    && rm -rf /var/lib/apt/lists/*

RUN mkdir -p "${RUNNER_HOME}" \
    && curl -fsSL -o /tmp/actions-runner.tar.gz \
        "https://github.com/actions/runner/releases/download/v${RUNNER_VERSION}/actions-runner-linux-${TARGET_ARCH}-${RUNNER_VERSION}.tar.gz" \
    && echo "${RUNNER_SHA256}  /tmp/actions-runner.tar.gz" | sha256sum -c - \
    && tar xzf /tmp/actions-runner.tar.gz -C "${RUNNER_HOME}" \
    && chown -R ubuntu:ubuntu "${RUNNER_HOME}" \
    && rm -f /tmp/actions-runner.tar.gz

COPY --chown=ubuntu:ubuntu entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

ENV RUNNER_NAME=market-intel-ci-runner \
    RUNNER_LABELS=market-intel,linux,x64

USER ubuntu
WORKDIR /runner
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
