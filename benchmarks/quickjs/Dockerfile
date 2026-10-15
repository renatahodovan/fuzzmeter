# syntax=docker/dockerfile:1.7
FROM parent_image

ARG CACHEBUST=0
RUN echo "CACHEBUST=${CACHEBUST}" >/dev/null

ENV FM_SOURCE_QUICKJS_REV=84e723f1ace5e3823cef8149dd0f890fe74b77ce
ENV FM_SOURCE_QUICKJS_CORPUS_REV=e4a5f4b5e67d5f1303435417b81ff27ea6555623

RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,target=/var/lib/apt,sharing=locked \
    apt-get update && \
    apt-get install -y --no-install-recommends make zip && \
    rm -rf /var/lib/apt/lists/*

RUN git clone --depth 1 https://github.com/bellard/quickjs "${SRC}/quickjs"
RUN git -C "${SRC}/quickjs" fetch --depth 1 origin "${FM_SOURCE_QUICKJS_REV}" && \
    git -C "${SRC}/quickjs" checkout "${FM_SOURCE_QUICKJS_REV}"

RUN git clone --depth 1 https://github.com/renatahodovan/quickjs-corpus "${SRC}/quickjs-corpus"

RUN git -C "${SRC}/quickjs-corpus" fetch --depth 1 origin "${FM_SOURCE_QUICKJS_CORPUS_REV}" && \
    git -C "${SRC}/quickjs-corpus" checkout "${FM_SOURCE_QUICKJS_CORPUS_REV}"

WORKDIR ${SRC}/quickjs

COPY build.sh "${SRC}/"
COPY benchmark.yaml /benchmark.yaml
COPY grammarinator/ $SRC/grammarinator

RUN sed -i -e '/qjs\$(EXE) tests\/test_worker.js/d' Makefile
