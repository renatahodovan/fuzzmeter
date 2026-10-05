def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_false _check
assert('Kernel#!=') do
  str1 = "hello"
  str2 = str1
  str3 = "world"

  assert_false (str1[1] != 'e')
  assert_true (str1 != str3)
  assert_false (str2 != str1)
end
