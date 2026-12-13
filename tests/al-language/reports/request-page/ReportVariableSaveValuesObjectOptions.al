// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-savevalues-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); self-contained table 75962, reports 75962 and 75964, report extension 75962,
//                log codeunit 75962; the platform table "Object Options" (rows of reports 75962 and 75964 only; every test deletes
//                them first and commits)
// local object: the two reports and the extension are under test (their saved request page values), the table is their data item,
//               the log codeunit records what a run used; the tests commit, so no shared fixture fits
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers (BC on Linux, the CI setup); every literal asserted below is what
//        those tiers produced (the same on all three). Other builds are checked by the corpus CI matrix. Asked by al-runner issue 8815;
//        the Report.RunModal(id) shape of the same topic is in ReportObjectOptionsSaveValues.al (issue 8250).
// Facts (request page with SaveValues, a text field, a Boolean field, a report extension field and a dataitem filter):
//  - A report variable run (RunModal or Run, with or without UseRequestPage(true)) confirmed with OK writes one "Object Options" row,
//    the same row Report.RunModal(id) writes: Parameter Name 'Last used options and filters'; Option Data holds the text, the
//    extension field and the dataitem filter. Report.Run(id) writes it too.
//  - The next run reads that row whatever the form: variable after variable, Report.RunModal(id) after a variable run, a variable
//    run after Report.RunModal(id), Report.Run(id) after Report.Run(id). All four values are shown and the report runs with them.
//  - After the report's rows are deleted and committed, every form shows blank values (Flag No, no filter) and runs with them; its OK
//    writes a new row without the old values. Editing Option Data shows the edited value; the row under another User Name is not used.
//  - Cancel writes no row.
//  - UseRequestPage(false) on a variable, and Report.RunModal(id, false), run with the values of the saved row (blank after the rows
//    are deleted) and write no row.
//  - A report variable's RunRequestPage shows the saved values (blank after delete); Report.RunRequestPage(id) shows blank values even
//    with a saved row. The OK of either writes no row: with a saved row, new values set on the page reach the returned parameters, but
//    the row keeps the old values and the next run shows them.
//  - A report variable's Execute('') runs with the saved values (blank after delete); Report.Execute(id, '') runs with blank values
//    even with a saved row. Neither raises.
//  - Running the same report variable a second time without Clear raises 'The object has been run. Use the function CLEAR(Report).'
//    (code ObjectHasAlreadyBeenRun) before the request page opens; after Clear the variable runs again and reads the rows.
//  - The row write is not part of the AL transaction. A report variable RunModal or Report.RunModal(id) with OK inside asserterror,
//    followed by Error, keeps the row (an own-table row inserted in the same block is rolled back), and the next run shows the values.
//    The same holds for a rollback after the run with no Commit in between. Without a Commit, a new report variable run in the same
//    transaction shows the values.
//  - The report shape of al-runner issue 8815 (report 75964: no extension, no filter fields, an Integer data item with a table view)
//    behaves the same through a report variable: the next run shows the saved values, and blank values after the rows are deleted.
// BC versions: 27.5, 28.5, 29.0

table 75962 "OBV Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Code; Code[20]) { }
    }

    keys
    {
        key(PK; Code) { Clustered = true; }
    }
}

report 75962 "OBV Saved Var"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(ObvRow; "OBV Row")
        {
            RequestFilterFields = Code;

            trigger OnPreDataItem()
            var
                Log: Codeunit "OBV Log";
            begin
                Log.Record(SomeFilter, Flag, ObvRow.GetFilter(Code));
                CurrReport.Break();
            end;
        }
    }

    requestpage
    {
        SaveValues = true;

        layout
        {
            area(Content)
            {
                field(SomeFilter; SomeFilter) { ApplicationArea = All; Caption = 'Some Filter'; }
                field(Flag; Flag) { ApplicationArea = All; Caption = 'Flag'; }
            }
        }
    }

    var
        SomeFilter: Text;
        Flag: Boolean;
}

reportextension 75962 "OBV Saved Var Ext" extends "OBV Saved Var"
{
    requestpage
    {
        layout
        {
            addlast(Content)
            {
                field(ExtNote; ExtNote) { ApplicationArea = All; Caption = 'Ext Note'; }
            }
        }
    }

    var
        ExtNote: Text;
}

// The report shape of al-runner issue 8815: no report extension, no filter fields, an Integer data item with a table view.
report 75964 "OBV Saved Plain"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(Integer; Integer)
        {
            DataItemTableView = where(Number = const(1));

            trigger OnPreDataItem()
            var
                Log: Codeunit "OBV Log";
            begin
                Log.Record(SomeFilter, Flag, '');
                CurrReport.Break();
            end;
        }
    }

    requestpage
    {
        SaveValues = true;

        layout
        {
            area(content)
            {
                field("Some Filter"; SomeFilter) { ApplicationArea = All; }
                field(Flag; Flag) { ApplicationArea = All; }
            }
        }
    }

    var
        SomeFilter: Text;
        Flag: Boolean;
}

// What the report ran with (filled in OnPreDataItem). Used only by "OBV Var Run Tests".
codeunit 75962 "OBV Log"
{
    SingleInstance = true;

    var
        Ran: Boolean;
        RunTxt: Text;
        RunFlag: Boolean;
        RunFilter: Text;

    procedure Reset()
    begin
        Ran := false;
        RunTxt := '';
        RunFlag := false;
        RunFilter := '';
    end;

    procedure Record(Txt: Text; Flag: Boolean; Filter: Text)
    begin
        Ran := true;
        RunTxt := Txt;
        RunFlag := Flag;
        RunFilter := Filter;
    end;

    procedure GetRan(): Boolean
    begin
        exit(Ran);
    end;

    procedure GetTxt(): Text
    begin
        exit(RunTxt);
    end;

    procedure GetFlag(): Boolean
    begin
        exit(RunFlag);
    end;

    procedure GetFilter(): Text
    begin
        exit(RunFilter);
    end;
}

