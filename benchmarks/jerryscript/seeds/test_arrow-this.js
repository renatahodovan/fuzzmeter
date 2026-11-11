var o = {
  x: 13,

  f: function()
  {
    return () => this.x + 1
  },

  g: function()
  {
    return function() {
      return this.x + 1
    }
  }
}

void (o.f().call(o) === 14);
void (o.g().call(o) === 14);

void (o.f()() === 14);

var o2 = { x:4, f:o.f(), g:o.g() }

void (o2.f() === 14);
void (o2.g() === 5);
