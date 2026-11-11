// helper function - simple implementation
Array.prototype.equals = function (array) {
  if (this.length != array.length)
    return false;

  for (var i = 0; i < this.length; i++) {
    if (this[i] instanceof Array && array[i] instanceof Array) {
      if (!this[i].equals(array[i]))
        return false;
      }
      else if (this[i] != array[i]) {
        return false;
    }
  }

  return true;
}
// various checks on flat prototype
void ([1, 4, 9].flat(2).equals([1, 4, 9]))
void ([[4,9]].flat(0).equals([[4,9]]))
void ([[4,9]].flat(1).equals([4,9]))
void ([1, 4, [9,3,[2,4,[3,4]]]].flat(5).equals([1, 4, 9, 3, 2, 4, 3, 4]));

var array1 = [1,3,4]
var array2 = [array1,array1]
void (array2.flat(1).equals([1,3,4,1,3,4]))
void (array2.flat(0).equals([[1,3,4],[1,3,4]]))

var array3 = [array2]
void (array3.flat(0).equals([[[1,3,4],[1,3,4]]]))
void (array3.flat(1).equals([[1,3,4],[1,3,4]]))
void (array3.flat(2).equals([1,3,4,1,3,4]))

var array4 = []
void (array4.flat(10).equals([]))

var array5 = [null, array4]
void (array5.flat(10).equals([null]))

// various checks on flatMap Prototype
void ([1, 2, 3, 4].flatMap(x => [x, x * 2]).equals([1,2,2,4,3,6,4,8]))
void ([1, 2, 3, 4].flatMap(x => [x, x * x]).equals([1,1,2,4,3,9,4,16]))
void (array1.flatMap(x => [x, x * 2]).equals([1,2,3,6,4,8]))
void (array4.flatMap(x => [x, x * 2]).equals([]))

function check_flat (map, depth)
{
  try {
    map.flat (depth)
    void (false)
  } catch (e) {
    void (e instanceof TypeError);
  }
}

function check_flat_map (map, mapper)
{
  try {
    map.flatMap (mapper)
    void (false)
  } catch (e) {
    void (e instanceof TypeError);
  }
}

// invalid depth
check_flat ([1,2], Symbol())

// constructor is null
var a = new Array();
a.constructor = null;
check_flat (a,1)

// callback is not object
check_flat_map ([1,2], null)

// constructor is null
check_flat_map (a,x => [x, x * x])

// "0" get is a TypeError
var array_2 = [1,2]
Object.defineProperty (array_2, '0', { 'get' : function () { throw new TypeError (); } });
check_flat (array_2, 1)
check_flat_map (array_2,x => [x, x * x])

// "0" is not Array and throw error
var revocable = Proxy.revocable ({}, {});
var proxy = revocable.proxy;
revocable.revoke();
var array_3 = [proxy,2]
check_flat (array_3, 1)

// second call of FlattenIntoArray return with a error
var array_4_1 = [1,2]
Object.defineProperty (array_4_1, '0', { 'get' : function () { throw new TypeError (); } });
var array_4 = [array_4_1,1,2]
check_flat (array_4, 1)

// unable to add new property
var array_5 = [array_2,1,2]
check_flat (array_2, 1)

var A = function(_length) {
  Object.defineProperty(this, "0", {
    writable: true,
    configurable: false,
  });
};

var arr = [1];
arr.constructor = {};
arr.constructor[Symbol.species] = A;

check_flat_map (arr, A)

// element value is not found
var array_6 = []
array_6.length = 2
array_6.flat()

// mapped function is error
var array_7 = [1,2]
var f = function () {
  throw new TypeError()
}
check_flat_map (array_7, f)

var obj = new Proxy ([], { get(t, p, r) {
  if (p === 'length') {
    throw new TypeError();
  }
}})
