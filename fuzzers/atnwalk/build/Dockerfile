# syntax=docker/dockerfile:1.7
FROM parent_image

ENV FM_SOURCE_ATNWALK_REV=1bb3ec9
ENV FM_SOURCE_ATNWALK_GRAMMARS_REV=69802d3

ENV DEBIAN_FRONTEND=noninteractive
ENV ANTLR4=/opt/antlr-4.11.1-complete.jar

WORKDIR /work

RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,target=/var/lib/apt,sharing=locked \
    apt-get update && \
    apt-get install -y --no-install-recommends \
        openjdk-17-jre-headless \
        golang-go \
        git \
        python3-pip && \
    rm -rf /var/lib/apt/lists/*

# The ATNwalk server and decoder are generated per grammar at target build time; their
# Go dependencies and ANTLR are fetched here once.
RUN git clone https://github.com/atnwalk/atnwalk /atnwalk && \
    git -C /atnwalk checkout "${FM_SOURCE_ATNWALK_REV}" && \
    cd /atnwalk && go mod download && \
    wget -q -O "${ANTLR4}" https://www.antlr.org/download/antlr-4.11.1-complete.jar

# afl-fuzz of the parent image, rebuilt with the fix described in afl-fuzz.patch.
COPY afl-fuzz.patch /tmp/afl-fuzz.patch
RUN git -C /afl apply /tmp/afl-fuzz.patch && \
    cd /afl && \
    unset CFLAGS CXXFLAGS && \
    export CC=clang CXX=clang++ && \
    PYTHON_INCLUDE=/ make PERFORMANCE=1 afl-fuzz

# The ATNwalk custom mutator of the AFL++ checkout of the parent image.
RUN make -C /afl/custom_mutators/atnwalk

# ANTLR grammars of the ATNwalk evaluation, used as native grammars.
RUN git clone https://github.com/atnwalk/grammars /atnwalk-grammars && \
    git -C /atnwalk-grammars checkout "${FM_SOURCE_ATNWALK_GRAMMARS_REV}"

RUN python3 -m pip install --break-system-packages grammarinator==26.1
