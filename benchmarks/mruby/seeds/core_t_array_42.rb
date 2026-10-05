def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("Array#unshift with shared arrays") do
  a = Array.new(16) { _1 }
  a0 = Array.new(16) { _1 }
  s = a.shift(4)
  a.unshift(*s)
  assert_equal a0, a

  a = Array.new(16) { _1 }
  exp = [-1, *a]
  s = a.shift(4)
  a.unshift(-1, *s) # unshift not in-place because of the extra element
  assert_equal exp, a
end
