// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods/record-data-type
// Scope: in-scope
// BC versions: 27, 28, 29
// local object: each object is under test (the loaded fields of this table are under test)
// Fixtures used: none; table and codeunit 79750, codeunit 79751
// What this measures: which fields a partial record has loaded after a read of a field that code or a Validate assigned.

table 79750 "BVRA Row"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Txt; Text[30]) { }
        field(3; Qty; Integer) { }
        field(4; Note; Text[30]) { }
        field(5; Plain; Integer) { }
        field(6; Asked; Integer)
        {
            trigger OnValidate()
            var
                Taker: Codeunit "BVRA Taker";
            begin
                if Asked = 1 then
                    Taker.Look(Rec);
            end;
        }
        field(7; Silent; Integer)
        {
            trigger OnValidate()
            var
                Taker: Codeunit "BVRA Taker";
            begin
                Taker.Look(Rec);
            end;
        }
        field(8; Handed; Integer)
        {
            trigger OnValidate()
            var
                Taker: Codeunit "BVRA Taker";
            begin
                Taker.Take(Rec);
            end;
        }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 79750 "BVRA Taker"
{
    SingleInstance = true;

    var
        Seen: Text;

    procedure Take(R: Record "BVRA Row")
    begin
        Look(R);
    end;

    procedure Look(var R: Record "BVRA Row")
    begin
        Seen += 'ld=';
        if R.AreFieldsLoaded(Txt) then
            Seen += 'T';
        if R.AreFieldsLoaded(Qty) then
            Seen += 'Q';
        if R.AreFieldsLoaded(Note) then
            Seen += 'N';
        Seen += ' ';
    end;

    procedure All() T: Text
    begin
        T := Seen;
        Seen := '';
    end;
}

codeunit 79751 "BVRA Assigned Read Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure Read_NotAssigned()
    var
        Row: Record "BVRA Row";
        Taker: Codeunit "BVRA Taker";
    begin
        Start();
        Row.SetLoadFields(Txt);
        Row.Get(1);
        if Row.Plain = 0 then;
        Taker.Look(Row);
        Assert.AreEqual('row(ld=TQN )', 'row(' + Taker.All() + ')', 'What the row has loaded');
    end;

    [Test]
    procedure Assign_NoRead()
    var
        Row: Record "BVRA Row";
        Taker: Codeunit "BVRA Taker";
    begin
        Start();
        Row.SetLoadFields(Txt);
        Row.Get(1);
        Row.Plain := 5;
        Taker.Look(Row);
        Assert.AreEqual('row(ld=T )', 'row(' + Taker.All() + ')', 'What the row has loaded');
    end;

    [Test]
    procedure Assign_ThenRead()
    var
        Row: Record "BVRA Row";
        Taker: Codeunit "BVRA Taker";
    begin
        Start();
        Row.SetLoadFields(Txt);
        Row.Get(1);
        Row.Plain := 5;
        if Row.Plain = 5 then;
        Taker.Look(Row);
        Assert.AreEqual('row(ld=T )', 'row(' + Taker.All() + ')', 'What the row has loaded');
    end;

    [Test]
    procedure Assign_ThenRead_AnotherField()
    var
        Row: Record "BVRA Row";
        Taker: Codeunit "BVRA Taker";
    begin
        Start();
        Row.SetLoadFields(Txt);
        Row.Get(1);
        Row.Plain := 5;
        if Row.Asked = 0 then;
        Taker.Look(Row);
        Assert.AreEqual('row(ld=TQN )', 'row(' + Taker.All() + ')', 'What the row has loaded');
    end;

    [Test]
    procedure Validate_NoTrigger_NoRead()
    var
        Row: Record "BVRA Row";
        Taker: Codeunit "BVRA Taker";
    begin
        Start();
        Row.SetLoadFields(Txt);
        Row.Get(1);
        Row.Validate(Plain, 5);
        Taker.Look(Row);
        Assert.AreEqual('row(ld=TQN )', 'row(' + Taker.All() + ')', 'What the row has loaded');
    end;

    [Test]
    procedure Validate_NoTrigger_ThenRead()
    var
        Row: Record "BVRA Row";
        Taker: Codeunit "BVRA Taker";
    begin
        Start();
        Row.SetLoadFields(Txt);
        Row.Get(1);
        Row.Validate(Plain, 5);
        if Row.Plain = 5 then;
        Taker.Look(Row);
        Assert.AreEqual('row(ld=TQN )', 'row(' + Taker.All() + ')', 'What the row has loaded');
    end;

    [Test]
    procedure Validate_TriggerReadsTheField()
    var
        Row: Record "BVRA Row";
        Taker: Codeunit "BVRA Taker";
    begin
        Start();
        Row.SetLoadFields(Txt);
        Row.Get(1);
        Row.Validate(Asked, 1);
        Taker.Look(Row);
        Assert.AreEqual('row(ld=T ld=T )', 'row(' + Taker.All() + ')', 'What the row has loaded');
    end;

    [Test]
    procedure Validate_TriggerReadsNothing()
    var
        Row: Record "BVRA Row";
        Taker: Codeunit "BVRA Taker";
    begin
        Start();
        Row.SetLoadFields(Txt);
        Row.Get(1);
        Row.Validate(Silent, 1);
        Taker.Look(Row);
        Assert.AreEqual('row(ld=T ld=T )', 'row(' + Taker.All() + ')', 'What the row has loaded');
    end;

    [Test]
    procedure Validate_TriggerHandsOnByValue()
    var
        Row: Record "BVRA Row";
        Taker: Codeunit "BVRA Taker";
    begin
        Start();
        Row.SetLoadFields(Txt);
        Row.Get(1);
        Row.Validate(Handed, 1);
        Taker.Look(Row);
        Assert.AreEqual('row(ld=T ld=T )', 'row(' + Taker.All() + ')', 'What the row has loaded');
    end;

    [Test]
    procedure Assign_ThenRead_NextGet()
    var
        Row: Record "BVRA Row";
        Taker: Codeunit "BVRA Taker";
    begin
        Start();
        Row.SetLoadFields(Txt);
        Row.Get(1);
        Row.Plain := 5;
        if Row.Plain = 5 then;
        Row.Get(2);
        Taker.Look(Row);
        Assert.AreEqual('row(ld=T  plain=No)', 'row(' + Taker.All() + ' plain=' + Format(Row.AreFieldsLoaded(Plain)) + ')', 'What the row has loaded');
    end;

    local procedure Start()
    var
        Row: Record "BVRA Row";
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
}
