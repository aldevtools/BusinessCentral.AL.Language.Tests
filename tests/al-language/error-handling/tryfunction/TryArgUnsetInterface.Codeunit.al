// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-handling-errors-using-try-methods
// Scope: in-scope. An interface variable without an implementation passed to a [TryFunction] or a plain procedure: where the
//   variable comes from (local, global, array element, function result, cleared), what takes it (by value, var, Variant, other
//   codeunit, table procedure) and where the call stands (asserterror, statement, if, and/or, exit, inside a TryFunction, deeper
//   inside the argument expression).
// Fixtures used: Library Assert; "TAE Shape", "TAE Row", "TAE Square", "TAE Other" (TryArgFixtures.al).
// Probe: written for al-runner issue 12871, observed on BC 28.5. Every literal asserted below is what BC produced.
// Facts: an outcome is `<result>|<body ran>|<trace>|<last error text>|<code>` when the call returned, and
//   `raised|<trace>|<last error text>|<code>` when the error left the statement.
// Results: the error of the unset interface is trapped by the [TryFunction] that receives it (result No, body not run);
//   a var parameter is read only in the body; a plain procedure and a statement call raise it.
// Not measured: a [TryFunction] call written directly as the argument of another [TryFunction] whose result is used
//   (NullReferenceException on BC on Linux, not checked on Windows).
// BC versions: 27, 28, 29

