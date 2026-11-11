//
var buffer = new ArrayBuffer (16);
try {
 Reflect.construct (DataView, [buffer], 4, 13);
 void (false);
} catch (e) {
 void (e instanceof TypeError);
}

try {
 Reflect.construct (DataView, [buffer], 1);
 void (false);
} catch (e) {
 void (e instanceof TypeError);
}
class MyDataView extends DataView {};
var d1 = new MyDataView(buffer);

void (Object.getPrototypeOf(d1) == MyDataView.prototype)
