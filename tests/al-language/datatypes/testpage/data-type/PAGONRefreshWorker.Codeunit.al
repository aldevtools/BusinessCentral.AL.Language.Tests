// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/devenv-testing-pages
// Scope: in-scope (Cloud-compatible)
// Fixtures used: local behavior-defining objects
// BC versions: 27, 28, 29
// Matrix: 0, 1, 2 and 257 PackageCode assertions, a Description assertion, scans without drilldown,
// reads and assertions on all host controls, writes and First with 1, 2 and 257 headers before drilldown.
// Not measured: Other page types, custom navigation, propagation modes, and SetValue on the scan variable.

// local object: the saved Document, linked CardPart, layout extension and scan control are the measured shape.
table 59060 "PAG ON Refresh Header"
{
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Description; Text[50]) { }
        field(3; "Package Code"; Code[20]) { }
        field(4; "Scanned Package"; Code[20]) { }
        field(5; "Last Scan"; Text[50]) { }
    }
    keys { key(PK; "No.") { } }
    trigger OnInsert()
    begin
        if "No." = '' then
            "No." := 'AUTO';
        "Package Code" := 'FIRST';
    end;
}

// local object: the saved Document, linked CardPart, layout extension and scan control are the measured shape.
table 59061 "PAG ON Refresh Line"
{
    fields { field(1; "Header No."; Code[20]) { } field(2; "Line No."; Integer) { } }
    keys { key(PK; "Header No.", "Line No.") { } }
}

// local object: the saved Document, linked CardPart, layout extension and scan control are the measured shape.
page 59061 "PAG ON Refresh Lines"
{
    PageType = ListPart;
    SourceTable = "PAG ON Refresh Line";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }
}

// local object: the saved Document, linked CardPart, layout extension and scan control are the measured shape.
page 59060 "PAG ON Refresh Document"
{
    PageType = Document;
    SourceTable = "PAG ON Refresh Header";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
                field(PackageCode; Rec."Package Code") { ApplicationArea = All; }
                field(Description; Rec.Description) { ApplicationArea = All; }
                field(Scan; ScanText)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        ValidateScan();
                        CurrPage.Update(false);
                    end;
                }
            }
            part(FirstLines; "PAG ON Refresh Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Header No." = field("No.");
            }
            part(PackageActions; "PAG ON Refresh Actions")
            {
                ApplicationArea = All;
                SubPageLink = "No." = field("No.");
                UpdatePropagation = Both;
            }
            part(SecondLines; "PAG ON Refresh Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Header No." = field("No.");
            }
        }
    }
    trigger OnAfterGetCurrRecord()
    begin
        CurrentDescription := Rec.Description;
    end;
    var
        ScanText: Text;
        CurrentDescription: Text[50];
    local procedure ValidateScan()
    var
        Worker: Codeunit "PAG ON Refresh Worker";
    begin
        Worker.ApplyScan(Rec, ScanText);
        ScanText := '';
        CurrPage.Update(false);
    end;
}

// local object: the saved Document, linked CardPart, layout extension and scan control are the measured shape.
page 59062 "PAG ON Refresh Actions"
{
    PageType = CardPart;
    SourceTable = "PAG ON Refresh Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            cuegroup(Commands)
            {
                field(NewPackage; Count)
                {
                    ApplicationArea = All;

                    trigger OnDrillDown()
                    var
                        Header: Record "PAG ON Refresh Header";
                    begin
                        Rec.FilterGroup(4);
                        Header.Get(Rec.GetRangeMax("No."));
                        Rec.FilterGroup(0);
                        Header."Package Code" := 'SECOND';
                        Header.Modify(true);
                        CurrPage.Update(false);
                    end;
                }
            }
        }
    }

    var
        Count: Integer;
}

// local object: the saved Document, linked CardPart, layout extension and scan control are the measured shape.
pageextension 59060 "PAG ON Refresh Layout" extends "PAG ON Refresh Document"
{
    layout
    {
        addlast(General)
        {
            field(ScannedPackage; Rec."Scanned Package") { ApplicationArea = All; }
        }
    }
}

