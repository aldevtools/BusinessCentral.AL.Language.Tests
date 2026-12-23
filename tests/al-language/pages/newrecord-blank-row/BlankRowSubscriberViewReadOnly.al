// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-trigger-onnewrecord
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects 91170 (table), 91171 (log), 91172 (opener), 91173 (subscriber), 91175 and 91177
//   (pages), 91178 (tests)
// local object: SingleInstance log used by one test codeunit; the pages hold the triggers under test
// Probe: al-runner issue 6924; written against BC on the corpus CI matrix (27.5, 28.5, 29.0); every literal asserted below is what that tier produced.
// Facts: what this folder's other files do not measure. (1) A List whose filter is set by a subscriber to OnOpenPageEvent: OpenEdit over an
//   empty view runs OnNewRecord (twice quiet, once when it raises) and keeps the raised text in GetLastErrorText(); OpenView never runs it;
//   OpenNew runs it once, and an error it raises comes out of OpenNew. (2) A List with Editable = false after OpenNew, with rows and with
//   none: it never runs OnNewRecord and stands on the rows of its view. First, Next, Previous, Last, GoToRecord, a field read, SetValue,
//   GetFilter, an action, a page filter, a second OpenNew and a second Close are each measured after the open.

table 91170 "NRE Row"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[20]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 91171 "NRE Log"
{
    SingleInstance = true;

    var
        KindText: Text;
        ModeText: Text;
        HideRowsFlag: Boolean;
        RaiseFlag: Boolean;
        TrailText: Text;
        NewRecordCount: Integer;
        OpenPageCount: Integer;

    procedure Start(NewKind: Text; NewMode: Text; Hide: Boolean; Raise: Boolean)
    begin
        KindText := NewKind;
        ModeText := NewMode;
        HideRowsFlag := Hide;
        RaiseFlag := Raise;
        TrailText := '';
        NewRecordCount := 0;
        OpenPageCount := 0;
    end;

    procedure Kind(): Text
    begin
        exit(KindText);
    end;

    procedure Mode(): Text
    begin
        exit(ModeText);
    end;

    procedure HideRows(): Boolean
    begin
        exit(HideRowsFlag);
    end;

    procedure Step(Name: Text)
    begin
        TrailText += Name + ';';
    end;

    procedure Trail(): Text
    begin
        exit(TrailText);
    end;

    procedure NewRecords(): Integer
    begin
        exit(NewRecordCount);
    end;

    procedure OpenPages(): Integer
    begin
        exit(OpenPageCount);
    end;

    procedure OpenPageRan()
    begin
        OpenPageCount += 1;
        // a platform warm-up can run OnOpenPage twice on the very first open of a session: the trail names it once
        if StrPos(TrailText, 'OnOpenPage;') = 0 then
            Step('OnOpenPage');
    end;

    procedure NewRecordRan()
    begin
        NewRecordCount += 1;
        Step('OnNewRecord');
        if RaiseFlag then
            Error('NRE new record raised');
    end;
}

codeunit 91173 "NRE Subscriber"
{
    [EventSubscriber(ObjectType::Page, Page::"NRE List Sub", 'OnOpenPageEvent', '', false, false)]
    local procedure OnOpenPageSub(var Rec: Record "NRE Row")
    var
        Log: Codeunit "NRE Log";
    begin
        Log.OpenPageRan();
        if Log.HideRows() then
            Rec.SetRange(Id, 100, 200);
    end;
}

page 91175 "NRE List RO"
{
    PageType = List;
    SourceTable = "NRE Row";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Act)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "NRE Log";
                begin
                    Log.Step('act-ran');
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "NRE Log";
    begin
        Log.OpenPageRan();
        if Log.HideRows() then
            Rec.SetRange(Id, 100, 200);
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "NRE Log";
    begin
        Log.NewRecordRan();
    end;
}

page 91177 "NRE List Sub"
{
    PageType = List;
    SourceTable = "NRE Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "NRE Log";
    begin
        Log.NewRecordRan();
    end;
}

