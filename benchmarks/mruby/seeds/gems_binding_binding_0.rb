def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_kind_of _check
assert("Kernel.#binding") do
  assert_kind_of Binding, binding
end
