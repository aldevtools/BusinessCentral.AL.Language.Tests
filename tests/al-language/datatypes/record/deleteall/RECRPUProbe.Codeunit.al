// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/library
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), System Application "Base64 Convert" and "Temp Blob"; own tables 76620 to 76622, 76625 and 76626,
//   codeunit 76623 (a manual subscriber), test codeunit 76624
// local object: the OnDelete trigger that logs the order of the deletes, the Media and MediaSet fields whose Tenant Media rows are counted,
//   and a subscriber bound only inside one test are what is under test.
// Probe (al-runner issue 7632): record paths that no corpus test pinned. Area:
//   DeleteAll(true) on a record sorted descending (by Ascending(false), by a descending secondary key) with a stored filter: the order of the
//   OnDelete calls; DeleteAll() and DeleteAll(true) on rows that hold Media and MediaSet values: the Tenant Media rows of those values after it,
//   next to a row-by-row Delete; Count of the Company table; the SystemId a record holds after a failed Insert whose result is used (a
//   temporary record and a normal one with Insert(false, true)); AreFieldsLoaded after a Modify of a record nothing was fetched into, after
//   SetLoadFields without a fetch then Modify, and after Get, Clear and the assignment of one field; SystemRowVersion of a temporary record
//   after Insert and Modify; FilterPageBuilder.GetView with a Boolean filter, localized and not;
//   whether "Filter Helper Triggers".MakeDateFilter is raised for a Date filter text with a piece it cannot read when the filter has
//   placeholders, and in a session whose language is not English;
//   Blob.Length
//   and HasValue of a stored Blob before and after CalcFields; a [FilterPageHandler] that points its RecordRef at another record or table.
// Every test records what BC produced with Observer.Expect and ends in Verify().
// BC versions: 27, 28, 29

table 76620 "REC RPU Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[30]) { }
        field(3; Other; Text[30]) { }
        field(4; Flag; Boolean) { }
        field(5; "Posting Date"; Date) { }
        field(6; Grp; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
        key(ByGrp; Grp) { }
    }

    trigger OnDelete()
    var
        Log: Record "REC RPU Log";
    begin
        Log.Init();
        Log.Text := 'del ' + "No.";
        Log.Insert();
    end;
}

table 76621 "REC RPU Log"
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

table 76622 "REC RPU Media"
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

table 76625 "REC RPU Dates"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Dt; Date) { }
        field(3; Dtm; DateTime) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 76626 "REC RPU Blob"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; B; Blob) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 76623 "REC RPU Date Sub"
{
    EventSubscriberInstance = Manual;

    var
        Calls: Text;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Filter Helper Triggers", 'MakeDateFilter', '', false, false)]
    local procedure MakeDateFilter(var DateFilterText: Text)
    begin
        Calls += '[' + DateFilterText + ']';
        if DateFilterText = 'abc' then
            DateFilterText := '2020-12-31';
    end;

    procedure Take() Result: Text
    begin
        Result := Calls;
        Calls := '';
    end;
}

