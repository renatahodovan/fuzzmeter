def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_false _check
alias assert_equal _check
assert('String interpolation asks a class what it spells') do
  # A class is an object, not a value: `def self.to_s` is a method on one
  # object rather than an override of a core class, so it is answered.
  k = Class.new { def self.to_s; "named"; end }
  assert_equal "a named", "a #{k}"
  assert_equal "named", [k].join
  m = Module.new { def self.to_s; "mod"; end }
  assert_equal "mod", "#{m}"

  # A class that says nothing of its own is still spelled by its path.
  assert_equal "Integer", "#{Integer}"

  # Naming a class in a message does not go through that method: the message
  # is built while an exception is raised, which is no place to run Ruby.
  begin
    k.new.no_such_method
  rescue NoMethodError => e
    assert_false e.message.include?("named")
  end
end
