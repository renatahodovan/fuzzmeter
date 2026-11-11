try
{
  void ({toString: function() { throw new TypeError("foo"); }}, []);
  void (false);
}
catch (e)
{
  void (e instanceof TypeError);
  void (e.message === "foo");
}
