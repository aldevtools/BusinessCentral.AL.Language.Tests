// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-data-type
// Scope: in-scope
// Fixtures used: Assert (60021); own objects in R12427CloseEdgePages.al
// Probe: al-runner issues 12427 and 12428. Pages a test method leaves open: does BC read them again in the same or a
//   later test? BC reads the page of a global variable again in every later test, so this codeunit has the highest id of
//   these tests and the global page is closed by the last one.
// Result: a local page is not read after its procedure ended; a global page opened in an earlier test method is.
// Measured on BC 28.5. CI runs 27.5 and 29.0 as well.
// Not measured: how long BC keeps a page of a local variable alive beyond the next write.
// BC versions: 27, 28, 29

codeunit 86489 "RN Left Open Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Held: TestPage "RN Card";
        Assert: Codeunit Assert;
        Log: Codeunit "RN Log";

    local procedure Init()
    var
        Row: Record "RN Row";
        Line: Record "RN Line";
    begin
        Row.DeleteAll();
        Line.DeleteAll();
        Row."No." := 'X';
        Row.Txt := 'old';
        Row.Insert();
        Line.Owner := 'W';
        Line."Line No." := 1;
        Line.Insert();
        Commit();
        Log.Take();
    end;

    local procedure Check(Got: Text; Want: Text)
    begin
        Assert.AreEqual(Want, Got, 'observed on real BC');
    end;

    local procedure LeaveCardOpen()
    var
        P: TestPage "RN Card";
    begin
        P.OpenEdit();
        P.First();
    end;

    [Test]
    procedure VariableOutOfScope()
    var
        W: TestPage "RN Writer";
    begin
        Init();
        LeaveCardOpen();
        W.OpenEdit();
        Log.Take();
        W.PutX.Invoke();
        Check('e=' + Log.Take(), 'e=');
    end;

    [Test]
    procedure GlobalPageA_Opens()
    begin
        Init();
        Held.OpenEdit();
        Held.First();
    end;

    [Test]
    procedure GlobalPageB_OtherMethodWrites()
    var
        W: TestPage "RN Writer";
    begin
        W.OpenEdit();
        Log.Take();
        W.PutX.Invoke();
        Check(Held."No.".Value() + ',' + Held.Txt.Value() + ' e=' + Log.Take(), 'X,var e=F(=) GX CX');
        Held.Close();
    end;
}
