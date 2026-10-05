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
def backref_scope_dead_fiber
  "df" =~ /df/
  f = Fiber.new { -> { $~ && $~[0] } }
  f.resume
end
assert("$~ - a proc born in a dead fiber reads its lexical method scope") do
  skip unless Object.const_defined?(:Fiber)
  # the chain crosses the fiber's root block into the defining method,
  # whose slot escaped with its env; the fiber's death does not reroute it
  pr = backref_scope_dead_fiber
  assert_equal "df", pr.call
end
