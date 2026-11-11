var r;

// Simple test cases
r = new RegExp ("(?:)");
void (r.exec ("a") == "");

r = new RegExp ("(?:a)");
void (r.exec ("a") == "a");

r = new RegExp ("(?:(?:a)b)c");
void (r.exec ("abc") == "abc");

r = new RegExp ("(?:a)*");
void (r.exec ("b") == "");
void (r.exec ("aaaa") == "aaaa");

r = new RegExp ("(?:a)+");
void (r.exec ("aaaa") == "aaaa");

r = new RegExp ("(?:a){4}");
void (r.exec ("aaaa") == "aaaa");

r = new RegExp ("(?:a){1,2}");
void (r.exec ("a") == "a");
void (r.exec ("aa") == "aa");
void (r.exec ("aaaa") == "aa");

r = new RegExp ("(?:a)?");
void (r.exec ("a") == "a");
void (r.exec ("b") == "");

// Test greedy iterations
r = new RegExp ("(?:a){1,3}a");
void (r.exec ("aa") == "aa");

r = new RegExp ("(?:a){1,3}a");
void (r.exec ("aaa") == "aaa");

r = new RegExp ("(?:a){1,3}");
void (r.exec ("a") == "a");

r = new RegExp ("(?:a){1,3}");
void (r.exec ("aaa") == "aaa");

r = new RegExp ("(?:a){1,3}");
void (r.exec ("aaaa") == "aaa");

r = new RegExp ("(?:a){1,5}");
void (r.exec ("aaaa") == "aaaa");

r = new RegExp ("(?:a|b){1,2}");
void (r.exec ("a") == "a");

r = new RegExp ("(?:a|b){1,3}a");
void (r.exec ("aaa") == "aaa");

r = new RegExp ("(?:a|b){1,3}a");
void (r.exec ("aba") == "aba");

r = new RegExp ("(?:a|b){1,3}a");
void (r.exec ("b") == undefined);

r = new RegExp ("(?:a|b){1,3}a");
void (r.exec ("bbb") == undefined);

r = new RegExp ("(?:a|b){1,3}");
void (r.exec ("a") == "a");

r = new RegExp ("(?:a|b){1,3}");
void (r.exec ("aa") == "aa");

r = new RegExp ("(?:a|b){1,3}");
void (r.exec ("aaa") == "aaa");

r = new RegExp ("(?:a|b){1,3}");
void (r.exec ("ab") == "ab");

r = new RegExp ("(?:a|b){1,3}");
void (r.exec ("aba") == "aba");

r = new RegExp ("(?:a|b){1,3}");
void (r.exec ("bab") == "bab");

r = new RegExp ("(?:a|b){1,3}");
void (r.exec ("bbb") == "bbb");

r = new RegExp ("(?:a|b){1,4}a");
void (r.exec ("bbb") == undefined);

r = new RegExp ("(?:a|b){1,4}");
void (r.exec ("ab") == "ab");

r = new RegExp ("(?:a|b){1,4}");
void (r.exec ("aba") == "aba");

r = new RegExp ("(?:a|b){1,4}");
void (r.exec ("bbb") == "bbb");

r = new RegExp ("(?:a|b){1,5}");
void (r.exec ("abab") == "abab");

r = new RegExp ("(?:aba)*");
void (r.exec ("aaaa") == "");

r = new RegExp ("(?:aba)+");
void (r.exec ("aaaa") == undefined);

r = new RegExp ("(?:a|bb|c|d)");
void (r.exec ("a") == "a");

r = new RegExp ("(?:a|b|c|d)");
void (r.exec ("") == undefined);

r = new RegExp ("(?:a|b|c|d)");
void (r.exec ("a") == "a");

r = new RegExp ("(?:a|b|c|d)");
void (r.exec ("b") == "b");

r = new RegExp ("(?:a|b|c|d)");
void (r.exec ("c") == "c");

r = new RegExp ("(?:a|b|c|d)");
void (r.exec ("d") == "d");

r = new RegExp ("(?:a|b)+");
void (r.exec ("aba") == "aba");

r = new RegExp ("(?:a|b)");
void (r.exec ("b") == "b");

r = new RegExp ("(?:a)");
void (r.exec ("a") == "a");

r = new RegExp ("(?:a)*");
void (r.exec ("a") == "a");

r = new RegExp ("(?:a)*");
void (r.exec ("aaaa") == "aaaa");

r = new RegExp ("(?:a)+");
void (r.exec ("aaaa") == "aaaa");

r = new RegExp ("(?:a)?aa");
void (r.exec ("aaaa") == "aaa");

r = new RegExp ("(?:a?){0,1}a");
void (r.exec ("aa") == "aa");

r = new RegExp ("(?:a|aa){0,3}b");
void (r.exec ("aaaaaab") == "aaaaaab");

r = new RegExp ("(?:(?:a){2,3}){4}b");
void (r.exec ("aaaaaaaab") == "aaaaaaaab");

// Test non-greedy iterations
r = new RegExp ("(?:a)+?");
void (r.exec ("aaaa") == "a");

r = new RegExp ("(?:a)*?aa");
void (r.exec ("aaaa") == "aa");

r = new RegExp ("(?:aaa|aa)*?aa");
void (r.exec ("aaaa") == "aa");

r = new RegExp ("(?:a)??aa");
void (r.exec ("aaaa") == "aa");

r = new RegExp ("(?:(?:)*?)*?a");
void (r.exec ("ba") == "a");

r = new RegExp ("(?:(?:bb?)*)*a");
void (r.exec ("bbba") == "bbba");

r = new RegExp ("(?:(?:bb?)*)*bbb\\Ba");
void (r.exec ("bbba") == "bbba");

r = new RegExp ("(?:a??){0,1}a");
void (r.exec ("aa") == "aa");

r = new RegExp ("(?:a{0,1}?){0,1}a");
void (r.exec ("aa") == "aa");
