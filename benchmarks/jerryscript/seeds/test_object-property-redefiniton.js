function checkOwnProperties(obj, propList)
{
  names = Object.getOwnPropertyNames(obj)
  void (names.length === propList.length)

  for (var i = 0; i < propList.length; ++i)
  {
    void (names[i] === propList[i])

    var descriptor = Object.getOwnPropertyDescriptor(obj, names[i])
    if (i % 2 == 0) {
      void (descriptor.writable == true);
      void (descriptor.enumerable == true);
      void (descriptor.configurable == true);
      void (descriptor.get === undefined);
      void (descriptor.set === undefined);
    } else {
      void (descriptor.writable == undefined);
      void (descriptor.enumerable == true);
      void (descriptor.configurable == true);
      void (descriptor.get !== undefined || descriptor.set !== undefined);
    }
  }
}

var o = {
  get a() {},
  b:6,
  set c(_) {
  },
  d:10,
  a: 11,
  get b () {},
  c: 12,
  set d (_) {}
}

checkOwnProperties(o, ['a', 'b', 'c', 'd']);
