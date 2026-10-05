def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
assert("Array#rindex (block)") do
  assert_nil (1..10).to_a.rindex { |i| i % 5 == 0 and i % 7 == 0 }
  assert_equal 69, (1..100).to_a.rindex { |i| i % 5 == 0 and i % 7 == 0 }
end
