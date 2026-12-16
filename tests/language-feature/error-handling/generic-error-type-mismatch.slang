//DIAGNOSTIC_TEST:SIMPLE(diag=CHECK):

// `try` compares the caller's error type with the callee's error type after substitution, so a
// generic callee whose error type parameter is bound to a different type is still rejected.

enum MyError
{
    Fail
}

int passThrough<E>(int value, E error) throws E
{
    throw error;
}

int caller() throws MyError
{
    return try passThrough<int>(1, 0);
//CHECK:   ^^^ incompatible error types
//CHECK:   ^^^ the error type `int` of callee `passThrough` is not compatible with the caller's error type `MyError`.
}
