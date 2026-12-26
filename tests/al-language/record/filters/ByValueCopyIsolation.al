// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-readisolation-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-setloadfields-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-passing-parameters
// Scope: in-scope (Cloud)
// local object: own tables with a FlowField and a second key, a table extension, a page, a report, an interface and event
//   publishers are what is under test: the kinds of object that hand a record on by value or take it
// Fixtures used: Probe Observer (codeunit 69160); own tables 82803-82805, table extension 82800, page 82800, reports 82800-82801,
//   codeunits 82800-82802 and 82808-82811
// Probe: written against al-runner issue 6924 (an outside suite).
// Area: what a by-value Record parameter holds of the caller's ReadIsolation level, filters, key and loaded fields. Every test
//   reads the caller before the hand-off, the copy, and the caller after it. No field of a record is read before its
//   AreFieldsLoaded state.
//   - Loaded_*: SetLoadFields, key (Status, Name), two filters, a FindSet loop run to its end, then a hand-off. Callers: codeunit
//     (local and global record), table procedure on Rec and on a local record, another table, page (local record and Rec),
//     report, table extension. First use of the copy: SetCurrentKey for every caller; SetRange, CalcFields, Count, GetFilters
//     and an event with a var parameter for the page.
//   - Iso_*: the levels Default, ReadCommitted, UpdLock, RepeatableRead, ReadUncommitted and LockTable with two filters; with no
//     filter only UpdLock, ReadUncommitted and LockTable; with one filter only UpdLock. With UpdLock: a copy of a copy, by var, a
//     table procedure and an event subscriber as callee, and a temporary source.
//   - OneFilters_*, ThreeFilters_*, FiveFilters_*: an interface, a page, a report and a table extension as callee, with 1, 3 and
//     5 filters on the caller: in the *_UpdLock tests with UpdLock, in the *_Loaded tests with SetLoadFields and level Default.
//   - TempParam_*: a temporary parameter. Variant_*: a Variant parameter read by RecordRef.GetTable, assigned to a record,
//     passed on to a Record parameter. Interface_*, *Callee_*, *Caller_*, OwnTable*: the kind of object on either side.
//   - DataItem_*: a report data item hands itself on, to a codeunit, to the report's own
//     procedure, to another instance of the report and from a nested data item.
//   - AutoCalc_*: SetAutoCalcFields on the caller's record.
//   ByValueReadIsolationCopy.al has the levels set by a table procedure with a local procedure as callee.
// Result: the values are in the assertions. In short, a by-value Record parameter reads ReadIsolation Default and no filters, and
//   the caller keeps its level and view. A Variant parameter read by RecordRef.GetTable keeps the caller's level and filters.
// BC versions: 27, 28, 29

table 82803 "REC BVL Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[20]) { }
        field(3; Status; Option) { OptionMembers = Open,Posted; }
        field(4; Amount; Decimal) { }
        field(5; Doc; Code[10]) { }
        field(6; Total; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("REC BVL Line".Amount where("Row Id" = field(Id)));
        }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(ByStatusName; Status, Name) { }
    }

    procedure HandRec(Use: Text; var Reading: Text)
    var
        Callee: Codeunit "REC BVL Callee";
    begin
        Callee.Take(Rec, Use, Reading);
    end;

    procedure HandLocalLoaded(Use: Text; Level: Text; var Reading: Text)
    var
        Row: Record "REC BVL Row";
        Callee: Codeunit "REC BVL Callee";
        Tools: Codeunit "REC BVL Tools";
    begin
        Tools.LoadedLoop(Row, Level);
        Reading := 'before ' + Tools.State(Row) + ' | ';
        Callee.Take(Row, Use, Reading);
        Reading += ' | after ' + Tools.State(Row);
    end;

    procedure HandRecToOwnLocal(Use: Text; var Reading: Text)
    begin
        OwnTake(Rec, Use, Reading);
    end;

    procedure LocalToOwnTable(Level: Text; Loaded: Boolean; var Reading: Text)
    var
        Row: Record "REC BVL Row";
        Tools: Codeunit "REC BVL Tools";
    begin
        if Loaded then
            Tools.LoadedLoop(Row, Level)
        else
            Tools.Prepare(Row, Level);
        Reading := 'before ' + Tools.State(Row) + ' | ';
        OwnTake(Row, Tools.UseFor(Loaded), Reading);
        Reading += ' | after ' + Tools.State(Row);
    end;

    procedure LocalToCodeunit(Level: Text; Loaded: Boolean; var Reading: Text)
    var
        Row: Record "REC BVL Row";
        Tools: Codeunit "REC BVL Tools";
        Callee: Codeunit "REC BVL Callee";
    begin
        if Loaded then
            Tools.LoadedLoop(Row, Level)
        else
            Tools.Prepare(Row, Level);
        Reading := 'before ' + Tools.State(Row) + ' | ';
        Callee.Take(Row, Tools.UseFor(Loaded), Reading);
        Reading += ' | after ' + Tools.State(Row);
    end;

    local procedure OwnTake(Row: Record "REC BVL Row"; Use: Text; var Reading: Text)
    var
        Tools: Codeunit "REC BVL Tools";
    begin
        Tools.UseCopy(Row, Use, Reading);
    end;

    procedure SetUpdLock()
    begin
        Rec.ReadIsolation(IsolationLevel::UpdLock);
    end;

    procedure TakeInTable(Row: Record "REC BVL Row"; Use: Text; var Reading: Text)
    var
        Tools: Codeunit "REC BVL Tools";
    begin
        Tools.UseCopy(Row, Use, Reading);
    end;
}

table 82804 "REC BVL Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Row Id"; Integer) { }
        field(2; "Line No."; Integer) { }
        field(3; Amount; Decimal) { }
    }

    keys
    {
        key(PK; "Row Id", "Line No.") { Clustered = true; }
    }
}

table 82805 "REC BVL Other"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    procedure HandLocalLoaded(Use: Text; Level: Text; var Reading: Text)
    var
        Row: Record "REC BVL Row";
        Callee: Codeunit "REC BVL Callee";
        Tools: Codeunit "REC BVL Tools";
    begin
        Tools.LoadedLoop(Row, Level);
        Reading := 'before ' + Tools.State(Row) + ' | ';
        Callee.Take(Row, Use, Reading);
        Reading += ' | after ' + Tools.State(Row);
    end;
}

tableextension 82800 "REC BVL Row Ext" extends "REC BVL Row"
{
    procedure HandRecExt(Use: Text; var Reading: Text)
    var
        Callee: Codeunit "REC BVL Callee";
    begin
        Callee.Take(Rec, Use, Reading);
    end;

    procedure TakeInExt(Row: Record "REC BVL Row"; Use: Text; var Reading: Text)
    var
        Tools: Codeunit "REC BVL Tools";
    begin
        Tools.UseCopy(Row, Use, Reading);
    end;
}

page 82800 "REC BVL Page"
{
    PageType = List;
    SourceTable = "REC BVL Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
            }
        }
    }

    procedure HandLocalLoaded(Use: Text; Level: Text; var Reading: Text)
    var
        Row: Record "REC BVL Row";
        Callee: Codeunit "REC BVL Callee";
        Tools: Codeunit "REC BVL Tools";
    begin
        Tools.LoadedLoop(Row, Level);
        Reading := 'before ' + Tools.State(Row) + ' | ';
        Callee.Take(Row, Use, Reading);
        Reading += ' | after ' + Tools.State(Row);
    end;

    procedure HandRecLoaded(Use: Text; Level: Text; var Reading: Text)
    var
        Callee: Codeunit "REC BVL Callee";
        Tools: Codeunit "REC BVL Tools";
    begin
        Tools.LoadedLoop(Rec, Level);
        Reading := 'before ' + Tools.State(Rec) + ' | ';
        Callee.Take(Rec, Use, Reading);
        Reading += ' | after ' + Tools.State(Rec);
    end;

    procedure HandLocalFound(Level: Text; var Reading: Text)
    var
        Row: Record "REC BVL Row";
        Callee: Codeunit "REC BVL Callee";
        Tools: Codeunit "REC BVL Tools";
    begin
        Tools.Prepare(Row, Level);
        Reading := 'before ' + Tools.State(Row) + ' | ';
        Callee.Take(Row, 'CalcFields', Reading);
        Reading += ' | after ' + Tools.State(Row);
    end;

    procedure HandRecFound(Level: Text; var Reading: Text)
    var
        Callee: Codeunit "REC BVL Callee";
        Tools: Codeunit "REC BVL Tools";
    begin
        Tools.Prepare(Rec, Level);
        Reading := 'before ' + Tools.State(Rec) + ' | ';
        Callee.Take(Rec, 'CalcFields', Reading);
        Reading += ' | after ' + Tools.State(Rec);
    end;

    procedure Take(Row: Record "REC BVL Row"; Use: Text; var Reading: Text)
    var
        Tools: Codeunit "REC BVL Tools";
    begin
        Tools.UseCopy(Row, Use, Reading);
    end;
}

