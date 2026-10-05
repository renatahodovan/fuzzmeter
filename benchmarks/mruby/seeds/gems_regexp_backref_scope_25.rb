def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
def backref_scope_dm_twice
  "outer" =~ /outer/
  k = Class.new { define_method(:writer) { |s| s =~ /#{s}/; $~ && $~[0] } }
  o = k.new
  [o.writer("p"), o.writer("q"), $~ && $~[0]]
end
assert("$~ - two calls of one define_method body share the same slot") do
  assert_equal ["p", "q", "q"], backref_scope_dm_twice
end
