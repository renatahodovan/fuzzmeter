# syntax=docker/dockerfile:1.7
FROM parent_image

ENV FM_SOURCE_NAUTILUS_REV=1689565

# The fuzzer itself is built by the parent; Nautilus is only cloned for its grammars.
RUN git clone https://github.com/nautilus-fuzz/nautilus /nautilus && \
    git -C /nautilus checkout "${FM_SOURCE_NAUTILUS_REV}"

RUN python3 -m pip install --break-system-packages grammarinator==26.1

# The ANTLR tool generates the parsers of the seeds for the ANTLR Python runtime that comes with
# Grammarinator, and its version must be that of the runtime.
RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,target=/var/lib/apt,sharing=locked \
    apt-get update && \
    apt-get install -y --no-install-recommends openjdk-17-jre-headless && \
    rm -rf /var/lib/apt/lists/* && \
    curl -sSf -o /usr/local/lib/antlr-4.13.2-complete.jar https://www.antlr.org/download/antlr-4.13.2-complete.jar
