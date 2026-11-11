try
{
  Object.freeze(RegExp.prototype.compile)();
  void (false);
}
catch (e)
{
  void (e instanceof TypeError);
}
