def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_nothing_raised _check
assert('Kernel#dup class') do
  assert_nothing_raised do
    Array.dup.new(200)
    Range.dup.new(2, 3)
    String.dup.new("a"*50)
  end
end
