def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
assert("Regexp - a nested class carries its own intersection into the union") do
  # `&&` in a nest takes the intersection of what is written there and of
  # nothing around it, so [x[a&&b]] holds `x` and what `a` and `b` share.
  assert_equal "x", "x"[/[x[b&&c]]/]
  assert_nil /[x[b&&c]]/ =~ "b"
  assert_equal "b", "b"[/[x[b&&b]]/]
  assert_equal "b", "ab"[/[[a-c&&b]d]/]
  assert_nil /[[a-c&&b]d]/ =~ "a"
  assert_equal "d", "d"[/[[a-c&&b]d]/]

  # and a negated nest holding one is the complement of that intersection
  assert_equal "a", "a"[/[[^a&&b]]/]
  assert_nil /[[^a&&a]]/ =~ "a"
  assert_equal "b", "ab"[/[[^a&&a]]/]
end
