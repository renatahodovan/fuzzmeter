var str = "A🌃B\uD800";
var obj = {};

// Test with normal inputs
void (str.codePointAt(0) === 65);
void (str.codePointAt(1) === 127747);
void (str.codePointAt(2) === 57091);
void (str.codePointAt(3) === 66);
void (str.codePointAt(4) === 55296);

// Test with string
void (str.codePointAt("a") === 65);
void (str.codePointAt("B") === 65);

// Test with object
void (str.codePointAt(obj) === 65);

// Test with NaN
void (str.codePointAt(NaN) === 65);

// Test when the input >= length
void (str.codePointAt(5) === undefined);
void (str.codePointAt(10) === undefined);

// Test witn negative
void (str.codePointAt(-1) === undefined);
void (str.codePointAt(-5) === undefined);
void (str.codePointAt(-0) === 65);

// Test with undefined and +/- Infinity
void (str.codePointAt(undefined) === 65);
void (str.codePointAt(Infinity) === undefined);
void (str.codePointAt(-Infinity) === undefined);

// Test with boolean
void (str.codePointAt(true) === 127747);
void (str.codePointAt(false) === 65);

// Test when input > UINT32_MAX
void (str.codePointAt(4294967299) === undefined);
