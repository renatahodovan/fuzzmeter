def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
class RegexpInitializedTwice < Regexp
  def initialize(first, second)
    super(first)
    super(second)
  end
end
assert("Regexp#initialize - second call") do
  assert_raise(TypeError) { RegexpInitializedTwice.new("abc", "xyz") }
end
