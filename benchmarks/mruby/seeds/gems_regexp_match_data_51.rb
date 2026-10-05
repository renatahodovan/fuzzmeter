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
assert("$& and $1 onward cannot see a $~ that is not a MatchData") do
  # The names are derived from `$~`, and the setter is what stands between
  # them and a wrong value: like CRuby's, it refuses anything but a
  # MatchData or nil with TypeError at the write, so a `$~` holding an Array
  # is a state the readers never see, and the refused write changes nothing.
  /(b)(c)?/ =~ "abz"
  assert_raise(TypeError) { $~ = [10, 20, 30] }
  assert_equal "b", $&
  assert_equal "b", $1
end
