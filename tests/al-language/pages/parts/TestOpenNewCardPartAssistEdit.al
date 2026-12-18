// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/devenv-testing-pages
// Scope: in-scope (Cloud-compatible)
// Fixtures used: local behavior-defining objects
// BC versions: 27, 28, 29
// Matrix: Code lengths 1, 8, 19 and 20, hyphens, filter characters, write order and the first part control,
// stored and displayed inputs, host and part reads, navigation, repeated keys and intervening writes.
// Not measured: Other part types, composite keys and unlinked pages.

// local object: the saved Document, linked CardPart, row trigger and layout extension are the measured shape.
table 59066 "PAG ON Assist Header"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; "Detail Code"; Code[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

// local object: the saved Document, linked CardPart, row trigger and layout extension are the measured shape.
table 59067 "PAG ON Assist Detail Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Code; Code[20]) { }
        field(2; "Before Assist"; Code[20]) { }
        field(3; Marker; Integer) { }
    }
    keys { key(PK; Code) { Clustered = true; } }
}

// local object: the saved Document, linked CardPart, row trigger and layout extension are the measured shape.
page 59068 "PAG ON Assist Detail"
{
    PageType = CardPart;
    SourceTable = "PAG ON Assist Detail Row";
    ApplicationArea = All;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Code; Rec.Code)
                {
                    Editable = false;
                    trigger OnAssistEdit()
                    var
                        Detail: Record "PAG ON Assist Detail Row";
                        FilterGroup: Integer;
                        DetailCode: Text;
                    begin
                        if Rec.Code = '' then
                            exit;
                        FilterGroup := Rec.FilterGroup();
                        Rec.FilterGroup(4);
                        DetailCode := Rec.GetFilter(Code);
                        Rec.FilterGroup(FilterGroup);

                        Detail.Code := CopyStr(DetailCode, 1, MaxStrLen(Detail.Code));
                        Detail."Before Assist" := Rec.Code;
                        Detail.Marker := 1;
                        Detail.Insert(true);
                        Rec := Detail;
                        Rec."Before Assist" := 'LOCAL';
                    end;
                }
                field(Marker; Rec.Marker)
                {
                    trigger OnAssistEdit()
                    begin
                        Rec.Marker += 1;
                        Rec.Modify();
                        CurrPage.Update(false);
                    end;
                }
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        DisplayMarker := Rec.Marker;
    end;

    var
        DisplayMarker: Integer;
}

// local object: the saved Document, linked CardPart, row trigger and layout extension are the measured shape.
pageextension 59071 "PAG ON Assist Layout" extends "PAG ON Assist Detail"
{
    layout
    {
        addlast(General)
        {
            field(AssistInput; Rec."Before Assist") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        LastCode := Rec.Code;
    end;

    var
        LastCode: Code[20];
}

// local object: the saved Document, linked CardPart, row trigger and layout extension are the measured shape.
page 59069 "PAG ON Assist Document"
{
    PageType = Document;
    SourceTable = "PAG ON Assist Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { }
                field("Detail Code"; Rec."Detail Code") { }
            }
            part(Detail; "PAG ON Assist Detail")
            {
                SubPageLink = Code = field("Detail Code");
                UpdatePropagation = Both;
            }
        }
    }
}

