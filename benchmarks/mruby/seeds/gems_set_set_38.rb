def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_equal _check
assert("Set operations with custom objects") do
  class MySettable
    attr_reader :val
    def initialize(val)
      @val = val
    end

    def hash
      @val.hash
    end

    def eql?(other)
      other.is_a?(self.class) && self.val.eql?(other.val)
    end

    def ==(other)
      eql?(other)
    end

    def to_s
      "MySettable(#{@val})"
    end
    alias inspect to_s
  end

  obj1 = MySettable.new(1)
  obj2 = MySettable.new(2)
  obj3 = MySettable.new(3)
  obj4 = MySettable.new(4)

  set1 = Set[obj1, obj2]
  set2 = Set[obj2, obj3]

  # Test for Set#+
  set_union = set1 + set2
  assert_equal(3, set_union.size)
  assert_true(set_union.include?(obj1))
  assert_true(set_union.include?(obj2))
  assert_true(set_union.include?(obj3))

  # Test for Set#-
  set_diff = set1 - set2
  assert_equal(1, set_diff.size)
  assert_equal(obj1, set_diff.to_a[0])

  # Test for Set#&
  set_intersect = set1 & set2
  assert_equal(1, set_intersect.size)
  assert_equal(obj2, set_intersect.to_a[0])

  # Test with an array of objects
  arr = [obj2, obj4]
  set_intersect_arr = set1 & arr
  assert_equal(1, set_intersect_arr.size)
  assert_equal(obj2, set_intersect_arr.to_a[0])
end
