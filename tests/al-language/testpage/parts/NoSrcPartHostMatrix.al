// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-gotokey-method
// Scope: in-scope
// Fixtures used: NoSrcPartHostMatrixObjects.al, NoSrcPartHostRowsObjects.al
// al-runner issue 11548: what a part without a SourceTable reads when its host moves or is filtered, by host page type
// and method. "log" lists the part's triggers during the last step; each string was observed on a BC 28.5 container.

codeunit 59440 "LT SLH Matrix Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit "Library Assert";

    [Test]
    procedure Doc_GoToKeyStay()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M Doc";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.GoToKey(2);
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        H.GoToKey(2);
        Assert.AreEqual('log= v=kept no=2', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'Document host, GoToKeyStay: the part is not read');
    end;

    [Test]
    procedure Doc_GoToRecordStay()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M Doc";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.GoToKey(2);
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        Head.Get(2); H.GoToRecord(Head);
        Assert.AreEqual('log= v=kept no=2', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'Document host, GoToRecordStay: the part is not read');
    end;

    [Test]
    procedure Doc_FindFirstField()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M Doc";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        H.FindFirstField(H."No.", 2);
        Assert.AreEqual('log= v=kept no=2', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'Document host, FindFirstField: the part is not read');
    end;

    [Test]
    procedure Doc_FindNextField()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M Doc";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        H.FindNextField(H."No.", 2);
        Assert.AreEqual('log= v=kept no=2', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'Document host, FindNextField: the part is not read');
    end;

    [Test]
    procedure Doc_FindPreviousField()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M Doc";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.GoToKey(3);
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        H.FindPreviousField(H."No.", 2);
        Assert.AreEqual('log= v=kept no=2', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'Document host, FindPreviousField: the part is not read');
    end;

    [Test]
    procedure Doc_FilterKeeps()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M Doc";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.GoToKey(2);
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        H.Filter.SetFilter("No.", '2..3');
        Assert.AreEqual('log= v=kept no=2', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'Document host, FilterKeeps: the part is not read');
        H.First();
        Assert.AreEqual('2', H."No.".Value(), 'the filter applied: First lands on row 2');
    end;

    [Test]
    procedure Doc_FilterNone()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M Doc";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.GoToKey(2);
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        H.Filter.SetFilter("No.", '9');
        Assert.AreEqual('log=agcr; v=kept no=', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'Document host, FilterNone: OnAfterGetCurrRecord of the part runs');
    end;

    [Test]
    procedure Card_FilterKeeps()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M Card";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.GoToKey(2);
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        H.Filter.SetFilter("No.", '2..3');
        Assert.AreEqual('log= v=kept no=2', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'Card host, FilterKeeps: the part is not read');
        H.First();
        Assert.AreEqual('2', H."No.".Value(), 'the filter applied: First lands on row 2');
    end;

    [Test]
    procedure Card_FilterNone()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M Card";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.GoToKey(2);
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        H.Filter.SetFilter("No.", '9');
        Assert.AreEqual('log=agcr; v=kept no=', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'Card host, FilterNone: OnAfterGetCurrRecord of the part runs');
    end;

    [Test]
    procedure Plus_FilterKeeps()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M Plus";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.GoToKey(2);
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        H.Filter.SetFilter("No.", '2..3');
        Assert.AreEqual('log= v=kept no=2', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'ListPlus host, FilterKeeps: the part is not read');
        H.First();
        Assert.AreEqual('2', H."No.".Value(), 'the filter applied: First lands on row 2');
    end;

    [Test]
    procedure Plus_FilterNone()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M Plus";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.GoToKey(2);
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        H.Filter.SetFilter("No.", '9');
        Assert.AreEqual('log=agcr; v=kept no=', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'ListPlus host, FilterNone: OnAfterGetCurrRecord of the part runs');
    end;

    [Test]
    procedure List_GoToKeyStay()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M List";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.GoToKey(2);
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        H.GoToKey(2);
        Assert.AreEqual('log= v=kept no=2', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'List host, GoToKeyStay: the part is not read');
    end;

    [Test]
    procedure List_GoToRecordStay()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M List";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.GoToKey(2);
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        Head.Get(2); H.GoToRecord(Head);
        Assert.AreEqual('log= v=kept no=2', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'List host, GoToRecordStay: the part is not read');
    end;

    [Test]
    procedure List_FindFirstField()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M List";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        H.FindFirstField(H."No.", 2);
        Assert.AreEqual('log= v=kept no=2', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'List host, FindFirstField: the part is not read');
    end;

    [Test]
    procedure List_FindNextField()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M List";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        H.FindNextField(H."No.", 2);
        Assert.AreEqual('log= v=kept no=2', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'List host, FindNextField: the part is not read');
    end;

    [Test]
    procedure List_FindPreviousField()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M List";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.GoToKey(3);
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        H.FindPreviousField(H."No.", 2);
        Assert.AreEqual('log= v=kept no=2', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'List host, FindPreviousField: the part is not read');
    end;

    [Test]
    procedure List_FilterKeeps()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M List";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.GoToKey(2);
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        H.Filter.SetFilter("No.", '2..3');
        Assert.AreEqual('log= v=kept no=2', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'List host, FilterKeeps: the part is not read');
        H.First();
        Assert.AreEqual('2', H."No.".Value(), 'the filter applied: First lands on row 2');
    end;

    [Test]
    procedure List_FilterNone()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M List";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.GoToKey(2);
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        H.Filter.SetFilter("No.", '9');
        Assert.AreEqual('log=agcr; v=kept no=9', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'List host, FilterNone: OnAfterGetCurrRecord of the part runs');
    end;

    [Test]
    procedure Sheet_GoToKeyStay()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M Sheet";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.GoToKey(2);
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        H.GoToKey(2);
        Assert.AreEqual('log= v=kept no=2', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'Worksheet host, GoToKeyStay: the part is not read');
    end;

    [Test]
    procedure Sheet_GoToRecordStay()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M Sheet";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.GoToKey(2);
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        Head.Get(2); H.GoToRecord(Head);
        Assert.AreEqual('log= v=kept no=2', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'Worksheet host, GoToRecordStay: the part is not read');
    end;

    [Test]
    procedure Sheet_FindFirstField()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M Sheet";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        H.FindFirstField(H."No.", 2);
        Assert.AreEqual('log= v=kept no=2', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'Worksheet host, FindFirstField: the part is not read');
    end;

    [Test]
    procedure Sheet_FindNextField()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M Sheet";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        H.FindNextField(H."No.", 2);
        Assert.AreEqual('log= v=kept no=2', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'Worksheet host, FindNextField: the part is not read');
    end;

    [Test]
    procedure Sheet_FindPreviousField()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M Sheet";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.GoToKey(3);
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        H.FindPreviousField(H."No.", 2);
        Assert.AreEqual('log= v=kept no=2', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'Worksheet host, FindPreviousField: the part is not read');
    end;

    [Test]
    procedure Sheet_FilterKeeps()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M Sheet";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.GoToKey(2);
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        H.Filter.SetFilter("No.", '2..3');
        Assert.AreEqual('log= v=kept no=2', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'Worksheet host, FilterKeeps: the part is not read');
        H.First();
        Assert.AreEqual('2', H."No.".Value(), 'the filter applied: First lands on row 2');
    end;

    [Test]
    procedure Sheet_FilterNone()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M Sheet";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.GoToKey(2);
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        H.Filter.SetFilter("No.", '9');
        Assert.AreEqual('log=agcr; v=kept no=9', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'Worksheet host, FilterNone: OnAfterGetCurrRecord of the part runs');
    end;

    [Test]
    procedure Nav_GoToKeyMove()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M Nav";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        H.GoToKey(2);
        Assert.AreEqual('log= v=kept no=2', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'NavigatePage host, GoToKeyMove: the part is not read');
    end;

    [Test]
    procedure Nav_GoToKeyStay()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M Nav";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.GoToKey(2);
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        H.GoToKey(2);
        Assert.AreEqual('log= v=kept no=2', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'NavigatePage host, GoToKeyStay: the part is not read');
    end;

    [Test]
    procedure Nav_GoToRecordMove()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M Nav";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        Head.Get(2); H.GoToRecord(Head);
        Assert.AreEqual('log= v=kept no=2', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'NavigatePage host, GoToRecordMove: the part is not read');
    end;

    [Test]
    procedure Nav_GoToRecordStay()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M Nav";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.GoToKey(2);
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        Head.Get(2); H.GoToRecord(Head);
        Assert.AreEqual('log= v=kept no=2', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'NavigatePage host, GoToRecordStay: the part is not read');
    end;

    [Test]
    procedure Nav_First()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M Nav";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.GoToKey(2);
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        H.First();
        Assert.AreEqual('log= v=kept no=1', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'NavigatePage host, First: the part is not read');
    end;

    [Test]
    procedure Nav_Next()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M Nav";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        H.Next();
        Assert.AreEqual('log= v=kept no=2', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'NavigatePage host, Next: the part is not read');
    end;

    [Test]
    procedure Nav_Last()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M Nav";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        H.Last();
        Assert.AreEqual('log= v=kept no=3', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'NavigatePage host, Last: the part is not read');
    end;

    [Test]
    procedure Nav_Previous()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M Nav";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.GoToKey(2);
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        H.Previous();
        Assert.AreEqual('log= v=kept no=1', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'NavigatePage host, Previous: the part is not read');
    end;

    [Test]
    procedure Nav_FindFirstField()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M Nav";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        H.FindFirstField(H."No.", 2);
        Assert.AreEqual('log= v=kept no=2', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'NavigatePage host, FindFirstField: the part is not read');
    end;

    [Test]
    procedure Nav_FindNextField()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M Nav";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        H.FindNextField(H."No.", 2);
        Assert.AreEqual('log= v=kept no=2', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'NavigatePage host, FindNextField: the part is not read');
    end;

    [Test]
    procedure Nav_FindPreviousField()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M Nav";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.GoToKey(3);
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        H.FindPreviousField(H."No.", 2);
        Assert.AreEqual('log= v=kept no=2', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'NavigatePage host, FindPreviousField: the part is not read');
    end;

    [Test]
    procedure Nav_FilterKeeps()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M Nav";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.GoToKey(2);
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        H.Filter.SetFilter("No.", '2..3');
        Assert.AreEqual('log= v=kept no=2', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'NavigatePage host, FilterKeeps: the part is not read');
        H.First();
        Assert.AreEqual('2', H."No.".Value(), 'the filter applied: First lands on row 2');
    end;

    [Test]
    procedure Nav_FilterNone()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M Nav";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.GoToKey(2);
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        H.Filter.SetFilter("No.", '9');
        Assert.AreEqual('log=agcr; v=kept no=', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'NavigatePage host, FilterNone: OnAfterGetCurrRecord of the part runs');
    end;

    [Test]
    procedure Dlg_GoToKeyMove()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M Dlg";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        H.GoToKey(2);
        Assert.AreEqual('log= v=kept no=2', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'StandardDialog host, GoToKeyMove: the part is not read');
    end;

    [Test]
    procedure Dlg_GoToKeyStay()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M Dlg";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.GoToKey(2);
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        H.GoToKey(2);
        Assert.AreEqual('log= v=kept no=2', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'StandardDialog host, GoToKeyStay: the part is not read');
    end;

    [Test]
    procedure Dlg_GoToRecordMove()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M Dlg";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        Head.Get(2); H.GoToRecord(Head);
        Assert.AreEqual('log= v=kept no=2', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'StandardDialog host, GoToRecordMove: the part is not read');
    end;

    [Test]
    procedure Dlg_GoToRecordStay()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M Dlg";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.GoToKey(2);
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        Head.Get(2); H.GoToRecord(Head);
        Assert.AreEqual('log= v=kept no=2', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'StandardDialog host, GoToRecordStay: the part is not read');
    end;

    [Test]
    procedure Dlg_First()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M Dlg";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.GoToKey(2);
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        H.First();
        Assert.AreEqual('log= v=kept no=1', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'StandardDialog host, First: the part is not read');
    end;

    [Test]
    procedure Dlg_Next()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M Dlg";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        H.Next();
        Assert.AreEqual('log= v=kept no=2', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'StandardDialog host, Next: the part is not read');
    end;

    [Test]
    procedure Dlg_Last()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M Dlg";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        H.Last();
        Assert.AreEqual('log= v=kept no=3', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'StandardDialog host, Last: the part is not read');
    end;

    [Test]
    procedure Dlg_Previous()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M Dlg";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.GoToKey(2);
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        H.Previous();
        Assert.AreEqual('log= v=kept no=1', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'StandardDialog host, Previous: the part is not read');
    end;

    [Test]
    procedure Dlg_FindFirstField()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M Dlg";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        H.FindFirstField(H."No.", 2);
        Assert.AreEqual('log= v=kept no=2', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'StandardDialog host, FindFirstField: the part is not read');
    end;

    [Test]
    procedure Dlg_FindNextField()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M Dlg";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        H.FindNextField(H."No.", 2);
        Assert.AreEqual('log= v=kept no=2', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'StandardDialog host, FindNextField: the part is not read');
    end;

    [Test]
    procedure Dlg_FindPreviousField()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M Dlg";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.GoToKey(3);
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        H.FindPreviousField(H."No.", 2);
        Assert.AreEqual('log= v=kept no=2', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'StandardDialog host, FindPreviousField: the part is not read');
    end;

    [Test]
    procedure Dlg_FilterKeeps()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M Dlg";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.GoToKey(2);
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        H.Filter.SetFilter("No.", '2..3');
        Assert.AreEqual('log= v=kept no=2', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'StandardDialog host, FilterKeeps: the part is not read');
        H.First();
        Assert.AreEqual('2', H."No.".Value(), 'the filter applied: First lands on row 2');
    end;

    [Test]
    procedure Dlg_FilterNone()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M Dlg";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.GoToKey(2);
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        H.Filter.SetFilter("No.", '9');
        Assert.AreEqual('log=agcr; v=kept no=', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'StandardDialog host, FilterNone: OnAfterGetCurrRecord of the part runs');
    end;

    [Test]
    procedure NoType_GoToKeyMove()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M NoType";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        H.GoToKey(2);
        Assert.AreEqual('log= v=kept no=2', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'no PageType host, GoToKeyMove: the part is not read');
    end;

    [Test]
    procedure NoType_GoToKeyStay()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M NoType";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.GoToKey(2);
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        H.GoToKey(2);
        Assert.AreEqual('log= v=kept no=2', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'no PageType host, GoToKeyStay: the part is not read');
    end;

    [Test]
    procedure NoType_GoToRecordMove()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M NoType";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        Head.Get(2); H.GoToRecord(Head);
        Assert.AreEqual('log= v=kept no=2', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'no PageType host, GoToRecordMove: the part is not read');
    end;

    [Test]
    procedure NoType_GoToRecordStay()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M NoType";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.GoToKey(2);
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        Head.Get(2); H.GoToRecord(Head);
        Assert.AreEqual('log= v=kept no=2', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'no PageType host, GoToRecordStay: the part is not read');
    end;

    [Test]
    procedure NoType_First()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M NoType";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.GoToKey(2);
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        H.First();
        Assert.AreEqual('log= v=kept no=1', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'no PageType host, First: the part is not read');
    end;

    [Test]
    procedure NoType_Next()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M NoType";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        H.Next();
        Assert.AreEqual('log= v=kept no=2', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'no PageType host, Next: the part is not read');
    end;

    [Test]
    procedure NoType_Last()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M NoType";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        H.Last();
        Assert.AreEqual('log= v=kept no=3', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'no PageType host, Last: the part is not read');
    end;

    [Test]
    procedure NoType_Previous()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M NoType";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.GoToKey(2);
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        H.Previous();
        Assert.AreEqual('log= v=kept no=1', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'no PageType host, Previous: the part is not read');
    end;

    [Test]
    procedure NoType_FindFirstField()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M NoType";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        H.FindFirstField(H."No.", 2);
        Assert.AreEqual('log= v=kept no=2', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'no PageType host, FindFirstField: the part is not read');
    end;

    [Test]
    procedure NoType_FindNextField()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M NoType";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        H.FindNextField(H."No.", 2);
        Assert.AreEqual('log= v=kept no=2', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'no PageType host, FindNextField: the part is not read');
    end;

    [Test]
    procedure NoType_FindPreviousField()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M NoType";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.GoToKey(3);
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        H.FindPreviousField(H."No.", 2);
        Assert.AreEqual('log= v=kept no=2', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'no PageType host, FindPreviousField: the part is not read');
    end;

    [Test]
    procedure NoType_FilterKeeps()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M NoType";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.GoToKey(2);
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        H.Filter.SetFilter("No.", '2..3');
        Assert.AreEqual('log= v=kept no=2', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'no PageType host, FilterKeeps: the part is not read');
        H.First();
        Assert.AreEqual('2', H."No.".Value(), 'the filter applied: First lands on row 2');
    end;

    [Test]
    procedure NoType_FilterNone()
    var
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH M Trace";
        H: TestPage "LT SLH M NoType";
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
        end;
        H.OpenEdit();
        H.GoToKey(2);
        H.Lines.V.SetValue('kept');
        Trace.Reset();
        H.Filter.SetFilter("No.", '9');
        Assert.AreEqual('log=agcr; v=kept no=', StrSubstNo('log=%1 v=%2 no=%3', Trace.Get(), H.Lines.V.Value(), H."No.".Value()), 'no PageType host, FilterNone: OnAfterGetCurrRecord of the part runs');
    end;

    [Test]
    procedure TestPageOpenedInsideHostGoToKey()
    var
        Head: Record "LT SLH Head";
        Line: Record "LT SLH Line";
        Trace: Codeunit "LT SLH M Trace";
        Arm: Codeunit "LT SLH Arm";
        H: TestPage "LT SLH M Opening Host";
        i: Integer;
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        for i := 1 to 3 do begin
            Head."No." := i;
            Head.Insert();
            Line."Head No." := i;
            Line."Line No." := i * 10000;
            Line.Insert();
        end;
        H.OpenView();
        Trace.Reset();
        Arm.Arm();
        H.GoToKey(2);
        Assert.AreEqual('open[;agcr;];', Trace.Get(), 'A page opened while the host moves reads its own part without a source table');
        Assert.AreEqual('2', H."No.".Value(), 'the host moved to row 2');
    end;
}
