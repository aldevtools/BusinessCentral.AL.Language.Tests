// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-deleteall-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), System Application "Base64 Convert" and "Temp Blob"; own tables 62230 and 62231, test codeunit 62232
// local object: the tables with a Media and a MediaSet field and their Tenant Media rows are what is under test.
// Probe (corpus issue 2225): which Tenant Media rows stay after DeleteAll() and DeleteAll(true) on rows that hold a Media and a MediaSet
// singleinstance-shared-on-purpose: LT DMX Cfg is the OnDelete trigger's mode and log channel; every test of the three test codeunits calls SetMode first, which resets the mode and the log, and sets the tracked lists before it reads them, so no test depends on an earlier one.
//   (a table without and one with an OnDelete trigger): the cells of RecordPathsUnpinned.al DeleteAll_MediaRows_TenantMedia (two rows, one
//   item) extended to 2, 3 and 4 rows, sets of 1, 2 and 3 items, DeleteAll with a filter that selects some of the rows, a table that is
//   read with a descending order, by a secondary key and with Ascending(false), and rows of which only some hold a MediaSet value; next to a
//   Delete of each row. The value of a test is the list of the Media and MediaSet items of the rows that are still in Tenant Media after the
//   statement (rNiM: item M of the set of row N, picN: the Media of row N).
// Every test records what BC produced with Observer.Expect and ends in Verify().
// BC versions: 27, 28, 29

table 62230 "LT DAM Plain"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Pic; Media) { }
        field(3; Pics; MediaSet) { }
        field(4; Grp; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(ByGrp; Grp) { }
    }
}

table 62231 "LT DAM Trig"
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

codeunit 62232 "LT DAM Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Items: List of [Guid];
        ItemNames: List of [Text];
        PicIds: List of [Guid];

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

    // Rows 1 to Rows, each with a Media and, where Mask holds a character other than 0 at its position, a MediaSet of K items.
    local procedure Seed(Rows: Integer; K: Integer; Trig: Boolean; Mask: Text)
    var
        Plain: Record "LT DAM Plain";
        Tr: Record "LT DAM Trig";
        TempBlob: Codeunit "Temp Blob";
        Ins: InStream;
        r: Integer;
        j: Integer;
        WithSet: Boolean;
    begin
        Plain.DeleteAll();
        Tr.DeleteAll();
        Clear(Items);
        Clear(ItemNames);
        Clear(PicIds);
        for r := 1 to Rows do begin
            WithSet := CopyStr(Mask, r, 1) <> '0';
            if Trig then begin
                Tr.Init();
                Tr.Id := r;
                PngIn(TempBlob, Ins);
                Tr.Pic.ImportStream(Ins, 'pic');
                if WithSet then
                    for j := 1 to K do begin
                        PngIn(TempBlob, Ins);
                        Tr.Pics.ImportStream(Ins, 'set');
                    end;
                Tr.Insert();
                PicIds.Add(Tr.Pic.MediaId());
                if WithSet then
                    for j := 1 to K do begin
                        Items.Add(Tr.Pics.Item(j));
                        ItemNames.Add('r' + Format(r) + 'i' + Format(j));
                    end;
            end else begin
                Plain.Init();
                Plain.Id := r;
                Plain.Grp := 100 - r;
                PngIn(TempBlob, Ins);
                Plain.Pic.ImportStream(Ins, 'pic');
                if WithSet then
                    for j := 1 to K do begin
                        PngIn(TempBlob, Ins);
                        Plain.Pics.ImportStream(Ins, 'set');
                    end;
                Plain.Insert();
                PicIds.Add(Plain.Pic.MediaId());
                if WithSet then
                    for j := 1 to K do begin
                        Items.Add(Plain.Pics.Item(j));
                        ItemNames.Add('r' + Format(r) + 'i' + Format(j));
                    end;
            end;
        end;
    end;

    local procedure Kept() Result: Text
    var
        TenantMedia: Record "Tenant Media";
        i: Integer;
    begin
        for i := 1 to Items.Count() do
            if TenantMedia.Get(Items.Get(i)) then
                Result += ItemNames.Get(i) + ' ';
        for i := 1 to PicIds.Count() do
            if TenantMedia.Get(PicIds.Get(i)) then
                Result += 'pic' + Format(i) + ' ';
        Result := '[' + Result + ']';
    end;

    // How: da (DeleteAll()), dat (DeleteAll(true)), each (a Delete of each row of FindSet); a prefix desc- sets Ascending(false) and a prefix
    // grp- SetCurrentKey(Grp) (the table without the trigger). Lo and Hi (0: no filter) filter Id.
    local procedure Cell(Rows: Integer; K: Integer; Trig: Boolean; How: Text; Lo: Integer; Hi: Integer; Mask: Text): Text
    var
        Plain: Record "LT DAM Plain";
        Tr: Record "LT DAM Trig";
    begin
        Seed(Rows, K, Trig, Mask);
        if Lo > 0 then begin
            Plain.SetRange(Id, Lo, Hi);
            Tr.SetRange(Id, Lo, Hi);
        end;
        if How.StartsWith('desc-') then begin
            Plain.Ascending(false);
            Tr.Ascending(false);
            How := How.Substring(6);
        end;
        if How.StartsWith('grp-') then begin
            Plain.SetCurrentKey(Grp);
            How := How.Substring(5);
        end;
        case How of
            'da':
                if Trig then
                    Tr.DeleteAll()
                else
                    Plain.DeleteAll();
            'dat':
                if Trig then
                    Tr.DeleteAll(true)
                else
                    Plain.DeleteAll(true);
            'each':
                if Trig then begin
                    if Tr.FindSet() then
                        repeat
                            Tr.Delete();
                        until Tr.Next() = 0;
                end else
                    if Plain.FindSet() then
                        repeat
                            Plain.Delete();
                        until Plain.Next() = 0;
        end;
        exit(Kept());
    end;

    local procedure Unfiltered(Trig: Boolean)
    var
        Rows: Integer;
        K: Integer;
        H: Text;
    begin
        for Rows := 2 to 4 do
            for K := 1 to 2 do
                foreach H in 'da,dat,each'.Split(',') do
                    Observer.Observe(Format(Rows) + ' rows, ' + Format(K) + ' items, ' + H, Cell(Rows, K, Trig, H, 0, 0, '1111'));
    end;

    local procedure Filtered(Trig: Boolean)
    var
        H: Text;
    begin
        foreach H in 'da,dat,each'.Split(',') do begin
            Observer.Observe('4 rows, 1 item, ' + H + ', Id 2..3', Cell(4, 1, Trig, H, 2, 3, '1111'));
            Observer.Observe('4 rows, 1 item, ' + H + ', Id 1', Cell(4, 1, Trig, H, 1, 1, '1111'));
            Observer.Observe('4 rows, 1 item, ' + H + ', Id 4', Cell(4, 1, Trig, H, 4, 4, '1111'));
            Observer.Observe('4 rows, 2 items, ' + H + ', Id 2..3', Cell(4, 2, Trig, H, 2, 3, '1111'));
        end;
    end;

    // Which Tenant Media rows stay after DeleteAll, DeleteAll(true) and a Delete of each row, on a table without an OnDelete trigger.
    [Test]
    procedure Plain_UnfilteredRows()
    begin
        Clear(Observer);
        Unfiltered(false);
        Observer.Expect('2 rows, 1 items, da', '[r2i1 ]');
        Observer.Expect('2 rows, 1 items, dat', '[r2i1 ]');
        Observer.Expect('2 rows, 1 items, each', '[]');
        Observer.Expect('2 rows, 2 items, da', '[r2i1 r2i2 ]');
        Observer.Expect('2 rows, 2 items, dat', '[r2i1 r2i2 ]');
        Observer.Expect('2 rows, 2 items, each', '[]');
        Observer.Expect('3 rows, 1 items, da', '[r2i1 r3i1 ]');
        Observer.Expect('3 rows, 1 items, dat', '[r2i1 r3i1 ]');
        Observer.Expect('3 rows, 1 items, each', '[]');
        Observer.Expect('3 rows, 2 items, da', '[r2i1 r2i2 r3i1 r3i2 ]');
        Observer.Expect('3 rows, 2 items, dat', '[r2i1 r2i2 r3i1 r3i2 ]');
        Observer.Expect('3 rows, 2 items, each', '[]');
        Observer.Expect('4 rows, 1 items, da', '[r2i1 r3i1 r4i1 ]');
        Observer.Expect('4 rows, 1 items, dat', '[r2i1 r3i1 r4i1 ]');
        Observer.Expect('4 rows, 1 items, each', '[]');
        Observer.Expect('4 rows, 2 items, da', '[r2i1 r2i2 r3i1 r3i2 r4i1 r4i2 ]');
        Observer.Expect('4 rows, 2 items, dat', '[r2i1 r2i2 r3i1 r3i2 r4i1 r4i2 ]');
        Observer.Expect('4 rows, 2 items, each', '[]');
        Observer.Verify();
    end;

    // The same on a table with an OnDelete trigger.
    [Test]
    procedure Trigger_UnfilteredRows()
    begin
        Clear(Observer);
        Unfiltered(true);
        Observer.Expect('2 rows, 1 items, da', '[r2i1 ]');
        Observer.Expect('2 rows, 1 items, dat', '[r2i1 ]');
        Observer.Expect('2 rows, 1 items, each', '[]');
        Observer.Expect('2 rows, 2 items, da', '[r2i1 r2i2 ]');
        Observer.Expect('2 rows, 2 items, dat', '[r2i1 r2i2 ]');
        Observer.Expect('2 rows, 2 items, each', '[]');
        Observer.Expect('3 rows, 1 items, da', '[r2i1 r3i1 ]');
        Observer.Expect('3 rows, 1 items, dat', '[r2i1 r3i1 ]');
        Observer.Expect('3 rows, 1 items, each', '[]');
        Observer.Expect('3 rows, 2 items, da', '[r2i1 r2i2 r3i1 r3i2 ]');
        Observer.Expect('3 rows, 2 items, dat', '[r2i1 r2i2 r3i1 r3i2 ]');
        Observer.Expect('3 rows, 2 items, each', '[]');
        Observer.Expect('4 rows, 1 items, da', '[r2i1 r3i1 r4i1 ]');
        Observer.Expect('4 rows, 1 items, dat', '[r2i1 r3i1 r4i1 ]');
        Observer.Expect('4 rows, 1 items, each', '[]');
        Observer.Expect('4 rows, 2 items, da', '[r2i1 r2i2 r3i1 r3i2 r4i1 r4i2 ]');
        Observer.Expect('4 rows, 2 items, dat', '[r2i1 r2i2 r3i1 r3i2 r4i1 r4i2 ]');
        Observer.Expect('4 rows, 2 items, each', '[]');
        Observer.Verify();
    end;

    // Three rows that hold a set of three items.
    [Test]
    procedure ThreeItemSets()
    var
        H: Text;
    begin
        Clear(Observer);
        foreach H in 'da,dat,each'.Split(',') do begin
            Observer.Observe('plain, 3 rows, 3 items, ' + H, Cell(3, 3, false, H, 0, 0, '111'));
            Observer.Observe('trigger, 3 rows, 3 items, ' + H, Cell(3, 3, true, H, 0, 0, '111'));
        end;
        Observer.Expect('plain, 3 rows, 3 items, da', '[r2i1 r2i2 r2i3 r3i1 r3i2 r3i3 ]');
        Observer.Expect('trigger, 3 rows, 3 items, da', '[r2i1 r2i2 r2i3 r3i1 r3i2 r3i3 ]');
        Observer.Expect('plain, 3 rows, 3 items, dat', '[r2i1 r2i2 r2i3 r3i1 r3i2 r3i3 ]');
        Observer.Expect('trigger, 3 rows, 3 items, dat', '[r2i1 r2i2 r2i3 r3i1 r3i2 r3i3 ]');
        Observer.Expect('plain, 3 rows, 3 items, each', '[]');
        Observer.Expect('trigger, 3 rows, 3 items, each', '[]');
        Observer.Verify();
    end;

    // DeleteAll with a filter that selects some of the rows, on a table without an OnDelete trigger.
    [Test]
    procedure Plain_FilteredRows()
    begin
        Clear(Observer);
        Filtered(false);
        Observer.Expect('4 rows, 1 item, da, Id 2..3', '[r1i1 r3i1 r4i1 pic1 pic4 ]');
        Observer.Expect('4 rows, 1 item, da, Id 1', '[r2i1 r3i1 r4i1 pic2 pic3 pic4 ]');
        Observer.Expect('4 rows, 1 item, da, Id 4', '[r1i1 r2i1 r3i1 pic1 pic2 pic3 ]');
        Observer.Expect('4 rows, 2 items, da, Id 2..3', '[r1i1 r1i2 r3i1 r3i2 r4i1 r4i2 pic1 pic4 ]');
        Observer.Expect('4 rows, 1 item, dat, Id 2..3', '[r1i1 r3i1 r4i1 pic1 pic4 ]');
        Observer.Expect('4 rows, 1 item, dat, Id 1', '[r2i1 r3i1 r4i1 pic2 pic3 pic4 ]');
        Observer.Expect('4 rows, 1 item, dat, Id 4', '[r1i1 r2i1 r3i1 pic1 pic2 pic3 ]');
        Observer.Expect('4 rows, 2 items, dat, Id 2..3', '[r1i1 r1i2 r3i1 r3i2 r4i1 r4i2 pic1 pic4 ]');
        Observer.Expect('4 rows, 1 item, each, Id 2..3', '[r1i1 r4i1 pic1 pic4 ]');
        Observer.Expect('4 rows, 1 item, each, Id 1', '[r2i1 r3i1 r4i1 pic2 pic3 pic4 ]');
        Observer.Expect('4 rows, 1 item, each, Id 4', '[r1i1 r2i1 r3i1 pic1 pic2 pic3 ]');
        Observer.Expect('4 rows, 2 items, each, Id 2..3', '[r1i1 r1i2 r4i1 r4i2 pic1 pic4 ]');
        Observer.Verify();
    end;

    // The same on a table with an OnDelete trigger.
    [Test]
    procedure Trigger_FilteredRows()
    begin
        Clear(Observer);
        Filtered(true);
        Observer.Expect('4 rows, 1 item, da, Id 2..3', '[r1i1 r3i1 r4i1 pic1 pic4 ]');
        Observer.Expect('4 rows, 1 item, da, Id 1', '[r2i1 r3i1 r4i1 pic2 pic3 pic4 ]');
        Observer.Expect('4 rows, 1 item, da, Id 4', '[r1i1 r2i1 r3i1 pic1 pic2 pic3 ]');
        Observer.Expect('4 rows, 2 items, da, Id 2..3', '[r1i1 r1i2 r3i1 r3i2 r4i1 r4i2 pic1 pic4 ]');
        Observer.Expect('4 rows, 1 item, dat, Id 2..3', '[r1i1 r3i1 r4i1 pic1 pic4 ]');
        Observer.Expect('4 rows, 1 item, dat, Id 1', '[r2i1 r3i1 r4i1 pic2 pic3 pic4 ]');
        Observer.Expect('4 rows, 1 item, dat, Id 4', '[r1i1 r2i1 r3i1 pic1 pic2 pic3 ]');
        Observer.Expect('4 rows, 2 items, dat, Id 2..3', '[r1i1 r1i2 r3i1 r3i2 r4i1 r4i2 pic1 pic4 ]');
        Observer.Expect('4 rows, 1 item, each, Id 2..3', '[r1i1 r4i1 pic1 pic4 ]');
        Observer.Expect('4 rows, 1 item, each, Id 1', '[r2i1 r3i1 r4i1 pic2 pic3 pic4 ]');
        Observer.Expect('4 rows, 1 item, each, Id 4', '[r1i1 r2i1 r3i1 pic1 pic2 pic3 ]');
        Observer.Expect('4 rows, 2 items, each, Id 2..3', '[r1i1 r1i2 r4i1 r4i2 pic1 pic4 ]');
        Observer.Verify();
    end;

    // The row that loses its set is the first one DeleteAll reaches, by the primary key, Ascending(false) and a secondary key; and where only
    // some rows hold a set.
    [Test]
    procedure Plain_OrderAndRowsWithoutSet()
    var
        H: Text;
        Mask: Text;
    begin
        Clear(Observer);
        foreach H in 'da,desc-da,grp-da,desc-grp-da'.Split(',') do
            foreach Mask in '111,011,101,110,001'.Split(',') do
                Observer.Observe('plain, 3 rows, 1 item, ' + H + ', sets ' + Mask, Cell(3, 1, false, H, 0, 0, Mask));
        Observer.Expect('plain, 3 rows, 1 item, da, sets 111', '[r2i1 r3i1 ]');
        Observer.Expect('plain, 3 rows, 1 item, da, sets 011', '[r3i1 ]');
        Observer.Expect('plain, 3 rows, 1 item, da, sets 101', '[r3i1 ]');
        Observer.Expect('plain, 3 rows, 1 item, da, sets 110', '[r2i1 ]');
        Observer.Expect('plain, 3 rows, 1 item, da, sets 001', '[]');
        Observer.Expect('plain, 3 rows, 1 item, desc-da, sets 111', '[r1i1 r2i1 ]');
        Observer.Expect('plain, 3 rows, 1 item, desc-da, sets 011', '[r2i1 ]');
        Observer.Expect('plain, 3 rows, 1 item, desc-da, sets 101', '[r1i1 ]');
        Observer.Expect('plain, 3 rows, 1 item, desc-da, sets 110', '[r1i1 ]');
        Observer.Expect('plain, 3 rows, 1 item, desc-da, sets 001', '[]');
        Observer.Expect('plain, 3 rows, 1 item, grp-da, sets 111', '[r1i1 r2i1 ]');
        Observer.Expect('plain, 3 rows, 1 item, grp-da, sets 011', '[r2i1 ]');
        Observer.Expect('plain, 3 rows, 1 item, grp-da, sets 101', '[r1i1 ]');
        Observer.Expect('plain, 3 rows, 1 item, grp-da, sets 110', '[r1i1 ]');
        Observer.Expect('plain, 3 rows, 1 item, grp-da, sets 001', '[]');
        Observer.Expect('plain, 3 rows, 1 item, desc-grp-da, sets 111', '[r2i1 r3i1 ]');
        Observer.Expect('plain, 3 rows, 1 item, desc-grp-da, sets 011', '[r3i1 ]');
        Observer.Expect('plain, 3 rows, 1 item, desc-grp-da, sets 101', '[r3i1 ]');
        Observer.Expect('plain, 3 rows, 1 item, desc-grp-da, sets 110', '[r2i1 ]');
        Observer.Expect('plain, 3 rows, 1 item, desc-grp-da, sets 001', '[]');
        Observer.Verify();
    end;

    // The same read in a Delete of each row, descending and by a secondary key.
    [Test]
    procedure Plain_OrderEach()
    var
        H: Text;
        Mask: Text;
    begin
        Clear(Observer);
        foreach H in 'desc-each,grp-each'.Split(',') do
            foreach Mask in '111,011,101,110,001'.Split(',') do
                Observer.Observe('plain, 3 rows, 1 item, ' + H + ', sets ' + Mask, Cell(3, 1, false, H, 0, 0, Mask));
        Observer.Expect('plain, 3 rows, 1 item, desc-each, sets 111', '[]');
        Observer.Expect('plain, 3 rows, 1 item, desc-each, sets 011', '[]');
        Observer.Expect('plain, 3 rows, 1 item, desc-each, sets 101', '[]');
        Observer.Expect('plain, 3 rows, 1 item, desc-each, sets 110', '[]');
        Observer.Expect('plain, 3 rows, 1 item, desc-each, sets 001', '[]');
        Observer.Expect('plain, 3 rows, 1 item, grp-each, sets 111', '[]');
        Observer.Expect('plain, 3 rows, 1 item, grp-each, sets 011', '[]');
        Observer.Expect('plain, 3 rows, 1 item, grp-each, sets 101', '[]');
        Observer.Expect('plain, 3 rows, 1 item, grp-each, sets 110', '[]');
        Observer.Expect('plain, 3 rows, 1 item, grp-each, sets 001', '[]');
        Observer.Verify();
    end;
}

