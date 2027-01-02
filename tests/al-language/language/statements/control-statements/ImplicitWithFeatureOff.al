// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-deprecating-with-statements-overview
// Scope: in-scope (Cloud-compatible)
// Fixtures used: none of the shared tables (objects of an app with the feature NoImplicitWith are under test)
// BC versions: 27.5+
//
// Area: the implicit with of ImplicitWithSameName.al in an app whose app.json has the feature NoImplicitWith
// (al-language-xapp-d): OnRun, a page and a page extension x a call, a call without parentheses, a built-in method, a system
// function, a procedure that is local in the table and an explicit with statement; a report data item trigger, where the
// record's procedure runs all the same; and a page after `#pragma implicitwith enable`, which switches it on again.

codeunit 94769 "LT ImplFeat Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure ImplicitWithFeature_OnRun_Call_RunsTheOwn()
    // CLAIM: in OnRun of an app with the feature NoImplicitWith, a call runs the object's own procedure.
    var
        Row: Record "XD ImplFeat Row";
    begin
        Initialize();

        Row.Result := 'call';
        Row.Insert();
        Codeunit.Run(Codeunit::"XD ImplFeat Code", Row);

        Assert.AreEqual('own', Row.Result, 'call');
    end;

    [Test]
    procedure ImplicitWithFeature_OnRun_NoParentheses_RunsTheOwn()
    // CLAIM: in OnRun of an app with the feature NoImplicitWith, a call without parentheses runs the object's own procedure.
    var
        Row: Record "XD ImplFeat Row";
    begin
        Initialize();

        Row.Result := 'no parentheses';
        Row.Insert();
        Codeunit.Run(Codeunit::"XD ImplFeat Code", Row);

        Assert.AreEqual('own', Row.Result, 'no parentheses');
    end;

    [Test]
    procedure ImplicitWithFeature_OnRun_BuiltIn_RunsTheOwn()
    // CLAIM: in OnRun of an app with the feature NoImplicitWith, the name of a built-in method runs the object's own procedure.
    var
        Row: Record "XD ImplFeat Row";
    begin
        Initialize();

        Row.Result := 'built-in';
        Row.Insert();
        Codeunit.Run(Codeunit::"XD ImplFeat Code", Row);

        Assert.AreEqual('77', Row.Result, 'built-in');
    end;

    [Test]
    procedure ImplicitWithFeature_OnRun_SystemFunction_RunsTheSystems()
    // CLAIM: in OnRun of an app with the feature NoImplicitWith, the name of a system function that the object does not declare runs the system function.
    var
        Row: Record "XD ImplFeat Row";
    begin
        Initialize();

        Row.Result := 'system function';
        Row.Insert();
        Codeunit.Run(Codeunit::"XD ImplFeat Code", Row);

        Assert.AreEqual('5', Row.Result, 'system function');
    end;

    [Test]
    procedure ImplicitWithFeature_OnRun_HiddenProcedure_RunsTheOwn()
    // CLAIM: in OnRun of an app with the feature NoImplicitWith, a call of a name that is local in the table runs the object's own procedure.
    var
        Row: Record "XD ImplFeat Row";
    begin
        Initialize();

        Row.Result := 'hidden';
        Row.Insert();
        Codeunit.Run(Codeunit::"XD ImplFeat Code", Row);

        Assert.AreEqual('own', Row.Result, 'hidden');
    end;

    [Test]
    procedure ImplicitWithFeature_OnRun_HiddenProcedureNoParentheses_RunsTheOwn()
    // CLAIM: in OnRun of an app with the feature NoImplicitWith, a name without parentheses that is local in the table runs the object's own procedure.
    var
        Row: Record "XD ImplFeat Row";
    begin
        Initialize();

        Row.Result := 'hidden only';
        Row.Insert();
        Codeunit.Run(Codeunit::"XD ImplFeat Code", Row);

        Assert.AreEqual('own', Row.Result, 'hidden only');
    end;

    [Test]
    procedure ImplicitWithFeature_OnRun_WithStatement_RunsTheSubjects()
    // CLAIM: in OnRun of an app with the feature NoImplicitWith, a name of the subject of an explicit `with` statement runs the subject's procedure.
    var
        Row: Record "XD ImplFeat Row";
    begin
        Initialize();

        Row.Result := 'with';
        Row.Insert();
        Codeunit.Run(Codeunit::"XD ImplFeat Code", Row);

        Assert.AreEqual('other', Row.Result, 'with');
    end;

    [Test]
    procedure ImplicitWithFeature_Page_Call_RunsTheOwn()
    // CLAIM: in a page of an app with the feature NoImplicitWith, a call runs the object's own procedure.
    var
        Row: Record "XD ImplFeat Row";
        Caller: Page "XD ImplFeat Page";
    begin
        Initialize();

        Assert.AreEqual('own', Caller.Ask('call'), 'call');
    end;

    [Test]
    procedure ImplicitWithFeature_Page_NoParentheses_RunsTheOwn()
    // CLAIM: in a page of an app with the feature NoImplicitWith, a call without parentheses runs the object's own procedure.
    var
        Row: Record "XD ImplFeat Row";
        Caller: Page "XD ImplFeat Page";
    begin
        Initialize();

        Assert.AreEqual('own', Caller.Ask('no parentheses'), 'no parentheses');
    end;

    [Test]
    procedure ImplicitWithFeature_Page_BuiltIn_RunsTheOwn()
    // CLAIM: in a page of an app with the feature NoImplicitWith, the name of a built-in method runs the object's own procedure.
    var
        Row: Record "XD ImplFeat Row";
        Caller: Page "XD ImplFeat Page";
    begin
        Initialize();

        Row.Insert();
        Assert.AreEqual('77', Caller.Ask('built-in'), 'built-in');
    end;

    [Test]
    procedure ImplicitWithFeature_Page_SystemFunction_RunsTheSystems()
    // CLAIM: in a page of an app with the feature NoImplicitWith, the name of a system function that the object does not declare runs the system function.
    var
        Row: Record "XD ImplFeat Row";
        Caller: Page "XD ImplFeat Page";
    begin
        Initialize();

        Assert.AreEqual('5', Caller.Ask('system function'), 'system function');
    end;

    [Test]
    procedure ImplicitWithFeature_Page_HiddenProcedure_RunsTheOwn()
    // CLAIM: in a page of an app with the feature NoImplicitWith, a call of a name that is local in the table runs the object's own procedure.
    var
        Row: Record "XD ImplFeat Row";
        Caller: Page "XD ImplFeat Page";
    begin
        Initialize();

        Assert.AreEqual('own', Caller.Ask('hidden'), 'hidden');
    end;

    [Test]
    procedure ImplicitWithFeature_Page_HiddenProcedureNoParentheses_RunsTheOwn()
    // CLAIM: in a page of an app with the feature NoImplicitWith, a name without parentheses that is local in the table runs the object's own procedure.
    var
        Row: Record "XD ImplFeat Row";
        Caller: Page "XD ImplFeat Page";
    begin
        Initialize();

        Assert.AreEqual('own', Caller.Ask('hidden only'), 'hidden only');
    end;

    [Test]
    procedure ImplicitWithFeature_Page_WithStatement_RunsTheSubjects()
    // CLAIM: in a page of an app with the feature NoImplicitWith, a name of the subject of an explicit `with` statement runs the subject's procedure.
    var
        Row: Record "XD ImplFeat Row";
        Caller: Page "XD ImplFeat Page";
    begin
        Initialize();

        Assert.AreEqual('other', Caller.Ask('with'), 'with');
    end;

    [Test]
    procedure ImplicitWithFeature_PageExtension_Call_RunsTheOwn()
    // CLAIM: in a page extension of an app with the feature NoImplicitWith, a call runs the object's own procedure.
    var
        Row: Record "XD ImplFeat Row";
        Caller: Page "XD ImplFeat Base";
    begin
        Initialize();

        Assert.AreEqual('own', Caller.Ask('call'), 'call');
    end;

    [Test]
    procedure ImplicitWithFeature_PageExtension_NoParentheses_RunsTheOwn()
    // CLAIM: in a page extension of an app with the feature NoImplicitWith, a call without parentheses runs the object's own procedure.
    var
        Row: Record "XD ImplFeat Row";
        Caller: Page "XD ImplFeat Base";
    begin
        Initialize();

        Assert.AreEqual('own', Caller.Ask('no parentheses'), 'no parentheses');
    end;

    [Test]
    procedure ImplicitWithFeature_PageExtension_BuiltIn_RunsTheOwn()
    // CLAIM: in a page extension of an app with the feature NoImplicitWith, the name of a built-in method runs the object's own procedure.
    var
        Row: Record "XD ImplFeat Row";
        Caller: Page "XD ImplFeat Base";
    begin
        Initialize();

        Row.Insert();
        Assert.AreEqual('77', Caller.Ask('built-in'), 'built-in');
    end;

    [Test]
    procedure ImplicitWithFeature_PageExtension_SystemFunction_RunsTheSystems()
    // CLAIM: in a page extension of an app with the feature NoImplicitWith, the name of a system function that the object does not declare runs the system function.
    var
        Row: Record "XD ImplFeat Row";
        Caller: Page "XD ImplFeat Base";
    begin
        Initialize();

        Assert.AreEqual('5', Caller.Ask('system function'), 'system function');
    end;

    [Test]
    procedure ImplicitWithFeature_PageExtension_HiddenProcedure_RunsTheOwn()
    // CLAIM: in a page extension of an app with the feature NoImplicitWith, a call of a name that is local in the table runs the object's own procedure.
    var
        Row: Record "XD ImplFeat Row";
        Caller: Page "XD ImplFeat Base";
    begin
        Initialize();

        Assert.AreEqual('own', Caller.Ask('hidden'), 'hidden');
    end;

    [Test]
    procedure ImplicitWithFeature_PageExtension_HiddenProcedureNoParentheses_RunsTheOwn()
    // CLAIM: in a page extension of an app with the feature NoImplicitWith, a name without parentheses that is local in the table runs the object's own procedure.
    var
        Row: Record "XD ImplFeat Row";
        Caller: Page "XD ImplFeat Base";
    begin
        Initialize();

        Assert.AreEqual('own', Caller.Ask('hidden only'), 'hidden only');
    end;

    [Test]
    procedure ImplicitWithFeature_PageExtension_WithStatement_RunsTheSubjects()
    // CLAIM: in a page extension of an app with the feature NoImplicitWith, a name of the subject of an explicit `with` statement runs the subject's procedure.
    var
        Row: Record "XD ImplFeat Row";
        Caller: Page "XD ImplFeat Base";
    begin
        Initialize();

        Assert.AreEqual('other', Caller.Ask('with'), 'with');
    end;

    [Test]
    procedure ImplicitWithFeature_Report_Call_RunsTheTables()
    // CLAIM: in a report data item trigger of an app with the feature NoImplicitWith, a call runs the record's procedure.
    var
        Row: Record "XD ImplFeat Row";
    begin
        Initialize();

        Row.Insert();
        Commit();
        asserterror Report.Run(Report::"XD ImplFeat Report", false);

        Assert.AreEqual('table', GetLastErrorText(), 'data item');
    end;

    [Test]
    procedure ImplicitWithFeature_PagePragma_Call_RunsTheTables()
    // CLAIM: in a page after `#pragma implicitwith enable` of an app with the feature NoImplicitWith, a call runs the record's procedure.
    var
        Row: Record "XD ImplFeat Row";
        Caller: Page "XD ImplFeat Pragma";
    begin
        Initialize();

        Assert.AreEqual('table', Caller.Ask(), 'pragma');
    end;

    local procedure Initialize()
    var
        Row: Record "XD ImplFeat Row";
        Cleanup: Codeunit ALTFixtureCleanup;
    begin
        Cleanup.Initialize();
        Row.DeleteAll();
    end;

    var
        Assert: Codeunit Assert;
}
