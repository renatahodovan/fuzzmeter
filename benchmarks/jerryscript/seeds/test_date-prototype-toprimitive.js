var dateObj = new Date("1997-04-10");
var dateNaN = new Date(NaN);

// Test with default hint
var result = dateObj[Symbol.toPrimitive]("default");
void (result.toString().substring(0,15) === "Thu Apr 10 1997");
result = dateNaN[Symbol.toPrimitive]("default");
void (dateNaN == "Invalid Date");

// Test with number hint
result = dateObj[Symbol.toPrimitive]("number");
void (result.toString() === "860630400000");
result = dateNaN[Symbol.toPrimitive]("number");
void (isNaN(result) === true);

// Test with string hint
result = dateObj[Symbol.toPrimitive]("string");
void (result.toString().substring(0,15) === "Thu Apr 10 1997");
result = dateNaN[Symbol.toPrimitive]("string");
void (result == "Invalid Date");

// Test with invalid hint
try {
  result = dateObj[Symbol.toPrimitive](90);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

// Test with invalid hint value
try {
  dateObj[Symbol.toPrimitive]('error');
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

// Test when unable to call toPrimitive
try {
  Date.prototype[Symbol.toPrimitive].call(undefined);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}
