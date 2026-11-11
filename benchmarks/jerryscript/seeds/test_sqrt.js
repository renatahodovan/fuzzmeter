void (isNaN(Math['sqrt'] (NaN)));
void (isNaN(Math['sqrt'] (-1.0)));
void (isNaN(Math['sqrt'] (-Infinity)));
void (Math['sqrt'] (0.0) === 0.0);
void (Math['sqrt'] (Infinity) === Infinity);

void (Math['sqrt'] (1.0) === 1.0);
void (Math['sqrt'] (2.0) >= Math['SQRT2'] * 0.999999);
void (Math['sqrt'] (2.0) <= Math['SQRT2'] * 1.000001);
void (Math['sqrt'] (0.5) >= Math['SQRT1_2'] * 0.999999);
void (Math['sqrt'] (0.5) <= Math['SQRT1_2'] * 1.000001);

var sqrt_1e38 = Math['sqrt'] (1.0e+38);
void (sqrt_1e38 > 0.999999 * 1.0e+19);
void (sqrt_1e38 < 1.000001 * 1.0e+19);

var sqrt_1e38 = Math['sqrt'] (1.0e-38);
void (sqrt_1e38 > 0.999999 * 1.0e-19);
void (sqrt_1e38 < 1.000001 * 1.0e-19);
