var nan = NaN;
var p_zero = 0.0;
var m_zero = -p_zero;

void (isNaN(Math['sign'](NaN)));
void (Math['sign'](p_zero) === p_zero);
void (Math['sign'](m_zero) === m_zero);
void (Math['sign'](-5) === -1);
void (Math['sign'](5) === 1);
