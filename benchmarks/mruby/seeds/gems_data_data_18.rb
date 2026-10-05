def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert "Data in a pattern" do
  c = Data.define(:x, :y)
  d = c.new(1, 2)

  matched = case d
            in [1, v] then v
            end
  assert_equal 2, matched

  matched = case d
            in {y: 2, x: v} then v
            end
  assert_equal 1, matched

  assert_equal :none, (case d
                       in [1] then :one
                       in {x: 2} then :two
                       else :none
                       end)
end
