try {
    eval("do { \
        return null; \
        } while (false);");
    void (false);
} catch (e) {
    void (e instanceof SyntaxError);
}
