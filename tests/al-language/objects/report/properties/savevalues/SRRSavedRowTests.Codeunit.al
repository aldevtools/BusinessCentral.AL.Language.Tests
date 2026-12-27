// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-savevalues-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); self-contained table 69389, enum 69389, reports 69389..69396, report extensions
//                69389 and 69390, log codeunit 69390; the platform table "Object Options" (rows of these reports only; every test
//                deletes them first and commits)
// local object: the reports and extensions are under test (which save of their request page writes the row), the log codeunit
//               records what a run saw; the tests commit, so no shared fixture fits
// Probe: a standalone app on local BC 28.5 (BC on Linux, the CI setup); every literal below is what it produced there. Other builds
//        are checked by the corpus CI matrix. Asked by al-runner issue 8815.
// Facts (request page with SaveValues):
//  - OK writes one "Object Options" row for every field type, for a page with record filters only, for an untouched page, after
//    SetTableView or a procedure call on the variable, for Report.RunModal(id, ..., record), and with a report extension.
//  - The row stands before the report runs: its triggers see it, and it stays when the report then fails.
//  - SaveAsXml and SaveAsPdf of the request page write the row too.
//  - An extension that only adds request page fields has them stored and shown again, whatever their type.
//  - A handler that invokes no action writes no row, and neither does Report.Execute(id, parameters).
//  - A save over a standing row keeps its SystemId and its other columns, also those of a row AL wrote.
// BC versions: 27.5, 28.5, 29.0

table 69389 "SRR Row"
{
    fields
    {
        field(1; Code; Code[20]) { }
    }
    keys
    {
        key(PK; Code) { Clustered = true; }
    }
}

enum 69389 "SRR Choice"
{
    Extensible = false;

    value(0; Zero) { }
    value(1; One) { }
    value(2; Two) { }
}

codeunit 69390 "SRR Log"
{
    SingleInstance = true;

    var
        Seen: Text;

    procedure Reset()
    begin
        Seen := '';
    end;

    procedure Add(NewText: Text)
    begin
        Seen += NewText;
    end;

    procedure Get(): Text
    begin
        exit(Seen);
    end;
}

