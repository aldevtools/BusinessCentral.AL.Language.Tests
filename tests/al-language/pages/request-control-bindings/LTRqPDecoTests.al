// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/testing-pages
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Assert
// BC versions: 27.5+
// Area: what Editable, Enabled, Visible, a modified Caption and an extension validate trigger do to a test's access to
// a Code control of a request page (report variable, record field, array element).
// Not measured: other data types under these properties, requestpage and extension variables under Editable or Visible
// false, Enabled on the request page (no such property), modify on a group.
// local object: every object here is the request page under test or its own log
codeunit 65342 "LT PQ Deco Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        L: Codeunit "LT PQ Deco Log";

    [Test] [HandlerFunctions('HPlain')]
    procedure PlainCodeControlKeepsCase()
    begin
        Report.Run(Report::"LT PQ Deco Plain");
    end;

    [Test] [HandlerFunctions('HCtlEditable')]
    procedure ControlEditableFalseAcceptsSetValue()
    begin
        Report.Run(Report::"LT PQ Deco CtlEditable");
    end;

    [Test] [HandlerFunctions('HCtlEnabled')]
    procedure ControlEnabledFalseAcceptsSetValue()
    begin
        Report.Run(Report::"LT PQ Deco CtlEnabled");
    end;

    [Test] [HandlerFunctions('HCtlVisible')]
    procedure ControlVisibleFalseIsNotFound()
    begin
        Report.Run(Report::"LT PQ Deco CtlVisible");
    end;

    [Test] [HandlerFunctions('HGrpEditable')]
    procedure GroupEditableFalseAcceptsSetValue()
    begin
        Report.Run(Report::"LT PQ Deco GrpEditable");
    end;

    [Test] [HandlerFunctions('HGrpEnabled')]
    procedure GroupEnabledFalseAcceptsSetValue()
    begin
        Report.Run(Report::"LT PQ Deco GrpEnabled");
    end;

    [Test] [HandlerFunctions('HGrpVisible')]
    procedure GroupVisibleFalseIsNotFound()
    begin
        Report.Run(Report::"LT PQ Deco GrpVisible");
    end;

    [Test] [HandlerFunctions('HPageEditable')]
    procedure PageEditableFalseAcceptsSetValue()
    begin
        Report.Run(Report::"LT PQ Deco PageEditable");
    end;

    [Test] [HandlerFunctions('HModCaption')]
    procedure ModifiedCaptionKeepsCase()
    begin
        Report.Run(Report::"LT PQ Deco ModCaption");
    end;

    [Test] [HandlerFunctions('HModEditable')]
    procedure ModifiedEditableFalseAcceptsSetValue()
    begin
        Report.Run(Report::"LT PQ Deco ModEditable");
    end;

    [Test] [HandlerFunctions('HModVisible')]
    procedure ModifiedVisibleFalseIsNotFound()
    begin
        Report.Run(Report::"LT PQ Deco ModVisible");
    end;

    [Test] [HandlerFunctions('HExtBefore')]
    procedure ExtensionOnBeforeValidateRunsOnceAndKeepsCase()
    begin
        Report.Run(Report::"LT PQ Deco ExtBefore");
    end;

    [Test] [HandlerFunctions('HExtAfter')]
    procedure ExtensionOnAfterValidateRunsOnceAndKeepsCase()
    begin
        Report.Run(Report::"LT PQ Deco ExtAfter");
    end;

    [RequestPageHandler]
    procedure HPlain(var P: TestRequestPage "LT PQ Deco Plain")
    begin
        Assert.AreEqual('ABC', P.cG.Value(), 'report variable');
        asserterror P.cG.AssertEquals('abc');
        Assert.ExpectedError('Expected = ''abc'', Actual = ''ABC''');
        P.cG.SetValue('xyz');
        Assert.AreEqual('XYZ', P.cG.Value(), 'report variable after SetValue');

        Assert.AreEqual('ABC', P.cR.Value(), 'record field');
        asserterror P.cR.AssertEquals('abc');
        Assert.ExpectedError('Expected = ''abc'', Actual = ''ABC''');
        P.cR.SetValue('xyz');
        Assert.AreEqual('XYZ', P.cR.Value(), 'record field after SetValue');

        Assert.AreEqual('ABC', P.cA.Value(), 'array element');
        asserterror P.cA.AssertEquals('abc');
        Assert.ExpectedError('Expected = ''abc'', Actual = ''ABC''');
        P.cA.SetValue('xyz');
        Assert.AreEqual('XYZ', P.cA.Value(), 'array element after SetValue');
        P.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure HCtlEditable(var P: TestRequestPage "LT PQ Deco CtlEditable")
    begin
        Assert.AreEqual('ABC', P.cG.Value(), 'report variable');
        asserterror P.cG.AssertEquals('abc');
        Assert.ExpectedError('Expected = ''abc'', Actual = ''ABC''');
        P.cG.SetValue('xyz');
        Assert.AreEqual('XYZ', P.cG.Value(), 'report variable after SetValue');

        Assert.AreEqual('ABC', P.cR.Value(), 'record field');
        asserterror P.cR.AssertEquals('abc');
        Assert.ExpectedError('Expected = ''abc'', Actual = ''ABC''');
        P.cR.SetValue('xyz');
        Assert.AreEqual('XYZ', P.cR.Value(), 'record field after SetValue');

        Assert.AreEqual('ABC', P.cA.Value(), 'array element');
        asserterror P.cA.AssertEquals('abc');
        Assert.ExpectedError('Expected = ''abc'', Actual = ''ABC''');
        P.cA.SetValue('xyz');
        Assert.AreEqual('XYZ', P.cA.Value(), 'array element after SetValue');
        P.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure HCtlEnabled(var P: TestRequestPage "LT PQ Deco CtlEnabled")
    begin
        Assert.AreEqual('ABC', P.cG.Value(), 'report variable');
        asserterror P.cG.AssertEquals('abc');
        Assert.ExpectedError('Expected = ''abc'', Actual = ''ABC''');
        P.cG.SetValue('xyz');
        Assert.AreEqual('XYZ', P.cG.Value(), 'report variable after SetValue');

        Assert.AreEqual('ABC', P.cR.Value(), 'record field');
        asserterror P.cR.AssertEquals('abc');
        Assert.ExpectedError('Expected = ''abc'', Actual = ''ABC''');
        P.cR.SetValue('xyz');
        Assert.AreEqual('XYZ', P.cR.Value(), 'record field after SetValue');

        Assert.AreEqual('ABC', P.cA.Value(), 'array element');
        asserterror P.cA.AssertEquals('abc');
        Assert.ExpectedError('Expected = ''abc'', Actual = ''ABC''');
        P.cA.SetValue('xyz');
        Assert.AreEqual('XYZ', P.cA.Value(), 'array element after SetValue');
        P.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure HCtlVisible(var P: TestRequestPage "LT PQ Deco CtlVisible")
    begin
        asserterror L.Add(P.cG.Value());
        Assert.ExpectedErrorCode('TestFieldNotFound');
        asserterror P.cG.AssertEquals('abc');
        Assert.ExpectedErrorCode('TestFieldNotFound');
        asserterror P.cG.SetValue('xyz');
        Assert.ExpectedErrorCode('TestFieldNotFound');

        asserterror L.Add(P.cR.Value());
        Assert.ExpectedErrorCode('TestFieldNotFound');
        asserterror P.cR.AssertEquals('abc');
        Assert.ExpectedErrorCode('TestFieldNotFound');
        asserterror P.cR.SetValue('xyz');
        Assert.ExpectedErrorCode('TestFieldNotFound');

        asserterror L.Add(P.cA.Value());
        Assert.ExpectedErrorCode('TestFieldNotFound');
        asserterror P.cA.AssertEquals('abc');
        Assert.ExpectedErrorCode('TestFieldNotFound');
        asserterror P.cA.SetValue('xyz');
        Assert.ExpectedErrorCode('TestFieldNotFound');
        P.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure HGrpEditable(var P: TestRequestPage "LT PQ Deco GrpEditable")
    begin
        Assert.AreEqual('ABC', P.cG.Value(), 'report variable');
        asserterror P.cG.AssertEquals('abc');
        Assert.ExpectedError('Expected = ''abc'', Actual = ''ABC''');
        P.cG.SetValue('xyz');
        Assert.AreEqual('XYZ', P.cG.Value(), 'report variable after SetValue');

        Assert.AreEqual('ABC', P.cR.Value(), 'record field');
        asserterror P.cR.AssertEquals('abc');
        Assert.ExpectedError('Expected = ''abc'', Actual = ''ABC''');
        P.cR.SetValue('xyz');
        Assert.AreEqual('XYZ', P.cR.Value(), 'record field after SetValue');

        Assert.AreEqual('ABC', P.cA.Value(), 'array element');
        asserterror P.cA.AssertEquals('abc');
        Assert.ExpectedError('Expected = ''abc'', Actual = ''ABC''');
        P.cA.SetValue('xyz');
        Assert.AreEqual('XYZ', P.cA.Value(), 'array element after SetValue');
        P.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure HGrpEnabled(var P: TestRequestPage "LT PQ Deco GrpEnabled")
    begin
        Assert.AreEqual('ABC', P.cG.Value(), 'report variable');
        asserterror P.cG.AssertEquals('abc');
        Assert.ExpectedError('Expected = ''abc'', Actual = ''ABC''');
        P.cG.SetValue('xyz');
        Assert.AreEqual('XYZ', P.cG.Value(), 'report variable after SetValue');

        Assert.AreEqual('ABC', P.cR.Value(), 'record field');
        asserterror P.cR.AssertEquals('abc');
        Assert.ExpectedError('Expected = ''abc'', Actual = ''ABC''');
        P.cR.SetValue('xyz');
        Assert.AreEqual('XYZ', P.cR.Value(), 'record field after SetValue');

        Assert.AreEqual('ABC', P.cA.Value(), 'array element');
        asserterror P.cA.AssertEquals('abc');
        Assert.ExpectedError('Expected = ''abc'', Actual = ''ABC''');
        P.cA.SetValue('xyz');
        Assert.AreEqual('XYZ', P.cA.Value(), 'array element after SetValue');
        P.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure HGrpVisible(var P: TestRequestPage "LT PQ Deco GrpVisible")
    begin
        asserterror L.Add(P.cG.Value());
        Assert.ExpectedErrorCode('TestFieldNotFound');
        asserterror P.cG.AssertEquals('abc');
        Assert.ExpectedErrorCode('TestFieldNotFound');
        asserterror P.cG.SetValue('xyz');
        Assert.ExpectedErrorCode('TestFieldNotFound');

        asserterror L.Add(P.cR.Value());
        Assert.ExpectedErrorCode('TestFieldNotFound');
        asserterror P.cR.AssertEquals('abc');
        Assert.ExpectedErrorCode('TestFieldNotFound');
        asserterror P.cR.SetValue('xyz');
        Assert.ExpectedErrorCode('TestFieldNotFound');

        asserterror L.Add(P.cA.Value());
        Assert.ExpectedErrorCode('TestFieldNotFound');
        asserterror P.cA.AssertEquals('abc');
        Assert.ExpectedErrorCode('TestFieldNotFound');
        asserterror P.cA.SetValue('xyz');
        Assert.ExpectedErrorCode('TestFieldNotFound');
        P.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure HPageEditable(var P: TestRequestPage "LT PQ Deco PageEditable")
    begin
        Assert.AreEqual('ABC', P.cG.Value(), 'report variable');
        asserterror P.cG.AssertEquals('abc');
        Assert.ExpectedError('Expected = ''abc'', Actual = ''ABC''');
        P.cG.SetValue('xyz');
        Assert.AreEqual('XYZ', P.cG.Value(), 'report variable after SetValue');

        Assert.AreEqual('ABC', P.cR.Value(), 'record field');
        asserterror P.cR.AssertEquals('abc');
        Assert.ExpectedError('Expected = ''abc'', Actual = ''ABC''');
        P.cR.SetValue('xyz');
        Assert.AreEqual('XYZ', P.cR.Value(), 'record field after SetValue');

        Assert.AreEqual('ABC', P.cA.Value(), 'array element');
        asserterror P.cA.AssertEquals('abc');
        Assert.ExpectedError('Expected = ''abc'', Actual = ''ABC''');
        P.cA.SetValue('xyz');
        Assert.AreEqual('XYZ', P.cA.Value(), 'array element after SetValue');
        P.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure HModCaption(var P: TestRequestPage "LT PQ Deco ModCaption")
    begin
        Assert.AreEqual('ABC', P.cG.Value(), 'report variable');
        asserterror P.cG.AssertEquals('abc');
        Assert.ExpectedError('Expected = ''abc'', Actual = ''ABC''');
        P.cG.SetValue('xyz');
        Assert.AreEqual('XYZ', P.cG.Value(), 'report variable after SetValue');

        Assert.AreEqual('ABC', P.cR.Value(), 'record field');
        asserterror P.cR.AssertEquals('abc');
        Assert.ExpectedError('Expected = ''abc'', Actual = ''ABC''');
        P.cR.SetValue('xyz');
        Assert.AreEqual('XYZ', P.cR.Value(), 'record field after SetValue');

        Assert.AreEqual('ABC', P.cA.Value(), 'array element');
        asserterror P.cA.AssertEquals('abc');
        Assert.ExpectedError('Expected = ''abc'', Actual = ''ABC''');
        P.cA.SetValue('xyz');
        Assert.AreEqual('XYZ', P.cA.Value(), 'array element after SetValue');
        P.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure HModEditable(var P: TestRequestPage "LT PQ Deco ModEditable")
    begin
        Assert.AreEqual('ABC', P.cG.Value(), 'report variable');
        asserterror P.cG.AssertEquals('abc');
        Assert.ExpectedError('Expected = ''abc'', Actual = ''ABC''');
        P.cG.SetValue('xyz');
        Assert.AreEqual('XYZ', P.cG.Value(), 'report variable after SetValue');

        Assert.AreEqual('ABC', P.cR.Value(), 'record field');
        asserterror P.cR.AssertEquals('abc');
        Assert.ExpectedError('Expected = ''abc'', Actual = ''ABC''');
        P.cR.SetValue('xyz');
        Assert.AreEqual('XYZ', P.cR.Value(), 'record field after SetValue');

        Assert.AreEqual('ABC', P.cA.Value(), 'array element');
        asserterror P.cA.AssertEquals('abc');
        Assert.ExpectedError('Expected = ''abc'', Actual = ''ABC''');
        P.cA.SetValue('xyz');
        Assert.AreEqual('XYZ', P.cA.Value(), 'array element after SetValue');
        P.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure HModVisible(var P: TestRequestPage "LT PQ Deco ModVisible")
    begin
        asserterror L.Add(P.cG.Value());
        Assert.ExpectedErrorCode('TestFieldNotFound');
        asserterror P.cG.AssertEquals('abc');
        Assert.ExpectedErrorCode('TestFieldNotFound');
        asserterror P.cG.SetValue('xyz');
        Assert.ExpectedErrorCode('TestFieldNotFound');

        asserterror L.Add(P.cR.Value());
        Assert.ExpectedErrorCode('TestFieldNotFound');
        asserterror P.cR.AssertEquals('abc');
        Assert.ExpectedErrorCode('TestFieldNotFound');
        asserterror P.cR.SetValue('xyz');
        Assert.ExpectedErrorCode('TestFieldNotFound');

        asserterror L.Add(P.cA.Value());
        Assert.ExpectedErrorCode('TestFieldNotFound');
        asserterror P.cA.AssertEquals('abc');
        Assert.ExpectedErrorCode('TestFieldNotFound');
        asserterror P.cA.SetValue('xyz');
        Assert.ExpectedErrorCode('TestFieldNotFound');
        P.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure HExtBefore(var P: TestRequestPage "LT PQ Deco ExtBefore")
    begin
        Assert.AreEqual('ABC', P.cG.Value(), 'report variable');
        asserterror P.cG.AssertEquals('abc');
        Assert.ExpectedError('Expected = ''abc'', Actual = ''ABC''');
        L.Reset();
        P.cG.SetValue('xyz');
        Assert.AreEqual('before|', L.Get(), 'report variable trigger');
        Assert.AreEqual('XYZ', P.cG.Value(), 'report variable after SetValue');

        Assert.AreEqual('ABC', P.cR.Value(), 'record field');
        asserterror P.cR.AssertEquals('abc');
        Assert.ExpectedError('Expected = ''abc'', Actual = ''ABC''');
        L.Reset();
        P.cR.SetValue('xyz');
        Assert.AreEqual('before|', L.Get(), 'record field trigger');
        Assert.AreEqual('XYZ', P.cR.Value(), 'record field after SetValue');

        Assert.AreEqual('ABC', P.cA.Value(), 'array element');
        asserterror P.cA.AssertEquals('abc');
        Assert.ExpectedError('Expected = ''abc'', Actual = ''ABC''');
        L.Reset();
        P.cA.SetValue('xyz');
        Assert.AreEqual('before|', L.Get(), 'array element trigger');
        Assert.AreEqual('XYZ', P.cA.Value(), 'array element after SetValue');
        P.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure HExtAfter(var P: TestRequestPage "LT PQ Deco ExtAfter")
    begin
        Assert.AreEqual('ABC', P.cG.Value(), 'report variable');
        asserterror P.cG.AssertEquals('abc');
        Assert.ExpectedError('Expected = ''abc'', Actual = ''ABC''');
        L.Reset();
        P.cG.SetValue('xyz');
        Assert.AreEqual('after|', L.Get(), 'report variable trigger');
        Assert.AreEqual('XYZ', P.cG.Value(), 'report variable after SetValue');

        Assert.AreEqual('ABC', P.cR.Value(), 'record field');
        asserterror P.cR.AssertEquals('abc');
        Assert.ExpectedError('Expected = ''abc'', Actual = ''ABC''');
        L.Reset();
        P.cR.SetValue('xyz');
        Assert.AreEqual('after|', L.Get(), 'record field trigger');
        Assert.AreEqual('XYZ', P.cR.Value(), 'record field after SetValue');

        Assert.AreEqual('ABC', P.cA.Value(), 'array element');
        asserterror P.cA.AssertEquals('abc');
        Assert.ExpectedError('Expected = ''abc'', Actual = ''ABC''');
        L.Reset();
        P.cA.SetValue('xyz');
        Assert.AreEqual('after|', L.Get(), 'array element trigger');
        Assert.AreEqual('XYZ', P.cA.Value(), 'array element after SetValue');
        P.Cancel().Invoke();
    end;
}
