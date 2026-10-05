def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('String#[]= redefined on String itself reaches the redefinition') do
  # `OP_SETIDX` answers `s[0] = 'X'` from C whenever the receiver's class is
  # exactly `String`, on the same terms as the `[]` test above: it tests the
  # receiver against `mrb->idx_class[]`, which the method table drops the
  # moment `String#[]=` is replaced. A redefinition that stores nothing makes
  # the difference visible in the receiver as well as in the return value.
  String.class_eval do
    alias_method :__aset_before_test, :[]=
    def []=(*args)
      $string_aset_redefinition_args = args
    end
  end
  begin
    s = 'hello'
    s[0] = 'X'
    seen = $string_aset_redefinition_args
    untouched = s.dup
    sub = Class.new(String).new('hello')
    sub[0] = 'X'
    seen_sub = $string_aset_redefinition_args
  ensure
    String.class_eval do
      alias_method :[]=, :__aset_before_test
      # `remove_method` comes from mruby-metaprog, which the core test build
      # does not have; the saved alias is harmless where it is missing.
      remove_method :__aset_before_test if respond_to?(:remove_method, true)
    end
    $string_aset_redefinition_args = nil
  end
  assert_equal [0, 'X'], seen
  assert_equal 'hello', untouched
  assert_equal [0, 'X'], seen_sub
  # Aliasing the original implementation back re-arms the opcode.
  s = 'hello'
  s[0] = 'X'
  assert_equal 'Xello', s
end
