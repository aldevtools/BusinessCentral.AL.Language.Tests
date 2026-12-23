// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160, support app); own objects codeunits 52360-52363
// Probe: AL Runner pull request 10988. Seeding, the trigger log and the state read back after a statement; the subscribers of the SubBefore, SubAfter and Db places.
// Values: Hit = 0.00000000001234567891 (20 decimals), Long = 0.0000000000123456789199999999 (28 decimals, cut to 20 it is Hit), Lo and Hi
//   one unit of the 20th decimal below and above Hit. Rows: Id 1 = Lo (Amt 1), Id 2 = Hit (Amt 10), Id 3 = Hi (Amt 100).
// BC versions: 27+

codeunit 52360 "DKR Fixture"
{
    procedure Hit(): Decimal
    begin
        exit(0.00000000001234567891);
    end;

    procedure Long(): Decimal
    begin
        exit(0.0000000000123456789199999999);
    end;

    // The value sets of the page cells: SMALL (Hit/Long above), BIG (0.12345678901234567891 and 28 decimals) and INT (rows 1, 2, 3;
    // the long value is 2.000000000000000000000000001).
    procedure ValueOf(ValueSet: Code[10]; Decimals: Integer): Decimal
    begin
        case ValueSet of
            'BIG':
                if Decimals = 28 then
                    exit(0.1234567890123456789199999999)
                else
                    exit(0.12345678901234567891);
            'INT':
                if Decimals = 28 then
                    exit(2.000000000000000000000000001)
                else
                    exit(2);
        end;
        if Decimals = 28 then
            exit(Long());
        exit(Hit());
    end;

    procedure Log(What: Code[1]; RowId: Integer)
    var
        L: Record "DKR Log";
    begin
        if L.FindLast() then;
        L."Entry No." += 1;
        L.What := What + Format(RowId);
        L.Insert();
    end;

    procedure ClearLog()
    var
        L: Record "DKR Log";
    begin
        L.DeleteAll();
    end;

    procedure Logged() Result: Text
    var
        L: Record "DKR Log";
    begin
        if L.FindSet() then
            repeat
                Result += L.What;
            until L.Next() = 0;
    end;

    // Rows 1 to 3 hold Lo, Hit and Hi in every Decimal column; Info is '-'. A 'P' table has 4 fields, an 'S' table has 6.
    procedure Seed(TableNo: Integer)
    begin
        SeedSet(TableNo, 'SMALL');
    end;

    procedure SeedSet(TableNo: Integer; ValueSet: Code[10])
    var
        R: RecordRef;
        V: Decimal;
        Step: Decimal;
        i: Integer;
    begin
        Step := 0.00000000000000000001;
        if ValueSet = 'INT' then
            Step := 1;
        if ValueSet = 'BIG' then
            Step := 0.01;
        R.Open(TableNo);
        R.DeleteAll(false);
        for i := 1 to 3 do begin
            V := ValueOf(ValueSet, 20) + (i - 2) * Step;
            R.Init();
            R.Field(1).Value := i;
            R.Field(2).Value := V;
            if R.FieldCount() = 4 then begin
                R.Field(3).Value := Power(10, i - 1);
                R.Field(4).Value := '-';
            end else begin
                R.Field(3).Value := V;
                R.Field(4).Value := V;
                R.Field(5).Value := Power(10, i - 1);
                R.Field(6).Value := '-';
            end;
            R.Insert(false);
        end;
        R.Close();
        ClearLog();
    end;

    // 'n=<rows the filter counts before> rows=<rows before>/<rows after> left=<ids> x=<ids with Info x> log=<trigger log>'
    procedure State(TableNo: Integer; Counted: Integer): Text
    var
        R: RecordRef;
        Left: Text;
        Changed: Text;
        After: Integer;
        InfoNo: Integer;
    begin
        R.Open(TableNo);
        InfoNo := R.FieldCount();
        if R.FindSet() then
            repeat
                After += 1;
                Left += Format(R.Field(1).Value());
                if Format(R.Field(InfoNo).Value()) = 'x' then
                    Changed += Format(R.Field(1).Value());
            until R.Next() = 0;
        exit(StrSubstNo('n=%1 rows=3/%2 left=%3 x=%4 log=%5', Counted, After, Left, Changed, Logged()));
    end;
}

