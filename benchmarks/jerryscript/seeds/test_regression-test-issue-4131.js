var P = function (executor) {
  return new Promise (function () {
    executor (
      function () {},
      function () {
        throw new TypeError ();
      }
    );
  });
};

try {
  Promise.reject.call (P);
  void (false)
} catch (e) {
  void (e instanceof TypeError)
}

var P = function (executor) {
  return new Promise ( function() {
    executor(
      function () {
        throw new TypeError ();
      },
      function () {}
    );
  });
};

try {
  Promise.resolve.call(P);
  void (false)
} catch (e) {
  void (e instanceof TypeError)
}
