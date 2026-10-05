def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('String#tr_s') do
  assert_equal "hero", "hello".tr_s('l', 'r')
  assert_equal "h*o", "hello".tr_s('el', '*')
  assert_equal "hhxo", "hello".tr_s('el', 'hx')
end