codeunit 76624 "REC RPU Probe"
{
    Subtype = Test;
    TestPermissions = Disabled;





    var
        Observer: Codeunit "Probe Observer";
        FilterPageMode: Integer;

    local procedure SeedRows()
    var
        Row: Record "REC RPU Row";
        Log: Record "REC RPU Log";
        i: Integer;
    begin
        Row.DeleteAll();
        Log.DeleteAll();
        for i := 1 to 5 do begin
            Row.Init();
            Row."No." := 'R' + Format(i);
            Row.Name := 'n' + Format(i);
            Row.Grp := 10 - i;
            Row.Flag := (i mod 2) = 0;
            Row."Posting Date" := DMY2Date(i, 1, 2020);
            Row.Insert();
        end;
    end;

    local procedure TakeLog() Result: Text
    var
        Log: Record "REC RPU Log";
    begin
        if Log.FindSet() then
            repeat
                Result += Log.Text + ';';
            until Log.Next() = 0;
        Log.DeleteAll();
    end;

    local procedure Left(): Text
    var
        Row: Record "REC RPU Row";
        Result: Text;
    begin
        if Row.FindSet() then
            repeat
                Result += Row."No." + ';';
            until Row.Next() = 0;
        exit(Result);
    end;

    // DeleteAll(true) with a stored filter on a record sorted descending: the order of the OnDelete calls.
    [Test]
    procedure DeleteAllTrue_Descending_TriggerOrder()
    var
        Row: Record "REC RPU Row";
    begin
        Clear(Observer);
        SeedRows();
        Row.SetFilter("No.", 'R2..R4');
        Row.Ascending(false);
        Row.DeleteAll(true);
        Observer.Observe('pk_descending_filter', TakeLog());
        Observer.Observe('pk_descending_filter|left', Left());

        SeedRows();
        Clear(Row);
        Row.SetCurrentKey(Grp);
        Row.Ascending(false);
        Row.SetFilter(Grp, '6..8');
        Row.DeleteAll(true);
        Observer.Observe('grp_descending_filter', TakeLog());

        SeedRows();
        Clear(Row);
        Row.SetCurrentKey(Grp);
        Row.SetFilter(Grp, '6..8');
        Row.DeleteAll(true);
        Observer.Observe('grp_ascending_filter', TakeLog());

        SeedRows();
        Clear(Row);
        Row.Ascending(false);
        Row.DeleteAll(true);
        Observer.Observe('pk_descending_nofilter', TakeLog());

        SeedRows();
        Clear(Row);
        Row.SetFilter("No.", 'R2..R4');
        Row.Ascending(false);
        Row.FindFirst();
        Row.DeleteAll(true);
        Observer.Observe('pk_descending_filter_after_find', TakeLog());
        Observer.Expect('pk_descending_filter', 'del R4;del R3;del R2;');
        Observer.Expect('pk_descending_filter|left', 'R1;R5;');
        Observer.Expect('grp_descending_filter', 'del R2;del R3;del R4;');
        Observer.Expect('grp_ascending_filter', 'del R4;del R3;del R2;');
        Observer.Expect('pk_descending_nofilter', 'del R5;del R4;del R3;del R2;del R1;');
        Observer.Expect('pk_descending_filter_after_find', 'del R4;del R3;del R2;');
        Observer.Verify();
    end;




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

    local procedure SeedMedia(var PicIds: List of [Guid]; var SetIds: List of [Guid])
    var
        Row: Record "REC RPU Media";
        TempBlob: Codeunit "Temp Blob";
        Ins: InStream;
        i: Integer;
    begin
        Row.DeleteAll();
        Clear(PicIds);
        Clear(SetIds);
        for i := 1 to 2 do begin
            Row.Init();
            Row.Id := i;
            PngIn(TempBlob, Ins);
            Row.Pic.ImportStream(Ins, 'pic');
            PngIn(TempBlob, Ins);
            Row.Pics.ImportStream(Ins, 'set');
            Row.Insert();
            PicIds.Add(Row.Pic.MediaId());
            SetIds.Add(Row.Pics.Item(1));
        end;
    end;

    local procedure TenantRows(Ids: List of [Guid]) Result: Integer
    var
        TenantMedia: Record "Tenant Media";
        Id: Guid;
    begin
        foreach Id in Ids do
            if TenantMedia.Get(Id) then
                Result += 1;
    end;

    local procedure Orphans(Ids: List of [Guid]) Result: Integer
    var
        Found: List of [Guid];
        Id: Guid;
    begin
        Found := Media.FindOrphans();
        foreach Id in Ids do
            if Found.Contains(Id) then
                Result += 1;
    end;

    local procedure MediaCell(var Observer: Codeunit "Probe Observer"; Name: Text; How: Text)
    var
        Row: Record "REC RPU Media";
        PicIds: List of [Guid];
        SetIds: List of [Guid];
    begin
        SeedMedia(PicIds, SetIds);
        Observer.Observe(Name + '|before', Format(TenantRows(PicIds)) + '/' + Format(TenantRows(SetIds)));
        case How of
            'deleteall':
                Row.DeleteAll();
            'deleteall_true':
                Row.DeleteAll(true);
            'delete_each':
                if Row.FindSet() then
                    repeat
                        Row.Delete();
                    until Row.Next() = 0;
        end;
        Observer.Observe(Name + '|tenant media pic/set', Format(TenantRows(PicIds)) + '/' + Format(TenantRows(SetIds)));
        Observer.Observe(Name + '|orphans pic/set', Format(Orphans(PicIds)) + '/' + Format(Orphans(SetIds)));
    end;

    // The Tenant Media rows of Media and MediaSet values after DeleteAll(), DeleteAll(true) (the table has an OnDelete trigger) and a Delete
    // of each row.
    [Test]
    procedure DeleteAll_MediaRows_TenantMedia()
    begin
        Clear(Observer);
        MediaCell(Observer, 'deleteall', 'deleteall');
        MediaCell(Observer, 'deleteall_true', 'deleteall_true');
        MediaCell(Observer, 'delete_each', 'delete_each');
        Observer.Expect('deleteall|before', '2/2');
        Observer.Expect('deleteall|tenant media pic/set', '0/1');
        Observer.Expect('deleteall|orphans pic/set', '0/0');
        Observer.Expect('deleteall_true|before', '2/2');
        Observer.Expect('deleteall_true|tenant media pic/set', '0/1');
        Observer.Expect('deleteall_true|orphans pic/set', '0/0');
        Observer.Expect('delete_each|before', '2/2');
        Observer.Expect('delete_each|tenant media pic/set', '0/0');
        Observer.Expect('delete_each|orphans pic/set', '0/0');
        Observer.Verify();
    end;



}
