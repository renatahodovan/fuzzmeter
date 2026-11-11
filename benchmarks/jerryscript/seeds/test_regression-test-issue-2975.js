/* Import/export statements must be in the global scope. */
var eval = eval.bind();
try {
  eval('import { c } from "tests/jerry/es.next/module-export-01.mjs";');
  void (false);
} catch (e) {
  void (e instanceof SyntaxError);
}
