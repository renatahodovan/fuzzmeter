function createIterable(arr, methods = {}) {
  let iterable = function *() {
    let idx = 0;
    while (idx < arr.length) {
      yield arr[idx];
      idx++;
    }
  }();

  iterable['return'] = methods['return'];
  iterable['throw'] = methods['throw'];
  return iterable;
};

// iterator next
Promise.any({
  [Symbol.iterator]() { return {get next() { throw 5; }}}
}).then(onfullfilled => {
  // If this is not called, the promise has failed, and catch must be called.
  void (false);
}).catch(err => {
  void (err === 5);
});

// iterator value
Promise.any({
  [Symbol.iterator] () { return { next () { return { get value () { throw 5 }}}}}
}).then(onfullfilled => {
  // If this is not called, the promise has failed, and catch must be called.
  void (false);
}).catch(err => {
  void (err === 5);
});

// iterator done
Promise.any({
  [Symbol.iterator] () { return { next () { return { get done () { throw 5 }}}}}
}).then(onfullfilled => {
  // If this is not called, the promise has failed, and catch must be called.
  void (false);
}).catch(err => {
  void (err === 5);
});

// iterator get
Promise.any({
  get [Symbol.iterator] () { throw 5 }
}).then(onfullfilled => {
  // If this is not called, the promise has failed, and catch must be called.
  void (false);
}).catch(err => {
  void (err === 5);
});

var fulfills = Promise.any(createIterable([
  new Promise(resolve => { resolve("foo"); }),
  new Promise(resolve => { resolve("bar"); }),
]));
var rejects = Promise.any(createIterable([
  new Promise((_, reject) => { reject("baz"); }),
  new Promise((_, reject) => { reject("qux"); }),
]));

fulfills.then(result => { void (result + "" === "foo"); });
rejects.catch(result => { void (result == "AggregateError"); });

var closed = true;
delete Promise.resolve;
Promise.any(createIterable([1,2,3], {'return': function () { closed = false; }}));
void (!closed);

var arr = [];
Object.defineProperty(arr, Symbol.species, { get: function () { void (false) }});
Promise.any(arr);

Promise.resolve = function () {
  return { then(resolve,reject) {
    void (resolve !== reject)
  }};
}

Promise.any([1,2])
