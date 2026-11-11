function parse(txt) {
    try {
        eval(txt)
        void (false)
    } catch (e) {
        void (e instanceof SyntaxError)
    }
}

parse("if (true) function* g() {  }")
parse("if (false) ; else function* g() {  }")
