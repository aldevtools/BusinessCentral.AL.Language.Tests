// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autosplitkey-property
// Scope: in-scope
// Fixtures used: ASN Key Line, ASN Key Hook, ASN Two Key List; shared Assert (60021)
// local object: the pages set AutoSplitKey, the tables run a hook from OnValidate, and the tests commit.
// BC versions: 27.5+
// Probe: written against BC 28.5 (a top-level List page over a two-field primary key).
// Each test drives the page, closes it, and asserts the line number BC stored for the new line, or the error that `New()` raises.

codeunit 94398 "ASN Numbering Two Key List"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Hook: Codeunit "ASN Key Hook";

    [Test]
    procedure TwoKey_NewOnFirstRow_NumberBetweenNeighbors()
    var
        P: TestPage "ASN Two Key List";
    begin
        Initialize();
        PutLine('H1', 10000, 'a', 'X');
        PutLine('H1', 14000, 'b', '');
        PutLine('H1', 30000, 'c', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(12000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure TwoKey_NewOnSecondRow_NumberBetweenNeighbors()
    var
        P: TestPage "ASN Two Key List";
    begin
        Initialize();
        PutLine('H1', 10000, 'a', 'X');
        PutLine('H1', 14000, 'b', '');
        PutLine('H1', 30000, 'c', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        P.Next();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(22000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure TwoKey_NewOnLastRow_NumberAfterLast()
    var
        P: TestPage "ASN Two Key List";
    begin
        Initialize();
        PutLine('H1', 10000, 'a', 'X');
        PutLine('H1', 14000, 'b', '');
        PutLine('H1', 30000, 'c', 'X');
        Commit();
        P.OpenEdit();
        P.Last();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(40000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure TwoKey_NewOnEmptyList_NumberSkipsTheBlankLine()
    var
        P: TestPage "ASN Two Key List";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(20000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure TwoKey_NewBetweenTwoHeads_HalfwayOfLineNumbers()
    var
        P: TestPage "ASN Two Key List";
    begin
        Initialize();
        PutLine('A', 10000, 'a', 'X');
        PutLine('B', 20000, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(15000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure TwoKey_NextHeadHasLowerNumber_CannotSplit()
    var
        P: TestPage "ASN Two Key List";
    begin
        Initialize();
        PutLine('A', 30000, 'a', 'X');
        PutLine('B', 10000, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        asserterror P.New();
        Assert.ExpectedError('The line cannot be split.');
    end;

    [Test]
    procedure TwoKey_NextHeadHasSameNumber_CannotSplit()
    var
        P: TestPage "ASN Two Key List";
    begin
        Initialize();
        PutLine('A', 10000, 'a', 'X');
        PutLine('B', 10000, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        asserterror P.New();
        Assert.ExpectedError('The line cannot be split.');
    end;

    [Test]
    procedure TwoKey_NextHeadIsOneHigher_CannotSplit()
    var
        P: TestPage "ASN Two Key List";
    begin
        Initialize();
        PutLine('A', 10000, 'a', 'X');
        PutLine('B', 10001, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        asserterror P.New();
        Assert.ExpectedError('The line cannot be split.');
    end;

    [Test]
    procedure TwoKey_NewOnSecondOfHeadA_NextHeadLower_CannotSplit()
    var
        P: TestPage "ASN Two Key List";
    begin
        Initialize();
        PutLine('A', 10000, 'a', 'X');
        PutLine('A', 20000, 'b', 'X');
        PutLine('B', 5000, 'c', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        P.Next();
        asserterror P.New();
        Assert.ExpectedError('The line cannot be split.');
    end;

    [Test]
    procedure TwoKey_NewOnLastRowOfOtherHead_NumberAfterIt()
    var
        P: TestPage "ASN Two Key List";
    begin
        Initialize();
        PutLine('A', 10000, 'a', 'X');
        PutLine('B', 20000, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.Last();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(30000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure TwoKey_HeadTypedOnNewLine_NumberFromNeighbors()
    var
        P: TestPage "ASN Two Key List";
    begin
        Initialize();
        PutLine('H1', 10000, 'a', 'X');
        PutLine('H1', 20000, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        P.New();
        P.Head.SetValue('Z');
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(15000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure TwoKey_EmptyErrorInOnValidate_StoresBlankName()
    var
        P: TestPage "ASN Two Key List";
    begin
        Initialize();
        PutLine('H1', 10, 'a', 'X');
        PutLine('H1', 20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.New();
        Hook.SetField('ERR0');
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        P.Close();
        Assert.AreEqual(15, LineNoOf(''), 'line number of the new line');
    end;

    [Test]
    procedure TwoKey_HeadFilter_NumberBetweenListedRows()
    var
        P: TestPage "ASN Two Key List";
    begin
        Initialize();
        PutLine('A', 10000, 'a', 'X');
        PutLine('B', 14000, 'b', 'X');
        PutLine('A', 30000, 'c', 'X');
        Commit();
        P.OpenEdit();
        P.Filter.SetFilter("Head Code", 'A');
        P.First();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(20000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure TwoKey_TakenNumberOtherHeadFarAway_NumberAfterSameHead()
    var
        P: TestPage "ASN Two Key List";
    begin
        Initialize();
        PutLine('', 10000, 'a', 'X');
        PutLine('', 20000, 'h', '');
        PutLine('B', 50000, 'h2', '');
        Commit();
        P.OpenEdit();
        P.Filter.SetFilter(Tag, 'X');
        P.First();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(30000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure TwoKey_TakenNumberOtherHeadBetween_IgnoresOtherHead()
    var
        P: TestPage "ASN Two Key List";
    begin
        Initialize();
        PutLine('', 10000, 'a', 'X');
        PutLine('', 20000, 'h', '');
        PutLine('', 40000, 'c', 'X');
        PutLine('B', 25000, 'h2', '');
        Commit();
        P.OpenEdit();
        P.Filter.SetFilter(Tag, 'X');
        P.First();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(30000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure TwoKey_NewTwiceMidList_SecondBlankLineNumber()
    var
        P: TestPage "ASN Two Key List";
    begin
        Initialize();
        PutLine('H1', 10000, 'a', 'X');
        PutLine('H1', 14000, 'b', '');
        PutLine('H1', 30000, 'c', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        P.Next();
        P.New();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(24666, LineNoOf('n1'), 'line number of the new line');
    end;

    local procedure Initialize()
    var
        Rows: Record "ASN Key Line";
    begin
        Hook.Reset();
        Rows.DeleteAll();
    end;

    local procedure PutLine(HeadCode: Code[10]; No: Integer; NewName: Text[30]; NewTag: Code[10])
    var
        Rows: Record "ASN Key Line";
    begin
        Rows.Init();
        Rows."Head Code" := HeadCode;
        Rows."Line No." := No;
        Rows.Name := NewName;
        Rows.Tag := NewTag;
        Rows.Insert();
    end;

    local procedure LineNoOf(LineName: Text): Integer
    var
        Rows: Record "ASN Key Line";
    begin
        Rows.SetRange(Name, LineName);
        Rows.FindFirst();
        exit(Rows."Line No.");
    end;
}
