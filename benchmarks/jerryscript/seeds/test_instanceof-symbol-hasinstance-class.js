class NoParent {
  static [Symbol.hasInstance] (arg) {
    return false;
  }
}

var obj = new NoParent ();

void ((obj instanceof NoParent) === false);

class PositiveNumber {
  static [Symbol.hasInstance] (arg) {
    return (arg instanceof Number) && (arg >= 0);
  }
}

var num_a = new Number (33);
var num_b = new Number (-50);

void ((num_a instanceof PositiveNumber) === true);
void ((num_b instanceof PositiveNumber) === false);


class ErrorAlways {
  static [Symbol.hasInstance] (arg) {
    throw new URIError("ErrorAlways");
  }
}

try {
  (new Object ()) instanceof ErrorAlways;
  void (false);
} catch (ex) {
  void (ex instanceof URIError);
}
