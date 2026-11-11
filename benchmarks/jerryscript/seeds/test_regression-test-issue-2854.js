var buffer = new ArrayBuffer()
var dataView = new DataView(buffer, 0, undefined)

void (dataView.byteLength === 0);
