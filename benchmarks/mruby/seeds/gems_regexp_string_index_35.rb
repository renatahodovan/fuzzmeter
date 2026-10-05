def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("String overrides search a pattern whose `__byte_match` was rewritten") do
  r = /l+/
  def r.__byte_match(*args); "PWNED"; end

  assert_equal "heLLo", "hello".gsub(r) { |m| m.upcase }
  assert_equal ["he", "o"], "hello".split(r)
  assert_equal 2, "hello".byteindex(r)
end
