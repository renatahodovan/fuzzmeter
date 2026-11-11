try {
  typeof(a);
  let a;
  void (false);
} catch (e) {
  void (e instanceof ReferenceError);
}
