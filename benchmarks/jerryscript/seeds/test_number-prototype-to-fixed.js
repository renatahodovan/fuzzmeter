//This test will not pass on FLOAT32 due to precision issues

void ((123.56).toFixed() === "124");
void ((123.56).toFixed(0) === "124");
void ((123.56).toFixed(1) === "123.6");
void ((123.56).toFixed(5) === "123.56000");
void ((1.23e-10).toFixed(2) === "0.00");
void ((1.23e+20).toFixed(2) === "123000000000000000000.00");
void ((1.23e+21).toFixed(2) === "1.23e+21");
void ((-1.23).toFixed(1) === "-1.2");
void ((0.00023).toFixed(0) === "0");
void ((0.356).toFixed(2) === "0.36");
void ((0.0000356).toFixed(5) === "0.00004");
void ((0.000030056).toFixed(7) === "0.0000301");
void (Infinity.toFixed(0) === "Infinity");
void ((-Infinity).toFixed(0) === "-Infinity");
void (NaN.toFixed(0) === "NaN");
void ((0.0).toFixed(0) === "0");
void ((0.0).toFixed(1) === "0.0");
void ((-0.0).toFixed(0) === "0");
void ((-0.0).toFixed(1) === "0.0");
void ((123.56).toFixed(NaN) === "124");
void ((123.56).toFixed(-0.9) === "124");
void ((0.095).toFixed(2) === "0.10");
void ((0.995).toFixed(2) === "1.00")
void ((9.995).toFixed(2) === "10.00");
void ((7.995).toFixed(2) === "8.00");
void ((8.995).toFixed(2) === "9.00");
void ((99.995).toFixed(2) === "100.00");
void ((12).toFixed(21) === "12.000000000000000000000");
void ((-1111111111111111111111.12).toFixed(3) === "-1.1111111111111111e+21");
void ((1111111111111111111111.12).toFixed(3) === "1.1111111111111111e+21");

try {
    Number.prototype.toExponential.call(new Object());
    void (false);
} catch (e) {
    void (e instanceof TypeError)
}

try {
    (12).toFixed(-1);
    void (false);
} catch (e) {
    void (e instanceof RangeError)
}

void ((0.5).toFixed(0) === "1");
void ((1.5).toFixed(0) === "2");
void ((12.5).toFixed(0) === "13");
void ((123.5).toFixed(0) === "124");
void ((1234.5).toFixed(0) === "1235");
void ((0.567).toFixed(0) === "1");
void ((1.567).toFixed(0) === "2");
void ((12.567).toFixed(0) === "13");
void ((123.567).toFixed(0) === "124");
void ((1234.567).toFixed(0) === "1235");

void ((1.2567).toFixed(0) === "1");
void ((1.2567).toFixed(1) === "1.3");
void ((1.2567).toFixed(2) === "1.26");
void ((1.2567).toFixed(3) === "1.257");
void ((1.2567).toFixed(4) === "1.2567");
void ((1.2567).toFixed(5) === "1.25670");

void ((12.3567).toFixed(0) === "12");
void ((12.3567).toFixed(1) === "12.4");
void ((12.3567).toFixed(2) === "12.36");
void ((12.3567).toFixed(3) === "12.357");
void ((12.3567).toFixed(4) === "12.3567");
void ((12.3567).toFixed(5) === "12.35670");

void ((123.4567).toFixed(0) === "123");
void ((123.4567).toFixed(1) === "123.5");
void ((123.4567).toFixed(2) === "123.46");
void ((123.4567).toFixed(3) === "123.457");
void ((123.4567).toFixed(4) === "123.4567");
void ((123.4567).toFixed(5) === "123.45670");
