# syntax=docker/dockerfile:1.7
FROM parent_image

ENV FM_SOURCE_ATNWALK_GRAMMARS_REV=69802d3
# The Gramatron sources of AFL++ with its upstream fixes; afl-fuzz stays that of the parent image.
ENV FM_SOURCE_GRAMATRON_REV=b5aab68bade59e6dbb6c47f7bd343a2395478a30

ENV DEBIAN_FRONTEND=noninteractive

WORKDIR /work

RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,target=/var/lib/apt,sharing=locked \
    apt-get update && \
    apt-get install -y --no-install-recommends \
        git \
        python3-pip && \
    rm -rf /var/lib/apt/lists/*

# The Gramatron custom mutator of AFL++ at FM_SOURCE_GRAMATRON_REV, in the checkout of the parent
# image, whose headers it is built with, and with the fixes described in gramatron.patch.
COPY gramatron.patch /tmp/gramatron.patch
RUN git -C /afl fetch --depth 1 https://github.com/AFLplusplus/AFLplusplus "${FM_SOURCE_GRAMATRON_REV}" && \
    git -C /afl checkout FETCH_HEAD -- custom_mutators/gramatron && \
    git -C /afl apply /tmp/gramatron.patch && \
    cd /afl/custom_mutators/gramatron && \
    ./build_gramatron_mutator.sh

# Gramatron automata of the ATNwalk evaluation, used as native grammars.
RUN git clone https://github.com/atnwalk/grammars /atnwalk-grammars && \
    git -C /atnwalk-grammars checkout "${FM_SOURCE_ATNWALK_GRAMMARS_REV}"

RUN python3 -m pip install --break-system-packages grammarinator==26.1
