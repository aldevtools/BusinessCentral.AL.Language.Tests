// A variable control and the open mode: OpenEdit on an empty page, New() after OpenEdit, a refused insert, and more
// control positions. The trace is the one of OnhFocusCells.al.
// Measured on BC 28.5 only; BC 27.5 and 29.0 are not measured. The expected values are the measured text of the
// standalone probe app. The tests with asserterror assert the error that BC raised at the same call.
// Scope: in-scope (Cloud-compatible)
// Fixtures used: OnhFocusCells.al and OnhOpenModePages.al.

codeunit 78670 "ONH Open Mode Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure EmptyEdit_FieldThenVariable()
    var
        P: TestPage "ONH Log Doc";
    begin
        // [SCENARIO] OpenEdit on an empty Document has no row: a table field cannot be set.
        Initialize();
        Commit();
        P.OpenEdit();
        asserterror P.Marker.SetValue('M');
        Check('The row does not exist on the TestPage.', GetLastErrorText());
    end;

    [Test]
    procedure EmptyEdit_ActivateThenVariable()
    var
        P: TestPage "ONH Log Doc";
        F: Text;
        M: Text;
    begin
        // [SCENARIO] Activate and SetValue store nothing after OpenEdit on an empty Document.
        Initialize();
        P.OpenEdit();
        P.Marker.Activate();
        M := State();
        P.Scan.SetValue('SCANNED');
        F := State();
        P.Close();
        Check('activate: NEW n=0 variable: NEW,V(found=No n=0) n=0 closed: NEW,V(found=No n=0) n=0',
          'activate: ' + M + ' variable: ' + F + ' closed: ' + State());
    end;

    [Test]
    procedure EmptyEdit_New()
    var
        P: TestPage "ONH Log Doc";
        F: Text;
    begin
        // [SCENARIO] New() after OpenEdit on an empty Document: the header is stored.
        Initialize();
        P.OpenEdit();
        P.New();
        P.Scan.SetValue('SCANNED');
        F := State();
        P.Close();
        Check('NEW,NEW,INS,T-I,V(found=Yes n=1) n=1 [DOC-01||SCANNED] closed: NEW,NEW,INS,T-I,V(found=Yes n=1),T-M n=1 [DOC-01||SCANNED]',
          F + ' closed: ' + State());
    end;

    [Test]
    procedure Worksheet_OpenEditEmpty()
    var
        P: TestPage "ONH Log Worksheet";
        F: Text;
    begin
        // [SCENARIO] OpenEdit on an empty Worksheet stores the row, unlike a Document.
        Initialize();
        P.OpenEdit();
        P.Scan.SetValue('SCANNED');
        F := State();
        P.Close();
        Check('NEW,NEW,INS,T-I,V(found=Yes n=1) n=1 [DOC-01||SCANNED] closed: NEW,NEW,INS,T-I,V(found=Yes n=1),T-M n=1 [DOC-01||SCANNED]',
          F + ' closed: ' + State());
    end;

    [Test]
    procedure Worksheet_OpenEditNew()
    var
        P: TestPage "ONH Log Worksheet";
        F: Text;
    begin
        // [SCENARIO] New() on an opened Worksheet with a stored row: the new row is not stored.
        Initialize();
        StoreExisting();
        P.OpenEdit();
        P.New();
        P.Scan.SetValue('SCANNED');
        F := State();
        P.Close();
        Check('NEW,V(found=No n=1) n=1 [EXISTING||] closed: NEW,V(found=No n=1) n=1 [EXISTING||]', F + ' closed: ' + State());
    end;

    [Test]
    procedure List_OpenEditEmpty()
    var
        P: TestPage "ONH Log List";
        F: Text;
    begin
        // [SCENARIO] OpenEdit on an empty List stores the row, unlike a Card.
        Initialize();
        P.OpenEdit();
        P.Scan.SetValue('SCANNED');
        F := State();
        P.Close();
        Check('NEW,NEW,INS,T-I,V(found=Yes n=1) n=1 [DOC-01||SCANNED] closed: NEW,NEW,INS,T-I,V(found=Yes n=1),T-M n=1 [DOC-01||SCANNED]',
          F + ' closed: ' + State());
    end;

    [Test]
    procedure List_OpenEditNew()
    var
        P: TestPage "ONH Log List";
        F: Text;
    begin
        // [SCENARIO] New() on an opened List with a stored row: the new row is not stored.
        Initialize();
        StoreExisting();
        P.OpenEdit();
        P.New();
        P.Scan.SetValue('SCANNED');
        F := State();
        P.Close();
        Check('NEW,V(found=No n=1) n=1 [EXISTING||] closed: NEW,V(found=No n=1) n=1 [EXISTING||]', F + ' closed: ' + State());
    end;

    [Test]
    procedure Card_OpenEditEmpty()
    var
        P: TestPage "ONH Log Card";
        F: Text;
    begin
        // [SCENARIO] OpenEdit on an empty Card stores nothing.
        Initialize();
        P.OpenEdit();
        P.Scan.SetValue('SCANNED');
        F := State();
        P.Close();
        Check('NEW,V(found=No n=0) n=0 closed: NEW,V(found=No n=0) n=0', F + ' closed: ' + State());
    end;

    [Test]
    procedure Card_OpenEditNew()
    var
        P: TestPage "ONH Log Card";
        F: Text;
    begin
        // [SCENARIO] New() on an opened Card with a stored row: the new row is stored.
        Initialize();
        StoreExisting();
        P.OpenEdit();
        P.New();
        P.Scan.SetValue('SCANNED');
        F := State();
        P.Close();
        Check('NEW,INS,T-I,V(found=Yes n=2) n=2 [DOC-01||SCANNED] [EXISTING||] closed: NEW,INS,T-I,V(found=Yes n=2),T-M n=2 [DOC-01||SCANNED] [EXISTING||]',
          F + ' closed: ' + State());
    end;

    [Test]
    procedure TableOnInsertRaises_Error()
    var
        P: TestPage "ONH Log Doc InsErr";
    begin
        // [SCENARIO] An error in the table's OnInsert comes out of SetValue on the variable control.
        Initialize();
        Commit();
        P.OpenNew();
        asserterror P.Scan.SetValue('SCANNED');
        Check('Validation error for Field: ,  Message = ''ONH insert refused''', GetLastErrorText());
    end;

    [Test]
    procedure TableOnInsertRaises_SecondSetValue()
    var
        P: TestPage "ONH Log Doc InsErr";
    begin
        // [SCENARIO] After the refused insert, a second SetValue raises nothing.
        Initialize();
        Commit();
        P.OpenNew();
        asserterror P.Scan.SetValue('SCANNED');
        P.Scan.SetValue('AGAIN');
    end;

    [Test]
    procedure OnInsertRecordFalse_Error()
    var
        P: TestPage "ONH Log Doc InsFalse";
    begin
        // [SCENARIO] OnInsertRecord returns false and the validation writes nothing: SetValue raises the filter error.
        Initialize();
        Commit();
        P.OpenNew();
        asserterror P.Scan.SetValue('SCANNED');
        Check('Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.''',
          GetLastErrorText());
    end;

    [Test]
    procedure TwoVariablesFirst_SecondVariable()
    var
        P: TestPage "ONH Log Doc TwoVars";
        F: Text;
    begin
        // [SCENARIO] Moving from the first variable control to a second one stores the header.
        Initialize();
        P.OpenNew();
        P.Scan.SetValue('SCANNED');
        F := State();
        P.Close();
        Check('NEW,INS,T-I,V(found=Yes n=1) n=1 [DOC-01||SCANNED] closed: NEW,INS,T-I,V(found=Yes n=1),T-M n=1 [DOC-01||SCANNED]',
          F + ' closed: ' + State());
    end;

    [Test]
    procedure VariableFirst_FieldThenVariable()
    var
        P: TestPage "ONH Log Doc First";
        F: Text;
        M: Text;
    begin
        // [SCENARIO] The variable is the first control: a field stores the header, then the variable validates.
        Initialize();
        P.OpenNew();
        P.Marker.SetValue('M');
        M := State();
        P.Scan.SetValue('SCANNED');
        F := State();
        P.Close();
        Check('field: NEW,INS,T-I n=1 [DOC-01||] variable: NEW,INS,T-I,T-M,V(found=Yes n=1) n=1 [DOC-01|M|SCANNED] closed: NEW,INS,T-I,T-M,V(found=Yes n=1),T-M n=1 [DOC-01|M|SCANNED]',
          'field: ' + M + ' variable: ' + F + ' closed: ' + State());
    end;

    [Test]
    procedure ActivateVariableWithoutOnValidate()
    var
        P: TestPage "ONH Log Doc NoTrigger";
        F: Text;
    begin
        // [SCENARIO] Activate on a variable control without OnValidate stores the header; Close does not modify it.
        Initialize();
        P.OpenNew();
        P.Scan.Activate();
        F := State();
        P.Close();
        Check('NEW,INS,T-I n=1 [DOC-01||] closed: NEW,INS,T-I n=1 [DOC-01||]', F + ' closed: ' + State());
    end;

    [Test]
    procedure Card_VariableWithoutOnValidate()
    var
        P: TestPage "ONH Log Card NoTrigger";
        F: Text;
    begin
        // [SCENARIO] Card, variable without OnValidate: stored, and modified at Close.
        Initialize();
        P.OpenNew();
        P.Scan.SetValue('SCANNED');
        F := State();
        P.Close();
        Check('NEW,INS,T-I n=1 [DOC-01||] closed: NEW,INS,T-I,T-M n=1 [DOC-01||]', F + ' closed: ' + State());
    end;

    [Test]
    procedure List_VariableWithoutOnValidate()
    var
        P: TestPage "ONH Log List NoTrigger";
        F: Text;
    begin
        // [SCENARIO] List, variable without OnValidate: stored, and modified at Close.
        Initialize();
        P.OpenNew();
        P.Scan.SetValue('SCANNED');
        F := State();
        P.Close();
        Check('NEW,INS,T-I n=1 [DOC-01||] closed: NEW,INS,T-I,T-M n=1 [DOC-01||]', F + ' closed: ' + State());
    end;

    local procedure StoreExisting()
    var
        Row: Record "ONH Log Row";
    begin
        Row."No." := 'EXISTING';
        Row.Insert();
    end;

    local procedure Initialize()
    var
        Row: Record "ONH Log Row";
        ErrRow: Record "ONH Err Row";
    begin
        Row.DeleteAll();
        ErrRow.DeleteAll();
        Log.Reset();
    end;

    local procedure State() T: Text
    var
        Row: Record "ONH Log Row";
    begin
        T := Log.Get() + ' n=' + Format(Row.Count());
        if Row.FindSet() then
            repeat
                T += ' [' + Row."No." + '|' + Row.Marker + '|' + Row.Payload + ']';
            until Row.Next() = 0;
    end;

    local procedure Check(Expected: Text; Actual: Text)
    begin
        if Actual <> Expected then
            Error('Expected {%1}. Got {%2}.', Expected, Actual);
    end;

    var
        Log: Codeunit "ONH Log";
}
