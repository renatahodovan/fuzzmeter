var a = new String ('abcd');
var b = String.fromCharCode (97, 98, 99, 100);

void (a + '' === 'abcd');
void (b + '' === 'abcd');
void (a + b === 'abcdabcd');
