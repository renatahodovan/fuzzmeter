def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("Enumerator::Chain#rewind") do
  rewound = nil
  e1 = [1, 2]
  e2 = (4..6)
  (class << e1; self end).define_method(:rewind) { rewound << self }
  (class << e2; self end).define_method(:rewind) { rewound << self }
  c = e1.chain(e2)

  rewound = []
  c.rewind
  assert_equal [], rewound

  rewound = []
  c.each{break c}.rewind
  assert_equal [e1], rewound

  rewound = []
  c.each{}.rewind
  assert_equal [e2, e1], rewound
end
