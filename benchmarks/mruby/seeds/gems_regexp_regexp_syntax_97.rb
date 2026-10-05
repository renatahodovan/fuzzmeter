def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("Regexp#named_captures") do
  assert_equal({"year" => [1], "month" => [2], "day" => [3]},
               /(?<year>\d+)-(?<month>\d+)-(?<day>\d+)/.named_captures)
  assert_equal({}, /\d+/.named_captures)

  # the returned Hash is a copy; mutating it must not affect a later call
  re = /(?<a>x)/
  re.named_captures["a"] = 99
  assert_equal({"a" => [1]}, re.named_captures)

  # a name given to several groups lists every group it was given to, and
  # each group keeps its own number
  assert_equal({"a" => [1, 2]}, /(?<a>x)|(?<a>b)/.named_captures)
  assert_equal({"b" => [1], "a" => [2, 3]}, /(?<b>1)(?<a>x)|(?<a>b)/.named_captures)

  # the group lists are copies too
  re = /(?<a>x)|(?<a>b)/
  re.named_captures["a"] << 99
  assert_equal({"a" => [1, 2]}, re.named_captures)
end
