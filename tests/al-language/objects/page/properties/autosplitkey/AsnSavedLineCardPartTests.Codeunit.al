// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autosplitkey-property
// Scope: in-scope
// Fixtures used: ASN Line, ASN Head, ASN Line Hook, ASN Card, ASN Part; shared Assert (60021)
// local object: the pages set AutoSplitKey, the tables run a hook from OnValidate, and the tests commit.
// BC versions: 27.5+
// Probe: written against BC 28.5 (a ListPart on a Card page).
// The line that New() starts after a line the page saved, and the moment a line is stored. Each test asserts what the page shows
// at each step and the rows stored at the end, or the error a step raises.

codeunit 94402 "ASN Saved Line Card Part"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Hook: Codeunit "ASN Line Hook";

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
        AssertShown('11', '', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        Assert.AreEqual(2, Rows.Count(), 'stored rows after this step');
        P.Close();
        AssertStored('10:a 11:b');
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
        AssertShown('11', '', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Lines.Next();
        AssertShown('0', '', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Lines.Next();
        AssertShown('0', '', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Close();
        AssertStored('10:a 11:b');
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
        AssertShown('11', '', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Close();
        AssertStored('10:a 11:n1');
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
        AssertShown('0', '', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Close();
        AssertStored('10:a 11:n1 12:b');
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
        AssertShown('12', '', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        Assert.AreEqual(2, Rows.Count(), 'stored rows after this step');
        P.Close();
        AssertStored('10:a 12:b');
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
        AssertShown('12', '', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Close();
        AssertStored('10:a 12:n1');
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
        AssertShown('12', '', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        Assert.AreEqual(2, Rows.Count(), 'stored rows after this step');
        P.Close();
        AssertStored('10:a 12:b');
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
        AssertShown('13', '', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Close();
        AssertStored('10:a 13:b');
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
        AssertShown('0', '', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        P.Close();
        AssertStored('10:a 12:n1 13:b');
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
        AssertShown('10000', '', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        Assert.AreEqual(1, Rows.Count(), 'stored rows after this step');
        P.Lines.Tag.SetValue('X');
        AssertShown('10000', '', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        Assert.AreEqual(1, Rows.Count(), 'stored rows after this step');
        P.Close();
        AssertStored('10000:n1');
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
        AssertShown('10000', '', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        Assert.AreEqual(1, Rows.Count(), 'stored rows after this step');
        P.Close();
        AssertStored('10000:n1');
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
        AssertShown('0', '', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        Assert.AreEqual(0, Rows.Count(), 'stored rows after this step');
        P.Lines.Tag.SetValue('X');
        AssertShown('20000', '', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        Assert.AreEqual(1, Rows.Count(), 'stored rows after this step');
        P.Close();
        AssertStored('20000:n1');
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
        AssertShown('0', '', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        Assert.AreEqual(0, Rows.Count(), 'stored rows after this step');
        P.Lines.Tag.SetValue('X');
        AssertShown('30000', '', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        Assert.AreEqual(1, Rows.Count(), 'stored rows after this step');
        P.Close();
        AssertStored('30000:n1');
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
        AssertShown('0', '', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        Assert.AreEqual(1, Rows.Count(), 'stored rows after this step');
        P.Lines.Tag.SetValue('X');
        AssertShown('20000', '', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        Assert.AreEqual(2, Rows.Count(), 'stored rows after this step');
        P.Close();
        AssertStored('10000:a 20000:n1');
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
        AssertShown('0', '', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        Assert.AreEqual(1, Rows.Count(), 'stored rows after this step');
        P.Lines.Tag.SetValue('X');
        AssertShown('20000', '', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        Assert.AreEqual(2, Rows.Count(), 'stored rows after this step');
        P.Close();
        AssertStored('10000:a 20000:n1');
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
        AssertShown('10000', '', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        Assert.AreEqual(1, Rows.Count(), 'stored rows after this step');
        asserterror begin
            P.Lines.New();
            Error('fine');
        end;
        Assert.ExpectedError('fine');
        P.Lines.Name.SetValue('n2');
        AssertShown('0', '', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        Assert.AreEqual(0, Rows.Count(), 'stored rows after this step');
        P.Close();
        AssertStored('20000:n2');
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
        AssertShown('7', '', P.Lines."Line No.".Value(), P.Lines.Name.Value());
        Assert.AreEqual(1, Rows.Count(), 'stored rows after this step');
        P.Close();
        AssertStored('7:n1');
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
        Assert.ExpectedError('Validation error for Field: Name, Message = ''This field cannot be validated since the key fields are not valid.''');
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
        Assert.ExpectedError('Validation error for Field: Name, Message = ''This field cannot be validated since the key fields are not valid.''');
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
        Assert.ExpectedError('Validation error for Field: Name, Message = ''This field cannot be validated since the key fields are not valid.''');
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
