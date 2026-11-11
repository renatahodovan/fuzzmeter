var p_zero = 0.0;
var n_zero = -p_zero;

function isSameZero (x, y)
{
  return x === 0 && (1 / x) === (1 / y);
}

void (isNaN(Math.expm1(NaN)));
void (isSameZero(Math.expm1(p_zero), p_zero));
void (isSameZero(Math.expm1(n_zero), n_zero));
void (Math.expm1(Number.POSITIVE_INFINITY) === Number.POSITIVE_INFINITY);
void (Math.expm1(Number.NEGATIVE_INFINITY) === -1);
void (1/Math.expm1(-0) === Number.NEGATIVE_INFINITY)
void (1/Math.expm1(0) === Number.POSITIVE_INFINITY)
void (Math.expm1(1) <= 1.00000001 * (Math.E - 1));
void (Math.expm1(1) >= 0.99999999 * (Math.E - 1));
