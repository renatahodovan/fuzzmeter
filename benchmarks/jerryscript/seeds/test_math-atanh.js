var nan = NaN;
var p_zero = 0.0;
var m_zero = -p_zero;

function isSameZero (x, y)
{
  return x === 0 && (1 / x) === (1 / y);
}

void (isNaN(Math.atanh(NaN)));
void (isNaN(Math.atanh(2)));
void (isNaN(Math.atanh(44)));
void (isNaN(Math.atanh(-2)));
void (isNaN(Math.atanh(-13)));
void (isSameZero(Math.atanh(p_zero), p_zero));
void (isSameZero(Math.atanh(m_zero), m_zero));
void (Math.atanh(-1) === Number.NEGATIVE_INFINITY);
void (Math.atanh(1) === Number.POSITIVE_INFINITY);
