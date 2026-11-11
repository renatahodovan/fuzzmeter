var target = Object.create(null);
var p = new Proxy(target, {
  defineProperty: function() {
    return true;
  }
});

Object.preventExtensions(p);

try {
  p.prop = null;
  void (false)
}
catch(e)
{
  void (e instanceof TypeError)
}
