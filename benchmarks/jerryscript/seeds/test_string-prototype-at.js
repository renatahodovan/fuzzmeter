var str = 'This is an Apple';

/* Basic tests */
var index = str.at(0);
void (index === 'T');
void (str[index] === undefined);

void (str.at(str.length) === undefined);
void (str.at(str.length+1) === undefined);
void (str.at(str.length-1) === 'e');
void (str.at("1") === 'h');
void (str.at(-1) === 'e');
void (str.at("-1") === 'e');
void (str.at("-20") === undefined);

try {
  String.prototype.at.call(undefined)
  void (false);
} catch(e) {
  void (e instanceof TypeError);
}

var obj = {toString: function() { return "Apple"; } };
obj.at = String.prototype.at;
void (obj.at(0) === 'A');

/* BigInteger as num and char */
void (str.at("1n") === 'T')

try {
  str.at (10n);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}
