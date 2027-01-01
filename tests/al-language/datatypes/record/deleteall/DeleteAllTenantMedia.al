// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-deleteall-method
// Scope: in-scope (Tenant Media and Tenant Media Set are Scope = Cloud)
// Fixtures used: Probe Observer (codeunit 69160), System Application "Base64 Convert" and "Temp Blob"; own tables 76744 to 76751,
//   table extension 76752, subscriber codeunit 76753, test codeunit 76754
// local object: the Media and MediaSet fields whose Tenant Media and Tenant Media Set rows are counted after DeleteAll, the table
//   triggers, the table extension trigger and the delete event subscribers are what is under test.
// Probe (al-runner issue 10279): which Tenant Media and Tenant Media Set rows DeleteAll removes. Per deleted row the test reports
//   pic (Tenant Media row of its Media field), items (Tenant Media rows of its MediaSet items), setrows (Tenant Media Set rows of its
//   set id), setorph (set id listed by MediaSet.FindOrphans), itemorph (items listed by Media.FindOrphans), picorph (Media field
//   listed by Media.FindOrphans). FindOrphans reads the whole database: only Contains(<own id>) is observed.
//   Cells: DeleteAll() and DeleteAll(true) on 1, 2 and 3 rows; reverse insert order; 2 items per set; SetRange filters; a table
//   without a trigger; Ascending(false); a row without a set in the middle and first; a record buffer loaded by Get; two MediaSet
//   fields (which rows hold which field, primary key, secondary key ascending and descending, secondary key in primary key order);
//   OnBeforeDeleteEvent and OnAfterDeleteEvent subscribers; MarkedOnly; an OnDelete trigger with code; a table extension
//   OnBeforeDelete trigger; a temporary record; a Media value and a MediaSet value shared by two rows.
//   What BC does (the same on 27.5, 28.5 and 29.0, every cell):
//   - Media: DeleteAll removes the Tenant Media row of every deleted row's Media field, unless a row that is not deleted still holds
//     the same media (shared picture: kept until its last holder is deleted).
//   - MediaSet: DeleteAll releases exactly ONE set: the first non-empty MediaSet value found when it walks the deleted rows in the
//     record's current key order (Ascending(false) reverses it; filters and MarkedOnly limit it to the deleted rows) and, within a
//     row, the fields in field order. That set loses its Tenant Media Set rows and its items' Tenant Media rows. Every other set of
//     the deleted rows keeps its rows: its set id is then listed by MediaSet.FindOrphans, its items are not Media orphans. A set
//     shared by two deleted rows is that one set. Rows without a set are skipped (the first row that holds a set is used).
//   - The same with DeleteAll(true), with an OnDelete trigger with code (DeleteAll() does not run it: 0 log rows; DeleteAll(true)
//     runs it: 2 log rows), with no trigger, a table extension trigger, OnBeforeDeleteEvent and OnAfterDeleteEvent subscribers, and
//     a record buffer loaded by Get.
//   - A temporary record: DeleteAll leaves every Tenant Media and Tenant Media Set row as it was (they were orphans before).
//   Not measured: DeleteAll through RecordRef; a MediaSet field of a table extension; DeleteAll inside Codeunit.Run or after Commit;
//   a filter in another filter group; an OnDelete trigger that itself deletes rows; more than two MediaSet fields; a Media field
//   shared with a row of another table.
// Every test records what BC produced with Observer.Expect and ends in Verify().
// BC versions: 27, 28, 29

table 76744 "TDA Media"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Pic; Media) { }
        field(3; Pics; MediaSet) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnDelete()
    begin
    end;
}

table 76745 "TDA Media NoTrig"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Pic; Media) { }
        field(3; Pics; MediaSet) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 76746 "TDA Media Two"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Ord; Integer) { }
        field(3; PicsA; MediaSet) { }
        field(4; PicsB; MediaSet) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(ByOrd; Ord) { }
    }
}

table 76747 "TDA Media BeforeEv"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Pic; Media) { }
        field(3; Pics; MediaSet) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 76748 "TDA Media AfterEv"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Pic; Media) { }
        field(3; Pics; MediaSet) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 76749 "TDA Media Logged"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Pic; Media) { }
        field(3; Pics; MediaSet) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnDelete()
    var
        Log: Record "TDA Log";
    begin
        Log.Init();
        Log.Text := 'del ' + Format(Id);
        Log.Insert();
    end;
}

table 76750 "TDA Log"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { AutoIncrement = true; }
        field(2; Text; Text[100]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

table 76751 "TDA Media ExtTrig"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Pic; Media) { }
        field(3; Pics; MediaSet) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

tableextension 76752 "TDA Media ExtTrig Ext" extends "TDA Media ExtTrig"
{
    trigger OnBeforeDelete()
    begin
    end;
}

