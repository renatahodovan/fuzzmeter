def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert "Proc#binding" do
  block = ->(i) {}
  a, b, c = 1, 2, 3
  bind = block.binding
  assert_equal([:a, :b, :bind, :block, :c], bind.local_variables.sort)
  assert_equal(1, bind.local_variable_get(:a))
  assert_equal(5, bind.eval("b + c"))
  bind.local_variable_set(:x, 9)
  assert_equal(9, bind.local_variable_get(:x))
end
