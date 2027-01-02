namespace ALLanguage.IsolationProbe;

// The stored sort key and direction of a request page data item in the next test under
// TestIsolation = Function (AL Runner issue 12637). T1 sets a filter, SetCurrentKey(Name),
// Ascending(false) and the variable and closes with OK (V8: Cancel), then reads them back on the request
// page and in a run without it. T2 reads without the request page first, then on it.
// V3 = one data item by Report.Run, V4 = by Report.RunModal, V5 = two data items by Report.Run (the
// second one filtered only), V8 = Cancel by Report.RunModal.
// Measured on BC 28.5 under runner 61300, standalone app, 2026-12-31. Under runner 61301
// (TestIsolation = Codeunit) T2 is red by design.
// Not measured here: BC 27 and 29 (the Windows nightly reads its own version), a test that fails or
// commits after the store, TestIsolation = Disabled.
codeunit 57892 "LT SD SVR Sort Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT SD SVR Sort Log";
        Seen: Text;
        Storing: Boolean;

    [Test]
    [HandlerFunctions('H3,H4,H5,H8')]
    procedure T1_StoresAndReadsBack()
    begin
        Log.Take();
        Storing := true;
        OpenAll();
        Storing := false;
        Expect(' v3<abc|A*|Name|No> v4<abc|A*|Name|No> v5<abc|A*|Name|No><B*|Id|Yes> v8<||Id|Yes>', OpenAll());
        Expect(' v3<abc|A*|Name|No> v4<abc|A*|Name|No> v5<abc|A*|Name|No><B*|Id|Yes> v8<||Id|Yes>', RunAllWithoutPage());
    end;

    [Test]
    [HandlerFunctions('H3,H4,H5,H8')]
    procedure T2_NextTestShowsDefaultSort()
    begin
        Storing := false;
        Expect(' v3<||Id|Yes> v4<||Id|Yes> v5<||Id|Yes><|Id|Yes> v8<||Id|Yes>', RunAllWithoutPage());
        Expect(' v3<||Id|Yes> v4<||Id|Yes> v5<||Id|Yes><|Id|Yes> v8<||Id|Yes>', OpenAll());
    end;

    local procedure OpenAll(): Text
    begin
        Seen := '';
        Report.Run(Report::"LT SD SVR Sort V3");
        Report.RunModal(Report::"LT SD SVR Sort V4");
        Report.Run(Report::"LT SD SVR Sort V5");
        Report.RunModal(Report::"LT SD SVR Sort V8");
        Log.Take();
        exit(Seen);
    end;

    local procedure RunAllWithoutPage(): Text
    begin
        Seen := '';
        Report.Run(Report::"LT SD SVR Sort V3", false);
        Seen += ' v3' + Log.Take();
        Report.RunModal(Report::"LT SD SVR Sort V4", false);
        Seen += ' v4' + Log.Take();
        Report.Run(Report::"LT SD SVR Sort V5", false);
        Seen += ' v5' + Log.Take();
        Report.RunModal(Report::"LT SD SVR Sort V8", false);
        Seen += ' v8' + Log.Take();
        exit(Seen);
    end;

    local procedure Expect(Expected: Text; Actual: Text)
    begin
        if Actual <> Expected then
            Error('expected %1, shown %2', Expected, Actual);
    end;

    [RequestPageHandler]
    procedure H3(var TP: TestRequestPage "LT SD SVR Sort V3")
    begin
        if Storing then begin
            TP.VC.SetValue('abc');
            TP.Item.SetFilter(Name, 'A*');
            TP.Item.SetCurrentKey(Name);
            TP.Item.Ascending(false);
            TP.OK().Invoke();
        end else begin
            Seen += ' v3<' + TP.VC.Value() + '|' + TP.Item.GetFilter(Name) + '|' + TP.Item.CurrentKey() + '|' + Format(TP.Item.Ascending()) + '>';
            TP.Cancel().Invoke();
        end;
    end;

    [RequestPageHandler]
    procedure H4(var TP: TestRequestPage "LT SD SVR Sort V4")
    begin
        if Storing then begin
            TP.VC.SetValue('abc');
            TP.Item.SetFilter(Name, 'A*');
            TP.Item.SetCurrentKey(Name);
            TP.Item.Ascending(false);
            TP.OK().Invoke();
        end else begin
            Seen += ' v4<' + TP.VC.Value() + '|' + TP.Item.GetFilter(Name) + '|' + TP.Item.CurrentKey() + '|' + Format(TP.Item.Ascending()) + '>';
            TP.Cancel().Invoke();
        end;
    end;

    [RequestPageHandler]
    procedure H5(var TP: TestRequestPage "LT SD SVR Sort V5")
    begin
        if Storing then begin
            TP.VC.SetValue('abc');
            TP.Item.SetFilter(Name, 'A*');
            TP.Item.SetCurrentKey(Name);
            TP.Item.Ascending(false);
            TP.Item2.SetFilter(Name, 'B*');
            TP.OK().Invoke();
        end else begin
            Seen += ' v5<' + TP.VC.Value() + '|' + TP.Item.GetFilter(Name) + '|' + TP.Item.CurrentKey() + '|' + Format(TP.Item.Ascending()) + '>';
            Seen += '<' + TP.Item2.GetFilter(Name) + '|' + TP.Item2.CurrentKey() + '|' + Format(TP.Item2.Ascending()) + '>';
            TP.Cancel().Invoke();
        end;
    end;

    [RequestPageHandler]
    procedure H8(var TP: TestRequestPage "LT SD SVR Sort V8")
    begin
        if Storing then begin
            TP.VC.SetValue('abc');
            TP.Item.SetFilter(Name, 'A*');
            TP.Item.SetCurrentKey(Name);
            TP.Item.Ascending(false);
            TP.Cancel().Invoke();
        end else begin
            Seen += ' v8<' + TP.VC.Value() + '|' + TP.Item.GetFilter(Name) + '|' + TP.Item.CurrentKey() + '|' + Format(TP.Item.Ascending()) + '>';
            TP.Cancel().Invoke();
        end;
    end;
}
