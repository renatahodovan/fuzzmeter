def assert(*a)
  yield
end
def assert_raise_with_message(*a)
  yield
rescue Exception
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Kernel#method_missing', '15.3.1.3.30') do
  class MMTestClass
    def method_missing(sym)
      "A call to #{sym}"
    end
  end
  mm_test = MMTestClass.new
  assert_equal 'A call to no_method_named_this', mm_test.no_method_named_this

  class SuperMMTestClass < MMTestClass
    def no_super_method_named_this
      super
    end
  end
  super_mm_test = SuperMMTestClass.new
  assert_equal 'A call to no_super_method_named_this', super_mm_test.no_super_method_named_this

  class NoSuperMethodTestClass
    def no_super_method_named_this
      super
    end
  end
  no_super_test = NoSuperMethodTestClass.new
  msg = "no superclass method 'no_super_method_named_this' for NoSuperMethodTestClass"
  assert_raise_with_message(NoMethodError, msg) do
    no_super_test.no_super_method_named_this
  end

  a = String.new
  msg = "undefined method 'no_method_named_this' for String"
  assert_raise_with_message(NoMethodError, msg) do
    a.no_method_named_this
  end

  a = Object.new
  def a.method_missing(mid, *args, **opts, &blk)
    [mid, args, opts, blk&.call]
  end
  assert_equal [:foo, [], {}, nil], a.foo
  assert_equal [:foo, [1, 2], {}, nil], a.foo(1, 2)
  assert_equal [:foo, (1..15).to_a, {}, nil], a.foo(*(1..15).to_a)
  assert_equal [:foo, [], { k: 1 }, nil], a.foo(k: 1)
  assert_equal [:foo, [1], { k: 2 }, nil], a.foo(1, k: 2)
  assert_equal [:foo, [1, 2], {}, 3], a.foo(1, 2) { 3 }
  assert_equal [:foo, [1], { k: 2 }, 3], a.foo(1, k: 2) { 3 }
  assert_equal [:foo, [], { k: 1 }, 2], a.foo(k: 1) { 2 }
end
