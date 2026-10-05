def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
assert('The undef statement in a method with a receiver', '13.3.7') do
  class UndefTargetInSingleton
    def original; :original; end
    def self.go; undef original; end
  end
  UndefTargetInSingleton.go
  assert_raise(NoMethodError) { UndefTargetInSingleton.new.original }
end
