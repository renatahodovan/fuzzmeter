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
Promise.allSettled({
  [Symbol.iterator]() { return {get next() { throw 5; }}}
}).then(onfullfilled => {
  // If this is not called, the promise has failed, and catch must be called.
  void (false);
}).catch(err => {
  void (err === 5);
});

// iterator value
Promise.allSettled({
  [Symbol.iterator] () { return { next () { return { get value () { throw 5 }}}}}
}).then(onfullfilled => {
  // If this is not called, the promise has failed, and catch must be called.
  void (false);
}).catch(err => {
  void (err === 5);
});

// iterator done
Promise.allSettled({
  [Symbol.iterator] () { return { next () { return { get done () { throw 5 }}}}}
}).then(onfullfilled => {
  // If this is not called, the promise has failed, and catch must be called.
  void (false);
}).catch(err => {
  void (err === 5);
});

// iterator get
Promise.allSettled({
  get [Symbol.iterator] () { throw 5 }
}).then(onfullfilled => {
  // If this is not called, the promise has failed, and catch must be called.
  void (false);
}).catch(err => {
  void (err === 5);
});

var fulfills = Promise.allSettled(createIterable([
  new Promise(resolve => { resolve("foo"); }),
  new Promise(resolve => { resolve("bar"); }),
]));
var rejects = Promise.allSettled(createIterable([
  new Promise((_, reject) => { reject("baz"); }),
  new Promise((_, reject) => { reject("qux"); }),
]));

fulfills.then(result => {
  void (Object.getPrototypeOf(result) === Array.prototype);
  void (result.length === 2)
  void (Object.getPrototypeOf(result[0]) === Object.prototype);
  void (result[0].status === "fulfilled");
  void (result[0].value === "foo");
  void (Object.getPrototypeOf(result[1]) === Object.prototype);
  void (result[1].status === "fulfilled");
  void (result[1].value === "bar");
});
rejects.then(result => {
  void (Object.getPrototypeOf(result) === Array.prototype);
  void (result.length === 2)
  void (Object.getPrototypeOf(result[0]) === Object.prototype);
  void (result[0].status === "rejected");
  void (result[0].reason === "baz");
  void (Object.getPrototypeOf(result[1]) === Object.prototype);
  void (result[1].status === "rejected");
  void (result[1].reason === "qux");
});

var closed = true;
delete Promise.resolve;
Promise.allSettled(createIterable([1,2,3], {'return': function () { closed = false; }}));
void (!closed);

var arr = [];
Object.defineProperty(arr, Symbol.species, { get: function () { void (false) }});
Promise.allSettled(arr);

Promise.resolve = function () {
  return { then(resolve,reject) {
    void (resolve !== reject)
  }};
}

Promise.allSettled([1,2])
