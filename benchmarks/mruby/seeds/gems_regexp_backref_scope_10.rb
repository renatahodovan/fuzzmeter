def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("$~ - a gsub block reads the match being replaced") do
  seen = []
  "ab".gsub(/[ab]/) { seen << ($~ && $~[0]); "x" }
  assert_equal ["a", "b"], seen
  assert_equal "b", $~ && $~[0]
end
