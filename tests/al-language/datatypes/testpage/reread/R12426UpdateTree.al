// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures used: Assert (60021); own objects in R12426UpdateTreePages.al and the log below (RR *)
// Probe: al-runner issue 12426. CurrPage.Update in OnValidate of a field of a row the test just typed into: does the typed,
//   unsaved value survive? Flat List, ShowAsTree Worksheet and List, Card; temporary and stored source; child and root row.
//   Each test asserts one string: the current row's controls after SetValue, the trigger log (G OnAfterGetRecord,
//   C OnAfterGetCurrRecord), the record seen by OnQueryClosePage and the stored rows.
// Result: Update(false) reads the row again and drops the typed value on a flat List (temporary and stored) and on a Card.
//   A ShowAsTree page keeps it (child row, root row, without Expand, temporary and stored, PageType Worksheet and List,
//   RunModal and OpenEdit). Update(true) keeps it; SaveRecord() and then Update(false) keeps it. The trigger logs of the
//   tree and the flat page are the same.
// Measured on BC 28.5. CI runs 27.5 and 29.0 as well.
// Not measured: a ListPart, a document page, a tree with more than two levels, a typed value in a field other than
//   the Boolean and the Text tested.
// BC versions: 27, 28, 29

codeunit 93924 "RR Update Log"
{
    SingleInstance = true;

    var
        Buf: Text;
        Upd: Integer;

    procedure Reset()
    begin
        Buf := '';
        Upd := 0;
    end;

    procedure Add(T: Text)
    begin
        if StrLen(Buf) < 500 then
            Buf += T + ' ';
    end;

    procedure Take() Result: Text
    begin
        Result := Buf;
        Buf := '';
    end;

    procedure SetUpdate(NewUpd: Integer)
    begin
        Upd := NewUpd;
    end;

    procedure AssistUpd(): Integer
    begin
        exit(Upd);
    end;
}

