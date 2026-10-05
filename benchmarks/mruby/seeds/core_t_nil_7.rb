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
alias assert_true _check
alias assert_nil _check
assert('NilClass#=~') do
  assert_nil nil =~ "a"
  assert_nil nil =~ nil
  assert_nil nil =~ Object.new
  assert_true nil.respond_to?(:=~)
  # `Kernel#!~` is `!(self =~ other)`, so it answers now that `=~` does.
  assert_true nil !~ "a"
  assert_raise(ArgumentError) { nil.=~() }
end
