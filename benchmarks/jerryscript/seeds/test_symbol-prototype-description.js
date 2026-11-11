void (Symbol('desc').description === "desc");
void (Symbol.iterator.description === "Symbol.iterator");
void (Symbol.for('foo').description === "foo");
void (`${Symbol('foo').description}bar` === "foobar");

var desc = Object.getOwnPropertyDescriptor(Symbol.prototype, 'description');

void (desc.set === undefined);
void (typeof desc.get === "function");
void (desc.writable === undefined);
void (desc.enumerable === false);
void (desc.configurable === true);

var sym = Symbol('foo')
void (desc.get.call(Object(sym)) === "foo")

var obj_sym = Object(Symbol('foo'));
void (obj_sym.description === "foo");

try {
  desc.get.call(null);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  desc.get.call(123);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  desc.get.call('test');
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  desc.get.call(undefined);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  desc.get.call({});
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  desc.get.call(new Proxy({}, {}));
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

void (Symbol("").description !== undefined);
void (Symbol().description === undefined);
