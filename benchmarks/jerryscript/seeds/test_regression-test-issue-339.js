try
{
  eval ('var y = 4e;');
  void (false);
}
catch (e)
{
  void (e instanceof SyntaxError);
}
