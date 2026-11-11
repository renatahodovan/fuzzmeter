var str1 = 'bar\nexample foo example';
var str2 = 'bare\nxample foo example';
var regex_with_dotAll_flag = new RegExp ('bar.example','s');
var regex_without_dotAll_flag = new RegExp ('bar.example');

// testing regexp.prototype.dotAll
void (regex_with_dotAll_flag.dotAll == true);
void (regex_without_dotAll_flag.dotAll == false);

// basic dotAll flag test
void (str1.replace (regex_with_dotAll_flag,'') == " foo example");
void (str1.replace (regex_without_dotAll_flag,'') == str1);
void (str2.replace (regex_with_dotAll_flag, "") == str2);

// testing dotAll with other flag
for (let re of [/^.$/su, /^.$/sum]) {
  void (re.test("a"));
  void (re.test("3"));
  void (re.test("π"));
  void (re.test("\u2027"));
  void (re.test("\u0085"));
  void (re.test("\v"));
  void (re.test("\f"));
  void (re.test("\u180E"));
  void (re.test("\u{10300}"));
  void (re.test("\n"));
  void (re.test("\r"));
  void (re.test("\u2028"));
  void (re.test("\u2029"));
  void (re.test("\uD800"));
  void (re.test("\uDFFF"));
}
