// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-deprecating-with-statements-overview
// Scope: in-scope (Cloud-compatible)
// Fixtures used: none of the shared tables (an extension of a table of another app is under test)
// BC versions: 27.5+
//
// Area: the implicit with of ImplicitWithSameName.al where the record's procedure comes from a table extension in an app
// that the calling object's app does not depend on: OnRun, a page and a report data item trigger of al-language-xapp-a x
// a call, a call without parentheses and the name of a system function. The extension of this app counts nowhere there.
// Left out: code of this app, which sees the extension (the extension cells of ImplicitWithSameName.al).

// local object: its procedures are under test
tableextension 94727 "LT ImplApp Row Ext" extends "XA ImplWith Row"
{
    procedure Describe(): Text
    begin
        exit('extension');
    end;

    procedure Random(Value: Integer): Integer
    begin
        exit(1000);
    end;
}

codeunit 94727 "LT ImplApp Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure ImplicitWith_OnRun_ExtensionOfAnUnknownApp_Call_RunsTheOwn()
    // CLAIM: in OnRun, a call runs the object's own procedure when only a table extension of an app the object's app does not know has the name too.
    var
        Row: Record "XA ImplWith Row";
    begin
        Initialize();

        Row.Result := 'call';
        Row.Insert();
        Codeunit.Run(Codeunit::"XA ImplWith Code", Row);

        Assert.AreEqual('own', Row.Result, 'call');
    end;

    [Test]
    procedure ImplicitWith_OnRun_ExtensionOfAnUnknownApp_NoParentheses_RunsTheOwn()
    // CLAIM: in OnRun, a call without parentheses runs the object's own procedure when only a table extension of an app the object's app does not know has the name too.
    var
        Row: Record "XA ImplWith Row";
    begin
        Initialize();

        Row.Result := 'no parentheses';
        Row.Insert();
        Codeunit.Run(Codeunit::"XA ImplWith Code", Row);

        Assert.AreEqual('own', Row.Result, 'no parentheses');
    end;

    [Test]
    procedure ImplicitWith_OnRun_ExtensionOfAnUnknownApp_SystemFunction_RunsTheSystems()
    // CLAIM: in OnRun, a system function stays the system's when only a table extension of an app the object's app does not know has the name too.
    var
        Row: Record "XA ImplWith Row";
    begin
        Initialize();

        Row.Result := 'system function';
        Row.Insert();
        Codeunit.Run(Codeunit::"XA ImplWith Code", Row);

        Assert.AreEqual('1', Row.Result, 'system function');
    end;

    [Test]
    procedure ImplicitWith_Page_ExtensionOfAnUnknownApp_Call_RunsTheOwn()
    // CLAIM: in a page, a call runs the object's own procedure when only a table extension of an app the object's app does not know has the name too.
    var
        Row: Record "XA ImplWith Row";
        Caller: Page "XA ImplWith Page";
    begin
        Initialize();

        Assert.AreEqual('own', Caller.Ask('call'), 'call');
    end;

    [Test]
    procedure ImplicitWith_Page_ExtensionOfAnUnknownApp_NoParentheses_RunsTheOwn()
    // CLAIM: in a page, a call without parentheses runs the object's own procedure when only a table extension of an app the object's app does not know has the name too.
    var
        Row: Record "XA ImplWith Row";
        Caller: Page "XA ImplWith Page";
    begin
        Initialize();

        Assert.AreEqual('own', Caller.Ask('no parentheses'), 'no parentheses');
    end;

    [Test]
    procedure ImplicitWith_Page_ExtensionOfAnUnknownApp_SystemFunction_RunsTheSystems()
    // CLAIM: in a page, a system function stays the system's when only a table extension of an app the object's app does not know has the name too.
    var
        Row: Record "XA ImplWith Row";
        Caller: Page "XA ImplWith Page";
    begin
        Initialize();

        Assert.AreEqual('1', Caller.Ask('system function'), 'system function');
    end;

    [Test]
    procedure ImplicitWith_Report_ExtensionOfAnUnknownApp_Call_RunsTheOwn()
    // CLAIM: in a report data item trigger, a call runs the object's own procedure when only a table extension of an app the object's app does not know has the name too.
    var
        Row: Record "XA ImplWith Row";
        Caller: Report "XA ImplWith Report";
    begin
        Initialize();

        Row.Insert();
        Caller.SetForm('call');
        asserterror Caller.Run();

        Assert.AreEqual('own', GetLastErrorText(), 'call');
    end;

    [Test]
    procedure ImplicitWith_Report_ExtensionOfAnUnknownApp_NoParentheses_RunsTheOwn()
    // CLAIM: in a report data item trigger, a call without parentheses runs the object's own procedure when only a table extension of an app the object's app does not know has the name too.
    var
        Row: Record "XA ImplWith Row";
        Caller: Report "XA ImplWith Report";
    begin
        Initialize();

        Row.Insert();
        Caller.SetForm('no parentheses');
        asserterror Caller.Run();

        Assert.AreEqual('own', GetLastErrorText(), 'no parentheses');
    end;

    [Test]
    procedure ImplicitWith_Report_ExtensionOfAnUnknownApp_SystemFunction_RunsTheSystems()
    // CLAIM: in a report data item trigger, a system function stays the system's when only a table extension of an app the object's app does not know has the name too.
    var
        Row: Record "XA ImplWith Row";
        Caller: Report "XA ImplWith Report";
    begin
        Initialize();

        Row.Insert();
        Caller.SetForm('system function');
        asserterror Caller.Run();

        Assert.AreEqual('1', GetLastErrorText(), 'system function');
    end;

    local procedure Initialize()
    var
        Cleanup: Codeunit "ALT Fixture Cleanup";
        Row: Record "XA ImplWith Row";
    begin
        Cleanup.DeleteAll();
        Row.DeleteAll();
    end;

    var
        Assert: Codeunit Assert;
}
