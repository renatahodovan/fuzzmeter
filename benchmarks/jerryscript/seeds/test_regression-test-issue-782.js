try
{
  String.prototype.search(RegExp.prototype);
  void (false);
}
catch (e)
{
  void (e instanceof TypeError);
}
