FROM parent_image

ARG CACHEBUST=0
RUN echo "CACHEBUST=${CACHEBUST}" >/dev/null

ENV FM_SOURCE_ZLIB_REV=da607da739fa6047df13e66a2af6b8bec7c2a498
ENV FM_SOURCE_LIBPNG_REV=33d015040f5dbc3d678413360ff9df35d152eefc

RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,target=/var/lib/apt,sharing=locked \
    apt-get update && \
    apt-get install -y make autoconf automake libtool zlib1g-dev

RUN git clone --depth 1 https://github.com/madler/zlib.git $SRC/zlip
RUN git -C "$SRC/zlip" fetch --depth 1 origin "${FM_SOURCE_ZLIB_REV}" && \
    git -C "$SRC/zlip" checkout "${FM_SOURCE_ZLIB_REV}"

RUN git clone -b master --depth 1 https://github.com/pnggroup/libpng.git $SRC/libpng
RUN git -C "$SRC/libpng" fetch --depth 1 origin "${FM_SOURCE_LIBPNG_REV}" && \
    git -C "$SRC/libpng" checkout "${FM_SOURCE_LIBPNG_REV}"

RUN cp $SRC/libpng/contrib/oss-fuzz/build.sh $SRC

COPY build.sh $SRC/

WORKDIR $SRC/libpng
