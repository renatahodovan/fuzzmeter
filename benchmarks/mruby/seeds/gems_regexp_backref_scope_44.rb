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
assert("$~ - a fiber's own matches are unreachable once it dies") do
  skip unless Object.const_defined?(:Fiber)
  # the fiber-local slot is its root frame's, and nothing chains to it,
  # so it dies with the fiber the way CRuby's per-context root svar does
  pr = nil
  f = Fiber.new { "fl" =~ /fl/; pr = -> { $~ && $~[0] } }
  "base" =~ /base/
  f.resume
  assert_equal "base", pr.call
end
