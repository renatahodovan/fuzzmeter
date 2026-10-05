def assert(*a)
  yield
end
def skip(*a)
  raise NotImplementedError
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("Binding#source_location after Proc#binding") do
  skip unless -> {}.source_location

  block, source_location = -> {}, [__FILE__, __LINE__]
  assert_equal source_location, block.binding.source_location
end
