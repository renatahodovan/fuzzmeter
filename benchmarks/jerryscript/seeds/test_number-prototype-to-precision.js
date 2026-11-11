//This test will not pass on FLOAT32 due to precision issues

void ((123.56).toPrecision() === "123.56");
void ((123.56).toPrecision(1) === "1e+2");
void ((123.56).toPrecision(2) === "1.2e+2");
void ((123.56).toPrecision(6) === "123.560");
void ((-1.23).toPrecision(1) === "-1");
void ((0.00023).toPrecision(1) === "0.0002");
void ((0.356).toPrecision(2) === "0.36");
void ((0.0000356).toPrecision(5) === "0.000035600");
void ((0.000030056).toPrecision(4) === "0.00003006");
void (Infinity.toPrecision(1) === "Infinity");
void ((-Infinity).toPrecision(1) === "-Infinity");
void (NaN.toPrecision(1) === "NaN");
void ((0.0).toPrecision(1) === "0");
void ((-0.0).toPrecision(1) === "0");
void ((0.0).toPrecision(6) === "0.00000");
void ((123456789012345678901.0).toPrecision(20) === "1.2345678901234568000e+20");
void ((123456789012345678901.0).toPrecision(21) === "123456789012345680000");
void ((123456789012345678901.0).toPrecision("6") === "1.23457e+20");
void ((0.0000004).toPrecision(2) === "4.0e-7");
void ((0.000004).toPrecision(2) === "0.0000040");
void ((1234.92).toPrecision(4) === "1235");
void ((1234.92).toPrecision(3) === "1.23e+3");

void ((123.56).toPrecision(1.3) === "1e+2");
void ((123.56).toPrecision(21.9) === "123.560000000000000000");
void ((12).toPrecision(22) === "12.00000000000000000000")

void (Number(982).toPrecision(1) === "1e+3");
void (Number(982).toPrecision(2) === "9.8e+2");
void (Number(1499).toPrecision(1) === "1e+3");
void (Number(1500).toPrecision(1) === "2e+3");

try {
    (12).toPrecision(0);
    void (false);
} catch (e) {
    void (e instanceof RangeError)
}

try {
    Number.prototype.toExponential.call(new Object());
    void (false);
} catch (e) {
    void (e instanceof TypeError)
}


void ((+Infinity).toPrecision(1000) === "Infinity");
var n = new Number(+Infinity);
void (n.toPrecision(1000) === "Infinity");

void ((-Infinity).toPrecision(1000) === "-Infinity");
var n = new Number(-Infinity);
void (n.toPrecision(1000) === "-Infinity");

void (NaN.toPrecision(undefined) === "NaN");
  
var calls = 0;

var p = {
  valueOf: function() {
    calls++;
	return Infinity;
  }
};

void (NaN.toPrecision(p) === "NaN");
void (calls === 1);

var n = new Number(NaN);
calls = 0;
void (n.toPrecision(p) === "NaN");
void (calls === 1);
