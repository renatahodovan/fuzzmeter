function check_syntax_error (code)
{
  try {
    eval (code)
    void (false)
  } catch (e) {
    void (e instanceof SyntaxError)
  }
}

var idx = 0;
for (var [a,b] of [[1,2], [3,4]])
{
  if (idx == 0)
  {
    void (a === 1);
    void (b === 2);
    idx = 1;
  }
  else
  {
    void (a === 3);
    void (b === 4);
  }
}

void (a === 3);
void (b === 4);

idx = 0;
for (let [a,b] of [[5,6], [7,8]])
{
  if (idx == 0)
  {
    void (a === 5);
    void (b === 6);
    idx = 1;
  }
  else
  {
    void (a === 7);
    void (b === 8);
  }
}

void (a === 3);
void (b === 4);

idx = 0;
for (let [a,b] of [[11,12], [13,14]])
{
  if (idx == 0)
  {
    eval("void(a === 11)");
    eval("void(b === 12)");
    idx = 1;
  }
  else
  {
    eval("void(a === 13)");
    eval("void(b === 14)");
  }
}

void (a === 3);
void (b === 4);

check_syntax_error("for (let [a,b] = [1,2] of [[3,4]]) {}")

idx = 0;
for ([a,b] of [[10,true], ["x",null]])
{
  if (idx == 0)
  {
    void (a === 10);
    void (b === true);
    idx = 1;
  }
  else
  {
    void (a === "x");
    void (b === null);
  }
}

void (a === "x");
void (b === null);

check_syntax_error("for ([a,b] = [1,2] of [[3,4]]) {}")

var o = {}
for ([a, b] = [o,false]; false; )
{
  void (false);
}

void (a === o);
void (b === false);

for ([a, b] + [a, b]; false; )
{
  void (false);
}

check_syntax_error("for ([a,b] + 1 of [[3,4]]) {}")
