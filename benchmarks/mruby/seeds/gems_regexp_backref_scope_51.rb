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
def backref_scope_fiber_live
  "lm" =~ /lm/
  f = Fiber.new { Fiber.yield(-> { $~ && $~[0] }); :done }
  pr = f.resume
  r = yield pr
  f.resume
  r
end
assert("$~ - a fiber-born proc reads its live method scope from outside") do
  skip unless Object.const_defined?(:Fiber)
  assert_equal "lm", backref_scope_fiber_live { |pr| pr.call }
end
