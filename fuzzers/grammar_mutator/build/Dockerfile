# syntax=docker/dockerfile:1.7
FROM parent_image

ENV FM_SOURCE_GRAMMAR_MUTATOR_REV=6176166

ENV DEBIAN_FRONTEND=noninteractive
ENV GRAMMAR_MUTATOR_DIR=/grammar-mutator

WORKDIR /work

RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,target=/var/lib/apt,sharing=locked \
    apt-get update && \
    apt-get install -y --no-install-recommends \
        openjdk-17-jre-headless \
        git \
        python3-pip \
        uuid-dev && \
    rm -rf /var/lib/apt/lists/*

# Grammar-Mutator compiles a mutator per grammar at target build time; its ANTLR
# runtime is grammar independent and is built here once.
RUN git clone https://github.com/AFLplusplus/Grammar-Mutator "${GRAMMAR_MUTATOR_DIR}" && \
    git -C "${GRAMMAR_MUTATOR_DIR}" checkout "${FM_SOURCE_GRAMMAR_MUTATOR_REV}" && \
    wget -q -O /usr/local/lib/antlr-4.8-complete.jar https://www.antlr.org/download/antlr-4.8-complete.jar && \
    make -C "${GRAMMAR_MUTATOR_DIR}/third_party" -j"$(nproc)"

# Limits for the rules mutations and the trimming in RULES_MUTATION_STEPS and TRIMMING_STEPS, a fix
# of the memory use of the random recursive mutation, and no mutants longer than the max_size of
# AFL++, see grammar_mutator.patch.
COPY grammar_mutator.patch /tmp/grammar_mutator.patch
RUN git -C "${GRAMMAR_MUTATOR_DIR}" apply /tmp/grammar_mutator.patch

RUN python3 -m pip install --break-system-packages grammarinator==26.1

# The ANTLR tool generates the parsers of the seeds for the ANTLR Python runtime that comes with
# Grammarinator, and its version must be that of the runtime.
RUN wget -q -O /usr/local/lib/antlr-4.13.2-complete.jar https://www.antlr.org/download/antlr-4.13.2-complete.jar
