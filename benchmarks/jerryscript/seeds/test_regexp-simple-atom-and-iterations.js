var r;

r = new RegExp ("a");
void (r.exec ("a") == "a");
void (r.exec ("b") == undefined);

r = new RegExp ("abc");
void (r.exec ("abc") == "abc");

r = new RegExp ("a*");
void (r.exec ("aaa") == "aaa");
void (r.exec ("b") == "");

r = new RegExp ("a+");
void (r.exec ("aaa") == "aaa");
void (r.exec ("b") == undefined);

r = new RegExp ("ab*");
void (r.exec ("a") == "a");
void (r.exec ("ab") == "ab");
void (r.exec ("abbbb") == "abbbb");
void (r.exec ("bbb") == undefined);

r = new RegExp ("a?");
void (r.exec ("a") == "a");
void (r.exec ("b") == "");

r = new RegExp ("a{4}");
void (r.exec ("aaa") == undefined);
void (r.exec ("aaaaa") == "aaaa");
void (r.exec ("aaaa") == "aaaa");

r = new RegExp ("a{2,6}");
void (r.exec ("a") == undefined);
void (r.exec ("aa") == "aa");
void (r.exec ("aaaaaa") == "aaaaaa");
void (r.exec ("aaaaaaa") == "aaaaaa");

r = new RegExp (".*");
void (r.exec ("abcdefghijkl") == "abcdefghijkl");

r = /\n/;
void (r.exec ("\n") == "\n");

void (/[\12]+/.exec ("1\n\n\n\n\n2") == "\n\n\n\n\n");
void (/[\1284]+/.exec ("1\n\n8\n4\n\n2") == "\n\n8\n4\n\n");
void (/[\89]12/.exec ("1\9128123") == "912");
void (/[\11]/.exec ("1\n\n\t\n\n2") == "\t");
void (/[\142][\143][\144]/.exec ("abcde") == "bcd");

void (/\12+/.exec ("1\n\n\n\n\n2") == "\n\n\n\n\n");
void (/\11/.exec ("1\n\n\t\n\n2") == "\t");
void (/\142\143\144/.exec ("abcde") == "bcd");
void (/\942\143\144/.exec ("a942cde") == "942cd");
void (/\14234/.exec ("b34") == "b34");

void (/(\d+)\2([abc]+)\1\2/.exec("123abc123abc") == "123abc123abc,123,abc");
void (/([abc]+)\40([d-f]+)\12\1/.exec("abc def\nabc") == "abc def\nabc,abc,def");

var expected = "8765432911,8,7,6,5,4,3,2,9,1";
void (/(\d)(\d)(\d)(\d)(\d)(\d)(\d)(\d)\9(\d)\9/.exec("8765432911") == expected);

r = /\c/;
void (r.exec ("\\c") == "\\c");

r = /[\c]/;
void (r.exec ("c") == "c");

r = /[\c1]/;
void (r.exec ("\u0011") == "\u0011");

r = /\c3/;
void (r.exec ("\\c3") == "\\c3");

r = /\cIasd/;
void (r.exec ("\tasd") == "\tasd");

r = /.??$/;
void (JSON.stringify (r.exec("asd")) === '["d"]');