codeunit 76753 "TDA Delete Subs"
{
    [EventSubscriber(ObjectType::Table, Database::"TDA Media BeforeEv", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure OnBeforeDelete(var Rec: Record "TDA Media BeforeEv"; RunTrigger: Boolean)
    begin
    end;

    [EventSubscriber(ObjectType::Table, Database::"TDA Media AfterEv", 'OnAfterDeleteEvent', '', false, false)]
    local procedure OnAfterDelete(var Rec: Record "TDA Media AfterEv"; RunTrigger: Boolean)
    begin
    end;
}

codeunit 76754 "TDA DeleteAll Media"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        SetIds: Dictionary of [Integer, Guid];
        ItemIds: Dictionary of [Integer, List of [Guid]];
        PicIds: Dictionary of [Integer, Guid];

    local procedure PngIn(var TempBlob: Codeunit "Temp Blob"; var Ins: InStream)
    var
        Base64: Codeunit "Base64 Convert";
        Out: OutStream;
    begin
        Clear(TempBlob);
        TempBlob.CreateOutStream(Out);
        Base64.FromBase64('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==', Out);
        TempBlob.CreateInStream(Ins);
    end;

    local procedure Ids3(a: Integer; b: Integer; c: Integer) L: List of [Integer]
    begin
        if a <> 0 then
            L.Add(a);
        if b <> 0 then
            L.Add(b);
        if c <> 0 then
            L.Add(c);
    end;

    local procedure ClearIds()
    begin
        Clear(SetIds);
        Clear(ItemIds);
        Clear(PicIds);
    end;

    local procedure Remember(Id: Integer; PicId: Guid; SetId: Guid; Items: List of [Guid])
    begin
        PicIds.Set(Id, PicId);
        SetIds.Set(Id, SetId);
        ItemIds.Set(Id, Items);
    end;

    // Inserts rows with the ids in Ids (in that insert order) into "TDA Media"; each row gets a picture and Items items in its media
    // set (Items = 0: no media set).
    local procedure Seed(var Row: Record "TDA Media"; Ids: List of [Integer]; Items: Integer)
    var
        Id: Integer;
    begin
        Row.Reset();
        Row.DeleteAll();
        ClearIds();
        foreach Id in Ids do
            AddRow(Row, Id, Items);
    end;

    local procedure AddRow(var Row: Record "TDA Media"; Id: Integer; Items: Integer)
    var
        TempBlob: Codeunit "Temp Blob";
        Ins: InStream;
        L: List of [Guid];
        j: Integer;
    begin
        Row.Init();
        Row.Id := Id;
        PngIn(TempBlob, Ins);
        Row.Pic.ImportStream(Ins, 'pic');
        for j := 1 to Items do begin
            PngIn(TempBlob, Ins);
            Row.Pics.ImportStream(Ins, 'set' + Format(j));
        end;
        Row.Insert();
        for j := 1 to Row.Pics.Count() do
            L.Add(Row.Pics.Item(j));
        Remember(Id, Row.Pic.MediaId(), Row.Pics.MediaId(), L);
    end;

    // The same rows (a picture and one set item each) in one of the other tables with fields Id, Pic, Pics.
    local procedure SeedOther(TableNo: Integer; Ids: List of [Integer])
    var
        NoTrig: Record "TDA Media NoTrig";
        BeforeEv: Record "TDA Media BeforeEv";
        AfterEv: Record "TDA Media AfterEv";
        Logged: Record "TDA Media Logged";
        ExtTrig: Record "TDA Media ExtTrig";
        Log: Record "TDA Log";
        TempBlob: Codeunit "Temp Blob";
        Ins: InStream;
        Id: Integer;
        L: List of [Guid];
    begin
        ClearIds();
        Log.DeleteAll();
        case TableNo of
            Database::"TDA Media NoTrig":
                NoTrig.DeleteAll();
            Database::"TDA Media BeforeEv":
                BeforeEv.DeleteAll();
            Database::"TDA Media AfterEv":
                AfterEv.DeleteAll();
            Database::"TDA Media Logged":
                Logged.DeleteAll();
            Database::"TDA Media ExtTrig":
                ExtTrig.DeleteAll();
        end;
        foreach Id in Ids do begin
            Clear(L);
            case TableNo of
                Database::"TDA Media NoTrig":
                    begin
                        NoTrig.Init();
                        NoTrig.Id := Id;
                        PngIn(TempBlob, Ins);
                        NoTrig.Pic.ImportStream(Ins, 'pic');
                        PngIn(TempBlob, Ins);
                        NoTrig.Pics.ImportStream(Ins, 'set1');
                        NoTrig.Insert();
                        L.Add(NoTrig.Pics.Item(1));
                        Remember(Id, NoTrig.Pic.MediaId(), NoTrig.Pics.MediaId(), L);
                    end;
                Database::"TDA Media BeforeEv":
                    begin
                        BeforeEv.Init();
                        BeforeEv.Id := Id;
                        PngIn(TempBlob, Ins);
                        BeforeEv.Pic.ImportStream(Ins, 'pic');
                        PngIn(TempBlob, Ins);
                        BeforeEv.Pics.ImportStream(Ins, 'set1');
                        BeforeEv.Insert();
                        L.Add(BeforeEv.Pics.Item(1));
                        Remember(Id, BeforeEv.Pic.MediaId(), BeforeEv.Pics.MediaId(), L);
                    end;
                Database::"TDA Media AfterEv":
                    begin
                        AfterEv.Init();
                        AfterEv.Id := Id;
                        PngIn(TempBlob, Ins);
                        AfterEv.Pic.ImportStream(Ins, 'pic');
                        PngIn(TempBlob, Ins);
                        AfterEv.Pics.ImportStream(Ins, 'set1');
                        AfterEv.Insert();
                        L.Add(AfterEv.Pics.Item(1));
                        Remember(Id, AfterEv.Pic.MediaId(), AfterEv.Pics.MediaId(), L);
                    end;
                Database::"TDA Media Logged":
                    begin
                        Logged.Init();
                        Logged.Id := Id;
                        PngIn(TempBlob, Ins);
                        Logged.Pic.ImportStream(Ins, 'pic');
                        PngIn(TempBlob, Ins);
                        Logged.Pics.ImportStream(Ins, 'set1');
                        Logged.Insert();
                        L.Add(Logged.Pics.Item(1));
                        Remember(Id, Logged.Pic.MediaId(), Logged.Pics.MediaId(), L);
                    end;
                Database::"TDA Media ExtTrig":
                    begin
                        ExtTrig.Init();
                        ExtTrig.Id := Id;
                        PngIn(TempBlob, Ins);
                        ExtTrig.Pic.ImportStream(Ins, 'pic');
                        PngIn(TempBlob, Ins);
                        ExtTrig.Pics.ImportStream(Ins, 'set1');
                        ExtTrig.Insert();
                        L.Add(ExtTrig.Pics.Item(1));
                        Remember(Id, ExtTrig.Pic.MediaId(), ExtTrig.Pics.MediaId(), L);
                    end;
            end;
        end;
    end;

    local procedure Tm(Id: Guid): Integer
    var
        TenantMedia: Record "Tenant Media";
    begin
        if IsNullGuid(Id) then
            exit(0);
        if TenantMedia.Get(Id) then
            exit(1);
        exit(0);
    end;

    local procedure SetRows(SetId: Guid): Integer
    var
        TMS: Record "Tenant Media Set";
    begin
        if IsNullGuid(SetId) then
            exit(0);
        TMS.SetRange(ID, SetId);
        exit(TMS.Count());
    end;

    // One observation per remembered row: r<id> = pic, items, setrows, setorph, itemorph, picorph (see the file header).
    local procedure Report(var Observer: Codeunit "Probe Observer")
    begin
        ReportAs(Observer, '');
    end;

    local procedure ReportAs(var Observer: Codeunit "Probe Observer"; Prefix: Text)
    var
        Found: List of [Guid];
        SetFound: List of [Guid];
        Id: Integer;
        G: Guid;
        Items: Integer;
        ItemOrph: Integer;
    begin
        Found := Media.FindOrphans();
        SetFound := MediaSet.FindOrphans();
        foreach Id in PicIds.Keys() do begin
            Items := 0;
            ItemOrph := 0;
            foreach G in ItemIds.Get(Id) do begin
                Items += Tm(G);
                if Found.Contains(G) then
                    ItemOrph += 1;
            end;
            Observer.Observe(Prefix + 'r' + Format(Id), StrSubstNo('pic=%1,items=%2,setrows=%3,setorph=%4,itemorph=%5,picorph=%6',
                Tm(PicIds.Get(Id)), Items, SetRows(SetIds.Get(Id)), Format(SetFound.Contains(SetIds.Get(Id))), ItemOrph,
                Format(Found.Contains(PicIds.Get(Id)))));
        end;
    end;

    [Test]
    procedure DeleteAll_TwoRows_FirstRowSetOnly()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TDA Media";
    begin
        Seed(Row, Ids3(1, 2, 0), 1);
        Row.DeleteAll();
        Report(Observer);
        Observer.Expect('r1', 'pic=0,items=0,setrows=0,setorph=No,itemorph=0,picorph=No');
        Observer.Expect('r2', 'pic=0,items=1,setrows=1,setorph=Yes,itemorph=0,picorph=No');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAllTrue_TwoRows_FirstRowSetOnly()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TDA Media";
    begin
        Seed(Row, Ids3(1, 2, 0), 1);
        Row.DeleteAll(true);
        Report(Observer);
        Observer.Expect('r1', 'pic=0,items=0,setrows=0,setorph=No,itemorph=0,picorph=No');
        Observer.Expect('r2', 'pic=0,items=1,setrows=1,setorph=Yes,itemorph=0,picorph=No');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAll_ThreeRows_FirstRowSetOnly()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TDA Media";
    begin
        Seed(Row, Ids3(1, 2, 3), 1);
        Row.DeleteAll();
        Report(Observer);
        Observer.Expect('r1', 'pic=0,items=0,setrows=0,setorph=No,itemorph=0,picorph=No');
        Observer.Expect('r2', 'pic=0,items=1,setrows=1,setorph=Yes,itemorph=0,picorph=No');
        Observer.Expect('r3', 'pic=0,items=1,setrows=1,setorph=Yes,itemorph=0,picorph=No');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAllTrue_ThreeRows_FirstRowSetOnly()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TDA Media";
    begin
        Seed(Row, Ids3(1, 2, 3), 1);
        Row.DeleteAll(true);
        Report(Observer);
        Observer.Expect('r1', 'pic=0,items=0,setrows=0,setorph=No,itemorph=0,picorph=No');
        Observer.Expect('r2', 'pic=0,items=1,setrows=1,setorph=Yes,itemorph=0,picorph=No');
        Observer.Expect('r3', 'pic=0,items=1,setrows=1,setorph=Yes,itemorph=0,picorph=No');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAll_OneRow_SetReleased()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TDA Media";
    begin
        Seed(Row, Ids3(1, 0, 0), 1);
        Row.DeleteAll();
        Report(Observer);
        Observer.Expect('r1', 'pic=0,items=0,setrows=0,setorph=No,itemorph=0,picorph=No');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAll_ReverseInsertOrder_KeyOrderDecides()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TDA Media";
    begin
        Seed(Row, Ids3(2, 1, 0), 1);
        Row.DeleteAll();
        Report(Observer);
        Observer.Expect('r2', 'pic=0,items=1,setrows=1,setorph=Yes,itemorph=0,picorph=No');
        Observer.Expect('r1', 'pic=0,items=0,setrows=0,setorph=No,itemorph=0,picorph=No');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAll_TwoItemsPerSet_FirstRowSetOnly()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TDA Media";
    begin
        Seed(Row, Ids3(1, 2, 0), 2);
        Row.DeleteAll();
        Report(Observer);
        Observer.Expect('r1', 'pic=0,items=0,setrows=0,setorph=No,itemorph=0,picorph=No');
        Observer.Expect('r2', 'pic=0,items=2,setrows=2,setorph=Yes,itemorph=0,picorph=No');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAllTrue_TwoItemsPerSet_FirstRowSetOnly()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TDA Media";
    begin
        Seed(Row, Ids3(1, 2, 0), 2);
        Row.DeleteAll(true);
        Report(Observer);
        Observer.Expect('r1', 'pic=0,items=0,setrows=0,setorph=No,itemorph=0,picorph=No');
        Observer.Expect('r2', 'pic=0,items=2,setrows=2,setorph=Yes,itemorph=0,picorph=No');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAll_FilterTwoOfThree_FirstFilteredRow()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TDA Media";
    begin
        Seed(Row, Ids3(1, 2, 3), 1);
        Row.SetRange(Id, 1, 2);
        Row.DeleteAll();
        Report(Observer);
        Observer.Expect('r1', 'pic=0,items=0,setrows=0,setorph=No,itemorph=0,picorph=No');
        Observer.Expect('r2', 'pic=0,items=1,setrows=1,setorph=Yes,itemorph=0,picorph=No');
        Observer.Expect('r3', 'pic=1,items=1,setrows=1,setorph=No,itemorph=0,picorph=No');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAll_FilterLastRowOnly_SetReleased()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TDA Media";
    begin
        Seed(Row, Ids3(1, 2, 3), 1);
        Row.SetRange(Id, 3);
        Row.DeleteAll();
        Report(Observer);
        Observer.Expect('r1', 'pic=1,items=1,setrows=1,setorph=No,itemorph=0,picorph=No');
        Observer.Expect('r2', 'pic=1,items=1,setrows=1,setorph=No,itemorph=0,picorph=No');
        Observer.Expect('r3', 'pic=0,items=0,setrows=0,setorph=No,itemorph=0,picorph=No');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAll_TableWithoutTrigger_FirstRowSetOnly()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TDA Media NoTrig";
    begin
        SeedOther(Database::"TDA Media NoTrig", Ids3(1, 2, 0));
        Row.DeleteAll();
        Report(Observer);
        Observer.Expect('r1', 'pic=0,items=0,setrows=0,setorph=No,itemorph=0,picorph=No');
        Observer.Expect('r2', 'pic=0,items=1,setrows=1,setorph=Yes,itemorph=0,picorph=No');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAll_Descending_HighestKeyFirst()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TDA Media";
    begin
        Seed(Row, Ids3(1, 2, 3), 1);
        Row.Ascending(false);
        Row.DeleteAll();
        Report(Observer);
        Observer.Expect('r1', 'pic=0,items=1,setrows=1,setorph=Yes,itemorph=0,picorph=No');
        Observer.Expect('r2', 'pic=0,items=1,setrows=1,setorph=Yes,itemorph=0,picorph=No');
        Observer.Expect('r3', 'pic=0,items=0,setrows=0,setorph=No,itemorph=0,picorph=No');
        Observer.Verify();
    end;

    // Row 2 holds a picture and no media set.
    [Test]
    procedure DeleteAll_MiddleRowWithoutSet_FirstRowSetOnly()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TDA Media";
    begin
        Seed(Row, Ids3(1, 3, 0), 1);
        AddRow(Row, 2, 0);
        Row.DeleteAll();
        Report(Observer);
        Observer.Expect('r1', 'pic=0,items=0,setrows=0,setorph=No,itemorph=0,picorph=No');
        Observer.Expect('r3', 'pic=0,items=1,setrows=1,setorph=Yes,itemorph=0,picorph=No');
        Observer.Expect('r2', 'pic=0,items=0,setrows=0,setorph=No,itemorph=0,picorph=No');
        Observer.Verify();
    end;

    // Row 1 holds a picture and no media set; rows 2 and 3 hold one.
    [Test]
    procedure DeleteAll_FirstRowWithoutSet_LaterSets()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TDA Media";
    begin
        Seed(Row, Ids3(2, 3, 0), 1);
        AddRow(Row, 1, 0);
        Row.DeleteAll();
        Report(Observer);
        Observer.Expect('r2', 'pic=0,items=0,setrows=0,setorph=No,itemorph=0,picorph=No');
        Observer.Expect('r3', 'pic=0,items=1,setrows=1,setorph=Yes,itemorph=0,picorph=No');
        Observer.Expect('r1', 'pic=0,items=0,setrows=0,setorph=No,itemorph=0,picorph=No');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAll_BufferLoadedByGet_FirstRowSetOnly()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TDA Media";
    begin
        Seed(Row, Ids3(1, 2, 3), 1);
        Row.Get(2);
        Row.DeleteAll();
        Report(Observer);
        Observer.Expect('r1', 'pic=0,items=0,setrows=0,setorph=No,itemorph=0,picorph=No');
        Observer.Expect('r2', 'pic=0,items=1,setrows=1,setorph=Yes,itemorph=0,picorph=No');
        Observer.Expect('r3', 'pic=0,items=1,setrows=1,setorph=Yes,itemorph=0,picorph=No');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAll_MarkedOnly_FirstMarkedRow()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TDA Media";
    begin
        Seed(Row, Ids3(1, 2, 3), 1);
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Row.DeleteAll();
        Report(Observer);
        Observer.Expect('r1', 'pic=1,items=1,setrows=1,setorph=No,itemorph=0,picorph=No');
        Observer.Expect('r2', 'pic=0,items=0,setrows=0,setorph=No,itemorph=0,picorph=No');
        Observer.Expect('r3', 'pic=0,items=1,setrows=1,setorph=Yes,itemorph=0,picorph=No');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAll_BeforeDeleteSubscriber_Sets()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TDA Media BeforeEv";
    begin
        SeedOther(Database::"TDA Media BeforeEv", Ids3(1, 2, 0));
        Row.DeleteAll();
        Report(Observer);
        Observer.Expect('r1', 'pic=0,items=0,setrows=0,setorph=No,itemorph=0,picorph=No');
        Observer.Expect('r2', 'pic=0,items=1,setrows=1,setorph=Yes,itemorph=0,picorph=No');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAllTrue_BeforeDeleteSubscriber_Sets()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TDA Media BeforeEv";
    begin
        SeedOther(Database::"TDA Media BeforeEv", Ids3(1, 2, 0));
        Row.DeleteAll(true);
        Report(Observer);
        Observer.Expect('r1', 'pic=0,items=0,setrows=0,setorph=No,itemorph=0,picorph=No');
        Observer.Expect('r2', 'pic=0,items=1,setrows=1,setorph=Yes,itemorph=0,picorph=No');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAll_AfterDeleteSubscriber_Sets()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TDA Media AfterEv";
    begin
        SeedOther(Database::"TDA Media AfterEv", Ids3(1, 2, 0));
        Row.DeleteAll();
        Report(Observer);
        Observer.Expect('r1', 'pic=0,items=0,setrows=0,setorph=No,itemorph=0,picorph=No');
        Observer.Expect('r2', 'pic=0,items=1,setrows=1,setorph=Yes,itemorph=0,picorph=No');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAll_OnDeleteWithCode_NotRun()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TDA Media Logged";
        Log: Record "TDA Log";
    begin
        SeedOther(Database::"TDA Media Logged", Ids3(1, 2, 0));
        Row.DeleteAll();
        Report(Observer);
        Observer.Observe('log rows', Format(Log.Count()));
        Observer.Expect('r1', 'pic=0,items=0,setrows=0,setorph=No,itemorph=0,picorph=No');
        Observer.Expect('r2', 'pic=0,items=1,setrows=1,setorph=Yes,itemorph=0,picorph=No');
        Observer.Expect('log rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAllTrue_OnDeleteWithCode_Run()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TDA Media Logged";
        Log: Record "TDA Log";
    begin
        SeedOther(Database::"TDA Media Logged", Ids3(1, 2, 0));
        Row.DeleteAll(true);
        Report(Observer);
        Observer.Observe('log rows', Format(Log.Count()));
        Observer.Expect('r1', 'pic=0,items=0,setrows=0,setorph=No,itemorph=0,picorph=No');
        Observer.Expect('r2', 'pic=0,items=1,setrows=1,setorph=Yes,itemorph=0,picorph=No');
        Observer.Expect('log rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAll_TableExtensionTrigger_Sets()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TDA Media ExtTrig";
    begin
        SeedOther(Database::"TDA Media ExtTrig", Ids3(1, 2, 0));
        Row.DeleteAll();
        Report(Observer);
        Observer.Expect('r1', 'pic=0,items=0,setrows=0,setorph=No,itemorph=0,picorph=No');
        Observer.Expect('r2', 'pic=0,items=1,setrows=1,setorph=Yes,itemorph=0,picorph=No');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAllTrue_TableExtensionTrigger_Sets()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TDA Media ExtTrig";
    begin
        SeedOther(Database::"TDA Media ExtTrig", Ids3(1, 2, 0));
        Row.DeleteAll(true);
        Report(Observer);
        Observer.Expect('r1', 'pic=0,items=0,setrows=0,setorph=No,itemorph=0,picorph=No');
        Observer.Expect('r2', 'pic=0,items=1,setrows=1,setorph=Yes,itemorph=0,picorph=No');
        Observer.Verify();
    end;

    // Two rows of a temporary "TDA Media"; their Media and MediaSet values are written to Tenant Media and Tenant Media Set.
    [Test]
    procedure DeleteAll_Temporary_TenantRows()
    var
        Observer: Codeunit "Probe Observer";
        TempRow: Record "TDA Media" temporary;
        TempBlob: Codeunit "Temp Blob";
        Ins: InStream;
        L: List of [Guid];
        Id: Integer;
    begin
        ClearIds();
        for Id := 1 to 2 do begin
            Clear(L);
            TempRow.Init();
            TempRow.Id := Id;
            PngIn(TempBlob, Ins);
            TempRow.Pic.ImportStream(Ins, 'pic');
            PngIn(TempBlob, Ins);
            TempRow.Pics.ImportStream(Ins, 'set1');
            TempRow.Insert();
            L.Add(TempRow.Pics.Item(1));
            Remember(Id, TempRow.Pic.MediaId(), TempRow.Pics.MediaId(), L);
        end;
        ReportAs(Observer, 'before|');
        TempRow.DeleteAll();
        Observer.Observe('after|count', Format(TempRow.Count()));
        ReportAs(Observer, 'after|');
        Observer.Expect('before|r1', 'pic=1,items=1,setrows=1,setorph=Yes,itemorph=0,picorph=Yes');
        Observer.Expect('before|r2', 'pic=1,items=1,setrows=1,setorph=Yes,itemorph=0,picorph=Yes');
        Observer.Expect('after|count', '0');
        Observer.Expect('after|r1', 'pic=1,items=1,setrows=1,setorph=Yes,itemorph=0,picorph=Yes');
        Observer.Expect('after|r2', 'pic=1,items=1,setrows=1,setorph=Yes,itemorph=0,picorph=Yes');
        Observer.Verify();
    end;

    // Rows 1, 2 and 3 hold the same picture (assigned from row 1) and their own set; DeleteAll of rows 1 and 2, then of row 3.
    [Test]
    procedure DeleteAll_SharedPicture_RowKeptWhileHeld()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TDA Media";
        First: Record "TDA Media";
        TempBlob: Codeunit "Temp Blob";
        Ins: InStream;
        L: List of [Guid];
        Id: Integer;
    begin
        Seed(Row, Ids3(1, 0, 0), 1);
        First.Get(1);
        for Id := 2 to 3 do begin
            Clear(L);
            Row.Init();
            Row.Id := Id;
            Row.Pic := First.Pic;
            PngIn(TempBlob, Ins);
            Row.Pics.ImportStream(Ins, 'set1');
            Row.Insert();
            L.Add(Row.Pics.Item(1));
            Remember(Id, Row.Pic.MediaId(), Row.Pics.MediaId(), L);
        end;
        Observer.Observe('same picture', Format((PicIds.Get(2) = PicIds.Get(1)) and (PicIds.Get(3) = PicIds.Get(1))));
        Row.SetRange(Id, 1, 2);
        Row.DeleteAll();
        Report(Observer);
        Row.SetRange(Id, 3);
        Row.DeleteAll();
        Observer.Observe('after row 3|pic', Format(Tm(PicIds.Get(1))));
        Observer.Expect('same picture', 'Yes');
        Observer.Expect('r1', 'pic=1,items=0,setrows=0,setorph=No,itemorph=0,picorph=No');
        Observer.Expect('r2', 'pic=1,items=1,setrows=1,setorph=Yes,itemorph=0,picorph=No');
        Observer.Expect('r3', 'pic=1,items=1,setrows=1,setorph=No,itemorph=0,picorph=No');
        Observer.Expect('after row 3|pic', '0');
        Observer.Verify();
    end;

    // Rows 1 and 2 hold the same media set (row 2's assigned from row 1) and their own picture.
    [Test]
    procedure DeleteAll_SharedSet_TwoRows()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TDA Media";
        First: Record "TDA Media";
        TempBlob: Codeunit "Temp Blob";
        Ins: InStream;
        L: List of [Guid];
    begin
        Seed(Row, Ids3(1, 0, 0), 1);
        First.Get(1);
        Row.Init();
        Row.Id := 2;
        PngIn(TempBlob, Ins);
        Row.Pic.ImportStream(Ins, 'pic');
        Row.Pics := First.Pics;
        Row.Insert();
        L.Add(Row.Pics.Item(1));
        Remember(2, Row.Pic.MediaId(), Row.Pics.MediaId(), L);
        Observer.Observe('same set', Format(SetIds.Get(2) = SetIds.Get(1)));
        Row.Reset();
        Row.DeleteAll();
        Report(Observer);
        Observer.Expect('same set', 'Yes');
        Observer.Expect('r1', 'pic=0,items=0,setrows=0,setorph=No,itemorph=0,picorph=No');
        Observer.Expect('r2', 'pic=0,items=0,setrows=0,setorph=No,itemorph=0,picorph=No');
        Observer.Verify();
    end;

    // Two MediaSet fields on rows 1, 2 and 3. Shape names the fields each row holds a set in, per row id ('A', 'B', 'AB'); Ord sets the
    // field Ord per row id (key ByOrd).
    local procedure SeedTwo(var Row: Record "TDA Media Two"; Shape: List of [Text]; Ord: List of [Integer]; var A: array[3] of Guid; var B: array[3] of Guid; var AI: array[3] of Guid; var BI: array[3] of Guid)
    var
        TempBlob: Codeunit "Temp Blob";
        Ins: InStream;
        i: Integer;
    begin
        Row.Reset();
        Row.DeleteAll();
        for i := 1 to 3 do begin
            Row.Init();
            Row.Id := i;
            Row.Ord := Ord.Get(i);
            if Shape.Get(i).Contains('A') then begin
                PngIn(TempBlob, Ins);
                Row.PicsA.ImportStream(Ins, 'a');
                AI[i] := Row.PicsA.Item(1);
            end;
            if Shape.Get(i).Contains('B') then begin
                PngIn(TempBlob, Ins);
                Row.PicsB.ImportStream(Ins, 'b');
                BI[i] := Row.PicsB.Item(1);
            end;
            Row.Insert();
            A[i] := Row.PicsA.MediaId();
            B[i] := Row.PicsB.MediaId();
        end;
    end;

    local procedure Shape3(a: Text; b: Text; c: Text) L: List of [Text]
    begin
        L.Add(a);
        L.Add(b);
        L.Add(c);
    end;

    // Per row: aitem/bitem = Tenant Media row of the item of set A/B, arows/brows = Tenant Media Set rows of set A/B.
    local procedure ReportTwo(var Observer: Codeunit "Probe Observer"; A: array[3] of Guid; B: array[3] of Guid; AI: array[3] of Guid; BI: array[3] of Guid)
    var
        i: Integer;
    begin
        for i := 1 to 3 do
            Observer.Observe('r' + Format(i), StrSubstNo('aitem=%1,arows=%2,bitem=%3,brows=%4', Tm(AI[i]), SetRows(A[i]), Tm(BI[i]), SetRows(B[i])));
    end;

    local procedure TwoCell(var Observer: Codeunit "Probe Observer"; Shape: List of [Text]; Ord: List of [Integer]; ByOrd: Boolean; Descending: Boolean)
    var
        Row: Record "TDA Media Two";
        A: array[3] of Guid;
        B: array[3] of Guid;
        AI: array[3] of Guid;
        BI: array[3] of Guid;
        i: Integer;
        SameIds: Boolean;
    begin
        SeedTwo(Row, Shape, Ord, A, B, AI, BI);
        for i := 1 to 3 do
            if (not IsNullGuid(A[i])) and (A[i] = B[i]) then
                SameIds := true;
        Observer.Observe('a row holds one set id in A and B', Format(SameIds));
        if ByOrd then
            Row.SetCurrentKey(Ord);
        if Descending then
            Row.Ascending(false);
        Row.DeleteAll();
        ReportTwo(Observer, A, B, AI, BI);
    end;

    // Row 1 holds only B, rows 2 and 3 both. Key order 1, 2, 3.
    [Test]
    procedure DeleteAll_TwoSetFields_PrimaryKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        TwoCell(Observer, Shape3('B', 'AB', 'AB'), Ids3(20, 30, 10), false, false);
        Observer.Expect('a row holds one set id in A and B', 'No');
        Observer.Expect('r1', 'aitem=0,arows=0,bitem=0,brows=0');
        Observer.Expect('r2', 'aitem=1,arows=1,bitem=1,brows=1');
        Observer.Expect('r3', 'aitem=1,arows=1,bitem=1,brows=1');
        Observer.Verify();
    end;

    // Same rows; key ByOrd sorts them 3, 1, 2.
    [Test]
    procedure DeleteAll_TwoSetFields_SecondaryKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        TwoCell(Observer, Shape3('B', 'AB', 'AB'), Ids3(20, 30, 10), true, false);
        Observer.Expect('a row holds one set id in A and B', 'No');
        Observer.Expect('r1', 'aitem=0,arows=0,bitem=1,brows=1');
        Observer.Expect('r2', 'aitem=1,arows=1,bitem=1,brows=1');
        Observer.Expect('r3', 'aitem=0,arows=0,bitem=1,brows=1');
        Observer.Verify();
    end;

    // Same rows; key ByOrd descending sorts them 2, 1, 3.
    [Test]
    procedure DeleteAll_TwoSetFields_SecondaryKeyDescending()
    var
        Observer: Codeunit "Probe Observer";
    begin
        TwoCell(Observer, Shape3('B', 'AB', 'AB'), Ids3(20, 30, 10), true, true);
        Observer.Expect('a row holds one set id in A and B', 'No');
        Observer.Expect('r1', 'aitem=0,arows=0,bitem=1,brows=1');
        Observer.Expect('r2', 'aitem=0,arows=0,bitem=1,brows=1');
        Observer.Expect('r3', 'aitem=1,arows=1,bitem=1,brows=1');
        Observer.Verify();
    end;

    // Every row holds both sets. Key order 1, 2, 3.
    [Test]
    procedure DeleteAll_TwoSetFields_AllBoth_PrimaryKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        TwoCell(Observer, Shape3('AB', 'AB', 'AB'), Ids3(20, 30, 10), false, false);
        Observer.Expect('a row holds one set id in A and B', 'No');
        Observer.Expect('r1', 'aitem=0,arows=0,bitem=1,brows=1');
        Observer.Expect('r2', 'aitem=1,arows=1,bitem=1,brows=1');
        Observer.Expect('r3', 'aitem=1,arows=1,bitem=1,brows=1');
        Observer.Verify();
    end;

    // Every row holds both sets. Key ByOrd sorts them 3, 1, 2.
    [Test]
    procedure DeleteAll_TwoSetFields_AllBoth_SecondaryKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        TwoCell(Observer, Shape3('AB', 'AB', 'AB'), Ids3(20, 30, 10), true, false);
        Observer.Expect('a row holds one set id in A and B', 'No');
        Observer.Expect('r1', 'aitem=1,arows=1,bitem=1,brows=1');
        Observer.Expect('r2', 'aitem=1,arows=1,bitem=1,brows=1');
        Observer.Expect('r3', 'aitem=0,arows=0,bitem=1,brows=1');
        Observer.Verify();
    end;

    // Row 1 holds only A, row 2 only B, row 3 both. Key order 1, 2, 3.
    [Test]
    procedure DeleteAll_TwoSetFields_AThenB_PrimaryKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        TwoCell(Observer, Shape3('A', 'B', 'AB'), Ids3(20, 30, 10), false, false);
        Observer.Expect('a row holds one set id in A and B', 'No');
        Observer.Expect('r1', 'aitem=0,arows=0,bitem=0,brows=0');
        Observer.Expect('r2', 'aitem=0,arows=0,bitem=1,brows=1');
        Observer.Expect('r3', 'aitem=1,arows=1,bitem=1,brows=1');
        Observer.Verify();
    end;

    // Row 3 (first on key ByOrd) holds only B, rows 1 and 2 both. Key ByOrd sorts them 3, 1, 2.
    [Test]
    procedure DeleteAll_TwoSetFields_FirstOnlyB_SecondaryKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        TwoCell(Observer, Shape3('AB', 'AB', 'B'), Ids3(20, 30, 10), true, false);
        Observer.Expect('a row holds one set id in A and B', 'No');
        Observer.Expect('r1', 'aitem=1,arows=1,bitem=1,brows=1');
        Observer.Expect('r2', 'aitem=1,arows=1,bitem=1,brows=1');
        Observer.Expect('r3', 'aitem=0,arows=0,bitem=0,brows=0');
        Observer.Verify();
    end;

    // Same Ord order as the primary key (key ByOrd sorts them 1, 2, 3); rows as DeleteAll_TwoSetFields_PrimaryKey.
    [Test]
    procedure DeleteAll_TwoSetFields_SecondaryKeySameOrder()
    var
        Observer: Codeunit "Probe Observer";
    begin
        TwoCell(Observer, Shape3('B', 'AB', 'AB'), Ids3(10, 20, 30), true, false);
        Observer.Expect('a row holds one set id in A and B', 'No');
        Observer.Expect('r1', 'aitem=0,arows=0,bitem=0,brows=0');
        Observer.Expect('r2', 'aitem=1,arows=1,bitem=1,brows=1');
        Observer.Expect('r3', 'aitem=1,arows=1,bitem=1,brows=1');
        Observer.Verify();
    end;
}
