var array = [1, 2, 3];
var idx_50 = array.lastIndexOf(50, {
    valueOf: function() {
        // Trigger removing elements from fast array.
        array.length = 0;
    }
})

void (idx_50 === -1);

var idx_51 = array.lastIndexOf(51, {
    valueOf: function() {
        array.push(51)
        return 10;
    }
})

void (idx_51 === -1);
