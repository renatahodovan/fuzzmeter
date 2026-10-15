# syntax=docker/dockerfile:1.7
FROM parent_image

ARG CACHEBUST=0
RUN echo "CACHEBUST=${CACHEBUST}" >/dev/null

ENV FM_SOURCE_CURL_REV=e52fe248d3678b3c5fcfe76a05df376fd0602368
ENV FM_SOURCE_CURL_FUZZER_REV=9cd3350604b5386a6f18d3be7fb5aa46f1095044

RUN git clone --depth 1 https://github.com/curl/curl.git "${SRC}/curl"
RUN git -C "${SRC}/curl" fetch --depth 1 origin "${FM_SOURCE_CURL_REV}" && \
    git -C "${SRC}/curl" checkout "${FM_SOURCE_CURL_REV}"

RUN git clone --depth 1 https://github.com/curl/curl-fuzzer.git "${SRC}/curl_fuzzer"

# Use curl-fuzzer's scripts to install and refresh its dependency stack.
RUN git -C "${SRC}/curl_fuzzer" fetch --depth 1 origin "${FM_SOURCE_CURL_FUZZER_REV}" && \
    git -C "${SRC}/curl_fuzzer" checkout "${FM_SOURCE_CURL_FUZZER_REV}"

RUN "${SRC}/curl_fuzzer/scripts/ossfuzzdeps.sh"

WORKDIR ${SRC}/curl_fuzzer

COPY build.sh "${SRC}/"
COPY benchmark.yaml /benchmark.yaml
