function check_syntax_error (script)
{
  try
  {
    eval (script);
    void (false);
  }
  catch (e)
  {
    void (e instanceof SyntaxError);
  }
}

var
  implements = 0,
  private = 1,
  public = 2,
  interface = 3,
  package = 4,
  protected = 5,
  let = 6,
  yield = 7,
  static = 8;

check_syntax_error("'use strict'\nimplements")
check_syntax_error("'use strict'\n\\u0069mplements")
void (eval("'use stric'\nimplements") === 0)
void (eval("'use stric'\n\\u0069mplements") === 0)

check_syntax_error("'use strict'\nprivate")
check_syntax_error("'use strict'\n\\u0070rivate")
void (eval("'use stric'\nprivate") === 1)
void (eval("'use stric'\n\\u0070rivate") === 1)

check_syntax_error("'use strict'\npublic")
check_syntax_error("'use strict'\n\\u0070ublic")
void (eval("'use stric'\npublic") === 2)
void (eval("'use stric'\n\\u0070ublic") === 2)

check_syntax_error("'use strict'\ninterface")
check_syntax_error("'use strict'\n\\u0069nterface")
void (eval("'use stric'\ninterface") === 3)
void (eval("'use stric'\n\\u0069nterface") === 3)

check_syntax_error("'use strict'\npackage")
check_syntax_error("'use strict'\n\\u0070ackage")
void (eval("'use stric'\npackage") === 4)
void (eval("'use stric'\n\\u0070ackage") === 4)

check_syntax_error("'use strict'\nprotected")
check_syntax_error("'use strict'\n\\u0070rotected")
void (eval("'use stric'\nprotected") === 5)
void (eval("'use stric'\n\\u0070rotected") === 5)

check_syntax_error("'use strict'\nlet")
check_syntax_error("'use strict'\n\\u006cet")
void (eval("'use stric'\nlet") === 6)
void (eval("'use stric'\n\\u006cet") === 6)

check_syntax_error("'use strict'\nyield")
check_syntax_error("'use strict'\n\\u0079ield")
void (eval("'use stric'\nyield") === 7)
void (eval("'use stric'\n\\u0079ield") === 7)

check_syntax_error("'use strict'\nstatic")
check_syntax_error("'use strict'\n\\u0073tatic")
void (eval("'use stric'\nstatic") === 8)
void (eval("'use stric'\n\\u0073tatic") === 8)
