void (eval ("'1\\\r\n2'") === '12');

void (eval ("'1\\\n2'") === '12');
