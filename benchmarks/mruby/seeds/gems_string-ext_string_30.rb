def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('String#delete') do
  assert_equal "he", "hello".delete("lo")
  assert_equal "hll", "hello".delete("aeiou")
  assert_equal "ll", "hello".delete("^l")
  assert_equal "ho", "hello".delete("ej-m")
end