// local object: the saved Document, linked CardPart, row trigger and layout extension are the measured shape.
codeunit 59070 "PAG OpenNew Assist Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure OpenNewAssistEditReceivesTheLinkedKey()
    var
        Detail: Record "PAG ON Assist Detail Row";
        Host: TestPage "PAG ON Assist Document";
    begin
        Initialize();
        // [GIVEN] An empty CardPart linked to a stored OpenNew document.
        OpenHost(Host, 1, 'DETAIL-A');

        // [WHEN] AssistEdit runs on the part's primary key.

        Host.Detail.Code.AssistEdit();
        // [THEN] The inserted detail records the exact key that the trigger received.
        Detail.Get('DETAIL-A');
        Detail.TestField("Before Assist", 'DETAIL-A');
        Detail.TestField(Marker, 1);
        Host.Close();
    end;

    [Test]
    procedure OpenNewTrackingAssistUsesReturnedDetail()
    var
        Detail: Record "PAG ON Assist Detail Row";
        Host: TestPage "PAG ON Assist Document";
    begin
        Initialize();
        // [GIVEN] The first AssistEdit creates and returns a detail with a different buffer value.
        OpenHost(Host, 2, 'DETAIL-B');
        Host.Detail.Code.AssistEdit();

        // [WHEN] The test invokes AssistEdit on the part's marker.
        Host.Detail.Marker.AssistEdit();

        // [THEN] The trigger updates the same stored detail.
        Host.Detail.Marker.AssertEquals(2);
        Detail.Get('DETAIL-B');
        Detail.TestField(Marker, 2);
        Host.Close();
    end;

    local procedure OpenHost(var Host: TestPage "PAG ON Assist Document"; Id: Integer; DetailCode: Code[20])
    var
        Header: Record "PAG ON Assist Header";
    begin
        Host.OpenNew();
        Host.Id.SetValue(Id);
        Host."Detail Code".SetValue(DetailCode);
        Header.Get(Id);
    end;

    local procedure Initialize()
    var
        Header: Record "PAG ON Assist Header";
        Detail: Record "PAG ON Assist Detail Row";
        KeyHeader: Record "PAG Assist Code Key";
    begin
        KeyHeader.DeleteAll();
        Detail.DeleteAll();
        Header.DeleteAll();
    end;

    [Test]
    procedure AssistEdit_FirstCall_ShowsBlankWhileInputIsStored()
    var
        Host: TestPage "PAG ON Assist Document";
        Detail: Record "PAG ON Assist Detail Row";
    begin
        Initialize();
        // [GIVEN] A saved host links to an empty detail.
        OpenHost(Host, 1, 'DETAIL-A');

        // [WHEN] Insert the detail and assign a different buffer value.
        Host.Detail.Code.AssistEdit();

        // [THEN] The input is populated in storage while the page still displays a blank.
        Detail.Get('DETAIL-A');
        Detail.TestField("Before Assist", 'DETAIL-A');
        Host.Detail.AssistInput.AssertEquals('');
        Host.Close();
    end;

    [Test]
    procedure AssistEdit_OneLetter_InsertsLinkedKey()
    begin
        Initialize();
        CheckLinkedKey(1, 'A', 'A');
    end;

    [Test]
    procedure AssistEdit_NineteenLetters_InsertsLinkedKey()
    begin
        Initialize();
        CheckLinkedKey(1, 'ABCDEFGHIJKLMNOPQRS', 'ABCDEFGHIJKLMNOPQRS');
    end;

    [Test]
    procedure AssistEdit_FullWidth_InsertsLinkedKey()
    begin
        Initialize();
        CheckLinkedKey(1, 'ABCDEFGHIJKLMNOPQRST', 'ABCDEFGHIJKLMNOPQRST');
    end;

    [Test]
    procedure AssistEdit_LeadingHyphen_InsertsLinkedKey()
    begin
        Initialize();
        CheckLinkedKey(1, '-DETAIL', '-DETAIL');
    end;

    [Test]
    procedure AssistEdit_HyphenOnly_InsertsLinkedKey()
    begin
        Initialize();
        CheckLinkedKey(1, '-', '-');
    end;

    [Test]
    procedure AssistEdit_LowerCaseText_InsertsLinkedKey()
    begin
        Initialize();
        CheckLinkedKey(1, 'detail-a', 'DETAIL-A');
    end;

    [Test]
    procedure AssistEdit_Pipe_PreservesLiteralInput()
    begin
        Initialize();
        CheckFilterInput('A|B');
    end;

    [Test]
    procedure AssistEdit_Range_PreservesLiteralInput()
    begin
        Initialize();
        CheckFilterInput('A..B');
    end;

    [Test]
    procedure AssistEdit_Intersection_PreservesLiteralInput()
    begin
        Initialize();
        CheckFilterInput('A&B');
    end;

    [Test]
    procedure AssistEdit_Comparison_PreservesLiteralInput()
    begin
        Initialize();
        CheckFilterInput('<A');
    end;

    [Test]
    procedure AssistEdit_ZeroId_InsertsLinkedKey()
    begin
        Initialize();
        CheckLinkedKey(0, 'DETAIL-A', 'DETAIL-A');
    end;

    [Test]
    procedure AssistEdit_NegativeId_InsertsLinkedKey()
    begin
        Initialize();
        CheckLinkedKey(-1, 'DETAIL-A', 'DETAIL-A');
    end;

    local procedure CheckFilterInput(Input: Code[20])
    var
        Host: TestPage "PAG ON Assist Document";
        Detail: Record "PAG ON Assist Detail Row";
    begin
        OpenHost(Host, 1, Input);
        Host.Detail.Code.AssistEdit();

        // The trigger inserts the filter text but saves the Code it received separately.
        Detail.FindFirst();
        Detail.TestField("Before Assist", Input);
        if Detail.Code = Input then
            Error('The filter text and the input were both %1.', Input);
        Host.Close();
    end;

    local procedure CheckLinkedKey(HeaderId: Integer; Input: Text; Expected: Code[20])
    var
        Host: TestPage "PAG ON Assist Document";
        Detail: Record "PAG ON Assist Detail Row";
    begin
        Host.OpenNew();
        Host.Id.SetValue(HeaderId);
        Host."Detail Code".SetValue(Input);
        Host.Detail.Code.AssistEdit();

        Detail.Get(Expected);
        Detail.TestField("Before Assist", Expected);
        Host.Close();
    end;

    // Keep the saved host after the error. An asserterror would roll back the host.
    [TryFunction]
    local procedure TryMarker(var Host: TestPage "PAG ON Assist Document")
    begin
        Host.Detail.Marker.AssistEdit();
    end;

    [Test]
    procedure AssistEdit_AfterFailedMarker_InsertsLinkedKey()
    var
        Host: TestPage "PAG ON Assist Document";
        Detail: Record "PAG ON Assist Detail Row";
    begin
        Initialize();
        OpenHost(Host, 1, 'DETAIL-A');
        if TryMarker(Host) then
            Error('The empty part unexpectedly accepted Marker AssistEdit.');
        Host.Detail.Code.AssistEdit();

        Detail.Get('DETAIL-A');
        Detail.TestField("Before Assist", 'DETAIL-A');
        Host.Close();
    end;

    [TryFunction]
    local procedure TryAssistInput(var Host: TestPage "PAG ON Assist Document")
    begin
        Host.Detail.AssistInput.AssistEdit();
    end;

    [Test]
    procedure AssistEdit_AfterFailedAssistInput_InsertsLinkedKey()
    var
        Host: TestPage "PAG ON Assist Document";
        Detail: Record "PAG ON Assist Detail Row";
    begin
        Initialize();
        OpenHost(Host, 1, 'DETAIL-A');
        if TryAssistInput(Host) then
            Error('The empty part unexpectedly accepted AssistInput AssistEdit.');
        Host.Detail.Code.AssistEdit();

        Detail.Get('DETAIL-A');
        Detail.TestField("Before Assist", 'DETAIL-A');
        Host.Close();
    end;

    [Test]
    procedure AssistEdit_SecondCall_PreservesStoredInput()
    var
        Host: TestPage "PAG ON Assist Document";
        Detail: Record "PAG ON Assist Detail Row";
    begin
        Initialize();
        // [GIVEN] The first action inserts DETAIL-B and returns a buffer with LOCAL.
        OpenHost(Host, 2, 'DETAIL-B');
        Host.Detail.Code.AssistEdit();

        // [WHEN] The marker action modifies the returned detail.
        Host.Detail.Marker.AssistEdit();

        // [THEN] The stored row retains the inserted input.
        Detail.Get('DETAIL-B');
        Detail.TestField("Before Assist", 'DETAIL-B');
        Host.Close();
    end;

    [Test]
    procedure AssistEdit_SecondCall_DisplaysStoredInput()
    var
        Host: TestPage "PAG ON Assist Document";
    begin
        Initialize();
        // [GIVEN] The first action inserts DETAIL-B and returns a buffer with LOCAL.
        OpenHost(Host, 2, 'DETAIL-B');
        Host.Detail.Code.AssistEdit();

        // [WHEN] The marker action modifies the returned detail.
        Host.Detail.Marker.AssistEdit();

        // [THEN] The page displays the stored input.
        Host.Detail.AssistInput.AssertEquals('DETAIL-B');
        Host.Close();
    end;

    [Test]
    procedure AssistUsesLinkTypedBeforeId()
    var
        Host: TestPage "PAG ON Assist Document";
        Detail: Record "PAG ON Assist Detail Row";
    begin
        Initialize();
        // [GIVEN] The link was set before the key.
        Host.OpenNew();
        Host."Detail Code".SetValue('DETAIL-A');
        Host.Id.SetValue(1);

        // [WHEN] The user invokes the key action on the part.
        Host.Detail.Code.AssistEdit();

        // [THEN] The inserted detail records the current linked key.
        Detail.Get('DETAIL-A');
        Detail.TestField("Before Assist", 'DETAIL-A');
        Host.Close();
    end;

    [Test]
    procedure AssistUsesLastOfTwoLinkWrites()
    var
        Host: TestPage "PAG ON Assist Document";
        Detail: Record "PAG ON Assist Detail Row";
    begin
        Initialize();
        // [GIVEN] A second value replaces the initial link.
        Host.OpenNew();
        Host.Id.SetValue(1);
        Host."Detail Code".SetValue('DETAIL-A');
        Host."Detail Code".SetValue('DETAIL-B');

        // [WHEN] The user invokes the key action on the part.
        Host.Detail.Code.AssistEdit();

        // [THEN] The inserted detail records the current linked key.
        Detail.Get('DETAIL-B');
        Detail.TestField("Before Assist", 'DETAIL-B');
        Host.Close();
    end;

    [Test]
    procedure AssistUsesLinkAfterAnEmptyWrite()
    var
        Host: TestPage "PAG ON Assist Document";
        Detail: Record "PAG ON Assist Detail Row";
    begin
        Initialize();
        // [GIVEN] An empty link was followed by a nonempty one.
        Host.OpenNew();
        Host.Id.SetValue(1);
        Host."Detail Code".SetValue('');
        Host."Detail Code".SetValue('DETAIL-A');

        // [WHEN] The user invokes the key action on the part.
        Host.Detail.Code.AssistEdit();

        // [THEN] The inserted detail records the current linked key.
        Detail.Get('DETAIL-A');
        Detail.TestField("Before Assist", 'DETAIL-A');
        Host.Close();
    end;

    [Test]
    procedure AssistUsesLinkedHeaderPrimaryKey()
    var
        Host: TestPage "PAG Assist Key Document";
        Detail: Record "PAG ON Assist Detail Row";
    begin
        Initialize();
        // [GIVEN] The detail is linked to the header key.
        Host.OpenNew();
        Host.Id.SetValue('DETAIL-A');
        Host."Detail Code".SetValue('OTHER');

        // [WHEN] The user invokes the key action on the part.
        Host.Detail.Code.AssistEdit();

        // [THEN] The inserted detail records the current linked key.
        Detail.Get('DETAIL-A');
        Detail.TestField("Before Assist", 'DETAIL-A');
        Host.Close();
    end;

    [Test]
    procedure SecondAssistIncrementsStoredMarker()
    var
        Host: TestPage "PAG Assist Marker Host";
        Detail: Record "PAG ON Assist Detail Row";
    begin
        Initialize();
        // [GIVEN] The returned marker is 10 while the stored marker is 1.
        Host.OpenNew();
        Host.Id.SetValue(1);
        Host."Detail Code".SetValue('DETAIL-A');
        Host.Detail.Code.AssistEdit();

        // [WHEN] The marker action modifies the returned detail.
        Host.Detail.Marker.AssistEdit();

        // [THEN] The increment starts at the stored marker.
        Detail.Get('DETAIL-A');
        Detail.TestField(Marker, 2);
        Host.Close();
    end;

    [Test]
    procedure SecondAssistShowsStoredFieldOnPart()
    var
        Host: TestPage "PAG Assist Display Host";
    begin
        Initialize();
        // [GIVEN] The part itself also displays the changed field.
        Host.OpenNew();
        Host.Id.SetValue(1);
        Host."Detail Code".SetValue('DETAIL-A');
        Host.Detail.Code.AssistEdit();

        // [WHEN] The marker action modifies the returned detail.
        Host.Detail.Marker.AssistEdit();

        // [THEN] The field on the part shows the stored value.
        Host.Detail.Displayed.AssertEquals('DETAIL-A');
        Host.Close();
    end;

    [Test]
    procedure AssistEdit_ImmediateCodeRead_ThenMarker()
    var
        Host: TestPage "PAG ON Assist Document";
        Shown: Text;
    begin
        Initialize();
        InsertLinkedDetail(Host);
        Shown := Host.Detail.Code.Value();
        CheckMarkerAfterRead(Host, Shown);
    end;

    [Test]
    procedure AssistEdit_ImmediateMarkerRead_ThenMarker()
    var
        Host: TestPage "PAG ON Assist Document";
        Shown: Text;
    begin
        Initialize();
        InsertLinkedDetail(Host);
        Shown := Host.Detail.Marker.Value();
        CheckMarkerAfterRead(Host, Shown);
    end;

    [Test]
    procedure AssistEdit_ImmediateInputRead_ThenMarker()
    var
        Host: TestPage "PAG ON Assist Document";
        Shown: Text;
    begin
        Initialize();
        InsertLinkedDetail(Host);
        Shown := Host.Detail.AssistInput.Value();
        CheckMarkerAfterRead(Host, Shown);
    end;

    [Test]
    procedure AssistEdit_AssertCode_ThenMarker()
    var
        Host: TestPage "PAG ON Assist Document";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        Host.Detail.Code.AssertEquals('');
        CheckStoredMarker(Host);
    end;

    [Test]
    procedure AssistEdit_AssertMarker_ThenMarker()
    var
        Host: TestPage "PAG ON Assist Document";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        Host.Detail.Marker.AssertEquals('');
        CheckStoredMarker(Host);
    end;

    [Test]
    procedure AssistEdit_AssertAssistInput_ThenMarker()
    var
        Host: TestPage "PAG ON Assist Document";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        Host.Detail.AssistInput.AssertEquals('');
        CheckStoredMarker(Host);
    end;

    [Test]
    procedure AssistEdit_MixedReads_ThenMarker()
    var
        Host: TestPage "PAG ON Assist Document";
        Index: Integer;
    begin
        Initialize();
        InsertLinkedDetail(Host);
        for Index := 1 to 3 do begin
            Host.Detail.Code.AssertEquals('');
            Host.Detail.Marker.AssertEquals('');
            Host.Detail.AssistInput.AssertEquals('');
        end;
        CheckStoredMarker(Host);
    end;

    [Test]
    procedure AssistEdit_SecondKey_PreservesInsertedRow()
    var
        Host: TestPage "PAG ON Assist Document";
        Detail: Record "PAG ON Assist Detail Row";
        MessageText: Text;
    begin
        Initialize();
        // [GIVEN] The linked key has already been inserted.
        InsertLinkedDetail(Host);

        // [WHEN] The same key action is invoked again without reading the part.
        ClearLastError();
        if TryRepeatKey(Host) then
            Error('The second key action completed without a duplicate-key error.');
        MessageText := GetLastErrorText();

        // [THEN] The duplicate names the detail key and leaves the original row intact.
        if (StrPos(MessageText, 'already exists') = 0) or (StrPos(MessageText, 'DETAIL-A') = 0) then
            Error('Unexpected second key error: %1', MessageText);
        Detail.Get('DETAIL-A');
        Detail.TestField("Before Assist", 'DETAIL-A');
        Detail.TestField(Marker, 1);
        Host.Close();
    end;

    [TryFunction]
    local procedure TryRepeatKey(var Host: TestPage "PAG ON Assist Document")
    begin
        Host.Detail.Code.AssistEdit();
    end;

    local procedure InsertLinkedDetail(var Host: TestPage "PAG ON Assist Document")
    begin
        OpenHost(Host, 1, 'DETAIL-A');
        Host.Detail.Code.AssistEdit();
    end;

    local procedure CheckMarkerAfterRead(var Host: TestPage "PAG ON Assist Document"; Shown: Text)
    begin
        if Shown <> '' then
            Error('The field showed "%1" before the marker action.', Shown);
        CheckStoredMarker(Host);
    end;

    local procedure CheckStoredMarker(var Host: TestPage "PAG ON Assist Document")
    var
        Detail: Record "PAG ON Assist Detail Row";
    begin
        Host.Detail.Marker.AssistEdit();
        Host.Detail.AssistInput.AssertEquals('DETAIL-A');
        Host.Detail.Code.AssertEquals('DETAIL-A');
        Host.Detail.Marker.AssertEquals(2);
        Detail.Get('DETAIL-A');
        Detail.TestField("Before Assist", 'DETAIL-A');
        Detail.TestField(Marker, 2);
        Host.Close();
    end;

    [Test]
    procedure AssistEdit_HostIdRead_ThenMarker()
    var
        Host: TestPage "PAG ON Assist Document";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        if Host.Id.Value() <> '1' then
            Error('Expected the saved header.');
        CheckStoredMarker(Host);
    end;

    [Test]
    procedure AssistEdit_HostIdAssertion_ThenMarker()
    var
        Host: TestPage "PAG ON Assist Document";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        Host.Id.AssertEquals(1);
        CheckStoredMarker(Host);
    end;

    [Test]
    procedure AssistEdit_HostLinkRead_ThenMarker()
    var
        Host: TestPage "PAG ON Assist Document";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        if Host."Detail Code".Value() <> 'DETAIL-A' then
            Error('Expected the saved link.');
        CheckStoredMarker(Host);
    end;

    [Test]
    procedure AssistEdit_HostLinkAssertion_ThenMarker()
    var
        Host: TestPage "PAG ON Assist Document";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        Host."Detail Code".AssertEquals('DETAIL-A');
        CheckStoredMarker(Host);
    end;

    [Test]
    procedure AssistEdit_Visible_ThenMarker()
    var
        Host: TestPage "PAG ON Assist Document";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        if not Host.Detail.Code.Visible() then
            Error('Expected a visible key.');
        CheckStoredMarker(Host);
    end;

    [Test]
    procedure AssistEdit_Enabled_ThenMarker()
    var
        Host: TestPage "PAG ON Assist Document";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        if not Host.Detail.Marker.Enabled() then
            Error('Expected an enabled marker.');
        CheckStoredMarker(Host);
    end;

    [Test]
    procedure AssistEdit_Editable_ThenMarker()
    var
        Host: TestPage "PAG ON Assist Document";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        if Host.Detail.Code.Editable() then
            Error('The key should be read-only.');
        CheckStoredMarker(Host);
    end;

    [Test]
    procedure AssistEdit_TypedMarker_ThenMarker()
    var
        Host: TestPage "PAG ON Assist Document";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        if Host.Detail.Marker.AsInteger() <> 0 then
            Error('Expected the blank marker to read as zero.');
        CheckStoredMarker(Host);
    end;

    [Test]
    procedure AssistEdit_HostFirst_ThenMarker()
    var
        Host: TestPage "PAG ON Assist Document";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        if not Host.First() then
            Error('Expected the saved header to be first.');
        CheckStoredMarker(Host);
    end;

    [Test]
    procedure AssistEdit_HostNext_ThenMarker()
    var
        Host: TestPage "PAG ON Assist Document";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        if Host.Next() then
            Error('Expected only the saved header.');
        CheckStoredMarker(Host);
    end;

    [Test]
    procedure AssistEdit_ThirdKey_ReportsDuplicate()
    var
        Host: TestPage "PAG ON Assist Document";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        CheckDuplicateKey(Host);
        CheckDuplicateKey(Host);
        CheckPart(Host, 'DETAIL-A', '1', 'DETAIL-A');
        CheckOriginalDetail();
        Host.Close();
    end;

    [Test]
    procedure AssistEdit_FailedKey_ThenMarker()
    var
        Host: TestPage "PAG ON Assist Document";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        CheckDuplicateKey(Host);
        CheckStoredMarker(Host);
    end;

    [Test]
    procedure AssistEdit_ReadsAfterFailedKey_ThenMarker()
    var
        Host: TestPage "PAG ON Assist Document";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        CheckDuplicateKey(Host);
        CheckPart(Host, 'DETAIL-A', '1', 'DETAIL-A');
        CheckStoredMarker(Host);
    end;

    [Test]
    procedure AssistEdit_MixedReads_ThenThirdKey()
    var
        Host: TestPage "PAG ON Assist Document";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        Host.Id.AssertEquals(1);
        CheckPart(Host, '', '', '');
        CheckDuplicateKey(Host);
        CheckPart(Host, 'DETAIL-A', '1', 'DETAIL-A');
        CheckDuplicateKey(Host);
        CheckPart(Host, 'DETAIL-A', '1', 'DETAIL-A');
        CheckOriginalDetail();
        Host.Close();
    end;

    local procedure CheckDuplicateKey(var Host: TestPage "PAG ON Assist Document")
    var
        MessageText: Text;
    begin
        ClearLastError();
        if TryRepeatKey(Host) then
            Error('Expected the key action to reject the duplicate.');
        MessageText := GetLastErrorText();
        if (StrPos(MessageText, 'already exists') = 0) or (StrPos(MessageText, 'DETAIL-A') = 0) then
            Error('Unexpected duplicate error: %1', MessageText);
    end;

    local procedure CheckOriginalDetail()
    var
        Detail: Record "PAG ON Assist Detail Row";
    begin
        Detail.Get('DETAIL-A');
        Detail.TestField(Marker, 1);
        Detail.TestField("Before Assist", 'DETAIL-A');
    end;

    local procedure CheckPart(var Host: TestPage "PAG ON Assist Document"; ExpectedCode: Text; ExpectedMarker: Text; ExpectedInput: Text)
    var
        ShownCode: Text;
        ShownMarker: Text;
        ShownInput: Text;
    begin
        ShownCode := Host.Detail.Code.Value();
        ShownMarker := Host.Detail.Marker.Value();
        ShownInput := Host.Detail.AssistInput.Value();
        if (ShownCode <> ExpectedCode) or (ShownMarker <> ExpectedMarker) or (ShownInput <> ExpectedInput) then
            Error('The part shows code "%1", marker "%2", input "%3".', ShownCode, ShownMarker, ShownInput);
    end;

    [Test]
    procedure AssistEdit_Modify_ThenMarker()
    var
        Host: TestPage "PAG ON Assist Document";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        CheckModifiedDetail(Host, false);
    end;

    [Test]
    procedure AssistEdit_ReadThenModify_ThenMarker()
    var
        Host: TestPage "PAG ON Assist Document";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        Host.Detail.AssistInput.AssertEquals('');
        CheckModifiedDetail(Host, false);
    end;

    [Test]
    procedure AssistEdit_ModifyBothFields_ThenMarker()
    var
        Host: TestPage "PAG ON Assist Document";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        CheckModifiedDetail(Host, true);
    end;

    [Test]
    procedure AssistEdit_ReadThenModifyBothFields_ThenMarker()
    var
        Host: TestPage "PAG ON Assist Document";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        Host.Detail.AssistInput.AssertEquals('');
        CheckModifiedDetail(Host, true);
    end;

    [Test]
    procedure AssistEdit_Delete_ThenMarker()
    var
        Host: TestPage "PAG ON Assist Document";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        CheckDeletedDetail(Host, false);
    end;

    [Test]
    procedure AssistEdit_ReadThenDelete_ThenMarker()
    var
        Host: TestPage "PAG ON Assist Document";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        Host.Detail.AssistInput.AssertEquals('');
        CheckDeletedDetail(Host, false);
    end;

    [Test]
    procedure AssistEdit_DeleteAll_ThenMarker()
    var
        Host: TestPage "PAG ON Assist Document";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        CheckDeletedDetail(Host, true);
    end;

    [Test]
    procedure AssistEdit_ReadThenDeleteAll_ThenMarker()
    var
        Host: TestPage "PAG ON Assist Document";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        Host.Detail.AssistInput.AssertEquals('');
        CheckDeletedDetail(Host, true);
    end;

    local procedure CheckModifiedDetail(var Host: TestPage "PAG ON Assist Document"; ChangeInput: Boolean)
    var
        Detail: Record "PAG ON Assist Detail Row";
        ExpectedInput: Code[20];
    begin
        // [GIVEN] A test write after the key action, independent of the page buffer.
        Detail.Get('DETAIL-A');
        Detail.Marker := 5;
        if ChangeInput then
            Detail."Before Assist" := 'EXTERNAL';
        ExpectedInput := Detail."Before Assist";
        Detail.Modify();

        // [WHEN] Increment the marker on the linked part.
        Host.Detail.Marker.AssistEdit();

        // [THEN] Check the stored image and the page after the update.
        Detail.Get('DETAIL-A');
        if (Detail.Marker <> 6) or (Detail."Before Assist" <> ExpectedInput) then
            Error('Stored marker %1 with input "%2".', Detail.Marker, Detail."Before Assist");
        Host.Detail.Marker.AssertEquals(6);
        Host.Detail.AssistInput.AssertEquals(ExpectedInput);
        Host.Detail.Code.AssertEquals('DETAIL-A');
        Host.Close();
    end;

    local procedure CheckDeletedDetail(var Host: TestPage "PAG ON Assist Document"; AllRows: Boolean)
    var
        Detail: Record "PAG ON Assist Detail Row";
        MessageText: Text;
    begin
        // [GIVEN] Remove the inserted row outside the page.
        Detail.Get('DETAIL-A');
        if AllRows then
            Detail.DeleteAll()
        else
            Detail.Delete();

        // [WHEN] Observe the action without rolling back the deletion.
        ClearLastError();
        if TryMarker(Host) then
            Error('Marker unexpectedly succeeded after deletion.');
        MessageText := GetLastErrorText();

        // [THEN] The missing record error names the key and no row is recreated.
        if (StrPos(MessageText, 'does not exist') = 0) or (StrPos(MessageText, 'DETAIL-A') = 0) then
            Error('Unexpected marker error: %1', MessageText);
        if not Detail.IsEmpty() then
            Error('The marker action recreated the deleted detail.');
        Host.Close();
    end;
}

