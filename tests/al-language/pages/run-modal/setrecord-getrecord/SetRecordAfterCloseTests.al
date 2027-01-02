// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-setrecord-method
// Scope: in-scope (Cloud). TestPage in a ModalPageHandler and a PageHandler.
// Fixtures used: SetRecordGetRecordObjects.al, Library Assert.
// Area: SetRecord on a page variable whose page has closed, then GetRecord or a second RunModal.
// Test name = <page kind>_<how the handler left>_<what SetRecord gets after it>.
// Measured on BC 27.5, 28.5 and 29.0, same values on all three.
// local object: the page shapes are what the tests check
// BC versions: 27.5, 28.5, 29.0

codeunit 94704 "SGR After Close Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Data: Codeunit "SGR Data";
        Step: Text;
        Seen: Text;

    local procedure Check(Expected: Text; Actual: Text)
    begin
        Assert.AreEqual(Expected, Actual, 'BC value');
    end;

    local procedure Change(var R: Record "SGR Row"; What: Text)
    begin
        case What of
            'Name':
                R.Name := 'later';
            'OtherRow':
                begin
                    R.Get('B');
                    R.Name := 'laterB';
                end;
            'Unstored':
                begin
                    R."Code" := 'Q';
                    R.Name := 'laterQ';
                end;
        end;
    end;

    // Cl: 'ok' or 'cancel'. A modal page without LookupMode has no Cancel action. Then_: 'Get' reads with GetRecord, 'Run' runs the page again first.
    local procedure Card(Lookup: Boolean; Cl: Text; What: Text; Then_: Text): Text
    var
        R: Record "SGR Row";
        Other: Record "SGR Row";
        Pg: Page "SGR Card";
        A: Action;
        Result: Text;
    begin
        Data.Rows(R, 'AB');
        Seen := '-';
        Pg.SetTableView(R);
        Step := Cl;
        Pg.LookupMode(Lookup);
        A := Pg.RunModal();
        Result := Format(A);
        Change(R, What);
        Pg.SetRecord(R);
        if Then_ = 'Run' then begin
            Step := 'read';
            Pg.LookupMode(true);
            A := Pg.RunModal();
            Result += ';shown=' + Seen;
        end;
        Pg.GetRecord(Other);
        exit(Result + ';got=' + Data.Show(Other));
    end;

    local procedure List(Lookup: Boolean; Cl: Text; What: Text; Then_: Text): Text
    var
        R: Record "SGR Row";
        Other: Record "SGR Row";
        Pg: Page "SGR List";
        A: Action;
        Result: Text;
    begin
        Data.Rows(R, 'AB');
        Seen := '-';
        Pg.SetTableView(R);
        Step := Cl;
        Pg.LookupMode(Lookup);
        A := Pg.RunModal();
        Result := Format(A);
        Change(R, What);
        Pg.SetRecord(R);
        if Then_ = 'Run' then begin
            Step := 'read';
            Pg.LookupMode(true);
            A := Pg.RunModal();
            Result += ';shown=' + Seen;
        end;
        Pg.GetRecord(Other);
        exit(Result + ';got=' + Data.Show(Other));
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure Card_Ok_Name()
    begin
        // [SCENARIO] Card closed by OK, SetRecord with a new name: GetRecord gives the record set.
        Check('OK;got=A/later/C/3', Card(false, 'ok', 'Name', 'Get'));
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure Card_LookupOk_Name()
    begin
        // [SCENARIO] Lookup card closed by OK, SetRecord with a new name: GetRecord gives the record set.
        Check('LookupOK;got=A/later/C/3', Card(true, 'ok', 'Name', 'Get'));
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure Card_LookupCancel_Name_RunAgain()
    begin
        // [SCENARIO] Cancelled card, SetRecord, a second RunModal: the page and GetRecord have the stored name.
        Check('LookupCancel;shown=A/storedA;got=A/storedA/C/3', Card(true, 'cancel', 'Name', 'Run'));
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure Card_LookupCancel_OtherRow()
    begin
        // [SCENARIO] Cancelled card, SetRecord with another row: GetRecord gives that record.
        Check('LookupCancel;got=B/laterB/C/3', Card(true, 'cancel', 'OtherRow', 'Get'));
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure Card_LookupCancel_Unstored()
    begin
        // [SCENARIO] Cancelled card, SetRecord with a row that is not stored: GetRecord gives that record.
        Check('LookupCancel;got=Q/laterQ/C/3', Card(true, 'cancel', 'Unstored', 'Get'));
    end;

    [Test]
    [HandlerFunctions('HandleList')]
    procedure List_LookupCancel_Name()
    begin
        // [SCENARIO] Cancelled list, SetRecord with a new name: GetRecord gives the record set.
        Check('LookupCancel;got=A/later/C/3', List(true, 'cancel', 'Name', 'Get'));
    end;

    [Test]
    [HandlerFunctions('HandleList')]
    procedure List_Ok_Name()
    begin
        // [SCENARIO] List closed by OK, SetRecord with a new name: GetRecord gives the record set.
        Check('OK;got=A/later/C/3', List(false, 'ok', 'Name', 'Get'));
    end;

    [Test]
    [HandlerFunctions('HandleList')]
    procedure List_LookupOk_Name()
    begin
        // [SCENARIO] Lookup list closed by OK, SetRecord with a new name: GetRecord gives the record set.
        Check('LookupOK;got=A/later/C/3', List(true, 'ok', 'Name', 'Get'));
    end;

    [Test]
    [HandlerFunctions('HandleList')]
    procedure List_LookupCancel_Name_RunAgain()
    begin
        // [SCENARIO] Cancelled list, SetRecord, a second RunModal: the page and GetRecord have the stored name.
        Check('LookupCancel;shown=A/storedA;got=A/storedA/C/3', List(true, 'cancel', 'Name', 'Run'));
    end;

    [Test]
    [HandlerFunctions('HandleList')]
    procedure List_LookupCancel_OtherRow()
    begin
        // [SCENARIO] Cancelled list, SetRecord with another row: GetRecord gives that record.
        Check('LookupCancel;got=B/laterB/C/3', List(true, 'cancel', 'OtherRow', 'Get'));
    end;

    [Test]
    [HandlerFunctions('HandleList')]
    procedure List_LookupCancel_Unstored()
    begin
        // [SCENARIO] Cancelled list, SetRecord with a row that is not stored: GetRecord gives that record.
        Check('LookupCancel;got=Q/laterQ/C/3', List(true, 'cancel', 'Unstored', 'Get'));
    end;

    [Test]
    [HandlerFunctions('HandleRunList')]
    procedure List_Run_Name()
    var
        R: Record "SGR Row";
        Other: Record "SGR Row";
        Pg: Page "SGR List";
    begin
        // [SCENARIO] List run by Run and closed, SetRecord with a new name: GetRecord gives the record set.
        Data.Rows(R, 'AB');
        Pg.SetTableView(R);
        Pg.Run();
        Change(R, 'Name');
        Pg.SetRecord(R);
        Pg.GetRecord(Other);
        Check('A/later/C/3', Data.Show(Other));
    end;

    [ModalPageHandler]
    procedure HandleCard(var P: TestPage "SGR Card")
    begin
        case Step of
            'ok':
                P.OK().Invoke();
            'read':
                begin
                    Seen := P."Code".Value() + '/' + P.Name.Value();
                    P.Cancel().Invoke();
                end;
            else
                P.Cancel().Invoke();
        end;
    end;

    [ModalPageHandler]
    procedure HandleList(var P: TestPage "SGR List")
    begin
        case Step of
            'ok':
                P.OK().Invoke();
            'read':
                begin
                    Seen := P."Code".Value() + '/' + P.Name.Value();
                    P.Cancel().Invoke();
                end;
            else
                P.Cancel().Invoke();
        end;
    end;

    [PageHandler]
    procedure HandleRunList(var P: TestPage "SGR List")
    begin
        P.Close();
    end;
}
