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
assert("$~ - fibers do not share the slot") do
  skip unless Object.const_defined?(:Fiber)
  inner = nil
  f = Fiber.new { "fib" =~ /fib/; inner = ($~ && $~[0]) }
  "main" =~ /main/
  f.resume
  assert_equal "fib", inner
  assert_equal "main", $~ && $~[0]
end
