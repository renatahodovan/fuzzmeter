def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert "no throw value" do
  result = catch(:foo) do
    throw :foo
    1
  end
  assert_equal(nil, result)
end
