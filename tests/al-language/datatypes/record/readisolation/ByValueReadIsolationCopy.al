// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-readisolation-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-read-isolation
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-passing-parameters
// Scope: in-scope (Cloud)
// local object: the table's own procedure that sets ReadIsolation, its FlowField with a FlowFilter and its six-field secondary key are
//   what is under test (the shape of Base App table 7302 "Bin Content")
// Fixtures used: Probe Observer (codeunit 69160); own table 82730 "REC BVI Bin", table 82731 "REC BVI Entry", test codeunit 82732
// Probe (al-runner issue 6924, a partner suite): a local record of a codeunit runs a Find('-')/Next loop on a descending secondary key
//   with five SetRange and one SetFilter; in the loop it is handed BY VALUE to a local procedure, and then a procedure of its own table
//   sets ReadIsolation on it, sets the FlowFilter and runs CalcFields (Base App "Bin Content".CalcQtyAvailToTake). So from the second
//   row on the record handed off carries a ReadIsolation level and seven group-0 filters. The local procedure hands its copy by var
//   to a second one that runs CalcFields on the FlowField.
// Area: what a by-value Record parameter holds of the caller's ReadIsolation, next to the view facts of ByValueHandOnView.al group D
//   (a global record, UpdLock, ReadCommitted, none). Cells ByValueCopy_<Shape>_<Level>_ReadIsolationAndView, 15 in all:
//   - Shape: NoFilter (no filter, the table procedure sets the level, FindFirst, hand-off), OneFilter (one SetRange first),
//     BinContentLoop (the partner shape above; the observed hand-off is the one of the second row);
//   - Level set by the record's own table procedure: NoIsolation (none), ReadCommitted, UpdLock, RepeatableRead, ReadUncommitted.
//   Each cell reads: the caller's level and filters before the hand-off; in the by-value copy its level, filters, key and order, row;
//   the level and filters of a copy of the copy (handed by value again); the level and filters through RecordRef.GetTable of the copy;
//   the FlowField after CalcFields on the copy handed on by var, and the copy's level after it; the caller's level and filters after
//   the hand-off; in the loop shape also the caller's FlowField and the rows the loop visited.
// Result (measured on 27.5, 28.5 and 29.0, all 15 cells alike): at every level and in every shape the by-value copy reads
//   ReadIsolation Default, no filters, the primary key ascending and the caller's row; so do the copy of the copy and
//   RecordRef.GetTable of the copy. CalcFields on the copy handed on by var works and leaves its level Default. The caller
//   keeps its level, its filters (seven in the loop shape) and its row; the loop visits all rows.
// Not measured: a level set directly on the variable instead of through a table procedure, a temporary record, LockTable, a record
//   handed by var first and by value after, an event subscriber parameter (ByValueEventView.al has the view facts there).
// BC versions: 27, 28, 29

table 82730 "REC BVI Bin"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { DataClassification = SystemMetadata; }
        field(2; "Location Code"; Code[10]) { DataClassification = SystemMetadata; }
        field(3; "Item No."; Code[20]) { DataClassification = SystemMetadata; }
        field(4; "Variant Code"; Code[10]) { DataClassification = SystemMetadata; }
        field(5; "Cross-Dock Bin"; Boolean) { DataClassification = SystemMetadata; }
        field(6; "Qty. per Unit of Measure"; Decimal) { DataClassification = SystemMetadata; }
        field(7; "Bin Ranking"; Integer) { DataClassification = SystemMetadata; }
        field(8; "Unit of Measure Filter"; Code[10]) { FieldClass = FlowFilter; }
        field(9; Quantity; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("REC BVI Entry".Quantity where("Bin Id" = field(Id), "Unit of Measure Code" = field("Unit of Measure Filter")));
            Editable = false;
        }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(Ranking; "Location Code", "Item No.", "Variant Code", "Cross-Dock Bin", "Qty. per Unit of Measure", "Bin Ranking") { }
    }

    // The record's own table procedure sets the level (Base App "Bin Content".CalcQtyAvailToTake sets ReadCommitted).
    procedure SetIsoOwn(Level: Integer)
    begin
        case Level of
            1:
                Rec.ReadIsolation(IsolationLevel::ReadCommitted);
            2:
                Rec.ReadIsolation(IsolationLevel::UpdLock);
            3:
                Rec.ReadIsolation(IsolationLevel::RepeatableRead);
            4:
                Rec.ReadIsolation(IsolationLevel::ReadUncommitted);
        end;
    end;

    // Base App "Bin Content".CalcQtyAvailToTake shape: the level, the FlowFilter, CalcFields.
    procedure CalcQtyLike(Level: Integer): Decimal
    begin
        SetIsoOwn(Level);
        SetRange("Unit of Measure Filter", 'PCS');
        CalcFields(Quantity);
        exit(Quantity);
    end;
}

