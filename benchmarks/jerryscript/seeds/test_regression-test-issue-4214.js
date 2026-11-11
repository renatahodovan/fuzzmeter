var called = false; Promise.resolve('d').finally((v) => called = true);

function __checkAsync() {
    void (called);
}
