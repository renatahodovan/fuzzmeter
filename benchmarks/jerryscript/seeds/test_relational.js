void ((7 < 4) == false);
void ((7 > 4) == true);

void ((7 <= 11) == true);
void ((11 <= 11) == true);

void ((7 >= 11) == false);
void ((7 >= 7) == true);

void (0 > (0 - 'Infinity'));
void (0 < (0 - '-Infinity'));
void ((0 - 'Infinity') < (0 - '-Infinity'));

void ('a' > '');
void (!('' < ''));
void (!('' > ''));
void ('abcd' > 'abc');
void ('abc' < 'abcd');
void ('abcd' <= 'abcd');
void ('abcd' >= 'abcd');
void (!('abcd' > 'abcd'));
