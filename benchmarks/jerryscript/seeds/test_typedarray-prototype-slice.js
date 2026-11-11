var typedarrays = [
    new Uint8ClampedArray([0, 1, 2, 3, 4, 5]),
    new Uint8Array([0, 1, 2, 3, 4, 5]),
    new Uint16Array([0, 1, 2, 3, 4, 5]),
    new Uint32Array([0, 1, 2, 3, 4, 5]),
    new Float32Array([0, 1, 2, 3, 4, 5]),
    new Float64Array([0, 1, 2, 3, 4, 5]),
    new Int8Array([0, 1, 2, 3, 4, 5]),
    new Int16Array([0, 1, 2, 3, 4, 5]),
    new Int32Array([0, 1, 2, 3, 4, 5])
  ];

typedarrays.forEach(function(e){
    try {
        e.prototype.slice.call (undefined);
        void (false);
    } catch (err) {
        void (err instanceof TypeError);
    }

    // Test with normal inputs
    void (e.slice(1, 3).toString() === "1,2");
    void (e.slice(2, 5).toString() === "2,3,4");
    void (e.slice(0, 6).toString() === "0,1,2,3,4,5");

    // Test witn negative inputs
    void (e.slice(-2, 5).toString() === "4");
    void (e.slice(0, -3).toString() === "0,1,2");
    void (e.slice(-1, -4).toString() === "");

    // Test with bigger inputs then length
    void (e.slice(7, 1).toString() === "");
    void (e.slice(2, 9).toString() === "2,3,4,5");

    // Test with undefined
    void (e.slice(undefined, 4).toString() === "0,1,2,3");
    void (e.slice(0, undefined).toString() === "0,1,2,3,4,5");
    void (e.slice(undefined, undefined).toString() === "0,1,2,3,4,5");

    // Test with NaN and +/-Infinity
    void (e.slice(NaN, 3).toString() === "0,1,2");
    void (e.slice(2, Infinity).toString() === "2,3,4,5");
    void (e.slice(-Infinity, Infinity).toString() === "0,1,2,3,4,5");

    // Test with default inputs
    void (e.slice().toString() === "0,1,2,3,4,5");
    void (e.slice(4).toString() === "4,5");
});
