// few valid numeric separators
void (1_1 == 11)
void (0x11_11 == 4369)
void (0b11_11 == 15)
void (0o11_11 == 585)
void (1_1n == 11n)
void (100_001.11_00 == 100001.11)
void (0x11_11n == 4369n)

// checker functions

function invalid_numeric_separator (expression)
{
  try {
    var a = eval (expression)
    void (false)
  } catch (e) {
    void (true)
  }
}

// few invalid numeric separators
invalid_numeric_separator ("_1_1")
invalid_numeric_separator ("1__1")
invalid_numeric_separator ("1_1_n")
invalid_numeric_separator ("1_1n_")
invalid_numeric_separator ("0b_11")
invalid_numeric_separator ("0x_11")
invalid_numeric_separator ("0o_11")
invalid_numeric_separator ("0_0.123")
