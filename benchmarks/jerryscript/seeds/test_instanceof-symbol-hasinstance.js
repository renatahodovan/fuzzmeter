function NoParent () { }

Object.defineProperty (NoParent, Symbol.hasInstance, {
    value: function (arg) { return false; }
});

var obj = new NoParent ();

void ((obj instanceof NoParent) === false);

try {
  Object.defineProperty (NoParent, Symbol.hasInstance, {
    value: function (arg) { return true; }
  });
  void (false)
} catch (ex) {
  void (ex instanceof TypeError);
}


function PositiveNumber () { }

Object.defineProperty (PositiveNumber, Symbol.hasInstance, {
    value: function (arg) { return (arg instanceof Number) && (arg >= 0); }
})

var num_a = new Number (33);
var num_b = new Number (-50);

void ((num_a instanceof PositiveNumber) === true);
void ((num_b instanceof PositiveNumber) === false);


function ErrorAlways () { }

Object.defineProperty (ErrorAlways, Symbol.hasInstance, {
    value: function (arg) { throw new URIError ("ErrorAlways"); }
})

try {
  (new Object ()) instanceof ErrorAlways;
  void (false);
} catch (ex) {
  void (ex instanceof URIError);
}


function NonCallable () { }

Object.defineProperty (NonCallable, Symbol.hasInstance, { value: 11 });

try {
  (new Object ()) instanceof NonCallable;
  void (false);
} catch (ex) {
  void (ex instanceof TypeError);
}


function ErrorGenerator () { }

Object.defineProperty (ErrorGenerator, Symbol.hasInstance, {
    get: function () { throw new URIError ("ErrorGenerator"); }
});

try {
  (new Object ()) instanceof ErrorGenerator;
  void (false);
} catch (ex) {
  void (ex instanceof URIError);
}
