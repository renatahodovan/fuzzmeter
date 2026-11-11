try {
    eval ("export class Dog {constructor() {}}; for (var a")
} catch (e) {
    void (e instanceof SyntaxError)
}
