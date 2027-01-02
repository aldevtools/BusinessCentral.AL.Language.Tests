namespace ALLanguage.IsolationProbe;

// The request page shapes of SdSaveValuesShapes.Report.al across a test boundary under
// TestIsolation = Function (AL Runner issue 12637): T1 stores and reads back, T2 opens again and every
// value is blank. Measured on BC 28.5 under runner 61300, standalone app, 2026-12-31.
codeunit 57918 "LT SD SVR Shapes Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seen: Text;
        Storing: Boolean;

    [RequestPageHandler]
    procedure RunFields(var TP: TestRequestPage "LT SD SVS Fields")
    begin
        if Storing then begin
            TP.TxC.SetValue('abc');
            TP.NuC.SetValue(7);
            TP.OK().Invoke();
        end else begin
            Seen += 'RF[' + TP.TxC.Value() + ';' + TP.NuC.Value() + ']';
            TP.Cancel().Invoke();
        end;
    end;

    [RequestPageHandler]
    procedure RunArray(var TP: TestRequestPage "LT SD SVS Array")
    begin
        if Storing then begin
            TP.TxC.SetValue('abc');
            TP.NuC.SetValue(7);
            TP.OK().Invoke();
        end else begin
            Seen += ' AE[' + TP.TxC.Value() + ';' + TP.NuC.Value() + ']';
            TP.Cancel().Invoke();
        end;
    end;

    [RequestPageHandler]
    procedure RunTextVarField(var TP: TestRequestPage "LT SD SVS Text Var Field")
    begin
        if Storing then begin
            TP.TxC.SetValue('abc');
            TP.NuC.SetValue(7);
            TP.OK().Invoke();
        end else begin
            Seen += ' TVIF[' + TP.TxC.Value() + ';' + TP.NuC.Value() + ']';
            TP.Cancel().Invoke();
        end;
    end;

    [RequestPageHandler]
    procedure RunIntVarField(var TP: TestRequestPage "LT SD SVS Int Var Field")
    begin
        if Storing then begin
            TP.NuC.SetValue(7);
            TP.TxC.SetValue('abc');
            TP.OK().Invoke();
        end else begin
            Seen += ' IVF[' + TP.NuC.Value() + ';' + TP.TxC.Value() + ']';
            TP.Cancel().Invoke();
        end;
    end;

    [RequestPageHandler]
    procedure RunTextVar(var TP: TestRequestPage "LT SD SVS Text Var")
    begin
        if Storing then begin
            TP.TxC.SetValue('abc');
            TP.OK().Invoke();
        end else begin
            Seen += ' TV[' + TP.TxC.Value() + ']';
            TP.Cancel().Invoke();
        end;
    end;

    [RequestPageHandler]
    procedure RunIntVar(var TP: TestRequestPage "LT SD SVS Int Var")
    begin
        if Storing then begin
            TP.NuC.SetValue(7);
            TP.OK().Invoke();
        end else begin
            Seen += ' IV[' + TP.NuC.Value() + ']';
            TP.Cancel().Invoke();
        end;
    end;

    [RequestPageHandler]
    procedure VarFields(var TP: TestRequestPage "LT SD SVV Fields")
    begin
        if Storing then begin
            TP.TxC.SetValue('abc');
            TP.NuC.SetValue(7);
            TP.OK().Invoke();
        end else begin
            Seen += ' vRF[' + TP.TxC.Value() + ';' + TP.NuC.Value() + ']';
            TP.Cancel().Invoke();
        end;
    end;

    [RequestPageHandler]
    procedure VarArray(var TP: TestRequestPage "LT SD SVV Array")
    begin
        if Storing then begin
            TP.TxC.SetValue('abc');
            TP.NuC.SetValue(7);
            TP.OK().Invoke();
        end else begin
            Seen += ' vAE[' + TP.TxC.Value() + ';' + TP.NuC.Value() + ']';
            TP.Cancel().Invoke();
        end;
    end;

    [RequestPageHandler]
    procedure VarTextVarField(var TP: TestRequestPage "LT SD SVV Text Var Field")
    begin
        if Storing then begin
            TP.TxC.SetValue('abc');
            TP.NuC.SetValue(7);
            TP.OK().Invoke();
        end else begin
            Seen += ' vTVIF[' + TP.TxC.Value() + ';' + TP.NuC.Value() + ']';
            TP.Cancel().Invoke();
        end;
    end;

    [RequestPageHandler]
    procedure VarIntVarField(var TP: TestRequestPage "LT SD SVV Int Var Field")
    begin
        if Storing then begin
            TP.NuC.SetValue(7);
            TP.TxC.SetValue('abc');
            TP.OK().Invoke();
        end else begin
            Seen += ' vIVF[' + TP.NuC.Value() + ';' + TP.TxC.Value() + ']';
            TP.Cancel().Invoke();
        end;
    end;

    [RequestPageHandler]
    procedure VarTextVar(var TP: TestRequestPage "LT SD SVV Text Var")
    begin
        if Storing then begin
            TP.TxC.SetValue('abc');
            TP.OK().Invoke();
        end else begin
            Seen += ' vTV[' + TP.TxC.Value() + ']';
            TP.Cancel().Invoke();
        end;
    end;

    [RequestPageHandler]
    procedure VarIntVar(var TP: TestRequestPage "LT SD SVV Int Var")
    begin
        if Storing then begin
            TP.NuC.SetValue(7);
            TP.OK().Invoke();
        end else begin
            Seen += ' vIV[' + TP.NuC.Value() + ']';
            TP.Cancel().Invoke();
        end;
    end;

    [RequestPageHandler]
    procedure ModalTextVar(var TP: TestRequestPage "LT SD SVM Text Var")
    begin
        if Storing then begin
            TP.TxC.SetValue('abc');
            TP.OK().Invoke();
        end else begin
            Seen += ' mTV[' + TP.TxC.Value() + ']';
            TP.Cancel().Invoke();
        end;
    end;

    local procedure RunAll(): Text
    var
        FieldsReport: Report "LT SD SVV Fields";
        ArrayReport: Report "LT SD SVV Array";
        TextVarFieldReport: Report "LT SD SVV Text Var Field";
        IntVarFieldReport: Report "LT SD SVV Int Var Field";
        TextVarReport: Report "LT SD SVV Text Var";
        IntVarReport: Report "LT SD SVV Int Var";
    begin
        Seen := '';
        Report.Run(Report::"LT SD SVS Fields");
        Report.Run(Report::"LT SD SVS Array");
        Report.Run(Report::"LT SD SVS Text Var Field");
        Report.Run(Report::"LT SD SVS Int Var Field");
        Report.Run(Report::"LT SD SVS Text Var");
        Report.Run(Report::"LT SD SVS Int Var");
        FieldsReport.Run();
        ArrayReport.Run();
        TextVarFieldReport.Run();
        IntVarFieldReport.Run();
        TextVarReport.Run();
        IntVarReport.Run();
        Commit();
        Report.RunModal(Report::"LT SD SVM Text Var");
        exit(Seen);
    end;

    [Test]
    [HandlerFunctions('RunFields,RunArray,RunTextVarField,RunIntVarField,RunTextVar,RunIntVar,VarFields,VarArray,VarTextVarField,VarIntVarField,VarTextVar,VarIntVar,ModalTextVar')]
    procedure T1_StoresAndReadsBack()
    begin
        Storing := true;
        RunAll();
        Storing := false;
        Expect(
          'RF[abc;7] AE[abc;7] TVIF[abc;7] IVF[7;abc] TV[abc] IV[7]' +
          ' vRF[abc;7] vAE[abc;7] vTVIF[abc;7] vIVF[7;abc] vTV[abc] vIV[7] mTV[abc]',
          RunAll());
    end;

    [Test]
    [HandlerFunctions('RunFields,RunArray,RunTextVarField,RunIntVarField,RunTextVar,RunIntVar,VarFields,VarArray,VarTextVarField,VarIntVarField,VarTextVar,VarIntVar,ModalTextVar')]
    procedure T2_NextTestOpensBlank()
    begin
        Storing := false;
        Expect(
          'RF[;0] AE[;0] TVIF[;0] IVF[0;] TV[] IV[0]' +
          ' vRF[;0] vAE[;0] vTVIF[;0] vIVF[0;] vTV[] vIV[0] mTV[]',
          RunAll());
    end;

    local procedure Expect(Expected: Text; Actual: Text)
    begin
        if Actual <> Expected then
            Error('expected %1, shown %2', Expected, Actual);
    end;
}
