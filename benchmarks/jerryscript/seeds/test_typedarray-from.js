var typedArrayConstructors = [
    Uint8Array,
    Int8Array,
    Uint16Array,
    Int16Array,
    Uint32Array,
    Int32Array,
    Uint8ClampedArray,
    Float32Array,
    Float64Array
];

var set = new Set([1,2,3]);

var foo = {};
var bar = {};
var weak_set = new WeakSet();
weak_set.add(foo);
weak_set.add(bar);

var string = new String('123');

var map = new Map();
map.set(0, 'zero');
map.set(1, 'one');

var weak_map = new WeakMap();
weak_map.set(foo, 'foo');
weak_map.set(bar, 'bar');

var string = '123';

for (var constructor of typedArrayConstructors)
{
    void (constructor.from.length === 1);

    try {
      function f() {constructor.from.call(Array, []);}
    } catch (e) {
      void (e instanceof TypeError); 
    }

    void (constructor.from(set).toString() === '1,2,3');
    void (constructor.from(weak_set).toString() === '');

    if (constructor == Float32Array || constructor == Float64Array)
    {
        void (constructor.from(map).toString() === 'NaN,NaN');
    }
    else
    {
        void (constructor.from(map).toString() === '0,0');
    }

    void (constructor.from(weak_map).toString() === '');
    void (constructor.from(string).toString() === '1,2,3');

    try {
      function f() {constructor.from.call({}, []);}
    } catch (e) {
      void (e instanceof TypeError);
    }

    try {
      function f() {constructor.from.call([], []);}
    } catch (e) {
      void (e instanceof TypeError);
    }

    try {
      function f() {constructor.from.call(1, []);}
    } catch (e) {
      void (e instanceof TypeError);
    }

    try {
      function f() {constructor.from.call(undefined, []);}
    } catch (e) {
      void (e instanceof TypeError);
    }

    void (constructor.from([1,2,3,4]).toString() === '1,2,3,4');
    void (constructor.from([12,45]).toString() === '12,45');
    void (constructor.from(NaN).toString() === '');
    void (constructor.from(Infinity).toString() === '');

    void (constructor.from([4,5,6], x => x + 1).toString() === '5,6,7');
    void (constructor.from([2,4,8], x => x * 2).toString() === '4,8,16');

    try {
      constructor.from([1,2,3], x => {throw 5});
      void (false);
    } catch (e) {
      void (e === 5);
    }

    try {
      constructor.from([Symbol.match]);
      void (false);
    } catch (e) {
      void (e instanceof TypeError);
    }

    try {
      constructor.from([1,1,1], 'foo');
      void (false);
    } catch (e) {
      void (e instanceof TypeError);
    }

    try {
      function f() {constructor.from(null)}
    } catch (e) {
      void (e instanceof TypeError);
    }

    try {
      function f() {constructor.from(undefined);}
    } catch (e) {
      void (e instanceof TypeError);
    }

    var called = 0;
    var arr = [1,2,3];
    var obj = {};

    function testIterator() {
      called++;
      return arr[Symbol.iterator]();
    }

    var getCalled = 0;
    Object.defineProperty(obj, Symbol.iterator, {
      get: function() {
          getCalled++;
          return testIterator;
      },
    });

    void (constructor.from(obj).toString() === '1,2,3');
    void (called === 1);
    void (getCalled === 1);
}
