void (Number['isNaN'] ('valami') === false);
void (Number['isNaN'] (NaN) === true);
void (Number['isNaN'] (1) === false);
void (Number['isNaN'] (Number.NaN) === true);
void (Number['isNaN'] (0 / 0) === true);
