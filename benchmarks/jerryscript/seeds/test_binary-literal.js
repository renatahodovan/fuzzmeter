function checkSyntaxError (str) {
  try {
    eval(str);
    void (false);
  } catch (e) {
    void (e instanceof SyntaxError);
  }
}

// Test with invalid literals
checkSyntaxError("0c");
checkSyntaxError("0b");
checkSyntaxError("0b0123456");
checkSyntaxError("0b2");

checkSyntaxError("0C");
checkSyntaxError("0B");
checkSyntaxError("0B2");

checkSyntaxError("000b01010101");
checkSyntaxError("010b01010101");
checkSyntaxError("11 0b01010101");

// Test with valid literals
void (0b111 === 7);
void (0b111110111 === 503);
void (0b111101010101 === 3925);
void (0b00000000000001 === 1);
void (0b00000000000000 === 0);
void (0b1101001 === parseInt ("1101001", 2));

void (0B111 === 7);
void (0B111110111 === 503);
void (0B111101010101 === 3925);
void (0B00000000000001 === 1);
void (0B00000000000000 === 0);
void (0B1101001 === parseInt ("1101001", 2));
