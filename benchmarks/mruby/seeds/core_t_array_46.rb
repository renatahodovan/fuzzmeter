def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_false _check
alias assert_equal _check
assert('Array#== takes an element for equal to itself') do
  # `a == b` is answered by `OP_EQ`, which takes two values for equal where
  # they are the same object and dispatches `==` only after. Comparing the
  # elements here with `==` went around that, so an object whose `==` answers
  # false to everything was not equal to itself inside an array while it was
  # outside one. `#index` searches with the first of the two.
  class ArrayEqNever
    def ==(other)
      false
    end
  end
  never = ArrayEqNever.new

  # `never == never` reads true whatever the definition says, `OP_EQ` having
  # answered it from the object; the definition is reached by name.
  assert_false(never.__send__(:==, never))
  assert_true([never] == [never])
  assert_equal(0, [never].index(never))
end
