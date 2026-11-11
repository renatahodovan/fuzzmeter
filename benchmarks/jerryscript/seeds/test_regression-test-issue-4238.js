try {
    eval(" \
    class foo { \
        constructor() { \
            function bar() {} \
        } \
    ")
} catch (e) {
    void (e instanceof SyntaxError)
}
