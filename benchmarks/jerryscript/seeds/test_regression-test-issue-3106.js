var symbol = Symbol();
var arr = [{}];
with (arr.pop()){
    arr.push(symbol.valueOf());
}

try {
  arr.length = String.fromCharCode(Object.freeze(arr));
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}
