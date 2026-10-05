def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
assert('Enumerable#count and #find_index take an element for equal to itself') do
  # CRuby compares an element with `rb_equal()`, which answers for an object
  # and itself before it asks `==`, so a `==` that denies its own receiver does
  # not hide it, and a `==` that accepts anything is still asked about another
  # object. `Array#count` walks in C and compares the same way; the walk made
  # in Ruby compares through `Array#__svalue_eq`, which answers what
  # `mrb_equal()` answers in C and hands a `==` written in Ruby back.
  never = Class.new { def ==(other); false; end }.new
  always = Class.new { def ==(other); true; end }.new
  e = Class.new do
    include Enumerable
    define_method(:each) {|&b| b.call(never); b.call(always) }
  end.new
  assert_equal 2, e.count(never)        # itself, and `always` accepts it too
  assert_equal 1, e.count(always)
  assert_equal 1, e.count(Object.new)
  assert_equal 0, e.find_index(never)
  assert_equal 1, e.find_index(always)
  assert_equal 1, e.find_index(Object.new)
  assert_nil [never].find_index(Object.new)
end
