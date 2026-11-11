var nan = NaN;
var p_zero = 0.0;
var m_zero = -p_zero;

function isSameZero (x, y)
{
  return x === 0 && (1 / x) === (1 / y);
}

void (isNaN(Math.acosh(NaN)));
void (isNaN(Math.acosh(0)));
void (isNaN(Math.acosh(Number.NEGATIVE_INFINITY)));
void (isSameZero(Math.acosh(1), p_zero));
void (Math.acosh(Number.POSITIVE_INFINITY) === Number.POSITIVE_INFINITY);
