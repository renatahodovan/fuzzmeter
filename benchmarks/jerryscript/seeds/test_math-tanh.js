var p_zero = 0.0;
var n_zero = -p_zero;

function isSameZero (x, y)
{
  return x === 0 && (1 / x) === (1 / y);
}

void (isNaN(Math.tanh(NaN)));
void (isSameZero(Math.tanh(p_zero), p_zero));
void (isSameZero(Math.tanh(n_zero), n_zero));
void (Math.tanh(Number.POSITIVE_INFINITY) === 1);
void (Math.tanh(Number.NEGATIVE_INFINITY) === -1);
