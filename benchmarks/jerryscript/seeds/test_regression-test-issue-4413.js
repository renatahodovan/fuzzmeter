void ((new (class C2 { x = 5 })).x === 5);
void ((new (class C2 { x = {} + {} })).x === "[object Object][object Object]");
void ((new (class C2 { ["foo"] = 5; x = {} + {} })).foo === 5);
void ((new (class C2 { ["foo"] = 5; x = 6 })).foo === 5);
