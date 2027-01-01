// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-data-type
// Scope: in-scope
// Fixtures used: Assert (60021); own objects in R12473ModifyPages.al
// Probe: al-runner issue 12427: a value typed on one TestPage, then an action on another page. Shapes of modify code on
//   the source table: none, table OnModify, a subscriber before or after modify, table extension triggers, a database
//   trigger, a global trigger, all of them on a card and on a list.
//   Each test asserts one string: the log and the stored value after typing, after the other page's action (with the value
//   the first page shows), after a second action, and after Close.
// Result: the typed value is saved before the other page's action runs; a second action and Close save nothing.
// Measured on BC 28.5.
// Not measured: page or page-extension subscribers of modify; a hook that changes another field (a hook that raises is in
//   R12473HookTests.al); hooks of another app; a part or a modal page as the page with the typed value; the other page showing the same row.
// BC versions: 27, 28, 29

codeunit 99973 "RVQ Modify Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "RVQ Log";

    local procedure Init(TableNo: Integer)
    var
        Ref: RecordRef;
        WRow: Record "RVQ W Row";
    begin
        Ref.Open(TableNo);
        Ref.DeleteAll(false);
        Ref.Init();
        Ref.Field(1).Value := 10000;
        Ref.Field(2).Value := 'a';
        Ref.Insert(false);
        Ref.Field(1).Value := 20000;
        Ref.Field(2).Value := 'b';
        Ref.Insert(false);
        WRow.DeleteAll();
        WRow."Line No." := 1;
        WRow.Insert();
        Log.SetTable(TableNo);
        Log.Take();
    end;

    [Test]
    procedure A0_Plain()
    var
        P: TestPage "RVQ A0 Card";
        W: TestPage "RVQ W";
        R: Text;
    begin
        Init(Database::"RVQ A0");
        W.OpenEdit();
        P.OpenEdit();
        P.GoToKey(10000);
        P.Description.SetValue('typed');
        R := 'typed=' + Log.Take() + ' st=' + Log.Stored();
        W.Ping.Invoke();
        R += ' ping=' + Log.Take() + ' st=' + Log.Stored() + ' p=' + P.Description.Value;
        W.Ping.Invoke();
        R += ' ping2=' + Log.Take();
        P.Close();
        R += ' close=' + Log.Take() + ' st=' + Log.Stored();
        Assert.AreEqual('typed=[] st=a ping=[ACTION(st=typed)] st=typed p=typed ping2=[ACTION(st=typed)] close=[] st=typed', R, 'A0_Plain');
    end;

    [Test]
    procedure A1_OnModify()
    var
        P: TestPage "RVQ A1 Card";
        W: TestPage "RVQ W";
        R: Text;
    begin
        Init(Database::"RVQ A1");
        W.OpenEdit();
        P.OpenEdit();
        P.GoToKey(10000);
        P.Description.SetValue('typed');
        R := 'typed=' + Log.Take() + ' st=' + Log.Stored();
        W.Ping.Invoke();
        R += ' ping=' + Log.Take() + ' st=' + Log.Stored() + ' p=' + P.Description.Value;
        W.Ping.Invoke();
        R += ' ping2=' + Log.Take();
        P.Close();
        R += ' close=' + Log.Take() + ' st=' + Log.Stored();
        Assert.AreEqual('typed=[] st=a ping=[OnModify(typed,x=a,st=a) ACTION(st=typed)] st=typed p=typed ping2=[ACTION(st=typed)] close=[] st=typed', R, 'A1_OnModify');
    end;

    [Test]
    procedure A2_SubBefore()
    var
        P: TestPage "RVQ A2 Card";
        W: TestPage "RVQ W";
        R: Text;
    begin
        Init(Database::"RVQ A2");
        W.OpenEdit();
        P.OpenEdit();
        P.GoToKey(10000);
        P.Description.SetValue('typed');
        R := 'typed=' + Log.Take() + ' st=' + Log.Stored();
        W.Ping.Invoke();
        R += ' ping=' + Log.Take() + ' st=' + Log.Stored() + ' p=' + P.Description.Value;
        W.Ping.Invoke();
        R += ' ping2=' + Log.Take();
        P.Close();
        R += ' close=' + Log.Take() + ' st=' + Log.Stored();
        Assert.AreEqual('typed=[] st=a ping=[subBefore(typed,x=a,run=Yes,st=a) ACTION(st=typed)] st=typed p=typed ping2=[ACTION(st=typed)] close=[] st=typed', R, 'A2_SubBefore');
    end;

    [Test]
    procedure A3_SubAfter()
    var
        P: TestPage "RVQ A3 Card";
        W: TestPage "RVQ W";
        R: Text;
    begin
        Init(Database::"RVQ A3");
        W.OpenEdit();
        P.OpenEdit();
        P.GoToKey(10000);
        P.Description.SetValue('typed');
        R := 'typed=' + Log.Take() + ' st=' + Log.Stored();
        W.Ping.Invoke();
        R += ' ping=' + Log.Take() + ' st=' + Log.Stored() + ' p=' + P.Description.Value;
        W.Ping.Invoke();
        R += ' ping2=' + Log.Take();
        P.Close();
        R += ' close=' + Log.Take() + ' st=' + Log.Stored();
        Assert.AreEqual('typed=[] st=a ping=[subAfter(typed,x=a,run=Yes,st=typed) ACTION(st=typed)] st=typed p=typed ping2=[ACTION(st=typed)] close=[] st=typed', R, 'A3_SubAfter');
    end;

    [Test]
    procedure A4_TableExt()
    var
        P: TestPage "RVQ A4 Card";
        W: TestPage "RVQ W";
        R: Text;
    begin
        Init(Database::"RVQ A4");
        W.OpenEdit();
        P.OpenEdit();
        P.GoToKey(10000);
        P.Description.SetValue('typed');
        R := 'typed=' + Log.Take() + ' st=' + Log.Stored();
        W.Ping.Invoke();
        R += ' ping=' + Log.Take() + ' st=' + Log.Stored() + ' p=' + P.Description.Value;
        W.Ping.Invoke();
        R += ' ping2=' + Log.Take();
        P.Close();
        R += ' close=' + Log.Take() + ' st=' + Log.Stored();
        Assert.AreEqual('typed=[] st=a ping=[extBefore(typed,x=a,st=a) extOn(typed,st=a) extAfter(typed,st=typed) ACTION(st=typed)] st=typed p=typed ping2=[ACTION(st=typed)] close=[] st=typed', R, 'A4_TableExt');
    end;

    [Test]
    procedure A5_Database()
    var
        P: TestPage "RVQ A5 Card";
        W: TestPage "RVQ W";
        R: Text;
    begin
        Init(Database::"RVQ A5");
        W.OpenEdit();
        P.OpenEdit();
        P.GoToKey(10000);
        P.Description.SetValue('typed');
        R := 'typed=' + Log.Take() + ' st=' + Log.Stored();
        W.Ping.Invoke();
        R += ' ping=' + Log.Take() + ' st=' + Log.Stored() + ' p=' + P.Description.Value;
        W.Ping.Invoke();
        R += ' ping2=' + Log.Take();
        P.Close();
        R += ' close=' + Log.Take() + ' st=' + Log.Stored();
        Assert.AreEqual('typed=[] st=a ping=[database(typed,st=a) ACTION(st=typed)] st=typed p=typed ping2=[ACTION(st=typed)] close=[] st=typed', R, 'A5_Database');
    end;

    [Test]
    procedure A6_Global()
    var
        P: TestPage "RVQ A6 Card";
        W: TestPage "RVQ W";
        R: Text;
    begin
        Init(Database::"RVQ A6");
        W.OpenEdit();
        P.OpenEdit();
        P.GoToKey(10000);
        P.Description.SetValue('typed');
        R := 'typed=' + Log.Take() + ' st=' + Log.Stored();
        W.Ping.Invoke();
        R += ' ping=' + Log.Take() + ' st=' + Log.Stored() + ' p=' + P.Description.Value;
        W.Ping.Invoke();
        R += ' ping2=' + Log.Take();
        P.Close();
        R += ' close=' + Log.Take() + ' st=' + Log.Stored();
        Assert.AreEqual('typed=[] st=a ping=[global(typed,st=a) ACTION(st=typed)] st=typed p=typed ping2=[ACTION(st=typed)] close=[] st=typed', R, 'A6_Global');
    end;

    [Test]
    procedure A7_All()
    var
        P: TestPage "RVQ A7 Card";
        W: TestPage "RVQ W";
        R: Text;
    begin
        Init(Database::"RVQ A7");
        W.OpenEdit();
        P.OpenEdit();
        P.GoToKey(10000);
        P.Description.SetValue('typed');
        R := 'typed=' + Log.Take() + ' st=' + Log.Stored();
        W.Ping.Invoke();
        R += ' ping=' + Log.Take() + ' st=' + Log.Stored() + ' p=' + P.Description.Value;
        W.Ping.Invoke();
        R += ' ping2=' + Log.Take();
        P.Close();
        R += ' close=' + Log.Take() + ' st=' + Log.Stored();
        Assert.AreEqual('typed=[] st=a ping=[subBefore(run=Yes,st=a) extBefore(st=a) OnModify(typed,st=a) extOn(st=a) global(typed,st=a) database(typed,st=a) extAfter(st=typed) subAfter(st=typed) ACTION(st=typed)] st=typed p=typed ping2=[ACTION(st=typed)] close=[] st=typed', R, 'A7_All');
    end;

    [Test]
    procedure A8_All_List()
    var
        P: TestPage "RVQ A7 List";
        W: TestPage "RVQ W";
        R: Text;
    begin
        Init(Database::"RVQ A7");
        W.OpenEdit();
        P.OpenEdit();
        P.GoToKey(10000);
        P.Description.SetValue('typed');
        R := 'typed=' + Log.Take() + ' st=' + Log.Stored();
        W.Ping.Invoke();
        R += ' ping=' + Log.Take() + ' st=' + Log.Stored() + ' p=' + P.Description.Value;
        W.Ping.Invoke();
        R += ' ping2=' + Log.Take();
        P.Close();
        R += ' close=' + Log.Take() + ' st=' + Log.Stored();
        Assert.AreEqual('typed=[] st=a ping=[subBefore(run=Yes,st=a) extBefore(st=a) OnModify(typed,st=a) extOn(st=a) global(typed,st=a) database(typed,st=a) extAfter(st=typed) subAfter(st=typed) ACTION(st=typed)] st=typed p=typed ping2=[ACTION(st=typed)] close=[] st=typed', R, 'A8_All_List');
    end;
}
