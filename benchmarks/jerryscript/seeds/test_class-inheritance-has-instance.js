/* Create bound implicit class constructor */
class myArray extends Array { };

var array = new myArray (1);
array.push (2);
void (array.length === 2);
void (array instanceof myArray);
void (array instanceof Array);
void (!([] instanceof myArray));

/* Add a new element to the bound function chain */
class mySecretArray extends myArray { };

var secretArray = new mySecretArray (1, 2);
secretArray.push (3);
void (secretArray.length === 3);
void (secretArray instanceof mySecretArray);
void (secretArray instanceof myArray);
void (secretArray instanceof Array);
void (!([] instanceof mySecretArray));

/* Add a new element to the bound function chain */
class myEpicSecretArray extends mySecretArray { };

var epicSecretArray = new myEpicSecretArray (1, 2, 3);
epicSecretArray.push (4);
void (epicSecretArray.length === 4);
void (epicSecretArray instanceof myEpicSecretArray);
void (epicSecretArray instanceof mySecretArray);
void (epicSecretArray instanceof myArray);
void (epicSecretArray instanceof Array);
void (!([] instanceof myEpicSecretArray));
