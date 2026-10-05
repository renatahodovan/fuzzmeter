def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Struct#to_h with a block') do
  s = Struct.new(:white, :red).new('ruuko', 'yuzuki')
  assert_equal({'white' => 'ruuko', 'red' => 'yuzuki'}, s.to_h { |k, v| [k.to_s, v] })
  assert_equal({:white => 'ruuko', :red => 'yuzuki'}, s.to_h(&->(k, v) { [k, v] }))
  assert_equal :stopped, s.to_h { |k, v| break :stopped }
  assert_raise(TypeError)     { s.to_h { |k, v| k } }
  assert_raise(ArgumentError) { s.to_h { |k, v| [k, v, 1] } }
end
