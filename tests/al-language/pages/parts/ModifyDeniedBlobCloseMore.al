// More cells of the close of a page whose ModifyAllowed is false, on a table with a Blob field no stream writes.
// Change before the close: V a page variable control, O a page variable outside the repeater, F a Rec field set to the value
// it holds, W a Rec field set to another value, R set to another value and back, N none. Run: E TestPage.OpenEdit, L RunModal
// in lookup mode, P RunModal, S static Page.RunModal. Pages: ten page types, and hosts with a ListPart or CardPart. The Next
// cells run the page variable again after TestPage.Close() in the modal handler. Values measured on BC 28.5.
// Not repeated here: the cells of ModifyDeniedBlobClose.al, and the cells that only say the page has no Cancel action.
// Fixtures used: own table, pages and SingleInstance log; Assert.
table 97950 "LT PUC T"
{
    fields { field(1; "No"; Integer) { } field(2; D; Text[20]) { } field(3; B; Blob) { } }
    keys { key(PK; "No") { } }
}

page 97925 "LT PUC Card"
{
    PageType = Card;
    SourceTable = "LT PUC T";
    ModifyAllowed = false;
    layout { area(Content) { field(V; RowVar) { } field(N; Rec."No") { Editable = false; } field(D; Rec.D) { } } }
    var Menu: Integer; RowVar: Integer;
}

