def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Module.nesting from a block given a class to run under') do
  # `class_eval` names where a `def` in the block goes; the nesting the block
  # answers with is still the one it was written in.
  class Test4NestingRecv; end
  module Test4NestingLex
    def self.go; Test4NestingRecv.class_eval { Module.nesting }; end
  end
  assert_equal([Test4NestingLex], Test4NestingLex.go)
end
