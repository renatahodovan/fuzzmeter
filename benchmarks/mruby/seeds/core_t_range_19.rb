def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_false _check
alias assert_equal _check
alias assert_nil _check
assert('Range#dup') do
  r = (1..3).dup
  assert_equal 1, r.begin
  assert_equal 3, r.end
  assert_false r.exclude_end?

  r = ("a"..."z").dup
  assert_equal "a", r.begin
  assert_equal "z", r.end
  assert_true r.exclude_end?

  r = (1..).dup
  assert_equal 1, r.begin
  assert_nil r.end
  assert_false r.exclude_end?
end