codeunit 96963 "LT PUC Card Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        CloseKind: Text; ChangeKind: Text;

    [Test]
    procedure Card_E_OK_V_E()
    begin
        Init(false, 'OK', 'V');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure Card_E_OK_V_V()
    begin
        Init(true, 'OK', 'V');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure Card_E_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure Card_E_OK_F_V()
    begin
        Init(true, 'OK', 'F');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure Card_E_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure Card_E_Close_V_E()
    begin
        Init(false, 'Close', 'V');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure Card_E_Close_V_V()
    begin
        Init(true, 'Close', 'V');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure Card_E_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure Card_E_Close_F_V()
    begin
        Init(true, 'Close', 'F');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure Card_E_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror OpenEdit();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    procedure Card_E_None_V_E()
    begin
        Init(false, 'None', 'V');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure Card_E_None_V_V()
    begin
        Init(true, 'None', 'V');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure Card_E_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure Card_E_None_F_V()
    begin
        Init(true, 'None', 'F');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure Card_E_None_W_E()
    begin
        Init(false, 'None', 'W');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_L_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_L_OK_F_V()
    begin
        Init(true, 'OK', 'F');
        Assert.AreEqual('LookupOK;a;Yes', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_L_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_L_Cancel_F_E()
    begin
        Init(false, 'Cancel', 'F');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_L_Cancel_F_V()
    begin
        Init(true, 'Cancel', 'F');
        Assert.AreEqual('LookupCancel;a;Yes', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_L_Cancel_W_E()
    begin
        Init(false, 'Cancel', 'W');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_L_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Card"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_L_Close_F_V()
    begin
        Init(true, 'Close', 'F');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Card"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_L_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror Modal(true);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_L_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_L_None_F_V()
    begin
        Init(true, 'None', 'F');
        Assert.AreEqual('LookupCancel;a;Yes', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_L_None_W_E()
    begin
        Init(false, 'None', 'W');
        asserterror Modal(true);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_P_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_P_OK_F_V()
    begin
        Init(true, 'OK', 'F');
        Assert.AreEqual('OK;a;Yes', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_P_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_P_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Card"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_P_Close_F_V()
    begin
        Init(true, 'Close', 'F');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Card"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_P_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror Modal(false);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_P_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_P_None_F_V()
    begin
        Init(true, 'None', 'F');
        Assert.AreEqual('OK;a;Yes', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_P_None_W_E()
    begin
        Init(false, 'None', 'W');
        asserterror Modal(false);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    local procedure OpenEdit(): Text
    var Host: TestPage "LT PUC Card";
    begin
        Host.OpenEdit();
        Step(Host);
        exit('ran');
    end;

    local procedure Modal(Lookup: Boolean): Text
    var P: Page "LT PUC Card";
    begin
        P.LookupMode(Lookup);
        exit(Format(P.RunModal()));
    end;

    [ModalPageHandler]
    procedure Hdl(var Host: TestPage "LT PUC Card")
    begin
        Step(Host);
    end;

    local procedure Step(var Host: TestPage "LT PUC Card")
    begin
        case ChangeKind of
            'V':
                Host.V.SetValue(1);
            'F':
                Host.D.SetValue('a');
            'W':
                Host.D.SetValue('b');
        end;
        case CloseKind of
            'OK':
                Host.OK().Invoke();
            'Cancel':
                Host.Cancel().Invoke();
            'Close':
                Host.Close();
        end;
    end;

    local procedure Init(WithValue: Boolean; NewCloseKind: Text; NewChangeKind: Text)
    var T: Record "LT PUC T"; O: OutStream;
    begin
        CloseKind := NewCloseKind;
        ChangeKind := NewChangeKind;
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
    var T: Record "LT PUC T";
    begin
        T.Get(1);
        T.CalcFields(B);
        exit(T.D + ';' + Format(T.B.HasValue()));
    end;
}

page 97926 "LT PUC Document"
{
    PageType = Document;
    SourceTable = "LT PUC T";
    ModifyAllowed = false;
    layout { area(Content) { field(V; RowVar) { } field(N; Rec."No") { Editable = false; } field(D; Rec.D) { } } }
    var Menu: Integer; RowVar: Integer;
}

codeunit 96964 "LT PUC Document Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        CloseKind: Text; ChangeKind: Text;

    [Test]
    procedure Document_E_OK_V_E()
    begin
        Init(false, 'OK', 'V');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure Document_E_OK_V_V()
    begin
        Init(true, 'OK', 'V');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure Document_E_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure Document_E_OK_F_V()
    begin
        Init(true, 'OK', 'F');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure Document_E_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure Document_E_Close_V_E()
    begin
        Init(false, 'Close', 'V');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure Document_E_Close_V_V()
    begin
        Init(true, 'Close', 'V');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure Document_E_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure Document_E_Close_F_V()
    begin
        Init(true, 'Close', 'F');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure Document_E_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror OpenEdit();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    procedure Document_E_None_V_E()
    begin
        Init(false, 'None', 'V');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure Document_E_None_V_V()
    begin
        Init(true, 'None', 'V');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure Document_E_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure Document_E_None_F_V()
    begin
        Init(true, 'None', 'F');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure Document_E_None_W_E()
    begin
        Init(false, 'None', 'W');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Document_L_OK_V_E()
    begin
        Init(false, 'OK', 'V');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Document_L_OK_V_V()
    begin
        Init(true, 'OK', 'V');
        Assert.AreEqual('LookupOK;a;Yes', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Document_L_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Document_L_OK_F_V()
    begin
        Init(true, 'OK', 'F');
        Assert.AreEqual('LookupOK;a;Yes', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Document_L_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Document_L_Cancel_V_E()
    begin
        Init(false, 'Cancel', 'V');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Document_L_Cancel_V_V()
    begin
        Init(true, 'Cancel', 'V');
        Assert.AreEqual('LookupCancel;a;Yes', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Document_L_Cancel_F_E()
    begin
        Init(false, 'Cancel', 'F');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Document_L_Cancel_F_V()
    begin
        Init(true, 'Cancel', 'F');
        Assert.AreEqual('LookupCancel;a;Yes', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Document_L_Cancel_W_E()
    begin
        Init(false, 'Cancel', 'W');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Document_L_Close_V_E()
    begin
        Init(false, 'Close', 'V');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Document"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Document_L_Close_V_V()
    begin
        Init(true, 'Close', 'V');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Document"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Document_L_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Document"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Document_L_Close_F_V()
    begin
        Init(true, 'Close', 'F');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Document"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Document_L_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror Modal(true);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Document_L_None_V_E()
    begin
        Init(false, 'None', 'V');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Document_L_None_V_V()
    begin
        Init(true, 'None', 'V');
        Assert.AreEqual('LookupCancel;a;Yes', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Document_L_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Document_L_None_F_V()
    begin
        Init(true, 'None', 'F');
        Assert.AreEqual('LookupCancel;a;Yes', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Document_L_None_W_E()
    begin
        Init(false, 'None', 'W');
        asserterror Modal(true);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Document_P_OK_V_E()
    begin
        Init(false, 'OK', 'V');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Document_P_OK_V_V()
    begin
        Init(true, 'OK', 'V');
        Assert.AreEqual('OK;a;Yes', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Document_P_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Document_P_OK_F_V()
    begin
        Init(true, 'OK', 'F');
        Assert.AreEqual('OK;a;Yes', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Document_P_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Document_P_Close_V_E()
    begin
        Init(false, 'Close', 'V');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Document"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Document_P_Close_V_V()
    begin
        Init(true, 'Close', 'V');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Document"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Document_P_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Document"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Document_P_Close_F_V()
    begin
        Init(true, 'Close', 'F');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Document"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Document_P_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror Modal(false);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Document_P_None_V_E()
    begin
        Init(false, 'None', 'V');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Document_P_None_V_V()
    begin
        Init(true, 'None', 'V');
        Assert.AreEqual('OK;a;Yes', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Document_P_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Document_P_None_F_V()
    begin
        Init(true, 'None', 'F');
        Assert.AreEqual('OK;a;Yes', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Document_P_None_W_E()
    begin
        Init(false, 'None', 'W');
        asserterror Modal(false);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    local procedure OpenEdit(): Text
    var Host: TestPage "LT PUC Document";
    begin
        Host.OpenEdit();
        Step(Host);
        exit('ran');
    end;

    local procedure Modal(Lookup: Boolean): Text
    var P: Page "LT PUC Document";
    begin
        P.LookupMode(Lookup);
        exit(Format(P.RunModal()));
    end;

    [ModalPageHandler]
    procedure Hdl(var Host: TestPage "LT PUC Document")
    begin
        Step(Host);
    end;

    local procedure Step(var Host: TestPage "LT PUC Document")
    begin
        case ChangeKind of
            'V':
                Host.V.SetValue(1);
            'F':
                Host.D.SetValue('a');
            'W':
                Host.D.SetValue('b');
        end;
        case CloseKind of
            'OK':
                Host.OK().Invoke();
            'Cancel':
                Host.Cancel().Invoke();
            'Close':
                Host.Close();
        end;
    end;

    local procedure Init(WithValue: Boolean; NewCloseKind: Text; NewChangeKind: Text)
    var T: Record "LT PUC T"; O: OutStream;
    begin
        CloseKind := NewCloseKind;
        ChangeKind := NewChangeKind;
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
    var T: Record "LT PUC T";
    begin
        T.Get(1);
        T.CalcFields(B);
        exit(T.D + ';' + Format(T.B.HasValue()));
    end;
}

page 97927 "LT PUC ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT PUC T";
    ModifyAllowed = false;
    layout { area(Content) { field(V; RowVar) { } field(N; Rec."No") { Editable = false; } field(D; Rec.D) { } } }
    var Menu: Integer; RowVar: Integer;
}

codeunit 96965 "LT PUC ListPlus Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        CloseKind: Text; ChangeKind: Text;

    [Test]
    procedure ListPlus_E_OK_V_E()
    begin
        Init(false, 'OK', 'V');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure ListPlus_E_OK_V_V()
    begin
        Init(true, 'OK', 'V');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure ListPlus_E_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure ListPlus_E_OK_F_V()
    begin
        Init(true, 'OK', 'F');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure ListPlus_E_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure ListPlus_E_Close_V_E()
    begin
        Init(false, 'Close', 'V');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure ListPlus_E_Close_V_V()
    begin
        Init(true, 'Close', 'V');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure ListPlus_E_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure ListPlus_E_Close_F_V()
    begin
        Init(true, 'Close', 'F');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure ListPlus_E_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror OpenEdit();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    procedure ListPlus_E_None_V_E()
    begin
        Init(false, 'None', 'V');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure ListPlus_E_None_V_V()
    begin
        Init(true, 'None', 'V');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure ListPlus_E_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure ListPlus_E_None_F_V()
    begin
        Init(true, 'None', 'F');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure ListPlus_E_None_W_E()
    begin
        Init(false, 'None', 'W');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_L_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_L_OK_F_V()
    begin
        Init(true, 'OK', 'F');
        Assert.AreEqual('LookupOK;a;Yes', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_L_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_L_Cancel_F_E()
    begin
        Init(false, 'Cancel', 'F');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_L_Cancel_F_V()
    begin
        Init(true, 'Cancel', 'F');
        Assert.AreEqual('LookupCancel;a;Yes', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_L_Cancel_W_E()
    begin
        Init(false, 'Cancel', 'W');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_L_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC ListPlus"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_L_Close_F_V()
    begin
        Init(true, 'Close', 'F');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC ListPlus"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_L_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror Modal(true);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_L_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_L_None_F_V()
    begin
        Init(true, 'None', 'F');
        Assert.AreEqual('LookupCancel;a;Yes', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_L_None_W_E()
    begin
        Init(false, 'None', 'W');
        asserterror Modal(true);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_P_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_P_OK_F_V()
    begin
        Init(true, 'OK', 'F');
        Assert.AreEqual('OK;a;Yes', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_P_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_P_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC ListPlus"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_P_Close_F_V()
    begin
        Init(true, 'Close', 'F');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC ListPlus"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_P_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror Modal(false);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_P_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_P_None_F_V()
    begin
        Init(true, 'None', 'F');
        Assert.AreEqual('OK;a;Yes', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_P_None_W_E()
    begin
        Init(false, 'None', 'W');
        asserterror Modal(false);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    local procedure OpenEdit(): Text
    var Host: TestPage "LT PUC ListPlus";
    begin
        Host.OpenEdit();
        Step(Host);
        exit('ran');
    end;

    local procedure Modal(Lookup: Boolean): Text
    var P: Page "LT PUC ListPlus";
    begin
        P.LookupMode(Lookup);
        exit(Format(P.RunModal()));
    end;

    [ModalPageHandler]
    procedure Hdl(var Host: TestPage "LT PUC ListPlus")
    begin
        Step(Host);
    end;

    local procedure Step(var Host: TestPage "LT PUC ListPlus")
    begin
        case ChangeKind of
            'V':
                Host.V.SetValue(1);
            'F':
                Host.D.SetValue('a');
            'W':
                Host.D.SetValue('b');
        end;
        case CloseKind of
            'OK':
                Host.OK().Invoke();
            'Cancel':
                Host.Cancel().Invoke();
            'Close':
                Host.Close();
        end;
    end;

    local procedure Init(WithValue: Boolean; NewCloseKind: Text; NewChangeKind: Text)
    var T: Record "LT PUC T"; O: OutStream;
    begin
        CloseKind := NewCloseKind;
        ChangeKind := NewChangeKind;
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
    var T: Record "LT PUC T";
    begin
        T.Get(1);
        T.CalcFields(B);
        exit(T.D + ';' + Format(T.B.HasValue()));
    end;
}

page 97928 "LT PUC List"
{
    PageType = List;
    SourceTable = "LT PUC T";
    ModifyAllowed = false;
    layout { area(Content) { field(M; Menu) { } repeater(R) { field(N; Rec."No") { Editable = false; } field(D; Rec.D) { } field(V; RowVar) { } } } }
    var Menu: Integer; RowVar: Integer;
}

codeunit 96966 "LT PUC List Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        CloseKind: Text; ChangeKind: Text;

    [Test]
    procedure List_E_OK_V_E()
    begin
        Init(false, 'OK', 'V');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure List_E_OK_V_V()
    begin
        Init(true, 'OK', 'V');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure List_E_OK_O_E()
    begin
        Init(false, 'OK', 'O');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure List_E_OK_O_V()
    begin
        Init(true, 'OK', 'O');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure List_E_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure List_E_OK_F_V()
    begin
        Init(true, 'OK', 'F');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure List_E_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure List_E_Close_V_E()
    begin
        Init(false, 'Close', 'V');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure List_E_Close_V_V()
    begin
        Init(true, 'Close', 'V');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure List_E_Close_O_E()
    begin
        Init(false, 'Close', 'O');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure List_E_Close_O_V()
    begin
        Init(true, 'Close', 'O');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure List_E_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure List_E_Close_F_V()
    begin
        Init(true, 'Close', 'F');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure List_E_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror OpenEdit();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    procedure List_E_None_V_E()
    begin
        Init(false, 'None', 'V');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure List_E_None_V_V()
    begin
        Init(true, 'None', 'V');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure List_E_None_O_E()
    begin
        Init(false, 'None', 'O');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure List_E_None_O_V()
    begin
        Init(true, 'None', 'O');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure List_E_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure List_E_None_F_V()
    begin
        Init(true, 'None', 'F');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure List_E_None_W_E()
    begin
        Init(false, 'None', 'W');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_L_OK_V_E()
    begin
        Init(false, 'OK', 'V');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_L_OK_V_V()
    begin
        Init(true, 'OK', 'V');
        Assert.AreEqual('LookupOK;a;Yes', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_L_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_L_OK_F_V()
    begin
        Init(true, 'OK', 'F');
        Assert.AreEqual('LookupOK;a;Yes', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_L_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_L_Cancel_V_E()
    begin
        Init(false, 'Cancel', 'V');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_L_Cancel_V_V()
    begin
        Init(true, 'Cancel', 'V');
        Assert.AreEqual('LookupCancel;a;Yes', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_L_Cancel_F_E()
    begin
        Init(false, 'Cancel', 'F');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_L_Cancel_F_V()
    begin
        Init(true, 'Cancel', 'F');
        Assert.AreEqual('LookupCancel;a;Yes', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_L_Cancel_W_E()
    begin
        Init(false, 'Cancel', 'W');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_L_Close_V_E()
    begin
        Init(false, 'Close', 'V');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC List"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_L_Close_V_V()
    begin
        Init(true, 'Close', 'V');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC List"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_L_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC List"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_L_Close_F_V()
    begin
        Init(true, 'Close', 'F');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC List"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_L_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror Modal(true);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_L_None_V_E()
    begin
        Init(false, 'None', 'V');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_L_None_V_V()
    begin
        Init(true, 'None', 'V');
        Assert.AreEqual('LookupCancel;a;Yes', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_L_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_L_None_F_V()
    begin
        Init(true, 'None', 'F');
        Assert.AreEqual('LookupCancel;a;Yes', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_L_None_W_E()
    begin
        Init(false, 'None', 'W');
        asserterror Modal(true);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_P_OK_V_E()
    begin
        Init(false, 'OK', 'V');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_P_OK_V_V()
    begin
        Init(true, 'OK', 'V');
        Assert.AreEqual('OK;a;Yes', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_P_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_P_OK_F_V()
    begin
        Init(true, 'OK', 'F');
        Assert.AreEqual('OK;a;Yes', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_P_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_P_Close_V_E()
    begin
        Init(false, 'Close', 'V');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC List"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_P_Close_V_V()
    begin
        Init(true, 'Close', 'V');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC List"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_P_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC List"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_P_Close_F_V()
    begin
        Init(true, 'Close', 'F');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC List"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_P_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror Modal(false);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_P_None_V_E()
    begin
        Init(false, 'None', 'V');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_P_None_V_V()
    begin
        Init(true, 'None', 'V');
        Assert.AreEqual('OK;a;Yes', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_P_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_P_None_F_V()
    begin
        Init(true, 'None', 'F');
        Assert.AreEqual('OK;a;Yes', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_P_None_W_E()
    begin
        Init(false, 'None', 'W');
        asserterror Modal(false);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    local procedure OpenEdit(): Text
    var Host: TestPage "LT PUC List";
    begin
        Host.OpenEdit();
        Step(Host);
        exit('ran');
    end;

    local procedure Modal(Lookup: Boolean): Text
    var P: Page "LT PUC List";
    begin
        P.LookupMode(Lookup);
        exit(Format(P.RunModal()));
    end;

    [ModalPageHandler]
    procedure Hdl(var Host: TestPage "LT PUC List")
    begin
        Step(Host);
    end;

    local procedure Step(var Host: TestPage "LT PUC List")
    begin
        case ChangeKind of
            'V':
                Host.V.SetValue(1);
            'O':
                Host.M.SetValue(1);
            'F':
                Host.D.SetValue('a');
            'W':
                Host.D.SetValue('b');
        end;
        case CloseKind of
            'OK':
                Host.OK().Invoke();
            'Cancel':
                Host.Cancel().Invoke();
            'Close':
                Host.Close();
        end;
    end;

    local procedure Init(WithValue: Boolean; NewCloseKind: Text; NewChangeKind: Text)
    var T: Record "LT PUC T"; O: OutStream;
    begin
        CloseKind := NewCloseKind;
        ChangeKind := NewChangeKind;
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
    var T: Record "LT PUC T";
    begin
        T.Get(1);
        T.CalcFields(B);
        exit(T.D + ';' + Format(T.B.HasValue()));
    end;
}

page 97929 "LT PUC Worksheet"
{
    PageType = Worksheet;
    SourceTable = "LT PUC T";
    ModifyAllowed = false;
    layout { area(Content) { field(M; Menu) { } repeater(R) { field(N; Rec."No") { Editable = false; } field(D; Rec.D) { } field(V; RowVar) { } } } }
    var Menu: Integer; RowVar: Integer;
}

codeunit 96967 "LT PUC Worksheet Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        CloseKind: Text; ChangeKind: Text;

    [Test]
    procedure Worksheet_E_OK_V_E()
    begin
        Init(false, 'OK', 'V');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure Worksheet_E_OK_V_V()
    begin
        Init(true, 'OK', 'V');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure Worksheet_E_OK_O_E()
    begin
        Init(false, 'OK', 'O');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure Worksheet_E_OK_O_V()
    begin
        Init(true, 'OK', 'O');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure Worksheet_E_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure Worksheet_E_OK_F_V()
    begin
        Init(true, 'OK', 'F');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure Worksheet_E_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure Worksheet_E_Close_V_E()
    begin
        Init(false, 'Close', 'V');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure Worksheet_E_Close_V_V()
    begin
        Init(true, 'Close', 'V');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure Worksheet_E_Close_O_E()
    begin
        Init(false, 'Close', 'O');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure Worksheet_E_Close_O_V()
    begin
        Init(true, 'Close', 'O');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure Worksheet_E_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure Worksheet_E_Close_F_V()
    begin
        Init(true, 'Close', 'F');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure Worksheet_E_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror OpenEdit();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    procedure Worksheet_E_None_V_E()
    begin
        Init(false, 'None', 'V');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure Worksheet_E_None_V_V()
    begin
        Init(true, 'None', 'V');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure Worksheet_E_None_O_E()
    begin
        Init(false, 'None', 'O');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure Worksheet_E_None_O_V()
    begin
        Init(true, 'None', 'O');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure Worksheet_E_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure Worksheet_E_None_F_V()
    begin
        Init(true, 'None', 'F');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure Worksheet_E_None_W_E()
    begin
        Init(false, 'None', 'W');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_L_OK_V_E()
    begin
        Init(false, 'OK', 'V');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_L_OK_V_V()
    begin
        Init(true, 'OK', 'V');
        Assert.AreEqual('LookupOK;a;Yes', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_L_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_L_OK_F_V()
    begin
        Init(true, 'OK', 'F');
        Assert.AreEqual('LookupOK;a;Yes', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_L_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_L_Cancel_V_E()
    begin
        Init(false, 'Cancel', 'V');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_L_Cancel_V_V()
    begin
        Init(true, 'Cancel', 'V');
        Assert.AreEqual('LookupCancel;a;Yes', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_L_Cancel_F_E()
    begin
        Init(false, 'Cancel', 'F');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_L_Cancel_F_V()
    begin
        Init(true, 'Cancel', 'F');
        Assert.AreEqual('LookupCancel;a;Yes', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_L_Cancel_W_E()
    begin
        Init(false, 'Cancel', 'W');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_L_Close_V_E()
    begin
        Init(false, 'Close', 'V');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Worksheet"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_L_Close_V_V()
    begin
        Init(true, 'Close', 'V');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Worksheet"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_L_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Worksheet"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_L_Close_F_V()
    begin
        Init(true, 'Close', 'F');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Worksheet"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_L_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror Modal(true);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_L_None_V_E()
    begin
        Init(false, 'None', 'V');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_L_None_V_V()
    begin
        Init(true, 'None', 'V');
        Assert.AreEqual('LookupCancel;a;Yes', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_L_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_L_None_F_V()
    begin
        Init(true, 'None', 'F');
        Assert.AreEqual('LookupCancel;a;Yes', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_L_None_W_E()
    begin
        Init(false, 'None', 'W');
        asserterror Modal(true);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_P_OK_V_E()
    begin
        Init(false, 'OK', 'V');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_P_OK_V_V()
    begin
        Init(true, 'OK', 'V');
        Assert.AreEqual('OK;a;Yes', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_P_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_P_OK_F_V()
    begin
        Init(true, 'OK', 'F');
        Assert.AreEqual('OK;a;Yes', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_P_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_P_Close_V_E()
    begin
        Init(false, 'Close', 'V');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Worksheet"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_P_Close_V_V()
    begin
        Init(true, 'Close', 'V');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Worksheet"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_P_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Worksheet"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_P_Close_F_V()
    begin
        Init(true, 'Close', 'F');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Worksheet"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_P_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror Modal(false);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_P_None_V_E()
    begin
        Init(false, 'None', 'V');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_P_None_V_V()
    begin
        Init(true, 'None', 'V');
        Assert.AreEqual('OK;a;Yes', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_P_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_P_None_F_V()
    begin
        Init(true, 'None', 'F');
        Assert.AreEqual('OK;a;Yes', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_P_None_W_E()
    begin
        Init(false, 'None', 'W');
        asserterror Modal(false);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    local procedure OpenEdit(): Text
    var Host: TestPage "LT PUC Worksheet";
    begin
        Host.OpenEdit();
        Step(Host);
        exit('ran');
    end;

    local procedure Modal(Lookup: Boolean): Text
    var P: Page "LT PUC Worksheet";
    begin
        P.LookupMode(Lookup);
        exit(Format(P.RunModal()));
    end;

    [ModalPageHandler]
    procedure Hdl(var Host: TestPage "LT PUC Worksheet")
    begin
        Step(Host);
    end;

    local procedure Step(var Host: TestPage "LT PUC Worksheet")
    begin
        case ChangeKind of
            'V':
                Host.V.SetValue(1);
            'O':
                Host.M.SetValue(1);
            'F':
                Host.D.SetValue('a');
            'W':
                Host.D.SetValue('b');
        end;
        case CloseKind of
            'OK':
                Host.OK().Invoke();
            'Cancel':
                Host.Cancel().Invoke();
            'Close':
                Host.Close();
        end;
    end;

    local procedure Init(WithValue: Boolean; NewCloseKind: Text; NewChangeKind: Text)
    var T: Record "LT PUC T"; O: OutStream;
    begin
        CloseKind := NewCloseKind;
        ChangeKind := NewChangeKind;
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
    var T: Record "LT PUC T";
    begin
        T.Get(1);
        T.CalcFields(B);
        exit(T.D + ';' + Format(T.B.HasValue()));
    end;
}

page 97930 "LT PUC Sub"
{
    PageType = ListPart;
    SourceTable = "LT PUC T";
    ModifyAllowed = false;
    layout { area(Content) { field(M; Menu) { } repeater(R) { field(N; Rec."No") { Editable = false; } field(D; Rec.D) { } field(V; RowVar) { } } } }
    var Menu: Integer; RowVar: Integer;
}

page 97931 "LT PUC Card Host"
{
    PageType = Card;
    SourceTable = "LT PUC T";

    layout { area(Content) { field(N; Rec."No") { Editable = false; } part(Sub; "LT PUC Sub") { } } }
    var Menu: Integer; RowVar: Integer;
}

codeunit 96968 "LT PUC PartCard Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        CloseKind: Text; ChangeKind: Text;

    [Test]
    procedure PartCard_E_OK_V_E()
    begin
        Init(false, 'OK', 'V');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartCard_E_OK_V_V()
    begin
        Init(true, 'OK', 'V');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartCard_E_OK_O_E()
    begin
        Init(false, 'OK', 'O');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartCard_E_OK_O_V()
    begin
        Init(true, 'OK', 'O');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartCard_E_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartCard_E_OK_F_V()
    begin
        Init(true, 'OK', 'F');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartCard_E_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartCard_E_Close_V_E()
    begin
        Init(false, 'Close', 'V');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartCard_E_Close_V_V()
    begin
        Init(true, 'Close', 'V');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartCard_E_Close_O_E()
    begin
        Init(false, 'Close', 'O');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartCard_E_Close_O_V()
    begin
        Init(true, 'Close', 'O');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartCard_E_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartCard_E_Close_F_V()
    begin
        Init(true, 'Close', 'F');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartCard_E_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror OpenEdit();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    procedure PartCard_E_None_V_E()
    begin
        Init(false, 'None', 'V');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartCard_E_None_V_V()
    begin
        Init(true, 'None', 'V');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartCard_E_None_O_E()
    begin
        Init(false, 'None', 'O');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartCard_E_None_O_V()
    begin
        Init(true, 'None', 'O');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartCard_E_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartCard_E_None_F_V()
    begin
        Init(true, 'None', 'F');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartCard_E_None_W_E()
    begin
        Init(false, 'None', 'W');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_L_OK_V_E()
    begin
        Init(false, 'OK', 'V');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_L_OK_V_V()
    begin
        Init(true, 'OK', 'V');
        Assert.AreEqual('LookupOK;a;Yes', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_L_OK_O_E()
    begin
        Init(false, 'OK', 'O');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_L_OK_O_V()
    begin
        Init(true, 'OK', 'O');
        Assert.AreEqual('LookupOK;a;Yes', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_L_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_L_OK_F_V()
    begin
        Init(true, 'OK', 'F');
        Assert.AreEqual('LookupOK;a;Yes', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_L_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_L_Cancel_V_E()
    begin
        Init(false, 'Cancel', 'V');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_L_Cancel_V_V()
    begin
        Init(true, 'Cancel', 'V');
        Assert.AreEqual('LookupCancel;a;Yes', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_L_Cancel_O_E()
    begin
        Init(false, 'Cancel', 'O');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_L_Cancel_O_V()
    begin
        Init(true, 'Cancel', 'O');
        Assert.AreEqual('LookupCancel;a;Yes', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_L_Cancel_F_E()
    begin
        Init(false, 'Cancel', 'F');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_L_Cancel_F_V()
    begin
        Init(true, 'Cancel', 'F');
        Assert.AreEqual('LookupCancel;a;Yes', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_L_Cancel_W_E()
    begin
        Init(false, 'Cancel', 'W');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_L_Close_V_E()
    begin
        Init(false, 'Close', 'V');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Card Host"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_L_Close_V_V()
    begin
        Init(true, 'Close', 'V');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Card Host"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_L_Close_O_E()
    begin
        Init(false, 'Close', 'O');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Card Host"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_L_Close_O_V()
    begin
        Init(true, 'Close', 'O');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Card Host"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_L_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Card Host"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_L_Close_F_V()
    begin
        Init(true, 'Close', 'F');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Card Host"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_L_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror Modal(true);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_L_None_V_E()
    begin
        Init(false, 'None', 'V');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_L_None_V_V()
    begin
        Init(true, 'None', 'V');
        Assert.AreEqual('LookupCancel;a;Yes', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_L_None_O_E()
    begin
        Init(false, 'None', 'O');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_L_None_O_V()
    begin
        Init(true, 'None', 'O');
        Assert.AreEqual('LookupCancel;a;Yes', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_L_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_L_None_F_V()
    begin
        Init(true, 'None', 'F');
        Assert.AreEqual('LookupCancel;a;Yes', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_L_None_W_E()
    begin
        Init(false, 'None', 'W');
        asserterror Modal(true);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_P_OK_V_E()
    begin
        Init(false, 'OK', 'V');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_P_OK_V_V()
    begin
        Init(true, 'OK', 'V');
        Assert.AreEqual('OK;a;Yes', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_P_OK_O_E()
    begin
        Init(false, 'OK', 'O');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_P_OK_O_V()
    begin
        Init(true, 'OK', 'O');
        Assert.AreEqual('OK;a;Yes', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_P_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_P_OK_F_V()
    begin
        Init(true, 'OK', 'F');
        Assert.AreEqual('OK;a;Yes', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_P_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_P_Close_V_E()
    begin
        Init(false, 'Close', 'V');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Card Host"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_P_Close_V_V()
    begin
        Init(true, 'Close', 'V');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Card Host"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_P_Close_O_E()
    begin
        Init(false, 'Close', 'O');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Card Host"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_P_Close_O_V()
    begin
        Init(true, 'Close', 'O');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Card Host"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_P_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Card Host"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_P_Close_F_V()
    begin
        Init(true, 'Close', 'F');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Card Host"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_P_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror Modal(false);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_P_None_V_E()
    begin
        Init(false, 'None', 'V');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_P_None_V_V()
    begin
        Init(true, 'None', 'V');
        Assert.AreEqual('OK;a;Yes', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_P_None_O_E()
    begin
        Init(false, 'None', 'O');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_P_None_O_V()
    begin
        Init(true, 'None', 'O');
        Assert.AreEqual('OK;a;Yes', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_P_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_P_None_F_V()
    begin
        Init(true, 'None', 'F');
        Assert.AreEqual('OK;a;Yes', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_P_None_W_E()
    begin
        Init(false, 'None', 'W');
        asserterror Modal(false);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    local procedure OpenEdit(): Text
    var Host: TestPage "LT PUC Card Host";
    begin
        Host.OpenEdit();
        Step(Host);
        exit('ran');
    end;

    local procedure Modal(Lookup: Boolean): Text
    var P: Page "LT PUC Card Host";
    begin
        P.LookupMode(Lookup);
        exit(Format(P.RunModal()));
    end;

    [ModalPageHandler]
    procedure Hdl(var Host: TestPage "LT PUC Card Host")
    begin
        Step(Host);
    end;

    local procedure Step(var Host: TestPage "LT PUC Card Host")
    begin
        case ChangeKind of
            'V':
                Host.Sub.V.SetValue(1);
            'O':
                Host.Sub.M.SetValue(1);
            'F':
                Host.Sub.D.SetValue('a');
            'W':
                Host.Sub.D.SetValue('b');
        end;
        case CloseKind of
            'OK':
                Host.OK().Invoke();
            'Cancel':
                Host.Cancel().Invoke();
            'Close':
                Host.Close();
        end;
    end;

    local procedure Init(WithValue: Boolean; NewCloseKind: Text; NewChangeKind: Text)
    var T: Record "LT PUC T"; O: OutStream;
    begin
        CloseKind := NewCloseKind;
        ChangeKind := NewChangeKind;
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
    var T: Record "LT PUC T";
    begin
        T.Get(1);
        T.CalcFields(B);
        exit(T.D + ';' + Format(T.B.HasValue()));
    end;
}

page 97932 "LT PUC Document Host"
{
    PageType = Document;
    SourceTable = "LT PUC T";

    layout { area(Content) { field(N; Rec."No") { Editable = false; } part(Sub; "LT PUC Sub") { } } }
    var Menu: Integer; RowVar: Integer;
}

codeunit 96969 "LT PUC PartDocument Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        CloseKind: Text; ChangeKind: Text;

    [Test]
    procedure PartDocument_E_OK_V_E()
    begin
        Init(false, 'OK', 'V');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartDocument_E_OK_V_V()
    begin
        Init(true, 'OK', 'V');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartDocument_E_OK_O_E()
    begin
        Init(false, 'OK', 'O');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartDocument_E_OK_O_V()
    begin
        Init(true, 'OK', 'O');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartDocument_E_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartDocument_E_OK_F_V()
    begin
        Init(true, 'OK', 'F');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartDocument_E_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartDocument_E_Close_V_E()
    begin
        Init(false, 'Close', 'V');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartDocument_E_Close_V_V()
    begin
        Init(true, 'Close', 'V');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartDocument_E_Close_O_E()
    begin
        Init(false, 'Close', 'O');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartDocument_E_Close_O_V()
    begin
        Init(true, 'Close', 'O');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartDocument_E_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartDocument_E_Close_F_V()
    begin
        Init(true, 'Close', 'F');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartDocument_E_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror OpenEdit();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    procedure PartDocument_E_None_V_E()
    begin
        Init(false, 'None', 'V');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartDocument_E_None_V_V()
    begin
        Init(true, 'None', 'V');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartDocument_E_None_O_E()
    begin
        Init(false, 'None', 'O');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartDocument_E_None_O_V()
    begin
        Init(true, 'None', 'O');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartDocument_E_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartDocument_E_None_F_V()
    begin
        Init(true, 'None', 'F');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartDocument_E_None_W_E()
    begin
        Init(false, 'None', 'W');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_L_OK_V_E()
    begin
        Init(false, 'OK', 'V');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_L_OK_V_V()
    begin
        Init(true, 'OK', 'V');
        Assert.AreEqual('LookupOK;a;Yes', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_L_OK_O_E()
    begin
        Init(false, 'OK', 'O');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_L_OK_O_V()
    begin
        Init(true, 'OK', 'O');
        Assert.AreEqual('LookupOK;a;Yes', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_L_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_L_OK_F_V()
    begin
        Init(true, 'OK', 'F');
        Assert.AreEqual('LookupOK;a;Yes', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_L_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_L_Cancel_V_E()
    begin
        Init(false, 'Cancel', 'V');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_L_Cancel_V_V()
    begin
        Init(true, 'Cancel', 'V');
        Assert.AreEqual('LookupCancel;a;Yes', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_L_Cancel_O_E()
    begin
        Init(false, 'Cancel', 'O');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_L_Cancel_O_V()
    begin
        Init(true, 'Cancel', 'O');
        Assert.AreEqual('LookupCancel;a;Yes', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_L_Cancel_F_E()
    begin
        Init(false, 'Cancel', 'F');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_L_Cancel_F_V()
    begin
        Init(true, 'Cancel', 'F');
        Assert.AreEqual('LookupCancel;a;Yes', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_L_Cancel_W_E()
    begin
        Init(false, 'Cancel', 'W');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_L_Close_V_E()
    begin
        Init(false, 'Close', 'V');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Document Host"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_L_Close_V_V()
    begin
        Init(true, 'Close', 'V');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Document Host"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_L_Close_O_E()
    begin
        Init(false, 'Close', 'O');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Document Host"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_L_Close_O_V()
    begin
        Init(true, 'Close', 'O');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Document Host"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_L_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Document Host"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_L_Close_F_V()
    begin
        Init(true, 'Close', 'F');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Document Host"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_L_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror Modal(true);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_L_None_V_E()
    begin
        Init(false, 'None', 'V');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_L_None_V_V()
    begin
        Init(true, 'None', 'V');
        Assert.AreEqual('LookupCancel;a;Yes', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_L_None_O_E()
    begin
        Init(false, 'None', 'O');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_L_None_O_V()
    begin
        Init(true, 'None', 'O');
        Assert.AreEqual('LookupCancel;a;Yes', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_L_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_L_None_F_V()
    begin
        Init(true, 'None', 'F');
        Assert.AreEqual('LookupCancel;a;Yes', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_L_None_W_E()
    begin
        Init(false, 'None', 'W');
        asserterror Modal(true);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_P_OK_V_E()
    begin
        Init(false, 'OK', 'V');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_P_OK_V_V()
    begin
        Init(true, 'OK', 'V');
        Assert.AreEqual('OK;a;Yes', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_P_OK_O_E()
    begin
        Init(false, 'OK', 'O');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_P_OK_O_V()
    begin
        Init(true, 'OK', 'O');
        Assert.AreEqual('OK;a;Yes', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_P_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_P_OK_F_V()
    begin
        Init(true, 'OK', 'F');
        Assert.AreEqual('OK;a;Yes', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_P_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_P_Close_V_E()
    begin
        Init(false, 'Close', 'V');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Document Host"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_P_Close_V_V()
    begin
        Init(true, 'Close', 'V');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Document Host"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_P_Close_O_E()
    begin
        Init(false, 'Close', 'O');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Document Host"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_P_Close_O_V()
    begin
        Init(true, 'Close', 'O');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Document Host"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_P_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Document Host"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_P_Close_F_V()
    begin
        Init(true, 'Close', 'F');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Document Host"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_P_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror Modal(false);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_P_None_V_E()
    begin
        Init(false, 'None', 'V');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_P_None_V_V()
    begin
        Init(true, 'None', 'V');
        Assert.AreEqual('OK;a;Yes', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_P_None_O_E()
    begin
        Init(false, 'None', 'O');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_P_None_O_V()
    begin
        Init(true, 'None', 'O');
        Assert.AreEqual('OK;a;Yes', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_P_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_P_None_F_V()
    begin
        Init(true, 'None', 'F');
        Assert.AreEqual('OK;a;Yes', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_P_None_W_E()
    begin
        Init(false, 'None', 'W');
        asserterror Modal(false);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    local procedure OpenEdit(): Text
    var Host: TestPage "LT PUC Document Host";
    begin
        Host.OpenEdit();
        Step(Host);
        exit('ran');
    end;

    local procedure Modal(Lookup: Boolean): Text
    var P: Page "LT PUC Document Host";
    begin
        P.LookupMode(Lookup);
        exit(Format(P.RunModal()));
    end;

    [ModalPageHandler]
    procedure Hdl(var Host: TestPage "LT PUC Document Host")
    begin
        Step(Host);
    end;

    local procedure Step(var Host: TestPage "LT PUC Document Host")
    begin
        case ChangeKind of
            'V':
                Host.Sub.V.SetValue(1);
            'O':
                Host.Sub.M.SetValue(1);
            'F':
                Host.Sub.D.SetValue('a');
            'W':
                Host.Sub.D.SetValue('b');
        end;
        case CloseKind of
            'OK':
                Host.OK().Invoke();
            'Cancel':
                Host.Cancel().Invoke();
            'Close':
                Host.Close();
        end;
    end;

    local procedure Init(WithValue: Boolean; NewCloseKind: Text; NewChangeKind: Text)
    var T: Record "LT PUC T"; O: OutStream;
    begin
        CloseKind := NewCloseKind;
        ChangeKind := NewChangeKind;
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
    var T: Record "LT PUC T";
    begin
        T.Get(1);
        T.CalcFields(B);
        exit(T.D + ';' + Format(T.B.HasValue()));
    end;
}

page 97933 "LT PUC ListPlus Host"
{
    PageType = ListPlus;
    SourceTable = "LT PUC T";

    layout { area(Content) { field(N; Rec."No") { Editable = false; } part(Sub; "LT PUC Sub") { } } }
    var Menu: Integer; RowVar: Integer;
}

codeunit 96970 "LT PUC PartListPlus Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        CloseKind: Text; ChangeKind: Text;

    [Test]
    procedure PartListPlus_E_OK_V_E()
    begin
        Init(false, 'OK', 'V');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartListPlus_E_OK_V_V()
    begin
        Init(true, 'OK', 'V');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartListPlus_E_OK_O_E()
    begin
        Init(false, 'OK', 'O');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartListPlus_E_OK_O_V()
    begin
        Init(true, 'OK', 'O');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartListPlus_E_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartListPlus_E_OK_F_V()
    begin
        Init(true, 'OK', 'F');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartListPlus_E_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartListPlus_E_Close_V_E()
    begin
        Init(false, 'Close', 'V');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartListPlus_E_Close_V_V()
    begin
        Init(true, 'Close', 'V');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartListPlus_E_Close_O_E()
    begin
        Init(false, 'Close', 'O');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartListPlus_E_Close_O_V()
    begin
        Init(true, 'Close', 'O');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartListPlus_E_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartListPlus_E_Close_F_V()
    begin
        Init(true, 'Close', 'F');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartListPlus_E_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror OpenEdit();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    procedure PartListPlus_E_None_V_E()
    begin
        Init(false, 'None', 'V');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartListPlus_E_None_V_V()
    begin
        Init(true, 'None', 'V');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartListPlus_E_None_O_E()
    begin
        Init(false, 'None', 'O');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartListPlus_E_None_O_V()
    begin
        Init(true, 'None', 'O');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartListPlus_E_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartListPlus_E_None_F_V()
    begin
        Init(true, 'None', 'F');
        Assert.AreEqual('ran;a;Yes', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartListPlus_E_None_W_E()
    begin
        Init(false, 'None', 'W');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartListPlus_L_OK_V_E()
    begin
        Init(false, 'OK', 'V');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartListPlus_L_OK_V_V()
    begin
        Init(true, 'OK', 'V');
        Assert.AreEqual('LookupOK;a;Yes', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartListPlus_L_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartListPlus_L_OK_F_V()
    begin
        Init(true, 'OK', 'F');
        Assert.AreEqual('LookupOK;a;Yes', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartListPlus_L_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartListPlus_L_Cancel_V_E()
    begin
        Init(false, 'Cancel', 'V');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartListPlus_L_Cancel_V_V()
    begin
        Init(true, 'Cancel', 'V');
        Assert.AreEqual('LookupCancel;a;Yes', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartListPlus_L_Cancel_F_E()
    begin
        Init(false, 'Cancel', 'F');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartListPlus_L_Cancel_F_V()
    begin
        Init(true, 'Cancel', 'F');
        Assert.AreEqual('LookupCancel;a;Yes', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartListPlus_L_Cancel_W_E()
    begin
        Init(false, 'Cancel', 'W');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartListPlus_L_Close_V_E()
    begin
        Init(false, 'Close', 'V');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC ListPlus Host"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartListPlus_L_Close_V_V()
    begin
        Init(true, 'Close', 'V');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC ListPlus Host"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartListPlus_L_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC ListPlus Host"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartListPlus_L_Close_F_V()
    begin
        Init(true, 'Close', 'F');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC ListPlus Host"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartListPlus_L_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror Modal(true);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartListPlus_L_None_V_E()
    begin
        Init(false, 'None', 'V');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartListPlus_L_None_V_V()
    begin
        Init(true, 'None', 'V');
        Assert.AreEqual('LookupCancel;a;Yes', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartListPlus_L_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartListPlus_L_None_F_V()
    begin
        Init(true, 'None', 'F');
        Assert.AreEqual('LookupCancel;a;Yes', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartListPlus_L_None_W_E()
    begin
        Init(false, 'None', 'W');
        asserterror Modal(true);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartListPlus_P_OK_V_E()
    begin
        Init(false, 'OK', 'V');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartListPlus_P_OK_V_V()
    begin
        Init(true, 'OK', 'V');
        Assert.AreEqual('OK;a;Yes', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartListPlus_P_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartListPlus_P_OK_F_V()
    begin
        Init(true, 'OK', 'F');
        Assert.AreEqual('OK;a;Yes', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartListPlus_P_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartListPlus_P_Close_V_E()
    begin
        Init(false, 'Close', 'V');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC ListPlus Host"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartListPlus_P_Close_V_V()
    begin
        Init(true, 'Close', 'V');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC ListPlus Host"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartListPlus_P_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC ListPlus Host"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartListPlus_P_Close_F_V()
    begin
        Init(true, 'Close', 'F');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC ListPlus Host"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartListPlus_P_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror Modal(false);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartListPlus_P_None_V_E()
    begin
        Init(false, 'None', 'V');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartListPlus_P_None_V_V()
    begin
        Init(true, 'None', 'V');
        Assert.AreEqual('OK;a;Yes', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartListPlus_P_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartListPlus_P_None_F_V()
    begin
        Init(true, 'None', 'F');
        Assert.AreEqual('OK;a;Yes', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartListPlus_P_None_W_E()
    begin
        Init(false, 'None', 'W');
        asserterror Modal(false);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    local procedure OpenEdit(): Text
    var Host: TestPage "LT PUC ListPlus Host";
    begin
        Host.OpenEdit();
        Step(Host);
        exit('ran');
    end;

    local procedure Modal(Lookup: Boolean): Text
    var P: Page "LT PUC ListPlus Host";
    begin
        P.LookupMode(Lookup);
        exit(Format(P.RunModal()));
    end;

    [ModalPageHandler]
    procedure Hdl(var Host: TestPage "LT PUC ListPlus Host")
    begin
        Step(Host);
    end;

    local procedure Step(var Host: TestPage "LT PUC ListPlus Host")
    begin
        case ChangeKind of
            'V':
                Host.Sub.V.SetValue(1);
            'O':
                Host.Sub.M.SetValue(1);
            'F':
                Host.Sub.D.SetValue('a');
            'W':
                Host.Sub.D.SetValue('b');
        end;
        case CloseKind of
            'OK':
                Host.OK().Invoke();
            'Cancel':
                Host.Cancel().Invoke();
            'Close':
                Host.Close();
        end;
    end;

    local procedure Init(WithValue: Boolean; NewCloseKind: Text; NewChangeKind: Text)
    var T: Record "LT PUC T"; O: OutStream;
    begin
        CloseKind := NewCloseKind;
        ChangeKind := NewChangeKind;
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
    var T: Record "LT PUC T";
    begin
        T.Get(1);
        T.CalcFields(B);
        exit(T.D + ';' + Format(T.B.HasValue()));
    end;
}

codeunit 96971 "LT PUC Card 2 Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        CloseKind: Text; ChangeKind: Text;

    [Test]
    procedure Card_E_OK_R_E()
    begin
        Init(false, 'OK', 'R');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure Card_E_Close_R_E()
    begin
        Init(false, 'Close', 'R');
        asserterror OpenEdit();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    procedure Card_E_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure Card_E_None_R_E()
    begin
        Init(false, 'None', 'R');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_L_OK_R_E()
    begin
        Init(false, 'OK', 'R');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_L_Cancel_R_E()
    begin
        Init(false, 'Cancel', 'R');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_L_Close_R_E()
    begin
        Init(false, 'Close', 'R');
        asserterror Modal(true);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_L_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Card"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_L_None_R_E()
    begin
        Init(false, 'None', 'R');
        asserterror Modal(true);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_P_OK_R_E()
    begin
        Init(false, 'OK', 'R');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_P_Close_R_E()
    begin
        Init(false, 'Close', 'R');
        asserterror Modal(false);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_P_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Card"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_P_None_R_E()
    begin
        Init(false, 'None', 'R');
        asserterror Modal(false);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_S_OK_V_E()
    begin
        Init(false, 'OK', 'V');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_S_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_S_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_S_OK_N_E()
    begin
        Init(false, 'OK', 'N');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_S_Cancel_V_E()
    begin
        Init(false, 'Cancel', 'V');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_S_Cancel_F_E()
    begin
        Init(false, 'Cancel', 'F');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_S_Cancel_W_E()
    begin
        Init(false, 'Cancel', 'W');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_S_Cancel_N_E()
    begin
        Init(false, 'Cancel', 'N');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_S_Close_V_E()
    begin
        Init(false, 'Close', 'V');
        asserterror Static();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Card"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_S_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        asserterror Static();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Card"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_S_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror Static();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_S_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        asserterror Static();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Card"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_S_None_V_E()
    begin
        Init(false, 'None', 'V');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_S_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_S_None_W_E()
    begin
        Init(false, 'None', 'W');
        asserterror Static();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Card_S_None_N_E()
    begin
        Init(false, 'None', 'N');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    local procedure OpenEdit(): Text
    var Host: TestPage "LT PUC Card";
    begin
        Host.OpenEdit();
        Step(Host);
        exit('ran');
    end;

    local procedure Modal(Lookup: Boolean): Text
    var P: Page "LT PUC Card";
    begin
        P.LookupMode(Lookup);
        exit(Format(P.RunModal()));
    end;

    local procedure Static(): Text
    begin
        exit(Format(Page.RunModal(Page::"LT PUC Card")));
    end;

    [ModalPageHandler]
    procedure Hdl(var Host: TestPage "LT PUC Card")
    begin
        Step(Host);
    end;

    local procedure Step(var Host: TestPage "LT PUC Card")
    begin
        case ChangeKind of
            'V':
                Host.V.SetValue(1);
            'F':
                Host.D.SetValue('a');
            'W':
                Host.D.SetValue('b');
            'R':
                begin
                    Host.D.SetValue('b');
                    Host.D.SetValue('a');
                end;
        end;
        case CloseKind of
            'OK':
                Host.OK().Invoke();
            'Cancel':
                Host.Cancel().Invoke();
            'Close':
                Host.Close();
        end;
    end;

    local procedure Init(WithValue: Boolean; NewCloseKind: Text; NewChangeKind: Text)
    var T: Record "LT PUC T"; O: OutStream;
    begin
        CloseKind := NewCloseKind;
        ChangeKind := NewChangeKind;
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
    var T: Record "LT PUC T";
    begin
        T.Get(1);
        T.CalcFields(B);
        exit(T.D + ';' + Format(T.B.HasValue()));
    end;
}

codeunit 96972 "LT PUC Document 2 Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        CloseKind: Text; ChangeKind: Text;

    [Test]
    procedure Document_E_OK_R_E()
    begin
        Init(false, 'OK', 'R');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure Document_E_Close_R_E()
    begin
        Init(false, 'Close', 'R');
        asserterror OpenEdit();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    procedure Document_E_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure Document_E_None_R_E()
    begin
        Init(false, 'None', 'R');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Document_L_OK_R_E()
    begin
        Init(false, 'OK', 'R');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Document_L_Cancel_R_E()
    begin
        Init(false, 'Cancel', 'R');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Document_L_Close_R_E()
    begin
        Init(false, 'Close', 'R');
        asserterror Modal(true);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Document_L_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Document"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Document_L_None_R_E()
    begin
        Init(false, 'None', 'R');
        asserterror Modal(true);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Document_P_OK_R_E()
    begin
        Init(false, 'OK', 'R');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Document_P_Close_R_E()
    begin
        Init(false, 'Close', 'R');
        asserterror Modal(false);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Document_P_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Document"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Document_P_None_R_E()
    begin
        Init(false, 'None', 'R');
        asserterror Modal(false);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Document_S_OK_V_E()
    begin
        Init(false, 'OK', 'V');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Document_S_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Document_S_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Document_S_OK_N_E()
    begin
        Init(false, 'OK', 'N');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Document_S_Cancel_V_E()
    begin
        Init(false, 'Cancel', 'V');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Document_S_Cancel_F_E()
    begin
        Init(false, 'Cancel', 'F');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Document_S_Cancel_W_E()
    begin
        Init(false, 'Cancel', 'W');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Document_S_Cancel_N_E()
    begin
        Init(false, 'Cancel', 'N');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Document_S_Close_V_E()
    begin
        Init(false, 'Close', 'V');
        asserterror Static();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Document"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Document_S_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        asserterror Static();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Document"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Document_S_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror Static();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Document_S_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        asserterror Static();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Document"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Document_S_None_V_E()
    begin
        Init(false, 'None', 'V');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Document_S_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Document_S_None_W_E()
    begin
        Init(false, 'None', 'W');
        asserterror Static();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Document_S_None_N_E()
    begin
        Init(false, 'None', 'N');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    local procedure OpenEdit(): Text
    var Host: TestPage "LT PUC Document";
    begin
        Host.OpenEdit();
        Step(Host);
        exit('ran');
    end;

    local procedure Modal(Lookup: Boolean): Text
    var P: Page "LT PUC Document";
    begin
        P.LookupMode(Lookup);
        exit(Format(P.RunModal()));
    end;

    local procedure Static(): Text
    begin
        exit(Format(Page.RunModal(Page::"LT PUC Document")));
    end;

    [ModalPageHandler]
    procedure Hdl(var Host: TestPage "LT PUC Document")
    begin
        Step(Host);
    end;

    local procedure Step(var Host: TestPage "LT PUC Document")
    begin
        case ChangeKind of
            'V':
                Host.V.SetValue(1);
            'F':
                Host.D.SetValue('a');
            'W':
                Host.D.SetValue('b');
            'R':
                begin
                    Host.D.SetValue('b');
                    Host.D.SetValue('a');
                end;
        end;
        case CloseKind of
            'OK':
                Host.OK().Invoke();
            'Cancel':
                Host.Cancel().Invoke();
            'Close':
                Host.Close();
        end;
    end;

    local procedure Init(WithValue: Boolean; NewCloseKind: Text; NewChangeKind: Text)
    var T: Record "LT PUC T"; O: OutStream;
    begin
        CloseKind := NewCloseKind;
        ChangeKind := NewChangeKind;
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
    var T: Record "LT PUC T";
    begin
        T.Get(1);
        T.CalcFields(B);
        exit(T.D + ';' + Format(T.B.HasValue()));
    end;
}

codeunit 96973 "LT PUC ListPlus 2 Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        CloseKind: Text; ChangeKind: Text;

    [Test]
    procedure ListPlus_E_OK_R_E()
    begin
        Init(false, 'OK', 'R');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure ListPlus_E_Close_R_E()
    begin
        Init(false, 'Close', 'R');
        asserterror OpenEdit();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    procedure ListPlus_E_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure ListPlus_E_None_R_E()
    begin
        Init(false, 'None', 'R');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_L_OK_R_E()
    begin
        Init(false, 'OK', 'R');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_L_Cancel_R_E()
    begin
        Init(false, 'Cancel', 'R');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_L_Close_R_E()
    begin
        Init(false, 'Close', 'R');
        asserterror Modal(true);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_L_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC ListPlus"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_L_None_R_E()
    begin
        Init(false, 'None', 'R');
        asserterror Modal(true);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_P_OK_R_E()
    begin
        Init(false, 'OK', 'R');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_P_Close_R_E()
    begin
        Init(false, 'Close', 'R');
        asserterror Modal(false);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_P_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC ListPlus"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_P_None_R_E()
    begin
        Init(false, 'None', 'R');
        asserterror Modal(false);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_S_OK_V_E()
    begin
        Init(false, 'OK', 'V');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_S_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_S_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_S_OK_N_E()
    begin
        Init(false, 'OK', 'N');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_S_Cancel_V_E()
    begin
        Init(false, 'Cancel', 'V');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_S_Cancel_F_E()
    begin
        Init(false, 'Cancel', 'F');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_S_Cancel_W_E()
    begin
        Init(false, 'Cancel', 'W');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_S_Cancel_N_E()
    begin
        Init(false, 'Cancel', 'N');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_S_Close_V_E()
    begin
        Init(false, 'Close', 'V');
        asserterror Static();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC ListPlus"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_S_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        asserterror Static();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC ListPlus"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_S_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror Static();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_S_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        asserterror Static();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC ListPlus"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_S_None_V_E()
    begin
        Init(false, 'None', 'V');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_S_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_S_None_W_E()
    begin
        Init(false, 'None', 'W');
        asserterror Static();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ListPlus_S_None_N_E()
    begin
        Init(false, 'None', 'N');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    local procedure OpenEdit(): Text
    var Host: TestPage "LT PUC ListPlus";
    begin
        Host.OpenEdit();
        Step(Host);
        exit('ran');
    end;

    local procedure Modal(Lookup: Boolean): Text
    var P: Page "LT PUC ListPlus";
    begin
        P.LookupMode(Lookup);
        exit(Format(P.RunModal()));
    end;

    local procedure Static(): Text
    begin
        exit(Format(Page.RunModal(Page::"LT PUC ListPlus")));
    end;

    [ModalPageHandler]
    procedure Hdl(var Host: TestPage "LT PUC ListPlus")
    begin
        Step(Host);
    end;

    local procedure Step(var Host: TestPage "LT PUC ListPlus")
    begin
        case ChangeKind of
            'V':
                Host.V.SetValue(1);
            'F':
                Host.D.SetValue('a');
            'W':
                Host.D.SetValue('b');
            'R':
                begin
                    Host.D.SetValue('b');
                    Host.D.SetValue('a');
                end;
        end;
        case CloseKind of
            'OK':
                Host.OK().Invoke();
            'Cancel':
                Host.Cancel().Invoke();
            'Close':
                Host.Close();
        end;
    end;

    local procedure Init(WithValue: Boolean; NewCloseKind: Text; NewChangeKind: Text)
    var T: Record "LT PUC T"; O: OutStream;
    begin
        CloseKind := NewCloseKind;
        ChangeKind := NewChangeKind;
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
    var T: Record "LT PUC T";
    begin
        T.Get(1);
        T.CalcFields(B);
        exit(T.D + ';' + Format(T.B.HasValue()));
    end;
}

codeunit 96974 "LT PUC List 2 Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        CloseKind: Text; ChangeKind: Text;

    [Test]
    procedure List_E_OK_R_E()
    begin
        Init(false, 'OK', 'R');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure List_E_Close_R_E()
    begin
        Init(false, 'Close', 'R');
        asserterror OpenEdit();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    procedure List_E_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure List_E_None_R_E()
    begin
        Init(false, 'None', 'R');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_L_OK_R_E()
    begin
        Init(false, 'OK', 'R');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_L_Cancel_R_E()
    begin
        Init(false, 'Cancel', 'R');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_L_Close_R_E()
    begin
        Init(false, 'Close', 'R');
        asserterror Modal(true);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_L_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC List"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_L_None_R_E()
    begin
        Init(false, 'None', 'R');
        asserterror Modal(true);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_P_OK_R_E()
    begin
        Init(false, 'OK', 'R');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_P_Close_R_E()
    begin
        Init(false, 'Close', 'R');
        asserterror Modal(false);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_P_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC List"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_P_None_R_E()
    begin
        Init(false, 'None', 'R');
        asserterror Modal(false);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_S_OK_V_E()
    begin
        Init(false, 'OK', 'V');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_S_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_S_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_S_OK_N_E()
    begin
        Init(false, 'OK', 'N');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_S_Cancel_V_E()
    begin
        Init(false, 'Cancel', 'V');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_S_Cancel_F_E()
    begin
        Init(false, 'Cancel', 'F');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_S_Cancel_W_E()
    begin
        Init(false, 'Cancel', 'W');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_S_Cancel_N_E()
    begin
        Init(false, 'Cancel', 'N');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_S_Close_V_E()
    begin
        Init(false, 'Close', 'V');
        asserterror Static();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC List"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_S_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        asserterror Static();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC List"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_S_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror Static();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_S_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        asserterror Static();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC List"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_S_None_V_E()
    begin
        Init(false, 'None', 'V');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_S_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_S_None_W_E()
    begin
        Init(false, 'None', 'W');
        asserterror Static();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure List_S_None_N_E()
    begin
        Init(false, 'None', 'N');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    local procedure OpenEdit(): Text
    var Host: TestPage "LT PUC List";
    begin
        Host.OpenEdit();
        Step(Host);
        exit('ran');
    end;

    local procedure Modal(Lookup: Boolean): Text
    var P: Page "LT PUC List";
    begin
        P.LookupMode(Lookup);
        exit(Format(P.RunModal()));
    end;

    local procedure Static(): Text
    begin
        exit(Format(Page.RunModal(Page::"LT PUC List")));
    end;

    [ModalPageHandler]
    procedure Hdl(var Host: TestPage "LT PUC List")
    begin
        Step(Host);
    end;

    local procedure Step(var Host: TestPage "LT PUC List")
    begin
        case ChangeKind of
            'V':
                Host.V.SetValue(1);
            'F':
                Host.D.SetValue('a');
            'W':
                Host.D.SetValue('b');
            'R':
                begin
                    Host.D.SetValue('b');
                    Host.D.SetValue('a');
                end;
        end;
        case CloseKind of
            'OK':
                Host.OK().Invoke();
            'Cancel':
                Host.Cancel().Invoke();
            'Close':
                Host.Close();
        end;
    end;

    local procedure Init(WithValue: Boolean; NewCloseKind: Text; NewChangeKind: Text)
    var T: Record "LT PUC T"; O: OutStream;
    begin
        CloseKind := NewCloseKind;
        ChangeKind := NewChangeKind;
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
    var T: Record "LT PUC T";
    begin
        T.Get(1);
        T.CalcFields(B);
        exit(T.D + ';' + Format(T.B.HasValue()));
    end;
}

codeunit 96975 "LT PUC Worksheet 2 Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        CloseKind: Text; ChangeKind: Text;

    [Test]
    procedure Worksheet_E_OK_R_E()
    begin
        Init(false, 'OK', 'R');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure Worksheet_E_Close_R_E()
    begin
        Init(false, 'Close', 'R');
        asserterror OpenEdit();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    procedure Worksheet_E_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure Worksheet_E_None_R_E()
    begin
        Init(false, 'None', 'R');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_L_OK_R_E()
    begin
        Init(false, 'OK', 'R');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_L_Cancel_R_E()
    begin
        Init(false, 'Cancel', 'R');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_L_Close_R_E()
    begin
        Init(false, 'Close', 'R');
        asserterror Modal(true);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_L_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Worksheet"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_L_None_R_E()
    begin
        Init(false, 'None', 'R');
        asserterror Modal(true);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_P_OK_R_E()
    begin
        Init(false, 'OK', 'R');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_P_Close_R_E()
    begin
        Init(false, 'Close', 'R');
        asserterror Modal(false);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_P_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Worksheet"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_P_None_R_E()
    begin
        Init(false, 'None', 'R');
        asserterror Modal(false);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_S_OK_V_E()
    begin
        Init(false, 'OK', 'V');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_S_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_S_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_S_OK_N_E()
    begin
        Init(false, 'OK', 'N');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_S_Cancel_V_E()
    begin
        Init(false, 'Cancel', 'V');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_S_Cancel_F_E()
    begin
        Init(false, 'Cancel', 'F');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_S_Cancel_W_E()
    begin
        Init(false, 'Cancel', 'W');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_S_Cancel_N_E()
    begin
        Init(false, 'Cancel', 'N');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_S_Close_V_E()
    begin
        Init(false, 'Close', 'V');
        asserterror Static();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Worksheet"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_S_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        asserterror Static();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Worksheet"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_S_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror Static();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_S_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        asserterror Static();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Worksheet"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_S_None_V_E()
    begin
        Init(false, 'None', 'V');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_S_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_S_None_W_E()
    begin
        Init(false, 'None', 'W');
        asserterror Static();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Worksheet_S_None_N_E()
    begin
        Init(false, 'None', 'N');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    local procedure OpenEdit(): Text
    var Host: TestPage "LT PUC Worksheet";
    begin
        Host.OpenEdit();
        Step(Host);
        exit('ran');
    end;

    local procedure Modal(Lookup: Boolean): Text
    var P: Page "LT PUC Worksheet";
    begin
        P.LookupMode(Lookup);
        exit(Format(P.RunModal()));
    end;

    local procedure Static(): Text
    begin
        exit(Format(Page.RunModal(Page::"LT PUC Worksheet")));
    end;

    [ModalPageHandler]
    procedure Hdl(var Host: TestPage "LT PUC Worksheet")
    begin
        Step(Host);
    end;

    local procedure Step(var Host: TestPage "LT PUC Worksheet")
    begin
        case ChangeKind of
            'V':
                Host.V.SetValue(1);
            'F':
                Host.D.SetValue('a');
            'W':
                Host.D.SetValue('b');
            'R':
                begin
                    Host.D.SetValue('b');
                    Host.D.SetValue('a');
                end;
        end;
        case CloseKind of
            'OK':
                Host.OK().Invoke();
            'Cancel':
                Host.Cancel().Invoke();
            'Close':
                Host.Close();
        end;
    end;

    local procedure Init(WithValue: Boolean; NewCloseKind: Text; NewChangeKind: Text)
    var T: Record "LT PUC T"; O: OutStream;
    begin
        CloseKind := NewCloseKind;
        ChangeKind := NewChangeKind;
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
    var T: Record "LT PUC T";
    begin
        T.Get(1);
        T.CalcFields(B);
        exit(T.D + ';' + Format(T.B.HasValue()));
    end;
}

codeunit 96976 "LT PUC PartCard 2 Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        CloseKind: Text; ChangeKind: Text;

    [Test]
    procedure PartCard_E_OK_R_E()
    begin
        Init(false, 'OK', 'R');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartCard_E_Close_R_E()
    begin
        Init(false, 'Close', 'R');
        asserterror OpenEdit();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    procedure PartCard_E_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartCard_E_None_R_E()
    begin
        Init(false, 'None', 'R');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_L_OK_R_E()
    begin
        Init(false, 'OK', 'R');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_L_Cancel_R_E()
    begin
        Init(false, 'Cancel', 'R');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_L_Close_R_E()
    begin
        Init(false, 'Close', 'R');
        asserterror Modal(true);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_L_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Card Host"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_L_None_R_E()
    begin
        Init(false, 'None', 'R');
        asserterror Modal(true);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_P_OK_R_E()
    begin
        Init(false, 'OK', 'R');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_P_Close_R_E()
    begin
        Init(false, 'Close', 'R');
        asserterror Modal(false);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_P_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Card Host"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_P_None_R_E()
    begin
        Init(false, 'None', 'R');
        asserterror Modal(false);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_S_OK_V_E()
    begin
        Init(false, 'OK', 'V');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_S_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_S_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_S_OK_N_E()
    begin
        Init(false, 'OK', 'N');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_S_Cancel_V_E()
    begin
        Init(false, 'Cancel', 'V');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_S_Cancel_F_E()
    begin
        Init(false, 'Cancel', 'F');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_S_Cancel_W_E()
    begin
        Init(false, 'Cancel', 'W');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_S_Cancel_N_E()
    begin
        Init(false, 'Cancel', 'N');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_S_Close_V_E()
    begin
        Init(false, 'Close', 'V');
        asserterror Static();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Card Host"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_S_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        asserterror Static();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Card Host"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_S_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror Static();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_S_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        asserterror Static();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Card Host"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_S_None_V_E()
    begin
        Init(false, 'None', 'V');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_S_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_S_None_W_E()
    begin
        Init(false, 'None', 'W');
        asserterror Static();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCard_S_None_N_E()
    begin
        Init(false, 'None', 'N');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    local procedure OpenEdit(): Text
    var Host: TestPage "LT PUC Card Host";
    begin
        Host.OpenEdit();
        Step(Host);
        exit('ran');
    end;

    local procedure Modal(Lookup: Boolean): Text
    var P: Page "LT PUC Card Host";
    begin
        P.LookupMode(Lookup);
        exit(Format(P.RunModal()));
    end;

    local procedure Static(): Text
    begin
        exit(Format(Page.RunModal(Page::"LT PUC Card Host")));
    end;

    [ModalPageHandler]
    procedure Hdl(var Host: TestPage "LT PUC Card Host")
    begin
        Step(Host);
    end;

    local procedure Step(var Host: TestPage "LT PUC Card Host")
    begin
        case ChangeKind of
            'V':
                Host.Sub.V.SetValue(1);
            'F':
                Host.Sub.D.SetValue('a');
            'W':
                Host.Sub.D.SetValue('b');
            'R':
                begin
                    Host.Sub.D.SetValue('b');
                    Host.Sub.D.SetValue('a');
                end;
        end;
        case CloseKind of
            'OK':
                Host.OK().Invoke();
            'Cancel':
                Host.Cancel().Invoke();
            'Close':
                Host.Close();
        end;
    end;

    local procedure Init(WithValue: Boolean; NewCloseKind: Text; NewChangeKind: Text)
    var T: Record "LT PUC T"; O: OutStream;
    begin
        CloseKind := NewCloseKind;
        ChangeKind := NewChangeKind;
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
    var T: Record "LT PUC T";
    begin
        T.Get(1);
        T.CalcFields(B);
        exit(T.D + ';' + Format(T.B.HasValue()));
    end;
}

codeunit 96977 "LT PUC PartDocument 2 Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        CloseKind: Text; ChangeKind: Text;

    [Test]
    procedure PartDocument_E_OK_R_E()
    begin
        Init(false, 'OK', 'R');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartDocument_E_Close_R_E()
    begin
        Init(false, 'Close', 'R');
        asserterror OpenEdit();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    procedure PartDocument_E_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartDocument_E_None_R_E()
    begin
        Init(false, 'None', 'R');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_L_OK_R_E()
    begin
        Init(false, 'OK', 'R');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_L_Cancel_R_E()
    begin
        Init(false, 'Cancel', 'R');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_L_Close_R_E()
    begin
        Init(false, 'Close', 'R');
        asserterror Modal(true);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_L_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Document Host"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_L_None_R_E()
    begin
        Init(false, 'None', 'R');
        asserterror Modal(true);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_P_OK_R_E()
    begin
        Init(false, 'OK', 'R');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_P_Close_R_E()
    begin
        Init(false, 'Close', 'R');
        asserterror Modal(false);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_P_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Document Host"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_P_None_R_E()
    begin
        Init(false, 'None', 'R');
        asserterror Modal(false);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_S_OK_V_E()
    begin
        Init(false, 'OK', 'V');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_S_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_S_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_S_OK_N_E()
    begin
        Init(false, 'OK', 'N');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_S_Cancel_V_E()
    begin
        Init(false, 'Cancel', 'V');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_S_Cancel_F_E()
    begin
        Init(false, 'Cancel', 'F');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_S_Cancel_W_E()
    begin
        Init(false, 'Cancel', 'W');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_S_Cancel_N_E()
    begin
        Init(false, 'Cancel', 'N');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_S_Close_V_E()
    begin
        Init(false, 'Close', 'V');
        asserterror Static();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Document Host"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_S_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        asserterror Static();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Document Host"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_S_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror Static();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_S_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        asserterror Static();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC Document Host"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_S_None_V_E()
    begin
        Init(false, 'None', 'V');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_S_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_S_None_W_E()
    begin
        Init(false, 'None', 'W');
        asserterror Static();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartDocument_S_None_N_E()
    begin
        Init(false, 'None', 'N');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    local procedure OpenEdit(): Text
    var Host: TestPage "LT PUC Document Host";
    begin
        Host.OpenEdit();
        Step(Host);
        exit('ran');
    end;

    local procedure Modal(Lookup: Boolean): Text
    var P: Page "LT PUC Document Host";
    begin
        P.LookupMode(Lookup);
        exit(Format(P.RunModal()));
    end;

    local procedure Static(): Text
    begin
        exit(Format(Page.RunModal(Page::"LT PUC Document Host")));
    end;

    [ModalPageHandler]
    procedure Hdl(var Host: TestPage "LT PUC Document Host")
    begin
        Step(Host);
    end;

    local procedure Step(var Host: TestPage "LT PUC Document Host")
    begin
        case ChangeKind of
            'V':
                Host.Sub.V.SetValue(1);
            'F':
                Host.Sub.D.SetValue('a');
            'W':
                Host.Sub.D.SetValue('b');
            'R':
                begin
                    Host.Sub.D.SetValue('b');
                    Host.Sub.D.SetValue('a');
                end;
        end;
        case CloseKind of
            'OK':
                Host.OK().Invoke();
            'Cancel':
                Host.Cancel().Invoke();
            'Close':
                Host.Close();
        end;
    end;

    local procedure Init(WithValue: Boolean; NewCloseKind: Text; NewChangeKind: Text)
    var T: Record "LT PUC T"; O: OutStream;
    begin
        CloseKind := NewCloseKind;
        ChangeKind := NewChangeKind;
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
    var T: Record "LT PUC T";
    begin
        T.Get(1);
        T.CalcFields(B);
        exit(T.D + ';' + Format(T.B.HasValue()));
    end;
}

codeunit 96978 "LT PUC PartListPlus 2 Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        CloseKind: Text; ChangeKind: Text;

    [Test]
    procedure PartListPlus_E_OK_R_E()
    begin
        Init(false, 'OK', 'R');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartListPlus_E_Close_R_E()
    begin
        Init(false, 'Close', 'R');
        asserterror OpenEdit();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    procedure PartListPlus_E_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartListPlus_E_None_R_E()
    begin
        Init(false, 'None', 'R');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartListPlus_L_OK_R_E()
    begin
        Init(false, 'OK', 'R');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartListPlus_L_Cancel_R_E()
    begin
        Init(false, 'Cancel', 'R');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartListPlus_L_Close_R_E()
    begin
        Init(false, 'Close', 'R');
        asserterror Modal(true);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartListPlus_L_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC ListPlus Host"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartListPlus_L_None_R_E()
    begin
        Init(false, 'None', 'R');
        asserterror Modal(true);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartListPlus_P_OK_R_E()
    begin
        Init(false, 'OK', 'R');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartListPlus_P_Close_R_E()
    begin
        Init(false, 'Close', 'R');
        asserterror Modal(false);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartListPlus_P_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC ListPlus Host"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartListPlus_P_None_R_E()
    begin
        Init(false, 'None', 'R');
        asserterror Modal(false);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartListPlus_S_OK_V_E()
    begin
        Init(false, 'OK', 'V');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartListPlus_S_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartListPlus_S_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartListPlus_S_OK_N_E()
    begin
        Init(false, 'OK', 'N');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartListPlus_S_Cancel_V_E()
    begin
        Init(false, 'Cancel', 'V');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartListPlus_S_Cancel_F_E()
    begin
        Init(false, 'Cancel', 'F');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartListPlus_S_Cancel_W_E()
    begin
        Init(false, 'Cancel', 'W');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartListPlus_S_Cancel_N_E()
    begin
        Init(false, 'Cancel', 'N');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartListPlus_S_Close_V_E()
    begin
        Init(false, 'Close', 'V');
        asserterror Static();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC ListPlus Host"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartListPlus_S_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        asserterror Static();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC ListPlus Host"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartListPlus_S_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror Static();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartListPlus_S_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        asserterror Static();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC ListPlus Host"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartListPlus_S_None_V_E()
    begin
        Init(false, 'None', 'V');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartListPlus_S_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartListPlus_S_None_W_E()
    begin
        Init(false, 'None', 'W');
        asserterror Static();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartListPlus_S_None_N_E()
    begin
        Init(false, 'None', 'N');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    local procedure OpenEdit(): Text
    var Host: TestPage "LT PUC ListPlus Host";
    begin
        Host.OpenEdit();
        Step(Host);
        exit('ran');
    end;

    local procedure Modal(Lookup: Boolean): Text
    var P: Page "LT PUC ListPlus Host";
    begin
        P.LookupMode(Lookup);
        exit(Format(P.RunModal()));
    end;

    local procedure Static(): Text
    begin
        exit(Format(Page.RunModal(Page::"LT PUC ListPlus Host")));
    end;

    [ModalPageHandler]
    procedure Hdl(var Host: TestPage "LT PUC ListPlus Host")
    begin
        Step(Host);
    end;

    local procedure Step(var Host: TestPage "LT PUC ListPlus Host")
    begin
        case ChangeKind of
            'V':
                Host.Sub.V.SetValue(1);
            'F':
                Host.Sub.D.SetValue('a');
            'W':
                Host.Sub.D.SetValue('b');
            'R':
                begin
                    Host.Sub.D.SetValue('b');
                    Host.Sub.D.SetValue('a');
                end;
        end;
        case CloseKind of
            'OK':
                Host.OK().Invoke();
            'Cancel':
                Host.Cancel().Invoke();
            'Close':
                Host.Close();
        end;
    end;

    local procedure Init(WithValue: Boolean; NewCloseKind: Text; NewChangeKind: Text)
    var T: Record "LT PUC T"; O: OutStream;
    begin
        CloseKind := NewCloseKind;
        ChangeKind := NewChangeKind;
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
    var T: Record "LT PUC T";
    begin
        T.Get(1);
        T.CalcFields(B);
        exit(T.D + ';' + Format(T.B.HasValue()));
    end;
}

page 97934 "LT PUC NavPage"
{
    PageType = NavigatePage;
    SourceTable = "LT PUC T";
    ModifyAllowed = false;
    layout { area(Content) { field(V; RowVar) { } field(N; Rec."No") { Editable = false; } field(D; Rec.D) { } } }
    var Menu: Integer; RowVar: Integer;
}

codeunit 96979 "LT PUC NavPage Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        CloseKind: Text; ChangeKind: Text;

    [Test]
    procedure NavigatePage_E_OK_V_E()
    begin
        Init(false, 'OK', 'V');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure NavigatePage_E_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure NavigatePage_E_OK_R_E()
    begin
        Init(false, 'OK', 'R');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure NavigatePage_E_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure NavigatePage_E_OK_N_E()
    begin
        Init(false, 'OK', 'N');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure NavigatePage_E_Close_V_E()
    begin
        Init(false, 'Close', 'V');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure NavigatePage_E_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure NavigatePage_E_Close_R_E()
    begin
        Init(false, 'Close', 'R');
        asserterror OpenEdit();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    procedure NavigatePage_E_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror OpenEdit();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    procedure NavigatePage_E_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure NavigatePage_E_None_V_E()
    begin
        Init(false, 'None', 'V');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure NavigatePage_E_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure NavigatePage_E_None_R_E()
    begin
        Init(false, 'None', 'R');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure NavigatePage_E_None_W_E()
    begin
        Init(false, 'None', 'W');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure NavigatePage_E_None_N_E()
    begin
        Init(false, 'None', 'N');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure NavigatePage_L_OK_V_E()
    begin
        Init(false, 'OK', 'V');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure NavigatePage_L_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure NavigatePage_L_OK_R_E()
    begin
        Init(false, 'OK', 'R');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure NavigatePage_L_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure NavigatePage_L_OK_N_E()
    begin
        Init(false, 'OK', 'N');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure NavigatePage_L_Close_V_E()
    begin
        Init(false, 'Close', 'V');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC NavPage"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure NavigatePage_L_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC NavPage"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure NavigatePage_L_Close_R_E()
    begin
        Init(false, 'Close', 'R');
        asserterror Modal(true);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure NavigatePage_L_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror Modal(true);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure NavigatePage_L_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC NavPage"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure NavigatePage_L_None_V_E()
    begin
        Init(false, 'None', 'V');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure NavigatePage_L_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure NavigatePage_L_None_R_E()
    begin
        Init(false, 'None', 'R');
        asserterror Modal(true);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure NavigatePage_L_None_W_E()
    begin
        Init(false, 'None', 'W');
        asserterror Modal(true);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure NavigatePage_L_None_N_E()
    begin
        Init(false, 'None', 'N');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure NavigatePage_P_OK_V_E()
    begin
        Init(false, 'OK', 'V');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure NavigatePage_P_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure NavigatePage_P_OK_R_E()
    begin
        Init(false, 'OK', 'R');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure NavigatePage_P_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure NavigatePage_P_OK_N_E()
    begin
        Init(false, 'OK', 'N');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure NavigatePage_P_Close_V_E()
    begin
        Init(false, 'Close', 'V');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC NavPage"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure NavigatePage_P_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC NavPage"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure NavigatePage_P_Close_R_E()
    begin
        Init(false, 'Close', 'R');
        asserterror Modal(false);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure NavigatePage_P_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror Modal(false);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure NavigatePage_P_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC NavPage"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure NavigatePage_P_None_V_E()
    begin
        Init(false, 'None', 'V');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure NavigatePage_P_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure NavigatePage_P_None_R_E()
    begin
        Init(false, 'None', 'R');
        asserterror Modal(false);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure NavigatePage_P_None_W_E()
    begin
        Init(false, 'None', 'W');
        asserterror Modal(false);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure NavigatePage_P_None_N_E()
    begin
        Init(false, 'None', 'N');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure NavigatePage_S_OK_V_E()
    begin
        Init(false, 'OK', 'V');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure NavigatePage_S_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure NavigatePage_S_OK_R_E()
    begin
        Init(false, 'OK', 'R');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure NavigatePage_S_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure NavigatePage_S_OK_N_E()
    begin
        Init(false, 'OK', 'N');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure NavigatePage_S_Close_V_E()
    begin
        Init(false, 'Close', 'V');
        asserterror Static();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC NavPage"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure NavigatePage_S_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        asserterror Static();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC NavPage"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure NavigatePage_S_Close_R_E()
    begin
        Init(false, 'Close', 'R');
        asserterror Static();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure NavigatePage_S_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror Static();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure NavigatePage_S_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        asserterror Static();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC NavPage"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure NavigatePage_S_None_V_E()
    begin
        Init(false, 'None', 'V');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure NavigatePage_S_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure NavigatePage_S_None_R_E()
    begin
        Init(false, 'None', 'R');
        asserterror Static();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure NavigatePage_S_None_W_E()
    begin
        Init(false, 'None', 'W');
        asserterror Static();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure NavigatePage_S_None_N_E()
    begin
        Init(false, 'None', 'N');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    local procedure OpenEdit(): Text
    var Host: TestPage "LT PUC NavPage";
    begin
        Host.OpenEdit();
        Step(Host);
        exit('ran');
    end;

    local procedure Modal(Lookup: Boolean): Text
    var P: Page "LT PUC NavPage";
    begin
        P.LookupMode(Lookup);
        exit(Format(P.RunModal()));
    end;

    local procedure Static(): Text
    begin
        exit(Format(Page.RunModal(Page::"LT PUC NavPage")));
    end;

    [ModalPageHandler]
    procedure Hdl(var Host: TestPage "LT PUC NavPage")
    begin
        Step(Host);
    end;

    local procedure Step(var Host: TestPage "LT PUC NavPage")
    begin
        case ChangeKind of
            'V':
                Host.V.SetValue(1);
            'F':
                Host.D.SetValue('a');
            'W':
                Host.D.SetValue('b');
            'R':
                begin
                    Host.D.SetValue('b');
                    Host.D.SetValue('a');
                end;
        end;
        case CloseKind of
            'OK':
                Host.OK().Invoke();
            'Cancel':
                Host.Cancel().Invoke();
            'Close':
                Host.Close();
        end;
    end;

    local procedure Init(WithValue: Boolean; NewCloseKind: Text; NewChangeKind: Text)
    var T: Record "LT PUC T"; O: OutStream;
    begin
        CloseKind := NewCloseKind;
        ChangeKind := NewChangeKind;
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
    var T: Record "LT PUC T";
    begin
        T.Get(1);
        T.CalcFields(B);
        exit(T.D + ';' + Format(T.B.HasValue()));
    end;
}

page 97935 "LT PUC StdDlg"
{
    PageType = StandardDialog;
    SourceTable = "LT PUC T";
    ModifyAllowed = false;
    layout { area(Content) { field(V; RowVar) { } field(N; Rec."No") { Editable = false; } field(D; Rec.D) { } } }
    var Menu: Integer; RowVar: Integer;
}

codeunit 96980 "LT PUC StdDlg Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        CloseKind: Text; ChangeKind: Text;

    [Test]
    procedure StandardDialog_E_OK_V_E()
    begin
        Init(false, 'OK', 'V');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure StandardDialog_E_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure StandardDialog_E_OK_R_E()
    begin
        Init(false, 'OK', 'R');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure StandardDialog_E_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure StandardDialog_E_OK_N_E()
    begin
        Init(false, 'OK', 'N');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure StandardDialog_E_Cancel_V_E()
    begin
        Init(false, 'Cancel', 'V');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure StandardDialog_E_Cancel_F_E()
    begin
        Init(false, 'Cancel', 'F');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure StandardDialog_E_Cancel_R_E()
    begin
        Init(false, 'Cancel', 'R');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure StandardDialog_E_Cancel_W_E()
    begin
        Init(false, 'Cancel', 'W');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure StandardDialog_E_Cancel_N_E()
    begin
        Init(false, 'Cancel', 'N');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure StandardDialog_E_Close_V_E()
    begin
        Init(false, 'Close', 'V');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure StandardDialog_E_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure StandardDialog_E_Close_R_E()
    begin
        Init(false, 'Close', 'R');
        asserterror OpenEdit();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    procedure StandardDialog_E_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror OpenEdit();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    procedure StandardDialog_E_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure StandardDialog_E_None_V_E()
    begin
        Init(false, 'None', 'V');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure StandardDialog_E_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure StandardDialog_E_None_R_E()
    begin
        Init(false, 'None', 'R');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure StandardDialog_E_None_W_E()
    begin
        Init(false, 'None', 'W');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure StandardDialog_E_None_N_E()
    begin
        Init(false, 'None', 'N');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure StandardDialog_L_OK_V_E()
    begin
        Init(false, 'OK', 'V');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure StandardDialog_L_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure StandardDialog_L_OK_R_E()
    begin
        Init(false, 'OK', 'R');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure StandardDialog_L_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure StandardDialog_L_OK_N_E()
    begin
        Init(false, 'OK', 'N');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure StandardDialog_L_Cancel_V_E()
    begin
        Init(false, 'Cancel', 'V');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure StandardDialog_L_Cancel_F_E()
    begin
        Init(false, 'Cancel', 'F');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure StandardDialog_L_Cancel_R_E()
    begin
        Init(false, 'Cancel', 'R');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure StandardDialog_L_Cancel_W_E()
    begin
        Init(false, 'Cancel', 'W');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure StandardDialog_L_Cancel_N_E()
    begin
        Init(false, 'Cancel', 'N');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure StandardDialog_L_Close_V_E()
    begin
        Init(false, 'Close', 'V');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC StdDlg"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure StandardDialog_L_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC StdDlg"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure StandardDialog_L_Close_R_E()
    begin
        Init(false, 'Close', 'R');
        asserterror Modal(true);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure StandardDialog_L_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror Modal(true);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure StandardDialog_L_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC StdDlg"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure StandardDialog_L_None_V_E()
    begin
        Init(false, 'None', 'V');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure StandardDialog_L_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure StandardDialog_L_None_R_E()
    begin
        Init(false, 'None', 'R');
        asserterror Modal(true);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure StandardDialog_L_None_W_E()
    begin
        Init(false, 'None', 'W');
        asserterror Modal(true);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure StandardDialog_L_None_N_E()
    begin
        Init(false, 'None', 'N');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure StandardDialog_P_OK_V_E()
    begin
        Init(false, 'OK', 'V');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure StandardDialog_P_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure StandardDialog_P_OK_R_E()
    begin
        Init(false, 'OK', 'R');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure StandardDialog_P_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure StandardDialog_P_OK_N_E()
    begin
        Init(false, 'OK', 'N');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure StandardDialog_P_Cancel_V_E()
    begin
        Init(false, 'Cancel', 'V');
        Assert.AreEqual('Cancel;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure StandardDialog_P_Cancel_F_E()
    begin
        Init(false, 'Cancel', 'F');
        Assert.AreEqual('Cancel;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure StandardDialog_P_Cancel_R_E()
    begin
        Init(false, 'Cancel', 'R');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure StandardDialog_P_Cancel_W_E()
    begin
        Init(false, 'Cancel', 'W');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure StandardDialog_P_Cancel_N_E()
    begin
        Init(false, 'Cancel', 'N');
        Assert.AreEqual('Cancel;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure StandardDialog_P_Close_V_E()
    begin
        Init(false, 'Close', 'V');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC StdDlg"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure StandardDialog_P_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC StdDlg"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure StandardDialog_P_Close_R_E()
    begin
        Init(false, 'Close', 'R');
        asserterror Modal(false);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure StandardDialog_P_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror Modal(false);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure StandardDialog_P_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC StdDlg"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure StandardDialog_P_None_V_E()
    begin
        Init(false, 'None', 'V');
        Assert.AreEqual('Cancel;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure StandardDialog_P_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('Cancel;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure StandardDialog_P_None_R_E()
    begin
        Init(false, 'None', 'R');
        asserterror Modal(false);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure StandardDialog_P_None_W_E()
    begin
        Init(false, 'None', 'W');
        asserterror Modal(false);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure StandardDialog_P_None_N_E()
    begin
        Init(false, 'None', 'N');
        Assert.AreEqual('Cancel;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure StandardDialog_S_OK_V_E()
    begin
        Init(false, 'OK', 'V');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure StandardDialog_S_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure StandardDialog_S_OK_R_E()
    begin
        Init(false, 'OK', 'R');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure StandardDialog_S_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure StandardDialog_S_OK_N_E()
    begin
        Init(false, 'OK', 'N');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure StandardDialog_S_Cancel_V_E()
    begin
        Init(false, 'Cancel', 'V');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure StandardDialog_S_Cancel_F_E()
    begin
        Init(false, 'Cancel', 'F');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure StandardDialog_S_Cancel_R_E()
    begin
        Init(false, 'Cancel', 'R');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure StandardDialog_S_Cancel_W_E()
    begin
        Init(false, 'Cancel', 'W');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure StandardDialog_S_Cancel_N_E()
    begin
        Init(false, 'Cancel', 'N');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure StandardDialog_S_Close_V_E()
    begin
        Init(false, 'Close', 'V');
        asserterror Static();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC StdDlg"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure StandardDialog_S_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        asserterror Static();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC StdDlg"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure StandardDialog_S_Close_R_E()
    begin
        Init(false, 'Close', 'R');
        asserterror Static();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure StandardDialog_S_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror Static();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure StandardDialog_S_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        asserterror Static();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC StdDlg"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure StandardDialog_S_None_V_E()
    begin
        Init(false, 'None', 'V');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure StandardDialog_S_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure StandardDialog_S_None_R_E()
    begin
        Init(false, 'None', 'R');
        asserterror Static();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure StandardDialog_S_None_W_E()
    begin
        Init(false, 'None', 'W');
        asserterror Static();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure StandardDialog_S_None_N_E()
    begin
        Init(false, 'None', 'N');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    local procedure OpenEdit(): Text
    var Host: TestPage "LT PUC StdDlg";
    begin
        Host.OpenEdit();
        Step(Host);
        exit('ran');
    end;

    local procedure Modal(Lookup: Boolean): Text
    var P: Page "LT PUC StdDlg";
    begin
        P.LookupMode(Lookup);
        exit(Format(P.RunModal()));
    end;

    local procedure Static(): Text
    begin
        exit(Format(Page.RunModal(Page::"LT PUC StdDlg")));
    end;

    [ModalPageHandler]
    procedure Hdl(var Host: TestPage "LT PUC StdDlg")
    begin
        Step(Host);
    end;

    local procedure Step(var Host: TestPage "LT PUC StdDlg")
    begin
        case ChangeKind of
            'V':
                Host.V.SetValue(1);
            'F':
                Host.D.SetValue('a');
            'W':
                Host.D.SetValue('b');
            'R':
                begin
                    Host.D.SetValue('b');
                    Host.D.SetValue('a');
                end;
        end;
        case CloseKind of
            'OK':
                Host.OK().Invoke();
            'Cancel':
                Host.Cancel().Invoke();
            'Close':
                Host.Close();
        end;
    end;

    local procedure Init(WithValue: Boolean; NewCloseKind: Text; NewChangeKind: Text)
    var T: Record "LT PUC T"; O: OutStream;
    begin
        CloseKind := NewCloseKind;
        ChangeKind := NewChangeKind;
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
    var T: Record "LT PUC T";
    begin
        T.Get(1);
        T.CalcFields(B);
        exit(T.D + ';' + Format(T.B.HasValue()));
    end;
}

page 97936 "LT PUC ConfirmDlg"
{
    PageType = ConfirmationDialog;
    SourceTable = "LT PUC T";
    ModifyAllowed = false;
    layout { area(Content) { field(V; RowVar) { } field(N; Rec."No") { Editable = false; } field(D; Rec.D) { } } }
    var Menu: Integer; RowVar: Integer;
}

codeunit 96981 "LT PUC ConfirmDlg Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        CloseKind: Text; ChangeKind: Text;

    [Test]
    procedure ConfirmationDialog_E_OK_V_E()
    begin
        Init(false, 'OK', 'V');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure ConfirmationDialog_E_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure ConfirmationDialog_E_OK_R_E()
    begin
        Init(false, 'OK', 'R');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure ConfirmationDialog_E_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure ConfirmationDialog_E_OK_N_E()
    begin
        Init(false, 'OK', 'N');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure ConfirmationDialog_E_Cancel_V_E()
    begin
        Init(false, 'Cancel', 'V');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure ConfirmationDialog_E_Cancel_F_E()
    begin
        Init(false, 'Cancel', 'F');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure ConfirmationDialog_E_Cancel_R_E()
    begin
        Init(false, 'Cancel', 'R');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure ConfirmationDialog_E_Cancel_W_E()
    begin
        Init(false, 'Cancel', 'W');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure ConfirmationDialog_E_Cancel_N_E()
    begin
        Init(false, 'Cancel', 'N');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure ConfirmationDialog_E_Close_V_E()
    begin
        Init(false, 'Close', 'V');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure ConfirmationDialog_E_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure ConfirmationDialog_E_Close_R_E()
    begin
        Init(false, 'Close', 'R');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure ConfirmationDialog_E_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure ConfirmationDialog_E_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure ConfirmationDialog_E_None_V_E()
    begin
        Init(false, 'None', 'V');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure ConfirmationDialog_E_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure ConfirmationDialog_E_None_R_E()
    begin
        Init(false, 'None', 'R');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure ConfirmationDialog_E_None_W_E()
    begin
        Init(false, 'None', 'W');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure ConfirmationDialog_E_None_N_E()
    begin
        Init(false, 'None', 'N');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ConfirmationDialog_L_OK_V_E()
    begin
        Init(false, 'OK', 'V');
        Assert.AreEqual('Yes;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ConfirmationDialog_L_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('Yes;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ConfirmationDialog_L_OK_R_E()
    begin
        Init(false, 'OK', 'R');
        Assert.AreEqual('Cancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ConfirmationDialog_L_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('Cancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ConfirmationDialog_L_OK_N_E()
    begin
        Init(false, 'OK', 'N');
        Assert.AreEqual('Yes;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ConfirmationDialog_L_Cancel_V_E()
    begin
        Init(false, 'Cancel', 'V');
        Assert.AreEqual('No;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ConfirmationDialog_L_Cancel_F_E()
    begin
        Init(false, 'Cancel', 'F');
        Assert.AreEqual('No;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ConfirmationDialog_L_Cancel_R_E()
    begin
        Init(false, 'Cancel', 'R');
        Assert.AreEqual('No;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ConfirmationDialog_L_Cancel_W_E()
    begin
        Init(false, 'Cancel', 'W');
        Assert.AreEqual('No;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ConfirmationDialog_L_Cancel_N_E()
    begin
        Init(false, 'Cancel', 'N');
        Assert.AreEqual('No;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ConfirmationDialog_L_Close_V_E()
    begin
        Init(false, 'Close', 'V');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC ConfirmDlg"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ConfirmationDialog_L_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC ConfirmDlg"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ConfirmationDialog_L_Close_R_E()
    begin
        Init(false, 'Close', 'R');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC ConfirmDlg"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ConfirmationDialog_L_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC ConfirmDlg"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ConfirmationDialog_L_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC ConfirmDlg"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ConfirmationDialog_L_None_V_E()
    begin
        Init(false, 'None', 'V');
        Assert.AreEqual('Cancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ConfirmationDialog_L_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('Cancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ConfirmationDialog_L_None_R_E()
    begin
        Init(false, 'None', 'R');
        Assert.AreEqual('Cancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ConfirmationDialog_L_None_W_E()
    begin
        Init(false, 'None', 'W');
        Assert.AreEqual('Cancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ConfirmationDialog_L_None_N_E()
    begin
        Init(false, 'None', 'N');
        Assert.AreEqual('Cancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ConfirmationDialog_P_OK_V_E()
    begin
        Init(false, 'OK', 'V');
        Assert.AreEqual('Yes;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ConfirmationDialog_P_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('Yes;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ConfirmationDialog_P_OK_R_E()
    begin
        Init(false, 'OK', 'R');
        Assert.AreEqual('Cancel;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ConfirmationDialog_P_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('Cancel;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ConfirmationDialog_P_OK_N_E()
    begin
        Init(false, 'OK', 'N');
        Assert.AreEqual('Yes;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ConfirmationDialog_P_Cancel_V_E()
    begin
        Init(false, 'Cancel', 'V');
        Assert.AreEqual('No;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ConfirmationDialog_P_Cancel_F_E()
    begin
        Init(false, 'Cancel', 'F');
        Assert.AreEqual('No;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ConfirmationDialog_P_Cancel_R_E()
    begin
        Init(false, 'Cancel', 'R');
        Assert.AreEqual('No;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ConfirmationDialog_P_Cancel_W_E()
    begin
        Init(false, 'Cancel', 'W');
        Assert.AreEqual('No;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ConfirmationDialog_P_Cancel_N_E()
    begin
        Init(false, 'Cancel', 'N');
        Assert.AreEqual('No;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ConfirmationDialog_P_Close_V_E()
    begin
        Init(false, 'Close', 'V');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC ConfirmDlg"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ConfirmationDialog_P_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC ConfirmDlg"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ConfirmationDialog_P_Close_R_E()
    begin
        Init(false, 'Close', 'R');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC ConfirmDlg"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ConfirmationDialog_P_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC ConfirmDlg"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ConfirmationDialog_P_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC ConfirmDlg"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ConfirmationDialog_P_None_V_E()
    begin
        Init(false, 'None', 'V');
        Assert.AreEqual('Cancel;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ConfirmationDialog_P_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('Cancel;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ConfirmationDialog_P_None_R_E()
    begin
        Init(false, 'None', 'R');
        Assert.AreEqual('Cancel;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ConfirmationDialog_P_None_W_E()
    begin
        Init(false, 'None', 'W');
        Assert.AreEqual('Cancel;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ConfirmationDialog_P_None_N_E()
    begin
        Init(false, 'None', 'N');
        Assert.AreEqual('Cancel;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ConfirmationDialog_S_OK_V_E()
    begin
        Init(false, 'OK', 'V');
        Assert.AreEqual('Yes;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ConfirmationDialog_S_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('Yes;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ConfirmationDialog_S_OK_R_E()
    begin
        Init(false, 'OK', 'R');
        Assert.AreEqual('Cancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ConfirmationDialog_S_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('Cancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ConfirmationDialog_S_OK_N_E()
    begin
        Init(false, 'OK', 'N');
        Assert.AreEqual('Yes;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ConfirmationDialog_S_Cancel_V_E()
    begin
        Init(false, 'Cancel', 'V');
        Assert.AreEqual('No;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ConfirmationDialog_S_Cancel_F_E()
    begin
        Init(false, 'Cancel', 'F');
        Assert.AreEqual('No;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ConfirmationDialog_S_Cancel_R_E()
    begin
        Init(false, 'Cancel', 'R');
        Assert.AreEqual('No;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ConfirmationDialog_S_Cancel_W_E()
    begin
        Init(false, 'Cancel', 'W');
        Assert.AreEqual('No;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ConfirmationDialog_S_Cancel_N_E()
    begin
        Init(false, 'Cancel', 'N');
        Assert.AreEqual('No;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ConfirmationDialog_S_Close_V_E()
    begin
        Init(false, 'Close', 'V');
        asserterror Static();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC ConfirmDlg"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ConfirmationDialog_S_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        asserterror Static();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC ConfirmDlg"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ConfirmationDialog_S_Close_R_E()
    begin
        Init(false, 'Close', 'R');
        asserterror Static();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC ConfirmDlg"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ConfirmationDialog_S_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror Static();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC ConfirmDlg"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ConfirmationDialog_S_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        asserterror Static();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC ConfirmDlg"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ConfirmationDialog_S_None_V_E()
    begin
        Init(false, 'None', 'V');
        Assert.AreEqual('Cancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ConfirmationDialog_S_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('Cancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ConfirmationDialog_S_None_R_E()
    begin
        Init(false, 'None', 'R');
        Assert.AreEqual('Cancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ConfirmationDialog_S_None_W_E()
    begin
        Init(false, 'None', 'W');
        Assert.AreEqual('Cancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure ConfirmationDialog_S_None_N_E()
    begin
        Init(false, 'None', 'N');
        Assert.AreEqual('Cancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    local procedure OpenEdit(): Text
    var Host: TestPage "LT PUC ConfirmDlg";
    begin
        Host.OpenEdit();
        Step(Host);
        exit('ran');
    end;

    local procedure Modal(Lookup: Boolean): Text
    var P: Page "LT PUC ConfirmDlg";
    begin
        P.LookupMode(Lookup);
        exit(Format(P.RunModal()));
    end;

    local procedure Static(): Text
    begin
        exit(Format(Page.RunModal(Page::"LT PUC ConfirmDlg")));
    end;

    [ModalPageHandler]
    procedure Hdl(var Host: TestPage "LT PUC ConfirmDlg")
    begin
        Step(Host);
    end;

    local procedure Step(var Host: TestPage "LT PUC ConfirmDlg")
    begin
        case ChangeKind of
            'V':
                Host.V.SetValue(1);
            'F':
                Host.D.SetValue('a');
            'W':
                Host.D.SetValue('b');
            'R':
                begin
                    Host.D.SetValue('b');
                    Host.D.SetValue('a');
                end;
        end;
        case CloseKind of
            'OK':
                Host.Yes().Invoke();
            'Cancel':
                Host.No().Invoke();
            'Close':
                Host.Close();
        end;
    end;

    local procedure Init(WithValue: Boolean; NewCloseKind: Text; NewChangeKind: Text)
    var T: Record "LT PUC T"; O: OutStream;
    begin
        CloseKind := NewCloseKind;
        ChangeKind := NewChangeKind;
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
    var T: Record "LT PUC T";
    begin
        T.Get(1);
        T.CalcFields(B);
        exit(T.D + ';' + Format(T.B.HasValue()));
    end;
}

page 97937 "LT PUC CSub"
{
    PageType = CardPart;
    SourceTable = "LT PUC T";
    ModifyAllowed = false;
    layout { area(Content) { field(V; RowVar) { } field(N; Rec."No") { Editable = false; } field(D; Rec.D) { } } }
    var Menu: Integer; RowVar: Integer;
}

page 97938 "LT PUC PartCardPart H"
{
    PageType = Card;
    SourceTable = "LT PUC T";

    layout { area(Content) { field(N; Rec."No") { Editable = false; } part(Sub; "LT PUC CSub") { } } }
    var Menu: Integer; RowVar: Integer;
}

codeunit 96982 "LT PUC PartCardPart Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        CloseKind: Text; ChangeKind: Text;

    [Test]
    procedure PartCardPart_E_OK_V_E()
    begin
        Init(false, 'OK', 'V');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartCardPart_E_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartCardPart_E_OK_R_E()
    begin
        Init(false, 'OK', 'R');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartCardPart_E_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartCardPart_E_OK_N_E()
    begin
        Init(false, 'OK', 'N');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartCardPart_E_Close_V_E()
    begin
        Init(false, 'Close', 'V');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartCardPart_E_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartCardPart_E_Close_R_E()
    begin
        Init(false, 'Close', 'R');
        asserterror OpenEdit();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    procedure PartCardPart_E_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror OpenEdit();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    procedure PartCardPart_E_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartCardPart_E_None_V_E()
    begin
        Init(false, 'None', 'V');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartCardPart_E_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartCardPart_E_None_R_E()
    begin
        Init(false, 'None', 'R');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartCardPart_E_None_W_E()
    begin
        Init(false, 'None', 'W');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartCardPart_E_None_N_E()
    begin
        Init(false, 'None', 'N');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCardPart_L_OK_V_E()
    begin
        Init(false, 'OK', 'V');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCardPart_L_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCardPart_L_OK_R_E()
    begin
        Init(false, 'OK', 'R');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCardPart_L_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCardPart_L_OK_N_E()
    begin
        Init(false, 'OK', 'N');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCardPart_L_Cancel_V_E()
    begin
        Init(false, 'Cancel', 'V');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCardPart_L_Cancel_F_E()
    begin
        Init(false, 'Cancel', 'F');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCardPart_L_Cancel_R_E()
    begin
        Init(false, 'Cancel', 'R');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCardPart_L_Cancel_W_E()
    begin
        Init(false, 'Cancel', 'W');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCardPart_L_Cancel_N_E()
    begin
        Init(false, 'Cancel', 'N');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCardPart_L_Close_V_E()
    begin
        Init(false, 'Close', 'V');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC PartCardPart H"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCardPart_L_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC PartCardPart H"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCardPart_L_Close_R_E()
    begin
        Init(false, 'Close', 'R');
        asserterror Modal(true);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCardPart_L_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror Modal(true);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCardPart_L_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC PartCardPart H"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCardPart_L_None_V_E()
    begin
        Init(false, 'None', 'V');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCardPart_L_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCardPart_L_None_R_E()
    begin
        Init(false, 'None', 'R');
        asserterror Modal(true);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCardPart_L_None_W_E()
    begin
        Init(false, 'None', 'W');
        asserterror Modal(true);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCardPart_L_None_N_E()
    begin
        Init(false, 'None', 'N');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCardPart_P_OK_V_E()
    begin
        Init(false, 'OK', 'V');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCardPart_P_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCardPart_P_OK_R_E()
    begin
        Init(false, 'OK', 'R');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCardPart_P_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCardPart_P_OK_N_E()
    begin
        Init(false, 'OK', 'N');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCardPart_P_Close_V_E()
    begin
        Init(false, 'Close', 'V');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC PartCardPart H"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCardPart_P_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC PartCardPart H"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCardPart_P_Close_R_E()
    begin
        Init(false, 'Close', 'R');
        asserterror Modal(false);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCardPart_P_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror Modal(false);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCardPart_P_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC PartCardPart H"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCardPart_P_None_V_E()
    begin
        Init(false, 'None', 'V');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCardPart_P_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCardPart_P_None_R_E()
    begin
        Init(false, 'None', 'R');
        asserterror Modal(false);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCardPart_P_None_W_E()
    begin
        Init(false, 'None', 'W');
        asserterror Modal(false);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCardPart_P_None_N_E()
    begin
        Init(false, 'None', 'N');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCardPart_S_OK_V_E()
    begin
        Init(false, 'OK', 'V');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCardPart_S_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCardPart_S_OK_R_E()
    begin
        Init(false, 'OK', 'R');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCardPart_S_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCardPart_S_OK_N_E()
    begin
        Init(false, 'OK', 'N');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCardPart_S_Cancel_V_E()
    begin
        Init(false, 'Cancel', 'V');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCardPart_S_Cancel_F_E()
    begin
        Init(false, 'Cancel', 'F');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCardPart_S_Cancel_R_E()
    begin
        Init(false, 'Cancel', 'R');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCardPart_S_Cancel_W_E()
    begin
        Init(false, 'Cancel', 'W');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCardPart_S_Cancel_N_E()
    begin
        Init(false, 'Cancel', 'N');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCardPart_S_Close_V_E()
    begin
        Init(false, 'Close', 'V');
        asserterror Static();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC PartCardPart H"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCardPart_S_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        asserterror Static();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC PartCardPart H"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCardPart_S_Close_R_E()
    begin
        Init(false, 'Close', 'R');
        asserterror Static();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCardPart_S_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror Static();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCardPart_S_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        asserterror Static();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC PartCardPart H"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCardPart_S_None_V_E()
    begin
        Init(false, 'None', 'V');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCardPart_S_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCardPart_S_None_R_E()
    begin
        Init(false, 'None', 'R');
        asserterror Static();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCardPart_S_None_W_E()
    begin
        Init(false, 'None', 'W');
        asserterror Static();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartCardPart_S_None_N_E()
    begin
        Init(false, 'None', 'N');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    local procedure OpenEdit(): Text
    var Host: TestPage "LT PUC PartCardPart H";
    begin
        Host.OpenEdit();
        Step(Host);
        exit('ran');
    end;

    local procedure Modal(Lookup: Boolean): Text
    var P: Page "LT PUC PartCardPart H";
    begin
        P.LookupMode(Lookup);
        exit(Format(P.RunModal()));
    end;

    local procedure Static(): Text
    begin
        exit(Format(Page.RunModal(Page::"LT PUC PartCardPart H")));
    end;

    [ModalPageHandler]
    procedure Hdl(var Host: TestPage "LT PUC PartCardPart H")
    begin
        Step(Host);
    end;

    local procedure Step(var Host: TestPage "LT PUC PartCardPart H")
    begin
        case ChangeKind of
            'V':
                Host.Sub.V.SetValue(1);
            'F':
                Host.Sub.D.SetValue('a');
            'W':
                Host.Sub.D.SetValue('b');
            'R':
                begin
                    Host.Sub.D.SetValue('b');
                    Host.Sub.D.SetValue('a');
                end;
        end;
        case CloseKind of
            'OK':
                Host.OK().Invoke();
            'Cancel':
                Host.Cancel().Invoke();
            'Close':
                Host.Close();
        end;
    end;

    local procedure Init(WithValue: Boolean; NewCloseKind: Text; NewChangeKind: Text)
    var T: Record "LT PUC T"; O: OutStream;
    begin
        CloseKind := NewCloseKind;
        ChangeKind := NewChangeKind;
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
    var T: Record "LT PUC T";
    begin
        T.Get(1);
        T.CalcFields(B);
        exit(T.D + ';' + Format(T.B.HasValue()));
    end;
}

page 97939 "LT PUC PartFactBox H"
{
    PageType = Card;
    SourceTable = "LT PUC T";

    layout { area(Content) { field(N; Rec."No") { Editable = false; } } area(FactBoxes) { part(Sub; "LT PUC Sub") { } } }
    var Menu: Integer; RowVar: Integer;
}

codeunit 96983 "LT PUC PartFactBox Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        CloseKind: Text; ChangeKind: Text;

    [Test]
    procedure PartFactBox_E_OK_V_E()
    begin
        Init(false, 'OK', 'V');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartFactBox_E_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartFactBox_E_OK_R_E()
    begin
        Init(false, 'OK', 'R');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartFactBox_E_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartFactBox_E_OK_N_E()
    begin
        Init(false, 'OK', 'N');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartFactBox_E_Close_V_E()
    begin
        Init(false, 'Close', 'V');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartFactBox_E_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartFactBox_E_Close_R_E()
    begin
        Init(false, 'Close', 'R');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartFactBox_E_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartFactBox_E_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartFactBox_E_None_V_E()
    begin
        Init(false, 'None', 'V');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartFactBox_E_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartFactBox_E_None_R_E()
    begin
        Init(false, 'None', 'R');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartFactBox_E_None_W_E()
    begin
        Init(false, 'None', 'W');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartFactBox_E_None_N_E()
    begin
        Init(false, 'None', 'N');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartFactBox_L_OK_V_E()
    begin
        Init(false, 'OK', 'V');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartFactBox_L_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartFactBox_L_OK_R_E()
    begin
        Init(false, 'OK', 'R');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartFactBox_L_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartFactBox_L_OK_N_E()
    begin
        Init(false, 'OK', 'N');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartFactBox_L_Cancel_V_E()
    begin
        Init(false, 'Cancel', 'V');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartFactBox_L_Cancel_F_E()
    begin
        Init(false, 'Cancel', 'F');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartFactBox_L_Cancel_R_E()
    begin
        Init(false, 'Cancel', 'R');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartFactBox_L_Cancel_W_E()
    begin
        Init(false, 'Cancel', 'W');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartFactBox_L_Cancel_N_E()
    begin
        Init(false, 'Cancel', 'N');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartFactBox_L_Close_V_E()
    begin
        Init(false, 'Close', 'V');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC PartFactBox H"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartFactBox_L_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC PartFactBox H"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartFactBox_L_Close_R_E()
    begin
        Init(false, 'Close', 'R');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC PartFactBox H"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartFactBox_L_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC PartFactBox H"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartFactBox_L_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC PartFactBox H"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartFactBox_L_None_V_E()
    begin
        Init(false, 'None', 'V');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartFactBox_L_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartFactBox_L_None_R_E()
    begin
        Init(false, 'None', 'R');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartFactBox_L_None_W_E()
    begin
        Init(false, 'None', 'W');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartFactBox_L_None_N_E()
    begin
        Init(false, 'None', 'N');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartFactBox_P_OK_V_E()
    begin
        Init(false, 'OK', 'V');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartFactBox_P_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartFactBox_P_OK_R_E()
    begin
        Init(false, 'OK', 'R');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartFactBox_P_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartFactBox_P_OK_N_E()
    begin
        Init(false, 'OK', 'N');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartFactBox_P_Close_V_E()
    begin
        Init(false, 'Close', 'V');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC PartFactBox H"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartFactBox_P_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC PartFactBox H"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartFactBox_P_Close_R_E()
    begin
        Init(false, 'Close', 'R');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC PartFactBox H"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartFactBox_P_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC PartFactBox H"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartFactBox_P_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC PartFactBox H"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartFactBox_P_None_V_E()
    begin
        Init(false, 'None', 'V');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartFactBox_P_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartFactBox_P_None_R_E()
    begin
        Init(false, 'None', 'R');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartFactBox_P_None_W_E()
    begin
        Init(false, 'None', 'W');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartFactBox_P_None_N_E()
    begin
        Init(false, 'None', 'N');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartFactBox_S_OK_V_E()
    begin
        Init(false, 'OK', 'V');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartFactBox_S_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartFactBox_S_OK_R_E()
    begin
        Init(false, 'OK', 'R');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartFactBox_S_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartFactBox_S_OK_N_E()
    begin
        Init(false, 'OK', 'N');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartFactBox_S_Cancel_V_E()
    begin
        Init(false, 'Cancel', 'V');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartFactBox_S_Cancel_F_E()
    begin
        Init(false, 'Cancel', 'F');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartFactBox_S_Cancel_R_E()
    begin
        Init(false, 'Cancel', 'R');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartFactBox_S_Cancel_W_E()
    begin
        Init(false, 'Cancel', 'W');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartFactBox_S_Cancel_N_E()
    begin
        Init(false, 'Cancel', 'N');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartFactBox_S_Close_V_E()
    begin
        Init(false, 'Close', 'V');
        asserterror Static();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC PartFactBox H"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartFactBox_S_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        asserterror Static();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC PartFactBox H"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartFactBox_S_Close_R_E()
    begin
        Init(false, 'Close', 'R');
        asserterror Static();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC PartFactBox H"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartFactBox_S_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror Static();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC PartFactBox H"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartFactBox_S_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        asserterror Static();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC PartFactBox H"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartFactBox_S_None_V_E()
    begin
        Init(false, 'None', 'V');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartFactBox_S_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartFactBox_S_None_R_E()
    begin
        Init(false, 'None', 'R');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartFactBox_S_None_W_E()
    begin
        Init(false, 'None', 'W');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartFactBox_S_None_N_E()
    begin
        Init(false, 'None', 'N');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    local procedure OpenEdit(): Text
    var Host: TestPage "LT PUC PartFactBox H";
    begin
        Host.OpenEdit();
        Step(Host);
        exit('ran');
    end;

    local procedure Modal(Lookup: Boolean): Text
    var P: Page "LT PUC PartFactBox H";
    begin
        P.LookupMode(Lookup);
        exit(Format(P.RunModal()));
    end;

    local procedure Static(): Text
    begin
        exit(Format(Page.RunModal(Page::"LT PUC PartFactBox H")));
    end;

    [ModalPageHandler]
    procedure Hdl(var Host: TestPage "LT PUC PartFactBox H")
    begin
        Step(Host);
    end;

    local procedure Step(var Host: TestPage "LT PUC PartFactBox H")
    begin
        case ChangeKind of
            'V':
                Host.Sub.V.SetValue(1);
            'F':
                Host.Sub.D.SetValue('a');
            'W':
                Host.Sub.D.SetValue('b');
            'R':
                begin
                    Host.Sub.D.SetValue('b');
                    Host.Sub.D.SetValue('a');
                end;
        end;
        case CloseKind of
            'OK':
                Host.OK().Invoke();
            'Cancel':
                Host.Cancel().Invoke();
            'Close':
                Host.Close();
        end;
    end;

    local procedure Init(WithValue: Boolean; NewCloseKind: Text; NewChangeKind: Text)
    var T: Record "LT PUC T"; O: OutStream;
    begin
        CloseKind := NewCloseKind;
        ChangeKind := NewChangeKind;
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
    var T: Record "LT PUC T";
    begin
        T.Get(1);
        T.CalcFields(B);
        exit(T.D + ';' + Format(T.B.HasValue()));
    end;
}

page 97940 "LT PUC PartWorksheet H"
{
    PageType = Worksheet;
    SourceTable = "LT PUC T";

    layout { area(Content) { field(N; Rec."No") { Editable = false; } part(Sub; "LT PUC Sub") { } } }
    var Menu: Integer; RowVar: Integer;
}

codeunit 96984 "LT PUC PartWorksheet Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        CloseKind: Text; ChangeKind: Text;

    [Test]
    procedure PartWorksheet_E_OK_V_E()
    begin
        Init(false, 'OK', 'V');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartWorksheet_E_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartWorksheet_E_OK_R_E()
    begin
        Init(false, 'OK', 'R');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartWorksheet_E_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartWorksheet_E_OK_N_E()
    begin
        Init(false, 'OK', 'N');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartWorksheet_E_Close_V_E()
    begin
        Init(false, 'Close', 'V');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartWorksheet_E_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartWorksheet_E_Close_R_E()
    begin
        Init(false, 'Close', 'R');
        asserterror OpenEdit();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    procedure PartWorksheet_E_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror OpenEdit();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    procedure PartWorksheet_E_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartWorksheet_E_None_V_E()
    begin
        Init(false, 'None', 'V');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartWorksheet_E_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartWorksheet_E_None_R_E()
    begin
        Init(false, 'None', 'R');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartWorksheet_E_None_W_E()
    begin
        Init(false, 'None', 'W');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartWorksheet_E_None_N_E()
    begin
        Init(false, 'None', 'N');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartWorksheet_L_OK_V_E()
    begin
        Init(false, 'OK', 'V');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartWorksheet_L_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartWorksheet_L_OK_R_E()
    begin
        Init(false, 'OK', 'R');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartWorksheet_L_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartWorksheet_L_OK_N_E()
    begin
        Init(false, 'OK', 'N');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartWorksheet_L_Cancel_V_E()
    begin
        Init(false, 'Cancel', 'V');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartWorksheet_L_Cancel_F_E()
    begin
        Init(false, 'Cancel', 'F');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartWorksheet_L_Cancel_R_E()
    begin
        Init(false, 'Cancel', 'R');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartWorksheet_L_Cancel_W_E()
    begin
        Init(false, 'Cancel', 'W');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartWorksheet_L_Cancel_N_E()
    begin
        Init(false, 'Cancel', 'N');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartWorksheet_L_Close_V_E()
    begin
        Init(false, 'Close', 'V');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC PartWorksheet H"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartWorksheet_L_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC PartWorksheet H"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartWorksheet_L_Close_R_E()
    begin
        Init(false, 'Close', 'R');
        asserterror Modal(true);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartWorksheet_L_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror Modal(true);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartWorksheet_L_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC PartWorksheet H"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartWorksheet_L_None_V_E()
    begin
        Init(false, 'None', 'V');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartWorksheet_L_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartWorksheet_L_None_R_E()
    begin
        Init(false, 'None', 'R');
        asserterror Modal(true);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartWorksheet_L_None_W_E()
    begin
        Init(false, 'None', 'W');
        asserterror Modal(true);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartWorksheet_L_None_N_E()
    begin
        Init(false, 'None', 'N');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartWorksheet_P_OK_V_E()
    begin
        Init(false, 'OK', 'V');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartWorksheet_P_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartWorksheet_P_OK_R_E()
    begin
        Init(false, 'OK', 'R');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartWorksheet_P_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartWorksheet_P_OK_N_E()
    begin
        Init(false, 'OK', 'N');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartWorksheet_P_Close_V_E()
    begin
        Init(false, 'Close', 'V');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC PartWorksheet H"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartWorksheet_P_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC PartWorksheet H"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartWorksheet_P_Close_R_E()
    begin
        Init(false, 'Close', 'R');
        asserterror Modal(false);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartWorksheet_P_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror Modal(false);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartWorksheet_P_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC PartWorksheet H"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartWorksheet_P_None_V_E()
    begin
        Init(false, 'None', 'V');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartWorksheet_P_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartWorksheet_P_None_R_E()
    begin
        Init(false, 'None', 'R');
        asserterror Modal(false);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartWorksheet_P_None_W_E()
    begin
        Init(false, 'None', 'W');
        asserterror Modal(false);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartWorksheet_P_None_N_E()
    begin
        Init(false, 'None', 'N');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartWorksheet_S_OK_V_E()
    begin
        Init(false, 'OK', 'V');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartWorksheet_S_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartWorksheet_S_OK_R_E()
    begin
        Init(false, 'OK', 'R');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartWorksheet_S_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartWorksheet_S_OK_N_E()
    begin
        Init(false, 'OK', 'N');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartWorksheet_S_Cancel_V_E()
    begin
        Init(false, 'Cancel', 'V');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartWorksheet_S_Cancel_F_E()
    begin
        Init(false, 'Cancel', 'F');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartWorksheet_S_Cancel_R_E()
    begin
        Init(false, 'Cancel', 'R');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartWorksheet_S_Cancel_W_E()
    begin
        Init(false, 'Cancel', 'W');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartWorksheet_S_Cancel_N_E()
    begin
        Init(false, 'Cancel', 'N');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartWorksheet_S_Close_V_E()
    begin
        Init(false, 'Close', 'V');
        asserterror Static();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC PartWorksheet H"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartWorksheet_S_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        asserterror Static();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC PartWorksheet H"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartWorksheet_S_Close_R_E()
    begin
        Init(false, 'Close', 'R');
        asserterror Static();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartWorksheet_S_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror Static();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartWorksheet_S_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        asserterror Static();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC PartWorksheet H"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartWorksheet_S_None_V_E()
    begin
        Init(false, 'None', 'V');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartWorksheet_S_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartWorksheet_S_None_R_E()
    begin
        Init(false, 'None', 'R');
        asserterror Static();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartWorksheet_S_None_W_E()
    begin
        Init(false, 'None', 'W');
        asserterror Static();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartWorksheet_S_None_N_E()
    begin
        Init(false, 'None', 'N');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    local procedure OpenEdit(): Text
    var Host: TestPage "LT PUC PartWorksheet H";
    begin
        Host.OpenEdit();
        Step(Host);
        exit('ran');
    end;

    local procedure Modal(Lookup: Boolean): Text
    var P: Page "LT PUC PartWorksheet H";
    begin
        P.LookupMode(Lookup);
        exit(Format(P.RunModal()));
    end;

    local procedure Static(): Text
    begin
        exit(Format(Page.RunModal(Page::"LT PUC PartWorksheet H")));
    end;

    [ModalPageHandler]
    procedure Hdl(var Host: TestPage "LT PUC PartWorksheet H")
    begin
        Step(Host);
    end;

    local procedure Step(var Host: TestPage "LT PUC PartWorksheet H")
    begin
        case ChangeKind of
            'V':
                Host.Sub.V.SetValue(1);
            'F':
                Host.Sub.D.SetValue('a');
            'W':
                Host.Sub.D.SetValue('b');
            'R':
                begin
                    Host.Sub.D.SetValue('b');
                    Host.Sub.D.SetValue('a');
                end;
        end;
        case CloseKind of
            'OK':
                Host.OK().Invoke();
            'Cancel':
                Host.Cancel().Invoke();
            'Close':
                Host.Close();
        end;
    end;

    local procedure Init(WithValue: Boolean; NewCloseKind: Text; NewChangeKind: Text)
    var T: Record "LT PUC T"; O: OutStream;
    begin
        CloseKind := NewCloseKind;
        ChangeKind := NewChangeKind;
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
    var T: Record "LT PUC T";
    begin
        T.Get(1);
        T.CalcFields(B);
        exit(T.D + ';' + Format(T.B.HasValue()));
    end;
}

page 97941 "LT PUC PartNavPage H"
{
    PageType = NavigatePage;
    SourceTable = "LT PUC T";

    layout { area(Content) { field(N; Rec."No") { Editable = false; } part(Sub; "LT PUC Sub") { } } }
    var Menu: Integer; RowVar: Integer;
}

codeunit 96985 "LT PUC PartNavPage Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        CloseKind: Text; ChangeKind: Text;

    [Test]
    procedure PartNavigatePage_E_OK_V_E()
    begin
        Init(false, 'OK', 'V');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartNavigatePage_E_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartNavigatePage_E_OK_R_E()
    begin
        Init(false, 'OK', 'R');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartNavigatePage_E_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartNavigatePage_E_OK_N_E()
    begin
        Init(false, 'OK', 'N');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartNavigatePage_E_Close_V_E()
    begin
        Init(false, 'Close', 'V');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartNavigatePage_E_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartNavigatePage_E_Close_R_E()
    begin
        Init(false, 'Close', 'R');
        asserterror OpenEdit();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    procedure PartNavigatePage_E_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror OpenEdit();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    procedure PartNavigatePage_E_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartNavigatePage_E_None_V_E()
    begin
        Init(false, 'None', 'V');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartNavigatePage_E_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartNavigatePage_E_None_R_E()
    begin
        Init(false, 'None', 'R');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartNavigatePage_E_None_W_E()
    begin
        Init(false, 'None', 'W');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartNavigatePage_E_None_N_E()
    begin
        Init(false, 'None', 'N');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartNavigatePage_L_OK_V_E()
    begin
        Init(false, 'OK', 'V');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartNavigatePage_L_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartNavigatePage_L_OK_R_E()
    begin
        Init(false, 'OK', 'R');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartNavigatePage_L_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartNavigatePage_L_OK_N_E()
    begin
        Init(false, 'OK', 'N');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartNavigatePage_L_Close_V_E()
    begin
        Init(false, 'Close', 'V');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC PartNavPage H"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartNavigatePage_L_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC PartNavPage H"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartNavigatePage_L_Close_R_E()
    begin
        Init(false, 'Close', 'R');
        asserterror Modal(true);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartNavigatePage_L_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror Modal(true);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartNavigatePage_L_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC PartNavPage H"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartNavigatePage_L_None_V_E()
    begin
        Init(false, 'None', 'V');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartNavigatePage_L_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartNavigatePage_L_None_R_E()
    begin
        Init(false, 'None', 'R');
        asserterror Modal(true);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartNavigatePage_L_None_W_E()
    begin
        Init(false, 'None', 'W');
        asserterror Modal(true);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartNavigatePage_L_None_N_E()
    begin
        Init(false, 'None', 'N');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartNavigatePage_P_OK_V_E()
    begin
        Init(false, 'OK', 'V');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartNavigatePage_P_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartNavigatePage_P_OK_R_E()
    begin
        Init(false, 'OK', 'R');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartNavigatePage_P_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartNavigatePage_P_OK_N_E()
    begin
        Init(false, 'OK', 'N');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartNavigatePage_P_Close_V_E()
    begin
        Init(false, 'Close', 'V');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC PartNavPage H"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartNavigatePage_P_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC PartNavPage H"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartNavigatePage_P_Close_R_E()
    begin
        Init(false, 'Close', 'R');
        asserterror Modal(false);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartNavigatePage_P_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror Modal(false);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartNavigatePage_P_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC PartNavPage H"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartNavigatePage_P_None_V_E()
    begin
        Init(false, 'None', 'V');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartNavigatePage_P_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartNavigatePage_P_None_R_E()
    begin
        Init(false, 'None', 'R');
        asserterror Modal(false);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartNavigatePage_P_None_W_E()
    begin
        Init(false, 'None', 'W');
        asserterror Modal(false);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartNavigatePage_P_None_N_E()
    begin
        Init(false, 'None', 'N');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartNavigatePage_S_OK_V_E()
    begin
        Init(false, 'OK', 'V');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartNavigatePage_S_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartNavigatePage_S_OK_R_E()
    begin
        Init(false, 'OK', 'R');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartNavigatePage_S_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartNavigatePage_S_OK_N_E()
    begin
        Init(false, 'OK', 'N');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartNavigatePage_S_Close_V_E()
    begin
        Init(false, 'Close', 'V');
        asserterror Static();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC PartNavPage H"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartNavigatePage_S_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        asserterror Static();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC PartNavPage H"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartNavigatePage_S_Close_R_E()
    begin
        Init(false, 'Close', 'R');
        asserterror Static();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartNavigatePage_S_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror Static();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartNavigatePage_S_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        asserterror Static();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC PartNavPage H"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartNavigatePage_S_None_V_E()
    begin
        Init(false, 'None', 'V');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartNavigatePage_S_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartNavigatePage_S_None_R_E()
    begin
        Init(false, 'None', 'R');
        asserterror Static();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartNavigatePage_S_None_W_E()
    begin
        Init(false, 'None', 'W');
        asserterror Static();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartNavigatePage_S_None_N_E()
    begin
        Init(false, 'None', 'N');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    local procedure OpenEdit(): Text
    var Host: TestPage "LT PUC PartNavPage H";
    begin
        Host.OpenEdit();
        Step(Host);
        exit('ran');
    end;

    local procedure Modal(Lookup: Boolean): Text
    var P: Page "LT PUC PartNavPage H";
    begin
        P.LookupMode(Lookup);
        exit(Format(P.RunModal()));
    end;

    local procedure Static(): Text
    begin
        exit(Format(Page.RunModal(Page::"LT PUC PartNavPage H")));
    end;

    [ModalPageHandler]
    procedure Hdl(var Host: TestPage "LT PUC PartNavPage H")
    begin
        Step(Host);
    end;

    local procedure Step(var Host: TestPage "LT PUC PartNavPage H")
    begin
        case ChangeKind of
            'V':
                Host.Sub.V.SetValue(1);
            'F':
                Host.Sub.D.SetValue('a');
            'W':
                Host.Sub.D.SetValue('b');
            'R':
                begin
                    Host.Sub.D.SetValue('b');
                    Host.Sub.D.SetValue('a');
                end;
        end;
        case CloseKind of
            'OK':
                Host.OK().Invoke();
            'Cancel':
                Host.Cancel().Invoke();
            'Close':
                Host.Close();
        end;
    end;

    local procedure Init(WithValue: Boolean; NewCloseKind: Text; NewChangeKind: Text)
    var T: Record "LT PUC T"; O: OutStream;
    begin
        CloseKind := NewCloseKind;
        ChangeKind := NewChangeKind;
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
    var T: Record "LT PUC T";
    begin
        T.Get(1);
        T.CalcFields(B);
        exit(T.D + ';' + Format(T.B.HasValue()));
    end;
}

page 97942 "LT PUC PartList H"
{
    PageType = List;
    SourceTable = "LT PUC T";

    layout { area(Content) { repeater(R) { field(N; Rec."No") { Editable = false; } } part(Sub; "LT PUC Sub") { } } }
    var Menu: Integer; RowVar: Integer;
}

codeunit 96986 "LT PUC PartList Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        CloseKind: Text; ChangeKind: Text;

    [Test]
    procedure PartList_E_OK_V_E()
    begin
        Init(false, 'OK', 'V');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartList_E_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartList_E_OK_R_E()
    begin
        Init(false, 'OK', 'R');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartList_E_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartList_E_OK_N_E()
    begin
        Init(false, 'OK', 'N');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartList_E_Close_V_E()
    begin
        Init(false, 'Close', 'V');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartList_E_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartList_E_Close_R_E()
    begin
        Init(false, 'Close', 'R');
        asserterror OpenEdit();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    procedure PartList_E_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror OpenEdit();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    procedure PartList_E_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartList_E_None_V_E()
    begin
        Init(false, 'None', 'V');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartList_E_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartList_E_None_R_E()
    begin
        Init(false, 'None', 'R');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartList_E_None_W_E()
    begin
        Init(false, 'None', 'W');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    procedure PartList_E_None_N_E()
    begin
        Init(false, 'None', 'N');
        Assert.AreEqual('ran;a;No', StrSubstNo('%1;%2', OpenEdit(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartList_L_OK_V_E()
    begin
        Init(false, 'OK', 'V');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartList_L_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartList_L_OK_R_E()
    begin
        Init(false, 'OK', 'R');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartList_L_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartList_L_OK_N_E()
    begin
        Init(false, 'OK', 'N');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartList_L_Cancel_V_E()
    begin
        Init(false, 'Cancel', 'V');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartList_L_Cancel_F_E()
    begin
        Init(false, 'Cancel', 'F');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartList_L_Cancel_R_E()
    begin
        Init(false, 'Cancel', 'R');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartList_L_Cancel_W_E()
    begin
        Init(false, 'Cancel', 'W');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartList_L_Cancel_N_E()
    begin
        Init(false, 'Cancel', 'N');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartList_L_Close_V_E()
    begin
        Init(false, 'Close', 'V');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC PartList H"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartList_L_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC PartList H"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartList_L_Close_R_E()
    begin
        Init(false, 'Close', 'R');
        asserterror Modal(true);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartList_L_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror Modal(true);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartList_L_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        asserterror Modal(true);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC PartList H"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartList_L_None_V_E()
    begin
        Init(false, 'None', 'V');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartList_L_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartList_L_None_R_E()
    begin
        Init(false, 'None', 'R');
        asserterror Modal(true);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartList_L_None_W_E()
    begin
        Init(false, 'None', 'W');
        asserterror Modal(true);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartList_L_None_N_E()
    begin
        Init(false, 'None', 'N');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Modal(true), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartList_P_OK_V_E()
    begin
        Init(false, 'OK', 'V');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartList_P_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartList_P_OK_R_E()
    begin
        Init(false, 'OK', 'R');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartList_P_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartList_P_OK_N_E()
    begin
        Init(false, 'OK', 'N');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartList_P_Close_V_E()
    begin
        Init(false, 'Close', 'V');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC PartList H"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartList_P_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC PartList H"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartList_P_Close_R_E()
    begin
        Init(false, 'Close', 'R');
        asserterror Modal(false);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartList_P_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror Modal(false);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartList_P_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        asserterror Modal(false);
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC PartList H"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartList_P_None_V_E()
    begin
        Init(false, 'None', 'V');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartList_P_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartList_P_None_R_E()
    begin
        Init(false, 'None', 'R');
        asserterror Modal(false);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartList_P_None_W_E()
    begin
        Init(false, 'None', 'W');
        asserterror Modal(false);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartList_P_None_N_E()
    begin
        Init(false, 'None', 'N');
        Assert.AreEqual('OK;a;No', StrSubstNo('%1;%2', Modal(false), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartList_S_OK_V_E()
    begin
        Init(false, 'OK', 'V');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartList_S_OK_F_E()
    begin
        Init(false, 'OK', 'F');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartList_S_OK_R_E()
    begin
        Init(false, 'OK', 'R');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartList_S_OK_W_E()
    begin
        Init(false, 'OK', 'W');
        Assert.AreEqual('None;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartList_S_OK_N_E()
    begin
        Init(false, 'OK', 'N');
        Assert.AreEqual('LookupOK;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartList_S_Cancel_V_E()
    begin
        Init(false, 'Cancel', 'V');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartList_S_Cancel_F_E()
    begin
        Init(false, 'Cancel', 'F');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartList_S_Cancel_R_E()
    begin
        Init(false, 'Cancel', 'R');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartList_S_Cancel_W_E()
    begin
        Init(false, 'Cancel', 'W');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartList_S_Cancel_N_E()
    begin
        Init(false, 'Cancel', 'N');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartList_S_Close_V_E()
    begin
        Init(false, 'Close', 'V');
        asserterror Static();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC PartList H"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartList_S_Close_F_E()
    begin
        Init(false, 'Close', 'F');
        asserterror Static();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC PartList H"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartList_S_Close_R_E()
    begin
        Init(false, 'Close', 'R');
        asserterror Static();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartList_S_Close_W_E()
    begin
        Init(false, 'Close', 'W');
        asserterror Static();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartList_S_Close_N_E()
    begin
        Init(false, 'Close', 'N');
        asserterror Static();
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"LT PUC PartList H"));
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartList_S_None_V_E()
    begin
        Init(false, 'None', 'V');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartList_S_None_F_E()
    begin
        Init(false, 'None', 'F');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartList_S_None_R_E()
    begin
        Init(false, 'None', 'R');
        asserterror Static();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartList_S_None_W_E()
    begin
        Init(false, 'None', 'W');
        asserterror Static();
        Assert.ExpectedError('Page cannot be saved.');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure PartList_S_None_N_E()
    begin
        Init(false, 'None', 'N');
        Assert.AreEqual('LookupCancel;a;No', StrSubstNo('%1;%2', Static(), Stored()), 'result, D and Blob');
    end;

    local procedure OpenEdit(): Text
    var Host: TestPage "LT PUC PartList H";
    begin
        Host.OpenEdit();
        Step(Host);
        exit('ran');
    end;

    local procedure Modal(Lookup: Boolean): Text
    var P: Page "LT PUC PartList H";
    begin
        P.LookupMode(Lookup);
        exit(Format(P.RunModal()));
    end;

    local procedure Static(): Text
    begin
        exit(Format(Page.RunModal(Page::"LT PUC PartList H")));
    end;

    [ModalPageHandler]
    procedure Hdl(var Host: TestPage "LT PUC PartList H")
    begin
        Step(Host);
    end;

    local procedure Step(var Host: TestPage "LT PUC PartList H")
    begin
        case ChangeKind of
            'V':
                Host.Sub.V.SetValue(1);
            'F':
                Host.Sub.D.SetValue('a');
            'W':
                Host.Sub.D.SetValue('b');
            'R':
                begin
                    Host.Sub.D.SetValue('b');
                    Host.Sub.D.SetValue('a');
                end;
        end;
        case CloseKind of
            'OK':
                Host.OK().Invoke();
            'Cancel':
                Host.Cancel().Invoke();
            'Close':
                Host.Close();
        end;
    end;

    local procedure Init(WithValue: Boolean; NewCloseKind: Text; NewChangeKind: Text)
    var T: Record "LT PUC T"; O: OutStream;
    begin
        CloseKind := NewCloseKind;
        ChangeKind := NewChangeKind;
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
    var T: Record "LT PUC T";
    begin
        T.Get(1);
        T.CalcFields(B);
        exit(T.D + ';' + Format(T.B.HasValue()));
    end;
}

codeunit 96987 "LT PUC Log"
{
    SingleInstance = true;
    var S: Text;
    procedure Add(T: Text) begin S += T; end;
    procedure Take(): Text var R: Text; begin R := S; S := ''; exit(R); end;
}

page 97943 "LT PUC NCard"
{
    PageType = Card; SourceTable = "LT PUC T"; ModifyAllowed = false;
    layout { area(Content) { field(V; RowVar) { } field(N; Rec."No") { Editable = false; } field(D; Rec.D) { } } }
    var Menu: Integer; RowVar: Integer; Num: Integer; Log: Codeunit "LT PUC Log";
    trigger OnInit() begin Log.Add('I'); end;
    procedure SetNum(N: Integer) begin Num := N; end;
    procedure GetNum(): Integer begin exit(Num); end;
}

page 97944 "LT PUC NDocument"
{
    PageType = Document; SourceTable = "LT PUC T"; ModifyAllowed = false;
    layout { area(Content) { field(V; RowVar) { } field(N; Rec."No") { Editable = false; } field(D; Rec.D) { } } }
    var Menu: Integer; RowVar: Integer; Num: Integer; Log: Codeunit "LT PUC Log";
    trigger OnInit() begin Log.Add('I'); end;
    procedure SetNum(N: Integer) begin Num := N; end;
    procedure GetNum(): Integer begin exit(Num); end;
}

page 97945 "LT PUC NListPlus"
{
    PageType = ListPlus; SourceTable = "LT PUC T"; ModifyAllowed = false;
    layout { area(Content) { field(V; RowVar) { } field(N; Rec."No") { Editable = false; } field(D; Rec.D) { } } }
    var Menu: Integer; RowVar: Integer; Num: Integer; Log: Codeunit "LT PUC Log";
    trigger OnInit() begin Log.Add('I'); end;
    procedure SetNum(N: Integer) begin Num := N; end;
    procedure GetNum(): Integer begin exit(Num); end;
}

page 97946 "LT PUC NWorksheet"
{
    PageType = Worksheet; SourceTable = "LT PUC T"; ModifyAllowed = false;
    layout { area(Content) { field(M; Menu) { } repeater(R) { field(N; Rec."No") { Editable = false; } field(D; Rec.D) { } field(V; RowVar) { } } } }
    var Menu: Integer; RowVar: Integer; Num: Integer; Log: Codeunit "LT PUC Log";
    trigger OnInit() begin Log.Add('I'); end;
    procedure SetNum(N: Integer) begin Num := N; end;
    procedure GetNum(): Integer begin exit(Num); end;
}

page 97947 "LT PUC NPartCard"
{
    PageType = Card; SourceTable = "LT PUC T"; 
    layout { area(Content) { field(N; Rec."No") { Editable = false; } part(Sub; "LT PUC Sub") { } } }
    var Menu: Integer; RowVar: Integer; Num: Integer; Log: Codeunit "LT PUC Log";
    trigger OnInit() begin Log.Add('I'); end;
    procedure SetNum(N: Integer) begin Num := N; end;
    procedure GetNum(): Integer begin exit(Num); end;
}

page 97948 "LT PUC NPartDocument"
{
    PageType = Document; SourceTable = "LT PUC T"; 
    layout { area(Content) { field(N; Rec."No") { Editable = false; } part(Sub; "LT PUC Sub") { } } }
    var Menu: Integer; RowVar: Integer; Num: Integer; Log: Codeunit "LT PUC Log";
    trigger OnInit() begin Log.Add('I'); end;
    procedure SetNum(N: Integer) begin Num := N; end;
    procedure GetNum(): Integer begin exit(Num); end;
}

page 97949 "LT PUC NPartListPlus"
{
    PageType = ListPlus; SourceTable = "LT PUC T"; 
    layout { area(Content) { field(N; Rec."No") { Editable = false; } part(Sub; "LT PUC Sub") { } } }
    var Menu: Integer; RowVar: Integer; Num: Integer; Log: Codeunit "LT PUC Log";
    trigger OnInit() begin Log.Add('I'); end;
    procedure SetNum(N: Integer) begin Num := N; end;
    procedure GetNum(): Integer begin exit(Num); end;
}

page 97950 "LT PUC NPartWorksheet"
{
    PageType = Worksheet; SourceTable = "LT PUC T"; 
    layout { area(Content) { field(N; Rec."No") { Editable = false; } part(Sub; "LT PUC Sub") { } } }
    var Menu: Integer; RowVar: Integer; Num: Integer; Log: Codeunit "LT PUC Log";
    trigger OnInit() begin Log.Add('I'); end;
    procedure SetNum(N: Integer) begin Num := N; end;
    procedure GetNum(): Integer begin exit(Num); end;
}

codeunit 96988 "LT PUC Next Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT PUC Log"; CloseKind: Text;

    [Test]
    [HandlerFunctions('HCard')]
    procedure NextCard_L_Get()
    var P: Page "LT PUC NCard"; S: Text;
    begin
        Init();
        Log.Take();
        P.SetNum(7);
        P.LookupMode(true);
        CloseKind := 'Close';
        asserterror P.RunModal();
        S := Format(StrPos(GetLastErrorText(), 'has already been closed') > 0) + '|' + Log.Take() + '|';
        S += Format(P.GetNum()) + '|' + Log.Take() + '|';
        CloseKind := 'OK';
        S += Format(P.RunModal()) + '|' + Log.Take() + '|';
        
        Assert.AreEqual('Yes|I|0|I|OK||', S, 'already closed, log, variable');
    end;

    [Test]
    [HandlerFunctions('HCard')]
    procedure NextCard_L_Run()
    var P: Page "LT PUC NCard"; S: Text;
    begin
        Init();
        Log.Take();
        P.SetNum(7);
        P.LookupMode(true);
        CloseKind := 'Close';
        asserterror P.RunModal();
        S := Format(StrPos(GetLastErrorText(), 'has already been closed') > 0) + '|' + Log.Take() + '|';
        
        CloseKind := 'OK';
        S += Format(P.RunModal()) + '|' + Log.Take() + '|';
        S += Format(P.GetNum()) + '|' + Log.Take() + '|';
        Assert.AreEqual('Yes|I|OK|I|0||', S, 'already closed, log, variable');
    end;

    [Test]
    [HandlerFunctions('HCard')]
    procedure NextCard_P_Get()
    var P: Page "LT PUC NCard"; S: Text;
    begin
        Init();
        Log.Take();
        P.SetNum(7);
        P.LookupMode(false);
        CloseKind := 'Close';
        asserterror P.RunModal();
        S := Format(StrPos(GetLastErrorText(), 'has already been closed') > 0) + '|' + Log.Take() + '|';
        S += Format(P.GetNum()) + '|' + Log.Take() + '|';
        CloseKind := 'OK';
        S += Format(P.RunModal()) + '|' + Log.Take() + '|';
        
        Assert.AreEqual('Yes|I|0|I|OK||', S, 'already closed, log, variable');
    end;

    [Test]
    [HandlerFunctions('HCard')]
    procedure NextCard_P_Run()
    var P: Page "LT PUC NCard"; S: Text;
    begin
        Init();
        Log.Take();
        P.SetNum(7);
        P.LookupMode(false);
        CloseKind := 'Close';
        asserterror P.RunModal();
        S := Format(StrPos(GetLastErrorText(), 'has already been closed') > 0) + '|' + Log.Take() + '|';
        
        CloseKind := 'OK';
        S += Format(P.RunModal()) + '|' + Log.Take() + '|';
        S += Format(P.GetNum()) + '|' + Log.Take() + '|';
        Assert.AreEqual('Yes|I|OK|I|0||', S, 'already closed, log, variable');
    end;

    [ModalPageHandler]
    procedure HCard(var Host: TestPage "LT PUC NCard")
    begin
        if CloseKind = 'Close' then Host.Close() else Host.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('HDocument')]
    procedure NextDocument_L_Get()
    var P: Page "LT PUC NDocument"; S: Text;
    begin
        Init();
        Log.Take();
        P.SetNum(7);
        P.LookupMode(true);
        CloseKind := 'Close';
        asserterror P.RunModal();
        S := Format(StrPos(GetLastErrorText(), 'has already been closed') > 0) + '|' + Log.Take() + '|';
        S += Format(P.GetNum()) + '|' + Log.Take() + '|';
        CloseKind := 'OK';
        S += Format(P.RunModal()) + '|' + Log.Take() + '|';
        
        Assert.AreEqual('Yes|I|0|I|OK||', S, 'already closed, log, variable');
    end;

    [Test]
    [HandlerFunctions('HDocument')]
    procedure NextDocument_L_Run()
    var P: Page "LT PUC NDocument"; S: Text;
    begin
        Init();
        Log.Take();
        P.SetNum(7);
        P.LookupMode(true);
        CloseKind := 'Close';
        asserterror P.RunModal();
        S := Format(StrPos(GetLastErrorText(), 'has already been closed') > 0) + '|' + Log.Take() + '|';
        
        CloseKind := 'OK';
        S += Format(P.RunModal()) + '|' + Log.Take() + '|';
        S += Format(P.GetNum()) + '|' + Log.Take() + '|';
        Assert.AreEqual('Yes|I|OK|I|0||', S, 'already closed, log, variable');
    end;

    [Test]
    [HandlerFunctions('HDocument')]
    procedure NextDocument_P_Get()
    var P: Page "LT PUC NDocument"; S: Text;
    begin
        Init();
        Log.Take();
        P.SetNum(7);
        P.LookupMode(false);
        CloseKind := 'Close';
        asserterror P.RunModal();
        S := Format(StrPos(GetLastErrorText(), 'has already been closed') > 0) + '|' + Log.Take() + '|';
        S += Format(P.GetNum()) + '|' + Log.Take() + '|';
        CloseKind := 'OK';
        S += Format(P.RunModal()) + '|' + Log.Take() + '|';
        
        Assert.AreEqual('Yes|I|0|I|OK||', S, 'already closed, log, variable');
    end;

    [Test]
    [HandlerFunctions('HDocument')]
    procedure NextDocument_P_Run()
    var P: Page "LT PUC NDocument"; S: Text;
    begin
        Init();
        Log.Take();
        P.SetNum(7);
        P.LookupMode(false);
        CloseKind := 'Close';
        asserterror P.RunModal();
        S := Format(StrPos(GetLastErrorText(), 'has already been closed') > 0) + '|' + Log.Take() + '|';
        
        CloseKind := 'OK';
        S += Format(P.RunModal()) + '|' + Log.Take() + '|';
        S += Format(P.GetNum()) + '|' + Log.Take() + '|';
        Assert.AreEqual('Yes|I|OK|I|0||', S, 'already closed, log, variable');
    end;

    [ModalPageHandler]
    procedure HDocument(var Host: TestPage "LT PUC NDocument")
    begin
        if CloseKind = 'Close' then Host.Close() else Host.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('HListPlus')]
    procedure NextListPlus_L_Get()
    var P: Page "LT PUC NListPlus"; S: Text;
    begin
        Init();
        Log.Take();
        P.SetNum(7);
        P.LookupMode(true);
        CloseKind := 'Close';
        asserterror P.RunModal();
        S := Format(StrPos(GetLastErrorText(), 'has already been closed') > 0) + '|' + Log.Take() + '|';
        S += Format(P.GetNum()) + '|' + Log.Take() + '|';
        CloseKind := 'OK';
        S += Format(P.RunModal()) + '|' + Log.Take() + '|';
        
        Assert.AreEqual('Yes|I|0|I|OK||', S, 'already closed, log, variable');
    end;

    [Test]
    [HandlerFunctions('HListPlus')]
    procedure NextListPlus_L_Run()
    var P: Page "LT PUC NListPlus"; S: Text;
    begin
        Init();
        Log.Take();
        P.SetNum(7);
        P.LookupMode(true);
        CloseKind := 'Close';
        asserterror P.RunModal();
        S := Format(StrPos(GetLastErrorText(), 'has already been closed') > 0) + '|' + Log.Take() + '|';
        
        CloseKind := 'OK';
        S += Format(P.RunModal()) + '|' + Log.Take() + '|';
        S += Format(P.GetNum()) + '|' + Log.Take() + '|';
        Assert.AreEqual('Yes|I|OK|I|0||', S, 'already closed, log, variable');
    end;

    [Test]
    [HandlerFunctions('HListPlus')]
    procedure NextListPlus_P_Get()
    var P: Page "LT PUC NListPlus"; S: Text;
    begin
        Init();
        Log.Take();
        P.SetNum(7);
        P.LookupMode(false);
        CloseKind := 'Close';
        asserterror P.RunModal();
        S := Format(StrPos(GetLastErrorText(), 'has already been closed') > 0) + '|' + Log.Take() + '|';
        S += Format(P.GetNum()) + '|' + Log.Take() + '|';
        CloseKind := 'OK';
        S += Format(P.RunModal()) + '|' + Log.Take() + '|';
        
        Assert.AreEqual('Yes|I|0|I|OK||', S, 'already closed, log, variable');
    end;

    [Test]
    [HandlerFunctions('HListPlus')]
    procedure NextListPlus_P_Run()
    var P: Page "LT PUC NListPlus"; S: Text;
    begin
        Init();
        Log.Take();
        P.SetNum(7);
        P.LookupMode(false);
        CloseKind := 'Close';
        asserterror P.RunModal();
        S := Format(StrPos(GetLastErrorText(), 'has already been closed') > 0) + '|' + Log.Take() + '|';
        
        CloseKind := 'OK';
        S += Format(P.RunModal()) + '|' + Log.Take() + '|';
        S += Format(P.GetNum()) + '|' + Log.Take() + '|';
        Assert.AreEqual('Yes|I|OK|I|0||', S, 'already closed, log, variable');
    end;

    [ModalPageHandler]
    procedure HListPlus(var Host: TestPage "LT PUC NListPlus")
    begin
        if CloseKind = 'Close' then Host.Close() else Host.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('HWorksheet')]
    procedure NextWorksheet_L_Get()
    var P: Page "LT PUC NWorksheet"; S: Text;
    begin
        Init();
        Log.Take();
        P.SetNum(7);
        P.LookupMode(true);
        CloseKind := 'Close';
        asserterror P.RunModal();
        S := Format(StrPos(GetLastErrorText(), 'has already been closed') > 0) + '|' + Log.Take() + '|';
        S += Format(P.GetNum()) + '|' + Log.Take() + '|';
        CloseKind := 'OK';
        S += Format(P.RunModal()) + '|' + Log.Take() + '|';
        
        Assert.AreEqual('Yes|I|0|I|OK||', S, 'already closed, log, variable');
    end;

    [Test]
    [HandlerFunctions('HWorksheet')]
    procedure NextWorksheet_L_Run()
    var P: Page "LT PUC NWorksheet"; S: Text;
    begin
        Init();
        Log.Take();
        P.SetNum(7);
        P.LookupMode(true);
        CloseKind := 'Close';
        asserterror P.RunModal();
        S := Format(StrPos(GetLastErrorText(), 'has already been closed') > 0) + '|' + Log.Take() + '|';
        
        CloseKind := 'OK';
        S += Format(P.RunModal()) + '|' + Log.Take() + '|';
        S += Format(P.GetNum()) + '|' + Log.Take() + '|';
        Assert.AreEqual('Yes|I|OK|I|0||', S, 'already closed, log, variable');
    end;

    [Test]
    [HandlerFunctions('HWorksheet')]
    procedure NextWorksheet_P_Get()
    var P: Page "LT PUC NWorksheet"; S: Text;
    begin
        Init();
        Log.Take();
        P.SetNum(7);
        P.LookupMode(false);
        CloseKind := 'Close';
        asserterror P.RunModal();
        S := Format(StrPos(GetLastErrorText(), 'has already been closed') > 0) + '|' + Log.Take() + '|';
        S += Format(P.GetNum()) + '|' + Log.Take() + '|';
        CloseKind := 'OK';
        S += Format(P.RunModal()) + '|' + Log.Take() + '|';
        
        Assert.AreEqual('Yes|I|0|I|OK||', S, 'already closed, log, variable');
    end;

    [Test]
    [HandlerFunctions('HWorksheet')]
    procedure NextWorksheet_P_Run()
    var P: Page "LT PUC NWorksheet"; S: Text;
    begin
        Init();
        Log.Take();
        P.SetNum(7);
        P.LookupMode(false);
        CloseKind := 'Close';
        asserterror P.RunModal();
        S := Format(StrPos(GetLastErrorText(), 'has already been closed') > 0) + '|' + Log.Take() + '|';
        
        CloseKind := 'OK';
        S += Format(P.RunModal()) + '|' + Log.Take() + '|';
        S += Format(P.GetNum()) + '|' + Log.Take() + '|';
        Assert.AreEqual('Yes|I|OK|I|0||', S, 'already closed, log, variable');
    end;

    [ModalPageHandler]
    procedure HWorksheet(var Host: TestPage "LT PUC NWorksheet")
    begin
        if CloseKind = 'Close' then Host.Close() else Host.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('HPartCard')]
    procedure NextPartCard_L_Get()
    var P: Page "LT PUC NPartCard"; S: Text;
    begin
        Init();
        Log.Take();
        P.SetNum(7);
        P.LookupMode(true);
        CloseKind := 'Close';
        asserterror P.RunModal();
        S := Format(StrPos(GetLastErrorText(), 'has already been closed') > 0) + '|' + Log.Take() + '|';
        S += Format(P.GetNum()) + '|' + Log.Take() + '|';
        CloseKind := 'OK';
        S += Format(P.RunModal()) + '|' + Log.Take() + '|';
        
        Assert.AreEqual('Yes|I|0|I|OK||', S, 'already closed, log, variable');
    end;

    [Test]
    [HandlerFunctions('HPartCard')]
    procedure NextPartCard_L_Run()
    var P: Page "LT PUC NPartCard"; S: Text;
    begin
        Init();
        Log.Take();
        P.SetNum(7);
        P.LookupMode(true);
        CloseKind := 'Close';
        asserterror P.RunModal();
        S := Format(StrPos(GetLastErrorText(), 'has already been closed') > 0) + '|' + Log.Take() + '|';
        
        CloseKind := 'OK';
        S += Format(P.RunModal()) + '|' + Log.Take() + '|';
        S += Format(P.GetNum()) + '|' + Log.Take() + '|';
        Assert.AreEqual('Yes|I|OK|I|0||', S, 'already closed, log, variable');
    end;

    [Test]
    [HandlerFunctions('HPartCard')]
    procedure NextPartCard_P_Get()
    var P: Page "LT PUC NPartCard"; S: Text;
    begin
        Init();
        Log.Take();
        P.SetNum(7);
        P.LookupMode(false);
        CloseKind := 'Close';
        asserterror P.RunModal();
        S := Format(StrPos(GetLastErrorText(), 'has already been closed') > 0) + '|' + Log.Take() + '|';
        S += Format(P.GetNum()) + '|' + Log.Take() + '|';
        CloseKind := 'OK';
        S += Format(P.RunModal()) + '|' + Log.Take() + '|';
        
        Assert.AreEqual('Yes|I|0|I|OK||', S, 'already closed, log, variable');
    end;

    [Test]
    [HandlerFunctions('HPartCard')]
    procedure NextPartCard_P_Run()
    var P: Page "LT PUC NPartCard"; S: Text;
    begin
        Init();
        Log.Take();
        P.SetNum(7);
        P.LookupMode(false);
        CloseKind := 'Close';
        asserterror P.RunModal();
        S := Format(StrPos(GetLastErrorText(), 'has already been closed') > 0) + '|' + Log.Take() + '|';
        
        CloseKind := 'OK';
        S += Format(P.RunModal()) + '|' + Log.Take() + '|';
        S += Format(P.GetNum()) + '|' + Log.Take() + '|';
        Assert.AreEqual('Yes|I|OK|I|0||', S, 'already closed, log, variable');
    end;

    [ModalPageHandler]
    procedure HPartCard(var Host: TestPage "LT PUC NPartCard")
    begin
        if CloseKind = 'Close' then Host.Close() else Host.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('HPartDocument')]
    procedure NextPartDocument_L_Get()
    var P: Page "LT PUC NPartDocument"; S: Text;
    begin
        Init();
        Log.Take();
        P.SetNum(7);
        P.LookupMode(true);
        CloseKind := 'Close';
        asserterror P.RunModal();
        S := Format(StrPos(GetLastErrorText(), 'has already been closed') > 0) + '|' + Log.Take() + '|';
        S += Format(P.GetNum()) + '|' + Log.Take() + '|';
        CloseKind := 'OK';
        S += Format(P.RunModal()) + '|' + Log.Take() + '|';
        
        Assert.AreEqual('Yes|I|0|I|OK||', S, 'already closed, log, variable');
    end;

    [Test]
    [HandlerFunctions('HPartDocument')]
    procedure NextPartDocument_L_Run()
    var P: Page "LT PUC NPartDocument"; S: Text;
    begin
        Init();
        Log.Take();
        P.SetNum(7);
        P.LookupMode(true);
        CloseKind := 'Close';
        asserterror P.RunModal();
        S := Format(StrPos(GetLastErrorText(), 'has already been closed') > 0) + '|' + Log.Take() + '|';
        
        CloseKind := 'OK';
        S += Format(P.RunModal()) + '|' + Log.Take() + '|';
        S += Format(P.GetNum()) + '|' + Log.Take() + '|';
        Assert.AreEqual('Yes|I|OK|I|0||', S, 'already closed, log, variable');
    end;

    [Test]
    [HandlerFunctions('HPartDocument')]
    procedure NextPartDocument_P_Get()
    var P: Page "LT PUC NPartDocument"; S: Text;
    begin
        Init();
        Log.Take();
        P.SetNum(7);
        P.LookupMode(false);
        CloseKind := 'Close';
        asserterror P.RunModal();
        S := Format(StrPos(GetLastErrorText(), 'has already been closed') > 0) + '|' + Log.Take() + '|';
        S += Format(P.GetNum()) + '|' + Log.Take() + '|';
        CloseKind := 'OK';
        S += Format(P.RunModal()) + '|' + Log.Take() + '|';
        
        Assert.AreEqual('Yes|I|0|I|OK||', S, 'already closed, log, variable');
    end;

    [Test]
    [HandlerFunctions('HPartDocument')]
    procedure NextPartDocument_P_Run()
    var P: Page "LT PUC NPartDocument"; S: Text;
    begin
        Init();
        Log.Take();
        P.SetNum(7);
        P.LookupMode(false);
        CloseKind := 'Close';
        asserterror P.RunModal();
        S := Format(StrPos(GetLastErrorText(), 'has already been closed') > 0) + '|' + Log.Take() + '|';
        
        CloseKind := 'OK';
        S += Format(P.RunModal()) + '|' + Log.Take() + '|';
        S += Format(P.GetNum()) + '|' + Log.Take() + '|';
        Assert.AreEqual('Yes|I|OK|I|0||', S, 'already closed, log, variable');
    end;

    [ModalPageHandler]
    procedure HPartDocument(var Host: TestPage "LT PUC NPartDocument")
    begin
        if CloseKind = 'Close' then Host.Close() else Host.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('HPartListPlus')]
    procedure NextPartListPlus_L_Get()
    var P: Page "LT PUC NPartListPlus"; S: Text;
    begin
        Init();
        Log.Take();
        P.SetNum(7);
        P.LookupMode(true);
        CloseKind := 'Close';
        asserterror P.RunModal();
        S := Format(StrPos(GetLastErrorText(), 'has already been closed') > 0) + '|' + Log.Take() + '|';
        S += Format(P.GetNum()) + '|' + Log.Take() + '|';
        CloseKind := 'OK';
        S += Format(P.RunModal()) + '|' + Log.Take() + '|';
        
        Assert.AreEqual('Yes|I|0|I|OK||', S, 'already closed, log, variable');
    end;

    [Test]
    [HandlerFunctions('HPartListPlus')]
    procedure NextPartListPlus_L_Run()
    var P: Page "LT PUC NPartListPlus"; S: Text;
    begin
        Init();
        Log.Take();
        P.SetNum(7);
        P.LookupMode(true);
        CloseKind := 'Close';
        asserterror P.RunModal();
        S := Format(StrPos(GetLastErrorText(), 'has already been closed') > 0) + '|' + Log.Take() + '|';
        
        CloseKind := 'OK';
        S += Format(P.RunModal()) + '|' + Log.Take() + '|';
        S += Format(P.GetNum()) + '|' + Log.Take() + '|';
        Assert.AreEqual('Yes|I|OK|I|0||', S, 'already closed, log, variable');
    end;

    [Test]
    [HandlerFunctions('HPartListPlus')]
    procedure NextPartListPlus_P_Get()
    var P: Page "LT PUC NPartListPlus"; S: Text;
    begin
        Init();
        Log.Take();
        P.SetNum(7);
        P.LookupMode(false);
        CloseKind := 'Close';
        asserterror P.RunModal();
        S := Format(StrPos(GetLastErrorText(), 'has already been closed') > 0) + '|' + Log.Take() + '|';
        S += Format(P.GetNum()) + '|' + Log.Take() + '|';
        CloseKind := 'OK';
        S += Format(P.RunModal()) + '|' + Log.Take() + '|';
        
        Assert.AreEqual('Yes|I|0|I|OK||', S, 'already closed, log, variable');
    end;

    [Test]
    [HandlerFunctions('HPartListPlus')]
    procedure NextPartListPlus_P_Run()
    var P: Page "LT PUC NPartListPlus"; S: Text;
    begin
        Init();
        Log.Take();
        P.SetNum(7);
        P.LookupMode(false);
        CloseKind := 'Close';
        asserterror P.RunModal();
        S := Format(StrPos(GetLastErrorText(), 'has already been closed') > 0) + '|' + Log.Take() + '|';
        
        CloseKind := 'OK';
        S += Format(P.RunModal()) + '|' + Log.Take() + '|';
        S += Format(P.GetNum()) + '|' + Log.Take() + '|';
        Assert.AreEqual('Yes|I|OK|I|0||', S, 'already closed, log, variable');
    end;

    [ModalPageHandler]
    procedure HPartListPlus(var Host: TestPage "LT PUC NPartListPlus")
    begin
        if CloseKind = 'Close' then Host.Close() else Host.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('HPartWorksheet')]
    procedure NextPartWorksheet_L_Get()
    var P: Page "LT PUC NPartWorksheet"; S: Text;
    begin
        Init();
        Log.Take();
        P.SetNum(7);
        P.LookupMode(true);
        CloseKind := 'Close';
        asserterror P.RunModal();
        S := Format(StrPos(GetLastErrorText(), 'has already been closed') > 0) + '|' + Log.Take() + '|';
        S += Format(P.GetNum()) + '|' + Log.Take() + '|';
        CloseKind := 'OK';
        S += Format(P.RunModal()) + '|' + Log.Take() + '|';
        
        Assert.AreEqual('Yes|I|0|I|OK||', S, 'already closed, log, variable');
    end;

    [Test]
    [HandlerFunctions('HPartWorksheet')]
    procedure NextPartWorksheet_L_Run()
    var P: Page "LT PUC NPartWorksheet"; S: Text;
    begin
        Init();
        Log.Take();
        P.SetNum(7);
        P.LookupMode(true);
        CloseKind := 'Close';
        asserterror P.RunModal();
        S := Format(StrPos(GetLastErrorText(), 'has already been closed') > 0) + '|' + Log.Take() + '|';
        
        CloseKind := 'OK';
        S += Format(P.RunModal()) + '|' + Log.Take() + '|';
        S += Format(P.GetNum()) + '|' + Log.Take() + '|';
        Assert.AreEqual('Yes|I|OK|I|0||', S, 'already closed, log, variable');
    end;

    [Test]
    [HandlerFunctions('HPartWorksheet')]
    procedure NextPartWorksheet_P_Get()
    var P: Page "LT PUC NPartWorksheet"; S: Text;
    begin
        Init();
        Log.Take();
        P.SetNum(7);
        P.LookupMode(false);
        CloseKind := 'Close';
        asserterror P.RunModal();
        S := Format(StrPos(GetLastErrorText(), 'has already been closed') > 0) + '|' + Log.Take() + '|';
        S += Format(P.GetNum()) + '|' + Log.Take() + '|';
        CloseKind := 'OK';
        S += Format(P.RunModal()) + '|' + Log.Take() + '|';
        
        Assert.AreEqual('Yes|I|0|I|OK||', S, 'already closed, log, variable');
    end;

    [Test]
    [HandlerFunctions('HPartWorksheet')]
    procedure NextPartWorksheet_P_Run()
    var P: Page "LT PUC NPartWorksheet"; S: Text;
    begin
        Init();
        Log.Take();
        P.SetNum(7);
        P.LookupMode(false);
        CloseKind := 'Close';
        asserterror P.RunModal();
        S := Format(StrPos(GetLastErrorText(), 'has already been closed') > 0) + '|' + Log.Take() + '|';
        
        CloseKind := 'OK';
        S += Format(P.RunModal()) + '|' + Log.Take() + '|';
        S += Format(P.GetNum()) + '|' + Log.Take() + '|';
        Assert.AreEqual('Yes|I|OK|I|0||', S, 'already closed, log, variable');
    end;

    [ModalPageHandler]
    procedure HPartWorksheet(var Host: TestPage "LT PUC NPartWorksheet")
    begin
        if CloseKind = 'Close' then Host.Close() else Host.OK().Invoke();
    end;

    local procedure Init()
    var T: Record "LT PUC T";
    begin
        T.DeleteAll(); T."No" := 1; T.D := 'a'; T.Insert(); Commit();
    end;
}

page 97951 "LT PUC NNavPage"
{
    PageType = NavigatePage; SourceTable = "LT PUC T"; ModifyAllowed = false;
    layout { area(Content) { field(V; RowVar) { } field(N; Rec."No") { Editable = false; } field(D; Rec.D) { } } }
    var Menu: Integer; RowVar: Integer; Num: Integer; Log: Codeunit "LT PUC Log";
    trigger OnInit() begin Log.Add('I'); end;
    procedure SetNum(N: Integer) begin Num := N; end;
    procedure GetNum(): Integer begin exit(Num); end;
}

page 97952 "LT PUC NPartList"
{
    PageType = List; SourceTable = "LT PUC T"; 
    layout { area(Content) { field(N; Rec."No") { Editable = false; } part(Sub; "LT PUC Sub") { } } }
    var Menu: Integer; RowVar: Integer; Num: Integer; Log: Codeunit "LT PUC Log";
    trigger OnInit() begin Log.Add('I'); end;
    procedure SetNum(N: Integer) begin Num := N; end;
    procedure GetNum(): Integer begin exit(Num); end;
}

page 97953 "LT PUC NPartNavPage"
{
    PageType = NavigatePage; SourceTable = "LT PUC T"; 
    layout { area(Content) { field(N; Rec."No") { Editable = false; } part(Sub; "LT PUC Sub") { } } }
    var Menu: Integer; RowVar: Integer; Num: Integer; Log: Codeunit "LT PUC Log";
    trigger OnInit() begin Log.Add('I'); end;
    procedure SetNum(N: Integer) begin Num := N; end;
    procedure GetNum(): Integer begin exit(Num); end;
}

codeunit 96989 "LT PUC Next 2 Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT PUC Log"; CloseKind: Text;

    [Test]
    [HandlerFunctions('HNavigatePage')]
    procedure NextNavigatePage_L_Get()
    var P: Page "LT PUC NNavPage"; S: Text;
    begin
        Init();
        Log.Take();
        P.SetNum(7);
        P.LookupMode(true);
        CloseKind := 'Close';
        asserterror P.RunModal();
        S := Format(StrPos(GetLastErrorText(), 'has already been closed') > 0) + '|' + Log.Take() + '|';
        S += Format(P.GetNum()) + '|' + Log.Take() + '|';
        CloseKind := 'OK';
        S += Format(P.RunModal()) + '|' + Log.Take() + '|';
        
        Assert.AreEqual('Yes|I|0|I|OK||', S, 'already closed, log, variable');
    end;

    [Test]
    [HandlerFunctions('HNavigatePage')]
    procedure NextNavigatePage_L_Run()
    var P: Page "LT PUC NNavPage"; S: Text;
    begin
        Init();
        Log.Take();
        P.SetNum(7);
        P.LookupMode(true);
        CloseKind := 'Close';
        asserterror P.RunModal();
        S := Format(StrPos(GetLastErrorText(), 'has already been closed') > 0) + '|' + Log.Take() + '|';
        
        CloseKind := 'OK';
        S += Format(P.RunModal()) + '|' + Log.Take() + '|';
        S += Format(P.GetNum()) + '|' + Log.Take() + '|';
        Assert.AreEqual('Yes|I|OK|I|0||', S, 'already closed, log, variable');
    end;

    [Test]
    [HandlerFunctions('HNavigatePage')]
    procedure NextNavigatePage_P_Get()
    var P: Page "LT PUC NNavPage"; S: Text;
    begin
        Init();
        Log.Take();
        P.SetNum(7);
        P.LookupMode(false);
        CloseKind := 'Close';
        asserterror P.RunModal();
        S := Format(StrPos(GetLastErrorText(), 'has already been closed') > 0) + '|' + Log.Take() + '|';
        S += Format(P.GetNum()) + '|' + Log.Take() + '|';
        CloseKind := 'OK';
        S += Format(P.RunModal()) + '|' + Log.Take() + '|';
        
        Assert.AreEqual('Yes|I|0|I|OK||', S, 'already closed, log, variable');
    end;

    [Test]
    [HandlerFunctions('HNavigatePage')]
    procedure NextNavigatePage_P_Run()
    var P: Page "LT PUC NNavPage"; S: Text;
    begin
        Init();
        Log.Take();
        P.SetNum(7);
        P.LookupMode(false);
        CloseKind := 'Close';
        asserterror P.RunModal();
        S := Format(StrPos(GetLastErrorText(), 'has already been closed') > 0) + '|' + Log.Take() + '|';
        
        CloseKind := 'OK';
        S += Format(P.RunModal()) + '|' + Log.Take() + '|';
        S += Format(P.GetNum()) + '|' + Log.Take() + '|';
        Assert.AreEqual('Yes|I|OK|I|0||', S, 'already closed, log, variable');
    end;

    [ModalPageHandler]
    procedure HNavigatePage(var Host: TestPage "LT PUC NNavPage")
    begin
        if CloseKind = 'Close' then Host.Close() else Host.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('HPartList')]
    procedure NextPartList_L_Get()
    var P: Page "LT PUC NPartList"; S: Text;
    begin
        Init();
        Log.Take();
        P.SetNum(7);
        P.LookupMode(true);
        CloseKind := 'Close';
        asserterror P.RunModal();
        S := Format(StrPos(GetLastErrorText(), 'has already been closed') > 0) + '|' + Log.Take() + '|';
        S += Format(P.GetNum()) + '|' + Log.Take() + '|';
        CloseKind := 'OK';
        S += Format(P.RunModal()) + '|' + Log.Take() + '|';
        
        Assert.AreEqual('Yes|I|0|I|OK||', S, 'already closed, log, variable');
    end;

    [Test]
    [HandlerFunctions('HPartList')]
    procedure NextPartList_L_Run()
    var P: Page "LT PUC NPartList"; S: Text;
    begin
        Init();
        Log.Take();
        P.SetNum(7);
        P.LookupMode(true);
        CloseKind := 'Close';
        asserterror P.RunModal();
        S := Format(StrPos(GetLastErrorText(), 'has already been closed') > 0) + '|' + Log.Take() + '|';
        
        CloseKind := 'OK';
        S += Format(P.RunModal()) + '|' + Log.Take() + '|';
        S += Format(P.GetNum()) + '|' + Log.Take() + '|';
        Assert.AreEqual('Yes|I|OK|I|0||', S, 'already closed, log, variable');
    end;

    [Test]
    [HandlerFunctions('HPartList')]
    procedure NextPartList_P_Get()
    var P: Page "LT PUC NPartList"; S: Text;
    begin
        Init();
        Log.Take();
        P.SetNum(7);
        P.LookupMode(false);
        CloseKind := 'Close';
        asserterror P.RunModal();
        S := Format(StrPos(GetLastErrorText(), 'has already been closed') > 0) + '|' + Log.Take() + '|';
        S += Format(P.GetNum()) + '|' + Log.Take() + '|';
        CloseKind := 'OK';
        S += Format(P.RunModal()) + '|' + Log.Take() + '|';
        
        Assert.AreEqual('Yes|I|0|I|OK||', S, 'already closed, log, variable');
    end;

    [Test]
    [HandlerFunctions('HPartList')]
    procedure NextPartList_P_Run()
    var P: Page "LT PUC NPartList"; S: Text;
    begin
        Init();
        Log.Take();
        P.SetNum(7);
        P.LookupMode(false);
        CloseKind := 'Close';
        asserterror P.RunModal();
        S := Format(StrPos(GetLastErrorText(), 'has already been closed') > 0) + '|' + Log.Take() + '|';
        
        CloseKind := 'OK';
        S += Format(P.RunModal()) + '|' + Log.Take() + '|';
        S += Format(P.GetNum()) + '|' + Log.Take() + '|';
        Assert.AreEqual('Yes|I|OK|I|0||', S, 'already closed, log, variable');
    end;

    [ModalPageHandler]
    procedure HPartList(var Host: TestPage "LT PUC NPartList")
    begin
        if CloseKind = 'Close' then Host.Close() else Host.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('HPartNavigatePage')]
    procedure NextPartNavigatePage_L_Get()
    var P: Page "LT PUC NPartNavPage"; S: Text;
    begin
        Init();
        Log.Take();
        P.SetNum(7);
        P.LookupMode(true);
        CloseKind := 'Close';
        asserterror P.RunModal();
        S := Format(StrPos(GetLastErrorText(), 'has already been closed') > 0) + '|' + Log.Take() + '|';
        S += Format(P.GetNum()) + '|' + Log.Take() + '|';
        CloseKind := 'OK';
        S += Format(P.RunModal()) + '|' + Log.Take() + '|';
        
        Assert.AreEqual('Yes|I|0|I|OK||', S, 'already closed, log, variable');
    end;

    [Test]
    [HandlerFunctions('HPartNavigatePage')]
    procedure NextPartNavigatePage_L_Run()
    var P: Page "LT PUC NPartNavPage"; S: Text;
    begin
        Init();
        Log.Take();
        P.SetNum(7);
        P.LookupMode(true);
        CloseKind := 'Close';
        asserterror P.RunModal();
        S := Format(StrPos(GetLastErrorText(), 'has already been closed') > 0) + '|' + Log.Take() + '|';
        
        CloseKind := 'OK';
        S += Format(P.RunModal()) + '|' + Log.Take() + '|';
        S += Format(P.GetNum()) + '|' + Log.Take() + '|';
        Assert.AreEqual('Yes|I|OK|I|0||', S, 'already closed, log, variable');
    end;

    [Test]
    [HandlerFunctions('HPartNavigatePage')]
    procedure NextPartNavigatePage_P_Get()
    var P: Page "LT PUC NPartNavPage"; S: Text;
    begin
        Init();
        Log.Take();
        P.SetNum(7);
        P.LookupMode(false);
        CloseKind := 'Close';
        asserterror P.RunModal();
        S := Format(StrPos(GetLastErrorText(), 'has already been closed') > 0) + '|' + Log.Take() + '|';
        S += Format(P.GetNum()) + '|' + Log.Take() + '|';
        CloseKind := 'OK';
        S += Format(P.RunModal()) + '|' + Log.Take() + '|';
        
        Assert.AreEqual('Yes|I|0|I|OK||', S, 'already closed, log, variable');
    end;

    [Test]
    [HandlerFunctions('HPartNavigatePage')]
    procedure NextPartNavigatePage_P_Run()
    var P: Page "LT PUC NPartNavPage"; S: Text;
    begin
        Init();
        Log.Take();
        P.SetNum(7);
        P.LookupMode(false);
        CloseKind := 'Close';
        asserterror P.RunModal();
        S := Format(StrPos(GetLastErrorText(), 'has already been closed') > 0) + '|' + Log.Take() + '|';
        
        CloseKind := 'OK';
        S += Format(P.RunModal()) + '|' + Log.Take() + '|';
        S += Format(P.GetNum()) + '|' + Log.Take() + '|';
        Assert.AreEqual('Yes|I|OK|I|0||', S, 'already closed, log, variable');
    end;

    [ModalPageHandler]
    procedure HPartNavigatePage(var Host: TestPage "LT PUC NPartNavPage")
    begin
        if CloseKind = 'Close' then Host.Close() else Host.OK().Invoke();
    end;

    local procedure Init()
    var T: Record "LT PUC T";
    begin
        T.DeleteAll(); T."No" := 1; T.D := 'a'; T.Insert(); Commit();
    end;
}
