# syntax=docker/dockerfile:1.7
FROM parent_image

ARG CACHEBUST=0
RUN echo "CACHEBUST=${CACHEBUST}" >/dev/null

ENV FM_SOURCE_ZLIB_REV=767c4c947852e143f582c85f14cf573411df1b35

RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,target=/var/lib/apt,sharing=locked \
    apt-get update && \
    apt-get install -y --no-install-recommends make autoconf automake libtool && \
    rm -rf /var/lib/apt/lists/*

RUN git clone --depth 1 -b develop https://github.com/madler/zlib.git "${SRC}/zlib"

RUN git -C "${SRC}/zlib" fetch --depth 1 origin "${FM_SOURCE_ZLIB_REV}" && \
    git -C "${SRC}/zlib" checkout "${FM_SOURCE_ZLIB_REV}"

WORKDIR ${SRC}/zlib

COPY build.sh "${SRC}/"
COPY zlib_uncompress_fuzzer.cc "${SRC}/"
COPY benchmark.yaml /benchmark.yaml
