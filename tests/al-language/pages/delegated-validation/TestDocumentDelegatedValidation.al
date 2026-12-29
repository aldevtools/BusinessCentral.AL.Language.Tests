// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-opennew-method
// Scope: in-scope (Cloud-compatible)
// BC versions: 27.5, 28.5, 29.0
// Fixtures used: local Document pages, header and line tables, and a codeunit that looks up the saved header.
// A delegated lookup checks whether the Document header is stored before scan validation reaches the helper.
// BC 27.5, 28.5 and 29.0 find the saved header across the part, refresh and marker-read matrix.
// Text scans check when the header is saved with two linked parts, a row trigger, a prior read or a repeated scan.
// Controls cover an existing header, DelayedInsert and a field read without a scan.

codeunit 69839 "PAG Delegated Scan Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure TestPage_OpenNew_DelegatedValidationFindsStoredHeader()
    var
        Document: TestPage "PAG Delegated Scan Document";
    begin
        Initialize();

        Document.OpenNew();
        Document.Scan.Value('SCANNED');
        AssertStoredScan('DOC-01');
        Document.Close();
    end;

    [Test]
    procedure TestPage_OpenNew_DelegatedValidationWithUpdateFindsStoredHeader()
    var
        Document: TestPage "PAG Delegated Scan Refresh";
    begin
        Initialize();

        Document.OpenNew();
        if Document.Marker.Value() <> '' then
            Error('Expected the new header marker to be blank.');
        Document.Scan.Value('SCANNED');
        AssertStoredScan('DOC-01');
        Document.Close();
    end;

    [Test]
    procedure TestPage_OpenNew_DelegatedValidationWithPartsFindsStoredHeader()
    var
        Document: TestPage "PAG Delegated Scan Linked";
    begin
        Initialize();

        Document.OpenNew();
        Document.Scan.Value('SCANNED');
        AssertStoredScan('DOC-01');
        Document.Close();
    end;

    [Test]
    procedure TestPage_OpenNew_WithPartsAndFieldReadFindsStoredHeaderInValidation()
    var
        Document: TestPage "PAG Delegated Scan Linked";
    begin
        Initialize();

        Document.OpenNew();
        if Document.Marker.Value() <> '' then
            Error('Expected the new header marker to be blank.');
        Document.Scan.Value('SCANNED');
        AssertStoredScan('DOC-01');
        Document.Close();
    end;

    [Test]
    procedure TestPage_OpenEdit_DelegatedValidationUpdatesExistingHeader()
    var
        Header: Record "PAG Delegated Scan Header";
        Document: TestPage "PAG Delegated Scan Document";
    begin
        Initialize();

        Header."No." := 'EXISTING';
        Header.Payload := 'ORIGINAL';
        Header.Insert(true);
        Document.OpenEdit();
        Document.Scan.Value('SCANNED');
        AssertStoredScan('EXISTING');
        Document.Close();
    end;

    [Test]
    procedure TestPage_OpenNew_DelayedInsertDoesNotStoreHeaderBeforeValidation()
    var
        Document: TestPage "PAG Delegated Scan Delayed";
    begin
        Initialize();

        Document.OpenNew();
        asserterror Document.Scan.Value('SCANNED');
        if StrPos(GetLastErrorText(), 'Stored header was missing during validation.') = 0 then
            Error('Expected the delegated lookup to report a missing header. Got %1.', GetLastErrorText());
        Document.Close();
    end;

    local procedure Initialize()
    var
        Header: Record "PAG Delegated Scan Header";
        Line: Record "PAG Delegated Scan Line";
    begin
        Line.DeleteAll();
        Header.DeleteAll();
    end;

    local procedure AssertStoredScan(ExpectedNo: Code[20])
    var
        Header: Record "PAG Delegated Scan Header";
    begin
        Header.Get(ExpectedNo);
        if Header.Payload <> 'SCANNED' then
            Error('Expected the delegated validation to store SCANNED. Got %1.', Header.Payload);
        if Header.Count() <> 1 then
            Error('Expected exactly one stored header.');
    end;

    [Test]
    procedure TestPage_OpenNew_PlainMarkerRead_FindsStoredHeader()
    var
        Document: TestPage "PAG Delegated Scan Document";
    begin
        Initialize();

        Document.OpenNew();
        if Document.Marker.Value() <> '' then
            Error('Expected the new header marker to be blank.');
        Document.Scan.Value('SCANNED');
        AssertStoredScan('DOC-01');
        Document.Close();
    end;

    [Test]
    procedure TestPage_OpenNew_PlainMarkerTwice_FindsStoredHeader()
    var
        Document: TestPage "PAG Delegated Scan Document";
    begin
        Initialize();

        Document.OpenNew();
        if Document.Marker.Value() <> '' then
            Error('Expected the new header marker to be blank.');
        if Document.Marker.Value() <> '' then
            Error('Expected the second read to find a blank marker.');
        Document.Scan.Value('SCANNED');
        AssertStoredScan('DOC-01');
        Document.Close();
    end;

    [Test]
    procedure TestPage_OpenNew_RefreshDirect_FindsStoredHeader()
    var
        Document: TestPage "PAG Delegated Scan Refresh";
    begin
        Initialize();

        Document.OpenNew();
        Document.Scan.Value('SCANNED');
        AssertStoredScan('DOC-01');
        Document.Close();
    end;

    [Test]
    procedure TestPage_OpenNew_RefreshMarkerTwice_FindsStoredHeader()
    var
        Document: TestPage "PAG Delegated Scan Refresh";
    begin
        Initialize();

        Document.OpenNew();
        if Document.Marker.Value() <> '' then
            Error('Expected the new header marker to be blank.');
        if Document.Marker.Value() <> '' then
            Error('Expected the second read to find a blank marker.');
        Document.Scan.Value('SCANNED');
        AssertStoredScan('DOC-01');
        Document.Close();
    end;

    [Test]
    procedure TestPage_OpenNew_LinkedDirect_FindsStoredHeader()
    var
        Document: TestPage "PAG Delegated Scan Parts Only";
    begin
        Initialize();

        Document.OpenNew();
        Document.Scan.Value('SCANNED');
        AssertStoredScan('DOC-01');
        Document.Close();
    end;

    [Test]
    procedure TestPage_OpenNew_LinkedMarkerRead_FindsStoredHeader()
    var
        Document: TestPage "PAG Delegated Scan Parts Only";
    begin
        Initialize();

        Document.OpenNew();
        if Document.Marker.Value() <> '' then
            Error('Expected the new header marker to be blank.');
        Document.Scan.Value('SCANNED');
        AssertStoredScan('DOC-01');
        Document.Close();
    end;

    [Test]
    procedure TestPage_OpenNew_LinkedMarkerTwice_FindsStoredHeader()
    var
        Document: TestPage "PAG Delegated Scan Parts Only";
    begin
        Initialize();

        Document.OpenNew();
        if Document.Marker.Value() <> '' then
            Error('Expected the new header marker to be blank.');
        if Document.Marker.Value() <> '' then
            Error('Expected the second read to find a blank marker.');
        Document.Scan.Value('SCANNED');
        AssertStoredScan('DOC-01');
        Document.Close();
    end;

    [Test]
    procedure TestPage_OpenNew_LinkedRefreshMarkerTwice_FindsStoredHeader()
    var
        Document: TestPage "PAG Delegated Scan Linked";
    begin
        Initialize();

        Document.OpenNew();
        if Document.Marker.Value() <> '' then
            Error('Expected the new header marker to be blank.');
        if Document.Marker.Value() <> '' then
            Error('Expected the second read to find a blank marker.');
        Document.Scan.Value('SCANNED');
        AssertStoredScan('DOC-01');
        Document.Close();
    end;

    [Test]
    procedure TestPage_OpenNew_KeyRead_FindsStoredHeader()
    var
        Document: TestPage "PAG Delegated Scan Document";
    begin
        Initialize();

        Document.OpenNew();
        if Document.DocumentNo.Value() <> '' then
            Error('Expected the draft key to be blank before validation.');
        Document.Scan.Value('SCANNED');
        AssertStoredScan('DOC-01');
        Document.Close();
    end;

    [Test]
    procedure TestPage_OpenNew_ScanFromTestHelper_FindsStoredHeader()
    var
        Document: TestPage "PAG Delegated Scan Document";
    begin
        Initialize();

        Document.OpenNew();
        ScanFromHelper(Document);
        AssertStoredScan('DOC-01');
        Document.Close();
    end;

    [Test]
    procedure TestPage_RunObjectCreateTrapped_ScanFindsStoredHeader()
    var
        Line: Record "PAG Delegated Scan Line";
        Launcher: TestPage "PAG Delegated Scan Launcher";
        Document: TestPage "PAG Delegated Scan Document";
    begin
        Initialize();

        Line."Header No." := 'LAUNCHER';
        Line."Line No." := 1;
        Line.Insert();
        Launcher.OpenView();
        Document.Trap();
        Launcher.CreateDocument.Invoke();
        Document.Scan.Value('SCANNED');
        AssertStoredScan('DOC-01');
        Document.Close();
        Launcher.Close();
    end;

    [Test]
    procedure TestPage_OpenNew_BlankScan_StoresOneHeader()
    var
        Header: Record "PAG Delegated Scan Header";
        Document: TestPage "PAG Delegated Scan Document";
    begin
        Initialize();

        Document.OpenNew();
        Document.Scan.Value('');
        if Header.Count() <> 1 then
            Error('Expected one stored header after typing a blank scan. Got %1.', Header.Count());
        Document.Close();
    end;

    local procedure ScanFromHelper(var Document: TestPage "PAG Delegated Scan Document")
    begin
        Document.Scan.Value('SCANNED');
    end;

    [Test]
    procedure TestPage_OpenNew_TextScanStoresHeader()
    // CLAIM: A Text scan on the plain Document stores the new header on validation.
    var
        Document: TestPage "PAG Scan Plain Text";
    begin
        Initialize();

        Document.OpenNew();
        Document.Scan.Value('  SCANNED  ');
        AssertStoredScan('DOC-01');
        Document.Close();
    end;

    [Test]
    procedure TestPage_OpenNew_TwinListsScanStoresHeader()
    // CLAIM: With two linked lists the first scan stores the new header.
    var
        Document: TestPage "PAG Scan Twin Lists";
    begin
        Initialize();

        Document.OpenNew();
        Document.Scan.Value('  SCANNED  ');
        AssertStoredScan('DOC-01');
        Document.Close();
    end;

    [Test]
    procedure TestPage_OpenNew_TwinListsAndRowHookScanStoresHeader()
    // CLAIM: With two linked lists and a row hook the first scan stores the new header.
    var
        Document: TestPage "PAG Scan Row Hook";
    begin
        Initialize();

        Document.OpenNew();
        Document.Scan.Value('  SCANNED  ');
        AssertStoredScan('DOC-01');
        Document.Close();
    end;

    [Test]
    procedure TestPage_OpenNew_RowHookReadBeforeScanStoresHeader()
    // CLAIM: Reading the blank draft key before scanning still allows the scan to store the header.
    var
        Document: TestPage "PAG Scan Row Hook";
    begin
        Initialize();

        Document.OpenNew();
        if Document.DocumentNo.Value() <> '' then
            Error('Expected the draft key to be blank before the scan.');
        Document.Scan.Value('  SCANNED  ');
        AssertStoredScan('DOC-01');
        Document.Close();
    end;

    [Test]
    procedure TestPage_OpenNew_ScanCreatesHeaderAlongsideExistingHeader()
    // CLAIM: Scanning adds a new header alongside the unrelated row.
    var
        Header: Record "PAG Delegated Scan Header";
        Line: Record "PAG Delegated Scan Line";
        Document: TestPage "PAG Scan Row Hook";
    begin
        Initialize();

        Header."No." := 'OTHER';
        Header.Payload := 'UNRELATED';
        Header.Insert(true);
        Line."Header No." := Header."No.";
        Line."Line No." := 1;
        Line.Insert();

        Document.OpenNew();
        Document.Scan.Value('  SCANNED  ');
        Header.Get('DOC-01');
        Header.TestField(Payload, 'SCANNED');
        Header.Get('OTHER');
        Header.TestField(Payload, 'UNRELATED');
        if Header.Count() <> 2 then
            Error('Expected only the unrelated header and the new header.');
        Document.Close();
    end;

    [Test]
    procedure TestPage_OpenNew_SecondScanUpdatesSameStoredHeader()
    // CLAIM: The second scan updates the same stored header and leaves the header count at one.
    var
        Header: Record "PAG Delegated Scan Header";
        Document: TestPage "PAG Scan Row Hook";
    begin
        Initialize();

        Document.OpenNew();
        Document.Scan.Value('  SCANNED  ');
        AssertStoredScan('DOC-01');
        Document.Scan.Value('  SECOND  ');
        Header.Get('DOC-01');
        Header.TestField(Payload, 'SECOND');
        if Header.Count() <> 1 then
            Error('Expected the second scan to update the same header.');
        Document.Close();
    end;

    [Test]
    procedure TestPage_OpenEdit_TwinListsRowHook_UpdatesExistingHeader()
    // CLAIM: Opening the row hook page for edit applies the scan to the existing header.
    var
        Header: Record "PAG Delegated Scan Header";
        Document: TestPage "PAG Scan Row Hook";
    begin
        Initialize();

        Header."No." := 'EXISTING';
        Header.Payload := 'ORIGINAL';
        Header.Insert(true);

        Document.OpenEdit();
        Document.Scan.Value('  SCANNED  ');
        AssertStoredScan('EXISTING');
        Document.Close();
    end;

    [Test]
    procedure TestPage_OpenNew_DelayedTwinListsScanReportsMissingHeader()
    // CLAIM: Delayed insertion leaves the header missing when the scan validates.
    var
        Document: TestPage "PAG Scan Delayed Twins";
    begin
        Initialize();

        Document.OpenNew();
        asserterror Document.Scan.Value('  SCANNED  ');
        if StrPos(GetLastErrorText(), 'Stored header was missing during validation.') = 0 then
            Error('Expected the delegated lookup to report a missing header. Got %1.', GetLastErrorText());
        Document.Close();
    end;

    [Test]
    procedure TestPage_OpenNew_TwinListsRowHookRead_LeavesHeaderUnsaved()
    // CLAIM: Reading the key on the row hook page without scanning leaves the header unsaved.
    var
        Header: Record "PAG Delegated Scan Header";
        Document: TestPage "PAG Scan Row Hook";
    begin
        Initialize();

        Document.OpenNew();
        if Document.DocumentNo.Value() <> '' then
            Error('Expected a blank key on the new header.');
        if not Header.IsEmpty() then
            Error('Expected the header to remain unsaved until the scan.');
        Document.Close();
    end;
}
