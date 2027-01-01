// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autosplitkey-property
// Scope: in-scope
// Fixtures used: ASN Row, ASN Row Hook, ASN List, ASN Delayed List; shared Assert (60021)
// local object: the pages set AutoSplitKey, the tables run a hook from OnValidate, and the tests commit.
// BC versions: 27.5+
// Probe: written against BC 28.5 (a top-level List page with one integer key).
// Each test drives the page, closes it, and asserts the line number BC stored for the new line.
// The tests from NoRoomBetweenRows_NewRaises_PageOnRowBelow on cover the line New() starts after a line the page saved,
// and the moment a line is stored. Each asserts what the page shows at each step and the rows stored at the end, or the error a
// step raises.
// The tests named Delayed_* run the same steps on "ASN Delayed List", a page with DelayedInsert: the tests with an action, and
// the tests whose result differs from the page without it.

codeunit 94396 "ASN Numbering List"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Hook: Codeunit "ASN Row Hook";

    [Test]
    procedure NewOnFirstRow_NumberBetweenFirstAndSecond()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.First();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(12000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure NewOnSecondRow_NumberBetweenSecondAndThird()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        SeedThreeRows();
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
    procedure NewOnLastRow_NumberAfterLast()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Last();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(40000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure NewStraightAfterOpen_NumberBelowFirstRow()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(12000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure NewOnEmptyList_NumberSkipsTheBlankLine()
    var
        P: TestPage "ASN List";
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
    procedure NewAfterGoToRecord_NumberBelowThatRow()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        Rows.Get(14000);
        P.GoToRecord(Rows);
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(22000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure NewAfterLastThenPrevious_NumberBelowPreviousRow()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Last();
        P.Previous();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(22000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure NextPastLastThenValue_NumberAfterLast()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Last();
        P.Next();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(40000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure NextPastLastThenNew_NumberSkipsTheBlankLine()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Last();
        P.Next();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(50000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure ValueOnEmptyListWithoutNew_FirstNumber()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(10000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure NextPastLastDeleteLastRow_NumberAfterRowAbove()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Last();
        P.Next();
        Rows.Drop(30000);
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(24000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure TwoFilledNewLinesMidList_EachSplitsTheGap()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.First();
        P.Next();
        P.New();
        P.Name.SetValue('n1');
        P.New();
        P.Name.SetValue('n2');
        P.Close();
        Assert.AreEqual(22000, LineNoOf('n1'), 'line number of the new line');
        Assert.AreEqual(26000, LineNoOf('n2'), 'line number of the second new line');
    end;

    [Test]
    procedure TwoFilledNewLinesAtEnd_StepTenThousand()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Last();
        P.New();
        P.Name.SetValue('n1');
        P.New();
        P.Name.SetValue('n2');
        P.Close();
        Assert.AreEqual(40000, LineNoOf('n1'), 'line number of the new line');
        Assert.AreEqual(50000, LineNoOf('n2'), 'line number of the second new line');
    end;

    [Test]
    procedure NewTwiceMidList_SecondBlankLineTakesTwoThirds()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        SeedThreeRows();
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

    [Test]
    procedure NewTwiceAtEnd_SkipsOneNumber()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Last();
        P.New();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(50000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure FilledNewLineThenNewOnFirstRow_NumbersFromNeighbors()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.First();
        P.Next();
        P.New();
        P.Name.SetValue('n1');
        P.First();
        P.New();
        P.Name.SetValue('n2');
        P.Close();
        Assert.AreEqual(22000, LineNoOf('n1'), 'line number of the new line');
        Assert.AreEqual(12000, LineNoOf('n2'), 'line number of the second new line');
    end;

    [Test]
    procedure FilterHidesSecondRow_NewOnFirstRow()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Filter.SetFilter(Tag, 'X');
        P.First();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(20000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure FilterHidesSecondRow_NewOnLastRow()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Filter.SetFilter(Tag, 'X');
        P.Last();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(40000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure FilterHidesRowOnTheHalfway_NumberMovesUp()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10000, 'a', 'X');
        Rows.Put(20000, 'b', '');
        Rows.Put(30000, 'c', 'X');
        Commit();
        P.OpenEdit();
        P.Filter.SetFilter(Tag, 'X');
        P.First();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(25000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure FilterHidesLastRow_NumberBeforeHiddenRow()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10000, 'a', 'X');
        Rows.Put(14000, 'b', 'X');
        Rows.Put(30000, 'c', '');
        Commit();
        P.OpenEdit();
        P.Filter.SetFilter(Tag, 'X');
        P.Last();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(24000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure FilterHidesEveryRow_NumberBetweenStoredRows()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10000, 'a', '');
        Rows.Put(30000, 'c', '');
        Commit();
        P.OpenEdit();
        P.Filter.SetFilter(Tag, 'X');
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(20000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure ActionUpdateOnly_NumberBelowCurrentRow()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.First();
        P.Next();
        Hook.SetAction('UPD');
        P.RunCmd.Invoke();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(22000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure ActionFindSet_NumberBelowFirstRow()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.First();
        P.Next();
        Hook.SetAction('FINDSET');
        P.RunCmd.Invoke();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(12000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure ActionFindLast_NumberAfterLast()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.First();
        P.Next();
        Hook.SetAction('FINDLAST');
        P.RunCmd.Invoke();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(40000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure ActionGetSecondRow_NumberBelowSecondRow()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.First();
        Hook.SetAction('GET14');
        P.RunCmd.Invoke();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(22000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure ActionNext_NumberBelowNextRow()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.First();
        P.Next();
        Hook.SetAction('NEXT');
        P.RunCmd.Invoke();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(40000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure ActionUpdateThenFindSet_NumberBelowFirstRow()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.First();
        P.Next();
        Hook.SetAction('UPD,FINDSET');
        P.RunCmd.Invoke();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(12000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure ActionUpdateThenFindLast_NumberAfterLast()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.First();
        P.Next();
        Hook.SetAction('UPD,FINDLAST');
        P.RunCmd.Invoke();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(40000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure ActionFindLastThenUpdate_NumberAfterLast()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.First();
        P.Next();
        Hook.SetAction('FINDLAST,UPD');
        P.RunCmd.Invoke();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(40000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure ActionInsertsRowBelow_NumberBetweenCurrentAndIt()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.First();
        P.Next();
        Hook.SetAction('INS 16000');
        P.RunCmd.Invoke();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(15000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure ActionInsertsRowBelowAndUpdates_NumberBetweenCurrentAndIt()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.First();
        P.Next();
        Hook.SetAction('INS 16000,UPD');
        P.RunCmd.Invoke();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(15000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure ActionInsertsRowAfterLast_NumberBetweenLastAndIt()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Last();
        Hook.SetAction('INS 35000');
        P.RunCmd.Invoke();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(32500, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure ActionInsertsRowAfterLastAndUpdates_NumberBetweenLastAndIt()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Last();
        Hook.SetAction('INS 35000,UPD');
        P.RunCmd.Invoke();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(32500, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure ActionDeletesCurrentRow_NewLineNumber()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.First();
        P.Next();
        Hook.SetAction('DELCUR');
        P.RunCmd.Invoke();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(40000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure ActionDeletesCurrentRowAndUpdates_NewLineNumber()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.First();
        P.Next();
        Hook.SetAction('DELCUR,UPD');
        P.RunCmd.Invoke();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(40000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure ActionDeletesLastRow_NumberAfterCurrentRow()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Last();
        Hook.SetAction('DEL 30000');
        P.RunCmd.Invoke();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(24000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure ActionDeletesRowBelow_NumberAfterCurrentRow()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.First();
        P.Next();
        Hook.SetAction('DEL 30000');
        P.RunCmd.Invoke();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(24000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure ActionFillsEmptyList_NewLineNumber()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        Hook.SetAction('LOAD');
        P.RunCmd.Invoke();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(40000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure ActionFillsEmptyListThenUpdate_NewLineNumber()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        Hook.SetAction('LOAD,UPD');
        P.RunCmd.Invoke();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(40000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure ActionFillsEmptyListUpdateFindSet_NumberBetweenTheRows()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        Hook.SetAction('LOAD,UPD,FINDSET');
        P.RunCmd.Invoke();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(15000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure ActionFillsEmptyListFindSet_NumberBetweenTheRows()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        Hook.SetAction('LOAD,FINDSET');
        P.RunCmd.Invoke();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(15000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure ActionFillsEmptyListFindLast_NumberAfterLast()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        Hook.SetAction('LOAD,UPD,FINDLAST');
        P.RunCmd.Invoke();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(30000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure CodeDeletesRowAboveAfterNew_NumberFromNextStoredRow()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.First();
        P.Next();
        P.New();
        Rows.Drop(14000);
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(20000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure CodeDeletesRowBelowAfterNew_NumberWithoutUpperRow()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.First();
        P.Next();
        P.New();
        Rows.Drop(30000);
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(24000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure CodeInsertsRowBelowAfterNew_NumberIgnoresIt()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.First();
        P.Next();
        P.New();
        Rows.Put(16000, 'i', 'X');
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(22000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure NewAtEndCodeDeletesLastRow_NumberFromRowAbove()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Last();
        P.New();
        Rows.Drop(30000);
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(24000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure NewAtEndCodeInsertsRowAfter_NumberIgnoresIt()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Last();
        P.New();
        Rows.Put(35000, 'i', 'X');
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(40000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure OnValidateDeletesRowAbove_NumberFromNextStoredRow()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.First();
        P.Next();
        P.New();
        Hook.SetField('DEL 14000');
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        P.Close();
        Assert.AreEqual(20000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure OnValidateDeletesRowBelow_NumberWithoutUpperRow()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.First();
        P.Next();
        P.New();
        Hook.SetField('DEL 30000');
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        P.Close();
        Assert.AreEqual(24000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure OnValidateInsertsRowBelow_NumberIgnoresIt()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.First();
        P.Next();
        P.New();
        Hook.SetField('INS 16000');
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        P.Close();
        Assert.AreEqual(22000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure NewAtEndOnValidateDeletesLastRow_NumberFromRowAbove()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Last();
        P.New();
        Hook.SetField('DEL 30000');
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        P.Close();
        Assert.AreEqual(24000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure NewAtEndOnValidateInsertsRowAfter_NumberIgnoresIt()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Last();
        P.New();
        Hook.SetField('INS 35000');
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        P.Close();
        Assert.AreEqual(40000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure OnValidateDeletesOnlyRow_NewLineNumber()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10000, 'a', 'X');
        Commit();
        P.OpenEdit();
        P.Last();
        P.New();
        Hook.SetField('DEL 10000');
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        P.Close();
        Assert.AreEqual(10000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure OnValidateDeletesRowAboveFirstGap_NewLineNumber()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.First();
        P.New();
        Hook.SetField('DEL 10000');
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        P.Close();
        Assert.AreEqual(7000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure OnValidateDeletesRowAboveAndUpdatesPage_NewLineNumber()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.First();
        P.Next();
        P.New();
        Hook.SetField('DEL 14000');
        Hook.SetPageUpdate();
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        P.Close();
        Assert.AreEqual(22000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure OnValidateInsertsRowBelowAndUpdatesPage_NewLineNumber()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.First();
        P.Next();
        P.New();
        Hook.SetField('INS 16000');
        Hook.SetPageUpdate();
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        P.Close();
        Assert.AreEqual(22000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure SecondValueDeletesRowAbove_NumberAlreadyFixed()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.First();
        P.Next();
        P.New();
        P.Name.SetValue('n1');
        Rows.Drop(14000);
        P.Tag.SetValue('X');
        P.Close();
        Assert.AreEqual(22000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure SecondValueDeletesRowBelow_NumberAlreadyFixed()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.First();
        P.Next();
        P.New();
        P.Name.SetValue('n1');
        Rows.Drop(30000);
        P.Tag.SetValue('X');
        P.Close();
        Assert.AreEqual(22000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure SecondValueInsertsRowBelow_NumberAlreadyFixed()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.First();
        P.Next();
        P.New();
        P.Name.SetValue('n1');
        Rows.Put(16000, 'i', 'X');
        P.Tag.SetValue('X');
        P.Close();
        Assert.AreEqual(22000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure NewBetweenRowsTenApart_NumberIsHalfway()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.New();
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        P.Close();
        Assert.AreEqual(15, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure NewThreeTimesMidList_ThirdBlankLineNumber()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.First();
        P.Next();
        P.New();
        P.New();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(26000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure NewThreeTimesAtEnd_SkipsTwoNumbers()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Last();
        P.New();
        P.New();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(60000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure NewTwiceOnFirstRow_SecondBlankLineNumber()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.First();
        P.New();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(12666, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure NewTwiceOnEmptyList_SkipsTwoNumbers()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        P.New();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(30000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure NewThreeTimesOnEmptyList_SkipsThreeNumbers()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        P.New();
        P.New();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(40000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure NewTwiceBetweenRowsTenApart_SecondBlankLineNumber()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        P.New();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(16, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure BlankLineThenNewOnFirstRow_NumberBelowFirstRow()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.First();
        P.Next();
        P.New();
        P.First();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(12000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure BlankLineThenPreviousNew_CountsBothBlankLines()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.First();
        P.Next();
        P.New();
        P.Previous();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(19333, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure NextPastLastThenNewTwice_SkipsTwoNumbers()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Last();
        P.Next();
        P.New();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(60000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure HiddenRowOnHalfwayWithGapAfter_NumberHalvesAgain()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10000, 'a', 'X');
        Rows.Put(20000, 'h', '');
        Rows.Put(40000, 'c', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        P.Filter.SetFilter(Tag, 'X');
        P.First();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(30000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure TwoHiddenRowsInGap_NumberBeforeSecondHidden()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10000, 'a', 'X');
        Rows.Put(20000, 'h', '');
        Rows.Put(25000, 'h2', '');
        Rows.Put(30000, 'c', 'X');
        Commit();
        P.OpenEdit();
        P.Filter.SetFilter(Tag, 'X');
        P.First();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(22500, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure HiddenRowsOnConsecutiveNumbers_NumberAfterLast()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(11, 'h', '');
        Rows.Put(12, 'c', 'X');
        Commit();
        P.OpenEdit();
        P.Filter.SetFilter(Tag, 'X');
        P.First();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(10012, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure HiddenRowOnNextNumberAtEnd_NumberAfterIt()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10000, 'a', 'X');
        Rows.Put(20000, 'b', 'X');
        Rows.Put(30000, 'h', '');
        Commit();
        P.OpenEdit();
        P.Filter.SetFilter(Tag, 'X');
        P.Last();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(40000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure TwoHiddenRowsAtEnd_NumberAfterBoth()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10000, 'a', 'X');
        Rows.Put(20000, 'b', 'X');
        Rows.Put(30000, 'h', '');
        Rows.Put(40000, 'h2', '');
        Commit();
        P.OpenEdit();
        P.Filter.SetFilter(Tag, 'X');
        P.Last();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(50000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure HiddenRowsAtEndFarApart_NumberAfterTheLast()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10000, 'a', 'X');
        Rows.Put(20000, 'b', 'X');
        Rows.Put(30000, 'h', '');
        Rows.Put(90000, 'h2', '');
        Commit();
        P.OpenEdit();
        P.Filter.SetFilter(Tag, 'X');
        P.Last();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(100000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure CodeInsertsRowOnTheNumber_NumberHalvesBelowIt()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.First();
        P.Next();
        P.New();
        Rows.Put(22000, 'i', 'X');
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(26000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure CodeInsertsRowOnTheNumberAtEnd_NumberAfterIt()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Last();
        P.New();
        Rows.Put(40000, 'i', 'X');
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(50000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure CodeInsertsRowOnTheNumberOfEmptyList_NumberAfterIt()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        P.New();
        Rows.Put(20000, 'i', 'X');
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(30000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure OnValidateInsertsRowOnTheNumber_NumberHalvesBelowIt()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.First();
        P.Next();
        P.New();
        Hook.SetField('INS 22000');
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        P.Close();
        Assert.AreEqual(26000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure CodeReplacesRowAboveAfterNew_NumberFromNextStoredRow()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.First();
        P.Next();
        P.New();
        Rows.Drop(14000);
        Rows.Put(12000, 'i', 'X');
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(20000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure CodeReplacesRowBelowAfterNew_NumberHalvesBelowTheInsert()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10000, 'a', 'X');
        Rows.Put(14000, 'b', 'X');
        Rows.Put(20000, 'c', 'X');
        Rows.Put(30000, 'd', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        P.Next();
        P.New();
        Rows.Drop(20000);
        Rows.Put(22000, 'i', 'X');
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(26000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure CodeDeletesRowBelowWithMoreRows_NumberUsesRowAfterIt()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10000, 'a', 'X');
        Rows.Put(14000, 'b', 'X');
        Rows.Put(20000, 'c', 'X');
        Rows.Put(30000, 'd', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        P.Next();
        P.New();
        Rows.Drop(20000);
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(22000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure CodeDeletesBothNeighborsAfterNew_NumberFromFirstRow()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.First();
        P.Next();
        P.New();
        Rows.Drop(14000);
        Rows.Drop(30000);
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(20000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure CodeDeletesEveryRowAfterNew_FirstNumber()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.First();
        P.Next();
        P.New();
        Rows.Drop(10000);
        Rows.Drop(14000);
        Rows.Drop(30000);
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(10000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure FilteredListCodeDeletesRowAbove_NumberFromRowBeforeIt()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10000, 'a', 'X');
        Rows.Put(14000, 'h', '');
        Rows.Put(20000, 'b', 'X');
        Rows.Put(30000, 'c', 'X');
        Commit();
        P.OpenEdit();
        P.Filter.SetFilter(Tag, 'X');
        Rows.Get(20000);
        P.GoToRecord(Rows);
        P.New();
        Rows.Drop(20000);
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(20000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure CodeDeletesRowAboveThenPageUpdate_NewLineNumber()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.First();
        P.Next();
        P.New();
        Rows.Drop(14000);
        Hook.SetPageUpdate();
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        P.Close();
        Assert.AreEqual(22000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure OnValidateDeletesRowBelowThenPageUpdate_NewLineNumber()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.First();
        P.Next();
        P.New();
        Hook.SetField('DEL 30000');
        Hook.SetPageUpdate();
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        P.Close();
        Assert.AreEqual(22000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure PageUpdateInValidation_NumberBetweenNeighbors()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.First();
        P.Next();
        P.New();
        Hook.SetPageUpdate();
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        P.Close();
        Assert.AreEqual(22000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure ActionFillsEmptyListTwoNewLines_EachSplitsTheGap()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        Hook.SetAction('LOAD,UPD,FINDSET');
        P.RunCmd.Invoke();
        P.New();
        P.Name.SetValue('n1');
        P.New();
        P.Name.SetValue('n2');
        P.Close();
        Assert.AreEqual(15000, LineNoOf('n1'), 'line number of the new line');
        Assert.AreEqual(17500, LineNoOf('n2'), 'line number of the second new line');
    end;

    [Test]
    procedure ActionFillsEmptyListNewTwice_SecondBlankLineNumber()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        Hook.SetAction('LOAD,UPD,FINDSET');
        P.RunCmd.Invoke();
        P.New();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(16666, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure ActionFillsEmptyListThenFirst_NumberBetweenTheRows()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        Hook.SetAction('LOAD,UPD');
        P.RunCmd.Invoke();
        P.First();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(15000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure ActionFillsEmptyListValueWithoutNew_NumberAfterLast()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        Hook.SetAction('LOAD,UPD');
        P.RunCmd.Invoke();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(30000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure ActionFillsEmptyListNewTwice_SkipsNumbers()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        Hook.SetAction('LOAD,UPD');
        P.RunCmd.Invoke();
        P.New();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(50000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure NextPastLastActionUpdateThenNew_NewLineNumber()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Last();
        P.Next();
        Hook.SetAction('UPD');
        P.RunCmd.Invoke();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(50000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure NextPastLastActionGetRowThenNew_NumberBelowThatRow()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Last();
        P.Next();
        Hook.SetAction('GET14');
        P.RunCmd.Invoke();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(22000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure ActionInsertsRowAbove_NumberBelowCurrentRow()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.First();
        P.Next();
        Hook.SetAction('INS 12000');
        P.RunCmd.Invoke();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(22000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure ActionDeletesEveryRow_NewLineNumber()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.First();
        P.Next();
        Hook.SetAction('DEL 10000,DEL 14000,DEL 30000,UPD');
        P.RunCmd.Invoke();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(20000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure EmptyErrorInOnValidate_BetweenRowsTenApart_StoresBlankName()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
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
    procedure EmptyErrorInOnValidate_MidList_StoresBlankName()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.First();
        P.Next();
        P.New();
        Hook.SetField('ERR0');
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        P.Close();
        Assert.AreEqual(22000, LineNoOf(''), 'line number of the new line');
    end;

    [Test]
    procedure EmptyErrorInOnValidate_AtEnd_StoresBlankName()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Last();
        P.New();
        Hook.SetField('ERR0');
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        P.Close();
        Assert.AreEqual(40000, LineNoOf(''), 'line number of the new line');
    end;

    [Test]
    procedure EmptyErrorInOnValidate_EmptyList_StoresBlankName()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        P.New();
        Hook.SetField('ERR0');
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        P.Close();
        Assert.AreEqual(20000, LineNoOf(''), 'line number of the new line');
    end;

    [Test]
    procedure NewTwiceThenPreviousValue_FirstBlankLineNumber()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.First();
        P.Next();
        P.New();
        P.New();
        P.Previous();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(19333, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure NewPreviousNextThenValue_NewLineNumber()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.First();
        P.Next();
        P.New();
        P.Previous();
        P.Next();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(22000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure NewPreviousNewTwice_NewLineNumber()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.First();
        P.Next();
        P.New();
        P.Previous();
        P.New();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(22000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure NewThenNextThenValue_NewLineNumber()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.First();
        P.Next();
        P.New();
        P.Next();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(22000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure TakenNumberWithoutRoom_NumberAfterLastRow()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(11, 'h', '');
        Rows.Put(12, 'c', 'X');
        Rows.Put(50000, 'h2', '');
        Commit();
        P.OpenEdit();
        P.Filter.SetFilter(Tag, 'X');
        P.First();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(60000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure CodeFillsTheGapAfterNew_NumberAfterLastRow()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Rows.Put(50000, 'c', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        P.New();
        Rows.Put(15, 'i', 'X');
        Rows.Put(16, 'i', 'X');
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(60000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure HiddenRowsOnHalfwayAndQuarter_NumberHalvesAgain()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10000, 'a', 'X');
        Rows.Put(20000, 'h', '');
        Rows.Put(22500, 'h2', '');
        Rows.Put(30000, 'c', 'X');
        Commit();
        P.OpenEdit();
        P.Filter.SetFilter(Tag, 'X');
        P.First();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(21250, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure CodeInsertsOnTheNumberAndAfter_NumberHalvesToUpperRow()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10000, 'a', 'X');
        Rows.Put(20000, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        P.New();
        Rows.Put(15000, 'i', 'X');
        Rows.Put(30000, 'i', 'X');
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(17500, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure HiddenRowOnNumberAtEndWithNextAdjacent_NumberAfterLast()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10000, 'a', 'X');
        Rows.Put(30000, 'h', '');
        Rows.Put(20000, 'b', 'X');
        Rows.Put(30001, 'h2', '');
        Commit();
        P.OpenEdit();
        P.Filter.SetFilter(Tag, 'X');
        P.Last();
        P.New();
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(40001, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure CodeDeletesRowBelowThenPageUpdate_NewLineNumber()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.First();
        P.Next();
        P.New();
        Rows.Drop(30000);
        Hook.SetPageUpdate();
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        P.Close();
        Assert.AreEqual(22000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure CodeInsertsOnTheNumberThenPageUpdate_NewLineNumber()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.First();
        P.Next();
        P.New();
        Rows.Put(22000, 'i', 'X');
        Hook.SetPageUpdate();
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        P.Close();
        Assert.AreEqual(26000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure NextPastLastDeleteEveryRow_FirstNumber()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        SeedThreeRows();
        Commit();
        P.OpenEdit();
        P.Last();
        P.Next();
        Rows.Drop(10000);
        Rows.Drop(14000);
        Rows.Drop(30000);
        P.Name.SetValue('n1');
        P.Close();
        Assert.AreEqual(10000, LineNoOf('n1'), 'line number of the new line');
    end;

    [Test]
    procedure NoRoomBetweenRows_NewRaises_PageOnRowBelow()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(11, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        asserterror P.New();
        Assert.ExpectedError('The line cannot be split.');
        AssertShown('11', 'b', P."Line No.".Value(), P.Name.Value());
        Assert.AreEqual(2, Rows.Count(), 'stored rows after this step');
        P.Close();
        AssertStored('10:a 11:b');
    end;

    [Test]
    procedure NoRoomBetweenRows_NextFromRowBelow_BlankLine()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(11, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        asserterror P.New();
        Assert.ExpectedError('The line cannot be split.');
        AssertShown('11', 'b', P."Line No.".Value(), P.Name.Value());
        P.Next();
        AssertShown('0', '', P."Line No.".Value(), P.Name.Value());
        P.Next();
        AssertShown('0', '', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('10:a 11:b');
    end;

    [Test]
    procedure NoRoomBetweenRows_ValueGoesToRowBelow()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(11, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        asserterror P.New();
        Assert.ExpectedError('The line cannot be split.');
        P.Name.SetValue('n1');
        AssertShown('11', 'n1', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('10:a 11:n1');
    end;

    [Test]
    procedure RoomForOneLine_NewRolledBack_ValueTakesTheNumber()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(12, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        asserterror begin
            P.New();
            Error('fine');
        end;
        Assert.ExpectedError('fine');
        AssertShown('0', '', P."Line No.".Value(), P.Name.Value());
        P.Name.SetValue('n1');
        AssertShown('0', 'n1', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('10:a 11:n1 12:b');
    end;

    [Test]
    procedure RoomForOneLine_SecondNewRaises_PageOnRowBelow()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(12, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        asserterror begin
            P.New();
            Error('fine');
        end;
        Assert.ExpectedError('fine');
        asserterror P.New();
        Assert.ExpectedError('The line cannot be split.');
        AssertShown('12', 'b', P."Line No.".Value(), P.Name.Value());
        Assert.AreEqual(2, Rows.Count(), 'stored rows after this step');
        P.Close();
        AssertStored('10:a 12:b');
    end;

    [Test]
    procedure RoomForOneLine_SecondNewRaises_ValueGoesToRowBelow()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(12, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        asserterror begin
            P.New();
            Error('fine');
        end;
        Assert.ExpectedError('fine');
        asserterror P.New();
        Assert.ExpectedError('The line cannot be split.');
        P.Name.SetValue('n1');
        AssertShown('12', 'n1', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('10:a 12:n1');
    end;

    [Test]
    procedure RoomForOneLine_NewAfterTypedLineRaises_LineRolledBack()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(12, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        asserterror begin
            P.New();
            Error('fine');
        end;
        Assert.ExpectedError('fine');
        P.Name.SetValue('n1');
        asserterror P.New();
        Assert.ExpectedError('The line cannot be split.');
        AssertShown('12', 'b', P."Line No.".Value(), P.Name.Value());
        Assert.AreEqual(2, Rows.Count(), 'stored rows after this step');
        P.Close();
        AssertStored('10:a 12:b');
    end;

    [Test]
    procedure RoomForTwoLines_ThirdNewRaises_PageOnRowBelow()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(13, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        asserterror begin
            P.New();
            Error('fine');
        end;
        Assert.ExpectedError('fine');
        asserterror begin
            P.New();
            Error('fine');
        end;
        Assert.ExpectedError('fine');
        asserterror P.New();
        Assert.ExpectedError('The line cannot be split.');
        AssertShown('13', 'b', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('10:a 13:b');
    end;

    [Test]
    procedure RoomForTwoLines_SecondBlankLineTakesTheSecondNumber()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(13, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        asserterror begin
            P.New();
            Error('fine');
        end;
        Assert.ExpectedError('fine');
        asserterror begin
            P.New();
            Error('fine');
        end;
        Assert.ExpectedError('fine');
        P.Name.SetValue('n1');
        AssertShown('0', 'n1', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('10:a 12:n1 13:b');
    end;

    [Test]
    procedure EmptyListValueWithoutNew_WhenTheRowIsStored()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        P.Name.SetValue('n1');
        AssertShown('10000', 'n1', P."Line No.".Value(), P.Name.Value());
        Assert.AreEqual(1, Rows.Count(), 'stored rows after this step');
        P.Tag.SetValue('X');
        AssertShown('10000', 'n1', P."Line No.".Value(), P.Name.Value());
        Assert.AreEqual(1, Rows.Count(), 'stored rows after this step');
        P.Close();
        AssertStored('10000:n1');
    end;

    [Test]
    procedure EmptyListOtherFieldWithoutNew_WhenTheRowIsStored()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        P.Tag.SetValue('X');
        AssertShown('10000', '', P."Line No.".Value(), P.Name.Value());
        Assert.AreEqual(1, Rows.Count(), 'stored rows after this step');
        P.Name.SetValue('n1');
        AssertShown('10000', 'n1', P."Line No.".Value(), P.Name.Value());
        Assert.AreEqual(1, Rows.Count(), 'stored rows after this step');
        P.Close();
        AssertStored('10000:n1');
    end;

    [Test]
    procedure EmptyListValueAfterNew_WhenTheRowIsStored()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        asserterror begin
            P.New();
            Error('fine');
        end;
        Assert.ExpectedError('fine');
        P.Name.SetValue('n1');
        AssertShown('0', 'n1', P."Line No.".Value(), P.Name.Value());
        Assert.AreEqual(0, Rows.Count(), 'stored rows after this step');
        P.Tag.SetValue('X');
        AssertShown('20000', 'n1', P."Line No.".Value(), P.Name.Value());
        Assert.AreEqual(1, Rows.Count(), 'stored rows after this step');
        P.Close();
        AssertStored('20000:n1');
    end;

    [Test]
    procedure EmptyListValueAfterNewTwice_WhenTheRowIsStored()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        asserterror begin
            P.New();
            Error('fine');
        end;
        Assert.ExpectedError('fine');
        asserterror begin
            P.New();
            Error('fine');
        end;
        Assert.ExpectedError('fine');
        P.Name.SetValue('n1');
        AssertShown('0', 'n1', P."Line No.".Value(), P.Name.Value());
        Assert.AreEqual(0, Rows.Count(), 'stored rows after this step');
        P.Tag.SetValue('X');
        AssertShown('30000', 'n1', P."Line No.".Value(), P.Name.Value());
        Assert.AreEqual(1, Rows.Count(), 'stored rows after this step');
        P.Close();
        AssertStored('30000:n1');
    end;

    [Test]
    procedure ValueAfterNextPastLast_WhenTheRowIsStored()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10000, 'a', 'X');
        Commit();
        P.OpenEdit();
        P.Last();
        P.Next();
        P.Name.SetValue('n1');
        AssertShown('0', 'n1', P."Line No.".Value(), P.Name.Value());
        Assert.AreEqual(1, Rows.Count(), 'stored rows after this step');
        P.Tag.SetValue('X');
        AssertShown('20000', 'n1', P."Line No.".Value(), P.Name.Value());
        Assert.AreEqual(2, Rows.Count(), 'stored rows after this step');
        P.Close();
        AssertStored('10000:a 20000:n1');
    end;

    [Test]
    procedure ValueAfterNewAtEnd_WhenTheRowIsStored()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10000, 'a', 'X');
        Commit();
        P.OpenEdit();
        P.Last();
        asserterror begin
            P.New();
            Error('fine');
        end;
        Assert.ExpectedError('fine');
        P.Name.SetValue('n1');
        AssertShown('0', 'n1', P."Line No.".Value(), P.Name.Value());
        Assert.AreEqual(1, Rows.Count(), 'stored rows after this step');
        P.Tag.SetValue('X');
        AssertShown('20000', 'n1', P."Line No.".Value(), P.Name.Value());
        Assert.AreEqual(2, Rows.Count(), 'stored rows after this step');
        P.Close();
        AssertStored('10000:a 20000:n1');
    end;

    [Test]
    procedure EmptyListLineRolledBack_ItsNumberStillCounts()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        P.Name.SetValue('n1');
        AssertShown('10000', 'n1', P."Line No.".Value(), P.Name.Value());
        Assert.AreEqual(1, Rows.Count(), 'stored rows after this step');
        asserterror begin
            P.New();
            Error('fine');
        end;
        Assert.ExpectedError('fine');
        P.Name.SetValue('n2');
        AssertShown('0', 'n2', P."Line No.".Value(), P.Name.Value());
        Assert.AreEqual(0, Rows.Count(), 'stored rows after this step');
        P.Close();
        AssertStored('20000:n2');
    end;

    [Test]
    procedure EmptyListKeyTypedWithoutNew_WhenTheRowIsStored()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        P."Line No.".SetValue(7);
        AssertShown('7', '', P."Line No.".Value(), P.Name.Value());
        Assert.AreEqual(0, Rows.Count(), 'stored rows after this step');
        P.Name.SetValue('n1');
        AssertShown('7', 'n1', P."Line No.".Value(), P.Name.Value());
        Assert.AreEqual(1, Rows.Count(), 'stored rows after this step');
        P.Close();
        AssertStored('7:n1');
    end;

    [Test]
    procedure LineSavedByNew_NextLineBetweenItAndRowBelow()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        P.New();
        P.Name.SetValue('n1');
        P.New();
        P.Name.SetValue('n2');
        AssertShown('0', 'n2', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('10:a 15:n1 17:n2 20:b');
    end;

    [Test]
    procedure ThreeLinesInARowMidList_EachSplitsTheRestOfTheGap()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        P.New();
        P.Name.SetValue('n1');
        P.New();
        P.Name.SetValue('n2');
        P.New();
        P.Name.SetValue('n3');
        AssertShown('0', 'n3', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('10:a 15:n1 17:n2 18:n3 20:b');
    end;

    [Test]
    procedure ThreeLinesInARowAtEnd_StepTenThousand()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.Last();
        P.New();
        P.Name.SetValue('n1');
        P.New();
        P.Name.SetValue('n2');
        P.New();
        P.Name.SetValue('n3');
        AssertShown('0', 'n3', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('10:a 20:b 10020:n1 20020:n2 30020:n3');
    end;

    [Test]
    procedure NoRoomAfterSavedLine_NewRaises_PageOnRowBelow()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(12, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        P.New();
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        AssertShown('11', 'n1', P."Line No.".Value(), P.Name.Value());
        Commit();
        asserterror P.New();
        Assert.ExpectedError('The line cannot be split.');
        AssertShown('12', 'b', P."Line No.".Value(), P.Name.Value());
        P.Next();
        AssertShown('0', '', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('10:a 11:n1 12:b');
    end;

    [Test]
    procedure NoRoomAfterSavedLine_ValueGoesToRowBelow()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(12, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        P.New();
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        Commit();
        asserterror P.New();
        Assert.ExpectedError('The line cannot be split.');
        P.Name.SetValue('z');
        AssertShown('12', 'z', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('10:a 11:n1 12:z');
    end;

    [Test]
    procedure NoRoomAfterSavedLine_PreviousTwice()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(12, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        P.New();
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        Commit();
        asserterror P.New();
        Assert.ExpectedError('The line cannot be split.');
        P.Previous();
        AssertShown('11', 'n1', P."Line No.".Value(), P.Name.Value());
        P.Previous();
        AssertShown('10', 'a', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('10:a 11:n1 12:b');
    end;

    [Test]
    procedure SavedLine_NextTwice()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        P.New();
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        AssertShown('15', 'n1', P."Line No.".Value(), P.Name.Value());
        P.Next();
        AssertShown('20', 'b', P."Line No.".Value(), P.Name.Value());
        P.Next();
        AssertShown('0', '', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('10:a 15:n1 20:b');
    end;

    [Test]
    procedure SavedLine_PreviousTwice()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        P.New();
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        P.Previous();
        AssertShown('10', 'a', P."Line No.".Value(), P.Name.Value());
        P.Previous();
        AssertShown('10', 'a', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('10:a 15:n1 20:b');
    end;

    [Test]
    procedure SavedLine_FirstThenNextTwice()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        P.New();
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        P.First();
        AssertShown('10', 'a', P."Line No.".Value(), P.Name.Value());
        P.Next();
        AssertShown('15', 'n1', P."Line No.".Value(), P.Name.Value());
        P.Next();
        AssertShown('20', 'b', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('10:a 15:n1 20:b');
    end;

    [Test]
    procedure SavedLine_LastThenPreviousTwice()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        P.New();
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        P.Last();
        AssertShown('20', 'b', P."Line No.".Value(), P.Name.Value());
        P.Previous();
        AssertShown('15', 'n1', P."Line No.".Value(), P.Name.Value());
        P.Previous();
        AssertShown('10', 'a', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('10:a 15:n1 20:b');
    end;

    [Test]
    procedure SavedLine_NextThenNew_NumberAfterThatRow()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        P.New();
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        P.Next();
        P.New();
        P.Name.SetValue('n2');
        AssertShown('0', 'n2', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('10:a 15:n1 20:b 10020:n2');
    end;

    [Test]
    procedure SavedLine_PreviousThenNew_NumberBelowThatRow()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        P.New();
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        P.Previous();
        P.New();
        P.Name.SetValue('n2');
        AssertShown('0', 'n2', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('10:a 12:n2 15:n1 20:b');
    end;

    [Test]
    procedure SavedLine_FirstThenNew_NumberBelowFirstRow()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        P.New();
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        P.First();
        P.New();
        P.Name.SetValue('n2');
        AssertShown('0', 'n2', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('10:a 12:n2 15:n1 20:b');
    end;

    [Test]
    procedure SavedLine_LastThenNew_NumberAfterLast()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        P.New();
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        P.Last();
        P.New();
        P.Name.SetValue('n2');
        AssertShown('0', 'n2', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('10:a 15:n1 20:b 10020:n2');
    end;

    [Test]
    procedure SavedLine_ActionUpdateFalse_ThenNew()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        P.New();
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        Hook.SetAction('UPD');
        P.RunCmd.Invoke();
        AssertShown('15', 'n1', P."Line No.".Value(), P.Name.Value());
        P.New();
        P.Name.SetValue('n2');
        AssertShown('0', 'n2', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('10:a 15:n1 17:n2 20:b');
    end;

    [Test]
    procedure SavedLine_CodeStoresTheNextNumber_ThenNew()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        P.New();
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        Rows.Put(17, 'i', 'X');
        Commit();
        P.New();
        P.Name.SetValue('n2');
        AssertShown('17', 'n2', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('10:a 15:n1 17:n2 20:b');
    end;

    [Test]
    procedure SavedLine_CodeDeletesIt_ThenNew()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        P.New();
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        Rows.SetRange(Name, 'n1');
        Rows.DeleteAll();
        Commit();
        P.New();
        asserterror P.Name.SetValue('n2');
        Assert.ExpectedError('Validation error for Field: Name,  Message = ''This field cannot be validated since the key fields are not valid.''');
    end;

    [Test]
    procedure LineWithTypedKeyAboveTheRows_NextLineBelowTheRow()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        P.New();
        P."Line No.".SetValue(5);
        P.Name.SetValue('n1');
        P.New();
        P.Name.SetValue('n2');
        AssertShown('0', 'n2', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('5:n1 10:a 12:n2 20:b');
    end;

    [Test]
    procedure LineWithTypedKeyBelowTheNextRow_ThenNew()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        P.New();
        P."Line No.".SetValue(25);
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        Commit();
        asserterror P.New();
        Assert.ExpectedError('The line cannot be split.');
        AssertShown('20', 'b', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('10:a 20:b 25:');
    end;

    [Test]
    procedure EmptyListThreeLinesInARow_StepTenThousand()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        P.Name.SetValue('n1');
        P.New();
        P.Name.SetValue('n2');
        P.New();
        P.Name.SetValue('n3');
        AssertShown('0', 'n3', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('10000:n1 20000:n2 30000:n3');
    end;

    [Test]
    procedure EmptyListCommittedLine_NewRolledBack_ThenValue()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        Commit();
        asserterror begin
            P.New();
            Error('fine');
        end;
        Assert.ExpectedError('fine');
        P.Name.SetValue('n2');
        AssertShown('0', 'n2', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('10000: 20000:n2');
    end;

    [Test]
    procedure EmptyListLineThenNextThenValue_StepTenThousand()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        P.Name.SetValue('n1');
        P.Next();
        AssertShown('0', '', P."Line No.".Value(), P.Name.Value());
        P.Name.SetValue('n2');
        AssertShown('0', 'n2', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('10000:n1 20000:n2');
    end;

    [Test]
    procedure EmptyListLineThenPrevious()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        P.Name.SetValue('n1');
        P.Previous();
        AssertShown('10000', 'n1', P."Line No.".Value(), P.Name.Value());
        Assert.AreEqual(1, Rows.Count(), 'stored rows after this step');
        P.Close();
        AssertStored('10000:n1');
    end;

    [Test]
    procedure LineAtEndRolledBack_ItsNumberStillCounts()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Commit();
        P.OpenEdit();
        P.Last();
        P.New();
        P.Name.SetValue('n1');
        asserterror begin
            P.New();
            Error('fine');
        end;
        Assert.ExpectedError('fine');
        AssertShown('0', '', P."Line No.".Value(), P.Name.Value());
        Assert.AreEqual(1, Rows.Count(), 'stored rows after this step');
        P.Name.SetValue('n2');
        AssertShown('0', 'n2', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('10:a 20010:n2');
    end;

    [Test]
    procedure LineMidListRolledBack_ItsNumberStillCounts()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        P.New();
        P.Name.SetValue('n1');
        asserterror begin
            P.New();
            Error('fine');
        end;
        Assert.ExpectedError('fine');
        AssertShown('0', '', P."Line No.".Value(), P.Name.Value());
        Assert.AreEqual(2, Rows.Count(), 'stored rows after this step');
        P.Name.SetValue('n2');
        AssertShown('0', 'n2', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('10:a 17:n2 20:b');
    end;

    [Test]
    procedure EmptyListLineAfterNewRolledBack_ItsNumberStillCounts()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        P.New();
        P.Name.SetValue('n1');
        asserterror begin
            P.New();
            Error('fine');
        end;
        Assert.ExpectedError('fine');
        AssertShown('0', '', P."Line No.".Value(), P.Name.Value());
        Assert.AreEqual(0, Rows.Count(), 'stored rows after this step');
        P.Name.SetValue('n2');
        AssertShown('0', 'n2', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('30000:n2');
    end;

    [Test]
    procedure SavedLineRolledBackByCode_ThenNew()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        P.New();
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        asserterror Error('roll');
        P.New();
        asserterror P.Name.SetValue('n2');
        Assert.ExpectedError('Validation error for Field: Name,  Message = ''This field cannot be validated since the key fields are not valid.''');
    end;

    [Test]
    procedure SavedLineRolledBackByCode_ThenFirstThenNew()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        P.New();
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        asserterror Error('roll');
        P.First();
        P.Next();
        P.New();
        asserterror P.Name.SetValue('n2');
        Assert.ExpectedError('Validation error for Field: Name,  Message = ''This field cannot be validated since the key fields are not valid.''');
    end;

    [Test]
    procedure TypedLine_ActionWithoutUpdate_ThenNew()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        P.New();
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        Hook.SetAction('NOP');
        P.RunCmd.Invoke();
        AssertShown('15', 'n1', P."Line No.".Value(), P.Name.Value());
        P.New();
        P.Name.SetValue('n2');
        AssertShown('0', 'n2', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('10:a 15:n1 17:n2 20:b');
    end;

    [Test]
    procedure TypedLineAtEnd_ActionWithoutUpdate_ThenNew()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.Last();
        P.New();
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        Hook.SetAction('NOP');
        P.RunCmd.Invoke();
        AssertShown('10020', 'n1', P."Line No.".Value(), P.Name.Value());
        P.New();
        P.Name.SetValue('n2');
        AssertShown('0', 'n2', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('10:a 20:b 10020:n1 20020:n2');
    end;

    [Test]
    procedure EmptyListTypedLine_ActionWithoutUpdate_ThenNew()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        Hook.SetAction('NOP');
        P.RunCmd.Invoke();
        AssertShown('10000', 'n1', P."Line No.".Value(), P.Name.Value());
        P.New();
        P.Name.SetValue('n2');
        AssertShown('0', 'n2', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('10000:n1 20000:n2');
    end;

    [Test]
    procedure TypedLineAtEnd_ActionUpdateFalse_ThenNew()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.Last();
        P.New();
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        Hook.SetAction('UPD');
        P.RunCmd.Invoke();
        AssertShown('10020', 'n1', P."Line No.".Value(), P.Name.Value());
        P.New();
        P.Name.SetValue('n2');
        AssertShown('0', 'n2', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('10:a 20:b 10020:n1 20020:n2');
    end;

    [Test]
    procedure EmptyListTypedLine_ActionUpdateFalse_ThenNew()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        Hook.SetAction('UPD');
        P.RunCmd.Invoke();
        AssertShown('10000', 'n1', P."Line No.".Value(), P.Name.Value());
        P.New();
        P.Name.SetValue('n2');
        AssertShown('0', 'n2', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('10000:n1 20000:n2');
    end;

    [Test]
    procedure TypedLine_ActionUpdateTrue_ThenNew()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        P.New();
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        Hook.SetAction('UPDT');
        P.RunCmd.Invoke();
        AssertShown('15', 'n1', P."Line No.".Value(), P.Name.Value());
        P.New();
        P.Name.SetValue('n2');
        AssertShown('0', 'n2', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('10:a 15:n1 17:n2 20:b');
    end;

    [Test]
    procedure TypedLineAtEnd_ActionUpdateTrue_ThenNew()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.Last();
        P.New();
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        Hook.SetAction('UPDT');
        P.RunCmd.Invoke();
        AssertShown('10020', 'n1', P."Line No.".Value(), P.Name.Value());
        P.New();
        P.Name.SetValue('n2');
        AssertShown('0', 'n2', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('10:a 20:b 10020:n1 20020:n2');
    end;

    [Test]
    procedure EmptyListTypedLine_ActionUpdateTrue_ThenNew()
    var
        P: TestPage "ASN List";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        Hook.SetAction('UPDT');
        P.RunCmd.Invoke();
        AssertShown('10000', 'n1', P."Line No.".Value(), P.Name.Value());
        P.New();
        P.Name.SetValue('n2');
        AssertShown('0', 'n2', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('10000:n1 20000:n2');
    end;

    [Test]
    procedure TypedLine_ActionWithoutUpdate_ThenCommitAndNew()
    var
        P: TestPage "ASN List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        P.New();
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        Hook.SetAction('NOP');
        P.RunCmd.Invoke();
        Commit();
        asserterror begin
            P.New();
            Error('fine');
        end;
        Assert.ExpectedError('fine');
        AssertShown('0', '', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('10:a 15:n1 20:b');
    end;

    [Test]
    procedure Delayed_EmptyListValueWithoutNew_WhenTheRowIsStored()
    var
        P: TestPage "ASN Delayed List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        P.Name.SetValue('n1');
        AssertShown('0', 'n1', P."Line No.".Value(), P.Name.Value());
        Assert.AreEqual(0, Rows.Count(), 'stored rows after this step');
        P.Tag.SetValue('X');
        AssertShown('0', 'n1', P."Line No.".Value(), P.Name.Value());
        Assert.AreEqual(0, Rows.Count(), 'stored rows after this step');
        P.Close();
        AssertStored('10000:n1');
    end;

    [Test]
    procedure Delayed_EmptyListOtherFieldWithoutNew_WhenTheRowIsStored()
    var
        P: TestPage "ASN Delayed List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        P.Tag.SetValue('X');
        AssertShown('0', '', P."Line No.".Value(), P.Name.Value());
        Assert.AreEqual(0, Rows.Count(), 'stored rows after this step');
        P.Name.SetValue('n1');
        AssertShown('0', 'n1', P."Line No.".Value(), P.Name.Value());
        Assert.AreEqual(0, Rows.Count(), 'stored rows after this step');
        P.Close();
        AssertStored('10000:n1');
    end;

    [Test]
    procedure Delayed_EmptyListValueAfterNew_WhenTheRowIsStored()
    var
        P: TestPage "ASN Delayed List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        asserterror begin
            P.New();
            Error('fine');
        end;
        Assert.ExpectedError('fine');
        P.Name.SetValue('n1');
        AssertShown('0', 'n1', P."Line No.".Value(), P.Name.Value());
        Assert.AreEqual(0, Rows.Count(), 'stored rows after this step');
        P.Tag.SetValue('X');
        AssertShown('0', 'n1', P."Line No.".Value(), P.Name.Value());
        Assert.AreEqual(0, Rows.Count(), 'stored rows after this step');
        P.Close();
        AssertStored('20000:n1');
    end;

    [Test]
    procedure Delayed_EmptyListValueAfterNewTwice_WhenTheRowIsStored()
    var
        P: TestPage "ASN Delayed List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        asserterror begin
            P.New();
            Error('fine');
        end;
        Assert.ExpectedError('fine');
        asserterror begin
            P.New();
            Error('fine');
        end;
        Assert.ExpectedError('fine');
        P.Name.SetValue('n1');
        AssertShown('0', 'n1', P."Line No.".Value(), P.Name.Value());
        Assert.AreEqual(0, Rows.Count(), 'stored rows after this step');
        P.Tag.SetValue('X');
        AssertShown('0', 'n1', P."Line No.".Value(), P.Name.Value());
        Assert.AreEqual(0, Rows.Count(), 'stored rows after this step');
        P.Close();
        AssertStored('30000:n1');
    end;

    [Test]
    procedure Delayed_ValueAfterNextPastLast_WhenTheRowIsStored()
    var
        P: TestPage "ASN Delayed List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10000, 'a', 'X');
        Commit();
        P.OpenEdit();
        P.Last();
        P.Next();
        P.Name.SetValue('n1');
        AssertShown('0', 'n1', P."Line No.".Value(), P.Name.Value());
        Assert.AreEqual(1, Rows.Count(), 'stored rows after this step');
        P.Tag.SetValue('X');
        AssertShown('0', 'n1', P."Line No.".Value(), P.Name.Value());
        Assert.AreEqual(1, Rows.Count(), 'stored rows after this step');
        P.Close();
        AssertStored('10000:a 20000:n1');
    end;

    [Test]
    procedure Delayed_ValueAfterNewAtEnd_WhenTheRowIsStored()
    var
        P: TestPage "ASN Delayed List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10000, 'a', 'X');
        Commit();
        P.OpenEdit();
        P.Last();
        asserterror begin
            P.New();
            Error('fine');
        end;
        Assert.ExpectedError('fine');
        P.Name.SetValue('n1');
        AssertShown('0', 'n1', P."Line No.".Value(), P.Name.Value());
        Assert.AreEqual(1, Rows.Count(), 'stored rows after this step');
        P.Tag.SetValue('X');
        AssertShown('0', 'n1', P."Line No.".Value(), P.Name.Value());
        Assert.AreEqual(1, Rows.Count(), 'stored rows after this step');
        P.Close();
        AssertStored('10000:a 20000:n1');
    end;

    [Test]
    procedure Delayed_EmptyListLineRolledBack_ItsNumberStillCounts()
    var
        P: TestPage "ASN Delayed List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        P.Name.SetValue('n1');
        AssertShown('0', 'n1', P."Line No.".Value(), P.Name.Value());
        Assert.AreEqual(0, Rows.Count(), 'stored rows after this step');
        asserterror begin
            P.New();
            Error('fine');
        end;
        Assert.ExpectedError('fine');
        P.Name.SetValue('n2');
        AssertShown('0', 'n2', P."Line No.".Value(), P.Name.Value());
        Assert.AreEqual(0, Rows.Count(), 'stored rows after this step');
        P.Close();
        AssertStored('20000:n2');
    end;

    [Test]
    procedure Delayed_EmptyListKeyTypedWithoutNew_WhenTheRowIsStored()
    var
        P: TestPage "ASN Delayed List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        P."Line No.".SetValue(7);
        AssertShown('7', '', P."Line No.".Value(), P.Name.Value());
        Assert.AreEqual(0, Rows.Count(), 'stored rows after this step');
        P.Name.SetValue('n1');
        AssertShown('7', 'n1', P."Line No.".Value(), P.Name.Value());
        Assert.AreEqual(0, Rows.Count(), 'stored rows after this step');
        P.Close();
        AssertStored('7:n1');
    end;

    [Test]
    procedure Delayed_NoRoomAfterSavedLine_NewRaises_PageOnRowBelow()
    var
        P: TestPage "ASN Delayed List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(12, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        P.New();
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        AssertShown('0', 'n1', P."Line No.".Value(), P.Name.Value());
        Commit();
        asserterror P.New();
        Assert.ExpectedError('The line cannot be split.');
        AssertShown('12', 'b', P."Line No.".Value(), P.Name.Value());
        P.Next();
        AssertShown('0', '', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('10:a 12:b');
    end;

    [Test]
    procedure Delayed_NoRoomAfterSavedLine_ValueGoesToRowBelow()
    var
        P: TestPage "ASN Delayed List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(12, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        P.New();
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        Commit();
        asserterror P.New();
        Assert.ExpectedError('The line cannot be split.');
        P.Name.SetValue('z');
        AssertShown('12', 'z', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('10:a 12:z');
    end;

    [Test]
    procedure Delayed_NoRoomAfterSavedLine_PreviousTwice()
    var
        P: TestPage "ASN Delayed List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(12, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        P.New();
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        Commit();
        asserterror P.New();
        Assert.ExpectedError('The line cannot be split.');
        P.Previous();
        AssertShown('11', 'n1', P."Line No.".Value(), P.Name.Value());
        P.Previous();
        AssertShown('10', 'a', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('10:a 12:b');
    end;

    [Test]
    procedure Delayed_SavedLine_NextTwice()
    var
        P: TestPage "ASN Delayed List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        P.New();
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        AssertShown('0', 'n1', P."Line No.".Value(), P.Name.Value());
        P.Next();
        AssertShown('20', 'b', P."Line No.".Value(), P.Name.Value());
        P.Next();
        AssertShown('0', '', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('10:a 15:n1 20:b');
    end;

    [Test]
    procedure Delayed_SavedLine_ActionUpdateFalse_ThenNew()
    var
        P: TestPage "ASN Delayed List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        P.New();
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        Hook.SetAction('UPD');
        P.RunCmd.Invoke();
        AssertShown('15', 'n1', P."Line No.".Value(), P.Name.Value());
        P.New();
        P.Name.SetValue('n2');
        AssertShown('0', 'n2', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('10:a 15:n1 17:n2 20:b');
    end;

    [Test]
    procedure Delayed_SavedLine_CodeDeletesIt_ThenNew()
    var
        P: TestPage "ASN Delayed List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        P.New();
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        Rows.SetRange(Name, 'n1');
        Rows.DeleteAll();
        Commit();
        P.New();
        P.Name.SetValue('n2');
        AssertShown('0', 'n2', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('10:a 15:n1 20:b 10020:n2');
    end;

    [Test]
    procedure Delayed_LineWithTypedKeyBelowTheNextRow_ThenNew()
    var
        P: TestPage "ASN Delayed List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        P.New();
        P."Line No.".SetValue(25);
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        Commit();
        asserterror P.New();
        Assert.ExpectedError('The line cannot be split.');
        AssertShown('20', 'b', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('10:a 20:b');
    end;

    [Test]
    procedure Delayed_EmptyListCommittedLine_NewRolledBack_ThenValue()
    var
        P: TestPage "ASN Delayed List";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        Commit();
        asserterror begin
            P.New();
            Error('fine');
        end;
        Assert.ExpectedError('fine');
        P.Name.SetValue('n2');
        AssertShown('0', 'n2', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('20000:n2');
    end;

    [Test]
    procedure Delayed_EmptyListLineThenPrevious()
    var
        P: TestPage "ASN Delayed List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        P.Name.SetValue('n1');
        P.Previous();
        AssertShown('0', 'n1', P."Line No.".Value(), P.Name.Value());
        Assert.AreEqual(0, Rows.Count(), 'stored rows after this step');
        P.Close();
        AssertStored('10000:n1');
    end;

    [Test]
    procedure Delayed_SavedLineRolledBackByCode_ThenNew()
    var
        P: TestPage "ASN Delayed List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        P.New();
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        asserterror Error('roll');
        P.New();
        P.Name.SetValue('n2');
        AssertShown('0', 'n2', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('10:a 15:n1 17:n2 20:b');
    end;

    [Test]
    procedure Delayed_SavedLineRolledBackByCode_ThenFirstThenNew()
    var
        P: TestPage "ASN Delayed List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        P.New();
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        asserterror Error('roll');
        P.First();
        AssertShown('10', 'a', P."Line No.".Value(), P.Name.Value());
        P.Next();
        AssertShown('15', 'n1', P."Line No.".Value(), P.Name.Value());
        P.New();
        P.Name.SetValue('n2');
        AssertShown('0', 'n2', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('10:a 15:n1 17:n2 20:b');
    end;

    [Test]
    procedure Delayed_TypedLine_ActionWithoutUpdate_ThenNew()
    var
        P: TestPage "ASN Delayed List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        P.New();
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        Hook.SetAction('NOP');
        P.RunCmd.Invoke();
        AssertShown('15', 'n1', P."Line No.".Value(), P.Name.Value());
        P.New();
        P.Name.SetValue('n2');
        AssertShown('0', 'n2', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('10:a 15:n1 17:n2 20:b');
    end;

    [Test]
    procedure Delayed_TypedLineAtEnd_ActionWithoutUpdate_ThenNew()
    var
        P: TestPage "ASN Delayed List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.Last();
        P.New();
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        Hook.SetAction('NOP');
        P.RunCmd.Invoke();
        AssertShown('10020', 'n1', P."Line No.".Value(), P.Name.Value());
        P.New();
        P.Name.SetValue('n2');
        AssertShown('0', 'n2', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('10:a 20:b 10020:n1 20020:n2');
    end;

    [Test]
    procedure Delayed_EmptyListTypedLine_ActionWithoutUpdate_ThenNew()
    var
        P: TestPage "ASN Delayed List";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        Hook.SetAction('NOP');
        P.RunCmd.Invoke();
        AssertShown('10000', 'n1', P."Line No.".Value(), P.Name.Value());
        P.New();
        P.Name.SetValue('n2');
        AssertShown('0', 'n2', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('10000:n1 20000:n2');
    end;

    [Test]
    procedure Delayed_TypedLineAtEnd_ActionUpdateFalse_ThenNew()
    var
        P: TestPage "ASN Delayed List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.Last();
        P.New();
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        Hook.SetAction('UPD');
        P.RunCmd.Invoke();
        AssertShown('10020', 'n1', P."Line No.".Value(), P.Name.Value());
        P.New();
        P.Name.SetValue('n2');
        AssertShown('0', 'n2', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('10:a 20:b 10020:n1 20020:n2');
    end;

    [Test]
    procedure Delayed_EmptyListTypedLine_ActionUpdateFalse_ThenNew()
    var
        P: TestPage "ASN Delayed List";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        Hook.SetAction('UPD');
        P.RunCmd.Invoke();
        AssertShown('10000', 'n1', P."Line No.".Value(), P.Name.Value());
        P.New();
        P.Name.SetValue('n2');
        AssertShown('0', 'n2', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('10000:n1 20000:n2');
    end;

    [Test]
    procedure Delayed_TypedLine_ActionUpdateTrue_ThenNew()
    var
        P: TestPage "ASN Delayed List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        P.New();
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        Hook.SetAction('UPDT');
        P.RunCmd.Invoke();
        AssertShown('15', 'n1', P."Line No.".Value(), P.Name.Value());
        P.New();
        P.Name.SetValue('n2');
        AssertShown('0', 'n2', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('10:a 15:n1 17:n2 20:b');
    end;

    [Test]
    procedure Delayed_TypedLineAtEnd_ActionUpdateTrue_ThenNew()
    var
        P: TestPage "ASN Delayed List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.Last();
        P.New();
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        Hook.SetAction('UPDT');
        P.RunCmd.Invoke();
        AssertShown('10020', 'n1', P."Line No.".Value(), P.Name.Value());
        P.New();
        P.Name.SetValue('n2');
        AssertShown('0', 'n2', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('10:a 20:b 10020:n1 20020:n2');
    end;

    [Test]
    procedure Delayed_EmptyListTypedLine_ActionUpdateTrue_ThenNew()
    var
        P: TestPage "ASN Delayed List";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        Hook.SetAction('UPDT');
        P.RunCmd.Invoke();
        AssertShown('10000', 'n1', P."Line No.".Value(), P.Name.Value());
        P.New();
        P.Name.SetValue('n2');
        AssertShown('0', 'n2', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('10000:n1 20000:n2');
    end;

    [Test]
    procedure Delayed_TypedLine_ActionWithoutUpdate_ThenCommitAndNew()
    var
        P: TestPage "ASN Delayed List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        P.New();
        P.Name.SetValue('n1');
        P.Tag.SetValue('X');
        Hook.SetAction('NOP');
        P.RunCmd.Invoke();
        Commit();
        asserterror begin
            P.New();
            Error('fine');
        end;
        Assert.ExpectedError('fine');
        AssertShown('0', '', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('10:a 15:n1 20:b');
    end;

    local procedure Initialize()
    var
        Rows: Record "ASN Row";
    begin
        Hook.Reset();
        Rows.DeleteAll();
    end;

    local procedure SeedThreeRows()
    var
        Rows: Record "ASN Row";
    begin
        Rows.Put(10000, 'a', 'X');
        Rows.Put(14000, 'b', '');
        Rows.Put(30000, 'c', 'X');
    end;

    local procedure LineNoOf(LineName: Text): Integer
    var
        Rows: Record "ASN Row";
    begin
        Rows.SetRange(Name, LineName);
        Rows.FindFirst();
        exit(Rows."Line No.");
    end;

    local procedure AssertShown(LineNo: Text; LineName: Text; ShownNo: Text; ShownName: Text)
    begin
        Assert.AreEqual(LineNo, ShownNo, 'line number the page shows');
        Assert.AreEqual(LineName, ShownName, 'name the page shows');
    end;

    /// <summary>All stored rows in primary key order, as `number:name`.</summary>
    local procedure AssertStored(Expected: Text)
    var
        Rows: Record "ASN Row";
        Found: Text;
    begin
        if Rows.FindSet() then
            repeat
                Found += Format(Rows."Line No.", 0, 9) + ':' + Rows.Name + ' ';
            until Rows.Next() = 0;
        Assert.AreEqual(Expected, Found.TrimEnd(), 'stored rows');
    end;
}
