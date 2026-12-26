// A SaveValues report: a report variable used before its run keeps the data item filter stored then, after a later store and
// after a DeleteAll of the Object Options rows. An unfiltered record, SetTableView or RecordRef given by the caller wins over the
// stored filter. "RPT SVS Kept Proc" is processing only, "RPT SVS Kept Data" has a dataset.
// Fixtures used: the objects of this file, Probe Observer (codeunit 69160).
codeunit 88170 "RPT SVS Kept Log"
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

report 88171 "RPT SVS Kept Proc"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number);
            RequestFilterFields = Number;
            trigger OnPreDataItem()
            begin
                Log.Add('filter ' + GetFilter(Number));
                if GetFilter(Number) = '' then
                    SetRange(Number, 1, 5);
            end;
            trigger OnAfterGetRecord()
            begin
                Log.Add('row ' + Format(Number));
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
                field(Qty; Qty) { ApplicationArea = All; }
            }
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('own ' + Format(Qty));
    end;

    var
        Log: Codeunit "RPT SVS Kept Log";
        Qty: Integer;

    procedure GetQty(): Integer
    begin
        exit(Qty);
    end;
}

codeunit 88175 "RPT SVS Kept Data Log"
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

report 88172 "RPT SVS Kept Data"
{
    DefaultLayout = RDLC;
    UsageCategory = None;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number);
            RequestFilterFields = Number;
            column(RowNo; Number) { }
            trigger OnPreDataItem()
            begin
                Log.Add('filter ' + GetFilter(Number));
                if GetFilter(Number) = '' then
                    SetRange(Number, 1, 5);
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
                field(Qty; Qty) { ApplicationArea = All; }
            }
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('own ' + Format(Qty));
    end;

    var
        Log: Codeunit "RPT SVS Kept Data Log";
        Qty: Integer;

    procedure GetQty(): Integer
    begin
        exit(Qty);
    end;
}

