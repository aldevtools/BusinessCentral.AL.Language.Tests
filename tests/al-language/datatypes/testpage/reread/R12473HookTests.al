// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-data-type
// Scope: in-scope
// Fixtures used: Assert (60021); own objects in R12473HookPages.al
// Probe: al-runner issue 12427: a value typed on one TestPage, then an action on another page, where one hook of the save
//   raises once: table OnModify (Error, Validate, TestField, empty Error), page OnModifyRecord (Error, Validate), a
//   subscriber before modify, a table extension trigger after modify. Each on a card and on a list.
//   Each test asserts one string: the other page's action, what the first page shows, a second action and Close.
// Result: the error does not reach the caller and the other page's action runs; the first page keeps the typed value and a
//   second action does not save again. Close saves again only after TestField and the empty Error.
// Measured on BC 28.5.
// Not measured: a part or a modal page as the page with the typed value; a hook of another app; a hook that raises twice.
// BC versions: 27, 28, 29

codeunit 99915 "RVQ Hook Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "RVQ HP Log";

    local procedure Init()
    var
        Row: Record "RVQ H";
        WRow: Record "RVQ H W Row";
    begin
        Row.DeleteAll();
        Row.Init();
        Row."Line No." := 10000;
        Row.Description := 'a';
        Row.Insert();
        WRow.DeleteAll();
        WRow."Line No." := 1;
        WRow.Insert();
        Commit();
    end;

    local procedure RunCard(Kind: Integer) R: Text
    var
        P: TestPage "RVQ HP Card";
        W: TestPage "RVQ H W";
    begin
        Init();
        W.OpenEdit();
        P.OpenEdit();
        P.GoToKey(10000);
        P.Description.SetValue('typed');
        Log.Arm(Kind);
        asserterror
        begin
            W.Ping.Invoke();
            Log.Add('noerror st=' + Log.Stored());
            Error('X');
        end;
        R := 'e1=' + GetLastErrorText() + ' log=' + Log.Take() + ' st=' + Log.Stored();
        asserterror
        begin
            Log.Add('p=' + P.Description.Value + ' errs=' + Format(P.ValidationErrorCount()));
            Error('X');
        end;
        R += ' shown=' + GetLastErrorText() + Log.Take();
        asserterror
        begin
            W.Ping.Invoke();
            Log.Add('noerror st=' + Log.Stored() + ' p=' + P.Description.Value);
            Error('X');
        end;
        R += ' e2=' + GetLastErrorText() + ' log2=' + Log.Take();
        asserterror
        begin
            P.Close();
            Log.Add('closed st=' + Log.Stored());
            Error('X');
        end;
        R += ' e3=' + GetLastErrorText() + ' log3=' + Log.Take();
    end;

    local procedure RunList(Kind: Integer) R: Text
    var
        P: TestPage "RVQ H List";
        W: TestPage "RVQ H W";
    begin
        Init();
        W.OpenEdit();
        P.OpenEdit();
        P.GoToKey(10000);
        P.Description.SetValue('typed');
        Log.Arm(Kind);
        asserterror
        begin
            W.Ping.Invoke();
            Log.Add('noerror st=' + Log.Stored());
            Error('X');
        end;
        R := 'e1=' + GetLastErrorText() + ' log=' + Log.Take() + ' st=' + Log.Stored();
        asserterror
        begin
            Log.Add('p=' + P.Description.Value + ' errs=' + Format(P.ValidationErrorCount()));
            Error('X');
        end;
        R += ' shown=' + GetLastErrorText() + Log.Take();
        asserterror
        begin
            W.Ping.Invoke();
            Log.Add('noerror st=' + Log.Stored() + ' p=' + P.Description.Value);
            Error('X');
        end;
        R += ' e2=' + GetLastErrorText() + ' log2=' + Log.Take();
        asserterror
        begin
            P.Close();
            Log.Add('closed st=' + Log.Stored());
            Error('X');
        end;
        R += ' e3=' + GetLastErrorText() + ' log3=' + Log.Take();
    end;

    [Test]
    procedure H_TableModify_Card()
    begin
        Assert.AreEqual('e1=X log=[OnModifyRecord subBefore OnModify(st=a) ACTION(st=a) noerror st=a] st=a shown=X[p=typed errs=1] e2=X log2=[ACTION(st=a) noerror st=a p=typed] e3=X log3=[closed st=a]', RunCard(1), 'H_TableModify_Card');
    end;

    [Test]
    procedure H_PageModify_Card()
    begin
        Assert.AreEqual('e1=X log=[OnModifyRecord ACTION(st=a) noerror st=a] st=a shown=X[p=typed errs=1] e2=X log2=[ACTION(st=a) noerror st=a p=typed] e3=X log3=[closed st=a]', RunCard(2), 'H_PageModify_Card');
    end;

    [Test]
    procedure H_TableValidate_Card()
    begin
        Assert.AreEqual('e1=X log=[OnModifyRecord subBefore OnModify(st=a) ACTION(st=a) noerror st=a] st=a shown=X[p=typed errs=1] e2=X log2=[ACTION(st=a) noerror st=a p=typed] e3=X log3=[closed st=a]', RunCard(3), 'H_TableValidate_Card');
    end;

    [Test]
    procedure H_PageValidate_Card()
    begin
        Assert.AreEqual('e1=X log=[OnModifyRecord ACTION(st=a) noerror st=a] st=a shown=X[p=typed errs=1] e2=X log2=[ACTION(st=a) noerror st=a p=typed] e3=X log3=[closed st=a]', RunCard(4), 'H_PageValidate_Card');
    end;

    [Test]
    procedure H_SubBefore_Card()
    begin
        Assert.AreEqual('e1=X log=[OnModifyRecord subBefore ACTION(st=a) noerror st=a] st=a shown=X[p=typed errs=1] e2=X log2=[ACTION(st=a) noerror st=a p=typed] e3=X log3=[closed st=a]', RunCard(5), 'H_SubBefore_Card');
    end;

    [Test]
    procedure H_ExtAfter_Card()
    begin
        Assert.AreEqual('e1=X log=[OnModifyRecord subBefore OnModify(st=a) extAfter(st=typed) ACTION(st=typed) noerror st=typed] st=a shown=X[p=typed errs=1] e2=X log2=[ACTION(st=a) noerror st=a p=typed] e3=X log3=[closed st=a]', RunCard(6), 'H_ExtAfter_Card');
    end;

    [Test]
    procedure H_TestField_Card()
    begin
        Assert.AreEqual('e1=X log=[OnModifyRecord subBefore OnModify(st=a) ACTION(st=a) noerror st=a] st=a shown=X[p=typed errs=1] e2=X log2=[ACTION(st=a) noerror st=a p=typed] e3=X log3=[OnModifyRecord subBefore OnModify(st=a) extAfter(st=typed) closed st=typed]', RunCard(7), 'H_TestField_Card');
    end;

    [Test]
    procedure H_EmptyError_Card()
    begin
        Assert.AreEqual('e1=X log=[OnModifyRecord subBefore OnModify(st=a) ACTION(st=a) noerror st=a] st=a shown=X[p=typed errs=0] e2=X log2=[ACTION(st=a) noerror st=a p=typed] e3=X log3=[OnModifyRecord subBefore OnModify(st=a) extAfter(st=typed) closed st=typed]', RunCard(8), 'H_EmptyError_Card');
    end;

    [Test]
    procedure H_TableModify_List()
    begin
        Assert.AreEqual('e1=X log=[OnModifyRecord subBefore OnModify(st=a) ACTION(st=a) noerror st=a] st=a shown=X[p=typed errs=1] e2=X log2=[ACTION(st=a) noerror st=a p=typed] e3=X log3=[closed st=a]', RunList(1), 'H_TableModify_List');
    end;

    [Test]
    procedure H_PageModify_List()
    begin
        Assert.AreEqual('e1=X log=[OnModifyRecord ACTION(st=a) noerror st=a] st=a shown=X[p=typed errs=1] e2=X log2=[ACTION(st=a) noerror st=a p=typed] e3=X log3=[closed st=a]', RunList(2), 'H_PageModify_List');
    end;

    [Test]
    procedure H_TableValidate_List()
    begin
        Assert.AreEqual('e1=X log=[OnModifyRecord subBefore OnModify(st=a) ACTION(st=a) noerror st=a] st=a shown=X[p=typed errs=1] e2=X log2=[ACTION(st=a) noerror st=a p=typed] e3=X log3=[closed st=a]', RunList(3), 'H_TableValidate_List');
    end;

    [Test]
    procedure H_PageValidate_List()
    begin
        Assert.AreEqual('e1=X log=[OnModifyRecord ACTION(st=a) noerror st=a] st=a shown=X[p=typed errs=1] e2=X log2=[ACTION(st=a) noerror st=a p=typed] e3=X log3=[closed st=a]', RunList(4), 'H_PageValidate_List');
    end;

    [Test]
    procedure H_SubBefore_List()
    begin
        Assert.AreEqual('e1=X log=[OnModifyRecord subBefore ACTION(st=a) noerror st=a] st=a shown=X[p=typed errs=1] e2=X log2=[ACTION(st=a) noerror st=a p=typed] e3=X log3=[closed st=a]', RunList(5), 'H_SubBefore_List');
    end;

    [Test]
    procedure H_ExtAfter_List()
    begin
        Assert.AreEqual('e1=X log=[OnModifyRecord subBefore OnModify(st=a) extAfter(st=typed) ACTION(st=typed) noerror st=typed] st=a shown=X[p=typed errs=1] e2=X log2=[ACTION(st=a) noerror st=a p=typed] e3=X log3=[closed st=a]', RunList(6), 'H_ExtAfter_List');
    end;

    [Test]
    procedure H_TestField_List()
    begin
        Assert.AreEqual('e1=X log=[OnModifyRecord subBefore OnModify(st=a) ACTION(st=a) noerror st=a] st=a shown=X[p=typed errs=1] e2=X log2=[ACTION(st=a) noerror st=a p=typed] e3=X log3=[OnModifyRecord subBefore OnModify(st=a) extAfter(st=typed) closed st=typed]', RunList(7), 'H_TestField_List');
    end;

    [Test]
    procedure H_EmptyError_List()
    begin
        Assert.AreEqual('e1=X log=[OnModifyRecord subBefore OnModify(st=a) ACTION(st=a) noerror st=a] st=a shown=X[p=typed errs=0] e2=X log2=[ACTION(st=a) noerror st=a p=typed] e3=X log3=[OnModifyRecord subBefore OnModify(st=a) extAfter(st=typed) closed st=typed]', RunList(8), 'H_EmptyError_List');
    end;
}
