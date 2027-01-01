// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-handling-errors-using-try-methods
// Scope: in-scope. When an unset interface argument is read, relative to a later argument of the same call: a later argument that
//   records itself, raises, divides by zero, assigns or clears the variable; for [TryFunction] and plain procedures, Variant
//   parameters, Format and List.Set. Also a [TryFunction] result used as an argument of a plain procedure, through a procedure,
//   and in a statement whose outer result is not used.
// Fixtures used: Library Assert; "TAE Shape", "TAE Square", "TAE Other" (TryArgFixtures.al).
// Probe: written for al-runner issue 12871, observed on BC 28.5. Every literal asserted below is what BC produced.
// Facts: an outcome is `<result>|<body ran>|<trace>|<last error text>|<code>` when the call returned, and
//   `raised|<trace>|<last error text>|<code>` when the error left the statement.
// Results: an Interface parameter reads its variable after all arguments are evaluated, in plain procedures too: a later
//   argument runs first, its error wins, and a variable it assigns or clears counts. A Variant parameter and Format read at
//   their place.
// Not measured: a [TryFunction] call written directly as the argument of another [TryFunction] whose result is used
//   (NullReferenceException on BC on Linux, not checked on Windows).
// BC versions: 27, 28, 29

codeunit 77058 "TAE Later Argument Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        GlobalShape: Interface "TAE Shape";
        Ran: Boolean;
        Ended: Boolean;
        Trace: Text;
        Outcome: Text;

    [Test]
    procedure Later_Plain()
    var
        Shape: Interface "TAE Shape";
    begin
        Start();
        asserterror Finish(PlainShapeNumber(Shape, Traced(2)) = 3);
        Check('raised|2;|Interface not initialized|InvalidOperation');
    end;

    [Test]
    procedure Later_PlainStatement()
    var
        Shape: Interface "TAE Shape";
    begin
        Start();
        asserterror PlainShapeNumber(Shape, Traced(2));
        Check('raised|2;|Interface not initialized|InvalidOperation');
    end;

    [Test]
    procedure Later_PlainOtherCodeunit()
    var
        Other: Codeunit "TAE Other";
        Shape: Interface "TAE Shape";
    begin
        Start();
        asserterror Finish(Other.PlainOtherNumber(Shape, Traced(2)) = 3);
        Check('raised|2;|Interface not initialized|InvalidOperation');
    end;

    [Test]
    procedure Later_PlainVariant()
    var
        Shape: Interface "TAE Shape";
    begin
        Start();
        asserterror Finish(PlainVariantNumber(Shape, Traced(2)) = 3);
        Check('raised||Interface not initialized|InvalidOperation');
    end;

    [Test]
    procedure Later_TryVariant()
    var
        Shape: Interface "TAE Shape";
    begin
        Start();
        asserterror Finish(TryVariantNumber(Shape, Traced(2)));
        Check('No|No||Interface not initialized|InvalidOperation');
    end;

    [Test]
    procedure Later_TryStatement()
    var
        Shape: Interface "TAE Shape";
    begin
        Start();
        asserterror
        begin
            TryShapeNumber(Shape, Traced(2));
            Finish(true);
        end;
        Check('raised|2;|Interface not initialized|InvalidOperation');
    end;

    [Test]
    procedure Later_TryRaises()
    var
        Shape: Interface "TAE Shape";
    begin
        Start();
        asserterror Finish(TryShapeNumber(Shape, Raises()));
        Check('No|No|r;|The argument raises|Dialog');
    end;

    [Test]
    procedure Later_TryDividesByZero()
    var
        Shape: Interface "TAE Shape";
        Zero: Integer;
    begin
        Start();
        asserterror Finish(TryShapeNumber(Shape, 1 div Zero));
        Check('raised||Attempted to divide by zero.|AL:DivideByZero');
    end;

    [Test]
    procedure Later_PlainRaises()
    var
        Shape: Interface "TAE Shape";
    begin
        Start();
        asserterror Finish(PlainShapeNumber(Shape, Raises()) = 3);
        Check('raised|r;|The argument raises|Dialog');
    end;

    [Test]
    procedure Later_TryFormat()
    var
        Shape: Interface "TAE Shape";
    begin
        Start();
        asserterror Finish(TryTextNumber(Format(Shape), Traced(2)));
        Check('No|No||Interface not initialized|InvalidOperation');
    end;

    [Test]
    procedure Later_TryArrayElement()
    var
        Shapes: array[2] of Interface "TAE Shape";
    begin
        Start();
        asserterror Finish(TryShapeNumber(Shapes[2], Traced(2)));
        Check('No|No|2;|Interface not initialized|InvalidOperation');
    end;

    [Test]
    procedure Later_TryFunctionResult()
    begin
        Start();
        asserterror Finish(TryShapeNumber(NeverAssigned(), Traced(2)));
        Check('No|No|n;2;|Interface not initialized|InvalidOperation');
    end;

    [Test]
    procedure Later_TrySetsTheVariable()
    begin
        Start();
        Clear(GlobalShape);
        asserterror Finish(TryShapeNumber(GlobalShape, SetsGlobal()));
        Check('Yes|Yes|set;s4;||');
    end;

    [Test]
    procedure Later_TryClearsTheVariable()
    var
        Square: Codeunit "TAE Square";
    begin
        Start();
        GlobalShape := Square;
        asserterror Finish(TryShapeNumber(GlobalShape, ClearsGlobal()));
        Check('No|No|clear;|Interface not initialized|InvalidOperation');
    end;

    [Test]
    procedure Later_PlainSetsTheVariable()
    begin
        Start();
        Clear(GlobalShape);
        asserterror Finish(PlainShapeNumber(GlobalShape, SetsGlobal()) = 3);
        Check('Yes|No|set;p;s4;||');
    end;

    [Test]
    procedure Later_PlainClearsTheVariable()
    var
        Square: Codeunit "TAE Square";
    begin
        Start();
        GlobalShape := Square;
        asserterror Finish(PlainShapeNumber(GlobalShape, ClearsGlobal()) = 3);
        Check('raised|clear;|Interface not initialized|InvalidOperation');
    end;

    [Test]
    procedure Later_ListSet()
    var
        Shapes: List of [Interface "TAE Shape"];
        Shape: Interface "TAE Shape";
    begin
        Start();
        asserterror Shapes.Set(Traced(1), Shape);
        Check('raised|1;|Interface not initialized|InvalidOperation');
    end;

    [Test]
    procedure TryResultIntoPlainProcedure()
    var
        Shape: Interface "TAE Shape";
    begin
        Start();
        asserterror Finish(PlainBoolean(TryIgnore(Shape)));
        Check('No|No|b No;|Interface not initialized|InvalidOperation');
    end;

    [Test]
    procedure TryResultThroughProcedure()
    var
        Shape: Interface "TAE Shape";
    begin
        Start();
        asserterror Finish(TryBoolean(ExitsTry(Shape)));
        Check('Yes|Yes|x;b No;|Interface not initialized|InvalidOperation');
    end;

    [Test]
    procedure TryResultIntoTryStatement()
    var
        Shape: Interface "TAE Shape";
    begin
        Start();
        asserterror
        begin
            TryBoolean(TryIgnore(Shape));
            Finish(true);
        end;
        Check('Yes|Yes|b No;|Interface not initialized|InvalidOperation');
    end;

    [TryFunction]
    local procedure TryIgnore(Shape: Interface "TAE Shape")
    begin
        Ran := true;
    end;

    [TryFunction]
    local procedure TryShapeNumber(Shape: Interface "TAE Shape"; N: Integer)
    begin
        Ran := true;
        Trace += 's' + Format(Shape.Sides()) + ';';
    end;

    [TryFunction]
    local procedure TryVariantNumber(V: Variant; N: Integer)
    begin
        Ran := true;
    end;

    [TryFunction]
    local procedure TryTextNumber(T: Text; N: Integer)
    begin
        Ran := true;
    end;

    [TryFunction]
    local procedure TryBoolean(B: Boolean)
    begin
        Ran := true;
        Trace += 'b ' + YesNo(B) + ';';
    end;

    local procedure ExitsTry(var Shape: Interface "TAE Shape"): Boolean
    begin
        Trace += 'x;';
        exit(TryIgnore(Shape));
    end;

    local procedure PlainBoolean(B: Boolean): Boolean
    begin
        Trace += 'b ' + YesNo(B) + ';';
        exit(B);
    end;

    local procedure PlainShapeNumber(Shape: Interface "TAE Shape"; N: Integer): Integer
    begin
        Trace += 'p;';
        Trace += 's' + Format(Shape.Sides()) + ';';
        exit(3);
    end;

    local procedure PlainVariantNumber(V: Variant; N: Integer): Integer
    begin
        Trace += 'p;';
        exit(3);
    end;

    local procedure NeverAssigned(): Interface "TAE Shape"
    begin
        Trace += 'n;';
    end;

    local procedure SetsGlobal(): Integer
    var
        Square: Codeunit "TAE Square";
    begin
        Trace += 'set;';
        GlobalShape := Square;
    end;

    local procedure ClearsGlobal(): Integer
    begin
        Trace += 'clear;';
        Clear(GlobalShape);
    end;

    local procedure Raises(): Integer
    begin
        Trace += 'r;';
        Error('The argument raises');
    end;

    local procedure Traced(N: Integer): Integer
    begin
        Trace += Format(N) + ';';
        exit(N);
    end;

    local procedure YesNo(B: Boolean): Text
    begin
        if B then
            exit('Yes');
        exit('No');
    end;

    local procedure Start()
    begin
        ClearLastError();
        Ran := false;
        Ended := false;
        Trace := '';
        Outcome := '';
    end;

    local procedure Finish(Ok: Boolean)
    begin
        Ended := true;
        Outcome := YesNo(Ok) + '|' + YesNo(Ran) + '|' + Trace + '|' + GetLastErrorText() + '|' + GetLastErrorCode();
        Error('end');
    end;

    local procedure Check(Expected: Text)
    begin
        if not Ended then
            Outcome := 'raised|' + Trace + '|' + GetLastErrorText() + '|' + GetLastErrorCode();
        Assert.AreEqual(Expected, Outcome, 'outcome');
    end;
}
