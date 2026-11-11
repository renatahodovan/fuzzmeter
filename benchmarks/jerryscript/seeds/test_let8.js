void (typeof A === "undefined");

{
  class A {};

  {
    let A = 6;

    void (A === 6);
  }

  void (typeof A === "function");
}

void (typeof A === "undefined");

{
  let A = 5;
  {
    {
      class A {};

      void (typeof A === "function");
    }

    void (A === 5);
  }
}

void (typeof A === "undefined");

{
  let A = 5;
  {
    {
      class A {};

      eval ('void (typeof A === "function")');
    }

    eval ('void (A === 5)');
  }
}
