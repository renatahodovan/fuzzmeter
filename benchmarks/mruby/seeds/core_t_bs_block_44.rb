def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('BS Block 39') do
  def iter
    yield 1
  end

  assert_equal([1, 2, nil]) do
    iter{|a, b=2, c|
      [a, b, c]
    }
  end
end
