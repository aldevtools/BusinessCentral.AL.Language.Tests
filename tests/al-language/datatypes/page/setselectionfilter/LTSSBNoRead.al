// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-setselectionfilter-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own tables 70927 70928, log 70936 (used only by test codeunit 70937), pages 70930 70931
// Probe: written against a local BC service tier (27.5, 28.5 and 29.0 gave the same values); every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: what the target record of SetSelectionFilter holds when the code does not read it afterwards (runner issue 10913). The call replaces
//   the filters of the target by a filter on the key of the selected row and leaves the buffer as it was: an empty target stays empty (fields,
//   FlowField and RecordId of key 0), an assigned buffer, a row read by Get or FindFirst, a calculated FlowField stay as they were. Find('=') on the
//   empty target finds nothing (key 0 is outside the filter); FindSet loads the selected row. Count is the selected rows. The marks of the target
//   are cleared and the selected row is marked (Mark() reports it for a buffer that holds the selected key, MarkedOnly stays No).
//   Cells: CurrPage of a List page (current row only; a TestPage cannot select several rows), CurrPage of a Card page, Page variable that is not run.
// BC versions: 27, 28 and 29 (measured locally)

table 70927 "LT SSB Item"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Qty; Integer) { }
        field(4; Amount; Decimal) { }
        field(5; Total; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT SSB Detail".Amount where("Item Id" = field(Id)));
        }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 70928 "LT SSB Detail"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; "Item Id"; Integer) { }
        field(3; Amount; Decimal) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 70936 "LT SSB Log"
{
    SingleInstance = true;

    var
        Names: List of [Text];
        Values: List of [Text];
        PreModeValue: Integer;
        ReadModeValue: Integer;

    procedure Setup(PreMode: Integer; ReadMode: Integer)
    begin
        PreModeValue := PreMode;
        ReadModeValue := ReadMode;
        Clear(Names);
        Clear(Values);
    end;

    procedure PreMode(): Integer
    begin
        exit(PreModeValue);
    end;

    procedure Add(Name: Text; Value: Text)
    begin
        Names.Add(Name);
        Values.Add(Value);
    end;

    procedure Flush(var Observer: Codeunit "Probe Observer")
    var
        i: Integer;
    begin
        for i := 1 to Names.Count() do
            Observer.Observe(Names.Get(i), Values.Get(i));
        Clear(Names);
        Clear(Values);
    end;

    procedure Seed()
    var
        Item: Record "LT SSB Item";
        Detail: Record "LT SSB Detail";
    begin
        Item.DeleteAll();
        Detail.DeleteAll();
        Item.Init(); Item.Id := 1; Item.Name := 'One'; Item.Qty := 10; Item.Amount := 1.5; Item.Insert();
        Item.Init(); Item.Id := 2; Item.Name := 'Two'; Item.Qty := 20; Item.Amount := 2.5; Item.Insert();
        Item.Init(); Item.Id := 3; Item.Name := 'Three'; Item.Qty := 30; Item.Amount := 3.5; Item.Insert();
        Detail.Init(); Detail.Id := 1; Detail."Item Id" := 2; Detail.Amount := 100; Detail.Insert();
        Detail.Init(); Detail.Id := 2; Detail."Item Id" := 2; Detail.Amount := 200; Detail.Insert();
        Detail.Init(); Detail.Id := 3; Detail."Item Id" := 3; Detail.Amount := 7; Detail.Insert();
    end;

    // pre mode: what the target holds before SetSelectionFilter
    // 0 empty, 1 buffer set by assignment (not in the table), 2 row 3 read by Get, 3 row 3 read and CalcFields(Total),
    // 4 filter Qty = 30 and empty buffer, 5 filter Id = 3 and row 3 read by FindFirst, 6 marked row 3 after Get
    // (7 is the page's own Rec, handled in the page)
    procedure Prefill(var Target: Record "LT SSB Item")
    begin
        case PreModeValue of
            1:
                begin
                    Target.Id := 99;
                    Target.Name := 'BUF';
                    Target.Qty := 7;
                    Target.Amount := 9.5;
                end;
            2:
                Target.Get(3);
            3:
                begin
                    Target.Get(3);
                    Target.CalcFields(Total);
                end;
            4:
                Target.SetRange(Qty, 30);
            5:
                begin
                    Target.SetRange(Id, 3);
                    Target.FindFirst();
                end;
            6:
                begin
                    Target.Get(3);
                    Target.Mark(true);
                end;
            8:
                Target.Get(2);
        end;
    end;

    procedure Describe(Tag: Text; var Target: Record "LT SSB Item"; Full: Boolean)
    var
        Found: Boolean;
    begin
        Add(Tag + ' id', Format(Target.Id));
        Add(Tag + ' name', Format(Target.Name));
        Add(Tag + ' qty', Format(Target.Qty));
        Add(Tag + ' amount', Format(Target.Amount));
        Add(Tag + ' total', Format(Target.Total));
        Add(Tag + ' recordid', Format(Target.RecordId));
        Add(Tag + ' filters', Target.GetFilters());
        Add(Tag + ' view', Target.GetView());
        Add(Tag + ' mark', Format(Target.Mark()));
        if not Full then
            exit;
        Add(Tag + ' count', Format(Target.Count()));
        Add(Tag + ' markedonly', Format(Target.MarkedOnly()));
        case ReadModeValue of
            1:
                begin
                    Found := Target.Find('=');
                    Add(Tag + ' find=', Format(Found));
                    Describe(Tag + ' afterfind=', Target, false);
                end;
            2:
                begin
                    Found := Target.FindSet();
                    Add(Tag + ' findset', Format(Found));
                    Describe(Tag + ' afterfindset', Target, false);
                end;
        end;
    end;
}

