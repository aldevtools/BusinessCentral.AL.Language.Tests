// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-data-type
// Scope: in-scope
// Fixtures used: Assert (60021); own objects in R12427CloseEdgePages.al and R12427CloseEdgeList.al
// Probe: al-runner issues 12427 and 12428, shapes next to the rule "an open page reads its row again": how the other page
//   writes (RecordRef, table OnValidate, lookup, drilldown, AssistEdit, a modal page, a failing action), which page
//   holds the row (trapped, ListPlus, Worksheet, a page on a new row, a typed value with OnModifyRecord, an extended page).
//   Each test asserts one string: the page's values, and after e= the row triggers that ran since the event
//   (F(Which) OnFindRecord, G OnAfterGetRecord, C OnAfterGetCurrRecord, M OnModifyRecord, p = part, x = extension).
// Result: as each expected string says.
// Measured on BC 28.5. CI runs 27.5 and 29.0 as well.
// Not measured: View() on a Worksheet, which raises a NullReferenceException on BC 28.5.
// BC versions: 27, 28, 29

codeunit 94342 "RN Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "RN Log";
        Change: Codeunit "RN Change";

    local procedure Init()
    var
        Row: Record "RN Row";
        Line: Record "RN Line";
    begin
        Row.DeleteAll();
        Line.DeleteAll();
        Row."No." := 'X';
        Row.Txt := 'old';
        Row.Kind := 'A';
        Row.Insert();
        Row."No." := 'Y';
        Row.Txt := 'yold';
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

    local procedure Card(var P: TestPage "RN Card"): Text
    begin
        exit(StrSubstNo('%1,%2,%3', P."No.".Value(), P.Txt.Value(), P.Fn.Value()));
    end;

    local procedure OpenCard(var P: TestPage "RN Card"; var W: TestPage "RN Writer")
    begin
        Init();
        P.OpenEdit();
        P.First();
        W.OpenEdit();
        Log.Take();
    end;

    [Test]
    procedure RecordRefWrite()
    var
        P: TestPage "RN Card";
        W: TestPage "RN Writer";
    begin
        OpenCard(P, W);
        W.Ref.Invoke();
        Check(Card(P) + ' e=' + Log.Take(), 'X,ref,f:ref e=F(=) GX CX');
    end;

    [Test]
    procedure OtherRowInserted()
    var
        P: TestPage "RN Card";
        W: TestPage "RN Writer";
    begin
        OpenCard(P, W);
        W.Ins.Invoke();
        Check(Card(P) + ' e=' + Log.Take(), 'X,old,f:old e=');
    end;

    [Test]
    procedure ActionFailsAfterCommit()
    var
        P: TestPage "RN Card";
        W: TestPage "RN Writer";
    begin
        OpenCard(P, W);
        asserterror W.Fail.Invoke();
        Check(Card(P) + ' e=' + Log.Take(), 'X,old,f:old e=');
    end;

    [Test]
    procedure TrappedPageShows()
    var
        Row: Record "RN Row";
        P: TestPage "RN Card";
        W: TestPage "RN Writer";
    begin
        Init();
        Row.Get('X');
        P.Trap();
        Page.Run(Page::"RN Card", Row);
        W.OpenEdit();
        Log.Take();
        W.PutX.Invoke();
        Check(Card(P) + ' e=' + Log.Take(), 'X,var,f:var e=F(=) GX CX');
    end;

    [Test]
    procedure TrappedPageWrites()
    var
        P: TestPage "RN Card";
        W: TestPage "RN Writer";
    begin
        Init();
        P.OpenEdit();
        P.First();
        W.Trap();
        Page.Run(Page::"RN Writer");
        Log.Take();
        W.PutX.Invoke();
        Check(Card(P) + ' e=' + Log.Take(), 'X,var,f:var e=F(=) GX CX');
    end;

    [Test]
    procedure TableOnValidateWrites()
    var
        P: TestPage "RN Card";
        Q: TestPage "RN Card";
    begin
        Init();
        P.OpenEdit();
        P.First();
        Q.OpenEdit();
        Q.Last();
        Log.Take();
        Q.Note.SetValue('table');
        Check(Card(P) + ' e=' + Log.Take(), 'X,tval,f:tval e=F(=) GX CX');
    end;

    [Test]
    procedure LookupWrites()
    var
        P: TestPage "RN Card";
        W: TestPage "RN Writer";
    begin
        OpenCard(P, W);
        W.Hit.Lookup();
        Check(Card(P) + ' e=' + Log.Take(), 'X,old,f:old e=');
    end;

    [Test]
    procedure DrillDownWrites()
    var
        P: TestPage "RN Card";
        W: TestPage "RN Writer";
    begin
        OpenCard(P, W);
        W.Hit.Drilldown();
        Check(Card(P) + ' e=' + Log.Take(), 'X,old,f:old e=');
    end;

    [Test]
    procedure AssistEditWrites()
    var
        P: TestPage "RN Card";
        W: TestPage "RN Writer";
    begin
        OpenCard(P, W);
        W.Hit.AssistEdit();
        Check(Card(P) + ' e=' + Log.Take(), 'X,old,f:old e=');
    end;

    [Test]
    procedure PageOnNewRecord()
    var
        P: TestPage "RN Card";
        W: TestPage "RN Writer";
    begin
        OpenCard(P, W);
        P.New();
        Log.Take();
        W.PutX.Invoke();
        Check(P."No.".Value() + ',' + P.Txt.Value() + ' e=' + Log.Take(), ', e=GX F(=) GX CX');
    end;

    [Test]
    [HandlerFunctions('DialogHandler')]
    procedure ModalPageOfActionWrites()
    var
        P: TestPage "RN Card";
        W: TestPage "RN Writer";
    begin
        OpenCard(P, W);
        W.Modal.Invoke();
        Check(Card(P) + ' e=' + Log.Take(), 'X,modal,f:modal e=F(=) GX CX in:modal');
    end;

    [ModalPageHandler]
    procedure DialogHandler(var D: TestPage "RN Dialog")
    var
        Row: Record "RN Row";
    begin
        D.Pick.SetValue('x');
        Row.Get('X');
        Log.Add('in:' + Row.Txt);
        D.OK().Invoke();
    end;

    [Test]
    procedure ListPlus_View()
    var
        P: TestPage "RN ListPlus";
    begin
        Init();
        P.OpenEdit();
        P.First();
        Change.Txt('X', 'code');
        Log.Take();
        P.View().Invoke();
        Check(P.Txt.Value() + ' e=' + Log.Take(), 'code e=GX CX');
    end;

    [Test]
    procedure ListPlus_OtherPageWrites()
    var
        P: TestPage "RN ListPlus";
        W: TestPage "RN Writer";
    begin
        Init();
        P.OpenEdit();
        P.First();
        W.OpenEdit();
        Log.Take();
        W.PutX.Invoke();
        Check(P.Txt.Value() + ' e=' + Log.Take(), 'var e=GX CX');
    end;

    [Test]
    procedure Worksheet_OtherPageWrites()
    var
        P: TestPage "RN Worksheet";
        W: TestPage "RN Writer";
    begin
        Init();
        P.OpenEdit();
        P.First();
        W.OpenEdit();
        Log.Take();
        W.PutX.Invoke();
        Check(P.Txt.Value() + ' e=' + Log.Take(), 'var e=GX CX');
    end;

    [Test]
    procedure Typed_OnModifyRecord_View()
    var
        P: TestPage "RN Modify Card";
    begin
        Init();
        P.OpenEdit();
        P.First();
        P.Note.SetValue('typed');
        Log.Take();
        P.View().Invoke();
        Check(P.Note.Value() + ' e=' + Log.Take(), 'typed e=MX GX CX');
    end;

    [Test]
    procedure Typed_OnModifyRecord_OtherAction()
    var
        P: TestPage "RN Modify Card";
        W: TestPage "RN Writer";
    begin
        Init();
        P.OpenEdit();
        P.First();
        W.OpenEdit();
        P.Note.SetValue('typed');
        Log.Take();
        W.Ins.Invoke();
        Check(P.Note.Value() + ' e=' + Log.Take(), 'typed e=MX');
    end;

    [Test]
    procedure DocWithoutLines_View()
    var
        P: TestPage "RN Doc";
    begin
        Init();
        P.OpenEdit();
        P.First();
        Change.Txt('X', 'code');
        Log.Take();
        P.View().Invoke();
        Check(P.Txt.Value() + ' e=' + Log.Take(), 'code e=pC0 GX CX');
    end;

    [Test]
    procedure ExtensionTriggers_View_RowUnchanged()
    var
        P: TestPage "RN Extended";
    begin
        Init();
        P.OpenEdit();
        P.First();
        Log.Take();
        P.View().Invoke();
        Check(P.Txt.Value() + ' e=' + Log.Take(), 'old e=xGX xCX');
    end;

    [Test]
    procedure WriterTwice()
    var
        P: TestPage "RN Card";
        W: TestPage "RN Writer";
    begin
        OpenCard(P, W);
        W.Ref.Invoke();
        W.PutX.Invoke();
        W.PutX.Invoke();
        Check(Card(P) + ' e=' + Log.Take(), 'X,var,f:var e=F(=) GX CX F(=) GX CX');
    end;
}
