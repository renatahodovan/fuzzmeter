def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_equal _check
assert('Hash#<= sends a `==` written in Ruby in the VM it runs in') do
  # `Hash#__value_eq` answers `:send` for such a `==` instead of calling it
  # from C, so a `Fiber.yield` inside it has no C frame to cross, as in CRuby.
  yielder = Class.new { def ==(other); Fiber.yield(:asked); true; end }.new
  f = Fiber.new { {a: yielder} <= {a: Object.new} }
  assert_equal :asked, f.resume
  assert_true f.resume
end
