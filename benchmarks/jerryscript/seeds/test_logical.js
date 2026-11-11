void ((!false) === true);

void ((true || true) === true);
void ((false || true) === true);
void ((false || false) === false);
void ((true || false) === true);

void ((true && true) === true);
void ((true && false) === false);
void ((false && true) === false);
void ((false && false) === false);
