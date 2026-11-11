var a = new Int32Array(256);
try {
    a.sort(function () {
        var o = new Proxy(this, {
            has: function () {},
            get: function () {
                a = true;
                return 30;
            }
        });
        var result = "";
        for (var p in o)
            result += o[p];
    });
    void (false);
} catch (e) {
    void (e instanceof TypeError);
}
