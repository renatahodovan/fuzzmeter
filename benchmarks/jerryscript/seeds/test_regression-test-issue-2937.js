var c = 0;
var p1 = this[c++];
void (p1 === undefined);
void (c === 1);

var p2 = this[c--];
void (p2 === undefined);
void (c === 0);

var p3 = this[++c];
void (p3 === undefined);
void (c === 1);

var p4 = this[--c];
void (p4 === undefined);
void (c === 0);
