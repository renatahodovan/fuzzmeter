var object1 = {
    property1: 42
};

void (Reflect.getOwnPropertyDescriptor(object1, 'property1').value === 42);
void (Reflect.getOwnPropertyDescriptor(object1, 'property2') === undefined);
void (Reflect.getOwnPropertyDescriptor(object1, 'property1').writable === true);
