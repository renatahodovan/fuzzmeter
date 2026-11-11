try {
 Reflect.construct (Date,);
 void (false);
} catch (e) {
 void (e instanceof TypeError);
}

try {
 Reflect.construct (Date, "2015-01-01");
 void (false);
} catch (e) {
 void (e instanceof TypeError);
}

try {
 Reflect.construct (Date, 1420070400000);
 void (false);
} catch (e) {
 void (e instanceof TypeError);
}

class MyDate extends Date {};
var d1= new MyDate();

void (Object.getPrototypeOf(d1) == MyDate.prototype)