page 70930 "LT SSB List"
{
    PageType = List;
    ApplicationArea = All;
    SourceTable = "LT SSB Item";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Sel)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Target: Record "LT SSB Item";
                    Log: Codeunit "LT SSB Log";
                begin
                    if Log.PreMode() = 7 then begin
                        Log.Describe('pre', Rec, false);
                        CurrPage.SetSelectionFilter(Rec);
                        Log.Describe('post', Rec, true);
                    end else begin
                        Log.Prefill(Target);
                        Log.Describe('pre', Target, false);
                        CurrPage.SetSelectionFilter(Target);
                        Log.Describe('post', Target, true);
                    end;
                end;
            }
        }
    }
}

page 70931 "LT SSB Card"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT SSB Item";

    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Sel)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Target: Record "LT SSB Item";
                    Log: Codeunit "LT SSB Log";
                begin
                    Log.Prefill(Target);
                    Log.Describe('pre', Target, false);
                    CurrPage.SetSelectionFilter(Target);
                    Log.Describe('post', Target, true);
                end;
            }
        }
    }
}

codeunit 70937 "LT SSB Buffer"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure RunList(var Observer: Codeunit "Probe Observer"; PreMode: Integer; ReadMode: Integer)
    var
        Log: Codeunit "LT SSB Log";
        P: TestPage "LT SSB List";
    begin
        Log.Seed();
        Log.Setup(PreMode, ReadMode);
        P.OpenView();
        P.GoToKey(2);
        P.Sel.Invoke();
        Log.Flush(Observer);
    end;

    local procedure RunCard(var Observer: Codeunit "Probe Observer"; PreMode: Integer)
    var
        Log: Codeunit "LT SSB Log";
        P: TestPage "LT SSB Card";
    begin
        Log.Seed();
        Log.Setup(PreMode, 0);
        P.OpenView();
        P.GoToKey(2);
        P.Sel.Invoke();
        Log.Flush(Observer);
    end;

    local procedure RunPageVar(var Observer: Codeunit "Probe Observer"; PreMode: Integer; ReadMode: Integer)
    var
        Log: Codeunit "LT SSB Log";
        Pg: Page "LT SSB List";
        Target: Record "LT SSB Item";
    begin
        Log.Seed();
        Log.Setup(PreMode, ReadMode);
        Log.Prefill(Target);
        Log.Describe('pre', Target, false);
        Pg.SetSelectionFilter(Target);
        Log.Describe('post', Target, true);
        Log.Flush(Observer);
    end;


    [Test]
    procedure CurrPage_Empty_NoRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunList(Observer, 0, 0);
        Observer.Expect('pre id', '0');
        Observer.Expect('pre name', '');
        Observer.Expect('pre qty', '0');
        Observer.Expect('pre amount', '0');
        Observer.Expect('pre total', '0');
        Observer.Expect('pre recordid', 'LT SSB Item: 0');
        Observer.Expect('pre filters', '');
        Observer.Expect('pre view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('pre mark', 'No');
        Observer.Expect('post id', '0');
        Observer.Expect('post name', '');
        Observer.Expect('post qty', '0');
        Observer.Expect('post amount', '0');
        Observer.Expect('post total', '0');
        Observer.Expect('post recordid', 'LT SSB Item: 0');
        Observer.Expect('post filters', 'Id: 2');
        Observer.Expect('post view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(2))');
        Observer.Expect('post mark', 'No');
        Observer.Expect('post count', '1');
        Observer.Expect('post markedonly', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure CurrPage_AssignedBuffer_NoRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunList(Observer, 1, 0);
        Observer.Expect('pre id', '99');
        Observer.Expect('pre name', 'BUF');
        Observer.Expect('pre qty', '7');
        Observer.Expect('pre amount', '9.5');
        Observer.Expect('pre total', '0');
        Observer.Expect('pre recordid', 'LT SSB Item: 99');
        Observer.Expect('pre filters', '');
        Observer.Expect('pre view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('pre mark', 'No');
        Observer.Expect('post id', '99');
        Observer.Expect('post name', 'BUF');
        Observer.Expect('post qty', '7');
        Observer.Expect('post amount', '9.5');
        Observer.Expect('post total', '0');
        Observer.Expect('post recordid', 'LT SSB Item: 99');
        Observer.Expect('post filters', 'Id: 2');
        Observer.Expect('post view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(2))');
        Observer.Expect('post mark', 'No');
        Observer.Expect('post count', '1');
        Observer.Expect('post markedonly', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure CurrPage_GetOtherRow_NoRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunList(Observer, 2, 0);
        Observer.Expect('pre id', '3');
        Observer.Expect('pre name', 'Three');
        Observer.Expect('pre qty', '30');
        Observer.Expect('pre amount', '3.5');
        Observer.Expect('pre total', '0');
        Observer.Expect('pre recordid', 'LT SSB Item: 3');
        Observer.Expect('pre filters', '');
        Observer.Expect('pre view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('pre mark', 'No');
        Observer.Expect('post id', '3');
        Observer.Expect('post name', 'Three');
        Observer.Expect('post qty', '30');
        Observer.Expect('post amount', '3.5');
        Observer.Expect('post total', '0');
        Observer.Expect('post recordid', 'LT SSB Item: 3');
        Observer.Expect('post filters', 'Id: 2');
        Observer.Expect('post view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(2))');
        Observer.Expect('post mark', 'No');
        Observer.Expect('post count', '1');
        Observer.Expect('post markedonly', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure CurrPage_GetOtherRowCalcFields_NoRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunList(Observer, 3, 0);
        Observer.Expect('pre id', '3');
        Observer.Expect('pre name', 'Three');
        Observer.Expect('pre qty', '30');
        Observer.Expect('pre amount', '3.5');
        Observer.Expect('pre total', '7');
        Observer.Expect('pre recordid', 'LT SSB Item: 3');
        Observer.Expect('pre filters', '');
        Observer.Expect('pre view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('pre mark', 'No');
        Observer.Expect('post id', '3');
        Observer.Expect('post name', 'Three');
        Observer.Expect('post qty', '30');
        Observer.Expect('post amount', '3.5');
        Observer.Expect('post total', '7');
        Observer.Expect('post recordid', 'LT SSB Item: 3');
        Observer.Expect('post filters', 'Id: 2');
        Observer.Expect('post view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(2))');
        Observer.Expect('post mark', 'No');
        Observer.Expect('post count', '1');
        Observer.Expect('post markedonly', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure CurrPage_FilteredEmptyBuffer_NoRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunList(Observer, 4, 0);
        Observer.Expect('pre id', '0');
        Observer.Expect('pre name', '');
        Observer.Expect('pre qty', '0');
        Observer.Expect('pre amount', '0');
        Observer.Expect('pre total', '0');
        Observer.Expect('pre recordid', 'LT SSB Item: 0');
        Observer.Expect('pre filters', 'Qty: 30');
        Observer.Expect('pre view', 'VERSION(1) SORTING(Id) WHERE(Qty=FILTER(30))');
        Observer.Expect('pre mark', 'No');
        Observer.Expect('post id', '0');
        Observer.Expect('post name', '');
        Observer.Expect('post qty', '0');
        Observer.Expect('post amount', '0');
        Observer.Expect('post total', '0');
        Observer.Expect('post recordid', 'LT SSB Item: 0');
        Observer.Expect('post filters', 'Id: 2');
        Observer.Expect('post view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(2))');
        Observer.Expect('post mark', 'No');
        Observer.Expect('post count', '1');
        Observer.Expect('post markedonly', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure CurrPage_FilteredAndFindFirst_NoRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunList(Observer, 5, 0);
        Observer.Expect('pre id', '3');
        Observer.Expect('pre name', 'Three');
        Observer.Expect('pre qty', '30');
        Observer.Expect('pre amount', '3.5');
        Observer.Expect('pre total', '0');
        Observer.Expect('pre recordid', 'LT SSB Item: 3');
        Observer.Expect('pre filters', 'Id: 3');
        Observer.Expect('pre view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(3))');
        Observer.Expect('pre mark', 'No');
        Observer.Expect('post id', '3');
        Observer.Expect('post name', 'Three');
        Observer.Expect('post qty', '30');
        Observer.Expect('post amount', '3.5');
        Observer.Expect('post total', '0');
        Observer.Expect('post recordid', 'LT SSB Item: 3');
        Observer.Expect('post filters', 'Id: 2');
        Observer.Expect('post view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(2))');
        Observer.Expect('post mark', 'No');
        Observer.Expect('post count', '1');
        Observer.Expect('post markedonly', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure CurrPage_MarkedOtherRow_NoRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunList(Observer, 6, 0);
        Observer.Expect('pre id', '3');
        Observer.Expect('pre name', 'Three');
        Observer.Expect('pre qty', '30');
        Observer.Expect('pre amount', '3.5');
        Observer.Expect('pre total', '0');
        Observer.Expect('pre recordid', 'LT SSB Item: 3');
        Observer.Expect('pre filters', '');
        Observer.Expect('pre view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('pre mark', 'Yes');
        Observer.Expect('post id', '3');
        Observer.Expect('post name', 'Three');
        Observer.Expect('post qty', '30');
        Observer.Expect('post amount', '3.5');
        Observer.Expect('post total', '0');
        Observer.Expect('post recordid', 'LT SSB Item: 3');
        Observer.Expect('post filters', 'Id: 2');
        Observer.Expect('post view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(2))');
        Observer.Expect('post mark', 'No');
        Observer.Expect('post count', '1');
        Observer.Expect('post markedonly', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure CurrPage_PageRec_NoRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunList(Observer, 7, 0);
        Observer.Expect('pre id', '2');
        Observer.Expect('pre name', 'Two');
        Observer.Expect('pre qty', '20');
        Observer.Expect('pre amount', '2.5');
        Observer.Expect('pre total', '0');
        Observer.Expect('pre recordid', 'LT SSB Item: 2');
        Observer.Expect('pre filters', '');
        Observer.Expect('pre view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('pre mark', 'No');
        Observer.Expect('post id', '2');
        Observer.Expect('post name', 'Two');
        Observer.Expect('post qty', '20');
        Observer.Expect('post amount', '2.5');
        Observer.Expect('post total', '0');
        Observer.Expect('post recordid', 'LT SSB Item: 2');
        Observer.Expect('post filters', 'Id: 2');
        Observer.Expect('post view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(2))');
        Observer.Expect('post mark', 'Yes');
        Observer.Expect('post count', '1');
        Observer.Expect('post markedonly', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure CurrPage_Empty_FindEqual()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunList(Observer, 0, 1);
        Observer.Expect('pre id', '0');
        Observer.Expect('pre name', '');
        Observer.Expect('pre qty', '0');
        Observer.Expect('pre amount', '0');
        Observer.Expect('pre total', '0');
        Observer.Expect('pre recordid', 'LT SSB Item: 0');
        Observer.Expect('pre filters', '');
        Observer.Expect('pre view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('pre mark', 'No');
        Observer.Expect('post id', '0');
        Observer.Expect('post name', '');
        Observer.Expect('post qty', '0');
        Observer.Expect('post amount', '0');
        Observer.Expect('post total', '0');
        Observer.Expect('post recordid', 'LT SSB Item: 0');
        Observer.Expect('post filters', 'Id: 2');
        Observer.Expect('post view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(2))');
        Observer.Expect('post mark', 'No');
        Observer.Expect('post count', '1');
        Observer.Expect('post markedonly', 'No');
        Observer.Expect('post find=', 'No');
        Observer.Expect('post afterfind= id', '0');
        Observer.Expect('post afterfind= name', '');
        Observer.Expect('post afterfind= qty', '0');
        Observer.Expect('post afterfind= amount', '0');
        Observer.Expect('post afterfind= total', '0');
        Observer.Expect('post afterfind= recordid', 'LT SSB Item: 0');
        Observer.Expect('post afterfind= filters', 'Id: 2');
        Observer.Expect('post afterfind= view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(2))');
        Observer.Expect('post afterfind= mark', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure CurrPage_Empty_FindSet()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunList(Observer, 0, 2);
        Observer.Expect('pre id', '0');
        Observer.Expect('pre name', '');
        Observer.Expect('pre qty', '0');
        Observer.Expect('pre amount', '0');
        Observer.Expect('pre total', '0');
        Observer.Expect('pre recordid', 'LT SSB Item: 0');
        Observer.Expect('pre filters', '');
        Observer.Expect('pre view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('pre mark', 'No');
        Observer.Expect('post id', '0');
        Observer.Expect('post name', '');
        Observer.Expect('post qty', '0');
        Observer.Expect('post amount', '0');
        Observer.Expect('post total', '0');
        Observer.Expect('post recordid', 'LT SSB Item: 0');
        Observer.Expect('post filters', 'Id: 2');
        Observer.Expect('post view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(2))');
        Observer.Expect('post mark', 'No');
        Observer.Expect('post count', '1');
        Observer.Expect('post markedonly', 'No');
        Observer.Expect('post findset', 'Yes');
        Observer.Expect('post afterfindset id', '2');
        Observer.Expect('post afterfindset name', 'Two');
        Observer.Expect('post afterfindset qty', '20');
        Observer.Expect('post afterfindset amount', '2.5');
        Observer.Expect('post afterfindset total', '0');
        Observer.Expect('post afterfindset recordid', 'LT SSB Item: 2');
        Observer.Expect('post afterfindset filters', 'Id: 2');
        Observer.Expect('post afterfindset view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(2))');
        Observer.Expect('post afterfindset mark', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure CurrPage_GetOtherRow_FindEqual()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunList(Observer, 2, 1);
        Observer.Expect('pre id', '3');
        Observer.Expect('pre name', 'Three');
        Observer.Expect('pre qty', '30');
        Observer.Expect('pre amount', '3.5');
        Observer.Expect('pre total', '0');
        Observer.Expect('pre recordid', 'LT SSB Item: 3');
        Observer.Expect('pre filters', '');
        Observer.Expect('pre view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('pre mark', 'No');
        Observer.Expect('post id', '3');
        Observer.Expect('post name', 'Three');
        Observer.Expect('post qty', '30');
        Observer.Expect('post amount', '3.5');
        Observer.Expect('post total', '0');
        Observer.Expect('post recordid', 'LT SSB Item: 3');
        Observer.Expect('post filters', 'Id: 2');
        Observer.Expect('post view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(2))');
        Observer.Expect('post mark', 'No');
        Observer.Expect('post count', '1');
        Observer.Expect('post markedonly', 'No');
        Observer.Expect('post find=', 'No');
        Observer.Expect('post afterfind= id', '3');
        Observer.Expect('post afterfind= name', 'Three');
        Observer.Expect('post afterfind= qty', '30');
        Observer.Expect('post afterfind= amount', '3.5');
        Observer.Expect('post afterfind= total', '0');
        Observer.Expect('post afterfind= recordid', 'LT SSB Item: 3');
        Observer.Expect('post afterfind= filters', 'Id: 2');
        Observer.Expect('post afterfind= view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(2))');
        Observer.Expect('post afterfind= mark', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure CurrPage_GetOtherRow_FindSet()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunList(Observer, 2, 2);
        Observer.Expect('pre id', '3');
        Observer.Expect('pre name', 'Three');
        Observer.Expect('pre qty', '30');
        Observer.Expect('pre amount', '3.5');
        Observer.Expect('pre total', '0');
        Observer.Expect('pre recordid', 'LT SSB Item: 3');
        Observer.Expect('pre filters', '');
        Observer.Expect('pre view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('pre mark', 'No');
        Observer.Expect('post id', '3');
        Observer.Expect('post name', 'Three');
        Observer.Expect('post qty', '30');
        Observer.Expect('post amount', '3.5');
        Observer.Expect('post total', '0');
        Observer.Expect('post recordid', 'LT SSB Item: 3');
        Observer.Expect('post filters', 'Id: 2');
        Observer.Expect('post view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(2))');
        Observer.Expect('post mark', 'No');
        Observer.Expect('post count', '1');
        Observer.Expect('post markedonly', 'No');
        Observer.Expect('post findset', 'Yes');
        Observer.Expect('post afterfindset id', '2');
        Observer.Expect('post afterfindset name', 'Two');
        Observer.Expect('post afterfindset qty', '20');
        Observer.Expect('post afterfindset amount', '2.5');
        Observer.Expect('post afterfindset total', '0');
        Observer.Expect('post afterfindset recordid', 'LT SSB Item: 2');
        Observer.Expect('post afterfindset filters', 'Id: 2');
        Observer.Expect('post afterfindset view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(2))');
        Observer.Expect('post afterfindset mark', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure CurrPage_PageRec_FindEqual()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunList(Observer, 7, 1);
        Observer.Expect('pre id', '2');
        Observer.Expect('pre name', 'Two');
        Observer.Expect('pre qty', '20');
        Observer.Expect('pre amount', '2.5');
        Observer.Expect('pre total', '0');
        Observer.Expect('pre recordid', 'LT SSB Item: 2');
        Observer.Expect('pre filters', '');
        Observer.Expect('pre view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('pre mark', 'No');
        Observer.Expect('post id', '2');
        Observer.Expect('post name', 'Two');
        Observer.Expect('post qty', '20');
        Observer.Expect('post amount', '2.5');
        Observer.Expect('post total', '0');
        Observer.Expect('post recordid', 'LT SSB Item: 2');
        Observer.Expect('post filters', 'Id: 2');
        Observer.Expect('post view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(2))');
        Observer.Expect('post mark', 'Yes');
        Observer.Expect('post count', '1');
        Observer.Expect('post markedonly', 'No');
        Observer.Expect('post find=', 'Yes');
        Observer.Expect('post afterfind= id', '2');
        Observer.Expect('post afterfind= name', 'Two');
        Observer.Expect('post afterfind= qty', '20');
        Observer.Expect('post afterfind= amount', '2.5');
        Observer.Expect('post afterfind= total', '0');
        Observer.Expect('post afterfind= recordid', 'LT SSB Item: 2');
        Observer.Expect('post afterfind= filters', 'Id: 2');
        Observer.Expect('post afterfind= view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(2))');
        Observer.Expect('post afterfind= mark', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure CurrPage_PageRec_FindSet()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunList(Observer, 7, 2);
        Observer.Expect('pre id', '2');
        Observer.Expect('pre name', 'Two');
        Observer.Expect('pre qty', '20');
        Observer.Expect('pre amount', '2.5');
        Observer.Expect('pre total', '0');
        Observer.Expect('pre recordid', 'LT SSB Item: 2');
        Observer.Expect('pre filters', '');
        Observer.Expect('pre view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('pre mark', 'No');
        Observer.Expect('post id', '2');
        Observer.Expect('post name', 'Two');
        Observer.Expect('post qty', '20');
        Observer.Expect('post amount', '2.5');
        Observer.Expect('post total', '0');
        Observer.Expect('post recordid', 'LT SSB Item: 2');
        Observer.Expect('post filters', 'Id: 2');
        Observer.Expect('post view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(2))');
        Observer.Expect('post mark', 'Yes');
        Observer.Expect('post count', '1');
        Observer.Expect('post markedonly', 'No');
        Observer.Expect('post findset', 'Yes');
        Observer.Expect('post afterfindset id', '2');
        Observer.Expect('post afterfindset name', 'Two');
        Observer.Expect('post afterfindset qty', '20');
        Observer.Expect('post afterfindset amount', '2.5');
        Observer.Expect('post afterfindset total', '0');
        Observer.Expect('post afterfindset recordid', 'LT SSB Item: 2');
        Observer.Expect('post afterfindset filters', 'Id: 2');
        Observer.Expect('post afterfindset view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(2))');
        Observer.Expect('post afterfindset mark', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure CurrPage_GetSelectedRow_NoRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunList(Observer, 8, 0);
        Observer.Expect('pre id', '2');
        Observer.Expect('pre name', 'Two');
        Observer.Expect('pre qty', '20');
        Observer.Expect('pre amount', '2.5');
        Observer.Expect('pre total', '0');
        Observer.Expect('pre recordid', 'LT SSB Item: 2');
        Observer.Expect('pre filters', '');
        Observer.Expect('pre view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('pre mark', 'No');
        Observer.Expect('post id', '2');
        Observer.Expect('post name', 'Two');
        Observer.Expect('post qty', '20');
        Observer.Expect('post amount', '2.5');
        Observer.Expect('post total', '0');
        Observer.Expect('post recordid', 'LT SSB Item: 2');
        Observer.Expect('post filters', 'Id: 2');
        Observer.Expect('post view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(2))');
        Observer.Expect('post mark', 'Yes');
        Observer.Expect('post count', '1');
        Observer.Expect('post markedonly', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure CurrPage_GetSelectedRow_FindEqual()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunList(Observer, 8, 1);
        Observer.Expect('pre id', '2');
        Observer.Expect('pre name', 'Two');
        Observer.Expect('pre qty', '20');
        Observer.Expect('pre amount', '2.5');
        Observer.Expect('pre total', '0');
        Observer.Expect('pre recordid', 'LT SSB Item: 2');
        Observer.Expect('pre filters', '');
        Observer.Expect('pre view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('pre mark', 'No');
        Observer.Expect('post id', '2');
        Observer.Expect('post name', 'Two');
        Observer.Expect('post qty', '20');
        Observer.Expect('post amount', '2.5');
        Observer.Expect('post total', '0');
        Observer.Expect('post recordid', 'LT SSB Item: 2');
        Observer.Expect('post filters', 'Id: 2');
        Observer.Expect('post view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(2))');
        Observer.Expect('post mark', 'Yes');
        Observer.Expect('post count', '1');
        Observer.Expect('post markedonly', 'No');
        Observer.Expect('post find=', 'Yes');
        Observer.Expect('post afterfind= id', '2');
        Observer.Expect('post afterfind= name', 'Two');
        Observer.Expect('post afterfind= qty', '20');
        Observer.Expect('post afterfind= amount', '2.5');
        Observer.Expect('post afterfind= total', '0');
        Observer.Expect('post afterfind= recordid', 'LT SSB Item: 2');
        Observer.Expect('post afterfind= filters', 'Id: 2');
        Observer.Expect('post afterfind= view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(2))');
        Observer.Expect('post afterfind= mark', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure CurrPage_GetSelectedRow_FindSet()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunList(Observer, 8, 2);
        Observer.Expect('pre id', '2');
        Observer.Expect('pre name', 'Two');
        Observer.Expect('pre qty', '20');
        Observer.Expect('pre amount', '2.5');
        Observer.Expect('pre total', '0');
        Observer.Expect('pre recordid', 'LT SSB Item: 2');
        Observer.Expect('pre filters', '');
        Observer.Expect('pre view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('pre mark', 'No');
        Observer.Expect('post id', '2');
        Observer.Expect('post name', 'Two');
        Observer.Expect('post qty', '20');
        Observer.Expect('post amount', '2.5');
        Observer.Expect('post total', '0');
        Observer.Expect('post recordid', 'LT SSB Item: 2');
        Observer.Expect('post filters', 'Id: 2');
        Observer.Expect('post view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(2))');
        Observer.Expect('post mark', 'Yes');
        Observer.Expect('post count', '1');
        Observer.Expect('post markedonly', 'No');
        Observer.Expect('post findset', 'Yes');
        Observer.Expect('post afterfindset id', '2');
        Observer.Expect('post afterfindset name', 'Two');
        Observer.Expect('post afterfindset qty', '20');
        Observer.Expect('post afterfindset amount', '2.5');
        Observer.Expect('post afterfindset total', '0');
        Observer.Expect('post afterfindset recordid', 'LT SSB Item: 2');
        Observer.Expect('post afterfindset filters', 'Id: 2');
        Observer.Expect('post afterfindset view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(2))');
        Observer.Expect('post afterfindset mark', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure CardPage_Empty_NoRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCard(Observer, 0);
        Observer.Expect('pre id', '0');
        Observer.Expect('pre name', '');
        Observer.Expect('pre qty', '0');
        Observer.Expect('pre amount', '0');
        Observer.Expect('pre total', '0');
        Observer.Expect('pre recordid', 'LT SSB Item: 0');
        Observer.Expect('pre filters', '');
        Observer.Expect('pre view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('pre mark', 'No');
        Observer.Expect('post id', '0');
        Observer.Expect('post name', '');
        Observer.Expect('post qty', '0');
        Observer.Expect('post amount', '0');
        Observer.Expect('post total', '0');
        Observer.Expect('post recordid', 'LT SSB Item: 0');
        Observer.Expect('post filters', 'Id: 2');
        Observer.Expect('post view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(2))');
        Observer.Expect('post mark', 'No');
        Observer.Expect('post count', '1');
        Observer.Expect('post markedonly', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure CardPage_AssignedBuffer_NoRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCard(Observer, 1);
        Observer.Expect('pre id', '99');
        Observer.Expect('pre name', 'BUF');
        Observer.Expect('pre qty', '7');
        Observer.Expect('pre amount', '9.5');
        Observer.Expect('pre total', '0');
        Observer.Expect('pre recordid', 'LT SSB Item: 99');
        Observer.Expect('pre filters', '');
        Observer.Expect('pre view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('pre mark', 'No');
        Observer.Expect('post id', '99');
        Observer.Expect('post name', 'BUF');
        Observer.Expect('post qty', '7');
        Observer.Expect('post amount', '9.5');
        Observer.Expect('post total', '0');
        Observer.Expect('post recordid', 'LT SSB Item: 99');
        Observer.Expect('post filters', 'Id: 2');
        Observer.Expect('post view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(2))');
        Observer.Expect('post mark', 'No');
        Observer.Expect('post count', '1');
        Observer.Expect('post markedonly', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure PageVariable_Empty_NoRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunPageVar(Observer, 0, 0);
        Observer.Expect('pre id', '0');
        Observer.Expect('pre name', '');
        Observer.Expect('pre qty', '0');
        Observer.Expect('pre amount', '0');
        Observer.Expect('pre total', '0');
        Observer.Expect('pre recordid', 'LT SSB Item: 0');
        Observer.Expect('pre filters', '');
        Observer.Expect('pre view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('pre mark', 'No');
        Observer.Expect('post id', '0');
        Observer.Expect('post name', '');
        Observer.Expect('post qty', '0');
        Observer.Expect('post amount', '0');
        Observer.Expect('post total', '0');
        Observer.Expect('post recordid', 'LT SSB Item: 0');
        Observer.Expect('post filters', 'Id: 0');
        Observer.Expect('post view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(0))');
        Observer.Expect('post mark', 'No');
        Observer.Expect('post count', '0');
        Observer.Expect('post markedonly', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure PageVariable_GetOtherRow_NoRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunPageVar(Observer, 2, 0);
        Observer.Expect('pre id', '3');
        Observer.Expect('pre name', 'Three');
        Observer.Expect('pre qty', '30');
        Observer.Expect('pre amount', '3.5');
        Observer.Expect('pre total', '0');
        Observer.Expect('pre recordid', 'LT SSB Item: 3');
        Observer.Expect('pre filters', '');
        Observer.Expect('pre view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('pre mark', 'No');
        Observer.Expect('post id', '3');
        Observer.Expect('post name', 'Three');
        Observer.Expect('post qty', '30');
        Observer.Expect('post amount', '3.5');
        Observer.Expect('post total', '0');
        Observer.Expect('post recordid', 'LT SSB Item: 3');
        Observer.Expect('post filters', 'Id: 0');
        Observer.Expect('post view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(0))');
        Observer.Expect('post mark', 'No');
        Observer.Expect('post count', '0');
        Observer.Expect('post markedonly', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure PageVariable_Empty_FindSet()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunPageVar(Observer, 0, 2);
        Observer.Expect('pre id', '0');
        Observer.Expect('pre name', '');
        Observer.Expect('pre qty', '0');
        Observer.Expect('pre amount', '0');
        Observer.Expect('pre total', '0');
        Observer.Expect('pre recordid', 'LT SSB Item: 0');
        Observer.Expect('pre filters', '');
        Observer.Expect('pre view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('pre mark', 'No');
        Observer.Expect('post id', '0');
        Observer.Expect('post name', '');
        Observer.Expect('post qty', '0');
        Observer.Expect('post amount', '0');
        Observer.Expect('post total', '0');
        Observer.Expect('post recordid', 'LT SSB Item: 0');
        Observer.Expect('post filters', 'Id: 0');
        Observer.Expect('post view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(0))');
        Observer.Expect('post mark', 'No');
        Observer.Expect('post count', '0');
        Observer.Expect('post markedonly', 'No');
        Observer.Expect('post findset', 'No');
        Observer.Expect('post afterfindset id', '0');
        Observer.Expect('post afterfindset name', '');
        Observer.Expect('post afterfindset qty', '0');
        Observer.Expect('post afterfindset amount', '0');
        Observer.Expect('post afterfindset total', '0');
        Observer.Expect('post afterfindset recordid', 'LT SSB Item: 0');
        Observer.Expect('post afterfindset filters', 'Id: 0');
        Observer.Expect('post afterfindset view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(0))');
        Observer.Expect('post afterfindset mark', 'No');
        Observer.Verify();
    end;
}
