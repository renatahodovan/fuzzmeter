void (Reflect['apply'](Math.floor, undefined, [1.75]) === 1);
void (Reflect['apply'](String.fromCharCode, undefined, [104, 101, 108, 108, 111]) === "hello");
void (Reflect['apply'](RegExp.prototype.exec, /ab/, ['confabulation']).index === 4);
void (Reflect['apply'](''.charAt, 'ponies', [3]) === "i");
