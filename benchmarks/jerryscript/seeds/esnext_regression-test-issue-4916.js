try {
    eval(`var a = { get {(param)} }`);
    void (false);
}
catch (e) {
    void (e instanceof SyntaxError);
}
