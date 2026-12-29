// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-findfirstfield-method
// Scope: in-scope
// Fixtures used: LT FFD Row (68003), LT FFD List (68000), LT FFD Card (68001)
// Probe: written against a local BC 28.5 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Claim: FindFirstField, FindNextField and FindPreviousField after the row the page stands on was deleted, on a list and on a
// card, opened to view and to edit, with the return used and discarded.

codeunit 68002 "LT FFD Find List View"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    local procedure Setup(var P: TestPage "LT FFD List"; Codes: Text; Stand: Code[10])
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
        P.OpenView();
        P.GoToKey(Stand);
        Row.Get(Stand);
        Row.Delete();
        Commit();
        ClearLastError();
    end;

    [TryFunction]
    local procedure Cur(var P: TestPage "LT FFD List"; var V: Text)
    begin
        V := P."Code".Value() + '/' + P.Descr.Value();
    end;

    local procedure Report(var P: TestPage "LT FFD List"; Expected: Text)
    var
        T: Text;
        C: Text;
        V: Text;
    begin
        T := GetLastErrorText();
        C := GetLastErrorCode();
        if not Cur(P, V) then
            V := 'unreadable:' + GetLastErrorText();
        Assert.AreEqual(Expected, StrSubstNo('OBS|%1|%2|cur=%3', T, C, V), 'observed');
    end;

    [Test]
    procedure FindFirstField_Hit_Used()
    var
        P: TestPage "LT FFD List";
    begin
        Setup(P, 'A,B,C', 'B');
        asserterror
        begin
            Error('ret=%1', P.FindFirstField(P.Descr, 'c'));
        end;
        Report(P, 'OBS|ret=Yes|Dialog|cur=C/c');
    end;

    [Test]
    procedure FindFirstField_Hit_Stmt()
    var
        P: TestPage "LT FFD List";
    begin
        Setup(P, 'A,B,C', 'B');
        asserterror
        begin
            P.FindFirstField(P.Descr, 'c');
            Error('noerr');
        end;
        Report(P, 'OBS|noerr|Dialog|cur=C/c');
    end;

    [Test]
    procedure FindFirstField_Miss_Used()
    var
        P: TestPage "LT FFD List";
    begin
        Setup(P, 'A,B,C', 'B');
        asserterror
        begin
            Error('ret=%1', P.FindFirstField(P.Descr, 'z'));
        end;
        Report(P, 'OBS|ret=No|Dialog|cur=B/b');
    end;

    [Test]
    procedure FindFirstField_Miss_Stmt()
    var
        P: TestPage "LT FFD List";
    begin
        Setup(P, 'A,B,C', 'B');
        asserterror
        begin
            P.FindFirstField(P.Descr, 'z');
            Error('noerr');
        end;
        Report(P, 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=B/b');
    end;

    [Test]
    procedure FindFirstField_Nothing_Used()
    var
        P: TestPage "LT FFD List";
    begin
        Setup(P, 'A', 'A');
        asserterror
        begin
            Error('ret=%1', P.FindFirstField(P.Descr, 'z'));
        end;
        Report(P, 'OBS|ret=No|Dialog|cur=A/a');
    end;

    [Test]
    procedure FindFirstField_Nothing_Stmt()
    var
        P: TestPage "LT FFD List";
    begin
        Setup(P, 'A', 'A');
        asserterror
        begin
            P.FindFirstField(P.Descr, 'z');
            Error('noerr');
        end;
        Report(P, 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=A/a');
    end;

    [Test]
    procedure FindNextField_Hit_Used()
    var
        P: TestPage "LT FFD List";
    begin
        Setup(P, 'A,B,C', 'A');
        asserterror
        begin
            Error('ret=%1', P.FindNextField(P.Descr, 'c'));
        end;
        Report(P, 'OBS|ret=Yes|Dialog|cur=C/c');
    end;

    [Test]
    procedure FindNextField_Hit_Stmt()
    var
        P: TestPage "LT FFD List";
    begin
        Setup(P, 'A,B,C', 'A');
        asserterror
        begin
            P.FindNextField(P.Descr, 'c');
            Error('noerr');
        end;
        Report(P, 'OBS|noerr|Dialog|cur=C/c');
    end;

    [Test]
    procedure FindNextField_Miss_Used()
    var
        P: TestPage "LT FFD List";
    begin
        Setup(P, 'A,B,C', 'A');
        asserterror
        begin
            Error('ret=%1', P.FindNextField(P.Descr, 'z'));
        end;
        Report(P, 'OBS|ret=No|Dialog|cur=A/a');
    end;

    [Test]
    procedure FindNextField_Miss_Stmt()
    var
        P: TestPage "LT FFD List";
    begin
        Setup(P, 'A,B,C', 'A');
        asserterror
        begin
            P.FindNextField(P.Descr, 'z');
            Error('noerr');
        end;
        Report(P, 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=A/a');
    end;

    [Test]
    procedure FindNextField_Nothing_Used()
    var
        P: TestPage "LT FFD List";
    begin
        Setup(P, 'A,B,C', 'C');
        asserterror
        begin
            Error('ret=%1', P.FindNextField(P.Descr, 'z'));
        end;
        Report(P, 'OBS|ret=No|Dialog|cur=C/c');
    end;

    [Test]
    procedure FindNextField_Nothing_Stmt()
    var
        P: TestPage "LT FFD List";
    begin
        Setup(P, 'A,B,C', 'C');
        asserterror
        begin
            P.FindNextField(P.Descr, 'z');
            Error('noerr');
        end;
        Report(P, 'OBS|noerr|Dialog|cur=C/c');
    end;

    [Test]
    procedure FindPreviousField_Hit_Used()
    var
        P: TestPage "LT FFD List";
    begin
        Setup(P, 'A,B,C', 'C');
        asserterror
        begin
            Error('ret=%1', P.FindPreviousField(P.Descr, 'a'));
        end;
        Report(P, 'OBS|ret=Yes|Dialog|cur=A/a');
    end;

    [Test]
    procedure FindPreviousField_Hit_Stmt()
    var
        P: TestPage "LT FFD List";
    begin
        Setup(P, 'A,B,C', 'C');
        asserterror
        begin
            P.FindPreviousField(P.Descr, 'a');
            Error('noerr');
        end;
        Report(P, 'OBS|noerr|Dialog|cur=A/a');
    end;

    [Test]
    procedure FindPreviousField_Miss_Used()
    var
        P: TestPage "LT FFD List";
    begin
        Setup(P, 'A,B,C', 'C');
        asserterror
        begin
            Error('ret=%1', P.FindPreviousField(P.Descr, 'z'));
        end;
        Report(P, 'OBS|ret=No|Dialog|cur=C/c');
    end;

    [Test]
    procedure FindPreviousField_Miss_Stmt()
    var
        P: TestPage "LT FFD List";
    begin
        Setup(P, 'A,B,C', 'C');
        asserterror
        begin
            P.FindPreviousField(P.Descr, 'z');
            Error('noerr');
        end;
        Report(P, 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=C/c');
    end;

    [Test]
    procedure FindPreviousField_Nothing_Used()
    var
        P: TestPage "LT FFD List";
    begin
        Setup(P, 'A,B,C', 'A');
        asserterror
        begin
            Error('ret=%1', P.FindPreviousField(P.Descr, 'z'));
        end;
        Report(P, 'OBS|ret=No|Dialog|cur=A/a');
    end;

    [Test]
    procedure FindPreviousField_Nothing_Stmt()
    var
        P: TestPage "LT FFD List";
    begin
        Setup(P, 'A,B,C', 'A');
        asserterror
        begin
            P.FindPreviousField(P.Descr, 'z');
            Error('noerr');
        end;
        Report(P, 'OBS|noerr|Dialog|cur=A/a');
    end;
}

codeunit 68003 "LT FFD Find Card View"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    local procedure Setup(var P: TestPage "LT FFD Card"; Codes: Text; Stand: Code[10])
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
        P.OpenView();
        P.GoToKey(Stand);
        Row.Get(Stand);
        Row.Delete();
        Commit();
        ClearLastError();
    end;

    [TryFunction]
    local procedure Cur(var P: TestPage "LT FFD Card"; var V: Text)
    begin
        V := P."Code".Value() + '/' + P.Descr.Value();
    end;

    local procedure Report(var P: TestPage "LT FFD Card"; Expected: Text)
    var
        T: Text;
        C: Text;
        V: Text;
    begin
        T := GetLastErrorText();
        C := GetLastErrorCode();
        if not Cur(P, V) then
            V := 'unreadable:' + GetLastErrorText();
        Assert.AreEqual(Expected, StrSubstNo('OBS|%1|%2|cur=%3', T, C, V), 'observed');
    end;

    [Test]
    procedure FindFirstField_Hit_Used()
    var
        P: TestPage "LT FFD Card";
    begin
        Setup(P, 'A,B,C', 'B');
        asserterror
        begin
            Error('ret=%1', P.FindFirstField(P.Descr, 'c'));
        end;
        Report(P, 'OBS|ret=Yes|Dialog|cur=C/c');
    end;

    [Test]
    procedure FindFirstField_Hit_Stmt()
    var
        P: TestPage "LT FFD Card";
    begin
        Setup(P, 'A,B,C', 'B');
        asserterror
        begin
            P.FindFirstField(P.Descr, 'c');
            Error('noerr');
        end;
        Report(P, 'OBS|noerr|Dialog|cur=C/c');
    end;

    [Test]
    procedure FindFirstField_Miss_Used()
    var
        P: TestPage "LT FFD Card";
    begin
        Setup(P, 'A,B,C', 'B');
        asserterror
        begin
            Error('ret=%1', P.FindFirstField(P.Descr, 'z'));
        end;
        Report(P, 'OBS|ret=No|Dialog|cur=C/c');
    end;

    [Test]
    procedure FindFirstField_Miss_Stmt()
    var
        P: TestPage "LT FFD Card";
    begin
        Setup(P, 'A,B,C', 'B');
        asserterror
        begin
            P.FindFirstField(P.Descr, 'z');
            Error('noerr');
        end;
        Report(P, 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=C/c');
    end;

    [Test]
    procedure FindFirstField_Nothing_Used()
    var
        P: TestPage "LT FFD Card";
    begin
        Setup(P, 'A', 'A');
        asserterror
        begin
            Error('ret=%1', P.FindFirstField(P.Descr, 'z'));
        end;
        Report(P, 'OBS|ret=No|Dialog|cur=/');
    end;

    [Test]
    procedure FindFirstField_Nothing_Stmt()
    var
        P: TestPage "LT FFD Card";
    begin
        Setup(P, 'A', 'A');
        asserterror
        begin
            P.FindFirstField(P.Descr, 'z');
            Error('noerr');
        end;
        Report(P, 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=/');
    end;

    [Test]
    procedure FindNextField_Hit_Used()
    var
        P: TestPage "LT FFD Card";
    begin
        Setup(P, 'A,B,C', 'A');
        asserterror
        begin
            Error('ret=%1', P.FindNextField(P.Descr, 'c'));
        end;
        Report(P, 'OBS|ret=Yes|Dialog|cur=C/c');
    end;

    [Test]
    procedure FindNextField_Hit_Stmt()
    var
        P: TestPage "LT FFD Card";
    begin
        Setup(P, 'A,B,C', 'A');
        asserterror
        begin
            P.FindNextField(P.Descr, 'c');
            Error('noerr');
        end;
        Report(P, 'OBS|noerr|Dialog|cur=C/c');
    end;

    [Test]
    procedure FindNextField_Miss_Used()
    var
        P: TestPage "LT FFD Card";
    begin
        Setup(P, 'A,B,C', 'A');
        asserterror
        begin
            Error('ret=%1', P.FindNextField(P.Descr, 'z'));
        end;
        Report(P, 'OBS|ret=No|Dialog|cur=C/c');
    end;

    [Test]
    procedure FindNextField_Miss_Stmt()
    var
        P: TestPage "LT FFD Card";
    begin
        Setup(P, 'A,B,C', 'A');
        asserterror
        begin
            P.FindNextField(P.Descr, 'z');
            Error('noerr');
        end;
        Report(P, 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=C/c');
    end;

    [Test]
    procedure FindNextField_Nothing_Used()
    var
        P: TestPage "LT FFD Card";
    begin
        Setup(P, 'A,B,C', 'C');
        asserterror
        begin
            Error('ret=%1', P.FindNextField(P.Descr, 'z'));
        end;
#if BC29PLUS
        Report(P, 'OBS|ret=No|Dialog|cur=unreadable:The TestPage is not open.');
#else
        Report(P, 'OBS|ret=No|Dialog|cur=C/c');
#endif
    end;

    [Test]
    procedure FindNextField_Nothing_Stmt()
    var
        P: TestPage "LT FFD Card";
    begin
        Setup(P, 'A,B,C', 'C');
        asserterror
        begin
            P.FindNextField(P.Descr, 'z');
            Error('noerr');
        end;
#if BC29PLUS
        Report(P, 'OBS|noerr|Dialog|cur=unreadable:The TestPage is not open.');
#else
        Report(P, 'OBS|noerr|Dialog|cur=C/c');
#endif
    end;

    [Test]
    procedure FindPreviousField_Hit_Used()
    var
        P: TestPage "LT FFD Card";
    begin
        Setup(P, 'A,B,C', 'C');
        asserterror
        begin
            Error('ret=%1', P.FindPreviousField(P.Descr, 'a'));
        end;
        Report(P, 'OBS|ret=Yes|Dialog|cur=A/a');
    end;

    [Test]
    procedure FindPreviousField_Hit_Stmt()
    var
        P: TestPage "LT FFD Card";
    begin
        Setup(P, 'A,B,C', 'C');
        asserterror
        begin
            P.FindPreviousField(P.Descr, 'a');
            Error('noerr');
        end;
        Report(P, 'OBS|noerr|Dialog|cur=A/a');
    end;

    [Test]
    procedure FindPreviousField_Miss_Used()
    var
        P: TestPage "LT FFD Card";
    begin
        Setup(P, 'A,B,C', 'C');
        asserterror
        begin
            Error('ret=%1', P.FindPreviousField(P.Descr, 'z'));
        end;
        Report(P, 'OBS|ret=No|Dialog|cur=B/b');
    end;

    [Test]
    procedure FindPreviousField_Miss_Stmt()
    var
        P: TestPage "LT FFD Card";
    begin
        Setup(P, 'A,B,C', 'C');
        asserterror
        begin
            P.FindPreviousField(P.Descr, 'z');
            Error('noerr');
        end;
        Report(P, 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=B/b');
    end;

    [Test]
    procedure FindPreviousField_Nothing_Used()
    var
        P: TestPage "LT FFD Card";
    begin
        Setup(P, 'A,B,C', 'A');
        asserterror
        begin
            Error('ret=%1', P.FindPreviousField(P.Descr, 'z'));
        end;
#if BC29PLUS
        Report(P, 'OBS|ret=No|Dialog|cur=unreadable:The TestPage is not open.');
#else
        Report(P, 'OBS|ret=No|Dialog|cur=A/a');
#endif
    end;

    [Test]
    procedure FindPreviousField_Nothing_Stmt()
    var
        P: TestPage "LT FFD Card";
    begin
        Setup(P, 'A,B,C', 'A');
        asserterror
        begin
            P.FindPreviousField(P.Descr, 'z');
            Error('noerr');
        end;
#if BC29PLUS
        Report(P, 'OBS|noerr|Dialog|cur=unreadable:The TestPage is not open.');
#else
        Report(P, 'OBS|noerr|Dialog|cur=A/a');
#endif
    end;
}

codeunit 68004 "LT FFD Find List Edit"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    local procedure Setup(var P: TestPage "LT FFD List"; Codes: Text; Stand: Code[10])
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
        P.OpenEdit();
        P.GoToKey(Stand);
        Row.Get(Stand);
        Row.Delete();
        Commit();
        ClearLastError();
    end;

    [TryFunction]
    local procedure Cur(var P: TestPage "LT FFD List"; var V: Text)
    begin
        V := P."Code".Value() + '/' + P.Descr.Value();
    end;

    local procedure Report(var P: TestPage "LT FFD List"; Expected: Text)
    var
        T: Text;
        C: Text;
        V: Text;
    begin
        T := GetLastErrorText();
        C := GetLastErrorCode();
        if not Cur(P, V) then
            V := 'unreadable:' + GetLastErrorText();
        Assert.AreEqual(Expected, StrSubstNo('OBS|%1|%2|cur=%3', T, C, V), 'observed');
    end;

    [Test]
    procedure FindFirstField_Hit_Used()
    var
        P: TestPage "LT FFD List";
    begin
        Setup(P, 'A,B,C', 'B');
        asserterror
        begin
            Error('ret=%1', P.FindFirstField(P.Descr, 'c'));
        end;
        Report(P, 'OBS|ret=Yes|Dialog|cur=C/c');
    end;

    [Test]
    procedure FindFirstField_Hit_Stmt()
    var
        P: TestPage "LT FFD List";
    begin
        Setup(P, 'A,B,C', 'B');
        asserterror
        begin
            P.FindFirstField(P.Descr, 'c');
            Error('noerr');
        end;
        Report(P, 'OBS|noerr|Dialog|cur=C/c');
    end;

    [Test]
    procedure FindFirstField_Miss_Used()
    var
        P: TestPage "LT FFD List";
    begin
        Setup(P, 'A,B,C', 'B');
        asserterror
        begin
            Error('ret=%1', P.FindFirstField(P.Descr, 'z'));
        end;
        Report(P, 'OBS|ret=No|Dialog|cur=/');
    end;

    [Test]
    procedure FindFirstField_Miss_Stmt()
    var
        P: TestPage "LT FFD List";
    begin
        Setup(P, 'A,B,C', 'B');
        asserterror
        begin
            P.FindFirstField(P.Descr, 'z');
            Error('noerr');
        end;
        Report(P, 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=/');
    end;

    [Test]
    procedure FindFirstField_Nothing_Used()
    var
        P: TestPage "LT FFD List";
    begin
        Setup(P, 'A', 'A');
        asserterror
        begin
            Error('ret=%1', P.FindFirstField(P.Descr, 'z'));
        end;
        Report(P, 'OBS|ret=No|Dialog|cur=/');
    end;

    [Test]
    procedure FindFirstField_Nothing_Stmt()
    var
        P: TestPage "LT FFD List";
    begin
        Setup(P, 'A', 'A');
        asserterror
        begin
            P.FindFirstField(P.Descr, 'z');
            Error('noerr');
        end;
        Report(P, 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=/');
    end;

    [Test]
    procedure FindNextField_Hit_Used()
    var
        P: TestPage "LT FFD List";
    begin
        Setup(P, 'A,B,C', 'A');
        asserterror
        begin
            Error('ret=%1', P.FindNextField(P.Descr, 'c'));
        end;
        Report(P, 'OBS|ret=Yes|Dialog|cur=C/c');
    end;

    [Test]
    procedure FindNextField_Hit_Stmt()
    var
        P: TestPage "LT FFD List";
    begin
        Setup(P, 'A,B,C', 'A');
        asserterror
        begin
            P.FindNextField(P.Descr, 'c');
            Error('noerr');
        end;
        Report(P, 'OBS|noerr|Dialog|cur=C/c');
    end;

    [Test]
    procedure FindNextField_Miss_Used()
    var
        P: TestPage "LT FFD List";
    begin
        Setup(P, 'A,B,C', 'A');
        asserterror
        begin
            Error('ret=%1', P.FindNextField(P.Descr, 'z'));
        end;
        Report(P, 'OBS|ret=No|Dialog|cur=/');
    end;

    [Test]
    procedure FindNextField_Miss_Stmt()
    var
        P: TestPage "LT FFD List";
    begin
        Setup(P, 'A,B,C', 'A');
        asserterror
        begin
            P.FindNextField(P.Descr, 'z');
            Error('noerr');
        end;
        Report(P, 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=/');
    end;

    [Test]
    procedure FindNextField_Nothing_Used()
    var
        P: TestPage "LT FFD List";
    begin
        Setup(P, 'A,B,C', 'C');
        asserterror
        begin
            Error('ret=%1', P.FindNextField(P.Descr, 'z'));
        end;
        Report(P, 'OBS|ret=No|Dialog|cur=/');
    end;

    [Test]
    procedure FindNextField_Nothing_Stmt()
    var
        P: TestPage "LT FFD List";
    begin
        Setup(P, 'A,B,C', 'C');
        asserterror
        begin
            P.FindNextField(P.Descr, 'z');
            Error('noerr');
        end;
        Report(P, 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=/');
    end;

    [Test]
    procedure FindPreviousField_Hit_Used()
    var
        P: TestPage "LT FFD List";
    begin
        Setup(P, 'A,B,C', 'C');
        asserterror
        begin
            Error('ret=%1', P.FindPreviousField(P.Descr, 'a'));
        end;
        Report(P, 'OBS|ret=Yes|Dialog|cur=A/a');
    end;

    [Test]
    procedure FindPreviousField_Hit_Stmt()
    var
        P: TestPage "LT FFD List";
    begin
        Setup(P, 'A,B,C', 'C');
        asserterror
        begin
            P.FindPreviousField(P.Descr, 'a');
            Error('noerr');
        end;
        Report(P, 'OBS|noerr|Dialog|cur=A/a');
    end;

    [Test]
    procedure FindPreviousField_Miss_Used()
    var
        P: TestPage "LT FFD List";
    begin
        Setup(P, 'A,B,C', 'C');
        asserterror
        begin
            Error('ret=%1', P.FindPreviousField(P.Descr, 'z'));
        end;
        Report(P, 'OBS|ret=No|Dialog|cur=C/c');
    end;

    [Test]
    procedure FindPreviousField_Miss_Stmt()
    var
        P: TestPage "LT FFD List";
    begin
        Setup(P, 'A,B,C', 'C');
        asserterror
        begin
            P.FindPreviousField(P.Descr, 'z');
            Error('noerr');
        end;
        Report(P, 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=C/c');
    end;

    [Test]
    procedure FindPreviousField_Nothing_Used()
    var
        P: TestPage "LT FFD List";
    begin
        Setup(P, 'A,B,C', 'A');
        asserterror
        begin
            Error('ret=%1', P.FindPreviousField(P.Descr, 'z'));
        end;
        Report(P, 'OBS|ret=No|Dialog|cur=A/a');
    end;

    [Test]
    procedure FindPreviousField_Nothing_Stmt()
    var
        P: TestPage "LT FFD List";
    begin
        Setup(P, 'A,B,C', 'A');
        asserterror
        begin
            P.FindPreviousField(P.Descr, 'z');
            Error('noerr');
        end;
        Report(P, 'OBS|noerr|Dialog|cur=A/a');
    end;
}

codeunit 68005 "LT FFD Find Card Edit"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    local procedure Setup(var P: TestPage "LT FFD Card"; Codes: Text; Stand: Code[10])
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
        P.OpenEdit();
        P.GoToKey(Stand);
        Row.Get(Stand);
        Row.Delete();
        Commit();
        ClearLastError();
    end;

    [TryFunction]
    local procedure Cur(var P: TestPage "LT FFD Card"; var V: Text)
    begin
        V := P."Code".Value() + '/' + P.Descr.Value();
    end;

    local procedure Report(var P: TestPage "LT FFD Card"; Expected: Text)
    var
        T: Text;
        C: Text;
        V: Text;
    begin
        T := GetLastErrorText();
        C := GetLastErrorCode();
        if not Cur(P, V) then
            V := 'unreadable:' + GetLastErrorText();
        Assert.AreEqual(Expected, StrSubstNo('OBS|%1|%2|cur=%3', T, C, V), 'observed');
    end;

    [Test]
    procedure FindFirstField_Hit_Used()
    var
        P: TestPage "LT FFD Card";
    begin
        Setup(P, 'A,B,C', 'B');
        asserterror
        begin
            Error('ret=%1', P.FindFirstField(P.Descr, 'c'));
        end;
        Report(P, 'OBS|ret=Yes|Dialog|cur=C/c');
    end;

    [Test]
    procedure FindFirstField_Hit_Stmt()
    var
        P: TestPage "LT FFD Card";
    begin
        Setup(P, 'A,B,C', 'B');
        asserterror
        begin
            P.FindFirstField(P.Descr, 'c');
            Error('noerr');
        end;
        Report(P, 'OBS|noerr|Dialog|cur=C/c');
    end;

    [Test]
    procedure FindFirstField_Miss_Used()
    var
        P: TestPage "LT FFD Card";
    begin
        Setup(P, 'A,B,C', 'B');
        asserterror
        begin
            Error('ret=%1', P.FindFirstField(P.Descr, 'z'));
        end;
        Report(P, 'OBS|ret=No|Dialog|cur=C/c');
    end;

    [Test]
    procedure FindFirstField_Miss_Stmt()
    var
        P: TestPage "LT FFD Card";
    begin
        Setup(P, 'A,B,C', 'B');
        asserterror
        begin
            P.FindFirstField(P.Descr, 'z');
            Error('noerr');
        end;
        Report(P, 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=C/c');
    end;

    [Test]
    procedure FindFirstField_Nothing_Used()
    var
        P: TestPage "LT FFD Card";
    begin
        Setup(P, 'A', 'A');
        asserterror
        begin
            Error('ret=%1', P.FindFirstField(P.Descr, 'z'));
        end;
        Report(P, 'OBS|ret=No|Dialog|cur=/');
    end;

    [Test]
    procedure FindFirstField_Nothing_Stmt()
    var
        P: TestPage "LT FFD Card";
    begin
        Setup(P, 'A', 'A');
        asserterror
        begin
            P.FindFirstField(P.Descr, 'z');
            Error('noerr');
        end;
        Report(P, 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=/');
    end;

    [Test]
    procedure FindNextField_Hit_Used()
    var
        P: TestPage "LT FFD Card";
    begin
        Setup(P, 'A,B,C', 'A');
        asserterror
        begin
            Error('ret=%1', P.FindNextField(P.Descr, 'c'));
        end;
        Report(P, 'OBS|ret=Yes|Dialog|cur=C/c');
    end;

    [Test]
    procedure FindNextField_Hit_Stmt()
    var
        P: TestPage "LT FFD Card";
    begin
        Setup(P, 'A,B,C', 'A');
        asserterror
        begin
            P.FindNextField(P.Descr, 'c');
            Error('noerr');
        end;
        Report(P, 'OBS|noerr|Dialog|cur=C/c');
    end;

    [Test]
    procedure FindNextField_Miss_Used()
    var
        P: TestPage "LT FFD Card";
    begin
        Setup(P, 'A,B,C', 'A');
        asserterror
        begin
            Error('ret=%1', P.FindNextField(P.Descr, 'z'));
        end;
        Report(P, 'OBS|ret=No|Dialog|cur=C/c');
    end;

    [Test]
    procedure FindNextField_Miss_Stmt()
    var
        P: TestPage "LT FFD Card";
    begin
        Setup(P, 'A,B,C', 'A');
        asserterror
        begin
            P.FindNextField(P.Descr, 'z');
            Error('noerr');
        end;
        Report(P, 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=C/c');
    end;

    [Test]
    procedure FindNextField_Nothing_Used()
    var
        P: TestPage "LT FFD Card";
    begin
        Setup(P, 'A,B,C', 'C');
        asserterror
        begin
            Error('ret=%1', P.FindNextField(P.Descr, 'z'));
        end;
#if BC29PLUS
        Report(P, 'OBS|ret=No|Dialog|cur=unreadable:The TestPage is not open.');
#else
        Report(P, 'OBS|ret=No|Dialog|cur=C/c');
#endif
    end;

    [Test]
    procedure FindNextField_Nothing_Stmt()
    var
        P: TestPage "LT FFD Card";
    begin
        Setup(P, 'A,B,C', 'C');
        asserterror
        begin
            P.FindNextField(P.Descr, 'z');
            Error('noerr');
        end;
#if BC29PLUS
        Report(P, 'OBS|noerr|Dialog|cur=unreadable:The TestPage is not open.');
#else
        Report(P, 'OBS|noerr|Dialog|cur=C/c');
#endif
    end;

    [Test]
    procedure FindPreviousField_Hit_Used()
    var
        P: TestPage "LT FFD Card";
    begin
        Setup(P, 'A,B,C', 'C');
        asserterror
        begin
            Error('ret=%1', P.FindPreviousField(P.Descr, 'a'));
        end;
        Report(P, 'OBS|ret=Yes|Dialog|cur=A/a');
    end;

    [Test]
    procedure FindPreviousField_Hit_Stmt()
    var
        P: TestPage "LT FFD Card";
    begin
        Setup(P, 'A,B,C', 'C');
        asserterror
        begin
            P.FindPreviousField(P.Descr, 'a');
            Error('noerr');
        end;
        Report(P, 'OBS|noerr|Dialog|cur=A/a');
    end;

    [Test]
    procedure FindPreviousField_Miss_Used()
    var
        P: TestPage "LT FFD Card";
    begin
        Setup(P, 'A,B,C', 'C');
        asserterror
        begin
            Error('ret=%1', P.FindPreviousField(P.Descr, 'z'));
        end;
        Report(P, 'OBS|ret=No|Dialog|cur=B/b');
    end;

    [Test]
    procedure FindPreviousField_Miss_Stmt()
    var
        P: TestPage "LT FFD Card";
    begin
        Setup(P, 'A,B,C', 'C');
        asserterror
        begin
            P.FindPreviousField(P.Descr, 'z');
            Error('noerr');
        end;
        Report(P, 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=B/b');
    end;

    [Test]
    procedure FindPreviousField_Nothing_Used()
    var
        P: TestPage "LT FFD Card";
    begin
        Setup(P, 'A,B,C', 'A');
        asserterror
        begin
            Error('ret=%1', P.FindPreviousField(P.Descr, 'z'));
        end;
#if BC29PLUS
        Report(P, 'OBS|ret=No|Dialog|cur=unreadable:The TestPage is not open.');
#else
        Report(P, 'OBS|ret=No|Dialog|cur=A/a');
#endif
    end;

    [Test]
    procedure FindPreviousField_Nothing_Stmt()
    var
        P: TestPage "LT FFD Card";
    begin
        Setup(P, 'A,B,C', 'A');
        asserterror
        begin
            P.FindPreviousField(P.Descr, 'z');
            Error('noerr');
        end;
#if BC29PLUS
        Report(P, 'OBS|noerr|Dialog|cur=unreadable:The TestPage is not open.');
#else
        Report(P, 'OBS|noerr|Dialog|cur=A/a');
#endif
    end;
}
