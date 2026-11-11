try {
  [...RegExp.$.$] = String();
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

var o = { a : { b : { c : { d: { e : { } } } } } };

[...o.a.b.c.d.e] = "foo";

void (o.a.b.c.d.e.length === 3);
void (o.a.b.c.d.e[0] === "f");
void (o.a.b.c.d.e[1] === "o");
void (o.a.b.c.d.e[2] === "o");

[o.a.b.c.d.e] = "foo";

void (o.a.b.c.d.e === "f");

[this.o.a.b.c.d.e] = "bar";
void (this.o.a.b.c.d.e === "b");

[...this.o.a.b.c.d.e] = "bar";
void (this.o.a.b.c.d.e.length === 3);
void (this.o.a.b.c.d.e[0] === "b");
void (this.o.a.b.c.d.e[1] === "a");
void (this.o.a.b.c.d.e[2] === "r");