codeunit 93925 "RR Update Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "RR Update Log";
        Out: Text;
        MoveAway: Boolean;
        TypeNote: Boolean;
        Child: Boolean;
        Expand: Boolean;

    local procedure Init(Upd: Integer)
    var
        Row: Record "RR Tree Row";
        Hlp: Codeunit "RR Tree Do";
    begin
        Row.DeleteAll();
        Hlp.Seed(Row);
        Commit();
        Log.Reset();
        Log.SetUpdate(Upd);
        Out := '';
        MoveAway := false;
        TypeNote := false;
        Child := true;
        Expand := true;
    end;

    local procedure Finish(Expected: Text)
    var
        Row: Record "RR Tree Row";
    begin
        Out += ' end=' + Log.Take();
        if Row.FindSet() then
            repeat
                Out += ' s' + Format(Row."Entry No.") + '=' + Format(Row.Selected) + ',' + Row.Note;
            until Row.Next() = 0;
        Assert.AreEqual(Expected, Out, 'observed on real BC');
    end;

    [ModalPageHandler]
    procedure TreeTemp(var P: TestPage "RR Tree Temp")
    begin
        if Expand then
            P.Expand(true);
        if Child then
            P.Next();
        Log.Take();
        if TypeNote then
            P.Note.SetValue('typed')
        else
            P.Selected.SetValue(true);
        Out := 'v=' + P.Entry.Value() + ',' + P.Selected.Value() + ',' + P.Note.Value() + ' e=' + Log.Take();
        if MoveAway then begin
            P.Previous();
            P.Next();
            Out += ' back=' + P.Entry.Value() + ',' + P.Selected.Value() + ',' + P.Note.Value() + ' m=' + Log.Take();
        end;
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure FlatTemp(var P: TestPage "RR Flat Temp")
    begin
        if Child then
            P.Next();
        Log.Take();
        if TypeNote then
            P.Note.SetValue('typed')
        else
            P.Selected.SetValue(true);
        Out := 'v=' + P.Entry.Value() + ',' + P.Selected.Value() + ',' + P.Note.Value() + ' e=' + Log.Take();
        if MoveAway then begin
            P.Previous();
            P.Next();
            Out += ' back=' + P.Entry.Value() + ',' + P.Selected.Value() + ',' + P.Note.Value() + ' m=' + Log.Take();
        end;
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure TreeStored(var P: TestPage "RR Tree Stored")
    begin
        P.Expand(true);
        P.Next();
        Log.Take();
        P.Selected.SetValue(true);
        Out := 'v=' + P.Entry.Value() + ',' + P.Selected.Value() + ' e=' + Log.Take();
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure FlatStored(var P: TestPage "RR Flat Stored")
    begin
        P.Next();
        Log.Take();
        P.Selected.SetValue(true);
        Out := 'v=' + P.Entry.Value() + ',' + P.Selected.Value() + ' e=' + Log.Take();
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure CardStored(var P: TestPage "RR Tree Card")
    begin
        Log.Take();
        P.Selected.SetValue(true);
        Out := 'v=' + P.Entry.Value() + ',' + P.Selected.Value() + ' e=' + Log.Take();
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure TreeBare(var P: TestPage "RR Tree Bare")
    begin
        P.Expand(true);
        P.Next();
        P.Selected.SetValue(true);
        Out := 'v=' + P.Entry.Value() + ',' + P.Selected.Value();
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure FlatBare(var P: TestPage "RR Flat Bare")
    begin
        P.Next();
        P.Selected.SetValue(true);
        Out := 'v=' + P.Entry.Value() + ',' + P.Selected.Value();
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure TreeAsList(var P: TestPage "RR Tree AsList")
    begin
        P.Expand(true);
        P.Next();
        P.Selected.SetValue(true);
        Out := 'v=' + P.Entry.Value() + ',' + P.Selected.Value();
        P.OK().Invoke();
    end;

    local procedure RunTree(Expected: Text)
    begin
        Page.RunModal(Page::"RR Tree Temp");
        Finish(Expected);
    end;

    local procedure RunFlat(Expected: Text)
    begin
        Page.RunModal(Page::"RR Flat Temp");
        Finish(Expected);
    end;

    [Test]
    [HandlerFunctions('TreeTemp')]
    procedure TreeTemp_NoUpdate_KeepsTyped()
    begin
        Init(0);
        RunTree('v=2,Yes, e= end=Q(2,Yes,) sel=1 noted=0  s1=No, s2=No,');
    end;

    [Test]
    [HandlerFunctions('TreeTemp')]
    procedure TreeTemp_UpdateFalse_KeepsTyped()
    begin
        Init(1);
        RunTree('v=2,Yes, e=G2 G1 G2 G2 C2  end=Q(2,Yes,) sel=1 noted=0  s1=No, s2=No,');
    end;

    [Test]
    [HandlerFunctions('TreeTemp')]
    procedure TreeTemp_UpdateTrue_KeepsTyped()
    begin
        Init(2);
        RunTree('v=2,Yes, e=G2 G1 G2 G2 C2  end=Q(2,Yes,) sel=1 noted=0  s1=No, s2=No,');
    end;

    [Test]
    [HandlerFunctions('TreeTemp')]
    procedure TreeTemp_SaveThenUpdateFalse_Keeps()
    begin
        Init(3);
        RunTree('v=2,Yes, e=G2 G1 G2 G2 C2  end=Q(2,Yes,) sel=1 noted=0  s1=No, s2=No,');
    end;

    [Test]
    [HandlerFunctions('FlatTemp')]
    procedure FlatTemp_NoUpdate_KeepsTyped()
    begin
        Init(0);
        RunFlat('v=2,Yes, e= end=Q(2,Yes,) sel=1 noted=0  s1=No, s2=No,');
    end;

    [Test]
    [HandlerFunctions('FlatTemp')]
    procedure FlatTemp_UpdateFalse_DropsTyped()
    begin
        Init(1);
        RunFlat('v=2,No, e=G2 G1 G2 G2 C2  end=Q(2,No,) sel=0 noted=0  s1=No, s2=No,');
    end;

    [Test]
    [HandlerFunctions('FlatTemp')]
    procedure FlatTemp_UpdateTrue_KeepsTyped()
    begin
        Init(2);
        RunFlat('v=2,Yes, e=G2 G1 G2 G2 C2  end=Q(2,Yes,) sel=1 noted=0  s1=No, s2=No,');
    end;

    [Test]
    [HandlerFunctions('FlatTemp')]
    procedure FlatTemp_SaveThenUpdateFalse_Keeps()
    begin
        Init(3);
        RunFlat('v=2,Yes, e=G2 G1 G2 G2 C2  end=Q(2,Yes,) sel=1 noted=0  s1=No, s2=No,');
    end;

    [Test]
    [HandlerFunctions('TreeTemp')]
    procedure TreeTemp_UpdateFalse_MoveAwayAndBack()
    begin
        Init(1);
        MoveAway := true;
        RunTree('v=2,Yes, e=G2 G1 G2 G2 C2  back=2,Yes, m=G1 G1 C1 G2 G2 C2  end=Q(2,Yes,) sel=1 noted=0  s1=No, s2=No,');
    end;

    [Test]
    [HandlerFunctions('FlatTemp')]
    procedure FlatTemp_UpdateFalse_MoveAwayAndBack()
    begin
        Init(1);
        MoveAway := true;
        RunFlat('v=2,No, e=G2 G1 G2 G2 C2  back=2,No, m=G1 G1 C1 G2 G2 C2  end=Q(2,No,) sel=0 noted=0  s1=No, s2=No,');
    end;

    [Test]
    [HandlerFunctions('TreeTemp')]
    procedure TreeTemp_UpdateFalse_KeepsTypedText()
    begin
        Init(1);
        TypeNote := true;
        RunTree('v=2,No,typed e=G2 G1 G2 G2 C2  end=Q(2,No,typed) sel=0 noted=1  s1=No, s2=No,');
    end;

    [Test]
    [HandlerFunctions('FlatTemp')]
    procedure FlatTemp_UpdateFalse_DropsTypedText()
    begin
        Init(1);
        TypeNote := true;
        RunFlat('v=2,No, e=G2 G1 G2 G2 C2  end=Q(2,No,) sel=0 noted=0  s1=No, s2=No,');
    end;

    [Test]
    [HandlerFunctions('TreeTemp')]
    procedure TreeTemp_RootRow_UpdateFalse_Keeps()
    begin
        Init(1);
        Child := false;
        RunTree('v=1,Yes, e=G1 G2 G1 G1 C1  end=Q(1,Yes,) sel=1 noted=0  s1=No, s2=No,');
    end;

    [Test]
    [HandlerFunctions('TreeTemp')]
    procedure TreeTemp_NoExpand_UpdateFalse_Keeps()
    begin
        Init(1);
        Expand := false;
        RunTree('v=1,Yes, e=G1 G2 G1 G1 C1  end=Q(1,Yes,) sel=1 noted=0  s1=No, s2=No,');
    end;

    [Test]
    [HandlerFunctions('FlatTemp')]
    procedure FlatTemp_FirstRow_UpdateFalse_Drops()
    begin
        Init(1);
        Child := false;
        RunFlat('v=1,No, e=G1 G2 G1 G1 C1  end=Q(1,No,) sel=0 noted=0  s1=No, s2=No,');
    end;

    [Test]
    [HandlerFunctions('TreeStored')]
    procedure TreeStored_NoUpdate_Keeps()
    begin
        Init(0);
        Page.RunModal(Page::"RR Tree Stored");
        Finish('v=2,Yes e= end=Q(2,Yes,) sel=1 noted=0  s1=No, s2=Yes,');
    end;

    [Test]
    [HandlerFunctions('TreeStored')]
    procedure TreeStored_UpdateFalse_Keeps()
    begin
        Init(1);
        Page.RunModal(Page::"RR Tree Stored");
        Finish('v=2,Yes e=G2 G1 G2 G2 C2  end=Q(2,Yes,) sel=1 noted=0  s1=No, s2=Yes,');
    end;

    [Test]
    [HandlerFunctions('FlatStored')]
    procedure FlatStored_UpdateFalse_Drops()
    begin
        Init(1);
        Page.RunModal(Page::"RR Flat Stored");
        Finish('v=2,No e=G2 G1 G2 G2 C2  end=Q(2,No,) sel=0 noted=0  s1=No, s2=No,');
    end;

    [Test]
    [HandlerFunctions('FlatStored')]
    procedure FlatStored_UpdateTrue_Keeps()
    begin
        Init(2);
        Page.RunModal(Page::"RR Flat Stored");
        Finish('v=2,Yes e=G2 G1 G2 G2 C2  end=Q(2,Yes,) sel=1 noted=0  s1=No, s2=Yes,');
    end;

    [Test]
    [HandlerFunctions('CardStored')]
    procedure Card_UpdateFalse_DropsTyped()
    begin
        Init(1);
        Page.RunModal(Page::"RR Tree Card");
        Finish('v=1,No e=G1 C1  end=Q(1,No,) sel=0 noted=0  s1=No, s2=No,');
    end;

    [Test]
    [HandlerFunctions('CardStored')]
    procedure Card_UpdateTrue_KeepsTyped()
    begin
        Init(2);
        Page.RunModal(Page::"RR Tree Card");
        Finish('v=1,Yes e=G1 C1  end=Q(1,Yes,) sel=1 noted=0  s1=Yes, s2=No,');
    end;

    [Test]
    [HandlerFunctions('TreeBare')]
    procedure TreeNoPageTriggers_UpdateFalse_Keeps()
    begin
        Init(1);
        Page.RunModal(Page::"RR Tree Bare");
        Finish('v=2,Yes end=Q(2,Yes,) sel=1 noted=0  s1=No, s2=No,');
    end;

    [Test]
    [HandlerFunctions('FlatBare')]
    procedure FlatNoPageTriggers_UpdateFalse_Drops()
    begin
        Init(1);
        Page.RunModal(Page::"RR Flat Bare");
        Finish('v=2,No end=Q(2,No,) sel=0 noted=0  s1=No, s2=No,');
    end;

    [Test]
    [HandlerFunctions('TreeAsList')]
    procedure TreeOnListPageType_UpdateFalse_Keeps()
    begin
        Init(1);
        Page.RunModal(Page::"RR Tree AsList");
        Finish('v=2,Yes end=Q(2,Yes,) sel=1 noted=0  s1=No, s2=No,');
    end;

    [Test]
    procedure TreeOpenEdit_UpdateFalse_Keeps()
    var
        P: TestPage "RR Tree Temp";
    begin
        Init(1);
        P.OpenEdit();
        P.Expand(true);
        P.Next();
        Log.Take();
        P.Selected.SetValue(true);
        Out := 'v=' + P.Entry.Value() + ',' + P.Selected.Value() + ' e=' + Log.Take();
        P.Close();
        Finish('v=2,Yes e=G2 G1 G2 G2 C2  end=Q(2,Yes,) sel=1 noted=0  s1=No, s2=No,');
    end;

    [Test]
    procedure FlatOpenEdit_UpdateFalse_Drops()
    var
        P: TestPage "RR Flat Temp";
    begin
        Init(1);
        P.OpenEdit();
        P.Next();
        Log.Take();
        P.Selected.SetValue(true);
        Out := 'v=' + P.Entry.Value() + ',' + P.Selected.Value() + ' e=' + Log.Take();
        P.Close();
        Finish('v=2,No e=G2 G1 G2 G2 C2  end=Q(2,No,) sel=0 noted=0  s1=No, s2=No,');
    end;
}
