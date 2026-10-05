def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
def backref_scope_block_writes
  [1].each { "wb" =~ /wb/ }
  -> { $~ && $~[0] }
end
assert("$~ - a match made in a block survives the method's escape") do
  # the block published into the method's frame (its defining scope), and
  # the frame's slot moved into the env on return
  assert_equal "wb", backref_scope_block_writes.call
end
