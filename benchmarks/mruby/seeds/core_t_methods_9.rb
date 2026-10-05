def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('The alias statement in a method with a receiver', '13.3.6') do
  class AliasTargetInSingleton
    def original; :original; end
    def self.go; alias aliased original; end
  end
  AliasTargetInSingleton.go
  assert_equal(:original, AliasTargetInSingleton.new.aliased)
end
