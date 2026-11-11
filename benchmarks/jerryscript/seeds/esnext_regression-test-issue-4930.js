try {
  eval(`class JSEtest {
      #test262;

      getPrivateReference() {
          return this.#test262;
      }

      setPrivateReference(value) {function    this.#test262 = value;
      }
      };
  `);
  void (false);
} catch (e) {
  void (e instanceof SyntaxError);
}
