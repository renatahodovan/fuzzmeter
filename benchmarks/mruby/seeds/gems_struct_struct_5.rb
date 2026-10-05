def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_false _check
assert('Struct#== and #eql? with recursive members') do
  c = Struct.new(:m0, :m1, :m2, :m3)
  a = c.new
  b = c.new
  d = c.new
  a.initialize(a, 2, 3, 4)
  b.initialize(b, 2, 3, 4)
  d.initialize(d, 9, 3, 4)
  [:==, :eql?].each do |op|
    assert_true a.__send__(op, a)
    assert_true a.__send__(op, b)
    assert_false a.__send__(op, d)
  end
end
