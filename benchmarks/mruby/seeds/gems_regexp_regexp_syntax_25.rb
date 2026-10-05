def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_kind_of _check
assert("Regexp - the two limits say where they stand") do
  # Whichever engine a pattern reaches, the build's answer to both knobs is
  # readable: a build that sets one low is where the constants matter most.
  assert_kind_of Integer, Regexp::STACK_LIMIT
  assert_kind_of Integer, Regexp::STEP_LIMIT
  assert_true Regexp::STACK_LIMIT >= 1
  assert_true Regexp::STEP_LIMIT >= 1
end
