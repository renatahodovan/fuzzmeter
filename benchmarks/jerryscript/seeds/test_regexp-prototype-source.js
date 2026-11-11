var regexp = /fooBar/ig;
void (regexp.source === 'fooBar');

void (new RegExp().source === '(?:)');

void (new RegExp('/foo/').source === '\\/foo\\/');
void (new RegExp('/foo/').source.length === 7);

void (new RegExp('bar', 'ug').source === 'bar');

void (new RegExp('/\?/').source === '\\/?\\/');
void (new RegExp('/\?/').source.length === 5);

void (new RegExp('\n').source === '\\n');

void (new RegExp('\r').source === '\\r');

void (new RegExp('\u2028').source === '\\u2028');

void (new RegExp('\u2029').source === '\\u2029');

void (new RegExp('/\n/').source === '\\/\\n\\/');
void (new RegExp('/\n/').source.length === 6);

void (new RegExp(/\/\//).source === '\\/\\/');
void (new RegExp(/\?\//g).source === '\\?\\/');

void (RegExp.prototype.source === '(?:)')

var sourceProp = Object.getOwnPropertyDescriptor (RegExp.prototype, "source");
try {
  sourceProp.get.call({});
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}
