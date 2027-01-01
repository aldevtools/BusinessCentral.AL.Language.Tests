// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autosplitkey-property
// Scope: in-scope
// Fixtures used: ASN Key Line, ASN Key Hook, ASN Two Key List, ASN Delayed Two Key List; shared Assert (60021)
// local object: the pages set AutoSplitKey, the tables run a hook from OnValidate, and the tests commit.
// BC versions: 27.5+
// Probe: written against BC 28.5 (a top-level List page over a two-field primary key).
// Each test drives the page, closes it, and asserts the line number BC stored for the new line, or the error that `New()` raises.
// The tests from NoRoomBetweenRows_NewRaises_PageOnRowBelow on cover the line New() starts after a line the page saved,
// and the moment a line is stored. Each asserts what the page shows at each step and the rows stored at the end, or the error a
// step raises.
// The tests named Delayed_* run the same steps on "ASN Delayed Two Key List", a page with DelayedInsert: the tests with an action, and
// the tests whose result differs from the page without it.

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

    [Test]
    procedure NoRoomBetweenRows_NewRaises_PageOnRowBelow()
    var
        P: TestPage "ASN Two Key List";
        Rows: Record "ASN Key Line";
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
        AssertStored('H1/10:a H1/11:b');
    end;

    [Test]
    procedure NoRoomBetweenRows_NextFromRowBelow_BlankLine()
    var
        P: TestPage "ASN Two Key List";
        Rows: Record "ASN Key Line";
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
        AssertStored('H1/10:a H1/11:b');
    end;

    [Test]
    procedure NoRoomBetweenRows_ValueGoesToRowBelow()
    var
        P: TestPage "ASN Two Key List";
        Rows: Record "ASN Key Line";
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
        AssertStored('H1/10:a H1/11:n1');
    end;

    [Test]
    procedure RoomForOneLine_NewRolledBack_ValueTakesTheNumber()
    var
        P: TestPage "ASN Two Key List";
        Rows: Record "ASN Key Line";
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
        AssertStored('/11:n1 H1/10:a H1/12:b');
    end;

    [Test]
    procedure RoomForOneLine_SecondNewRaises_PageOnRowBelow()
    var
        P: TestPage "ASN Two Key List";
        Rows: Record "ASN Key Line";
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
        AssertStored('H1/10:a H1/12:b');
    end;

    [Test]
    procedure RoomForOneLine_SecondNewRaises_ValueGoesToRowBelow()
    var
        P: TestPage "ASN Two Key List";
        Rows: Record "ASN Key Line";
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
        AssertStored('H1/10:a H1/12:n1');
    end;

    [Test]
    procedure RoomForOneLine_NewAfterTypedLineRaises_LineRolledBack()
    var
        P: TestPage "ASN Two Key List";
        Rows: Record "ASN Key Line";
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
        AssertStored('H1/10:a H1/12:b');
    end;

    [Test]
    procedure RoomForTwoLines_ThirdNewRaises_PageOnRowBelow()
    var
        P: TestPage "ASN Two Key List";
        Rows: Record "ASN Key Line";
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
        AssertStored('H1/10:a H1/13:b');
    end;

    [Test]
    procedure RoomForTwoLines_SecondBlankLineTakesTheSecondNumber()
    var
        P: TestPage "ASN Two Key List";
        Rows: Record "ASN Key Line";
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
        AssertStored('/12:n1 H1/10:a H1/13:b');
    end;

    [Test]
    procedure EmptyListValueWithoutNew_WhenTheRowIsStored()
    var
        P: TestPage "ASN Two Key List";
        Rows: Record "ASN Key Line";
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
        AssertStored('/10000:n1');
    end;

    [Test]
    procedure EmptyListOtherFieldWithoutNew_WhenTheRowIsStored()
    var
        P: TestPage "ASN Two Key List";
        Rows: Record "ASN Key Line";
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
        AssertStored('/10000:n1');
    end;

    [Test]
    procedure EmptyListValueAfterNew_WhenTheRowIsStored()
    var
        P: TestPage "ASN Two Key List";
        Rows: Record "ASN Key Line";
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
        AssertStored('/20000:n1');
    end;

    [Test]
    procedure EmptyListValueAfterNewTwice_WhenTheRowIsStored()
    var
        P: TestPage "ASN Two Key List";
        Rows: Record "ASN Key Line";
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
        AssertStored('/30000:n1');
    end;

    [Test]
    procedure ValueAfterNextPastLast_WhenTheRowIsStored()
    var
        P: TestPage "ASN Two Key List";
        Rows: Record "ASN Key Line";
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
        AssertStored('/20000:n1 H1/10000:a');
    end;

    [Test]
    procedure ValueAfterNewAtEnd_WhenTheRowIsStored()
    var
        P: TestPage "ASN Two Key List";
        Rows: Record "ASN Key Line";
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
        AssertStored('/20000:n1 H1/10000:a');
    end;

    [Test]
    procedure EmptyListLineRolledBack_ItsNumberStillCounts()
    var
        P: TestPage "ASN Two Key List";
        Rows: Record "ASN Key Line";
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
        AssertStored('/20000:n2');
    end;

    [Test]
    procedure EmptyListKeyTypedWithoutNew_WhenTheRowIsStored()
    var
        P: TestPage "ASN Two Key List";
        Rows: Record "ASN Key Line";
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
        AssertStored('/7:n1');
    end;

    [Test]
    procedure LineSavedByNew_NextLineBetweenItAndRowBelow()
    var
        P: TestPage "ASN Two Key List";
        Rows: Record "ASN Key Line";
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
        AssertStored('/15:n1 /17:n2 H1/10:a H1/20:b');
    end;

    [Test]
    procedure ThreeLinesInARowMidList_EachSplitsTheRestOfTheGap()
    var
        P: TestPage "ASN Two Key List";
        Rows: Record "ASN Key Line";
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
        AssertStored('/15:n1 /17:n2 /18:n3 H1/10:a H1/20:b');
    end;

    [Test]
    procedure ThreeLinesInARowAtEnd_StepTenThousand()
    var
        P: TestPage "ASN Two Key List";
        Rows: Record "ASN Key Line";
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
        AssertStored('/10020:n1 /20020:n2 /30020:n3 H1/10:a H1/20:b');
    end;

    [Test]
    procedure NoRoomAfterSavedLine_NewRaises_PageOnRowBelow()
    var
        P: TestPage "ASN Two Key List";
        Rows: Record "ASN Key Line";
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
        AssertStored('/11:n1 H1/10:a H1/12:b');
    end;

    [Test]
    procedure NoRoomAfterSavedLine_ValueGoesToRowBelow()
    var
        P: TestPage "ASN Two Key List";
        Rows: Record "ASN Key Line";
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
        AssertStored('/11:n1 H1/10:a H1/12:z');
    end;

    [Test]
    procedure NoRoomAfterSavedLine_PreviousTwice()
    var
        P: TestPage "ASN Two Key List";
        Rows: Record "ASN Key Line";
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
        AssertStored('/11:n1 H1/10:a H1/12:b');
    end;

    [Test]
    procedure SavedLine_NextTwice()
    var
        P: TestPage "ASN Two Key List";
        Rows: Record "ASN Key Line";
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
        AssertStored('/15:n1 H1/10:a H1/20:b');
    end;

    [Test]
    procedure SavedLine_PreviousTwice()
    var
        P: TestPage "ASN Two Key List";
        Rows: Record "ASN Key Line";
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
        AssertStored('/15:n1 H1/10:a H1/20:b');
    end;

    [Test]
    procedure SavedLine_FirstThenNextTwice()
    var
        P: TestPage "ASN Two Key List";
        Rows: Record "ASN Key Line";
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
        AssertStored('/15:n1 H1/10:a H1/20:b');
    end;

    [Test]
    procedure SavedLine_LastThenPreviousTwice()
    var
        P: TestPage "ASN Two Key List";
        Rows: Record "ASN Key Line";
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
        AssertStored('/15:n1 H1/10:a H1/20:b');
    end;

    [Test]
    procedure SavedLine_NextThenNew_NumberAfterThatRow()
    var
        P: TestPage "ASN Two Key List";
        Rows: Record "ASN Key Line";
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
        AssertStored('/15:n1 /10020:n2 H1/10:a H1/20:b');
    end;

    [Test]
    procedure SavedLine_PreviousThenNew_NumberBelowThatRow()
    var
        P: TestPage "ASN Two Key List";
        Rows: Record "ASN Key Line";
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
        AssertStored('/12:n2 /15:n1 H1/10:a H1/20:b');
    end;

    [Test]
    procedure SavedLine_FirstThenNew_NumberBelowFirstRow()
    var
        P: TestPage "ASN Two Key List";
        Rows: Record "ASN Key Line";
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
        AssertStored('/12:n2 /15:n1 H1/10:a H1/20:b');
    end;

    [Test]
    procedure SavedLine_LastThenNew_NumberAfterLast()
    var
        P: TestPage "ASN Two Key List";
        Rows: Record "ASN Key Line";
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
        AssertStored('/15:n1 /10020:n2 H1/10:a H1/20:b');
    end;

    [Test]
    procedure SavedLine_ActionUpdateFalse_ThenNew()
    var
        P: TestPage "ASN Two Key List";
        Rows: Record "ASN Key Line";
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
        asserterror P.New();
        Assert.ExpectedError('The line cannot be split.');
    end;

    [Test]
    procedure SavedLine_CodeStoresTheNextNumber_ThenNew()
    var
        P: TestPage "ASN Two Key List";
        Rows: Record "ASN Key Line";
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
        AssertStored('/15:n1 H1/10:a H1/17:n2 H1/20:b');
    end;

    [Test]
    procedure SavedLine_CodeDeletesIt_ThenNew()
    var
        P: TestPage "ASN Two Key List";
        Rows: Record "ASN Key Line";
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
        P: TestPage "ASN Two Key List";
        Rows: Record "ASN Key Line";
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
        AssertStored('/5:n1 /12:n2 H1/10:a H1/20:b');
    end;

    [Test]
    procedure LineWithTypedKeyBelowTheNextRow_ThenNew()
    var
        P: TestPage "ASN Two Key List";
        Rows: Record "ASN Key Line";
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
        AssertStored('/25: H1/10:a H1/20:b');
    end;

    [Test]
    procedure EmptyListThreeLinesInARow_StepTenThousand()
    var
        P: TestPage "ASN Two Key List";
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
        AssertStored('/10000:n1 /20000:n2 /30000:n3');
    end;

    [Test]
    procedure EmptyListCommittedLine_NewRolledBack_ThenValue()
    var
        P: TestPage "ASN Two Key List";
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
        AssertStored('/10000: /20000:n2');
    end;

    [Test]
    procedure EmptyListLineThenNextThenValue_StepTenThousand()
    var
        P: TestPage "ASN Two Key List";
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
        AssertStored('/10000:n1 /20000:n2');
    end;

    [Test]
    procedure EmptyListLineThenPrevious()
    var
        P: TestPage "ASN Two Key List";
        Rows: Record "ASN Key Line";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        P.Name.SetValue('n1');
        P.Previous();
        AssertShown('10000', 'n1', P."Line No.".Value(), P.Name.Value());
        Assert.AreEqual(1, Rows.Count(), 'stored rows after this step');
        P.Close();
        AssertStored('/10000:n1');
    end;

    [Test]
    procedure LineAtEndRolledBack_ItsNumberStillCounts()
    var
        P: TestPage "ASN Two Key List";
        Rows: Record "ASN Key Line";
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
        AssertStored('/20010:n2 H1/10:a');
    end;

    [Test]
    procedure LineMidListRolledBack_ItsNumberStillCounts()
    var
        P: TestPage "ASN Two Key List";
        Rows: Record "ASN Key Line";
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
        AssertStored('/17:n2 H1/10:a H1/20:b');
    end;

    [Test]
    procedure EmptyListLineAfterNewRolledBack_ItsNumberStillCounts()
    var
        P: TestPage "ASN Two Key List";
        Rows: Record "ASN Key Line";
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
        AssertStored('/30000:n2');
    end;

    [Test]
    procedure SavedLineRolledBackByCode_ThenNew()
    var
        P: TestPage "ASN Two Key List";
        Rows: Record "ASN Key Line";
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
        P: TestPage "ASN Two Key List";
        Rows: Record "ASN Key Line";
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
    procedure SecondLineWithoutTheTypedHead_NumberFromSavedLine()
    var
        P: TestPage "ASN Two Key List";
        Rows: Record "ASN Key Line";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        P.New();
        P.Head.SetValue('H1');
        P.Name.SetValue('n1');
        P.New();
        P.Name.SetValue('n2');
        AssertShown('0', 'n2', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('/17:n2 H1/10:a H1/15:n1 H1/20:b');
    end;

    [Test]
    procedure FirstLineWithALaterHead_NextLineNumber()
    var
        P: TestPage "ASN Two Key List";
        Rows: Record "ASN Key Line";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        P.New();
        P.Head.SetValue('Z9');
        P.Name.SetValue('n1');
        P.New();
        P.Name.SetValue('n2');
        AssertShown('0', 'n2', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('/17:n2 H1/10:a H1/20:b Z9/15:n1');
    end;

    [Test]
    procedure TwoLinesWithTheHeadTyped_NextLineBetweenThem()
    var
        P: TestPage "ASN Two Key List";
        Rows: Record "ASN Key Line";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        P.New();
        P.Head.SetValue('H1');
        P.Name.SetValue('n1');
        P.New();
        P.Head.SetValue('H1');
        P.Name.SetValue('n2');
        AssertShown('17', 'n2', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('H1/10:a H1/15:n1 H1/17:n2 H1/20:b');
    end;

    [Test]
    procedure LineAtEndWithTheHeadTyped_NextLineAfterIt()
    var
        P: TestPage "ASN Two Key List";
        Rows: Record "ASN Key Line";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.Last();
        P.New();
        P.Head.SetValue('H1');
        P.Name.SetValue('n1');
        P.New();
        P.Name.SetValue('n2');
        AssertShown('0', 'n2', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('/20020:n2 H1/10:a H1/20:b H1/10020:n1');
    end;

    [Test]
    procedure TypedLine_ActionWithoutUpdate_ThenNew()
    var
        P: TestPage "ASN Two Key List";
        Rows: Record "ASN Key Line";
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
        asserterror P.New();
        Assert.ExpectedError('The line cannot be split.');
    end;

    [Test]
    procedure TypedLineAtEnd_ActionWithoutUpdate_ThenNew()
    var
        P: TestPage "ASN Two Key List";
        Rows: Record "ASN Key Line";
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
        asserterror P.New();
        Assert.ExpectedError('The line cannot be split.');
    end;

    [Test]
    procedure EmptyListTypedLine_ActionWithoutUpdate_ThenNew()
    var
        P: TestPage "ASN Two Key List";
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
        AssertStored('/10000:n1 /20000:n2');
    end;

    [Test]
    procedure TypedLineAtEnd_ActionUpdateFalse_ThenNew()
    var
        P: TestPage "ASN Two Key List";
        Rows: Record "ASN Key Line";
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
        asserterror P.New();
        Assert.ExpectedError('The line cannot be split.');
    end;

    [Test]
    procedure EmptyListTypedLine_ActionUpdateFalse_ThenNew()
    var
        P: TestPage "ASN Two Key List";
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
        AssertStored('/10000:n1 /20000:n2');
    end;

    [Test]
    procedure TypedLine_ActionUpdateTrue_ThenNew()
    var
        P: TestPage "ASN Two Key List";
        Rows: Record "ASN Key Line";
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
        asserterror P.New();
        Assert.ExpectedError('The line cannot be split.');
    end;

    [Test]
    procedure TypedLineAtEnd_ActionUpdateTrue_ThenNew()
    var
        P: TestPage "ASN Two Key List";
        Rows: Record "ASN Key Line";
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
        asserterror P.New();
        Assert.ExpectedError('The line cannot be split.');
    end;

    [Test]
    procedure EmptyListTypedLine_ActionUpdateTrue_ThenNew()
    var
        P: TestPage "ASN Two Key List";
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
        AssertStored('/10000:n1 /20000:n2');
    end;

    [Test]
    procedure TypedLine_ActionWithoutUpdate_ThenCommitAndNew()
    var
        P: TestPage "ASN Two Key List";
        Rows: Record "ASN Key Line";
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
        asserterror P.New();
        Assert.ExpectedError('The line cannot be split.');
        AssertShown('10', 'a', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('/15:n1 H1/10:a H1/20:b');
    end;

    [Test]
    procedure Delayed_NoRoomAfterSavedLine_NewRaises_PageOnRowBelow()
    var
        P: TestPage "ASN Delayed Two Key List";
        Rows: Record "ASN Key Line";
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
        AssertStored('H1/10:a H1/12:b');
    end;

    [Test]
    procedure Delayed_NoRoomAfterSavedLine_ValueGoesToRowBelow()
    var
        P: TestPage "ASN Delayed Two Key List";
        Rows: Record "ASN Key Line";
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
        AssertStored('H1/10:a H1/12:z');
    end;

    [Test]
    procedure Delayed_NoRoomAfterSavedLine_PreviousTwice()
    var
        P: TestPage "ASN Delayed Two Key List";
        Rows: Record "ASN Key Line";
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
        AssertStored('H1/10:a H1/12:b');
    end;

    [Test]
    procedure Delayed_SavedLine_NextTwice()
    var
        P: TestPage "ASN Delayed Two Key List";
        Rows: Record "ASN Key Line";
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
        AssertStored('/15:n1 H1/10:a H1/20:b');
    end;

    [Test]
    procedure Delayed_SavedLine_ActionUpdateFalse_ThenNew()
    var
        P: TestPage "ASN Delayed Two Key List";
        Rows: Record "ASN Key Line";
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
        asserterror P.New();
        Assert.ExpectedError('The line cannot be split.');
    end;

    [Test]
    procedure Delayed_SavedLine_CodeDeletesIt_ThenNew()
    var
        P: TestPage "ASN Delayed Two Key List";
        Rows: Record "ASN Key Line";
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
        AssertStored('/15:n1 /10020:n2 H1/10:a H1/20:b');
    end;

    [Test]
    procedure Delayed_LineWithTypedKeyBelowTheNextRow_ThenNew()
    var
        P: TestPage "ASN Delayed Two Key List";
        Rows: Record "ASN Key Line";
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
        AssertStored('H1/10:a H1/20:b');
    end;

    [Test]
    procedure Delayed_EmptyListCommittedLine_NewRolledBack_ThenValue()
    var
        P: TestPage "ASN Delayed Two Key List";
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
        AssertStored('/20000:n2');
    end;

    [Test]
    procedure Delayed_EmptyListLineThenPrevious()
    var
        P: TestPage "ASN Delayed Two Key List";
        Rows: Record "ASN Key Line";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        P.Name.SetValue('n1');
        P.Previous();
        AssertShown('0', 'n1', P."Line No.".Value(), P.Name.Value());
        Assert.AreEqual(0, Rows.Count(), 'stored rows after this step');
        P.Close();
        AssertStored('/10000:n1');
    end;

    [Test]
    procedure Delayed_SavedLineRolledBackByCode_ThenNew()
    var
        P: TestPage "ASN Delayed Two Key List";
        Rows: Record "ASN Key Line";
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
        AssertStored('/15:n1 /17:n2 H1/10:a H1/20:b');
    end;

    [Test]
    procedure Delayed_SavedLineRolledBackByCode_ThenFirstThenNew()
    var
        P: TestPage "ASN Delayed Two Key List";
        Rows: Record "ASN Key Line";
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
        AssertStored('/15:n1 /17:n2 H1/10:a H1/20:b');
    end;

    [Test]
    procedure Delayed_TwoLinesWithTheHeadTyped_NextLineBetweenThem()
    var
        P: TestPage "ASN Delayed Two Key List";
        Rows: Record "ASN Key Line";
    begin
        Initialize();
        Rows.Put(10, 'a', 'X');
        Rows.Put(20, 'b', 'X');
        Commit();
        P.OpenEdit();
        P.First();
        P.New();
        P.Head.SetValue('H1');
        P.Name.SetValue('n1');
        P.New();
        P.Head.SetValue('H1');
        P.Name.SetValue('n2');
        AssertShown('0', 'n2', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('H1/10:a H1/15:n1 H1/17:n2 H1/20:b');
    end;

    [Test]
    procedure Delayed_TypedLine_ActionWithoutUpdate_ThenNew()
    var
        P: TestPage "ASN Delayed Two Key List";
        Rows: Record "ASN Key Line";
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
        asserterror P.New();
        Assert.ExpectedError('The line cannot be split.');
    end;

    [Test]
    procedure Delayed_TypedLineAtEnd_ActionWithoutUpdate_ThenNew()
    var
        P: TestPage "ASN Delayed Two Key List";
        Rows: Record "ASN Key Line";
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
        asserterror P.New();
        Assert.ExpectedError('The line cannot be split.');
    end;

    [Test]
    procedure Delayed_EmptyListTypedLine_ActionWithoutUpdate_ThenNew()
    var
        P: TestPage "ASN Delayed Two Key List";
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
        AssertStored('/10000:n1 /20000:n2');
    end;

    [Test]
    procedure Delayed_TypedLineAtEnd_ActionUpdateFalse_ThenNew()
    var
        P: TestPage "ASN Delayed Two Key List";
        Rows: Record "ASN Key Line";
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
        asserterror P.New();
        Assert.ExpectedError('The line cannot be split.');
    end;

    [Test]
    procedure Delayed_EmptyListTypedLine_ActionUpdateFalse_ThenNew()
    var
        P: TestPage "ASN Delayed Two Key List";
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
        AssertStored('/10000:n1 /20000:n2');
    end;

    [Test]
    procedure Delayed_TypedLine_ActionUpdateTrue_ThenNew()
    var
        P: TestPage "ASN Delayed Two Key List";
        Rows: Record "ASN Key Line";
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
        asserterror P.New();
        Assert.ExpectedError('The line cannot be split.');
    end;

    [Test]
    procedure Delayed_TypedLineAtEnd_ActionUpdateTrue_ThenNew()
    var
        P: TestPage "ASN Delayed Two Key List";
        Rows: Record "ASN Key Line";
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
        asserterror P.New();
        Assert.ExpectedError('The line cannot be split.');
    end;

    [Test]
    procedure Delayed_EmptyListTypedLine_ActionUpdateTrue_ThenNew()
    var
        P: TestPage "ASN Delayed Two Key List";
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
        AssertStored('/10000:n1 /20000:n2');
    end;

    [Test]
    procedure Delayed_TypedLine_ActionWithoutUpdate_ThenCommitAndNew()
    var
        P: TestPage "ASN Delayed Two Key List";
        Rows: Record "ASN Key Line";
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
        asserterror P.New();
        Assert.ExpectedError('The line cannot be split.');
        AssertShown('10', 'a', P."Line No.".Value(), P.Name.Value());
        P.Close();
        AssertStored('/15:n1 H1/10:a H1/20:b');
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

    local procedure AssertShown(LineNo: Text; LineName: Text; ShownNo: Text; ShownName: Text)
    begin
        Assert.AreEqual(LineNo, ShownNo, 'line number the page shows');
        Assert.AreEqual(LineName, ShownName, 'name the page shows');
    end;

    /// <summary>All stored rows in primary key order, as `head/number:name`.</summary>
    local procedure AssertStored(Expected: Text)
    var
        Rows: Record "ASN Key Line";
        Found: Text;
    begin
        if Rows.FindSet() then
            repeat
                Found += Rows."Head Code" + '/' + Format(Rows."Line No.", 0, 9) + ':' + Rows.Name + ' ';
            until Rows.Next() = 0;
        Assert.AreEqual(Expected, Found.TrimEnd(), 'stored rows');
    end;
}
