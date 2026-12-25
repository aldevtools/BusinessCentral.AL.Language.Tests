// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-deleteall-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own table 98966, single instance subscriber codeunit 98968 (events of the own table
//   only), test codeunit 98969.
// local object: the OnDelete trigger and the subscribers of the own table make the read whose effect on the order of DeleteAll is under test.
// Area: row code of a DeleteAll over three rows with a Get, in OnDatabaseDelete, of a temporary "Change Log Setup (Table)" that holds the
//   row it asks for (filled before the DeleteAll, held in a single instance codeunit). DeleteAll(true) and DeleteAll(false), Ascending(false);
//   DeleteAll(true) ascending.
// Not in this area: a Get that finds no row, another place, another temporary table.
//   Stored tables: codeunit 90667 "DRO Probe", RowCodeReads_*.
// Fact: the Get gives true and does not change the order: descending gives rows 3,2,1, ascending 1,2,3, each row's code before the next row.
// Probe: observed on BC 28.5 (BC on Linux); BC 27.5 and 29.0 by the corpus CI.
// BC versions: 27, 28, 29

table 98966 "DRO Setup Row"
{
    DataClassification = SystemMetadata;
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
    trigger OnDelete()
    var
        Subs: Codeunit "DRO Setup Subs";
    begin
        Subs.Add('T' + Format(Rec.Id));
    end;
}

// Holds the temporary Change Log Setup (Table) as the change log of Base Application does: filled before the DeleteAll, read in OnDatabaseDelete.
codeunit 98968 "DRO Setup Subs"
{
    SingleInstance = true;

    var
        Cached: Record "Change Log Setup (Table)" temporary;
        Trace: Text;

    procedure Prepare()
    begin
        Cached.Reset();
        Cached.DeleteAll(false);
        Cached.Init();
        Cached."Table No." := Database::"DRO Setup Row";
        Cached.Insert(false);
        Trace := '';
    end;

    procedure Add(Line: Text)
    begin
        if Trace <> '' then
            Trace += ',';
        Trace += Line;
    end;

    procedure Take(): Text
    begin
        exit(Trace);
    end;

    [EventSubscriber(ObjectType::Table, Database::"DRO Setup Row", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure OnBeforeDelete(var Rec: Record "DRO Setup Row")
    begin
        Add('B' + Format(Rec.Id));
    end;

    [EventSubscriber(ObjectType::Table, Database::"DRO Setup Row", 'OnAfterDeleteEvent', '', false, false)]
    local procedure OnAfterDelete(var Rec: Record "DRO Setup Row")
    begin
        Add('A' + Format(Rec.Id));
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure OnGetSetup(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    begin
        if TableId = Database::"DRO Setup Row" then
            OnDatabaseDelete := true;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseDelete', '', false, false)]
    local procedure OnDatabaseDelete(RecRef: RecordRef)
    var
        Row: Record "DRO Setup Row";
        Found: Boolean;
    begin
        if RecRef.Number() <> Database::"DRO Setup Row" then
            exit;
        RecRef.SetTable(Row);
        Found := Cached.Get(RecRef.Number());
        Add('d' + Format(Row.Id) + '=' + Format(Found, 0, 9));
    end;
}

codeunit 98969 "DRO Setup Probe"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Check(Descending: Boolean; Run: Boolean; Expected: Text)
    var
        Row: Record "DRO Setup Row";
        Subs: Codeunit "DRO Setup Subs";
        Observer: Codeunit "Probe Observer";
        i: Integer;
    begin
        Row.DeleteAll(false);
        for i := 1 to 3 do begin
            Row.Init();
            Row.Id := i;
            Row.Insert(false);
        end;
        Subs.Prepare();
        Clear(Row);
        if Descending then
            Row.Ascending(false);
        Row.DeleteAll(Run);
        Observer.Observe('trace', Subs.Take());
        Observer.Observe('left', Format(Row.Count()));
        Observer.Expect('trace', Expected);
        Observer.Expect('left', '0');
        Observer.Verify();
    end;

    [Test]
    procedure RowCodeReads_TempChangeLogSetupGet_Descending_RunTriggerTrue()
    begin
        Check(true, true, 'B3,T3,d3=true,A3,B2,T2,d2=true,A2,B1,T1,d1=true,A1');
    end;

    [Test]
    procedure RowCodeReads_TempChangeLogSetupGet_Descending_RunTriggerFalse()
    begin
        Check(true, false, 'B3,d3=true,A3,B2,d2=true,A2,B1,d1=true,A1');
    end;

    [Test]
    procedure RowCodeReads_TempChangeLogSetupGet_Ascending_RunTriggerTrue()
    begin
        Check(false, true, 'B1,T1,d1=true,A1,B2,T2,d2=true,A2,B3,T3,d3=true,A3');
    end;
}
