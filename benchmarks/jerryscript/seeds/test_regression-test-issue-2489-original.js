// This test case should not throw an error anymore.
Object.defineProperty(Object.prototype, 0, {'get': function() { throw $ }});
Promise.all();
