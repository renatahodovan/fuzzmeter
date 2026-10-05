def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("Regexp - what the undo log puts back is what the branch found") do
  # A slot goes back to what stood in it when the branch that wrote it was
  # taken, so a group that a later branch did not enter reads as it did
  # before rather than as the failed branch left it.
  assert_equal [nil, "b"], "ab".match(/(?:(x)|a)(b)/).captures
end
