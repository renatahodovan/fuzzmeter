# syntax=docker/dockerfile:1.7
FROM parent_image

ARG CACHEBUST=0
RUN echo "CACHEBUST=${CACHEBUST}" >/dev/null

ENV FM_SOURCE_JERRYSCRIPT_REV=b7069350c2e52e7dc721dfb75f067147bd79b39b

RUN git clone --depth 1 https://github.com/jerryscript-project/jerryscript "${SRC}/jerryscript"

RUN git -C "${SRC}/jerryscript" fetch --depth 1 origin "${FM_SOURCE_JERRYSCRIPT_REV}" && \
    git -C "${SRC}/jerryscript" checkout "${FM_SOURCE_JERRYSCRIPT_REV}"

COPY build.sh build.patch benchmark.yaml $SRC/
COPY benchmark.yaml /benchmark.yaml
COPY jerry_port_fatal_abort.c "${SRC}/jerryscript/jerry-main/"
COPY jerry_seed_corpus.zip "${OUT}/jerry_seed_corpus.zip"
COPY grammarinator/ $SRC/grammarinator

WORKDIR ${SRC}/jerryscript

RUN git apply "${SRC}/build.patch"
