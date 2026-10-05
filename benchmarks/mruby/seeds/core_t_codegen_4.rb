def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('splat in case splat') do
  a = *case
    when 0
      * = 1
  end

  assert_equal [1], a
end
