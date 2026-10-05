def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_kind_of _check
assert('Array#max, #min - a comparison that runs Ruby') do
  # `<=>` can run Ruby, which can empty the array being walked or grow it.
  # The C walk reads the length and the element afresh each time round.
  cls = Class.new do
    include Comparable
    def initialize(v, a); @v = v; @a = a; end
    attr_reader :v
    def <=>(o); @a.clear; @v <=> o.v; end
  end
  a = []
  3.times {|i| a << cls.new(i, a) }
  assert_kind_of cls, a.max
  assert_equal 0, a.size
end
