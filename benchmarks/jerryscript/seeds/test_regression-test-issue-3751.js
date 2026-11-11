try {
  eval(`for (let i in {
            id_0: 1
        })

        (function() {
                i
        `);
  void (false);
} catch (e) {
  void (e instanceof SyntaxError);
}
