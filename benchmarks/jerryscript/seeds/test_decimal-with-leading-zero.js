// valid decimal with leading zero
void (01239 === 1239)
void (0999 === 999)
void (0000000000009 === 9)

function invalid_strict_cases (string)
{
  "use strict"
  try {
    eval (string)
    void (false)
  } catch (e) {
    void (true)
  }
}

// invalid strict test-cases
invalid_strict_cases ("09")
invalid_strict_cases ("01239")

// invalid to create bigint with decimal with leading zero
function invalid_cases (string)
{
  try {
    eval (string)
    void (false)
  } catch (e) {
    void (true)
  }
}

invalid_cases ("09n")
invalid_cases ("01239n")
