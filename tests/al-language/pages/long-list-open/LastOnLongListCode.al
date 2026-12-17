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
// Result: predicted; measuring (Observer.Finish): each cell lists its observations.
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

    [Test]
    procedure NoPart_OpenView_41Rows_Last()
    begin
        Initialize(41);
        OpenView_NoPart();
        Observer.Finish();
    end;

    [Test]
    procedure NoPart_OpenView_61Rows_Last()
    begin
        Initialize(61);
        OpenView_NoPart();
        Observer.Finish();
    end;

    [Test]
    procedure NoPart_OpenView_100Rows_Last()
    begin
        Initialize(100);
        OpenView_NoPart();
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('LastThenOk_NoPart')]
    procedure NoPart_LookupVar_41Rows_Last()
    begin
        Initialize(41);
        Lookup_NoPart(false);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('LastThenOk_NoPart')]
    procedure NoPart_LookupVar_61Rows_Last()
    begin
        Initialize(61);
        Lookup_NoPart(false);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('LastThenOk_NoPart')]
    procedure NoPart_LookupVar_100Rows_Last()
    begin
        Initialize(100);
        Lookup_NoPart(false);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('LastThenOk_NoPart')]
    procedure NoPart_LookupVarNotEditable_41Rows_Last()
    begin
        Initialize(41);
        Lookup_NoPart(true);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('LastThenOk_NoPart')]
    procedure NoPart_LookupVarNotEditable_61Rows_Last()
    begin
        Initialize(61);
        Lookup_NoPart(true);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('LastThenOk_NoPart')]
    procedure NoPart_LookupVarNotEditable_100Rows_Last()
    begin
        Initialize(100);
        Lookup_NoPart(true);
        Observer.Finish();
    end;

    [Test]
    procedure Part_OpenView_41Rows_Last()
    begin
        Initialize(41);
        OpenView_Part();
        Observer.Finish();
    end;

    [Test]
    procedure Part_OpenView_61Rows_Last()
    begin
        Initialize(61);
        OpenView_Part();
        Observer.Finish();
    end;

    [Test]
    procedure Part_OpenView_100Rows_Last()
    begin
        Initialize(100);
        OpenView_Part();
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('LastThenOk_Part')]
    procedure Part_LookupVar_41Rows_Last()
    begin
        Initialize(41);
        Lookup_Part(false);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('LastThenOk_Part')]
    procedure Part_LookupVar_61Rows_Last()
    begin
        Initialize(61);
        Lookup_Part(false);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('LastThenOk_Part')]
    procedure Part_LookupVar_100Rows_Last()
    begin
        Initialize(100);
        Lookup_Part(false);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('LastThenOk_Part')]
    procedure Part_LookupVarNotEditable_41Rows_Last()
    begin
        Initialize(41);
        Lookup_Part(true);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('LastThenOk_Part')]
    procedure Part_LookupVarNotEditable_61Rows_Last()
    begin
        Initialize(61);
        Lookup_Part(true);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('LastThenOk_Part')]
    procedure Part_LookupVarNotEditable_100Rows_Last()
    begin
        Initialize(100);
        Lookup_Part(true);
        Observer.Finish();
    end;

    [Test]
    procedure PartExt_OpenView_41Rows_Last()
    begin
        Initialize(41);
        OpenView_PartExt();
        Observer.Finish();
    end;

    [Test]
    procedure PartExt_OpenView_61Rows_Last()
    begin
        Initialize(61);
        OpenView_PartExt();
        Observer.Finish();
    end;

    [Test]
    procedure PartExt_OpenView_100Rows_Last()
    begin
        Initialize(100);
        OpenView_PartExt();
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('LastThenOk_PartExt')]
    procedure PartExt_LookupVar_41Rows_Last()
    begin
        Initialize(41);
        Lookup_PartExt(false);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('LastThenOk_PartExt')]
    procedure PartExt_LookupVar_61Rows_Last()
    begin
        Initialize(61);
        Lookup_PartExt(false);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('LastThenOk_PartExt')]
    procedure PartExt_LookupVar_100Rows_Last()
    begin
        Initialize(100);
        Lookup_PartExt(false);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('LastThenOk_PartExt')]
    procedure PartExt_LookupVarNotEditable_41Rows_Last()
    begin
        Initialize(41);
        Lookup_PartExt(true);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('LastThenOk_PartExt')]
    procedure PartExt_LookupVarNotEditable_61Rows_Last()
    begin
        Initialize(61);
        Lookup_PartExt(true);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('LastThenOk_PartExt')]
    procedure PartExt_LookupVarNotEditable_100Rows_Last()
    begin
        Initialize(100);
        Lookup_PartExt(true);
        Observer.Finish();
    end;
}
