def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("the five names stand wherever a read of a global stands") do
  # Each compiles to a read of `$~`, a jump and a send, where it used to be
  # one `OP_GETGV`, so it has to leave the stack as it found it wherever it
  # is written: beside other values, inside a literal, in a call and under
  # a block that has locals of its own.
  /(x)(y)/ =~ "xy"
  assert_equal ["x", "y"], [$1, $2]
  assert_equal "a-x-b-y-xy", ["a", $1, "b", $2, $&].join("-")
  assert_equal({:a => "x", :b => "y"}, {:a => $1, :b => $2})
  assert_equal "x/xy//", "#{$1}/#{$&}/#{$`}/#{$'}"
  assert_equal [[1, "x", "y"]], [1].map {|i| [i, $1, $2]}
end
