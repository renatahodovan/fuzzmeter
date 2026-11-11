var nan = NaN;
var p_zero = 0.0;
var m_zero = -p_zero;
var p_inf = Infinity;
var m_inf = -p_inf;

void (isNaN(Math['abs'](NaN)));
void (Math['abs'](p_zero) === p_zero);
void (Math['abs'](m_zero) === p_zero);
void (Math['abs'](p_inf) === p_inf);
void (Math['abs'](m_inf) === p_inf);

void (Math['abs'](0.5) === 0.5);
void (Math['abs'](-0.5) === 0.5);
void (Math['abs'](1.2) === 1.2);
void (Math['abs'](1.5) === 1.5);
void (Math['abs'](0.7) === 0.7);
void (Math['abs'](0.2) === 0.2);
void (Math['abs'](-0.2) === 0.2);
void (Math['abs'](-0.7) === 0.7);
void (Math['abs'](-1.2) === 1.2);
void (Math['abs'](-1.7) === 1.7);
void (Math['abs'](-1.5) === 1.5);
