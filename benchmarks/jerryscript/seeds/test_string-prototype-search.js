void ("abcabbcd".search (/abb+c/) === 3);
void ("ababbccabd".search ("((?:(ax))|(bx)|ab*c+)") === 2);
void ("acbaabcabcabc".search (/b+c/g) === 5);
void ("abcabd".search ("c?a+d") === -1);

void (String.prototype.search.call ({}, "ec+t") === 4);

try
{
  String.prototype.search.call (null, "u");
  void (false);
}
catch (e)
{
  void (e instanceof TypeError);
}

var regexp = /x/g;
regexp.lastIndex = "index";

void ("aaxbb".search (regexp) === 2);
void ("aabb".search (regexp) === -1);
void (regexp.lastIndex === "index");

void ("##\ud801\udc00".search ("\ud801") === 2);
void ("##\ud801\udc00".search ("\udc00") === 3);
