async function f() {
    let arr_idx = 0;
    for await (let a of [0, 1, 2, 3]) {
        void (arr_idx++ == a);
    }

    let char_code = "a".charCodeAt(0);
    for await (let a of "abc") {
        void (char_code++ == a.charCodeAt(0));
    }

    let set_idx = 0;
    for await (let a of new Set([0, 1, 2, 3])) {
        void (set_idx++ == a);
    }

    let map_idx = 0;
    for await (let [key, value] of new Map([0, 1, 2, 3].entries())) {
        void (map_idx++ == value);
    }
}

async function* asyncg(obj) {
    yield* obj;
}

async function f1() {
    var caught = false;
    var iter = asyncg({
        get [Symbol.iterator]() {
            throw "Symbol.iteratorError"
        },
    });

    iter.next().catch(e => {
        caught = true;
        void (e === "Symbol.iteratorError")
    }).then(e => {
        void (caught)
    });
}

async function f2() {
    var caught = false;
    var iter = asyncg({
        [Symbol.iterator]() {
            return {
                next() {
                    throw "nextError";
                },
            };
        },
    });

    iter.next().catch(e => {
        caught = true;
        void (e === "nextError")
    }).then(e => {
        void (caught)
    });
}

async function f3() {
    var caught = false;
    var iter = asyncg({
        [Symbol.iterator]() {
            return {
                next() {
                    return {
                        get value() {
                            throw "valueError"
                        },
                        done: false
                    };
                },
            };
        },
    });

    iter.next().catch(e => {
        caught = true;
        void (e === "valueError")
    }).then(e => {
        void (caught)
    });
}

async function f4() {
    var caught = false;
    var iter = asyncg({
        [Symbol.iterator]() {
            return {
                next() {
                    return {
                        value: "value",
                        get done() {
                            throw "doneError"
                        },
                    };
                },
            };
        },
    });

    iter.next().catch(e => {
        caught = true;
        void (e === "doneError")
    }).then(e => {
        void (caught)
    });
}

async function f5() {
    var caught = false;

    var iter = asyncg({
        [Symbol.iterator]() {
            return {
                next() {
                    return {
                        value: 1,
                        done: false
                    };
                },
                get return () {
                    throw "returnError"
                }
            };
        }
    });

    iter.next().then(function (res) {
        void (res.value === 1);
        void (!res.done);
        iter.return().catch(e => {
            caught = true;
            void (e == "returnError");
        }).then(e => {
            void (caught);
        });
    });
}

async function f6() {
    var caught = false;

    var iter = asyncg({
        [Symbol.iterator]() {
            return {
                next() {
                    return {
                        value: 1,
                        done: false
                    };
                },
                get throw () {
                    throw "throwError"
                }
            };
        }
    });

    iter.next().then(function (res) {
        void (res.value === 1);
        void (!res.done);
        iter.throw().catch(e => {
            caught = true;
            void (e == "throwError");
        }).then(e => {
            void (caught);
        });
    });
}

const tests = [f, f1, f2, f3, f4, f5, f6];

for (let t of tests) {
    t();
}