// Matrix (al-runner issue 10842): what DeleteAll lets go of in Tenant Media over the axes row count (1 to 10), items per set (1 to 3), a set
// emptied by Remove, an item a second set holds, key and direction (primary key, Integer and Time secondary keys, ties), filters on the
// primary key (range, OR, <>, second filter group), a load list, a Time stored as 23:59:59.999, and an OnDelete with code. A value is
// S[row.item,...] the set items still in Tenant Media, P[row,...] the Media still there, R[id=item count] the rows left and their sets,
// st(...) the state of a set after Remove or Insert of a shared item, L[id:items/media] what an OnDelete sees in Tenant Media.
// Every cell is measured on BC 27.5, 28.5 and 29.0 with the same values.

table 62233 "LT DMX Plain"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Pic; Media) { }
        field(3; Pics; MediaSet) { }
        field(4; Grp; Integer) { }
        field(5; T; Time) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(ByGrp; Grp) { }
        key(ByTime; T) { }
    }
}

table 62234 "LT DMX Trig"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Pic; Media) { }
        field(3; Pics; MediaSet) { }
        field(4; Grp; Integer) { }
        field(5; T; Time) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(ByGrp; Grp) { }
        key(ByTime; T) { }
    }

    trigger OnDelete()
    begin
    end;
}

table 62235 "LT DMX Body"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Pic; Media) { }
        field(3; Pics; MediaSet) { }
        field(4; Grp; Integer) { }
        field(5; T; Time) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(ByGrp; Grp) { }
        key(ByTime; T) { }
    }

    trigger OnDelete()
    var
        Cfg: Codeunit "LT DMX Cfg";
    begin
        case Cfg.Mode() of
            'sr':
                Rec.SetRange(Id, Rec.Id);
            'obs':
                Cfg.LogRow(Rec.Id);
            'srobs':
                begin
                    Cfg.LogRow(Rec.Id);
                    Rec.SetRange(Id, Rec.Id);
                end;
        end;
    end;
}

codeunit 62236 "LT DMX Cfg"
{
    SingleInstance = true;

    var
        ModeText: Text;
        LogText: Text;
        Tracked: List of [Guid];
        TrackedPics: List of [Guid];

    procedure SetMode(NewMode: Text)
    begin
        ModeText := NewMode;
        LogText := '';
    end;

    procedure Mode(): Text
    begin
        exit(ModeText);
    end;

    procedure SetTracked(Items: List of [Guid]; Pics: List of [Guid])
    begin
        Tracked := Items;
        TrackedPics := Pics;
    end;

    procedure LogRow(Id: Integer)
    var
        TenantMedia: Record "Tenant Media";
        i: Integer;
        Present: Integer;
        PicsPresent: Integer;
    begin
        for i := 1 to TrackedPics.Count() do
            if TenantMedia.Get(TrackedPics.Get(i)) then
                PicsPresent += 1;
        for i := 1 to Tracked.Count() do
            if TenantMedia.Get(Tracked.Get(i)) then
                Present += 1;
        LogText += Format(Id) + ':' + Format(Present) + '/' + Format(PicsPresent) + ' ';
    end;

    procedure Log(): Text
    begin
        exit(LogText);
    end;
}

