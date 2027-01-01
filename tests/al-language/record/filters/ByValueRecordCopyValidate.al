// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods/devenv-passing-parameters
// Scope: in-scope
// BC versions: 27, 28, 29
// local object: each object is under test (the record is handed on by value from an OnValidate)
// Fixtures used: none; table and codeunit 79747, codeunit 79748
// What this measures: the loaded fields, the current row and the FlowField that a callee reads when an OnValidate hands its
// record on by value, with SetLoadFields, SetAutoCalcFields or a filter set before the Validate.

table 79747 "BVRV Row"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Txt; Text[30]) { }
        field(3; Qty; Integer) { }
        field(4; Note; Text[30]) { }
        field(5; Total; Integer) { FieldClass = FlowField; CalcFormula = sum("BVRV Row".Qty where(Id = field(Id))); }
        field(6; Route; Integer)
        {
            trigger OnValidate()
            var
                Taker: Codeunit "BVRV Taker";
            begin
                if Route = 1 then
                    Taker.Take(Rec)
                else
                    TakeHere(Rec);
            end;
        }
    }
    keys { key(PK; Id) { Clustered = true; } }

    procedure TakeHere(R: Record "BVRV Row")
    var
        Taker: Codeunit "BVRV Taker";
    begin
        Taker.Look(R);
    end;
}

codeunit 79747 "BVRV Taker"
{
    SingleInstance = true;

    var
        Seen: Text;

    procedure Take(R: Record "BVRV Row")
    begin
        Look(R);
    end;

    /// The loaded fields of the copy, then those and the FlowField after a Get of a row the caller did not read.
    procedure Look(var R: Record "BVRV Row")
    begin
        Seen := 'ld=' + Loaded(R) + ' id=' + Format(R.Id);
        if R.Get(3) then
            Seen += ' get:' + Loaded(R) + ' tot=' + Format(R.Total);
    end;

    procedure All(): Text
    begin
        exit(Seen);
    end;

    local procedure Loaded(var R: Record "BVRV Row") T: Text
    begin
        if R.AreFieldsLoaded(Txt) then
            T += 'T';
        if R.AreFieldsLoaded(Qty) then
            T += 'Q';
        if R.AreFieldsLoaded(Note) then
            T += 'N';
    end;
}

