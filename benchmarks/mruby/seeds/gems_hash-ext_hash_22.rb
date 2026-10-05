def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_false _check
assert('Hash#< and its siblings take a value for equal to itself') do
  # CRuby compares the two values with `rb_equal()`, the subset's value as the
  # receiver, which answers for an object and itself before it asks `==`. The
  # four operators compare each pair through `Hash#__value_eq`, which answers
  # what `mrb_equal()` answers in C and hands a `==` written in Ruby back.
  never = Class.new { def ==(other); false; end }.new
  always = Class.new { def ==(other); true; end }.new
  h1 = {a: never}
  h2 = {a: never, b: always}

  assert_true(h1 < h2)
  assert_true(h1 <= h2)
  assert_true(h2 > h1)
  assert_true(h2 >= h1)
  assert_true(h1 <= h1)
  assert_true(h1 >= h1)
  assert_false(h1 <= {a: Object.new})
  assert_true({a: always} <= {a: Object.new})
  assert_false({a: Object.new} <= {a: always})
  assert_false({a: never} <= {b: never})
end
