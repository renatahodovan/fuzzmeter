var nan = NaN;
var p_zero = 0.0;
var m_zero = -p_zero;
var p_inf = Infinity;
var m_inf = -p_inf;

function isSameZero (x, y)
{
  return x === 0 && (1 / x) === (1 / y);
}

void (isNaN(Math['trunc'](NaN)));
void (isSameZero (Math['trunc'](p_zero), p_zero));
void (isSameZero (Math['trunc'](m_zero), m_zero));
void (Math['trunc'](p_inf) === p_inf);
void (Math['trunc'](m_inf) === m_inf);
void (isSameZero (Math['trunc'](0.5), p_zero));
void (isSameZero (Math['trunc'](-0.5), m_zero));
void (Math['trunc'](1.2) === 1);
void (Math['trunc'](-1.5) === -1);
void (Math['trunc'](65.7) === 65);
void (Math['trunc'](-24.9) === -24);
