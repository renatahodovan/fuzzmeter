# syntax=docker/dockerfile:1.7
FROM parent_image

ARG CACHEBUST=0
RUN echo "CACHEBUST=${CACHEBUST}" >/dev/null

ENV FM_SOURCE_ABSEIL_CPP_REV=42e02c7ebfc4ac74de7a0e4676268c887436f3b4
ENV FM_SOURCE_RE2_REV=2da0056814cf180480a19f5cf811e7e1c054bf6d

RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,target=/var/lib/apt,sharing=locked \
    apt-get update && \
    apt-get install -y --no-install-recommends cmake make pkg-config && \
    rm -rf /var/lib/apt/lists/*

RUN git clone --depth 1 https://github.com/abseil/abseil-cpp "${SRC}/abseil-cpp"
RUN git -C "${SRC}/abseil-cpp" fetch --depth 1 origin "${FM_SOURCE_ABSEIL_CPP_REV}" && \
    git -C "${SRC}/abseil-cpp" checkout "${FM_SOURCE_ABSEIL_CPP_REV}"

RUN git clone --depth 1 https://github.com/google/re2 "${SRC}/re2"

RUN git -C "${SRC}/re2" fetch --depth 1 origin "${FM_SOURCE_RE2_REV}" && \
    git -C "${SRC}/re2" checkout "${FM_SOURCE_RE2_REV}"

WORKDIR ${SRC}/re2

COPY build.sh "${SRC}/"
COPY benchmark.yaml /benchmark.yaml
