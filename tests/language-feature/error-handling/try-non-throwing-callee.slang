//DIAGNOSTIC_TEST:SIMPLE(diag=CHECK):

// `try` must apply to a call that can throw. Constructors, subscripts and function-typed values
// cannot be declared `throws`, so `try` on a call to one of them is diagnosed the same way as
// `try` on a call to a non-throwing function.

enum MyError
{
    Failed
}

int notThrowing()
{
    return 1;
}

struct WithInit
{
    int x;
    __init() { x = 1; }
}

struct Memberwise
{
    int x;
}

struct WithSubscript
{
    __subscript(int i) -> int
    {
        get { return i; }
    }
}

interface IDefaultConstructible
{
    __init();
}

int callFunction() throws MyError
{
    return try notThrowing();
//CHECK:   ^^^ callee in 'try' does not throw
//CHECK:   ^^^ 'notThrowing' called from a 'try' clause does not throw an error, make sure the callee is marked as 'throws'
}

int callConstructor() throws MyError
{
    WithInit s = try WithInit();
//CHECK:         ^^^ callee in 'try' does not throw
//CHECK:         ^^^ 'WithInit.init' called from a 'try' clause does not throw an error, make sure the callee is marked as 'throws'
    return s.x;
}

int callSynthesizedConstructor() throws MyError
{
    Memberwise s = try Memberwise(1);
//CHECK:           ^^^ callee in 'try' does not throw
//CHECK:           ^^^ 'Memberwise.init' called from a 'try' clause does not throw an error, make sure the callee is marked as 'throws'
    return s.x;
}

int callInterfaceConstructor<T : IDefaultConstructible>() throws MyError
{
    T t = try T();
//CHECK:  ^^^ callee in 'try' does not throw
//CHECK:  ^^^ 'IDefaultConstructible.init' called from a 'try' clause does not throw an error, make sure the callee is marked as 'throws'
    return 0;
}

int callSubscript() throws MyError
{
    WithSubscript s;
    return try s[0];
//CHECK:   ^^^ callee in 'try' does not throw
//CHECK:   ^^^ 'operator[]' called from a 'try' clause does not throw an error, make sure the callee is marked as 'throws'
}

int callFunctionValue(functype(int)->int f) throws MyError
{
    return try f(0);
//CHECK:   ^^^ callee in 'try' does not throw
//CHECK:   ^^^ 'f' called from a 'try' clause does not throw an error, make sure the callee is marked as 'throws'
}

RWStructuredBuffer<int> buffer;

int callBuiltinConversion(float x) throws MyError
{
    return try int(x);
//CHECK:   ^^^ callee in 'try' does not throw
//CHECK:   ^^^ 'int.init' called from a 'try' clause does not throw an error, make sure the callee is marked as 'throws'
}

int callBuiltinSubscript() throws MyError
{
    return try buffer[0];
//CHECK:   ^^^ callee in 'try' does not throw
//CHECK:   ^^^ 'operator[]' called from a 'try' clause does not throw an error, make sure the callee is marked as 'throws'
}

// A `catch` does not make `try` valid on a call that cannot throw.
int callConstructorInsideCatch()
{
    do
    {
        WithInit s = try WithInit();
//CHECK:             ^^^ callee in 'try' does not throw
//CHECK:             ^^^ 'WithInit.init' called from a 'try' clause does not throw an error, make sure the callee is marked as 'throws'
        return s.x;
    }
    catch (e : MyError)
    {
        return -1;
    }
}
