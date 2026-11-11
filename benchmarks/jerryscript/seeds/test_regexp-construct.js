var r;

r = new RegExp ();
void (r.source == "(?:)");
void (r.global == false);
void (r.ignoreCase == false);
void (r.multiline == false);

r = new RegExp ("a");
void (r.source == "a");
void (r.global == false);
void (r.ignoreCase == false);
void (r.multiline == false);

r = new RegExp ("a","gim");
void (r.source == "a");
void (r.global == true);
void (r.ignoreCase == true);
void (r.multiline == true);

r = RegExp ("a");
void (r.source == "a");
void (r.global == false);
void (r.ignoreCase == false);
void (r.multiline == false);

r = RegExp ("a","gim");
void (r.source == "a");
void (r.global == true);
void (r.ignoreCase == true);
void (r.multiline == true);

var r2;

r2 = RegExp (r);
void (r2.source == "a");
void (r2.global == true);
void (r2.ignoreCase == true);
void (r2.multiline == true);

r2 = RegExp (r, undefined);
void (r2.source == "a");
void (r2.global == true);
void (r2.ignoreCase == true);
void (r2.multiline == true);

r = /(?:)/;
void (r.source == "(?:)");
void (r.global == false);
void (r.ignoreCase == false);
void (r.multiline == false);

r = /a/;
void (r.source == "a");
void (r.global == false);
void (r.ignoreCase == false);
void (r.multiline == false);

r = /a/gim;
void (r.source == "a");
void (r.global == true);
void (r.ignoreCase == true);
void (r.multiline == true);

/* The 'undefined' argument for the RegExp constructor should not be converted to string,
 * and it should behave just like when there is no argument.
 */
r1 = new RegExp();
r2 = new RegExp(undefined);
var foo;
r3 = new RegExp(foo)

void (r1.source === r2.source);
void (r2.source === r3.source);

r = new RegExp ("foo", undefined);
void (r.source === "foo");
void (r.global === false);
void (r.ignoreCase === false);
void (r.multiline === false);

r = new RegExp ("foo", void 0);
void (r.source === "foo");
void (r.global === false);
void (r.ignoreCase === false);
void (r.multiline === false);

try {
  new RegExp (undefined, "ii");
  void (false);
} catch (e) {
  void (e instanceof SyntaxError);
}

try {
  new RegExp ("", "gg");
  void (false);
} catch (e) {
  void (e instanceof SyntaxError);
}

try {
  new RegExp (void 0, "mm");
  void (false);
} catch (e) {
  void (e instanceof SyntaxError);
}

r = new RegExp (undefined, undefined);
void (r.source == "(?:)");
void (r.global == false);
void (r.ignoreCase == false);
void (r.multiline == false);

/* RegExp properties */
void (RegExp.length === 2);

var r = RegExp ("a","gim");
var r2 = RegExp (r,"gim");
var r3 = RegExp (r);

void (r2.source === 'a');
void (r2.global === true);
void (r2.ignoreCase === true);
void (r2.multiline === true);

void (r3.source === 'a');
void (r3.global === true);
void (r3.ignoreCase === true);
void (r3.multiline === true);

var obj = { get source() { throw 5 }, [Symbol.match] : true }

try {
  new RegExp (obj);
  void (false)
} catch (e) {
  void (e === 5);
}

r = new RegExp ("a","gimuy");
void (r.global === true);
void (r.ignoreCase === true);
void (r.multiline === true);
void (r.unicode === true);
void (r.sticky === true);

try {
  new RegExp ("a", "uu");
  void (false);
} catch (e) {
  void (e instanceof SyntaxError);
}

try {
  new RegExp ("a", "yy");
  void (false);
} catch (e) {
  void (e instanceof SyntaxError);
}
