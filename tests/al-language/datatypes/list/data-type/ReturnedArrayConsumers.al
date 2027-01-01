// What the caller does with an element of a returned array, for an array returned as `exit(Global)` (a live array) and as a
// named result filled element by element from the global. A record element is the record variable of the array, a JsonObject
// and a codeunit element are references.
table 86014 "COL RetArr Cons Row"
{
    fields
    {
        field(1; Code; Code[10]) { }
        field(2; Name; Text[30])
        {
            trigger OnValidate()
            begin
                Touched += 1;
            end;
        }
        field(3; Touched; Integer) { }
    }
    keys
    {
        key(PK; Code) { Clustered = true; }
    }

    procedure SetName(NewName: Text[30])
    begin
        Name := NewName;
    end;
}

codeunit 86015 "COL RetArr Cons Box"
{
    var
        Val: Text;

    procedure SetVal(NewVal: Text)
    begin
        Val := NewVal;
    end;

    procedure GetVal(): Text
    begin
        exit(Val);
    end;
}

codeunit 86016 "COL RetArr Cons Provider"
{
    var
        Recs: array[2] of Record "COL RetArr Cons Row" temporary;
        Cube: array[2, 2, 2] of Record "COL RetArr Cons Row" temporary;
        Grid: array[2, 2] of Record "COL RetArr Cons Row" temporary;
        Jsons: array[2] of JsonObject;
        Boxes: array[2] of Codeunit "COL RetArr Cons Box";
        Log: Text;

    procedure Seed()
    begin
        Fill(Recs[1], 'G1', 'a');
        Fill(Recs[2], 'G2', 'b');
        Fill(Grid[1, 2], 'G12', 'c');
        Fill(Cube[2, 1, 2], 'G212', 'd');
        Jsons[2].Add('k', 'b');
        Boxes[2].SetVal('b');
        Log := '';
    end;

    local procedure Fill(var Row: Record "COL RetArr Cons Row" temporary; NewCode: Code[10]; NewName: Text[30])
    begin
        Row.Code := NewCode;
        Row.Name := NewName;
        Row.Insert();
    end;

    procedure LiveRecs(): array[2] of Record "COL RetArr Cons Row" temporary
    begin
        exit(Recs);
    end;

    procedure NamedRecs() Result: array[2] of Record "COL RetArr Cons Row" temporary
    var
        I: Integer;
    begin
        for I := 1 to 2 do
            Result[I] := Recs[I];
    end;

    procedure LiveGrid(): array[2, 2] of Record "COL RetArr Cons Row" temporary
    begin
        exit(Grid);
    end;

    procedure LiveCube(): array[2, 2, 2] of Record "COL RetArr Cons Row" temporary
    begin
        exit(Cube);
    end;

    procedure LiveJsons(): array[2] of JsonObject
    begin
        exit(Jsons);
    end;

    procedure LiveBoxes(): array[2] of Codeunit "COL RetArr Cons Box"
    begin
        exit(Boxes);
    end;

    procedure First(): Integer
    begin
        Log += 'first;';
        exit(1);
    end;

    procedure Second(): Integer
    begin
        Log += 'second;';
        exit(2);
    end;

    procedure RecState(): Text
    begin
        exit(Recs[2].Name + '|' + Format(Recs[2].Touched) + '|' + Recs[2].GetFilters());
    end;

    procedure RecCount(): Integer
    var
        Copied: Record "COL RetArr Cons Row" temporary;
    begin
        Copied.Copy(Recs[2], true);
        Copied.Reset();
        exit(Copied.Count());
    end;

    procedure GridState(): Text
    begin
        exit(Log + Grid[1, 2].Name);
    end;

    procedure CubeState(): Text
    begin
        exit(Cube[2, 1, 2].Name);
    end;

    procedure JsonState(): Text
    var
        Result: Text;
    begin
        Jsons[2].WriteTo(Result);
        exit(Result);
    end;

    procedure BoxState(): Text
    begin
        exit(Boxes[2].GetVal());
    end;
}

codeunit 86017 "COL RetArr Cons Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure Live_TableProcedureWritesTheGlobal()
    var
        P: Codeunit "COL RetArr Cons Provider";
    begin
        P.Seed();
        P.LiveRecs()[2].SetName('proc');
        Assert.AreEqual('proc|0|', P.RecState(), 'global element');
    end;

    [Test]
    procedure Live_ValidateWritesTheGlobal()
    var
        P: Codeunit "COL RetArr Cons Provider";
    begin
        P.Seed();
        P.LiveRecs()[2].Validate(Name, 'val');
        Assert.AreEqual('val|1|', P.RecState(), 'global element');
    end;

    [Test]
    procedure Live_SetRangeStaysOnTheGlobal()
    var
        P: Codeunit "COL RetArr Cons Provider";
    begin
        P.Seed();
        P.LiveRecs()[2].SetRange(Code, 'ZZ');
        Assert.AreEqual('b|0|Code: ZZ', P.RecState(), 'global element');
    end;

    [Test]
    procedure Live_DeleteRemovesOneTemporaryRow()
    var
        P: Codeunit "COL RetArr Cons Provider";
    begin
        P.Seed();
        P.LiveRecs()[2].Delete();
        Assert.AreEqual(1, P.RecCount(), 'rows of the temporary table the array shares');
    end;

    [Test]
    procedure Named_TableProcedureLeavesTheGlobal()
    var
        P: Codeunit "COL RetArr Cons Provider";
    begin
        P.Seed();
        P.NamedRecs()[2].SetName('proc');
        Assert.AreEqual('b|0|', P.RecState(), 'global element');
    end;

    [Test]
    procedure Live_ByValueArgumentLeavesTheGlobal()
    var
        P: Codeunit "COL RetArr Cons Provider";
    begin
        P.Seed();
        Rename(P.LiveRecs()[2]);
        Assert.AreEqual('b|0|', P.RecState(), 'global element');
    end;

    local procedure Rename(Row: Record "COL RetArr Cons Row" temporary)
    begin
        Row.Name := 'byval';
    end;

    [Test]
    procedure Live_JsonAddWritesTheGlobal()
    var
        P: Codeunit "COL RetArr Cons Provider";
    begin
        P.Seed();
        P.LiveJsons()[2].Add('new', 1);
        Assert.AreEqual('{"k":"b","new":1}', P.JsonState(), 'global element');
    end;

    [Test]
    procedure Live_CodeunitMethodWritesTheGlobal()
    var
        P: Codeunit "COL RetArr Cons Provider";
    begin
        P.Seed();
        P.LiveBoxes()[2].SetVal('mut');
        Assert.AreEqual('mut', P.BoxState(), 'global element');
    end;

    [Test]
    procedure Live_TwoIndexCallsRunInOrder()
    var
        P: Codeunit "COL RetArr Cons Provider";
    begin
        P.Seed();
        P.LiveGrid()[P.First(), P.Second()].SetName('dim');
        Assert.AreEqual('first;second;dim', P.GridState(), 'order and element');
    end;

    [Test]
    procedure Live_ThreeDimensionsWriteTheGlobal()
    var
        P: Codeunit "COL RetArr Cons Provider";
    begin
        P.Seed();
        P.LiveCube()[2, 1, 2].SetName('dim');
        Assert.AreEqual('dim', P.CubeState(), 'global element');
    end;
}