codeunit 88173 "RPT SVS Kept Filter Tests"
{
    // local object: each test commits its store, so that the next run reads it.
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Obs: Codeunit "Probe Observer";
        Log: Codeunit "RPT SVS Kept Log";
        Mode: Option Store23,Store45,Read;

    local procedure Store(NewMode: Option Store23,Store45,Read)
    begin
        Commit();
        Mode := NewMode;
        Report.RunModal(Report::"RPT SVS Kept Proc");
        Commit();
        Mode := Mode::Read;
        Log.Take();
    end;

    local procedure DeleteRows()
    var
        ObjectOptions: Record "Object Options";
    begin
        ObjectOptions.SetRange("Object Type", ObjectOptions."Object Type"::Report);
        ObjectOptions.SetRange("Object ID", Report::"RPT SVS Kept Proc");
        ObjectOptions.DeleteAll();
        Commit();
    end;

    local procedure Same(Expected: Text)
    begin
        Obs.Observe('log', Log.Take());
        Obs.Expect('log', Expected);
        Obs.Verify();
    end;

    [RequestPageHandler]
    procedure Handler(var RP: TestRequestPage "RPT SVS Kept Proc")
    begin
        case Mode of
            Mode::Store23:
                begin
                    RP.Row.SetFilter(Number, '2..3');
                    RP.Qty.SetValue(7);
                end;
            Mode::Store45:
                begin
                    RP.Row.SetFilter(Number, '4..5');
                    RP.Qty.SetValue(9);
                end;
            Mode::Read:
                Log.Add('page ' + RP.Row.GetFilter(Number) + ' / ' + Format(RP.Qty.Value()));
        end;
        RP.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure UseOff_Store45_Page()
    var
        Rep: Report "RPT SVS Kept Proc";
    begin
        Store(Mode::Store23);
        Rep.UseRequestPage(false);
        Store(Mode::Store45);
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Same('page 2..3 / 7;own 7;filter 2..3;row 2;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure UseOff_Store45_NoPage()
    var
        Rep: Report "RPT SVS Kept Proc";
    begin
        Store(Mode::Store23);
        Rep.UseRequestPage(false);
        Store(Mode::Store45);
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Same('own 7;filter 2..3;row 2;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure UseOff_Store45_Execute()
    var
        Rep: Report "RPT SVS Kept Proc";
    begin
        Store(Mode::Store23);
        Rep.UseRequestPage(false);
        Store(Mode::Store45);
        Rep.Execute('');
        Same('own 7;filter 2..3;row 2;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure UseOff_DeleteAll_Page()
    var
        Rep: Report "RPT SVS Kept Proc";
    begin
        Store(Mode::Store23);
        Rep.UseRequestPage(false);
        DeleteRows();
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Same('page 2..3 / 7;own 7;filter 2..3;row 2;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure UseOff_DeleteAll_NoPage()
    var
        Rep: Report "RPT SVS Kept Proc";
    begin
        Store(Mode::Store23);
        Rep.UseRequestPage(false);
        DeleteRows();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Same('own 7;filter 2..3;row 2;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure UseOff_DeleteAll_Execute()
    var
        Rep: Report "RPT SVS Kept Proc";
    begin
        Store(Mode::Store23);
        Rep.UseRequestPage(false);
        DeleteRows();
        Rep.Execute('');
        Same('own 7;filter 2..3;row 2;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Getter_Store45_Page()
    var
        Rep: Report "RPT SVS Kept Proc";
    begin
        Store(Mode::Store23);
        Rep.GetQty();
        Store(Mode::Store45);
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Same('page 2..3 / 7;own 7;filter 2..3;row 2;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Getter_Store45_NoPage()
    var
        Rep: Report "RPT SVS Kept Proc";
    begin
        Store(Mode::Store23);
        Rep.GetQty();
        Store(Mode::Store45);
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Same('own 7;filter 2..3;row 2;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Getter_Store45_Execute()
    var
        Rep: Report "RPT SVS Kept Proc";
    begin
        Store(Mode::Store23);
        Rep.GetQty();
        Store(Mode::Store45);
        Rep.Execute('');
        Same('own 7;filter 2..3;row 2;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Getter_DeleteAll_Page()
    var
        Rep: Report "RPT SVS Kept Proc";
    begin
        Store(Mode::Store23);
        Rep.GetQty();
        DeleteRows();
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Same('page 2..3 / 7;own 7;filter 2..3;row 2;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Getter_DeleteAll_NoPage()
    var
        Rep: Report "RPT SVS Kept Proc";
    begin
        Store(Mode::Store23);
        Rep.GetQty();
        DeleteRows();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Same('own 7;filter 2..3;row 2;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Getter_DeleteAll_Execute()
    var
        Rep: Report "RPT SVS Kept Proc";
    begin
        Store(Mode::Store23);
        Rep.GetQty();
        DeleteRows();
        Rep.Execute('');
        Same('own 7;filter 2..3;row 2;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Static_RunModal_NoRecord()
    var
        Rep: Report "RPT SVS Kept Proc";
    begin
        Store(Mode::Store23);
        Report.RunModal(Report::"RPT SVS Kept Proc", false, false);
        Same('own 7;filter 2..3;row 2;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Static_RunModal_UnfilteredRecord()
    var
        Rep: Report "RPT SVS Kept Proc";
        Row: Record Integer;
    begin
        Store(Mode::Store23);
        Report.RunModal(Report::"RPT SVS Kept Proc", false, false, Row);
        Same('own 7;filter ;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Static_Run_UnfilteredRecord()
    var
        Rep: Report "RPT SVS Kept Proc";
        Row: Record Integer;
    begin
        Store(Mode::Store23);
        Report.Run(Report::"RPT SVS Kept Proc", false, false, Row);
        Same('own 7;filter ;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Var_SetTableViewUnfiltered_RunModal()
    var
        Rep: Report "RPT SVS Kept Proc";
        Row: Record Integer;
    begin
        Store(Mode::Store23);
        Rep.SetTableView(Row);
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Same('own 7;filter ;row 1;row 2;row 3;row 4;row 5;');
    end;
}

codeunit 88174 "RPT SVS Kept Data Tests"
{
    // local object: each test commits its store, so that the next run reads it.
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Obs: Codeunit "Probe Observer";
        Log: Codeunit "RPT SVS Kept Data Log";
        Mode: Option Store23,Store45,Read;

    local procedure Store(NewMode: Option Store23,Store45,Read)
    begin
        Commit();
        Mode := NewMode;
        Report.RunModal(Report::"RPT SVS Kept Data");
        Commit();
        Mode := Mode::Read;
        Log.Take();
    end;

    local procedure DeleteRows()
    var
        ObjectOptions: Record "Object Options";
    begin
        ObjectOptions.SetRange("Object Type", ObjectOptions."Object Type"::Report);
        ObjectOptions.SetRange("Object ID", Report::"RPT SVS Kept Data");
        ObjectOptions.DeleteAll();
        Commit();
    end;

    local procedure Same(Expected: Text)
    begin
        Obs.Observe('log', Log.Take());
        Obs.Expect('log', Expected);
        Obs.Verify();
    end;

    [RequestPageHandler]
    procedure Handler(var RP: TestRequestPage "RPT SVS Kept Data")
    begin
        case Mode of
            Mode::Store23:
                begin
                    RP.Row.SetFilter(Number, '2..3');
                    RP.Qty.SetValue(7);
                end;
            Mode::Store45:
                begin
                    RP.Row.SetFilter(Number, '4..5');
                    RP.Qty.SetValue(9);
                end;
            Mode::Read:
                Log.Add('page ' + RP.Row.GetFilter(Number) + ' / ' + Format(RP.Qty.Value()));
        end;
        RP.SaveAsXml('svsp.xml', 'svsd.xml');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure UseOff_Store45_Page()
    var
        Rep: Report "RPT SVS Kept Data";
    begin
        Store(Mode::Store23);
        Rep.UseRequestPage(false);
        Store(Mode::Store45);
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Same('page 2..3 / 7;own 7;filter 2..3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure UseOff_Store45_SaveAs()
    var
        Rep: Report "RPT SVS Kept Data";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        Store(Mode::Store23);
        Rep.UseRequestPage(false);
        Store(Mode::Store45);
        TempBlob.CreateOutStream(Output);
        if Rep.SaveAs('', ReportFormat::Xml, Output) then;
        Same('own 7;filter 2..3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure UseOff_DeleteAll_Page()
    var
        Rep: Report "RPT SVS Kept Data";
    begin
        Store(Mode::Store23);
        Rep.UseRequestPage(false);
        DeleteRows();
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Same('page 2..3 / 7;own 7;filter 2..3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure UseOff_DeleteAll_SaveAs()
    var
        Rep: Report "RPT SVS Kept Data";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        Store(Mode::Store23);
        Rep.UseRequestPage(false);
        DeleteRows();
        TempBlob.CreateOutStream(Output);
        if Rep.SaveAs('', ReportFormat::Xml, Output) then;
        Same('own 7;filter 2..3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Getter_Store45_Page()
    var
        Rep: Report "RPT SVS Kept Data";
    begin
        Store(Mode::Store23);
        Rep.GetQty();
        Store(Mode::Store45);
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Same('page 2..3 / 7;own 7;filter 2..3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Getter_Store45_SaveAs()
    var
        Rep: Report "RPT SVS Kept Data";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        Store(Mode::Store23);
        Rep.GetQty();
        Store(Mode::Store45);
        TempBlob.CreateOutStream(Output);
        if Rep.SaveAs('', ReportFormat::Xml, Output) then;
        Same('own 7;filter 2..3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Getter_DeleteAll_Page()
    var
        Rep: Report "RPT SVS Kept Data";
    begin
        Store(Mode::Store23);
        Rep.GetQty();
        DeleteRows();
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Same('page 2..3 / 7;own 7;filter 2..3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Getter_DeleteAll_SaveAs()
    var
        Rep: Report "RPT SVS Kept Data";
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        Store(Mode::Store23);
        Rep.GetQty();
        DeleteRows();
        TempBlob.CreateOutStream(Output);
        if Rep.SaveAs('', ReportFormat::Xml, Output) then;
        Same('own 7;filter 2..3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Var_SaveAs_UnfilteredRecordRef()
    var
        Rep: Report "RPT SVS Kept Data";
        Row: Record Integer;
        RecRef: RecordRef;
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        Store(Mode::Store23);
        RecRef.GetTable(Row);
        TempBlob.CreateOutStream(Output);
        if Rep.SaveAs('', ReportFormat::Xml, Output, RecRef) then;
        Same('own 7;filter ;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Static_SaveAs_UnfilteredRecordRef()
    var
        Row: Record Integer;
        RecRef: RecordRef;
        TempBlob: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        Store(Mode::Store23);
        RecRef.GetTable(Row);
        TempBlob.CreateOutStream(Output);
        if Report.SaveAs(Report::"RPT SVS Kept Data", '', ReportFormat::Xml, Output, RecRef) then;
        Same('own 0;filter ;');
    end;
}
