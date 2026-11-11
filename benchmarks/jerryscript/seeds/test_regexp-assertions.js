var t;

t = new RegExp ("^alma$").exec("alma");
void (t == "alma");

t = new RegExp ("^alma$").exec("almaa");
void (t == undefined);

t = new RegExp ("^alma$").exec("aalma");
void (t == undefined);

t = new RegExp ("^alma").exec("alma");
void (t == "alma");

t = new RegExp ("^alma").exec("almaa");
void (t == "alma");

t = new RegExp ("^alma").exec("aalma");
void (t == undefined);

t = new RegExp ("alma$").exec("alma");
void (t == "alma");

t = new RegExp ("alma$").exec("almaa");
void (t == undefined);

t = new RegExp ("alma$").exec("aalma");
void (t == "alma");

t = new RegExp ("\\bis\\b").exec("This island is beautiful");
void (t == "is");

t = new RegExp ("\\Bis\\B").exec("This island is beautiful");
void (t == undefined);

t = new RegExp ("\\Bis").exec("This island is beautiful");
void (t == "is");

t = new RegExp ("is\\B").exec("This island is beautiful");
void (t == "is");

t = new RegExp ("\\Bis\\b").exec("This island is beautiful");
void (t == "is");

t = new RegExp ("\\bis\\B").exec("This island is beautiful");
void (t == "is");

t = new RegExp ("al(?=(ma))").exec("al");
void (t == undefined);

t = new RegExp ("al(?!(ma))").exec("ala");
void (t[0] == "al");
void (t[1] == undefined);

t = new RegExp ("al(?=(ma))").exec("alma");
void (t[0] == "al");
void (t[1] == "ma");

t = new RegExp ("al(?=(ma))").exec("almama");
void (t[0] == "al");
void (t[1] == "ma");

t = new RegExp ("(al)(?=(ma))ma").exec("al");
void (t == undefined);

t = new RegExp ("(al)(?=(ma)ma)").exec("al");
void (t == undefined);

t = new RegExp ("al(?=(ma))*ma").exec("alma");
void (t[0] == "alma");
void (t[1] == undefined);

t = new RegExp ("al(?!(ma))*ma").exec("alma");
void (t[0] == "alma");
void (t[1] == undefined);

t = new RegExp ("al(?=(ma))ma").exec("alma");
void (t[0] == "alma");
void (t[1] == "ma");

t = new RegExp ("al(?!(ma))ma").exec("alma");
void (t == undefined);

t = new RegExp ("(al)(?=(ma))ma").exec("almama");
t = new RegExp ("(al)(?=(ma)ma)").exec("almama");

t = new RegExp ("al(?=(ma))ma").exec("almama");
void (t[0] == "alma");
void (t[1] == "ma");

t = new RegExp ("al(?=(ma)ma)").exec("almama");
void (t[0] == "al");
void (t[1] == "ma");

t = new RegExp ("al(?!(ma))ma").exec("almama");
void (t == undefined);

t = new RegExp ("a(?=(a)(a))aab|aaac").exec("aaac");
t = new RegExp ("a(?=(a)(a))aab|aaac").exec("aaab");

t = new RegExp ("(?!(a)b)|ab").exec("ab");
void (t[0] == "ab");
void (t[1] == undefined);

t = new RegExp ("(?=(a)b)|ab").exec("ab");
void (t[0] == "");
void (t[1] == "a");

t = new RegExp ("(?=a|.)Dt").exec("Dt");
void (t == "Dt");

t = new RegExp ("(?=.|a)Dt").exec("Dt");
void (t == "Dt");

t = new RegExp ("(?=a|b)Dt").exec("Dt");
void (t == undefined);

t = new RegExp ("(?=.|P)").exec("a");
void (t == "");

t = new RegExp ("(?=.)").exec("a");
void (t == "");

t = new RegExp ("(?!a|.)Dt").exec("Dt");
void (t == undefined);

t = new RegExp ("(?!.|a)Dt").exec("Dt");
void (t == undefined);

t = new RegExp ("(?!a|b)Dt").exec("Dt");
void (t == "Dt");

t = new RegExp ("(?!.|P)").exec("a");
void (t == "");

t = new RegExp ("(?!.)").exec("a");
void (t == "");

t = new RegExp ("abc","g");
t.lastIndex = {toString: function () { return "4"}};
var result = t.exec("abc   abc");
void (result[0] === "abc");
void (result.index === 6);

t = new RegExp ("abc","g");
t.lastIndex = {valueOf: function () { return "4"}};
var result = t.exec("abc   abc");
void (result[0] === "abc");
void (result.index === 6);

t = new RegExp ("abc","g");
t.lastIndex = "2"
var result = t.exec("abc   abc");
void (result[0] === "abc");
void (result.index === 6);