report 82800 "REC BVL Report"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Item; "REC BVL Row")
        {
            DataItemTableView = sorting(Status, Name) where(Status = const(Posted));

            trigger OnPreDataItem()
            var
                Log: Codeunit "REC BVL Log";
            begin
                if Log.GetLoaded() then
                    Item.SetLoadFields(Doc);
                if Log.GetLevel() = 'UpdLock' then
                    Item.ReadIsolation(IsolationLevel::UpdLock);
                Item.SetRange(Name, 'C', 'D');
            end;

            trigger OnAfterGetRecord()
            var
                Callee: Codeunit "REC BVL Callee";
                Tools: Codeunit "REC BVL Tools";
                Log: Codeunit "REC BVL Log";
                Reading: Text;
                OtherInstance: Report "REC BVL Report";
            begin
                Reading := 'before ' + Tools.State(Item) + ' | ';
                if Log.GetOther() then
                    OtherInstance.Take(Item, Log.GetUse(), Reading)
                else if Log.GetOwn() then
                    Take(Item, Log.GetUse(), Reading)
                else
                    Callee.Take(Item, Log.GetUse(), Reading);
                Reading += ' | after ' + Tools.State(Item) + ' | ';
                Log.Add(Reading);
            end;
        }
    }

    procedure HandLocalLoaded(Use: Text; Level: Text; var Reading: Text)
    var
        Row: Record "REC BVL Row";
        Callee: Codeunit "REC BVL Callee";
        Tools: Codeunit "REC BVL Tools";
    begin
        Tools.LoadedLoop(Row, Level);
        Reading := 'before ' + Tools.State(Row) + ' | ';
        Callee.Take(Row, Use, Reading);
        Reading += ' | after ' + Tools.State(Row);
    end;

    procedure HandLocalFound(Level: Text; var Reading: Text)
    var
        Row: Record "REC BVL Row";
        Callee: Codeunit "REC BVL Callee";
        Tools: Codeunit "REC BVL Tools";
    begin
        Tools.Prepare(Row, Level);
        Reading := 'before ' + Tools.State(Row) + ' | ';
        Callee.Take(Row, 'CalcFields', Reading);
        Reading += ' | after ' + Tools.State(Row);
    end;

    procedure Take(Row: Record "REC BVL Row"; Use: Text; var Reading: Text)
    var
        Tools: Codeunit "REC BVL Tools";
    begin
        Tools.UseCopy(Row, Use, Reading);
    end;
}

// Two data items: the nested one is handed by value.
report 82801 "REC BVL Nested Report"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Head; "REC BVL Row")
        {
            DataItemTableView = sorting(Id) where(Id = const(1));

            dataitem(Item; "REC BVL Row")
            {
                DataItemTableView = sorting(Status, Name) where(Status = const(Posted));

                trigger OnPreDataItem()
                var
                    Log: Codeunit "REC BVL Log";
                begin
                    if Log.GetLoaded() then
                        Item.SetLoadFields(Doc);
                    if Log.GetLevel() = 'UpdLock' then
                        Item.ReadIsolation(IsolationLevel::UpdLock);
                    Item.SetRange(Name, 'C', 'D');
                end;

                trigger OnAfterGetRecord()
                var
                    Callee: Codeunit "REC BVL Callee";
                    Tools: Codeunit "REC BVL Tools";
                    Log: Codeunit "REC BVL Log";
                    Reading: Text;
                begin
                    Reading := 'before ' + Tools.State(Item) + ' | ';
                    if Log.GetOwn() then
                        Take(Item, Log.GetUse(), Reading)
                    else
                        Callee.Take(Item, Log.GetUse(), Reading);
                    Reading += ' | after ' + Tools.State(Item) + ' | ';
                    Log.Add(Reading);
                end;
            }
        }
    }

    local procedure Take(Row: Record "REC BVL Row"; Use: Text; var Reading: Text)
    var
        Tools: Codeunit "REC BVL Tools";
    begin
        Tools.UseCopy(Row, Use, Reading);
    end;
}

interface "REC BVL Taker"
{
    procedure Take(Row: Record "REC BVL Row"; Use: Text; var Reading: Text);
}

codeunit 82800 "REC BVL Impl" implements "REC BVL Taker"
{
    procedure Take(Row: Record "REC BVL Row"; Use: Text; var Reading: Text)
    var
        Tools: Codeunit "REC BVL Tools";
    begin
        Tools.UseCopy(Row, Use, Reading);
    end;
}

codeunit 82801 "REC BVL Callee"
{
    procedure Take(Row: Record "REC BVL Row"; Use: Text; var Reading: Text)
    var
        Tools: Codeunit "REC BVL Tools";
    begin
        Tools.UseCopy(Row, Use, Reading);
    end;

    procedure TakeAndPassOn(Row: Record "REC BVL Row"; Use: Text; var Reading: Text)
    begin
        Take(Row, Use, Reading);
    end;

    procedure TakeTemp(Row: Record "REC BVL Row" temporary; Use: Text; var Reading: Text)
    var
        Tools: Codeunit "REC BVL Tools";
    begin
        Tools.UseCopy(Row, Use, Reading);
    end;

    procedure TakeVariant(Value: Variant; var Reading: Text)
    var
        Ref: RecordRef;
        Tools: Codeunit "REC BVL Tools";
    begin
        Ref.GetTable(Value);
        Reading += 'copy ' + Tools.RefState(Ref);
    end;

    procedure TakeVariantAssign(Value: Variant; var Reading: Text)
    var
        Row: Record "REC BVL Row";
        Tools: Codeunit "REC BVL Tools";
    begin
        Row := Value;
        Reading += 'assigned ' + Tools.State(Row) + ' n=' + Format(Row.Count());
    end;

    procedure TakeVariantOn(Value: Variant; var Reading: Text)
    begin
        Take(Value, 'CalcFields', Reading);
    end;
}

codeunit 82802 "REC BVL Tools"
{
    // The view, the load fields and the loop that runs to its end; the record keeps the last row.
    procedure LoadedLoop(var Row: Record "REC BVL Row"; Level: Text)
    begin
        Row.SetCurrentKey(Status, Name);
        Row.SetRange(Status, Row.Status::Posted);
        Row.SetRange(Name, 'A', 'D');
        Row.SetLoadFields(Doc);
        SetLevel(Row, Level);
        if Row.FindSet() then
            repeat
            until Row.Next() = 0;
    end;

    procedure Prepare(var Row: Record "REC BVL Row"; Level: Text)
    begin
        Row.SetRange(Status, Row.Status::Posted);
        Row.SetRange(Name, 'A', 'D');
        SetLevel(Row, Level);
        Row.FindFirst();
    end;

    // One, three or five filters, each on a Normal field and each met by the rows 2, 3 and 5.
    procedure Narrow(var Row: Record "REC BVL Row"; Count: Integer)
    begin
        Row.SetRange(Status, Row.Status::Posted);
        if Count >= 3 then begin
            Row.SetRange(Name, 'A', 'D');
            Row.SetRange(Id, 1, 5);
        end;
        if Count = 5 then begin
            Row.SetRange(Amount, 0, 100);
            Row.SetRange(Doc, 'D1', 'D5');
        end;
    end;

    procedure PrepareCount(var Row: Record "REC BVL Row"; Count: Integer; Level: Text)
    begin
        Narrow(Row, Count);
        SetLevel(Row, Level);
        Row.FindFirst();
    end;

    procedure LoadedCount(var Row: Record "REC BVL Row"; Count: Integer; Level: Text)
    begin
        Row.SetCurrentKey(Status, Name);
        Narrow(Row, Count);
        Row.SetLoadFields(Doc);
        SetLevel(Row, Level);
        if Row.FindSet() then
            repeat
            until Row.Next() = 0;
    end;

    procedure SetLevel(var Row: Record "REC BVL Row"; Level: Text)
    begin
        if Level = 'UpdLock' then
            Row.ReadIsolation(IsolationLevel::UpdLock);
    end;

    procedure UseFor(Loaded: Boolean): Text
    begin
        if Loaded then
            exit('Key');
        exit('CalcFields');
    end;

    // The first statement on the copy is Use; the loaded state is read before the first field read of the copy.
    procedure UseCopy(var Row: Record "REC BVL Row"; Use: Text; var Reading: Text)
    begin
        case Use of
            'Key':
                Row.SetCurrentKey(Status, Name);
            'Range':
                Row.SetRange(Status, Row.Status::Open);
            'CalcFields':
                Row.CalcFields(Total);
            'Count':
                Reading += 'count=' + Format(Row.Count()) + ' ';
            'Filters':
                Reading += 'filters={' + Row.GetFilters() + '} ';
            'Event':
                begin
                    OnBeforeUse(Row, Reading);
                    Row.SetCurrentKey(Status, Name);
                end;
        end;
        Reading += 'copy ' + State(Row);
        Reading += ' id=' + Format(Row.Id) + ' total now=' + Format(Row.Total) + ' n=' + Format(Row.Count());
        if Row.FindFirst() then
            Reading += ' first=' + Format(Row.Id) + ' amount=' + Format(Row.Amount) + ' total found=' + Format(Row.Total);
    end;

    // No field is read here: the loaded state is what the platform holds before any field read.
    procedure State(var Row: Record "REC BVL Row"): Text
    begin
        exit('iso=' + Format(Row.ReadIsolation()) + ' f={' + Row.GetFilters() + '} grp=' + Format(Row.FilterGroup())
            + ' key=' + Row.CurrentKey() + ' asc=' + Format(Row.Ascending()) + ' doc loaded=' + Format(Row.AreFieldsLoaded(Row.Doc))
            + ' amount loaded=' + Format(Row.AreFieldsLoaded(Row.Amount)));
    end;

    procedure RefState(var Ref: RecordRef): Text
    begin
        exit('iso=' + Format(Ref.ReadIsolation()) + ' f={' + Ref.GetFilters() + '} grp=' + Format(Ref.FilterGroup())
            + ' key=' + Ref.CurrentKey() + ' doc loaded=' + Format(Ref.AreFieldsLoaded(5))
            + ' amount loaded=' + Format(Ref.AreFieldsLoaded(4)) + ' n=' + Format(Ref.Count()));
    end;

    [IntegrationEvent(false, false)]
    local procedure OnBeforeUse(var Row: Record "REC BVL Row"; var Reading: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnHandByValue(Row: Record "REC BVL Row"; Use: Text; var Reading: Text)
    begin
    end;
}

// What the data item of "REC BVL Report" is to do, and what it read.
codeunit 82808 "REC BVL Log"
{
    SingleInstance = true;

    var
        Buffer: Text;
        Use: Text;
        Level: Text;
        Loaded: Boolean;
        Own: Boolean;
        Other: Boolean;

    procedure SetOther()
    begin
        Other := true;
    end;

    procedure GetOther(): Boolean
    begin
        exit(Other);
    end;

    procedure SetOwn()
    begin
        Own := true;
    end;

    procedure GetOwn(): Boolean
    begin
        exit(Own);
    end;

    procedure Start(NewUse: Text; NewLevel: Text; NewLoaded: Boolean)
    begin
        Buffer := '';
        Use := NewUse;
        Level := NewLevel;
        Loaded := NewLoaded;
        Own := false;
        Other := false;
    end;

    procedure Add(More: Text)
    begin
        Buffer += More;
    end;

    procedure Get(): Text
    begin
        exit(Buffer);
    end;

    procedure GetUse(): Text
    begin
        exit(Use);
    end;

    procedure GetLevel(): Text
    begin
        exit(Level);
    end;

    procedure GetLoaded(): Boolean
    begin
        exit(Loaded);
    end;
}

codeunit 82809 "REC BVL Subscriber"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"REC BVL Tools", 'OnBeforeUse', '', false, false)]
    local procedure BeforeUse(var Row: Record "REC BVL Row"; var Reading: Text)
    begin
        // No field of Row is read here: the copy's state is read after the event.
        Reading += 'event ';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"REC BVL Tools", 'OnHandByValue', '', false, false)]
    local procedure HandByValue(Row: Record "REC BVL Row"; Use: Text; var Reading: Text)
    var
        Tools: Codeunit "REC BVL Tools";
    begin
        Tools.UseCopy(Row, Use, Reading);
    end;
}

