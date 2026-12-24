// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-deleteall-method
// Scope: in-scope
// Fixtures used: SH Trace (codeunit 53001); own tables 90668 and 90669, static subscriber codeunit 90670 (events of the own table only).
// Tests: codeunit 90667 "DRO Probe" (DROLog.Codeunit.al), RowCodeReads_*.
// local object: the OnDelete trigger and the subscribers of the own table make the reads whose effect on the order of DeleteAll is under test.
// Area: row code of a DeleteAll over three rows that reads stored rows, 11 kinds of read (another table with two rows: IsEmpty, IsEmpty
//   with a filter, Count, Get, FindFirst, FindSet, Count through a RecordRef, a count FlowField; the own table: IsEmpty, Count, FindSet)
//   at 4 places (OnBeforeDeleteEvent, OnDelete, OnDatabaseDelete, OnAfterDeleteEvent), Ascending(false) and ascending.
//   DeleteAll(true) at every place; DeleteAll(false) only descending with the read in OnDatabaseDelete.
// Not in this area: writes, Commit and errors in the row code, secondary keys, MarkedOnly, a temporary record, a RecordRef as the caller.
// Facts (the same for every kind of read and place):
//   - A read in the row code does not change the order: descending gives rows 3,2,1, ascending 1,2,3, each row's code before the next row.
//   - A read of the own table sees the row still stored in OnBeforeDeleteEvent, OnDelete and OnDatabaseDelete, and gone in
//     OnAfterDeleteEvent; the rows of earlier turns are gone.
// Probe: observed on BC 28.5 (BC on Linux); BC 27.5 and 29.0 by the corpus CI.
// BC versions: 27, 28, 29

table 90668 "DRO Read Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Place; Text[1]) { }
        field(3; Kind; Text[30]) { }
        field(4; Others; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("DRO Read Other");
        }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnDelete()
    var
        Subs: Codeunit "DRO Read Subs";
    begin
        Subs.RunAt('T', Rec);
    end;
}

table 90669 "DRO Read Other"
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
}

codeunit 90670 "DRO Read Subs"
{
    var
        Log: Codeunit "SH Trace";

    // One step of the row code: logs the step and the row; at the row's own place it also reads and logs what it read.
    procedure RunAt(Place: Text; var Row: Record "DRO Read Row")
    begin
        if Row.Place = Place then
            Log.Add(Place + Format(Row.Id) + '=' + ReadNow(Row))
        else
            Log.Add(Place + Format(Row.Id));
    end;

    local procedure ReadNow(var Row: Record "DRO Read Row") Result: Text
    var
        Other: Record "DRO Read Other";
        Own: Record "DRO Read Row";
        RecRef: RecordRef;
    begin
        case Row.Kind of
            'other isempty':
                Result := Format(Other.IsEmpty(), 0, 9);
            'other filtered isempty':
                begin
                    Other.SetRange(Id, 9);
                    Result := Format(Other.IsEmpty(), 0, 9);
                end;
            'other count':
                Result := Format(Other.Count());
            'other get':
                begin
                    Other.Get(2);
                    Result := Format(Other.Id);
                end;
            'other findfirst':
                begin
                    Other.FindFirst();
                    Result := Format(Other.Id);
                end;
            'other findset':
                begin
                    if Other.FindSet() then
                        repeat
                            Result += Format(Other.Id);
                        until Other.Next() = 0;
                end;
            'other recordref count':
                begin
                    RecRef.Open(Database::"DRO Read Other");
                    Result := Format(RecRef.Count());
                end;
            'flowfield':
                begin
                    Row.CalcFields(Others);
                    Result := Format(Row.Others);
                end;
            'own isempty':
                Result := Format(Own.IsEmpty(), 0, 9);
            'own count':
                Result := Format(Own.Count());
            'own findset':
                begin
                    if Own.FindSet() then
                        repeat
                            Result += Format(Own.Id);
                        until Own.Next() = 0;
                end;
            else
                Error('no such kind of read: %1', Row.Kind);
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"DRO Read Row", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure OnBeforeDelete(var Rec: Record "DRO Read Row"; RunTrigger: Boolean)
    begin
        RunAt('B', Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"DRO Read Row", 'OnAfterDeleteEvent', '', false, false)]
    local procedure OnAfterDelete(var Rec: Record "DRO Read Row"; RunTrigger: Boolean)
    begin
        RunAt('A', Rec);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure OnGetSetup(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    begin
        if TableId = Database::"DRO Read Row" then
            OnDatabaseDelete := true;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseDelete', '', false, false)]
    local procedure OnDatabaseDelete(RecRef: RecordRef)
    var
        Row: Record "DRO Read Row";
    begin
        if RecRef.Number() <> Database::"DRO Read Row" then
            exit;
        RecRef.SetTable(Row);
        RunAt('d', Row);
    end;
}