// local object: the saved Document, linked CardPart, layout extension and scan control are the measured shape.
codeunit 59060 "PAG ON Refresh Worker"
{
    procedure ApplyScan(var Header: Record "PAG ON Refresh Header"; ScanText: Text)
    begin
        Header."Last Scan" := CopyStr(ScanText, 1, MaxStrLen(Header."Last Scan"));
        Header."Scanned Package" := Header."Package Code";
        Header.Modify();
    end;
}

// local object: the saved Document, linked CardPart, layout extension and scan control are the measured shape.
codeunit 59061 "PAG OpenNew Drilldown Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure LinkedDrilldownRefreshesHostBeforeValueWrite()
    var
        Document: TestPage "PAG ON Refresh Document";
        Header: Record "PAG ON Refresh Header";
    begin
        Initialize();
        // [GIVEN] A stored document opened with OpenNew and displaying the first package.
        OpenSavedDocument(Document);
        Document.Scan.Value('ORDER-1');
        Document.PackageCode.AssertEquals('FIRST');

        // [WHEN] The part saves a second package and the host validates a variable's Value write.
        Document.PackageActions.NewPackage.DrillDown();
        Header.Get('HOST');
        Header.TestField("Package Code", 'SECOND');
        Document.Scan.Value('ORDER-2');

        // [THEN] The worker uses the newly stored package.
        Header.Get('HOST');
        Header.TestField("Last Scan", 'ORDER-2');
        Header.TestField("Scanned Package", 'SECOND');
        Document.Close();
    end;

    [Test]
    procedure ValueWriteWithoutDrilldownUsesInitialPackage()
    var
        Document: TestPage "PAG ON Refresh Document";
        Header: Record "PAG ON Refresh Header";
    begin
        Initialize();
        // [GIVEN] The first scan used the document's initial package.
        OpenSavedDocument(Document);
        Document.Scan.Value('ORDER-1');

        // [WHEN] A second scan validates without a part drilldown.
        Document.Scan.Value('ORDER-2');

        // [THEN] The worker uses the original package.
        Header.Get('HOST');
        Header.TestField("Last Scan", 'ORDER-2');
        Header.TestField("Package Code", 'FIRST');
        Header.TestField("Scanned Package", 'FIRST');
        Document.Close();
    end;

    local procedure OpenSavedDocument(var Document: TestPage "PAG ON Refresh Document")
    var
        Header: Record "PAG ON Refresh Header";
    begin
        Document.OpenNew();
        Document.No.SetValue('HOST');
        Document.Description.SetValue('READY');
        Header.Get('HOST');
    end;

    local procedure Initialize()
    var
        Header: Record "PAG ON Refresh Header";
        Line: Record "PAG ON Refresh Line";
    begin
        Line.DeleteAll();
        Header.DeleteAll();
    end;

    [Test]
    procedure Scan_NoCallBeforeDrilldown_UsesSecondPackage()
    // CLAIM: Calling drilldown immediately lets ORDER-2 use SECOND.
    var
        Document: TestPage "PAG ON Refresh Document";
    begin
        Initialize();
        StartScan(Document);

        CheckScanAfterDrilldown(Document, 'SECOND');
    end;

    [Test]
    procedure Scan_TwoPackageAssertions_UsesSecondPackage()
    // CLAIM: Asserting PackageCode twice before drilldown lets ORDER-2 use SECOND.
    var
        Document: TestPage "PAG ON Refresh Document";
    begin
        Initialize();
        StartScan(Document);
        Document.PackageCode.AssertEquals('FIRST');
        Document.PackageCode.AssertEquals('FIRST');
        CheckScanAfterDrilldown(Document, 'SECOND');
    end;

    [Test]
    procedure Scan_257PackageAssertions_UsesSecondPackage()
    // CLAIM: Asserting PackageCode 257 times before drilldown lets ORDER-2 use SECOND.
    var
        Document: TestPage "PAG ON Refresh Document";
        Index: Integer;
    begin
        Initialize();
        StartScan(Document);
        for Index := 1 to 257 do
            Document.PackageCode.AssertEquals('FIRST');
        CheckScanAfterDrilldown(Document, 'SECOND');
    end;

    [Test]
    procedure Scan_DescriptionAssertion_UsesSecondPackage()
    // CLAIM: Asserting Description before drilldown lets ORDER-2 use SECOND.
    var
        Document: TestPage "PAG ON Refresh Document";
    begin
        Initialize();
        StartScan(Document);
        Document.Description.AssertEquals('READY');
        CheckScanAfterDrilldown(Document, 'SECOND');
    end;

    [Test]
    procedure Scan_1ScanReads_UsesSecondPackage()
    // CLAIM: 1 Scan read leaves the second scan on SECOND after drilldown.
    begin
        Initialize();
        CheckFieldReads(false, true, 1);
    end;

    [Test]
    procedure Scan_AssertThen1ScanReads_UsesSecondPackage()
    // CLAIM: After the package assertion, 1 Scan read leaves the second scan on SECOND after drilldown.
    begin
        Initialize();
        CheckFieldReads(true, true, 1);
    end;

    [Test]
    procedure Scan_2ScanReads_UsesSecondPackage()
    // CLAIM: 2 Scan reads leave the second scan on SECOND after drilldown.
    begin
        Initialize();
        CheckFieldReads(false, true, 2);
    end;

    [Test]
    procedure Scan_AssertThen2ScanReads_UsesSecondPackage()
    // CLAIM: After the package assertion, 2 Scan reads leave the second scan on SECOND after drilldown.
    begin
        Initialize();
        CheckFieldReads(true, true, 2);
    end;

    [Test]
    procedure Scan_256ScanReads_UsesSecondPackage()
    // CLAIM: 256 Scan reads leave the second scan on SECOND after drilldown.
    begin
        Initialize();
        CheckFieldReads(false, true, 256);
    end;

    [Test]
    procedure Scan_AssertThen256ScanReads_UsesSecondPackage()
    // CLAIM: After the package assertion, 256 Scan reads leave the second scan on SECOND after drilldown.
    begin
        Initialize();
        CheckFieldReads(true, true, 256);
    end;

    [Test]
    procedure Scan_257ScanReads_UsesSecondPackage()
    // CLAIM: 257 Scan reads leave the second scan on SECOND after drilldown.
    begin
        Initialize();
        CheckFieldReads(false, true, 257);
    end;

    [Test]
    procedure Scan_AssertThen257ScanReads_UsesSecondPackage()
    // CLAIM: After the package assertion, 257 Scan reads leave the second scan on SECOND after drilldown.
    begin
        Initialize();
        CheckFieldReads(true, true, 257);
    end;

    [Test]
    procedure Scan_1DescriptionReads_UsesSecondPackage()
    // CLAIM: 1 Description read leaves the second scan on SECOND after drilldown.
    begin
        Initialize();
        CheckFieldReads(false, false, 1);
    end;

    [Test]
    procedure Scan_AssertThen1DescriptionReads_UsesSecondPackage()
    // CLAIM: After the package assertion, 1 Description read leaves the second scan on SECOND after drilldown.
    begin
        Initialize();
        CheckFieldReads(true, false, 1);
    end;

    [Test]
    procedure Scan_2DescriptionReads_UsesSecondPackage()
    // CLAIM: 2 Description reads leave the second scan on SECOND after drilldown.
    begin
        Initialize();
        CheckFieldReads(false, false, 2);
    end;

    [Test]
    procedure Scan_AssertThen2DescriptionReads_UsesSecondPackage()
    // CLAIM: After the package assertion, 2 Description reads leave the second scan on SECOND after drilldown.
    begin
        Initialize();
        CheckFieldReads(true, false, 2);
    end;

    [Test]
    procedure Scan_256DescriptionReads_UsesSecondPackage()
    // CLAIM: 256 Description reads leave the second scan on SECOND after drilldown.
    begin
        Initialize();
        CheckFieldReads(false, false, 256);
    end;

    [Test]
    procedure Scan_AssertThen256DescriptionReads_UsesSecondPackage()
    // CLAIM: After the package assertion, 256 Description reads leave the second scan on SECOND after drilldown.
    begin
        Initialize();
        CheckFieldReads(true, false, 256);
    end;

    [Test]
    procedure Scan_257DescriptionReads_UsesSecondPackage()
    // CLAIM: 257 Description reads leave the second scan on SECOND after drilldown.
    begin
        Initialize();
        CheckFieldReads(false, false, 257);
    end;

    [Test]
    procedure Scan_AssertThen257DescriptionReads_UsesSecondPackage()
    // CLAIM: After the package assertion, 257 Description reads leave the second scan on SECOND after drilldown.
    begin
        Initialize();
        CheckFieldReads(true, false, 257);
    end;

    [Test]
    procedure Scan_DescriptionValueBeforeDrilldown_KeepsFirstPackage()
    // CLAIM: After Description.Value, drilldown stores SECOND but ORDER-2 uses and stores FIRST.
    var
        Document: TestPage "PAG ON Refresh Document";
    begin
        Initialize();
        StartScan(Document);
        Document.PackageCode.AssertEquals('FIRST');
        Document.Description.Value('CHANGED');
        CheckScanAfterDescriptionWrite(Document);
    end;

    [Test]
    procedure Scan_DescriptionSetValueBeforeDrilldown_KeepsFirstPackage()
    // CLAIM: After Description.SetValue, drilldown stores SECOND but ORDER-2 uses and stores FIRST.
    var
        Document: TestPage "PAG ON Refresh Document";
    begin
        Initialize();
        StartScan(Document);
        Document.PackageCode.AssertEquals('FIRST');
        Document.Description.SetValue('CHANGED');
        CheckScanAfterDescriptionWrite(Document);
    end;

    [Test]
    procedure Scan_FirstBeforeDrilldown_UsesSecondPackage()
    // CLAIM: Calling First after the package assertion lets ORDER-2 use SECOND.
    var
        Document: TestPage "PAG ON Refresh Document";
    begin
        Initialize();
        StartScan(Document);
        Document.PackageCode.AssertEquals('FIRST');
        Document.First();
        CheckScanAfterDrilldown(Document, 'SECOND');
    end;

    [Test]
    procedure Scan_ReadsWithoutDrilldown_KeepFirstPackage()
    // CLAIM: Without drilldown, the worker applies ORDER-2 to FIRST after both assertions.
    var
        Document: TestPage "PAG ON Refresh Document";
        Header: Record "PAG ON Refresh Header";
    begin
        Initialize();
        StartScan(Document);
        Document.PackageCode.AssertEquals('FIRST');
        Document.Description.AssertEquals('READY');
        Document.Scan.Value('ORDER-2');

        Header.Get('HOST');
        Header.TestField("Last Scan", 'ORDER-2');
        Header.TestField("Package Code", 'FIRST');
        Header.TestField("Scanned Package", 'FIRST');
        Document.Close();
    end;

    local procedure StartScan(var Document: TestPage "PAG ON Refresh Document")
    begin
        OpenSavedDocument(Document);
        Document.Scan.Value('ORDER-1');
    end;

    local procedure CheckFieldReads(AssertFirst: Boolean; ReadScan: Boolean; ReadCount: Integer)
    var
        Document: TestPage "PAG ON Refresh Document";
        Index: Integer;
        Observed: Text;
        Expected: Text;
    begin
        StartScan(Document);
        if AssertFirst then
            Document.PackageCode.AssertEquals('FIRST');
        if not ReadScan then
            Expected := 'READY';
        for Index := 1 to ReadCount do begin
            if ReadScan then
                Observed := Document.Scan.Value()
            else
                Observed := Document.Description.Value();
            if Observed <> Expected then
                Error('Read %1 returned "%2", expected "%3".', Index, Observed, Expected);
        end;
        CheckScanAfterDrilldown(Document, 'SECOND');
    end;

    local procedure CheckScanAfterDescriptionWrite(var Document: TestPage "PAG ON Refresh Document")
    var
        Header: Record "PAG ON Refresh Header";
    begin
        Document.PackageActions.NewPackage.DrillDown();
        Header.Get('HOST');
        Header.TestField("Package Code", 'SECOND');
        Header.TestField("Last Scan", 'ORDER-1');

        Document.Scan.Value('ORDER-2');
        Header.Get('HOST');
        Header.TestField("Last Scan", 'ORDER-2');
        Header.TestField("Package Code", 'FIRST');
        Header.TestField("Scanned Package", 'FIRST');
        Document.Close();
    end;

    local procedure CheckScanAfterDrilldown(var Document: TestPage "PAG ON Refresh Document"; Expected: Code[20])
    var
        Header: Record "PAG ON Refresh Header";
    begin
        Document.PackageActions.NewPackage.DrillDown();
        Document.Scan.Value('ORDER-2');

        Header.Get('HOST');
        Header.TestField("Last Scan", 'ORDER-2');
        Header.TestField("Scanned Package", Expected);
        Document.Close();
    end;

    [Test]
    procedure Scan_NoFieldRead_UsesSecondPackage()
    // CLAIM: Reading the No. field before drilldown lets ORDER-2 use SECOND.
    var
        Document: TestPage "PAG ON Refresh Document";
    begin
        Initialize();
        StartScan(Document);
        if Document.No.Value() <> 'HOST' then
            Error('Expected No to show HOST after the first scan.');
        CheckScanAfterDrilldown(Document, 'SECOND');
    end;

    [Test]
    procedure Scan_PackageCodeRead_UsesSecondPackage()
    // CLAIM: Reading PackageCode before drilldown lets ORDER-2 use SECOND.
    var
        Document: TestPage "PAG ON Refresh Document";
    begin
        Initialize();
        StartScan(Document);
        if Document.PackageCode.Value() <> 'FIRST' then
            Error('Expected PackageCode to show FIRST after the first scan.');
        CheckScanAfterDrilldown(Document, 'SECOND');
    end;

    [Test]
    procedure Scan_ScannedPackageRead_UsesSecondPackage()
    // CLAIM: Reading ScannedPackage before drilldown lets ORDER-2 use SECOND.
    var
        Document: TestPage "PAG ON Refresh Document";
    begin
        Initialize();
        StartScan(Document);
        if Document.ScannedPackage.Value() <> 'FIRST' then
            Error('Expected ScannedPackage to show FIRST after the first scan.');
        CheckScanAfterDrilldown(Document, 'SECOND');
    end;

    [Test]
    procedure Scan_NoFieldAssertion_UsesSecondPackage()
    // CLAIM: Asserting the No. field before drilldown lets ORDER-2 use SECOND.
    var
        Document: TestPage "PAG ON Refresh Document";
    begin
        Initialize();
        StartScan(Document);
        Document.No.AssertEquals('HOST');
        CheckScanAfterDrilldown(Document, 'SECOND');
    end;

    [Test]
    procedure Scan_ScannedPackageAssertion_UsesSecondPackage()
    // CLAIM: Asserting ScannedPackage before drilldown lets ORDER-2 use SECOND.
    var
        Document: TestPage "PAG ON Refresh Document";
    begin
        Initialize();
        StartScan(Document);
        Document.ScannedPackage.AssertEquals('FIRST');
        CheckScanAfterDrilldown(Document, 'SECOND');
    end;

    [Test]
    procedure Scan_ScanAssertion_UsesSecondPackage()
    // CLAIM: Asserting Scan before drilldown lets ORDER-2 use SECOND.
    var
        Document: TestPage "PAG ON Refresh Document";
    begin
        Initialize();
        StartScan(Document);
        Document.Scan.AssertEquals('');
        CheckScanAfterDrilldown(Document, 'SECOND');
    end;

    [Test]
    procedure Scan_FirstAlone_UsesSecondPackage()
    // CLAIM: Calling First with no preceding assertion lets ORDER-2 use SECOND.
    var
        Document: TestPage "PAG ON Refresh Document";
    begin
        Initialize();
        StartScan(Document);
        Document.First();
        CheckScanAfterDrilldown(Document, 'SECOND');
    end;

    [Test]
    procedure Scan_DescriptionReadThenFirst_UsesSecondPackage()
    // CLAIM: Reading Description and then calling First lets ORDER-2 use SECOND.
    var
        Document: TestPage "PAG ON Refresh Document";
    begin
        Initialize();
        StartScan(Document);
        if Document.Description.Value() <> 'READY' then
            Error('Expected the saved description.');
        Document.First();
        CheckScanAfterDrilldown(Document, 'SECOND');
    end;

    [Test]
    procedure Scan_DescriptionAssertionThenFirst_UsesSecondPackage()
    // CLAIM: Asserting Description and then calling First lets ORDER-2 use SECOND.
    var
        Document: TestPage "PAG ON Refresh Document";
    begin
        Initialize();
        StartScan(Document);
        Document.Description.AssertEquals('READY');
        Document.First();
        CheckScanAfterDrilldown(Document, 'SECOND');
    end;

    [Test]
    procedure Scan_MixedReadsAndFirst_UsesSecondPackage()
    // CLAIM: Mixing host reads and First lets ORDER-2 use SECOND.
    var
        Document: TestPage "PAG ON Refresh Document";
    begin
        Initialize();
        StartScan(Document);
        Document.No.AssertEquals('HOST');
        Document.First();
        Document.Description.AssertEquals('READY');
        Document.First();
        Document.Scan.AssertEquals('');
        CheckScanAfterDrilldown(Document, 'SECOND');
    end;

    [Test]
    procedure Scan_FirstOf2_KeepsScannedHeader()
    // CLAIM: With 2 headers, First keeps HOST selected and the worker scans SECOND.
    begin
        Initialize();
        CheckFirstAcrossHeaders(2, false);
    end;

    [Test]
    procedure Scan_FirstOf2_MovesToEarlierHeader()
    // CLAIM: With 2 headers, First moves the second scan to EARLIER and leaves HOST on FIRST.
    begin
        Initialize();
        CheckFirstAcrossHeaders(2, true);
    end;

    [Test]
    procedure Scan_FirstOf257_KeepsScannedHeader()
    // CLAIM: With 257 headers, First keeps HOST selected and the worker scans SECOND.
    begin
        Initialize();
        CheckFirstAcrossHeaders(257, false);
    end;

    [Test]
    procedure Scan_FirstOf257_MovesToEarlierHeader()
    // CLAIM: With 257 headers, First moves the second scan to EARLIER and leaves HOST on FIRST.
    begin
        Initialize();
        CheckFirstAcrossHeaders(257, true);
    end;

    local procedure CheckFirstAcrossHeaders(HeaderCount: Integer; Moves: Boolean)
    var
        Document: TestPage "PAG ON Refresh Document";
        Header: Record "PAG ON Refresh Header";
        Index: Integer;
        FirstNo: Code[20];
    begin
        // [GIVEN] HOST sorts first unless an earlier header was inserted.
        for Index := 1 to HeaderCount - 1 do begin
            Header.Init();
            Header."No." := 'Z' + Format(Index);
            if Moves and (Index = 1) then
                Header."No." := 'EARLIER';
            Header."Package Code" := 'OTHER';
            Header.Insert();
        end;
        StartScan(Document);
        Document.PackageCode.AssertEquals('FIRST');
        if Header.Count() <> HeaderCount then
            Error('Expected %1 headers.', HeaderCount);
        Header.FindFirst();
        FirstNo := Header."No.";

        // [WHEN] No page read intervenes between First, drilldown and the second scan.
        Document.First();
        Document.PackageActions.NewPackage.DrillDown();
        Document.Scan.Value('ORDER-2');

        // [THEN] The selected header receives the scan, and the original keeps its first scan if we moved.
        Header.Get(FirstNo);
        Header.TestField("Package Code", 'SECOND');
        Header.TestField("Last Scan", 'ORDER-2');
        Header.TestField("Scanned Package", 'SECOND');
        if Moves then begin
            Header.Get('HOST');
            Header.TestField("Package Code", 'FIRST');
            Header.TestField("Last Scan", 'ORDER-1');
            Header.TestField("Scanned Package", 'FIRST');
        end;
        Document.Close();
    end;
}
