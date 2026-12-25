// A SaveValues report variable after the stored values were deleted: what it took at its first use stays, on the request page, without
// it and in Execute. Parameters that leave a field out keep the variable's value of that field.
// Fixtures used: the objects of this file, Probe Observer (codeunit 69160).
codeunit 88066 "RPT SVX Deleted Log"
{
    SingleInstance = true;
    var
        Events: Text;

    procedure Add(Entry: Text)
    begin
        Events += Entry + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Events;
        Events := '';
    end;
}

report 88008 "RPT SVX Deleted"
{
    ProcessingOnly = true;
    UsageCategory = None;

    requestpage
    {
        SaveValues = true;
        layout
        {
            area(Content)
            {
                field(Qty; Qty) { ApplicationArea = All; }
                field(Note; Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnPreReport()
    var
        Log: Codeunit "RPT SVX Deleted Log";
    begin
        Log.Add('pre ' + Format(Qty) + '/' + Note);
    end;

    var
        Qty: Integer;
        Note: Text[30];

    procedure GetValues(): Text
    begin
        exit(Format(Qty) + '/' + Note);
    end;

    procedure SetNote(NewNote: Text[30])
    begin
        Note := NewNote;
    end;
}

codeunit 88009 "RPT SVX Deleted Tests"
{
    // local object: each test commits, deletes Object Options rows and runs the report of this file.
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Obs: Codeunit "Probe Observer";
        Log: Codeunit "RPT SVX Deleted Log";
        Storing: Boolean;

    local procedure Store()
    var
        Rep: Report "RPT SVX Deleted";
    begin
        DeleteRows();
        Storing := true;
        Rep.RunModal();
        Commit();
        Storing := false;
        Log.Take();
    end;

    local procedure DeleteRows()
    var
        ObjectOptions: Record "Object Options";
    begin
        ObjectOptions.SetRange("Object Type", ObjectOptions."Object Type"::Report);
        ObjectOptions.SetRange("Object ID", Report::"RPT SVX Deleted");
        ObjectOptions.DeleteAll();
        Commit();
    end;

    local procedure Show(var Rep: Report "RPT SVX Deleted"; ExpectedLog: Text; ExpectedHeld: Text)
    begin
        Obs.Observe('log', Log.Take());
        Obs.Observe('held', Rep.GetValues());
        Obs.Expect('log', ExpectedLog);
        Obs.Expect('held', ExpectedHeld);
        Obs.Verify();
    end;

    [RequestPageHandler]
    procedure Handler(var RP: TestRequestPage "RPT SVX Deleted")
    begin
        if Storing then begin
            RP.Qty.SetValue(7);
            RP.Note.SetValue('old');
            RP.OK().Invoke();
        end else begin
            Log.Add('page ' + Format(RP.Qty.Value()) + '/' + RP.Note.Value());
            RP.OK().Invoke();
        end;
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Use_DeleteAll_Page()
    var
        Rep: Report "RPT SVX Deleted";
    begin
        Store();
        Rep.UseRequestPage(true);
        DeleteRows();
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Show(Rep, 'page 7/old;pre 7/old;', '7/old');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Use_DeleteAll_NoPage()
    var
        Rep: Report "RPT SVX Deleted";
    begin
        Store();
        Rep.UseRequestPage(true);
        DeleteRows();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show(Rep, 'pre 7/old;', '7/old');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure UseOff_DeleteAll_Page()
    var
        Rep: Report "RPT SVX Deleted";
    begin
        Store();
        Rep.UseRequestPage(false);
        DeleteRows();
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Show(Rep, 'page 7/old;pre 7/old;', '7/old');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure UseOff_DeleteAll_NoPage()
    var
        Rep: Report "RPT SVX Deleted";
    begin
        Store();
        Rep.UseRequestPage(false);
        DeleteRows();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show(Rep, 'pre 7/old;', '7/old');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Getter_DeleteAll_Page()
    var
        Rep: Report "RPT SVX Deleted";
    begin
        Store();
        Rep.GetValues();
        DeleteRows();
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Show(Rep, 'page 7/old;pre 7/old;', '7/old');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Getter_NoDelete_Page()
    var
        Rep: Report "RPT SVX Deleted";
    begin
        Store();
        Rep.GetValues();

        Rep.UseRequestPage(true);
        Rep.RunModal();
        Show(Rep, 'page 7/old;pre 7/old;', '7/old');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Getter_DeleteAll_NoPage()
    var
        Rep: Report "RPT SVX Deleted";
    begin
        Store();
        Rep.GetValues();
        DeleteRows();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show(Rep, 'pre 7/old;', '7/old');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Getter_NoDelete_NoPage()
    var
        Rep: Report "RPT SVX Deleted";
    begin
        Store();
        Rep.GetValues();

        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show(Rep, 'pre 7/old;', '7/old');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Setter_DeleteAll_Page()
    var
        Rep: Report "RPT SVX Deleted";
    begin
        Store();
        Rep.SetNote('new');
        DeleteRows();
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Show(Rep, 'page 7/new;pre 7/new;', '7/new');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Setter_DeleteAll_NoPage()
    var
        Rep: Report "RPT SVX Deleted";
    begin
        Store();
        Rep.SetNote('new');
        DeleteRows();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Show(Rep, 'pre 7/new;', '7/new');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure UseOff_ExecuteNoQty()
    var
        Rep: Report "RPT SVX Deleted";
    begin
        Store();
        Rep.UseRequestPage(false);
        Rep.Execute('<?xml version="1.0" standalone="yes"?><ReportParameters id="88008"><Options><Field name="Note">y</Field></Options></ReportParameters>');
        Show(Rep, 'pre 7/y;', '7/y');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure UseOff_Execute()
    var
        Rep: Report "RPT SVX Deleted";
    begin
        Store();
        Rep.UseRequestPage(false);
        Rep.Execute('');
        Show(Rep, 'pre 7/old;', '7/old');
    end;
}
