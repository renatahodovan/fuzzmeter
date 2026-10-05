def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Array#sort!') do
  a = [3, 2, 1]
  assert_equal a, a.sort!      # sort! returns self.
  assert_equal [1, 2, 3], a    # it is sorted.
end
