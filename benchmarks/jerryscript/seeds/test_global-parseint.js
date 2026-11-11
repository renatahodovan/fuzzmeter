void (parseInt("123") === 123);
void (parseInt("+123") === 123);
void (parseInt("-123") === -123);
void (parseInt("0123") === 123);
void (parseInt("  123") === 123);
void (parseInt(" \n  123") === 123);
void (parseInt(" \n  123  \t") === 123);
void (parseInt("0x123") === 291);
void (parseInt("0X123") === 291);
void (parseInt("123", 4) === 27);
void (parseInt("ABC", 16) === 2748);
void (parseInt("12A3") === 12);
void (parseInt("12.34") === 12);
void (isNaN(parseInt("AB")));
void (isNaN(parseInt("")));
void (isNaN(parseInt("-")));
void (isNaN(parseInt("-", 11)));
void (parseInt("\u00a0123") === 123);
void (parseInt("\u20291  123\u00D0") === 1);
void (parseInt("\u00a0123", 13) === 198);
void (parseInt("\u2029123  1\u00D0", 11) === 146);
void (isNaN(parseInt("\u0009")));
void (isNaN(parseInt("\u00A0")));
void (parseInt("\u00A0\u00A0-1") === parseInt("-1"));
void (parseInt("\u00A01") === parseInt("1"));

var bool = true;
var obj = new Object();
var num = 8;
var arr = [2,3,4];
var undef;

void (isNaN(parseInt(bool, bool)));
void (isNaN(parseInt(bool, obj)));
void (isNaN(parseInt(bool, num)));
void (isNaN(parseInt(bool, arr)));

void (isNaN(parseInt(obj, bool)));
void (isNaN(parseInt(obj, obj)));
void (isNaN(parseInt(obj, num)));
void (isNaN(parseInt(obj, arr)));

void (isNaN(parseInt(num, bool)));
void (parseInt(num, obj) === 8);
void (isNaN(parseInt(num, num)));
void (parseInt(num, arr) === 8);

void (isNaN(parseInt(arr, bool)));
void (parseInt(arr, obj) === 2);
void (parseInt(arr, num) === 2);
void (parseInt(arr, arr) === 2);

void (isNaN(parseInt(undef, bool)));
void (isNaN(parseInt(undef, obj)));
void (isNaN(parseInt(undef, num)));
void (isNaN(parseInt(undef, arr)));

var obj = { toString : function () { throw new ReferenceError("foo") } };
try {
  parseInt(obj);
  void (false);
} catch (e) {
  void (e instanceof ReferenceError);
  void (e.message === "foo");
}
