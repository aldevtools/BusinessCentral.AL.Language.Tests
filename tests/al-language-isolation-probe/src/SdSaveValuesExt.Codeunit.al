namespace ALLanguage.IsolationProbe;

// The stored variables of a report extension that changes the run, and an array element, in the next
// test under TestIsolation = Function (AL Runner issue 12637). T1 stores through the request page and
// OK, then reads back on the request page and in a run without it. T2 reads without the request page
// first, then on it.
// e1 = child data item, Report.Run; e2 = Report.RunModal; e3 = report variable; e4 = trigger on a data
// item, Report.Run; ar = Arr[2], Report.RunModal. The base variable of e1..e4 is read on the page only.
// Measured on BC 28.5 under runner 61300, standalone app, 2026-12-31. Under runner 61301
// (TestIsolation = Codeunit) T2 is red by design.
// Not measured here: BC 27 and 29 (the Windows nightly reads its own version), a test that fails or
// commits after the store, TestIsolation = Disabled.
codeunit 57893 "LT SD SVR Ext Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT SD SVR Ext Log";
        Seen: Text;
        Storing: Boolean;

    [Test]
    [HandlerFunctions('H1,H2,H3,H4,HA')]
    procedure T1_StoresAndReadsBack()
    begin
        Log.Take();
        Storing := true;
        OpenAll();
        Storing := false;
        Expect(' e1<base|abc|Yes|7> e2<base|abc|Yes|7> e3<base|abc|Yes|7> e4<base|abc|Yes|7> ar<abc>', OpenAll());
        Expect(' e1<abc|Yes|7> e2<abc|Yes|7> e3<abc|Yes|7> e4<abc|Yes|7> ar<abc>', RunAllWithoutPage());
    end;

    [Test]
    [HandlerFunctions('H1,H2,H3,H4,HA')]
    procedure T2_NextTestOpensBlank()
    begin
        Storing := false;
        Expect(' e1<|No|0> e2<|No|0> e3<|No|0> e4<|No|0> ar<>', RunAllWithoutPage());
        Expect(' e1<||No|0> e2<||No|0> e3<||No|0> e4<||No|0> ar<>', OpenAll());
    end;

    local procedure OpenAll(): Text
    var
        E3: Report "LT SD SVR Ext E3";
    begin
        Seen := '';
        Report.Run(Report::"LT SD SVR Ext E1");
        Report.RunModal(Report::"LT SD SVR Ext E2");
        E3.Run();
        Report.Run(Report::"LT SD SVR Ext E4");
        Report.RunModal(Report::"LT SD SVR Ext Array");
        Log.Take();
        exit(Seen);
    end;

    local procedure RunAllWithoutPage(): Text
    var
        E3: Report "LT SD SVR Ext E3";
    begin
        Seen := '';
        Report.Run(Report::"LT SD SVR Ext E1", false);
        Seen += ' e1' + Log.Take();
        Report.RunModal(Report::"LT SD SVR Ext E2", false);
        Seen += ' e2' + Log.Take();
        E3.UseRequestPage(false);
        E3.Run();
        Seen += ' e3' + Log.Take();
        Report.Run(Report::"LT SD SVR Ext E4", false);
        Seen += ' e4' + Log.Take();
        Report.RunModal(Report::"LT SD SVR Ext Array", false);
        Seen += ' ar' + Log.Take();
        exit(Seen);
    end;

    local procedure Expect(Expected: Text; Actual: Text)
    begin
        if Actual <> Expected then
            Error('expected %1, shown %2', Expected, Actual);
    end;

    [RequestPageHandler]
    procedure H1(var TP: TestRequestPage "LT SD SVR Ext E1")
    begin
        if Storing then begin
            TP.BC.SetValue('base');
            TP.XTC.SetValue('abc');
            TP.XBC.SetValue(true);
            TP.XIC.SetValue(7);
            TP.OK().Invoke();
        end else begin
            Seen += ' e1<' + TP.BC.Value() + '|' + TP.XTC.Value() + '|' + TP.XBC.Value() + '|' + TP.XIC.Value() + '>';
            TP.Cancel().Invoke();
        end;
    end;

    [RequestPageHandler]
    procedure H2(var TP: TestRequestPage "LT SD SVR Ext E2")
    begin
        if Storing then begin
            TP.BC.SetValue('base');
            TP.XTC.SetValue('abc');
            TP.XBC.SetValue(true);
            TP.XIC.SetValue(7);
            TP.OK().Invoke();
        end else begin
            Seen += ' e2<' + TP.BC.Value() + '|' + TP.XTC.Value() + '|' + TP.XBC.Value() + '|' + TP.XIC.Value() + '>';
            TP.Cancel().Invoke();
        end;
    end;

    [RequestPageHandler]
    procedure H3(var TP: TestRequestPage "LT SD SVR Ext E3")
    begin
        if Storing then begin
            TP.BC.SetValue('base');
            TP.XTC.SetValue('abc');
            TP.XBC.SetValue(true);
            TP.XIC.SetValue(7);
            TP.OK().Invoke();
        end else begin
            Seen += ' e3<' + TP.BC.Value() + '|' + TP.XTC.Value() + '|' + TP.XBC.Value() + '|' + TP.XIC.Value() + '>';
            TP.Cancel().Invoke();
        end;
    end;

    [RequestPageHandler]
    procedure H4(var TP: TestRequestPage "LT SD SVR Ext E4")
    begin
        if Storing then begin
            TP.BC.SetValue('base');
            TP.XTC.SetValue('abc');
            TP.XBC.SetValue(true);
            TP.XIC.SetValue(7);
            TP.OK().Invoke();
        end else begin
            Seen += ' e4<' + TP.BC.Value() + '|' + TP.XTC.Value() + '|' + TP.XBC.Value() + '|' + TP.XIC.Value() + '>';
            TP.Cancel().Invoke();
        end;
    end;

    [RequestPageHandler]
    procedure HA(var TP: TestRequestPage "LT SD SVR Ext Array")
    begin
        if Storing then begin
            TP.AC.SetValue('abc');
            TP.OK().Invoke();
        end else begin
            Seen += ' ar<' + TP.AC.Value() + '>';
            TP.Cancel().Invoke();
        end;
    end;
}
