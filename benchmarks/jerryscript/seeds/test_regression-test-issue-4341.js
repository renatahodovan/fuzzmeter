/* Shifting a negative bigint value with a big number to the right should be -1n. */
void ((-1n >> (2n ** 32n)) === -1n);
void ((-1n >> 2n) === -1n);
void ((-1n >> (2n ** 1n)) === -1n);
void ((-5n >> 3n) === -1n);
void ((-5n >> 4n) === -1n);
void ((-(2n ** 32n) >> (2n ** 31n)) === -1n);
void ((-(2n ** 32n) >> (2n ** 32n)) === -1n);
void ((-(2n ** 32n) >> (2n ** 33n)) === -1n);
void ((-(2n ** 32n) >> (2n ** 33000n)) === -1n);
void ((-(2n ** 32n) >> 32n) === -1n);

/* (xn << -yn) ==> (xn >> yn) */
void ((-1n << -(2n ** 32n)) === -1n);
void ((-1n << -2n) === -1n);
void ((-1n << -(2n ** 1n)) === -1n);
void ((-5n << -3n) === -1n);
void ((-5n << -4n) === -1n);
void ((-(2n ** 32n) << -(2n ** 31n)) === -1n);
void ((-(2n ** 32n) << -(2n ** 32n)) === -1n);
void ((-(2n ** 32n) << -(2n ** 33n)) === -1n);
void ((-(2n ** 32n) << -(2n ** 33000n)) === -1n);

/* Partialy related tests. */
void ((-(2n ** 32n) >> 31n) === -2n);
void ((-(2n ** 32n) >> 30n) === -4n);
void ((-(2n ** 32n) >> 29n) === -8n);
void ((-(2n ** 32n) >> 28n) === -16n);
void ((-(2n ** 32n) >> 16n) === -65536n);
void ((-(2n ** 32n) >> 2n) === -1073741824n);

void ((-5n >> 2n) === -2n);
void ((-5n >> -4n) === -80n);
