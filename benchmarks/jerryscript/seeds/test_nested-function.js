function f1()
{
  function f2()
    {
      void (k > 0);
      void (i < 10000);

      if(--k == 0)
        {
          return;
        }

      f2();
    }

  k = 17;

  f2();
}

var k;
var i;

for(i = 0; i < 100; i++)
{
  f1();
}
