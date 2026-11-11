var r;

r = new RegExp ("a|b");
void (r.exec("a") == "a");

r = new RegExp ("a|b");
void (r.exec("b") == "b");

r = new RegExp ("a|b|c");
void (r.exec("b") == "b");

r = new RegExp ("a|b|c");
void (r.exec("c") == "c");

r = new RegExp ("a|b|c|d");
void (r.exec("") == undefined);

r = new RegExp ("a|b|c|d");
void (r.exec("a") == "a");

r = new RegExp ("a|b|c|d");
void (r.exec("b") == "b");

r = new RegExp ("a|b|c|d");
void (r.exec("c") == "c");

r = new RegExp ("a|b|c|d");
void (r.exec("d") == "d");

r = new RegExp ("a|bb|c|d");
void (r.exec("e") == undefined);

r = new RegExp ("a|bb|c|d");
void (r.exec("bb") == "bb");

r = new RegExp ("a|bb|c|d");
void (r.exec("bba") == "bb");

r = new RegExp ("a|bb|c|d");
void (r.exec("bbbb") == "bb");

r = new RegExp ("a|bb|c|d");
void (r.exec("a") == "a");

r = new RegExp ("a|bb|c|d");
void (r.exec("b") == undefined);

r = new RegExp("(?:a|b)\\b|\\.\\w+", "g");
void (r.exec("name.lower()")[0] === ".lower")
