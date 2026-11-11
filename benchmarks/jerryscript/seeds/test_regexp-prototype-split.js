result = /./[Symbol.split]('string', -13);
void (result.length === 7);

result = /./[Symbol.split]('string', 2);
void (result.length === 2);
