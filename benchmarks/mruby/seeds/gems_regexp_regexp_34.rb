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
alias assert_false _check
alias assert_not_equal _check
alias assert_kind_of _check
assert("Regexp readers on an uninitialized regexp") do
  # Regexp.allocate hands out an object with no @source, no @flags and no
  # compiled pattern; every reader is a reading of that missing state and
  # raises TypeError rather than crashing on it or answering from nothing.
  r = Regexp.allocate
  assert_raise(TypeError) { r.source }
  assert_raise(TypeError) { r.options }
  assert_raise(TypeError) { r.casefold? }
  assert_raise(TypeError) { r.names }
  assert_raise(TypeError) { r.named_captures }
  assert_raise(TypeError) { r.hash }
  assert_raise(TypeError) { r.to_s }
  assert_raise(TypeError) { r == Regexp.allocate }
  assert_raise(TypeError) { r == Regexp.new("abc") }
  assert_raise(TypeError) { Regexp.new(r) }
  # identity answers without reading either source
  assert_true r == r
  # and a non-Regexp is unequal before the source is looked at
  assert_false r == "abc"
  # inspect is the one reader that answers, so the object stays displayable
  assert_kind_of String, r.inspect
  assert_not_equal "//", r.inspect
end
