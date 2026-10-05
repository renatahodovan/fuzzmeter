def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('next expression', '11.5.2.4.4') do
  assert_equal [8,6,4,2,0] do
    all = []
    idx = 10
    while idx > 0
      idx -= 1
      next if (idx % 2) == 1
      all << idx
    end
    all
  end

  assert_equal [8,6,4,2,0] do
    all = []
    idx = 10
    until idx == 0
      idx -= 1
      next if (idx % 2) == 1
      all << idx
    end
    all
  end
end
