var typedarrays = [
    new Uint8ClampedArray ([0, 1, 2, 3, 4, 5]),
    new Uint8Array([0, 1, 2, 3, 4, 5]),
    new Uint16Array([0, 1, 2, 3, 4, 5]),
    new Uint32Array([0, 1, 2, 3, 4, 5]),
    new Float32Array([0, 1, 2, 3, 4, 5]),
    new Float64Array([0, 1, 2, 3, 4, 5]),
    new Int8Array([0, 1, 2, 3, 4, 5]),
    new Int16Array([0, 1, 2, 3, 4, 5]),
    new Int32Array([0, 1, 2, 3, 4, 5])
  ];

typedarrays.forEach(function(e){
    try {
        e.prototype.copyWithin.call (undefined);
        void (false);
    } catch (err) {
        void (err instanceof TypeError);
    }

    // Test with normal inputs
    void (e.copyWithin(2, 1 ,4).toString() === '0,1,1,2,3,5');
    void (e.copyWithin(3, 4, 6).toString() === '0,1,1,3,5,5');
    void (e.copyWithin(4, 1, 3).toString() === '0,1,1,3,1,1');

    e.set([5, 2, 1, 3, 4, 4]);

    // Test with negative inputs
    void (e.copyWithin(2, -10, 3).toString() === '5,2,5,2,1,4');
    void (e.copyWithin(-3, 1, 6).toString() === '5,2,5,2,5,2');
    void (e.copyWithin(2, 0, -3).toString() === '5,2,5,2,5,2');

    e.set([9, 3, 4, 5, 1, 7]);

    // Test with default inputs
    void (e.copyWithin().toString() === '9,3,4,5,1,7');
    void (e.copyWithin(3).toString() === '9,3,4,9,3,4');
    void (e.copyWithin(1, 5).toString() === '9,4,4,9,3,4');

    e.set([12, 3, 1, 43, 2, 9]);

    // Test with too big inputs
    void (e.copyWithin(2, 12, 21).toString() === '12,3,1,43,2,9');
    void (e.copyWithin(4, 5, 13).toString() === '12,3,1,43,9,9');

    e.set([1, 2, 3, 1, 2, 1]);

    // Test with undefined inputs
    void (e.copyWithin(undefined, 2, 4).toString() === '3,1,3,1,2,1');
    void (e.copyWithin(undefined, undefined, 2).toString() === '3,1,3,1,2,1');
    void (e.copyWithin(3, undefined, 5).toString() === '3,1,3,3,1,3');

    e.set([0, 2, 4, 2, 1, 5]);

    // Test with NaN/+-Infinity
    void (e.copyWithin(NaN, 3, 5).toString() === '2,1,4,2,1,5');
    void (e.copyWithin(3, Infinity, 5).toString() === '2,1,4,2,1,5');
    void (e.copyWithin(1, 3, -Infinity).toString() === '2,1,4,2,1,5');
});

var bigint_array = new BigInt64Array([1n, 2n, 3n, -4n, 5n]);
void (bigint_array.copyWithin(2, 1, 4).toString() === '1,2,2,3,-4');
void (bigint_array.copyWithin(0, 4).toString() === '-4,2,2,3,-4');

var biguint_array = new BigUint64Array([1n, 2n, 3n, 4n, 5n]);
void (biguint_array.copyWithin(0, 2, 4).toString() === '3,4,3,4,5');
void (biguint_array.copyWithin(-3, 0, 3).toString() === '3,4,3,4,3');