codeunit 79748 "BVRV Validate Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure Validate_Temp_Load_Codeunit()
    var
        Row: Record "BVRV Row" temporary;
        Taker: Codeunit "BVRV Taker";
    begin
        Start();
        Fill(Row);
        Row.SetLoadFields(Txt);
        Row.Get(1);
        Row.Validate(Route, 1);
        Check('ld=TQN id=1 get:TQN tot=0', Taker.All());
    end;

    [Test]
    procedure Validate_Temp_Load_OwnProc()
    var
        Row: Record "BVRV Row" temporary;
        Taker: Codeunit "BVRV Taker";
    begin
        Start();
        Fill(Row);
        Row.SetLoadFields(Txt);
        Row.Get(1);
        Row.Validate(Route, 2);
        Check('ld=TQN id=1 get:TQN tot=0', Taker.All());
    end;

    [Test]
    procedure Validate_Temp_AutoCalc_Codeunit()
    var
        Row: Record "BVRV Row" temporary;
        Taker: Codeunit "BVRV Taker";
    begin
        Start();
        Fill(Row);
        Row.SetAutoCalcFields(Total);
        Row.Get(1);
        Row.Validate(Route, 1);
        Check('ld=TQN id=1 get:TQN tot=0', Taker.All());
    end;

    [Test]
    procedure Validate_Temp_AutoCalc_OwnProc()
    var
        Row: Record "BVRV Row" temporary;
        Taker: Codeunit "BVRV Taker";
    begin
        Start();
        Fill(Row);
        Row.SetAutoCalcFields(Total);
        Row.Get(1);
        Row.Validate(Route, 2);
        Check('ld=TQN id=1 get:TQN tot=0', Taker.All());
    end;

    [Test]
    procedure Validate_Temp_LoadFiltered_Codeunit()
    var
        Row: Record "BVRV Row" temporary;
        Taker: Codeunit "BVRV Taker";
    begin
        Start();
        Fill(Row);
        Row.SetLoadFields(Txt);
        Row.SetRange(Id, 1, 2);
        Row.Get(1);
        Row.Validate(Route, 1);
        Check('ld=TQN id=1 get:TQN tot=0', Taker.All());
    end;

    [Test]
    procedure Validate_Temp_LoadFiltered_OwnProc()
    var
        Row: Record "BVRV Row" temporary;
        Taker: Codeunit "BVRV Taker";
    begin
        Start();
        Fill(Row);
        Row.SetLoadFields(Txt);
        Row.SetRange(Id, 1, 2);
        Row.Get(1);
        Row.Validate(Route, 2);
        Check('ld=TQN id=1 get:TQN tot=0', Taker.All());
    end;

    [Test]
    procedure Validate_Stored_Load_Codeunit()
    var
        Row: Record "BVRV Row";
        Taker: Codeunit "BVRV Taker";
    begin
        Start();
        Row.SetLoadFields(Txt);
        Row.Get(1);
        Row.Validate(Route, 1);
        Check('ld=T id=1 get:TQN tot=0', Taker.All());
    end;

    [Test]
    procedure Validate_Stored_Load_OwnProc()
    var
        Row: Record "BVRV Row";
        Taker: Codeunit "BVRV Taker";
    begin
        Start();
        Row.SetLoadFields(Txt);
        Row.Get(1);
        Row.Validate(Route, 2);
        Check('ld=T id=1 get:TQN tot=0', Taker.All());
    end;

    [Test]
    procedure Validate_Stored_AutoCalc_Codeunit()
    var
        Row: Record "BVRV Row";
        Taker: Codeunit "BVRV Taker";
    begin
        Start();
        Row.SetAutoCalcFields(Total);
        Row.Get(1);
        Row.Validate(Route, 1);
        Check('ld=TQN id=1 get:TQN tot=0', Taker.All());
    end;

    [Test]
    procedure Validate_Stored_AutoCalc_OwnProc()
    var
        Row: Record "BVRV Row";
        Taker: Codeunit "BVRV Taker";
    begin
        Start();
        Row.SetAutoCalcFields(Total);
        Row.Get(1);
        Row.Validate(Route, 2);
        Check('ld=TQN id=1 get:TQN tot=0', Taker.All());
    end;

    [Test]
    procedure Validate_Stored_LoadFiltered_Codeunit()
    var
        Row: Record "BVRV Row";
        Taker: Codeunit "BVRV Taker";
    begin
        Start();
        Row.SetLoadFields(Txt);
        Row.SetRange(Id, 1, 2);
        Row.Get(1);
        Row.Validate(Route, 1);
        Check('ld=T id=1 get:TQN tot=0', Taker.All());
    end;

    [Test]
    procedure Validate_Stored_LoadFiltered_OwnProc()
    var
        Row: Record "BVRV Row";
        Taker: Codeunit "BVRV Taker";
    begin
        Start();
        Row.SetLoadFields(Txt);
        Row.SetRange(Id, 1, 2);
        Row.Get(1);
        Row.Validate(Route, 2);
        Check('ld=T id=1 get:TQN tot=0', Taker.All());
    end;

    local procedure Check(Expected: Text; Got: Text)
    begin
        Assert.AreEqual(Expected, Got, 'What the callee read');
    end;

    local procedure Start()
    var
        Row: Record "BVRV Row";
    begin
        Row.DeleteAll();
        Fill(Row);
        SelectLatestVersion();
    end;

    local procedure Fill(var Row: Record "BVRV Row")
    var
        I: Integer;
    begin
        for I := 1 to 3 do begin
            Row.Id := I;
            Row.Txt := 'row' + Format(I);
            Row.Qty := 10 * I;
            Row.Note := 'note' + Format(I);
            Row.Insert();
        end;
    end;
}
