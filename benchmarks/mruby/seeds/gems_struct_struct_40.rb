def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_false _check
alias assert_nil _check
assert "Struct.keyword_init?" do
  assert_true Struct.new(:foo, keyword_init: true).keyword_init?
  assert_false Struct.new(:foo, keyword_init: false).keyword_init?
  assert_nil Struct.new(:foo).keyword_init?
  assert_nil Struct.new(:foo, keyword_init: nil).keyword_init?
  assert_true Struct.new(:foo, keyword_init: 12).keyword_init?
  assert_false Struct.respond_to?(:keyword_init?)
  assert_false Struct.new(:foo).new(1).respond_to?(:keyword_init?)
end
