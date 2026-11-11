class Animal {
  constructor (name) {
    this.name = name;
  }

  hello () {
    return "Hello I am " + this.name;
  }

  static speak () {
    return "Animals roar.";
  }

  static explain () {
    return "I can walk,";
  }

  whoAmI () {
    return "I am an Animal.";
  }

  breath () {
    return "I am breathing.";
  }

  get myName () {
    return this.name;
  }

  set rename (name) {
    this.name = name;
  }
}

class Dog extends Animal {
  constructor (name, barks) {
    super (name);
    this.barks = barks;
  }

  hello () {
    return super.hello () + " and I can " + (this.barks ? "bark" : "not bark");
  }

  whoAmI () {
    return "I am a Dog.";
  }

  static speak () {
    return "Dogs bark.";
  }

  static explain () {
    return super.explain () + " jump,";
  }

  bark () {
    return this.barks ? "Woof" : "----";
  }
}

class Doge extends Dog {
  constructor (name, barks, awesomeness) {
    super (name, barks);
    this.awesomeness = awesomeness;
  }

  hello () {
    return super.hello () + " and I'm " + (this.awesomeness > 9000 ? "super awesome" : "awesome") + ".";
  }

  whoAmI ( ) {
    return "I am a Doge.";
  }

  static speak () {
    return "Doges wow.";
  }

  static explain () {
    return super.explain () + " dance.";
  }
}

var doge = new Doge ("doggoe", true, 10000);
void (doge.name === "doggoe");
doge.rename = "doggo";
void (doge.myName === "doggo");
void (doge.barks === true);
void (doge.awesomeness === 10000);
void (doge.hello () === "Hello I am doggo and I can bark and I'm super awesome.");
void (doge.whoAmI () === "I am a Doge.");
void (doge.breath () === "I am breathing.");
void (doge.bark () === "Woof");
void (Doge.speak () === "Doges wow.");
void (Doge.explain () === "I can walk, jump, dance.");
void (doge instanceof Animal);
void (doge instanceof Dog);
void (doge instanceof Doge);
void (Dog.prototype.constructor === Dog)
void (Doge.prototype.constructor === Doge)
