void (isNaN (Math['min'] (1.0, NaN)));
void (isNaN (Math['min'] (NaN, 1.0)));
void (isNaN (Math['min'] (-Infinity, NaN)));
void (isNaN (Math['min'] (NaN, -Infinity)));
void (Math['min'] (1.0, 3.0, 0.0) === 0.0);
void (Math['min'] (1.0, 3.0, Infinity) === 1.0);
void (Math['min'] (1.0, 3.0, -Infinity) === -Infinity);
void (Math['min'] (-Infinity, Infinity) === -Infinity);
void (Math['min'] (Infinity, -Infinity) === -Infinity);
void (Math['min'] (Infinity, Infinity) === Infinity);
void (Math['min'] (-Infinity, -Infinity) === -Infinity);
void (Math['min'] () === Infinity);

void (Math['min'] (0.0, -0.0) === -0.0);
void (Math['min'] (-0.0, 0.0) === -0.0);

void (Math['min'] (2, -Infinity) === -Infinity);
void (Math['min'] (-Infinity, 2) === -Infinity);
void (Math['min'] (2, Infinity) === 2);
void (Math['min'] (Infinity, 2) === 2);

void (Math['min'] (-2, Infinity) === -2);
void (Math['min'] (Infinity, -2) === -2);
void (Math['min'] (-2, -Infinity) === -Infinity);
void (Math['min'] (-Infinity, -2) === -Infinity);
