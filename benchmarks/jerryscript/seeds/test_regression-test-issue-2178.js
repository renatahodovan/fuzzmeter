// Testcase from bugreport (issue: #2178).
bad = "'detailForm','detailForm:j_id166', []);\" ><img alt=\"Export to XLS format\" />\n</a>"
good = "'detailForm','detailForm:j_id166');\" ><img alt=\"Export to XLS format\" />\n</a>"
r = /'(detailForm:j_id\d+)'[^>]+>[^>]+Export to XLS format/;
void (!!good.match(r) && !!bad.match(r));

// Similar testcases.
var regexPatternCharacters = ['^', '$', '\\', '.', '*', '+', '?', '(', ')', '[', ']', '{', '}'];
regexPatternCharacters.forEach(function (str) {
  void (str.match(/[^>]/) == str);
})
