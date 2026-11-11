var str1 = "ab";
var str2 = "cd";
void (str1.localeCompare(str1) === 0);
void (str1.localeCompare(str2) === -1);
void (str2.localeCompare(str1) === 1);

var x = "32";
var y = "-32";
void (y.localeCompare(-31) === 1);
void (y.localeCompare("") === 1);
void (y.localeCompare(-32) === 0);
void (x.localeCompare(33) === -1);
void (x.localeCompare() === -1);
void (x.localeCompare(null) === -1);
void (x.localeCompare(NaN) === -1);
void (x.localeCompare(Infinity) === -1);
void (x.localeCompare(-Infinity) === 1);

var array1 = ["1", 2];
var array2 = [3, 4];
void (String.prototype.localeCompare.call(42, array1) === 1);
void (String.prototype.localeCompare.call(array1, null) === -1);
void (String.prototype.localeCompare.call(array1, array1) === 0);
void (String.prototype.localeCompare.call(array1, array2) === -1);
void (String.prototype.localeCompare.call(array2, array1) === 1);

try {
  var res = String.prototype.localeCompare.call(null, 0);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  var res = String.prototype.localeCompare.call();
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}
