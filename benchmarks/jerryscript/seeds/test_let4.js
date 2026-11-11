var g = -1;

function f1() {
  /* Function copied to var. */
  void (g === undefined);

  {
    void (g() === 1);
    function g() { return 1 };

    {
      eval("void (g() === 2)");
      function g() { return 2 };
    }

    void (g() === 1);
  }

  void (g() === 2);
}
f1();

function f2() {
  /* Function is not copied to var. */
  'use strict'
  void (g === -1);

  {
    void (g() === 1);
    function g() { return 1 };

    {
      eval("void (g() === 2)");
      function g() { return 2 };
    }

    void (g() === 1);
  }

  void (g === -1);
}
f2();

function f3() {
  /* Function hoisted as let. */
  void (g === -1);

  {
    let g = 1;

    {
      if (true)
      {
        void (g() === 2);

        if (true)
        {
          eval("void (g() === 2)");
        }

        function g() { return 2 };
      }

      void (g === 1);
    }

    void (g === 1);
  }

  void (g === -1);
}
f3();
