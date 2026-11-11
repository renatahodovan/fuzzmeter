class base {
  constructor (value) {
    this.member = value;
  }

  method () {
    return this.member;
  }
}

class sub {
  constructor (value) {
    this.member = value;
  }
}

var obj_base = new base (3);
var obj_sub = new sub (4);

void (base[Symbol.hasInstance](obj_base) === true);
void (base[Symbol.hasInstance](obj_sub) === false);

void (sub[Symbol.hasInstance](obj_base) === false);
void (sub[Symbol.hasInstance](obj_sub) === true);


class sub_c extends base {
  constructor (value) {
    super(value);
    this.member = value;
  }
}

var obj_sub_c = new sub_c (5);

void (base[Symbol.hasInstance](obj_sub_c) === true);

void (sub_c[Symbol.hasInstance](obj_base) === false);
void (sub_c[Symbol.hasInstance](obj_sub_c) === true);
