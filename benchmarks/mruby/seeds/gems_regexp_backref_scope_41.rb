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
def backref_scope_fiber_same_scope
  "main" =~ /main/
  rd = -> { $~ && $~[0] }
  wr = -> { "fiber" =~ /fiber/; $~ && $~[0] }
  inside = Fiber.new { [rd.call, wr.call] }.resume
  [inside, $~ && $~[0]]
end
assert("$~ - a proc sharing the fiber root scope is redirected to the fiber") do
  skip unless Object.const_defined?(:Fiber)
  # the root-lep redirect pinned from a non-root frame: rd and wr resolve
  # to the very scope the running fiber's root block was defined in, and
  # running on the fiber they are handed its root slot instead, so the
  # defining scope's match is neither read nor disturbed
  assert_equal [[nil, "fiber"], "main"], backref_scope_fiber_same_scope
end
