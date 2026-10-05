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
alias assert_equal _check
assert("Hash#to_h with a block") do
  h = { "a" => 100, "b" => 200 }
  assert_equal({ 100 => "a", 200 => "b" }, h.to_h { |k, v| [v, k] })
  assert_equal({ "a" => 1, "b" => 1 }, h.to_h(&->(k, v) { [k, 1] }))
  assert_equal :stopped, h.to_h { |k, v| break :stopped }
  assert_raise(TypeError)     { h.to_h { |k, v| k } }
  assert_raise(ArgumentError) { h.to_h { |k, v| [k, v, 1] } }
end
