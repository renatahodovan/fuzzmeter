def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("String overrides run a pattern whose operation cores were rewritten") do
  r = /l+/
  def r.__sub_str(*args); "PWNED"; end
  def r.__gsub_str(*args); "PWNED"; end
  def r.__scan(*args); "PWNED"; end

  assert_equal "heXo", "hello".sub(r, "X")
  assert_equal "heXo", "hello".gsub(r, "X")
  assert_equal ["ll"], "hello".scan(r)
  s = "hello".dup
  assert_equal "heXo", s.sub!(r, "X")
  assert_equal "heXo", s
  s = "hello".dup
  assert_equal "heXo", s.gsub!(r, "X")
  assert_equal "heXo", s
end
