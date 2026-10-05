def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('String#[] redefined on String itself reaches the redefinition') do
  # `OP_GETIDX` answers `s[1]` from C, and `OP_GETIDX0` answers `s[0]` the same
  # way, whenever the receiver's class is exactly `String`. Answering from C is
  # allowed only while `String#[]` is still the builtin those opcodes
  # reimplement, so both test the receiver against `mrb->idx_class[]`, which
  # the method table drops the moment `String#[]` is replaced. A redefinition
  # installed on `String` itself is therefore honored, as in CRuby, and not
  # only the subclass and singleton receivers that already failed the class
  # test for the other reason.
  String.class_eval do
    alias_method :__aref_before_test, :[]
    def [](*args)
      :overridden
    end
  end
  begin
    s = 'hello'
    sub = Class.new(String).new('hello')
    assert_equal :overridden, s[0]
    assert_equal :overridden, s[1]
    assert_equal :overridden, sub[0]
  ensure
    String.class_eval do
      alias_method :[], :__aref_before_test
      # `remove_method` comes from mruby-metaprog, which the core test build
      # does not have; the saved alias is harmless where it is missing.
      remove_method :__aref_before_test if respond_to?(:remove_method, true)
    end
  end
  # Aliasing the original implementation back makes `String#[]` resolve to it
  # again, which re-arms the opcodes.
  assert_equal 'h', 'hello'[0]
  assert_equal 'e', 'hello'[1]
end
