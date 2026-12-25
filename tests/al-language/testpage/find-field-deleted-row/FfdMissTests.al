// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-findfirstfield-method
// Scope: in-scope
// Fixtures used: LT FFD Row (68003), LT FFD List (68000), LT FFD Card (68001)
// Probe: written against a local BC 28.5 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Claim: where a miss leaves a card and a list after the row was deleted; GoToKey and GoToRecord for a key no row has as a
// statement on a card; the error code of Truncate on a virtual table.

codeunit 68006 "LT FFD Miss After Delete"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    local procedure Setup(Codes: Text)
    var
        Row: Record "LT FFD Row";
        C: Text;
    begin
        Row.DeleteAll();
        foreach C in Codes.Split(',') do begin
            Row."Code" := CopyStr(C, 1, 10);
            Row.Descr := CopyStr(LowerCase(C), 1, 30);
            Row.Insert();
        end;
        Commit();
        ClearLastError();
    end;

    [Test]
    procedure Card_GoToRecord_Stmt()
    var
        P: TestPage "LT FFD Card";
        Row: Record "LT FFD Row";
    begin
        Setup('A,B');
        P.OpenView();
        Row."Code" := 'Z';
        asserterror
        begin
            P.GoToRecord(Row);
            Error('noerr');
        end;
        Assert.AreEqual('OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=A', StrSubstNo('OBS|%1|%2|cur=%3', GetLastErrorText(), GetLastErrorCode(), P."Code".Value()), 'observed');
    end;

    [Test]
    procedure Card_GoToKey_Lowercase()
    var
        P: TestPage "LT FFD Card";
        Row: Record "LT FFD Row";
    begin
        Setup('A,B');
        P.OpenView();
        asserterror
        begin
            P.GoToKey('b');
            Error('noerr');
        end;
        Assert.AreEqual('OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=A', StrSubstNo('OBS|%1|%2|cur=%3', GetLastErrorText(), GetLastErrorCode(), P."Code".Value()), 'observed');
    end;

    [Test]
    procedure Card_GoToKey_IntegerValue_NoSuchRow()
    var
        P: TestPage "LT FFD Card";
        Row: Record "LT FFD Row";
    begin
        Setup('A,B');
        P.OpenView();
        asserterror
        begin
            P.GoToKey(1);
            Error('noerr');
        end;
        Assert.AreEqual('OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=A', StrSubstNo('OBS|%1|%2|cur=%3', GetLastErrorText(), GetLastErrorCode(), P."Code".Value()), 'observed');
    end;

    [Test]
    procedure Card_GoToKey_Edit_Lowercase()
    var
        P: TestPage "LT FFD Card";
        Row: Record "LT FFD Row";
    begin
        Setup('A,B');
        P.OpenEdit();
        asserterror
        begin
            P.GoToKey('b');
            Error('noerr');
        end;
        Assert.AreEqual('OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=A', StrSubstNo('OBS|%1|%2|cur=%3', GetLastErrorText(), GetLastErrorCode(), P."Code".Value()), 'observed');
    end;

    [Test]
    procedure Card_Prev4_Miss()
    var
        P: TestPage "LT FFD Card";
        Row: Record "LT FFD Row";
    begin
        Setup('A,B,C,D');
        P.OpenView();
        P.GoToKey('B');
        Row.Get('B');
        Row.Delete();
        Commit();
        asserterror
        begin
            P.FindPreviousField(P.Descr, 'z');
            Error('noerr');
        end;
        Assert.AreEqual('OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=D', StrSubstNo('OBS|%1|%2|cur=%3', GetLastErrorText(), GetLastErrorCode(), P."Code".Value()), 'observed');
    end;

    [Test]
    procedure Card_Next4_Miss()
    var
        P: TestPage "LT FFD Card";
        Row: Record "LT FFD Row";
    begin
        Setup('A,B,C,D');
        P.OpenView();
        P.GoToKey('B');
        Row.Get('B');
        Row.Delete();
        Commit();
        asserterror
        begin
            P.FindNextField(P.Descr, 'z');
            Error('noerr');
        end;
        Assert.AreEqual('OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=D', StrSubstNo('OBS|%1|%2|cur=%3', GetLastErrorText(), GetLastErrorCode(), P."Code".Value()), 'observed');
    end;

    [Test]
    procedure Card_First4_Miss()
    var
        P: TestPage "LT FFD Card";
        Row: Record "LT FFD Row";
    begin
        Setup('A,B,C,D');
        P.OpenView();
        P.GoToKey('C');
        Row.Get('C');
        Row.Delete();
        Commit();
        asserterror
        begin
            P.FindFirstField(P.Descr, 'z');
            Error('noerr');
        end;
        Assert.AreEqual('OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=D', StrSubstNo('OBS|%1|%2|cur=%3', GetLastErrorText(), GetLastErrorCode(), P."Code".Value()), 'observed');
    end;

    [Test]
    procedure List_Prev4_Miss()
    var
        P: TestPage "LT FFD List";
        Row: Record "LT FFD Row";
    begin
        Setup('A,B,C,D');
        P.OpenView();
        P.GoToKey('B');
        Row.Get('B');
        Row.Delete();
        Commit();
        asserterror
        begin
            P.FindPreviousField(P.Descr, 'z');
            Error('noerr');
        end;
        Assert.AreEqual('OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=B', StrSubstNo('OBS|%1|%2|cur=%3', GetLastErrorText(), GetLastErrorCode(), P."Code".Value()), 'observed');
    end;

    [Test]
    procedure List_Next4_Miss()
    var
        P: TestPage "LT FFD List";
        Row: Record "LT FFD Row";
    begin
        Setup('A,B,C,D');
        P.OpenView();
        P.GoToKey('B');
        Row.Get('B');
        Row.Delete();
        Commit();
        asserterror
        begin
            P.FindNextField(P.Descr, 'z');
            Error('noerr');
        end;
        Assert.AreEqual('OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=B', StrSubstNo('OBS|%1|%2|cur=%3', GetLastErrorText(), GetLastErrorCode(), P."Code".Value()), 'observed');
    end;

    [Test]
    procedure List_First4_Miss()
    var
        P: TestPage "LT FFD List";
        Row: Record "LT FFD Row";
    begin
        Setup('A,B,C,D');
        P.OpenView();
        P.GoToKey('C');
        Row.Get('C');
        Row.Delete();
        Commit();
        asserterror
        begin
            P.FindFirstField(P.Descr, 'z');
            Error('noerr');
        end;
        Assert.AreEqual('OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=C', StrSubstNo('OBS|%1|%2|cur=%3', GetLastErrorText(), GetLastErrorCode(), P."Code".Value()), 'observed');
    end;
}

