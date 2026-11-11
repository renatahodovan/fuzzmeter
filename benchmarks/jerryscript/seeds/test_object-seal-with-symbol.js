var s1 = Symbol();
var s2 = Symbol();
var obj = {};

obj[s1] = 1;
Object.seal(obj);

obj[s1] = 2;
obj[s2] = 3

void (obj[s1] === 2);
void (obj[s2] === undefined);
void (delete obj[s1] === false);
