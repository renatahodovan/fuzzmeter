# syntax=docker/dockerfile:1.7
FROM parent_image

ARG CACHEBUST=0
RUN echo "CACHEBUST=${CACHEBUST}" >/dev/null

ENV FM_SOURCE_LIBXML2_REV=c43dc98d27ac315a48d93dbd399c6c22cf7125b1

RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,target=/var/lib/apt,sharing=locked \
    apt-get update && \
    apt-get install -y --no-install-recommends \
        make \
        autoconf \
        libtool \
        pkg-config \
        zlib1g-dev \
        liblzma-dev \
        zip && \
    rm -rf /var/lib/apt/lists/*

RUN git clone --depth 1 https://github.com/GNOME/libxml2.git "${SRC}/libxml2"

RUN git -C "${SRC}/libxml2" fetch --depth 1 origin "${FM_SOURCE_LIBXML2_REV}" && \
    git -C "${SRC}/libxml2" checkout "${FM_SOURCE_LIBXML2_REV}"

WORKDIR ${SRC}/libxml2

COPY build.sh "${SRC}/"
COPY benchmark.yaml /benchmark.yaml
COPY xml_plain.c "${SRC}/"
COPY grammarinator/ $SRC/grammarinator
