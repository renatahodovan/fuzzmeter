/* This test must be left unchanged - testing JerryScript crash */

try
{
  var s = 'void(String.raw`\\`)\n// `';
  eval (s)
  asserts(false)
}
catch (error)
{
}
