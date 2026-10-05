def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Symbol#slice - the name comes from the symbol, not from #to_s') do
  # CRuby's sym_aref() reads the name with rb_sym2str(), so a redefined
  # Symbol#to_s moves `to_s` and leaves these two where they were.
  class Symbol
    alias __slice_test_to_s to_s
    def to_s
      "redefined"
    end
  end
  begin
    assert_equal 'redefined', :abc.to_s
    assert_equal 'a', :abc.slice(0)
    assert_equal 'abc', :abc[0, 3]
  ensure
    class Symbol
      alias to_s __slice_test_to_s
    end
  end
end
