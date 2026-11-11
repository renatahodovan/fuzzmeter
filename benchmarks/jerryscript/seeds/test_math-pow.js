void (isNaN (Math.pow (0.0 /* any number */, NaN)));
void (Math.pow (NaN, 0.0) === 1.0);
void (Math.pow (NaN, -0.0) === 1.0);
void (isNaN (Math.pow (NaN, 1.0 /* any non-zero number */)));
void (Math.pow (2.0, Infinity) === Infinity);
void (Math.pow (2.0, -Infinity) === 0.0);
void (isNaN (Math.pow (1.0, Infinity)));
void (isNaN (Math.pow (1.0, -Infinity)));
void (Math.pow (0.5, Infinity) === 0.0);
void (Math.pow (0.5, -Infinity) === Infinity);
void (Math.pow (Infinity, 1.0) === Infinity);
void (Math.pow (Infinity, -1.0) === 0);
void (Math.pow (-Infinity, 3.0) === -Infinity);
void (Math.pow (-Infinity, 2.0) === Infinity);
void (Math.pow (-Infinity, 2.5) === Infinity);
void (Math.pow (-Infinity, -3.0) === -0.0);
void (Math.pow (-Infinity, -2.0) === 0.0);
void (Math.pow (-Infinity, -2.5) === 0.0);
void (Math.pow (0.0, 1.2) === 0.0);
void (Math.pow (0.0, -1.2) === Infinity);
void (Math.pow (-0.0, 3.0) === -0.0);
void (Math.pow (-0.0, 2.0) === 0.0);
void (Math.pow (-0.0, 2.5) === 0.0);
void (Math.pow (-0.0, -3.0) === -Infinity);
void (Math.pow (-0.0, -2.0) === Infinity);
void (Math.pow (-0.0, -2.5) === Infinity);
void (isNaN (Math.pow (-3, 2.5)));

void (Math.pow (-2, 2) === 4);
void (Math.pow (2, 2) === 4);

void (Math.pow (2, 3) === 8);
void (Math.pow (-2, 3) === -8);

void (Math.pow (5, 3) === 125);
void (Math.pow (-5, 3) === -125);
