// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-getlasterrorobject-method
// Scope: in-scope, but ONLY for a Target = OnPrem app, AL compiler 18.0 or newer (see GetLastErrorObject.al)
// Fixtures used: self-contained codeunits 61464, 61465 and 61468
// Facts: the .NET object of the last error after a failed BindSubscription or UnbindSubscription, Boolean form and
//   statement form. The text, code and call stack are pinned in BleLastErrorTests.al of the AL Language Coverage Tests app.
//   Format of the object: the Boolean form gives the message line and two platform frames. The statement form has the
//   same two frames first; its later lines depend on the app and are not asserted. Measured on the 28 series.
dotnet
{
    assembly("mscorlib")
    {
        type("System.Exception"; LtBindExc) { }
        type("System.Type"; LtBindType) { }
    }
}

codeunit 61464 "LT Bind Static"
{
}

codeunit 61465 "LT Bind Manual"
{
    EventSubscriberInstance = Manual;
}

codeunit 61468 "LT Bind Error Object Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        NotManualTxt: Label 'The binding of codeunit %1 was unsuccessful. The codeunit does not use manual binding', Locked = true;
        BoundTxt: Label 'The binding of codeunit %1 was unsuccessful. The codeunit has already been bound.', Locked = true;

    [Test]
    procedure FalseBindOfAStaticCodeunit()
    var
        Static: Codeunit "LT Bind Static";
    begin
        ClearLastError();
        Assert.IsFalse(BindSubscription(Static), 'bind');
        CheckBindingObject(StrSubstNo(NotManualTxt, Format(Codeunit::"LT Bind Static", 0, 9)));
        CheckFormatIsToString();
    end;

    [Test]
    procedure FalseSecondBindReplacesAnEarlierError()
    var
        Manual: Codeunit "LT Bind Manual";
    begin
        BindSubscription(Manual);
        ClearLastError();
        asserterror Error('x');
        Assert.IsFalse(BindSubscription(Manual), 'second bind');
        CheckBindingObject(StrSubstNo(BoundTxt, Format(Codeunit::"LT Bind Manual", 0, 9)));
        CheckFormatIsToString();
    end;

    [Test]
    procedure RaisingUnbindOfAStaticCodeunit()
    var
        Static: Codeunit "LT Bind Static";
    begin
        ClearLastError();
        asserterror UnbindSubscription(Static);
        CheckBindingObject(StrSubstNo(NotManualTxt, Format(Codeunit::"LT Bind Static", 0, 9)));
    end;

    [Test]
    procedure FalseBindTraceIsTwoPlatformFrames()
    var
        Static: Codeunit "LT Bind Static";
        Lines: List of [Text];
    begin
        ClearLastError();
        Assert.IsFalse(BindSubscription(Static), 'bind');
        Lines := LastErrorObjectLines();
        Assert.AreEqual(3, Lines.Count(), 'line count');
        CheckBindFrames(Lines);
    end;

    [Test]
    procedure FalseUnbindTraceIsTwoPlatformFrames()
    var
        Static: Codeunit "LT Bind Static";
        Lines: List of [Text];
    begin
        ClearLastError();
        Assert.IsFalse(UnbindSubscription(Static), 'unbind');
        Lines := LastErrorObjectLines();
        Assert.AreEqual(3, Lines.Count(), 'line count');
        CheckUnbindFrames(Lines);
    end;

    [Test]
    procedure RaisingUnbindTraceStartsWithPlatformFrames()
    var
        Static: Codeunit "LT Bind Static";
    begin
        ClearLastError();
        asserterror UnbindSubscription(Static);
        CheckUnbindFrames(LastErrorObjectLines());
    end;

    local procedure LastErrorObjectLines(): List of [Text]
    var
        Exc: DotNet LtBindExc;
        LineFeed: Text[1];
    begin
        Exc := GetLastErrorObject();
        LineFeed[1] := 10;
        exit(Format(Exc).Split(LineFeed));
    end;

    local procedure CheckBindFrames(Lines: List of [Text])
    begin
        Assert.AreEqual('   at Microsoft.Dynamics.Nav.Runtime.NavCodeunit.BindSubscription()', Lines.Get(2), 'second line');
        Assert.AreEqual(
            '   at Microsoft.Dynamics.Nav.Runtime.ALSession.ALBindSubscription(DataError errorLevel, Object codeunit)',
            Lines.Get(3), 'third line');
    end;

    local procedure CheckUnbindFrames(Lines: List of [Text])
    begin
        Assert.AreEqual('   at Microsoft.Dynamics.Nav.Runtime.NavCodeunit.UnBindSubscription()', Lines.Get(2), 'second line');
        Assert.AreEqual(
            '   at Microsoft.Dynamics.Nav.Runtime.ALSession.ALUnbindSubscription(DataError errorLevel, Object codeunit)',
            Lines.Get(3), 'third line');
    end;

    local procedure CheckFormatIsToString()
    var
        Exc: DotNet LtBindExc;
    begin
        Exc := GetLastErrorObject();
        Assert.AreEqual(Exc.ToString(), Format(Exc), 'Format is ToString');
    end;

    local procedure CheckBindingObject(Expected: Text)
    var
        Exc: DotNet LtBindExc;
        TypeOfExc: DotNet LtBindType;
        Lines: Text;
        LineFeed: Text[1];
    begin
        Assert.AreEqual(Expected, GetLastErrorText(), 'text');
        Exc := GetLastErrorObject();
        Assert.IsFalse(IsNull(Exc), 'object');
        TypeOfExc := Exc.GetType();
        Assert.AreEqual('Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLEventBindingException', TypeOfExc.FullName, 'type');
        Assert.AreEqual(Expected, Exc.Message, 'message');
        Assert.IsTrue(IsNull(Exc.InnerException), 'inner exception');
        LineFeed[1] := 10;
        Lines := Exc.ToString() + LineFeed;
        Assert.AreEqual(
            'Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLEventBindingException: ' + Expected,
            CopyStr(Lines, 1, StrPos(Lines, LineFeed) - 1), 'first line');
        Assert.IsTrue(StrPos(Lines, '   at ') > 0, 'frames');
        TypeOfExc := Exc.GetBaseException().GetType();
        Assert.AreEqual('Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLEventBindingException', TypeOfExc.FullName, 'base type');
        Assert.AreEqual(Expected, Exc.GetBaseException().Message, 'base message');
        Assert.IsTrue(Exc.Equals(Exc), 'equals itself');
    end;
}