// local object: The header key must be Code to link the part directly to that key.
table 69977 "PAG Assist Code Key"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Code[20]) { }
        field(2; "Detail Code"; Code[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

// local object: The link targets the primary key rather than a second header field.
page 69978 "PAG Assist Key Document"
{
    PageType = Document;
    SourceTable = "PAG Assist Code Key";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { }
                field("Detail Code"; Rec."Detail Code") { }
            }
            part(Detail; "PAG ON Assist Detail")
            {
                SubPageLink = Code = field(Id);
                UpdatePropagation = Both;
            }
        }
    }
}

// local object: The action changes the returned marker only.
page 69979 "PAG Assist Marker Part"
{
    PageType = CardPart;
    SourceTable = "PAG ON Assist Detail Row";
    ApplicationArea = All;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Code; Rec.Code)
                {
                    Editable = false;
                    trigger OnAssistEdit()
                    var
                        Detail: Record "PAG ON Assist Detail Row";
                        FilterGroup: Integer;
                        DetailCode: Text;
                    begin
                        if Rec.Code = '' then
                            exit;
                        FilterGroup := Rec.FilterGroup();
                        Rec.FilterGroup(4);
                        DetailCode := Rec.GetFilter(Code);
                        Rec.FilterGroup(FilterGroup);

                        Detail.Code := CopyStr(DetailCode, 1, MaxStrLen(Detail.Code));
                        Detail."Before Assist" := Rec.Code;
                        Detail.Marker := 1;
                        Detail.Insert(true);
                        Rec := Detail;
                        Rec.Marker := 10;
                    end;
                }
                field(Marker; Rec.Marker)
                {
                    trigger OnAssistEdit()
                    begin
                        Rec.Marker += 1;
                        Rec.Modify();
                        CurrPage.Update(false);
                    end;
                }
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        DisplayMarker := Rec.Marker;
    end;

    var
        DisplayMarker: Integer;
}

