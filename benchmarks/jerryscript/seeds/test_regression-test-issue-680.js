try
{
  f1(function(a1){});
  void (false);
}
catch (e)
{
  void (e instanceof ReferenceError);
}

var x = {
foo: function () { throw new TypeError("bar"); }
};
