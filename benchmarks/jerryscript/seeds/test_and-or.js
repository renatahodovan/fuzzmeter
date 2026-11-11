function fail() {
  void (0);
  return true;
}

if (false && fail()) {
  void (0);
}

if (true && false && fail()) {
  void (0);
}

if (true || fail()) {
} else {
  void (0);
}

if (false || true || fail()) {
} else {
  void (0);
}
