// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-deleteall-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), System Application "Base64 Convert" and "Temp Blob"; own tables 62230 and 62231, test codeunit 62232
// local object: the tables with a Media and a MediaSet field and their Tenant Media rows are what is under test.
// Probe (corpus issue 2225): which Tenant Media rows stay after DeleteAll() and DeleteAll(true) on rows that hold a Media and a MediaSet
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
