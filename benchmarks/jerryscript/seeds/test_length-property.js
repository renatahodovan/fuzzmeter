var builtin_objects = [
  Array,
  ArrayBuffer,
  Boolean,
  DataView,
  Date,
  Error,
  EvalError,
  Function,
  Map,
  Number,
  Object,
  Promise,
  RangeError,
  ReferenceError,
  RegExp,
  Set,
  SharedArrayBuffer,
  String,
  Symbol,
  SyntaxError,
  TypeError,
  URIError,
  WeakMap,
  WeakSet,
];

var builtin_typedArrays = [
  Float32Array,
  Float64Array,
  Int16Array,
  Int32Array,
  Int8Array,
  Uint16Array,
  Uint32Array,
  Uint8Array,
  Uint8ClampedArray,
];


(function () {
  /* each length property is configurable */
  var desc;
  
  for (obj of builtin_objects) {
    desc = Object.getOwnPropertyDescriptor(obj, 'length');                                                                                                                    
    void (desc.writable === false);
    void (desc.enumerable === false);
    void (desc.configurable === true);
  }
  
  for (ta of builtin_typedArrays) {
    desc = Object.getOwnPropertyDescriptor(ta, 'length');                                                                                                                    
    void (desc.writable === false);
    void (desc.enumerable === false);
    void (desc.configurable === true);
  }
})();

(function () {
  /* each length property can be deleted */
  for (obj of builtin_objects) {
    void (obj.hasOwnProperty('length') === true);
    void (delete obj.length);
    void (obj.hasOwnProperty('length') === false);
  }

  for (ta of builtin_typedArrays) {
    void (ta.hasOwnProperty('length') === true);
    void (delete ta.length);
    void (ta.hasOwnProperty('length') === false);
  }
})();

(function () {
  /* test length property of builtin function */
  for (obj of builtin_objects) {
    var property_names = Object.getOwnPropertyNames(obj);
    for (var name of property_names) {
      if (typeof obj[name] == 'function') {
        var func = obj[name];
        var desc = Object.getOwnPropertyDescriptor(func, 'length');
        void (desc.writable === false);
        void (desc.enumerable === false);
        void (desc.configurable === true);

        void (func.hasOwnProperty('length') === true);
        void (delete func.length);
        void (func.hasOwnProperty('length') === false);
      }
    }
  }
})();

(function () {
  /* test length property of function objects */
  var normal_func = function () {};
  var arrow_func = () => {};
  var bound_func = normal_func.bind({});
  var nested_bound_func = arrow_func.bind().bind(1);

  var functions = [normal_func, arrow_func, bound_func, nested_bound_func];

  for (func of functions) {
    var desc = Object.getOwnPropertyDescriptor(func, 'length');
    void (desc.writable === false);
    void (desc.enumerable === false);
    void (desc.configurable === true);
  }

  for (func of functions) {
    void (func.hasOwnProperty('length') === true);
    void (delete func.length);
    void (func.hasOwnProperty('length') === false);
  }
})();

(function() {
  /* changing the length of f affects the bound function */
  function f(a,b,c) {}
  Object.defineProperty(f, "length", { value: 30 });
  var g = f.bind(1,2)
  void (g.length === 29);
})();

(function() {
  /* changing the length of f does not affect the bound function */
  function f(a,b,c) {}
  var g = f.bind(1,2)
  Object.defineProperty(f, "length", { value: 30 });
  void (g.length === 2);
})();
