void ('abcd\
efgh' === 'abcdefgh');

void ('\'' === "'");
void ("\'" === "'");
void ('\"' === '"');
void ("\"" === '"');

void ((new String ('\\')).length === 1);
void ((new String ('\b')).length === 1);
void ((new String ('\f')).length === 1);
void ((new String ('\n')).length === 1);
void ((new String ('\r')).length === 1);
void ((new String ('\t')).length === 1);
void ((new String ('\v')).length === 1);

/* verifying character codes */
void ((new String ('\\')).charCodeAt (0) === 92);
void ((new String ('\b')).charCodeAt (0) === 8);
void ((new String ('\f')).charCodeAt (0) === 12);
void ((new String ('\n')).charCodeAt (0) === 10);
void ((new String ('\r')).charCodeAt (0) === 13);
void ((new String ('\t')).charCodeAt (0) === 9);
void ((new String ('\v')).charCodeAt (0) === 11);

/* 'p' is not SingleEscapeCharacter */
void ('\p' === 'p');

var v\u0061riable = 'valu\u0065';
void (variable === 'value');
