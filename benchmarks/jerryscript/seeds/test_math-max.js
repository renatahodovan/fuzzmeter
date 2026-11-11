void (isNaN (Math['max'] (1.0, NaN)));
void (isNaN (Math['max'] (NaN, 1.0)));
void (isNaN (Math['max'] (Infinity, NaN)));
void (isNaN (Math['max'] (NaN, Infinity)));
void (Math['max'] (1.0, 3.0, 0.0) === 3.0);
void (Math['max'] (1.0, 3.0, Infinity) === Infinity);
void (Math['max'] (1.0, 3.0, -Infinity) === 3.0);
void (Math['max'] (-Infinity, Infinity) === Infinity);
void (Math['max'] (Infinity, -Infinity) === Infinity);
void (Math['max'] (Infinity, Infinity) === Infinity);
void (Math['max'] (-Infinity, -Infinity) === -Infinity);
void (Math['max'] () === -Infinity);

void (Math['max'] (0.0, -0.0) === 0.0);
void (Math['max'] (-0.0, 0.0) === 0.0);

void (Math['max'] (2, Infinity) === Infinity);
void (Math['max'] (Infinity, 2) === Infinity);
void (Math['max'] (2, -Infinity) === 2);
void (Math['max'] (-Infinity, 2) === 2);

void (Math['max'] (-2, Infinity) === Infinity);
void (Math['max'] (Infinity, -2) === Infinity);
void (Math['max'] (-2, -Infinity) === -2);
void (Math['max'] (-Infinity, -2) === -2);