codeunit 62237 "LT DMX Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Items: List of [Guid];
        ItemNames: List of [Text];
        PicIds: List of [Guid];
        State: List of [Text];
        FirstSet: Guid;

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

    local procedure Kept() Result: Text
    var
        TenantMedia: Record "Tenant Media";
        i: Integer;
        S: Text;
        P: Text;
    begin
        for i := 1 to Items.Count() do
            if TenantMedia.Get(Items.Get(i)) then
                S += ItemNames.Get(i) + ',';
        for i := 1 to PicIds.Count() do
            if TenantMedia.Get(PicIds.Get(i)) then
                P += Format(i) + ',';
        Result := 'S[' + S + '] P[' + P + ']';
    end;

    local procedure StateText() Result: Text
    var
        s: Text;
    begin
        foreach s in State do
            Result += ' st(' + s + ')';
    end;

    local procedure LogText(): Text
    var
        Cfg: Codeunit "LT DMX Cfg";
    begin
        if Cfg.Log() = '' then
            exit('');
        exit(' L[' + Cfg.Log() + ']');
    end;

    local procedure SeedP(Rows: Integer; K: Integer; Mask: Text; GrpMode: Text; Roll: Boolean)
    var
        R: Record "LT DMX Plain";
        TempBlob: Codeunit "Temp Blob";
        Cfg: Codeunit "LT DMX Cfg";
        Ins: InStream;
        n: Integer;
        j: Integer;
        M: Text;
        Item: Guid;
    begin
        Cfg.SetMode('');
        R.DeleteAll();
        Clear(Items);
        Clear(ItemNames);
        Clear(PicIds);
        Clear(State);
        for n := 1 to Rows do begin
            R.Init();
            R.Id := n;
            case GrpMode of
                'd':
                    R.Grp := 100 - n;
                't':
                    R.Grp := 7;
                'p':
                    R.Grp := 7 + (n div 2);
            end;
            if Roll and (n = 2) then
                R.T := 235959.999T
            else
                R.T := 100000T + n * 1000;
            PngIn(TempBlob, Ins);
            R.Pic.ImportStream(Ins, 'pic');
            M := CopyStr(Mask, n, 1);
            if M = '1' then
                for j := 1 to K do begin
                    PngIn(TempBlob, Ins);
                    R.Pics.ImportStream(Ins, 'set');
                end;
            if M = 'E' then begin
                PngIn(TempBlob, Ins);
                R.Pics.ImportStream(Ins, 'set');
            end;
            R.Insert();
            PicIds.Add(R.Pic.MediaId());
            if M = '1' then
                for j := 1 to K do begin
                    Items.Add(R.Pics.Item(j));
                    ItemNames.Add(Format(n) + '.' + Format(j));
                end;
            if M = 'E' then begin
                Item := R.Pics.Item(1);
                Items.Add(Item);
                ItemNames.Add(Format(n) + '.e');
                R.Pics.Remove(Item);
                R.Modify();
                State.Add(Format(n) + ':cnt' + Format(R.Pics.Count()) + ' null' + Format(IsNullGuid(R.Pics.MediaId())));
            end;
            if M = 'X' then begin
                R.Pics.Insert(Items.Get(1));
                R.Modify();
                State.Add(Format(n) + ':cnt' + Format(R.Pics.Count()) + ' same' + Format(R.Pics.MediaId() = FirstSet));
            end;
            if n = 1 then
                FirstSet := R.Pics.MediaId();
        end;
    end;

    local procedure RunP(How: Text; Flt: Text; Ord: Text; Opt: Text)
    var
        R: Record "LT DMX Plain";
    begin
        case Flt of
            'r23':
                R.SetRange(Id, 2, 3);
            'r12':
                R.SetRange(Id, 1, 2);
            'r1':
                R.SetRange(Id, 1);
            'or13':
                R.SetFilter(Id, '1|3');
            'g2r23':
                begin
                    R.FilterGroup(2);
                    R.SetRange(Id, 2, 3);
                    R.FilterGroup(0);
                end;
            'g2or13':
                begin
                    R.FilterGroup(2);
                    R.SetFilter(Id, '1|3');
                    R.FilterGroup(0);
                end;
            'and':
                begin
                    R.SetRange(Id, 1, 3);
                    R.FilterGroup(2);
                    R.SetRange(Id, 2, 4);
                    R.FilterGroup(0);
                end;
            'ne2':
                R.SetFilter(Id, '<>2');
        end;
        case Ord of
            'desc':
                R.Ascending(false);
            'grp':
                R.SetCurrentKey(Grp);
            'grpdesc':
                begin
                    R.SetCurrentKey(Grp);
                    R.Ascending(false);
                end;
            'time':
                R.SetCurrentKey(T);
            'timedesc':
                begin
                    R.SetCurrentKey(T);
                    R.Ascending(false);
                end;
        end;
        if Opt = 'load' then
            R.SetLoadFields(Id);
        case How of
            'da':
                R.DeleteAll();
            'dat':
                R.DeleteAll(true);
            'each':
                if R.FindSet() then
                    repeat
                        R.Delete();
                    until R.Next() = 0;
        end;
    end;

    local procedure LeftP(): Text
    var
        R: Record "LT DMX Plain";
        Rest: Text;
    begin
        if R.FindSet() then
            repeat
                Rest += Format(R.Id) + '=' + Format(R.Pics.Count()) + ' ';
            until R.Next() = 0;
        exit(Rest);
    end;

    local procedure CellP(Name: Text; Rows: Integer; K: Integer; Mask: Text; GrpMode: Text; Roll: Boolean; How: Text; Flt: Text; Ord: Text; Mode: Text; Opt: Text)
    var
        Cfg: Codeunit "LT DMX Cfg";
    begin
        SeedP(Rows, K, Mask, GrpMode, Roll);
        Cfg.SetTracked(Items, PicIds);
        Cfg.SetMode(Mode);
        RunP(How, Flt, Ord, Opt);
        Observer.Observe(Name, Kept() + ' R[' + LeftP() + ']' + StateText() + LogText());
    end;

    local procedure SeedT(Rows: Integer; K: Integer; Mask: Text; GrpMode: Text; Roll: Boolean)
    var
        R: Record "LT DMX Trig";
        TempBlob: Codeunit "Temp Blob";
        Cfg: Codeunit "LT DMX Cfg";
        Ins: InStream;
        n: Integer;
        j: Integer;
        M: Text;
        Item: Guid;
    begin
        Cfg.SetMode('');
        R.DeleteAll();
        Clear(Items);
        Clear(ItemNames);
        Clear(PicIds);
        Clear(State);
        for n := 1 to Rows do begin
            R.Init();
            R.Id := n;
            case GrpMode of
                'd':
                    R.Grp := 100 - n;
                't':
                    R.Grp := 7;
                'p':
                    R.Grp := 7 + (n div 2);
            end;
            if Roll and (n = 2) then
                R.T := 235959.999T
            else
                R.T := 100000T + n * 1000;
            PngIn(TempBlob, Ins);
            R.Pic.ImportStream(Ins, 'pic');
            M := CopyStr(Mask, n, 1);
            if M = '1' then
                for j := 1 to K do begin
                    PngIn(TempBlob, Ins);
                    R.Pics.ImportStream(Ins, 'set');
                end;
            if M = 'E' then begin
                PngIn(TempBlob, Ins);
                R.Pics.ImportStream(Ins, 'set');
            end;
            R.Insert();
            PicIds.Add(R.Pic.MediaId());
            if M = '1' then
                for j := 1 to K do begin
                    Items.Add(R.Pics.Item(j));
                    ItemNames.Add(Format(n) + '.' + Format(j));
                end;
            if M = 'E' then begin
                Item := R.Pics.Item(1);
                Items.Add(Item);
                ItemNames.Add(Format(n) + '.e');
                R.Pics.Remove(Item);
                R.Modify();
                State.Add(Format(n) + ':cnt' + Format(R.Pics.Count()) + ' null' + Format(IsNullGuid(R.Pics.MediaId())));
            end;
            if M = 'X' then begin
                R.Pics.Insert(Items.Get(1));
                R.Modify();
                State.Add(Format(n) + ':cnt' + Format(R.Pics.Count()) + ' same' + Format(R.Pics.MediaId() = FirstSet));
            end;
            if n = 1 then
                FirstSet := R.Pics.MediaId();
        end;
    end;

    local procedure RunT(How: Text; Flt: Text; Ord: Text; Opt: Text)
    var
        R: Record "LT DMX Trig";
    begin
        case Flt of
            'r23':
                R.SetRange(Id, 2, 3);
            'r12':
                R.SetRange(Id, 1, 2);
            'r1':
                R.SetRange(Id, 1);
            'or13':
                R.SetFilter(Id, '1|3');
            'g2r23':
                begin
                    R.FilterGroup(2);
                    R.SetRange(Id, 2, 3);
                    R.FilterGroup(0);
                end;
            'g2or13':
                begin
                    R.FilterGroup(2);
                    R.SetFilter(Id, '1|3');
                    R.FilterGroup(0);
                end;
            'and':
                begin
                    R.SetRange(Id, 1, 3);
                    R.FilterGroup(2);
                    R.SetRange(Id, 2, 4);
                    R.FilterGroup(0);
                end;
            'ne2':
                R.SetFilter(Id, '<>2');
        end;
        case Ord of
            'desc':
                R.Ascending(false);
            'grp':
                R.SetCurrentKey(Grp);
            'grpdesc':
                begin
                    R.SetCurrentKey(Grp);
                    R.Ascending(false);
                end;
            'time':
                R.SetCurrentKey(T);
            'timedesc':
                begin
                    R.SetCurrentKey(T);
                    R.Ascending(false);
                end;
        end;
        if Opt = 'load' then
            R.SetLoadFields(Id);
        case How of
            'da':
                R.DeleteAll();
            'dat':
                R.DeleteAll(true);
            'each':
                if R.FindSet() then
                    repeat
                        R.Delete();
                    until R.Next() = 0;
        end;
    end;

    local procedure LeftT(): Text
    var
        R: Record "LT DMX Trig";
        Rest: Text;
    begin
        if R.FindSet() then
            repeat
                Rest += Format(R.Id) + '=' + Format(R.Pics.Count()) + ' ';
            until R.Next() = 0;
        exit(Rest);
    end;

    local procedure CellT(Name: Text; Rows: Integer; K: Integer; Mask: Text; GrpMode: Text; Roll: Boolean; How: Text; Flt: Text; Ord: Text; Mode: Text; Opt: Text)
    var
        Cfg: Codeunit "LT DMX Cfg";
    begin
        SeedT(Rows, K, Mask, GrpMode, Roll);
        Cfg.SetTracked(Items, PicIds);
        Cfg.SetMode(Mode);
        RunT(How, Flt, Ord, Opt);
        Observer.Observe(Name, Kept() + ' R[' + LeftT() + ']' + StateText() + LogText());
    end;

    local procedure SeedB(Rows: Integer; K: Integer; Mask: Text; GrpMode: Text; Roll: Boolean)
    var
        R: Record "LT DMX Body";
        TempBlob: Codeunit "Temp Blob";
        Cfg: Codeunit "LT DMX Cfg";
        Ins: InStream;
        n: Integer;
        j: Integer;
        M: Text;
        Item: Guid;
    begin
        Cfg.SetMode('');
        R.DeleteAll();
        Clear(Items);
        Clear(ItemNames);
        Clear(PicIds);
        Clear(State);
        for n := 1 to Rows do begin
            R.Init();
            R.Id := n;
            case GrpMode of
                'd':
                    R.Grp := 100 - n;
                't':
                    R.Grp := 7;
                'p':
                    R.Grp := 7 + (n div 2);
            end;
            if Roll and (n = 2) then
                R.T := 235959.999T
            else
                R.T := 100000T + n * 1000;
            PngIn(TempBlob, Ins);
            R.Pic.ImportStream(Ins, 'pic');
            M := CopyStr(Mask, n, 1);
            if M = '1' then
                for j := 1 to K do begin
                    PngIn(TempBlob, Ins);
                    R.Pics.ImportStream(Ins, 'set');
                end;
            if M = 'E' then begin
                PngIn(TempBlob, Ins);
                R.Pics.ImportStream(Ins, 'set');
            end;
            R.Insert();
            PicIds.Add(R.Pic.MediaId());
            if M = '1' then
                for j := 1 to K do begin
                    Items.Add(R.Pics.Item(j));
                    ItemNames.Add(Format(n) + '.' + Format(j));
                end;
            if M = 'E' then begin
                Item := R.Pics.Item(1);
                Items.Add(Item);
                ItemNames.Add(Format(n) + '.e');
                R.Pics.Remove(Item);
                R.Modify();
                State.Add(Format(n) + ':cnt' + Format(R.Pics.Count()) + ' null' + Format(IsNullGuid(R.Pics.MediaId())));
            end;
            if M = 'X' then begin
                R.Pics.Insert(Items.Get(1));
                R.Modify();
                State.Add(Format(n) + ':cnt' + Format(R.Pics.Count()) + ' same' + Format(R.Pics.MediaId() = FirstSet));
            end;
            if n = 1 then
                FirstSet := R.Pics.MediaId();
        end;
    end;

    local procedure RunB(How: Text; Flt: Text; Ord: Text; Opt: Text)
    var
        R: Record "LT DMX Body";
    begin
        case Flt of
            'r23':
                R.SetRange(Id, 2, 3);
            'r12':
                R.SetRange(Id, 1, 2);
            'r1':
                R.SetRange(Id, 1);
            'or13':
                R.SetFilter(Id, '1|3');
            'g2r23':
                begin
                    R.FilterGroup(2);
                    R.SetRange(Id, 2, 3);
                    R.FilterGroup(0);
                end;
            'g2or13':
                begin
                    R.FilterGroup(2);
                    R.SetFilter(Id, '1|3');
                    R.FilterGroup(0);
                end;
            'and':
                begin
                    R.SetRange(Id, 1, 3);
                    R.FilterGroup(2);
                    R.SetRange(Id, 2, 4);
                    R.FilterGroup(0);
                end;
            'ne2':
                R.SetFilter(Id, '<>2');
        end;
        case Ord of
            'desc':
                R.Ascending(false);
            'grp':
                R.SetCurrentKey(Grp);
            'grpdesc':
                begin
                    R.SetCurrentKey(Grp);
                    R.Ascending(false);
                end;
            'time':
                R.SetCurrentKey(T);
            'timedesc':
                begin
                    R.SetCurrentKey(T);
                    R.Ascending(false);
                end;
        end;
        if Opt = 'load' then
            R.SetLoadFields(Id);
        case How of
            'da':
                R.DeleteAll();
            'dat':
                R.DeleteAll(true);
            'each':
                if R.FindSet() then
                    repeat
                        R.Delete();
                    until R.Next() = 0;
        end;
    end;

    local procedure LeftB(): Text
    var
        R: Record "LT DMX Body";
        Rest: Text;
    begin
        if R.FindSet() then
            repeat
                Rest += Format(R.Id) + '=' + Format(R.Pics.Count()) + ' ';
            until R.Next() = 0;
        exit(Rest);
    end;

    local procedure CellB(Name: Text; Rows: Integer; K: Integer; Mask: Text; GrpMode: Text; Roll: Boolean; How: Text; Flt: Text; Ord: Text; Mode: Text; Opt: Text)
    var
        Cfg: Codeunit "LT DMX Cfg";
    begin
        SeedB(Rows, K, Mask, GrpMode, Roll);
        Cfg.SetTracked(Items, PicIds);
        Cfg.SetMode(Mode);
        RunB(How, Flt, Ord, Opt);
        Observer.Observe(Name, Kept() + ' R[' + LeftB() + ']' + StateText() + LogText());
    end;

    // Plain RowCounts
    [Test]
    procedure Matrix_Plain_RowCounts()
    begin
        Clear(Observer);
        CellP('P1k1 1 da gd f: o: m:', 1, 1, '1', 'd', false, 'da', '', '', '', '');
        CellP('P1k1 1 dat gd f: o: m:', 1, 1, '1', 'd', false, 'dat', '', '', '', '');
        CellP('P1k2 1 da gd f: o: m:', 1, 2, '1', 'd', false, 'da', '', '', '', '');
        CellP('P1k2 1 dat gd f: o: m:', 1, 2, '1', 'd', false, 'dat', '', '', '', '');
        CellP('P2k1 11 da gd f: o: m:', 2, 1, '11', 'd', false, 'da', '', '', '', '');
        CellP('P2k1 11 dat gd f: o: m:', 2, 1, '11', 'd', false, 'dat', '', '', '', '');
        CellP('P2k2 11 da gd f: o: m:', 2, 2, '11', 'd', false, 'da', '', '', '', '');
        CellP('P2k2 11 dat gd f: o: m:', 2, 2, '11', 'd', false, 'dat', '', '', '', '');
        CellP('P3k1 111 da gd f: o: m:', 3, 1, '111', 'd', false, 'da', '', '', '', '');
        CellP('P3k1 111 dat gd f: o: m:', 3, 1, '111', 'd', false, 'dat', '', '', '', '');
        CellP('P3k2 111 da gd f: o: m:', 3, 2, '111', 'd', false, 'da', '', '', '', '');
        CellP('P3k2 111 dat gd f: o: m:', 3, 2, '111', 'd', false, 'dat', '', '', '', '');
        CellP('P5k1 11111 da gd f: o: m:', 5, 1, '11111', 'd', false, 'da', '', '', '', '');
        CellP('P5k1 11111 dat gd f: o: m:', 5, 1, '11111', 'd', false, 'dat', '', '', '', '');
        CellP('P5k2 11111 da gd f: o: m:', 5, 2, '11111', 'd', false, 'da', '', '', '', '');
        CellP('P5k2 11111 dat gd f: o: m:', 5, 2, '11111', 'd', false, 'dat', '', '', '', '');
        CellP('P10k1 1111111111 da gd f: o: m:', 10, 1, '1111111111', 'd', false, 'da', '', '', '', '');
        CellP('P10k1 1111111111 dat gd f: o: m:', 10, 1, '1111111111', 'd', false, 'dat', '', '', '', '');
        CellP('P10k2 1111111111 da gd f: o: m:', 10, 2, '1111111111', 'd', false, 'da', '', '', '', '');
        CellP('P10k2 1111111111 dat gd f: o: m:', 10, 2, '1111111111', 'd', false, 'dat', '', '', '', '');
        CellP('P3k3 111 da gd f: o: m:', 3, 3, '111', 'd', false, 'da', '', '', '', '');
        CellP('P3k3 111 dat gd f: o: m:', 3, 3, '111', 'd', false, 'dat', '', '', '', '');
        CellP('P5k3 11111 da gd f: o: m:', 5, 3, '11111', 'd', false, 'da', '', '', '', '');
        CellP('P5k3 11111 dat gd f: o: m:', 5, 3, '11111', 'd', false, 'dat', '', '', '', '');
        CellP('P3k2 111 each gd f: o: m:', 3, 2, '111', 'd', false, 'each', '', '', '', '');
        CellP('P4k1 1111 da gd f: o: m:', 4, 1, '1111', 'd', false, 'da', '', '', '', '');
        CellP('P4k1 1111 dat gd f: o: m:', 4, 1, '1111', 'd', false, 'dat', '', '', '', '');
        Observer.Expect('P1k1 1 da gd f: o: m:', 'S[] P[] R[]');
        Observer.Expect('P1k1 1 dat gd f: o: m:', 'S[] P[] R[]');
        Observer.Expect('P1k2 1 da gd f: o: m:', 'S[] P[] R[]');
        Observer.Expect('P1k2 1 dat gd f: o: m:', 'S[] P[] R[]');
        Observer.Expect('P2k1 11 da gd f: o: m:', 'S[2.1,] P[] R[]');
        Observer.Expect('P2k1 11 dat gd f: o: m:', 'S[2.1,] P[] R[]');
        Observer.Expect('P2k2 11 da gd f: o: m:', 'S[2.1,2.2,] P[] R[]');
        Observer.Expect('P2k2 11 dat gd f: o: m:', 'S[2.1,2.2,] P[] R[]');
        Observer.Expect('P3k1 111 da gd f: o: m:', 'S[2.1,3.1,] P[] R[]');
        Observer.Expect('P3k1 111 dat gd f: o: m:', 'S[2.1,3.1,] P[] R[]');
        Observer.Expect('P3k2 111 da gd f: o: m:', 'S[2.1,2.2,3.1,3.2,] P[] R[]');
        Observer.Expect('P3k2 111 dat gd f: o: m:', 'S[2.1,2.2,3.1,3.2,] P[] R[]');
        Observer.Expect('P5k1 11111 da gd f: o: m:', 'S[2.1,3.1,4.1,5.1,] P[] R[]');
        Observer.Expect('P5k1 11111 dat gd f: o: m:', 'S[2.1,3.1,4.1,5.1,] P[] R[]');
        Observer.Expect('P5k2 11111 da gd f: o: m:', 'S[2.1,2.2,3.1,3.2,4.1,4.2,5.1,5.2,] P[] R[]');
        Observer.Expect('P5k2 11111 dat gd f: o: m:', 'S[2.1,2.2,3.1,3.2,4.1,4.2,5.1,5.2,] P[] R[]');
        Observer.Expect('P10k1 1111111111 da gd f: o: m:', 'S[2.1,3.1,4.1,5.1,6.1,7.1,8.1,9.1,10.1,] P[] R[]');
        Observer.Expect('P10k1 1111111111 dat gd f: o: m:', 'S[2.1,3.1,4.1,5.1,6.1,7.1,8.1,9.1,10.1,] P[] R[]');
        Observer.Expect('P10k2 1111111111 da gd f: o: m:', 'S[2.1,2.2,3.1,3.2,4.1,4.2,5.1,5.2,6.1,6.2,7.1,7.2,8.1,8.2,9.1,9.2,10.1,10.2,] P[] R[]');
        Observer.Expect('P10k2 1111111111 dat gd f: o: m:', 'S[2.1,2.2,3.1,3.2,4.1,4.2,5.1,5.2,6.1,6.2,7.1,7.2,8.1,8.2,9.1,9.2,10.1,10.2,] P[] R[]');
        Observer.Expect('P3k3 111 da gd f: o: m:', 'S[2.1,2.2,2.3,3.1,3.2,3.3,] P[] R[]');
        Observer.Expect('P3k3 111 dat gd f: o: m:', 'S[2.1,2.2,2.3,3.1,3.2,3.3,] P[] R[]');
        Observer.Expect('P5k3 11111 da gd f: o: m:', 'S[2.1,2.2,2.3,3.1,3.2,3.3,4.1,4.2,4.3,5.1,5.2,5.3,] P[] R[]');
        Observer.Expect('P5k3 11111 dat gd f: o: m:', 'S[2.1,2.2,2.3,3.1,3.2,3.3,4.1,4.2,4.3,5.1,5.2,5.3,] P[] R[]');
        Observer.Expect('P3k2 111 each gd f: o: m:', 'S[] P[] R[]');
        Observer.Expect('P4k1 1111 da gd f: o: m:', 'S[2.1,3.1,4.1,] P[] R[]');
        Observer.Expect('P4k1 1111 dat gd f: o: m:', 'S[2.1,3.1,4.1,] P[] R[]');
        Observer.Verify();
    end;

    // EmptyOnDelete RowCounts
    [Test]
    procedure Matrix_EmptyOnDelete_RowCounts()
    begin
        Clear(Observer);
        CellT('T1k1 1 da gd f: o: m:', 1, 1, '1', 'd', false, 'da', '', '', '', '');
        CellT('T1k1 1 dat gd f: o: m:', 1, 1, '1', 'd', false, 'dat', '', '', '', '');
        CellT('T1k2 1 da gd f: o: m:', 1, 2, '1', 'd', false, 'da', '', '', '', '');
        CellT('T1k2 1 dat gd f: o: m:', 1, 2, '1', 'd', false, 'dat', '', '', '', '');
        CellT('T2k1 11 da gd f: o: m:', 2, 1, '11', 'd', false, 'da', '', '', '', '');
        CellT('T2k1 11 dat gd f: o: m:', 2, 1, '11', 'd', false, 'dat', '', '', '', '');
        CellT('T2k2 11 da gd f: o: m:', 2, 2, '11', 'd', false, 'da', '', '', '', '');
        CellT('T2k2 11 dat gd f: o: m:', 2, 2, '11', 'd', false, 'dat', '', '', '', '');
        CellT('T3k1 111 da gd f: o: m:', 3, 1, '111', 'd', false, 'da', '', '', '', '');
        CellT('T3k1 111 dat gd f: o: m:', 3, 1, '111', 'd', false, 'dat', '', '', '', '');
        CellT('T3k2 111 da gd f: o: m:', 3, 2, '111', 'd', false, 'da', '', '', '', '');
        CellT('T3k2 111 dat gd f: o: m:', 3, 2, '111', 'd', false, 'dat', '', '', '', '');
        CellT('T5k1 11111 da gd f: o: m:', 5, 1, '11111', 'd', false, 'da', '', '', '', '');
        CellT('T5k1 11111 dat gd f: o: m:', 5, 1, '11111', 'd', false, 'dat', '', '', '', '');
        CellT('T5k2 11111 da gd f: o: m:', 5, 2, '11111', 'd', false, 'da', '', '', '', '');
        CellT('T5k2 11111 dat gd f: o: m:', 5, 2, '11111', 'd', false, 'dat', '', '', '', '');
        CellT('T10k1 1111111111 da gd f: o: m:', 10, 1, '1111111111', 'd', false, 'da', '', '', '', '');
        CellT('T10k1 1111111111 dat gd f: o: m:', 10, 1, '1111111111', 'd', false, 'dat', '', '', '', '');
        CellT('T10k2 1111111111 da gd f: o: m:', 10, 2, '1111111111', 'd', false, 'da', '', '', '', '');
        CellT('T10k2 1111111111 dat gd f: o: m:', 10, 2, '1111111111', 'd', false, 'dat', '', '', '', '');
        CellT('T3k3 111 da gd f: o: m:', 3, 3, '111', 'd', false, 'da', '', '', '', '');
        CellT('T3k3 111 dat gd f: o: m:', 3, 3, '111', 'd', false, 'dat', '', '', '', '');
        CellT('T5k3 11111 da gd f: o: m:', 5, 3, '11111', 'd', false, 'da', '', '', '', '');
        CellT('T5k3 11111 dat gd f: o: m:', 5, 3, '11111', 'd', false, 'dat', '', '', '', '');
        CellT('T3k2 111 each gd f: o: m:', 3, 2, '111', 'd', false, 'each', '', '', '', '');
        CellT('T4k1 1111 da gd f: o: m:', 4, 1, '1111', 'd', false, 'da', '', '', '', '');
        CellT('T4k1 1111 dat gd f: o: m:', 4, 1, '1111', 'd', false, 'dat', '', '', '', '');
        Observer.Expect('T1k1 1 da gd f: o: m:', 'S[] P[] R[]');
        Observer.Expect('T1k1 1 dat gd f: o: m:', 'S[] P[] R[]');
        Observer.Expect('T1k2 1 da gd f: o: m:', 'S[] P[] R[]');
        Observer.Expect('T1k2 1 dat gd f: o: m:', 'S[] P[] R[]');
        Observer.Expect('T2k1 11 da gd f: o: m:', 'S[2.1,] P[] R[]');
        Observer.Expect('T2k1 11 dat gd f: o: m:', 'S[2.1,] P[] R[]');
        Observer.Expect('T2k2 11 da gd f: o: m:', 'S[2.1,2.2,] P[] R[]');
        Observer.Expect('T2k2 11 dat gd f: o: m:', 'S[2.1,2.2,] P[] R[]');
        Observer.Expect('T3k1 111 da gd f: o: m:', 'S[2.1,3.1,] P[] R[]');
        Observer.Expect('T3k1 111 dat gd f: o: m:', 'S[2.1,3.1,] P[] R[]');
        Observer.Expect('T3k2 111 da gd f: o: m:', 'S[2.1,2.2,3.1,3.2,] P[] R[]');
        Observer.Expect('T3k2 111 dat gd f: o: m:', 'S[2.1,2.2,3.1,3.2,] P[] R[]');
        Observer.Expect('T5k1 11111 da gd f: o: m:', 'S[2.1,3.1,4.1,5.1,] P[] R[]');
        Observer.Expect('T5k1 11111 dat gd f: o: m:', 'S[2.1,3.1,4.1,5.1,] P[] R[]');
        Observer.Expect('T5k2 11111 da gd f: o: m:', 'S[2.1,2.2,3.1,3.2,4.1,4.2,5.1,5.2,] P[] R[]');
        Observer.Expect('T5k2 11111 dat gd f: o: m:', 'S[2.1,2.2,3.1,3.2,4.1,4.2,5.1,5.2,] P[] R[]');
        Observer.Expect('T10k1 1111111111 da gd f: o: m:', 'S[2.1,3.1,4.1,5.1,6.1,7.1,8.1,9.1,10.1,] P[] R[]');
        Observer.Expect('T10k1 1111111111 dat gd f: o: m:', 'S[2.1,3.1,4.1,5.1,6.1,7.1,8.1,9.1,10.1,] P[] R[]');
        Observer.Expect('T10k2 1111111111 da gd f: o: m:', 'S[2.1,2.2,3.1,3.2,4.1,4.2,5.1,5.2,6.1,6.2,7.1,7.2,8.1,8.2,9.1,9.2,10.1,10.2,] P[] R[]');
        Observer.Expect('T10k2 1111111111 dat gd f: o: m:', 'S[2.1,2.2,3.1,3.2,4.1,4.2,5.1,5.2,6.1,6.2,7.1,7.2,8.1,8.2,9.1,9.2,10.1,10.2,] P[] R[]');
        Observer.Expect('T3k3 111 da gd f: o: m:', 'S[2.1,2.2,2.3,3.1,3.2,3.3,] P[] R[]');
        Observer.Expect('T3k3 111 dat gd f: o: m:', 'S[2.1,2.2,2.3,3.1,3.2,3.3,] P[] R[]');
        Observer.Expect('T5k3 11111 da gd f: o: m:', 'S[2.1,2.2,2.3,3.1,3.2,3.3,4.1,4.2,4.3,5.1,5.2,5.3,] P[] R[]');
        Observer.Expect('T5k3 11111 dat gd f: o: m:', 'S[2.1,2.2,2.3,3.1,3.2,3.3,4.1,4.2,4.3,5.1,5.2,5.3,] P[] R[]');
        Observer.Expect('T3k2 111 each gd f: o: m:', 'S[] P[] R[]');
        Observer.Expect('T4k1 1111 da gd f: o: m:', 'S[2.1,3.1,4.1,] P[] R[]');
        Observer.Expect('T4k1 1111 dat gd f: o: m:', 'S[2.1,3.1,4.1,] P[] R[]');
        Observer.Verify();
    end;

    // Plain SetStates
    [Test]
    procedure Matrix_Plain_SetStates()
    begin
        Clear(Observer);
        CellP('P1k1 E da gd f: o: m:', 1, 1, 'E', 'd', false, 'da', '', '', '', '');
        CellP('P2k1 E1 da gd f: o: m:', 2, 1, 'E1', 'd', false, 'da', '', '', '', '');
        CellP('P3k1 E11 da gd f: o: m:', 3, 1, 'E11', 'd', false, 'da', '', '', '', '');
        CellP('P3k1 1E1 da gd f: o: m:', 3, 1, '1E1', 'd', false, 'da', '', '', '', '');
        CellP('P2k1 1X da gd f: o: m:', 2, 1, '1X', 'd', false, 'da', '', '', '', '');
        CellP('P3k1 0E1 da gd f: o: m:', 3, 1, '0E1', 'd', false, 'da', '', '', '', '');
        CellP('P1k1 E dat gd f: o: m:', 1, 1, 'E', 'd', false, 'dat', '', '', '', '');
        CellP('P2k1 E1 dat gd f: o: m:', 2, 1, 'E1', 'd', false, 'dat', '', '', '', '');
        CellP('P3k1 E11 dat gd f: o: m:', 3, 1, 'E11', 'd', false, 'dat', '', '', '', '');
        CellP('P3k1 1E1 dat gd f: o: m:', 3, 1, '1E1', 'd', false, 'dat', '', '', '', '');
        CellP('P2k1 1X dat gd f: o: m:', 2, 1, '1X', 'd', false, 'dat', '', '', '', '');
        CellP('P3k1 0E1 dat gd f: o: m:', 3, 1, '0E1', 'd', false, 'dat', '', '', '', '');
        Observer.Expect('P1k1 E da gd f: o: m:', 'S[1.e,] P[] R[] st(1:cnt0 nullNo)');
        Observer.Expect('P2k1 E1 da gd f: o: m:', 'S[1.e,] P[] R[] st(1:cnt0 nullNo)');
        Observer.Expect('P3k1 E11 da gd f: o: m:', 'S[1.e,3.1,] P[] R[] st(1:cnt0 nullNo)');
        Observer.Expect('P3k1 1E1 da gd f: o: m:', 'S[2.e,3.1,] P[] R[] st(2:cnt0 nullNo)');
        Observer.Expect('P2k1 1X da gd f: o: m:', 'S[] P[] R[] st(2:cnt1 sameNo)');
        Observer.Expect('P3k1 0E1 da gd f: o: m:', 'S[2.e,] P[] R[] st(2:cnt0 nullNo)');
        Observer.Expect('P1k1 E dat gd f: o: m:', 'S[1.e,] P[] R[] st(1:cnt0 nullNo)');
        Observer.Expect('P2k1 E1 dat gd f: o: m:', 'S[1.e,] P[] R[] st(1:cnt0 nullNo)');
        Observer.Expect('P3k1 E11 dat gd f: o: m:', 'S[1.e,3.1,] P[] R[] st(1:cnt0 nullNo)');
        Observer.Expect('P3k1 1E1 dat gd f: o: m:', 'S[2.e,3.1,] P[] R[] st(2:cnt0 nullNo)');
        Observer.Expect('P2k1 1X dat gd f: o: m:', 'S[] P[] R[] st(2:cnt1 sameNo)');
        Observer.Expect('P3k1 0E1 dat gd f: o: m:', 'S[2.e,] P[] R[] st(2:cnt0 nullNo)');
        Observer.Verify();
    end;

    // Plain FilterOnPrimaryKey
    [Test]
    procedure Matrix_Plain_FilterOnPrimaryKey()
    begin
        Clear(Observer);
        CellP('P3k1 10X da gd f:r12 o: m:', 3, 1, '10X', 'd', false, 'da', 'r12', '', '', '');
        CellP('P3k1 1X1 da gd f:r23 o: m:', 3, 1, '1X1', 'd', false, 'da', 'r23', '', '', '');
        CellP('P3k1 1X0 da gd f:r1 o: m:', 3, 1, '1X0', 'd', false, 'da', 'r1', '', '', '');
        CellP('P3k1 10X dat gd f:r12 o: m:', 3, 1, '10X', 'd', false, 'dat', 'r12', '', '', '');
        CellP('P3k1 1X1 dat gd f:r23 o: m:', 3, 1, '1X1', 'd', false, 'dat', 'r23', '', '', '');
        CellP('P3k1 1X0 dat gd f:r1 o: m:', 3, 1, '1X0', 'd', false, 'dat', 'r1', '', '', '');
        CellP('P4k1 1111 da gd f:r23 o: m:', 4, 1, '1111', 'd', false, 'da', 'r23', '', '', '');
        CellP('P4k1 1111 da gd f:r23 o:desc m:', 4, 1, '1111', 'd', false, 'da', 'r23', 'desc', '', '');
        CellP('P4k1 1111 da gd f:r23 o:grp m:', 4, 1, '1111', 'd', false, 'da', 'r23', 'grp', '', '');
        CellP('P4k1 1111 da gd f:r23 o:grpdesc m:', 4, 1, '1111', 'd', false, 'da', 'r23', 'grpdesc', '', '');
        CellP('P4k1 1111 da gd f:or13 o: m:', 4, 1, '1111', 'd', false, 'da', 'or13', '', '', '');
        CellP('P4k1 1111 da gd f:g2r23 o: m:', 4, 1, '1111', 'd', false, 'da', 'g2r23', '', '', '');
        CellP('P4k1 1111 da gd f:g2or13 o: m:', 4, 1, '1111', 'd', false, 'da', 'g2or13', '', '', '');
        CellP('P4k1 1111 da gd f:and o: m:', 4, 1, '1111', 'd', false, 'da', 'and', '', '', '');
        CellP('P4k1 1111 da gd f:ne2 o: m:', 4, 1, '1111', 'd', false, 'da', 'ne2', '', '', '');
        CellP('P4k1 1111 da gd f:or13 o:desc m:', 4, 1, '1111', 'd', false, 'da', 'or13', 'desc', '', '');
        CellP('P4k1 1111 dat gd f:r23 o: m:', 4, 1, '1111', 'd', false, 'dat', 'r23', '', '', '');
        CellP('P4k1 1111 dat gd f:r23 o:desc m:', 4, 1, '1111', 'd', false, 'dat', 'r23', 'desc', '', '');
        CellP('P4k1 1111 dat gd f:r23 o:grp m:', 4, 1, '1111', 'd', false, 'dat', 'r23', 'grp', '', '');
        CellP('P4k1 1111 dat gd f:r23 o:grpdesc m:', 4, 1, '1111', 'd', false, 'dat', 'r23', 'grpdesc', '', '');
        CellP('P4k1 1111 dat gd f:or13 o: m:', 4, 1, '1111', 'd', false, 'dat', 'or13', '', '', '');
        CellP('P4k1 1111 dat gd f:g2r23 o: m:', 4, 1, '1111', 'd', false, 'dat', 'g2r23', '', '', '');
        CellP('P4k1 1111 dat gd f:g2or13 o: m:', 4, 1, '1111', 'd', false, 'dat', 'g2or13', '', '', '');
        CellP('P4k1 1111 dat gd f:and o: m:', 4, 1, '1111', 'd', false, 'dat', 'and', '', '', '');
        CellP('P4k1 1111 dat gd f:ne2 o: m:', 4, 1, '1111', 'd', false, 'dat', 'ne2', '', '', '');
        CellP('P4k1 1111 dat gd f:or13 o:desc m:', 4, 1, '1111', 'd', false, 'dat', 'or13', 'desc', '', '');
        Observer.Expect('P3k1 10X da gd f:r12 o: m:', 'S[1.1,] P[3,] R[3=1 ] st(3:cnt1 sameNo)');
        Observer.Expect('P3k1 1X1 da gd f:r23 o: m:', 'S[1.1,3.1,] P[1,] R[1=1 ] st(2:cnt1 sameNo)');
        Observer.Expect('P3k1 1X0 da gd f:r1 o: m:', 'S[1.1,] P[2,3,] R[2=1 3=0 ] st(2:cnt1 sameNo)');
        Observer.Expect('P3k1 10X dat gd f:r12 o: m:', 'S[1.1,] P[3,] R[3=1 ] st(3:cnt1 sameNo)');
        Observer.Expect('P3k1 1X1 dat gd f:r23 o: m:', 'S[1.1,3.1,] P[1,] R[1=1 ] st(2:cnt1 sameNo)');
        Observer.Expect('P3k1 1X0 dat gd f:r1 o: m:', 'S[1.1,] P[2,3,] R[2=1 3=0 ] st(2:cnt1 sameNo)');
        Observer.Expect('P4k1 1111 da gd f:r23 o: m:', 'S[1.1,3.1,4.1,] P[1,4,] R[1=1 4=1 ]');
        Observer.Expect('P4k1 1111 da gd f:r23 o:desc m:', 'S[1.1,2.1,4.1,] P[1,4,] R[1=1 4=1 ]');
        Observer.Expect('P4k1 1111 da gd f:r23 o:grp m:', 'S[1.1,2.1,4.1,] P[1,4,] R[1=1 4=1 ]');
        Observer.Expect('P4k1 1111 da gd f:r23 o:grpdesc m:', 'S[1.1,3.1,4.1,] P[1,4,] R[1=1 4=1 ]');
        Observer.Expect('P4k1 1111 da gd f:or13 o: m:', 'S[2.1,3.1,4.1,] P[2,4,] R[2=1 4=1 ]');
        Observer.Expect('P4k1 1111 da gd f:g2r23 o: m:', 'S[1.1,3.1,4.1,] P[1,4,] R[1=1 4=1 ]');
        Observer.Expect('P4k1 1111 da gd f:g2or13 o: m:', 'S[2.1,3.1,4.1,] P[2,4,] R[2=1 4=1 ]');
        Observer.Expect('P4k1 1111 da gd f:and o: m:', 'S[1.1,3.1,4.1,] P[1,4,] R[1=1 4=1 ]');
        Observer.Expect('P4k1 1111 da gd f:ne2 o: m:', 'S[2.1,3.1,4.1,] P[2,] R[2=1 ]');
        Observer.Expect('P4k1 1111 da gd f:or13 o:desc m:', 'S[1.1,2.1,4.1,] P[2,4,] R[2=1 4=1 ]');
        Observer.Expect('P4k1 1111 dat gd f:r23 o: m:', 'S[1.1,3.1,4.1,] P[1,4,] R[1=1 4=1 ]');
        Observer.Expect('P4k1 1111 dat gd f:r23 o:desc m:', 'S[1.1,2.1,4.1,] P[1,4,] R[1=1 4=1 ]');
        Observer.Expect('P4k1 1111 dat gd f:r23 o:grp m:', 'S[1.1,2.1,4.1,] P[1,4,] R[1=1 4=1 ]');
        Observer.Expect('P4k1 1111 dat gd f:r23 o:grpdesc m:', 'S[1.1,3.1,4.1,] P[1,4,] R[1=1 4=1 ]');
        Observer.Expect('P4k1 1111 dat gd f:or13 o: m:', 'S[2.1,3.1,4.1,] P[2,4,] R[2=1 4=1 ]');
        Observer.Expect('P4k1 1111 dat gd f:g2r23 o: m:', 'S[1.1,3.1,4.1,] P[1,4,] R[1=1 4=1 ]');
        Observer.Expect('P4k1 1111 dat gd f:g2or13 o: m:', 'S[2.1,3.1,4.1,] P[2,4,] R[2=1 4=1 ]');
        Observer.Expect('P4k1 1111 dat gd f:and o: m:', 'S[1.1,3.1,4.1,] P[1,4,] R[1=1 4=1 ]');
        Observer.Expect('P4k1 1111 dat gd f:ne2 o: m:', 'S[2.1,3.1,4.1,] P[2,] R[2=1 ]');
        Observer.Expect('P4k1 1111 dat gd f:or13 o:desc m:', 'S[1.1,2.1,4.1,] P[2,4,] R[2=1 4=1 ]');
        Observer.Verify();
    end;

    // EmptyOnDelete SetStates
    [Test]
    procedure Matrix_EmptyOnDelete_SetStates()
    begin
        Clear(Observer);
        CellT('T1k1 E da gd f: o: m:', 1, 1, 'E', 'd', false, 'da', '', '', '', '');
        CellT('T2k1 E1 da gd f: o: m:', 2, 1, 'E1', 'd', false, 'da', '', '', '', '');
        CellT('T3k1 E11 da gd f: o: m:', 3, 1, 'E11', 'd', false, 'da', '', '', '', '');
        CellT('T3k1 1E1 da gd f: o: m:', 3, 1, '1E1', 'd', false, 'da', '', '', '', '');
        CellT('T2k1 1X da gd f: o: m:', 2, 1, '1X', 'd', false, 'da', '', '', '', '');
        CellT('T3k1 0E1 da gd f: o: m:', 3, 1, '0E1', 'd', false, 'da', '', '', '', '');
        CellT('T1k1 E dat gd f: o: m:', 1, 1, 'E', 'd', false, 'dat', '', '', '', '');
        CellT('T2k1 E1 dat gd f: o: m:', 2, 1, 'E1', 'd', false, 'dat', '', '', '', '');
        CellT('T3k1 E11 dat gd f: o: m:', 3, 1, 'E11', 'd', false, 'dat', '', '', '', '');
        CellT('T3k1 1E1 dat gd f: o: m:', 3, 1, '1E1', 'd', false, 'dat', '', '', '', '');
        CellT('T2k1 1X dat gd f: o: m:', 2, 1, '1X', 'd', false, 'dat', '', '', '', '');
        CellT('T3k1 0E1 dat gd f: o: m:', 3, 1, '0E1', 'd', false, 'dat', '', '', '', '');
        Observer.Expect('T1k1 E da gd f: o: m:', 'S[1.e,] P[] R[] st(1:cnt0 nullNo)');
        Observer.Expect('T2k1 E1 da gd f: o: m:', 'S[1.e,] P[] R[] st(1:cnt0 nullNo)');
        Observer.Expect('T3k1 E11 da gd f: o: m:', 'S[1.e,3.1,] P[] R[] st(1:cnt0 nullNo)');
        Observer.Expect('T3k1 1E1 da gd f: o: m:', 'S[2.e,3.1,] P[] R[] st(2:cnt0 nullNo)');
        Observer.Expect('T2k1 1X da gd f: o: m:', 'S[] P[] R[] st(2:cnt1 sameNo)');
        Observer.Expect('T3k1 0E1 da gd f: o: m:', 'S[2.e,] P[] R[] st(2:cnt0 nullNo)');
        Observer.Expect('T1k1 E dat gd f: o: m:', 'S[1.e,] P[] R[] st(1:cnt0 nullNo)');
        Observer.Expect('T2k1 E1 dat gd f: o: m:', 'S[1.e,] P[] R[] st(1:cnt0 nullNo)');
        Observer.Expect('T3k1 E11 dat gd f: o: m:', 'S[1.e,3.1,] P[] R[] st(1:cnt0 nullNo)');
        Observer.Expect('T3k1 1E1 dat gd f: o: m:', 'S[2.e,3.1,] P[] R[] st(2:cnt0 nullNo)');
        Observer.Expect('T2k1 1X dat gd f: o: m:', 'S[] P[] R[] st(2:cnt1 sameNo)');
        Observer.Expect('T3k1 0E1 dat gd f: o: m:', 'S[2.e,] P[] R[] st(2:cnt0 nullNo)');
        Observer.Verify();
    end;

    // EmptyOnDelete FilterOnPrimaryKey
    [Test]
    procedure Matrix_EmptyOnDelete_FilterOnPrimaryKey()
    begin
        Clear(Observer);
        CellT('T3k1 10X da gd f:r12 o: m:', 3, 1, '10X', 'd', false, 'da', 'r12', '', '', '');
        CellT('T3k1 1X1 da gd f:r23 o: m:', 3, 1, '1X1', 'd', false, 'da', 'r23', '', '', '');
        CellT('T3k1 1X0 da gd f:r1 o: m:', 3, 1, '1X0', 'd', false, 'da', 'r1', '', '', '');
        CellT('T3k1 10X dat gd f:r12 o: m:', 3, 1, '10X', 'd', false, 'dat', 'r12', '', '', '');
        CellT('T3k1 1X1 dat gd f:r23 o: m:', 3, 1, '1X1', 'd', false, 'dat', 'r23', '', '', '');
        CellT('T3k1 1X0 dat gd f:r1 o: m:', 3, 1, '1X0', 'd', false, 'dat', 'r1', '', '', '');
        CellT('T4k1 1111 da gd f:r23 o: m:', 4, 1, '1111', 'd', false, 'da', 'r23', '', '', '');
        CellT('T4k1 1111 da gd f:r23 o:desc m:', 4, 1, '1111', 'd', false, 'da', 'r23', 'desc', '', '');
        CellT('T4k1 1111 da gd f:r23 o:grp m:', 4, 1, '1111', 'd', false, 'da', 'r23', 'grp', '', '');
        CellT('T4k1 1111 da gd f:r23 o:grpdesc m:', 4, 1, '1111', 'd', false, 'da', 'r23', 'grpdesc', '', '');
        CellT('T4k1 1111 da gd f:or13 o: m:', 4, 1, '1111', 'd', false, 'da', 'or13', '', '', '');
        CellT('T4k1 1111 da gd f:g2r23 o: m:', 4, 1, '1111', 'd', false, 'da', 'g2r23', '', '', '');
        CellT('T4k1 1111 da gd f:g2or13 o: m:', 4, 1, '1111', 'd', false, 'da', 'g2or13', '', '', '');
        CellT('T4k1 1111 da gd f:and o: m:', 4, 1, '1111', 'd', false, 'da', 'and', '', '', '');
        CellT('T4k1 1111 da gd f:ne2 o: m:', 4, 1, '1111', 'd', false, 'da', 'ne2', '', '', '');
        CellT('T4k1 1111 da gd f:or13 o:desc m:', 4, 1, '1111', 'd', false, 'da', 'or13', 'desc', '', '');
        CellT('T4k1 1111 dat gd f:r23 o: m:', 4, 1, '1111', 'd', false, 'dat', 'r23', '', '', '');
        CellT('T4k1 1111 dat gd f:r23 o:desc m:', 4, 1, '1111', 'd', false, 'dat', 'r23', 'desc', '', '');
        CellT('T4k1 1111 dat gd f:r23 o:grp m:', 4, 1, '1111', 'd', false, 'dat', 'r23', 'grp', '', '');
        CellT('T4k1 1111 dat gd f:r23 o:grpdesc m:', 4, 1, '1111', 'd', false, 'dat', 'r23', 'grpdesc', '', '');
        CellT('T4k1 1111 dat gd f:or13 o: m:', 4, 1, '1111', 'd', false, 'dat', 'or13', '', '', '');
        CellT('T4k1 1111 dat gd f:g2r23 o: m:', 4, 1, '1111', 'd', false, 'dat', 'g2r23', '', '', '');
        CellT('T4k1 1111 dat gd f:g2or13 o: m:', 4, 1, '1111', 'd', false, 'dat', 'g2or13', '', '', '');
        CellT('T4k1 1111 dat gd f:and o: m:', 4, 1, '1111', 'd', false, 'dat', 'and', '', '', '');
        CellT('T4k1 1111 dat gd f:ne2 o: m:', 4, 1, '1111', 'd', false, 'dat', 'ne2', '', '', '');
        CellT('T4k1 1111 dat gd f:or13 o:desc m:', 4, 1, '1111', 'd', false, 'dat', 'or13', 'desc', '', '');
        Observer.Expect('T3k1 10X da gd f:r12 o: m:', 'S[1.1,] P[3,] R[3=1 ] st(3:cnt1 sameNo)');
        Observer.Expect('T3k1 1X1 da gd f:r23 o: m:', 'S[1.1,3.1,] P[1,] R[1=1 ] st(2:cnt1 sameNo)');
        Observer.Expect('T3k1 1X0 da gd f:r1 o: m:', 'S[1.1,] P[2,3,] R[2=1 3=0 ] st(2:cnt1 sameNo)');
        Observer.Expect('T3k1 10X dat gd f:r12 o: m:', 'S[1.1,] P[3,] R[3=1 ] st(3:cnt1 sameNo)');
        Observer.Expect('T3k1 1X1 dat gd f:r23 o: m:', 'S[1.1,3.1,] P[1,] R[1=1 ] st(2:cnt1 sameNo)');
        Observer.Expect('T3k1 1X0 dat gd f:r1 o: m:', 'S[1.1,] P[2,3,] R[2=1 3=0 ] st(2:cnt1 sameNo)');
        Observer.Expect('T4k1 1111 da gd f:r23 o: m:', 'S[1.1,3.1,4.1,] P[1,4,] R[1=1 4=1 ]');
        Observer.Expect('T4k1 1111 da gd f:r23 o:desc m:', 'S[1.1,2.1,4.1,] P[1,4,] R[1=1 4=1 ]');
        Observer.Expect('T4k1 1111 da gd f:r23 o:grp m:', 'S[1.1,2.1,4.1,] P[1,4,] R[1=1 4=1 ]');
        Observer.Expect('T4k1 1111 da gd f:r23 o:grpdesc m:', 'S[1.1,3.1,4.1,] P[1,4,] R[1=1 4=1 ]');
        Observer.Expect('T4k1 1111 da gd f:or13 o: m:', 'S[2.1,3.1,4.1,] P[2,4,] R[2=1 4=1 ]');
        Observer.Expect('T4k1 1111 da gd f:g2r23 o: m:', 'S[1.1,3.1,4.1,] P[1,4,] R[1=1 4=1 ]');
        Observer.Expect('T4k1 1111 da gd f:g2or13 o: m:', 'S[2.1,3.1,4.1,] P[2,4,] R[2=1 4=1 ]');
        Observer.Expect('T4k1 1111 da gd f:and o: m:', 'S[1.1,3.1,4.1,] P[1,4,] R[1=1 4=1 ]');
        Observer.Expect('T4k1 1111 da gd f:ne2 o: m:', 'S[2.1,3.1,4.1,] P[2,] R[2=1 ]');
        Observer.Expect('T4k1 1111 da gd f:or13 o:desc m:', 'S[1.1,2.1,4.1,] P[2,4,] R[2=1 4=1 ]');
        Observer.Expect('T4k1 1111 dat gd f:r23 o: m:', 'S[1.1,3.1,4.1,] P[1,4,] R[1=1 4=1 ]');
        Observer.Expect('T4k1 1111 dat gd f:r23 o:desc m:', 'S[1.1,2.1,4.1,] P[1,4,] R[1=1 4=1 ]');
        Observer.Expect('T4k1 1111 dat gd f:r23 o:grp m:', 'S[1.1,2.1,4.1,] P[1,4,] R[1=1 4=1 ]');
        Observer.Expect('T4k1 1111 dat gd f:r23 o:grpdesc m:', 'S[1.1,3.1,4.1,] P[1,4,] R[1=1 4=1 ]');
        Observer.Expect('T4k1 1111 dat gd f:or13 o: m:', 'S[2.1,3.1,4.1,] P[2,4,] R[2=1 4=1 ]');
        Observer.Expect('T4k1 1111 dat gd f:g2r23 o: m:', 'S[1.1,3.1,4.1,] P[1,4,] R[1=1 4=1 ]');
        Observer.Expect('T4k1 1111 dat gd f:g2or13 o: m:', 'S[2.1,3.1,4.1,] P[2,4,] R[2=1 4=1 ]');
        Observer.Expect('T4k1 1111 dat gd f:and o: m:', 'S[1.1,3.1,4.1,] P[1,4,] R[1=1 4=1 ]');
        Observer.Expect('T4k1 1111 dat gd f:ne2 o: m:', 'S[2.1,3.1,4.1,] P[2,] R[2=1 ]');
        Observer.Expect('T4k1 1111 dat gd f:or13 o:desc m:', 'S[1.1,2.1,4.1,] P[2,4,] R[2=1 4=1 ]');
        Observer.Verify();
    end;

    // Plain Order
    [Test]
    procedure Matrix_Plain_Order()
    begin
        Clear(Observer);
        CellP('P4k1 1111 da gd f: o:desc m:', 4, 1, '1111', 'd', false, 'da', '', 'desc', '', '');
        CellP('P4k1 1111 da gd f: o:grp m:', 4, 1, '1111', 'd', false, 'da', '', 'grp', '', '');
        CellP('P4k1 1111 da gd f: o:grpdesc m:', 4, 1, '1111', 'd', false, 'da', '', 'grpdesc', '', '');
        CellP('P4k1 1111 dat gd f: o:desc m:', 4, 1, '1111', 'd', false, 'dat', '', 'desc', '', '');
        CellP('P4k1 1111 dat gd f: o:grp m:', 4, 1, '1111', 'd', false, 'dat', '', 'grp', '', '');
        CellP('P4k1 1111 dat gd f: o:grpdesc m:', 4, 1, '1111', 'd', false, 'dat', '', 'grpdesc', '', '');
        Observer.Expect('P4k1 1111 da gd f: o:desc m:', 'S[1.1,2.1,3.1,] P[] R[]');
        Observer.Expect('P4k1 1111 da gd f: o:grp m:', 'S[1.1,2.1,3.1,] P[] R[]');
        Observer.Expect('P4k1 1111 da gd f: o:grpdesc m:', 'S[2.1,3.1,4.1,] P[] R[]');
        Observer.Expect('P4k1 1111 dat gd f: o:desc m:', 'S[1.1,2.1,3.1,] P[] R[]');
        Observer.Expect('P4k1 1111 dat gd f: o:grp m:', 'S[1.1,2.1,3.1,] P[] R[]');
        Observer.Expect('P4k1 1111 dat gd f: o:grpdesc m:', 'S[2.1,3.1,4.1,] P[] R[]');
        Observer.Verify();
    end;

    // Plain SecondaryKeyTies
    [Test]
    procedure Matrix_Plain_SecondaryKeyTies()
    begin
        Clear(Observer);
        CellP('P3k1 111 da gt f: o:grp m:', 3, 1, '111', 't', false, 'da', '', 'grp', '', '');
        CellP('P3k1 111 da gt f:r23 o:grp m:', 3, 1, '111', 't', false, 'da', 'r23', 'grp', '', '');
        CellP('P4k1 1111 da gp f: o:grp m:', 4, 1, '1111', 'p', false, 'da', '', 'grp', '', '');
        CellP('P3k1 111 da gt f: o:grpdesc m:', 3, 1, '111', 't', false, 'da', '', 'grpdesc', '', '');
        CellP('P3k1 111 da gt f:r23 o:grpdesc m:', 3, 1, '111', 't', false, 'da', 'r23', 'grpdesc', '', '');
        CellP('P4k1 1111 da gp f: o:grpdesc m:', 4, 1, '1111', 'p', false, 'da', '', 'grpdesc', '', '');
        CellP('P3k1 111 dat gt f: o:grp m:', 3, 1, '111', 't', false, 'dat', '', 'grp', '', '');
        CellP('P3k1 111 dat gt f:r23 o:grp m:', 3, 1, '111', 't', false, 'dat', 'r23', 'grp', '', '');
        CellP('P4k1 1111 dat gp f: o:grp m:', 4, 1, '1111', 'p', false, 'dat', '', 'grp', '', '');
        CellP('P3k1 111 dat gt f: o:grpdesc m:', 3, 1, '111', 't', false, 'dat', '', 'grpdesc', '', '');
        CellP('P3k1 111 dat gt f:r23 o:grpdesc m:', 3, 1, '111', 't', false, 'dat', 'r23', 'grpdesc', '', '');
        CellP('P4k1 1111 dat gp f: o:grpdesc m:', 4, 1, '1111', 'p', false, 'dat', '', 'grpdesc', '', '');
        Observer.Expect('P3k1 111 da gt f: o:grp m:', 'S[2.1,3.1,] P[] R[]');
        Observer.Expect('P3k1 111 da gt f:r23 o:grp m:', 'S[1.1,3.1,] P[1,] R[1=1 ]');
        Observer.Expect('P4k1 1111 da gp f: o:grp m:', 'S[2.1,3.1,4.1,] P[] R[]');
        Observer.Expect('P3k1 111 da gt f: o:grpdesc m:', 'S[1.1,2.1,] P[] R[]');
        Observer.Expect('P3k1 111 da gt f:r23 o:grpdesc m:', 'S[1.1,2.1,] P[1,] R[1=1 ]');
        Observer.Expect('P4k1 1111 da gp f: o:grpdesc m:', 'S[1.1,2.1,3.1,] P[] R[]');
        Observer.Expect('P3k1 111 dat gt f: o:grp m:', 'S[2.1,3.1,] P[] R[]');
        Observer.Expect('P3k1 111 dat gt f:r23 o:grp m:', 'S[1.1,3.1,] P[1,] R[1=1 ]');
        Observer.Expect('P4k1 1111 dat gp f: o:grp m:', 'S[2.1,3.1,4.1,] P[] R[]');
        Observer.Expect('P3k1 111 dat gt f: o:grpdesc m:', 'S[1.1,2.1,] P[] R[]');
        Observer.Expect('P3k1 111 dat gt f:r23 o:grpdesc m:', 'S[1.1,2.1,] P[1,] R[1=1 ]');
        Observer.Expect('P4k1 1111 dat gp f: o:grpdesc m:', 'S[1.1,2.1,3.1,] P[] R[]');
        Observer.Verify();
    end;

    // Plain TimeKey
    [Test]
    procedure Matrix_Plain_TimeKey()
    begin
        Clear(Observer);
        CellP('P4k1 1111 da gd f: o:time m:', 4, 1, '1111', 'd', false, 'da', '', 'time', '', '');
        CellP('P4k1 1111 da gdR f: o:time m:', 4, 1, '1111', 'd', true, 'da', '', 'time', '', '');
        CellP('P4k1 1111 da gd f: o:timedesc m:', 4, 1, '1111', 'd', false, 'da', '', 'timedesc', '', '');
        CellP('P4k1 1111 da gdR f: o:timedesc m:', 4, 1, '1111', 'd', true, 'da', '', 'timedesc', '', '');
        CellP('P4k1 1111 da gdR f: o: m:', 4, 1, '1111', 'd', true, 'da', '', '', '', '');
        CellP('P4k1 1111 dat gd f: o:time m:', 4, 1, '1111', 'd', false, 'dat', '', 'time', '', '');
        CellP('P4k1 1111 dat gdR f: o:time m:', 4, 1, '1111', 'd', true, 'dat', '', 'time', '', '');
        CellP('P4k1 1111 dat gd f: o:timedesc m:', 4, 1, '1111', 'd', false, 'dat', '', 'timedesc', '', '');
        CellP('P4k1 1111 dat gdR f: o:timedesc m:', 4, 1, '1111', 'd', true, 'dat', '', 'timedesc', '', '');
        CellP('P4k1 1111 dat gdR f: o: m:', 4, 1, '1111', 'd', true, 'dat', '', '', '', '');
        Observer.Expect('P4k1 1111 da gd f: o:time m:', 'S[2.1,3.1,4.1,] P[] R[]');
        Observer.Expect('P4k1 1111 da gdR f: o:time m:', 'S[2.1,3.1,4.1,] P[] R[]');
        Observer.Expect('P4k1 1111 da gd f: o:timedesc m:', 'S[1.1,2.1,3.1,] P[] R[]');
        Observer.Expect('P4k1 1111 da gdR f: o:timedesc m:', 'S[1.1,3.1,4.1,] P[] R[]');
        Observer.Expect('P4k1 1111 da gdR f: o: m:', 'S[2.1,3.1,4.1,] P[] R[]');
        Observer.Expect('P4k1 1111 dat gd f: o:time m:', 'S[2.1,3.1,4.1,] P[] R[]');
        Observer.Expect('P4k1 1111 dat gdR f: o:time m:', 'S[2.1,3.1,4.1,] P[] R[]');
        Observer.Expect('P4k1 1111 dat gd f: o:timedesc m:', 'S[1.1,2.1,3.1,] P[] R[]');
        Observer.Expect('P4k1 1111 dat gdR f: o:timedesc m:', 'S[1.1,3.1,4.1,] P[] R[]');
        Observer.Expect('P4k1 1111 dat gdR f: o: m:', 'S[2.1,3.1,4.1,] P[] R[]');
        Observer.Verify();
    end;

    // Plain LoadList
    [Test]
    procedure Matrix_Plain_LoadList()
    begin
        Clear(Observer);
        CellP('P3k1 111 da gd f: o: m: load', 3, 1, '111', 'd', false, 'da', '', '', '', 'load');
        CellP('P3k1 111 da gd f: o:grp m: load', 3, 1, '111', 'd', false, 'da', '', 'grp', '', 'load');
        CellP('P3k1 111 dat gd f: o: m: load', 3, 1, '111', 'd', false, 'dat', '', '', '', 'load');
        CellP('P3k1 111 dat gd f: o:grp m: load', 3, 1, '111', 'd', false, 'dat', '', 'grp', '', 'load');
        Observer.Expect('P3k1 111 da gd f: o: m: load', 'S[2.1,3.1,] P[] R[]');
        Observer.Expect('P3k1 111 da gd f: o:grp m: load', 'S[1.1,2.1,] P[] R[]');
        Observer.Expect('P3k1 111 dat gd f: o: m: load', 'S[2.1,3.1,] P[] R[]');
        Observer.Expect('P3k1 111 dat gd f: o:grp m: load', 'S[1.1,2.1,] P[] R[]');
        Observer.Verify();
    end;

    // EmptyOnDelete Order
    [Test]
    procedure Matrix_EmptyOnDelete_Order()
    begin
        Clear(Observer);
        CellT('T4k1 1111 da gd f: o:desc m:', 4, 1, '1111', 'd', false, 'da', '', 'desc', '', '');
        CellT('T4k1 1111 da gd f: o:grp m:', 4, 1, '1111', 'd', false, 'da', '', 'grp', '', '');
        CellT('T4k1 1111 da gd f: o:grpdesc m:', 4, 1, '1111', 'd', false, 'da', '', 'grpdesc', '', '');
        CellT('T4k1 1111 dat gd f: o:desc m:', 4, 1, '1111', 'd', false, 'dat', '', 'desc', '', '');
        CellT('T4k1 1111 dat gd f: o:grp m:', 4, 1, '1111', 'd', false, 'dat', '', 'grp', '', '');
        CellT('T4k1 1111 dat gd f: o:grpdesc m:', 4, 1, '1111', 'd', false, 'dat', '', 'grpdesc', '', '');
        Observer.Expect('T4k1 1111 da gd f: o:desc m:', 'S[1.1,2.1,3.1,] P[] R[]');
        Observer.Expect('T4k1 1111 da gd f: o:grp m:', 'S[1.1,2.1,3.1,] P[] R[]');
        Observer.Expect('T4k1 1111 da gd f: o:grpdesc m:', 'S[2.1,3.1,4.1,] P[] R[]');
        Observer.Expect('T4k1 1111 dat gd f: o:desc m:', 'S[1.1,2.1,3.1,] P[] R[]');
        Observer.Expect('T4k1 1111 dat gd f: o:grp m:', 'S[1.1,2.1,3.1,] P[] R[]');
        Observer.Expect('T4k1 1111 dat gd f: o:grpdesc m:', 'S[2.1,3.1,4.1,] P[] R[]');
        Observer.Verify();
    end;

    // EmptyOnDelete SecondaryKeyTies
    [Test]
    procedure Matrix_EmptyOnDelete_SecondaryKeyTies()
    begin
        Clear(Observer);
        CellT('T3k1 111 da gt f: o:grp m:', 3, 1, '111', 't', false, 'da', '', 'grp', '', '');
        CellT('T3k1 111 da gt f:r23 o:grp m:', 3, 1, '111', 't', false, 'da', 'r23', 'grp', '', '');
        CellT('T4k1 1111 da gp f: o:grp m:', 4, 1, '1111', 'p', false, 'da', '', 'grp', '', '');
        CellT('T3k1 111 da gt f: o:grpdesc m:', 3, 1, '111', 't', false, 'da', '', 'grpdesc', '', '');
        CellT('T3k1 111 da gt f:r23 o:grpdesc m:', 3, 1, '111', 't', false, 'da', 'r23', 'grpdesc', '', '');
        CellT('T4k1 1111 da gp f: o:grpdesc m:', 4, 1, '1111', 'p', false, 'da', '', 'grpdesc', '', '');
        CellT('T3k1 111 dat gt f: o:grp m:', 3, 1, '111', 't', false, 'dat', '', 'grp', '', '');
        CellT('T3k1 111 dat gt f:r23 o:grp m:', 3, 1, '111', 't', false, 'dat', 'r23', 'grp', '', '');
        CellT('T4k1 1111 dat gp f: o:grp m:', 4, 1, '1111', 'p', false, 'dat', '', 'grp', '', '');
        CellT('T3k1 111 dat gt f: o:grpdesc m:', 3, 1, '111', 't', false, 'dat', '', 'grpdesc', '', '');
        CellT('T3k1 111 dat gt f:r23 o:grpdesc m:', 3, 1, '111', 't', false, 'dat', 'r23', 'grpdesc', '', '');
        CellT('T4k1 1111 dat gp f: o:grpdesc m:', 4, 1, '1111', 'p', false, 'dat', '', 'grpdesc', '', '');
        Observer.Expect('T3k1 111 da gt f: o:grp m:', 'S[2.1,3.1,] P[] R[]');
        Observer.Expect('T3k1 111 da gt f:r23 o:grp m:', 'S[1.1,3.1,] P[1,] R[1=1 ]');
        Observer.Expect('T4k1 1111 da gp f: o:grp m:', 'S[2.1,3.1,4.1,] P[] R[]');
        Observer.Expect('T3k1 111 da gt f: o:grpdesc m:', 'S[1.1,2.1,] P[] R[]');
        Observer.Expect('T3k1 111 da gt f:r23 o:grpdesc m:', 'S[1.1,2.1,] P[1,] R[1=1 ]');
        Observer.Expect('T4k1 1111 da gp f: o:grpdesc m:', 'S[1.1,2.1,3.1,] P[] R[]');
        Observer.Expect('T3k1 111 dat gt f: o:grp m:', 'S[2.1,3.1,] P[] R[]');
        Observer.Expect('T3k1 111 dat gt f:r23 o:grp m:', 'S[1.1,3.1,] P[1,] R[1=1 ]');
        Observer.Expect('T4k1 1111 dat gp f: o:grp m:', 'S[2.1,3.1,4.1,] P[] R[]');
        Observer.Expect('T3k1 111 dat gt f: o:grpdesc m:', 'S[1.1,2.1,] P[] R[]');
        Observer.Expect('T3k1 111 dat gt f:r23 o:grpdesc m:', 'S[1.1,2.1,] P[1,] R[1=1 ]');
        Observer.Expect('T4k1 1111 dat gp f: o:grpdesc m:', 'S[1.1,2.1,3.1,] P[] R[]');
        Observer.Verify();
    end;

    // EmptyOnDelete TimeKey
    [Test]
    procedure Matrix_EmptyOnDelete_TimeKey()
    begin
        Clear(Observer);
        CellT('T4k1 1111 da gd f: o:time m:', 4, 1, '1111', 'd', false, 'da', '', 'time', '', '');
        CellT('T4k1 1111 da gdR f: o:time m:', 4, 1, '1111', 'd', true, 'da', '', 'time', '', '');
        CellT('T4k1 1111 da gd f: o:timedesc m:', 4, 1, '1111', 'd', false, 'da', '', 'timedesc', '', '');
        CellT('T4k1 1111 da gdR f: o:timedesc m:', 4, 1, '1111', 'd', true, 'da', '', 'timedesc', '', '');
        CellT('T4k1 1111 da gdR f: o: m:', 4, 1, '1111', 'd', true, 'da', '', '', '', '');
        CellT('T4k1 1111 dat gd f: o:time m:', 4, 1, '1111', 'd', false, 'dat', '', 'time', '', '');
        CellT('T4k1 1111 dat gdR f: o:time m:', 4, 1, '1111', 'd', true, 'dat', '', 'time', '', '');
        CellT('T4k1 1111 dat gd f: o:timedesc m:', 4, 1, '1111', 'd', false, 'dat', '', 'timedesc', '', '');
        CellT('T4k1 1111 dat gdR f: o:timedesc m:', 4, 1, '1111', 'd', true, 'dat', '', 'timedesc', '', '');
        CellT('T4k1 1111 dat gdR f: o: m:', 4, 1, '1111', 'd', true, 'dat', '', '', '', '');
        Observer.Expect('T4k1 1111 da gd f: o:time m:', 'S[2.1,3.1,4.1,] P[] R[]');
        Observer.Expect('T4k1 1111 da gdR f: o:time m:', 'S[2.1,3.1,4.1,] P[] R[]');
        Observer.Expect('T4k1 1111 da gd f: o:timedesc m:', 'S[1.1,2.1,3.1,] P[] R[]');
        Observer.Expect('T4k1 1111 da gdR f: o:timedesc m:', 'S[1.1,3.1,4.1,] P[] R[]');
        Observer.Expect('T4k1 1111 da gdR f: o: m:', 'S[2.1,3.1,4.1,] P[] R[]');
        Observer.Expect('T4k1 1111 dat gd f: o:time m:', 'S[2.1,3.1,4.1,] P[] R[]');
        Observer.Expect('T4k1 1111 dat gdR f: o:time m:', 'S[2.1,3.1,4.1,] P[] R[]');
        Observer.Expect('T4k1 1111 dat gd f: o:timedesc m:', 'S[1.1,2.1,3.1,] P[] R[]');
        Observer.Expect('T4k1 1111 dat gdR f: o:timedesc m:', 'S[1.1,3.1,4.1,] P[] R[]');
        Observer.Expect('T4k1 1111 dat gdR f: o: m:', 'S[2.1,3.1,4.1,] P[] R[]');
        Observer.Verify();
    end;

    // EmptyOnDelete LoadList
    [Test]
    procedure Matrix_EmptyOnDelete_LoadList()
    begin
        Clear(Observer);
        CellT('T3k1 111 da gd f: o: m: load', 3, 1, '111', 'd', false, 'da', '', '', '', 'load');
        CellT('T3k1 111 da gd f: o:grp m: load', 3, 1, '111', 'd', false, 'da', '', 'grp', '', 'load');
        CellT('T3k1 111 dat gd f: o: m: load', 3, 1, '111', 'd', false, 'dat', '', '', '', 'load');
        CellT('T3k1 111 dat gd f: o:grp m: load', 3, 1, '111', 'd', false, 'dat', '', 'grp', '', 'load');
        Observer.Expect('T3k1 111 da gd f: o: m: load', 'S[2.1,3.1,] P[] R[]');
        Observer.Expect('T3k1 111 da gd f: o:grp m: load', 'S[1.1,2.1,] P[] R[]');
        Observer.Expect('T3k1 111 dat gd f: o: m: load', 'S[2.1,3.1,] P[] R[]');
        Observer.Expect('T3k1 111 dat gd f: o:grp m: load', 'S[1.1,2.1,] P[] R[]');
        Observer.Verify();
    end;

    // Body OnDeleteCode Runs SetRange
    [Test]
    procedure Matrix_Body_OnDeleteCode_Runs_SetRange()
    begin
        Clear(Observer);
        CellB('B3k1 111 dat gd f: o: m:sr', 3, 1, '111', 'd', false, 'dat', '', '', 'sr', '');
        CellB('B3k2 111 dat gd f: o: m:sr', 3, 2, '111', 'd', false, 'dat', '', '', 'sr', '');
        CellB('B1k1 1 dat gd f: o: m:sr', 1, 1, '1', 'd', false, 'dat', '', '', 'sr', '');
        CellB('B3k1 111 dat gd f: o:desc m:sr', 3, 1, '111', 'd', false, 'dat', '', 'desc', 'sr', '');
        CellB('B3k1 111 dat gd f: o:grp m:sr', 3, 1, '111', 'd', false, 'dat', '', 'grp', 'sr', '');
        CellB('B4k1 1111 dat gd f:r23 o: m:sr', 4, 1, '1111', 'd', false, 'dat', 'r23', '', 'sr', '');
        Observer.Expect('B3k1 111 dat gd f: o: m:sr', 'S[2.1,3.1,] P[2,3,] R[2=1 3=1 ]');
        Observer.Expect('B3k2 111 dat gd f: o: m:sr', 'S[2.1,2.2,3.1,3.2,] P[2,3,] R[2=2 3=2 ]');
        Observer.Expect('B1k1 1 dat gd f: o: m:sr', 'S[] P[] R[]');
        Observer.Expect('B3k1 111 dat gd f: o:desc m:sr', 'S[1.1,2.1,] P[1,2,] R[1=1 2=1 ]');
        Observer.Expect('B3k1 111 dat gd f: o:grp m:sr', 'S[1.1,2.1,] P[1,2,] R[1=1 2=1 ]');
        Observer.Expect('B4k1 1111 dat gd f:r23 o: m:sr', 'S[1.1,3.1,4.1,] P[1,3,4,] R[1=1 3=1 4=1 ]');
        Observer.Verify();
    end;

    // Body OnDeleteCode NotRun SetRange
    [Test]
    procedure Matrix_Body_OnDeleteCode_NotRun_SetRange()
    begin
        Clear(Observer);
        CellB('B3k1 111 da gd f: o: m:sr', 3, 1, '111', 'd', false, 'da', '', '', 'sr', '');
        Observer.Expect('B3k1 111 da gd f: o: m:sr', 'S[2.1,3.1,] P[] R[]');
        Observer.Verify();
    end;

    // Body OnDeleteCode Runs Observed
    [Test]
    procedure Matrix_Body_OnDeleteCode_Runs_Observed()
    begin
        Clear(Observer);
        CellB('B3k1 111 dat gd f: o: m:obs', 3, 1, '111', 'd', false, 'dat', '', '', 'obs', '');
        CellB('B3k2 111 dat gd f: o: m:obs', 3, 2, '111', 'd', false, 'dat', '', '', 'obs', '');
        CellB('B1k1 1 dat gd f: o: m:obs', 1, 1, '1', 'd', false, 'dat', '', '', 'obs', '');
        CellB('B3k1 111 dat gd f: o:desc m:obs', 3, 1, '111', 'd', false, 'dat', '', 'desc', 'obs', '');
        CellB('B3k1 111 dat gd f: o:grp m:obs', 3, 1, '111', 'd', false, 'dat', '', 'grp', 'obs', '');
        CellB('B4k1 1111 dat gd f:r23 o: m:obs', 4, 1, '1111', 'd', false, 'dat', 'r23', '', 'obs', '');
        CellB('B3k1 111 dat gd f: o: m:srobs', 3, 1, '111', 'd', false, 'dat', '', '', 'srobs', '');
        CellB('B3k2 111 dat gd f: o: m:srobs', 3, 2, '111', 'd', false, 'dat', '', '', 'srobs', '');
        CellB('B1k1 1 dat gd f: o: m:srobs', 1, 1, '1', 'd', false, 'dat', '', '', 'srobs', '');
        CellB('B3k1 111 dat gd f: o:desc m:srobs', 3, 1, '111', 'd', false, 'dat', '', 'desc', 'srobs', '');
        CellB('B3k1 111 dat gd f: o:grp m:srobs', 3, 1, '111', 'd', false, 'dat', '', 'grp', 'srobs', '');
        CellB('B4k1 1111 dat gd f:r23 o: m:srobs', 4, 1, '1111', 'd', false, 'dat', 'r23', '', 'srobs', '');
        CellB('B3k1 111 dat gd f: o: m:', 3, 1, '111', 'd', false, 'dat', '', '', '', '');
        Observer.Expect('B3k1 111 dat gd f: o: m:obs', 'S[2.1,3.1,] P[] R[] L[1:3/3 2:3/3 3:3/3 ]');
        Observer.Expect('B3k2 111 dat gd f: o: m:obs', 'S[2.1,2.2,3.1,3.2,] P[] R[] L[1:6/3 2:6/3 3:6/3 ]');
        Observer.Expect('B1k1 1 dat gd f: o: m:obs', 'S[] P[] R[] L[1:1/1 ]');
        Observer.Expect('B3k1 111 dat gd f: o:desc m:obs', 'S[1.1,2.1,] P[] R[] L[3:3/3 2:3/3 1:3/3 ]');
        Observer.Expect('B3k1 111 dat gd f: o:grp m:obs', 'S[1.1,2.1,] P[] R[] L[3:3/3 2:3/3 1:3/3 ]');
        Observer.Expect('B4k1 1111 dat gd f:r23 o: m:obs', 'S[1.1,3.1,4.1,] P[1,4,] R[1=1 4=1 ] L[2:4/4 3:4/4 ]');
        Observer.Expect('B3k1 111 dat gd f: o: m:srobs', 'S[2.1,3.1,] P[2,3,] R[2=1 3=1 ] L[1:3/3 ]');
        Observer.Expect('B3k2 111 dat gd f: o: m:srobs', 'S[2.1,2.2,3.1,3.2,] P[2,3,] R[2=2 3=2 ] L[1:6/3 ]');
        Observer.Expect('B1k1 1 dat gd f: o: m:srobs', 'S[] P[] R[] L[1:1/1 ]');
        Observer.Expect('B3k1 111 dat gd f: o:desc m:srobs', 'S[1.1,2.1,] P[1,2,] R[1=1 2=1 ] L[3:3/3 ]');
        Observer.Expect('B3k1 111 dat gd f: o:grp m:srobs', 'S[1.1,2.1,] P[1,2,] R[1=1 2=1 ] L[3:3/3 ]');
        Observer.Expect('B4k1 1111 dat gd f:r23 o: m:srobs', 'S[1.1,3.1,4.1,] P[1,3,4,] R[1=1 3=1 4=1 ] L[2:4/4 ]');
        Observer.Expect('B3k1 111 dat gd f: o: m:', 'S[2.1,3.1,] P[] R[]');
        Observer.Verify();
    end;

    // Body OnDeleteCode NotRun Observed
    [Test]
    procedure Matrix_Body_OnDeleteCode_NotRun_Observed()
    begin
        Clear(Observer);
        CellB('B3k1 111 da gd f: o: m:obs', 3, 1, '111', 'd', false, 'da', '', '', 'obs', '');
        CellB('B3k1 111 da gd f: o: m:srobs', 3, 1, '111', 'd', false, 'da', '', '', 'srobs', '');
        CellB('B3k1 111 da gd f: o: m:', 3, 1, '111', 'd', false, 'da', '', '', '', '');
        Observer.Expect('B3k1 111 da gd f: o: m:obs', 'S[2.1,3.1,] P[] R[]');
        Observer.Expect('B3k1 111 da gd f: o: m:srobs', 'S[2.1,3.1,] P[] R[]');
        Observer.Expect('B3k1 111 da gd f: o: m:', 'S[2.1,3.1,] P[] R[]');
        Observer.Verify();
    end;

    // Body OnDeleteCode Runs SetRangeLoadList
    [Test]
    procedure Matrix_Body_OnDeleteCode_Runs_SetRangeLoadList()
    begin
        Clear(Observer);
        CellB('B3k1 111 dat gd f: o: m:sr load', 3, 1, '111', 'd', false, 'dat', '', '', 'sr', 'load');
        Observer.Expect('B3k1 111 dat gd f: o: m:sr load', 'S[2.1,3.1,] P[2,3,] R[2=1 3=1 ]');
        Observer.Verify();
    end;
}
