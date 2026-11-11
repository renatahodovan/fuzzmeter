var a = 5;
var a = 6;
let b = 7;

void (a === 6);
void (this.a === 6);
void (b === 7);
void (this.b === undefined);

{
  let c;
  c = 8;

  {
    let c = 9;
    void (c === 9);
  }

  {
    function c() { return 10 }
    void (c() === 10);
  }

  void (c === 8);
}
void (typeof c === "undefined");
