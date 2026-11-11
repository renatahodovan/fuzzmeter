try {
    eval(`async((a))`);
    void (false);
}
catch (e) {
    void (e instanceof ReferenceError);
}

try {
    eval(`async(async((async((a)))))`);
    void (false);
}
catch (e) {
    void (e instanceof ReferenceError);
}

try {
    eval(`async((a)`);
    void (false);
}
catch (e) {
    void (e instanceof SyntaxError);
}

try {
    eval(`async((a)))`);
    void (false);
}
catch (e) {
    void (e instanceof SyntaxError);
}
