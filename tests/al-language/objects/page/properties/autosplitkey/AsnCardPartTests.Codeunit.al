// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autosplitkey-property
// Scope: in-scope
// Fixtures used: ASN Line, ASN Head, ASN Line Hook, ASN Card, ASN Part; shared Assert (60021)
// local object: the pages set AutoSplitKey, the tables run a hook from OnValidate, and the tests commit.
// BC versions: 27.5+
// Probe: written against BC 28.5 (a ListPart on a Card page).
// Each test drives the page, closes it, and asserts the line number BC stored for the new line.
// The tests from NoRoomBetweenRows_NewRaises_PageOnRowBelow on cover the line New() starts after a line the page saved,
// and the moment a line is stored. Each asserts what the page shows at each step and the rows stored at the end, or the error a
// step raises.

codeunit 94397 "ASN Numbering Card Part"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Hook: Codeunit "ASN Line Hook";

    [Test]
    procedure NewOnFirstRow_NumberBetweenFirstAndSecond()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(12000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure NewOnSecondRow_NumberBetweenSecondAndThird()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.Next();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(22000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure NewOnLastRow_NumberAfterLast()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.Last();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(40000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure NewStraightAfterOpen_NumberBelowFirstRow()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(12000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure NewOnEmptyList_NumberSkipsTheBlankLine()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(20000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure NewAfterGoToRecord_NumberBelowThatRow()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        Rows.Get('H1', 14000);
        P.Lines.GoToRecord(Rows);
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(22000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure NewAfterLastThenPrevious_NumberBelowPreviousRow()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.Last();
        P.Lines.Previous();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(22000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure NextPastLastThenValue_NumberAfterLast()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.Last();
        P.Lines.Next();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(40000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure NextPastLastThenNew_NumberSkipsTheBlankLine()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.Last();
        P.Lines.Next();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(50000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure ValueOnEmptyListWithoutNew_FirstNumber()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(10000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure NextPastLastDeleteLastRow_NumberAfterRowAbove()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.Last();
        P.Lines.Next();
        Rows.Drop(30000);
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(24000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure TwoFilledNewLinesMidList_EachSplitsTheGap()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.Next();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Lines.New();
        P.Lines.Name.SetValue('n2');
        P.Close();
        Assert.AreEqual(22000, LineNoOf('n1'), 'line number of the new line');
        Assert.AreEqual(26000, LineNoOf('n2'), 'line number of the second new line');
    end;

    [Test]
    procedure TwoFilledNewLinesAtEnd_StepTenThousand()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.Last();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Lines.New();
        P.Lines.Name.SetValue('n2');
        P.Close();
        Assert.AreEqual(40000, LineNoOf('n1'), 'line number of the new line');
        Assert.AreEqual(50000, LineNoOf('n2'), 'line number of the second new line');
    end;

    [Test]
    procedure NewTwiceMidList_SecondBlankLineTakesTwoThirds()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.Next();
        P.Lines.New();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(24666, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure NewTwiceAtEnd_SkipsOneNumber()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.Last();
        P.Lines.New();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(50000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure FilledNewLineThenNewOnFirstRow_NumbersFromNeighbors()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.Next();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Lines.First();
        P.Lines.New();
        P.Lines.Name.SetValue('n2');
        P.Close();
        Assert.AreEqual(22000, LineNoOf('n1'), 'line number of the new line');
        Assert.AreEqual(12000, LineNoOf('n2'), 'line number of the second new line');
    end;

    [Test]
    procedure FilterHidesSecondRow_NewOnFirstRow()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.Filter.SetFilter(Tag, 'X');
        P.Lines.First();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(20000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure FilterHidesSecondRow_NewOnLastRow()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.Filter.SetFilter(Tag, 'X');
        P.Lines.Last();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(40000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure FilterHidesRowOnTheHalfway_NumberMovesUp()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Rows.Put(10000, 'a', 'X');
        Rows.Put(20000, 'b', '');
        Rows.Put(30000, 'c', 'X');
        Commit();
        P.OpenEdit();
        P.Lines.Filter.SetFilter(Tag, 'X');
        P.Lines.First();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(25000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure FilterHidesLastRow_NumberBeforeHiddenRow()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Rows.Put(10000, 'a', 'X');
        Rows.Put(14000, 'b', 'X');
        Rows.Put(30000, 'c', '');
        Commit();
        P.OpenEdit();
        P.Lines.Filter.SetFilter(Tag, 'X');
        P.Lines.Last();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(24000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure FilterHidesEveryRow_NumberBetweenStoredRows()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Rows.Put(10000, 'a', '');
        Rows.Put(30000, 'c', '');
        Commit();
        P.OpenEdit();
        P.Lines.Filter.SetFilter(Tag, 'X');
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(20000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure ActionUpdateOnly_NumberBelowCurrentRow()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.Next();
        Hook.SetAction('UPD');
        P.Lines.RunCmd.Invoke();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(22000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure ActionFindSet_NumberBelowFirstRow()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.Next();
        Hook.SetAction('FINDSET');
        P.Lines.RunCmd.Invoke();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(12000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure ActionFindLast_NumberAfterLast()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.Next();
        Hook.SetAction('FINDLAST');
        P.Lines.RunCmd.Invoke();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(40000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure ActionGetSecondRow_NumberBelowSecondRow()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.First();
        Hook.SetAction('GET14');
        P.Lines.RunCmd.Invoke();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(22000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure ActionNext_NumberBelowNextRow()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.Next();
        Hook.SetAction('NEXT');
        P.Lines.RunCmd.Invoke();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(40000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure ActionUpdateThenFindSet_NumberBelowFirstRow()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.Next();
        Hook.SetAction('UPD,FINDSET');
        P.Lines.RunCmd.Invoke();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(12000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure ActionUpdateThenFindLast_NumberAfterLast()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.Next();
        Hook.SetAction('UPD,FINDLAST');
        P.Lines.RunCmd.Invoke();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(40000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure ActionFindLastThenUpdate_NumberAfterLast()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.Next();
        Hook.SetAction('FINDLAST,UPD');
        P.Lines.RunCmd.Invoke();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(40000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure ActionInsertsRowBelow_NumberBetweenCurrentAndIt()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.Next();
        Hook.SetAction('INS 16000');
        P.Lines.RunCmd.Invoke();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(15000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure ActionInsertsRowBelowAndUpdates_NumberBetweenCurrentAndIt()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.Next();
        Hook.SetAction('INS 16000,UPD');
        P.Lines.RunCmd.Invoke();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(15000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure ActionInsertsRowAfterLast_NumberBetweenLastAndIt()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.Last();
        Hook.SetAction('INS 35000');
        P.Lines.RunCmd.Invoke();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(32500, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure ActionInsertsRowAfterLastAndUpdates_NumberBetweenLastAndIt()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.Last();
        Hook.SetAction('INS 35000,UPD');
        P.Lines.RunCmd.Invoke();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(32500, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure ActionDeletesCurrentRow_NewLineNumber()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.Next();
        Hook.SetAction('DELCUR');
        P.Lines.RunCmd.Invoke();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(40000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure ActionDeletesCurrentRowAndUpdates_NewLineNumber()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.Next();
        Hook.SetAction('DELCUR,UPD');
        P.Lines.RunCmd.Invoke();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(40000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure ActionDeletesLastRow_NumberAfterCurrentRow()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.Last();
        Hook.SetAction('DEL 30000');
        P.Lines.RunCmd.Invoke();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(24000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure ActionDeletesRowBelow_NumberAfterCurrentRow()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.Next();
        Hook.SetAction('DEL 30000');
        P.Lines.RunCmd.Invoke();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(24000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure ActionFillsEmptyList_NewLineNumber()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        Hook.SetAction('LOAD');
        P.Lines.RunCmd.Invoke();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(40000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure ActionFillsEmptyListThenUpdate_NewLineNumber()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        Hook.SetAction('LOAD,UPD');
        P.Lines.RunCmd.Invoke();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(40000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure ActionFillsEmptyListUpdateFindSet_NumberBetweenTheRows()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        Hook.SetAction('LOAD,UPD,FINDSET');
        P.Lines.RunCmd.Invoke();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(15000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure ActionFillsEmptyListFindSet_NumberBetweenTheRows()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        Hook.SetAction('LOAD,FINDSET');
        P.Lines.RunCmd.Invoke();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(15000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure ActionFillsEmptyListFindLast_NumberAfterLast()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        Hook.SetAction('LOAD,UPD,FINDLAST');
        P.Lines.RunCmd.Invoke();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(30000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure CodeDeletesRowAboveAfterNew_NumberFromNextStoredRow()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.Next();
        P.Lines.New();
        Rows.Drop(14000);
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(20000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure CodeDeletesRowBelowAfterNew_NumberWithoutUpperRow()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.Next();
        P.Lines.New();
        Rows.Drop(30000);
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(24000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure CodeInsertsRowBelowAfterNew_NumberIgnoresIt()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.Next();
        P.Lines.New();
        Rows.Put(16000, 'i', 'X');
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(22000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure NewAtEndCodeDeletesLastRow_NumberFromRowAbove()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.Last();
        P.Lines.New();
        Rows.Drop(30000);
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(24000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure NewAtEndCodeInsertsRowAfter_NumberIgnoresIt()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.Last();
        P.Lines.New();
        Rows.Put(35000, 'i', 'X');
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(40000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure OnValidateDeletesRowAbove_NumberFromNextStoredRow()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.Next();
        P.Lines.New();
        Hook.SetField('DEL 14000');
        P.Lines.Name.SetValue('n1');
        P.Lines.Tag.SetValue('X');
        P.Close();
        Assert.AreEqual(20000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure OnValidateDeletesRowBelow_NumberWithoutUpperRow()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.Next();
        P.Lines.New();
        Hook.SetField('DEL 30000');
        P.Lines.Name.SetValue('n1');
        P.Lines.Tag.SetValue('X');
        P.Close();
        Assert.AreEqual(24000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure OnValidateInsertsRowBelow_NumberIgnoresIt()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.Next();
        P.Lines.New();
        Hook.SetField('INS 16000');
        P.Lines.Name.SetValue('n1');
        P.Lines.Tag.SetValue('X');
        P.Close();
        Assert.AreEqual(22000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure NewAtEndOnValidateDeletesLastRow_NumberFromRowAbove()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.Last();
        P.Lines.New();
        Hook.SetField('DEL 30000');
        P.Lines.Name.SetValue('n1');
        P.Lines.Tag.SetValue('X');
        P.Close();
        Assert.AreEqual(24000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure NewAtEndOnValidateInsertsRowAfter_NumberIgnoresIt()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.Last();
        P.Lines.New();
        Hook.SetField('INS 35000');
        P.Lines.Name.SetValue('n1');
        P.Lines.Tag.SetValue('X');
        P.Close();
        Assert.AreEqual(40000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure OnValidateDeletesOnlyRow_NewLineNumber()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Rows.Put(10000, 'a', 'X');
        Commit();
        P.OpenEdit();
        P.Lines.Last();
        P.Lines.New();
        Hook.SetField('DEL 10000');
        P.Lines.Name.SetValue('n1');
        P.Lines.Tag.SetValue('X');
        P.Close();
        Assert.AreEqual(10000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure OnValidateDeletesRowAboveFirstGap_NewLineNumber()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.New();
        Hook.SetField('DEL 10000');
        P.Lines.Name.SetValue('n1');
        P.Lines.Tag.SetValue('X');
        P.Close();
        Assert.AreEqual(7000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure OnValidateDeletesRowAboveAndUpdatesPage_NewLineNumber()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.Next();
        P.Lines.New();
        Hook.SetField('DEL 14000');
        Hook.SetPageUpdate();
        P.Lines.Name.SetValue('n1');
        P.Lines.Tag.SetValue('X');
        P.Close();
        Assert.AreEqual(22000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure OnValidateInsertsRowBelowAndUpdatesPage_NewLineNumber()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.Next();
        P.Lines.New();
        Hook.SetField('INS 16000');
        Hook.SetPageUpdate();
        P.Lines.Name.SetValue('n1');
        P.Lines.Tag.SetValue('X');
        P.Close();
        Assert.AreEqual(22000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure SecondValueDeletesRowAbove_NumberAlreadyFixed()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.Next();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        Rows.Drop(14000);
        P.Lines.Tag.SetValue('X');
        P.Close();
        Assert.AreEqual(22000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure SecondValueDeletesRowBelow_NumberAlreadyFixed()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.Next();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        Rows.Drop(30000);
        P.Lines.Tag.SetValue('X');
        P.Close();
        Assert.AreEqual(22000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure SecondValueInsertsRowBelow_NumberAlreadyFixed()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.Next();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        Rows.Put(16000, 'i', 'X');
        P.Lines.Tag.SetValue('X');
        P.Close();
        Assert.AreEqual(22000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure NewBetweenRowsTenApart_NumberIsHalfway()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Lines.Tag.SetValue('X');
        P.Close();
        Assert.AreEqual(15, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure NewThreeTimesMidList_ThirdBlankLineNumber()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.Next();
        P.Lines.New();
        P.Lines.New();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(26000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure NewThreeTimesAtEnd_SkipsTwoNumbers()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.Last();
        P.Lines.New();
        P.Lines.New();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(60000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure NewTwiceOnFirstRow_SecondBlankLineNumber()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.New();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(12666, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure NewTwiceOnEmptyList_SkipsTwoNumbers()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        P.Lines.New();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(30000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure NewThreeTimesOnEmptyList_SkipsThreeNumbers()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        P.Lines.New();
        P.Lines.New();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(40000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure NewTwiceBetweenRowsTenApart_SecondBlankLineNumber()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.New();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(16, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure BlankLineThenNewOnFirstRow_NumberBelowFirstRow()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.Next();
        P.Lines.New();
        P.Lines.First();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(12000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure BlankLineThenPreviousNew_CountsBothBlankLines()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.Next();
        P.Lines.New();
        P.Lines.Previous();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(19333, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure NextPastLastThenNewTwice_SkipsTwoNumbers()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.Last();
        P.Lines.Next();
        P.Lines.New();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(60000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure HiddenRowOnHalfwayWithGapAfter_NumberHalvesAgain()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Rows.Put(10000, 'a', 'X');
        Rows.Put(20000, 'h', '');
        Rows.Put(40000, 'c', 'X');
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.Filter.SetFilter(Tag, 'X');
        P.Lines.First();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(30000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure TwoHiddenRowsInGap_NumberBeforeSecondHidden()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Rows.Put(10000, 'a', 'X');
        Rows.Put(20000, 'h', '');
        Rows.Put(25000, 'h2', '');
        Rows.Put(30000, 'c', 'X');
        Commit();
        P.OpenEdit();
        P.Lines.Filter.SetFilter(Tag, 'X');
        P.Lines.First();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(22500, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure HiddenRowsOnConsecutiveNumbers_NumberAfterLast()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(11, 'h', '');
        Rows.Put(12, 'c', 'X');
        Commit();
        P.OpenEdit();
        P.Lines.Filter.SetFilter(Tag, 'X');
        P.Lines.First();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(10012, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure HiddenRowOnNextNumberAtEnd_NumberAfterIt()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Rows.Put(10000, 'a', 'X');
        Rows.Put(20000, 'b', 'X');
        Rows.Put(30000, 'h', '');
        Commit();
        P.OpenEdit();
        P.Lines.Filter.SetFilter(Tag, 'X');
        P.Lines.Last();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(40000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure TwoHiddenRowsAtEnd_NumberAfterBoth()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Rows.Put(10000, 'a', 'X');
        Rows.Put(20000, 'b', 'X');
        Rows.Put(30000, 'h', '');
        Rows.Put(40000, 'h2', '');
        Commit();
        P.OpenEdit();
        P.Lines.Filter.SetFilter(Tag, 'X');
        P.Lines.Last();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(50000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure HiddenRowsAtEndFarApart_NumberAfterTheLast()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Rows.Put(10000, 'a', 'X');
        Rows.Put(20000, 'b', 'X');
        Rows.Put(30000, 'h', '');
        Rows.Put(90000, 'h2', '');
        Commit();
        P.OpenEdit();
        P.Lines.Filter.SetFilter(Tag, 'X');
        P.Lines.Last();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(100000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure CodeInsertsRowOnTheNumber_NumberHalvesBelowIt()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.Next();
        P.Lines.New();
        Rows.Put(22000, 'i', 'X');
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(26000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure CodeInsertsRowOnTheNumberAtEnd_NumberAfterIt()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.Last();
        P.Lines.New();
        Rows.Put(40000, 'i', 'X');
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(50000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure CodeInsertsRowOnTheNumberOfEmptyList_NumberAfterIt()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        P.Lines.New();
        Rows.Put(20000, 'i', 'X');
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(30000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure OnValidateInsertsRowOnTheNumber_NumberHalvesBelowIt()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.Next();
        P.Lines.New();
        Hook.SetField('INS 22000');
        P.Lines.Name.SetValue('n1');
        P.Lines.Tag.SetValue('X');
        P.Close();
        Assert.AreEqual(26000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure CodeReplacesRowAboveAfterNew_NumberFromNextStoredRow()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.Next();
        P.Lines.New();
        Rows.Drop(14000);
        Rows.Put(12000, 'i', 'X');
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(20000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure CodeReplacesRowBelowAfterNew_NumberHalvesBelowTheInsert()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Rows.Put(10000, 'a', 'X');
        Rows.Put(14000, 'b', 'X');
        Rows.Put(20000, 'c', 'X');
        Rows.Put(30000, 'd', 'X');
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.Next();
        P.Lines.New();
        Rows.Drop(20000);
        Rows.Put(22000, 'i', 'X');
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(26000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure CodeDeletesRowBelowWithMoreRows_NumberUsesRowAfterIt()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Rows.Put(10000, 'a', 'X');
        Rows.Put(14000, 'b', 'X');
        Rows.Put(20000, 'c', 'X');
        Rows.Put(30000, 'd', 'X');
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.Next();
        P.Lines.New();
        Rows.Drop(20000);
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(22000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure CodeDeletesBothNeighborsAfterNew_NumberFromFirstRow()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.Next();
        P.Lines.New();
        Rows.Drop(14000);
        Rows.Drop(30000);
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(20000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure CodeDeletesEveryRowAfterNew_FirstNumber()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.Next();
        P.Lines.New();
        Rows.Drop(10000);
        Rows.Drop(14000);
        Rows.Drop(30000);
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(10000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure FilteredListCodeDeletesRowAbove_NumberFromRowBeforeIt()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Rows.Put(10000, 'a', 'X');
        Rows.Put(14000, 'h', '');
        Rows.Put(20000, 'b', 'X');
        Rows.Put(30000, 'c', 'X');
        Commit();
        P.OpenEdit();
        P.Lines.Filter.SetFilter(Tag, 'X');
        Rows.Get('H1', 20000);
        P.Lines.GoToRecord(Rows);
        P.Lines.New();
        Rows.Drop(20000);
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(20000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure CodeDeletesRowAboveThenPageUpdate_NewLineNumber()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.Next();
        P.Lines.New();
        Rows.Drop(14000);
        Hook.SetPageUpdate();
        P.Lines.Name.SetValue('n1');
        P.Lines.Tag.SetValue('X');
        P.Close();
        Assert.AreEqual(22000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure OnValidateDeletesRowBelowThenPageUpdate_NewLineNumber()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.Next();
        P.Lines.New();
        Hook.SetField('DEL 30000');
        Hook.SetPageUpdate();
        P.Lines.Name.SetValue('n1');
        P.Lines.Tag.SetValue('X');
        P.Close();
        Assert.AreEqual(22000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure PageUpdateInValidation_NumberBetweenNeighbors()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.Next();
        P.Lines.New();
        Hook.SetPageUpdate();
        P.Lines.Name.SetValue('n1');
        P.Lines.Tag.SetValue('X');
        P.Close();
        Assert.AreEqual(22000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure ActionFillsEmptyListTwoNewLines_EachSplitsTheGap()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        Hook.SetAction('LOAD,UPD,FINDSET');
        P.Lines.RunCmd.Invoke();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Lines.New();
        P.Lines.Name.SetValue('n2');
        P.Close();
        Assert.AreEqual(15000, LineNoOf('n1'), 'line number of the new line');
        Assert.AreEqual(17500, LineNoOf('n2'), 'line number of the second new line');
    end;

    [Test]
    procedure ActionFillsEmptyListNewTwice_SecondBlankLineNumber()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        Hook.SetAction('LOAD,UPD,FINDSET');
        P.Lines.RunCmd.Invoke();
        P.Lines.New();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(16666, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure ActionFillsEmptyListThenFirst_NumberBetweenTheRows()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        Hook.SetAction('LOAD,UPD');
        P.Lines.RunCmd.Invoke();
        P.Lines.First();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(15000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure ActionFillsEmptyListValueWithoutNew_NumberAfterLast()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        Hook.SetAction('LOAD,UPD');
        P.Lines.RunCmd.Invoke();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(30000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure ActionFillsEmptyListNewTwice_SkipsNumbers()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        Hook.SetAction('LOAD,UPD');
        P.Lines.RunCmd.Invoke();
        P.Lines.New();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(50000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure NextPastLastActionUpdateThenNew_NewLineNumber()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.Last();
        P.Lines.Next();
        Hook.SetAction('UPD');
        P.Lines.RunCmd.Invoke();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(50000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure NextPastLastActionGetRowThenNew_NumberBelowThatRow()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.Last();
        P.Lines.Next();
        Hook.SetAction('GET14');
        P.Lines.RunCmd.Invoke();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(22000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure ActionInsertsRowAbove_NumberBelowCurrentRow()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.Next();
        Hook.SetAction('INS 12000');
        P.Lines.RunCmd.Invoke();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(22000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure ActionDeletesEveryRow_NewLineNumber()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.Next();
        Hook.SetAction('DEL 10000,DEL 14000,DEL 30000,UPD');
        P.Lines.RunCmd.Invoke();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(20000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure EmptyErrorInOnValidate_BetweenRowsTenApart_StoresBlankName()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.Lines.New();
        Hook.SetField('ERR0');
        P.Lines.Name.SetValue('n1');
        P.Lines.Tag.SetValue('X');
        P.Close();
        Assert.AreEqual(15, LineNoOf(''), 'line number of the new line');
    end;

    [Test]
    procedure EmptyErrorInOnValidate_MidList_StoresBlankName()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.Next();
        P.Lines.New();
        Hook.SetField('ERR0');
        P.Lines.Name.SetValue('n1');
        P.Lines.Tag.SetValue('X');
        P.Close();
        Assert.AreEqual(22000, LineNoOf(''), 'line number of the new line');
    end;

    [Test]
    procedure EmptyErrorInOnValidate_AtEnd_StoresBlankName()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.Last();
        P.Lines.New();
        Hook.SetField('ERR0');
        P.Lines.Name.SetValue('n1');
        P.Lines.Tag.SetValue('X');
        P.Close();
        Assert.AreEqual(40000, LineNoOf(''), 'line number of the new line');
    end;

    [Test]
    procedure EmptyErrorInOnValidate_EmptyList_StoresBlankName()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        P.Lines.New();
        Hook.SetField('ERR0');
        P.Lines.Name.SetValue('n1');
        P.Lines.Tag.SetValue('X');
        P.Close();
        Assert.AreEqual(20000, LineNoOf(''), 'line number of the new line');
    end;

    [Test]
    procedure NewTwiceThenPreviousValue_FirstBlankLineNumber()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.Next();
        P.Lines.New();
        P.Lines.New();
        P.Lines.Previous();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(19333, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure NewPreviousNextThenValue_NewLineNumber()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.Next();
        P.Lines.New();
        P.Lines.Previous();
        P.Lines.Next();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(22000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure NewPreviousNewTwice_NewLineNumber()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.Next();
        P.Lines.New();
        P.Lines.Previous();
        P.Lines.New();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(22000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure NewThenNextThenValue_NewLineNumber()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.Next();
        P.Lines.New();
        P.Lines.Next();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(22000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure TakenNumberWithoutRoom_NumberAfterLastRow()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(11, 'h', '');
        Rows.Put(12, 'c', 'X');
        Rows.Put(50000, 'h2', '');
        Commit();
        P.OpenEdit();
        P.Lines.Filter.SetFilter(Tag, 'X');
        P.Lines.First();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(60000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure CodeFillsTheGapAfterNew_NumberAfterLastRow()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Rows.Put(50000, 'c', 'X');
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.New();
        Rows.Put(15, 'i', 'X');
        Rows.Put(16, 'i', 'X');
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(60000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure HiddenRowsOnHalfwayAndQuarter_NumberHalvesAgain()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Rows.Put(10000, 'a', 'X');
        Rows.Put(20000, 'h', '');
        Rows.Put(22500, 'h2', '');
        Rows.Put(30000, 'c', 'X');
        Commit();
        P.OpenEdit();
        P.Lines.Filter.SetFilter(Tag, 'X');
        P.Lines.First();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(21250, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure CodeInsertsOnTheNumberAndAfter_NumberHalvesToUpperRow()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Rows.Put(10000, 'a', 'X');
        Rows.Put(20000, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.New();
        Rows.Put(15000, 'i', 'X');
        Rows.Put(30000, 'i', 'X');
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(17500, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure HiddenRowOnNumberAtEndWithNextAdjacent_NumberAfterLast()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Rows.Put(10000, 'a', 'X');
        Rows.Put(30000, 'h', '');
        Rows.Put(20000, 'b', 'X');
        Rows.Put(30001, 'h2', '');
        Commit();
        P.OpenEdit();
        P.Lines.Filter.SetFilter(Tag, 'X');
        P.Lines.Last();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(40001, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure CodeDeletesRowBelowThenPageUpdate_NewLineNumber()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.Next();
        P.Lines.New();
        Rows.Drop(30000);
        Hook.SetPageUpdate();
        P.Lines.Name.SetValue('n1');
        P.Lines.Tag.SetValue('X');
        P.Close();
        Assert.AreEqual(22000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure CodeInsertsOnTheNumberThenPageUpdate_NewLineNumber()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.Next();
        P.Lines.New();
        Rows.Put(22000, 'i', 'X');
        Hook.SetPageUpdate();
        P.Lines.Name.SetValue('n1');
        P.Lines.Tag.SetValue('X');
        P.Close();
        Assert.AreEqual(26000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure NextPastLastDeleteEveryRow_FirstNumber()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Lines.Last();
        P.Lines.Next();
        Rows.Drop(10000);
        Rows.Drop(14000);
        Rows.Drop(30000);
        P.Lines.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(10000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure NoRoomBetweenRows_NewRaises_PageOnRowBelow()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(11, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.Lines.First();
        asserterror P.Lines.New();
        Assert.ExpectedError('The line cannot be split.');
        AssertShown('11', 'b', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        Assert.AreEqual(2, Rows.Count(), 'stored rows after this step');
        P.Close();
        AssertStored('H1/10:a H1/11:b');
    end;

    [Test]
    procedure NoRoomBetweenRows_NextFromRowBelow_BlankLine()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(11, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.Lines.First();
        asserterror P.Lines.New();
        Assert.ExpectedError('The line cannot be split.');
        AssertShown('11', 'b', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Lines.Next();
        AssertShown('0', '', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Lines.Next();
        AssertShown('0', '', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Close();
        AssertStored('H1/10:a H1/11:b');
    end;

    [Test]
    procedure NoRoomBetweenRows_ValueGoesToRowBelow()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(11, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.Lines.First();
        asserterror P.Lines.New();
        Assert.ExpectedError('The line cannot be split.');
        P.Lines.Name.SetValue('n1');
        AssertShown('11', 'n1', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Close();
        AssertStored('H1/10:a H1/11:n1');
    end;

    [Test]
    procedure RoomForOneLine_NewRolledBack_ValueTakesTheNumber()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(12, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.Lines.First();
        asserterror begin
            P.Lines.New();
            Error('fine');
        end;
        Assert.ExpectedError('fine');
        AssertShown('0', '', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Lines.Name.SetValue('n1');
        AssertShown('0', 'n1', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Close();
        AssertStored('H1/10:a H1/11:n1 H1/12:b');
    end;

    [Test]
    procedure RoomForOneLine_SecondNewRaises_PageOnRowBelow()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(12, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.Lines.First();
        asserterror begin
            P.Lines.New();
            Error('fine');
        end;
        Assert.ExpectedError('fine');
        asserterror P.Lines.New();
        Assert.ExpectedError('The line cannot be split.');
        AssertShown('12', 'b', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        Assert.AreEqual(2, Rows.Count(), 'stored rows after this step');
        P.Close();
        AssertStored('H1/10:a H1/12:b');
    end;

    [Test]
    procedure RoomForOneLine_SecondNewRaises_ValueGoesToRowBelow()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(12, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.Lines.First();
        asserterror begin
            P.Lines.New();
            Error('fine');
        end;
        Assert.ExpectedError('fine');
        asserterror P.Lines.New();
        Assert.ExpectedError('The line cannot be split.');
        P.Lines.Name.SetValue('n1');
        AssertShown('12', 'n1', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Close();
        AssertStored('H1/10:a H1/12:n1');
    end;

    [Test]
    procedure RoomForOneLine_NewAfterTypedLineRaises_LineRolledBack()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(12, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.Lines.First();
        asserterror begin
            P.Lines.New();
            Error('fine');
        end;
        Assert.ExpectedError('fine');
        P.Lines.Name.SetValue('n1');
        asserterror P.Lines.New();
        Assert.ExpectedError('The line cannot be split.');
        AssertShown('12', 'b', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        Assert.AreEqual(2, Rows.Count(), 'stored rows after this step');
        P.Close();
        AssertStored('H1/10:a H1/12:b');
    end;

    [Test]
    procedure RoomForTwoLines_ThirdNewRaises_PageOnRowBelow()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(13, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.Lines.First();
        asserterror begin
            P.Lines.New();
            Error('fine');
        end;
        Assert.ExpectedError('fine');
        asserterror begin
            P.Lines.New();
            Error('fine');
        end;
        Assert.ExpectedError('fine');
        asserterror P.Lines.New();
        Assert.ExpectedError('The line cannot be split.');
        AssertShown('13', 'b', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Close();
        AssertStored('H1/10:a H1/13:b');
    end;

    [Test]
    procedure RoomForTwoLines_SecondBlankLineTakesTheSecondNumber()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(13, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.Lines.First();
        asserterror begin
            P.Lines.New();
            Error('fine');
        end;
        Assert.ExpectedError('fine');
        asserterror begin
            P.Lines.New();
            Error('fine');
        end;
        Assert.ExpectedError('fine');
        P.Lines.Name.SetValue('n1');
        AssertShown('0', 'n1', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Close();
        AssertStored('H1/10:a H1/12:n1 H1/13:b');
    end;

    [Test]
    procedure EmptyListValueWithoutNew_WhenTheRowIsStored()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        P.Lines.Name.SetValue('n1');
        AssertShown('10000', 'n1', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        Assert.AreEqual(1, Rows.Count(), 'stored rows after this step');
        P.Lines.Tag.SetValue('X');
        AssertShown('10000', 'n1', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        Assert.AreEqual(1, Rows.Count(), 'stored rows after this step');
        P.Close();
        AssertStored('H1/10000:n1');
    end;

    [Test]
    procedure EmptyListOtherFieldWithoutNew_WhenTheRowIsStored()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        P.Lines.Tag.SetValue('X');
        AssertShown('10000', '', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        Assert.AreEqual(1, Rows.Count(), 'stored rows after this step');
        P.Lines.Name.SetValue('n1');
        AssertShown('10000', 'n1', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        Assert.AreEqual(1, Rows.Count(), 'stored rows after this step');
        P.Close();
        AssertStored('H1/10000:n1');
    end;

    [Test]
    procedure EmptyListValueAfterNew_WhenTheRowIsStored()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        asserterror begin
            P.Lines.New();
            Error('fine');
        end;
        Assert.ExpectedError('fine');
        P.Lines.Name.SetValue('n1');
        AssertShown('0', 'n1', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        Assert.AreEqual(0, Rows.Count(), 'stored rows after this step');
        P.Lines.Tag.SetValue('X');
        AssertShown('20000', 'n1', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        Assert.AreEqual(1, Rows.Count(), 'stored rows after this step');
        P.Close();
        AssertStored('H1/20000:n1');
    end;

    [Test]
    procedure EmptyListValueAfterNewTwice_WhenTheRowIsStored()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        asserterror begin
            P.Lines.New();
            Error('fine');
        end;
        Assert.ExpectedError('fine');
        asserterror begin
            P.Lines.New();
            Error('fine');
        end;
        Assert.ExpectedError('fine');
        P.Lines.Name.SetValue('n1');
        AssertShown('0', 'n1', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        Assert.AreEqual(0, Rows.Count(), 'stored rows after this step');
        P.Lines.Tag.SetValue('X');
        AssertShown('30000', 'n1', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        Assert.AreEqual(1, Rows.Count(), 'stored rows after this step');
        P.Close();
        AssertStored('H1/30000:n1');
    end;

    [Test]
    procedure ValueAfterNextPastLast_WhenTheRowIsStored()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Rows.Put(10000, 'a', 'X');
        Commit();
        P.OpenEdit();
        P.Lines.Last();
        P.Lines.Next();
        P.Lines.Name.SetValue('n1');
        AssertShown('0', 'n1', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        Assert.AreEqual(1, Rows.Count(), 'stored rows after this step');
        P.Lines.Tag.SetValue('X');
        AssertShown('20000', 'n1', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        Assert.AreEqual(2, Rows.Count(), 'stored rows after this step');
        P.Close();
        AssertStored('H1/10000:a H1/20000:n1');
    end;

    [Test]
    procedure ValueAfterNewAtEnd_WhenTheRowIsStored()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Rows.Put(10000, 'a', 'X');
        Commit();
        P.OpenEdit();
        P.Lines.Last();
        asserterror begin
            P.Lines.New();
            Error('fine');
        end;
        Assert.ExpectedError('fine');
        P.Lines.Name.SetValue('n1');
        AssertShown('0', 'n1', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        Assert.AreEqual(1, Rows.Count(), 'stored rows after this step');
        P.Lines.Tag.SetValue('X');
        AssertShown('20000', 'n1', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        Assert.AreEqual(2, Rows.Count(), 'stored rows after this step');
        P.Close();
        AssertStored('H1/10000:a H1/20000:n1');
    end;

    [Test]
    procedure EmptyListLineRolledBack_ItsNumberStillCounts()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        P.Lines.Name.SetValue('n1');
        AssertShown('10000', 'n1', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        Assert.AreEqual(1, Rows.Count(), 'stored rows after this step');
        asserterror begin
            P.Lines.New();
            Error('fine');
        end;
        Assert.ExpectedError('fine');
        P.Lines.Name.SetValue('n2');
        AssertShown('0', 'n2', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        Assert.AreEqual(0, Rows.Count(), 'stored rows after this step');
        P.Close();
        AssertStored('H1/20000:n2');
    end;

    [Test]
    procedure EmptyListKeyTypedWithoutNew_WhenTheRowIsStored()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        P.Lines."Line No.".SetValue(7);
        AssertShown('7', '', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        Assert.AreEqual(0, Rows.Count(), 'stored rows after this step');
        P.Lines.Name.SetValue('n1');
        AssertShown('7', 'n1', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        Assert.AreEqual(1, Rows.Count(), 'stored rows after this step');
        P.Close();
        AssertStored('H1/7:n1');
    end;

    [Test]
    procedure LineSavedByNew_NextLineBetweenItAndRowBelow()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Lines.New();
        P.Lines.Name.SetValue('n2');
        AssertShown('0', 'n2', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Close();
        AssertStored('H1/10:a H1/15:n1 H1/17:n2 H1/20:b');
    end;

    [Test]
    procedure ThreeLinesInARowMidList_EachSplitsTheRestOfTheGap()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Lines.New();
        P.Lines.Name.SetValue('n2');
        P.Lines.New();
        P.Lines.Name.SetValue('n3');
        AssertShown('0', 'n3', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Close();
        AssertStored('H1/10:a H1/15:n1 H1/17:n2 H1/18:n3 H1/20:b');
    end;

    [Test]
    procedure ThreeLinesInARowAtEnd_StepTenThousand()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.Lines.Last();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Lines.New();
        P.Lines.Name.SetValue('n2');
        P.Lines.New();
        P.Lines.Name.SetValue('n3');
        AssertShown('0', 'n3', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Close();
        AssertStored('H1/10:a H1/20:b H1/10020:n1 H1/20020:n2 H1/30020:n3');
    end;

    [Test]
    procedure NoRoomAfterSavedLine_NewRaises_PageOnRowBelow()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(12, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Lines.Tag.SetValue('X');
        AssertShown('11', 'n1', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        Commit();
        asserterror P.Lines.New();
        Assert.ExpectedError('The line cannot be split.');
        AssertShown('12', 'b', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Lines.Next();
        AssertShown('0', '', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Close();
        AssertStored('H1/10:a H1/11:n1 H1/12:b');
    end;

    [Test]
    procedure NoRoomAfterSavedLine_ValueGoesToRowBelow()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(12, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Lines.Tag.SetValue('X');
        Commit();
        asserterror P.Lines.New();
        Assert.ExpectedError('The line cannot be split.');
        P.Lines.Name.SetValue('z');
        AssertShown('12', 'z', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Close();
        AssertStored('H1/10:a H1/11:n1 H1/12:z');
    end;

    [Test]
    procedure NoRoomAfterSavedLine_PreviousTwice()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(12, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Lines.Tag.SetValue('X');
        Commit();
        asserterror P.Lines.New();
        Assert.ExpectedError('The line cannot be split.');
        P.Lines.Previous();
        AssertShown('11', 'n1', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Lines.Previous();
        AssertShown('10', 'a', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Close();
        AssertStored('H1/10:a H1/11:n1 H1/12:b');
    end;

    [Test]
    procedure SavedLine_NextTwice()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Lines.Tag.SetValue('X');
        AssertShown('15', 'n1', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Lines.Next();
        AssertShown('20', 'b', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Lines.Next();
        AssertShown('0', '', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Close();
        AssertStored('H1/10:a H1/15:n1 H1/20:b');
    end;

    [Test]
    procedure SavedLine_PreviousTwice()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Lines.Tag.SetValue('X');
        P.Lines.Previous();
        AssertShown('10', 'a', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Lines.Previous();
        AssertShown('10', 'a', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Close();
        AssertStored('H1/10:a H1/15:n1 H1/20:b');
    end;

    [Test]
    procedure SavedLine_FirstThenNextTwice()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Lines.Tag.SetValue('X');
        P.Lines.First();
        AssertShown('10', 'a', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Lines.Next();
        AssertShown('15', 'n1', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Lines.Next();
        AssertShown('20', 'b', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Close();
        AssertStored('H1/10:a H1/15:n1 H1/20:b');
    end;

    [Test]
    procedure SavedLine_LastThenPreviousTwice()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Lines.Tag.SetValue('X');
        P.Lines.Last();
        AssertShown('20', 'b', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Lines.Previous();
        AssertShown('15', 'n1', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Lines.Previous();
        AssertShown('10', 'a', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Close();
        AssertStored('H1/10:a H1/15:n1 H1/20:b');
    end;

    [Test]
    procedure SavedLine_NextThenNew_NumberAfterThatRow()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Lines.Tag.SetValue('X');
        P.Lines.Next();
        P.Lines.New();
        P.Lines.Name.SetValue('n2');
        AssertShown('0', 'n2', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Close();
        AssertStored('H1/10:a H1/15:n1 H1/20:b H1/10020:n2');
    end;

    [Test]
    procedure SavedLine_PreviousThenNew_NumberBelowThatRow()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Lines.Tag.SetValue('X');
        P.Lines.Previous();
        P.Lines.New();
        P.Lines.Name.SetValue('n2');
        AssertShown('0', 'n2', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Close();
        AssertStored('H1/10:a H1/12:n2 H1/15:n1 H1/20:b');
    end;

    [Test]
    procedure SavedLine_FirstThenNew_NumberBelowFirstRow()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Lines.Tag.SetValue('X');
        P.Lines.First();
        P.Lines.New();
        P.Lines.Name.SetValue('n2');
        AssertShown('0', 'n2', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Close();
        AssertStored('H1/10:a H1/12:n2 H1/15:n1 H1/20:b');
    end;

    [Test]
    procedure SavedLine_LastThenNew_NumberAfterLast()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Lines.Tag.SetValue('X');
        P.Lines.Last();
        P.Lines.New();
        P.Lines.Name.SetValue('n2');
        AssertShown('0', 'n2', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Close();
        AssertStored('H1/10:a H1/15:n1 H1/20:b H1/10020:n2');
    end;

    [Test]
    procedure SavedLine_ActionUpdateFalse_ThenNew()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Lines.Tag.SetValue('X');
        Hook.SetAction('UPD');
        P.Lines.RunCmd.Invoke();
        AssertShown('15', 'n1', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Lines.New();
        P.Lines.Name.SetValue('n2');
        AssertShown('0', 'n2', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Close();
        AssertStored('H1/10:a H1/15:n1 H1/17:n2 H1/20:b');
    end;

    [Test]
    procedure SavedLine_CodeStoresTheNextNumber_ThenNew()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Lines.Tag.SetValue('X');
        Rows.Put(17, 'i', 'X');
        Commit();
        P.Lines.New();
        P.Lines.Name.SetValue('n2');
        AssertShown('17', 'n2', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Close();
        AssertStored('H1/10:a H1/15:n1 H1/17:n2 H1/20:b');
    end;

    [Test]
    procedure SavedLine_CodeDeletesIt_ThenNew()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Lines.Tag.SetValue('X');
        Rows.SetRange(Name, 'n1');
        Rows.DeleteAll();
        Commit();
        P.Lines.New();
        asserterror P.Lines.Name.SetValue('n2');
        Assert.ExpectedError('Validation error for Field: Name,  Message = ''This field cannot be validated since the key fields are not valid.''');
    end;

    [Test]
    procedure LineWithTypedKeyAboveTheRows_NextLineBelowTheRow()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.New();
        P.Lines."Line No.".SetValue(5);
        P.Lines.Name.SetValue('n1');
        P.Lines.New();
        P.Lines.Name.SetValue('n2');
        AssertShown('0', 'n2', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Close();
        AssertStored('H1/5:n1 H1/10:a H1/12:n2 H1/20:b');
    end;

    [Test]
    procedure LineWithTypedKeyBelowTheNextRow_ThenNew()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.New();
        P.Lines."Line No.".SetValue(25);
        P.Lines.Name.SetValue('n1');
        P.Lines.Tag.SetValue('X');
        Commit();
        asserterror P.Lines.New();
        Assert.ExpectedError('The line cannot be split.');
        AssertShown('20', 'b', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Close();
        AssertStored('H1/10:a H1/20:b H1/25:');
    end;

    [Test]
    procedure EmptyListThreeLinesInARow_StepTenThousand()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        P.Lines.Name.SetValue('n1');
        P.Lines.New();
        P.Lines.Name.SetValue('n2');
        P.Lines.New();
        P.Lines.Name.SetValue('n3');
        AssertShown('0', 'n3', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Close();
        AssertStored('H1/10000:n1 H1/20000:n2 H1/30000:n3');
    end;

    [Test]
    procedure EmptyListCommittedLine_NewRolledBack_ThenValue()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        P.Lines.Name.SetValue('n1');
        P.Lines.Tag.SetValue('X');
        Commit();
        asserterror begin
            P.Lines.New();
            Error('fine');
        end;
        Assert.ExpectedError('fine');
        P.Lines.Name.SetValue('n2');
        AssertShown('0', 'n2', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Close();
        AssertStored('H1/10000: H1/20000:n2');
    end;

    [Test]
    procedure EmptyListLineThenNextThenValue_StepTenThousand()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        P.Lines.Name.SetValue('n1');
        P.Lines.Next();
        AssertShown('0', '', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Lines.Name.SetValue('n2');
        AssertShown('0', 'n2', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Close();
        AssertStored('H1/10000:n1 H1/20000:n2');
    end;

    [Test]
    procedure EmptyListLineThenPrevious()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        P.Lines.Name.SetValue('n1');
        P.Lines.Previous();
        AssertShown('10000', 'n1', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        Assert.AreEqual(1, Rows.Count(), 'stored rows after this step');
        P.Close();
        AssertStored('H1/10000:n1');
    end;

    [Test]
    procedure LineAtEndRolledBack_ItsNumberStillCounts()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Commit();
        P.OpenEdit();
        P.Lines.Last();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        asserterror begin
            P.Lines.New();
            Error('fine');
        end;
        Assert.ExpectedError('fine');
        AssertShown('0', '', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        Assert.AreEqual(1, Rows.Count(), 'stored rows after this step');
        P.Lines.Name.SetValue('n2');
        AssertShown('0', 'n2', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Close();
        AssertStored('H1/10:a H1/20010:n2');
    end;

    [Test]
    procedure LineMidListRolledBack_ItsNumberStillCounts()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        asserterror begin
            P.Lines.New();
            Error('fine');
        end;
        Assert.ExpectedError('fine');
        AssertShown('0', '', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        Assert.AreEqual(2, Rows.Count(), 'stored rows after this step');
        P.Lines.Name.SetValue('n2');
        AssertShown('0', 'n2', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Close();
        AssertStored('H1/10:a H1/17:n2 H1/20:b');
    end;

    [Test]
    procedure EmptyListLineAfterNewRolledBack_ItsNumberStillCounts()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        asserterror begin
            P.Lines.New();
            Error('fine');
        end;
        Assert.ExpectedError('fine');
        AssertShown('0', '', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        Assert.AreEqual(0, Rows.Count(), 'stored rows after this step');
        P.Lines.Name.SetValue('n2');
        AssertShown('0', 'n2', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Close();
        AssertStored('H1/30000:n2');
    end;

    [Test]
    procedure SavedLineRolledBackByCode_ThenNew()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Lines.Tag.SetValue('X');
        asserterror Error('roll');
        P.Lines.New();
        asserterror P.Lines.Name.SetValue('n2');
        Assert.ExpectedError('Validation error for Field: Name,  Message = ''This field cannot be validated since the key fields are not valid.''');
    end;

    [Test]
    procedure SavedLineRolledBackByCode_ThenFirstThenNew()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Lines.Tag.SetValue('X');
        asserterror Error('roll');
        P.Lines.First();
        P.Lines.Next();
        P.Lines.New();
        asserterror P.Lines.Name.SetValue('n2');
        Assert.ExpectedError('Validation error for Field: Name,  Message = ''This field cannot be validated since the key fields are not valid.''');
    end;

    [Test]
    procedure TypedLine_ActionWithoutUpdate_ThenNew()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Lines.Tag.SetValue('X');
        Hook.SetAction('NOP');
        P.Lines.RunCmd.Invoke();
        AssertShown('15', 'n1', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Lines.New();
        P.Lines.Name.SetValue('n2');
        AssertShown('0', 'n2', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Close();
        AssertStored('H1/10:a H1/15:n1 H1/17:n2 H1/20:b');
    end;

    [Test]
    procedure TypedLineAtEnd_ActionWithoutUpdate_ThenNew()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.Lines.Last();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Lines.Tag.SetValue('X');
        Hook.SetAction('NOP');
        P.Lines.RunCmd.Invoke();
        AssertShown('10020', 'n1', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Lines.New();
        P.Lines.Name.SetValue('n2');
        AssertShown('0', 'n2', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Close();
        AssertStored('H1/10:a H1/20:b H1/10020:n1 H1/20020:n2');
    end;

    [Test]
    procedure EmptyListTypedLine_ActionWithoutUpdate_ThenNew()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        P.Lines.Name.SetValue('n1');
        P.Lines.Tag.SetValue('X');
        Hook.SetAction('NOP');
        P.Lines.RunCmd.Invoke();
        AssertShown('10000', 'n1', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Lines.New();
        P.Lines.Name.SetValue('n2');
        AssertShown('0', 'n2', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Close();
        AssertStored('H1/10000:n1 H1/20000:n2');
    end;

    [Test]
    procedure TypedLineAtEnd_ActionUpdateFalse_ThenNew()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.Lines.Last();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Lines.Tag.SetValue('X');
        Hook.SetAction('UPD');
        P.Lines.RunCmd.Invoke();
        AssertShown('10020', 'n1', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Lines.New();
        P.Lines.Name.SetValue('n2');
        AssertShown('0', 'n2', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Close();
        AssertStored('H1/10:a H1/20:b H1/10020:n1 H1/20020:n2');
    end;

    [Test]
    procedure EmptyListTypedLine_ActionUpdateFalse_ThenNew()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        P.Lines.Name.SetValue('n1');
        P.Lines.Tag.SetValue('X');
        Hook.SetAction('UPD');
        P.Lines.RunCmd.Invoke();
        AssertShown('10000', 'n1', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Lines.New();
        P.Lines.Name.SetValue('n2');
        AssertShown('0', 'n2', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Close();
        AssertStored('H1/10000:n1 H1/20000:n2');
    end;

    [Test]
    procedure TypedLine_ActionUpdateTrue_ThenNew()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Lines.Tag.SetValue('X');
        Hook.SetAction('UPDT');
        P.Lines.RunCmd.Invoke();
        AssertShown('15', 'n1', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Lines.New();
        P.Lines.Name.SetValue('n2');
        AssertShown('0', 'n2', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Close();
        AssertStored('H1/10:a H1/15:n1 H1/17:n2 H1/20:b');
    end;

    [Test]
    procedure TypedLineAtEnd_ActionUpdateTrue_ThenNew()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.Lines.Last();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Lines.Tag.SetValue('X');
        Hook.SetAction('UPDT');
        P.Lines.RunCmd.Invoke();
        AssertShown('10020', 'n1', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Lines.New();
        P.Lines.Name.SetValue('n2');
        AssertShown('0', 'n2', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Close();
        AssertStored('H1/10:a H1/20:b H1/10020:n1 H1/20020:n2');
    end;

    [Test]
    procedure EmptyListTypedLine_ActionUpdateTrue_ThenNew()
    var
        P: TestPage "ASN Card";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        P.Lines.Name.SetValue('n1');
        P.Lines.Tag.SetValue('X');
        Hook.SetAction('UPDT');
        P.Lines.RunCmd.Invoke();
        AssertShown('10000', 'n1', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Lines.New();
        P.Lines.Name.SetValue('n2');
        AssertShown('0', 'n2', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Close();
        AssertStored('H1/10000:n1 H1/20000:n2');
    end;

    [Test]
    procedure TypedLine_ActionWithoutUpdate_ThenCommitAndNew()
    var
        P: TestPage "ASN Card";
        Rows: Record "ASN Line";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.Lines.First();
        P.Lines.New();
        P.Lines.Name.SetValue('n1');
        P.Lines.Tag.SetValue('X');
        Hook.SetAction('NOP');
        P.Lines.RunCmd.Invoke();
        Commit();
        asserterror begin
            P.Lines.New();
            Error('fine');
        end;
        Assert.ExpectedError('fine');
        AssertShown('0', '', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Close();
        AssertStored('H1/10:a H1/15:n1 H1/20:b');
    end;

    local procedure Initialize()
    var
        Rows: Record "ASN Line";
        Head: Record "ASN Head";
    begin
        Hook.Reset();
        Rows.DeleteAll();
        Head.DeleteAll();
        Head.Code := 'H1';
        Head.Insert();
    end;

    local procedure SeedThreeRows()
    var
        Rows: Record "ASN Line";
    begin
        Rows.Put(10000, 'a', 'X');
        Rows.Put(14000, 'b', '');
        Rows.Put(30000, 'c', 'X');
    end;

    local procedure LineNoOf(LineName: Text): Integer
    var
        Rows: Record "ASN Line";
    begin
        Rows.SetRange("Head Code", 'H1');
        Rows.SetRange(Name, LineName);
        Rows.FindFirst();
        exit(Rows."Line No.");
    end;

    local procedure AssertShown(LineNo: Text; LineName: Text; ShownNo: Text; ShownName: Text)
    begin
        Assert.AreEqual(LineNo, ShownNo, 'line number the page shows');
        Assert.AreEqual(LineName, ShownName, 'name the page shows');
    end;

    /// <summary>All stored rows in primary key order, as `head/number:name`.</summary>
    local procedure AssertStored(Expected: Text)
    var
        Rows: Record "ASN Line";
        Found: Text;
    begin
        if Rows.FindSet() then
            repeat
                Found += Rows."Head Code" + '/' + Format(Rows."Line No.", 0, 9) + ':' + Rows.Name + ' ';
            until Rows.Next() = 0;
        Assert.AreEqual(Expected, Found.TrimEnd(), 'stored rows');
    end;
}
