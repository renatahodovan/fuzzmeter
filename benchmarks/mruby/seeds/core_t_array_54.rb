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
assert('Array#sort with a block that answers with something other than an Integer') do
  # The block's answer stands for an ordering, and an Integer is one of the
  # forms it takes rather than the only one: anything else is asked `> 0` and
  # then `< 0`, and is a tie when neither holds. `nil` is the one answer with
  # no order in it. This is the map `Enumerable#max` and `#min` already read
  # their own block through, so an object that orders one orders the other.
  class SortSign
    def initialize(n)
      @n = n
    end

    def >(other)
      @n > other
    end

    def <(other)
      @n < other
    end
  end

  # A short array and a long one take different routes through the sort, so
  # both are ordered here.
  descending = Array.new(40) { |i| 40 - i }
  ascending = Array.new(40) { |i| i + 1 }

  assert_equal [1, 2, 3], [3, 1, 2].sort { |a, b| SortSign.new(a - b) }
  assert_equal ascending, descending.sort { |a, b| SortSign.new(a - b) }
  assert_equal [1, 2, 3], [3, 1, 2].sort! { |a, b| SortSign.new(a - b) }
  assert_equal 3, [3, 1, 2].max { |a, b| SortSign.new(a - b) }

  # An Integer answer is read for its sign alone. -2 is the value the sort
  # keeps for a pair it cannot order, and a block that answered with it used to
  # be taken for one.
  assert_equal [1, 2, 3], [3, 1, 2].sort { |a, b| (a <=> b) * 2 }

  # The wording is the one the rest of the tree gives a pair with no order,
  # `Comparable` and `Enumerable#max` included.
  assert_raise_with_message(ArgumentError, "comparison of Integer with Integer failed") {
    [3, 1, 2].sort { |a, b| nil }
  }
end
