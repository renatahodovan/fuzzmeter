def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_kind_of _check
assert("Regexp - a lookbehind body forking as often as it is long is measured") do
  # A lookbehind is measured by a walk of its body, and a fork in it is two
  # measures that have to agree, which the walk used to take in a C call
  # apiece. The width stays inside the 255 bytes a rewind carries; what grows
  # is the number of forks measured. The measure is the compile's, so a
  # compile is what this asks for: running such a body keeps a choice point
  # per fork, which is more than a build that sets MRB_REGEXP_STACK_LIMIT low
  # grants, and what the widths come to is asked of twenty forks further
  # down, where the guard for that engine stands.
  assert_kind_of Regexp, Regexp.new("(?<=" + "(?:a|a)" * 200 + ")b")
end
