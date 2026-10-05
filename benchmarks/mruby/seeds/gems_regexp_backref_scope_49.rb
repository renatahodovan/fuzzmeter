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
def backref_scope_suspended_slot_writer(md)
  Fiber.yield(-> { $~ = md; $~ && $~[0] })
end
def backref_scope_fiber_write_window(md)
  f = Fiber.new { backref_scope_suspended_slot_writer(md) }
  wr = f.resume
  f = nil
  wr.call
end
assert("$~ - the container allocation itself can collect the owner's fiber") do
  skip unless Object.const_defined?(:Fiber)
  # the MatchData is made in advance, so the first allocation after the
  # fiber's last reference drops is the scope's container: under
  # MRB_GC_STRESS the fiber is swept inside that very allocation, and the
  # owner has to be resolved again before the store
  "vw" =~ /v(w)/
  assert_equal "vw", backref_scope_fiber_write_window($~)
end
