// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-trigger-onnewrecord
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects 91170 (table), 91171 (log), 91172 (opener), 91173 (subscriber), 91174-91177 (pages), 91178 (tests)
// local object: SingleInstance log used by one test codeunit; the pages hold the triggers under test
// Probe: al-runner issue 6924; written against BC on the corpus CI matrix (27.5, 28.5, 29.0); every literal asserted below is what that tier produced.
// Facts: a TestPage opened on a page whose OnOpenPage filters the table to no rows or to rows, and whose OnNewRecord trigger raises an
//   error or does not. Pages: editable List, read-only List (Editable = false), Card, and a List whose filter is set by a subscriber to
//   OnOpenPageEvent. Modes: OpenEdit, OpenView, OpenNew. The opener runs inside Codeunit.Run, so a raised error shows as "false"; the log
//   counts every OnOpenPage and OnNewRecord run and the trail names the last step reached (open, first, closed).
// Result (27.5, 28.5, 29.0 alike): OnNewRecord runs for the blank row of an editable page that shows no row. OpenEdit of the editable List and
//   Card with the filter leaving no row runs it (List twice when it does not raise, once when it raises; Card twice either way) and the
//   page opens. An error it raises does NOT come out of OpenEdit: the page opens, First() answers false, and GetLastErrorText() keeps the text
//   after the open, after Close and until ClearLastError. With rows shown, OpenEdit and OpenView never run it; the read-only List never runs it.
//   OpenNew runs it once on List, Card and the subscriber List (rows or not); there an error it raises DOES come out of OpenNew (asserterror
//   catches it; without asserterror the opener's Codeunit.Run did not return and the test aborted with a FormAbortException, not assertable).
//   The read-only List after OpenNew stands on the rows of its view as after OpenView, with rows and with none, quiet or raising: First (Yes,
//   Id 1; No and no Id with none), Next (Yes, Id 2), a field read (Id 1), GoToRecord (Yes, its row) answer as on OpenView, a second OpenNew
//   raises "The TestPage is already open." and a second Close "The TestPage is not open.".
//   Further calls on that page after OpenNew, with rows and with none, quiet: Previous right after the open (No, Id 1; No and no Id with none),
//   Last (Yes, Id 2; No and no Id), Last then Previous (Yes, Yes, Id 1; No, No, no Id), SetValue on the Name field (accepted, Name reads back
//   "Changed"; with none: "The row does not exist on the TestPage."), Invoke of an action (its OnAction runs), a page filter Id = 2 then First
//   (Yes, Id 2, also with none, where the filter replaces the page's own range).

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

page 91174 "NRE List"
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

