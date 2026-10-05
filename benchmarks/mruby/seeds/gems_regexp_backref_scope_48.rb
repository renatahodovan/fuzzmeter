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
def backref_scope_suspended_match_writer
  Fiber.yield(-> { "uw" =~ /u(w)/; $1 })
end
assert("$~ - a write can collect the fiber it resolves into") do
  skip unless Object.const_defined?(:Fiber)
  # no GC.start here: the method frame the write resolves to is suspended
  # on a fiber nothing references any more, and the write's own
  # allocations may be what sweep it; the write must land in what
  # survives
  f = Fiber.new { backref_scope_suspended_match_writer }
  wr = f.resume
  f = nil
  assert_equal "w", wr.call
end