codeunit 91172 "NRE Opener"
{
    trigger OnRun()
    var
        Log: Codeunit "NRE Log";
    begin
        case Log.Kind() of
            'ListRONew':
                OpenListRONew();
            'ListSub':
                OpenListSub();
        end;
    end;

    // What a TestPage on the read-only List answers after OpenNew (Mode names the call that follows the open).
    local procedure OpenListRONew()
    var
        Log: Codeunit "NRE Log";
        Row: Record "NRE Row";
        P: TestPage "NRE List RO";
    begin
        P.OpenNew();
        Log.Step('open');
        case Log.Mode() of
            'First':
                begin
                    Log.Step('first=' + Format(P.First()));
                    Log.Step('id=' + P.Id.Value());
                end;
            'Next':
                begin
                    Log.Step('next=' + Format(P.Next()));
                    Log.Step('id=' + P.Id.Value());
                end;
            'Field':
                Log.Step('id=' + P.Id.Value());
            'GoTo':
                begin
                    Row.Get(2);
                    Log.Step('goto=' + Format(P.GoToRecord(Row)));
                    Log.Step('id=' + P.Id.Value());
                end;
            'Previous':
                begin
                    Log.Step('prev=' + Format(P.Previous()));
                    Log.Step('id=' + P.Id.Value());
                end;
            'Last':
                begin
                    Log.Step('last=' + Format(P.Last()));
                    Log.Step('id=' + P.Id.Value());
                end;
            'LastPrevious':
                begin
                    Log.Step('last=' + Format(P.Last()));
                    Log.Step('prev=' + Format(P.Previous()));
                    Log.Step('id=' + P.Id.Value());
                end;
            'SetValue':
                begin
                    P.Name.SetValue('Changed');
                    Log.Step('set');
                    Log.Step('name=' + P.Name.Value());
                end;
            'KeySetValue':
                begin
                    P.Id.SetValue(5);
                    Log.Step('set');
                    Log.Step('id=' + P.Id.Value());
                end;
            'GetFilter':
                Log.Step('filter=' + P.Filter.GetFilter(Id));
            'Action':
                begin
                    P.Act.Invoke();
                    Log.Step('invoked');
                end;
            'Filter':
                begin
                    P.Filter.SetFilter(Id, '2');
                    Log.Step('first=' + Format(P.First()));
                    Log.Step('id=' + P.Id.Value());
                end;
            'OpenNewAgain':
                begin
                    P.OpenNew();
                    Log.Step('open2');
                end;
            'CloseTwice':
                begin
                    P.Close();
                    Log.Step('close1');
                end;
        end;
        P.Close();
        Log.Step('closed');
        if Log.Mode() = 'KeySetValue' then begin
            Row.SetCurrentKey(Id);
            if Row.FindSet() then
                repeat
                    Log.Step('row=' + Format(Row.Id) + ':' + Row.Name);
                until Row.Next() = 0;
        end;
    end;

    local procedure OpenListSub()
    var
        Log: Codeunit "NRE Log";
        P: TestPage "NRE List Sub";
    begin
        case Log.Mode() of
            'Edit':
                P.OpenEdit();
            'View':
                P.OpenView();
            'New', 'NewFirst':
                P.OpenNew();
        end;
        Log.Step('open');
        if Log.Mode() <> 'New' then
            Log.Step('first=' + Format(P.First()));
        P.Close();
        Log.Step('closed');
    end;
}

