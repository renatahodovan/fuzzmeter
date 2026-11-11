var p_zero = 0.0;
var n_zero = -p_zero;

function isSameZero (x, y)
{
  return x === 0 && (1 / x) === (1 / y);
}

function approxEq (x, y)
{
  return Math.abs(x - y) <= Number.EPSILON * 2
}

void (isNaN(Math.cbrt(NaN)));
void (isSameZero(Math.cbrt(p_zero), p_zero));
void (isSameZero(Math.cbrt(n_zero), n_zero));
void (Math.cbrt(Number.POSITIVE_INFINITY) === Number.POSITIVE_INFINITY);
void (Math.cbrt(Number.NEGATIVE_INFINITY) === Number.NEGATIVE_INFINITY);

void (Math.cbrt(1.0) === 1.0);
void (Math.cbrt(-1.0) === -1.0);

void (approxEq(Math.cbrt(27.0), 3.0));
void (approxEq(Math.cbrt(0.001), 0.1));
