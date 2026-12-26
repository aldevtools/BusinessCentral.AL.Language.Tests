// Close of a modal page whose ModifyAllowed is false, after a SetValue on a page variable, on a table with a Blob field.
// Matrix: OK, Cancel, TestPage.Close and no built-in action; lookup mode on and off; Card, List, ListPlus, Worksheet and
// a ListPlus with a ListPart; a Blob with and without a value. Values measured on BC 28.5.
// Fixtures used: own table and pages; Assert.
table 75220 "LT PUB T"
{
    fields { field(1; "No"; Integer) { } field(2; D; Text[20]) { } field(3; B; Blob) { } }
    keys { key(PK; "No") { } }
}

page 75240 "LT PUB Card"
{
    PageType = Card;
    SourceTable = "LT PUB T";
    ModifyAllowed = false;
    layout { area(Content) { field(M; Menu) { } field(N; Rec."No") { Editable = false; } } }
    var Menu: Integer;
}

page 75241 "LT PUB List"
{
    PageType = List;
    SourceTable = "LT PUB T";
    ModifyAllowed = false;
    layout { area(Content) { field(M; Menu) { } repeater(R) { field(N; Rec."No") { Editable = false; } } } }
    var Menu: Integer;
}

page 75242 "LT PUB ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT PUB T";
    ModifyAllowed = false;
    layout { area(Content) { field(M; Menu) { } field(N; Rec."No") { Editable = false; } } }
    var Menu: Integer;
}

page 75243 "LT PUB Worksheet"
{
    PageType = Worksheet;
    SourceTable = "LT PUB T";
    ModifyAllowed = false;
    layout { area(Content) { field(M; Menu) { } repeater(R) { field(N; Rec."No") { Editable = false; } } } }
    var Menu: Integer;
}

page 75244 "LT PUB Sub"
{
    PageType = ListPart;
    SourceTable = "LT PUB T";
    ModifyAllowed = false;
    layout { area(Content) { field(M; Menu) { } repeater(R) { field(N; Rec."No") { Editable = false; } } } }
    var Menu: Integer;
}

page 75245 "LT PUB Host"
{
    PageType = ListPlus;
    SourceTable = "LT PUB T";
    layout { area(Content) { field(N; Rec."No") { Editable = false; } part(Sub; "LT PUB Sub") { } } }
}

