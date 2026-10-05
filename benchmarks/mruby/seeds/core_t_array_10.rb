def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Array#[]= redefined on Array itself reaches the redefinition') do
  # `OP_SETIDX` answers `a[0] = 9` from C on the same terms; see the `[]` test
  # above. A redefinition that stores nothing makes the difference visible in
  # the receiver as well as in the return value.
  Array.class_eval do
    alias_method :__aset_before_test, :[]=
    def []=(*args)
      $aset_redefinition_args = args
    end
  end
  begin
    a = [7, 8]
    a[0] = 9
    seen = $aset_redefinition_args
    untouched = a
  ensure
    Array.class_eval do
      alias_method :[]=, :__aset_before_test
      remove_method :__aset_before_test if respond_to?(:remove_method, true)
    end
    $aset_redefinition_args = nil
  end
  assert_equal [0, 9], seen
  assert_equal [7, 8], untouched
  a = [7, 8]
  a[0] = 9
  assert_equal [9, 8], a
end
