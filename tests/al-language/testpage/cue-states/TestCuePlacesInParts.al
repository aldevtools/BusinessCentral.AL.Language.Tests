// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/
//   dev-itpro/developer/methods-auto/testfield/testfield-value-method (and AsInteger, AsDecimal, AsBoolean, AsDate, AsTime, AssertEquals)
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Assert; BC versions: 27.5+
//
// Area: the same answers in a CardPart and a ListPart that each of six page kinds shows.
// Result: a part answers as the page does alone, and a part without a row on a host with one holds 0.
// local object: the host page kinds are what is under test
page 70113 "TP Cue In Card Host"
{
    PageType = Card;
    SourceTable = "TP Cue Place Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            part(Cards; "TP Cue In CardPart") { SubPageLink = "No." = field("Part No."); }
            part(Lines; "TP Cue In ListPart") { SubPageLink = "No." = field("Part No."); }
        }
    }
}

page 70114 "TP Cue In Document Host"
{
    PageType = Document;
    SourceTable = "TP Cue Place Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            part(Cards; "TP Cue In CardPart") { SubPageLink = "No." = field("Part No."); }
            part(Lines; "TP Cue In ListPart") { SubPageLink = "No." = field("Part No."); }
        }
    }
}

page 70115 "TP Cue In List Host"
{
    PageType = List;
    SourceTable = "TP Cue Place Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            part(Cards; "TP Cue In CardPart") { SubPageLink = "No." = field("Part No."); }
            part(Lines; "TP Cue In ListPart") { SubPageLink = "No." = field("Part No."); }
        }
    }
}

page 70116 "TP Cue In ListPlus Host"
{
    PageType = ListPlus;
    SourceTable = "TP Cue Place Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            part(Cards; "TP Cue In CardPart") { SubPageLink = "No." = field("Part No."); }
            part(Lines; "TP Cue In ListPart") { SubPageLink = "No." = field("Part No."); }
        }
    }
}

page 70117 "TP Cue In Worksheet Host"
{
    PageType = Worksheet;
    SourceTable = "TP Cue Place Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            part(Cards; "TP Cue In CardPart") { SubPageLink = "No." = field("Part No."); }
            part(Lines; "TP Cue In ListPart") { SubPageLink = "No." = field("Part No."); }
        }
    }
}

page 70118 "TP Cue In NavigatePage Host"
{
    PageType = NavigatePage;
    SourceTable = "TP Cue Place Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            part(Cards; "TP Cue In CardPart") { SubPageLink = "No." = field("Part No."); }
            part(Lines; "TP Cue In ListPart") { SubPageLink = "No." = field("Part No."); }
        }
    }
}

