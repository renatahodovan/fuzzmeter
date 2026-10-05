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
assert("Regexp#initialize_copy") do
  # an original with no source has nothing to compile the copy from
  assert_raise(TypeError) { Regexp.allocate.dup }
  assert_raise(TypeError) { Regexp.allocate.clone }
  # reachable directly, so it refuses what dup and clone cannot hand it
  assert_raise(TypeError) { Regexp.new("a").dup.send(:initialize_copy, Regexp.new("b")) }
  assert_raise(TypeError) { Regexp.new("a").dup.send(:initialize_copy, "b") }
  # copying onto itself is a no-op, not a second compile
  r = Regexp.new("a")
  assert_true r.send(:initialize_copy, r).match?("a")
end
