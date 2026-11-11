try
{
  eval ('\xbf\x0a\x0a');
  void (false);
}
catch (e)
{
  void (e instanceof SyntaxError);
}
