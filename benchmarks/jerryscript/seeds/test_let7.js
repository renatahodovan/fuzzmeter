void (typeof f === "undefined");

function g() { return 6; }

switch (g()) {
case f():

  let g = 9;

  void (g === 9);

  function f() { return 6; }
  break;

default:
  void (false);
}

void (f() === 6);

switch (g()) {
case f() - 2:

  let g = 9;

  void ((function() { return g + f(); })() === 17);

  function f() { return 8; }
  break;

default:
  void (false);
}

void (f() === 8);

switch (g()) {
case g() + 5:
  {
    let g = 4;
    void (g == 4);
  }
  break;

default:
  /* If the declaration is not "executed", it has no effect */
  function g() { return 1; }
  void (false);
}

void (g() === 6);

switch (g()) {
case g() * 2:
  {
    let g = 4;
    void (g == 4);
    eval();
  }

  function g() { return 3; }
  break;

default:
  void (false);
}

void (g() === 3);