page 91176 "NRE Card"
{
    PageType = Card;
    SourceTable = "NRE Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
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
            'List':
                OpenList();
            'ListRO':
                OpenListRO();
            'ListRONew':
                OpenListRONew();
            'Card':
                OpenCard();
            'ListSub':
                OpenListSub();
        end;
    end;

    local procedure OpenList()
    var
        Log: Codeunit "NRE Log";
        P: TestPage "NRE List";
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

    local procedure OpenListRO()
    var
        Log: Codeunit "NRE Log";
        P: TestPage "NRE List RO";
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

    local procedure OpenCard()
    var
        Log: Codeunit "NRE Log";
        P: TestPage "NRE Card";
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
        List: TestPage "NRE List";
        ListRO: TestPage "NRE List RO";
        Card: TestPage "NRE Card";
        ListSub: TestPage "NRE List Sub";
    begin
        Seed();
        Log.Start('List', 'Edit', false, false);
        List.OpenView();
        List.Close();
        ListRO.OpenView();
        ListRO.Close();
        Card.OpenView();
        Card.Close();
        ListSub.OpenView();
        ListSub.Close();
    end;

    [Test]
    procedure List_OpenEdit()
    begin
        Matrix('List', 'Edit');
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
    procedure List_OpenView()
    begin
        Matrix('List', 'View');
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
    procedure ListRO_OpenEdit()
    begin
        Matrix('ListRO', 'Edit');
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
    procedure ListRO_OpenView()
    begin
        Matrix('ListRO', 'View');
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
    procedure Card_OpenEdit()
    begin
        Matrix('Card', 'Edit');
        Observer.Expect('rows_quiet.ran', 'Yes');
        Observer.Expect('rows_quiet.trail', 'OnOpenPage;open;first=Yes;closed;');
        Observer.Expect('rows_quiet.newrecord', '0');
        Observer.Expect('rows_quiet.err', '');
        Observer.Expect('rows_raise.ran', 'Yes');
        Observer.Expect('rows_raise.trail', 'OnOpenPage;open;first=Yes;closed;');
        Observer.Expect('rows_raise.newrecord', '0');
        Observer.Expect('rows_raise.err', '');
        Observer.Expect('norows_quiet.ran', 'Yes');
        Observer.Expect('norows_quiet.trail', 'OnOpenPage;OnNewRecord;open;OnNewRecord;first=No;closed;');
        Observer.Expect('norows_quiet.newrecord', '2');
        Observer.Expect('norows_quiet.err', '');
        Observer.Expect('norows_raise.ran', 'Yes');
        Observer.Expect('norows_raise.trail', 'OnOpenPage;OnNewRecord;open;OnNewRecord;first=No;closed;');
        Observer.Expect('norows_raise.newrecord', '2');
        Observer.Expect('norows_raise.err', 'NRE new record raised');
        Observer.Verify();
    end;

    [Test]
    procedure Card_OpenView()
    begin
        Matrix('Card', 'View');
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
    procedure List_OpenNew_Rows_Quiet()
    begin
        Cell('cell', 'List', 'New', false, false);
        Observer.Expect('cell.ran', 'Yes');
        Observer.Expect('cell.trail', 'OnOpenPage;OnNewRecord;open;closed;');
        Observer.Expect('cell.newrecord', '1');
        Observer.Expect('cell.err', '');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenNew_NoRows_Quiet()
    begin
        Cell('cell', 'List', 'New', true, false);
        Observer.Expect('cell.ran', 'Yes');
        Observer.Expect('cell.trail', 'OnOpenPage;OnNewRecord;open;closed;');
        Observer.Expect('cell.newrecord', '1');
        Observer.Expect('cell.err', '');
        Observer.Verify();
    end;

    [Test]
    procedure Card_OpenNew_Rows_Quiet()
    begin
        Cell('cell', 'Card', 'New', false, false);
        Observer.Expect('cell.ran', 'Yes');
        Observer.Expect('cell.trail', 'OnOpenPage;OnNewRecord;open;closed;');
        Observer.Expect('cell.newrecord', '1');
        Observer.Expect('cell.err', '');
        Observer.Verify();
    end;

    [Test]
    procedure Card_OpenNew_NoRows_Quiet()
    begin
        Cell('cell', 'Card', 'New', true, false);
        Observer.Expect('cell.ran', 'Yes');
        Observer.Expect('cell.trail', 'OnOpenPage;OnNewRecord;open;closed;');
        Observer.Expect('cell.newrecord', '1');
        Observer.Expect('cell.err', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListRO_OpenNew_Rows_Quiet()
    begin
        Cell('cell', 'ListRO', 'New', false, false);
        Observer.Expect('cell.ran', 'Yes');
        Observer.Expect('cell.trail', 'OnOpenPage;open;closed;');
        Observer.Expect('cell.newrecord', '0');
        Observer.Expect('cell.err', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListRO_OpenNew_Rows_Raise()
    begin
        Cell('cell', 'ListRO', 'New', false, true);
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

    [Test]
    procedure List_OpenNewFirst_Rows_Quiet()
    begin
        Cell('cell', 'List', 'NewFirst', false, false);
        Observer.Expect('cell.ran', 'Yes');
        Observer.Expect('cell.trail', 'OnOpenPage;OnNewRecord;open;first=No;closed;');
        Observer.Expect('cell.newrecord', '1');
        Observer.Expect('cell.err', '');
        Observer.Verify();
    end;

    [Test]
    procedure Card_OpenNewFirst_Rows_Quiet()
    begin
        Cell('cell', 'Card', 'NewFirst', false, false);
        Observer.Expect('cell.ran', 'Yes');
        Observer.Expect('cell.trail', 'OnOpenPage;OnNewRecord;open;first=Yes;closed;');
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

    // The shape of the reporter's test: the page is opened directly in the test (no Codeunit.Run), nothing is expected to fail, and
    // the last error text is read afterwards.
    [Test]
    procedure Plain_List_OpenEdit_NoRows_Raise()
    var
        P: TestPage "NRE List";
    begin
        Seed();
        Log.Start('List', 'Edit', true, true);
        ClearLastError();
        P.OpenEdit();
        Observer.Observe('opened', Log.Trail());
        Observer.Observe('err', GetLastErrorText());
        Observer.Observe('first', Format(P.First()));
        P.Close();
        Observer.Observe('newrecord', Format(Log.NewRecords()));
        Observer.Expect('opened', 'OnOpenPage;OnNewRecord;');
        Observer.Expect('err', 'NRE new record raised');
        Observer.Expect('first', 'No');
        Observer.Expect('newrecord', '1');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_Card_OpenEdit_NoRows_Raise()
    var
        P: TestPage "NRE Card";
    begin
        Seed();
        Log.Start('Card', 'Edit', true, true);
        ClearLastError();
        P.OpenEdit();
        Observer.Observe('opened', Log.Trail());
        Observer.Observe('err', GetLastErrorText());
        Observer.Observe('first', Format(P.First()));
        P.Close();
        Observer.Observe('newrecord', Format(Log.NewRecords()));
        Observer.Expect('opened', 'OnOpenPage;OnNewRecord;');
        Observer.Expect('err', 'NRE new record raised');
        Observer.Expect('first', 'No');
        Observer.Expect('newrecord', '2');
        Observer.Verify();
    end;

    // The error text of a later, successful statement: does the stored text survive a call that succeeds?
    [Test]
    procedure Plain_List_OpenEdit_NoRows_Raise_ThenClear()
    var
        P: TestPage "NRE List";
    begin
        Seed();
        Log.Start('List', 'Edit', true, true);
        ClearLastError();
        P.OpenEdit();
        Observer.Observe('err_after_open', GetLastErrorText());
        P.Close();
        Observer.Observe('err_after_close', GetLastErrorText());
        ClearLastError();
        Observer.Observe('err_after_clear', GetLastErrorText());
        Observer.Expect('err_after_open', 'NRE new record raised');
        Observer.Expect('err_after_close', 'NRE new record raised');
        Observer.Expect('err_after_clear', '');
        Observer.Verify();
    end;

    // OpenNew raises: the error is not returned by Codeunit.Run (it aborts the test), so it is caught with asserterror here.
    [Test]
    procedure Plain_List_OpenNew_Rows_Raise()
    var
        P: TestPage "NRE List";
    begin
        Seed();
        Commit();
        Log.Start('List', 'New', false, true);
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

    // OpenNew raises: the error is not returned by Codeunit.Run (it aborts the test), so it is caught with asserterror here.
    [Test]
    procedure Plain_Card_OpenNew_Rows_Raise()
    var
        P: TestPage "NRE Card";
    begin
        Seed();
        Commit();
        Log.Start('Card', 'New', false, true);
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

    // OpenNew raises: the error is not returned by Codeunit.Run (it aborts the test), so it is caught with asserterror here.
    [Test]
    procedure Plain_List_OpenNew_NoRows_Raise()
    var
        P: TestPage "NRE List";
    begin
        Seed();
        Commit();
        Log.Start('List', 'New', true, true);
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

    // OpenNew raises: the error is not returned by Codeunit.Run (it aborts the test), so it is caught with asserterror here.
    [Test]
    procedure Plain_Card_OpenNew_NoRows_Raise()
    var
        P: TestPage "NRE Card";
    begin
        Seed();
        Commit();
        Log.Start('Card', 'New', true, true);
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