codeunit 68007 "LT FFD GoTo Truncate"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    local procedure Card(var P: TestPage "LT FFD Card"; Edit: Boolean; Mode: Integer)
    var
        Row: Record "LT FFD Row";
    begin
        Row.DeleteAll();
        Row."Code" := 'A';
        Row.Insert();
        Row."Code" := 'B';
        Row.Insert();
        Commit();
        if Mode = 0 then
            P.OpenView()
        else
            P.OpenEdit();
        if Edit then
            P.Descr.SetValue('typed');
        ClearLastError();
    end;

    local procedure Miss(Edit: Boolean; Mode: Integer; Expected: Text)
    var
        P: TestPage "LT FFD Card";
        T: Text;
        C: Text;
    begin
        Card(P, Edit, Mode);
        asserterror
        begin
            P.GoToKey('Z');
            Error('noerr');
        end;
        T := GetLastErrorText();
        C := GetLastErrorCode();
        Assert.AreEqual(Expected, StrSubstNo('OBS|%1|%2|cur=%3/%4', T, C, P."Code".Value(), P.Descr.Value()), 'observed');
    end;

    [Test]
    procedure CardGoTo_View()
    begin
        Miss(false, 0, 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=A/');
    end;

    [Test]
    procedure CardGoTo_Edit()
    begin
        Miss(false, 1, 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=A/');
    end;

    [Test]
    procedure CardGoTo_EditTyped()
    begin
        Miss(true, 1, 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=A/typed');
    end;

    local procedure Report(Ran: Text; Expected: Text)
    begin
        Assert.AreEqual(Expected, StrSubstNo('OBS|%1|%2|%3', Ran, GetLastErrorText(), GetLastErrorCode()), 'observed');
    end;

    [TryFunction]
    local procedure TryIntegerStmt()
    var
        I: Record Integer;
    begin
        I.Truncate();
    end;

    [TryFunction]
    local procedure TryIntegerUsed(var R: Boolean)
    var
        I: Record Integer;
    begin
        R := I.Truncate();
    end;

    [Test]
    procedure Integer_Outside_Stmt()
    var
        I: Record Integer;
    begin
        ClearLastError();
        asserterror
        begin
            I.Truncate();
            Error('noerr');
        end;
        Report('-', 'OBS|-|The table does not support truncation.|DB:Ok');
    end;

    [Test]
    procedure Integer_Outside_Used()
    var
        I: Record Integer;
        R: Boolean;
    begin
        ClearLastError();
        R := I.Truncate();
        Report(Format(R), 'OBS|No|The table does not support truncation.|DB:Ok');
    end;

    [Test]
    procedure Integer_Try_Stmt()
    var
        R: Boolean;
    begin
        ClearLastError();
        R := TryIntegerStmt();
        Report(Format(R), 'OBS|No|The table does not support truncation.|DB:Ok');
    end;

    [Test]
    procedure Integer_Try_Used()
    var
        R: Boolean;
        Inner: Boolean;
    begin
        ClearLastError();
        R := TryIntegerUsed(Inner);
        Report(Format(R) + '/' + Format(Inner), 'OBS|Yes/No|The table does not support truncation.|DB:Ok');
    end;

    [TryFunction]
    local procedure TryAllObjStmt()
    var
        O: Record AllObj;
    begin
        O.Truncate();
    end;

    [TryFunction]
    local procedure TryAllObjUsed(var R: Boolean)
    var
        O: Record AllObj;
    begin
        R := O.Truncate();
    end;

    [Test]
    procedure AllObj_Outside_Stmt()
    var
        O: Record AllObj;
    begin
        ClearLastError();
        asserterror
        begin
            O.Truncate();
            Error('noerr');
        end;
        Report('-', 'OBS|-|The table does not support truncation.|DB:Ok');
    end;

    [Test]
    procedure AllObj_Outside_Used()
    var
        O: Record AllObj;
        R: Boolean;
    begin
        ClearLastError();
        R := O.Truncate();
        Report(Format(R), 'OBS|No|The table does not support truncation.|DB:Ok');
    end;

    [Test]
    procedure AllObj_Try_Stmt()
    var
        R: Boolean;
    begin
        ClearLastError();
        R := TryAllObjStmt();
        Report(Format(R), 'OBS|No|The table does not support truncation.|DB:Ok');
    end;

    [Test]
    procedure AllObj_Try_Used()
    var
        R: Boolean;
        Inner: Boolean;
    begin
        ClearLastError();
        R := TryAllObjUsed(Inner);
        Report(Format(R) + '/' + Format(Inner), 'OBS|Yes/No|The table does not support truncation.|DB:Ok');
    end;
}
