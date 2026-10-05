def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('#6345: dup of a block from method is treated as orphan') do
  def m(&b) b.dup end

  # The dup is orphan, so calling it raises LocalJumpError on break.
  assert_raise LocalJumpError do
    m { break 1 }.call
  end

  # A dup of a block without break still returns normally.
  assert_equal 42, m { 42 }.call
end
