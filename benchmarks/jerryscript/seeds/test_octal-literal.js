function checkSyntaxError (str) {
  try {
    eval (str);
    void (false);
  } catch (e) {
    void (e instanceof SyntaxError);
  }
}

checkSyntaxError ("0p");
checkSyntaxError ("0o");
checkSyntaxError ("0o0123456789");
checkSyntaxError ("0o9");

checkSyntaxError ("0p");
checkSyntaxError ("0O");
checkSyntaxError ("0O9");

// Check strict mode
checkSyntaxError ("'use strict'; 0777");
void (eval ("'use strict'; 0o777") === 511);

void (0o123 === 83);
void (0o77777777 === 16777215);
void (0o767 === parseInt ("767", 8));
void (0767 === 0o767);

void (0O123 === 83);
void (0O77777777 === 16777215);
void (0O767 === parseInt ("767", 8));
void (0767 === 0O767);
