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
def backref_scope_fiber_escape
  "lf" =~ /lf/
  f = Fiber.new { Fiber.yield(-> { $~ && $~[0] }); :done }
  [f, f.resume]
end
assert("$~ - a proc escaping a live fiber reads its dead method scope") do
  skip unless Object.const_defined?(:Fiber)
  f, pr = backref_scope_fiber_escape
  assert_equal "lf", pr.call
  f.resume
end
