void (isNaN(Math['exp'] (NaN)));
void (Math['exp'] (0.0) === 1.0);
void (Math['exp'] (Infinity) === Infinity);
void (Math['exp'] (-Infinity) === 0.0);

void (Math['exp'] (1) >= 0.999999 * Math['E']);
void (Math['exp'] (1) <= 1.000001 * Math['E']);

void (Math['exp'] (-1) >= 0.999999 * (1 / Math['E']));
void (Math['exp'] (-1) <= 1.000001 * (1 / Math['E']));

void (Math['exp'] (0.5) >= 0.999999 * 1.6487212707);
void (Math['exp'] (0.5) <= 1.000001 * 1.6487212707);

void (Math['exp'] (30) >= 0.999999 * 1.06864745815e+13);
void (Math['exp'] (30) <= 1.000001 * 1.06864745815e+13);
