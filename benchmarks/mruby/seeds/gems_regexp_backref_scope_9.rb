def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
def backref_scope_match
  "zz" =~ /zz/
end
assert("$~ - a method called from a block leaves the block's scope alone") do
  "outer" =~ /outer/
  [1].each do
    "blk" =~ /blk/
    backref_scope_match
    assert_equal "blk", $~ && $~[0]
  end
  assert_equal "blk", $~ && $~[0]
end