codeunit 52361 "DKR SubBefore"
{
    [EventSubscriber(ObjectType::Table, Database::"DKR P SubBefore", OnBeforeModifyEvent, '', false, false)]
    local procedure PModify(var Rec: Record "DKR P SubBefore"; var xRec: Record "DKR P SubBefore"; RunTrigger: Boolean)
    var
        Fix: Codeunit "DKR Fixture";
    begin
        if not Rec.IsTemporary() then
            Fix.Log('M', Rec.Id);
    end;

    [EventSubscriber(ObjectType::Table, Database::"DKR P SubBefore", OnBeforeDeleteEvent, '', false, false)]
    local procedure PDelete(var Rec: Record "DKR P SubBefore"; RunTrigger: Boolean)
    var
        Fix: Codeunit "DKR Fixture";
    begin
        if not Rec.IsTemporary() then
            Fix.Log('D', Rec.Id);
    end;

    [EventSubscriber(ObjectType::Table, Database::"DKR S SubBefore", OnBeforeModifyEvent, '', false, false)]
    local procedure SModify(var Rec: Record "DKR S SubBefore"; var xRec: Record "DKR S SubBefore"; RunTrigger: Boolean)
    var
        Fix: Codeunit "DKR Fixture";
    begin
        if not Rec.IsTemporary() then
            Fix.Log('M', Rec.Id);
    end;

    [EventSubscriber(ObjectType::Table, Database::"DKR S SubBefore", OnBeforeDeleteEvent, '', false, false)]
    local procedure SDelete(var Rec: Record "DKR S SubBefore"; RunTrigger: Boolean)
    var
        Fix: Codeunit "DKR Fixture";
    begin
        if not Rec.IsTemporary() then
            Fix.Log('D', Rec.Id);
    end;
}

codeunit 52362 "DKR SubAfter"
{
    [EventSubscriber(ObjectType::Table, Database::"DKR P SubAfter", OnAfterModifyEvent, '', false, false)]
    local procedure PModify(var Rec: Record "DKR P SubAfter"; var xRec: Record "DKR P SubAfter"; RunTrigger: Boolean)
    var
        Fix: Codeunit "DKR Fixture";
    begin
        if not Rec.IsTemporary() then
            Fix.Log('M', Rec.Id);
    end;

    [EventSubscriber(ObjectType::Table, Database::"DKR P SubAfter", OnAfterDeleteEvent, '', false, false)]
    local procedure PDelete(var Rec: Record "DKR P SubAfter"; RunTrigger: Boolean)
    var
        Fix: Codeunit "DKR Fixture";
    begin
        if not Rec.IsTemporary() then
            Fix.Log('D', Rec.Id);
    end;

    [EventSubscriber(ObjectType::Table, Database::"DKR S SubAfter", OnAfterModifyEvent, '', false, false)]
    local procedure SModify(var Rec: Record "DKR S SubAfter"; var xRec: Record "DKR S SubAfter"; RunTrigger: Boolean)
    var
        Fix: Codeunit "DKR Fixture";
    begin
        if not Rec.IsTemporary() then
            Fix.Log('M', Rec.Id);
    end;

    [EventSubscriber(ObjectType::Table, Database::"DKR S SubAfter", OnAfterDeleteEvent, '', false, false)]
    local procedure SDelete(var Rec: Record "DKR S SubAfter"; RunTrigger: Boolean)
    var
        Fix: Codeunit "DKR Fixture";
    begin
        if not Rec.IsTemporary() then
            Fix.Log('D', Rec.Id);
    end;
}

codeunit 52363 "DKR Db Triggers"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure Setup(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    begin
        if TableId in [Database::"DKR P Db", Database::"DKR S Db"] then begin
            OnDatabaseModify := true;
            OnDatabaseDelete := true;
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseModify', '', false, false)]
    local procedure DatabaseModify(RecRef: RecordRef)
    begin
        Seen('M', RecRef);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseDelete', '', false, false)]
    local procedure DatabaseDelete(RecRef: RecordRef)
    begin
        Seen('D', RecRef);
    end;

    local procedure Seen(Letter: Code[1]; RecRef: RecordRef)
    var
        Fix: Codeunit "DKR Fixture";
        RowId: Integer;
    begin
        if RecRef.IsTemporary() or not (RecRef.Number() in [Database::"DKR P Db", Database::"DKR S Db"]) then
            exit;
        RowId := RecRef.Field(1).Value();
        Fix.Log(Letter, RowId);
    end;
}
