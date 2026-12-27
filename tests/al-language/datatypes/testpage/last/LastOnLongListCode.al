// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-last-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-setselectionfilter-method
// Scope: in-scope (Cloud). TestPage; ModalPageHandler with a TestPage.
// local object: the code of the list page (row triggers, a FactBox part, an action, a page extension), the row count and the way the
//   page is opened are what is under test
// Fixtures used: Probe Observer (codeunit 69160); own table 63490, log codeunit 63491, pages 63492 to 63495, page extension 63496,
//   test codeunit 63499
// Probe (al-runner issue 6924, a partner suite): a list page in the shape of page "Item List" (Editable = false, OnAfterGetRecord,
//   OnAfterGetCurrRecord, a FactBox part, actions, page extensions) is run from a Page variable with LookupMode true and RunModal; the
//   ModalPageHandler calls Last() on a view of more than 40 rows and then OK; the caller then reads the selection with
//   CurrPage.SetSelectionFilter (a page procedure) on the closed page variable.
// Area: TestPage.Last() past the first window of rows on a list page with code. Cells <Page>_<Open>_<Rows>Rows_Last, 27 in all:
//   - Page: NoPart (page 63492: OnAfterGetRecord and OnAfterGetCurrRecord, no part, no action), Part (63493: the same plus a FactBox
//     CardPart 63495 linked by Id, and an action), PartExt (63494: as Part, plus page extension 63496 with its own OnAfterGetRecord and
//     a field);
//   - Open: OpenView (TestPage.OpenView), LookupVar (a Page variable, LookupMode(true), RunModal: the partner shape), LookupVarNotEditable
//     (Editable(false) first, then as LookupVar);
//   - Rows: 41, 61 and 100.
//   Each cell reads the log of the open, the result of Last(), the row shown and the part's row after it, the log of Last(); in the
//   lookup cells also the returned action, GetRecord, the rows and filter CurrPage.SetSelectionFilter gives, and the log after Last.
//   Log: R<id> OnAfterGetRecord, C<id> OnAfterGetCurrRecord, E<id> the extension's OnAfterGetRecord, P<id> and Q<id> the part's
//   OnAfterGetRecord and OnAfterGetCurrRecord, as runs (R20..61 means R20, R21, ... R61), with the number of entries in front.
//   Already pinned: LastOnLongList.al (a page with only OnAfterGetRecord), ReadTriggerLongListCells.al (61 rows with OnAfterGetRecord
//   and OnAfterGetCurrRecord, no part). Not pinned: the cells above.
// Result (measured, identical on 27.5, 28.5 and 29.0): Last() past the first window of 20 rows reads every row from row 20 to the
//   last one (OnAfterGetRecord, and the extension's OnAfterGetRecord right after each one), then the last row once more and its
//   OnAfterGetCurrRecord; the FactBox part follows to the last row (P and Q). Closing with OK runs no trigger; GetRecord and
//   CurrPage.SetSelectionFilter give only the last row (one row, filter Id: <last>). Part, page extension, Editable(false), the
//   open form and the row count change nothing else.
// Not measured: a part on another table, a page extension of another app, a filtered or sorted view, Previous() after Last().
// BC versions: 27, 28, 29

table 63490 "PNL LC Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { DataClassification = SystemMetadata; }
        field(2; Name; Text[30]) { DataClassification = SystemMetadata; }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 63491 "PNL LC Log"
{
    SingleInstance = true;

    var
        Kinds: List of [Text];
        Ids: List of [Integer];

    procedure Add(Kind: Text; Id: Integer)
    begin
        Kinds.Add(Kind);
        Ids.Add(Id);
    end;

    // The entries as runs of one kind with consecutive ids (up or down), the number of entries in front: "23: R20..41 R41 C41".
    procedure Take() Result: Text
    var
        Kind: Text;
        Index: Integer;
        Last: Integer;
        Step: Integer;
    begin
        Result := Format(Ids.Count()) + ':';
        Index := 1;
        while Index <= Ids.Count() do begin
            Kind := Kinds.Get(Index);
            Last := Index;
            Step := 0;
            while Continues(Last, Kind, Step) do begin
                if Step = 0 then
                    Step := Ids.Get(Last + 1) - Ids.Get(Last);
                Last += 1;
            end;
            Result += ' ' + Kind + RunText(Ids.Get(Index), Ids.Get(Last));
            Index := Last + 1;
        end;
        Clear(Kinds);
        Clear(Ids);
    end;

    local procedure Continues(At: Integer; Kind: Text; Step: Integer): Boolean
    begin
        if At >= Ids.Count() then
            exit(false);
        if Kinds.Get(At + 1) <> Kind then
            exit(false);
        if Step = 0 then
            exit(Abs(Ids.Get(At + 1) - Ids.Get(At)) = 1);
        exit(Ids.Get(At + 1) - Ids.Get(At) = Step);
    end;

    local procedure RunText(First: Integer; Last: Integer): Text
    begin
        if First = Last then
            exit(Format(First));
        exit(Format(First) + '..' + Format(Last));
    end;
}

page 63492 "PNL LC List NoPart"
{
    PageType = List;
    SourceTable = "PNL LC Row";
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

    trigger OnAfterGetRecord()
    begin
        Log.Add('R', Rec.Id);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C', Rec.Id);
    end;

    procedure SetSelection(var Row: Record "PNL LC Row")
    begin
        CurrPage.SetSelectionFilter(Row);
    end;

    var
        Log: Codeunit "PNL LC Log";
}

