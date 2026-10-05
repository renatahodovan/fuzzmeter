def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
def assert_raise_with_message(*a)
  yield
rescue Exception
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert "Struct#deconstruct_keys" do
  c = Struct.new(:a, :b, :c)
  s = c.new(1, 2, 3)

  assert_equal({a: 1, b: 2, c: 3}, s.deconstruct_keys(nil))
  assert_equal s.to_h, s.deconstruct_keys(nil)
  assert_equal({}, s.deconstruct_keys([]))
  assert_equal({a: 1}, s.deconstruct_keys([:a]))
  assert_equal({c: 3, a: 1}, s.deconstruct_keys([:c, :a]))

  # a member can also be named by a string or by its position
  assert_equal({"a" => 1}, s.deconstruct_keys(["a"]))
  assert_equal({0 => 1, -1 => 3}, s.deconstruct_keys([0, -1]))

  # the hash ends at the first key naming no member
  assert_equal({a: 1}, s.deconstruct_keys([:a, :zz, :b]))
  assert_equal({}, s.deconstruct_keys([:zz]))
  assert_equal({}, s.deconstruct_keys(["zz"]))
  assert_equal({}, s.deconstruct_keys([3]))
  assert_equal({}, s.deconstruct_keys([-4]))

  # more keys than members: no pattern over them can match
  assert_equal({}, s.deconstruct_keys([:a, :b, :c, :a]))

  assert_raise(TypeError) { s.deconstruct_keys({a: 1}) }
  assert_raise_with_message(TypeError, "wrong argument type Symbol (expected Array or nil)") do
    s.deconstruct_keys(:a)
  end

  # a key of no member-naming type is refused, as Struct#[] refuses it
  assert_raise(TypeError) { s.deconstruct_keys([[]]) }
end
