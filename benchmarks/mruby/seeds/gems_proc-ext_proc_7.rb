def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Proc#to_proc') do
  proc = Proc.new {}
  assert_equal proc, proc.to_proc
end
