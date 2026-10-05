def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_nil _check
assert('BS Block 31') do
  def m
    yield
  end
  assert_nil m {|((*))|}
end
