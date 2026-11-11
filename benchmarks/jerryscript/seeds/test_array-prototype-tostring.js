// Our own join method if the internal join is not implemented.
function join(sep)
{
  sep = sep ? sep : ",";
  var result = "";

  for (var i = 0; i < this.length; ++i) {
    result += this[i];
    if (i + 1 < this.length) {
      result += sep;
    }
  }

  return result;
}

// Force fallback to object.prototype.toString()
Array.prototype.join = 1;

void ([1].toString() === "[object Array]");

Array.prototype.join = join;

void ([1, 2].toString() === "1,2");

var test = [1,2,3];
test.join = function() { throw ReferenceError ("foo"); };

try {
  test.toString();

  void (false);
} catch (e) {
  void (e.message === "foo");
  void (e instanceof ReferenceError);
}


// Test if the join returns a ReferenceError
var arr = [1,2]
Object.defineProperty(arr, 'join', { 'get' : function () {throw new ReferenceError ("foo"); } });
try {
  arr.toString();

  void (false);
} catch (e) {
  void (e.message === "foo");
  void (e instanceof ReferenceError);
}
