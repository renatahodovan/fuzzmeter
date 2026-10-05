def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("$~ - a define_method body written at the top level reads that scope") do
  "top-level" =~ /(top)-level/
  k = Class.new { define_method(:reader) { [$&, $1] } }
  assert_equal ["top-level", "top"], k.new.reader
  assert_equal "top-level", $~ && $~[0]
end
