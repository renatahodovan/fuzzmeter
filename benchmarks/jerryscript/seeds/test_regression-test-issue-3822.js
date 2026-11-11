try {
  eval(`function f ({array, 'a', { value: 'foo', enumerable: true } : 36}){}`);
  void (false);
} catch (e) {
  void (e instanceof SyntaxError);
}
