var r;

r = new RegExp ("(a)b\\1").exec("aba");
void (r[0] == "aba");
void (r[1] == "a");

r = new RegExp ("(a)b\\1").exec("b");
void (r == undefined);

r = new RegExp ("(a)*b\\1").exec("b");
void (r[0] == "b");
void (r[1] == undefined);

void (JSON.stringify (/[[]?(a)\1/.exec("aa")) === '["aa","a"]');
void (JSON.stringify (/\1{2,5}()\B/.exec("asd")) === '["",""]');
