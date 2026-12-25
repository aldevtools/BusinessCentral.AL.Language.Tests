// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autosplitkey-property
// Scope: in-scope
// Fixtures used: ASN Row, ASN Row Hook, ASN Delayed List; shared Assert (60021)
// local object: the pages set AutoSplitKey, the tables run a hook from OnValidate, and the tests commit.
// BC versions: 27.5+
// Probe: written against BC 28.5 (a top-level List page with DelayedInsert; the tests with an action, and the tests whose result differs from "ASN Saved Line List").
// The line that New() starts after a line the page saved, and the moment a line is stored. Each test asserts what the page shows
// at each step and the rows stored at the end, or the error a step raises.

codeunit 94404 "ASN Saved Line Delayed"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Hook: Codeunit "ASN Row Hook";

    [Test]
    procedure EmptyListValueWithoutNew_WhenTheRowIsStored()
    var
        P: TestPage "ASN Delayed List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        P.Name.SetValue('n1');
        AssertShown('0', '', P."Line No.".Value(), P.Name.Value());
        Assert.AreEqual(0, Rows.Count(), 'stored rows after this step');
        P.Tag.SetValue('X');
        AssertShown('0', '', P."Line No.".Value(), P.Name.Value());
        Assert.AreEqual(0, Rows.Count(), 'stored rows after this step');
        P.Close();
        AssertStored('10000:n1');
    end;

    [Test]
    procedure EmptyListOtherFieldWithoutNew_WhenTheRowIsStored()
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
        AssertShown('0', '', P."Line No.".Value(), P.Name.Value());
        Assert.AreEqual(0, Rows.Count(), 'stored rows after this step');
        P.Close();
        AssertStored('10000:n1');
    end;

    [Test]
    procedure EmptyListValueAfterNew_WhenTheRowIsStored()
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
        AssertShown('0', '', P."Line No.".Value(), P.Name.Value());
        Assert.AreEqual(0, Rows.Count(), 'stored rows after this step');
        P.Tag.SetValue('X');
        AssertShown('0', '', P."Line No.".Value(), P.Name.Value());
        Assert.AreEqual(0, Rows.Count(), 'stored rows after this step');
        P.Close();
        AssertStored('20000:n1');
    end;

    [Test]
    procedure EmptyListValueAfterNewTwice_WhenTheRowIsStored()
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
        AssertShown('0', '', P."Line No.".Value(), P.Name.Value());
        Assert.AreEqual(0, Rows.Count(), 'stored rows after this step');
        P.Tag.SetValue('X');
        AssertShown('0', '', P."Line No.".Value(), P.Name.Value());
        Assert.AreEqual(0, Rows.Count(), 'stored rows after this step');
        P.Close();
        AssertStored('30000:n1');
    end;

    [Test]
    procedure ValueAfterNextPastLast_WhenTheRowIsStored()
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
        AssertShown('0', '', P."Line No.".Value(), P.Name.Value());
        Assert.AreEqual(1, Rows.Count(), 'stored rows after this step');
        P.Tag.SetValue('X');
        AssertShown('0', '', P."Line No.".Value(), P.Name.Value());
        Assert.AreEqual(1, Rows.Count(), 'stored rows after this step');
        P.Close();
        AssertStored('10000:a 20000:n1');
    end;

    [Test]
    procedure ValueAfterNewAtEnd_WhenTheRowIsStored()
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
        AssertShown('0', '', P."Line No.".Value(), P.Name.Value());
        Assert.AreEqual(1, Rows.Count(), 'stored rows after this step');
        P.Tag.SetValue('X');
        AssertShown('0', '', P."Line No.".Value(), P.Name.Value());
        Assert.AreEqual(1, Rows.Count(), 'stored rows after this step');
        P.Close();
        AssertStored('10000:a 20000:n1');
    end;

    [Test]
    procedure EmptyListLineRolledBack_ItsNumberStillCounts()
    var
        P: TestPage "ASN Delayed List";
        Rows: Record "ASN Row";
    begin
        Initialize();
        Commit();
        P.OpenEdit();
        P.Name.SetValue('n1');
        AssertShown('0', '', P."Line No.".Value(), P.Name.Value());
        Assert.AreEqual(0, Rows.Count(), 'stored rows after this step');
        asserterror begin
            P.New();
            Error('fine');
        end;
        Assert.ExpectedError('fine');
        P.Name.SetValue('n2');
        AssertShown('0', '', P."Line No.".Value(), P.Name.Value());
        Assert.AreEqual(0, Rows.Count(), 'stored rows after this step');
        P.Close();
        AssertStored('20000:n2');
    end;

    [Test]
    procedure EmptyListKeyTypedWithoutNew_WhenTheRowIsStored()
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
        AssertShown('7', '', P."Line No.".Value(), P.Name.Value());
        Assert.AreEqual(0, Rows.Count(), 'stored rows after this step');
        P.Close();
        AssertStored('7:n1');
    end;

    [Test]
    procedure NoRoomAfterSavedLine_NewRaises_PageOnRowBelow()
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
    procedure NoRoomAfterSavedLine_ValueGoesToRowBelow()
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
    procedure NoRoomAfterSavedLine_PreviousTwice()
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
    procedure SavedLine_NextTwice()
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
    procedure SavedLine_ActionUpdateFalse_ThenNew()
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
    procedure SavedLine_CodeDeletesIt_ThenNew()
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
    procedure LineWithTypedKeyBelowTheNextRow_ThenNew()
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
    procedure EmptyListCommittedLine_NewRolledBack_ThenValue()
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
    procedure EmptyListLineThenPrevious()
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
    procedure SavedLineRolledBackByCode_ThenNew()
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
    procedure SavedLineRolledBackByCode_ThenFirstThenNew()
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
    procedure TypedLine_ActionWithoutUpdate_ThenNew()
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
    procedure TypedLineAtEnd_ActionWithoutUpdate_ThenNew()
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
    procedure EmptyListTypedLine_ActionWithoutUpdate_ThenNew()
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
    procedure TypedLineAtEnd_ActionUpdateFalse_ThenNew()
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
    procedure EmptyListTypedLine_ActionUpdateFalse_ThenNew()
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
    procedure TypedLine_ActionUpdateTrue_ThenNew()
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
    procedure TypedLineAtEnd_ActionUpdateTrue_ThenNew()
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
    procedure EmptyListTypedLine_ActionUpdateTrue_ThenNew()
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
    procedure TypedLine_ActionWithoutUpdate_ThenCommitAndNew()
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
