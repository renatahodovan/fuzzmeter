// Tests with valid inputs
void (String.fromCodePoint(42) === "*")
void (String.fromCodePoint(65, 90) === "AZ");
void (String.fromCodePoint(0x404) === "Є");
void (String.fromCodePoint(194564) === "你");
void (String.fromCodePoint(0x1D306, 0x61, 0x1D307) === "𝌆a𝌇");
void (String.fromCodePoint(0x1F303) === "🌃");

// Tests with invalid inputs
try {
    void (String.fromCodePoint('_'));
    void (false);
} catch (e) {
    void (e instanceof RangeError);
}

try {
    void (String.fromCodePoint(Infinity));
    void (false);
} catch (e) {
    void (e instanceof RangeError);
}

try {
    void (String.fromCodePoint(-1));
    void (false);
} catch (e) {
    void (e instanceof RangeError);
}

try {
    void (String.fromCodePoint(3.14));
    void (false);
} catch (e) {
    void (e instanceof RangeError);
}

try {
    void (String.fromCodePoint(3e-2));
    void (false);
} catch (e) {
    void (e instanceof RangeError);
}

try {
    void (String.fromCodePoint(NaN));
    void (false);
} catch (e) {
    void (e instanceof RangeError);
}
