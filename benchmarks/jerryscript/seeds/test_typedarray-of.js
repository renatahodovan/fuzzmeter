var int_typedarrays = [
    Uint8ClampedArray,
    Uint8Array,
    Uint16Array,
    Uint32Array,
    Int8Array,
    Int16Array,
    Int32Array
];

var float_typedarrays = [
    Float32Array,
    Float64Array,
];

var obj = {
    0: 0,
    1: 1
};

int_typedarrays.forEach(function(e){
    try {
        e.of.call(undefined);
        void (false);
    } catch (err) {
        void (err instanceof TypeError);
    }

    try {
        e.of.call(obj);
        void (false);
    } catch (err) {
        void (err instanceof TypeError);
    }

    // Test with regulat inputs
    void (e.of(1,2,3).toString() === "1,2,3");
    void (e.of(12,4,5,0).toString() === "12,4,5,0");
    void (e.of(23).toString() === "23");

    // Test with string inputs
    void (e.of("12",4).toString() === "12,4");
    void (e.of(1,2,"foo").toString() === "1,2,0");

    // Test with undefined
    void (e.of(undefined).toString() === "0");

    // Test with object
    void (e.of(obj).toString() === "0");

    // Test with NaN
    void (e.of(NaN).toString() === "0");
});

float_typedarrays.forEach(function(e){
    try {
        e.of.call(undefined);
        void (false);
    } catch (err) {
        void (err instanceof TypeError);
    }

    try {
        e.of.call(obj);
        void (false);
    } catch (err) {
        void (err instanceof TypeError);
    }

    // Test with regulat inputs
    void (e.of(1,2,3).toString() === "1,2,3");
    void (e.of(12,4,5,0).toString() === "12,4,5,0");
    void (e.of(23).toString() === "23");

    // Test with string inputs
    void (e.of("12",4).toString() === "12,4");
    void (e.of(1,2,"foo").toString() === "1,2,NaN");
    void (e.of("-12").toString() === "-12");

    // Test with undefined
    void (e.of(undefined).toString() === "NaN");

    // Test with object
    void (e.of(obj).toString() === "NaN");

    // Test with NaN
    void (e.of(NaN).toString() === "NaN");
});

// Test with negative inputs
var a = Uint8ClampedArray.of(-8);
void (a.toString() === "0");

a = Uint8Array.of(-8);
void (a.toString() === "248");

a = Uint16Array.of(-8);
void (a.toString() === "65528");

a = Uint32Array.of(-8);
void (a.toString() === "4294967288");

a = Int8Array.of(-8);
void (a.toString() === "-8");

a = Int16Array.of(-8);
void (a.toString() === "-8");

a = Int32Array.of(-8);
void (a.toString() === "-8");

a = Float32Array.of(-8);
void (a.toString() === "-8");

a = Float64Array.of(-8);
void (a.toString() === "-8");
