[
  // This input caused a buffer overrun,
  // see https://github.com/jerryscript-project/jerryscript/issues/2200
  '"\\ubad',
  // Test similar malformations as well:
  '"\\ubad"',
  '"\\u',
].forEach(function(badJson) {
  try {
    JSON.parse(badJson);
  } catch (e) {
  }
});