codeunit 77056 "TAE Unset Interface Tests"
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
    procedure Returned_IsFalseWithText()
    var
        Shape: Interface "TAE Shape";
        Ok: Boolean;
    begin
        Ok := TryUse(Shape);
        Assert.IsFalse(Ok, 'result');
        Assert.AreEqual('Interface not initialized', GetLastErrorText(), 'text');
    end;

    [Test]
    procedure Local_IgnoringBody()
    var
        Shape: Interface "TAE Shape";
    begin
        Start();
        asserterror Finish(TryIgnore(Shape));
        Check('No|No||Interface not initialized|InvalidOperation');
    end;

    [Test]
    procedure Local_UsingBody()
    var
        Shape: Interface "TAE Shape";
    begin
        Start();
        asserterror Finish(TryUse(Shape));
        Check('No|No||Interface not initialized|InvalidOperation');
    end;

    [Test]
    procedure Assigned_IsServed()
    var
        Square: Codeunit "TAE Square";
        Shape: Interface "TAE Shape";
    begin
        Start();
        Shape := Square;
        asserterror Finish(TryUse(Shape));
        Check('Yes|Yes|||');
    end;

    [Test]
    procedure OtherCodeunit()
    var
        Other: Codeunit "TAE Other";
        Shape: Interface "TAE Shape";
    begin
        Start();
        asserterror Finish(Other.TryOther(Shape, Ran));
        Check('No|No||Interface not initialized|InvalidOperation');
    end;

    [Test]
    procedure ArrayElement()
    var
        Shapes: array[2] of Interface "TAE Shape";
    begin
        Start();
        asserterror Finish(TryIgnore(Shapes[2]));
        Check('No|No||Interface not initialized|InvalidOperation');
    end;

    [Test]
    procedure EarlierArgumentCalls()
    var
        Shape: Interface "TAE Shape";
    begin
        Start();
        asserterror Finish(TryNumberShape(Traced(1), Shape));
        Check('No|No|1;|Interface not initialized|InvalidOperation');
    end;

    [Test]
    procedure LaterArgumentCalls()
    var
        Shape: Interface "TAE Shape";
    begin
        Start();
        asserterror Finish(TryShapeNumber(Shape, Traced(2)));
        Check('No|No|2;|Interface not initialized|InvalidOperation');
    end;

    [Test]
    procedure Statement_Raises()
    var
        Shape: Interface "TAE Shape";
    begin
        Start();
        asserterror
        begin
            TryIgnore(Shape);
            Finish(true);
        end;
        Check('raised||Interface not initialized|InvalidOperation');
    end;

    [Test]
    procedure ByVar_UsingBody()
    var
        Shape: Interface "TAE Shape";
    begin
        Start();
        asserterror Finish(TryVar(Shape));
        Check('No|Yes||Interface not initialized|InvalidOperation');
    end;

    [Test]
    procedure PlainProcedure_Raises()
    var
        Shape: Interface "TAE Shape";
    begin
        Start();
        asserterror Finish(Plain(Shape) = 3);
        Check('raised||Interface not initialized|InvalidOperation');
    end;

    [Test]
    procedure FunctionResult_NeverAssigned()
    begin
        Start();
        asserterror Finish(TryIgnore(NeverAssigned()));
        Check('No|No|n;|Interface not initialized|InvalidOperation');
    end;

    [Test]
    procedure FunctionResult_ExitOfUnset()
    begin
        Start();
        asserterror Finish(TryIgnore(ExitsUnset()));
        Check('No|No|e;|Interface not initialized|InvalidOperation');
    end;

    [Test]
    procedure GlobalVariable()
    begin
        Start();
        asserterror Finish(TryIgnore(GlobalShape));
        Check('No|No||Interface not initialized|InvalidOperation');
    end;

    [Test]
    procedure ClearedVariable()
    var
        Square: Codeunit "TAE Square";
        Shape: Interface "TAE Shape";
    begin
        Start();
        Shape := Square;
        Clear(Shape);
        asserterror Finish(TryIgnore(Shape));
        Check('No|No||Interface not initialized|InvalidOperation');
    end;

    [Test]
    procedure VariantParameter()
    var
        Shape: Interface "TAE Shape";
    begin
        Start();
        asserterror Finish(TryVariant(Shape));
        Check('No|No||Interface not initialized|InvalidOperation');
    end;

    [Test]
    procedure TableProcedure()
    var
        Row: Record "TAE Row";
        Shape: Interface "TAE Shape";
    begin
        Start();
        asserterror Finish(Row.TryRow(Shape));
        Check('No|No||Interface not initialized|InvalidOperation');
    end;

    [Test]
    procedure InIf()
    var
        Shape: Interface "TAE Shape";
    begin
        Start();
        asserterror
            if TryIgnore(Shape) then
                Finish(true)
            else
                Finish(false);
        Check('No|No||Interface not initialized|InvalidOperation');
    end;

    [Test]
    procedure InIfNot()
    var
        Shape: Interface "TAE Shape";
    begin
        Start();
        asserterror
            if not TryIgnore(Shape) then
                Finish(false)
            else
                Finish(true);
        Check('No|No||Interface not initialized|InvalidOperation');
    end;

    [Test]
    procedure InExpression_Or()
    var
        Shape: Interface "TAE Shape";
    begin
        Start();
        asserterror Finish(TryIgnore(Shape) or (Traced(3) = 4));
        Check('No|No|3;|Interface not initialized|InvalidOperation');
    end;

    [Test]
    procedure InExpression_And()
    var
        Shape: Interface "TAE Shape";
    begin
        Start();
        asserterror Finish(TryIgnore(Shape) and (Traced(3) = 3));
        Check('No|No|3;|Interface not initialized|InvalidOperation');
    end;

    [Test]
    procedure InExit()
    var
        Shape: Interface "TAE Shape";
    begin
        Start();
        asserterror Finish(ExitsTry(Shape));
        Check('No|No|x;|Interface not initialized|InvalidOperation');
    end;

    [Test]
    procedure InsideTryFunctionBody()
    begin
        Start();
        asserterror Finish(TryOuter());
        Check('Yes|No|o No;|Interface not initialized|InvalidOperation');
    end;

    [Test]
    procedure RepeatedCall()
    var
        Shape: Interface "TAE Shape";
        I: Integer;
    begin
        Start();
        for I := 1 to 3 do
            if not TryIgnore(Shape) then
                Trace += Format(I) + ';';
        asserterror Finish(TryIgnore(Shape));
        Check('No|No|1;2;3;|Interface not initialized|InvalidOperation');
    end;

    [Test]
    procedure Deeper_PlainProcedureOfArgument()
    var
        Shape: Interface "TAE Shape";
    begin
        Start();
        asserterror Finish(TryNumber(Plain(Shape)));
        Check('No|No||Interface not initialized|InvalidOperation');
    end;

    [Test]
    procedure Deeper_OtherCodeunitProcedure()
    var
        Other: Codeunit "TAE Other";
        Shape: Interface "TAE Shape";
    begin
        Start();
        asserterror Finish(TryNumber(Other.PlainOther(Shape)));
        Check('No|No||Interface not initialized|InvalidOperation');
    end;

    [Test]
    procedure Deeper_Format()
    var
        Shape: Interface "TAE Shape";
    begin
        Start();
        asserterror Finish(TryText(Format(Shape)));
        Check('No|No||Interface not initialized|InvalidOperation');
    end;

    [Test]
    procedure Deeper_CallOnUnset()
    var
        Shape: Interface "TAE Shape";
    begin
        Start();
        asserterror Finish(TryNumber(Shape.Sides()));
        Check('No|No||Interface not initialized|InvalidOperation');
    end;

    [Test]
    procedure Deeper_ListContains()
    var
        Shapes: List of [Interface "TAE Shape"];
        Shape: Interface "TAE Shape";
    begin
        Start();
        asserterror Finish(TryBoolean(Shapes.Contains(Shape)));
        Check('No|No||The function is not supported on lists of type ''Microsoft.Dynamics.Nav.Runtime.NavInterfaceHandle''.|NotSupportedOperation');
    end;

    [TryFunction]
    local procedure TryIgnore(Shape: Interface "TAE Shape")
    begin
        Ran := true;
    end;

    [TryFunction]
    local procedure TryUse(Shape: Interface "TAE Shape")
    begin
        Ran := true;
        if Shape.Sides() = 0 then;
    end;

    [TryFunction]
    local procedure TryVar(var Shape: Interface "TAE Shape")
    begin
        Ran := true;
        if Shape.Sides() = 0 then;
    end;

    [TryFunction]
    local procedure TryNumberShape(N: Integer; Shape: Interface "TAE Shape")
    begin
        Ran := true;
    end;

    [TryFunction]
    local procedure TryShapeNumber(Shape: Interface "TAE Shape"; N: Integer)
    begin
        Ran := true;
    end;

    [TryFunction]
    local procedure TryVariant(V: Variant)
    begin
        Ran := true;
    end;

    [TryFunction]
    local procedure TryNumber(N: Integer)
    begin
        Ran := true;
    end;

    [TryFunction]
    local procedure TryText(T: Text)
    begin
        Ran := true;
    end;

    [TryFunction]
    local procedure TryBoolean(B: Boolean)
    begin
        Ran := true;
        Trace += 'b ' + YesNo(B) + ';';
    end;

    [TryFunction]
    local procedure TryOuter()
    var
        Shape: Interface "TAE Shape";
        Ok: Boolean;
    begin
        Ok := TryIgnore(Shape);
        Trace += 'o ' + YesNo(Ok) + ';';
    end;

    local procedure ExitsTry(var Shape: Interface "TAE Shape"): Boolean
    begin
        Trace += 'x;';
        exit(TryIgnore(Shape));
    end;

    local procedure NeverAssigned(): Interface "TAE Shape"
    begin
        Trace += 'n;';
    end;

    local procedure ExitsUnset(): Interface "TAE Shape"
    var
        Shape: Interface "TAE Shape";
    begin
        Trace += 'e;';
        exit(Shape);
    end;

    local procedure Plain(Shape: Interface "TAE Shape"): Integer
    begin
        Trace += 'p;';
        exit(3);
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