page 63493 "PNL LC List"
{
    PageType = List;
    SourceTable = "PNL LC Row";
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
        area(FactBoxes)
        {
            part(Details; "PNL LC Part")
            {
                ApplicationArea = All;
                SubPageLink = Id = field(Id);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Ping)
            {
                ApplicationArea = All;
                Caption = 'Ping';

                trigger OnAction()
                begin
                    Log.Add('A', Rec.Id);
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R', Rec.Id);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C', Rec.Id);
    end;

    procedure SetSelection(var Row: Record "PNL LC Row")
    begin
        CurrPage.SetSelectionFilter(Row);
    end;

    var
        Log: Codeunit "PNL LC Log";
}

page 63494 "PNL LC List Ext"
{
    PageType = List;
    SourceTable = "PNL LC Row";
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
        area(FactBoxes)
        {
            part(Details; "PNL LC Part")
            {
                ApplicationArea = All;
                SubPageLink = Id = field(Id);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Ping)
            {
                ApplicationArea = All;
                Caption = 'Ping';

                trigger OnAction()
                begin
                    Log.Add('A', Rec.Id);
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R', Rec.Id);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C', Rec.Id);
    end;

    procedure SetSelection(var Row: Record "PNL LC Row")
    begin
        CurrPage.SetSelectionFilter(Row);
    end;

    var
        Log: Codeunit "PNL LC Log";
}

page 63495 "PNL LC Part"
{
    PageType = CardPart;
    SourceTable = "PNL LC Row";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            field(PartId; Rec.Id) { ApplicationArea = All; }
            field(PartName; Rec.Name) { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('P', Rec.Id);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('Q', Rec.Id);
    end;

    var
        Log: Codeunit "PNL LC Log";
}

pageextension 63496 "PNL LC List Ext Ext" extends "PNL LC List Ext"
{
    layout
    {
        addlast(Rows)
        {
            field(ExtName; Rec.Name) { ApplicationArea = All; Caption = 'Ext Name'; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('E', Rec.Id);
    end;

    var
        Log: Codeunit "PNL LC Log";
}

codeunit 63499 "PNL Last On Long List Code"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PNL LC Log";

    local procedure Initialize(Count: Integer)
    var
        Row: Record "PNL LC Row";
        i: Integer;
    begin
        Row.DeleteAll();
        Observer.Discard();
        Log.Take();
        for i := 1 to Count do begin
            Row.Init();
            Row.Id := i;
            Row.Name := 'N' + Format(i);
            Row.Insert();
        end;
    end;

    local procedure ObserveSelection(var Row: Record "PNL LC Row")
    begin
        Observer.Observe('selection count', Format(Row.Count()));
        Observer.Observe('selection filter', Row.GetFilters());
        if Row.FindFirst() then
            Observer.Observe('selection first', Format(Row.Id));
        if Row.FindLast() then
            Observer.Observe('selection last', Format(Row.Id));
        Observer.Observe('log of the selection', Log.Take());
    end;

    [TryFunction]
    local procedure TryLast_NoPart(var P: TestPage "PNL LC List NoPart"; var Moved: Boolean)
    begin
        Moved := P.Last();
    end;

    local procedure ObserveLast_NoPart(var P: TestPage "PNL LC List NoPart")
    var
        Moved: Boolean;
    begin
        Observer.Observe('opened on', P.Id.Value());
        Observer.Observe('log of the open', Log.Take());
        if TryLast_NoPart(P, Moved) then
            Observer.Observe('Last', Format(Moved))
        else
            Observer.ObserveError('Last error');
        Observer.Observe('shown after Last', P.Id.Value());
        Observer.Observe('log of Last', Log.Take());
    end;

    [ModalPageHandler]
    procedure LastThenOk_NoPart(var P: TestPage "PNL LC List NoPart")
    begin
        Observer.Observe('editable', Format(P.Editable()));
        ObserveLast_NoPart(P);
        P.OK().Invoke();
    end;

    local procedure OpenView_NoPart()
    var
        P: TestPage "PNL LC List NoPart";
    begin
        P.OpenView();
        ObserveLast_NoPart(P);
        P.Close();
        Observer.Observe('log of Close', Log.Take());
    end;

    local procedure Lookup_NoPart(NotEditable: Boolean)
    var
        Row: Record "PNL LC Row";
        Selected: Record "PNL LC Row";
        List: Page "PNL LC List NoPart";
        Result: Action;
    begin
        if NotEditable then
            List.Editable(false);
        List.LookupMode(true);
        Result := List.RunModal();
        Observer.Observe('action', Format(Result));
        Observer.Observe('log after OK', Log.Take());
        List.GetRecord(Row);
        Observer.Observe('GetRecord', Format(Row.Id));
        List.SetSelection(Selected);
        ObserveSelection(Selected);
    end;

    [TryFunction]
    local procedure TryLast_Part(var P: TestPage "PNL LC List"; var Moved: Boolean)
    begin
        Moved := P.Last();
    end;

    local procedure ObserveLast_Part(var P: TestPage "PNL LC List")
    var
        Moved: Boolean;
    begin
        Observer.Observe('opened on', P.Id.Value());
        Observer.Observe('log of the open', Log.Take());
        if TryLast_Part(P, Moved) then
            Observer.Observe('Last', Format(Moved))
        else
            Observer.ObserveError('Last error');
        Observer.Observe('shown after Last', P.Id.Value());
        Observer.Observe('part after Last', P.Details.PartId.Value());
        Observer.Observe('log of Last', Log.Take());
    end;

    [ModalPageHandler]
    procedure LastThenOk_Part(var P: TestPage "PNL LC List")
    begin
        Observer.Observe('editable', Format(P.Editable()));
        ObserveLast_Part(P);
        P.OK().Invoke();
    end;

    local procedure OpenView_Part()
    var
        P: TestPage "PNL LC List";
    begin
        P.OpenView();
        ObserveLast_Part(P);
        P.Close();
        Observer.Observe('log of Close', Log.Take());
    end;

    local procedure Lookup_Part(NotEditable: Boolean)
    var
        Row: Record "PNL LC Row";
        Selected: Record "PNL LC Row";
        List: Page "PNL LC List";
        Result: Action;
    begin
        if NotEditable then
            List.Editable(false);
        List.LookupMode(true);
        Result := List.RunModal();
        Observer.Observe('action', Format(Result));
        Observer.Observe('log after OK', Log.Take());
        List.GetRecord(Row);
        Observer.Observe('GetRecord', Format(Row.Id));
        List.SetSelection(Selected);
        ObserveSelection(Selected);
    end;

    [TryFunction]
    local procedure TryLast_PartExt(var P: TestPage "PNL LC List Ext"; var Moved: Boolean)
    begin
        Moved := P.Last();
    end;

    local procedure ObserveLast_PartExt(var P: TestPage "PNL LC List Ext")
    var
        Moved: Boolean;
    begin
        Observer.Observe('opened on', P.Id.Value());
        Observer.Observe('log of the open', Log.Take());
        if TryLast_PartExt(P, Moved) then
            Observer.Observe('Last', Format(Moved))
        else
            Observer.ObserveError('Last error');
        Observer.Observe('shown after Last', P.Id.Value());
        Observer.Observe('part after Last', P.Details.PartId.Value());
        Observer.Observe('log of Last', Log.Take());
    end;

    [ModalPageHandler]
    procedure LastThenOk_PartExt(var P: TestPage "PNL LC List Ext")
    begin
        Observer.Observe('editable', Format(P.Editable()));
        ObserveLast_PartExt(P);
        P.OK().Invoke();
    end;

    local procedure OpenView_PartExt()
    var
        P: TestPage "PNL LC List Ext";
    begin
        P.OpenView();
        ObserveLast_PartExt(P);
        P.Close();
        Observer.Observe('log of Close', Log.Take());
    end;

    local procedure Lookup_PartExt(NotEditable: Boolean)
    var
        Row: Record "PNL LC Row";
        Selected: Record "PNL LC Row";
        List: Page "PNL LC List Ext";
        Result: Action;
    begin
        if NotEditable then
            List.Editable(false);
        List.LookupMode(true);
        Result := List.RunModal();
        Observer.Observe('action', Format(Result));
        Observer.Observe('log after OK', Log.Take());
        List.GetRecord(Row);
        Observer.Observe('GetRecord', Format(Row.Id));
        List.SetSelection(Selected);
        ObserveSelection(Selected);
    end;

    // CLAIM: Last() reads the rows from the window end to the last row, then the last row again and its OnAfterGetCurrRecord.
    [Test]
    procedure NoPart_OpenView_41Rows_Last()
    begin
        Initialize(41);
        OpenView_NoPart();
        Observer.Expect('opened on', '1');
        Observer.Expect('log of the open', '23: R1..20 R1 R1 C1');
        Observer.Expect('Last', 'Yes');
        Observer.Expect('shown after Last', '41');
        Observer.Expect('log of Last', '24: R20..41 R41 C41');
        Observer.Expect('log of Close', '0:');
        Observer.Verify();
    end;

    // CLAIM: Last() reads the rows from the window end to the last row, then the last row again and its OnAfterGetCurrRecord.
    // Same shape as WithCurrRecord_61Rows_OpenView_Last in ReadTriggerLongListCells.al; kept as the control of this matrix.
    [Test]
    procedure NoPart_OpenView_61Rows_Last()
    begin
        Initialize(61);
        OpenView_NoPart();
        Observer.Expect('opened on', '1');
        Observer.Expect('log of the open', '23: R1..20 R1 R1 C1');
        Observer.Expect('Last', 'Yes');
        Observer.Expect('shown after Last', '61');
        Observer.Expect('log of Last', '44: R20..61 R61 C61');
        Observer.Expect('log of Close', '0:');
        Observer.Verify();
    end;

    // CLAIM: Last() reads the rows from the window end to the last row, then the last row again and its OnAfterGetCurrRecord.
    [Test]
    procedure NoPart_OpenView_100Rows_Last()
    begin
        Initialize(100);
        OpenView_NoPart();
        Observer.Expect('opened on', '1');
        Observer.Expect('log of the open', '23: R1..20 R1 R1 C1');
        Observer.Expect('Last', 'Yes');
        Observer.Expect('shown after Last', '100');
        Observer.Expect('log of Last', '83: R20..100 R100 C100');
        Observer.Expect('log of Close', '0:');
        Observer.Verify();
    end;

    // CLAIM: Last() reads the rows from the window end to the last row, then the last row again and its OnAfterGetCurrRecord; OK runs no trigger, GetRecord and SetSelectionFilter give only the last row.
    [Test]
    [HandlerFunctions('LastThenOk_NoPart')]
    procedure NoPart_LookupVar_41Rows_Last()
    begin
        Initialize(41);
        Lookup_NoPart(false);
        Observer.Expect('editable', 'No');
        Observer.Expect('opened on', '1');
        Observer.Expect('log of the open', '23: R1..20 R1 R1 C1');
        Observer.Expect('Last', 'Yes');
        Observer.Expect('shown after Last', '41');
        Observer.Expect('log of Last', '24: R20..41 R41 C41');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log after OK', '0:');
        Observer.Expect('GetRecord', '41');
        Observer.Expect('selection count', '1');
        Observer.Expect('selection filter', 'Id: 41');
        Observer.Expect('selection first', '41');
        Observer.Expect('selection last', '41');
        Observer.Expect('log of the selection', '0:');
        Observer.Verify();
    end;

    // CLAIM: Last() reads the rows from the window end to the last row, then the last row again and its OnAfterGetCurrRecord; OK runs no trigger, GetRecord and SetSelectionFilter give only the last row.
    [Test]
    [HandlerFunctions('LastThenOk_NoPart')]
    procedure NoPart_LookupVar_61Rows_Last()
    begin
        Initialize(61);
        Lookup_NoPart(false);
        Observer.Expect('editable', 'No');
        Observer.Expect('opened on', '1');
        Observer.Expect('log of the open', '23: R1..20 R1 R1 C1');
        Observer.Expect('Last', 'Yes');
        Observer.Expect('shown after Last', '61');
        Observer.Expect('log of Last', '44: R20..61 R61 C61');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log after OK', '0:');
        Observer.Expect('GetRecord', '61');
        Observer.Expect('selection count', '1');
        Observer.Expect('selection filter', 'Id: 61');
        Observer.Expect('selection first', '61');
        Observer.Expect('selection last', '61');
        Observer.Expect('log of the selection', '0:');
        Observer.Verify();
    end;

    // CLAIM: Last() reads the rows from the window end to the last row, then the last row again and its OnAfterGetCurrRecord; OK runs no trigger, GetRecord and SetSelectionFilter give only the last row.
    [Test]
    [HandlerFunctions('LastThenOk_NoPart')]
    procedure NoPart_LookupVar_100Rows_Last()
    begin
        Initialize(100);
        Lookup_NoPart(false);
        Observer.Expect('editable', 'No');
        Observer.Expect('opened on', '1');
        Observer.Expect('log of the open', '23: R1..20 R1 R1 C1');
        Observer.Expect('Last', 'Yes');
        Observer.Expect('shown after Last', '100');
        Observer.Expect('log of Last', '83: R20..100 R100 C100');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log after OK', '0:');
        Observer.Expect('GetRecord', '100');
        Observer.Expect('selection count', '1');
        Observer.Expect('selection filter', 'Id: 100');
        Observer.Expect('selection first', '100');
        Observer.Expect('selection last', '100');
        Observer.Expect('log of the selection', '0:');
        Observer.Verify();
    end;

    // CLAIM: Last() reads the rows from the window end to the last row, then the last row again and its OnAfterGetCurrRecord; OK runs no trigger, GetRecord and SetSelectionFilter give only the last row.
    [Test]
    [HandlerFunctions('LastThenOk_NoPart')]
    procedure NoPart_LookupVarNotEditable_41Rows_Last()
    begin
        Initialize(41);
        Lookup_NoPart(true);
        Observer.Expect('editable', 'No');
        Observer.Expect('opened on', '1');
        Observer.Expect('log of the open', '23: R1..20 R1 R1 C1');
        Observer.Expect('Last', 'Yes');
        Observer.Expect('shown after Last', '41');
        Observer.Expect('log of Last', '24: R20..41 R41 C41');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log after OK', '0:');
        Observer.Expect('GetRecord', '41');
        Observer.Expect('selection count', '1');
        Observer.Expect('selection filter', 'Id: 41');
        Observer.Expect('selection first', '41');
        Observer.Expect('selection last', '41');
        Observer.Expect('log of the selection', '0:');
        Observer.Verify();
    end;

    // CLAIM: Last() reads the rows from the window end to the last row, then the last row again and its OnAfterGetCurrRecord; OK runs no trigger, GetRecord and SetSelectionFilter give only the last row.
    [Test]
    [HandlerFunctions('LastThenOk_NoPart')]
    procedure NoPart_LookupVarNotEditable_61Rows_Last()
    begin
        Initialize(61);
        Lookup_NoPart(true);
        Observer.Expect('editable', 'No');
        Observer.Expect('opened on', '1');
        Observer.Expect('log of the open', '23: R1..20 R1 R1 C1');
        Observer.Expect('Last', 'Yes');
        Observer.Expect('shown after Last', '61');
        Observer.Expect('log of Last', '44: R20..61 R61 C61');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log after OK', '0:');
        Observer.Expect('GetRecord', '61');
        Observer.Expect('selection count', '1');
        Observer.Expect('selection filter', 'Id: 61');
        Observer.Expect('selection first', '61');
        Observer.Expect('selection last', '61');
        Observer.Expect('log of the selection', '0:');
        Observer.Verify();
    end;

    // CLAIM: Last() reads the rows from the window end to the last row, then the last row again and its OnAfterGetCurrRecord; OK runs no trigger, GetRecord and SetSelectionFilter give only the last row.
    [Test]
    [HandlerFunctions('LastThenOk_NoPart')]
    procedure NoPart_LookupVarNotEditable_100Rows_Last()
    begin
        Initialize(100);
        Lookup_NoPart(true);
        Observer.Expect('editable', 'No');
        Observer.Expect('opened on', '1');
        Observer.Expect('log of the open', '23: R1..20 R1 R1 C1');
        Observer.Expect('Last', 'Yes');
        Observer.Expect('shown after Last', '100');
        Observer.Expect('log of Last', '83: R20..100 R100 C100');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log after OK', '0:');
        Observer.Expect('GetRecord', '100');
        Observer.Expect('selection count', '1');
        Observer.Expect('selection filter', 'Id: 100');
        Observer.Expect('selection first', '100');
        Observer.Expect('selection last', '100');
        Observer.Expect('log of the selection', '0:');
        Observer.Verify();
    end;

    // CLAIM: Last() reads the rows from the window end to the last row, then the last row again and its OnAfterGetCurrRecord, and the part follows.
    [Test]
    procedure Part_OpenView_41Rows_Last()
    begin
        Initialize(41);
        OpenView_Part();
        Observer.Expect('opened on', '1');
        Observer.Expect('log of the open', '25: R1..20 R1 R1 C1 P1 Q1');
        Observer.Expect('Last', 'Yes');
        Observer.Expect('shown after Last', '41');
        Observer.Expect('part after Last', '41');
        Observer.Expect('log of Last', '26: R20..41 R41 C41 P41 Q41');
        Observer.Expect('log of Close', '0:');
        Observer.Verify();
    end;

    // CLAIM: Last() reads the rows from the window end to the last row, then the last row again and its OnAfterGetCurrRecord, and the part follows.
    [Test]
    procedure Part_OpenView_61Rows_Last()
    begin
        Initialize(61);
        OpenView_Part();
        Observer.Expect('opened on', '1');
        Observer.Expect('log of the open', '25: R1..20 R1 R1 C1 P1 Q1');
        Observer.Expect('Last', 'Yes');
        Observer.Expect('shown after Last', '61');
        Observer.Expect('part after Last', '61');
        Observer.Expect('log of Last', '46: R20..61 R61 C61 P61 Q61');
        Observer.Expect('log of Close', '0:');
        Observer.Verify();
    end;

    // CLAIM: Last() reads the rows from the window end to the last row, then the last row again and its OnAfterGetCurrRecord, and the part follows.
    [Test]
    procedure Part_OpenView_100Rows_Last()
    begin
        Initialize(100);
        OpenView_Part();
        Observer.Expect('opened on', '1');
        Observer.Expect('log of the open', '25: R1..20 R1 R1 C1 P1 Q1');
        Observer.Expect('Last', 'Yes');
        Observer.Expect('shown after Last', '100');
        Observer.Expect('part after Last', '100');
        Observer.Expect('log of Last', '85: R20..100 R100 C100 P100 Q100');
        Observer.Expect('log of Close', '0:');
        Observer.Verify();
    end;

    // CLAIM: Last() reads the rows from the window end to the last row, then the last row again and its OnAfterGetCurrRecord, and the part follows; OK runs no trigger, GetRecord and SetSelectionFilter give only the last row.
    [Test]
    [HandlerFunctions('LastThenOk_Part')]
    procedure Part_LookupVar_41Rows_Last()
    begin
        Initialize(41);
        Lookup_Part(false);
        Observer.Expect('editable', 'No');
        Observer.Expect('opened on', '1');
        Observer.Expect('log of the open', '25: R1..20 R1 R1 C1 P1 Q1');
        Observer.Expect('Last', 'Yes');
        Observer.Expect('shown after Last', '41');
        Observer.Expect('part after Last', '41');
        Observer.Expect('log of Last', '26: R20..41 R41 C41 P41 Q41');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log after OK', '0:');
        Observer.Expect('GetRecord', '41');
        Observer.Expect('selection count', '1');
        Observer.Expect('selection filter', 'Id: 41');
        Observer.Expect('selection first', '41');
        Observer.Expect('selection last', '41');
        Observer.Expect('log of the selection', '0:');
        Observer.Verify();
    end;

    // CLAIM: Last() reads the rows from the window end to the last row, then the last row again and its OnAfterGetCurrRecord, and the part follows; OK runs no trigger, GetRecord and SetSelectionFilter give only the last row.
    [Test]
    [HandlerFunctions('LastThenOk_Part')]
    procedure Part_LookupVar_61Rows_Last()
    begin
        Initialize(61);
        Lookup_Part(false);
        Observer.Expect('editable', 'No');
        Observer.Expect('opened on', '1');
        Observer.Expect('log of the open', '25: R1..20 R1 R1 C1 P1 Q1');
        Observer.Expect('Last', 'Yes');
        Observer.Expect('shown after Last', '61');
        Observer.Expect('part after Last', '61');
        Observer.Expect('log of Last', '46: R20..61 R61 C61 P61 Q61');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log after OK', '0:');
        Observer.Expect('GetRecord', '61');
        Observer.Expect('selection count', '1');
        Observer.Expect('selection filter', 'Id: 61');
        Observer.Expect('selection first', '61');
        Observer.Expect('selection last', '61');
        Observer.Expect('log of the selection', '0:');
        Observer.Verify();
    end;

    // CLAIM: Last() reads the rows from the window end to the last row, then the last row again and its OnAfterGetCurrRecord, and the part follows; OK runs no trigger, GetRecord and SetSelectionFilter give only the last row.
    [Test]
    [HandlerFunctions('LastThenOk_Part')]
    procedure Part_LookupVar_100Rows_Last()
    begin
        Initialize(100);
        Lookup_Part(false);
        Observer.Expect('editable', 'No');
        Observer.Expect('opened on', '1');
        Observer.Expect('log of the open', '25: R1..20 R1 R1 C1 P1 Q1');
        Observer.Expect('Last', 'Yes');
        Observer.Expect('shown after Last', '100');
        Observer.Expect('part after Last', '100');
        Observer.Expect('log of Last', '85: R20..100 R100 C100 P100 Q100');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log after OK', '0:');
        Observer.Expect('GetRecord', '100');
        Observer.Expect('selection count', '1');
        Observer.Expect('selection filter', 'Id: 100');
        Observer.Expect('selection first', '100');
        Observer.Expect('selection last', '100');
        Observer.Expect('log of the selection', '0:');
        Observer.Verify();
    end;

    // CLAIM: Last() reads the rows from the window end to the last row, then the last row again and its OnAfterGetCurrRecord, and the part follows; OK runs no trigger, GetRecord and SetSelectionFilter give only the last row.
    [Test]
    [HandlerFunctions('LastThenOk_Part')]
    procedure Part_LookupVarNotEditable_41Rows_Last()
    begin
        Initialize(41);
        Lookup_Part(true);
        Observer.Expect('editable', 'No');
        Observer.Expect('opened on', '1');
        Observer.Expect('log of the open', '25: R1..20 R1 R1 C1 P1 Q1');
        Observer.Expect('Last', 'Yes');
        Observer.Expect('shown after Last', '41');
        Observer.Expect('part after Last', '41');
        Observer.Expect('log of Last', '26: R20..41 R41 C41 P41 Q41');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log after OK', '0:');
        Observer.Expect('GetRecord', '41');
        Observer.Expect('selection count', '1');
        Observer.Expect('selection filter', 'Id: 41');
        Observer.Expect('selection first', '41');
        Observer.Expect('selection last', '41');
        Observer.Expect('log of the selection', '0:');
        Observer.Verify();
    end;

    // CLAIM: Last() reads the rows from the window end to the last row, then the last row again and its OnAfterGetCurrRecord, and the part follows; OK runs no trigger, GetRecord and SetSelectionFilter give only the last row.
    [Test]
    [HandlerFunctions('LastThenOk_Part')]
    procedure Part_LookupVarNotEditable_61Rows_Last()
    begin
        Initialize(61);
        Lookup_Part(true);
        Observer.Expect('editable', 'No');
        Observer.Expect('opened on', '1');
        Observer.Expect('log of the open', '25: R1..20 R1 R1 C1 P1 Q1');
        Observer.Expect('Last', 'Yes');
        Observer.Expect('shown after Last', '61');
        Observer.Expect('part after Last', '61');
        Observer.Expect('log of Last', '46: R20..61 R61 C61 P61 Q61');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log after OK', '0:');
        Observer.Expect('GetRecord', '61');
        Observer.Expect('selection count', '1');
        Observer.Expect('selection filter', 'Id: 61');
        Observer.Expect('selection first', '61');
        Observer.Expect('selection last', '61');
        Observer.Expect('log of the selection', '0:');
        Observer.Verify();
    end;

    // CLAIM: Last() reads the rows from the window end to the last row, then the last row again and its OnAfterGetCurrRecord, and the part follows; OK runs no trigger, GetRecord and SetSelectionFilter give only the last row.
    [Test]
    [HandlerFunctions('LastThenOk_Part')]
    procedure Part_LookupVarNotEditable_100Rows_Last()
    begin
        Initialize(100);
        Lookup_Part(true);
        Observer.Expect('editable', 'No');
        Observer.Expect('opened on', '1');
        Observer.Expect('log of the open', '25: R1..20 R1 R1 C1 P1 Q1');
        Observer.Expect('Last', 'Yes');
        Observer.Expect('shown after Last', '100');
        Observer.Expect('part after Last', '100');
        Observer.Expect('log of Last', '85: R20..100 R100 C100 P100 Q100');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log after OK', '0:');
        Observer.Expect('GetRecord', '100');
        Observer.Expect('selection count', '1');
        Observer.Expect('selection filter', 'Id: 100');
        Observer.Expect('selection first', '100');
        Observer.Expect('selection last', '100');
        Observer.Expect('log of the selection', '0:');
        Observer.Verify();
    end;

    // CLAIM: Last() reads the rows from the window end to the last row, then the last row again and its OnAfterGetCurrRecord, and the part follows.
    [Test]
    procedure PartExt_OpenView_41Rows_Last()
    begin
        Initialize(41);
        OpenView_PartExt();
        Observer.Expect('opened on', '1');
        Observer.Expect('log of the open', '47: R1 E1 R2 E2 R3 E3 R4 E4 R5 E5 R6 E6 R7 E7 R8 E8 R9 E9 R10 E10 R11 E11 R12 E12 R13 E13 R14 E14 R15 E15 R16 E16 R17 E17 R18 E18 R19 E19 R20 E20 R1 E1 R1 E1 C1 P1 Q1');
        Observer.Expect('Last', 'Yes');
        Observer.Expect('shown after Last', '41');
        Observer.Expect('part after Last', '41');
        Observer.Expect('log of Last', '49: R20 E20 R21 E21 R22 E22 R23 E23 R24 E24 R25 E25 R26 E26 R27 E27 R28 E28 R29 E29 R30 E30 R31 E31 R32 E32 R33 E33 R34 E34 R35 E35 R36 E36 R37 E37 R38 E38 R39 E39 R40 E40 R41 E41 R41 E41 C41 P41 Q41');
        Observer.Expect('log of Close', '0:');
        Observer.Verify();
    end;

    // CLAIM: Last() reads the rows from the window end to the last row, then the last row again and its OnAfterGetCurrRecord, and the part follows.
    [Test]
    procedure PartExt_OpenView_61Rows_Last()
    begin
        Initialize(61);
        OpenView_PartExt();
        Observer.Expect('opened on', '1');
        Observer.Expect('log of the open', '47: R1 E1 R2 E2 R3 E3 R4 E4 R5 E5 R6 E6 R7 E7 R8 E8 R9 E9 R10 E10 R11 E11 R12 E12 R13 E13 R14 E14 R15 E15 R16 E16 R17 E17 R18 E18 R19 E19 R20 E20 R1 E1 R1 E1 C1 P1 Q1');
        Observer.Expect('Last', 'Yes');
        Observer.Expect('shown after Last', '61');
        Observer.Expect('part after Last', '61');
        Observer.Expect('log of Last', '89: R20 E20 R21 E21 R22 E22 R23 E23 R24 E24 R25 E25 R26 E26 R27 E27 R28 E28 R29 E29 R30 E30 R31 E31 R32 E32 R33 E33 R34 E34 R35 E35 R36 E36 R37 E37 R38 E38 R39 E39 R40 E40 R41 E41 R42 E42 R43 E43 R44 E44 R45 E45 R46 E46 R47 E47 R48 E48 R49 E49 R50 E50 R51 E51 R52 E52 R53 E53 R54 E54 R55 E55 R56 E56 R57 E57 R58 E58 R59 E59 R60 E60 R61 E61 R61 E61 C61 P61 Q61');
        Observer.Expect('log of Close', '0:');
        Observer.Verify();
    end;

    // CLAIM: Last() reads the rows from the window end to the last row, then the last row again and its OnAfterGetCurrRecord, and the part follows.
    [Test]
    procedure PartExt_OpenView_100Rows_Last()
    begin
        Initialize(100);
        OpenView_PartExt();
        Observer.Expect('opened on', '1');
        Observer.Expect('log of the open', '47: R1 E1 R2 E2 R3 E3 R4 E4 R5 E5 R6 E6 R7 E7 R8 E8 R9 E9 R10 E10 R11 E11 R12 E12 R13 E13 R14 E14 R15 E15 R16 E16 R17 E17 R18 E18 R19 E19 R20 E20 R1 E1 R1 E1 C1 P1 Q1');
        Observer.Expect('Last', 'Yes');
        Observer.Expect('shown after Last', '100');
        Observer.Expect('part after Last', '100');
        Observer.Expect('log of Last', '167: R20 E20 R21 E21 R22 E22 R23 E23 R24 E24 R25 E25 R26 E26 R27 E27 R28 E28 R29 E29 R30 E30 R31 E31 R32 E32 R33 E33 R34 E34 R35 E35 R36 E36 R37 E37 R38 E38 R39 E39 R40 E40 R41 E41 R42 E42 R43 E43 R44 E44 R45 E45 R46 E46 R47 E47 R48 E48 R49 E49 R50 E50 R51 E51 R52 E52 R53 E53 R54 E54 R55 E55 R56 E56 R57 E57 R58 E58 R59 E59 R60 E60 R61 E61 R62 E62 R63 E63 R64 E64 R65 E65 R66 E66 R67 E67 R68 E68 R69 E69 R70 E70 R71 E71 R72 E72 R73 E73 R74 E74 R75 E75 R76 E76 R77 E77 R78 E78 R79 E79 R80 E80 R81 E81 R82 E82 R83 E83 R84 E84 R85 E85 R86 E86 R87 E87 R88 E88 R89 E89 R90 E90 R91 E91 R92 E92 R93 E93 R94 E94 R95 E95 R96 E96 R97 E97 R98 E98 R99 E99 R100 E100 R100 E100 C100 P100 Q100');
        Observer.Expect('log of Close', '0:');
        Observer.Verify();
    end;

    // CLAIM: Last() reads the rows from the window end to the last row, then the last row again and its OnAfterGetCurrRecord, and the part follows; OK runs no trigger, GetRecord and SetSelectionFilter give only the last row.
    [Test]
    [HandlerFunctions('LastThenOk_PartExt')]
    procedure PartExt_LookupVar_41Rows_Last()
    begin
        Initialize(41);
        Lookup_PartExt(false);
        Observer.Expect('editable', 'No');
        Observer.Expect('opened on', '1');
        Observer.Expect('log of the open', '47: R1 E1 R2 E2 R3 E3 R4 E4 R5 E5 R6 E6 R7 E7 R8 E8 R9 E9 R10 E10 R11 E11 R12 E12 R13 E13 R14 E14 R15 E15 R16 E16 R17 E17 R18 E18 R19 E19 R20 E20 R1 E1 R1 E1 C1 P1 Q1');
        Observer.Expect('Last', 'Yes');
        Observer.Expect('shown after Last', '41');
        Observer.Expect('part after Last', '41');
        Observer.Expect('log of Last', '49: R20 E20 R21 E21 R22 E22 R23 E23 R24 E24 R25 E25 R26 E26 R27 E27 R28 E28 R29 E29 R30 E30 R31 E31 R32 E32 R33 E33 R34 E34 R35 E35 R36 E36 R37 E37 R38 E38 R39 E39 R40 E40 R41 E41 R41 E41 C41 P41 Q41');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log after OK', '0:');
        Observer.Expect('GetRecord', '41');
        Observer.Expect('selection count', '1');
        Observer.Expect('selection filter', 'Id: 41');
        Observer.Expect('selection first', '41');
        Observer.Expect('selection last', '41');
        Observer.Expect('log of the selection', '0:');
        Observer.Verify();
    end;

    // CLAIM: Last() reads the rows from the window end to the last row, then the last row again and its OnAfterGetCurrRecord, and the part follows; OK runs no trigger, GetRecord and SetSelectionFilter give only the last row.
    [Test]
    [HandlerFunctions('LastThenOk_PartExt')]
    procedure PartExt_LookupVar_61Rows_Last()
    begin
        Initialize(61);
        Lookup_PartExt(false);
        Observer.Expect('editable', 'No');
        Observer.Expect('opened on', '1');
        Observer.Expect('log of the open', '47: R1 E1 R2 E2 R3 E3 R4 E4 R5 E5 R6 E6 R7 E7 R8 E8 R9 E9 R10 E10 R11 E11 R12 E12 R13 E13 R14 E14 R15 E15 R16 E16 R17 E17 R18 E18 R19 E19 R20 E20 R1 E1 R1 E1 C1 P1 Q1');
        Observer.Expect('Last', 'Yes');
        Observer.Expect('shown after Last', '61');
        Observer.Expect('part after Last', '61');
        Observer.Expect('log of Last', '89: R20 E20 R21 E21 R22 E22 R23 E23 R24 E24 R25 E25 R26 E26 R27 E27 R28 E28 R29 E29 R30 E30 R31 E31 R32 E32 R33 E33 R34 E34 R35 E35 R36 E36 R37 E37 R38 E38 R39 E39 R40 E40 R41 E41 R42 E42 R43 E43 R44 E44 R45 E45 R46 E46 R47 E47 R48 E48 R49 E49 R50 E50 R51 E51 R52 E52 R53 E53 R54 E54 R55 E55 R56 E56 R57 E57 R58 E58 R59 E59 R60 E60 R61 E61 R61 E61 C61 P61 Q61');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log after OK', '0:');
        Observer.Expect('GetRecord', '61');
        Observer.Expect('selection count', '1');
        Observer.Expect('selection filter', 'Id: 61');
        Observer.Expect('selection first', '61');
        Observer.Expect('selection last', '61');
        Observer.Expect('log of the selection', '0:');
        Observer.Verify();
    end;

    // CLAIM: Last() reads the rows from the window end to the last row, then the last row again and its OnAfterGetCurrRecord, and the part follows; OK runs no trigger, GetRecord and SetSelectionFilter give only the last row.
    [Test]
    [HandlerFunctions('LastThenOk_PartExt')]
    procedure PartExt_LookupVar_100Rows_Last()
    begin
        Initialize(100);
        Lookup_PartExt(false);
        Observer.Expect('editable', 'No');
        Observer.Expect('opened on', '1');
        Observer.Expect('log of the open', '47: R1 E1 R2 E2 R3 E3 R4 E4 R5 E5 R6 E6 R7 E7 R8 E8 R9 E9 R10 E10 R11 E11 R12 E12 R13 E13 R14 E14 R15 E15 R16 E16 R17 E17 R18 E18 R19 E19 R20 E20 R1 E1 R1 E1 C1 P1 Q1');
        Observer.Expect('Last', 'Yes');
        Observer.Expect('shown after Last', '100');
        Observer.Expect('part after Last', '100');
        Observer.Expect('log of Last', '167: R20 E20 R21 E21 R22 E22 R23 E23 R24 E24 R25 E25 R26 E26 R27 E27 R28 E28 R29 E29 R30 E30 R31 E31 R32 E32 R33 E33 R34 E34 R35 E35 R36 E36 R37 E37 R38 E38 R39 E39 R40 E40 R41 E41 R42 E42 R43 E43 R44 E44 R45 E45 R46 E46 R47 E47 R48 E48 R49 E49 R50 E50 R51 E51 R52 E52 R53 E53 R54 E54 R55 E55 R56 E56 R57 E57 R58 E58 R59 E59 R60 E60 R61 E61 R62 E62 R63 E63 R64 E64 R65 E65 R66 E66 R67 E67 R68 E68 R69 E69 R70 E70 R71 E71 R72 E72 R73 E73 R74 E74 R75 E75 R76 E76 R77 E77 R78 E78 R79 E79 R80 E80 R81 E81 R82 E82 R83 E83 R84 E84 R85 E85 R86 E86 R87 E87 R88 E88 R89 E89 R90 E90 R91 E91 R92 E92 R93 E93 R94 E94 R95 E95 R96 E96 R97 E97 R98 E98 R99 E99 R100 E100 R100 E100 C100 P100 Q100');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log after OK', '0:');
        Observer.Expect('GetRecord', '100');
        Observer.Expect('selection count', '1');
        Observer.Expect('selection filter', 'Id: 100');
        Observer.Expect('selection first', '100');
        Observer.Expect('selection last', '100');
        Observer.Expect('log of the selection', '0:');
        Observer.Verify();
    end;

    // CLAIM: Last() reads the rows from the window end to the last row, then the last row again and its OnAfterGetCurrRecord, and the part follows; OK runs no trigger, GetRecord and SetSelectionFilter give only the last row.
    [Test]
    [HandlerFunctions('LastThenOk_PartExt')]
    procedure PartExt_LookupVarNotEditable_41Rows_Last()
    begin
        Initialize(41);
        Lookup_PartExt(true);
        Observer.Expect('editable', 'No');
        Observer.Expect('opened on', '1');
        Observer.Expect('log of the open', '47: R1 E1 R2 E2 R3 E3 R4 E4 R5 E5 R6 E6 R7 E7 R8 E8 R9 E9 R10 E10 R11 E11 R12 E12 R13 E13 R14 E14 R15 E15 R16 E16 R17 E17 R18 E18 R19 E19 R20 E20 R1 E1 R1 E1 C1 P1 Q1');
        Observer.Expect('Last', 'Yes');
        Observer.Expect('shown after Last', '41');
        Observer.Expect('part after Last', '41');
        Observer.Expect('log of Last', '49: R20 E20 R21 E21 R22 E22 R23 E23 R24 E24 R25 E25 R26 E26 R27 E27 R28 E28 R29 E29 R30 E30 R31 E31 R32 E32 R33 E33 R34 E34 R35 E35 R36 E36 R37 E37 R38 E38 R39 E39 R40 E40 R41 E41 R41 E41 C41 P41 Q41');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log after OK', '0:');
        Observer.Expect('GetRecord', '41');
        Observer.Expect('selection count', '1');
        Observer.Expect('selection filter', 'Id: 41');
        Observer.Expect('selection first', '41');
        Observer.Expect('selection last', '41');
        Observer.Expect('log of the selection', '0:');
        Observer.Verify();
    end;

    // CLAIM: Last() reads the rows from the window end to the last row, then the last row again and its OnAfterGetCurrRecord, and the part follows; OK runs no trigger, GetRecord and SetSelectionFilter give only the last row.
    [Test]
    [HandlerFunctions('LastThenOk_PartExt')]
    procedure PartExt_LookupVarNotEditable_61Rows_Last()
    begin
        Initialize(61);
        Lookup_PartExt(true);
        Observer.Expect('editable', 'No');
        Observer.Expect('opened on', '1');
        Observer.Expect('log of the open', '47: R1 E1 R2 E2 R3 E3 R4 E4 R5 E5 R6 E6 R7 E7 R8 E8 R9 E9 R10 E10 R11 E11 R12 E12 R13 E13 R14 E14 R15 E15 R16 E16 R17 E17 R18 E18 R19 E19 R20 E20 R1 E1 R1 E1 C1 P1 Q1');
        Observer.Expect('Last', 'Yes');
        Observer.Expect('shown after Last', '61');
        Observer.Expect('part after Last', '61');
        Observer.Expect('log of Last', '89: R20 E20 R21 E21 R22 E22 R23 E23 R24 E24 R25 E25 R26 E26 R27 E27 R28 E28 R29 E29 R30 E30 R31 E31 R32 E32 R33 E33 R34 E34 R35 E35 R36 E36 R37 E37 R38 E38 R39 E39 R40 E40 R41 E41 R42 E42 R43 E43 R44 E44 R45 E45 R46 E46 R47 E47 R48 E48 R49 E49 R50 E50 R51 E51 R52 E52 R53 E53 R54 E54 R55 E55 R56 E56 R57 E57 R58 E58 R59 E59 R60 E60 R61 E61 R61 E61 C61 P61 Q61');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log after OK', '0:');
        Observer.Expect('GetRecord', '61');
        Observer.Expect('selection count', '1');
        Observer.Expect('selection filter', 'Id: 61');
        Observer.Expect('selection first', '61');
        Observer.Expect('selection last', '61');
        Observer.Expect('log of the selection', '0:');
        Observer.Verify();
    end;

    // CLAIM: Last() reads the rows from the window end to the last row, then the last row again and its OnAfterGetCurrRecord, and the part follows; OK runs no trigger, GetRecord and SetSelectionFilter give only the last row.
    [Test]
    [HandlerFunctions('LastThenOk_PartExt')]
    procedure PartExt_LookupVarNotEditable_100Rows_Last()
    begin
        Initialize(100);
        Lookup_PartExt(true);
        Observer.Expect('editable', 'No');
        Observer.Expect('opened on', '1');
        Observer.Expect('log of the open', '47: R1 E1 R2 E2 R3 E3 R4 E4 R5 E5 R6 E6 R7 E7 R8 E8 R9 E9 R10 E10 R11 E11 R12 E12 R13 E13 R14 E14 R15 E15 R16 E16 R17 E17 R18 E18 R19 E19 R20 E20 R1 E1 R1 E1 C1 P1 Q1');
        Observer.Expect('Last', 'Yes');
        Observer.Expect('shown after Last', '100');
        Observer.Expect('part after Last', '100');
        Observer.Expect('log of Last', '167: R20 E20 R21 E21 R22 E22 R23 E23 R24 E24 R25 E25 R26 E26 R27 E27 R28 E28 R29 E29 R30 E30 R31 E31 R32 E32 R33 E33 R34 E34 R35 E35 R36 E36 R37 E37 R38 E38 R39 E39 R40 E40 R41 E41 R42 E42 R43 E43 R44 E44 R45 E45 R46 E46 R47 E47 R48 E48 R49 E49 R50 E50 R51 E51 R52 E52 R53 E53 R54 E54 R55 E55 R56 E56 R57 E57 R58 E58 R59 E59 R60 E60 R61 E61 R62 E62 R63 E63 R64 E64 R65 E65 R66 E66 R67 E67 R68 E68 R69 E69 R70 E70 R71 E71 R72 E72 R73 E73 R74 E74 R75 E75 R76 E76 R77 E77 R78 E78 R79 E79 R80 E80 R81 E81 R82 E82 R83 E83 R84 E84 R85 E85 R86 E86 R87 E87 R88 E88 R89 E89 R90 E90 R91 E91 R92 E92 R93 E93 R94 E94 R95 E95 R96 E96 R97 E97 R98 E98 R99 E99 R100 E100 R100 E100 C100 P100 Q100');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log after OK', '0:');
        Observer.Expect('GetRecord', '100');
        Observer.Expect('selection count', '1');
        Observer.Expect('selection filter', 'Id: 100');
        Observer.Expect('selection first', '100');
        Observer.Expect('selection last', '100');
        Observer.Expect('log of the selection', '0:');
        Observer.Verify();
    end;
}
