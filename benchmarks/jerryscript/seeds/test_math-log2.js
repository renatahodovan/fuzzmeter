var p_zero = 0.0;
var n_zero = -p_zero;

void (isNaN(Math.log2(NaN)));
void (isNaN(Math.log2(-42)));
void (isNaN(Math.log2(-3.0)));
void (Math.log2(n_zero) === Number.NEGATIVE_INFINITY);
void (Math.log2(p_zero) === Number.NEGATIVE_INFINITY);
void (Math.log2(1) === p_zero);
void (Math.log2(Number.POSITIVE_INFINITY) === Number.POSITIVE_INFINITY);
void (Math.log2(2.0) === 1);
void (Math.log2(4.0) === 2)
void (Math.log2(1024.0) === 10)
