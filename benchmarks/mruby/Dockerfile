# syntax=docker/dockerfile:1.7
FROM parent_image

ARG CACHEBUST=0
RUN echo "CACHEBUST=${CACHEBUST}" >/dev/null

ENV FM_SOURCE_MRUBY_REV=9b819a441e1222ba222012103cfeacd79d314f36

RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,target=/var/lib/apt,sharing=locked \
    apt-get update && \
    apt-get install -y --no-install-recommends \
        make \
        ruby \
        bison \
        zip && \
    rm -rf /var/lib/apt/lists/*

RUN git clone --depth 1 https://github.com/mruby/mruby "${SRC}/mruby"
RUN git -C "${SRC}/mruby" fetch --depth 1 origin "${FM_SOURCE_MRUBY_REV}" && \
    git -C "${SRC}/mruby" checkout "${FM_SOURCE_MRUBY_REV}"

# The seed corpus: seeds/ holds the tests and benchmarks of mruby, Rosetta Code programs and the fixtures of
# Prism that the mruby of the benchmark runs (or, for the fixtures, compiles).
COPY seeds/ "${SRC}/mruby_seeds/"

WORKDIR ${SRC}/mruby

COPY build.sh "${SRC}/"
COPY benchmark.yaml /benchmark.yaml
COPY grammarinator/ $SRC/grammarinator