codeunit 70153 "TP Cue Place Part Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        CuePlaceValues: Codeunit "TP Cue Place Values";

    local procedure Initialize()
    var
        Row: Record "TP Cue Place Row";
    begin
        Row.DeleteAll();
    end;

    local procedure Store(Number: Integer; PartNo: Code[20])
    var
        Row: Record "TP Cue Place Row";
    begin
        Row."No." := 'R1';
        Row."Part No." := PartNo;
        Row.TextValue := 'Alpha';
        Row.CodeValue := 'BETA';
        Row.IntValue := Number;
        Row.OptValue := Number;
        Row.EnumValue := Enum::"TP Cue Place Kind".FromInteger(Number);
        Row.DecValue := 1.5;
        Row.BoolValue := true;
        Row.DateValue := 20260131D;
        Row.BigValue := 77;
        Row.TimeValue := 101500T;
        Row.DateTimeValue := CreateDateTime(20260131D, 101500T);
        Row.GuidValue := '{11111111-2222-3333-4444-555555555555}';
        Row.DurValue := 60000;
        Row.IntBlank := Number;
        Row.Insert();
    end;

    // A CardPart that a Card shows, a plain cuegroup, a stored row.
    [Test]
    procedure CardPartOfCard_Plain_StoredRow()
    var
        Pg: TestPage "TP Cue In Card Host";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        CheckCardPartOfCard(Pg, 'P', HeldStoredRow());
        Pg.Close();
    end;

    // A CardPart that a Card shows, a wide cuegroup, a stored row.
    [Test]
    procedure CardPartOfCard_Wide_StoredRow()
    var
        Pg: TestPage "TP Cue In Card Host";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        CheckCardPartOfCard(Pg, 'W', HeldStoredRow());
        Pg.Close();
    end;

    // A CardPart that a Card shows, a plain cuegroup, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure CardPartOfCard_Plain_LongNumber()
    var
        Pg: TestPage "TP Cue In Card Host";
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        CheckCardPartOfCard(Pg, 'P', HeldLongNumber());
        Pg.Close();
    end;

    // A CardPart that a Card shows, a wide cuegroup, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure CardPartOfCard_Wide_LongNumber()
    var
        Pg: TestPage "TP Cue In Card Host";
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        CheckCardPartOfCard(Pg, 'W', HeldLongNumber());
        Pg.Close();
    end;

    // A CardPart that a Card shows, a plain cuegroup, an empty table.
    [Test]
    procedure CardPartOfCard_Plain_NoRow()
    var
        Pg: TestPage "TP Cue In Card Host";
    begin
        Initialize();
        Pg.OpenView();
        CheckCardPartOfCard(Pg, 'P', HeldNoRow());
        Pg.Close();
    end;

    // A CardPart that a Card shows, a wide cuegroup, an empty table.
    [Test]
    procedure CardPartOfCard_Wide_NoRow()
    var
        Pg: TestPage "TP Cue In Card Host";
    begin
        Initialize();
        Pg.OpenView();
        CheckCardPartOfCard(Pg, 'W', HeldNoRow());
        Pg.Close();
    end;

    // A CardPart that a Card shows, a plain cuegroup, a host with a row and a part without one.
    [Test]
    procedure CardPartOfCard_Plain_PartWithoutRow()
    var
        Pg: TestPage "TP Cue In Card Host";
    begin
        Initialize();
        Store(1, 'X');
        Pg.OpenView();
        CheckCardPartOfCard(Pg, 'P', HeldNoRow());
        Pg.Close();
    end;

    // A CardPart that a Card shows, a wide cuegroup, a host with a row and a part without one.
    [Test]
    procedure CardPartOfCard_Wide_PartWithoutRow()
    var
        Pg: TestPage "TP Cue In Card Host";
    begin
        Initialize();
        Store(1, 'X');
        Pg.OpenView();
        CheckCardPartOfCard(Pg, 'W', HeldNoRow());
        Pg.Close();
    end;

    // A CardPart that a Card shows, controls by name instead of by id, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure CardPartOfCard_ByName()
    var
        Pg: TestPage "TP Cue In Card Host";
        All, Shown: Text;
        Call: Integer;
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        for Call := 1 to 16 do begin
            Shown := 'equal';
            ClearLastError();
            if not TryCardPartOfCardByName(Pg, Call, Shown) then
                Shown := GetLastErrorText();
            All += Shown + ' | ';
        end;
        Pg.Close();
        Assert.AreEqual(
            '0 | ' +
            '0 | ' +
            'AssertEquals for Field: PFieldText Expected = ''Alpha'', Actual = ''0'' | ' +
            '999+ | ' +
            '1000 | ' +
            'equal | ' +
            'AssertEquals for Field: PFieldInt Expected = ''1000'', Actual = ''999+'' | ' +
            'Invalid Conversion. Source: Int32, Destination: NavBoolean. | ' +
            ' | ' +
            'equal | ' +
            'equal | ' +
            '1.50 | ' +
            '0 | ' +
            '999+ | ' +
            'AssertEquals for Field: WFieldInt Expected = ''1000'', Actual = ''999+'' | ' +
            '0 | ',
            All, 'Reads by name');
    end;

    [TryFunction]
    local procedure TryCardPartOfCardByName(var Pg: TestPage "TP Cue In Card Host"; Call: Integer; var Shown: Text)
    begin
        case Call of
            1:
                Shown := Pg.Cards.PFieldText.Value();
            2:
                Shown := Format(Pg.Cards.PFieldText.AsInteger(), 0, 9);
            3:
                Pg.Cards.PFieldText.AssertEquals('Alpha');
            4:
                Shown := Pg.Cards.PFieldInt.Value();
            5:
                Shown := Format(Pg.Cards.PFieldInt.AsInteger(), 0, 9);
            6:
                Pg.Cards.PFieldInt.AssertEquals('999+');
            7:
                Pg.Cards.PFieldInt.AssertEquals(1000);
            8:
                Shown := Format(Pg.Cards.PFieldBool.AsBoolean(), 0, 9);
            9:
                Shown := Format(Pg.Cards.PFieldDate.AsDate(), 0, 9);
            10:
                Pg.Cards.PFieldEnum.AssertEquals('999+');
            11:
                Pg.Cards.PVariableText.AssertEquals('0');
            12:
                Shown := Pg.Cards.PHideValueDec.Value();
            13:
                Shown := Pg.Cards.WFieldText.Value();
            14:
                Shown := Pg.Cards.WFieldInt.Value();
            15:
                Pg.Cards.WFieldInt.AssertEquals('1000');
            16:
                Shown := Format(Pg.Cards.WVariableText.AsInteger(), 0, 9);
        end;
    end;

    // A ListPart that a Card shows, a plain cuegroup, a stored row.
    [Test]
    procedure ListPartOfCard_Plain_StoredRow()
    var
        Pg: TestPage "TP Cue In Card Host";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        CheckListPartOfCard(Pg, 'P', HeldStoredRow());
        Pg.Close();
    end;

    // A ListPart that a Card shows, a wide cuegroup, a stored row.
    [Test]
    procedure ListPartOfCard_Wide_StoredRow()
    var
        Pg: TestPage "TP Cue In Card Host";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        CheckListPartOfCard(Pg, 'W', HeldStoredRow());
        Pg.Close();
    end;

    // A ListPart that a Card shows, a plain cuegroup, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure ListPartOfCard_Plain_LongNumber()
    var
        Pg: TestPage "TP Cue In Card Host";
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        CheckListPartOfCard(Pg, 'P', HeldLongNumber());
        Pg.Close();
    end;

    // A ListPart that a Card shows, a wide cuegroup, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure ListPartOfCard_Wide_LongNumber()
    var
        Pg: TestPage "TP Cue In Card Host";
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        CheckListPartOfCard(Pg, 'W', HeldLongNumber());
        Pg.Close();
    end;

    // A ListPart that a Card shows, a plain cuegroup, an empty table.
    [Test]
    procedure ListPartOfCard_Plain_NoRow()
    var
        Pg: TestPage "TP Cue In Card Host";
    begin
        Initialize();
        Pg.OpenView();
        CheckListPartOfCard(Pg, 'P', HeldNoRow());
        Pg.Close();
    end;

    // A ListPart that a Card shows, a wide cuegroup, an empty table.
    [Test]
    procedure ListPartOfCard_Wide_NoRow()
    var
        Pg: TestPage "TP Cue In Card Host";
    begin
        Initialize();
        Pg.OpenView();
        CheckListPartOfCard(Pg, 'W', HeldNoRow());
        Pg.Close();
    end;

    // A ListPart that a Card shows, a plain cuegroup, a host with a row and a part without one.
    [Test]
    procedure ListPartOfCard_Plain_PartWithoutRow()
    var
        Pg: TestPage "TP Cue In Card Host";
    begin
        Initialize();
        Store(1, 'X');
        Pg.OpenView();
        CheckListPartOfCard(Pg, 'P', HeldNoRow());
        Pg.Close();
    end;

    // A ListPart that a Card shows, a wide cuegroup, a host with a row and a part without one.
    [Test]
    procedure ListPartOfCard_Wide_PartWithoutRow()
    var
        Pg: TestPage "TP Cue In Card Host";
    begin
        Initialize();
        Store(1, 'X');
        Pg.OpenView();
        CheckListPartOfCard(Pg, 'W', HeldNoRow());
        Pg.Close();
    end;

    // A ListPart that a Card shows, controls by name instead of by id, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure ListPartOfCard_ByName()
    var
        Pg: TestPage "TP Cue In Card Host";
        All, Shown: Text;
        Call: Integer;
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        for Call := 1 to 16 do begin
            Shown := 'equal';
            ClearLastError();
            if not TryListPartOfCardByName(Pg, Call, Shown) then
                Shown := GetLastErrorText();
            All += Shown + ' | ';
        end;
        Pg.Close();
        Assert.AreEqual(
            '0 | ' +
            '0 | ' +
            'AssertEquals for Field: PFieldText Expected = ''Alpha'', Actual = ''0'' | ' +
            '999+ | ' +
            '1000 | ' +
            'equal | ' +
            'AssertEquals for Field: PFieldInt Expected = ''1000'', Actual = ''999+'' | ' +
            'Invalid Conversion. Source: Int32, Destination: NavBoolean. | ' +
            ' | ' +
            'equal | ' +
            'equal | ' +
            '1.50 | ' +
            '0 | ' +
            '999+ | ' +
            'AssertEquals for Field: WFieldInt Expected = ''1000'', Actual = ''999+'' | ' +
            '0 | ',
            All, 'Reads by name');
    end;

    [TryFunction]
    local procedure TryListPartOfCardByName(var Pg: TestPage "TP Cue In Card Host"; Call: Integer; var Shown: Text)
    begin
        case Call of
            1:
                Shown := Pg.Lines.PFieldText.Value();
            2:
                Shown := Format(Pg.Lines.PFieldText.AsInteger(), 0, 9);
            3:
                Pg.Lines.PFieldText.AssertEquals('Alpha');
            4:
                Shown := Pg.Lines.PFieldInt.Value();
            5:
                Shown := Format(Pg.Lines.PFieldInt.AsInteger(), 0, 9);
            6:
                Pg.Lines.PFieldInt.AssertEquals('999+');
            7:
                Pg.Lines.PFieldInt.AssertEquals(1000);
            8:
                Shown := Format(Pg.Lines.PFieldBool.AsBoolean(), 0, 9);
            9:
                Shown := Format(Pg.Lines.PFieldDate.AsDate(), 0, 9);
            10:
                Pg.Lines.PFieldEnum.AssertEquals('999+');
            11:
                Pg.Lines.PVariableText.AssertEquals('0');
            12:
                Shown := Pg.Lines.PHideValueDec.Value();
            13:
                Shown := Pg.Lines.WFieldText.Value();
            14:
                Shown := Pg.Lines.WFieldInt.Value();
            15:
                Pg.Lines.WFieldInt.AssertEquals('1000');
            16:
                Shown := Format(Pg.Lines.WVariableText.AsInteger(), 0, 9);
        end;
    end;

    // A CardPart that a Document shows, a plain cuegroup, a stored row.
    [Test]
    procedure CardPartOfDocument_Plain_StoredRow()
    var
        Pg: TestPage "TP Cue In Document Host";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        CheckCardPartOfDocument(Pg, 'P', HeldStoredRow());
        Pg.Close();
    end;

    // A CardPart that a Document shows, a wide cuegroup, a stored row.
    [Test]
    procedure CardPartOfDocument_Wide_StoredRow()
    var
        Pg: TestPage "TP Cue In Document Host";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        CheckCardPartOfDocument(Pg, 'W', HeldStoredRow());
        Pg.Close();
    end;

    // A CardPart that a Document shows, a plain cuegroup, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure CardPartOfDocument_Plain_LongNumber()
    var
        Pg: TestPage "TP Cue In Document Host";
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        CheckCardPartOfDocument(Pg, 'P', HeldLongNumber());
        Pg.Close();
    end;

    // A CardPart that a Document shows, a wide cuegroup, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure CardPartOfDocument_Wide_LongNumber()
    var
        Pg: TestPage "TP Cue In Document Host";
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        CheckCardPartOfDocument(Pg, 'W', HeldLongNumber());
        Pg.Close();
    end;

    // A CardPart that a Document shows, a plain cuegroup, an empty table.
    [Test]
    procedure CardPartOfDocument_Plain_NoRow()
    var
        Pg: TestPage "TP Cue In Document Host";
    begin
        Initialize();
        Pg.OpenView();
        CheckCardPartOfDocument(Pg, 'P', HeldNoRow());
        Pg.Close();
    end;

    // A CardPart that a Document shows, a wide cuegroup, an empty table.
    [Test]
    procedure CardPartOfDocument_Wide_NoRow()
    var
        Pg: TestPage "TP Cue In Document Host";
    begin
        Initialize();
        Pg.OpenView();
        CheckCardPartOfDocument(Pg, 'W', HeldNoRow());
        Pg.Close();
    end;

    // A CardPart that a Document shows, a plain cuegroup, a host with a row and a part without one.
    [Test]
    procedure CardPartOfDocument_Plain_PartWithoutRow()
    var
        Pg: TestPage "TP Cue In Document Host";
    begin
        Initialize();
        Store(1, 'X');
        Pg.OpenView();
        CheckCardPartOfDocument(Pg, 'P', HeldNoRow());
        Pg.Close();
    end;

    // A CardPart that a Document shows, a wide cuegroup, a host with a row and a part without one.
    [Test]
    procedure CardPartOfDocument_Wide_PartWithoutRow()
    var
        Pg: TestPage "TP Cue In Document Host";
    begin
        Initialize();
        Store(1, 'X');
        Pg.OpenView();
        CheckCardPartOfDocument(Pg, 'W', HeldNoRow());
        Pg.Close();
    end;

    // A CardPart that a Document shows, controls by name instead of by id, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure CardPartOfDocument_ByName()
    var
        Pg: TestPage "TP Cue In Document Host";
        All, Shown: Text;
        Call: Integer;
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        for Call := 1 to 16 do begin
            Shown := 'equal';
            ClearLastError();
            if not TryCardPartOfDocumentByName(Pg, Call, Shown) then
                Shown := GetLastErrorText();
            All += Shown + ' | ';
        end;
        Pg.Close();
        Assert.AreEqual(
            '0 | ' +
            '0 | ' +
            'AssertEquals for Field: PFieldText Expected = ''Alpha'', Actual = ''0'' | ' +
            '999+ | ' +
            '1000 | ' +
            'equal | ' +
            'AssertEquals for Field: PFieldInt Expected = ''1000'', Actual = ''999+'' | ' +
            'Invalid Conversion. Source: Int32, Destination: NavBoolean. | ' +
            ' | ' +
            'equal | ' +
            'equal | ' +
            '1.50 | ' +
            '0 | ' +
            '999+ | ' +
            'AssertEquals for Field: WFieldInt Expected = ''1000'', Actual = ''999+'' | ' +
            '0 | ',
            All, 'Reads by name');
    end;

    [TryFunction]
    local procedure TryCardPartOfDocumentByName(var Pg: TestPage "TP Cue In Document Host"; Call: Integer; var Shown: Text)
    begin
        case Call of
            1:
                Shown := Pg.Cards.PFieldText.Value();
            2:
                Shown := Format(Pg.Cards.PFieldText.AsInteger(), 0, 9);
            3:
                Pg.Cards.PFieldText.AssertEquals('Alpha');
            4:
                Shown := Pg.Cards.PFieldInt.Value();
            5:
                Shown := Format(Pg.Cards.PFieldInt.AsInteger(), 0, 9);
            6:
                Pg.Cards.PFieldInt.AssertEquals('999+');
            7:
                Pg.Cards.PFieldInt.AssertEquals(1000);
            8:
                Shown := Format(Pg.Cards.PFieldBool.AsBoolean(), 0, 9);
            9:
                Shown := Format(Pg.Cards.PFieldDate.AsDate(), 0, 9);
            10:
                Pg.Cards.PFieldEnum.AssertEquals('999+');
            11:
                Pg.Cards.PVariableText.AssertEquals('0');
            12:
                Shown := Pg.Cards.PHideValueDec.Value();
            13:
                Shown := Pg.Cards.WFieldText.Value();
            14:
                Shown := Pg.Cards.WFieldInt.Value();
            15:
                Pg.Cards.WFieldInt.AssertEquals('1000');
            16:
                Shown := Format(Pg.Cards.WVariableText.AsInteger(), 0, 9);
        end;
    end;

    // A ListPart that a Document shows, a plain cuegroup, a stored row.
    [Test]
    procedure ListPartOfDocument_Plain_StoredRow()
    var
        Pg: TestPage "TP Cue In Document Host";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        CheckListPartOfDocument(Pg, 'P', HeldStoredRow());
        Pg.Close();
    end;

    // A ListPart that a Document shows, a wide cuegroup, a stored row.
    [Test]
    procedure ListPartOfDocument_Wide_StoredRow()
    var
        Pg: TestPage "TP Cue In Document Host";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        CheckListPartOfDocument(Pg, 'W', HeldStoredRow());
        Pg.Close();
    end;

    // A ListPart that a Document shows, a plain cuegroup, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure ListPartOfDocument_Plain_LongNumber()
    var
        Pg: TestPage "TP Cue In Document Host";
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        CheckListPartOfDocument(Pg, 'P', HeldLongNumber());
        Pg.Close();
    end;

    // A ListPart that a Document shows, a wide cuegroup, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure ListPartOfDocument_Wide_LongNumber()
    var
        Pg: TestPage "TP Cue In Document Host";
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        CheckListPartOfDocument(Pg, 'W', HeldLongNumber());
        Pg.Close();
    end;

    // A ListPart that a Document shows, a plain cuegroup, an empty table.
    [Test]
    procedure ListPartOfDocument_Plain_NoRow()
    var
        Pg: TestPage "TP Cue In Document Host";
    begin
        Initialize();
        Pg.OpenView();
        CheckListPartOfDocument(Pg, 'P', HeldNoRow());
        Pg.Close();
    end;

    // A ListPart that a Document shows, a wide cuegroup, an empty table.
    [Test]
    procedure ListPartOfDocument_Wide_NoRow()
    var
        Pg: TestPage "TP Cue In Document Host";
    begin
        Initialize();
        Pg.OpenView();
        CheckListPartOfDocument(Pg, 'W', HeldNoRow());
        Pg.Close();
    end;

    // A ListPart that a Document shows, a plain cuegroup, a host with a row and a part without one.
    [Test]
    procedure ListPartOfDocument_Plain_PartWithoutRow()
    var
        Pg: TestPage "TP Cue In Document Host";
    begin
        Initialize();
        Store(1, 'X');
        Pg.OpenView();
        CheckListPartOfDocument(Pg, 'P', HeldNoRow());
        Pg.Close();
    end;

    // A ListPart that a Document shows, a wide cuegroup, a host with a row and a part without one.
    [Test]
    procedure ListPartOfDocument_Wide_PartWithoutRow()
    var
        Pg: TestPage "TP Cue In Document Host";
    begin
        Initialize();
        Store(1, 'X');
        Pg.OpenView();
        CheckListPartOfDocument(Pg, 'W', HeldNoRow());
        Pg.Close();
    end;

    // A ListPart that a Document shows, controls by name instead of by id, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure ListPartOfDocument_ByName()
    var
        Pg: TestPage "TP Cue In Document Host";
        All, Shown: Text;
        Call: Integer;
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        for Call := 1 to 16 do begin
            Shown := 'equal';
            ClearLastError();
            if not TryListPartOfDocumentByName(Pg, Call, Shown) then
                Shown := GetLastErrorText();
            All += Shown + ' | ';
        end;
        Pg.Close();
        Assert.AreEqual(
            '0 | ' +
            '0 | ' +
            'AssertEquals for Field: PFieldText Expected = ''Alpha'', Actual = ''0'' | ' +
            '999+ | ' +
            '1000 | ' +
            'equal | ' +
            'AssertEquals for Field: PFieldInt Expected = ''1000'', Actual = ''999+'' | ' +
            'Invalid Conversion. Source: Int32, Destination: NavBoolean. | ' +
            ' | ' +
            'equal | ' +
            'equal | ' +
            '1.50 | ' +
            '0 | ' +
            '999+ | ' +
            'AssertEquals for Field: WFieldInt Expected = ''1000'', Actual = ''999+'' | ' +
            '0 | ',
            All, 'Reads by name');
    end;

    [TryFunction]
    local procedure TryListPartOfDocumentByName(var Pg: TestPage "TP Cue In Document Host"; Call: Integer; var Shown: Text)
    begin
        case Call of
            1:
                Shown := Pg.Lines.PFieldText.Value();
            2:
                Shown := Format(Pg.Lines.PFieldText.AsInteger(), 0, 9);
            3:
                Pg.Lines.PFieldText.AssertEquals('Alpha');
            4:
                Shown := Pg.Lines.PFieldInt.Value();
            5:
                Shown := Format(Pg.Lines.PFieldInt.AsInteger(), 0, 9);
            6:
                Pg.Lines.PFieldInt.AssertEquals('999+');
            7:
                Pg.Lines.PFieldInt.AssertEquals(1000);
            8:
                Shown := Format(Pg.Lines.PFieldBool.AsBoolean(), 0, 9);
            9:
                Shown := Format(Pg.Lines.PFieldDate.AsDate(), 0, 9);
            10:
                Pg.Lines.PFieldEnum.AssertEquals('999+');
            11:
                Pg.Lines.PVariableText.AssertEquals('0');
            12:
                Shown := Pg.Lines.PHideValueDec.Value();
            13:
                Shown := Pg.Lines.WFieldText.Value();
            14:
                Shown := Pg.Lines.WFieldInt.Value();
            15:
                Pg.Lines.WFieldInt.AssertEquals('1000');
            16:
                Shown := Format(Pg.Lines.WVariableText.AsInteger(), 0, 9);
        end;
    end;

    // A CardPart that a List shows, a plain cuegroup, a stored row.
    [Test]
    procedure CardPartOfList_Plain_StoredRow()
    var
        Pg: TestPage "TP Cue In List Host";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        CheckCardPartOfList(Pg, 'P', HeldStoredRow());
        Pg.Close();
    end;

    // A CardPart that a List shows, a wide cuegroup, a stored row.
    [Test]
    procedure CardPartOfList_Wide_StoredRow()
    var
        Pg: TestPage "TP Cue In List Host";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        CheckCardPartOfList(Pg, 'W', HeldStoredRow());
        Pg.Close();
    end;

    // A CardPart that a List shows, a plain cuegroup, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure CardPartOfList_Plain_LongNumber()
    var
        Pg: TestPage "TP Cue In List Host";
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        CheckCardPartOfList(Pg, 'P', HeldLongNumber());
        Pg.Close();
    end;

    // A CardPart that a List shows, a wide cuegroup, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure CardPartOfList_Wide_LongNumber()
    var
        Pg: TestPage "TP Cue In List Host";
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        CheckCardPartOfList(Pg, 'W', HeldLongNumber());
        Pg.Close();
    end;

    // A CardPart that a List shows, a plain cuegroup, an empty table.
    [Test]
    procedure CardPartOfList_Plain_NoRow()
    var
        Pg: TestPage "TP Cue In List Host";
    begin
        Initialize();
        Pg.OpenView();
        CheckCardPartOfList(Pg, 'P', HeldNoRow());
        Pg.Close();
    end;

    // A CardPart that a List shows, a wide cuegroup, an empty table.
    [Test]
    procedure CardPartOfList_Wide_NoRow()
    var
        Pg: TestPage "TP Cue In List Host";
    begin
        Initialize();
        Pg.OpenView();
        CheckCardPartOfList(Pg, 'W', HeldNoRow());
        Pg.Close();
    end;

    // A CardPart that a List shows, a plain cuegroup, a host with a row and a part without one.
    [Test]
    procedure CardPartOfList_Plain_PartWithoutRow()
    var
        Pg: TestPage "TP Cue In List Host";
    begin
        Initialize();
        Store(1, 'X');
        Pg.OpenView();
        CheckCardPartOfList(Pg, 'P', HeldNoRow());
        Pg.Close();
    end;

    // A CardPart that a List shows, a wide cuegroup, a host with a row and a part without one.
    [Test]
    procedure CardPartOfList_Wide_PartWithoutRow()
    var
        Pg: TestPage "TP Cue In List Host";
    begin
        Initialize();
        Store(1, 'X');
        Pg.OpenView();
        CheckCardPartOfList(Pg, 'W', HeldNoRow());
        Pg.Close();
    end;

    // A CardPart that a List shows, controls by name instead of by id, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure CardPartOfList_ByName()
    var
        Pg: TestPage "TP Cue In List Host";
        All, Shown: Text;
        Call: Integer;
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        for Call := 1 to 16 do begin
            Shown := 'equal';
            ClearLastError();
            if not TryCardPartOfListByName(Pg, Call, Shown) then
                Shown := GetLastErrorText();
            All += Shown + ' | ';
        end;
        Pg.Close();
        Assert.AreEqual(
            '0 | ' +
            '0 | ' +
            'AssertEquals for Field: PFieldText Expected = ''Alpha'', Actual = ''0'' | ' +
            '999+ | ' +
            '1000 | ' +
            'equal | ' +
            'AssertEquals for Field: PFieldInt Expected = ''1000'', Actual = ''999+'' | ' +
            'Invalid Conversion. Source: Int32, Destination: NavBoolean. | ' +
            ' | ' +
            'equal | ' +
            'equal | ' +
            '1.50 | ' +
            '0 | ' +
            '999+ | ' +
            'AssertEquals for Field: WFieldInt Expected = ''1000'', Actual = ''999+'' | ' +
            '0 | ',
            All, 'Reads by name');
    end;

    [TryFunction]
    local procedure TryCardPartOfListByName(var Pg: TestPage "TP Cue In List Host"; Call: Integer; var Shown: Text)
    begin
        case Call of
            1:
                Shown := Pg.Cards.PFieldText.Value();
            2:
                Shown := Format(Pg.Cards.PFieldText.AsInteger(), 0, 9);
            3:
                Pg.Cards.PFieldText.AssertEquals('Alpha');
            4:
                Shown := Pg.Cards.PFieldInt.Value();
            5:
                Shown := Format(Pg.Cards.PFieldInt.AsInteger(), 0, 9);
            6:
                Pg.Cards.PFieldInt.AssertEquals('999+');
            7:
                Pg.Cards.PFieldInt.AssertEquals(1000);
            8:
                Shown := Format(Pg.Cards.PFieldBool.AsBoolean(), 0, 9);
            9:
                Shown := Format(Pg.Cards.PFieldDate.AsDate(), 0, 9);
            10:
                Pg.Cards.PFieldEnum.AssertEquals('999+');
            11:
                Pg.Cards.PVariableText.AssertEquals('0');
            12:
                Shown := Pg.Cards.PHideValueDec.Value();
            13:
                Shown := Pg.Cards.WFieldText.Value();
            14:
                Shown := Pg.Cards.WFieldInt.Value();
            15:
                Pg.Cards.WFieldInt.AssertEquals('1000');
            16:
                Shown := Format(Pg.Cards.WVariableText.AsInteger(), 0, 9);
        end;
    end;

    // A ListPart that a List shows, a plain cuegroup, a stored row.
    [Test]
    procedure ListPartOfList_Plain_StoredRow()
    var
        Pg: TestPage "TP Cue In List Host";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        CheckListPartOfList(Pg, 'P', HeldStoredRow());
        Pg.Close();
    end;

    // A ListPart that a List shows, a wide cuegroup, a stored row.
    [Test]
    procedure ListPartOfList_Wide_StoredRow()
    var
        Pg: TestPage "TP Cue In List Host";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        CheckListPartOfList(Pg, 'W', HeldStoredRow());
        Pg.Close();
    end;

    // A ListPart that a List shows, a plain cuegroup, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure ListPartOfList_Plain_LongNumber()
    var
        Pg: TestPage "TP Cue In List Host";
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        CheckListPartOfList(Pg, 'P', HeldLongNumber());
        Pg.Close();
    end;

    // A ListPart that a List shows, a wide cuegroup, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure ListPartOfList_Wide_LongNumber()
    var
        Pg: TestPage "TP Cue In List Host";
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        CheckListPartOfList(Pg, 'W', HeldLongNumber());
        Pg.Close();
    end;

    // A ListPart that a List shows, a plain cuegroup, an empty table.
    [Test]
    procedure ListPartOfList_Plain_NoRow()
    var
        Pg: TestPage "TP Cue In List Host";
    begin
        Initialize();
        Pg.OpenView();
        CheckListPartOfList(Pg, 'P', HeldNoRow());
        Pg.Close();
    end;

    // A ListPart that a List shows, a wide cuegroup, an empty table.
    [Test]
    procedure ListPartOfList_Wide_NoRow()
    var
        Pg: TestPage "TP Cue In List Host";
    begin
        Initialize();
        Pg.OpenView();
        CheckListPartOfList(Pg, 'W', HeldNoRow());
        Pg.Close();
    end;

    // A ListPart that a List shows, a plain cuegroup, a host with a row and a part without one.
    [Test]
    procedure ListPartOfList_Plain_PartWithoutRow()
    var
        Pg: TestPage "TP Cue In List Host";
    begin
        Initialize();
        Store(1, 'X');
        Pg.OpenView();
        CheckListPartOfList(Pg, 'P', HeldNoRow());
        Pg.Close();
    end;

    // A ListPart that a List shows, a wide cuegroup, a host with a row and a part without one.
    [Test]
    procedure ListPartOfList_Wide_PartWithoutRow()
    var
        Pg: TestPage "TP Cue In List Host";
    begin
        Initialize();
        Store(1, 'X');
        Pg.OpenView();
        CheckListPartOfList(Pg, 'W', HeldNoRow());
        Pg.Close();
    end;

    // A ListPart that a List shows, controls by name instead of by id, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure ListPartOfList_ByName()
    var
        Pg: TestPage "TP Cue In List Host";
        All, Shown: Text;
        Call: Integer;
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        for Call := 1 to 16 do begin
            Shown := 'equal';
            ClearLastError();
            if not TryListPartOfListByName(Pg, Call, Shown) then
                Shown := GetLastErrorText();
            All += Shown + ' | ';
        end;
        Pg.Close();
        Assert.AreEqual(
            '0 | ' +
            '0 | ' +
            'AssertEquals for Field: PFieldText Expected = ''Alpha'', Actual = ''0'' | ' +
            '999+ | ' +
            '1000 | ' +
            'equal | ' +
            'AssertEquals for Field: PFieldInt Expected = ''1000'', Actual = ''999+'' | ' +
            'Invalid Conversion. Source: Int32, Destination: NavBoolean. | ' +
            ' | ' +
            'equal | ' +
            'equal | ' +
            '1.50 | ' +
            '0 | ' +
            '999+ | ' +
            'AssertEquals for Field: WFieldInt Expected = ''1000'', Actual = ''999+'' | ' +
            '0 | ',
            All, 'Reads by name');
    end;

    [TryFunction]
    local procedure TryListPartOfListByName(var Pg: TestPage "TP Cue In List Host"; Call: Integer; var Shown: Text)
    begin
        case Call of
            1:
                Shown := Pg.Lines.PFieldText.Value();
            2:
                Shown := Format(Pg.Lines.PFieldText.AsInteger(), 0, 9);
            3:
                Pg.Lines.PFieldText.AssertEquals('Alpha');
            4:
                Shown := Pg.Lines.PFieldInt.Value();
            5:
                Shown := Format(Pg.Lines.PFieldInt.AsInteger(), 0, 9);
            6:
                Pg.Lines.PFieldInt.AssertEquals('999+');
            7:
                Pg.Lines.PFieldInt.AssertEquals(1000);
            8:
                Shown := Format(Pg.Lines.PFieldBool.AsBoolean(), 0, 9);
            9:
                Shown := Format(Pg.Lines.PFieldDate.AsDate(), 0, 9);
            10:
                Pg.Lines.PFieldEnum.AssertEquals('999+');
            11:
                Pg.Lines.PVariableText.AssertEquals('0');
            12:
                Shown := Pg.Lines.PHideValueDec.Value();
            13:
                Shown := Pg.Lines.WFieldText.Value();
            14:
                Shown := Pg.Lines.WFieldInt.Value();
            15:
                Pg.Lines.WFieldInt.AssertEquals('1000');
            16:
                Shown := Format(Pg.Lines.WVariableText.AsInteger(), 0, 9);
        end;
    end;

    // A CardPart that a ListPlus shows, a plain cuegroup, a stored row.
    [Test]
    procedure CardPartOfListPlus_Plain_StoredRow()
    var
        Pg: TestPage "TP Cue In ListPlus Host";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        CheckCardPartOfListPlus(Pg, 'P', HeldStoredRow());
        Pg.Close();
    end;

    // A CardPart that a ListPlus shows, a wide cuegroup, a stored row.
    [Test]
    procedure CardPartOfListPlus_Wide_StoredRow()
    var
        Pg: TestPage "TP Cue In ListPlus Host";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        CheckCardPartOfListPlus(Pg, 'W', HeldStoredRow());
        Pg.Close();
    end;

    // A CardPart that a ListPlus shows, a plain cuegroup, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure CardPartOfListPlus_Plain_LongNumber()
    var
        Pg: TestPage "TP Cue In ListPlus Host";
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        CheckCardPartOfListPlus(Pg, 'P', HeldLongNumber());
        Pg.Close();
    end;

    // A CardPart that a ListPlus shows, a wide cuegroup, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure CardPartOfListPlus_Wide_LongNumber()
    var
        Pg: TestPage "TP Cue In ListPlus Host";
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        CheckCardPartOfListPlus(Pg, 'W', HeldLongNumber());
        Pg.Close();
    end;

    // A CardPart that a ListPlus shows, a plain cuegroup, an empty table.
    [Test]
    procedure CardPartOfListPlus_Plain_NoRow()
    var
        Pg: TestPage "TP Cue In ListPlus Host";
    begin
        Initialize();
        Pg.OpenView();
        CheckCardPartOfListPlus(Pg, 'P', HeldNoRow());
        Pg.Close();
    end;

    // A CardPart that a ListPlus shows, a wide cuegroup, an empty table.
    [Test]
    procedure CardPartOfListPlus_Wide_NoRow()
    var
        Pg: TestPage "TP Cue In ListPlus Host";
    begin
        Initialize();
        Pg.OpenView();
        CheckCardPartOfListPlus(Pg, 'W', HeldNoRow());
        Pg.Close();
    end;

    // A CardPart that a ListPlus shows, a plain cuegroup, a host with a row and a part without one.
    [Test]
    procedure CardPartOfListPlus_Plain_PartWithoutRow()
    var
        Pg: TestPage "TP Cue In ListPlus Host";
    begin
        Initialize();
        Store(1, 'X');
        Pg.OpenView();
        CheckCardPartOfListPlus(Pg, 'P', HeldNoRow());
        Pg.Close();
    end;

    // A CardPart that a ListPlus shows, a wide cuegroup, a host with a row and a part without one.
    [Test]
    procedure CardPartOfListPlus_Wide_PartWithoutRow()
    var
        Pg: TestPage "TP Cue In ListPlus Host";
    begin
        Initialize();
        Store(1, 'X');
        Pg.OpenView();
        CheckCardPartOfListPlus(Pg, 'W', HeldNoRow());
        Pg.Close();
    end;

    // A CardPart that a ListPlus shows, controls by name instead of by id, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure CardPartOfListPlus_ByName()
    var
        Pg: TestPage "TP Cue In ListPlus Host";
        All, Shown: Text;
        Call: Integer;
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        for Call := 1 to 16 do begin
            Shown := 'equal';
            ClearLastError();
            if not TryCardPartOfListPlusByName(Pg, Call, Shown) then
                Shown := GetLastErrorText();
            All += Shown + ' | ';
        end;
        Pg.Close();
        Assert.AreEqual(
            '0 | ' +
            '0 | ' +
            'AssertEquals for Field: PFieldText Expected = ''Alpha'', Actual = ''0'' | ' +
            '999+ | ' +
            '1000 | ' +
            'equal | ' +
            'AssertEquals for Field: PFieldInt Expected = ''1000'', Actual = ''999+'' | ' +
            'Invalid Conversion. Source: Int32, Destination: NavBoolean. | ' +
            ' | ' +
            'equal | ' +
            'equal | ' +
            '1.50 | ' +
            '0 | ' +
            '999+ | ' +
            'AssertEquals for Field: WFieldInt Expected = ''1000'', Actual = ''999+'' | ' +
            '0 | ',
            All, 'Reads by name');
    end;

    [TryFunction]
    local procedure TryCardPartOfListPlusByName(var Pg: TestPage "TP Cue In ListPlus Host"; Call: Integer; var Shown: Text)
    begin
        case Call of
            1:
                Shown := Pg.Cards.PFieldText.Value();
            2:
                Shown := Format(Pg.Cards.PFieldText.AsInteger(), 0, 9);
            3:
                Pg.Cards.PFieldText.AssertEquals('Alpha');
            4:
                Shown := Pg.Cards.PFieldInt.Value();
            5:
                Shown := Format(Pg.Cards.PFieldInt.AsInteger(), 0, 9);
            6:
                Pg.Cards.PFieldInt.AssertEquals('999+');
            7:
                Pg.Cards.PFieldInt.AssertEquals(1000);
            8:
                Shown := Format(Pg.Cards.PFieldBool.AsBoolean(), 0, 9);
            9:
                Shown := Format(Pg.Cards.PFieldDate.AsDate(), 0, 9);
            10:
                Pg.Cards.PFieldEnum.AssertEquals('999+');
            11:
                Pg.Cards.PVariableText.AssertEquals('0');
            12:
                Shown := Pg.Cards.PHideValueDec.Value();
            13:
                Shown := Pg.Cards.WFieldText.Value();
            14:
                Shown := Pg.Cards.WFieldInt.Value();
            15:
                Pg.Cards.WFieldInt.AssertEquals('1000');
            16:
                Shown := Format(Pg.Cards.WVariableText.AsInteger(), 0, 9);
        end;
    end;

    // A ListPart that a ListPlus shows, a plain cuegroup, a stored row.
    [Test]
    procedure ListPartOfListPlus_Plain_StoredRow()
    var
        Pg: TestPage "TP Cue In ListPlus Host";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        CheckListPartOfListPlus(Pg, 'P', HeldStoredRow());
        Pg.Close();
    end;

    // A ListPart that a ListPlus shows, a wide cuegroup, a stored row.
    [Test]
    procedure ListPartOfListPlus_Wide_StoredRow()
    var
        Pg: TestPage "TP Cue In ListPlus Host";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        CheckListPartOfListPlus(Pg, 'W', HeldStoredRow());
        Pg.Close();
    end;

    // A ListPart that a ListPlus shows, a plain cuegroup, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure ListPartOfListPlus_Plain_LongNumber()
    var
        Pg: TestPage "TP Cue In ListPlus Host";
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        CheckListPartOfListPlus(Pg, 'P', HeldLongNumber());
        Pg.Close();
    end;

    // A ListPart that a ListPlus shows, a wide cuegroup, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure ListPartOfListPlus_Wide_LongNumber()
    var
        Pg: TestPage "TP Cue In ListPlus Host";
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        CheckListPartOfListPlus(Pg, 'W', HeldLongNumber());
        Pg.Close();
    end;

    // A ListPart that a ListPlus shows, a plain cuegroup, an empty table.
    [Test]
    procedure ListPartOfListPlus_Plain_NoRow()
    var
        Pg: TestPage "TP Cue In ListPlus Host";
    begin
        Initialize();
        Pg.OpenView();
        CheckListPartOfListPlus(Pg, 'P', HeldNoRow());
        Pg.Close();
    end;

    // A ListPart that a ListPlus shows, a wide cuegroup, an empty table.
    [Test]
    procedure ListPartOfListPlus_Wide_NoRow()
    var
        Pg: TestPage "TP Cue In ListPlus Host";
    begin
        Initialize();
        Pg.OpenView();
        CheckListPartOfListPlus(Pg, 'W', HeldNoRow());
        Pg.Close();
    end;

    // A ListPart that a ListPlus shows, a plain cuegroup, a host with a row and a part without one.
    [Test]
    procedure ListPartOfListPlus_Plain_PartWithoutRow()
    var
        Pg: TestPage "TP Cue In ListPlus Host";
    begin
        Initialize();
        Store(1, 'X');
        Pg.OpenView();
        CheckListPartOfListPlus(Pg, 'P', HeldNoRow());
        Pg.Close();
    end;

    // A ListPart that a ListPlus shows, a wide cuegroup, a host with a row and a part without one.
    [Test]
    procedure ListPartOfListPlus_Wide_PartWithoutRow()
    var
        Pg: TestPage "TP Cue In ListPlus Host";
    begin
        Initialize();
        Store(1, 'X');
        Pg.OpenView();
        CheckListPartOfListPlus(Pg, 'W', HeldNoRow());
        Pg.Close();
    end;

    // A ListPart that a ListPlus shows, controls by name instead of by id, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure ListPartOfListPlus_ByName()
    var
        Pg: TestPage "TP Cue In ListPlus Host";
        All, Shown: Text;
        Call: Integer;
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        for Call := 1 to 16 do begin
            Shown := 'equal';
            ClearLastError();
            if not TryListPartOfListPlusByName(Pg, Call, Shown) then
                Shown := GetLastErrorText();
            All += Shown + ' | ';
        end;
        Pg.Close();
        Assert.AreEqual(
            '0 | ' +
            '0 | ' +
            'AssertEquals for Field: PFieldText Expected = ''Alpha'', Actual = ''0'' | ' +
            '999+ | ' +
            '1000 | ' +
            'equal | ' +
            'AssertEquals for Field: PFieldInt Expected = ''1000'', Actual = ''999+'' | ' +
            'Invalid Conversion. Source: Int32, Destination: NavBoolean. | ' +
            ' | ' +
            'equal | ' +
            'equal | ' +
            '1.50 | ' +
            '0 | ' +
            '999+ | ' +
            'AssertEquals for Field: WFieldInt Expected = ''1000'', Actual = ''999+'' | ' +
            '0 | ',
            All, 'Reads by name');
    end;

    [TryFunction]
    local procedure TryListPartOfListPlusByName(var Pg: TestPage "TP Cue In ListPlus Host"; Call: Integer; var Shown: Text)
    begin
        case Call of
            1:
                Shown := Pg.Lines.PFieldText.Value();
            2:
                Shown := Format(Pg.Lines.PFieldText.AsInteger(), 0, 9);
            3:
                Pg.Lines.PFieldText.AssertEquals('Alpha');
            4:
                Shown := Pg.Lines.PFieldInt.Value();
            5:
                Shown := Format(Pg.Lines.PFieldInt.AsInteger(), 0, 9);
            6:
                Pg.Lines.PFieldInt.AssertEquals('999+');
            7:
                Pg.Lines.PFieldInt.AssertEquals(1000);
            8:
                Shown := Format(Pg.Lines.PFieldBool.AsBoolean(), 0, 9);
            9:
                Shown := Format(Pg.Lines.PFieldDate.AsDate(), 0, 9);
            10:
                Pg.Lines.PFieldEnum.AssertEquals('999+');
            11:
                Pg.Lines.PVariableText.AssertEquals('0');
            12:
                Shown := Pg.Lines.PHideValueDec.Value();
            13:
                Shown := Pg.Lines.WFieldText.Value();
            14:
                Shown := Pg.Lines.WFieldInt.Value();
            15:
                Pg.Lines.WFieldInt.AssertEquals('1000');
            16:
                Shown := Format(Pg.Lines.WVariableText.AsInteger(), 0, 9);
        end;
    end;

    // A CardPart that a Worksheet shows, a plain cuegroup, a stored row.
    [Test]
    procedure CardPartOfWorksheet_Plain_StoredRow()
    var
        Pg: TestPage "TP Cue In Worksheet Host";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        CheckCardPartOfWorksheet(Pg, 'P', HeldStoredRow());
        Pg.Close();
    end;

    // A CardPart that a Worksheet shows, a wide cuegroup, a stored row.
    [Test]
    procedure CardPartOfWorksheet_Wide_StoredRow()
    var
        Pg: TestPage "TP Cue In Worksheet Host";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        CheckCardPartOfWorksheet(Pg, 'W', HeldStoredRow());
        Pg.Close();
    end;

    // A CardPart that a Worksheet shows, a plain cuegroup, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure CardPartOfWorksheet_Plain_LongNumber()
    var
        Pg: TestPage "TP Cue In Worksheet Host";
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        CheckCardPartOfWorksheet(Pg, 'P', HeldLongNumber());
        Pg.Close();
    end;

    // A CardPart that a Worksheet shows, a wide cuegroup, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure CardPartOfWorksheet_Wide_LongNumber()
    var
        Pg: TestPage "TP Cue In Worksheet Host";
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        CheckCardPartOfWorksheet(Pg, 'W', HeldLongNumber());
        Pg.Close();
    end;

    // A CardPart that a Worksheet shows, a plain cuegroup, an empty table.
    [Test]
    procedure CardPartOfWorksheet_Plain_NoRow()
    var
        Pg: TestPage "TP Cue In Worksheet Host";
    begin
        Initialize();
        Pg.OpenView();
        CheckCardPartOfWorksheet(Pg, 'P', HeldNoRow());
        Pg.Close();
    end;

    // A CardPart that a Worksheet shows, a wide cuegroup, an empty table.
    [Test]
    procedure CardPartOfWorksheet_Wide_NoRow()
    var
        Pg: TestPage "TP Cue In Worksheet Host";
    begin
        Initialize();
        Pg.OpenView();
        CheckCardPartOfWorksheet(Pg, 'W', HeldNoRow());
        Pg.Close();
    end;

    // A CardPart that a Worksheet shows, a plain cuegroup, a host with a row and a part without one.
    [Test]
    procedure CardPartOfWorksheet_Plain_PartWithoutRow()
    var
        Pg: TestPage "TP Cue In Worksheet Host";
    begin
        Initialize();
        Store(1, 'X');
        Pg.OpenView();
        CheckCardPartOfWorksheet(Pg, 'P', HeldNoRow());
        Pg.Close();
    end;

    // A CardPart that a Worksheet shows, a wide cuegroup, a host with a row and a part without one.
    [Test]
    procedure CardPartOfWorksheet_Wide_PartWithoutRow()
    var
        Pg: TestPage "TP Cue In Worksheet Host";
    begin
        Initialize();
        Store(1, 'X');
        Pg.OpenView();
        CheckCardPartOfWorksheet(Pg, 'W', HeldNoRow());
        Pg.Close();
    end;

    // A CardPart that a Worksheet shows, controls by name instead of by id, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure CardPartOfWorksheet_ByName()
    var
        Pg: TestPage "TP Cue In Worksheet Host";
        All, Shown: Text;
        Call: Integer;
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        for Call := 1 to 16 do begin
            Shown := 'equal';
            ClearLastError();
            if not TryCardPartOfWorksheetByName(Pg, Call, Shown) then
                Shown := GetLastErrorText();
            All += Shown + ' | ';
        end;
        Pg.Close();
        Assert.AreEqual(
            '0 | ' +
            '0 | ' +
            'AssertEquals for Field: PFieldText Expected = ''Alpha'', Actual = ''0'' | ' +
            '999+ | ' +
            '1000 | ' +
            'equal | ' +
            'AssertEquals for Field: PFieldInt Expected = ''1000'', Actual = ''999+'' | ' +
            'Invalid Conversion. Source: Int32, Destination: NavBoolean. | ' +
            ' | ' +
            'equal | ' +
            'equal | ' +
            '1.50 | ' +
            '0 | ' +
            '999+ | ' +
            'AssertEquals for Field: WFieldInt Expected = ''1000'', Actual = ''999+'' | ' +
            '0 | ',
            All, 'Reads by name');
    end;

    [TryFunction]
    local procedure TryCardPartOfWorksheetByName(var Pg: TestPage "TP Cue In Worksheet Host"; Call: Integer; var Shown: Text)
    begin
        case Call of
            1:
                Shown := Pg.Cards.PFieldText.Value();
            2:
                Shown := Format(Pg.Cards.PFieldText.AsInteger(), 0, 9);
            3:
                Pg.Cards.PFieldText.AssertEquals('Alpha');
            4:
                Shown := Pg.Cards.PFieldInt.Value();
            5:
                Shown := Format(Pg.Cards.PFieldInt.AsInteger(), 0, 9);
            6:
                Pg.Cards.PFieldInt.AssertEquals('999+');
            7:
                Pg.Cards.PFieldInt.AssertEquals(1000);
            8:
                Shown := Format(Pg.Cards.PFieldBool.AsBoolean(), 0, 9);
            9:
                Shown := Format(Pg.Cards.PFieldDate.AsDate(), 0, 9);
            10:
                Pg.Cards.PFieldEnum.AssertEquals('999+');
            11:
                Pg.Cards.PVariableText.AssertEquals('0');
            12:
                Shown := Pg.Cards.PHideValueDec.Value();
            13:
                Shown := Pg.Cards.WFieldText.Value();
            14:
                Shown := Pg.Cards.WFieldInt.Value();
            15:
                Pg.Cards.WFieldInt.AssertEquals('1000');
            16:
                Shown := Format(Pg.Cards.WVariableText.AsInteger(), 0, 9);
        end;
    end;

    // A ListPart that a Worksheet shows, a plain cuegroup, a stored row.
    [Test]
    procedure ListPartOfWorksheet_Plain_StoredRow()
    var
        Pg: TestPage "TP Cue In Worksheet Host";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        CheckListPartOfWorksheet(Pg, 'P', HeldStoredRow());
        Pg.Close();
    end;

    // A ListPart that a Worksheet shows, a wide cuegroup, a stored row.
    [Test]
    procedure ListPartOfWorksheet_Wide_StoredRow()
    var
        Pg: TestPage "TP Cue In Worksheet Host";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        CheckListPartOfWorksheet(Pg, 'W', HeldStoredRow());
        Pg.Close();
    end;

    // A ListPart that a Worksheet shows, a plain cuegroup, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure ListPartOfWorksheet_Plain_LongNumber()
    var
        Pg: TestPage "TP Cue In Worksheet Host";
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        CheckListPartOfWorksheet(Pg, 'P', HeldLongNumber());
        Pg.Close();
    end;

    // A ListPart that a Worksheet shows, a wide cuegroup, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure ListPartOfWorksheet_Wide_LongNumber()
    var
        Pg: TestPage "TP Cue In Worksheet Host";
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        CheckListPartOfWorksheet(Pg, 'W', HeldLongNumber());
        Pg.Close();
    end;

    // A ListPart that a Worksheet shows, a plain cuegroup, an empty table.
    [Test]
    procedure ListPartOfWorksheet_Plain_NoRow()
    var
        Pg: TestPage "TP Cue In Worksheet Host";
    begin
        Initialize();
        Pg.OpenView();
        CheckListPartOfWorksheet(Pg, 'P', HeldNoRow());
        Pg.Close();
    end;

    // A ListPart that a Worksheet shows, a wide cuegroup, an empty table.
    [Test]
    procedure ListPartOfWorksheet_Wide_NoRow()
    var
        Pg: TestPage "TP Cue In Worksheet Host";
    begin
        Initialize();
        Pg.OpenView();
        CheckListPartOfWorksheet(Pg, 'W', HeldNoRow());
        Pg.Close();
    end;

    // A ListPart that a Worksheet shows, a plain cuegroup, a host with a row and a part without one.
    [Test]
    procedure ListPartOfWorksheet_Plain_PartWithoutRow()
    var
        Pg: TestPage "TP Cue In Worksheet Host";
    begin
        Initialize();
        Store(1, 'X');
        Pg.OpenView();
        CheckListPartOfWorksheet(Pg, 'P', HeldNoRow());
        Pg.Close();
    end;

    // A ListPart that a Worksheet shows, a wide cuegroup, a host with a row and a part without one.
    [Test]
    procedure ListPartOfWorksheet_Wide_PartWithoutRow()
    var
        Pg: TestPage "TP Cue In Worksheet Host";
    begin
        Initialize();
        Store(1, 'X');
        Pg.OpenView();
        CheckListPartOfWorksheet(Pg, 'W', HeldNoRow());
        Pg.Close();
    end;

    // A ListPart that a Worksheet shows, controls by name instead of by id, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure ListPartOfWorksheet_ByName()
    var
        Pg: TestPage "TP Cue In Worksheet Host";
        All, Shown: Text;
        Call: Integer;
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        for Call := 1 to 16 do begin
            Shown := 'equal';
            ClearLastError();
            if not TryListPartOfWorksheetByName(Pg, Call, Shown) then
                Shown := GetLastErrorText();
            All += Shown + ' | ';
        end;
        Pg.Close();
        Assert.AreEqual(
            '0 | ' +
            '0 | ' +
            'AssertEquals for Field: PFieldText Expected = ''Alpha'', Actual = ''0'' | ' +
            '999+ | ' +
            '1000 | ' +
            'equal | ' +
            'AssertEquals for Field: PFieldInt Expected = ''1000'', Actual = ''999+'' | ' +
            'Invalid Conversion. Source: Int32, Destination: NavBoolean. | ' +
            ' | ' +
            'equal | ' +
            'equal | ' +
            '1.50 | ' +
            '0 | ' +
            '999+ | ' +
            'AssertEquals for Field: WFieldInt Expected = ''1000'', Actual = ''999+'' | ' +
            '0 | ',
            All, 'Reads by name');
    end;

    [TryFunction]
    local procedure TryListPartOfWorksheetByName(var Pg: TestPage "TP Cue In Worksheet Host"; Call: Integer; var Shown: Text)
    begin
        case Call of
            1:
                Shown := Pg.Lines.PFieldText.Value();
            2:
                Shown := Format(Pg.Lines.PFieldText.AsInteger(), 0, 9);
            3:
                Pg.Lines.PFieldText.AssertEquals('Alpha');
            4:
                Shown := Pg.Lines.PFieldInt.Value();
            5:
                Shown := Format(Pg.Lines.PFieldInt.AsInteger(), 0, 9);
            6:
                Pg.Lines.PFieldInt.AssertEquals('999+');
            7:
                Pg.Lines.PFieldInt.AssertEquals(1000);
            8:
                Shown := Format(Pg.Lines.PFieldBool.AsBoolean(), 0, 9);
            9:
                Shown := Format(Pg.Lines.PFieldDate.AsDate(), 0, 9);
            10:
                Pg.Lines.PFieldEnum.AssertEquals('999+');
            11:
                Pg.Lines.PVariableText.AssertEquals('0');
            12:
                Shown := Pg.Lines.PHideValueDec.Value();
            13:
                Shown := Pg.Lines.WFieldText.Value();
            14:
                Shown := Pg.Lines.WFieldInt.Value();
            15:
                Pg.Lines.WFieldInt.AssertEquals('1000');
            16:
                Shown := Format(Pg.Lines.WVariableText.AsInteger(), 0, 9);
        end;
    end;

    // A CardPart that a NavigatePage shows, a plain cuegroup, a stored row.
    [Test]
    procedure CardPartOfNavigatePage_Plain_StoredRow()
    var
        Pg: TestPage "TP Cue In NavigatePage Host";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        CheckCardPartOfNavigatePage(Pg, 'P', HeldStoredRow());
        Pg.Close();
    end;

    // A CardPart that a NavigatePage shows, a wide cuegroup, a stored row.
    [Test]
    procedure CardPartOfNavigatePage_Wide_StoredRow()
    var
        Pg: TestPage "TP Cue In NavigatePage Host";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        CheckCardPartOfNavigatePage(Pg, 'W', HeldStoredRow());
        Pg.Close();
    end;

    // A CardPart that a NavigatePage shows, a plain cuegroup, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure CardPartOfNavigatePage_Plain_LongNumber()
    var
        Pg: TestPage "TP Cue In NavigatePage Host";
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        CheckCardPartOfNavigatePage(Pg, 'P', HeldLongNumber());
        Pg.Close();
    end;

    // A CardPart that a NavigatePage shows, a wide cuegroup, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure CardPartOfNavigatePage_Wide_LongNumber()
    var
        Pg: TestPage "TP Cue In NavigatePage Host";
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        CheckCardPartOfNavigatePage(Pg, 'W', HeldLongNumber());
        Pg.Close();
    end;

    // A CardPart that a NavigatePage shows, a plain cuegroup, an empty table.
    [Test]
    procedure CardPartOfNavigatePage_Plain_NoRow()
    var
        Pg: TestPage "TP Cue In NavigatePage Host";
    begin
        Initialize();
        Pg.OpenView();
        CheckCardPartOfNavigatePage(Pg, 'P', HeldNoRow());
        Pg.Close();
    end;

    // A CardPart that a NavigatePage shows, a wide cuegroup, an empty table.
    [Test]
    procedure CardPartOfNavigatePage_Wide_NoRow()
    var
        Pg: TestPage "TP Cue In NavigatePage Host";
    begin
        Initialize();
        Pg.OpenView();
        CheckCardPartOfNavigatePage(Pg, 'W', HeldNoRow());
        Pg.Close();
    end;

    // A CardPart that a NavigatePage shows, a plain cuegroup, a host with a row and a part without one.
    [Test]
    procedure CardPartOfNavigatePage_Plain_PartWithoutRow()
    var
        Pg: TestPage "TP Cue In NavigatePage Host";
    begin
        Initialize();
        Store(1, 'X');
        Pg.OpenView();
        CheckCardPartOfNavigatePage(Pg, 'P', HeldNoRow());
        Pg.Close();
    end;

    // A CardPart that a NavigatePage shows, a wide cuegroup, a host with a row and a part without one.
    [Test]
    procedure CardPartOfNavigatePage_Wide_PartWithoutRow()
    var
        Pg: TestPage "TP Cue In NavigatePage Host";
    begin
        Initialize();
        Store(1, 'X');
        Pg.OpenView();
        CheckCardPartOfNavigatePage(Pg, 'W', HeldNoRow());
        Pg.Close();
    end;

    // A CardPart that a NavigatePage shows, controls by name instead of by id, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure CardPartOfNavigatePage_ByName()
    var
        Pg: TestPage "TP Cue In NavigatePage Host";
        All, Shown: Text;
        Call: Integer;
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        for Call := 1 to 16 do begin
            Shown := 'equal';
            ClearLastError();
            if not TryCardPartOfNavigatePageByName(Pg, Call, Shown) then
                Shown := GetLastErrorText();
            All += Shown + ' | ';
        end;
        Pg.Close();
        Assert.AreEqual(
            '0 | ' +
            '0 | ' +
            'AssertEquals for Field: PFieldText Expected = ''Alpha'', Actual = ''0'' | ' +
            '999+ | ' +
            '1000 | ' +
            'equal | ' +
            'AssertEquals for Field: PFieldInt Expected = ''1000'', Actual = ''999+'' | ' +
            'Invalid Conversion. Source: Int32, Destination: NavBoolean. | ' +
            ' | ' +
            'equal | ' +
            'equal | ' +
            '1.50 | ' +
            '0 | ' +
            '999+ | ' +
            'AssertEquals for Field: WFieldInt Expected = ''1000'', Actual = ''999+'' | ' +
            '0 | ',
            All, 'Reads by name');
    end;

    [TryFunction]
    local procedure TryCardPartOfNavigatePageByName(var Pg: TestPage "TP Cue In NavigatePage Host"; Call: Integer; var Shown: Text)
    begin
        case Call of
            1:
                Shown := Pg.Cards.PFieldText.Value();
            2:
                Shown := Format(Pg.Cards.PFieldText.AsInteger(), 0, 9);
            3:
                Pg.Cards.PFieldText.AssertEquals('Alpha');
            4:
                Shown := Pg.Cards.PFieldInt.Value();
            5:
                Shown := Format(Pg.Cards.PFieldInt.AsInteger(), 0, 9);
            6:
                Pg.Cards.PFieldInt.AssertEquals('999+');
            7:
                Pg.Cards.PFieldInt.AssertEquals(1000);
            8:
                Shown := Format(Pg.Cards.PFieldBool.AsBoolean(), 0, 9);
            9:
                Shown := Format(Pg.Cards.PFieldDate.AsDate(), 0, 9);
            10:
                Pg.Cards.PFieldEnum.AssertEquals('999+');
            11:
                Pg.Cards.PVariableText.AssertEquals('0');
            12:
                Shown := Pg.Cards.PHideValueDec.Value();
            13:
                Shown := Pg.Cards.WFieldText.Value();
            14:
                Shown := Pg.Cards.WFieldInt.Value();
            15:
                Pg.Cards.WFieldInt.AssertEquals('1000');
            16:
                Shown := Format(Pg.Cards.WVariableText.AsInteger(), 0, 9);
        end;
    end;

    // A ListPart that a NavigatePage shows, a plain cuegroup, a stored row.
    [Test]
    procedure ListPartOfNavigatePage_Plain_StoredRow()
    var
        Pg: TestPage "TP Cue In NavigatePage Host";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        CheckListPartOfNavigatePage(Pg, 'P', HeldStoredRow());
        Pg.Close();
    end;

    // A ListPart that a NavigatePage shows, a wide cuegroup, a stored row.
    [Test]
    procedure ListPartOfNavigatePage_Wide_StoredRow()
    var
        Pg: TestPage "TP Cue In NavigatePage Host";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        CheckListPartOfNavigatePage(Pg, 'W', HeldStoredRow());
        Pg.Close();
    end;

    // A ListPart that a NavigatePage shows, a plain cuegroup, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure ListPartOfNavigatePage_Plain_LongNumber()
    var
        Pg: TestPage "TP Cue In NavigatePage Host";
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        CheckListPartOfNavigatePage(Pg, 'P', HeldLongNumber());
        Pg.Close();
    end;

    // A ListPart that a NavigatePage shows, a wide cuegroup, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure ListPartOfNavigatePage_Wide_LongNumber()
    var
        Pg: TestPage "TP Cue In NavigatePage Host";
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        CheckListPartOfNavigatePage(Pg, 'W', HeldLongNumber());
        Pg.Close();
    end;

    // A ListPart that a NavigatePage shows, a plain cuegroup, an empty table.
    [Test]
    procedure ListPartOfNavigatePage_Plain_NoRow()
    var
        Pg: TestPage "TP Cue In NavigatePage Host";
    begin
        Initialize();
        Pg.OpenView();
        CheckListPartOfNavigatePage(Pg, 'P', HeldNoRow());
        Pg.Close();
    end;

    // A ListPart that a NavigatePage shows, a wide cuegroup, an empty table.
    [Test]
    procedure ListPartOfNavigatePage_Wide_NoRow()
    var
        Pg: TestPage "TP Cue In NavigatePage Host";
    begin
        Initialize();
        Pg.OpenView();
        CheckListPartOfNavigatePage(Pg, 'W', HeldNoRow());
        Pg.Close();
    end;

    // A ListPart that a NavigatePage shows, a plain cuegroup, a host with a row and a part without one.
    [Test]
    procedure ListPartOfNavigatePage_Plain_PartWithoutRow()
    var
        Pg: TestPage "TP Cue In NavigatePage Host";
    begin
        Initialize();
        Store(1, 'X');
        Pg.OpenView();
        CheckListPartOfNavigatePage(Pg, 'P', HeldNoRow());
        Pg.Close();
    end;

    // A ListPart that a NavigatePage shows, a wide cuegroup, a host with a row and a part without one.
    [Test]
    procedure ListPartOfNavigatePage_Wide_PartWithoutRow()
    var
        Pg: TestPage "TP Cue In NavigatePage Host";
    begin
        Initialize();
        Store(1, 'X');
        Pg.OpenView();
        CheckListPartOfNavigatePage(Pg, 'W', HeldNoRow());
        Pg.Close();
    end;

    // A ListPart that a NavigatePage shows, controls by name instead of by id, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure ListPartOfNavigatePage_ByName()
    var
        Pg: TestPage "TP Cue In NavigatePage Host";
        All, Shown: Text;
        Call: Integer;
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        for Call := 1 to 16 do begin
            Shown := 'equal';
            ClearLastError();
            if not TryListPartOfNavigatePageByName(Pg, Call, Shown) then
                Shown := GetLastErrorText();
            All += Shown + ' | ';
        end;
        Pg.Close();
        Assert.AreEqual(
            '0 | ' +
            '0 | ' +
            'AssertEquals for Field: PFieldText Expected = ''Alpha'', Actual = ''0'' | ' +
            '999+ | ' +
            '1000 | ' +
            'equal | ' +
            'AssertEquals for Field: PFieldInt Expected = ''1000'', Actual = ''999+'' | ' +
            'Invalid Conversion. Source: Int32, Destination: NavBoolean. | ' +
            ' | ' +
            'equal | ' +
            'equal | ' +
            '1.50 | ' +
            '0 | ' +
            '999+ | ' +
            'AssertEquals for Field: WFieldInt Expected = ''1000'', Actual = ''999+'' | ' +
            '0 | ',
            All, 'Reads by name');
    end;

    [TryFunction]
    local procedure TryListPartOfNavigatePageByName(var Pg: TestPage "TP Cue In NavigatePage Host"; Call: Integer; var Shown: Text)
    begin
        case Call of
            1:
                Shown := Pg.Lines.PFieldText.Value();
            2:
                Shown := Format(Pg.Lines.PFieldText.AsInteger(), 0, 9);
            3:
                Pg.Lines.PFieldText.AssertEquals('Alpha');
            4:
                Shown := Pg.Lines.PFieldInt.Value();
            5:
                Shown := Format(Pg.Lines.PFieldInt.AsInteger(), 0, 9);
            6:
                Pg.Lines.PFieldInt.AssertEquals('999+');
            7:
                Pg.Lines.PFieldInt.AssertEquals(1000);
            8:
                Shown := Format(Pg.Lines.PFieldBool.AsBoolean(), 0, 9);
            9:
                Shown := Format(Pg.Lines.PFieldDate.AsDate(), 0, 9);
            10:
                Pg.Lines.PFieldEnum.AssertEquals('999+');
            11:
                Pg.Lines.PVariableText.AssertEquals('0');
            12:
                Shown := Pg.Lines.PHideValueDec.Value();
            13:
                Shown := Pg.Lines.WFieldText.Value();
            14:
                Shown := Pg.Lines.WFieldInt.Value();
            15:
                Pg.Lines.WFieldInt.AssertEquals('1000');
            16:
                Shown := Format(Pg.Lines.WVariableText.AsInteger(), 0, 9);
        end;
    end;

    local procedure HeldStoredRow(): Text
    begin
        exit('0|0|1|1|1|1.50|0|0|0|0|0|0|0|0|0|1|1|1|1.50|0|0|0|0|0|0|0|0|0|999+|1|1|1.50|0|0|0|0|0|0|0|0|0|1|1|1|1.50|0|0|0|0|0|0|0|0|0|1|1|1|1.50|0|0|0|0|0|0|0|0|0|1|1|1|1.50|0|0|0|0|0|0|0|1|1|1|1|1.50|1.500|0');
    end;

    local procedure HeldLongNumber(): Text
    begin
        exit('0|0|999+|999+|999+|1.50|0|0|0|0|0|0|0|0|0|999+|999+|999+|1.50|0|0|0|0|0|0|0|0|0|999+|1|1|1.50|0|0|0|0|0|0|0|0|0|999+|999+|999+|1.50|0|0|0|0|0|0|0|0|0|999+|999+|999+|1.50|0|0|0|0|0|0|0|0|0|999+|999+|999+|1.50|0|0|0|0|0|0|0|999+|999+|999+|999+|1.50|1.500|0');
    end;

    local procedure HeldNoRow(): Text
    begin
        exit('0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0');
    end;

    local procedure CheckCardPartOfCard(var Pg: TestPage "TP Cue In Card Host"; Prefix: Text; Held: Text)
    var
        Ids, Names, Values: List of [Text];
        Differences, Shown, Wanted: Text;
        Call, Id, Place: Integer;
    begin
        Names := CuePlaceValues.Names(false);
        Values := Held.Split('|');
        if Prefix = 'P' then
            Ids := '919299156,285940156,833514106,326613714,1956879330,499240821,1993669361,1570485939,1064859291,1092073748,890856536,1512021106,429878178,1229332608,865693672,379863738,15815538,454340910,1648416649,929503453,60308271,1784926151,892412944,397136364,1228770338,719297650,2038860213,1812259997,1599010885,325462189,749080133,209709180,1800580360,734085222,1822756886,543329749,2090967823,746154391,1138828179,460011892,526636764,50064998,226941938,1094893374,1341243221,2060601327,1811182547,1906861691,151120844,531130184,1752717714,412124222,1064028598,787067986,45676320,917850312,659940184,323205329,1798191499,459237479,248524863,55867290,6506242,1052106668,183779592,1854972821,1720270771,122809109,914346909,374082149,1583142678,545512938,530472276,712425596,1123347749,464039455,1428879817,621369555,1317380307,227426724,1906393605,437870139,1265737422,198582602,462204356'.Split(',')
        else
            Ids := '1648929435,801121363,1045727509,1837265309,829127787,1721099380,315163768,844197526,1472289830,2106341435,981543743,1648933831,369355683,91215439,1047372775,1058145377,1066706953,178375743,853328608,1107576460,1936540126,1394663054,766933905,527998197,683937389,1782447607,95283444,802560468,261500050,584902650,1801947354,41262045,1456301879,1588254075,446905171,786262916,933154720,1462605226,2049193018,1978067757,171654453,1868542173,476594837,1880009059,233904636,777012336,67877874,569628430,629378307,949670265,643264817,414907077,130999585,56318855,1387246177,1395807753,1458091345,1882652098,953644674,1931375264,1786241744,1250895473,351030549,415212157,1483196199,1258210782,1468646342,650622772,1649893956,898937036,95290309,1697958785,1368353107,619332075,526585710,260723818,309868160,1040677188,1022169900,1860813045,501459434,972280668,1619079067,1208123011,1053460597'.Split(',');
        for Place := 1 to Names.Count() do begin
            Evaluate(Id, Ids.Get(Place));
            for Call := 1 to 8 do begin
                Shown := 'equal';
                ClearLastError();
                if not TryCardPartOfCard(Pg, Id, Call, Shown) then
                    Shown := GetLastErrorText().Replace(', Destination', '; Destination');
                Wanted := CuePlaceValues.Answer(Values.Get(Place), Call, Prefix + Names.Get(Place));
                if Shown <> Wanted then
                    Differences += StrSubstNo('%1 %2: %3 | ', Prefix + Names.Get(Place), Call, Shown);
            end;
        end;
        Assert.AreEqual('', Differences, 'Answers other than the expected ones');
    end;

    [TryFunction]
    local procedure TryCardPartOfCard(var Pg: TestPage "TP Cue In Card Host"; Id: Integer; Call: Integer; var Shown: Text)
    begin
        case Call of
            1:
                Shown := Pg.Cards.GetField(Id).Value();
            2:
                Shown := Format(Pg.Cards.GetField(Id).AsInteger(), 0, 9);
            3:
                Shown := Format(Pg.Cards.GetField(Id).AsDecimal(), 0, 9);
            4:
                Shown := Format(Pg.Cards.GetField(Id).AsBoolean(), 0, 9);
            5:
                Shown := Format(Pg.Cards.GetField(Id).AsDate(), 0, 9);
            6:
                Shown := Format(Pg.Cards.GetField(Id).AsTime(), 0, 9);
            7:
                Pg.Cards.GetField(Id).AssertEquals('0');
            8:
                Pg.Cards.GetField(Id).AssertEquals('');
        end;
    end;

    local procedure CheckListPartOfCard(var Pg: TestPage "TP Cue In Card Host"; Prefix: Text; Held: Text)
    var
        Ids, Names, Values: List of [Text];
        Differences, Shown, Wanted: Text;
        Call, Id, Place: Integer;
    begin
        Names := CuePlaceValues.Names(false);
        Values := Held.Split('|');
        if Prefix = 'P' then
            Ids := '1276952311,1001846639,1743834407,1152917551,1953269561,1556072056,1045825740,310040918,465296266,871541351,2034532381,1139013035,1695497793,1423474749,1127710309,1828249523,990316059,1502337331,1445640692,1655544224,290802078,1039997566,2114454221,247570455,1808610913,309673195,2099333432,1399451872,738047170,1851062870,982493830,1926471473,308277333,303913513,2016585311,1524656328,1732384628,902928042,997352474,1761821263,1576988697,442798177,451359753,1492230081,1468675808,1516785012,687821346,779315854,903671919,1469861643,1940424083,1897172489,1286781277,657918059,1763569251,1139450709,712306285,1929669918,2088756222,1718545140,1217323628,1957758813,1575042023,2099801279,1748667477,1297054930,1225502534,315837112,1385201184,1215817056,399411975,1598942451,1267979183,262902473,1756593038,120263926,279558964,1493802768,1206108888,73011481,1665526022,842060688,1897517527,1258673649,1967379033'.Split(',')
        else
            Ids := '235321248,1923043064,2066344294,1122244178,1051889650,797791383,1859233283,1986097841,661281881,572240912,1848883892,277460222,1726910382,1679320836,537638772,1974433738,21559874,689973774,2007207429,300319489,1482973789,1186181781,93147964,1578344744,1618542430,83247634,1638950055,595526143,451821705,980771231,714306775,731676616,1616940540,501096326,703391814,1322555817,1137694259,617645125,1867644113,50550272,2145576552,1924281658,1560233458,825541970,1102132727,2085580963,1340191151,965623225,387469936,1768056724,51112542,2031251726,121649686,1629773954,691905172,973731068,577093660,1415056739,1153094327,460520235,60711981,1691464714,292092466,895846280,1785519764,817644583,680824943,1518522055,927605199,241569431,2030386490,2065849338,810113976,1550534984,1428777319,588401251,696129339,1890960753,1973688065,738520912,75566439,1570387031,1125119390,82201126,1199799856'.Split(',');
        for Place := 1 to Names.Count() do begin
            Evaluate(Id, Ids.Get(Place));
            for Call := 1 to 8 do begin
                Shown := 'equal';
                ClearLastError();
                if not TryListPartOfCard(Pg, Id, Call, Shown) then
                    Shown := GetLastErrorText().Replace(', Destination', '; Destination');
                Wanted := CuePlaceValues.Answer(Values.Get(Place), Call, Prefix + Names.Get(Place));
                if Shown <> Wanted then
                    Differences += StrSubstNo('%1 %2: %3 | ', Prefix + Names.Get(Place), Call, Shown);
            end;
        end;
        Assert.AreEqual('', Differences, 'Answers other than the expected ones');
    end;

    [TryFunction]
    local procedure TryListPartOfCard(var Pg: TestPage "TP Cue In Card Host"; Id: Integer; Call: Integer; var Shown: Text)
    begin
        case Call of
            1:
                Shown := Pg.Lines.GetField(Id).Value();
            2:
                Shown := Format(Pg.Lines.GetField(Id).AsInteger(), 0, 9);
            3:
                Shown := Format(Pg.Lines.GetField(Id).AsDecimal(), 0, 9);
            4:
                Shown := Format(Pg.Lines.GetField(Id).AsBoolean(), 0, 9);
            5:
                Shown := Format(Pg.Lines.GetField(Id).AsDate(), 0, 9);
            6:
                Shown := Format(Pg.Lines.GetField(Id).AsTime(), 0, 9);
            7:
                Pg.Lines.GetField(Id).AssertEquals('0');
            8:
                Pg.Lines.GetField(Id).AssertEquals('');
        end;
    end;

    local procedure CheckCardPartOfDocument(var Pg: TestPage "TP Cue In Document Host"; Prefix: Text; Held: Text)
    var
        Ids, Names, Values: List of [Text];
        Differences, Shown, Wanted: Text;
        Call, Id, Place: Integer;
    begin
        Names := CuePlaceValues.Names(false);
        Values := Held.Split('|');
        if Prefix = 'P' then
            Ids := '919299156,285940156,833514106,326613714,1956879330,499240821,1993669361,1570485939,1064859291,1092073748,890856536,1512021106,429878178,1229332608,865693672,379863738,15815538,454340910,1648416649,929503453,60308271,1784926151,892412944,397136364,1228770338,719297650,2038860213,1812259997,1599010885,325462189,749080133,209709180,1800580360,734085222,1822756886,543329749,2090967823,746154391,1138828179,460011892,526636764,50064998,226941938,1094893374,1341243221,2060601327,1811182547,1906861691,151120844,531130184,1752717714,412124222,1064028598,787067986,45676320,917850312,659940184,323205329,1798191499,459237479,248524863,55867290,6506242,1052106668,183779592,1854972821,1720270771,122809109,914346909,374082149,1583142678,545512938,530472276,712425596,1123347749,464039455,1428879817,621369555,1317380307,227426724,1906393605,437870139,1265737422,198582602,462204356'.Split(',')
        else
            Ids := '1648929435,801121363,1045727509,1837265309,829127787,1721099380,315163768,844197526,1472289830,2106341435,981543743,1648933831,369355683,91215439,1047372775,1058145377,1066706953,178375743,853328608,1107576460,1936540126,1394663054,766933905,527998197,683937389,1782447607,95283444,802560468,261500050,584902650,1801947354,41262045,1456301879,1588254075,446905171,786262916,933154720,1462605226,2049193018,1978067757,171654453,1868542173,476594837,1880009059,233904636,777012336,67877874,569628430,629378307,949670265,643264817,414907077,130999585,56318855,1387246177,1395807753,1458091345,1882652098,953644674,1931375264,1786241744,1250895473,351030549,415212157,1483196199,1258210782,1468646342,650622772,1649893956,898937036,95290309,1697958785,1368353107,619332075,526585710,260723818,309868160,1040677188,1022169900,1860813045,501459434,972280668,1619079067,1208123011,1053460597'.Split(',');
        for Place := 1 to Names.Count() do begin
            Evaluate(Id, Ids.Get(Place));
            for Call := 1 to 8 do begin
                Shown := 'equal';
                ClearLastError();
                if not TryCardPartOfDocument(Pg, Id, Call, Shown) then
                    Shown := GetLastErrorText().Replace(', Destination', '; Destination');
                Wanted := CuePlaceValues.Answer(Values.Get(Place), Call, Prefix + Names.Get(Place));
                if Shown <> Wanted then
                    Differences += StrSubstNo('%1 %2: %3 | ', Prefix + Names.Get(Place), Call, Shown);
            end;
        end;
        Assert.AreEqual('', Differences, 'Answers other than the expected ones');
    end;

    [TryFunction]
    local procedure TryCardPartOfDocument(var Pg: TestPage "TP Cue In Document Host"; Id: Integer; Call: Integer; var Shown: Text)
    begin
        case Call of
            1:
                Shown := Pg.Cards.GetField(Id).Value();
            2:
                Shown := Format(Pg.Cards.GetField(Id).AsInteger(), 0, 9);
            3:
                Shown := Format(Pg.Cards.GetField(Id).AsDecimal(), 0, 9);
            4:
                Shown := Format(Pg.Cards.GetField(Id).AsBoolean(), 0, 9);
            5:
                Shown := Format(Pg.Cards.GetField(Id).AsDate(), 0, 9);
            6:
                Shown := Format(Pg.Cards.GetField(Id).AsTime(), 0, 9);
            7:
                Pg.Cards.GetField(Id).AssertEquals('0');
            8:
                Pg.Cards.GetField(Id).AssertEquals('');
        end;
    end;

    local procedure CheckListPartOfDocument(var Pg: TestPage "TP Cue In Document Host"; Prefix: Text; Held: Text)
    var
        Ids, Names, Values: List of [Text];
        Differences, Shown, Wanted: Text;
        Call, Id, Place: Integer;
    begin
        Names := CuePlaceValues.Names(false);
        Values := Held.Split('|');
        if Prefix = 'P' then
            Ids := '1276952311,1001846639,1743834407,1152917551,1953269561,1556072056,1045825740,310040918,465296266,871541351,2034532381,1139013035,1695497793,1423474749,1127710309,1828249523,990316059,1502337331,1445640692,1655544224,290802078,1039997566,2114454221,247570455,1808610913,309673195,2099333432,1399451872,738047170,1851062870,982493830,1926471473,308277333,303913513,2016585311,1524656328,1732384628,902928042,997352474,1761821263,1576988697,442798177,451359753,1492230081,1468675808,1516785012,687821346,779315854,903671919,1469861643,1940424083,1897172489,1286781277,657918059,1763569251,1139450709,712306285,1929669918,2088756222,1718545140,1217323628,1957758813,1575042023,2099801279,1748667477,1297054930,1225502534,315837112,1385201184,1215817056,399411975,1598942451,1267979183,262902473,1756593038,120263926,279558964,1493802768,1206108888,73011481,1665526022,842060688,1897517527,1258673649,1967379033'.Split(',')
        else
            Ids := '235321248,1923043064,2066344294,1122244178,1051889650,797791383,1859233283,1986097841,661281881,572240912,1848883892,277460222,1726910382,1679320836,537638772,1974433738,21559874,689973774,2007207429,300319489,1482973789,1186181781,93147964,1578344744,1618542430,83247634,1638950055,595526143,451821705,980771231,714306775,731676616,1616940540,501096326,703391814,1322555817,1137694259,617645125,1867644113,50550272,2145576552,1924281658,1560233458,825541970,1102132727,2085580963,1340191151,965623225,387469936,1768056724,51112542,2031251726,121649686,1629773954,691905172,973731068,577093660,1415056739,1153094327,460520235,60711981,1691464714,292092466,895846280,1785519764,817644583,680824943,1518522055,927605199,241569431,2030386490,2065849338,810113976,1550534984,1428777319,588401251,696129339,1890960753,1973688065,738520912,75566439,1570387031,1125119390,82201126,1199799856'.Split(',');
        for Place := 1 to Names.Count() do begin
            Evaluate(Id, Ids.Get(Place));
            for Call := 1 to 8 do begin
                Shown := 'equal';
                ClearLastError();
                if not TryListPartOfDocument(Pg, Id, Call, Shown) then
                    Shown := GetLastErrorText().Replace(', Destination', '; Destination');
                Wanted := CuePlaceValues.Answer(Values.Get(Place), Call, Prefix + Names.Get(Place));
                if Shown <> Wanted then
                    Differences += StrSubstNo('%1 %2: %3 | ', Prefix + Names.Get(Place), Call, Shown);
            end;
        end;
        Assert.AreEqual('', Differences, 'Answers other than the expected ones');
    end;

    [TryFunction]
    local procedure TryListPartOfDocument(var Pg: TestPage "TP Cue In Document Host"; Id: Integer; Call: Integer; var Shown: Text)
    begin
        case Call of
            1:
                Shown := Pg.Lines.GetField(Id).Value();
            2:
                Shown := Format(Pg.Lines.GetField(Id).AsInteger(), 0, 9);
            3:
                Shown := Format(Pg.Lines.GetField(Id).AsDecimal(), 0, 9);
            4:
                Shown := Format(Pg.Lines.GetField(Id).AsBoolean(), 0, 9);
            5:
                Shown := Format(Pg.Lines.GetField(Id).AsDate(), 0, 9);
            6:
                Shown := Format(Pg.Lines.GetField(Id).AsTime(), 0, 9);
            7:
                Pg.Lines.GetField(Id).AssertEquals('0');
            8:
                Pg.Lines.GetField(Id).AssertEquals('');
        end;
    end;

    local procedure CheckCardPartOfList(var Pg: TestPage "TP Cue In List Host"; Prefix: Text; Held: Text)
    var
        Ids, Names, Values: List of [Text];
        Differences, Shown, Wanted: Text;
        Call, Id, Place: Integer;
    begin
        Names := CuePlaceValues.Names(false);
        Values := Held.Split('|');
        if Prefix = 'P' then
            Ids := '919299156,285940156,833514106,326613714,1956879330,499240821,1993669361,1570485939,1064859291,1092073748,890856536,1512021106,429878178,1229332608,865693672,379863738,15815538,454340910,1648416649,929503453,60308271,1784926151,892412944,397136364,1228770338,719297650,2038860213,1812259997,1599010885,325462189,749080133,209709180,1800580360,734085222,1822756886,543329749,2090967823,746154391,1138828179,460011892,526636764,50064998,226941938,1094893374,1341243221,2060601327,1811182547,1906861691,151120844,531130184,1752717714,412124222,1064028598,787067986,45676320,917850312,659940184,323205329,1798191499,459237479,248524863,55867290,6506242,1052106668,183779592,1854972821,1720270771,122809109,914346909,374082149,1583142678,545512938,530472276,712425596,1123347749,464039455,1428879817,621369555,1317380307,227426724,1906393605,437870139,1265737422,198582602,462204356'.Split(',')
        else
            Ids := '1648929435,801121363,1045727509,1837265309,829127787,1721099380,315163768,844197526,1472289830,2106341435,981543743,1648933831,369355683,91215439,1047372775,1058145377,1066706953,178375743,853328608,1107576460,1936540126,1394663054,766933905,527998197,683937389,1782447607,95283444,802560468,261500050,584902650,1801947354,41262045,1456301879,1588254075,446905171,786262916,933154720,1462605226,2049193018,1978067757,171654453,1868542173,476594837,1880009059,233904636,777012336,67877874,569628430,629378307,949670265,643264817,414907077,130999585,56318855,1387246177,1395807753,1458091345,1882652098,953644674,1931375264,1786241744,1250895473,351030549,415212157,1483196199,1258210782,1468646342,650622772,1649893956,898937036,95290309,1697958785,1368353107,619332075,526585710,260723818,309868160,1040677188,1022169900,1860813045,501459434,972280668,1619079067,1208123011,1053460597'.Split(',');
        for Place := 1 to Names.Count() do begin
            Evaluate(Id, Ids.Get(Place));
            for Call := 1 to 8 do begin
                Shown := 'equal';
                ClearLastError();
                if not TryCardPartOfList(Pg, Id, Call, Shown) then
                    Shown := GetLastErrorText().Replace(', Destination', '; Destination');
                Wanted := CuePlaceValues.Answer(Values.Get(Place), Call, Prefix + Names.Get(Place));
                if Shown <> Wanted then
                    Differences += StrSubstNo('%1 %2: %3 | ', Prefix + Names.Get(Place), Call, Shown);
            end;
        end;
        Assert.AreEqual('', Differences, 'Answers other than the expected ones');
    end;

    [TryFunction]
    local procedure TryCardPartOfList(var Pg: TestPage "TP Cue In List Host"; Id: Integer; Call: Integer; var Shown: Text)
    begin
        case Call of
            1:
                Shown := Pg.Cards.GetField(Id).Value();
            2:
                Shown := Format(Pg.Cards.GetField(Id).AsInteger(), 0, 9);
            3:
                Shown := Format(Pg.Cards.GetField(Id).AsDecimal(), 0, 9);
            4:
                Shown := Format(Pg.Cards.GetField(Id).AsBoolean(), 0, 9);
            5:
                Shown := Format(Pg.Cards.GetField(Id).AsDate(), 0, 9);
            6:
                Shown := Format(Pg.Cards.GetField(Id).AsTime(), 0, 9);
            7:
                Pg.Cards.GetField(Id).AssertEquals('0');
            8:
                Pg.Cards.GetField(Id).AssertEquals('');
        end;
    end;

    local procedure CheckListPartOfList(var Pg: TestPage "TP Cue In List Host"; Prefix: Text; Held: Text)
    var
        Ids, Names, Values: List of [Text];
        Differences, Shown, Wanted: Text;
        Call, Id, Place: Integer;
    begin
        Names := CuePlaceValues.Names(false);
        Values := Held.Split('|');
        if Prefix = 'P' then
            Ids := '1276952311,1001846639,1743834407,1152917551,1953269561,1556072056,1045825740,310040918,465296266,871541351,2034532381,1139013035,1695497793,1423474749,1127710309,1828249523,990316059,1502337331,1445640692,1655544224,290802078,1039997566,2114454221,247570455,1808610913,309673195,2099333432,1399451872,738047170,1851062870,982493830,1926471473,308277333,303913513,2016585311,1524656328,1732384628,902928042,997352474,1761821263,1576988697,442798177,451359753,1492230081,1468675808,1516785012,687821346,779315854,903671919,1469861643,1940424083,1897172489,1286781277,657918059,1763569251,1139450709,712306285,1929669918,2088756222,1718545140,1217323628,1957758813,1575042023,2099801279,1748667477,1297054930,1225502534,315837112,1385201184,1215817056,399411975,1598942451,1267979183,262902473,1756593038,120263926,279558964,1493802768,1206108888,73011481,1665526022,842060688,1897517527,1258673649,1967379033'.Split(',')
        else
            Ids := '235321248,1923043064,2066344294,1122244178,1051889650,797791383,1859233283,1986097841,661281881,572240912,1848883892,277460222,1726910382,1679320836,537638772,1974433738,21559874,689973774,2007207429,300319489,1482973789,1186181781,93147964,1578344744,1618542430,83247634,1638950055,595526143,451821705,980771231,714306775,731676616,1616940540,501096326,703391814,1322555817,1137694259,617645125,1867644113,50550272,2145576552,1924281658,1560233458,825541970,1102132727,2085580963,1340191151,965623225,387469936,1768056724,51112542,2031251726,121649686,1629773954,691905172,973731068,577093660,1415056739,1153094327,460520235,60711981,1691464714,292092466,895846280,1785519764,817644583,680824943,1518522055,927605199,241569431,2030386490,2065849338,810113976,1550534984,1428777319,588401251,696129339,1890960753,1973688065,738520912,75566439,1570387031,1125119390,82201126,1199799856'.Split(',');
        for Place := 1 to Names.Count() do begin
            Evaluate(Id, Ids.Get(Place));
            for Call := 1 to 8 do begin
                Shown := 'equal';
                ClearLastError();
                if not TryListPartOfList(Pg, Id, Call, Shown) then
                    Shown := GetLastErrorText().Replace(', Destination', '; Destination');
                Wanted := CuePlaceValues.Answer(Values.Get(Place), Call, Prefix + Names.Get(Place));
                if Shown <> Wanted then
                    Differences += StrSubstNo('%1 %2: %3 | ', Prefix + Names.Get(Place), Call, Shown);
            end;
        end;
        Assert.AreEqual('', Differences, 'Answers other than the expected ones');
    end;

    [TryFunction]
    local procedure TryListPartOfList(var Pg: TestPage "TP Cue In List Host"; Id: Integer; Call: Integer; var Shown: Text)
    begin
        case Call of
            1:
                Shown := Pg.Lines.GetField(Id).Value();
            2:
                Shown := Format(Pg.Lines.GetField(Id).AsInteger(), 0, 9);
            3:
                Shown := Format(Pg.Lines.GetField(Id).AsDecimal(), 0, 9);
            4:
                Shown := Format(Pg.Lines.GetField(Id).AsBoolean(), 0, 9);
            5:
                Shown := Format(Pg.Lines.GetField(Id).AsDate(), 0, 9);
            6:
                Shown := Format(Pg.Lines.GetField(Id).AsTime(), 0, 9);
            7:
                Pg.Lines.GetField(Id).AssertEquals('0');
            8:
                Pg.Lines.GetField(Id).AssertEquals('');
        end;
    end;

    local procedure CheckCardPartOfListPlus(var Pg: TestPage "TP Cue In ListPlus Host"; Prefix: Text; Held: Text)
    var
        Ids, Names, Values: List of [Text];
        Differences, Shown, Wanted: Text;
        Call, Id, Place: Integer;
    begin
        Names := CuePlaceValues.Names(false);
        Values := Held.Split('|');
        if Prefix = 'P' then
            Ids := '919299156,285940156,833514106,326613714,1956879330,499240821,1993669361,1570485939,1064859291,1092073748,890856536,1512021106,429878178,1229332608,865693672,379863738,15815538,454340910,1648416649,929503453,60308271,1784926151,892412944,397136364,1228770338,719297650,2038860213,1812259997,1599010885,325462189,749080133,209709180,1800580360,734085222,1822756886,543329749,2090967823,746154391,1138828179,460011892,526636764,50064998,226941938,1094893374,1341243221,2060601327,1811182547,1906861691,151120844,531130184,1752717714,412124222,1064028598,787067986,45676320,917850312,659940184,323205329,1798191499,459237479,248524863,55867290,6506242,1052106668,183779592,1854972821,1720270771,122809109,914346909,374082149,1583142678,545512938,530472276,712425596,1123347749,464039455,1428879817,621369555,1317380307,227426724,1906393605,437870139,1265737422,198582602,462204356'.Split(',')
        else
            Ids := '1648929435,801121363,1045727509,1837265309,829127787,1721099380,315163768,844197526,1472289830,2106341435,981543743,1648933831,369355683,91215439,1047372775,1058145377,1066706953,178375743,853328608,1107576460,1936540126,1394663054,766933905,527998197,683937389,1782447607,95283444,802560468,261500050,584902650,1801947354,41262045,1456301879,1588254075,446905171,786262916,933154720,1462605226,2049193018,1978067757,171654453,1868542173,476594837,1880009059,233904636,777012336,67877874,569628430,629378307,949670265,643264817,414907077,130999585,56318855,1387246177,1395807753,1458091345,1882652098,953644674,1931375264,1786241744,1250895473,351030549,415212157,1483196199,1258210782,1468646342,650622772,1649893956,898937036,95290309,1697958785,1368353107,619332075,526585710,260723818,309868160,1040677188,1022169900,1860813045,501459434,972280668,1619079067,1208123011,1053460597'.Split(',');
        for Place := 1 to Names.Count() do begin
            Evaluate(Id, Ids.Get(Place));
            for Call := 1 to 8 do begin
                Shown := 'equal';
                ClearLastError();
                if not TryCardPartOfListPlus(Pg, Id, Call, Shown) then
                    Shown := GetLastErrorText().Replace(', Destination', '; Destination');
                Wanted := CuePlaceValues.Answer(Values.Get(Place), Call, Prefix + Names.Get(Place));
                if Shown <> Wanted then
                    Differences += StrSubstNo('%1 %2: %3 | ', Prefix + Names.Get(Place), Call, Shown);
            end;
        end;
        Assert.AreEqual('', Differences, 'Answers other than the expected ones');
    end;

    [TryFunction]
    local procedure TryCardPartOfListPlus(var Pg: TestPage "TP Cue In ListPlus Host"; Id: Integer; Call: Integer; var Shown: Text)
    begin
        case Call of
            1:
                Shown := Pg.Cards.GetField(Id).Value();
            2:
                Shown := Format(Pg.Cards.GetField(Id).AsInteger(), 0, 9);
            3:
                Shown := Format(Pg.Cards.GetField(Id).AsDecimal(), 0, 9);
            4:
                Shown := Format(Pg.Cards.GetField(Id).AsBoolean(), 0, 9);
            5:
                Shown := Format(Pg.Cards.GetField(Id).AsDate(), 0, 9);
            6:
                Shown := Format(Pg.Cards.GetField(Id).AsTime(), 0, 9);
            7:
                Pg.Cards.GetField(Id).AssertEquals('0');
            8:
                Pg.Cards.GetField(Id).AssertEquals('');
        end;
    end;

    local procedure CheckListPartOfListPlus(var Pg: TestPage "TP Cue In ListPlus Host"; Prefix: Text; Held: Text)
    var
        Ids, Names, Values: List of [Text];
        Differences, Shown, Wanted: Text;
        Call, Id, Place: Integer;
    begin
        Names := CuePlaceValues.Names(false);
        Values := Held.Split('|');
        if Prefix = 'P' then
            Ids := '1276952311,1001846639,1743834407,1152917551,1953269561,1556072056,1045825740,310040918,465296266,871541351,2034532381,1139013035,1695497793,1423474749,1127710309,1828249523,990316059,1502337331,1445640692,1655544224,290802078,1039997566,2114454221,247570455,1808610913,309673195,2099333432,1399451872,738047170,1851062870,982493830,1926471473,308277333,303913513,2016585311,1524656328,1732384628,902928042,997352474,1761821263,1576988697,442798177,451359753,1492230081,1468675808,1516785012,687821346,779315854,903671919,1469861643,1940424083,1897172489,1286781277,657918059,1763569251,1139450709,712306285,1929669918,2088756222,1718545140,1217323628,1957758813,1575042023,2099801279,1748667477,1297054930,1225502534,315837112,1385201184,1215817056,399411975,1598942451,1267979183,262902473,1756593038,120263926,279558964,1493802768,1206108888,73011481,1665526022,842060688,1897517527,1258673649,1967379033'.Split(',')
        else
            Ids := '235321248,1923043064,2066344294,1122244178,1051889650,797791383,1859233283,1986097841,661281881,572240912,1848883892,277460222,1726910382,1679320836,537638772,1974433738,21559874,689973774,2007207429,300319489,1482973789,1186181781,93147964,1578344744,1618542430,83247634,1638950055,595526143,451821705,980771231,714306775,731676616,1616940540,501096326,703391814,1322555817,1137694259,617645125,1867644113,50550272,2145576552,1924281658,1560233458,825541970,1102132727,2085580963,1340191151,965623225,387469936,1768056724,51112542,2031251726,121649686,1629773954,691905172,973731068,577093660,1415056739,1153094327,460520235,60711981,1691464714,292092466,895846280,1785519764,817644583,680824943,1518522055,927605199,241569431,2030386490,2065849338,810113976,1550534984,1428777319,588401251,696129339,1890960753,1973688065,738520912,75566439,1570387031,1125119390,82201126,1199799856'.Split(',');
        for Place := 1 to Names.Count() do begin
            Evaluate(Id, Ids.Get(Place));
            for Call := 1 to 8 do begin
                Shown := 'equal';
                ClearLastError();
                if not TryListPartOfListPlus(Pg, Id, Call, Shown) then
                    Shown := GetLastErrorText().Replace(', Destination', '; Destination');
                Wanted := CuePlaceValues.Answer(Values.Get(Place), Call, Prefix + Names.Get(Place));
                if Shown <> Wanted then
                    Differences += StrSubstNo('%1 %2: %3 | ', Prefix + Names.Get(Place), Call, Shown);
            end;
        end;
        Assert.AreEqual('', Differences, 'Answers other than the expected ones');
    end;

    [TryFunction]
    local procedure TryListPartOfListPlus(var Pg: TestPage "TP Cue In ListPlus Host"; Id: Integer; Call: Integer; var Shown: Text)
    begin
        case Call of
            1:
                Shown := Pg.Lines.GetField(Id).Value();
            2:
                Shown := Format(Pg.Lines.GetField(Id).AsInteger(), 0, 9);
            3:
                Shown := Format(Pg.Lines.GetField(Id).AsDecimal(), 0, 9);
            4:
                Shown := Format(Pg.Lines.GetField(Id).AsBoolean(), 0, 9);
            5:
                Shown := Format(Pg.Lines.GetField(Id).AsDate(), 0, 9);
            6:
                Shown := Format(Pg.Lines.GetField(Id).AsTime(), 0, 9);
            7:
                Pg.Lines.GetField(Id).AssertEquals('0');
            8:
                Pg.Lines.GetField(Id).AssertEquals('');
        end;
    end;

    local procedure CheckCardPartOfWorksheet(var Pg: TestPage "TP Cue In Worksheet Host"; Prefix: Text; Held: Text)
    var
        Ids, Names, Values: List of [Text];
        Differences, Shown, Wanted: Text;
        Call, Id, Place: Integer;
    begin
        Names := CuePlaceValues.Names(false);
        Values := Held.Split('|');
        if Prefix = 'P' then
            Ids := '919299156,285940156,833514106,326613714,1956879330,499240821,1993669361,1570485939,1064859291,1092073748,890856536,1512021106,429878178,1229332608,865693672,379863738,15815538,454340910,1648416649,929503453,60308271,1784926151,892412944,397136364,1228770338,719297650,2038860213,1812259997,1599010885,325462189,749080133,209709180,1800580360,734085222,1822756886,543329749,2090967823,746154391,1138828179,460011892,526636764,50064998,226941938,1094893374,1341243221,2060601327,1811182547,1906861691,151120844,531130184,1752717714,412124222,1064028598,787067986,45676320,917850312,659940184,323205329,1798191499,459237479,248524863,55867290,6506242,1052106668,183779592,1854972821,1720270771,122809109,914346909,374082149,1583142678,545512938,530472276,712425596,1123347749,464039455,1428879817,621369555,1317380307,227426724,1906393605,437870139,1265737422,198582602,462204356'.Split(',')
        else
            Ids := '1648929435,801121363,1045727509,1837265309,829127787,1721099380,315163768,844197526,1472289830,2106341435,981543743,1648933831,369355683,91215439,1047372775,1058145377,1066706953,178375743,853328608,1107576460,1936540126,1394663054,766933905,527998197,683937389,1782447607,95283444,802560468,261500050,584902650,1801947354,41262045,1456301879,1588254075,446905171,786262916,933154720,1462605226,2049193018,1978067757,171654453,1868542173,476594837,1880009059,233904636,777012336,67877874,569628430,629378307,949670265,643264817,414907077,130999585,56318855,1387246177,1395807753,1458091345,1882652098,953644674,1931375264,1786241744,1250895473,351030549,415212157,1483196199,1258210782,1468646342,650622772,1649893956,898937036,95290309,1697958785,1368353107,619332075,526585710,260723818,309868160,1040677188,1022169900,1860813045,501459434,972280668,1619079067,1208123011,1053460597'.Split(',');
        for Place := 1 to Names.Count() do begin
            Evaluate(Id, Ids.Get(Place));
            for Call := 1 to 8 do begin
                Shown := 'equal';
                ClearLastError();
                if not TryCardPartOfWorksheet(Pg, Id, Call, Shown) then
                    Shown := GetLastErrorText().Replace(', Destination', '; Destination');
                Wanted := CuePlaceValues.Answer(Values.Get(Place), Call, Prefix + Names.Get(Place));
                if Shown <> Wanted then
                    Differences += StrSubstNo('%1 %2: %3 | ', Prefix + Names.Get(Place), Call, Shown);
            end;
        end;
        Assert.AreEqual('', Differences, 'Answers other than the expected ones');
    end;

    [TryFunction]
    local procedure TryCardPartOfWorksheet(var Pg: TestPage "TP Cue In Worksheet Host"; Id: Integer; Call: Integer; var Shown: Text)
    begin
        case Call of
            1:
                Shown := Pg.Cards.GetField(Id).Value();
            2:
                Shown := Format(Pg.Cards.GetField(Id).AsInteger(), 0, 9);
            3:
                Shown := Format(Pg.Cards.GetField(Id).AsDecimal(), 0, 9);
            4:
                Shown := Format(Pg.Cards.GetField(Id).AsBoolean(), 0, 9);
            5:
                Shown := Format(Pg.Cards.GetField(Id).AsDate(), 0, 9);
            6:
                Shown := Format(Pg.Cards.GetField(Id).AsTime(), 0, 9);
            7:
                Pg.Cards.GetField(Id).AssertEquals('0');
            8:
                Pg.Cards.GetField(Id).AssertEquals('');
        end;
    end;

    local procedure CheckListPartOfWorksheet(var Pg: TestPage "TP Cue In Worksheet Host"; Prefix: Text; Held: Text)
    var
        Ids, Names, Values: List of [Text];
        Differences, Shown, Wanted: Text;
        Call, Id, Place: Integer;
    begin
        Names := CuePlaceValues.Names(false);
        Values := Held.Split('|');
        if Prefix = 'P' then
            Ids := '1276952311,1001846639,1743834407,1152917551,1953269561,1556072056,1045825740,310040918,465296266,871541351,2034532381,1139013035,1695497793,1423474749,1127710309,1828249523,990316059,1502337331,1445640692,1655544224,290802078,1039997566,2114454221,247570455,1808610913,309673195,2099333432,1399451872,738047170,1851062870,982493830,1926471473,308277333,303913513,2016585311,1524656328,1732384628,902928042,997352474,1761821263,1576988697,442798177,451359753,1492230081,1468675808,1516785012,687821346,779315854,903671919,1469861643,1940424083,1897172489,1286781277,657918059,1763569251,1139450709,712306285,1929669918,2088756222,1718545140,1217323628,1957758813,1575042023,2099801279,1748667477,1297054930,1225502534,315837112,1385201184,1215817056,399411975,1598942451,1267979183,262902473,1756593038,120263926,279558964,1493802768,1206108888,73011481,1665526022,842060688,1897517527,1258673649,1967379033'.Split(',')
        else
            Ids := '235321248,1923043064,2066344294,1122244178,1051889650,797791383,1859233283,1986097841,661281881,572240912,1848883892,277460222,1726910382,1679320836,537638772,1974433738,21559874,689973774,2007207429,300319489,1482973789,1186181781,93147964,1578344744,1618542430,83247634,1638950055,595526143,451821705,980771231,714306775,731676616,1616940540,501096326,703391814,1322555817,1137694259,617645125,1867644113,50550272,2145576552,1924281658,1560233458,825541970,1102132727,2085580963,1340191151,965623225,387469936,1768056724,51112542,2031251726,121649686,1629773954,691905172,973731068,577093660,1415056739,1153094327,460520235,60711981,1691464714,292092466,895846280,1785519764,817644583,680824943,1518522055,927605199,241569431,2030386490,2065849338,810113976,1550534984,1428777319,588401251,696129339,1890960753,1973688065,738520912,75566439,1570387031,1125119390,82201126,1199799856'.Split(',');
        for Place := 1 to Names.Count() do begin
            Evaluate(Id, Ids.Get(Place));
            for Call := 1 to 8 do begin
                Shown := 'equal';
                ClearLastError();
                if not TryListPartOfWorksheet(Pg, Id, Call, Shown) then
                    Shown := GetLastErrorText().Replace(', Destination', '; Destination');
                Wanted := CuePlaceValues.Answer(Values.Get(Place), Call, Prefix + Names.Get(Place));
                if Shown <> Wanted then
                    Differences += StrSubstNo('%1 %2: %3 | ', Prefix + Names.Get(Place), Call, Shown);
            end;
        end;
        Assert.AreEqual('', Differences, 'Answers other than the expected ones');
    end;

    [TryFunction]
    local procedure TryListPartOfWorksheet(var Pg: TestPage "TP Cue In Worksheet Host"; Id: Integer; Call: Integer; var Shown: Text)
    begin
        case Call of
            1:
                Shown := Pg.Lines.GetField(Id).Value();
            2:
                Shown := Format(Pg.Lines.GetField(Id).AsInteger(), 0, 9);
            3:
                Shown := Format(Pg.Lines.GetField(Id).AsDecimal(), 0, 9);
            4:
                Shown := Format(Pg.Lines.GetField(Id).AsBoolean(), 0, 9);
            5:
                Shown := Format(Pg.Lines.GetField(Id).AsDate(), 0, 9);
            6:
                Shown := Format(Pg.Lines.GetField(Id).AsTime(), 0, 9);
            7:
                Pg.Lines.GetField(Id).AssertEquals('0');
            8:
                Pg.Lines.GetField(Id).AssertEquals('');
        end;
    end;

    local procedure CheckCardPartOfNavigatePage(var Pg: TestPage "TP Cue In NavigatePage Host"; Prefix: Text; Held: Text)
    var
        Ids, Names, Values: List of [Text];
        Differences, Shown, Wanted: Text;
        Call, Id, Place: Integer;
    begin
        Names := CuePlaceValues.Names(false);
        Values := Held.Split('|');
        if Prefix = 'P' then
            Ids := '919299156,285940156,833514106,326613714,1956879330,499240821,1993669361,1570485939,1064859291,1092073748,890856536,1512021106,429878178,1229332608,865693672,379863738,15815538,454340910,1648416649,929503453,60308271,1784926151,892412944,397136364,1228770338,719297650,2038860213,1812259997,1599010885,325462189,749080133,209709180,1800580360,734085222,1822756886,543329749,2090967823,746154391,1138828179,460011892,526636764,50064998,226941938,1094893374,1341243221,2060601327,1811182547,1906861691,151120844,531130184,1752717714,412124222,1064028598,787067986,45676320,917850312,659940184,323205329,1798191499,459237479,248524863,55867290,6506242,1052106668,183779592,1854972821,1720270771,122809109,914346909,374082149,1583142678,545512938,530472276,712425596,1123347749,464039455,1428879817,621369555,1317380307,227426724,1906393605,437870139,1265737422,198582602,462204356'.Split(',')
        else
            Ids := '1648929435,801121363,1045727509,1837265309,829127787,1721099380,315163768,844197526,1472289830,2106341435,981543743,1648933831,369355683,91215439,1047372775,1058145377,1066706953,178375743,853328608,1107576460,1936540126,1394663054,766933905,527998197,683937389,1782447607,95283444,802560468,261500050,584902650,1801947354,41262045,1456301879,1588254075,446905171,786262916,933154720,1462605226,2049193018,1978067757,171654453,1868542173,476594837,1880009059,233904636,777012336,67877874,569628430,629378307,949670265,643264817,414907077,130999585,56318855,1387246177,1395807753,1458091345,1882652098,953644674,1931375264,1786241744,1250895473,351030549,415212157,1483196199,1258210782,1468646342,650622772,1649893956,898937036,95290309,1697958785,1368353107,619332075,526585710,260723818,309868160,1040677188,1022169900,1860813045,501459434,972280668,1619079067,1208123011,1053460597'.Split(',');
        for Place := 1 to Names.Count() do begin
            Evaluate(Id, Ids.Get(Place));
            for Call := 1 to 8 do begin
                Shown := 'equal';
                ClearLastError();
                if not TryCardPartOfNavigatePage(Pg, Id, Call, Shown) then
                    Shown := GetLastErrorText().Replace(', Destination', '; Destination');
                Wanted := CuePlaceValues.Answer(Values.Get(Place), Call, Prefix + Names.Get(Place));
                if Shown <> Wanted then
                    Differences += StrSubstNo('%1 %2: %3 | ', Prefix + Names.Get(Place), Call, Shown);
            end;
        end;
        Assert.AreEqual('', Differences, 'Answers other than the expected ones');
    end;

    [TryFunction]
    local procedure TryCardPartOfNavigatePage(var Pg: TestPage "TP Cue In NavigatePage Host"; Id: Integer; Call: Integer; var Shown: Text)
    begin
        case Call of
            1:
                Shown := Pg.Cards.GetField(Id).Value();
            2:
                Shown := Format(Pg.Cards.GetField(Id).AsInteger(), 0, 9);
            3:
                Shown := Format(Pg.Cards.GetField(Id).AsDecimal(), 0, 9);
            4:
                Shown := Format(Pg.Cards.GetField(Id).AsBoolean(), 0, 9);
            5:
                Shown := Format(Pg.Cards.GetField(Id).AsDate(), 0, 9);
            6:
                Shown := Format(Pg.Cards.GetField(Id).AsTime(), 0, 9);
            7:
                Pg.Cards.GetField(Id).AssertEquals('0');
            8:
                Pg.Cards.GetField(Id).AssertEquals('');
        end;
    end;

    local procedure CheckListPartOfNavigatePage(var Pg: TestPage "TP Cue In NavigatePage Host"; Prefix: Text; Held: Text)
    var
        Ids, Names, Values: List of [Text];
        Differences, Shown, Wanted: Text;
        Call, Id, Place: Integer;
    begin
        Names := CuePlaceValues.Names(false);
        Values := Held.Split('|');
        if Prefix = 'P' then
            Ids := '1276952311,1001846639,1743834407,1152917551,1953269561,1556072056,1045825740,310040918,465296266,871541351,2034532381,1139013035,1695497793,1423474749,1127710309,1828249523,990316059,1502337331,1445640692,1655544224,290802078,1039997566,2114454221,247570455,1808610913,309673195,2099333432,1399451872,738047170,1851062870,982493830,1926471473,308277333,303913513,2016585311,1524656328,1732384628,902928042,997352474,1761821263,1576988697,442798177,451359753,1492230081,1468675808,1516785012,687821346,779315854,903671919,1469861643,1940424083,1897172489,1286781277,657918059,1763569251,1139450709,712306285,1929669918,2088756222,1718545140,1217323628,1957758813,1575042023,2099801279,1748667477,1297054930,1225502534,315837112,1385201184,1215817056,399411975,1598942451,1267979183,262902473,1756593038,120263926,279558964,1493802768,1206108888,73011481,1665526022,842060688,1897517527,1258673649,1967379033'.Split(',')
        else
            Ids := '235321248,1923043064,2066344294,1122244178,1051889650,797791383,1859233283,1986097841,661281881,572240912,1848883892,277460222,1726910382,1679320836,537638772,1974433738,21559874,689973774,2007207429,300319489,1482973789,1186181781,93147964,1578344744,1618542430,83247634,1638950055,595526143,451821705,980771231,714306775,731676616,1616940540,501096326,703391814,1322555817,1137694259,617645125,1867644113,50550272,2145576552,1924281658,1560233458,825541970,1102132727,2085580963,1340191151,965623225,387469936,1768056724,51112542,2031251726,121649686,1629773954,691905172,973731068,577093660,1415056739,1153094327,460520235,60711981,1691464714,292092466,895846280,1785519764,817644583,680824943,1518522055,927605199,241569431,2030386490,2065849338,810113976,1550534984,1428777319,588401251,696129339,1890960753,1973688065,738520912,75566439,1570387031,1125119390,82201126,1199799856'.Split(',');
        for Place := 1 to Names.Count() do begin
            Evaluate(Id, Ids.Get(Place));
            for Call := 1 to 8 do begin
                Shown := 'equal';
                ClearLastError();
                if not TryListPartOfNavigatePage(Pg, Id, Call, Shown) then
                    Shown := GetLastErrorText().Replace(', Destination', '; Destination');
                Wanted := CuePlaceValues.Answer(Values.Get(Place), Call, Prefix + Names.Get(Place));
                if Shown <> Wanted then
                    Differences += StrSubstNo('%1 %2: %3 | ', Prefix + Names.Get(Place), Call, Shown);
            end;
        end;
        Assert.AreEqual('', Differences, 'Answers other than the expected ones');
    end;

    [TryFunction]
    local procedure TryListPartOfNavigatePage(var Pg: TestPage "TP Cue In NavigatePage Host"; Id: Integer; Call: Integer; var Shown: Text)
    begin
        case Call of
            1:
                Shown := Pg.Lines.GetField(Id).Value();
            2:
                Shown := Format(Pg.Lines.GetField(Id).AsInteger(), 0, 9);
            3:
                Shown := Format(Pg.Lines.GetField(Id).AsDecimal(), 0, 9);
            4:
                Shown := Format(Pg.Lines.GetField(Id).AsBoolean(), 0, 9);
            5:
                Shown := Format(Pg.Lines.GetField(Id).AsDate(), 0, 9);
            6:
                Shown := Format(Pg.Lines.GetField(Id).AsTime(), 0, 9);
            7:
                Pg.Lines.GetField(Id).AssertEquals('0');
            8:
                Pg.Lines.GetField(Id).AssertEquals('');
        end;
    end;
}
