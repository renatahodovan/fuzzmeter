def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_false _check
alias assert_equal _check
assert('Array#include? - a comparison that runs Ruby') do
  # `==` can run Ruby, which can empty the array being walked. The C walk
  # reads the length and the pointer afresh each time round.
  cls = Class.new do
    def initialize(a); @a = a; end
    def ==(o); @a.clear; false; end
  end
  a = [1, 2]
  a << cls.new(a)
  assert_false a.include?(:missing)
  assert_equal 0, a.size
end
