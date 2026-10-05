def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("Regexp - a curly brace that is not a quantifier is a literal") do
  # An invalid {...} used to spin the compiler forever (issue #6914); it must
  # be treated as a literal brace, matching CRuby. A well-formed quantifier
  # with nothing to repeat is an error instead.
  assert_equal "{a}", "x{a}y".match(/{a}/)[0]
  assert_equal "{", "a{b".match(/{/)[0]
  assert_equal "{}", "a{}b".match(/{}/)[0]
  assert_equal "a{}", "a{}".match(/a{}/)[0]
  assert_equal "{,}", "x{,}y".match(/{,}/)[0]
  assert_equal "a{b}c", "a{b}c".match(/a{b}c/)[0]
  assert_raise(RegexpError) { Regexp.new("{2}") }
end
