try {
    function NoParent ( ) { }
    Number.constructor( NoParent, Symbol.hasInstance, { })
    void (false)
} catch (e) {
    void (e instanceof TypeError);
}
