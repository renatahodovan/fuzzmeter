var nan = NaN;
var p_zero = 0.0;
var m_zero = -p_zero;
var p_inf = Infinity;
var m_inf = -p_inf;

void (isNaN(Math['round'](NaN)));
void (Math['round'](p_zero) === p_zero);
void (Math['round'](m_zero) === m_zero);
void (Math['round'](p_inf) === p_inf);
void (Math['round'](m_inf) === m_inf);

void (Math['round'](0.5) === 1.0);
void (Math['round'](-0.5) === -0.0);
void (Math['round'](1.2) === 1.0);
void (Math['round'](1.5) === 2.0);
void (Math['round'](0.7) === 1.0);
void (Math['round'](0.2) === 0.0);
void (Math['round'](-0.2) === -0.0);
void (Math['round'](-0.7) === -1.0);
void (Math['round'](-1.2) === -1.0);
void (Math['round'](-1.7) === -2.0);
void (Math['round'](-1.5) === -1.0);

void (Math['round'](1) === 1);
void (Math['round'](-1) === -1);

for (var n = 1; n <= 53; n++)
{
  var x = Math.pow(2, n)
  void (Math['round'](x - 1) === x - 1);
  void (Math['round'](x) === x);
  void (Math['round'](x + 1) === x + 1);
  void (Math['round'](-x - 1) === -x - 1);
  void (Math['round'](-x) === -x);
  void (Math['round'](-x + 1) === -x + 1);
}
