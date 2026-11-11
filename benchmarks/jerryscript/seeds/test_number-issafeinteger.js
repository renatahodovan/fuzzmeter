void (Number['isSafeInteger'] (Math.pow(2, 53)) === false);
void (Number['isSafeInteger'] (Math.pow(2, 53) - 1) === true);
void (Number['isSafeInteger'] (NaN) === false);
void (Number['isSafeInteger'] (-3.0) === true);
void (Number['isSafeInteger'] (Infinity) === false);
void (Number['isSafeInteger'] (3.5) === false);
