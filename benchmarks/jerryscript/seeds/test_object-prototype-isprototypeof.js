function Function_A() { }
function Function_B() { }
Function_B.prototype = new Function_A();

function Function_C() { }
Function_C.prototype = new Function_B();

function Function_D() { }
Function_D.prototype = new Function_C();

var d_instance = new Function_D();

void (Function_A.prototype.isPrototypeOf (d_instance) === true)
void (Function_A.prototype.isPrototypeOf (Array) === false)


void (Function_A.prototype.isPrototypeOf.call(0, 0) === false);
void (Function_A.prototype.isPrototypeOf.call(Function_A, 0) === false);

void (Function.prototype.isPrototypeOf (Object) === true)
