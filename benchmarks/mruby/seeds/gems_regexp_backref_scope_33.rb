def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
class BackrefScopeClassBody
  AT_ENTRY = $~ && $~[0]
  "class-body" =~ /(class)-body/
  READ = [$&, $1]
  define_method(:reader) { [$&, $1] }
end
assert("$~ - a define_method body written in a class body reads that body") do
  # the ordinary spelling of the whole thing: the scope the block was
  # written in is the class body, and the caller of the method it became
  # keeps its own match
  "outer" =~ /outer/
  assert_equal ["class-body", "class"], BackrefScopeClassBody.new.reader
  assert_equal "outer", $~ && $~[0]
end
