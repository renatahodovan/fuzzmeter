var x = [0];
void (x == x);
void (x == !x);
void (Array(3) == ",,");

void ([] + [] == "");
void ([] + {} == "[object Object]");
void (eval ("{} + []") == 0);
void (isNaN (eval ("{} + {}")));
void ({} + [] == "[object Object]");
void ({} + {} == "[object Object][object Object]");

void ((! + [] + [] + ![]) === "truefalse");
