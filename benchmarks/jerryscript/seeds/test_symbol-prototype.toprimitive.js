var obj2 = {
    [Symbol.toPrimitive](hint) {
      if (hint == 'number') {
        return 10;
      }
      if (hint == 'string') {
        return 'hello';
      }
      return true;
    }
  };

  void (+obj2 === 10);
  void (`${obj2}` === "hello");
  void (obj2 + '' === "true");
