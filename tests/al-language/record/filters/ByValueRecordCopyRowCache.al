// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods/record-data-type
// Scope: in-scope
// BC versions: 27, 28, 29
// local object: each object is under test (the loaded fields of this table are under test)
// Fixtures used: none; table and codeunit 79749
// What this measures: which fields a Get with SetLoadFields has loaded when another record variable, or the same one before,
// has read the same row in full.

table 79749 "BVRR Row"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Txt; Text[30]) { }
        field(3; Qty; Integer) { }
        field(4; Note; Text[30]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 79749 "BVRR Row Cache Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure NoCopy_LoadGet()
    var
        Row: Record "BVRR Row";
        Other: Record "BVRR Row";
    begin
        Start();
        Other.Get(3);
        Row.SetLoadFields(Txt);
        Row.Get(1);
        Row.Get(3);
        Assert.AreEqual('row(ld=TQN)', 'row(' + Loaded(Row) + ')', 'What the row has loaded');
    end;

    [Test]
    procedure NoCopy_LoadGet_Control()
    var
        Row: Record "BVRR Row";
        Other: Record "BVRR Row";
    begin
        Start();
        Row.SetLoadFields(Txt);
        Row.Get(1);
        Row.Get(3);
        Assert.AreEqual('row(ld=T)', 'row(' + Loaded(Row) + ')', 'What the row has loaded');
    end;

    [Test]
    procedure NoCopy_FullThenLoad_SameRow()
    var
        Row: Record "BVRR Row";
        Other: Record "BVRR Row";
    begin
        Start();
        Other.Get(1);
        Row.Get(1);
        Row.SetLoadFields(Txt);
        Row.Get(1);
        Assert.AreEqual('row(ld=TQN)', 'row(' + Loaded(Row) + ')', 'What the row has loaded');
    end;

    [Test]
    procedure NoCopy_FullThenLoad_OtherRow()
    var
        Row: Record "BVRR Row";
        Other: Record "BVRR Row";
    begin
        Start();
        Other.Get(3);
        Row.Get(1);
        Row.SetLoadFields(Txt);
        Row.Get(3);
        Assert.AreEqual('row(ld=TQN)', 'row(' + Loaded(Row) + ')', 'What the row has loaded');
    end;

    [Test]
    procedure NoCopy_FullThenLoad_OtherRow_Control()
    var
        Row: Record "BVRR Row";
        Other: Record "BVRR Row";
    begin
        Start();
        Row.Get(1);
        Row.SetLoadFields(Txt);
        Row.Get(3);
        Assert.AreEqual('row(ld=T)', 'row(' + Loaded(Row) + ')', 'What the row has loaded');
    end;

    [Test]
    procedure NoCopy_OwnFullThenLoad_SameRow()
    var
        Row: Record "BVRR Row";
        Other: Record "BVRR Row";
    begin
        Start();
        Row.Get(1);
        Row.SetLoadFields(Txt);
        Row.Get(1);
        Assert.AreEqual('row(ld=TQN)', 'row(' + Loaded(Row) + ')', 'What the row has loaded');
    end;

    local procedure Start()
    var
        Row: Record "BVRR Row";
        I: Integer;
    begin
        Row.DeleteAll();
        for I := 1 to 3 do begin
            Row.Id := I;
            Row.Txt := 'row' + Format(I);
            Row.Qty := 10 * I;
            Row.Note := 'note' + Format(I);
            Row.Insert();
        end;
        SelectLatestVersion();
    end;

    local procedure Loaded(var R: Record "BVRR Row") T: Text
    begin
        T := 'ld=';
        if R.AreFieldsLoaded(Txt) then
            T += 'T';
        if R.AreFieldsLoaded(Qty) then
            T += 'Q';
        if R.AreFieldsLoaded(Note) then
            T += 'N';
    end;
}
