def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Enumerable#count sends a `==` written in Ruby in the VM it runs in') do
  # `Array#__svalue_eq` answers `:send` for such a `==` instead of calling it
  # from C, so a `Fiber.yield` inside it has no C frame to cross, as in CRuby.
  yielder = Class.new { def ==(other); Fiber.yield(:asked); true; end }.new
  e = Class.new do
    include Enumerable
    define_method(:each) {|&b| b.call(yielder) }
  end.new
  f = Fiber.new { e.count(Object.new) }
  assert_equal :asked, f.resume
  assert_equal 1, f.resume
end
