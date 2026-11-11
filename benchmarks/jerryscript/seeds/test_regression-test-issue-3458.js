class Animal {}
class Dog extends Animal {
  static explain () {
    super.f = 8
  }
}

void (Dog.f === undefined);
void (Animal.f === undefined);

Dog.explain ()

void (Animal.f === undefined);
void (Dog.f === 8);
