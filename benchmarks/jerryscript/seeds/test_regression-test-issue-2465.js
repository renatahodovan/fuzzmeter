var a = eval("Object.prototype[1] = 0;\
              Promise.all()")
a.catch(function(err) {
  void (err instanceof TypeError);
});
