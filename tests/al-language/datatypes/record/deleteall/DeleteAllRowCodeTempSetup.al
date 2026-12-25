// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-deleteall-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own table 90670, single instance subscriber codeunit 90668 (events of the own table
//   only), test codeunit 90669.
// local object: the OnDelete trigger and the subscribers of the own table make the read whose effect on the order of DeleteAll is under test.
// Area: row code of a DeleteAll with a Get, in OnDatabaseDelete, of a temporary "Change Log Setup (Table)" that holds the
//   row it asks for (filled before the DeleteAll, held in a single instance codeunit). DeleteAll(true) and DeleteAll(false) over three rows, Ascending(false);
//   DeleteAll(true) ascending. Over five rows, both values of RunTrigger, the other forms of the statement: Ascending(false) with a filter
//   (on the primary key, on another field), on a secondary key, with MarkedOnly and on a RecordRef (plain, with a filter on the
//   primary key, with the secondary key descending in its view); SetAscending(Grp, false) of the secondary key field; the filter
//   (on the primary key) and MarkedOnly also with the secondary key.
// Not in this area: a Get that finds no row, another place, another temporary table.
//   Stored tables: codeunit 90667 "DRO Probe", RowCodeReads_*.
// Fact: the Get gives true and does not change the order: descending gives rows 3,2,1, ascending 1,2,3, each row's code before the next row.
//   In every other form too: Ascending(false) reverses the primary key inside equal key values, SetAscending(Grp, false) does not.
// Probe: observed on BC 28.5 (BC on Linux); BC 27.5 and 29.0 by the corpus CI.
// BC versions: 27, 28, 29

table 90670 "DRO Setup Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Grp; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(ByGrp; Grp) { }
    }
    trigger OnDelete()
    var
        Subs: Codeunit "DRO Setup Subs";
    begin
        Subs.Add('T' + Format(Rec.Id));
    end;
}

// Holds the temporary Change Log Setup (Table) as the change log of Base Application does: filled before the DeleteAll, read in OnDatabaseDelete.
codeunit 90668 "DRO Setup Subs"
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

codeunit 90669 "DRO Setup Probe"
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

    // Rows 1 to 5 with Grp 2,3,1,2,3. A form stands for the calls on the record before its DeleteAll.
    local procedure ObserveForm(var Observer: Codeunit "Probe Observer"; Form: Text; Run: Boolean; Order: Text; Left: Integer)
    var
        Row: Record "DRO Setup Row";
        RecRef: RecordRef;
        Subs: Codeunit "DRO Setup Subs";
        Name: Text;
        Id: Text;
        Expected: Text;
        i: Integer;
    begin
        Row.DeleteAll(false);
        for i := 1 to 5 do begin
            Row.Init();
            Row.Id := i;
            case i of
                1, 4:
                    Row.Grp := 2;
                2, 5:
                    Row.Grp := 3;
                3:
                    Row.Grp := 1;
            end;
            Row.Insert(false);
        end;
        Subs.Prepare();
        Clear(Row);

        if Form.StartsWith('recordref') then begin
            RecRef.Open(Database::"DRO Setup Row");
            if Form = 'recordref_filter' then
                RecRef.Field(1).SetRange(2, 4);
            if Form = 'recordref_secondary' then
                RecRef.SetView('sorting(Grp) order(descending)')
            else
                RecRef.Ascending(false);
            RecRef.DeleteAll(Run);
        end else begin
            if Form.StartsWith('marked') then begin
                Row.Get(2);
                Row.Mark(true);
                Row.Get(4);
                Row.Mark(true);
                Row.MarkedOnly(true);
            end;
            if Form.Contains('secondary') then
                Row.SetCurrentKey(Grp);
            if Form.EndsWith('filter') then
                Row.SetRange(Id, 2, 4);
            if Form = 'filter_other_field' then
                Row.SetRange(Grp, 2, 3);
            if Form.StartsWith('setascending') then
                Row.SetAscending(Grp, false)
            else
                Row.Ascending(false);
            Row.DeleteAll(Run);
        end;

        foreach Id in Order.Split(',') do begin
            if Expected <> '' then
                Expected += ',';
            Expected += 'B' + Id;
            if Run then
                Expected += ',T' + Id;
            Expected += ',d' + Id + '=true,A' + Id;
        end;
        Row.Reset();
        Name := Form + '_' + Format(Run, 0, 9);
        Observer.Observe(Name, Subs.Take());
        Observer.Observe(Name + '|left', Format(Row.Count()));
        Observer.Expect(Name, Expected);
        Observer.Expect(Name + '|left', Format(Left));
    end;

    [Test]
    procedure RowCodeReads_TempChangeLogSetupGet_Filter_Order()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveForm(Observer, 'filter', true, '4,3,2', 2);
        ObserveForm(Observer, 'filter', false, '4,3,2', 2);
        ObserveForm(Observer, 'filter_other_field', true, '5,4,2,1', 1);
        ObserveForm(Observer, 'filter_other_field', false, '5,4,2,1', 1);
        Observer.Verify();
    end;

    [Test]
    procedure RowCodeReads_TempChangeLogSetupGet_SecondaryKey_Order()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveForm(Observer, 'secondary', true, '5,2,4,1,3', 0);
        ObserveForm(Observer, 'secondary', false, '5,2,4,1,3', 0);
        ObserveForm(Observer, 'secondary_filter', true, '2,4,3', 2);
        ObserveForm(Observer, 'secondary_filter', false, '2,4,3', 2);
        Observer.Verify();
    end;

    [Test]
    procedure RowCodeReads_TempChangeLogSetupGet_SetAscending_Order()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveForm(Observer, 'setascending_secondary', true, '2,5,1,4,3', 0);
        ObserveForm(Observer, 'setascending_secondary', false, '2,5,1,4,3', 0);
        ObserveForm(Observer, 'setascending_secondary_filter', true, '2,4,3', 2);
        ObserveForm(Observer, 'setascending_secondary_filter', false, '2,4,3', 2);
        Observer.Verify();
    end;

    [Test]
    procedure RowCodeReads_TempChangeLogSetupGet_MarkedOnly_Order()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveForm(Observer, 'marked', true, '4,2', 3);
        ObserveForm(Observer, 'marked', false, '4,2', 3);
        ObserveForm(Observer, 'marked_secondary', true, '2,4', 3);
        ObserveForm(Observer, 'marked_secondary', false, '2,4', 3);
        Observer.Verify();
    end;

    [Test]
    procedure RowCodeReads_TempChangeLogSetupGet_RecordRef_Order()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveForm(Observer, 'recordref', true, '5,4,3,2,1', 0);
        ObserveForm(Observer, 'recordref', false, '5,4,3,2,1', 0);
        ObserveForm(Observer, 'recordref_filter', true, '4,3,2', 2);
        ObserveForm(Observer, 'recordref_filter', false, '4,3,2', 2);
        ObserveForm(Observer, 'recordref_secondary', true, '5,2,4,1,3', 0);
        ObserveForm(Observer, 'recordref_secondary', false, '5,2,4,1,3', 0);
        Observer.Verify();
    end;
}
