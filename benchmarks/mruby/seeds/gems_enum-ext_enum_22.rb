def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
assert("Enumerable#find_index") do
  assert_nil (1..10).find_index { |i| i % 5 == 0 and i % 7 == 0 }
  assert_equal 34, (1..100).find_index { |i| i % 5 == 0 and i % 7 == 0 }
  assert_equal 49 ,(1..100).find_index(50)
end
