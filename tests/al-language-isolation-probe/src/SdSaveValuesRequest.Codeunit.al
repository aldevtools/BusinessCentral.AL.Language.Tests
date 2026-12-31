namespace ALLanguage.IsolationProbe;

// What a request page with SaveValues shows in the next test under TestIsolation = Function (AL Runner
// issue 12637). T1 stores through [RequestPageHandler] and OK, then opens every report again in the same
// test, which shows that each type is saved. T2 opens every report once more: every value is blank.
// Measured on BC 28.5 under runner 61300, standalone app, 2026-12-31. Under runner 61301
// (TestIsolation = Codeunit) T2 is red by design.
// Not measured here: BC 27 and 29 (the Windows nightly reads its own version), a second codeunit, a test
// that fails or commits after the store, TestIsolation = Disabled.
codeunit 57917 "LT SD SVR Types Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seen: Text;
        Storing: Boolean;

    [RequestPageHandler]
    procedure TypesHandler(var TP: TestRequestPage "LT SD SVR Types")
    begin
        if Storing then begin
            TP.CdC.SetValue('ab');
            TP.NuC.SetValue(7);
            TP.BiC.SetValue(900000000);
            TP.DeC.SetValue(1.5);
            TP.BoC.SetValue(true);
            TP.DaC.SetValue(DMY2Date(15, 1, 2026));
            TP.TiC.SetValue(120000T);
            TP.DtC.SetValue(CreateDateTime(DMY2Date(15, 1, 2026), 120000T));
            TP.DuC.SetValue(61000);
            TP.GuC.SetValue('{11111111-2222-3333-4444-555555555555}');
            TP.DfC.SetValue('1M');
            TP.OpC.SetValue('Beta');
            TP.EnC.SetValue('Beta');
            TP.OK().Invoke();
        end else begin
            Seen += 'run[' + TP.CdC.Value() + ';' + TP.NuC.Value() + ';' + TP.BiC.Value() + ';' + TP.DeC.Value() + ';' +
              TP.BoC.Value() + ';' + TP.DaC.Value() + ';' + TP.TiC.Value() + ';' + TP.DtC.Value() + ';' + TP.DuC.Value() + ';' +
              TP.GuC.Value() + ';' + TP.DfC.Value() + ';' + TP.OpC.Value() + ';' + TP.EnC.Value() + ']';
            TP.Cancel().Invoke();
        end;
    end;

    [RequestPageHandler]
    procedure TypesModalHandler(var TP: TestRequestPage "LT SD SVR Types Modal")
    begin
        if Storing then begin
            TP.CdC.SetValue('ab');
            TP.NuC.SetValue(7);
            TP.BiC.SetValue(900000000);
            TP.DeC.SetValue(1.5);
            TP.BoC.SetValue(true);
            TP.DaC.SetValue(DMY2Date(15, 1, 2026));
            TP.TiC.SetValue(120000T);
            TP.DtC.SetValue(CreateDateTime(DMY2Date(15, 1, 2026), 120000T));
            TP.DuC.SetValue(61000);
            TP.GuC.SetValue('{11111111-2222-3333-4444-555555555555}');
            TP.DfC.SetValue('1M');
            TP.OpC.SetValue('Beta');
            TP.EnC.SetValue('Beta');
            TP.OK().Invoke();
        end else begin
            Seen += 'modal[' + TP.CdC.Value() + ';' + TP.NuC.Value() + ';' + TP.BiC.Value() + ';' + TP.DeC.Value() + ';' +
              TP.BoC.Value() + ';' + TP.DaC.Value() + ';' + TP.TiC.Value() + ';' + TP.DtC.Value() + ';' + TP.DuC.Value() + ';' +
              TP.GuC.Value() + ';' + TP.DfC.Value() + ';' + TP.OpC.Value() + ';' + TP.EnC.Value() + ']';
            TP.Cancel().Invoke();
        end;
    end;

    [RequestPageHandler]
    procedure FieldsModalHandler(var TP: TestRequestPage "LT SD SVR Fields Modal")
    begin
        if Storing then begin
            TP.TxC.SetValue('abc');
            TP.NuC.SetValue(7);
            TP.DaC.SetValue(DMY2Date(15, 1, 2026));
            TP.CdC.SetValue('cd');
            TP.OK().Invoke();
        end else begin
            Seen += ' fields[' + TP.TxC.Value() + ';' + TP.NuC.Value() + ';' + TP.DaC.Value() + ';' + TP.CdC.Value() + ']';
            TP.Cancel().Invoke();
        end;
    end;

    [RequestPageHandler]
    procedure VarHandler(var TP: TestRequestPage "LT SD SVR Var")
    begin
        if Storing then begin
            TP.DeC.SetValue(1.5);
            TP.DaC.SetValue(DMY2Date(15, 1, 2026));
            TP.OK().Invoke();
        end else begin
            Seen += ' var[' + TP.DeC.Value() + ';' + TP.DaC.Value() + ']';
            TP.Cancel().Invoke();
        end;
    end;

    [RequestPageHandler]
    procedure ExtHandler(var TP: TestRequestPage "LT SD SVR Base")
    begin
        if Storing then begin
            TP.OwnC.SetValue('own');
            TP.XTxC.SetValue('xt');
            TP.XNuC.SetValue(7);
            TP.XBoC.SetValue(true);
            TP.XEnC.SetValue('Beta');
            TP.OK().Invoke();
        end else begin
            Seen += ' ext[' + TP.OwnC.Value() + ';' + TP.XTxC.Value() + ';' + TP.XNuC.Value() + ';' + TP.XBoC.Value() + ';' + TP.XEnC.Value() + ']';
            TP.Cancel().Invoke();
        end;
    end;

    local procedure RunAll(): Text
    var
        VarReport: Report "LT SD SVR Var";
    begin
        Seen := '';
        Report.Run(Report::"LT SD SVR Types");
        Commit();
        Report.RunModal(Report::"LT SD SVR Types Modal");
        Commit();
        Report.RunModal(Report::"LT SD SVR Fields Modal");
        VarReport.Run();
        Report.Run(Report::"LT SD SVR Base");
        exit(Seen);
    end;

    [Test]
    [HandlerFunctions('TypesHandler,TypesModalHandler,FieldsModalHandler,VarHandler,ExtHandler')]
    procedure T1_StoresAndReadsBack()
    begin
        Storing := true;
        RunAll();
        Storing := false;
        Expect(
          'run[AB;7;900000000;1.50;Yes;1/15/2026;12:00:00 PM;1/15/2026 12:00 PM;1 minute 1 second;{11111111-2222-3333-4444-555555555555};1M;Beta;Beta]' +
          'modal[AB;7;900000000;1.50;Yes;1/15/2026;12:00:00 PM;1/15/2026 12:00 PM;1 minute 1 second;{11111111-2222-3333-4444-555555555555};1M;Beta;Beta]' +
          ' fields[abc;7;1/15/2026;CD] var[1.50;1/15/2026] ext[own;xt;7;Yes;Beta]',
          RunAll());
    end;

    [Test]
    [HandlerFunctions('TypesHandler,TypesModalHandler,FieldsModalHandler,VarHandler,ExtHandler')]
    procedure T2_NextTestOpensBlank()
    begin
        Storing := false;
        Expect(
          'run[;0;0;0.00;No;;;;;{00000000-0000-0000-0000-000000000000};;Alpha;Alpha]' +
          'modal[;0;0;0.00;No;;;;;{00000000-0000-0000-0000-000000000000};;Alpha;Alpha]' +
          ' fields[;0;;] var[0.00;] ext[;;0;No;Alpha]',
          RunAll());
    end;

    local procedure Expect(Expected: Text; Actual: Text)
    begin
        if Actual <> Expected then
            Error('expected %1, shown %2', Expected, Actual);
    end;
}
