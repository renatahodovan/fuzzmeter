# syntax=docker/dockerfile:1.7
FROM parent_image

ARG CACHEBUST=0
RUN echo "CACHEBUST=${CACHEBUST}" >/dev/null

ENV FM_SOURCE_PCRE2_REV=13e1da98d8d30f54e96afa5829fe335c6115aa45

RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,target=/var/lib/apt,sharing=locked \
    apt-get update && \
    apt-get install -y --no-install-recommends \
        make \
        autoconf \
        automake \
        libtool \
        pkg-config \
        zip && \
    rm -rf /var/lib/apt/lists/*

RUN git clone --depth 1 --recursive https://github.com/PCRE2Project/pcre2 "${SRC}/pcre2"

RUN git -C "${SRC}/pcre2" fetch --depth 1 origin "${FM_SOURCE_PCRE2_REV}" && \
    git -C "${SRC}/pcre2" checkout "${FM_SOURCE_PCRE2_REV}" && \
    git -C "${SRC}/pcre2" submodule update --init --recursive

WORKDIR ${SRC}/pcre2

COPY build.sh "${SRC}/"
COPY benchmark.yaml /benchmark.yaml
COPY pattern.c "${SRC}/"
COPY grammarinator/ $SRC/grammarinator
