// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: objects of PartNarrowViewUpdate.al
// Probe: the rows and the current row a ListPart shows after it narrowed its Rec and called CurrPage.Update (aldevtools/BusinessCentral.AL.Runner#8328).
// BC versions: 27, 28, 29

codeunit 55208 "Test Part Narrow View Update"
{
    Subtype = Test;

    var
        Assert: Codeunit "Assert";

    local procedure Init()
    var
        Head: Record "LT PNV-Head";
        Line: Record "LT PNV-Line";
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        Head."Code" := 'N';
        Head.Insert();
        AddLine(10000, 'A');
        AddLine(20000, 'B');
        AddLine(30000, 'B');
    end;

    local procedure AddLine(LineNo: Integer; Tag: Code[10])
    var
        Line: Record "LT PNV-Line";
    begin
        Line."Head Code" := 'N';
        Line."Line No." := LineNo;
        Line.Tag := Tag;
        Line.Insert();
    end;

    // Read: 1 First/Next, 2 Last/Previous, 3 current row then Next, 4 GoToKey 10000, 5 GoToKey 30000, 6 Next as first call.
    // How: 1 field validation with Update(false), 2 field validation with Update(true), 3 host action.
    local procedure Linked(Value: Code[10]; Read: Integer; ReadBefore: Boolean; How: Integer): Text
    var
        Card: TestPage "LT PNV-Card";
        Before: Text;
        After: Text;
    begin
        Init();
        Card.OpenEdit();
        Card.GoToKey('N');
        if ReadBefore then
            Before := Rows(Card, 1);
        case How of
            1:
                Card.Scan.SetValue(Value);
            2:
                Card.ScanSave.SetValue(Value);
            3:
                Card.NarrowB.Invoke();
        end;
        After := Rows(Card, Read);
        exit(StrSubstNo('before=%1 after=%2 again=%3', Before, After, Rows(Card, 1)));
    end;

    local procedure Rows(var Card: TestPage "LT PNV-Card"; Read: Integer) Result: Text
    var
        Found: Boolean;
    begin
        case Read of
            1:
                if Card.Lines.First() then
                    repeat
                        Result += Card.Lines."Line No.".Value() + ';';
                    until not Card.Lines.Next()
                else
                    Result := 'none';
            2:
                if Card.Lines.Last() then
                    repeat
                        Result += Card.Lines."Line No.".Value() + ';';
                    until not Card.Lines.Previous()
                else
                    Result := 'none';
            3:
                begin
                    Result := 'cur[' + Card.Lines."Line No.".Value() + ']';
                    while Card.Lines.Next() do
                        Result += Card.Lines."Line No.".Value() + ';';
                end;
            4, 5:
                begin
                    if Read = 4 then
                        Found := Card.Lines.GoToKey('N', 10000)
                    else
                        Found := Card.Lines.GoToKey('N', 30000);
                    Result := Format(Found) + ' cur[' + Card.Lines."Line No.".Value() + ']';
                end;
            6:
                begin
                    Found := Card.Lines.Next();
                    Result := Format(Found) + ' cur[' + Card.Lines."Line No.".Value() + ']';
                end;
        end;
    end;

    local procedure NoLink(Value: Code[10]; ReadBefore: Boolean): Text
    var
        Card: TestPage "LT PNV-Card NoLink";
        Before: Text;
        After: Text;
    begin
        Init();
        Card.OpenEdit();
        Card.GoToKey('N');
        if ReadBefore then
            if Card.Lines.First() then
                repeat
                    Before += Card.Lines."Line No.".Value() + ';';
                until not Card.Lines.Next();
        Card.Scan.SetValue(Value);
        After := 'cur[' + Card.Lines."Line No.".Value() + '] first=';
        if Card.Lines.First() then
            repeat
                After += Card.Lines."Line No.".Value() + ';';
            until not Card.Lines.Next()
        else
            After += 'none';
        exit(StrSubstNo('before=%1 after=%2', Before, After));
    end;

    local procedure Temp(Value: Code[10]; ReadBefore: Boolean): Text
    var
        Card: TestPage "LT PNV-Card Temp";
        Before: Text;
        After: Text;
    begin
        Init();
        Card.OpenEdit();
        Card.GoToKey('N');
        if ReadBefore then
            if Card.Lines.First() then
                repeat
                    Before += Card.Lines."Line No.".Value() + ';';
                until not Card.Lines.Next();
        Card.Scan.SetValue(Value);
        After := 'cur[' + Card.Lines."Line No.".Value() + '] first=';
        if Card.Lines.First() then
            repeat
                After += Card.Lines."Line No.".Value() + ';';
            until not Card.Lines.Next()
        else
            After += 'none';
        exit(StrSubstNo('before=%1 after=%2', Before, After));
    end;

    [Test]
    procedure LinkedNarrowDropsFirstRow()
    begin
        Assert.AreEqual('before= after=20000;30000; again=20000;30000;', Linked('B', 1, false, 1), 'rows');
    end;

    [Test]
    procedure LinkedNarrowKeepsFirstRow()
    begin
        Assert.AreEqual('before= after=10000; again=10000;', Linked('A', 1, false, 1), 'rows');
    end;

    [Test]
    procedure LinkedNarrowToNoRow()
    begin
        Assert.AreEqual('before= after=none again=none', Linked('X', 1, false, 1), 'rows');
    end;

    [Test]
    procedure LinkedNarrowAfterRowsWereRead()
    begin
        Assert.AreEqual('before=10000;20000;30000; after=20000;30000; again=20000;30000;', Linked('B', 1, true, 1), 'rows');
    end;

    [Test]
    procedure LinkedNarrowThenLastAsFirstRead()
    begin
        Assert.AreEqual('before= after=30000;20000; again=20000;30000;', Linked('B', 2, false, 1), 'rows');
    end;

    [Test]
    procedure LinkedNarrowCurrentRowWithoutNavigation()
    begin
        Assert.AreEqual('before= after=cur[20000]30000; again=20000;30000;', Linked('B', 3, false, 1), 'current row');
    end;

    [Test]
    procedure LinkedNarrowGoToKeyOfDroppedRow()
    begin
        Assert.AreEqual('before= after=No cur[20000] again=20000;30000;', Linked('B', 4, false, 1), 'GoToKey');
    end;

    [Test]
    procedure LinkedNarrowGoToKeyOfKeptRow()
    begin
        Assert.AreEqual('before= after=Yes cur[30000] again=20000;30000;', Linked('B', 5, false, 1), 'GoToKey');
    end;

    [Test]
    procedure LinkedNarrowNextAsFirstCall()
    begin
        Assert.AreEqual('before= after=Yes cur[30000] again=20000;30000;', Linked('B', 6, false, 1), 'Next');
    end;

    [Test]
    procedure LinkedNarrowKeptRowThenLast()
    begin
        Assert.AreEqual('before= after=10000; again=10000;', Linked('A', 2, false, 1), 'rows');
    end;

    [Test]
    procedure LinkedNarrowToNoRowCurrentRow()
    begin
        Assert.AreEqual('before= after=cur[] again=none', Linked('X', 3, false, 1), 'current row');
    end;

    [Test]
    procedure LinkedNarrowKeepsPositionOfSurvivingRow()
    begin
        Assert.AreEqual('before=10000;20000;30000; after=cur[30000] again=20000;30000;', Linked('B', 3, true, 1), 'current row');
    end;

    [Test]
    procedure UpdateWithSaveDropsFirstRow()
    begin
        Assert.AreEqual('before= after=20000;30000; again=20000;30000;', Linked('B', 1, false, 2), 'rows');
    end;

    [Test]
    procedure UpdateWithSaveKeepsFirstRow()
    begin
        Assert.AreEqual('before= after=10000; again=10000;', Linked('A', 1, false, 2), 'rows');
    end;

    [Test]
    procedure UpdateWithSaveNarrowToNoRow()
    begin
        Assert.AreEqual('before= after=none again=none', Linked('X', 1, false, 2), 'rows');
    end;

    [Test]
    procedure UpdateWithSaveCurrentRow()
    begin
        Assert.AreEqual('before= after=cur[20000]30000; again=20000;30000;', Linked('B', 3, false, 2), 'current row');
    end;

    [Test]
    procedure HostActionDropsFirstRow()
    begin
        Assert.AreEqual('before= after=20000;30000; again=20000;30000;', Linked('B', 1, false, 3), 'rows');
    end;

    [Test]
    procedure HostActionCurrentRow()
    begin
        Assert.AreEqual('before= after=cur[20000]30000; again=20000;30000;', Linked('B', 3, false, 3), 'current row');
    end;

    [Test]
    procedure UnlinkedPartDropsFirstRow()
    begin
        Assert.AreEqual('before= after=cur[20000] first=20000;30000;', NoLink('B', false), 'unlinked part');
    end;

    [Test]
    procedure UnlinkedPartNarrowToNoRow()
    begin
        Assert.AreEqual('before= after=cur[] first=none', NoLink('X', false), 'unlinked part');
    end;

    [Test]
    procedure UnlinkedPartAfterRowsWereRead()
    begin
        Assert.AreEqual('before=10000;20000;30000; after=cur[30000] first=20000;30000;', NoLink('B', true), 'unlinked part');
    end;

    [Test]
    procedure TemporaryPartDropsFirstRow()
    begin
        Assert.AreEqual('before= after=cur[20000] first=20000;30000;', Temp('B', false), 'temporary part');
    end;

    [Test]
    procedure TemporaryPartKeepsFirstRow()
    begin
        Assert.AreEqual('before= after=cur[10000] first=10000;', Temp('A', false), 'temporary part');
    end;

    [Test]
    procedure TemporaryPartNarrowToNoRow()
    begin
        Assert.AreEqual('before= after=cur[] first=none', Temp('X', false), 'temporary part');
    end;

    [Test]
    procedure TemporaryPartAfterRowsWereRead()
    begin
        Assert.AreEqual('before=10000;20000;30000; after=cur[30000] first=20000;30000;', Temp('B', true), 'temporary part');
    end;
}
