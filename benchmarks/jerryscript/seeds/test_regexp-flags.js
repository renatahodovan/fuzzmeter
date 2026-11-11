var r = /[𐲡-𐲱𐲟]/u;

var m = r.exec("𐲬");
void (m !== null);
void (m[0] === "𐲬");

r = /[𐲡E]/ug;
void (r.exec("E𐲡E")[0] === 'E');
void (r.exec("E𐲡E")[0] === '𐲡');
void (r.exec("E𐲡E")[0] === 'E');

try {
  eval("/[𐲡-𐲱𐲟]/");
  void (false);
} catch (e) {
  void (e instanceof SyntaxError);
}

void (/\udc96/.exec("\ud803\udc96")[0] === '\udc96');
void (/\udc96/u.exec("\ud803\udc96") === null);
void (/\udc96/u.exec("\udc96")[0] === '\udc96');

void (/\ud803/.exec("\ud803\udc96")[0] === '\ud803');
void (/\ud803/u.exec("\ud803\udc96") === null);
void (/\ud803/u.exec("\ud803")[0] === '\ud803');

void (/./u.exec("\ud803\udc96")[0] === '𐲖');
void (/./.exec("\ud803\udc96")[0] === '\ud803');
void (/./u.exec("\ud803\ud803")[0] === '\ud803');
void (/./u.exec("\udc96\udc96")[0] === '\udc96');
void (/./u.exec("\ud803")[0] === '\ud803');

var r = /abc/y;
m = r.exec ("strabcstr");
void (m === null);

r.lastIndex = 3;
m = r.exec ("strabcstr");
void (m[0] === "abc");
void (r.lastIndex === 6);

m = r.exec ("strabcstr");
void (m === null);
void (r.lastIndex === 0);

var r = /abc/yg;
m = r.exec ("strabcstr");
void (m === null);

void (RegExp.prototype.flags === "");

var flagsProp = Object.getOwnPropertyDescriptor (RegExp.prototype, "flags");
void (flagsProp.get.call({}) === '');
