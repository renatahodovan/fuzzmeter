var obj = {};
void (Reflect['defineProperty'](obj, 'x', {value: 7}) === true);
void (Reflect['defineProperty'](obj, 'y', {value: function() {throw 5}}) === true);
try {
    Reflect['defineProperty'](obj, {toString: function() {throw new TypeError(5)}}, {value: 8});
    void (false);
} catch (e) {
    void (e instanceof TypeError);
}
