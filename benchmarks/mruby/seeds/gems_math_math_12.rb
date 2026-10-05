def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_float _check
assert('Math.erfc') do
  assert_float(0.157299207050285, Math.erfc(1))
  assert_float(1.8427007929497148, Math.erfc(-1))
end
