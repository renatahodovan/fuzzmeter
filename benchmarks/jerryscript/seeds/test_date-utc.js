var d;

d = Date.UTC(undefined);
void (isNaN(d));

d = Date.UTC({});
void (isNaN(d));

d = Date.UTC(2000 + 15, 0);
void (d == 1420070400000);

d = Date.UTC(2015, 0);
void (d == 1420070400000);

d = Date.UTC(2015, 0, 1);
void (d == 1420070400000);

d = Date.UTC(2015, 0, 1, 0);
void (d == 1420070400000);

d = Date.UTC(2015, 0, 1, 0, 0);
void (d == 1420070400000);

d = Date.UTC(2015, 0, 1, 0, 0, 0);
void (d == 1420070400000);

d = Date.UTC(2015, 0, 1, 0, 0, 0, 0);
void (d == 1420070400000);

d = Date.UTC(2015, 6, 3, 14, 35, 43, 123);
void (d == 1435934143123);
