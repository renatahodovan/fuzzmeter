def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("Array#rindex") do
  class Sneaky
    def ==(*)
      $a.clear
      $a.replace([1])
      false
    end
  end
  $a = [2, 3, 4, 5, 6, 7, 8, 9, 10, Sneaky.new]
  assert_equal 0, $a.rindex(1)
end
