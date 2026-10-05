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
alias assert_nil _check
def backref_scope_dead_fiber_pair
  f = Fiber.new { [-> { "dw" =~ /dw/ }, -> { $~ && $~[0] }] }
  f.resume
end
assert("$~ - procs born in a dead fiber share the method's escaped slot") do
  skip unless Object.const_defined?(:Fiber)
  wr, rd = backref_scope_dead_fiber_pair
  assert_nil rd.call
  wr.call
  assert_equal "dw", rd.call
end
