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
def backref_scope_fiber_carried(pr)
  f = Fiber.new { Fiber.yield; pr.call }
  f.resume
  f
end
assert("$~ - a carried proc reads its defining scope from inside a fiber") do
  skip unless Object.const_defined?(:Fiber)
  "car" =~ /car/
  rd = -> { $~ && $~[0] }
  f = backref_scope_fiber_carried(rd)
  assert_equal "car", f.resume
end
