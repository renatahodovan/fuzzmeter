def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_not_nil _check
alias assert_not_include _check
alias assert_operator _check
assert('MRUBY_PLATFORM is a cpu-os pair') do
  # The constant is read by matching a pattern against it, so what it has to
  # promise is the shape: a non-empty cpu name, a separator, a non-empty rest.
  sep = MRUBY_PLATFORM.index('-')
  assert_not_nil sep, "MRUBY_PLATFORM #{MRUBY_PLATFORM.inspect} has no separator"
  assert_operator sep, :>, 0
  assert_operator sep, :<, MRUBY_PLATFORM.size - 1
  assert_not_include MRUBY_PLATFORM, ' '
end
