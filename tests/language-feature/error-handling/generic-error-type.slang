//TEST(compute):COMPARE_COMPUTE(filecheck-buffer=CHECK): -cpu -shaderobj -output-using-type
//TEST(compute):COMPARE_COMPUTE(filecheck-buffer=CHECK): -vk -shaderobj -output-using-type

// `try` checks the callee's error type after substitution, so a call to a generic function or
// method whose `throws` clause names a type parameter is accepted when the argument for that
// parameter is the caller's error type, and is caught by a `catch` of that type.

//TEST_INPUT:ubuffer(data=[0 0 0 0 0], stride=4):out,name=outputBuffer
RWStructuredBuffer<int> outputBuffer;

enum MyError
{
    Fail = 7
}

int passThrough<E>(int value, bool fail, E error) throws E
{
    if (fail)
        throw error;
    return value;
}

struct Thrower<E>
{
    E error;

    int run(int value, bool fail) throws E
    {
        if (fail)
            throw error;
        return value;
    }
}

int callExplicit(bool fail) throws MyError
{
    return try passThrough<MyError>(5, fail, MyError.Fail);
}

int callInferred(bool fail) throws MyError
{
    return try passThrough(6, fail, MyError.Fail);
}

int callMethod(bool fail) throws MyError
{
    Thrower<MyError> thrower;
    thrower.error = MyError.Fail;
    return try thrower.run(8, fail);
}

int catchInCaller(bool fail)
{
    do
    {
        return try passThrough<MyError>(9, fail, MyError.Fail);
    }
    catch (e : MyError)
    {
        return 10 + reinterpret<int>(e);
    }
}

[numthreads(1, 1, 1)]
void computeMain()
{
    outputBuffer[3] = catchInCaller(true);
    do
    {
        outputBuffer[0] = try callExplicit(false);
        outputBuffer[1] = try callInferred(false);
        outputBuffer[2] = try callMethod(false);
        outputBuffer[4] = try callExplicit(true);
    }
    catch (e : MyError)
    {
        outputBuffer[4] = reinterpret<int>(e);
    }
}

// CHECK: 5
// CHECK-NEXT: 6
// CHECK-NEXT: 8
// CHECK-NEXT: 17
// CHECK-NEXT: 7
