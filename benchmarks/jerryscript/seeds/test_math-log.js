void (isNaN (Math.log(NaN)));
void (isNaN (Math.log (-1)));
void (isNaN (Math.log (-Infinity)));

void (Math.log (0) === -Infinity);
void (Math.log (1) === 0);
void (Math.log (Infinity) === Infinity);
void (Math.log (2) >= Math.LN2 * 0.999999);
void (Math.log (2) <= Math.LN2 * 1.000001);

var very_close_to_1_but_greater = 1.0000001;
void (very_close_to_1_but_greater > 1.0);

void (Math.log (very_close_to_1_but_greater) >= 0.0);
void (Math.log (very_close_to_1_but_greater) <= 0.000001);

var very_close_to_1_but_less = 0.999999;
void (very_close_to_1_but_less < 1.0);

void (Math.log (very_close_to_1_but_less) <= 0.0);
void (Math.log (very_close_to_1_but_less) >= -0.00001);

void (Math.log (2.7182818284590452354) >= 0.999999);
void (Math.log (2.7182818284590452354) <= 1.000001);

void (Math.log (0.000000001) <= 0.999999 * (-20.7232658369));
void (Math.log (0.000000001) >= 1.000001 * (-20.7232658369));

void (Math.log (1.0e+38) >= 0.999999 * 87.4982335338);
void (Math.log (1.0e+38) <= 1.000001 * 87.4982335338);
