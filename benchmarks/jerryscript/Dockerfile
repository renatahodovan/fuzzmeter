# syntax=docker/dockerfile:1.7
FROM parent_image

ARG CACHEBUST=0
RUN echo "CACHEBUST=${CACHEBUST}" >/dev/null

ENV FM_SOURCE_JERRYSCRIPT_REV=b7069350c2e52e7dc721dfb75f067147bd79b39b

RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,target=/var/lib/apt,sharing=locked \
    apt-get update && \
    apt-get install -y --no-install-recommends zip && \
    rm -rf /var/lib/apt/lists/*

RUN git clone --depth 1 https://github.com/jerryscript-project/jerryscript "${SRC}/jerryscript"

RUN git -C "${SRC}/jerryscript" fetch --depth 1 origin "${FM_SOURCE_JERRYSCRIPT_REV}" && \
    git -C "${SRC}/jerryscript" checkout "${FM_SOURCE_JERRYSCRIPT_REV}"

COPY build.sh build.patch benchmark.yaml $SRC/
COPY benchmark.yaml /benchmark.yaml
COPY jerry_port_fatal_abort.c "${SRC}/jerryscript/jerry-main/"
# The seed corpus: seeds/ holds the tests of jerryscript that the fuzz target runs to the end once their calls of
# assert, print and gc are rewritten (see seeds/README.md).
COPY seeds/ "${SRC}/jerry_seeds/"
COPY grammarinator/ $SRC/grammarinator

WORKDIR ${SRC}/jerryscript

RUN git apply "${SRC}/build.patch"
