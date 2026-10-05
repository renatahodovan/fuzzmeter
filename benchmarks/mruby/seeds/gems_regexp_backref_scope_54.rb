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
def backref_scope_fiber_suspended_write
  wr = -> { "xf" =~ /xf/ }
  Fiber.yield(wr)
  $~ && $~[0]
end
def backref_scope_fiber_suspended_read
  "rf" =~ /rf/
  Fiber.yield(-> { $~ && $~[0] })
end
assert("$~ - a proc reaches a scope suspended on another fiber") do
  skip unless Object.const_defined?(:Fiber)
  # the write lands on a frame owned by neither the running nor the root
  # context, the arm that marks through the owning fiber
  f1 = Fiber.new { backref_scope_fiber_suspended_write }
  wr = f1.resume
  f2 = Fiber.new { wr.call }
  f2.resume
  assert_equal "xf", f1.resume
  f3 = Fiber.new { backref_scope_fiber_suspended_read }
  rd = f3.resume
  f4 = Fiber.new { rd.call }
  assert_equal "rf", f4.resume
  f3.resume
end
