/* Test if the ToPropertyKey operation calls the @@ToPrimitive symbol */

var obj_A = {};
var sym = Symbol();

var toprimitive_called = 0;

var wrap = {
    [Symbol.toPrimitive]: function() {
        toprimitive_called++;
        return sym;
    }
};

/* <object>.hasOwnProperty calls the ToPropertyKey operation */
void (obj_A.hasOwnProperty (wrap) === false);
void (toprimitive_called === 1);

/* "in" operator calls the ToPropertyKey operation */
void ((wrap in obj_A) === false);
void (toprimitive_called === 2);

obj_A[sym] = 0;

/* <object>.hasOwnProperty calls the ToPropertyKey operation */
void (obj_A.hasOwnProperty (wrap) === true);
void (toprimitive_called === 3);

/* "in" operator calls the ToPropertyKey operation */
void ((wrap in obj_A) === true);
void (toprimitive_called === 4);


var obj_B = {};

/* <object>.hasOwnProperty calls the ToPropertyKey operation */
void (obj_B.hasOwnProperty (wrap) === false);
void (toprimitive_called === 5);

/* Object.defineProperty calls the ToPropertyKey operation */
Object.defineProperty (obj_B, wrap, {
  value: -1,
  enumerable: false,
  configurable: true,
  writable: true
});
void (toprimitive_called === 6);

void (obj_B[sym] === -1);

/* Object.getOwnPropertyDescriptor calls the ToPropertyKey operation */
var desc = Object.getOwnPropertyDescriptor (obj_B, wrap);
void (toprimitive_called === 7);

void (desc.value === -1);
void (desc.enumerable === false);
void (desc.configurable === true);
void (desc.writable === true);

/* Reflect.get calls the ToPropertyKey operation */
void (Reflect.get (obj_B, wrap) === -1);
void (toprimitive_called === 8);

/* Reflect.deleteProperty calls the ToPropertyKey operation */
void (Reflect.deleteProperty (obj_B, wrap) === true);
void (toprimitive_called === 9);

/* Reflect.has calls the ToPropertyKey operation */
void (Reflect.has (obj_B, wrap) === false);
void (toprimitive_called === 10);

/* Reflect.defineProperty calls the ToPropertyKey operation */
Reflect.defineProperty (obj_B, wrap, {
  value: 50,
  enumerable: false,
  configurable: true,
  writable: true
});

void (toprimitive_called === 11);

/* Reflect.getOwnPropertyDescriptor calls the ToPropertyKey operation */
var desc_B = Reflect.getOwnPropertyDescriptor (obj_B, wrap);
void (toprimitive_called === 12);

void (desc_B.value === 50);
void (desc_B.enumerable === false);
void (desc_B.configurable === true);
void (desc_B.writable === true);

/* Delete calls the ToPropertyKey operation */
delete obj_B[wrap];
void (toprimitive_called === 13);

/* Get calls the ToPropertyKey operation */
void (obj_B[wrap] === undefined);
void (toprimitive_called === 14);

/* Computed property calls the ToPropertyKey operation */
var obj_C = {
    [wrap]: function() { return 100; }
};
void (toprimitive_called === 15);
void (obj_C[sym]() === 100);

/* Setter/Getter will each call the ToPropertyKey operation */
var obj_D = {
    get [wrap] () { return 150; },
    set [wrap] (value) { }
};
void (toprimitive_called === 17);
void (obj_D[sym] === 150);
