var str = 'something interesting';
var regexp = new RegExp('o*');
Object.defineProperty(regexp, 'exec', { 'get':  function () {throw 42}});

try {
  regexp.test(str);
  void (false);
} catch (e) {
  void (e === 42);  
}