codeunit 75963 "OBV Var Run Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "OBV Log";
        // Set: the handler sets all four values and presses OK. SetCancel: sets them and presses Cancel.
        // Read: the handler stores the shown values and presses Cancel. ReadOk: the same, then OK.
        Mode: Option Set,SetCancel,Read,ReadOk;
        SetTxt: Text;
        SeenTxt: Text;
        SeenFlag: Text;
        SeenExt: Text;
        SeenFilter: Text;
        HandlerCalls: Integer;

    local procedure ClearRows()
    var
        ObjectOptions: Record "Object Options";
    begin
        ObjectOptions.SetRange("Object Type", ObjectOptions."Object Type"::Report);
        ObjectOptions.SetRange("Object ID", Report::"OBV Saved Var");
        ObjectOptions.DeleteAll();
        Commit();
    end;

    local procedure RowCount(): Integer
    var
        ObjectOptions: Record "Object Options";
    begin
        ObjectOptions.SetRange("Object Type", ObjectOptions."Object Type"::Report);
        ObjectOptions.SetRange("Object ID", Report::"OBV Saved Var");
        exit(ObjectOptions.Count());
    end;

    local procedure FindRow(var ObjectOptions: Record "Object Options"): Boolean
    begin
        ObjectOptions.SetRange("Object Type", ObjectOptions."Object Type"::Report);
        ObjectOptions.SetRange("Object ID", Report::"OBV Saved Var");
        exit(ObjectOptions.FindFirst());
    end;

    local procedure OptionDataText(): Text
    var
        ObjectOptions: Record "Object Options";
        InStr: InStream;
        Result: Text;
    begin
        if not FindRow(ObjectOptions) then
            exit('');
        ObjectOptions.CalcFields("Option Data");
        if not ObjectOptions."Option Data".HasValue() then
            exit('');
        ObjectOptions."Option Data".CreateInStream(InStr, TextEncoding::UTF8);
        InStr.Read(Result);
        exit(Result);
    end;

    local procedure Prepare(Value: Text)
    var
        Row: Record "OBV Row";
    begin
        Row.DeleteAll();
        ClearRows();
        Log.Reset();
        HandlerCalls := 0;
        Mode := Mode::Set;
        SetTxt := Value;
    end;

    local procedure StartRead(NewMode: Option)
    begin
        Mode := NewMode;
        SeenTxt := 'not read';
        SeenFlag := 'not read';
        SeenExt := 'not read';
        SeenFilter := 'not read';
        Log.Reset();
        Commit();
    end;

    // Saves Value through a report variable: UseRequestPage(true), RunModal, the handler sets the values and presses OK.
    local procedure SaveThroughVariable(Value: Text)
    var
        Rep: Report "OBV Saved Var";
    begin
        Prepare(Value);
        Commit();
        Rep.UseRequestPage(true);
        Rep.RunModal();
    end;

    local procedure SaveThroughId(Value: Text)
    begin
        Prepare(Value);
        Commit();
        Report.RunModal(Report::"OBV Saved Var");
    end;

    local procedure ObserveShown(var Observer: Codeunit "Probe Observer"; Prefix: Text)
    begin
        Observer.Observe(Prefix + ' shows Some Filter', SeenTxt);
        Observer.Observe(Prefix + ' shows Flag', SeenFlag);
        Observer.Observe(Prefix + ' shows Ext Note', SeenExt);
        Observer.Observe(Prefix + ' shows the Code filter', SeenFilter);
    end;

    local procedure ObserveRun(var Observer: Codeunit "Probe Observer"; Prefix: Text)
    begin
        Observer.Observe(Prefix + ' ran', Format(Log.GetRan()));
        Observer.Observe(Prefix + ' ran with Some Filter', Log.GetTxt());
        Observer.Observe(Prefix + ' ran with Flag', Format(Log.GetFlag()));
        Observer.Observe(Prefix + ' ran with the Code filter', Log.GetFilter());
    end;

    local procedure ObserveRow(var Observer: Codeunit "Probe Observer"; Prefix: Text; Value: Text)
    var
        Data: Text;
    begin
        Data := OptionDataText();
        Observer.Observe(Prefix + ' rows', Format(RowCount()));
        Observer.Observe(Prefix + ' Option Data holds Some Filter', Format((Value <> '') and Data.Contains(Value)));
        Observer.Observe(Prefix + ' Option Data holds Ext Note', Format((Value <> '') and Data.Contains(Value + '-EXT')));
        Observer.Observe(Prefix + ' Option Data holds the Code filter', Format(Data.Contains('OBVF')));
    end;

    local procedure ClearPlainRows()
    var
        ObjectOptions: Record "Object Options";
    begin
        ObjectOptions.SetRange("Object Type", ObjectOptions."Object Type"::Report);
        ObjectOptions.SetRange("Object ID", Report::"OBV Saved Plain");
        ObjectOptions.DeleteAll();
        Commit();
    end;

    local procedure PlainRowCount(): Integer
    var
        ObjectOptions: Record "Object Options";
    begin
        ObjectOptions.SetRange("Object Type", ObjectOptions."Object Type"::Report);
        ObjectOptions.SetRange("Object ID", Report::"OBV Saved Plain");
        exit(ObjectOptions.Count());
    end;

    // Clears what the handler saw, without a Commit.
    local procedure ResetSeen(NewMode: Option)
    begin
        Mode := NewMode;
        SeenTxt := 'not read';
        SeenFlag := 'not read';
        SeenExt := 'not read';
        SeenFilter := 'not read';
        Log.Reset();
    end;

    [TryFunction]
    local procedure TryExecuteById()
    begin
        Report.Execute(Report::"OBV Saved Var", '');
    end;

    [TryFunction]
    local procedure TryExecuteVariable()
    var
        Rep: Report "OBV Saved Var";
    begin
        Rep.Execute('');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure VarRunModal_Ok_WritesOneRow()
    var
        Observer: Codeunit "Probe Observer";
        ObjectOptions: Record "Object Options";
    begin
        Prepare('OBV-W');
        Observer.Observe('rows before', Format(RowCount()));
        SaveThroughVariable('OBV-W');
        ObserveRun(Observer, 'the saving run');
        ObserveRow(Observer, 'after OK', 'OBV-W');
        if FindRow(ObjectOptions) then begin
            Observer.Observe('Parameter Name', ObjectOptions."Parameter Name");
            Observer.Observe('User Name is UserId', Format(ObjectOptions."User Name" = UserId()));
            Observer.Observe('Company Name is CompanyName', Format(ObjectOptions."Company Name" = CompanyName()));
        end;
        Observer.Expect('rows before', '0');
        Observer.Expect('the saving run ran', 'Yes');
        Observer.Expect('the saving run ran with Some Filter', 'OBV-W');
        Observer.Expect('the saving run ran with Flag', 'Yes');
        Observer.Expect('the saving run ran with the Code filter', 'OBVF');
        Observer.Expect('after OK rows', '1');
        Observer.Expect('after OK Option Data holds Some Filter', 'Yes');
        Observer.Expect('after OK Option Data holds Ext Note', 'Yes');
        Observer.Expect('after OK Option Data holds the Code filter', 'Yes');
        Observer.Expect('Parameter Name', 'Last used options and filters');
        Observer.Expect('User Name is UserId', 'Yes');
        Observer.Expect('Company Name is CompanyName', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure VarRunModal_NoDelete_NextVarRunShowsTheValues()
    var
        Observer: Codeunit "Probe Observer";
        Rep: Report "OBV Saved Var";
    begin
        SaveThroughVariable('OBV-KEEP');
        StartRead(Mode::ReadOk);
        Rep.UseRequestPage(true);
        Rep.RunModal();
        ObserveShown(Observer, 'next var run');
        ObserveRun(Observer, 'next var run');
        Observer.Expect('next var run shows Some Filter', 'OBV-KEEP');
        Observer.Expect('next var run shows Flag', 'Yes');
        Observer.Expect('next var run shows Ext Note', 'OBV-KEEP-EXT');
        Observer.Expect('next var run shows the Code filter', 'OBVF');
        Observer.Expect('next var run ran', 'Yes');
        Observer.Expect('next var run ran with Some Filter', 'OBV-KEEP');
        Observer.Expect('next var run ran with Flag', 'Yes');
        Observer.Expect('next var run ran with the Code filter', 'OBVF');
        Observer.Verify();
    end;

    // The reported shape: values saved through a report variable, the rows deleted and committed, then a new report variable run.
    [Test]
    [HandlerFunctions('Handler')]
    procedure VarRunModal_DeleteRows_NextVarRunShowsBlank()
    var
        Observer: Codeunit "Probe Observer";
        Rep: Report "OBV Saved Var";
        Rep2: Report "OBV Saved Var";
    begin
        SaveThroughVariable('OBV-DEL');
        Observer.Observe('rows before delete', Format(RowCount()));
        ClearRows();
        StartRead(Mode::ReadOk);
        Rep.UseRequestPage(true);
        Rep.RunModal();
        ObserveShown(Observer, 'next var run');
        ObserveRun(Observer, 'next var run');
        ObserveRow(Observer, 'after the OK of that run', 'OBV-DEL');
        StartRead(Mode::Read);
        Rep2.RunModal();
        ObserveShown(Observer, 'the var run after');
        Observer.Expect('rows before delete', '1');
        Observer.Expect('next var run shows Some Filter', '');
        Observer.Expect('next var run shows Flag', 'No');
        Observer.Expect('next var run shows Ext Note', '');
        Observer.Expect('next var run shows the Code filter', '');
        Observer.Expect('next var run ran', 'Yes');
        Observer.Expect('next var run ran with Some Filter', '');
        Observer.Expect('next var run ran with Flag', 'No');
        Observer.Expect('next var run ran with the Code filter', '');
        Observer.Expect('after the OK of that run rows', '1');
        Observer.Expect('after the OK of that run Option Data holds Some Filter', 'No');
        Observer.Expect('after the OK of that run Option Data holds Ext Note', 'No');
        Observer.Expect('after the OK of that run Option Data holds the Code filter', 'No');
        Observer.Expect('the var run after shows Some Filter', '');
        Observer.Expect('the var run after shows Flag', 'No');
        Observer.Expect('the var run after shows Ext Note', '');
        Observer.Expect('the var run after shows the Code filter', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure VarRunModal_DeleteRows_StaticRunModalShowsBlank()
    var
        Observer: Codeunit "Probe Observer";
    begin
        SaveThroughVariable('OBV-VS');
        ClearRows();
        StartRead(Mode::ReadOk);
        Report.RunModal(Report::"OBV Saved Var");
        ObserveShown(Observer, 'static run');
        ObserveRun(Observer, 'static run');
        Observer.Expect('static run shows Some Filter', '');
        Observer.Expect('static run shows Flag', 'No');
        Observer.Expect('static run shows Ext Note', '');
        Observer.Expect('static run shows the Code filter', '');
        Observer.Expect('static run ran', 'Yes');
        Observer.Expect('static run ran with Some Filter', '');
        Observer.Expect('static run ran with Flag', 'No');
        Observer.Expect('static run ran with the Code filter', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure VarRunModal_NoDelete_StaticRunModalShowsTheValues()
    var
        Observer: Codeunit "Probe Observer";
    begin
        SaveThroughVariable('OBV-VSK');
        StartRead(Mode::ReadOk);
        Report.RunModal(Report::"OBV Saved Var");
        ObserveShown(Observer, 'static run');
        ObserveRun(Observer, 'static run');
        Observer.Expect('static run shows Some Filter', 'OBV-VSK');
        Observer.Expect('static run shows Flag', 'Yes');
        Observer.Expect('static run shows Ext Note', 'OBV-VSK-EXT');
        Observer.Expect('static run shows the Code filter', 'OBVF');
        Observer.Expect('static run ran', 'Yes');
        Observer.Expect('static run ran with Some Filter', 'OBV-VSK');
        Observer.Expect('static run ran with Flag', 'Yes');
        Observer.Expect('static run ran with the Code filter', 'OBVF');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure StaticRunModal_DeleteRows_VarRunShowsBlank()
    var
        Observer: Codeunit "Probe Observer";
        Rep: Report "OBV Saved Var";
    begin
        SaveThroughId('OBV-SV');
        Observer.Observe('rows after the static OK', Format(RowCount()));
        ClearRows();
        StartRead(Mode::ReadOk);
        Rep.RunModal();
        ObserveShown(Observer, 'var run');
        ObserveRun(Observer, 'var run');
        Observer.Expect('rows after the static OK', '1');
        Observer.Expect('var run shows Some Filter', '');
        Observer.Expect('var run shows Flag', 'No');
        Observer.Expect('var run shows Ext Note', '');
        Observer.Expect('var run shows the Code filter', '');
        Observer.Expect('var run ran', 'Yes');
        Observer.Expect('var run ran with Some Filter', '');
        Observer.Expect('var run ran with Flag', 'No');
        Observer.Expect('var run ran with the Code filter', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure StaticRunModal_NoDelete_VarRunShowsTheValues()
    var
        Observer: Codeunit "Probe Observer";
        Rep: Report "OBV Saved Var";
    begin
        SaveThroughId('OBV-SVK');
        StartRead(Mode::ReadOk);
        Rep.RunModal();
        ObserveShown(Observer, 'var run');
        ObserveRun(Observer, 'var run');
        Observer.Expect('var run shows Some Filter', 'OBV-SVK');
        Observer.Expect('var run shows Flag', 'Yes');
        Observer.Expect('var run shows Ext Note', 'OBV-SVK-EXT');
        Observer.Expect('var run shows the Code filter', 'OBVF');
        Observer.Expect('var run ran', 'Yes');
        Observer.Expect('var run ran with Some Filter', 'OBV-SVK');
        Observer.Expect('var run ran with Flag', 'Yes');
        Observer.Expect('var run ran with the Code filter', 'OBVF');
        Observer.Verify();
    end;

    // One report variable run twice without Clear.
    [Test]
    [HandlerFunctions('Handler')]
    procedure SameVariable_NoDelete_SecondRunRaises()
    var
        Observer: Codeunit "Probe Observer";
        Rep: Report "OBV Saved Var";
    begin
        Prepare('OBV-SAME');
        Commit();
        Rep.RunModal();
        StartRead(Mode::ReadOk);
        asserterror Rep.RunModal();
        Observer.ObserveError('second run');
        Observer.Observe('handler calls', Format(HandlerCalls));
        ObserveShown(Observer, 'second run');
        ObserveRun(Observer, 'second run');
        Observer.Expect('second run|text', 'The object has been run. Use the function CLEAR(Report).');
        Observer.Expect('second run|code', 'ObjectHasAlreadyBeenRun');
        Observer.Expect('handler calls', '1');
        Observer.Expect('second run shows Some Filter', 'not read');
        Observer.Expect('second run shows Flag', 'not read');
        Observer.Expect('second run shows Ext Note', 'not read');
        Observer.Expect('second run shows the Code filter', 'not read');
        Observer.Expect('second run ran', 'No');
        Observer.Expect('second run ran with Some Filter', '');
        Observer.Expect('second run ran with Flag', 'No');
        Observer.Expect('second run ran with the Code filter', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure SameVariable_DeleteRows_SecondRunRaises()
    var
        Observer: Codeunit "Probe Observer";
        Rep: Report "OBV Saved Var";
    begin
        Prepare('OBV-SAMEDEL');
        Commit();
        Rep.RunModal();
        ClearRows();
        StartRead(Mode::ReadOk);
        asserterror Rep.RunModal();
        Observer.ObserveError('second run');
        Observer.Observe('handler calls', Format(HandlerCalls));
        ObserveShown(Observer, 'second run');
        ObserveRun(Observer, 'second run');
        Observer.Observe('rows after the second run', Format(RowCount()));
        Observer.Expect('second run|text', 'The object has been run. Use the function CLEAR(Report).');
        Observer.Expect('second run|code', 'ObjectHasAlreadyBeenRun');
        Observer.Expect('handler calls', '1');
        Observer.Expect('second run shows Some Filter', 'not read');
        Observer.Expect('second run shows Flag', 'not read');
        Observer.Expect('second run shows Ext Note', 'not read');
        Observer.Expect('second run shows the Code filter', 'not read');
        Observer.Expect('second run ran', 'No');
        Observer.Expect('second run ran with Some Filter', '');
        Observer.Expect('second run ran with Flag', 'No');
        Observer.Expect('second run ran with the Code filter', '');
        Observer.Expect('rows after the second run', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure SameVariable_ClearThenDeleteRows_SecondRunShowsBlank()
    var
        Observer: Codeunit "Probe Observer";
        Rep: Report "OBV Saved Var";
    begin
        Prepare('OBV-CLR');
        Commit();
        Rep.RunModal();
        Clear(Rep);
        ClearRows();
        StartRead(Mode::ReadOk);
        Rep.RunModal();
        ObserveShown(Observer, 'run after Clear');
        ObserveRun(Observer, 'run after Clear');
        Observer.Expect('run after Clear shows Some Filter', '');
        Observer.Expect('run after Clear shows Flag', 'No');
        Observer.Expect('run after Clear shows Ext Note', '');
        Observer.Expect('run after Clear shows the Code filter', '');
        Observer.Expect('run after Clear ran', 'Yes');
        Observer.Expect('run after Clear ran with Some Filter', '');
        Observer.Expect('run after Clear ran with Flag', 'No');
        Observer.Expect('run after Clear ran with the Code filter', '');
        Observer.Verify();
    end;

    // No request page: does the run use the saved row, and does it write one?
    [Test]
    [HandlerFunctions('Handler')]
    procedure NoRequestPage_WithRow_RunsWithSavedValuesAndKeepsOneRow()
    var
        Observer: Codeunit "Probe Observer";
        Rep: Report "OBV Saved Var";
    begin
        SaveThroughVariable('OBV-NRP');
        StartRead(Mode::ReadOk);
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Observer.Observe('handler calls', Format(HandlerCalls));
        ObserveRun(Observer, 'var run without request page');
        ObserveRow(Observer, 'after the var run', 'OBV-NRP');
        StartRead(Mode::ReadOk);
        Report.RunModal(Report::"OBV Saved Var", false);
        ObserveRun(Observer, 'static run without request page');
        ObserveRow(Observer, 'after the static run', 'OBV-NRP');
        Observer.Expect('handler calls', '1');
        Observer.Expect('var run without request page ran', 'Yes');
        Observer.Expect('var run without request page ran with Some Filter', 'OBV-NRP');
        Observer.Expect('var run without request page ran with Flag', 'Yes');
        Observer.Expect('var run without request page ran with the Code filter', 'OBVF');
        Observer.Expect('after the var run rows', '1');
        Observer.Expect('after the var run Option Data holds Some Filter', 'Yes');
        Observer.Expect('after the var run Option Data holds Ext Note', 'Yes');
        Observer.Expect('after the var run Option Data holds the Code filter', 'Yes');
        Observer.Expect('static run without request page ran', 'Yes');
        Observer.Expect('static run without request page ran with Some Filter', 'OBV-NRP');
        Observer.Expect('static run without request page ran with Flag', 'Yes');
        Observer.Expect('static run without request page ran with the Code filter', 'OBVF');
        Observer.Expect('after the static run rows', '1');
        Observer.Expect('after the static run Option Data holds Some Filter', 'Yes');
        Observer.Expect('after the static run Option Data holds Ext Note', 'Yes');
        Observer.Expect('after the static run Option Data holds the Code filter', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure NoRequestPage_DeleteRows_RunsBlankAndWritesNoRow()
    var
        Observer: Codeunit "Probe Observer";
        Rep: Report "OBV Saved Var";
    begin
        SaveThroughVariable('OBV-NRPD');
        ClearRows();
        StartRead(Mode::ReadOk);
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Observer.Observe('handler calls', Format(HandlerCalls));
        ObserveRun(Observer, 'var run without request page');
        Observer.Observe('rows after the var run', Format(RowCount()));
        StartRead(Mode::ReadOk);
        Report.RunModal(Report::"OBV Saved Var", false);
        ObserveRun(Observer, 'static run without request page');
        Observer.Observe('rows after the static run', Format(RowCount()));
        Observer.Expect('handler calls', '1');
        Observer.Expect('var run without request page ran', 'Yes');
        Observer.Expect('var run without request page ran with Some Filter', '');
        Observer.Expect('var run without request page ran with Flag', 'No');
        Observer.Expect('var run without request page ran with the Code filter', '');
        Observer.Expect('rows after the var run', '0');
        Observer.Expect('static run without request page ran', 'Yes');
        Observer.Expect('static run without request page ran with Some Filter', '');
        Observer.Expect('static run without request page ran with Flag', 'No');
        Observer.Expect('static run without request page ran with the Code filter', '');
        Observer.Expect('rows after the static run', '0');
        Observer.Verify();
    end;

    // Report.Run and a report variable's Run (not modal).
    [Test]
    [HandlerFunctions('Handler')]
    procedure VarRun_Ok_WritesRowAndNextRunShowsValues()
    var
        Observer: Codeunit "Probe Observer";
        Rep: Report "OBV Saved Var";
        Rep2: Report "OBV Saved Var";
    begin
        Prepare('OBV-RUN');
        Commit();
        Rep.Run();
        ObserveRun(Observer, 'the saving var Run');
        ObserveRow(Observer, 'after the var Run', 'OBV-RUN');
        StartRead(Mode::ReadOk);
        Rep2.Run();
        ObserveShown(Observer, 'next var Run');
        Observer.Expect('the saving var Run ran', 'Yes');
        Observer.Expect('the saving var Run ran with Some Filter', 'OBV-RUN');
        Observer.Expect('the saving var Run ran with Flag', 'Yes');
        Observer.Expect('the saving var Run ran with the Code filter', 'OBVF');
        Observer.Expect('after the var Run rows', '1');
        Observer.Expect('after the var Run Option Data holds Some Filter', 'Yes');
        Observer.Expect('after the var Run Option Data holds Ext Note', 'Yes');
        Observer.Expect('after the var Run Option Data holds the Code filter', 'Yes');
        Observer.Expect('next var Run shows Some Filter', 'OBV-RUN');
        Observer.Expect('next var Run shows Flag', 'Yes');
        Observer.Expect('next var Run shows Ext Note', 'OBV-RUN-EXT');
        Observer.Expect('next var Run shows the Code filter', 'OBVF');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure VarRun_DeleteRows_NextRunShowsBlank()
    var
        Observer: Codeunit "Probe Observer";
        Rep: Report "OBV Saved Var";
        Rep2: Report "OBV Saved Var";
    begin
        Prepare('OBV-RUND');
        Commit();
        Rep.Run();
        ClearRows();
        StartRead(Mode::ReadOk);
        Rep2.Run();
        ObserveShown(Observer, 'next var Run');
        ObserveRun(Observer, 'next var Run');
        Observer.Expect('next var Run shows Some Filter', '');
        Observer.Expect('next var Run shows Flag', 'No');
        Observer.Expect('next var Run shows Ext Note', '');
        Observer.Expect('next var Run shows the Code filter', '');
        Observer.Expect('next var Run ran', 'Yes');
        Observer.Expect('next var Run ran with Some Filter', '');
        Observer.Expect('next var Run ran with Flag', 'No');
        Observer.Expect('next var Run ran with the Code filter', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure StaticRun_Ok_WritesRowAndShowsBlankAfterDelete()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Prepare('OBV-SRUN');
        Commit();
        Report.Run(Report::"OBV Saved Var");
        ObserveRow(Observer, 'after Report.Run', 'OBV-SRUN');
        StartRead(Mode::Read);
        Report.Run(Report::"OBV Saved Var");
        ObserveShown(Observer, 'next Report.Run');
        ClearRows();
        StartRead(Mode::Read);
        Report.Run(Report::"OBV Saved Var");
        ObserveShown(Observer, 'Report.Run after delete');
        Observer.Expect('after Report.Run rows', '1');
        Observer.Expect('after Report.Run Option Data holds Some Filter', 'Yes');
        Observer.Expect('after Report.Run Option Data holds Ext Note', 'Yes');
        Observer.Expect('after Report.Run Option Data holds the Code filter', 'Yes');
        Observer.Expect('next Report.Run shows Some Filter', 'OBV-SRUN');
        Observer.Expect('next Report.Run shows Flag', 'Yes');
        Observer.Expect('next Report.Run shows Ext Note', 'OBV-SRUN-EXT');
        Observer.Expect('next Report.Run shows the Code filter', 'OBVF');
        Observer.Expect('Report.Run after delete shows Some Filter', '');
        Observer.Expect('Report.Run after delete shows Flag', 'No');
        Observer.Expect('Report.Run after delete shows Ext Note', '');
        Observer.Expect('Report.Run after delete shows the Code filter', '');
        Observer.Verify();
    end;

    // RunRequestPage: does it read the saved row, and does its OK write one?
    [Test]
    [HandlerFunctions('Handler')]
    procedure VarRunRequestPage_ShowsSavedValuesAndBlankAfterDelete()
    var
        Observer: Codeunit "Probe Observer";
        Rep: Report "OBV Saved Var";
        Rep2: Report "OBV Saved Var";
        Params: Text;
    begin
        SaveThroughVariable('OBV-RRP');
        StartRead(Mode::ReadOk);
        Params := Rep.RunRequestPage();
        ObserveShown(Observer, 'var RunRequestPage');
        Observer.Observe('parameters hold Some Filter', Format(Params.Contains('OBV-RRP')));
        ObserveRun(Observer, 'var RunRequestPage');
        ClearRows();
        StartRead(Mode::ReadOk);
        Params := Rep2.RunRequestPage();
        ObserveShown(Observer, 'var RunRequestPage after delete');
        Observer.Observe('rows after its OK', Format(RowCount()));
        Observer.Expect('var RunRequestPage shows Some Filter', 'OBV-RRP');
        Observer.Expect('var RunRequestPage shows Flag', 'Yes');
        Observer.Expect('var RunRequestPage shows Ext Note', 'OBV-RRP-EXT');
        Observer.Expect('var RunRequestPage shows the Code filter', 'OBVF');
        Observer.Expect('parameters hold Some Filter', 'Yes');
        Observer.Expect('var RunRequestPage ran', 'No');
        Observer.Expect('var RunRequestPage ran with Some Filter', '');
        Observer.Expect('var RunRequestPage ran with Flag', 'No');
        Observer.Expect('var RunRequestPage ran with the Code filter', '');
        Observer.Expect('var RunRequestPage after delete shows Some Filter', '');
        Observer.Expect('var RunRequestPage after delete shows Flag', 'No');
        Observer.Expect('var RunRequestPage after delete shows Ext Note', '');
        Observer.Expect('var RunRequestPage after delete shows the Code filter', '');
        Observer.Expect('rows after its OK', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure StaticRunRequestPage_ShowsBlankEvenWithRow()
    var
        Observer: Codeunit "Probe Observer";
        Params: Text;
    begin
        SaveThroughVariable('OBV-SRRP');
        StartRead(Mode::ReadOk);
        Params := Report.RunRequestPage(Report::"OBV Saved Var");
        ObserveShown(Observer, 'Report.RunRequestPage');
        ClearRows();
        StartRead(Mode::ReadOk);
        Params := Report.RunRequestPage(Report::"OBV Saved Var");
        ObserveShown(Observer, 'Report.RunRequestPage after delete');
        Observer.Observe('rows after its OK', Format(RowCount()));
        Observer.Expect('Report.RunRequestPage shows Some Filter', '');
        Observer.Expect('Report.RunRequestPage shows Flag', 'No');
        Observer.Expect('Report.RunRequestPage shows Ext Note', '');
        Observer.Expect('Report.RunRequestPage shows the Code filter', '');
        Observer.Expect('Report.RunRequestPage after delete shows Some Filter', '');
        Observer.Expect('Report.RunRequestPage after delete shows Flag', 'No');
        Observer.Expect('Report.RunRequestPage after delete shows Ext Note', '');
        Observer.Expect('Report.RunRequestPage after delete shows the Code filter', '');
        Observer.Expect('rows after its OK', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure VarRunModal_Cancel_WritesNoRowAndDoesNotRun()
    var
        Observer: Codeunit "Probe Observer";
        Rep: Report "OBV Saved Var";
        Rep2: Report "OBV Saved Var";
    begin
        Prepare('OBV-CAN');
        Mode := Mode::SetCancel;
        Commit();
        Rep.RunModal();
        ObserveRun(Observer, 'cancelled var run');
        Observer.Observe('rows after Cancel', Format(RowCount()));
        StartRead(Mode::Read);
        Rep2.RunModal();
        ObserveShown(Observer, 'next var run');
        Observer.Expect('cancelled var run ran', 'No');
        Observer.Expect('cancelled var run ran with Some Filter', '');
        Observer.Expect('cancelled var run ran with Flag', 'No');
        Observer.Expect('cancelled var run ran with the Code filter', '');
        Observer.Expect('rows after Cancel', '0');
        Observer.Expect('next var run shows Some Filter', '');
        Observer.Expect('next var run shows Flag', 'No');
        Observer.Expect('next var run shows Ext Note', '');
        Observer.Expect('next var run shows the Code filter', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure VarRunModal_EditOptionData_NextVarRunShowsTheEditedValue()
    var
        Observer: Codeunit "Probe Observer";
        ObjectOptions: Record "Object Options";
        Rep: Report "OBV Saved Var";
        OutStr: OutStream;
        Data: Text;
    begin
        SaveThroughVariable('OBV-OLD');
        Data := OptionDataText();
        Observer.Observe('Option Data holds the value', Format(Data.Contains('OBV-OLD')));
        if FindRow(ObjectOptions) and Data.Contains('OBV-OLD') then begin
            ObjectOptions."Option Data".CreateOutStream(OutStr, TextEncoding::UTF8);
            OutStr.WriteText(Data.Replace('OBV-OLD', 'OBV-NEW'));
            ObjectOptions.Modify();
            Commit();
        end;
        StartRead(Mode::Read);
        Rep.RunModal();
        ObserveShown(Observer, 'next var run');
        Observer.Expect('Option Data holds the value', 'Yes');
        Observer.Expect('next var run shows Some Filter', 'OBV-NEW');
        Observer.Expect('next var run shows Flag', 'Yes');
        Observer.Expect('next var run shows Ext Note', 'OBV-NEW-EXT');
        Observer.Expect('next var run shows the Code filter', 'OBVF');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure VarRunModal_RowOfAnotherUser_NextVarRunShowsBlank()
    var
        Observer: Codeunit "Probe Observer";
        ObjectOptions: Record "Object Options";
        Copy: Record "Object Options";
        Rep: Report "OBV Saved Var";
    begin
        SaveThroughVariable('OBV-USER');
        if FindRow(ObjectOptions) then begin
            ObjectOptions.CalcFields("Option Data");
            Copy := ObjectOptions;
            Copy."User Name" := 'OBV OTHER USER';
            ClearRows();
            Copy.Insert();
            Commit();
        end;
        Observer.Observe('rows', Format(RowCount()));
        StartRead(Mode::Read);
        Rep.RunModal();
        ObserveShown(Observer, 'next var run');
        Observer.Expect('rows', '1');
        Observer.Expect('next var run shows Some Filter', '');
        Observer.Expect('next var run shows Flag', 'No');
        Observer.Expect('next var run shows Ext Note', '');
        Observer.Expect('next var run shows the Code filter', '');
        Observer.Verify();
    end;

    // The same calls in the other order: a report variable call first, then the call by id.
    [Test]
    [HandlerFunctions('Handler')]
    procedure RunRequestPage_VarThenById_VarShowsSavedValuesByIdShowsBlank()
    var
        Observer: Codeunit "Probe Observer";
        Rep: Report "OBV Saved Var";
        Params: Text;
    begin
        SaveThroughVariable('OBV-ORD');
        StartRead(Mode::ReadOk);
        Params := Rep.RunRequestPage();
        ObserveShown(Observer, 'var RunRequestPage');
        StartRead(Mode::ReadOk);
        Params := Report.RunRequestPage(Report::"OBV Saved Var");
        ObserveShown(Observer, 'Report.RunRequestPage');
        Observer.Observe('rows', Format(RowCount()));
        Observer.Expect('var RunRequestPage shows Some Filter', 'OBV-ORD');
        Observer.Expect('var RunRequestPage shows Flag', 'Yes');
        Observer.Expect('var RunRequestPage shows Ext Note', 'OBV-ORD-EXT');
        Observer.Expect('var RunRequestPage shows the Code filter', 'OBVF');
        Observer.Expect('Report.RunRequestPage shows Some Filter', '');
        Observer.Expect('Report.RunRequestPage shows Flag', 'No');
        Observer.Expect('Report.RunRequestPage shows Ext Note', '');
        Observer.Expect('Report.RunRequestPage shows the Code filter', '');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Execute_VarThenById_VarRunsSavedValuesByIdRunsBlank()
    var
        Observer: Codeunit "Probe Observer";
    begin
        SaveThroughVariable('OBV-EXO');
        StartRead(Mode::ReadOk);
        if TryExecuteVariable() then
            Observer.Observe('var Execute', 'no error')
        else
            Observer.ObserveError('var Execute');
        ObserveRun(Observer, 'var Execute');
        StartRead(Mode::ReadOk);
        if TryExecuteById() then
            Observer.Observe('Report.Execute', 'no error')
        else
            Observer.ObserveError('Report.Execute');
        ObserveRun(Observer, 'Report.Execute');
        Observer.Observe('rows', Format(RowCount()));
        Observer.Expect('var Execute', 'no error');
        Observer.Expect('var Execute ran', 'Yes');
        Observer.Expect('var Execute ran with Some Filter', 'OBV-EXO');
        Observer.Expect('var Execute ran with Flag', 'Yes');
        Observer.Expect('var Execute ran with the Code filter', 'OBVF');
        Observer.Expect('Report.Execute', 'no error');
        Observer.Expect('Report.Execute ran', 'Yes');
        Observer.Expect('Report.Execute ran with Some Filter', '');
        Observer.Expect('Report.Execute ran with Flag', 'No');
        Observer.Expect('Report.Execute ran with the Code filter', '');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    // Report.Execute with empty parameters: one call per test.
    [Test]
    [HandlerFunctions('Handler')]
    procedure ReportExecute_WithRow_RunsBlankWithoutError()
    var
        Observer: Codeunit "Probe Observer";
    begin
        SaveThroughVariable('OBV-EXI');
        StartRead(Mode::ReadOk);
        if TryExecuteById() then
            Observer.Observe('Report.Execute', 'no error')
        else
            Observer.ObserveError('Report.Execute');
        ObserveRun(Observer, 'Report.Execute');
        Observer.Observe('rows', Format(RowCount()));
        Observer.Observe('handler calls', Format(HandlerCalls));
        Observer.Expect('Report.Execute', 'no error');
        Observer.Expect('Report.Execute ran', 'Yes');
        Observer.Expect('Report.Execute ran with Some Filter', '');
        Observer.Expect('Report.Execute ran with Flag', 'No');
        Observer.Expect('Report.Execute ran with the Code filter', '');
        Observer.Expect('rows', '1');
        Observer.Expect('handler calls', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure VarExecute_WithRow_RunsWithSavedValues()
    var
        Observer: Codeunit "Probe Observer";
    begin
        SaveThroughVariable('OBV-EXV');
        StartRead(Mode::ReadOk);
        if TryExecuteVariable() then
            Observer.Observe('var Execute', 'no error')
        else
            Observer.ObserveError('var Execute');
        ObserveRun(Observer, 'var Execute');
        Observer.Observe('rows', Format(RowCount()));
        Observer.Observe('handler calls', Format(HandlerCalls));
        Observer.Expect('var Execute', 'no error');
        Observer.Expect('var Execute ran', 'Yes');
        Observer.Expect('var Execute ran with Some Filter', 'OBV-EXV');
        Observer.Expect('var Execute ran with Flag', 'Yes');
        Observer.Expect('var Execute ran with the Code filter', 'OBVF');
        Observer.Expect('rows', '1');
        Observer.Expect('handler calls', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure VarExecute_DeleteRows_RunsBlank()
    var
        Observer: Codeunit "Probe Observer";
    begin
        SaveThroughVariable('OBV-EXD');
        ClearRows();
        StartRead(Mode::ReadOk);
        if TryExecuteVariable() then
            Observer.Observe('var Execute', 'no error')
        else
            Observer.ObserveError('var Execute');
        ObserveRun(Observer, 'var Execute');
        Observer.Observe('rows', Format(RowCount()));
        Observer.Observe('handler calls', Format(HandlerCalls));
        Observer.Expect('var Execute', 'no error');
        Observer.Expect('var Execute ran', 'Yes');
        Observer.Expect('var Execute ran with Some Filter', '');
        Observer.Expect('var Execute ran with Flag', 'No');
        Observer.Expect('var Execute ran with the Code filter', '');
        Observer.Expect('rows', '0');
        Observer.Expect('handler calls', '1');
        Observer.Verify();
    end;

    // RunRequestPage OK on an existing row, the handler sets new values.
    [Test]
    [HandlerFunctions('Handler')]
    procedure VarRunRequestPage_WithRow_OkKeepsTheOldRow()
    var
        Observer: Codeunit "Probe Observer";
        Rep: Report "OBV Saved Var";
        Rep2: Report "OBV Saved Var";
        Params: Text;
        Data: Text;
    begin
        SaveThroughVariable('OBV-RRPO');
        SetTxt := 'OBV-RRPN';
        Mode := Mode::Set;
        Log.Reset();
        Commit();
        Params := Rep.RunRequestPage();
        Data := OptionDataText();
        Observer.Observe('parameters hold the new value', Format(Params.Contains('OBV-RRPN')));
        Observer.Observe('var RunRequestPage ran', Format(Log.GetRan()));
        Observer.Observe('rows after its OK', Format(RowCount()));
        Observer.Observe('Option Data holds the old value', Format(Data.Contains('OBV-RRPO')));
        Observer.Observe('Option Data holds the new value', Format(Data.Contains('OBV-RRPN')));
        StartRead(Mode::Read);
        Rep2.RunModal();
        ObserveShown(Observer, 'next var run');
        Observer.Expect('parameters hold the new value', 'Yes');
        Observer.Expect('var RunRequestPage ran', 'No');
        Observer.Expect('rows after its OK', '1');
        Observer.Expect('Option Data holds the old value', 'Yes');
        Observer.Expect('Option Data holds the new value', 'No');
        Observer.Expect('next var run shows Some Filter', 'OBV-RRPO');
        Observer.Expect('next var run shows Flag', 'Yes');
        Observer.Expect('next var run shows Ext Note', 'OBV-RRPO-EXT');
        Observer.Expect('next var run shows the Code filter', 'OBVF');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure StaticRunRequestPage_WithRow_OkKeepsTheOldRow()
    var
        Observer: Codeunit "Probe Observer";
        Rep2: Report "OBV Saved Var";
        Params: Text;
        Data: Text;
    begin
        SaveThroughVariable('OBV-SRPO');
        SetTxt := 'OBV-SRPN';
        Mode := Mode::Set;
        Log.Reset();
        Commit();
        Params := Report.RunRequestPage(Report::"OBV Saved Var");
        Data := OptionDataText();
        Observer.Observe('parameters hold the new value', Format(Params.Contains('OBV-SRPN')));
        Observer.Observe('Report.RunRequestPage ran', Format(Log.GetRan()));
        Observer.Observe('rows after its OK', Format(RowCount()));
        Observer.Observe('Option Data holds the old value', Format(Data.Contains('OBV-SRPO')));
        Observer.Observe('Option Data holds the new value', Format(Data.Contains('OBV-SRPN')));
        StartRead(Mode::Read);
        Rep2.RunModal();
        ObserveShown(Observer, 'next var run');
        Observer.Expect('parameters hold the new value', 'Yes');
        Observer.Expect('Report.RunRequestPage ran', 'No');
        Observer.Expect('rows after its OK', '1');
        Observer.Expect('Option Data holds the old value', 'Yes');
        Observer.Expect('Option Data holds the new value', 'No');
        Observer.Expect('next var run shows Some Filter', 'OBV-SRPO');
        Observer.Expect('next var run shows Flag', 'Yes');
        Observer.Expect('next var run shows Ext Note', 'OBV-SRPO-EXT');
        Observer.Expect('next var run shows the Code filter', 'OBVF');
        Observer.Verify();
    end;

    // Rollback: the saving run inside asserterror, followed by Error.
    [Test]
    [HandlerFunctions('Handler')]
    procedure VarRunModal_OkInsideAsserterrorThenError_RowSurvivesTheRollback()
    var
        Observer: Codeunit "Probe Observer";
        Rep: Report "OBV Saved Var";
        Rep2: Report "OBV Saved Var";
        Row: Record "OBV Row";
    begin
        Prepare('OBV-RBV');
        Commit();
        asserterror begin
            Rep.UseRequestPage(true);
            Rep.RunModal();
            Row.Code := 'OBV-CTRL';
            Row.Insert();
            Error('OBV rollback');
        end;
        Observer.ObserveError('the error');
        Observer.Observe('own row written in the same block is kept', Format(Row.Get('OBV-CTRL')));
        ObserveRun(Observer, 'the saving run');
        ObserveRow(Observer, 'after the rollback', 'OBV-RBV');
        StartRead(Mode::ReadOk);
        Rep2.UseRequestPage(true);
        Rep2.RunModal();
        ObserveShown(Observer, 'next var run');
        ObserveRun(Observer, 'next var run');
        Observer.Expect('the error|text', 'OBV rollback');
        Observer.Expect('the error|code', 'Dialog');
        Observer.Expect('own row written in the same block is kept', 'No');
        Observer.Expect('the saving run ran', 'Yes');
        Observer.Expect('the saving run ran with Some Filter', 'OBV-RBV');
        Observer.Expect('the saving run ran with Flag', 'Yes');
        Observer.Expect('the saving run ran with the Code filter', 'OBVF');
        Observer.Expect('after the rollback rows', '1');
        Observer.Expect('after the rollback Option Data holds Some Filter', 'Yes');
        Observer.Expect('after the rollback Option Data holds Ext Note', 'Yes');
        Observer.Expect('after the rollback Option Data holds the Code filter', 'Yes');
        Observer.Expect('next var run shows Some Filter', 'OBV-RBV');
        Observer.Expect('next var run shows Flag', 'Yes');
        Observer.Expect('next var run shows Ext Note', 'OBV-RBV-EXT');
        Observer.Expect('next var run shows the Code filter', 'OBVF');
        Observer.Expect('next var run ran', 'Yes');
        Observer.Expect('next var run ran with Some Filter', 'OBV-RBV');
        Observer.Expect('next var run ran with Flag', 'Yes');
        Observer.Expect('next var run ran with the Code filter', 'OBVF');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure StaticRunModal_OkInsideAsserterrorThenError_RowSurvivesTheRollback()
    var
        Observer: Codeunit "Probe Observer";
        Rep2: Report "OBV Saved Var";
        Row: Record "OBV Row";
    begin
        Prepare('OBV-RBS');
        Commit();
        asserterror begin
            Report.RunModal(Report::"OBV Saved Var");
            Row.Code := 'OBV-CTRL';
            Row.Insert();
            Error('OBV rollback');
        end;
        Observer.ObserveError('the error');
        Observer.Observe('own row written in the same block is kept', Format(Row.Get('OBV-CTRL')));
        ObserveRun(Observer, 'the saving run');
        ObserveRow(Observer, 'after the rollback', 'OBV-RBS');
        StartRead(Mode::ReadOk);
        Rep2.UseRequestPage(true);
        Rep2.RunModal();
        ObserveShown(Observer, 'next var run');
        ObserveRun(Observer, 'next var run');
        Observer.Expect('the error|text', 'OBV rollback');
        Observer.Expect('the error|code', 'Dialog');
        Observer.Expect('own row written in the same block is kept', 'No');
        Observer.Expect('the saving run ran', 'Yes');
        Observer.Expect('the saving run ran with Some Filter', 'OBV-RBS');
        Observer.Expect('the saving run ran with Flag', 'Yes');
        Observer.Expect('the saving run ran with the Code filter', 'OBVF');
        Observer.Expect('after the rollback rows', '1');
        Observer.Expect('after the rollback Option Data holds Some Filter', 'Yes');
        Observer.Expect('after the rollback Option Data holds Ext Note', 'Yes');
        Observer.Expect('after the rollback Option Data holds the Code filter', 'Yes');
        Observer.Expect('next var run shows Some Filter', 'OBV-RBS');
        Observer.Expect('next var run shows Flag', 'Yes');
        Observer.Expect('next var run shows Ext Note', 'OBV-RBS-EXT');
        Observer.Expect('next var run shows the Code filter', 'OBVF');
        Observer.Expect('next var run ran', 'Yes');
        Observer.Expect('next var run ran with Some Filter', 'OBV-RBS');
        Observer.Expect('next var run ran with Flag', 'Yes');
        Observer.Expect('next var run ran with the Code filter', 'OBVF');
        Observer.Verify();
    end;

    // No Commit after the saving run: a new variable run in the same transaction.
    [Test]
    [HandlerFunctions('Handler')]
    procedure VarRunModal_NoCommit_NextVarRunShowsTheValues()
    var
        Observer: Codeunit "Probe Observer";
        Rep: Report "OBV Saved Var";
        Rep2: Report "OBV Saved Var";
    begin
        Prepare('OBV-NC');
        Commit();
        Rep.UseRequestPage(true);
        Rep.RunModal();
        ObserveRow(Observer, 'after OK', 'OBV-NC');
        ResetSeen(Mode::ReadOk);
        Rep2.UseRequestPage(true);
        Rep2.RunModal();
        ObserveShown(Observer, 'next var run');
        ObserveRun(Observer, 'next var run');
        Observer.Expect('after OK rows', '1');
        Observer.Expect('after OK Option Data holds Some Filter', 'Yes');
        Observer.Expect('after OK Option Data holds Ext Note', 'Yes');
        Observer.Expect('after OK Option Data holds the Code filter', 'Yes');
        Observer.Expect('next var run shows Some Filter', 'OBV-NC');
        Observer.Expect('next var run shows Flag', 'Yes');
        Observer.Expect('next var run shows Ext Note', 'OBV-NC-EXT');
        Observer.Expect('next var run shows the Code filter', 'OBVF');
        Observer.Expect('next var run ran', 'Yes');
        Observer.Expect('next var run ran with Some Filter', 'OBV-NC');
        Observer.Expect('next var run ran with Flag', 'Yes');
        Observer.Expect('next var run ran with the Code filter', 'OBVF');
        Observer.Verify();
    end;

    // No Commit after the saving run, then the transaction is rolled back outside the run.
    [Test]
    [HandlerFunctions('Handler')]
    procedure VarRunModal_NoCommitThenError_RowSurvivesTheRollback()
    var
        Observer: Codeunit "Probe Observer";
        Rep: Report "OBV Saved Var";
        Rep2: Report "OBV Saved Var";
        Row: Record "OBV Row";
    begin
        Prepare('OBV-NCR');
        Commit();
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Row.Code := 'OBV-CTRL';
        Row.Insert();
        Observer.Observe('rows before the rollback', Format(RowCount()));
        asserterror Error('OBV rollback');
        Observer.ObserveError('the error');
        Observer.Observe('own row written after the run is kept', Format(Row.Get('OBV-CTRL')));
        ObserveRow(Observer, 'after the rollback', 'OBV-NCR');
        StartRead(Mode::ReadOk);
        Rep2.UseRequestPage(true);
        Rep2.RunModal();
        ObserveShown(Observer, 'next var run');
        ObserveRun(Observer, 'next var run');
        Observer.Expect('rows before the rollback', '1');
        Observer.Expect('the error|text', 'OBV rollback');
        Observer.Expect('the error|code', 'Dialog');
        Observer.Expect('own row written after the run is kept', 'No');
        Observer.Expect('after the rollback rows', '1');
        Observer.Expect('after the rollback Option Data holds Some Filter', 'Yes');
        Observer.Expect('after the rollback Option Data holds Ext Note', 'Yes');
        Observer.Expect('after the rollback Option Data holds the Code filter', 'Yes');
        Observer.Expect('next var run shows Some Filter', 'OBV-NCR');
        Observer.Expect('next var run shows Flag', 'Yes');
        Observer.Expect('next var run shows Ext Note', 'OBV-NCR-EXT');
        Observer.Expect('next var run shows the Code filter', 'OBVF');
        Observer.Expect('next var run ran', 'Yes');
        Observer.Expect('next var run ran with Some Filter', 'OBV-NCR');
        Observer.Expect('next var run ran with Flag', 'Yes');
        Observer.Expect('next var run ran with the Code filter', 'OBVF');
        Observer.Verify();
    end;

    // The report of al-runner issue 8815 (no extension, no filter fields) through a report variable.
    [Test]
    [HandlerFunctions('PlainHandler')]
    procedure PlainReport_VarRunModal_DeleteRows_NextVarRunShowsBlank()
    var
        Observer: Codeunit "Probe Observer";
        Rep: Report "OBV Saved Plain";
        Rep2: Report "OBV Saved Plain";
    begin
        ClearPlainRows();
        Log.Reset();
        HandlerCalls := 0;
        Mode := Mode::Set;
        SetTxt := 'ABC';
        Commit();
        Rep.UseRequestPage(true);
        Rep.RunModal();
        ObserveRun(Observer, 'the saving run');
        Observer.Observe('rows after OK', Format(PlainRowCount()));
        ClearPlainRows();
        StartRead(Mode::ReadOk);
        Rep2.UseRequestPage(true);
        Rep2.RunModal();
        Observer.Observe('next var run shows Some Filter', SeenTxt);
        Observer.Observe('next var run shows Flag', SeenFlag);
        ObserveRun(Observer, 'next var run');
        Observer.Expect('the saving run ran', 'Yes');
        Observer.Expect('the saving run ran with Some Filter', 'ABC');
        Observer.Expect('the saving run ran with Flag', 'Yes');
        Observer.Expect('the saving run ran with the Code filter', '');
        Observer.Expect('rows after OK', '1');
        Observer.Expect('next var run shows Some Filter', '');
        Observer.Expect('next var run shows Flag', 'No');
        Observer.Expect('next var run ran', 'Yes');
        Observer.Expect('next var run ran with Some Filter', '');
        Observer.Expect('next var run ran with Flag', 'No');
        Observer.Expect('next var run ran with the Code filter', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainHandler')]
    procedure PlainReport_VarRunModal_NoDelete_NextVarRunShowsTheValues()
    var
        Observer: Codeunit "Probe Observer";
        Rep: Report "OBV Saved Plain";
        Rep2: Report "OBV Saved Plain";
    begin
        ClearPlainRows();
        Log.Reset();
        HandlerCalls := 0;
        Mode := Mode::Set;
        SetTxt := 'ABC';
        Commit();
        Rep.UseRequestPage(true);
        Rep.RunModal();
        StartRead(Mode::ReadOk);
        Rep2.UseRequestPage(true);
        Rep2.RunModal();
        Observer.Observe('next var run shows Some Filter', SeenTxt);
        Observer.Observe('next var run shows Flag', SeenFlag);
        ObserveRun(Observer, 'next var run');
        Observer.Expect('next var run shows Some Filter', 'ABC');
        Observer.Expect('next var run shows Flag', 'Yes');
        Observer.Expect('next var run ran', 'Yes');
        Observer.Expect('next var run ran with Some Filter', 'ABC');
        Observer.Expect('next var run ran with Flag', 'Yes');
        Observer.Expect('next var run ran with the Code filter', '');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure Handler(var RequestPage: TestRequestPage "OBV Saved Var")
    begin
        HandlerCalls += 1;
        case Mode of
            Mode::Set, Mode::SetCancel:
                begin
                    RequestPage.SomeFilter.SetValue(SetTxt);
                    RequestPage.Flag.SetValue(true);
                    RequestPage.ExtNote.SetValue(SetTxt + '-EXT');
                    RequestPage.ObvRow.SetFilter(Code, 'OBVF');
                    if Mode = Mode::Set then
                        RequestPage.OK().Invoke()
                    else
                        RequestPage.Cancel().Invoke();
                end;
            Mode::Read, Mode::ReadOk:
                begin
                    SeenTxt := RequestPage.SomeFilter.Value();
                    SeenFlag := RequestPage.Flag.Value();
                    SeenExt := RequestPage.ExtNote.Value();
                    SeenFilter := RequestPage.ObvRow.GetFilter(Code);
                    if Mode = Mode::ReadOk then
                        RequestPage.OK().Invoke()
                    else
                        RequestPage.Cancel().Invoke();
                end;
        end;
    end;

    [RequestPageHandler]
    procedure PlainHandler(var RequestPage: TestRequestPage "OBV Saved Plain")
    begin
        HandlerCalls += 1;
        case Mode of
            Mode::Set:
                begin
                    RequestPage."Some Filter".SetValue(SetTxt);
                    RequestPage.Flag.SetValue(true);
                    RequestPage.OK().Invoke();
                end;
            Mode::Read, Mode::ReadOk:
                begin
                    SeenTxt := RequestPage."Some Filter".Value();
                    SeenFlag := RequestPage.Flag.Value();
                    if Mode = Mode::ReadOk then
                        RequestPage.OK().Invoke()
                    else
                        RequestPage.Cancel().Invoke();
                end;
        end;
    end;
}
