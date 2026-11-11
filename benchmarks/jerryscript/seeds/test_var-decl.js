void (x === undefined);
void (y === undefined);
void (z === undefined);
void (i === undefined);
void (j === undefined);
void (k === undefined);
void (q === undefined);
void (v === undefined);

eval ('var n');
eval ('var m = 1');

try
{
  x = p;
  void (false);
}
catch (e)
{
  void (e instanceof ReferenceError);
}

{
  var y;
}
var x = y;

do var z; while (0);

for (var i, j = function () {var p;}; i === undefined; i = null)
{
}

for (var q in {})
{
}

{ var v = 1 }

try
{
  var k
  l
  void (false)
}
catch (e)
{
  void (e instanceof ReferenceError);
}
