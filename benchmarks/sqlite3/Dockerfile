FROM parent_image

ARG CACHEBUST=0
RUN echo "CACHEBUST=${CACHEBUST}" >/dev/null

ENV FM_SOURCE_SQLITE3_REV=a0f9daf75b2fc0b230e9d2b79eab9e495a911f39d7427eb5ec09f5414d8703b7

RUN apt-get update && apt-get install -y make autoconf automake libtool curl tcl zlib1g-dev tcl-dev

# Build the selected Fossil check-in.
RUN mkdir $SRC/sqlite3 && \
    cd $SRC/sqlite3 && \
    curl "https://www.sqlite.org/src/tarball?uuid=${FM_SOURCE_SQLITE3_REV}" -o sqlite3.tar.gz && \
    tar xzf sqlite3.tar.gz

WORKDIR $SRC/sqlite3

COPY build.sh $SRC/
COPY benchmark.yaml /benchmark.yaml
COPY grammarinator/ $SRC/grammarinator
COPY sqlite_seed_corpus.zip $OUT/sqlite_seed_corpus.zip
