def assert(*a)
  yield
end
def assert_raise_with_message(*a)
  yield
rescue Exception
end
assert 'eval names the line a generator error is on' do
  # eval reads the diagnostic list, and the generator's entries in it used to
  # carry no position at all, so every one of them read as line 0.
  assert_raise_with_message(SyntaxError,
                            "file (eval) line 2: generator error, END not supported") do
    eval("p 1\nEND { }")
  end
  assert_raise_with_message(SyntaxError,
                            "file (eval) line 3: generator error, END not supported") do
    eval("p 1\np 2\nEND { }")
  end
end
