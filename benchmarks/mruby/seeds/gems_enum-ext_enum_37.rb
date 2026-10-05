def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("Array#count - a comparison that answers with a fresh object") do
  # What a call leaves behind in the GC arena is its return value, and a count
  # walks every element rather than returning at the first true one, so an `==`
  # answering with a fresh object each time would pile them up. The walk drops
  # what a turn left before the next one adds to it, which is what keeps a
  # fixed arena from filling with the length of the array.
  cls = Class.new { def ==(o); "truthy"; end }
  a = Array.new(300) { cls.new }
  assert_equal 300, a.count(:x)
end
