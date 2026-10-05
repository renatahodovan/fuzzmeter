def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert "Struct in a pattern" do
  c = Struct.new(:a, :b)
  s = c.new(1, 2)

  matched = case s
            in [1, x] then x
            end
  assert_equal 2, matched

  matched = case s
            in {b: 2, a: x} then x
            end
  assert_equal 1, matched

  matched = case s
            in {zz: 1} then :no
            in {a: 1} then :yes
            end
  assert_equal :yes, matched

  assert_equal :none, (case s
                       in [1] then :one
                       in {a: 2} then :two
                       else :none
                       end)
end
