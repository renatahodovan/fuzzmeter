v_0 = /(?!(?!l{666,}))/;

try
{
  v_0.exec("llllllllllllllllllllllllllllllllllllllllllllllllllllllllllllllllllllllllllllllllllllllllllllllllll");
}
catch (e)
{
  void (e instanceof RangeError);
  void (e.message === "RegExp executor steps limit is exceeded.");
}
