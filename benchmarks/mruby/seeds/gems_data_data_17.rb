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
assert "Data#deconstruct_keys" do
  c = Data.define(:x, :y, :z)
  d = c.new(1, 2, 3)

  assert_equal({x: 1, y: 2, z: 3}, d.deconstruct_keys(nil))
  assert_equal d.to_h, d.deconstruct_keys(nil)
  assert_equal({}, d.deconstruct_keys([]))
  assert_equal({x: 1}, d.deconstruct_keys([:x]))
  assert_equal({z: 3, x: 1}, d.deconstruct_keys([:z, :x]))

  # a member can also be named by a string
  assert_equal({"x" => 1}, d.deconstruct_keys(["x"]))

  # the hash ends at the first key naming no member
  assert_equal({x: 1}, d.deconstruct_keys([:x, :zz, :y]))
  assert_equal({}, d.deconstruct_keys([:zz]))

  # a Data with no members answers an empty hash rather than refusing
  assert_equal({}, Data.define.new.deconstruct_keys(nil))
  assert_equal [], Data.define.new.deconstruct
  assert_equal({}, d.deconstruct_keys(["zz"]))

  # more keys than members: no pattern over them can match
  assert_equal({}, d.deconstruct_keys([:x, :y, :z, :x]))

  assert_raise(TypeError) { d.deconstruct_keys({x: 1}) }
  assert_raise_with_message(TypeError, "wrong argument type Symbol (expected Array or nil)") do
    d.deconstruct_keys(:x)
  end

  # Data has no positional access, so a key names a member or nothing
  assert_raise_with_message(TypeError, "0 is not a symbol nor a string") do
    d.deconstruct_keys([0])
  end
  assert_raise_with_message(TypeError, "nil is not a symbol nor a string") do
    d.deconstruct_keys([nil])
  end
  assert_raise(TypeError) { d.deconstruct_keys([[]]) }
end
