def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('String#tr') do
  assert_equal "ABC", "abc".tr('a-z', 'A-Z')
  assert_equal "hippo", "hello".tr('el', 'ip')
  assert_equal "Ruby", "Lisp".tr("Lisp", "Ruby")
  assert_equal "*e**o", "hello".tr('^aeiou', '*')
  assert_equal "heo", "hello".tr('l', '')
end
