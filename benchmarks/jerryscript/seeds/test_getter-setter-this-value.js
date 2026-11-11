function Box(data) {
  this._data = data;
}

var box = new Box('=');

Object.defineProperty(Box.prototype, 'data', {
  get: function () {
    void (this === box);
    return this._data;
  },
  set: function (data) {
    void (this === box);
    this._data = data;
  }
});

void (box.data === '=');
box.data = '+';
void (box.data === '+');

function test_access(value, proto) {
  "use strict"

  Object.defineProperty(proto, 'test', {
    get: function () { void (this === value) },
    set: function () { void (this === value) }
  });

  value.test;
  value.test = undefined;
}

test_access ("str", String.prototype);
test_access (1, Number.prototype);
test_access (true, Boolean.prototype);
