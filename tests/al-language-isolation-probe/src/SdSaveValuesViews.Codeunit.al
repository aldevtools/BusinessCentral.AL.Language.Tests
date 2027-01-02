namespace ALLanguage.IsolationProbe;

// The stored data item filters of a request page in the next test under TestIsolation = Function (AL
// Runner issue 12637). T1 sets a filter and the variable and closes with OK (V7: Cancel), then reads them
// back on the request page and in a run without it. T2 reads without the request page first, then on it.
// V1 = one data item by Report.Run, V2 = by Report.RunModal, V6 = two data items by Report.RunModal,
// V7 = Cancel by Report.Run.
// Measured on BC 28.5 under runner 61300, standalone app, 2026-12-31. Under runner 61301
// (TestIsolation = Codeunit) T2 is red by design.
// Not measured here: BC 27 and 29 (the Windows nightly reads its own version), a test that fails or
// commits after the store, TestIsolation = Disabled.
codeunit 57891 "LT SD SVR View Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT SD SVR View Log";
        Seen: Text;
        Storing: Boolean;

    [Test]
    [HandlerFunctions('H1,H2,H6,H7')]
    procedure T1_StoresAndReadsBack()
    begin
        Log.Take();
        Storing := true;
        OpenAll();
        Storing := false;
        Expect(' v1<abc|A*|Id|Yes> v2<abc|A*|Id|Yes> v6<abc|A*|Id|Yes><B*|Id|Yes> v7<||Id|Yes>', OpenAll());
        Expect(' v1<abc|A*|Id|Yes> v2<abc|A*|Id|Yes> v6<abc|A*|Id|Yes><B*|Id|Yes> v7<||Id|Yes>', RunAllWithoutPage());
    end;

    [Test]
    [HandlerFunctions('H1,H2,H6,H7')]
    procedure T2_NextTestShowsNoFilter()
    begin
        Storing := false;
        Expect(' v1<||Id|Yes> v2<||Id|Yes> v6<||Id|Yes><|Id|Yes> v7<||Id|Yes>', RunAllWithoutPage());
        Expect(' v1<||Id|Yes> v2<||Id|Yes> v6<||Id|Yes><|Id|Yes> v7<||Id|Yes>', OpenAll());
    end;

    local procedure OpenAll(): Text
    begin
        Seen := '';
        Report.Run(Report::"LT SD SVR View V1");
        Report.RunModal(Report::"LT SD SVR View V2");
        Report.RunModal(Report::"LT SD SVR View V6");
        Report.Run(Report::"LT SD SVR View V7");
        Log.Take();
        exit(Seen);
    end;

    local procedure RunAllWithoutPage(): Text
    begin
        Seen := '';
        Report.Run(Report::"LT SD SVR View V1", false);
        Seen += ' v1' + Log.Take();
        Report.RunModal(Report::"LT SD SVR View V2", false);
        Seen += ' v2' + Log.Take();
        Report.RunModal(Report::"LT SD SVR View V6", false);
        Seen += ' v6' + Log.Take();
        Report.Run(Report::"LT SD SVR View V7", false);
        Seen += ' v7' + Log.Take();
        exit(Seen);
    end;

    local procedure Expect(Expected: Text; Actual: Text)
    begin
        if Actual <> Expected then
            Error('expected %1, shown %2', Expected, Actual);
    end;

    [RequestPageHandler]
    procedure H1(var TP: TestRequestPage "LT SD SVR View V1")
    begin
        if Storing then begin
            TP.VC.SetValue('abc');
            TP.Item.SetFilter(Name, 'A*');
            TP.OK().Invoke();
        end else begin
            Seen += ' v1<' + TP.VC.Value() + '|' + TP.Item.GetFilter(Name) + '|' + TP.Item.CurrentKey() + '|' + Format(TP.Item.Ascending()) + '>';
            TP.Cancel().Invoke();
        end;
    end;

    [RequestPageHandler]
    procedure H2(var TP: TestRequestPage "LT SD SVR View V2")
    begin
        if Storing then begin
            TP.VC.SetValue('abc');
            TP.Item.SetFilter(Name, 'A*');
            TP.OK().Invoke();
        end else begin
            Seen += ' v2<' + TP.VC.Value() + '|' + TP.Item.GetFilter(Name) + '|' + TP.Item.CurrentKey() + '|' + Format(TP.Item.Ascending()) + '>';
            TP.Cancel().Invoke();
        end;
    end;

    [RequestPageHandler]
    procedure H6(var TP: TestRequestPage "LT SD SVR View V6")
    begin
        if Storing then begin
            TP.VC.SetValue('abc');
            TP.Item.SetFilter(Name, 'A*');
            TP.Item2.SetFilter(Name, 'B*');
            TP.OK().Invoke();
        end else begin
            Seen += ' v6<' + TP.VC.Value() + '|' + TP.Item.GetFilter(Name) + '|' + TP.Item.CurrentKey() + '|' + Format(TP.Item.Ascending()) + '>';
            Seen += '<' + TP.Item2.GetFilter(Name) + '|' + TP.Item2.CurrentKey() + '|' + Format(TP.Item2.Ascending()) + '>';
            TP.Cancel().Invoke();
        end;
    end;

    [RequestPageHandler]
    procedure H7(var TP: TestRequestPage "LT SD SVR View V7")
    begin
        if Storing then begin
            TP.VC.SetValue('abc');
            TP.Item.SetFilter(Name, 'A*');
            TP.Cancel().Invoke();
        end else begin
            Seen += ' v7<' + TP.VC.Value() + '|' + TP.Item.GetFilter(Name) + '|' + TP.Item.CurrentKey() + '|' + Format(TP.Item.Ascending()) + '>';
            TP.Cancel().Invoke();
        end;
    end;
}
