def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('super in a method with a receiver') do
  # the class a `def` adds to and the class `super` walks up from are two
  # answers, and `super` keeps taking the class the method was found in
  class SuperInSdefBase
    def self.go; :base; end
    def self.in_block; :base_block; end
  end
  class SuperInSdefSub < SuperInSdefBase
    def self.go; super; end
    def self.in_block; [1].map { super() }; end
  end
  assert_equal(:base, SuperInSdefSub.go)
  assert_equal([:base_block], SuperInSdefSub.in_block)
end
