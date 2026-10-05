def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_nil _check
assert('BS Block [ruby-dev:31160]') do
  def m
    yield
  end
  assert_nil m {|(v,(*))|}
end
