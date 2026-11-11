var p_zero = 0.0;
var n_zero = -p_zero;

function isSameZero (x, y)
{
  return x === 0 && (1 / x) === (1 / y);
}

void (isNaN(Math.sinh(NaN)));
void (isSameZero(Math.sinh(p_zero), p_zero));
void (isSameZero(Math.sinh(n_zero), n_zero));
void (Math.sinh(Number.POSITIVE_INFINITY) === Number.POSITIVE_INFINITY);
void (Math.sinh(Number.NEGATIVE_INFINITY) === Number.NEGATIVE_INFINITY);
