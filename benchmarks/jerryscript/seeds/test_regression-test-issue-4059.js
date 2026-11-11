try {
  new new Proxy(Function(), { get:String.fromCharCode })
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}
