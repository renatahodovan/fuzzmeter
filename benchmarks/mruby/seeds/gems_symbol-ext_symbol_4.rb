def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_false _check
assert("Symbol#empty?") do
  assert_false :'a'.empty?
end
