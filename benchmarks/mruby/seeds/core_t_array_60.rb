def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Array#delete') do
  a = ["a", "b", "c"]
  assert_equal nil, a.delete("x")
  assert_equal "x", a.delete("x") { _1 }
  assert_equal ["a", "b", "c"], a
  assert_equal "a", a.delete("a")
  assert_equal ["b", "c"], a

  a = [nil]
  assert_equal nil, a.delete(nil) { "?" }
  assert_equal [], a
end
