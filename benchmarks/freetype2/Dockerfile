# syntax=docker/dockerfile:1.7
FROM parent_image

ARG CACHEBUST=0
RUN echo "CACHEBUST=${CACHEBUST}" >/dev/null

ENV FM_SOURCE_TEXT_RENDERING_TESTS_REV=26cfb96d094befc3c8b08228577bf400b04b83a1
ENV FM_SOURCE_FREETYPE2_TESTING_REV=db8ae87fead2ede5487e242dd9f5a129ca5e9fd2

RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,target=/var/lib/apt,sharing=locked \
    apt-get update && \
    apt-get install -y --no-install-recommends \
        autoconf \
        cmake \
        libtool \
        pkg-config \
        make \
        ninja-build \
        python3-requests \
        python3-venv && \
    python3 -m venv /usr/local/freetype2-build-env && \
    /usr/local/freetype2-build-env/bin/pip install meson ninja && \
    ln -s /usr/local/freetype2-build-env/bin/meson /usr/local/bin/meson && \
    ln -s /usr/local/freetype2-build-env/bin/ninja /usr/local/bin/ninja && \
    rm -rf /var/lib/apt/lists/*

ENV PATH="/usr/local/freetype2-build-env/bin:${PATH}"

RUN mkdir -p "${SRC}/font-corpus"
ADD https://github.com/adobe-fonts/adobe-variable-font-prototype/releases/download/1.001/AdobeVFPrototype.otf ${SRC}/font-corpus/
RUN git clone --depth 1 https://github.com/unicode-org/text-rendering-tests.git "${SRC}/text-rendering-tests"
RUN git -C "${SRC}/text-rendering-tests" fetch --depth 1 origin "${FM_SOURCE_TEXT_RENDERING_TESTS_REV}" && \
    git -C "${SRC}/text-rendering-tests" checkout "${FM_SOURCE_TEXT_RENDERING_TESTS_REV}" && \
    cp "${SRC}/text-rendering-tests/fonts/"* "${SRC}/font-corpus/"

RUN git clone --depth 1 https://github.com/freetype/freetype2-testing.git "${SRC}/freetype2-testing"

RUN git -C "${SRC}/freetype2-testing" fetch --depth 1 origin "${FM_SOURCE_FREETYPE2_TESTING_REV}" && \
    git -C "${SRC}/freetype2-testing" checkout "${FM_SOURCE_FREETYPE2_TESTING_REV}"

WORKDIR ${SRC}/freetype2-testing

COPY build.sh "${SRC}/"
COPY benchmark.yaml /benchmark.yaml
