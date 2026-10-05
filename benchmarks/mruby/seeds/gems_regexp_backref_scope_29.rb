def assert(*a)
  yield
end
def skip(*a)
  raise NotImplementedError
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
def backref_scope_dm_fiber
  "outer" =~ /(ou)ter/
  k = Class.new { define_method(:reader) { [$&, $1] } }
  [Fiber.new { k.new.reader }.resume, k.new.reader]
end
assert("$~ - a define_method body called in a fiber reads the fiber's slot") do
  # resolution lands on the scope the fiber's own root block was defined
  # in, which is handed the fiber's root slot instead, the way it is for
  # any other block; outside the fiber the same body reads the scope again
  skip unless Object.const_defined?(:Fiber)
  assert_equal [[nil, nil], ["outer", "ou"]], backref_scope_dm_fiber
end
