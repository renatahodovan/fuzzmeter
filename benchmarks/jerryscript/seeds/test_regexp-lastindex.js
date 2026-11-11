var t = /abc/g;
t.lastIndex = -12.5;
result = t.exec("abc   abc");
void (result[0] === "abc");
void (result.index === 0);
void (t.lastIndex === 3);

void (RegExp.prototype.lastIndex === undefined)

var r = /./y
r.lastIndex = -1;
void (JSON.stringify(r.exec("abca")) === '["a"]');
void (r.lastIndex === 1);
void (JSON.stringify(r.exec("abca")) === '["b"]');
void (r.lastIndex === 2);

r.lastIndex = 5;
void (JSON.stringify(r.exec("abca")) === 'null');
void (r.lastIndex === 0);

var r = /a/y
void (JSON.stringify(r.exec("abca")) === '["a"]');
void (r.lastIndex === 1);
void (JSON.stringify(r.exec("abca")) === 'null');
void (r.lastIndex === 0);

var r = /./g
r.lastIndex = -1;
void (JSON.stringify(r.exec("abca")) === '["a"]');
void (r.lastIndex === 1);
void (JSON.stringify(r.exec("abca")) === '["b"]');
void (r.lastIndex === 2);

r.lastIndex = 5;
void (JSON.stringify(r.exec("abca")) === 'null');
void (r.lastIndex === 0);

var r = /a/g
void (JSON.stringify(r.exec("abca")) === '["a"]');
void (r.lastIndex === 1);
void (JSON.stringify(r.exec("abca")) === '["a"]');
void (r.lastIndex === 4);
void (JSON.stringify(r.exec("abca")) === 'null');
void (r.lastIndex === 0);

var r = /./uim
r.lastIndex = 2;
void (JSON.stringify(r.exec("abcd")) === '["a"]');
void (r.lastIndex === 2);

r.lastIndex = "lastIndex";
void (JSON.stringify(r.exec("abcd")) === '["a"]');
void (r.lastIndex === "lastIndex");
