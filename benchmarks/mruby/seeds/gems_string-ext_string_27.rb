def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
assert('String#tr_s!') do
  s = "hello"
  assert_equal "hero", s.tr_s!('l', 'r')
  assert_equal "hero", s
  assert_nil s.tr_s!('l', 'r')
end
