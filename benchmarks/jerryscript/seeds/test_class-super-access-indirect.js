class Base {
  constructor () {
    this.parent_value = 100;
  }

  parent_value () {
    return this.parent_value;
  }

  parent_value_arg (a, b, c) {
    if (c) {
      return this.parent_value + a + b + c;
    } else if (b) {
      return this.parent_value + a + b;
    } else {
      return this.parent_value + a;
    }
  }

  method () {
    return {
      method: function (a, b, c, d, e) { return -50 + a + b + c + d + e; }
    }
  }
}

class Target extends Base {
  constructor () {
    super ();
    this.parent_value = -10;
  }

  parent_value () {
    throw new Error ('(parent_value)');
  }

  parent_value_indirect () {
    return super.parent_value.call (this);
  }

  parent_value_indirect_arg (a, b, c) {
    if (c) {
      return super.parent_value_arg.call (this, a, b, c);
    } else if (b) {
      return super.parent_value_arg.call (this, a, b);
    } else {
      return super.parent_value_arg.call (this, a);
    }
  }

  method () {
    throw new Error ("(method)");
  }

  parent_method_dot () {
    return super.method.call (this).method (1, 2, 3, 4, 5)
  }

  parent_method_index() {
    return super['method'].call (this)['method'] (1, 2, 3, 4, 5);
  }
}


var obj = new Target();

void (obj.parent_value_indirect () === -10);
void (obj.parent_value_indirect_arg (1) === -9);
void (obj.parent_value_indirect_arg (1, 2) === -7);
void (obj.parent_value_indirect_arg (1, 2, 3) === -4);

try {
  obj.parent_value ();
  void (false);
} catch (ex) {
  /* 'obj.parent_value is a number! */
  void (ex instanceof TypeError);
}

void (obj.parent_method_dot () === -35);
void (obj.parent_method_index () === -35);

try {
  obj.method();
  void (false);
} catch (ex) {
  void (ex.message === '(method)');
}

var demo_object = {
  parent_value: 1000,
  method: function () {
    throw new Error ('Very bad!');
  }
}

void (obj.parent_value_indirect_arg.call (demo_object, 1) === 1001);
void (obj.parent_value_indirect_arg.call (demo_object, 1, 2) === 1003);

void (obj.parent_method_dot.call (demo_object) === -35);