codeunit 77620 "LT PUB Card Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        CloseKind: Text;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_OK_L_E()
    var P: Page "LT PUB Card"; Res: Action;
    begin
        Init(false);
        CloseKind := 'OK';
        P.LookupMode(true);
        Res := P.RunModal();
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Format(Res), Stored()), 'RunModal result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_OK_L_V()
    var P: Page "LT PUB Card"; Res: Action;
    begin
        Init(true);
        CloseKind := 'OK';
        P.LookupMode(true);
        Res := P.RunModal();
        Assert.AreEqual('LookupOK;a;Yes', StrSubstNo('%1;%2', Format(Res), Stored()), 'RunModal result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_Cancel_L_E()
    var P: Page "LT PUB Card"; Res: Action;
    begin
        Init(false);
        CloseKind := 'Cancel';
        P.LookupMode(true);
        Res := P.RunModal();
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Format(Res), Stored()), 'RunModal result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_Cancel_L_V()
    var P: Page "LT PUB Card"; Res: Action;
    begin
        Init(true);
        CloseKind := 'Cancel';
        P.LookupMode(true);
        Res := P.RunModal();
        Assert.AreEqual('LookupCancel;a;Yes', StrSubstNo('%1;%2', Format(Res), Stored()), 'RunModal result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_Close_L_E()
    var P: Page "LT PUB Card"; Res: Action;
    begin
        Init(false);
        CloseKind := 'Close';
        P.LookupMode(true);
        asserterror Res := P.RunModal();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUB Card"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_Close_L_V()
    var P: Page "LT PUB Card"; Res: Action;
    begin
        Init(true);
        CloseKind := 'Close';
        P.LookupMode(true);
        asserterror Res := P.RunModal();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUB Card"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_None_L_E()
    var P: Page "LT PUB Card"; Res: Action;
    begin
        Init(false);
        CloseKind := 'None';
        P.LookupMode(true);
        Res := P.RunModal();
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Format(Res), Stored()), 'RunModal result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_None_L_V()
    var P: Page "LT PUB Card"; Res: Action;
    begin
        Init(true);
        CloseKind := 'None';
        P.LookupMode(true);
        Res := P.RunModal();
        Assert.AreEqual('LookupCancel;a;Yes', StrSubstNo('%1;%2', Format(Res), Stored()), 'RunModal result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_OK_P_E()
    var P: Page "LT PUB Card"; Res: Action;
    begin
        Init(false);
        CloseKind := 'OK';
        P.LookupMode(false);
        Res := P.RunModal();
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Format(Res), Stored()), 'RunModal result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_OK_P_V()
    var P: Page "LT PUB Card"; Res: Action;
    begin
        Init(true);
        CloseKind := 'OK';
        P.LookupMode(false);
        Res := P.RunModal();
        Assert.AreEqual('OK;a;Yes', StrSubstNo('%1;%2', Format(Res), Stored()), 'RunModal result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_Cancel_P_E()
    var P: Page "LT PUB Card"; Res: Action;
    begin
        Init(false);
        CloseKind := 'Cancel';
        P.LookupMode(false);
        asserterror Res := P.RunModal();
        Assert.ExpectedError('The built-in action = Cancel is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_Cancel_P_V()
    var P: Page "LT PUB Card"; Res: Action;
    begin
        Init(true);
        CloseKind := 'Cancel';
        P.LookupMode(false);
        asserterror Res := P.RunModal();
        Assert.ExpectedError('The built-in action = Cancel is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_Close_P_E()
    var P: Page "LT PUB Card"; Res: Action;
    begin
        Init(false);
        CloseKind := 'Close';
        P.LookupMode(false);
        asserterror Res := P.RunModal();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUB Card"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_Close_P_V()
    var P: Page "LT PUB Card"; Res: Action;
    begin
        Init(true);
        CloseKind := 'Close';
        P.LookupMode(false);
        asserterror Res := P.RunModal();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUB Card"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_None_P_E()
    var P: Page "LT PUB Card"; Res: Action;
    begin
        Init(false);
        CloseKind := 'None';
        P.LookupMode(false);
        Res := P.RunModal();
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Format(Res), Stored()), 'RunModal result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_None_P_V()
    var P: Page "LT PUB Card"; Res: Action;
    begin
        Init(true);
        CloseKind := 'None';
        P.LookupMode(false);
        Res := P.RunModal();
        Assert.AreEqual('OK;a;Yes', StrSubstNo('%1;%2', Format(Res), Stored()), 'RunModal result, D and Blob');
    end;

    [ModalPageHandler]
    procedure Hdl(var Host: TestPage "LT PUB Card")
    begin
        Host.M.SetValue(1);
        case CloseKind of
            'OK':
                Host.OK().Invoke();
            'Cancel':
                Host.Cancel().Invoke();
            'Close':
                Host.Close();
        end;
    end;

    local procedure Init(WithValue: Boolean)
    var T: Record "LT PUB T"; O: OutStream;
    begin
        T.DeleteAll();
        T."No" := 1;
        T.D := 'a';
        if WithValue then begin
            T.B.CreateOutStream(O);
            O.WriteText('blob');
        end;
        T.Insert();
        Commit();
    end;

    local procedure Stored(): Text
    var T: Record "LT PUB T";
    begin
        T.Get(1);
        T.CalcFields(B);
        exit(T.D + ';' + Format(T.B.HasValue()));
    end;
}

codeunit 77621 "LT PUB List Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        CloseKind: Text;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_OK_L_E()
    var P: Page "LT PUB List"; Res: Action;
    begin
        Init(false);
        CloseKind := 'OK';
        P.LookupMode(true);
        Res := P.RunModal();
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Format(Res), Stored()), 'RunModal result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_OK_L_V()
    var P: Page "LT PUB List"; Res: Action;
    begin
        Init(true);
        CloseKind := 'OK';
        P.LookupMode(true);
        Res := P.RunModal();
        Assert.AreEqual('LookupOK;a;Yes', StrSubstNo('%1;%2', Format(Res), Stored()), 'RunModal result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_Cancel_L_E()
    var P: Page "LT PUB List"; Res: Action;
    begin
        Init(false);
        CloseKind := 'Cancel';
        P.LookupMode(true);
        Res := P.RunModal();
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Format(Res), Stored()), 'RunModal result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_Cancel_L_V()
    var P: Page "LT PUB List"; Res: Action;
    begin
        Init(true);
        CloseKind := 'Cancel';
        P.LookupMode(true);
        Res := P.RunModal();
        Assert.AreEqual('LookupCancel;a;Yes', StrSubstNo('%1;%2', Format(Res), Stored()), 'RunModal result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_Close_L_E()
    var P: Page "LT PUB List"; Res: Action;
    begin
        Init(false);
        CloseKind := 'Close';
        P.LookupMode(true);
        asserterror Res := P.RunModal();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUB List"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_Close_L_V()
    var P: Page "LT PUB List"; Res: Action;
    begin
        Init(true);
        CloseKind := 'Close';
        P.LookupMode(true);
        asserterror Res := P.RunModal();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUB List"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_None_L_E()
    var P: Page "LT PUB List"; Res: Action;
    begin
        Init(false);
        CloseKind := 'None';
        P.LookupMode(true);
        Res := P.RunModal();
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Format(Res), Stored()), 'RunModal result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_None_L_V()
    var P: Page "LT PUB List"; Res: Action;
    begin
        Init(true);
        CloseKind := 'None';
        P.LookupMode(true);
        Res := P.RunModal();
        Assert.AreEqual('LookupCancel;a;Yes', StrSubstNo('%1;%2', Format(Res), Stored()), 'RunModal result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_OK_P_E()
    var P: Page "LT PUB List"; Res: Action;
    begin
        Init(false);
        CloseKind := 'OK';
        P.LookupMode(false);
        Res := P.RunModal();
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Format(Res), Stored()), 'RunModal result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_OK_P_V()
    var P: Page "LT PUB List"; Res: Action;
    begin
        Init(true);
        CloseKind := 'OK';
        P.LookupMode(false);
        Res := P.RunModal();
        Assert.AreEqual('OK;a;Yes', StrSubstNo('%1;%2', Format(Res), Stored()), 'RunModal result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_Cancel_P_E()
    var P: Page "LT PUB List"; Res: Action;
    begin
        Init(false);
        CloseKind := 'Cancel';
        P.LookupMode(false);
        asserterror Res := P.RunModal();
        Assert.ExpectedError('The built-in action = Cancel is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_Cancel_P_V()
    var P: Page "LT PUB List"; Res: Action;
    begin
        Init(true);
        CloseKind := 'Cancel';
        P.LookupMode(false);
        asserterror Res := P.RunModal();
        Assert.ExpectedError('The built-in action = Cancel is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_Close_P_E()
    var P: Page "LT PUB List"; Res: Action;
    begin
        Init(false);
        CloseKind := 'Close';
        P.LookupMode(false);
        asserterror Res := P.RunModal();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUB List"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_Close_P_V()
    var P: Page "LT PUB List"; Res: Action;
    begin
        Init(true);
        CloseKind := 'Close';
        P.LookupMode(false);
        asserterror Res := P.RunModal();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUB List"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_None_P_E()
    var P: Page "LT PUB List"; Res: Action;
    begin
        Init(false);
        CloseKind := 'None';
        P.LookupMode(false);
        Res := P.RunModal();
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Format(Res), Stored()), 'RunModal result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_None_P_V()
    var P: Page "LT PUB List"; Res: Action;
    begin
        Init(true);
        CloseKind := 'None';
        P.LookupMode(false);
        Res := P.RunModal();
        Assert.AreEqual('OK;a;Yes', StrSubstNo('%1;%2', Format(Res), Stored()), 'RunModal result, D and Blob');
    end;

    [ModalPageHandler]
    procedure Hdl(var Host: TestPage "LT PUB List")
    begin
        Host.M.SetValue(1);
        case CloseKind of
            'OK':
                Host.OK().Invoke();
            'Cancel':
                Host.Cancel().Invoke();
            'Close':
                Host.Close();
        end;
    end;

    local procedure Init(WithValue: Boolean)
    var T: Record "LT PUB T"; O: OutStream;
    begin
        T.DeleteAll();
        T."No" := 1;
        T.D := 'a';
        if WithValue then begin
            T.B.CreateOutStream(O);
            O.WriteText('blob');
        end;
        T.Insert();
        Commit();
    end;

    local procedure Stored(): Text
    var T: Record "LT PUB T";
    begin
        T.Get(1);
        T.CalcFields(B);
        exit(T.D + ';' + Format(T.B.HasValue()));
    end;
}

codeunit 77622 "LT PUB ListPlus Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        CloseKind: Text;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_OK_L_E()
    var P: Page "LT PUB ListPlus"; Res: Action;
    begin
        Init(false);
        CloseKind := 'OK';
        P.LookupMode(true);
        Res := P.RunModal();
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Format(Res), Stored()), 'RunModal result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_OK_L_V()
    var P: Page "LT PUB ListPlus"; Res: Action;
    begin
        Init(true);
        CloseKind := 'OK';
        P.LookupMode(true);
        Res := P.RunModal();
        Assert.AreEqual('LookupOK;a;Yes', StrSubstNo('%1;%2', Format(Res), Stored()), 'RunModal result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_Cancel_L_E()
    var P: Page "LT PUB ListPlus"; Res: Action;
    begin
        Init(false);
        CloseKind := 'Cancel';
        P.LookupMode(true);
        Res := P.RunModal();
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Format(Res), Stored()), 'RunModal result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_Cancel_L_V()
    var P: Page "LT PUB ListPlus"; Res: Action;
    begin
        Init(true);
        CloseKind := 'Cancel';
        P.LookupMode(true);
        Res := P.RunModal();
        Assert.AreEqual('LookupCancel;a;Yes', StrSubstNo('%1;%2', Format(Res), Stored()), 'RunModal result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_Close_L_E()
    var P: Page "LT PUB ListPlus"; Res: Action;
    begin
        Init(false);
        CloseKind := 'Close';
        P.LookupMode(true);
        asserterror Res := P.RunModal();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUB ListPlus"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_Close_L_V()
    var P: Page "LT PUB ListPlus"; Res: Action;
    begin
        Init(true);
        CloseKind := 'Close';
        P.LookupMode(true);
        asserterror Res := P.RunModal();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUB ListPlus"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_None_L_E()
    var P: Page "LT PUB ListPlus"; Res: Action;
    begin
        Init(false);
        CloseKind := 'None';
        P.LookupMode(true);
        Res := P.RunModal();
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Format(Res), Stored()), 'RunModal result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_None_L_V()
    var P: Page "LT PUB ListPlus"; Res: Action;
    begin
        Init(true);
        CloseKind := 'None';
        P.LookupMode(true);
        Res := P.RunModal();
        Assert.AreEqual('LookupCancel;a;Yes', StrSubstNo('%1;%2', Format(Res), Stored()), 'RunModal result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_OK_P_E()
    var P: Page "LT PUB ListPlus"; Res: Action;
    begin
        Init(false);
        CloseKind := 'OK';
        P.LookupMode(false);
        Res := P.RunModal();
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Format(Res), Stored()), 'RunModal result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_OK_P_V()
    var P: Page "LT PUB ListPlus"; Res: Action;
    begin
        Init(true);
        CloseKind := 'OK';
        P.LookupMode(false);
        Res := P.RunModal();
        Assert.AreEqual('OK;a;Yes', StrSubstNo('%1;%2', Format(Res), Stored()), 'RunModal result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_Cancel_P_E()
    var P: Page "LT PUB ListPlus"; Res: Action;
    begin
        Init(false);
        CloseKind := 'Cancel';
        P.LookupMode(false);
        asserterror Res := P.RunModal();
        Assert.ExpectedError('The built-in action = Cancel is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_Cancel_P_V()
    var P: Page "LT PUB ListPlus"; Res: Action;
    begin
        Init(true);
        CloseKind := 'Cancel';
        P.LookupMode(false);
        asserterror Res := P.RunModal();
        Assert.ExpectedError('The built-in action = Cancel is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_Close_P_E()
    var P: Page "LT PUB ListPlus"; Res: Action;
    begin
        Init(false);
        CloseKind := 'Close';
        P.LookupMode(false);
        asserterror Res := P.RunModal();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUB ListPlus"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_Close_P_V()
    var P: Page "LT PUB ListPlus"; Res: Action;
    begin
        Init(true);
        CloseKind := 'Close';
        P.LookupMode(false);
        asserterror Res := P.RunModal();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUB ListPlus"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_None_P_E()
    var P: Page "LT PUB ListPlus"; Res: Action;
    begin
        Init(false);
        CloseKind := 'None';
        P.LookupMode(false);
        Res := P.RunModal();
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Format(Res), Stored()), 'RunModal result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_None_P_V()
    var P: Page "LT PUB ListPlus"; Res: Action;
    begin
        Init(true);
        CloseKind := 'None';
        P.LookupMode(false);
        Res := P.RunModal();
        Assert.AreEqual('OK;a;Yes', StrSubstNo('%1;%2', Format(Res), Stored()), 'RunModal result, D and Blob');
    end;

    [ModalPageHandler]
    procedure Hdl(var Host: TestPage "LT PUB ListPlus")
    begin
        Host.M.SetValue(1);
        case CloseKind of
            'OK':
                Host.OK().Invoke();
            'Cancel':
                Host.Cancel().Invoke();
            'Close':
                Host.Close();
        end;
    end;

    local procedure Init(WithValue: Boolean)
    var T: Record "LT PUB T"; O: OutStream;
    begin
        T.DeleteAll();
        T."No" := 1;
        T.D := 'a';
        if WithValue then begin
            T.B.CreateOutStream(O);
            O.WriteText('blob');
        end;
        T.Insert();
        Commit();
    end;

    local procedure Stored(): Text
    var T: Record "LT PUB T";
    begin
        T.Get(1);
        T.CalcFields(B);
        exit(T.D + ';' + Format(T.B.HasValue()));
    end;
}

codeunit 77623 "LT PUB Worksheet Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        CloseKind: Text;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_OK_L_E()
    var P: Page "LT PUB Worksheet"; Res: Action;
    begin
        Init(false);
        CloseKind := 'OK';
        P.LookupMode(true);
        Res := P.RunModal();
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Format(Res), Stored()), 'RunModal result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_OK_L_V()
    var P: Page "LT PUB Worksheet"; Res: Action;
    begin
        Init(true);
        CloseKind := 'OK';
        P.LookupMode(true);
        Res := P.RunModal();
        Assert.AreEqual('LookupOK;a;Yes', StrSubstNo('%1;%2', Format(Res), Stored()), 'RunModal result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_Cancel_L_E()
    var P: Page "LT PUB Worksheet"; Res: Action;
    begin
        Init(false);
        CloseKind := 'Cancel';
        P.LookupMode(true);
        Res := P.RunModal();
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Format(Res), Stored()), 'RunModal result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_Cancel_L_V()
    var P: Page "LT PUB Worksheet"; Res: Action;
    begin
        Init(true);
        CloseKind := 'Cancel';
        P.LookupMode(true);
        Res := P.RunModal();
        Assert.AreEqual('LookupCancel;a;Yes', StrSubstNo('%1;%2', Format(Res), Stored()), 'RunModal result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_Close_L_E()
    var P: Page "LT PUB Worksheet"; Res: Action;
    begin
        Init(false);
        CloseKind := 'Close';
        P.LookupMode(true);
        asserterror Res := P.RunModal();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUB Worksheet"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_Close_L_V()
    var P: Page "LT PUB Worksheet"; Res: Action;
    begin
        Init(true);
        CloseKind := 'Close';
        P.LookupMode(true);
        asserterror Res := P.RunModal();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUB Worksheet"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_None_L_E()
    var P: Page "LT PUB Worksheet"; Res: Action;
    begin
        Init(false);
        CloseKind := 'None';
        P.LookupMode(true);
        Res := P.RunModal();
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Format(Res), Stored()), 'RunModal result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_None_L_V()
    var P: Page "LT PUB Worksheet"; Res: Action;
    begin
        Init(true);
        CloseKind := 'None';
        P.LookupMode(true);
        Res := P.RunModal();
        Assert.AreEqual('LookupCancel;a;Yes', StrSubstNo('%1;%2', Format(Res), Stored()), 'RunModal result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_OK_P_E()
    var P: Page "LT PUB Worksheet"; Res: Action;
    begin
        Init(false);
        CloseKind := 'OK';
        P.LookupMode(false);
        Res := P.RunModal();
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Format(Res), Stored()), 'RunModal result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_OK_P_V()
    var P: Page "LT PUB Worksheet"; Res: Action;
    begin
        Init(true);
        CloseKind := 'OK';
        P.LookupMode(false);
        Res := P.RunModal();
        Assert.AreEqual('OK;a;Yes', StrSubstNo('%1;%2', Format(Res), Stored()), 'RunModal result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_Cancel_P_E()
    var P: Page "LT PUB Worksheet"; Res: Action;
    begin
        Init(false);
        CloseKind := 'Cancel';
        P.LookupMode(false);
        asserterror Res := P.RunModal();
        Assert.ExpectedError('The built-in action = Cancel is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_Cancel_P_V()
    var P: Page "LT PUB Worksheet"; Res: Action;
    begin
        Init(true);
        CloseKind := 'Cancel';
        P.LookupMode(false);
        asserterror Res := P.RunModal();
        Assert.ExpectedError('The built-in action = Cancel is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_Close_P_E()
    var P: Page "LT PUB Worksheet"; Res: Action;
    begin
        Init(false);
        CloseKind := 'Close';
        P.LookupMode(false);
        asserterror Res := P.RunModal();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUB Worksheet"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_Close_P_V()
    var P: Page "LT PUB Worksheet"; Res: Action;
    begin
        Init(true);
        CloseKind := 'Close';
        P.LookupMode(false);
        asserterror Res := P.RunModal();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUB Worksheet"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_None_P_E()
    var P: Page "LT PUB Worksheet"; Res: Action;
    begin
        Init(false);
        CloseKind := 'None';
        P.LookupMode(false);
        Res := P.RunModal();
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Format(Res), Stored()), 'RunModal result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_None_P_V()
    var P: Page "LT PUB Worksheet"; Res: Action;
    begin
        Init(true);
        CloseKind := 'None';
        P.LookupMode(false);
        Res := P.RunModal();
        Assert.AreEqual('OK;a;Yes', StrSubstNo('%1;%2', Format(Res), Stored()), 'RunModal result, D and Blob');
    end;

    [ModalPageHandler]
    procedure Hdl(var Host: TestPage "LT PUB Worksheet")
    begin
        Host.M.SetValue(1);
        case CloseKind of
            'OK':
                Host.OK().Invoke();
            'Cancel':
                Host.Cancel().Invoke();
            'Close':
                Host.Close();
        end;
    end;

    local procedure Init(WithValue: Boolean)
    var T: Record "LT PUB T"; O: OutStream;
    begin
        T.DeleteAll();
        T."No" := 1;
        T.D := 'a';
        if WithValue then begin
            T.B.CreateOutStream(O);
            O.WriteText('blob');
        end;
        T.Insert();
        Commit();
    end;

    local procedure Stored(): Text
    var T: Record "LT PUB T";
    begin
        T.Get(1);
        T.CalcFields(B);
        exit(T.D + ';' + Format(T.B.HasValue()));
    end;
}

codeunit 77624 "LT PUB Part Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        CloseKind: Text;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Part_OK_L_E()
    var P: Page "LT PUB Host"; Res: Action;
    begin
        Init(false);
        CloseKind := 'OK';
        P.LookupMode(true);
        Res := P.RunModal();
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Format(Res), Stored()), 'RunModal result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Part_OK_L_V()
    var P: Page "LT PUB Host"; Res: Action;
    begin
        Init(true);
        CloseKind := 'OK';
        P.LookupMode(true);
        Res := P.RunModal();
        Assert.AreEqual('LookupOK;a;Yes', StrSubstNo('%1;%2', Format(Res), Stored()), 'RunModal result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Part_Cancel_L_E()
    var P: Page "LT PUB Host"; Res: Action;
    begin
        Init(false);
        CloseKind := 'Cancel';
        P.LookupMode(true);
        Res := P.RunModal();
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Format(Res), Stored()), 'RunModal result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Part_Cancel_L_V()
    var P: Page "LT PUB Host"; Res: Action;
    begin
        Init(true);
        CloseKind := 'Cancel';
        P.LookupMode(true);
        Res := P.RunModal();
        Assert.AreEqual('LookupCancel;a;Yes', StrSubstNo('%1;%2', Format(Res), Stored()), 'RunModal result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Part_Close_L_E()
    var P: Page "LT PUB Host"; Res: Action;
    begin
        Init(false);
        CloseKind := 'Close';
        P.LookupMode(true);
        asserterror Res := P.RunModal();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUB Host"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Part_Close_L_V()
    var P: Page "LT PUB Host"; Res: Action;
    begin
        Init(true);
        CloseKind := 'Close';
        P.LookupMode(true);
        asserterror Res := P.RunModal();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUB Host"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Part_None_L_E()
    var P: Page "LT PUB Host"; Res: Action;
    begin
        Init(false);
        CloseKind := 'None';
        P.LookupMode(true);
        Res := P.RunModal();
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Format(Res), Stored()), 'RunModal result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Part_None_L_V()
    var P: Page "LT PUB Host"; Res: Action;
    begin
        Init(true);
        CloseKind := 'None';
        P.LookupMode(true);
        Res := P.RunModal();
        Assert.AreEqual('LookupCancel;a;Yes', StrSubstNo('%1;%2', Format(Res), Stored()), 'RunModal result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Part_OK_P_E()
    var P: Page "LT PUB Host"; Res: Action;
    begin
        Init(false);
        CloseKind := 'OK';
        P.LookupMode(false);
        Res := P.RunModal();
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Format(Res), Stored()), 'RunModal result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Part_OK_P_V()
    var P: Page "LT PUB Host"; Res: Action;
    begin
        Init(true);
        CloseKind := 'OK';
        P.LookupMode(false);
        Res := P.RunModal();
        Assert.AreEqual('OK;a;Yes', StrSubstNo('%1;%2', Format(Res), Stored()), 'RunModal result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Part_Cancel_P_E()
    var P: Page "LT PUB Host"; Res: Action;
    begin
        Init(false);
        CloseKind := 'Cancel';
        P.LookupMode(false);
        asserterror Res := P.RunModal();
        Assert.ExpectedError('The built-in action = Cancel is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Part_Cancel_P_V()
    var P: Page "LT PUB Host"; Res: Action;
    begin
        Init(true);
        CloseKind := 'Cancel';
        P.LookupMode(false);
        asserterror Res := P.RunModal();
        Assert.ExpectedError('The built-in action = Cancel is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Part_Close_P_E()
    var P: Page "LT PUB Host"; Res: Action;
    begin
        Init(false);
        CloseKind := 'Close';
        P.LookupMode(false);
        asserterror Res := P.RunModal();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUB Host"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Part_Close_P_V()
    var P: Page "LT PUB Host"; Res: Action;
    begin
        Init(true);
        CloseKind := 'Close';
        P.LookupMode(false);
        asserterror Res := P.RunModal();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUB Host"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Part_None_P_E()
    var P: Page "LT PUB Host"; Res: Action;
    begin
        Init(false);
        CloseKind := 'None';
        P.LookupMode(false);
        Res := P.RunModal();
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Format(Res), Stored()), 'RunModal result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Part_None_P_V()
    var P: Page "LT PUB Host"; Res: Action;
    begin
        Init(true);
        CloseKind := 'None';
        P.LookupMode(false);
        Res := P.RunModal();
        Assert.AreEqual('OK;a;Yes', StrSubstNo('%1;%2', Format(Res), Stored()), 'RunModal result, D and Blob');
    end;

    [ModalPageHandler]
    procedure Hdl(var Host: TestPage "LT PUB Host")
    begin
        Host.Sub.M.SetValue(1);
        case CloseKind of
            'OK':
                Host.OK().Invoke();
            'Cancel':
                Host.Cancel().Invoke();
            'Close':
                Host.Close();
        end;
    end;

    local procedure Init(WithValue: Boolean)
    var T: Record "LT PUB T"; O: OutStream;
    begin
        T.DeleteAll();
        T."No" := 1;
        T.D := 'a';
        if WithValue then begin
            T.B.CreateOutStream(O);
            O.WriteText('blob');
        end;
        T.Insert();
        Commit();
    end;

    local procedure Stored(): Text
    var T: Record "LT PUB T";
    begin
        T.Get(1);
        T.CalcFields(B);
        exit(T.D + ';' + Format(T.B.HasValue()));
    end;
}
