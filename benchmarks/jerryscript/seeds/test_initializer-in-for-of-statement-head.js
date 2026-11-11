function parse(txt) {
    try {
        eval(txt)
        void (false)
    } catch (e) {
        void (e instanceof SyntaxError)
    }
}

parse("for (var x = 1 of []) { }")
