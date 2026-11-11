var items = [
  [TypeError, "TypeError"],
  [SyntaxError, "SyntaxError"],
  [URIError, "URIError"],
  [EvalError, "EvalError"],
  [RangeError, "RangeError"],
  [ReferenceError, "ReferenceError"],
];

for (var idx = 0; idx < items.length; idx++) {
  var type = items[idx][0];
  var expected_name = items[idx][1];
  void (type.name === expected_name);

  void ((new type).name === expected_name);
}

void (AggregateError.name === "AggregateError");
void (new AggregateError([]).name === "AggregateError")

try
{
  new AggregateError.name === "TypeError";
}
catch(e)
{
  void (e instanceof TypeError)
}
