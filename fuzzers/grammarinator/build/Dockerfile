# syntax=docker/dockerfile:1.7
FROM parent_image

ENV DEBIAN_FRONTEND=noninteractive
ENV GRAMMARINATOR_DIR=/grammarinator
ENV FM_SOURCE_GRAMMARINATOR_REV=a6a75d576d97fb1462b84e4469f3fbeb439184a7
ARG FM_LOCAL_REPO=0

WORKDIR /work

RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,target=/var/lib/apt,sharing=locked \
    apt-get update && \
    apt-get install -y --no-install-recommends \
        openjdk-17-jre-headless \
        git \
        python3-pip && \
    rm -rf /var/lib/apt/lists/*

RUN --mount=type=bind,source=.,target=/src,readonly \
    if [ "${FM_LOCAL_REPO}" = "1" ]; then \
        cp -a /src/. "${GRAMMARINATOR_DIR}"; \
    else \
        git clone https://github.com/renatahodovan/grammarinator.git "${GRAMMARINATOR_DIR}" && \
        git -C "${GRAMMARINATOR_DIR}" checkout "${FM_SOURCE_GRAMMARINATOR_REV}"; \
    fi

RUN python3 -m pip install --break-system-packages "${GRAMMARINATOR_DIR}" && \
    python3 -m pip install --break-system-packages -r ${GRAMMARINATOR_DIR}/grammarinator-cxx/dev/requirements.txt && \
    conan profile detect && echo "OK"
