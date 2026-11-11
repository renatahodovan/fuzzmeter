function base (value) {
  this.member = value;
}

base.prototype.method = function () { return this.member; }

function sub (value) {
  this.member = value;
}

sub.prototype = base;


var obj_base = new base (3);
var obj_sub = new sub (4);

void (base[Symbol.hasInstance] (obj_base) === true);
void (base[Symbol.hasInstance] (obj_sub) === false);
void (Object[Symbol.hasInstance] (obj_base) === true);
void (Object[Symbol.hasInstance] (obj_sub) === true);
void (obj_base.method () === 3);

void (sub[Symbol.hasInstance] (obj_base) === false);
void (sub[Symbol.hasInstance] (obj_sub) === true);
void (obj_sub.method === undefined);

function sub_c (value) {
  this.member = value;
}

sub_c.prototype = Object.create (base.prototype)
sub_c.prototype.constructor = sub_c

var obj_sub_c = new sub_c (5);

void (base[Symbol.hasInstance] (obj_sub_c) === true);

void (sub_c[Symbol.hasInstance] (obj_base) === false);
void (sub_c[Symbol.hasInstance] (obj_sub_c) === true);
void (Object[Symbol.hasInstance] (obj_sub_c) === true);
void (Function.prototype[Symbol.hasInstance].call (sub_c, obj_sub_c) === true);

void (obj_sub_c.method () === 5);

void (base[Symbol.hasInstance] (3) === false);
void (Number[Symbol.hasInstance] (33) === false);
void (Number[Symbol.hasInstance] (new Number (33)) === true);
void (Object[Symbol.hasInstance] (44) === false);
void (Object[Symbol.hasInstance] (new Number (22)) === true);

void (base[Symbol.hasInstance] ('demo') === false);
void (String[Symbol.hasInstance] ('demo') === false);
void (String[Symbol.hasInstance] (new String ('demo')) === true);
void (Object[Symbol.hasInstance] ('demo') === false);
void (Object[Symbol.hasInstance] (new String ('demo')) === true);

void (base[Symbol.hasInstance] ([]) === false);
void (base[Symbol.hasInstance] ([1, 2]) === false);
void (Array[Symbol.hasInstance] ([1, 2]) === true);
void (Array[Symbol.hasInstance] (new Array(1, 2)) === true);
void (Object[Symbol.hasInstance] ([]) === true);
void (Object[Symbol.hasInstance] (new Array()) === true);

void (base[Symbol.hasInstance] (new RegExp('abc')) === false);
void (RegExp[Symbol.hasInstance] (/abc/) === true);
void (RegExp[Symbol.hasInstance] (new RegExp('abc')) === true);
void (Object[Symbol.hasInstance] (/abc/) === true);
