void (Number['isFinite'] (Infinity) === false);
void (Number['isFinite'] (-Infinity) === false);
void (Number['isFinite'] (NaN) === false);
void (Number['isFinite'] (0) === true);
void (Number['isFinite'] (2e64) === true);
