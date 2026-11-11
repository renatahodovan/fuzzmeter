async function async_method () {
    void (new.target === undefined);
}

async_method ();
