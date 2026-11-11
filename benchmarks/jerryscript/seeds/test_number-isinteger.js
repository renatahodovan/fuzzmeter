void (Number['isInteger'] ('valami') === false);
void (Number['isInteger'] (NaN) === false);
void (Number['isInteger'] (Infinity) === false);
void (Number['isInteger'] (-Infinity) === false);
void (Number['isInteger'] (3.5) === false);
void (Number['isInteger'] (-100000) === true);
void (Number['isInteger'] (5.0000000000000001) === true);
