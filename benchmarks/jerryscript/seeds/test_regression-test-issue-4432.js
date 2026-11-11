function f(x,x,x) {
  return arguments[1];
}

void (f(1) === undefined);
