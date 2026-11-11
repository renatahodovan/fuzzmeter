function check_syntax_error (code) {
  try {
    eval(code);
    void (false);
  } catch (e) {
    void (e instanceof SyntaxError);
  }
}

check_syntax_error ("function eval () {'use strict';}");
check_syntax_error ("function f (eval) {'use strict';}");
check_syntax_error ("function arguments () {'use strict';}");
check_syntax_error ("function f (arguments) {'use strict';}");

check_syntax_error ("(function eval () {'use strict';})");
check_syntax_error ("(function f (eval) {'use strict';})");
check_syntax_error ("(function arguments () {'use strict';})");
check_syntax_error ("(function f (arguments) {'use strict';})");
