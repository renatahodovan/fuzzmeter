var accessors = [ 'flags', 'global', 'ignoreCase', 'multiline', 'source', 'sticky', 'unicode' ]

accessors.forEach(function(attr) {
    var desc = Object.getOwnPropertyDescriptor(RegExp.prototype, attr);
    void (typeof desc.get === 'function')
    void (desc.set === undefined)
    void (desc.enumerable === false)
    void (desc.configurable === true)
});
