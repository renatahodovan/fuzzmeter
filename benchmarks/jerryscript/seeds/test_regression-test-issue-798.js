var a = {}, b = 0;

while (a[b]) {
  void (false);
}

for ( ; a[b]; ) {
  void (false);
}

var flag = false;
do
{
  void (!flag);
  flag = true;
} while (a[b]);

a = { };
a.b = { c : 1 };

with (a.b)
{
  void (c === 1);
}