// local object: Keep the same extra field and row trigger on the variant part.
pageextension 69988 "PAG Assist Marker Layout" extends "PAG Assist Marker Part"
{
    layout
    {
        addlast(General)
        {
            field(AssistInput; Rec."Before Assist") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        LastCode := Rec.Code;
    end;

    var
        LastCode: Code[20];
}

// local object: Only the linked CardPart changes in this Document.
page 69989 "PAG Assist Marker Host"
{
    PageType = Document;
    SourceTable = "PAG ON Assist Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { }
                field("Detail Code"; Rec."Detail Code") { }
            }
            part(Detail; "PAG Assist Marker Part")
            {
                SubPageLink = Code = field("Detail Code");
                UpdatePropagation = Both;
            }
        }
    }
}

// local object: The part itself displays the field changed after insertion.
page 69991 "PAG Assist Display Part"
{
    PageType = CardPart;
    SourceTable = "PAG ON Assist Detail Row";
    ApplicationArea = All;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Code; Rec.Code)
                {
                    Editable = false;
                    trigger OnAssistEdit()
                    var
                        Detail: Record "PAG ON Assist Detail Row";
                        FilterGroup: Integer;
                        DetailCode: Text;
                    begin
                        if Rec.Code = '' then
                            exit;
                        FilterGroup := Rec.FilterGroup();
                        Rec.FilterGroup(4);
                        DetailCode := Rec.GetFilter(Code);
                        Rec.FilterGroup(FilterGroup);

                        Detail.Code := CopyStr(DetailCode, 1, MaxStrLen(Detail.Code));
                        Detail."Before Assist" := Rec.Code;
                        Detail.Marker := 1;
                        Detail.Insert(true);
                        Rec := Detail;
                        Rec."Before Assist" := 'LOCAL';
                    end;
                }
                field(Displayed; Rec."Before Assist") { ApplicationArea = All; }
                field(Marker; Rec.Marker)
                {
                    trigger OnAssistEdit()
                    begin
                        Rec.Marker += 1;
                        Rec.Modify();
                        CurrPage.Update(false);
                    end;
                }
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        DisplayMarker := Rec.Marker;
    end;

    var
        DisplayMarker: Integer;
}

// local object: Keep the same extra field and row trigger on the variant part.
pageextension 69995 "PAG Assist Display Layout" extends "PAG Assist Display Part"
{
    layout
    {
        addlast(General)
        {
            field(AssistInput; Rec."Before Assist") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        LastCode := Rec.Code;
    end;

    var
        LastCode: Code[20];
}

// local object: Only the linked CardPart changes in this Document.
page 69999 "PAG Assist Display Host"
{
    PageType = Document;
    SourceTable = "PAG ON Assist Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { }
                field("Detail Code"; Rec."Detail Code") { }
            }
            part(Detail; "PAG Assist Display Part")
            {
                SubPageLink = Code = field("Detail Code");
                UpdatePropagation = Both;
            }
        }
    }
}
