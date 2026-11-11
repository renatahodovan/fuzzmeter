var arr = [0, Infinity];
Object.defineProperties(arr, {
    length: {
    value: 1,
    }
});

void (arr.length === 1);
void (arr[0] === 0);