report 69389 "SRR Typed"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(Row; "SRR Row")
        {
            RequestFilterFields = Code;
        }
    }

    requestpage
    {
        SaveValues = true;
        layout
        {
            area(Content)
            {
                field(Txt; Txt) { ApplicationArea = All; }
                field(Cod; Cod) { ApplicationArea = All; }
                field(Int; Int) { ApplicationArea = All; }
                field(Dec; Dec) { ApplicationArea = All; }
                field(Boo; Boo) { ApplicationArea = All; }
                field(Dat; Dat) { ApplicationArea = All; }
                field(Tim; Tim) { ApplicationArea = All; }
                field(Dtm; Dtm) { ApplicationArea = All; }
                field(Dur; Dur) { ApplicationArea = All; }
                field(Opt; Opt) { ApplicationArea = All; }
                field(Enm; Enm) { ApplicationArea = All; }
                field(Gui; Gui) { ApplicationArea = All; }
                field(Big; Big) { ApplicationArea = All; }
                field(Dfm; Dfm) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "SRR Log";
        ObjectOptions: Record "Object Options";
        Txt: Text;
        Cod: Code[10];
        Int: Integer;
        Dec: Decimal;
        Boo: Boolean;
        Dat: Date;
        Tim: Time;
        Dtm: DateTime;
        Dur: Duration;
        Opt: Option Zero,One,Two;
        Enm: Enum "SRR Choice";
        Gui: Guid;
        Big: BigInteger;
        Dfm: DateFormula;

    procedure Touch()
    begin
    end;

    trigger OnPreReport()
    begin
        ObjectOptions.SetRange("Object Type", ObjectOptions."Object Type"::Report);
        ObjectOptions.SetRange("Object ID", 69389);
        Log.Add('rows=' + Format(ObjectOptions.Count()));
    end;
}

report 69390 "SRR Plain"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(Row; "SRR Row")
        {
            RequestFilterFields = Code;
        }
    }

    requestpage
    {
        SaveValues = true;
        layout
        {
            area(Content)
            {
                field(Txt; Txt) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "SRR Log";
        ObjectOptions: Record "Object Options";
        Txt: Text;

    procedure Touch()
    begin
    end;

    trigger OnPreReport()
    begin
        ObjectOptions.SetRange("Object Type", ObjectOptions."Object Type"::Report);
        ObjectOptions.SetRange("Object ID", 69390);
        Log.Add('rows=' + Format(ObjectOptions.Count()));
    end;
}

report 69391 "SRR Filter Only"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(Row; "SRR Row")
        {
            RequestFilterFields = Code;
        }
    }

    requestpage
    {
        SaveValues = true;
    }

    var
        Log: Codeunit "SRR Log";
        ObjectOptions: Record "Object Options";

    procedure Touch()
    begin
    end;

    trigger OnPreReport()
    begin
        ObjectOptions.SetRange("Object Type", ObjectOptions."Object Type"::Report);
        ObjectOptions.SetRange("Object ID", 69391);
        Log.Add('rows=' + Format(ObjectOptions.Count()));
    end;
}

report 69392 "SRR Failing"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(Row; "SRR Row")
        {
            RequestFilterFields = Code;
        }
    }

    requestpage
    {
        SaveValues = true;
        layout
        {
            area(Content)
            {
                field(Txt; Txt) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "SRR Log";
        ObjectOptions: Record "Object Options";
        Txt: Text;

    procedure Touch()
    begin
    end;

    trigger OnPreReport()
    begin
        ObjectOptions.SetRange("Object Type", ObjectOptions."Object Type"::Report);
        ObjectOptions.SetRange("Object ID", 69392);
        Log.Add('rows=' + Format(ObjectOptions.Count()));
        Error('SRR failed');
    end;
}

report 69393 "SRR Deleting"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(Row; "SRR Row")
        {
            RequestFilterFields = Code;
        }
    }

    requestpage
    {
        SaveValues = true;
        layout
        {
            area(Content)
            {
                field(Txt; Txt) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "SRR Log";
        ObjectOptions: Record "Object Options";
        Txt: Text;

    procedure Touch()
    begin
    end;

    trigger OnPreReport()
    begin
        ObjectOptions.SetRange("Object Type", ObjectOptions."Object Type"::Report);
        ObjectOptions.SetRange("Object ID", 69393);
        Log.Add('rows=' + Format(ObjectOptions.Count()));
        ObjectOptions.DeleteAll();
    end;
}

report 69394 "SRR Extended"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(Row; "SRR Row")
        {
            RequestFilterFields = Code;
        }
    }

    requestpage
    {
        SaveValues = true;
        layout
        {
            area(Content)
            {
                field(Txt; Txt) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "SRR Log";
        ObjectOptions: Record "Object Options";
        Txt: Text;

    procedure Touch()
    begin
    end;

    trigger OnPreReport()
    begin
        ObjectOptions.SetRange("Object Type", ObjectOptions."Object Type"::Report);
        ObjectOptions.SetRange("Object ID", 69394);
        Log.Add('rows=' + Format(ObjectOptions.Count()));
    end;
}

report 69395 "SRR Layout"
{
    DefaultLayout = RDLC;
    RDLCLayout = './objects/report/properties/savevalues/SRRLayout.rdlc';
    UsageCategory = None;

    dataset
    {
        dataitem(Row; "SRR Row")
        {
            RequestFilterFields = Code;

            column(Code; Code) { }
        }
    }

    requestpage
    {
        SaveValues = true;
        layout
        {
            area(Content)
            {
                field(Txt; Txt) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "SRR Log";
        ObjectOptions: Record "Object Options";
        Txt: Text;

    procedure Touch()
    begin
    end;

    trigger OnPreReport()
    begin
        ObjectOptions.SetRange("Object Type", ObjectOptions."Object Type"::Report);
        ObjectOptions.SetRange("Object ID", 69395);
        Log.Add('rows=' + Format(ObjectOptions.Count()));
    end;
}

reportextension 69389 "SRR Extended Ext" extends "SRR Extended"
{
    dataset
    {
        modify(Row)
        {
            trigger OnAfterPreDataItem()
            begin
            end;
        }
    }

    requestpage
    {
        layout
        {
            addlast(Content)
            {
                field(ExtNo; ExtNo) { ApplicationArea = All; }
            }
        }
    }

    var
        ExtNo: Integer;
}

report 69396 "SRR Added Only"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(Row; "SRR Row")
        {
        }
    }

    requestpage
    {
        SaveValues = true;
        layout
        {
            area(Content)
            {
                field(Txt; Txt) { ApplicationArea = All; }
            }
        }
    }

    var
        Txt: Text;
}

reportextension 69390 "SRR Added Only Ext" extends "SRR Added Only"
{
    requestpage
    {
        layout
        {
            addlast(Content)
            {
                field(ExtNo; ExtNo) { ApplicationArea = All; }
                field(ExtFlag; ExtFlag) { ApplicationArea = All; }
                field(ExtAmount; ExtAmount) { ApplicationArea = All; }
                field(ExtDay; ExtDay) { ApplicationArea = All; }
                field(ExtCode; ExtCode) { ApplicationArea = All; }
                field(ExtChoice; ExtChoice) { ApplicationArea = All; }
            }
        }
    }

    var
        ExtNo: Integer;
        ExtFlag: Boolean;
        ExtAmount: Decimal;
        ExtDay: Date;
        ExtCode: Code[10];
        ExtChoice: Option Zero,One,Two;
}

codeunit 69389 "SRR Saved Row Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        // Save: the handler sets the fields and confirms. NoAction: it sets them and returns. Read: it stores what the page shows.
        Mode: Option Save,NoAction,Read;
        Shown: Text;

    local procedure Start(ReportId: Integer)
    var
        Log: Codeunit "SRR Log";
    begin
        ClearRows(ReportId);
        Log.Reset();
    end;

    local procedure ClearRows(ReportId: Integer)
    var
        ObjectOptions: Record "Object Options";
    begin
        ObjectOptions.SetRange("Object Type", ObjectOptions."Object Type"::Report);
        ObjectOptions.SetRange("Object ID", ReportId);
        ObjectOptions.DeleteAll();
        Commit();
    end;

    local procedure RowCount(ReportId: Integer): Integer
    var
        ObjectOptions: Record "Object Options";
    begin
        ObjectOptions.SetRange("Object Type", ObjectOptions."Object Type"::Report);
        ObjectOptions.SetRange("Object ID", ReportId);
        exit(ObjectOptions.Count());
    end;

    local procedure FindRow(ReportId: Integer; var ObjectOptions: Record "Object Options")
    begin
        ObjectOptions.Reset();
        ObjectOptions.SetRange("Object Type", ObjectOptions."Object Type"::Report);
        ObjectOptions.SetRange("Object ID", ReportId);
        ObjectOptions.FindFirst();
    end;

    local procedure Read(ReportId: Integer): Text
    begin
        Mode := Mode::Read;
        Shown := '';
        Commit();
        Report.RunModal(ReportId);
        exit(Shown);
    end;

    [Test]
    [HandlerFunctions('TypedPage')]
    procedure SRR_EveryFieldType_OkWritesRow()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SRR Log";
        ReportVar: Report "SRR Typed";
        OtherVar: Report "SRR Typed";
        SrrRow: Record "SRR Row";
        Parameters: Text;
    begin
        Start(69389);
        Mode := Mode::Save;
        ReportVar.RunModal();
        Commit();
        Observer.Observe('rows after the save', Format(RowCount(69389)));
        Observer.Observe('seen by the run', Log.Get());
        Observer.Observe('next run shows', Read(69389));
        ClearRows(69389);
        Observer.Observe('shows after delete', Read(69389));
        Observer.Expect('rows after the save', '1');
        Observer.Expect('seen by the run', 'rows=1');
        Observer.Expect('next run shows', 'ABC;AB;7;1.50;Yes;1/2/2026;12:30:00 PM;1/2/2026 12:30 PM;1 minute;Two;Two;{12345678-1234-1234-1234-123456789012};5000000000;1M;');
        Observer.Expect('shows after delete', ';;0;0.00;No;;;;;Zero;Zero;{00000000-0000-0000-0000-000000000000};0;;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainPage')]
    procedure SRR_VarRunModal_OkWritesRow()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SRR Log";
        ReportVar: Report "SRR Plain";
        OtherVar: Report "SRR Plain";
        SrrRow: Record "SRR Row";
        Parameters: Text;
    begin
        Start(69390);
        Mode := Mode::Save;
        ReportVar.RunModal();
        Commit();
        Observer.Observe('rows after the save', Format(RowCount(69390)));
        Observer.Observe('seen by the run', Log.Get());
        Observer.Observe('next run shows', Read(69390));
        ClearRows(69390);
        Observer.Observe('shows after delete', Read(69390));
        Observer.Expect('rows after the save', '1');
        Observer.Expect('seen by the run', 'rows=1');
        Observer.Expect('next run shows', 'ABC;F;');
        Observer.Expect('shows after delete', ';;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainPage')]
    procedure SRR_SetTableViewFirst_OkWritesRow()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SRR Log";
        ReportVar: Report "SRR Plain";
        OtherVar: Report "SRR Plain";
        SrrRow: Record "SRR Row";
        Parameters: Text;
    begin
        Start(69390);
        SrrRow.SetRange(Code, 'V');
        Mode := Mode::Save;
        ReportVar.SetTableView(SrrRow);
        ReportVar.RunModal();
        Commit();
        Observer.Observe('rows after the save', Format(RowCount(69390)));
        Observer.Observe('seen by the run', Log.Get());
        Observer.Observe('next run shows', Read(69390));
        ClearRows(69390);
        Observer.Observe('shows after delete', Read(69390));
        Observer.Expect('rows after the save', '1');
        Observer.Expect('seen by the run', 'rows=1');
        Observer.Expect('next run shows', 'ABC;F;');
        Observer.Expect('shows after delete', ';;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainPage')]
    procedure SRR_ProcedureFirst_OkWritesRow()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SRR Log";
        ReportVar: Report "SRR Plain";
        OtherVar: Report "SRR Plain";
        SrrRow: Record "SRR Row";
        Parameters: Text;
    begin
        Start(69390);
        Mode := Mode::Save;
        ReportVar.Touch();
        ReportVar.RunModal();
        Commit();
        Observer.Observe('rows after the save', Format(RowCount(69390)));
        Observer.Observe('seen by the run', Log.Get());
        Observer.Observe('next run shows', Read(69390));
        ClearRows(69390);
        Observer.Observe('shows after delete', Read(69390));
        Observer.Expect('rows after the save', '1');
        Observer.Expect('seen by the run', 'rows=1');
        Observer.Expect('next run shows', 'ABC;F;');
        Observer.Expect('shows after delete', ';;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainPage')]
    procedure SRR_AfterRunRequestPage_OkWritesRow()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SRR Log";
        ReportVar: Report "SRR Plain";
        OtherVar: Report "SRR Plain";
        SrrRow: Record "SRR Row";
        Parameters: Text;
    begin
        Start(69390);
        Mode := Mode::Save;
        Parameters := ReportVar.RunRequestPage();
        OtherVar.RunModal();
        Commit();
        Observer.Observe('rows after the save', Format(RowCount(69390)));
        Observer.Observe('seen by the run', Log.Get());
        Observer.Observe('next run shows', Read(69390));
        ClearRows(69390);
        Observer.Observe('shows after delete', Read(69390));
        Observer.Expect('rows after the save', '1');
        Observer.Expect('seen by the run', 'rows=1');
        Observer.Expect('next run shows', 'ABC;F;');
        Observer.Expect('shows after delete', ';;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainPage')]
    procedure SRR_StaticRunModalWithRecord_OkWritesRow()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SRR Log";
        ReportVar: Report "SRR Plain";
        OtherVar: Report "SRR Plain";
        SrrRow: Record "SRR Row";
        Parameters: Text;
    begin
        Start(69390);
        SrrRow.SetRange(Code, 'V');
        Mode := Mode::Save;
        Report.RunModal(69390, true, false, SrrRow);
        Commit();
        Observer.Observe('rows after the save', Format(RowCount(69390)));
        Observer.Observe('seen by the run', Log.Get());
        Observer.Observe('next run shows', Read(69390));
        ClearRows(69390);
        Observer.Observe('shows after delete', Read(69390));
        Observer.Expect('rows after the save', '1');
        Observer.Expect('seen by the run', 'rows=1');
        Observer.Expect('next run shows', 'ABC;F;');
        Observer.Expect('shows after delete', ';;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('FilterPage')]
    procedure SRR_RecordFiltersOnly_OkWritesRow()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SRR Log";
        ReportVar: Report "SRR Filter Only";
        OtherVar: Report "SRR Filter Only";
        SrrRow: Record "SRR Row";
        Parameters: Text;
    begin
        Start(69391);
        Mode := Mode::Save;
        ReportVar.RunModal();
        Commit();
        Observer.Observe('rows after the save', Format(RowCount(69391)));
        Observer.Observe('seen by the run', Log.Get());
        Observer.Observe('next run shows', Read(69391));
        ClearRows(69391);
        Observer.Observe('shows after delete', Read(69391));
        Observer.Expect('rows after the save', '1');
        Observer.Expect('seen by the run', 'rows=1');
        Observer.Expect('next run shows', 'F;');
        Observer.Expect('shows after delete', ';');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('FailingPage')]
    procedure SRR_RunFails_RowStays()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SRR Log";
        ReportVar: Report "SRR Failing";
    begin
        Start(69392);
        Mode := Mode::Save;
        asserterror ReportVar.Run();
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('rows after the failed run', Format(RowCount(69392)));
        Observer.Observe('next run shows', Read(69392));
        Observer.Expect('error', 'SRR failed');
        Observer.Expect('rows after the failed run', '1');
        Observer.Expect('next run shows', 'ABC;F;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DeletingPage')]
    procedure SRR_RunDeletesTheRows_TriggerSawTheRow()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SRR Log";
        ReportVar: Report "SRR Deleting";
        OtherVar: Report "SRR Deleting";
        SrrRow: Record "SRR Row";
        Parameters: Text;
    begin
        Start(69393);
        Mode := Mode::Save;
        ReportVar.RunModal();
        Commit();
        Observer.Observe('rows after the save', Format(RowCount(69393)));
        Observer.Observe('seen by the run', Log.Get());
        Observer.Observe('next run shows', Read(69393));
        ClearRows(69393);
        Observer.Observe('shows after delete', Read(69393));
        Observer.Expect('rows after the save', '0');
        Observer.Expect('seen by the run', 'rows=1');
        Observer.Expect('next run shows', ';;');
        Observer.Expect('shows after delete', ';;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ExtendedPage')]
    procedure SRR_ExtensionThatChangesTheRun_OkWritesRow()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SRR Log";
        ReportVar: Report "SRR Extended";
        OtherVar: Report "SRR Extended";
        SrrRow: Record "SRR Row";
        Parameters: Text;
    begin
        Start(69394);
        Mode := Mode::Save;
        ReportVar.RunModal();
        Commit();
        Observer.Observe('rows after the save', Format(RowCount(69394)));
        Observer.Observe('seen by the run', Log.Get());
        Observer.Observe('next run shows', Read(69394));
        ClearRows(69394);
        Observer.Observe('shows after delete', Read(69394));
        Observer.Expect('rows after the save', '1');
        Observer.Expect('seen by the run', 'rows=1');
        Observer.Expect('next run shows', 'ABC;7;');
        Observer.Expect('shows after delete', ';0;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('AddedOnlyPage')]
    procedure SRR_ExtensionThatOnlyAddsFields_NextRunShowsThem()
    var
        Observer: Codeunit "Probe Observer";
        ReportVar: Report "SRR Added Only";
    begin
        Start(69396);
        Mode := Mode::Save;
        ReportVar.RunModal();
        Commit();
        Observer.Observe('rows after the save', Format(RowCount(69396)));
        Observer.Observe('next run shows', Read(69396));
        ClearRows(69396);
        Observer.Observe('shows after delete', Read(69396));
        Observer.Expect('rows after the save', '1');
        Observer.Expect('next run shows', 'ABC;7;Yes;12.50;1/15/2026;XY;Two;');
        Observer.Expect('shows after delete', ';0;No;0.00;;;Zero;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XmlPage')]
    procedure SRR_SaveAsXml_WritesRow()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SRR Log";
        ReportVar: Report "SRR Layout";
        OtherVar: Report "SRR Layout";
        SrrRow: Record "SRR Row";
        Parameters: Text;
    begin
        Start(69395);
        Mode := Mode::Save;
        ReportVar.RunModal();
        Commit();
        Observer.Observe('rows after the save', Format(RowCount(69395)));
        Observer.Observe('seen by the run', Log.Get());
        Observer.Observe('next run shows', Read(69395));
        ClearRows(69395);
        Observer.Observe('shows after delete', Read(69395));
        Observer.Expect('rows after the save', '1');
        Observer.Expect('seen by the run', 'rows=1');
        Observer.Expect('next run shows', 'ABC;F;');
        Observer.Expect('shows after delete', ';;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PdfPage')]
    procedure SRR_SaveAsPdf_WritesRow()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SRR Log";
        ReportVar: Report "SRR Layout";
        OtherVar: Report "SRR Layout";
        SrrRow: Record "SRR Row";
        Parameters: Text;
    begin
        Start(69395);
        Mode := Mode::Save;
        ReportVar.RunModal();
        Commit();
        Observer.Observe('rows after the save', Format(RowCount(69395)));
        Observer.Observe('seen by the run', Log.Get());
        Observer.Observe('next run shows', Read(69395));
        ClearRows(69395);
        Observer.Observe('shows after delete', Read(69395));
        Observer.Expect('rows after the save', '1');
        Observer.Expect('seen by the run', 'rows=1');
        Observer.Expect('next run shows', 'ABC;F;');
        Observer.Expect('shows after delete', ';;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainPage')]
    procedure SRR_HandlerInvokesNoAction_WritesNoRow()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SRR Log";
        ReportVar: Report "SRR Plain";
    begin
        Start(69390);
        Mode := Mode::NoAction;
        ReportVar.RunModal();
        Commit();
        Observer.Observe('rows', Format(RowCount(69390)));
        Observer.Observe('seen by the run', Log.Get());
        Observer.Expect('rows', '0');
        Observer.Expect('seen by the run', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainPage')]
    procedure SRR_ExecuteWithParameters_WritesNoRow()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SRR Log";
        ReportVar: Report "SRR Plain";
        Parameters: Text;
    begin
        Start(69390);
        Mode := Mode::Save;
        Parameters := ReportVar.RunRequestPage();
        ClearRows(69390);
        Report.Execute(69390, Parameters);
        Commit();
        Observer.Observe('rows', Format(RowCount(69390)));
        Observer.Observe('seen by the run', Log.Get());
        Observer.Expect('rows', '0');
        Observer.Expect('seen by the run', 'rows=0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainPage')]
    procedure SRR_SaveAgain_KeepsSystemId()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SRR Log";
        ReportVar: Report "SRR Plain";
        OtherVar: Report "SRR Plain";
        ObjectOptions: Record "Object Options";
        FirstId: Guid;
    begin
        Start(69390);
        Mode := Mode::Save;
        ReportVar.RunModal();
        Commit();
        FindRow(69390, ObjectOptions);
        FirstId := ObjectOptions.SystemId;
        OtherVar.RunModal();
        Commit();
        FindRow(69390, ObjectOptions);
        Observer.Observe('rows', Format(RowCount(69390)));
        Observer.Observe('same SystemId', Format(ObjectOptions.SystemId = FirstId));
        Observer.Expect('rows', '1');
        Observer.Expect('same SystemId', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainPage')]
    procedure SRR_OverARowAlWrote_KeepsItsColumns()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SRR Log";
        ReportVar: Report "SRR Plain";
        ObjectOptions: Record "Object Options";
    begin
        Start(69390);
        ObjectOptions.Init();
        ObjectOptions."Parameter Name" := 'Last used options and filters';
        ObjectOptions."Object ID" := 69390;
        ObjectOptions."Object Type" := ObjectOptions."Object Type"::Report;
        ObjectOptions."User Name" := CopyStr(UserId(), 1, MaxStrLen(ObjectOptions."User Name"));
        ObjectOptions."Company Name" := CopyStr(CompanyName(), 1, MaxStrLen(ObjectOptions."Company Name"));
        ObjectOptions."Public Visible" := true;
        ObjectOptions.Insert();
        Commit();
        Mode := Mode::Save;
        ReportVar.RunModal();
        Commit();
        FindRow(69390, ObjectOptions);
        Observer.Observe('rows', Format(RowCount(69390)));
        Observer.Observe('Public Visible', Format(ObjectOptions."Public Visible"));
        Observer.Observe('Created By is blank', Format(ObjectOptions."Created By" = ''));
        Observer.Observe('next run shows', Read(69390));
        Observer.Expect('rows', '1');
        Observer.Expect('Public Visible', 'Yes');
        Observer.Expect('Created By is blank', 'Yes');
        Observer.Expect('next run shows', 'ABC;F;');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure TypedPage(var RequestPage: TestRequestPage "SRR Typed")
    begin
        case Mode of
            Mode::Save:
                begin
                    RequestPage.Txt.SetValue('ABC');
                    RequestPage.Cod.SetValue('AB');
                    RequestPage.Int.SetValue(7);
                    RequestPage.Dec.SetValue(1.5);
                    RequestPage.Boo.SetValue(true);
                    RequestPage.Dat.SetValue(20260102D);
                    RequestPage.Tim.SetValue(123000T);
                    RequestPage.Dtm.SetValue(CreateDateTime(20260102D, 123000T));
                    RequestPage.Dur.SetValue(60000);
                    RequestPage.Opt.SetValue(2);
                    RequestPage.Enm.SetValue(2);
                    RequestPage.Gui.SetValue('{12345678-1234-1234-1234-123456789012}');
                    RequestPage.Big.SetValue(5000000000L);
                    RequestPage.Dfm.SetValue('1M');
                    RequestPage.OK().Invoke();
                end;
            Mode::NoAction:
                begin
                    RequestPage.Txt.SetValue('ABC');
                    RequestPage.Cod.SetValue('AB');
                    RequestPage.Int.SetValue(7);
                    RequestPage.Dec.SetValue(1.5);
                    RequestPage.Boo.SetValue(true);
                    RequestPage.Dat.SetValue(20260102D);
                    RequestPage.Tim.SetValue(123000T);
                    RequestPage.Dtm.SetValue(CreateDateTime(20260102D, 123000T));
                    RequestPage.Dur.SetValue(60000);
                    RequestPage.Opt.SetValue(2);
                    RequestPage.Enm.SetValue(2);
                    RequestPage.Gui.SetValue('{12345678-1234-1234-1234-123456789012}');
                    RequestPage.Big.SetValue(5000000000L);
                    RequestPage.Dfm.SetValue('1M');
                end;
            Mode::Read:
                begin
                    Shown += RequestPage.Txt.Value() + ';';
                    Shown += RequestPage.Cod.Value() + ';';
                    Shown += RequestPage.Int.Value() + ';';
                    Shown += RequestPage.Dec.Value() + ';';
                    Shown += RequestPage.Boo.Value() + ';';
                    Shown += RequestPage.Dat.Value() + ';';
                    Shown += RequestPage.Tim.Value() + ';';
                    Shown += RequestPage.Dtm.Value() + ';';
                    Shown += RequestPage.Dur.Value() + ';';
                    Shown += RequestPage.Opt.Value() + ';';
                    Shown += RequestPage.Enm.Value() + ';';
                    Shown += RequestPage.Gui.Value() + ';';
                    Shown += RequestPage.Big.Value() + ';';
                    Shown += RequestPage.Dfm.Value() + ';';
                    RequestPage.Cancel().Invoke();
                end;
        end;
    end;

    [RequestPageHandler]
    procedure PlainPage(var RequestPage: TestRequestPage "SRR Plain")
    begin
        case Mode of
            Mode::Save:
                begin
                    RequestPage.Txt.SetValue('ABC');
                    RequestPage.Row.SetFilter(Code, 'F');
                    RequestPage.OK().Invoke();
                end;
            Mode::NoAction:
                begin
                    RequestPage.Txt.SetValue('ABC');
                    RequestPage.Row.SetFilter(Code, 'F');
                end;
            Mode::Read:
                begin
                    Shown += RequestPage.Txt.Value() + ';';
                    Shown += RequestPage.Row.GetFilter(Code) + ';';
                    RequestPage.Cancel().Invoke();
                end;
        end;
    end;

    [RequestPageHandler]
    procedure FilterPage(var RequestPage: TestRequestPage "SRR Filter Only")
    begin
        case Mode of
            Mode::Save:
                begin
                    RequestPage.Row.SetFilter(Code, 'F');
                    RequestPage.OK().Invoke();
                end;
            Mode::NoAction:
                begin
                    RequestPage.Row.SetFilter(Code, 'F');
                end;
            Mode::Read:
                begin
                    Shown += RequestPage.Row.GetFilter(Code) + ';';
                    RequestPage.Cancel().Invoke();
                end;
        end;
    end;

    [RequestPageHandler]
    procedure FailingPage(var RequestPage: TestRequestPage "SRR Failing")
    begin
        case Mode of
            Mode::Save:
                begin
                    RequestPage.Txt.SetValue('ABC');
                    RequestPage.Row.SetFilter(Code, 'F');
                    RequestPage.OK().Invoke();
                end;
            Mode::NoAction:
                begin
                    RequestPage.Txt.SetValue('ABC');
                    RequestPage.Row.SetFilter(Code, 'F');
                end;
            Mode::Read:
                begin
                    Shown += RequestPage.Txt.Value() + ';';
                    Shown += RequestPage.Row.GetFilter(Code) + ';';
                    RequestPage.Cancel().Invoke();
                end;
        end;
    end;

    [RequestPageHandler]
    procedure DeletingPage(var RequestPage: TestRequestPage "SRR Deleting")
    begin
        case Mode of
            Mode::Save:
                begin
                    RequestPage.Txt.SetValue('ABC');
                    RequestPage.Row.SetFilter(Code, 'F');
                    RequestPage.OK().Invoke();
                end;
            Mode::NoAction:
                begin
                    RequestPage.Txt.SetValue('ABC');
                    RequestPage.Row.SetFilter(Code, 'F');
                end;
            Mode::Read:
                begin
                    Shown += RequestPage.Txt.Value() + ';';
                    Shown += RequestPage.Row.GetFilter(Code) + ';';
                    RequestPage.Cancel().Invoke();
                end;
        end;
    end;

    [RequestPageHandler]
    procedure AddedOnlyPage(var RequestPage: TestRequestPage "SRR Added Only")
    begin
        case Mode of
            Mode::Save:
                begin
                    RequestPage.Txt.SetValue('ABC');
                    RequestPage.ExtNo.SetValue(7);
                    RequestPage.ExtFlag.SetValue(true);
                    RequestPage.ExtAmount.SetValue(12.5);
                    RequestPage.ExtDay.SetValue(20260115D);
                    RequestPage.ExtCode.SetValue('XY');
                    RequestPage.ExtChoice.SetValue(2);
                    RequestPage.OK().Invoke();
                end;
            Mode::Read:
                begin
                    Shown += RequestPage.Txt.Value() + ';';
                    Shown += RequestPage.ExtNo.Value() + ';';
                    Shown += RequestPage.ExtFlag.Value() + ';';
                    Shown += RequestPage.ExtAmount.Value() + ';';
                    Shown += RequestPage.ExtDay.Value() + ';';
                    Shown += RequestPage.ExtCode.Value() + ';';
                    Shown += RequestPage.ExtChoice.Value() + ';';
                    RequestPage.Cancel().Invoke();
                end;
        end;
    end;

    [RequestPageHandler]
    procedure ExtendedPage(var RequestPage: TestRequestPage "SRR Extended")
    begin
        case Mode of
            Mode::Save:
                begin
                    RequestPage.Txt.SetValue('ABC');
                    RequestPage.ExtNo.SetValue(7);
                    RequestPage.OK().Invoke();
                end;
            Mode::NoAction:
                begin
                    RequestPage.Txt.SetValue('ABC');
                    RequestPage.ExtNo.SetValue(7);
                end;
            Mode::Read:
                begin
                    Shown += RequestPage.Txt.Value() + ';';
                    Shown += RequestPage.ExtNo.Value() + ';';
                    RequestPage.Cancel().Invoke();
                end;
        end;
    end;

    [RequestPageHandler]
    procedure XmlPage(var RequestPage: TestRequestPage "SRR Layout")
    begin
        case Mode of
            Mode::Save:
                begin
                    RequestPage.Txt.SetValue('ABC');
                    RequestPage.Row.SetFilter(Code, 'F');
                    RequestPage.SaveAsXml('srr.xml', 'srrdata.xml');
                end;
            Mode::NoAction:
                begin
                    RequestPage.Txt.SetValue('ABC');
                    RequestPage.Row.SetFilter(Code, 'F');
                end;
            Mode::Read:
                begin
                    Shown += RequestPage.Txt.Value() + ';';
                    Shown += RequestPage.Row.GetFilter(Code) + ';';
                    RequestPage.Cancel().Invoke();
                end;
        end;
    end;

    [RequestPageHandler]
    procedure PdfPage(var RequestPage: TestRequestPage "SRR Layout")
    begin
        case Mode of
            Mode::Save:
                begin
                    RequestPage.Txt.SetValue('ABC');
                    RequestPage.Row.SetFilter(Code, 'F');
                    RequestPage.SaveAsPdf('srr.pdf');
                end;
            Mode::NoAction:
                begin
                    RequestPage.Txt.SetValue('ABC');
                    RequestPage.Row.SetFilter(Code, 'F');
                end;
            Mode::Read:
                begin
                    Shown += RequestPage.Txt.Value() + ';';
                    Shown += RequestPage.Row.GetFilter(Code) + ';';
                    RequestPage.Cancel().Invoke();
                end;
        end;
    end;
}
