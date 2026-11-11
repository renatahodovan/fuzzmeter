eval = class extends SyntaxError {
  constructor() {
      super()
  }
}

try {
  eval()
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}
