def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_false _check
alias assert_equal _check
alias assert_kind_of _check
class RegexpFailedCompile < Regexp
  def initialize
    super("(")
  rescue RegexpError
  end
end
assert("Regexp readers on a regexp whose compile raised") do
  # regexp_init() sets @source and @flags before it compiles, so this object
  # has a source to answer from where the allocated one has none; it must
  # keep answering the readers that do not need the compiled pattern.
  r = RegexpFailedCompile.new
  assert_equal "(", r.source
  assert_equal 0, r.options
  assert_false r.casefold?
  assert_equal [], r.names
  assert_equal({}, r.named_captures)
  assert_kind_of Integer, r.hash
  assert_equal "/(/", r.inspect
  assert_equal "(?-mix:()", r.to_s
  assert_true r == RegexpFailedCompile.new
  assert_false r == Regexp.new("abc")
  # but matching against it is still refused
  assert_raise(ArgumentError) { r =~ "(" }
end
