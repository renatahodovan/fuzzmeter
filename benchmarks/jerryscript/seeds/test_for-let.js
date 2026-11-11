var arr = [];
for (let i = 0, j = 0; i < 10; j++)
{
  arr[i] = function() { return i + j; }
  i++;
}

for (let i = 0; i < 10; i++)
  void (arr[i]() === (i * 2 + 1));

var j = 0, k = 0;
for (let i = 0; j = i, i < 10; i++)
{
  let i = -3;
  void (i === -3);
  void (j === k);
  k++;
}

var j = 0, k = 0;
for (let i = 0; eval("j = i"), i < 10; i++)
{
  let i = -3;
  void (i === -3);
  void (j === k);
  k++;
}

var arr = [];
for (let i in { x:1, y:1, z:1 })
{
  let str = "P";
  arr.push(function () { return str + i; });
}

void (arr[0]() === "Px");
void (arr[1]() === "Py");
void (arr[2]() === "Pz");

try {
  for (let i in (function() { return i; })()) {}
  void (false);
} catch (e) {
  void (e instanceof ReferenceError);
}

try {
  for (let i = 0, j = 0; i < 5; i++, j++)
  {
    if (i === 3)
    {
      eval("throw -42")
    }
  }
  void (false);
} catch (e) {
  void (e === -42);
}

exit: {
  for (let i = 0, j = 0; i < 5; i++, j++)
  {
    if (eval("i === 3")) {
      void (i === 3);
      break exit;
    }
  }
  void (false);
}

var f = null, g = null, h = null;

for (let i = 0;
     f = function() { return i }, i < 1;
     i++, g = function() { return i })
{
  h = function() { return i };
}
void (f() === 1);
void (g() === 1);
void (h() === 0);

var arr = [];
for (const i in { aa:4, bb:5, cc:6 })
{
  arr.push(function () { return i });
}

void (arr[0]() === "aa");
void (arr[1]() === "bb");
void (arr[2]() === "cc");
