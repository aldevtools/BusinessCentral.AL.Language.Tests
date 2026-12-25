// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-findfirstfield-method
// Scope: in-scope
// Fixtures used: LT FFD Row (68003), LT FFD List (68000), LT FFD Card (68001) and the objects of FfdStateObjects.al
// Probe: written against a local BC 28.5 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Claim: the same misses on other page states: page extensions with row triggers, Editable or InsertAllowed false,
// a temporary source, a new record, a part, and a row that was renamed.

codeunit 68009 "LT FFD State Key Miss"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Setup(Codes: Text)
    var
        Row: Record "LT FFD Row";
        C: Text;
    begin
        Row.DeleteAll();
        foreach C in Codes.Split(',') do
            if C <> '' then begin
                Row."Code" := CopyStr(C, 1, 10);
                Row.Descr := CopyStr(LowerCase(C), 1, 30);
                Row.Insert();
            end;
        Commit();
        ClearLastError();
    end;

    local procedure Seen(Code: Text; Descr: Text; Expected: Text)
    var
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
        Keys: Text;
        Got: Text;
    begin
        if Row.FindSet() then
            repeat
                Keys += Row."Code" + ',';
            until Row.Next() = 0;
        Got := StrSubstNo('OBS|%1|%2|cur=%3/%4|log=%5|rows=%6', GetLastErrorText(), GetLastErrorCode(), Code, Descr, Log.Get(), Keys);
        if Got <> Expected then
            Error('%1', Got);
    end;

    [Test]
    procedure XCard_Key()
    var
        P: TestPage "LT FFD XCard";
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
    begin
        Setup('A,B,C');
        P.OpenEdit();
        P.GoToKey('B');
        Log.Reset();
        asserterror
        begin
            P.GoToKey('ZZ');
            Error('noerr');
        end;
        Seen(P."Code".Value(), P.Descr.Value(), 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=B/b|log=XG:A/a;XC:A/a;XG:B/b;XC:B/b;XG:C/c;XC:C/c;XG:A/a;XC:A/a;XG:B/b;XC:B/b;|rows=A,B,C,');
    end;

    [Test]
    procedure XCard_Rec()
    var
        P: TestPage "LT FFD XCard";
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
    begin
        Setup('A,B,C');
        P.OpenEdit();
        P.GoToKey('B');
        Log.Reset();
        asserterror
        begin
            Row."Code" := 'ZZ';
            P.GoToRecord(Row);
            Error('noerr');
        end;
        Seen(P."Code".Value(), P.Descr.Value(), 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=B/b|log=XG:A/a;XC:A/a;XG:B/b;XC:B/b;XG:C/c;XC:C/c;XG:A/a;XC:A/a;XG:B/b;XC:B/b;|rows=A,B,C,');
    end;

    [Test]
    procedure XCard_Key_FirstRow()
    var
        P: TestPage "LT FFD XCard";
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
    begin
        Setup('A,B,C');
        P.OpenEdit();
        Log.Reset();
        asserterror
        begin
            P.GoToKey('ZZ');
            Error('noerr');
        end;
        Seen(P."Code".Value(), P.Descr.Value(), 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=A/a|log=XG:A/a;XC:A/a;XG:B/b;XC:B/b;XG:C/c;XC:C/c;XG:A/a;XC:A/a;|rows=A,B,C,');
    end;

    [Test]
    procedure XCard_Key_View()
    var
        P: TestPage "LT FFD XCard";
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
    begin
        Setup('A,B,C');
        P.OpenView();
        P.GoToKey('B');
        Log.Reset();
        asserterror
        begin
            P.GoToKey('ZZ');
            Error('noerr');
        end;
        Seen(P."Code".Value(), P.Descr.Value(), 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=B/b|log=XG:A/a;XC:A/a;XG:B/b;XC:B/b;XG:C/c;XC:C/c;XG:A/a;XC:A/a;XG:B/b;XC:B/b;|rows=A,B,C,');
    end;

    [Test]
    procedure TCard_Key()
    var
        P: TestPage "LT FFD TCard";
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
    begin
        Setup('');
        P.OpenEdit();
        Log.Reset();
        asserterror
        begin
            P.GoToKey('ZZ');
            Error('noerr');
        end;
        Seen(P."Code".Value(), P.Descr.Value(), 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=/|log=|rows=');
    end;

    [Test]
    procedure TCard_New_Key()
    var
        P: TestPage "LT FFD TCard";
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
    begin
        Setup('');
        P.OpenNew();
        P."Code".SetValue('N');
        Log.Reset();
        asserterror
        begin
            P.GoToKey('ZZ');
            Error('noerr');
        end;
        Seen(P."Code".Value(), P.Descr.Value(), 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=N/|log=|rows=');
    end;

    [Test]
    procedure New_Empty_Key()
    var
        P: TestPage "LT FFD Card";
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
    begin
        Setup('A,B');
        P.OpenNew();
        Log.Reset();
        asserterror
        begin
            P.GoToKey('ZZ');
            Error('noerr');
        end;
        Seen(P."Code".Value(), P.Descr.Value(), 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=B/b|log=|rows=A,B,');
    end;

    [Test]
    procedure New_Code_Key()
    var
        P: TestPage "LT FFD Card";
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
    begin
        Setup('A,B');
        P.OpenNew();
        P."Code".SetValue('N');
        Log.Reset();
        asserterror
        begin
            P.GoToKey('ZZ');
            Error('noerr');
        end;
        Seen(P."Code".Value(), P.Descr.Value(), 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=N/|log=|rows=A,B,');
    end;

    [Test]
    procedure TPartCard_Key()
    var
        P: TestPage "LT FFD TPartCard";
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
    begin
        Setup('A,B,C');
        P.OpenEdit();
        P.GoToKey('B');
        Log.Reset();
        asserterror
        begin
            P.GoToKey('ZZ');
            Error('noerr');
        end;
        Seen(P."Code".Value(), P.Descr.Value(), 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=B/b|log=|rows=A,B,C,');
    end;

    [Test]
    procedure PartCard_Key()
    var
        P: TestPage "LT FFD PartCard";
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
    begin
        Setup('A,B,C');
        P.OpenEdit();
        P.GoToKey('B');
        Log.Reset();
        asserterror
        begin
            P.GoToKey('ZZ');
            Error('noerr');
        end;
        Seen(P."Code".Value(), P.Descr.Value(), 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=B/b|log=|rows=A,B,C,');
    end;

    [Test]
    procedure TCard_Rec()
    var
        P: TestPage "LT FFD TCard";
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
    begin
        Setup('');
        P.OpenEdit();
        Log.Reset();
        asserterror
        begin
            Row."Code" := 'ZZ';
            P.GoToRecord(Row);
            Error('noerr');
        end;
        Seen(P."Code".Value(), P.Descr.Value(), 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=/|log=|rows=');
    end;

    [Test]
    procedure TCard_New_Rec()
    var
        P: TestPage "LT FFD TCard";
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
    begin
        Setup('');
        P.OpenNew();
        P."Code".SetValue('N');
        Log.Reset();
        asserterror
        begin
            Row."Code" := 'ZZ';
            P.GoToRecord(Row);
            Error('noerr');
        end;
        Seen(P."Code".Value(), P.Descr.Value(), 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=N/|log=|rows=');
    end;

    [Test]
    procedure New_Empty_Rec()
    var
        P: TestPage "LT FFD Card";
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
    begin
        Setup('A,B');
        P.OpenNew();
        Log.Reset();
        asserterror
        begin
            Row."Code" := 'ZZ';
            P.GoToRecord(Row);
            Error('noerr');
        end;
        Seen(P."Code".Value(), P.Descr.Value(), 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=B/b|log=|rows=A,B,');
    end;

    [Test]
    procedure New_Code_Rec()
    var
        P: TestPage "LT FFD Card";
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
    begin
        Setup('A,B');
        P.OpenNew();
        P."Code".SetValue('N');
        Log.Reset();
        asserterror
        begin
            Row."Code" := 'ZZ';
            P.GoToRecord(Row);
            Error('noerr');
        end;
        Seen(P."Code".Value(), P.Descr.Value(), 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=N/|log=|rows=A,B,');
    end;

    [Test]
    procedure TPartCard_Rec()
    var
        P: TestPage "LT FFD TPartCard";
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
    begin
        Setup('A,B,C');
        P.OpenEdit();
        P.GoToKey('B');
        Log.Reset();
        asserterror
        begin
            Row."Code" := 'ZZ';
            P.GoToRecord(Row);
            Error('noerr');
        end;
        Seen(P."Code".Value(), P.Descr.Value(), 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=B/b|log=|rows=A,B,C,');
    end;

    [Test]
    procedure PartCard_Rec()
    var
        P: TestPage "LT FFD PartCard";
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
    begin
        Setup('A,B,C');
        P.OpenEdit();
        P.GoToKey('B');
        Log.Reset();
        asserterror
        begin
            Row."Code" := 'ZZ';
            P.GoToRecord(Row);
            Error('noerr');
        end;
        Seen(P."Code".Value(), P.Descr.Value(), 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=B/b|log=|rows=A,B,C,');
    end;

    [Test]
    procedure New_Descr_Key()
    var
        P: TestPage "LT FFD Card";
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
    begin
        Setup('A,B');
        P.OpenNew();
        P.Descr.SetValue('typed');
        Log.Reset();
        asserterror
        begin
            P.GoToKey('ZZ');
            Error('noerr');
        end;
        Seen(P."Code".Value(), P.Descr.Value(), 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=/typed|log=|rows=A,B,');
    end;

    [Test]
    procedure NoRows_Key()
    var
        P: TestPage "LT FFD Card";
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
    begin
        Setup('');
        P.OpenEdit();
        Log.Reset();
        asserterror
        begin
            P.GoToKey('ZZ');
            Error('noerr');
        end;
        Seen(P."Code".Value(), P.Descr.Value(), 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=/|log=|rows=');
    end;
}

codeunit 68010 "LT FFD State Find Moved"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Setup(Codes: Text)
    var
        Row: Record "LT FFD Row";
        C: Text;
    begin
        Row.DeleteAll();
        foreach C in Codes.Split(',') do
            if C <> '' then begin
                Row."Code" := CopyStr(C, 1, 10);
                Row.Descr := CopyStr(LowerCase(C), 1, 30);
                Row.Insert();
            end;
        Commit();
        ClearLastError();
    end;

    local procedure Seen(Code: Text; Descr: Text; Expected: Text)
    var
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
        Keys: Text;
        Got: Text;
    begin
        if Row.FindSet() then
            repeat
                Keys += Row."Code" + ',';
            until Row.Next() = 0;
        Got := StrSubstNo('OBS|%1|%2|cur=%3/%4|log=%5|rows=%6', GetLastErrorText(), GetLastErrorCode(), Code, Descr, Log.Get(), Keys);
        if Got <> Expected then
            Error('%1', Got);
    end;

    [Test]
    procedure Ext_LV_First()
    var
        P: TestPage "LT FFD XList";
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
    begin
        Setup('A,B,C,D');
        P.OpenView();
        P.GoToKey('B');
        Row.Get('B');
        Row.Delete();
        Commit();
        Log.Reset();
        asserterror
        begin
            P.FindFirstField(P.Descr, 'z');
            Error('noerr');
        end;
        Seen(P."Code".Value(), P.Descr.Value(), 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=D/d|log=XG:A/a;XG:A/a;XC:A/a;XG:A/a;XC:A/a;XG:A/a;XC:A/a;XG:C/c;XG:C/c;XC:C/c;XG:D/d;XG:D/d;XC:D/d;XG:A/a;XG:A/a;XC:A/a;XG:C/c;XG:C/c;XC:C/c;XG:D/d;XG:D/d;XC:D/d;|rows=A,C,D,');
    end;

    [Test]
    procedure Ext_LE_First()
    var
        P: TestPage "LT FFD XList";
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
    begin
        Setup('A,B,C,D');
        P.OpenEdit();
        P.GoToKey('B');
        Row.Get('B');
        Row.Delete();
        Commit();
        Log.Reset();
        asserterror
        begin
            P.FindFirstField(P.Descr, 'z');
            Error('noerr');
        end;
        Seen(P."Code".Value(), P.Descr.Value(), 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=/|log=XG:A/a;XG:A/a;XC:A/a;XG:A/a;XC:A/a;XG:A/a;XC:A/a;XG:C/c;XG:C/c;XC:C/c;XG:D/d;XG:D/d;XC:D/d;XC:/;XG:A/a;XG:A/a;XC:A/a;XG:C/c;XG:C/c;XC:C/c;XG:D/d;XG:D/d;XC:D/d;XC:/;|rows=A,C,D,');
    end;

    [Test]
    procedure Ext_CE_First()
    var
        P: TestPage "LT FFD XCard";
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
    begin
        Setup('A,B,C,D');
        P.OpenEdit();
        P.GoToKey('B');
        Row.Get('B');
        Row.Delete();
        Commit();
        Log.Reset();
        asserterror
        begin
            P.FindFirstField(P.Descr, 'z');
            Error('noerr');
        end;
        Seen(P."Code".Value(), P.Descr.Value(), 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=D/d|log=XG:A/a;XC:A/a;XG:C/c;XC:C/c;XG:D/d;XC:D/d;XG:A/a;XC:A/a;XG:C/c;XC:C/c;XG:D/d;XC:D/d;|rows=A,C,D,');
    end;

    [Test]
    procedure Ren_LV_First()
    var
        P: TestPage "LT FFD List";
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
    begin
        Setup('A,B,C,D');
        P.OpenView();
        P.GoToKey('B');
        Row.Get('B');
        Row.Rename('X');
        Commit();
        Log.Reset();
        asserterror
        begin
            P.FindFirstField(P.Descr, 'z');
            Error('noerr');
        end;
        Seen(P."Code".Value(), P.Descr.Value(), 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=B/b|log=|rows=A,C,D,X,');
    end;

    [Test]
    procedure Ren_LE_First()
    var
        P: TestPage "LT FFD List";
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
    begin
        Setup('A,B,C,D');
        P.OpenEdit();
        P.GoToKey('B');
        Row.Get('B');
        Row.Rename('X');
        Commit();
        Log.Reset();
        asserterror
        begin
            P.FindFirstField(P.Descr, 'z');
            Error('noerr');
        end;
        Seen(P."Code".Value(), P.Descr.Value(), 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=/|log=|rows=A,C,D,X,');
    end;

    [Test]
    procedure Ren_CV_First()
    var
        P: TestPage "LT FFD Card";
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
    begin
        Setup('A,B,C,D');
        P.OpenView();
        P.GoToKey('B');
        Row.Get('B');
        Row.Rename('X');
        Commit();
        Log.Reset();
        asserterror
        begin
            P.FindFirstField(P.Descr, 'z');
            Error('noerr');
        end;
        Seen(P."Code".Value(), P.Descr.Value(), 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=X/b|log=|rows=A,C,D,X,');
    end;

    [Test]
    procedure Ext_LV_Next()
    var
        P: TestPage "LT FFD XList";
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
    begin
        Setup('A,B,C,D');
        P.OpenView();
        P.GoToKey('B');
        Row.Get('B');
        Row.Delete();
        Commit();
        Log.Reset();
        asserterror
        begin
            P.FindNextField(P.Descr, 'z');
            Error('noerr');
        end;
        Seen(P."Code".Value(), P.Descr.Value(), 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=A/a|log=XG:C/c;XG:C/c;XC:C/c;XG:D/d;XG:D/d;XC:D/d;XG:D/d;XC:D/d;XG:A/a;XG:A/a;XC:A/a;|rows=A,C,D,');
    end;

    [Test]
    procedure Ext_LE_Next()
    var
        P: TestPage "LT FFD XList";
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
    begin
        Setup('A,B,C,D');
        P.OpenEdit();
        P.GoToKey('B');
        Row.Get('B');
        Row.Delete();
        Commit();
        Log.Reset();
        asserterror
        begin
            P.FindNextField(P.Descr, 'z');
            Error('noerr');
        end;
        Seen(P."Code".Value(), P.Descr.Value(), 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=A/a|log=XG:C/c;XG:C/c;XC:C/c;XG:D/d;XG:D/d;XC:D/d;XC:/;XG:A/a;XG:A/a;XC:A/a;|rows=A,C,D,');
    end;

    [Test]
    procedure Ext_CE_Next()
    var
        P: TestPage "LT FFD XCard";
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
    begin
        Setup('A,B,C,D');
        P.OpenEdit();
        P.GoToKey('B');
        Row.Get('B');
        Row.Delete();
        Commit();
        Log.Reset();
        asserterror
        begin
            P.FindNextField(P.Descr, 'z');
            Error('noerr');
        end;
        Seen(P."Code".Value(), P.Descr.Value(), 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=D/d|log=XG:C/c;XC:C/c;XG:D/d;XC:D/d;XG:A/a;XC:A/a;XG:C/c;XC:C/c;XG:D/d;XC:D/d;|rows=A,C,D,');
    end;

    [Test]
    procedure Ren_LV_Next()
    var
        P: TestPage "LT FFD List";
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
    begin
        Setup('A,B,C,D');
        P.OpenView();
        P.GoToKey('B');
        Row.Get('B');
        Row.Rename('X');
        Commit();
        Log.Reset();
        asserterror
        begin
            P.FindNextField(P.Descr, 'z');
            Error('noerr');
        end;
        Seen(P."Code".Value(), P.Descr.Value(), 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=B/b|log=|rows=A,C,D,X,');
    end;

    [Test]
    procedure Ren_LE_Next()
    var
        P: TestPage "LT FFD List";
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
    begin
        Setup('A,B,C,D');
        P.OpenEdit();
        P.GoToKey('B');
        Row.Get('B');
        Row.Rename('X');
        Commit();
        Log.Reset();
        asserterror
        begin
            P.FindNextField(P.Descr, 'z');
            Error('noerr');
        end;
        Seen(P."Code".Value(), P.Descr.Value(), 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=/|log=|rows=A,C,D,X,');
    end;

    [Test]
    procedure Ren_CV_Next()
    var
        P: TestPage "LT FFD Card";
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
    begin
        Setup('A,B,C,D');
        P.OpenView();
        P.GoToKey('B');
        Row.Get('B');
        Row.Rename('X');
        Commit();
        Log.Reset();
        asserterror
        begin
            P.FindNextField(P.Descr, 'z');
            Error('noerr');
        end;
        Seen(P."Code".Value(), P.Descr.Value(), 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=X/b|log=|rows=A,C,D,X,');
    end;

    [Test]
    procedure Ext_LV_Prev()
    var
        P: TestPage "LT FFD XList";
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
    begin
        Setup('A,B,C,D');
        P.OpenView();
        P.GoToKey('B');
        Row.Get('B');
        Row.Delete();
        Commit();
        Log.Reset();
        asserterror
        begin
            P.FindPreviousField(P.Descr, 'z');
            Error('noerr');
        end;
        Seen(P."Code".Value(), P.Descr.Value(), 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=A/a|log=XG:A/a;XG:A/a;XC:A/a;XG:A/a;XC:A/a;XG:A/a;XC:A/a;|rows=A,C,D,');
    end;

    [Test]
    procedure Ext_LE_Prev()
    var
        P: TestPage "LT FFD XList";
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
    begin
        Setup('A,B,C,D');
        P.OpenEdit();
        P.GoToKey('B');
        Row.Get('B');
        Row.Delete();
        Commit();
        Log.Reset();
        asserterror
        begin
            P.FindPreviousField(P.Descr, 'z');
            Error('noerr');
        end;
        Seen(P."Code".Value(), P.Descr.Value(), 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=A/a|log=XG:A/a;XG:A/a;XC:A/a;XG:A/a;XC:A/a;XG:A/a;XC:A/a;|rows=A,C,D,');
    end;

    [Test]
    procedure Ext_CE_Prev()
    var
        P: TestPage "LT FFD XCard";
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
    begin
        Setup('A,B,C,D');
        P.OpenEdit();
        P.GoToKey('B');
        Row.Get('B');
        Row.Delete();
        Commit();
        Log.Reset();
        asserterror
        begin
            P.FindPreviousField(P.Descr, 'z');
            Error('noerr');
        end;
        Seen(P."Code".Value(), P.Descr.Value(), 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=D/d|log=XG:A/a;XC:A/a;XG:A/a;XC:A/a;XG:C/c;XC:C/c;XG:D/d;XC:D/d;|rows=A,C,D,');
    end;

    [Test]
    procedure Ren_LV_Prev()
    var
        P: TestPage "LT FFD List";
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
    begin
        Setup('A,B,C,D');
        P.OpenView();
        P.GoToKey('B');
        Row.Get('B');
        Row.Rename('X');
        Commit();
        Log.Reset();
        asserterror
        begin
            P.FindPreviousField(P.Descr, 'z');
            Error('noerr');
        end;
        Seen(P."Code".Value(), P.Descr.Value(), 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=B/b|log=|rows=A,C,D,X,');
    end;

    [Test]
    procedure Ren_LE_Prev()
    var
        P: TestPage "LT FFD List";
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
    begin
        Setup('A,B,C,D');
        P.OpenEdit();
        P.GoToKey('B');
        Row.Get('B');
        Row.Rename('X');
        Commit();
        Log.Reset();
        asserterror
        begin
            P.FindPreviousField(P.Descr, 'z');
            Error('noerr');
        end;
        Seen(P."Code".Value(), P.Descr.Value(), 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=B/b|log=|rows=A,C,D,X,');
    end;

    [Test]
    procedure Ren_CV_Prev()
    var
        P: TestPage "LT FFD Card";
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
    begin
        Setup('A,B,C,D');
        P.OpenView();
        P.GoToKey('B');
        Row.Get('B');
        Row.Rename('X');
        Commit();
        Log.Reset();
        asserterror
        begin
            P.FindPreviousField(P.Descr, 'z');
            Error('noerr');
        end;
        Seen(P."Code".Value(), P.Descr.Value(), 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=X/b|log=|rows=A,C,D,X,');
    end;
}

codeunit 68012 "LT FFD State Find Pages"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Setup(Codes: Text)
    var
        Row: Record "LT FFD Row";
        C: Text;
    begin
        Row.DeleteAll();
        foreach C in Codes.Split(',') do
            if C <> '' then begin
                Row."Code" := CopyStr(C, 1, 10);
                Row.Descr := CopyStr(LowerCase(C), 1, 30);
                Row.Insert();
            end;
        Commit();
        ClearLastError();
    end;

    local procedure Seen(Code: Text; Descr: Text; Expected: Text)
    var
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
        Keys: Text;
        Got: Text;
    begin
        if Row.FindSet() then
            repeat
                Keys += Row."Code" + ',';
            until Row.Next() = 0;
        Got := StrSubstNo('OBS|%1|%2|cur=%3/%4|log=%5|rows=%6', GetLastErrorText(), GetLastErrorCode(), Code, Descr, Log.Get(), Keys);
        if Got <> Expected then
            Error('%1', Got);
    end;

    [Test]
    procedure RL_First()
    var
        P: TestPage "LT FFD RList";
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
    begin
        Setup('A,B,C,D');
        P.OpenEdit();
        P.GoToKey('B');
        Row.Get('B');
        Row.Delete();
        Commit();
        Log.Reset();
        asserterror
        begin
            P.FindFirstField(P.Descr, 'z');
            Error('noerr');
        end;
        Seen(P."Code".Value(), P.Descr.Value(), 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=B/b|log=|rows=A,C,D,');
    end;

    [Test]
    procedure RC_First()
    var
        P: TestPage "LT FFD RCard";
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
    begin
        Setup('A,B,C,D');
        P.OpenEdit();
        P.GoToKey('B');
        Row.Get('B');
        Row.Delete();
        Commit();
        Log.Reset();
        asserterror
        begin
            P.FindFirstField(P.Descr, 'z');
            Error('noerr');
        end;
        Seen(P."Code".Value(), P.Descr.Value(), 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=D/d|log=|rows=A,C,D,');
    end;

    [Test]
    procedure NL_First()
    var
        P: TestPage "LT FFD NList";
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
    begin
        Setup('A,B,C,D');
        P.OpenEdit();
        P.GoToKey('B');
        Row.Get('B');
        Row.Delete();
        Commit();
        Log.Reset();
        asserterror
        begin
            P.FindFirstField(P.Descr, 'z');
            Error('noerr');
        end;
        Seen(P."Code".Value(), P.Descr.Value(), 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=B/b|log=|rows=A,C,D,');
    end;

    [Test]
    procedure NC_First()
    var
        P: TestPage "LT FFD NCard";
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
    begin
        Setup('A,B,C,D');
        P.OpenEdit();
        P.GoToKey('B');
        Row.Get('B');
        Row.Delete();
        Commit();
        Log.Reset();
        asserterror
        begin
            P.FindFirstField(P.Descr, 'z');
            Error('noerr');
        end;
        Seen(P."Code".Value(), P.Descr.Value(), 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=D/d|log=|rows=A,C,D,');
    end;

    [Test]
    procedure RL_Next()
    var
        P: TestPage "LT FFD RList";
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
    begin
        Setup('A,B,C,D');
        P.OpenEdit();
        P.GoToKey('B');
        Row.Get('B');
        Row.Delete();
        Commit();
        Log.Reset();
        asserterror
        begin
            P.FindNextField(P.Descr, 'z');
            Error('noerr');
        end;
        Seen(P."Code".Value(), P.Descr.Value(), 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=B/b|log=|rows=A,C,D,');
    end;

    [Test]
    procedure RC_Next()
    var
        P: TestPage "LT FFD RCard";
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
    begin
        Setup('A,B,C,D');
        P.OpenEdit();
        P.GoToKey('B');
        Row.Get('B');
        Row.Delete();
        Commit();
        Log.Reset();
        asserterror
        begin
            P.FindNextField(P.Descr, 'z');
            Error('noerr');
        end;
        Seen(P."Code".Value(), P.Descr.Value(), 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=D/d|log=|rows=A,C,D,');
    end;

    [Test]
    procedure NL_Next()
    var
        P: TestPage "LT FFD NList";
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
    begin
        Setup('A,B,C,D');
        P.OpenEdit();
        P.GoToKey('B');
        Row.Get('B');
        Row.Delete();
        Commit();
        Log.Reset();
        asserterror
        begin
            P.FindNextField(P.Descr, 'z');
            Error('noerr');
        end;
        Seen(P."Code".Value(), P.Descr.Value(), 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=B/b|log=|rows=A,C,D,');
    end;

    [Test]
    procedure NC_Next()
    var
        P: TestPage "LT FFD NCard";
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
    begin
        Setup('A,B,C,D');
        P.OpenEdit();
        P.GoToKey('B');
        Row.Get('B');
        Row.Delete();
        Commit();
        Log.Reset();
        asserterror
        begin
            P.FindNextField(P.Descr, 'z');
            Error('noerr');
        end;
        Seen(P."Code".Value(), P.Descr.Value(), 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=D/d|log=|rows=A,C,D,');
    end;

    [Test]
    procedure RL_Prev()
    var
        P: TestPage "LT FFD RList";
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
    begin
        Setup('A,B,C,D');
        P.OpenEdit();
        P.GoToKey('B');
        Row.Get('B');
        Row.Delete();
        Commit();
        Log.Reset();
        asserterror
        begin
            P.FindPreviousField(P.Descr, 'z');
            Error('noerr');
        end;
        Seen(P."Code".Value(), P.Descr.Value(), 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=B/b|log=|rows=A,C,D,');
    end;

    [Test]
    procedure RC_Prev()
    var
        P: TestPage "LT FFD RCard";
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
    begin
        Setup('A,B,C,D');
        P.OpenEdit();
        P.GoToKey('B');
        Row.Get('B');
        Row.Delete();
        Commit();
        Log.Reset();
        asserterror
        begin
            P.FindPreviousField(P.Descr, 'z');
            Error('noerr');
        end;
        Seen(P."Code".Value(), P.Descr.Value(), 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=D/d|log=|rows=A,C,D,');
    end;

    [Test]
    procedure NL_Prev()
    var
        P: TestPage "LT FFD NList";
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
    begin
        Setup('A,B,C,D');
        P.OpenEdit();
        P.GoToKey('B');
        Row.Get('B');
        Row.Delete();
        Commit();
        Log.Reset();
        asserterror
        begin
            P.FindPreviousField(P.Descr, 'z');
            Error('noerr');
        end;
        Seen(P."Code".Value(), P.Descr.Value(), 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=B/b|log=|rows=A,C,D,');
    end;

    [Test]
    procedure NC_Prev()
    var
        P: TestPage "LT FFD NCard";
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
    begin
        Setup('A,B,C,D');
        P.OpenEdit();
        P.GoToKey('B');
        Row.Get('B');
        Row.Delete();
        Commit();
        Log.Reset();
        asserterror
        begin
            P.FindPreviousField(P.Descr, 'z');
            Error('noerr');
        end;
        Seen(P."Code".Value(), P.Descr.Value(), 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=D/d|log=|rows=A,C,D,');
    end;

    [Test]
    procedure None_LV_First()
    var
        P: TestPage "LT FFD XList";
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
    begin
        Setup('A');
        P.OpenView();
        P.GoToKey('A');
        Row.Get('A');
        Row.Delete();
        Commit();
        Log.Reset();
        asserterror
        begin
            P.FindFirstField(P.Descr, 'z');
            Error('noerr');
        end;
        Seen(P."Code".Value(), P.Descr.Value(), 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=A/a|log=|rows=');
    end;

    [Test]
    procedure None_LE_First()
    var
        P: TestPage "LT FFD XList";
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
    begin
        Setup('A');
        P.OpenEdit();
        P.GoToKey('A');
        Row.Get('A');
        Row.Delete();
        Commit();
        Log.Reset();
        asserterror
        begin
            P.FindFirstField(P.Descr, 'z');
            Error('noerr');
        end;
        Seen(P."Code".Value(), P.Descr.Value(), 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=/|log=XC:/;XC:/;XC:/;|rows=');
    end;

    [Test]
    procedure None_CE_First()
    var
        P: TestPage "LT FFD XCard";
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
    begin
        Setup('A');
        P.OpenEdit();
        P.GoToKey('A');
        Row.Get('A');
        Row.Delete();
        Commit();
        Log.Reset();
        asserterror
        begin
            P.FindFirstField(P.Descr, 'z');
            Error('noerr');
        end;
        Seen(P."Code".Value(), P.Descr.Value(), 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=/|log=XC:/;XC:/;|rows=');
    end;

    [Test]
    procedure None_RL_First()
    var
        P: TestPage "LT FFD RList";
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
    begin
        Setup('A');
        P.OpenEdit();
        P.GoToKey('A');
        Row.Get('A');
        Row.Delete();
        Commit();
        Log.Reset();
        asserterror
        begin
            P.FindFirstField(P.Descr, 'z');
            Error('noerr');
        end;
        Seen(P."Code".Value(), P.Descr.Value(), 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=A/a|log=|rows=');
    end;

    [Test]
    procedure None_RC_First()
    var
        P: TestPage "LT FFD RCard";
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
    begin
        Setup('A');
        P.OpenEdit();
        P.GoToKey('A');
        Row.Get('A');
        Row.Delete();
        Commit();
        Log.Reset();
        asserterror
        begin
            P.FindFirstField(P.Descr, 'z');
            Error('noerr');
        end;
        Seen(P."Code".Value(), P.Descr.Value(), 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=/|log=|rows=');
    end;

    [Test]
    procedure None_NL_First()
    var
        P: TestPage "LT FFD NList";
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
    begin
        Setup('A');
        P.OpenEdit();
        P.GoToKey('A');
        Row.Get('A');
        Row.Delete();
        Commit();
        Log.Reset();
        asserterror
        begin
            P.FindFirstField(P.Descr, 'z');
            Error('noerr');
        end;
        Seen(P."Code".Value(), P.Descr.Value(), 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=A/a|log=|rows=');
    end;

    [Test]
    procedure None_NC_First()
    var
        P: TestPage "LT FFD NCard";
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
    begin
        Setup('A');
        P.OpenEdit();
        P.GoToKey('A');
        Row.Get('A');
        Row.Delete();
        Commit();
        Log.Reset();
        asserterror
        begin
            P.FindFirstField(P.Descr, 'z');
            Error('noerr');
        end;
        Seen(P."Code".Value(), P.Descr.Value(), 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=/|log=|rows=');
    end;

    [Test]
    procedure None_PL_First()
    var
        P: TestPage "LT FFD List";
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
    begin
        Setup('A');
        P.OpenEdit();
        P.GoToKey('A');
        Row.Get('A');
        Row.Delete();
        Commit();
        Log.Reset();
        asserterror
        begin
            P.FindFirstField(P.Descr, 'z');
            Error('noerr');
        end;
        Seen(P."Code".Value(), P.Descr.Value(), 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=/|log=|rows=');
    end;

    [Test]
    procedure RenOne_LV_First()
    var
        P: TestPage "LT FFD List";
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
    begin
        Setup('A');
        P.OpenView();
        P.GoToKey('A');
        Row.Get('A');
        Row.Rename('X');
        Commit();
        Log.Reset();
        asserterror
        begin
            P.FindFirstField(P.Descr, 'z');
            Error('noerr');
        end;
        Seen(P."Code".Value(), P.Descr.Value(), 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=A/a|log=|rows=X,');
    end;

    [Test]
    procedure RenOne_LE_First()
    var
        P: TestPage "LT FFD List";
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
    begin
        Setup('A');
        P.OpenEdit();
        P.GoToKey('A');
        Row.Get('A');
        Row.Rename('X');
        Commit();
        Log.Reset();
        asserterror
        begin
            P.FindFirstField(P.Descr, 'z');
            Error('noerr');
        end;
        Seen(P."Code".Value(), P.Descr.Value(), 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=/|log=|rows=X,');
    end;

    [Test]
    procedure RenOne_CV_First()
    var
        P: TestPage "LT FFD Card";
        Row: Record "LT FFD Row";
        Log: Codeunit "LT FFD Log";
    begin
        Setup('A');
        P.OpenView();
        P.GoToKey('A');
        Row.Get('A');
        Row.Rename('X');
        Commit();
        Log.Reset();
        asserterror
        begin
            P.FindFirstField(P.Descr, 'z');
            Error('noerr');
        end;
        Seen(P."Code".Value(), P.Descr.Value(), 'OBS|The row does not exist on the TestPage.|TestRowNotFound|cur=X/a|log=|rows=X,');
    end;
}
