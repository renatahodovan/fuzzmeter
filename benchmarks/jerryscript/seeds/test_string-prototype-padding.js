var test = "bar"

void (test.padStart("5", "foo") === "fobar")
void (test.padStart(6, "foo") === "foobar")
void (test.padStart(8, '1234')=== "12341bar")
void (test.padEnd(5, "baz") === "barba")
void (test.padEnd(6, "baz") === "barbaz")
void (test.padEnd(8, '1234')=== "bar12341")

// Check for negative value
void (test.padStart(-5, "foo") === "bar")
void (test.padEnd(-5, "foo") === "bar")

// 21.1.3.15.1.6
void (test.padStart(10) === "       bar")
void (test.padEnd(10) === "bar       ")

// Empty FilString
void (test.padEnd(10, "") === "bar")
void (test.padStart(10, "") === "bar")

// Check with unicode surrogate characters
// 𐋀 = [55296, 57024]
var unicode_padded = "a".padStart(4 ,"𐋀")
void (unicode_padded.charCodeAt(0) == 55296)
void (unicode_padded.charCodeAt(1) == 57024)
void (unicode_padded.charCodeAt(2) == 55296)
void (unicode_padded.charCodeAt(3) == 97)

unicode_padded = "a".padEnd(4 ,"𐋀")
void (unicode_padded.charCodeAt(0) == 97)
void (unicode_padded.charCodeAt(1) == 55296)
void (unicode_padded.charCodeAt(2) == 57024)
void (unicode_padded.charCodeAt(3) == 55296)

// 𐋂 = [55296, 57026]
unicode_padded = "𐋂".padStart(4 ,"𐋀")
void (unicode_padded.charCodeAt(0) == 55296)
void (unicode_padded.charCodeAt(1) == 57024)
void (unicode_padded.charCodeAt(2) == 55296)
void (unicode_padded.charCodeAt(3) == 57026)

// Check for errors in length
try {
  test.padStart(Symbol("Will this fail?"), "It should" )
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}
try {
  test.padEnd(Symbol("Will this fail?"), "It should" )
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}
// Check for errors in fillString
try {
  test.padStart(10, Symbol("Fail, this should. " ))
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}
try {
  test.padEnd(10, Symbol("Fail, this should. " ))
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}