table 82731 "REC BVI Entry"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { DataClassification = SystemMetadata; }
        field(2; "Bin Id"; Integer) { DataClassification = SystemMetadata; }
        field(3; "Unit of Measure Code"; Code[10]) { DataClassification = SystemMetadata; }
        field(4; Quantity; Decimal) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

codeunit 82732 "REC BVI Isolation Copy Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        LoopRows: Text;

    // Three bins with the same key fields up to the ranking (10, 20, 30); each has 5 PCS and 7 BOX in entries.
    local procedure Initialize()
    var
        Bin: Record "REC BVI Bin";
        Entry: Record "REC BVI Entry";
        i: Integer;
    begin
        Bin.DeleteAll();
        Entry.DeleteAll();
        Observer.Discard();
        LoopRows := '';
        for i := 1 to 3 do begin
            Bin.Init();
            Bin.Id := i;
            Bin."Location Code" := 'L1';
            Bin."Item No." := 'I1';
            Bin."Variant Code" := '';
            Bin."Cross-Dock Bin" := false;
            Bin."Qty. per Unit of Measure" := 1;
            Bin."Bin Ranking" := i * 10;
            Bin.Insert();
            AddEntry(i * 2 - 1, i, 'PCS', 5);
            AddEntry(i * 2, i, 'BOX', 7);
        end;
    end;

    local procedure AddEntry(EntryNo: Integer; BinId: Integer; Uom: Code[10]; Qty: Decimal)
    var
        Entry: Record "REC BVI Entry";
    begin
        Entry.Init();
        Entry."Entry No." := EntryNo;
        Entry."Bin Id" := BinId;
        Entry."Unit of Measure Code" := Uom;
        Entry.Quantity := Qty;
        Entry.Insert();
    end;

    // The partner's local procedure: the record arrives by value.
    local procedure UseForReplenishment(Bin: Record "REC BVI Bin")
    var
        RecRef: RecordRef;
    begin
        Observer.Observe('copy iso', Format(Bin.ReadIsolation()));
        Observer.Observe('copy filters', Bin.GetFilters());
        Observer.Observe('copy key', Bin.CurrentKey() + ' asc=' + Format(Bin.Ascending()));
        Observer.Observe('copy row', Format(Bin.Id));
        CopyOfCopy(Bin);
        RecRef.GetTable(Bin);
        Observer.Observe('recref iso', Format(RecRef.ReadIsolation()));
        Observer.Observe('recref filters', RecRef.GetFilters());
        UseForReplenishmentSales(Bin);
        Observer.Observe('copy iso after CalcFields', Format(Bin.ReadIsolation()));
    end;

    local procedure CopyOfCopy(Bin: Record "REC BVI Bin")
    begin
        Observer.Observe('copy of copy iso', Format(Bin.ReadIsolation()));
        Observer.Observe('copy of copy filters', Bin.GetFilters());
    end;

    // The partner's second local procedure: the copy arrives by var and runs CalcFields on the FlowField.
    local procedure UseForReplenishmentSales(var Bin: Record "REC BVI Bin")
    begin
        Bin.CalcFields(Quantity);
        Observer.Observe('copy CalcFields Quantity', Format(Bin.Quantity));
    end;

    local procedure HandOff(var Bin: Record "REC BVI Bin")
    begin
        Observer.Observe('caller iso before', Format(Bin.ReadIsolation()));
        Observer.Observe('caller filters before', Bin.GetFilters());
        UseForReplenishment(Bin);
        Observer.Observe('caller iso after', Format(Bin.ReadIsolation()));
        Observer.Observe('caller filters after', Bin.GetFilters());
        Observer.Observe('caller row after', Format(Bin.Id));
    end;

    local procedure NoFilter(Level: Integer)
    var
        Bin: Record "REC BVI Bin";
    begin
        Bin.SetIsoOwn(Level);
        Bin.FindFirst();
        HandOff(Bin);
    end;

    local procedure OneFilter(Level: Integer)
    var
        Bin: Record "REC BVI Bin";
    begin
        Bin.SetRange("Location Code", 'L1');
        Bin.SetIsoOwn(Level);
        Bin.FindFirst();
        HandOff(Bin);
    end;

    // The partner shape: a descending secondary key, five SetRange and one SetFilter, a Find('-')/Next loop; the hand-off of the
    // second row is observed (the first row's hand-off comes before the table procedure set the level and the FlowFilter).
    local procedure BinContentLoop(Level: Integer)
    var
        Bin: Record "REC BVI Bin";
        Row: Integer;
        Qty: Decimal;
    begin
        Bin.SetCurrentKey("Location Code", "Item No.", "Variant Code", "Cross-Dock Bin", "Qty. per Unit of Measure", "Bin Ranking");
        Bin.Ascending(false);
        Bin.SetRange("Location Code", 'L1');
        Bin.SetRange("Item No.", 'I1');
        Bin.SetRange("Variant Code", '');
        Bin.SetRange("Cross-Dock Bin", false);
        Bin.SetRange("Qty. per Unit of Measure", 1);
        Bin.SetFilter("Bin Ranking", '<%1', 100);
        if Bin.Find('-') then
            repeat
                Row += 1;
                LoopRows += Format(Bin.Id) + ';';
                if Row = 2 then
                    HandOff(Bin)
                else
                    UseForReplenishmentQuiet(Bin);
                Qty := Bin.CalcQtyLike(Level);
                if Row = 2 then
                    Observer.Observe('caller CalcQtyLike', Format(Qty));
            until Bin.Next() = 0;
        Observer.Observe('loop rows', LoopRows);
    end;

    local procedure UseForReplenishmentQuiet(Bin: Record "REC BVI Bin")
    begin
        UseForReplenishmentSalesQuiet(Bin);
    end;

    local procedure UseForReplenishmentSalesQuiet(var Bin: Record "REC BVI Bin")
    begin
        Bin.CalcFields(Quantity);
    end;

    [Test]
    procedure ByValueCopy_NoFilter_NoIsolation_ReadIsolationAndView()
    begin
        Initialize();
        NoFilter(0);
        Observer.Expect('caller iso before', 'Default');
        Observer.Expect('caller filters before', '');
        Observer.Expect('copy iso', 'Default');
        Observer.Expect('copy filters', '');
        Observer.Expect('copy key', 'Id asc=Yes');
        Observer.Expect('copy row', '1');
        Observer.Expect('copy of copy iso', 'Default');
        Observer.Expect('copy of copy filters', '');
        Observer.Expect('recref iso', 'Default');
        Observer.Expect('recref filters', '');
        Observer.Expect('copy CalcFields Quantity', '12');
        Observer.Expect('copy iso after CalcFields', 'Default');
        Observer.Expect('caller iso after', 'Default');
        Observer.Expect('caller filters after', '');
        Observer.Expect('caller row after', '1');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueCopy_NoFilter_ReadCommitted_ReadIsolationAndView()
    begin
        Initialize();
        NoFilter(1);
        Observer.Expect('caller iso before', 'ReadCommitted');
        Observer.Expect('caller filters before', '');
        Observer.Expect('copy iso', 'Default');
        Observer.Expect('copy filters', '');
        Observer.Expect('copy key', 'Id asc=Yes');
        Observer.Expect('copy row', '1');
        Observer.Expect('copy of copy iso', 'Default');
        Observer.Expect('copy of copy filters', '');
        Observer.Expect('recref iso', 'Default');
        Observer.Expect('recref filters', '');
        Observer.Expect('copy CalcFields Quantity', '12');
        Observer.Expect('copy iso after CalcFields', 'Default');
        Observer.Expect('caller iso after', 'ReadCommitted');
        Observer.Expect('caller filters after', '');
        Observer.Expect('caller row after', '1');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueCopy_NoFilter_UpdLock_ReadIsolationAndView()
    begin
        Initialize();
        NoFilter(2);
        Observer.Expect('caller iso before', 'UpdLock');
        Observer.Expect('caller filters before', '');
        Observer.Expect('copy iso', 'Default');
        Observer.Expect('copy filters', '');
        Observer.Expect('copy key', 'Id asc=Yes');
        Observer.Expect('copy row', '1');
        Observer.Expect('copy of copy iso', 'Default');
        Observer.Expect('copy of copy filters', '');
        Observer.Expect('recref iso', 'Default');
        Observer.Expect('recref filters', '');
        Observer.Expect('copy CalcFields Quantity', '12');
        Observer.Expect('copy iso after CalcFields', 'Default');
        Observer.Expect('caller iso after', 'UpdLock');
        Observer.Expect('caller filters after', '');
        Observer.Expect('caller row after', '1');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueCopy_NoFilter_RepeatableRead_ReadIsolationAndView()
    begin
        Initialize();
        NoFilter(3);
        Observer.Expect('caller iso before', 'RepeatableRead');
        Observer.Expect('caller filters before', '');
        Observer.Expect('copy iso', 'Default');
        Observer.Expect('copy filters', '');
        Observer.Expect('copy key', 'Id asc=Yes');
        Observer.Expect('copy row', '1');
        Observer.Expect('copy of copy iso', 'Default');
        Observer.Expect('copy of copy filters', '');
        Observer.Expect('recref iso', 'Default');
        Observer.Expect('recref filters', '');
        Observer.Expect('copy CalcFields Quantity', '12');
        Observer.Expect('copy iso after CalcFields', 'Default');
        Observer.Expect('caller iso after', 'RepeatableRead');
        Observer.Expect('caller filters after', '');
        Observer.Expect('caller row after', '1');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueCopy_NoFilter_ReadUncommitted_ReadIsolationAndView()
    begin
        Initialize();
        NoFilter(4);
        Observer.Expect('caller iso before', 'ReadUncommitted');
        Observer.Expect('caller filters before', '');
        Observer.Expect('copy iso', 'Default');
        Observer.Expect('copy filters', '');
        Observer.Expect('copy key', 'Id asc=Yes');
        Observer.Expect('copy row', '1');
        Observer.Expect('copy of copy iso', 'Default');
        Observer.Expect('copy of copy filters', '');
        Observer.Expect('recref iso', 'Default');
        Observer.Expect('recref filters', '');
        Observer.Expect('copy CalcFields Quantity', '12');
        Observer.Expect('copy iso after CalcFields', 'Default');
        Observer.Expect('caller iso after', 'ReadUncommitted');
        Observer.Expect('caller filters after', '');
        Observer.Expect('caller row after', '1');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueCopy_OneFilter_NoIsolation_ReadIsolationAndView()
    begin
        Initialize();
        OneFilter(0);
        Observer.Expect('caller iso before', 'Default');
        Observer.Expect('caller filters before', 'Location Code: L1');
        Observer.Expect('copy iso', 'Default');
        Observer.Expect('copy filters', '');
        Observer.Expect('copy key', 'Id asc=Yes');
        Observer.Expect('copy row', '1');
        Observer.Expect('copy of copy iso', 'Default');
        Observer.Expect('copy of copy filters', '');
        Observer.Expect('recref iso', 'Default');
        Observer.Expect('recref filters', '');
        Observer.Expect('copy CalcFields Quantity', '12');
        Observer.Expect('copy iso after CalcFields', 'Default');
        Observer.Expect('caller iso after', 'Default');
        Observer.Expect('caller filters after', 'Location Code: L1');
        Observer.Expect('caller row after', '1');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueCopy_OneFilter_ReadCommitted_ReadIsolationAndView()
    begin
        Initialize();
        OneFilter(1);
        Observer.Expect('caller iso before', 'ReadCommitted');
        Observer.Expect('caller filters before', 'Location Code: L1');
        Observer.Expect('copy iso', 'Default');
        Observer.Expect('copy filters', '');
        Observer.Expect('copy key', 'Id asc=Yes');
        Observer.Expect('copy row', '1');
        Observer.Expect('copy of copy iso', 'Default');
        Observer.Expect('copy of copy filters', '');
        Observer.Expect('recref iso', 'Default');
        Observer.Expect('recref filters', '');
        Observer.Expect('copy CalcFields Quantity', '12');
        Observer.Expect('copy iso after CalcFields', 'Default');
        Observer.Expect('caller iso after', 'ReadCommitted');
        Observer.Expect('caller filters after', 'Location Code: L1');
        Observer.Expect('caller row after', '1');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueCopy_OneFilter_UpdLock_ReadIsolationAndView()
    begin
        Initialize();
        OneFilter(2);
        Observer.Expect('caller iso before', 'UpdLock');
        Observer.Expect('caller filters before', 'Location Code: L1');
        Observer.Expect('copy iso', 'Default');
        Observer.Expect('copy filters', '');
        Observer.Expect('copy key', 'Id asc=Yes');
        Observer.Expect('copy row', '1');
        Observer.Expect('copy of copy iso', 'Default');
        Observer.Expect('copy of copy filters', '');
        Observer.Expect('recref iso', 'Default');
        Observer.Expect('recref filters', '');
        Observer.Expect('copy CalcFields Quantity', '12');
        Observer.Expect('copy iso after CalcFields', 'Default');
        Observer.Expect('caller iso after', 'UpdLock');
        Observer.Expect('caller filters after', 'Location Code: L1');
        Observer.Expect('caller row after', '1');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueCopy_OneFilter_RepeatableRead_ReadIsolationAndView()
    begin
        Initialize();
        OneFilter(3);
        Observer.Expect('caller iso before', 'RepeatableRead');
        Observer.Expect('caller filters before', 'Location Code: L1');
        Observer.Expect('copy iso', 'Default');
        Observer.Expect('copy filters', '');
        Observer.Expect('copy key', 'Id asc=Yes');
        Observer.Expect('copy row', '1');
        Observer.Expect('copy of copy iso', 'Default');
        Observer.Expect('copy of copy filters', '');
        Observer.Expect('recref iso', 'Default');
        Observer.Expect('recref filters', '');
        Observer.Expect('copy CalcFields Quantity', '12');
        Observer.Expect('copy iso after CalcFields', 'Default');
        Observer.Expect('caller iso after', 'RepeatableRead');
        Observer.Expect('caller filters after', 'Location Code: L1');
        Observer.Expect('caller row after', '1');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueCopy_OneFilter_ReadUncommitted_ReadIsolationAndView()
    begin
        Initialize();
        OneFilter(4);
        Observer.Expect('caller iso before', 'ReadUncommitted');
        Observer.Expect('caller filters before', 'Location Code: L1');
        Observer.Expect('copy iso', 'Default');
        Observer.Expect('copy filters', '');
        Observer.Expect('copy key', 'Id asc=Yes');
        Observer.Expect('copy row', '1');
        Observer.Expect('copy of copy iso', 'Default');
        Observer.Expect('copy of copy filters', '');
        Observer.Expect('recref iso', 'Default');
        Observer.Expect('recref filters', '');
        Observer.Expect('copy CalcFields Quantity', '12');
        Observer.Expect('copy iso after CalcFields', 'Default');
        Observer.Expect('caller iso after', 'ReadUncommitted');
        Observer.Expect('caller filters after', 'Location Code: L1');
        Observer.Expect('caller row after', '1');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueCopy_BinContentLoop_NoIsolation_ReadIsolationAndView()
    begin
        Initialize();
        BinContentLoop(0);
        Observer.Expect('caller iso before', 'Default');
        Observer.Expect('caller filters before', 'Location Code: L1, Item No.: I1, Variant Code: '''', Cross-Dock Bin: No, Qty. per Unit of Measure: 1, Bin Ranking: <100, Unit of Measure Filter: PCS');
        Observer.Expect('copy iso', 'Default');
        Observer.Expect('copy filters', '');
        Observer.Expect('copy key', 'Id asc=Yes');
        Observer.Expect('copy row', '2');
        Observer.Expect('copy of copy iso', 'Default');
        Observer.Expect('copy of copy filters', '');
        Observer.Expect('recref iso', 'Default');
        Observer.Expect('recref filters', '');
        Observer.Expect('copy CalcFields Quantity', '12');
        Observer.Expect('copy iso after CalcFields', 'Default');
        Observer.Expect('caller iso after', 'Default');
        Observer.Expect('caller filters after', 'Location Code: L1, Item No.: I1, Variant Code: '''', Cross-Dock Bin: No, Qty. per Unit of Measure: 1, Bin Ranking: <100, Unit of Measure Filter: PCS');
        Observer.Expect('caller row after', '2');
        Observer.Expect('caller CalcQtyLike', '5');
        Observer.Expect('loop rows', '3;2;1;');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueCopy_BinContentLoop_ReadCommitted_ReadIsolationAndView()
    begin
        Initialize();
        BinContentLoop(1);
        Observer.Expect('caller iso before', 'ReadCommitted');
        Observer.Expect('caller filters before', 'Location Code: L1, Item No.: I1, Variant Code: '''', Cross-Dock Bin: No, Qty. per Unit of Measure: 1, Bin Ranking: <100, Unit of Measure Filter: PCS');
        Observer.Expect('copy iso', 'Default');
        Observer.Expect('copy filters', '');
        Observer.Expect('copy key', 'Id asc=Yes');
        Observer.Expect('copy row', '2');
        Observer.Expect('copy of copy iso', 'Default');
        Observer.Expect('copy of copy filters', '');
        Observer.Expect('recref iso', 'Default');
        Observer.Expect('recref filters', '');
        Observer.Expect('copy CalcFields Quantity', '12');
        Observer.Expect('copy iso after CalcFields', 'Default');
        Observer.Expect('caller iso after', 'ReadCommitted');
        Observer.Expect('caller filters after', 'Location Code: L1, Item No.: I1, Variant Code: '''', Cross-Dock Bin: No, Qty. per Unit of Measure: 1, Bin Ranking: <100, Unit of Measure Filter: PCS');
        Observer.Expect('caller row after', '2');
        Observer.Expect('caller CalcQtyLike', '5');
        Observer.Expect('loop rows', '3;2;1;');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueCopy_BinContentLoop_UpdLock_ReadIsolationAndView()
    begin
        Initialize();
        BinContentLoop(2);
        Observer.Expect('caller iso before', 'UpdLock');
        Observer.Expect('caller filters before', 'Location Code: L1, Item No.: I1, Variant Code: '''', Cross-Dock Bin: No, Qty. per Unit of Measure: 1, Bin Ranking: <100, Unit of Measure Filter: PCS');
        Observer.Expect('copy iso', 'Default');
        Observer.Expect('copy filters', '');
        Observer.Expect('copy key', 'Id asc=Yes');
        Observer.Expect('copy row', '2');
        Observer.Expect('copy of copy iso', 'Default');
        Observer.Expect('copy of copy filters', '');
        Observer.Expect('recref iso', 'Default');
        Observer.Expect('recref filters', '');
        Observer.Expect('copy CalcFields Quantity', '12');
        Observer.Expect('copy iso after CalcFields', 'Default');
        Observer.Expect('caller iso after', 'UpdLock');
        Observer.Expect('caller filters after', 'Location Code: L1, Item No.: I1, Variant Code: '''', Cross-Dock Bin: No, Qty. per Unit of Measure: 1, Bin Ranking: <100, Unit of Measure Filter: PCS');
        Observer.Expect('caller row after', '2');
        Observer.Expect('caller CalcQtyLike', '5');
        Observer.Expect('loop rows', '3;2;1;');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueCopy_BinContentLoop_RepeatableRead_ReadIsolationAndView()
    begin
        Initialize();
        BinContentLoop(3);
        Observer.Expect('caller iso before', 'RepeatableRead');
        Observer.Expect('caller filters before', 'Location Code: L1, Item No.: I1, Variant Code: '''', Cross-Dock Bin: No, Qty. per Unit of Measure: 1, Bin Ranking: <100, Unit of Measure Filter: PCS');
        Observer.Expect('copy iso', 'Default');
        Observer.Expect('copy filters', '');
        Observer.Expect('copy key', 'Id asc=Yes');
        Observer.Expect('copy row', '2');
        Observer.Expect('copy of copy iso', 'Default');
        Observer.Expect('copy of copy filters', '');
        Observer.Expect('recref iso', 'Default');
        Observer.Expect('recref filters', '');
        Observer.Expect('copy CalcFields Quantity', '12');
        Observer.Expect('copy iso after CalcFields', 'Default');
        Observer.Expect('caller iso after', 'RepeatableRead');
        Observer.Expect('caller filters after', 'Location Code: L1, Item No.: I1, Variant Code: '''', Cross-Dock Bin: No, Qty. per Unit of Measure: 1, Bin Ranking: <100, Unit of Measure Filter: PCS');
        Observer.Expect('caller row after', '2');
        Observer.Expect('caller CalcQtyLike', '5');
        Observer.Expect('loop rows', '3;2;1;');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueCopy_BinContentLoop_ReadUncommitted_ReadIsolationAndView()
    begin
        Initialize();
        BinContentLoop(4);
        Observer.Expect('caller iso before', 'ReadUncommitted');
        Observer.Expect('caller filters before', 'Location Code: L1, Item No.: I1, Variant Code: '''', Cross-Dock Bin: No, Qty. per Unit of Measure: 1, Bin Ranking: <100, Unit of Measure Filter: PCS');
        Observer.Expect('copy iso', 'Default');
        Observer.Expect('copy filters', '');
        Observer.Expect('copy key', 'Id asc=Yes');
        Observer.Expect('copy row', '2');
        Observer.Expect('copy of copy iso', 'Default');
        Observer.Expect('copy of copy filters', '');
        Observer.Expect('recref iso', 'Default');
        Observer.Expect('recref filters', '');
        Observer.Expect('copy CalcFields Quantity', '12');
        Observer.Expect('copy iso after CalcFields', 'Default');
        Observer.Expect('caller iso after', 'ReadUncommitted');
        Observer.Expect('caller filters after', 'Location Code: L1, Item No.: I1, Variant Code: '''', Cross-Dock Bin: No, Qty. per Unit of Measure: 1, Bin Ranking: <100, Unit of Measure Filter: PCS');
        Observer.Expect('caller row after', '2');
        Observer.Expect('caller CalcQtyLike', '5');
        Observer.Expect('loop rows', '3;2;1;');
        Observer.Verify();
    end;
}
