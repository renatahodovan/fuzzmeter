FROM parent_image

ARG CACHEBUST=0
RUN echo "CACHEBUST=${CACHEBUST}" >/dev/null

ENV FM_SOURCE_JSONCPP_REV=3347a4b86bb914cb565f0cbda19c06e109513300

RUN git clone https://github.com/open-source-parsers/jsoncpp $SRC/jsoncpp
RUN git -C "$SRC/jsoncpp" fetch --depth 1 origin "${FM_SOURCE_JSONCPP_REV}" && \
    git -C "$SRC/jsoncpp" checkout "${FM_SOURCE_JSONCPP_REV}"

WORKDIR $SRC/jsoncpp

COPY build.sh $SRC/
COPY json_raw.cpp $SRC/
COPY benchmark.yaml /benchmark.yaml
COPY grammarinator/ $SRC/grammarinator
COPY jsoncpp_seed_corpus.zip "${OUT}/jsoncpp_seed_corpus.zip"
