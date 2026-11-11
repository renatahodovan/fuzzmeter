var p_zero = 0.0;
var n_zero = -p_zero;

void (isNaN(Math.log10(NaN)));
void (isNaN(Math.log10(-42)));
void (isNaN(Math.log10(-3.0)));
void (Math.log10(n_zero) === Number.NEGATIVE_INFINITY);
void (Math.log10(p_zero) === Number.NEGATIVE_INFINITY);
void (Math.log10(1) === p_zero);
void (Math.log10(Number.POSITIVE_INFINITY) === Number.POSITIVE_INFINITY);
void (Math.log10(10.0) === 1);
void (Math.log10(100.0) === 2)
