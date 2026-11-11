var was_then = false, was_else = false;

if (true) {
  was_then = true;
} else {
  was_else = true;
}

void (was_then && !was_else);

was_then = false;
was_else = false;

if (false) {
  was_then = true;
} else {
  was_else = true;
}

void (was_else && !was_then);
