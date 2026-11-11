function check_range_error(code)
{
  try {
    eval(code);
    void (false);
  } catch (e) {
    void (e instanceof RangeError);
  }
}

// Invalid cases

check_range_error("new Uint8Array(1e15)");
check_range_error("new Uint8Array(4294967296)");
check_range_error("new Uint8Array(4294967296 - 1)");
check_range_error("new Uint8Array(-1)");

// Valid cases
void ((new Uint8Array(3.5)).length === 3)
void ((new Uint8Array(-0.5)).length === 0)
