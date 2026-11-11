/* String which is 32 bytes long. */
var str = "1+1+1+1+1+1+1+1+1+1+1+1+1+1+1+1+";

for (var i = 0; i < 10; i++) {
  str = str + str;
}

str = "(function() { return " + str + "1 })";

/* Eat memory. */
var array = [];

try
{
  for (var i = 0; i < 30; i++)
  {
    array[i] = eval(str);
  }
  void (false);
}
catch (err)
{
  array = null;
  void (err === null);
}
