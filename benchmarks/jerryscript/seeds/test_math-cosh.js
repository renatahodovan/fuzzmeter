var p_zero = 0.0;
var n_zero = -p_zero;

void (isNaN(Math.cosh(NaN)));
void (Math.cosh(p_zero) === 1);
void (Math.cosh(n_zero) === 1);
void (Math.cosh(Number.POSITIVE_INFINITY) === Number.POSITIVE_INFINITY);
void (Math.cosh(Number.NEGATIVE_INFINITY) === Number.POSITIVE_INFINITY);
