try {
  (function() {
    function decl() {}
  })();
  decl();
  void (false);
} catch (e) {
  void (e instanceof ReferenceError);
}

try {
  var o = {
    get p() {
      function decl() {
      }
    }
  };
  decl();
  void (false);
} catch (e) {
  void (e instanceof ReferenceError);
}
