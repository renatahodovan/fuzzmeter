try {
    Object.prototype.__proto__ = new Proxy({}, {});
    void (false);
} catch (e) {
    void (e instanceof TypeError);
}

try {
    __proto__.__proto__ = new Proxy({}, {});
    void (false);
} catch (e) {
    void (e instanceof TypeError);
}