codeunit 91178 "NRE Open Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "NRE Log";
        Observer: Codeunit "Probe Observer";

    local procedure Cell(Prefix: Text; Kind: Text; Mode: Text; Hide: Boolean; Raise: Boolean)
    var
        Row: Record "NRE Row";
        Ran: Boolean;
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Name := 'One';
        Row.Insert();
        Row.Id := 2;
        Row.Name := 'Two';
        Row.Insert();
        Commit();
        Log.Start(Kind, Mode, Hide, Raise);
        ClearLastError();
        Ran := Codeunit.Run(Codeunit::"NRE Opener");
        Observer.Observe(Prefix + '.ran', Format(Ran));
        Observer.Observe(Prefix + '.trail', Log.Trail());
        Observer.Observe(Prefix + '.newrecord', Format(Log.NewRecords()));
        Observer.Observe(Prefix + '.err', GetLastErrorText());
        ClearLastError();
    end;

    local procedure Matrix(Kind: Text; Mode: Text)
    begin
        Cell('rows_quiet', Kind, Mode, false, false);
        Cell('rows_raise', Kind, Mode, false, true);
        Cell('norows_quiet', Kind, Mode, true, false);
        Cell('norows_raise', Kind, Mode, true, true);
    end;

    // The first open of a page in a fresh test session can run OnOpenPage twice on 29.0 (a platform warm-up the tests below are not about),
    // so every page is opened once here, first in declaration order, and nothing is asserted about it.
    [Test]
    procedure Warmup_OpenEachPageOnce()
    var
        ListRO: TestPage "NRE List RO";
        ListSub: TestPage "NRE List Sub";
    begin
        Seed();
        Log.Start('ListRONew', 'Close', false, false);
        ListRO.OpenView();
        ListRO.Close();
        ListSub.OpenView();
        ListSub.Close();
    end;

    [Test]
    procedure ListSub_OpenEdit()
    begin
        Matrix('ListSub', 'Edit');
        Observer.Expect('rows_quiet.ran', 'Yes');
        Observer.Expect('rows_quiet.trail', 'OnOpenPage;open;first=Yes;closed;');
        Observer.Expect('rows_quiet.newrecord', '0');
        Observer.Expect('rows_quiet.err', '');
        Observer.Expect('rows_raise.ran', 'Yes');
        Observer.Expect('rows_raise.trail', 'OnOpenPage;open;first=Yes;closed;');
        Observer.Expect('rows_raise.newrecord', '0');
        Observer.Expect('rows_raise.err', '');
        Observer.Expect('norows_quiet.ran', 'Yes');
        Observer.Expect('norows_quiet.trail', 'OnOpenPage;OnNewRecord;OnNewRecord;open;first=No;closed;');
        Observer.Expect('norows_quiet.newrecord', '2');
        Observer.Expect('norows_quiet.err', '');
        Observer.Expect('norows_raise.ran', 'Yes');
        Observer.Expect('norows_raise.trail', 'OnOpenPage;OnNewRecord;open;first=No;closed;');
        Observer.Expect('norows_raise.newrecord', '1');
        Observer.Expect('norows_raise.err', 'NRE new record raised');
        Observer.Verify();
    end;

    [Test]
    procedure ListSub_OpenView()
    begin
        Matrix('ListSub', 'View');
        Observer.Expect('rows_quiet.ran', 'Yes');
        Observer.Expect('rows_quiet.trail', 'OnOpenPage;open;first=Yes;closed;');
        Observer.Expect('rows_quiet.newrecord', '0');
        Observer.Expect('rows_quiet.err', '');
        Observer.Expect('rows_raise.ran', 'Yes');
        Observer.Expect('rows_raise.trail', 'OnOpenPage;open;first=Yes;closed;');
        Observer.Expect('rows_raise.newrecord', '0');
        Observer.Expect('rows_raise.err', '');
        Observer.Expect('norows_quiet.ran', 'Yes');
        Observer.Expect('norows_quiet.trail', 'OnOpenPage;open;first=No;closed;');
        Observer.Expect('norows_quiet.newrecord', '0');
        Observer.Expect('norows_quiet.err', '');
        Observer.Expect('norows_raise.ran', 'Yes');
        Observer.Expect('norows_raise.trail', 'OnOpenPage;open;first=No;closed;');
        Observer.Expect('norows_raise.newrecord', '0');
        Observer.Expect('norows_raise.err', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListRO_OpenNew_Rows_Quiet()
    begin
        Cell('cell', 'ListRONew', 'New', false, false);
        Observer.Expect('cell.ran', 'Yes');
        Observer.Expect('cell.trail', 'OnOpenPage;open;closed;');
        Observer.Expect('cell.newrecord', '0');
        Observer.Expect('cell.err', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListRO_OpenNew_Rows_Raise()
    begin
        Cell('cell', 'ListRONew', 'New', false, true);
        Observer.Expect('cell.ran', 'Yes');
        Observer.Expect('cell.trail', 'OnOpenPage;open;closed;');
        Observer.Expect('cell.newrecord', '0');
        Observer.Expect('cell.err', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListSub_OpenNew_Rows_Quiet()
    begin
        Cell('cell', 'ListSub', 'New', false, false);
        Observer.Expect('cell.ran', 'Yes');
        Observer.Expect('cell.trail', 'OnOpenPage;OnNewRecord;open;closed;');
        Observer.Expect('cell.newrecord', '1');
        Observer.Expect('cell.err', '');
        Observer.Verify();
    end;

    local procedure Summary(Mode: Text; Hide: Boolean; Raise: Boolean): Text
    var
        Ran: Boolean;
    begin
        Seed();
        Commit();
        Log.Start('ListRONew', Mode, Hide, Raise);
        ClearLastError();
        Ran := Codeunit.Run(Codeunit::"NRE Opener");
        exit(StrSubstNo('ran=%1 trail=%2 newrecord=%3 err=%4', Ran, Log.Trail(), Log.NewRecords(), GetLastErrorText()));
    end;

    // The read-only List never runs OnNewRecord at OpenNew, so the open leaves the page on the view's own rows.
    local procedure RoNewMode(Mode: Text; Raise: Boolean; Trail: Text; NoRowsTrail: Text; Err: Text)
    begin
        RoNewModeErrs(Mode, Raise, Trail, NoRowsTrail, Err, Err);
    end;

    local procedure RoNewModeErrs(Mode: Text; Raise: Boolean; Trail: Text; NoRowsTrail: Text; Err: Text; NoRowsErr: Text)
    begin
        Observer.Observe('rows', Summary(Mode, false, Raise));
        ClearLastError();
        Observer.Observe('norows', Summary(Mode, true, Raise));
        ClearLastError();
        Observer.Expect('rows', StrSubstNo('ran=%1 trail=%2 newrecord=0 err=%3', Format(Err = ''), Trail, Err));
        Observer.Expect('norows', StrSubstNo('ran=%1 trail=%2 newrecord=0 err=%3', Format(NoRowsErr = ''), NoRowsTrail, NoRowsErr));
        Observer.Verify();
    end;

    [Test]
    procedure ListRO_OpenNew_ThenClose()
    begin
        RoNewMode('Close', false, 'OnOpenPage;open;closed;', 'OnOpenPage;open;closed;', '');
    end;

    [Test]
    procedure ListRO_OpenNew_ThenFirst()
    begin
        RoNewMode('First', false, 'OnOpenPage;open;first=Yes;id=1;closed;', 'OnOpenPage;open;first=No;id=;closed;', '');
    end;

    [Test]
    procedure ListRO_OpenNew_ThenFirst_Raise()
    begin
        RoNewMode('First', true, 'OnOpenPage;open;first=Yes;id=1;closed;', 'OnOpenPage;open;first=No;id=;closed;', '');
    end;

    [Test]
    procedure ListRO_OpenNew_ThenNext()
    begin
        RoNewMode('Next', false, 'OnOpenPage;open;next=Yes;id=2;closed;', 'OnOpenPage;open;next=No;id=;closed;', '');
    end;

    [Test]
    procedure ListRO_OpenNew_ThenField()
    begin
        RoNewMode('Field', false, 'OnOpenPage;open;id=1;closed;', 'OnOpenPage;open;id=;closed;', '');
    end;

    [Test]
    procedure ListRO_OpenNew_ThenGoToRecord()
    begin
        RoNewMode('GoTo', false, 'OnOpenPage;open;goto=Yes;id=2;closed;', 'OnOpenPage;open;goto=No;id=;closed;', '');
    end;

    [Test]
    procedure ListRO_OpenNew_ThenPrevious()
    begin
        RoNewMode('Previous', false, 'OnOpenPage;open;prev=No;id=1;closed;', 'OnOpenPage;open;prev=No;id=;closed;', '');
    end;

    [Test]
    procedure ListRO_OpenNew_ThenLast()
    begin
        RoNewMode('Last', false, 'OnOpenPage;open;last=Yes;id=2;closed;', 'OnOpenPage;open;last=No;id=;closed;', '');
    end;

    [Test]
    procedure ListRO_OpenNew_ThenLastPrevious()
    begin
        RoNewMode('LastPrevious', false, 'OnOpenPage;open;last=Yes;prev=Yes;id=1;closed;', 'OnOpenPage;open;last=No;prev=No;id=;closed;', '');
    end;

    [Test]
    procedure ListRO_OpenNew_ThenSetValue()
    begin
        RoNewModeErrs('SetValue', false, 'OnOpenPage;open;set;name=Changed;closed;', 'OnOpenPage;open;', '', 'The row does not exist on the TestPage.');
    end;

    [Test]
    procedure ListRO_OpenNew_ThenKeySetValue()
    begin
        RoNewModeErrs('KeySetValue', false, 'OnOpenPage;open;set;id=1;closed;row=1:One;row=2:Two;', 'OnOpenPage;open;', '', 'The row does not exist on the TestPage.');
    end;

    [Test]
    procedure ListRO_OpenNew_ThenGetFilter()
    begin
        RoNewMode('GetFilter', false, 'OnOpenPage;open;filter=;closed;', 'OnOpenPage;open;filter=100..200;closed;', '');
    end;

    [Test]
    procedure ListRO_OpenNew_ThenAction()
    begin
        RoNewMode('Action', false, 'OnOpenPage;open;act-ran;invoked;closed;', 'OnOpenPage;open;act-ran;invoked;closed;', '');
    end;

    [Test]
    procedure ListRO_OpenNew_ThenFilter()
    begin
        RoNewMode('Filter', false, 'OnOpenPage;open;first=Yes;id=2;closed;', 'OnOpenPage;open;first=Yes;id=2;closed;', '');
    end;

    [Test]
    procedure ListRO_OpenNew_ThenOpenNewAgain()
    begin
        RoNewMode('OpenNewAgain', false, 'OnOpenPage;open;', 'OnOpenPage;open;', 'The TestPage is already open.');
    end;

    [Test]
    procedure ListRO_OpenNew_ThenCloseTwice()
    begin
        RoNewMode('CloseTwice', false, 'OnOpenPage;open;close1;', 'OnOpenPage;open;close1;', 'The TestPage is not open.');
    end;

    local procedure Seed()
    var
        Row: Record "NRE Row";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Name := 'One';
        Row.Insert();
        Row.Id := 2;
        Row.Name := 'Two';
        Row.Insert();
    end;

    // OpenNew raises: the error is not returned by Codeunit.Run (it aborts the test), so it is caught with asserterror here.
    [Test]
    procedure Plain_ListSub_OpenNew_Rows_Raise()
    var
        P: TestPage "NRE List Sub";
    begin
        Seed();
        Commit();
        Log.Start('ListSub', 'New', false, true);
        ClearLastError();
        asserterror P.OpenNew();
        Observer.Observe('err', GetLastErrorText());
        Observer.Observe('trail', Log.Trail());
        Observer.Observe('newrecord', Format(Log.NewRecords()));
        Observer.Expect('err', 'NRE new record raised');
        Observer.Expect('trail', 'OnOpenPage;OnNewRecord;');
        Observer.Expect('newrecord', '1');
        Observer.Verify();
    end;
}