codeunit 82810 "REC BVL Caller"
{
    var
        GlobalRow: Record "REC BVL Row";

    procedure HandLocalLoaded(Use: Text; Level: Text; var Reading: Text)
    var
        Row: Record "REC BVL Row";
        Callee: Codeunit "REC BVL Callee";
        Tools: Codeunit "REC BVL Tools";
    begin
        Tools.LoadedLoop(Row, Level);
        Reading := 'before ' + Tools.State(Row) + ' | ';
        Callee.Take(Row, Use, Reading);
        Reading += ' | after ' + Tools.State(Row);
    end;

    procedure HandGlobalLoaded(Use: Text; Level: Text; var Reading: Text)
    var
        Callee: Codeunit "REC BVL Callee";
        Tools: Codeunit "REC BVL Tools";
    begin
        Tools.LoadedLoop(GlobalRow, Level);
        Reading := 'before ' + Tools.State(GlobalRow) + ' | ';
        Callee.Take(GlobalRow, Use, Reading);
        Reading += ' | after ' + Tools.State(GlobalRow);
    end;
}

codeunit 82811 "REC BVL Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    // Rows: 1 Open E 10, 2 Posted D 20, 3 Posted C 30, 4 Open B 40, 5 Posted A 50. Lines: two per row, the amounts Id and 100.
    local procedure Seed()
    var
        Row: Record "REC BVL Row";
        Line: Record "REC BVL Line";
        i: Integer;
    begin
        Row.DeleteAll();
        Line.DeleteAll();
        for i := 1 to 5 do begin
            Row.Init();
            Row.Id := i;
            Row.Name := CopyStr('EDCBA', i, 1);
            if i in [2, 3, 5] then
                Row.Status := Row.Status::Posted
            else
                Row.Status := Row.Status::Open;
            Row.Amount := i * 10;
            Row.Doc := 'D' + Format(i);
            Row.Insert();
            Line.Init();
            Line."Row Id" := i;
            Line."Line No." := 1;
            Line.Amount := i;
            Line.Insert();
            Line."Line No." := 2;
            Line.Amount := 100;
            Line.Insert();
        end;
    end;

    // One observation per part of the reading: the caller before the hand-off, the copy, the caller after it.
    local procedure Note(Reading: Text)
    var
        Parts: List of [Text];
        Part: Text;
        Separator: Text;
        i: Integer;
    begin
        Separator := ' | ';
        Parts := Reading.Split(Separator);
        foreach Part in Parts do
            if Part <> '' then begin
                i += 1;
                case i mod 3 of
                    1:
                        Observer.Observe('before', Part);
                    2:
                        Observer.Observe('copy', Part);
                    0:
                        Observer.Observe('after', Part);
                end;
            end;
    end;

    local procedure SeedTemp(var Row: Record "REC BVL Row" temporary)
    begin
        Seed();
        Row.Id := 6;
        Row.Name := 'F';
        Row.Status := Row.Status::Open;
        Row.Amount := 60;
        Row.Insert();
        Row.Id := 7;
        Row.Name := 'C';
        Row.Status := Row.Status::Posted;
        Row.Amount := 70;
        Row.Insert();
        Row.Id := 8;
        Row.Name := 'B';
        Row.Amount := 80;
        Row.Insert();
    end;

    local procedure TempParam(Level: Text; Filtered: Boolean; Loaded: Boolean)
    var
        Row: Record "REC BVL Row" temporary;
        Tools: Codeunit "REC BVL Tools";
        Callee: Codeunit "REC BVL Callee";
        Reading: Text;
    begin
        SeedTemp(Row);
        if Filtered then begin
            Row.SetRange(Status, Row.Status::Posted);
            Row.SetRange(Name, 'A', 'C');
        end;
        if Loaded then
            Row.SetLoadFields(Doc);
        Tools.SetLevel(Row, Level);
        Row.FindLast();
        Reading := 'before ' + Tools.State(Row) + ' | ';
        Callee.TakeTemp(Row, 'CalcFields', Reading);
        Reading += ' | after ' + Tools.State(Row);
        Note(Reading);
    end;

    local procedure VariantCell(Level: Text; Loaded: Boolean; How: Text)
    var
        Row: Record "REC BVL Row";
        Ref: RecordRef;
        Tools: Codeunit "REC BVL Tools";
        Callee: Codeunit "REC BVL Callee";
        Reading: Text;
    begin
        Seed();
        if Loaded then
            Tools.LoadedLoop(Row, Level)
        else
            Tools.Prepare(Row, Level);
        Reading := 'before ' + Tools.State(Row) + ' | ';
        case How of
            'Ref':
                Callee.TakeVariant(Row, Reading);
            'Assign':
                Callee.TakeVariantAssign(Row, Reading);
            'On':
                Callee.TakeVariantOn(Row, Reading);
            'Direct':
                begin
                    Ref.GetTable(Row);
                    Reading += 'ref ' + Tools.RefState(Ref);
                end;
        end;
        Reading += ' | after ' + Tools.State(Row);
        Note(Reading);
    end;

    local procedure Callee_Cell(Kind: Text; Level: Text; Loaded: Boolean)
    var
        Row: Record "REC BVL Row";
        Tools: Codeunit "REC BVL Tools";
        Impl: Codeunit "REC BVL Impl";
        CalleePage: Page "REC BVL Page";
        CalleeReport: Report "REC BVL Report";
        Taker: Interface "REC BVL Taker";
        Reading: Text;
    begin
        Seed();
        if Loaded then
            Tools.LoadedLoop(Row, Level)
        else
            Tools.Prepare(Row, Level);
        Reading := 'before ' + Tools.State(Row) + ' | ';
        case Kind of
            'Interface':
                begin
                    Taker := Impl;
                    Taker.Take(Row, Tools.UseFor(Loaded), Reading);
                end;
            'Page':
                CalleePage.Take(Row, Tools.UseFor(Loaded), Reading);
            'Report':
                CalleeReport.Take(Row, Tools.UseFor(Loaded), Reading);
            'Table':
                Row.TakeInTable(Row, Tools.UseFor(Loaded), Reading);
            'TableExt':
                Row.TakeInExt(Row, Tools.UseFor(Loaded), Reading);
        end;
        Reading += ' | after ' + Tools.State(Row);
        Note(Reading);
    end;

    local procedure OwnTable(How: Text; Level: Text; Loaded: Boolean)
    var
        Row: Record "REC BVL Row";
        Tools: Codeunit "REC BVL Tools";
        Reading: Text;
    begin
        Seed();
        case How of
            'Own':
                Row.LocalToOwnTable(Level, Loaded, Reading);
            'Codeunit':
                Row.LocalToCodeunit(Level, Loaded, Reading);
            'Rec':
                begin
                    if Loaded then
                        Tools.LoadedLoop(Row, Level)
                    else
                        Tools.Prepare(Row, Level);
                    Reading := 'before ' + Tools.State(Row) + ' | ';
                    Row.HandRecToOwnLocal(Tools.UseFor(Loaded), Reading);
                    Reading += ' | after ' + Tools.State(Row);
                end;
        end;
        Note(Reading);
    end;

    local procedure DataItemOwn(Level: Text; Loaded: Boolean)
    var
        Log: Codeunit "REC BVL Log";
        CallerReport: Report "REC BVL Report";
    begin
        Seed();
        Log.Start('Key', Level, Loaded);
        Log.SetOwn();
        CallerReport.Run();
        Note(Log.Get());
    end;

    local procedure DataItemOther(Level: Text; Loaded: Boolean)
    var
        Log: Codeunit "REC BVL Log";
        CallerReport: Report "REC BVL Report";
    begin
        Seed();
        Log.Start('Key', Level, Loaded);
        Log.SetOther();
        CallerReport.Run();
        Note(Log.Get());
    end;

    local procedure NestedItem(Level: Text; Loaded: Boolean)
    var
        Log: Codeunit "REC BVL Log";
        CallerReport: Report "REC BVL Nested Report";
    begin
        Seed();
        Log.Start('Key', Level, Loaded);
        CallerReport.Run();
        Note(Log.Get());
    end;

    local procedure NestedOwn(Level: Text; Loaded: Boolean)
    var
        Log: Codeunit "REC BVL Log";
        CallerReport: Report "REC BVL Nested Report";
    begin
        Seed();
        Log.Start('Key', Level, Loaded);
        Log.SetOwn();
        CallerReport.Run();
        Note(Log.Get());
    end;

    local procedure DataItem(Use: Text; Level: Text; Loaded: Boolean)
    var
        Log: Codeunit "REC BVL Log";
        CallerReport: Report "REC BVL Report";
    begin
        Seed();
        Log.Start(Use, Level, Loaded);
        CallerReport.Run();
        Note(Log.Get());
    end;

    local procedure AutoCalc(Level: Text; Loaded: Boolean)
    var
        Row: Record "REC BVL Row";
        Tools: Codeunit "REC BVL Tools";
        Callee: Codeunit "REC BVL Callee";
        Reading: Text;
    begin
        Seed();
        Row.SetAutoCalcFields(Total);
        if Loaded then
            Tools.LoadedLoop(Row, Level)
        else
            Tools.Prepare(Row, Level);
        Reading := 'before ' + Tools.State(Row) + ' | ';
        Callee.Take(Row, 'Key', Reading);
        Reading += ' | after ' + Tools.State(Row) + ' total=' + Format(Row.Total);
        Note(Reading);
    end;

    [Test]
    procedure Loaded_Codeunit_Key()
    var
        Caller: Codeunit "REC BVL Caller";
        Reading: Text;
    begin
        Seed();
        Caller.HandLocalLoaded('Key', '', Reading);
        Note(Reading);
        Observer.Expect('before', 'before iso=Default f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No id=2 total now=0 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=Default f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Verify();
    end;

    [Test]
    procedure Loaded_TableRec_Key()
    var
        Row: Record "REC BVL Row";
        Tools: Codeunit "REC BVL Tools";
        Reading: Text;
    begin
        Seed();
        Tools.LoadedLoop(Row, '');
        Reading := 'before ' + Tools.State(Row) + ' | ';
        Row.HandRec('Key', Reading);
        Reading += ' | after ' + Tools.State(Row);
        Note(Reading);
        Observer.Expect('before', 'before iso=Default f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No id=2 total now=0 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=Default f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Verify();
    end;

    [Test]
    procedure Loaded_TableLocal_Key()
    var
        Row: Record "REC BVL Row";
        Reading: Text;
    begin
        Seed();
        Row.HandLocalLoaded('Key', '', Reading);
        Note(Reading);
        Observer.Expect('before', 'before iso=Default f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No id=2 total now=0 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=Default f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Verify();
    end;

    [Test]
    procedure Loaded_Page_Key()
    var
        CallerPage: Page "REC BVL Page";
        Reading: Text;
    begin
        Seed();
        CallerPage.HandLocalLoaded('Key', '', Reading);
        Note(Reading);
        Observer.Expect('before', 'before iso=Default f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No id=2 total now=0 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=Default f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Verify();
    end;

    [Test]
    procedure Loaded_Page_Range()
    var
        CallerPage: Page "REC BVL Page";
        Reading: Text;
    begin
        Seed();
        CallerPage.HandLocalLoaded('Range', '', Reading);
        Note(Reading);
        Observer.Expect('before', 'before iso=Default f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('copy', 'copy iso=Default f={Status: Open} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=No id=2 total now=0 n=2 first=1 amount=10 total found=0');
        Observer.Expect('after', 'after iso=Default f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Verify();
    end;

    [Test]
    procedure Loaded_Page_CalcFields()
    var
        CallerPage: Page "REC BVL Page";
        Reading: Text;
    begin
        Seed();
        CallerPage.HandLocalLoaded('CalcFields', '', Reading);
        Note(Reading);
        Observer.Expect('before', 'before iso=Default f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=No id=2 total now=102 n=5 first=1 amount=10 total found=0');
        Observer.Expect('after', 'after iso=Default f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Verify();
    end;

    [Test]
    procedure Loaded_Page_Count()
    var
        CallerPage: Page "REC BVL Page";
        Reading: Text;
    begin
        Seed();
        CallerPage.HandLocalLoaded('Count', '', Reading);
        Note(Reading);
        Observer.Expect('before', 'before iso=Default f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('copy', 'count=5 copy iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=No id=2 total now=0 n=5 first=1 amount=10 total found=0');
        Observer.Expect('after', 'after iso=Default f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Verify();
    end;

    [Test]
    procedure Loaded_Page_Filters()
    var
        CallerPage: Page "REC BVL Page";
        Reading: Text;
    begin
        Seed();
        CallerPage.HandLocalLoaded('Filters', '', Reading);
        Note(Reading);
        Observer.Expect('before', 'before iso=Default f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('copy', 'filters={} copy iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=No id=2 total now=0 n=5 first=1 amount=10 total found=0');
        Observer.Expect('after', 'after iso=Default f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Verify();
    end;

    [Test]
    procedure Loaded_Page_Event()
    var
        CallerPage: Page "REC BVL Page";
        Reading: Text;
    begin
        Seed();
        CallerPage.HandLocalLoaded('Event', '', Reading);
        Note(Reading);
        Observer.Expect('before', 'before iso=Default f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('copy', 'event copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No id=2 total now=0 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=Default f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Verify();
    end;

    [Test]
    procedure Loaded_Report_Key()
    var
        CallerReport: Report "REC BVL Report";
        Reading: Text;
    begin
        Seed();
        CallerReport.HandLocalLoaded('Key', '', Reading);
        Note(Reading);
        Observer.Expect('before', 'before iso=Default f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No id=2 total now=0 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=Default f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Verify();
    end;

    [Test]
    procedure Loaded_TableExt_Key()
    var
        Row: Record "REC BVL Row";
        Tools: Codeunit "REC BVL Tools";
        Reading: Text;
    begin
        Seed();
        Tools.LoadedLoop(Row, '');
        Reading := 'before ' + Tools.State(Row) + ' | ';
        Row.HandRecExt('Key', Reading);
        Reading += ' | after ' + Tools.State(Row);
        Note(Reading);
        Observer.Expect('before', 'before iso=Default f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No id=2 total now=0 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=Default f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Verify();
    end;

    [Test]
    procedure Loaded_CodeunitGlobal_Key()
    var
        Caller: Codeunit "REC BVL Caller";
        Reading: Text;
    begin
        Seed();
        Caller.HandGlobalLoaded('Key', '', Reading);
        Note(Reading);
        Observer.Expect('before', 'before iso=Default f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No id=2 total now=0 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=Default f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Verify();
    end;

    [Test]
    procedure Loaded_OtherTable_Key()
    var
        Other: Record "REC BVL Other";
        Reading: Text;
    begin
        Seed();
        Other.HandLocalLoaded('Key', '', Reading);
        Note(Reading);
        Observer.Expect('before', 'before iso=Default f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No id=2 total now=0 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=Default f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Verify();
    end;

    [Test]
    procedure Loaded_PageRec_Key()
    var
        CallerPage: Page "REC BVL Page";
        Reading: Text;
    begin
        Seed();
        CallerPage.HandRecLoaded('Key', '', Reading);
        Note(Reading);
        Observer.Expect('before', 'before iso=Default f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No id=2 total now=0 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=Default f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Verify();
    end;

    [Test]
    procedure Iso_Default_TwoFilters()
    var
        Row: Record "REC BVL Row";
        Tools: Codeunit "REC BVL Tools";
        Callee: Codeunit "REC BVL Callee";
        Reading: Text;
    begin
        Seed();
        Row.SetRange(Status, Row.Status::Posted);
        Row.SetRange(Name, 'A', 'D');
        Row.ReadIsolation(IsolationLevel::Default);
        Row.FindFirst();
        Reading := 'before ' + Tools.State(Row) + ' | ';
        Callee.Take(Row, 'CalcFields', Reading);
        Reading += ' | after ' + Tools.State(Row);
        Note(Reading);
        Observer.Expect('before', 'before iso=Default f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=2 total now=102 n=5 first=1 amount=10 total found=0');
        Observer.Expect('after', 'after iso=Default f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Iso_ReadCommitted_TwoFilters()
    var
        Row: Record "REC BVL Row";
        Tools: Codeunit "REC BVL Tools";
        Callee: Codeunit "REC BVL Callee";
        Reading: Text;
    begin
        Seed();
        Row.SetRange(Status, Row.Status::Posted);
        Row.SetRange(Name, 'A', 'D');
        Row.ReadIsolation(IsolationLevel::ReadCommitted);
        Row.FindFirst();
        Reading := 'before ' + Tools.State(Row) + ' | ';
        Callee.Take(Row, 'CalcFields', Reading);
        Reading += ' | after ' + Tools.State(Row);
        Note(Reading);
        Observer.Expect('before', 'before iso=ReadCommitted f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=2 total now=102 n=5 first=1 amount=10 total found=0');
        Observer.Expect('after', 'after iso=ReadCommitted f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Iso_UpdLock_TwoFilters()
    var
        Row: Record "REC BVL Row";
        Tools: Codeunit "REC BVL Tools";
        Callee: Codeunit "REC BVL Callee";
        Reading: Text;
    begin
        Seed();
        Row.SetRange(Status, Row.Status::Posted);
        Row.SetRange(Name, 'A', 'D');
        Row.ReadIsolation(IsolationLevel::UpdLock);
        Row.FindFirst();
        Reading := 'before ' + Tools.State(Row) + ' | ';
        Callee.Take(Row, 'CalcFields', Reading);
        Reading += ' | after ' + Tools.State(Row);
        Note(Reading);
        Observer.Expect('before', 'before iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=2 total now=102 n=5 first=1 amount=10 total found=0');
        Observer.Expect('after', 'after iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Iso_RepeatableRead_TwoFilters()
    var
        Row: Record "REC BVL Row";
        Tools: Codeunit "REC BVL Tools";
        Callee: Codeunit "REC BVL Callee";
        Reading: Text;
    begin
        Seed();
        Row.SetRange(Status, Row.Status::Posted);
        Row.SetRange(Name, 'A', 'D');
        Row.ReadIsolation(IsolationLevel::RepeatableRead);
        Row.FindFirst();
        Reading := 'before ' + Tools.State(Row) + ' | ';
        Callee.Take(Row, 'CalcFields', Reading);
        Reading += ' | after ' + Tools.State(Row);
        Note(Reading);
        Observer.Expect('before', 'before iso=RepeatableRead f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=2 total now=102 n=5 first=1 amount=10 total found=0');
        Observer.Expect('after', 'after iso=RepeatableRead f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Iso_ReadUncommitted_TwoFilters()
    var
        Row: Record "REC BVL Row";
        Tools: Codeunit "REC BVL Tools";
        Callee: Codeunit "REC BVL Callee";
        Reading: Text;
    begin
        Seed();
        Row.SetRange(Status, Row.Status::Posted);
        Row.SetRange(Name, 'A', 'D');
        Row.ReadIsolation(IsolationLevel::ReadUncommitted);
        Row.FindFirst();
        Reading := 'before ' + Tools.State(Row) + ' | ';
        Callee.Take(Row, 'CalcFields', Reading);
        Reading += ' | after ' + Tools.State(Row);
        Note(Reading);
        Observer.Expect('before', 'before iso=ReadUncommitted f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=2 total now=102 n=5 first=1 amount=10 total found=0');
        Observer.Expect('after', 'after iso=ReadUncommitted f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Iso_UpdLock_NoFilter()
    var
        Row: Record "REC BVL Row";
        Tools: Codeunit "REC BVL Tools";
        Callee: Codeunit "REC BVL Callee";
        Reading: Text;
    begin
        Seed();
        Row.ReadIsolation(IsolationLevel::UpdLock);
        Row.FindFirst();
        Reading := 'before ' + Tools.State(Row) + ' | ';
        Callee.Take(Row, 'CalcFields', Reading);
        Reading += ' | after ' + Tools.State(Row);
        Note(Reading);
        Observer.Expect('before', 'before iso=UpdLock f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=1 total now=101 n=5 first=1 amount=10 total found=0');
        Observer.Expect('after', 'after iso=UpdLock f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Iso_ReadUncommitted_NoFilter()
    var
        Row: Record "REC BVL Row";
        Tools: Codeunit "REC BVL Tools";
        Callee: Codeunit "REC BVL Callee";
        Reading: Text;
    begin
        Seed();
        Row.ReadIsolation(IsolationLevel::ReadUncommitted);
        Row.FindFirst();
        Reading := 'before ' + Tools.State(Row) + ' | ';
        Callee.Take(Row, 'CalcFields', Reading);
        Reading += ' | after ' + Tools.State(Row);
        Note(Reading);
        Observer.Expect('before', 'before iso=ReadUncommitted f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=1 total now=101 n=5 first=1 amount=10 total found=0');
        Observer.Expect('after', 'after iso=ReadUncommitted f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Iso_UpdLock_OneFilter()
    var
        Row: Record "REC BVL Row";
        Tools: Codeunit "REC BVL Tools";
        Callee: Codeunit "REC BVL Callee";
        Reading: Text;
    begin
        Seed();
        Row.SetRange(Status, Row.Status::Posted);
        Row.ReadIsolation(IsolationLevel::UpdLock);
        Row.FindFirst();
        Reading := 'before ' + Tools.State(Row) + ' | ';
        Callee.Take(Row, 'CalcFields', Reading);
        Reading += ' | after ' + Tools.State(Row);
        Note(Reading);
        Observer.Expect('before', 'before iso=UpdLock f={Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=2 total now=102 n=5 first=1 amount=10 total found=0');
        Observer.Expect('after', 'after iso=UpdLock f={Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Iso_UpdLock_TableProcedure()
    var
        Row: Record "REC BVL Row";
        Tools: Codeunit "REC BVL Tools";
        Callee: Codeunit "REC BVL Callee";
        Reading: Text;
    begin
        Seed();
        Row.SetRange(Status, Row.Status::Posted);
        Row.SetRange(Name, 'A', 'D');
        Row.SetUpdLock();
        Row.FindFirst();
        Reading := 'before ' + Tools.State(Row) + ' | ';
        Callee.Take(Row, 'CalcFields', Reading);
        Reading += ' | after ' + Tools.State(Row);
        Note(Reading);
        Observer.Expect('before', 'before iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=2 total now=102 n=5 first=1 amount=10 total found=0');
        Observer.Expect('after', 'after iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Iso_LockTable_NoFilter()
    var
        Row: Record "REC BVL Row";
        Tools: Codeunit "REC BVL Tools";
        Callee: Codeunit "REC BVL Callee";
        Reading: Text;
    begin
        Seed();
        Row.LockTable();
        Row.FindFirst();
        Reading := 'before ' + Tools.State(Row) + ' | ';
        Callee.Take(Row, 'CalcFields', Reading);
        Reading += ' | after ' + Tools.State(Row);
        Note(Reading);
        Observer.Expect('before', 'before iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=1 total now=101 n=5 first=1 amount=10 total found=0');
        Observer.Expect('after', 'after iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Iso_LockTable_TwoFilters()
    var
        Row: Record "REC BVL Row";
        Tools: Codeunit "REC BVL Tools";
        Callee: Codeunit "REC BVL Callee";
        Reading: Text;
    begin
        Seed();
        Row.SetRange(Status, Row.Status::Posted);
        Row.SetRange(Name, 'A', 'D');
        Row.LockTable();
        Row.FindFirst();
        Reading := 'before ' + Tools.State(Row) + ' | ';
        Callee.Take(Row, 'CalcFields', Reading);
        Reading += ' | after ' + Tools.State(Row);
        Note(Reading);
        Observer.Expect('before', 'before iso=Default f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=2 total now=102 n=5 first=1 amount=10 total found=0');
        Observer.Expect('after', 'after iso=Default f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Iso_UpdLock_CopyOfCopy()
    var
        Row: Record "REC BVL Row";
        Tools: Codeunit "REC BVL Tools";
        Callee: Codeunit "REC BVL Callee";
        Reading: Text;
    begin
        Seed();
        Row.SetRange(Status, Row.Status::Posted);
        Row.SetRange(Name, 'A', 'D');
        Row.ReadIsolation(IsolationLevel::UpdLock);
        Row.FindFirst();
        Reading := 'before ' + Tools.State(Row) + ' | ';
        Callee.TakeAndPassOn(Row, 'CalcFields', Reading);
        Reading += ' | after ' + Tools.State(Row);
        Note(Reading);
        Observer.Expect('before', 'before iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=2 total now=102 n=5 first=1 amount=10 total found=0');
        Observer.Expect('after', 'after iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Iso_UpdLock_ByVar()
    var
        Row: Record "REC BVL Row";
        Tools: Codeunit "REC BVL Tools";
        Reading: Text;
    begin
        Seed();
        Row.SetRange(Status, Row.Status::Posted);
        Row.SetRange(Name, 'A', 'D');
        Row.ReadIsolation(IsolationLevel::UpdLock);
        Row.FindFirst();
        Reading := 'before ' + Tools.State(Row) + ' | ';
        Tools.UseCopy(Row, 'CalcFields', Reading);
        Reading += ' | after ' + Tools.State(Row);
        Note(Reading);
        Observer.Expect('before', 'before iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=2 total now=102 n=3 first=2 amount=20 total found=0');
        Observer.Expect('after', 'after iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Iso_UpdLock_TableCallee()
    var
        Row: Record "REC BVL Row";
        Tools: Codeunit "REC BVL Tools";
        Reading: Text;
    begin
        Seed();
        Row.SetRange(Status, Row.Status::Posted);
        Row.SetRange(Name, 'A', 'D');
        Row.ReadIsolation(IsolationLevel::UpdLock);
        Row.FindFirst();
        Reading := 'before ' + Tools.State(Row) + ' | ';
        Row.TakeInTable(Row, 'CalcFields', Reading);
        Reading += ' | after ' + Tools.State(Row);
        Note(Reading);
        Observer.Expect('before', 'before iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=2 total now=102 n=5 first=1 amount=10 total found=0');
        Observer.Expect('after', 'after iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Iso_UpdLock_EventSubscriber()
    var
        Row: Record "REC BVL Row";
        Tools: Codeunit "REC BVL Tools";
        Reading: Text;
    begin
        Seed();
        Row.SetRange(Status, Row.Status::Posted);
        Row.SetRange(Name, 'A', 'D');
        Row.ReadIsolation(IsolationLevel::UpdLock);
        Row.FindFirst();
        Reading := 'before ' + Tools.State(Row) + ' | ';
        Tools.OnHandByValue(Row, 'CalcFields', Reading);
        Reading += ' | after ' + Tools.State(Row);
        Note(Reading);
        Observer.Expect('before', 'before iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=2 total now=102 n=5 first=1 amount=10 total found=0');
        Observer.Expect('after', 'after iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Iso_UpdLock_Temporary()
    var
        Row: Record "REC BVL Row" temporary;
        Tools: Codeunit "REC BVL Tools";
        Callee: Codeunit "REC BVL Callee";
        Reading: Text;
    begin
        Seed();
        Row.Id := 7;
        Row.Name := 'C';
        Row.Status := Row.Status::Posted;
        Row.Amount := 70;
        Row.Insert();
        Row.SetRange(Status, Row.Status::Posted);
        Row.SetRange(Name, 'A', 'D');
        Row.ReadIsolation(IsolationLevel::UpdLock);
        Row.FindFirst();
        Reading := 'before ' + Tools.State(Row) + ' | ';
        Callee.Take(Row, 'CalcFields', Reading);
        Reading += ' | after ' + Tools.State(Row);
        Note(Reading);
        Observer.Expect('before', 'before iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=7 total now=0 n=5 first=1 amount=10 total found=0');
        Observer.Expect('after', 'after iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure IsoLoaded_Codeunit_Key()
    var
        Caller: Codeunit "REC BVL Caller";
        Reading: Text;
    begin
        Seed();
        Caller.HandLocalLoaded('Key', 'UpdLock', Reading);
        Note(Reading);
        Observer.Expect('before', 'before iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No id=2 total now=0 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Verify();
    end;

    [Test]
    procedure IsoLoaded_TableRec_Key()
    var
        Row: Record "REC BVL Row";
        Tools: Codeunit "REC BVL Tools";
        Reading: Text;
    begin
        Seed();
        Tools.LoadedLoop(Row, 'UpdLock');
        Reading := 'before ' + Tools.State(Row) + ' | ';
        Row.HandRec('Key', Reading);
        Reading += ' | after ' + Tools.State(Row);
        Note(Reading);
        Observer.Expect('before', 'before iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No id=2 total now=0 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Verify();
    end;

    [Test]
    procedure IsoLoaded_Page_Key()
    var
        CallerPage: Page "REC BVL Page";
        Reading: Text;
    begin
        Seed();
        CallerPage.HandLocalLoaded('Key', 'UpdLock', Reading);
        Note(Reading);
        Observer.Expect('before', 'before iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No id=2 total now=0 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Verify();
    end;

    [Test]
    procedure IsoLoaded_Report_Key()
    var
        CallerReport: Report "REC BVL Report";
        Reading: Text;
    begin
        Seed();
        CallerReport.HandLocalLoaded('Key', 'UpdLock', Reading);
        Note(Reading);
        Observer.Expect('before', 'before iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No id=2 total now=0 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Verify();
    end;

    [Test]
    procedure TempParam_Default()
    begin
        TempParam('', true, false);
        Observer.Expect('before', 'before iso=Default f={Name: A..C, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=8 total now=0 n=0');
        Observer.Expect('after', 'after iso=Default f={Name: A..C, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure TempParam_UpdLock()
    begin
        TempParam('UpdLock', true, false);
        Observer.Expect('before', 'before iso=UpdLock f={Name: A..C, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=8 total now=0 n=0');
        Observer.Expect('after', 'after iso=UpdLock f={Name: A..C, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure TempParam_UpdLock_NoFilter()
    begin
        TempParam('UpdLock', false, false);
        Observer.Expect('before', 'before iso=UpdLock f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=8 total now=0 n=0');
        Observer.Expect('after', 'after iso=UpdLock f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure TempParam_Loaded()
    begin
        TempParam('', true, true);
        Observer.Expect('before', 'before iso=Default f={Name: A..C, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=8 total now=0 n=0');
        Observer.Expect('after', 'after iso=Default f={Name: A..C, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure TempParam_Loaded_UpdLock()
    begin
        TempParam('UpdLock', true, true);
        Observer.Expect('before', 'before iso=UpdLock f={Name: A..C, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=8 total now=0 n=0');
        Observer.Expect('after', 'after iso=UpdLock f={Name: A..C, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Ref_Default()
    begin
        VariantCell('', false, 'Ref');
        Observer.Expect('before', 'before iso=Default f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={Name: A..D, Status: Posted} grp=0 key=Id doc loaded=Yes amount loaded=Yes n=3');
        Observer.Expect('after', 'after iso=Default f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Ref_UpdLock()
    begin
        VariantCell('UpdLock', false, 'Ref');
        Observer.Expect('before', 'before iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Id doc loaded=Yes amount loaded=Yes n=3');
        Observer.Expect('after', 'after iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Ref_Loaded()
    begin
        VariantCell('', true, 'Ref');
        Observer.Expect('before', 'before iso=Default f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('copy', 'copy iso=Default f={Name: A..D, Status: Posted} grp=0 key=Status,Name doc loaded=Yes amount loaded=No n=3');
        Observer.Expect('after', 'after iso=Default f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Ref_Loaded_UpdLock()
    begin
        VariantCell('UpdLock', true, 'Ref');
        Observer.Expect('before', 'before iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('copy', 'copy iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Status,Name doc loaded=Yes amount loaded=No n=3');
        Observer.Expect('after', 'after iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Assign_UpdLock()
    begin
        VariantCell('UpdLock', false, 'Assign');
        Observer.Expect('before', 'before iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'assigned iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes n=5');
        Observer.Expect('after', 'after iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_PassedOn_UpdLock()
    begin
        VariantCell('UpdLock', false, 'On');
        Observer.Expect('before', 'before iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=2 total now=102 n=5 first=1 amount=10 total found=0');
        Observer.Expect('after', 'after iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Direct_UpdLock()
    begin
        VariantCell('UpdLock', false, 'Direct');
        Observer.Expect('before', 'before iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'ref iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Id doc loaded=Yes amount loaded=Yes n=3');
        Observer.Expect('after', 'after iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Interface_Default()
    begin
        Callee_Cell('Interface', '', false);
        Observer.Expect('before', 'before iso=Default f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=2 total now=102 n=5 first=1 amount=10 total found=0');
        Observer.Expect('after', 'after iso=Default f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Interface_UpdLock()
    begin
        Callee_Cell('Interface', 'UpdLock', false);
        Observer.Expect('before', 'before iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=2 total now=102 n=5 first=1 amount=10 total found=0');
        Observer.Expect('after', 'after iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Interface_Loaded()
    begin
        Callee_Cell('Interface', '', true);
        Observer.Expect('before', 'before iso=Default f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No id=2 total now=0 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=Default f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Verify();
    end;

    [Test]
    procedure Interface_Loaded_UpdLock()
    begin
        Callee_Cell('Interface', 'UpdLock', true);
        Observer.Expect('before', 'before iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No id=2 total now=0 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Verify();
    end;

    [Test]
    procedure PageCallee_UpdLock()
    begin
        Callee_Cell('Page', 'UpdLock', false);
        Observer.Expect('before', 'before iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=2 total now=102 n=5 first=1 amount=10 total found=0');
        Observer.Expect('after', 'after iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure PageCallee_Loaded()
    begin
        Callee_Cell('Page', '', true);
        Observer.Expect('before', 'before iso=Default f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No id=2 total now=0 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=Default f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Verify();
    end;

    [Test]
    procedure ReportCallee_UpdLock()
    begin
        Callee_Cell('Report', 'UpdLock', false);
        Observer.Expect('before', 'before iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=2 total now=102 n=5 first=1 amount=10 total found=0');
        Observer.Expect('after', 'after iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure ReportCallee_Loaded()
    begin
        Callee_Cell('Report', '', true);
        Observer.Expect('before', 'before iso=Default f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No id=2 total now=0 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=Default f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Verify();
    end;

    [Test]
    procedure TableCallee_Loaded()
    begin
        Callee_Cell('Table', '', true);
        Observer.Expect('before', 'before iso=Default f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No id=2 total now=0 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=Default f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Verify();
    end;

    [Test]
    procedure TableExtCallee_UpdLock()
    begin
        Callee_Cell('TableExt', 'UpdLock', false);
        Observer.Expect('before', 'before iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=2 total now=102 n=5 first=1 amount=10 total found=0');
        Observer.Expect('after', 'after iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure TableExtCallee_Loaded()
    begin
        Callee_Cell('TableExt', '', true);
        Observer.Expect('before', 'before iso=Default f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No id=2 total now=0 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=Default f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Verify();
    end;

    [Test]
    procedure TableRecCaller_UpdLock()
    var
        Row: Record "REC BVL Row";
        Tools: Codeunit "REC BVL Tools";
        Reading: Text;
    begin
        Seed();
        Tools.Prepare(Row, 'UpdLock');
        Reading := 'before ' + Tools.State(Row) + ' | ';
        Row.HandRec('CalcFields', Reading);
        Reading += ' | after ' + Tools.State(Row);
        Note(Reading);
        Observer.Expect('before', 'before iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=2 total now=102 n=5 first=1 amount=10 total found=0');
        Observer.Expect('after', 'after iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure TableExtCaller_UpdLock()
    var
        Row: Record "REC BVL Row";
        Tools: Codeunit "REC BVL Tools";
        Reading: Text;
    begin
        Seed();
        Tools.Prepare(Row, 'UpdLock');
        Reading := 'before ' + Tools.State(Row) + ' | ';
        Row.HandRecExt('CalcFields', Reading);
        Reading += ' | after ' + Tools.State(Row);
        Note(Reading);
        Observer.Expect('before', 'before iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=2 total now=102 n=5 first=1 amount=10 total found=0');
        Observer.Expect('after', 'after iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure TableExtCaller_Loaded_UpdLock()
    var
        Row: Record "REC BVL Row";
        Tools: Codeunit "REC BVL Tools";
        Reading: Text;
    begin
        Seed();
        Tools.LoadedLoop(Row, 'UpdLock');
        Reading := 'before ' + Tools.State(Row) + ' | ';
        Row.HandRecExt('Key', Reading);
        Reading += ' | after ' + Tools.State(Row);
        Note(Reading);
        Observer.Expect('before', 'before iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No id=2 total now=0 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Verify();
    end;

    [Test]
    procedure PageCaller_UpdLock()
    var
        CallerPage: Page "REC BVL Page";
        Reading: Text;
    begin
        Seed();
        CallerPage.HandLocalFound('UpdLock', Reading);
        Note(Reading);
        Observer.Expect('before', 'before iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=2 total now=102 n=5 first=1 amount=10 total found=0');
        Observer.Expect('after', 'after iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure PageRecCaller_UpdLock()
    var
        CallerPage: Page "REC BVL Page";
        Reading: Text;
    begin
        Seed();
        CallerPage.HandRecFound('UpdLock', Reading);
        Note(Reading);
        Observer.Expect('before', 'before iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=2 total now=102 n=5 first=1 amount=10 total found=0');
        Observer.Expect('after', 'after iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure ReportCaller_UpdLock()
    var
        CallerReport: Report "REC BVL Report";
        Reading: Text;
    begin
        Seed();
        CallerReport.HandLocalFound('UpdLock', Reading);
        Note(Reading);
        Observer.Expect('before', 'before iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=2 total now=102 n=5 first=1 amount=10 total found=0');
        Observer.Expect('after', 'after iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure OwnTableLocal_ToOwn_UpdLock()
    begin
        OwnTable('Own', 'UpdLock', false);
        Observer.Expect('before', 'before iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=2 total now=102 n=5 first=1 amount=10 total found=0');
        Observer.Expect('after', 'after iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure OwnTableLocal_ToOwn_Loaded_UpdLock()
    begin
        OwnTable('Own', 'UpdLock', true);
        Observer.Expect('before', 'before iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No id=2 total now=0 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Verify();
    end;

    [Test]
    procedure OwnTableLocal_ToCodeunit_UpdLock()
    begin
        OwnTable('Codeunit', 'UpdLock', false);
        Observer.Expect('before', 'before iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=2 total now=102 n=5 first=1 amount=10 total found=0');
        Observer.Expect('after', 'after iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure OwnTableLocal_ToCodeunit_Loaded_UpdLock()
    begin
        OwnTable('Codeunit', 'UpdLock', true);
        Observer.Expect('before', 'before iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No id=2 total now=0 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Verify();
    end;

    [Test]
    procedure OwnTableRec_ToOwn_UpdLock()
    begin
        OwnTable('Rec', 'UpdLock', false);
        Observer.Expect('before', 'before iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=2 total now=102 n=5 first=1 amount=10 total found=0');
        Observer.Expect('after', 'after iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure DataItem_Plain()
    begin
        DataItem('CalcFields', '', false);
        Observer.Expect('before', 'before iso=Default f={Name: C..D} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=3 total now=103 n=5 first=1 amount=10 total found=0');
        Observer.Expect('after', 'after iso=Default f={Name: C..D} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('before', 'before iso=Default f={Name: C..D} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=2 total now=102 n=5 first=1 amount=10 total found=0');
        Observer.Expect('after', 'after iso=Default f={Name: C..D} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure DataItem_UpdLock()
    begin
        DataItem('CalcFields', 'UpdLock', false);
        Observer.Expect('before', 'before iso=UpdLock f={Name: C..D} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=3 total now=103 n=5 first=1 amount=10 total found=0');
        Observer.Expect('after', 'after iso=UpdLock f={Name: C..D} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('before', 'before iso=UpdLock f={Name: C..D} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=2 total now=102 n=5 first=1 amount=10 total found=0');
        Observer.Expect('after', 'after iso=UpdLock f={Name: C..D} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure DataItem_Own_Plain_Key()
    begin
        DataItemOwn('', false);
        Observer.Expect('before', 'before iso=Default f={Name: C..D} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=Yes id=3 total now=0 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=Default f={Name: C..D} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('before', 'before iso=Default f={Name: C..D} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=Yes id=2 total now=0 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=Default f={Name: C..D} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure DataItem_Own_Plain_UpdLock_Key()
    begin
        DataItemOwn('UpdLock', false);
        Observer.Expect('before', 'before iso=UpdLock f={Name: C..D} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=Yes id=3 total now=0 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=UpdLock f={Name: C..D} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('before', 'before iso=UpdLock f={Name: C..D} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=Yes id=2 total now=0 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=UpdLock f={Name: C..D} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure DataItem_Own_Loaded_Key()
    begin
        DataItemOwn('', true);
        Observer.Expect('before', 'before iso=Default f={Name: C..D} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No id=3 total now=0 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=Default f={Name: C..D} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('before', 'before iso=Default f={Name: C..D} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No id=2 total now=0 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=Default f={Name: C..D} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Verify();
    end;

    [Test]
    procedure DataItem_Own_Loaded_UpdLock_Key()
    begin
        DataItemOwn('UpdLock', true);
        Observer.Expect('before', 'before iso=UpdLock f={Name: C..D} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No id=3 total now=0 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=UpdLock f={Name: C..D} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('before', 'before iso=UpdLock f={Name: C..D} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No id=2 total now=0 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=UpdLock f={Name: C..D} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Verify();
    end;

    [Test]
    procedure DataItem_OtherInstance_Loaded_Key()
    begin
        DataItemOther('', true);
        Observer.Expect('before', 'before iso=Default f={Name: C..D} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No id=3 total now=0 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=Default f={Name: C..D} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('before', 'before iso=Default f={Name: C..D} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No id=2 total now=0 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=Default f={Name: C..D} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Verify();
    end;

    [Test]
    procedure DataItem_OtherInstance_Loaded_UpdLock_Key()
    begin
        DataItemOther('UpdLock', true);
        Observer.Expect('before', 'before iso=UpdLock f={Name: C..D} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No id=3 total now=0 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=UpdLock f={Name: C..D} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('before', 'before iso=UpdLock f={Name: C..D} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No id=2 total now=0 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=UpdLock f={Name: C..D} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Verify();
    end;

    [Test]
    procedure DataItem_Nested_Loaded_Key()
    begin
        NestedItem('', true);
        Observer.Expect('before', 'before iso=Default f={Name: C..D} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No id=3 total now=0 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=Default f={Name: C..D} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('before', 'before iso=Default f={Name: C..D} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No id=2 total now=0 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=Default f={Name: C..D} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Verify();
    end;

    [Test]
    procedure DataItem_Nested_Own_Plain_Key()
    begin
        NestedOwn('', false);
        Observer.Expect('before', 'before iso=Default f={Name: C..D} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=Yes id=3 total now=0 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=Default f={Name: C..D} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('before', 'before iso=Default f={Name: C..D} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=Yes id=2 total now=0 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=Default f={Name: C..D} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure DataItem_Nested_Own_Loaded_Key()
    begin
        NestedOwn('', true);
        Observer.Expect('before', 'before iso=Default f={Name: C..D} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No id=3 total now=0 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=Default f={Name: C..D} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('before', 'before iso=Default f={Name: C..D} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No id=2 total now=0 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=Default f={Name: C..D} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Verify();
    end;

    [Test]
    procedure DataItem_Nested_Own_Loaded_UpdLock_Key()
    begin
        NestedOwn('UpdLock', true);
        Observer.Expect('before', 'before iso=UpdLock f={Name: C..D} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No id=3 total now=0 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=UpdLock f={Name: C..D} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('before', 'before iso=UpdLock f={Name: C..D} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No id=2 total now=0 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=UpdLock f={Name: C..D} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Verify();
    end;

    [Test]
    procedure DataItem_Loaded_Key()
    begin
        DataItem('Key', '', true);
        Observer.Expect('before', 'before iso=Default f={Name: C..D} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No id=3 total now=0 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=Default f={Name: C..D} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('before', 'before iso=Default f={Name: C..D} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No id=2 total now=0 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=Default f={Name: C..D} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Verify();
    end;

    [Test]
    procedure DataItem_Loaded_UpdLock_Key()
    begin
        DataItem('Key', 'UpdLock', true);
        Observer.Expect('before', 'before iso=UpdLock f={Name: C..D} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No id=3 total now=0 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=UpdLock f={Name: C..D} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('before', 'before iso=UpdLock f={Name: C..D} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No id=2 total now=0 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=UpdLock f={Name: C..D} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Verify();
    end;

    [Test]
    procedure AutoCalc_Default()
    begin
        AutoCalc('', false);
        Observer.Expect('before', 'before iso=Default f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=Yes id=2 total now=102 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=Default f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes total=102');
        Observer.Verify();
    end;

    [Test]
    procedure AutoCalc_UpdLock()
    begin
        AutoCalc('UpdLock', false);
        Observer.Expect('before', 'before iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=Yes id=2 total now=102 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes total=102');
        Observer.Verify();
    end;

    [Test]
    procedure AutoCalc_Loaded()
    begin
        AutoCalc('', true);
        Observer.Expect('before', 'before iso=Default f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No id=2 total now=102 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=Default f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No total=102');
        Observer.Verify();
    end;

    [Test]
    procedure AutoCalc_Loaded_UpdLock()
    begin
        AutoCalc('UpdLock', true);
        Observer.Expect('before', 'before iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No id=2 total now=102 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No total=102');
        Observer.Verify();
    end;

    [Test]
    procedure UpdLockAfterRead()
    var
        Row: Record "REC BVL Row";
        Tools: Codeunit "REC BVL Tools";
        Callee: Codeunit "REC BVL Callee";
        Reading: Text;
    begin
        Seed();
        Tools.Prepare(Row, '');
        Row.ReadIsolation(IsolationLevel::UpdLock);
        Reading := 'before ' + Tools.State(Row) + ' | ';
        Callee.Take(Row, 'CalcFields', Reading);
        Reading += ' | after ' + Tools.State(Row);
        Note(Reading);
        Observer.Expect('before', 'before iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=2 total now=102 n=5 first=1 amount=10 total found=0');
        Observer.Expect('after', 'after iso=UpdLock f={Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Verify();
    end;

    local procedure Count_Cell(Kind: Text; Count: Integer; Loaded: Boolean)
    var
        Row: Record "REC BVL Row";
        Tools: Codeunit "REC BVL Tools";
        Impl: Codeunit "REC BVL Impl";
        CalleePage: Page "REC BVL Page";
        CalleeReport: Report "REC BVL Report";
        Taker: Interface "REC BVL Taker";
        Reading: Text;
    begin
        Seed();
        if Loaded then
            Tools.LoadedCount(Row, Count, '')
        else
            Tools.PrepareCount(Row, Count, 'UpdLock');
        Reading := 'before ' + Tools.State(Row) + ' | ';
        case Kind of
            'Interface':
                begin
                    Taker := Impl;
                    Taker.Take(Row, Tools.UseFor(Loaded), Reading);
                end;
            'Page':
                CalleePage.Take(Row, Tools.UseFor(Loaded), Reading);
            'Report':
                CalleeReport.Take(Row, Tools.UseFor(Loaded), Reading);
            'TableExt':
                Row.TakeInExt(Row, Tools.UseFor(Loaded), Reading);
        end;
        Reading += ' | after ' + Tools.State(Row);
        Note(Reading);
    end;

    [Test]
    procedure OneFilters_Interface_UpdLock()
    begin
        Count_Cell('Interface', 1, false);
        Observer.Expect('before', 'before iso=UpdLock f={Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=2 total now=102 n=5 first=1 amount=10 total found=0');
        Observer.Expect('after', 'after iso=UpdLock f={Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure OneFilters_Interface_Loaded()
    begin
        Count_Cell('Interface', 1, true);
        Observer.Expect('before', 'before iso=Default f={Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No id=2 total now=0 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=Default f={Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Verify();
    end;

    [Test]
    procedure OneFilters_Page_UpdLock()
    begin
        Count_Cell('Page', 1, false);
        Observer.Expect('before', 'before iso=UpdLock f={Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=2 total now=102 n=5 first=1 amount=10 total found=0');
        Observer.Expect('after', 'after iso=UpdLock f={Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure OneFilters_Page_Loaded()
    begin
        Count_Cell('Page', 1, true);
        Observer.Expect('before', 'before iso=Default f={Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No id=2 total now=0 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=Default f={Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Verify();
    end;

    [Test]
    procedure OneFilters_Report_UpdLock()
    begin
        Count_Cell('Report', 1, false);
        Observer.Expect('before', 'before iso=UpdLock f={Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=2 total now=102 n=5 first=1 amount=10 total found=0');
        Observer.Expect('after', 'after iso=UpdLock f={Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure OneFilters_Report_Loaded()
    begin
        Count_Cell('Report', 1, true);
        Observer.Expect('before', 'before iso=Default f={Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No id=2 total now=0 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=Default f={Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Verify();
    end;

    [Test]
    procedure OneFilters_TableExt_UpdLock()
    begin
        Count_Cell('TableExt', 1, false);
        Observer.Expect('before', 'before iso=UpdLock f={Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=2 total now=102 n=5 first=1 amount=10 total found=0');
        Observer.Expect('after', 'after iso=UpdLock f={Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure OneFilters_TableExt_Loaded()
    begin
        Count_Cell('TableExt', 1, true);
        Observer.Expect('before', 'before iso=Default f={Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No id=2 total now=0 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=Default f={Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Verify();
    end;

    [Test]
    procedure ThreeFilters_Interface_UpdLock()
    begin
        Count_Cell('Interface', 3, false);
        Observer.Expect('before', 'before iso=UpdLock f={Id: 1..5, Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=2 total now=102 n=5 first=1 amount=10 total found=0');
        Observer.Expect('after', 'after iso=UpdLock f={Id: 1..5, Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure ThreeFilters_Interface_Loaded()
    begin
        Count_Cell('Interface', 3, true);
        Observer.Expect('before', 'before iso=Default f={Id: 1..5, Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No id=2 total now=0 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=Default f={Id: 1..5, Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Verify();
    end;

    [Test]
    procedure ThreeFilters_Page_UpdLock()
    begin
        Count_Cell('Page', 3, false);
        Observer.Expect('before', 'before iso=UpdLock f={Id: 1..5, Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=2 total now=102 n=5 first=1 amount=10 total found=0');
        Observer.Expect('after', 'after iso=UpdLock f={Id: 1..5, Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure ThreeFilters_Page_Loaded()
    begin
        Count_Cell('Page', 3, true);
        Observer.Expect('before', 'before iso=Default f={Id: 1..5, Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No id=2 total now=0 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=Default f={Id: 1..5, Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Verify();
    end;

    [Test]
    procedure ThreeFilters_Report_UpdLock()
    begin
        Count_Cell('Report', 3, false);
        Observer.Expect('before', 'before iso=UpdLock f={Id: 1..5, Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=2 total now=102 n=5 first=1 amount=10 total found=0');
        Observer.Expect('after', 'after iso=UpdLock f={Id: 1..5, Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure ThreeFilters_Report_Loaded()
    begin
        Count_Cell('Report', 3, true);
        Observer.Expect('before', 'before iso=Default f={Id: 1..5, Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No id=2 total now=0 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=Default f={Id: 1..5, Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Verify();
    end;

    [Test]
    procedure ThreeFilters_TableExt_UpdLock()
    begin
        Count_Cell('TableExt', 3, false);
        Observer.Expect('before', 'before iso=UpdLock f={Id: 1..5, Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=2 total now=102 n=5 first=1 amount=10 total found=0');
        Observer.Expect('after', 'after iso=UpdLock f={Id: 1..5, Name: A..D, Status: Posted} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure ThreeFilters_TableExt_Loaded()
    begin
        Count_Cell('TableExt', 3, true);
        Observer.Expect('before', 'before iso=Default f={Id: 1..5, Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No id=2 total now=0 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=Default f={Id: 1..5, Name: A..D, Status: Posted} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=No');
        Observer.Verify();
    end;

    [Test]
    procedure FiveFilters_Interface_UpdLock()
    begin
        Count_Cell('Interface', 5, false);
        Observer.Expect('before', 'before iso=UpdLock f={Id: 1..5, Name: A..D, Status: Posted, Amount: 0..100, Doc: D1..D5} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=2 total now=102 n=5 first=1 amount=10 total found=0');
        Observer.Expect('after', 'after iso=UpdLock f={Id: 1..5, Name: A..D, Status: Posted, Amount: 0..100, Doc: D1..D5} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FiveFilters_Interface_Loaded()
    begin
        Count_Cell('Interface', 5, true);
        Observer.Expect('before', 'before iso=Default f={Id: 1..5, Name: A..D, Status: Posted, Amount: 0..100, Doc: D1..D5} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=Yes id=2 total now=0 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=Default f={Id: 1..5, Name: A..D, Status: Posted, Amount: 0..100, Doc: D1..D5} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FiveFilters_Page_UpdLock()
    begin
        Count_Cell('Page', 5, false);
        Observer.Expect('before', 'before iso=UpdLock f={Id: 1..5, Name: A..D, Status: Posted, Amount: 0..100, Doc: D1..D5} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=2 total now=102 n=5 first=1 amount=10 total found=0');
        Observer.Expect('after', 'after iso=UpdLock f={Id: 1..5, Name: A..D, Status: Posted, Amount: 0..100, Doc: D1..D5} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FiveFilters_Page_Loaded()
    begin
        Count_Cell('Page', 5, true);
        Observer.Expect('before', 'before iso=Default f={Id: 1..5, Name: A..D, Status: Posted, Amount: 0..100, Doc: D1..D5} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=Yes id=2 total now=0 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=Default f={Id: 1..5, Name: A..D, Status: Posted, Amount: 0..100, Doc: D1..D5} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FiveFilters_Report_UpdLock()
    begin
        Count_Cell('Report', 5, false);
        Observer.Expect('before', 'before iso=UpdLock f={Id: 1..5, Name: A..D, Status: Posted, Amount: 0..100, Doc: D1..D5} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=2 total now=102 n=5 first=1 amount=10 total found=0');
        Observer.Expect('after', 'after iso=UpdLock f={Id: 1..5, Name: A..D, Status: Posted, Amount: 0..100, Doc: D1..D5} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FiveFilters_Report_Loaded()
    begin
        Count_Cell('Report', 5, true);
        Observer.Expect('before', 'before iso=Default f={Id: 1..5, Name: A..D, Status: Posted, Amount: 0..100, Doc: D1..D5} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=Yes id=2 total now=0 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=Default f={Id: 1..5, Name: A..D, Status: Posted, Amount: 0..100, Doc: D1..D5} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FiveFilters_TableExt_UpdLock()
    begin
        Count_Cell('TableExt', 5, false);
        Observer.Expect('before', 'before iso=UpdLock f={Id: 1..5, Name: A..D, Status: Posted, Amount: 0..100, Doc: D1..D5} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes id=2 total now=102 n=5 first=1 amount=10 total found=0');
        Observer.Expect('after', 'after iso=UpdLock f={Id: 1..5, Name: A..D, Status: Posted, Amount: 0..100, Doc: D1..D5} grp=0 key=Id asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FiveFilters_TableExt_Loaded()
    begin
        Count_Cell('TableExt', 5, true);
        Observer.Expect('before', 'before iso=Default f={Id: 1..5, Name: A..D, Status: Posted, Amount: 0..100, Doc: D1..D5} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Expect('copy', 'copy iso=Default f={} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=Yes id=2 total now=0 n=5 first=4 amount=40 total found=0');
        Observer.Expect('after', 'after iso=Default f={Id: 1..5, Name: A..D, Status: Posted, Amount: 0..100, Doc: D1..D5} grp=0 key=Status,Name asc=Yes doc loaded=Yes amount loaded=Yes');
        Observer.Verify();
    end;
}
