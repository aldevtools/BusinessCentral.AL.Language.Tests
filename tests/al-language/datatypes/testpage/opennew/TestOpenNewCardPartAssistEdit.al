// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/devenv-testing-pages
// Scope: in-scope (Cloud-compatible)
// Fixtures used: local behavior-defining objects
// BC versions: 27, 28, 29
// Matrix: Code lengths 1, 8, 19 and 20, hyphens, filter characters, write order and the first part control,
// stored and displayed inputs, host and part reads, navigation, repeated keys and intervening writes.
// Positions after a replacement: First or GoToKey on the shown row, then Delete; Delete then First; Marker
// after Delete of the shown row; moves of the host or the part before the first Delete, without Marker.
// Not measured: Other part types, composite keys and unlinked pages. Single steps on a shown replacement are in
// TestOpenNewCardPartShownRow.al.

// local object: the saved Document, linked CardPart, row trigger and layout extension are the measured shape.
table 59066 "PAG ON Assist Header"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; "Detail Code"; Code[20]) { }
        field(3; Note; Text[30]) { }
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

    actions
    {
        area(Processing)
        {
            action(PartNothing)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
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
                field(Note; Rec.Note) { }
            }
            part(Detail; "PAG ON Assist Detail")
            {
                SubPageLink = Code = field("Detail Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(HostNothing)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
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
    // CLAIM: The insert stores the linked key while the displayed input remains blank.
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
    // CLAIM: A one-letter link supplies the key.
    begin
        Initialize();
        CheckLinkedKey(1, 'A', 'A');
    end;

    [Test]
    procedure AssistEdit_NineteenLetters_InsertsLinkedKey()
    // CLAIM: A 19-character link supplies the full key.
    begin
        Initialize();
        CheckLinkedKey(1, 'ABCDEFGHIJKLMNOPQRS', 'ABCDEFGHIJKLMNOPQRS');
    end;

    [Test]
    procedure AssistEdit_FullWidth_InsertsLinkedKey()
    // CLAIM: A 20-character link supplies the full key.
    begin
        Initialize();
        CheckLinkedKey(1, 'ABCDEFGHIJKLMNOPQRST', 'ABCDEFGHIJKLMNOPQRST');
    end;

    [Test]
    procedure AssistEdit_LeadingHyphen_InsertsLinkedKey()
    // CLAIM: The leading hyphen survives in the linked key.
    begin
        Initialize();
        CheckLinkedKey(1, '-DETAIL', '-DETAIL');
    end;

    [Test]
    procedure AssistEdit_HyphenOnly_InsertsLinkedKey()
    // CLAIM: A single hyphen supplies the linked key.
    begin
        Initialize();
        CheckLinkedKey(1, '-', '-');
    end;

    [Test]
    procedure AssistEdit_LowerCaseText_InsertsLinkedKey()
    // CLAIM: A lowercase link becomes an uppercase Code key.
    begin
        Initialize();
        CheckLinkedKey(1, 'detail-a', 'DETAIL-A');
    end;

    [Test]
    procedure AssistEdit_Pipe_PreservesLiteralInput()
    // CLAIM: The pipe input is stored literally while the inserted key contains its quoted filter text.
    begin
        Initialize();
        CheckFilterInput('A|B', '''A|B''');
    end;

    [Test]
    procedure AssistEdit_Range_PreservesLiteralInput()
    // CLAIM: The range input is stored literally while the inserted key contains its quoted filter text.
    begin
        Initialize();
        CheckFilterInput('A..B', '''A..B''');
    end;

    [Test]
    procedure AssistEdit_Intersection_PreservesLiteralInput()
    // CLAIM: The intersection input is stored literally while the inserted key contains its quoted filter text.
    begin
        Initialize();
        CheckFilterInput('A&B', '''A&B''');
    end;

    [Test]
    procedure AssistEdit_Comparison_PreservesLiteralInput()
    // CLAIM: The comparison input is stored literally while the inserted key contains its quoted filter text.
    begin
        Initialize();
        CheckFilterInput('<A', '''<A''');
    end;

    [Test]
    procedure AssistEdit_ZeroId_InsertsLinkedKey()
    // CLAIM: A zero header Id still supplies the linked detail key.
    begin
        Initialize();
        CheckLinkedKey(0, 'DETAIL-A', 'DETAIL-A');
    end;

    [Test]
    procedure AssistEdit_NegativeId_InsertsLinkedKey()
    // CLAIM: A negative header Id still supplies the linked detail key.
    begin
        Initialize();
        CheckLinkedKey(-1, 'DETAIL-A', 'DETAIL-A');
    end;

    local procedure CheckFilterInput(Input: Code[20]; Expected: Code[20])
    var
        Host: TestPage "PAG ON Assist Document";
        Detail: Record "PAG ON Assist Detail Row";
    begin
        OpenHost(Host, 1, Input);
        Host.Detail.Code.AssistEdit();

        // The trigger inserts the filter text but saves the Code it received separately.
        Detail.FindFirst();
        Detail.TestField("Before Assist", Input);
        Detail.TestField(Code, Expected);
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
    // CLAIM: The empty Marker action reports a missing detail and the key action can still insert it.
    var
        Host: TestPage "PAG ON Assist Document";
        Detail: Record "PAG ON Assist Detail Row";
        MessageText: Text;
    begin
        Initialize();
        OpenHost(Host, 1, 'DETAIL-A');
        ClearLastError();
        if TryMarker(Host) then
            Error('The empty part unexpectedly accepted Marker AssistEdit.');
        MessageText := GetLastErrorText();
        if MessageText <> 'The PAG ON Assist Detail Row does not exist. Identification fields and values: Code=''DETAIL-A''' then
            Error('Unexpected Marker error [%1].', MessageText);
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
    // CLAIM: The field without a trigger rejects AssistEdit and the key action still inserts the detail.
    var
        Host: TestPage "PAG ON Assist Document";
        Detail: Record "PAG ON Assist Detail Row";
        MessageText: Text;
    begin
        Initialize();
        OpenHost(Host, 1, 'DETAIL-A');
        ClearLastError();
        if TryAssistInput(Host) then
            Error('The empty part unexpectedly accepted AssistInput AssistEdit.');
        MessageText := GetLastErrorText();
        if MessageText <> 'The NavAssistEditAction method is not supported.' then
            Error('Unexpected AssistInput error [%1].', MessageText);
        Host.Detail.Code.AssistEdit();

        Detail.Get('DETAIL-A');
        Detail.TestField("Before Assist", 'DETAIL-A');
        Host.Close();
    end;

    [Test]
    procedure AssistEdit_SecondCall_PreservesStoredInput()
    // CLAIM: After the marker update storage retains DETAIL-B.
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
    // CLAIM: After the marker update the part displays the stored input DETAIL-B.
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
    procedure TestPage_AssistEdit_LinkBeforeId_InsertsLinkedKey()
    // CLAIM: Writing the link before the header key still supplies DETAIL-A.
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
    procedure TestPage_AssistEdit_TwoLinkWrites_UsesLastLink()
    // CLAIM: The final link supplies DETAIL-B.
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
    procedure TestPage_AssistEdit_EmptyThenNonempty_UsesNonemptyLink()
    // CLAIM: The nonempty write after an empty link supplies DETAIL-A.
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
    procedure TestPage_AssistEdit_HeaderPrimaryKey_InsertsLinkedKey()
    // CLAIM: Linking to the header key supplies the same Code to the part.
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
    procedure TestPage_AssistEdit_ChangedBuffer_IncrementsStoredMarker()
    // CLAIM: The next action increments the stored marker from 1 to 2 despite the changed buffer.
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
    procedure TestPage_AssistEdit_ExtraField_ShowsStoredValue()
    // CLAIM: The extra control displays the stored input after the second action.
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
    // CLAIM: Reading the blank Code control leaves Marker on the inserted detail.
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
    // CLAIM: Reading the blank Marker control leaves Marker on the inserted detail.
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
    // CLAIM: Reading the blank AssistInput control leaves Marker on the inserted detail.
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
    // CLAIM: Asserting the blank Code control leaves Marker on the inserted detail.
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
    // CLAIM: Asserting the blank Marker control leaves Marker on the inserted detail.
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
    // CLAIM: Asserting the blank AssistInput control leaves Marker on the inserted detail.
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
    // CLAIM: Mixed reads preserve the link for the marker action.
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
    // CLAIM: The second key action reports a duplicate and preserves the inserted row.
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
    // CLAIM: Reading the host Id preserves the marker action on the linked row.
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
    // CLAIM: Asserting the host Id preserves the marker action on the linked row.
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
    // CLAIM: Reading the host link preserves the marker action on the linked row.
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
    // CLAIM: Asserting the host link preserves the marker action on the linked row.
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
    // CLAIM: Reading Code.Visible keeps the marker action on the inserted detail.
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
    // CLAIM: Reading Marker.Enabled keeps the marker action on the inserted detail.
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
    // CLAIM: Reading Code.Editable keeps the marker action on the inserted detail.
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
    // CLAIM: The typed read gives zero and Marker still acts on the stored row.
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
    // CLAIM: First selects the only header and Marker increments the linked detail.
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
    // CLAIM: Next finds no other header and Marker still increments the detail.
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
    // CLAIM: Both repeated key actions report a duplicate and show the stored row.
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
    // CLAIM: Marker can increment the stored row after the duplicate.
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
    // CLAIM: Reading all three controls after a duplicate leaves Marker on the stored row.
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
    // CLAIM: Mixed reads preserve the link for each repeated duplicate.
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
    // CLAIM: Marker increments the external value to 6 and preserves the original input.
    var
        Host: TestPage "PAG ON Assist Document";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        CheckModifiedDetail(Host, false);
    end;

    [Test]
    procedure AssistEdit_ReadThenModify_ThenMarker()
    // CLAIM: After a part read, Marker increments the external value to 6 and preserves the original input.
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
    // CLAIM: Marker increments the external value to 6 and preserves the changed input.
    var
        Host: TestPage "PAG ON Assist Document";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        CheckModifiedDetail(Host, true);
    end;

    [Test]
    procedure AssistEdit_ReadThenModifyBothFields_ThenMarker()
    // CLAIM: After a part read, Marker increments the external value to 6 and preserves the changed input.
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
    // CLAIM: Delete leaves Marker with a missing-key error and no replacement row.
    var
        Host: TestPage "PAG ON Assist Document";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        CheckDeletedDetail(Host, false);
    end;

    [Test]
    procedure AssistEdit_ReadThenDelete_ThenMarker()
    // CLAIM: After a part read, Delete leaves Marker with a missing-key error and no replacement row.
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
    // CLAIM: DeleteAll leaves Marker with a missing-key error and no replacement row.
    var
        Host: TestPage "PAG ON Assist Document";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        CheckDeletedDetail(Host, true);
    end;

    [Test]
    procedure AssistEdit_ReadThenDeleteAll_ThenMarker()
    // CLAIM: After a part read, DeleteAll leaves Marker with a missing-key error and no replacement row.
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

    [Test]
    procedure AssistEdit_DeleteThenKey_ReinsertsLinkedRow()
    // CLAIM: After Delete, the key action inserts the linked detail again and the controls are blank.
    var
        Host: TestPage "PAG ON Assist Document";
        Detail: Record "PAG ON Assist Detail Row";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        Detail.Get('DETAIL-A');
        Detail.Delete();
        Host.Detail.Code.AssistEdit();
        CheckOriginalDetail();
        CheckPart(Host, '', '', '');
        Host.Close();
    end;

    [Test]
    procedure AssistEdit_DeleteAllThenKey_ReinsertsLinkedRow()
    // CLAIM: After DeleteAll, the key action inserts the linked detail again and the controls are blank.
    var
        Host: TestPage "PAG ON Assist Document";
        Detail: Record "PAG ON Assist Detail Row";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        Detail.Get('DETAIL-A');
        Detail.DeleteAll();
        Host.Detail.Code.AssistEdit();
        CheckOriginalDetail();
        CheckPart(Host, '', '', '');
        Host.Close();
    end;

    [Test]
    procedure AssistEdit_DeleteThenFailedMarker_ShowsEmptyPart()
    // CLAIM: A failed marker action on a deleted detail leaves the table and all three controls empty.
    var
        Host: TestPage "PAG ON Assist Document";
        Detail: Record "PAG ON Assist Detail Row";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        Detail.Get('DETAIL-A');
        Detail.Delete();
        ClearLastError();
        if TryMarker(Host) then
            Error('Marker unexpectedly succeeded after deletion.');
        if GetLastErrorText() <> 'The PAG ON Assist Detail Row does not exist. Identification fields and values: Code=''DETAIL-A''' then
            Error('Unexpected marker error [%1].', GetLastErrorText());
        if not Detail.IsEmpty() then
            Error('Marker recreated the detail.');
        CheckPart(Host, '', '', '');
        Host.Close();
    end;

    [Test]
    procedure AssistEdit_DeleteAllThenFailedMarker_ShowsEmptyPart()
    // CLAIM: A failed marker action after DeleteAll leaves each control and the table empty.
    var
        Host: TestPage "PAG ON Assist Document";
        Detail: Record "PAG ON Assist Detail Row";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        Detail.Get('DETAIL-A');
        Detail.DeleteAll();
        ClearLastError();
        if TryMarker(Host) then
            Error('Marker unexpectedly succeeded after deletion.');
        if GetLastErrorText() <> 'The PAG ON Assist Detail Row does not exist. Identification fields and values: Code=''DETAIL-A''' then
            Error('Unexpected marker error [%1].', GetLastErrorText());
        if not Detail.IsEmpty() then
            Error('Marker recreated the detail.');
        CheckPart(Host, '', '', '');
        Host.Close();
    end;

    [Test]
    procedure AssistEdit_FailedMarkerThenKey_ReinsertsLinkedRow()
    // CLAIM: The key action after the missing-row error restores the detail with blank controls without an intervening part read.
    var
        Host: TestPage "PAG ON Assist Document";
        Detail: Record "PAG ON Assist Detail Row";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        Detail.Get('DETAIL-A');
        Detail.Delete();
        ClearLastError();
        if TryMarker(Host) then
            Error('Marker unexpectedly succeeded after deletion.');
        if GetLastErrorText() <> 'The PAG ON Assist Detail Row does not exist. Identification fields and values: Code=''DETAIL-A''' then
            Error('Unexpected marker error [%1].', GetLastErrorText());
        if not Detail.IsEmpty() then
            Error('Marker recreated the detail.');
        Host.Detail.Code.AssistEdit();
        CheckOriginalDetail();
        CheckPart(Host, '', '', '');
        Host.Close();
    end;

    [Test]
    procedure AssistEdit_FailedMarkerReadThenKey_ReinsertsLinkedRow()
    // CLAIM: The key action after the missing-row error restores the detail with blank controls after reading the part.
    var
        Host: TestPage "PAG ON Assist Document";
        Detail: Record "PAG ON Assist Detail Row";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        Detail.Get('DETAIL-A');
        Detail.Delete();
        ClearLastError();
        if TryMarker(Host) then
            Error('Marker unexpectedly succeeded after deletion.');
        if GetLastErrorText() <> 'The PAG ON Assist Detail Row does not exist. Identification fields and values: Code=''DETAIL-A''' then
            Error('Unexpected marker error [%1].', GetLastErrorText());
        if not Detail.IsEmpty() then
            Error('Marker recreated the detail.');
        CheckPart(Host, '', '', '');
        Host.Detail.Code.AssistEdit();
        CheckOriginalDetail();
        CheckPart(Host, '', '', '');
        Host.Close();
    end;

    [Test]
    procedure AssistEdit_ReinsertThenMarker_UpdatesNewRow()
    // CLAIM: After reinsertion the marker action updates the replacement row and displays its stored input.
    var
        Host: TestPage "PAG ON Assist Document";
        Detail: Record "PAG ON Assist Detail Row";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        Detail.Get('DETAIL-A');
        Detail.Delete();
        Host.Detail.Code.AssistEdit();
        CheckOriginalDetail();
        CheckPart(Host, '', '', '');
        Host.Detail.Marker.AssistEdit();
        Detail.Get('DETAIL-A');
        Detail.TestField(Marker, 2);
        Detail.TestField("Before Assist", 'DETAIL-A');
        CheckPart(Host, 'DETAIL-A', '2', 'DETAIL-A');
        Host.Close();
    end;

    [Test]
    procedure AssistEdit_MarkerThenKey_RejectsDuplicate()
    // CLAIM: After Marker, the key action fails inside the try call and leaves the stored and displayed marker at 2.
    var
        Host: TestPage "PAG ON Assist Document";
        Detail: Record "PAG ON Assist Detail Row";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        Host.Detail.Marker.AssistEdit();
        CheckDuplicateKey(Host);
        Detail.Get('DETAIL-A');
        Detail.TestField(Marker, 2);
        Detail.TestField("Before Assist", 'DETAIL-A');
        CheckPart(Host, 'DETAIL-A', '2', 'DETAIL-A');
        Host.Close();
    end;

    [Test]
    procedure AssistEdit_ModifyThenKey_RejectsDuplicate()
    // CLAIM: After Modify, the key action fails inside the try call and leaves the stored and displayed marker at 5.
    var
        Host: TestPage "PAG ON Assist Document";
        Detail: Record "PAG ON Assist Detail Row";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        Detail.Get('DETAIL-A');
        Detail.Marker := 5;
        Detail."Before Assist" := 'EXTERNAL';
        Detail.Modify();
        CheckDuplicateKey(Host);
        Detail.Get('DETAIL-A');
        Detail.TestField(Marker, 5);
        Detail.TestField("Before Assist", 'EXTERNAL');
        CheckPart(Host, 'DETAIL-A', '5', 'EXTERNAL');
        Host.Close();
    end;

    [Test]
    procedure AssistEdit_PartFirstThenKey_RejectsDuplicate()
    // CLAIM: After PartFirst, the key action fails inside the try call and leaves the stored and displayed marker at 1.
    var
        Host: TestPage "PAG ON Assist Document";
        Detail: Record "PAG ON Assist Detail Row";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        if not Host.Detail.First() then
            Error('First did not find the linked detail.');
        CheckDuplicateKey(Host);
        Detail.Get('DETAIL-A');
        Detail.TestField(Marker, 1);
        Detail.TestField("Before Assist", 'DETAIL-A');
        CheckPart(Host, 'DETAIL-A', '1', 'DETAIL-A');
        Host.Close();
    end;

    [Test]
    procedure AssistEdit_PartGoToKeyThenKey_RejectsDuplicate()
    // CLAIM: After PartGoToKey, the key action fails inside the try call and leaves the stored and displayed marker at 1.
    var
        Host: TestPage "PAG ON Assist Document";
        Detail: Record "PAG ON Assist Detail Row";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        if not Host.Detail.GoToKey('DETAIL-A') then
            Error('GoToKey did not find the linked detail.');
        CheckDuplicateKey(Host);
        Detail.Get('DETAIL-A');
        Detail.TestField(Marker, 1);
        Detail.TestField("Before Assist", 'DETAIL-A');
        CheckPart(Host, 'DETAIL-A', '1', 'DETAIL-A');
        Host.Close();
    end;

    [Test]
    procedure AssistEdit_HostRoundTripThenKey_RejectsDuplicate()
    // CLAIM: After HostRoundTrip, the key action fails inside the try call and leaves the stored and displayed marker at 1.
    var
        Host: TestPage "PAG ON Assist Document";
        Header: Record "PAG ON Assist Header";
        Detail: Record "PAG ON Assist Detail Row";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        Header.Id := 2;
        Header."Detail Code" := 'DETAIL-B';
        Header.Insert();
        if not Host.GoToKey(2) then
            Error('The second header was not found.');
        Host."Detail Code".AssertEquals('DETAIL-B');
        if not Host.GoToKey(1) then
            Error('The first header was not found.');
        Host."Detail Code".AssertEquals('DETAIL-A');
        CheckDuplicateKey(Host);
        Detail.Get('DETAIL-A');
        Detail.TestField(Marker, 1);
        Detail.TestField("Before Assist", 'DETAIL-A');
        CheckPart(Host, 'DETAIL-A', '1', 'DETAIL-A');
        Host.Close();
    end;

    [Test]
    procedure AssistEdit_MarkerThenDeleteThenKey_Reinserts()
    // CLAIM: After Marker and Delete, Key reinserts the row and leaves all controls blank.
    var
        Host: TestPage "PAG ON Assist Document";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        Host.Detail.Marker.AssistEdit();
        RemovePositionedDetail(false, 2);
        CheckKeyAfterRemoval(Host, false);
    end;

    [Test]
    procedure AssistEdit_MarkerThenDeleteThenMarker_MissingRow()
    // CLAIM: After Marker and Delete, Marker reports the missing row and leaves all controls blank.
    var
        Host: TestPage "PAG ON Assist Document";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        Host.Detail.Marker.AssistEdit();
        RemovePositionedDetail(false, 2);
        CheckMarkerAfterRemoval(Host);
    end;

    [Test]
    procedure AssistEdit_MarkerThenDeleteAllThenKey_Reinserts()
    // CLAIM: After Marker and DeleteAll, Key reinserts the row and leaves all controls blank.
    var
        Host: TestPage "PAG ON Assist Document";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        Host.Detail.Marker.AssistEdit();
        RemovePositionedDetail(true, 2);
        CheckKeyAfterRemoval(Host, false);
    end;

    [Test]
    procedure AssistEdit_MarkerThenDeleteAllThenMarker_MissingRow()
    // CLAIM: After Marker and DeleteAll, Marker reports the missing row and leaves all controls blank.
    var
        Host: TestPage "PAG ON Assist Document";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        Host.Detail.Marker.AssistEdit();
        RemovePositionedDetail(true, 2);
        CheckMarkerAfterRemoval(Host);
    end;

    [Test]
    procedure AssistEdit_DuplicateThenDeleteThenKey_Reinserts()
    // CLAIM: After Duplicate and Delete, Key reinserts the row and displays DETAIL-A, 1 and LOCAL.
    var
        Host: TestPage "PAG ON Assist Document";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        CheckDuplicateKey(Host);
        RemovePositionedDetail(false, 1);
        CheckKeyAfterRemoval(Host, true);
    end;

    [Test]
    procedure AssistEdit_DuplicateThenDeleteThenMarker_MissingRow()
    // CLAIM: After Duplicate and Delete, Marker reports the missing row and leaves all controls blank.
    var
        Host: TestPage "PAG ON Assist Document";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        CheckDuplicateKey(Host);
        RemovePositionedDetail(false, 1);
        CheckMarkerAfterRemoval(Host);
    end;

    [Test]
    procedure AssistEdit_DuplicateThenDeleteAllThenKey_Reinserts()
    // CLAIM: After Duplicate and DeleteAll, Key reinserts the row and displays DETAIL-A, 1 and LOCAL.
    var
        Host: TestPage "PAG ON Assist Document";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        CheckDuplicateKey(Host);
        RemovePositionedDetail(true, 1);
        CheckKeyAfterRemoval(Host, true);
    end;

    [Test]
    procedure AssistEdit_DuplicateThenDeleteAllThenMarker_MissingRow()
    // CLAIM: After Duplicate and DeleteAll, Marker reports the missing row and leaves all controls blank.
    var
        Host: TestPage "PAG ON Assist Document";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        CheckDuplicateKey(Host);
        RemovePositionedDetail(true, 1);
        CheckMarkerAfterRemoval(Host);
    end;

    [Test]
    procedure AssistEdit_FirstThenDeleteThenKey_Reinserts()
    // CLAIM: After First and Delete, Key reinserts the row and displays DETAIL-A, 1 and LOCAL.
    var
        Host: TestPage "PAG ON Assist Document";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        if not Host.Detail.First() then
            Error('First did not find the linked detail.');
        RemovePositionedDetail(false, 1);
        CheckKeyAfterRemoval(Host, true);
    end;

    [Test]
    procedure AssistEdit_FirstThenDeleteThenMarker_MissingRow()
    // CLAIM: After First and Delete, Marker reports the missing row and leaves all controls blank.
    var
        Host: TestPage "PAG ON Assist Document";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        if not Host.Detail.First() then
            Error('First did not find the linked detail.');
        RemovePositionedDetail(false, 1);
        CheckMarkerAfterRemoval(Host);
    end;

    [Test]
    procedure AssistEdit_FirstThenDeleteAllThenKey_Reinserts()
    // CLAIM: After First and DeleteAll, Key reinserts the row and displays DETAIL-A, 1 and LOCAL.
    var
        Host: TestPage "PAG ON Assist Document";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        if not Host.Detail.First() then
            Error('First did not find the linked detail.');
        RemovePositionedDetail(true, 1);
        CheckKeyAfterRemoval(Host, true);
    end;

    [Test]
    procedure AssistEdit_FirstThenDeleteAllThenMarker_MissingRow()
    // CLAIM: After First and DeleteAll, Marker reports the missing row and leaves all controls blank.
    var
        Host: TestPage "PAG ON Assist Document";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        if not Host.Detail.First() then
            Error('First did not find the linked detail.');
        RemovePositionedDetail(true, 1);
        CheckMarkerAfterRemoval(Host);
    end;

    [Test]
    procedure AssistEdit_GoToKeyThenDeleteThenKey_Reinserts()
    // CLAIM: After GoToKey and Delete, Key reinserts the row and displays DETAIL-A, 1 and LOCAL.
    var
        Host: TestPage "PAG ON Assist Document";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        if not Host.Detail.GoToKey('DETAIL-A') then
            Error('GoToKey did not find the linked detail.');
        RemovePositionedDetail(false, 1);
        CheckKeyAfterRemoval(Host, true);
    end;

    [Test]
    procedure AssistEdit_GoToKeyThenDeleteThenMarker_MissingRow()
    // CLAIM: After GoToKey and Delete, Marker reports the missing row and leaves all controls blank.
    var
        Host: TestPage "PAG ON Assist Document";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        if not Host.Detail.GoToKey('DETAIL-A') then
            Error('GoToKey did not find the linked detail.');
        RemovePositionedDetail(false, 1);
        CheckMarkerAfterRemoval(Host);
    end;

    [Test]
    procedure AssistEdit_GoToKeyThenDeleteAllThenKey_Reinserts()
    // CLAIM: After GoToKey and DeleteAll, Key reinserts the row and displays DETAIL-A, 1 and LOCAL.
    var
        Host: TestPage "PAG ON Assist Document";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        if not Host.Detail.GoToKey('DETAIL-A') then
            Error('GoToKey did not find the linked detail.');
        RemovePositionedDetail(true, 1);
        CheckKeyAfterRemoval(Host, true);
    end;

    [Test]
    procedure AssistEdit_GoToKeyThenDeleteAllThenMarker_MissingRow()
    // CLAIM: After GoToKey and DeleteAll, Marker reports the missing row and leaves all controls blank.
    var
        Host: TestPage "PAG ON Assist Document";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        if not Host.Detail.GoToKey('DETAIL-A') then
            Error('GoToKey did not find the linked detail.');
        RemovePositionedDetail(true, 1);
        CheckMarkerAfterRemoval(Host);
    end;

    [Test]
    procedure AssistEdit_DeleteThenEmptyFirstThenKey_Reinserts()
    // CLAIM: After deleting the current row and a failed First, the key action inserts the linked row with an empty display.
    var
        Host: TestPage "PAG ON Assist Document";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        Host.Detail.Marker.AssistEdit();
        RemovePositionedDetail(false, 2);
        if Host.Detail.First() then
            Error('First found a detail after deletion.');
        CheckKeyAfterRemoval(Host, false);
    end;

    [Test]
    procedure AssistEdit_DeleteThenEmptyFirstThenMarker_MissingRow()
    // CLAIM: After deleting the current row and a failed First, Marker reports the missing row with an empty display.
    var
        Host: TestPage "PAG ON Assist Document";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        Host.Detail.Marker.AssistEdit();
        RemovePositionedDetail(false, 2);
        if Host.Detail.First() then
            Error('First found a detail after deletion.');
        CheckMarkerAfterRemoval(Host);
    end;

    [Test]
    procedure AssistEdit_MarkerThenFirstThenDeleteThenKey()
    // CLAIM: After Marker then First and Delete, Key reinserts the row and shows DETAIL-A, 1 and LOCAL.
    var
        Host: TestPage "PAG ON Assist Document";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        Host.Detail.Marker.AssistEdit();
        if not Host.Detail.First() then
            Error('First did not find the linked detail.');
        RemovePositionedDetail(false, 2);
        CheckKeyAfterRemoval(Host, true);
    end;

    [Test]
    procedure AssistEdit_MarkerThenGoToKeyThenDeleteThenKey()
    // CLAIM: After Marker then GoToKey and Delete, Key reinserts the row and shows DETAIL-A, 1 and LOCAL.
    var
        Host: TestPage "PAG ON Assist Document";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        Host.Detail.Marker.AssistEdit();
        if not Host.Detail.GoToKey('DETAIL-A') then
            Error('GoToKey did not find the linked detail.');
        RemovePositionedDetail(false, 2);
        CheckKeyAfterRemoval(Host, true);
    end;

    [Test]
    procedure AssistEdit_MarkerThenHostRoundTripThenDeleteThenKey()
    // CLAIM: After Marker then HostRoundTrip and Delete, Key reinserts the row and shows DETAIL-A, 1 and LOCAL.
    var
        Host: TestPage "PAG ON Assist Document";
        Header: Record "PAG ON Assist Header";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        Host.Detail.Marker.AssistEdit();
        Header.Id := 2;
        Header."Detail Code" := 'DETAIL-B';
        Header.Insert();
        if not Host.GoToKey(2) then
            Error('The second header was not found.');
        Host."Detail Code".AssertEquals('DETAIL-B');
        if not Host.GoToKey(1) then
            Error('The first header was not found.');
        Host."Detail Code".AssertEquals('DETAIL-A');
        RemovePositionedDetail(false, 2);
        CheckKeyAfterRemoval(Host, true);
    end;

    [Test]
    procedure AssistEdit_HostRoundTripThenDeleteThenKey()
    // CLAIM: After HostRoundTrip and Delete, Key reinserts the row and shows DETAIL-A, 1 and LOCAL.
    var
        Host: TestPage "PAG ON Assist Document";
        Header: Record "PAG ON Assist Header";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        Header.Id := 2;
        Header."Detail Code" := 'DETAIL-B';
        Header.Insert();
        if not Host.GoToKey(2) then
            Error('The second header was not found.');
        Host."Detail Code".AssertEquals('DETAIL-B');
        if not Host.GoToKey(1) then
            Error('The first header was not found.');
        Host."Detail Code".AssertEquals('DETAIL-A');
        RemovePositionedDetail(false, 1);
        CheckKeyAfterRemoval(Host, true);
    end;

    [Test]
    procedure AssistEdit_DuplicateThenDeleteEmptyFirstThenKey()
    // CLAIM: After Duplicate, Delete and an empty First, Key reinserts the row and leaves the controls blank.
    var
        Host: TestPage "PAG ON Assist Document";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        CheckDuplicateKey(Host);
        RemovePositionedDetail(false, 1);
        if Host.Detail.First() then
            Error('First found a detail after deletion.');
        CheckKeyAfterRemoval(Host, false);
    end;

    [Test]
    procedure AssistEdit_FirstThenDeleteEmptyFirstThenKey()
    // CLAIM: After First, Delete and an empty First, Key reinserts the row and leaves the controls blank.
    var
        Host: TestPage "PAG ON Assist Document";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        if not Host.Detail.First() then
            Error('First did not find the linked detail.');
        RemovePositionedDetail(false, 1);
        if Host.Detail.First() then
            Error('First found a detail after deletion.');
        CheckKeyAfterRemoval(Host, false);
    end;

    [Test]
    procedure AssistEdit_GoToKeyThenDeleteEmptyFirstThenKey()
    // CLAIM: After GoToKey, Delete and an empty First, Key reinserts the row and leaves the controls blank.
    var
        Host: TestPage "PAG ON Assist Document";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        if not Host.Detail.GoToKey('DETAIL-A') then
            Error('GoToKey did not find the linked detail.');
        RemovePositionedDetail(false, 1);
        if Host.Detail.First() then
            Error('First found a detail after deletion.');
        CheckKeyAfterRemoval(Host, false);
    end;

    [Test]
    procedure AssistEdit_MarkerThenFirstThenTwoReplacements()
    // CLAIM: After Marker then First, a second Delete and Key shows DETAIL-A, 1 and LOCAL again.
    var
        Host: TestPage "PAG ON Assist Document";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        Host.Detail.Marker.AssistEdit();
        if not Host.Detail.First() then
            Error('First did not find the linked detail.');
        ReplaceShownRow(Host, false, 2);
        ReplaceShownRow(Host, false, 1);
        Host.Close();
    end;

    [Test]
    procedure AssistEdit_MarkerThenGoToKeyThenTwoReplacementsDeleteAll()
    // CLAIM: After Marker then GoToKey, a second DeleteAll and Key shows DETAIL-A, 1 and LOCAL again.
    var
        Host: TestPage "PAG ON Assist Document";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        Host.Detail.Marker.AssistEdit();
        if not Host.Detail.GoToKey('DETAIL-A') then
            Error('GoToKey did not find the linked detail.');
        ReplaceShownRow(Host, true, 2);
        ReplaceShownRow(Host, true, 1);
        Host.Close();
    end;

    [Test]
    procedure AssistEdit_MarkerThenHostRoundTripThenTwoReplacements()
    // CLAIM: After Marker then a host round trip, a second Delete and Key shows DETAIL-A, 1 and LOCAL again.
    var
        Host: TestPage "PAG ON Assist Document";
        Header: Record "PAG ON Assist Header";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        Host.Detail.Marker.AssistEdit();
        Header.Id := 2;
        Header."Detail Code" := 'DETAIL-B';
        Header.Insert();
        if not Host.GoToKey(2) then
            Error('The second header was not found.');
        if not Host.GoToKey(1) then
            Error('The first header was not found.');
        ReplaceShownRow(Host, false, 2);
        ReplaceShownRow(Host, false, 1);
        Host.Close();
    end;

    [Test]
    procedure AssistEdit_MarkerThenTwoReplacements_StaysBlank()
    // CLAIM: After Marker without positioning, two Delete and Key rounds both leave the controls blank.
    var
        Host: TestPage "PAG ON Assist Document";
    begin
        Initialize();
        InsertLinkedDetail(Host);
        Host.Detail.Marker.AssistEdit();
        RemovePositionedDetail(false, 2);
        Host.Detail.Code.AssistEdit();
        CheckOriginalDetail();
        CheckPart(Host, '', '', '');
        RemovePositionedDetail(false, 1);
        CheckKeyAfterRemoval(Host, false);
    end;

    [Test]
    procedure AssistEdit_MarkerFirstShownThenFirstThenDelete()
    // CLAIM: First on a shown replacement saves LOCAL, and the next Delete and Key shows the key value as input.
    begin
        CheckMoveOnShownRow(true, false, false);
    end;

    [Test]
    procedure AssistEdit_MarkerFirstShownThenFirstThenDeleteAll()
    // CLAIM: The same with DeleteAll.
    begin
        CheckMoveOnShownRow(true, false, true);
    end;

    [Test]
    procedure AssistEdit_MarkerFirstShownThenGoToKeyThenDelete()
    // CLAIM: GoToKey on a shown replacement behaves like First.
    begin
        CheckMoveOnShownRow(true, true, false);
    end;

    [Test]
    procedure AssistEdit_MarkerFirstShownThenGoToKeyThenDeleteAll()
    // CLAIM: The same with DeleteAll.
    begin
        CheckMoveOnShownRow(true, true, true);
    end;

    [Test]
    procedure AssistEdit_FirstShownThenFirstThenDelete()
    // CLAIM: Without Marker, First on a shown replacement behaves the same.
    begin
        CheckMoveOnShownRow(false, false, false);
    end;

    [Test]
    procedure AssistEdit_FirstShownThenGoToKeyThenDelete()
    // CLAIM: Without Marker, GoToKey on a shown replacement behaves the same.
    begin
        CheckMoveOnShownRow(false, true, false);
    end;

    [Test]
    procedure AssistEdit_MarkerShownThenDeleteThenFirst()
    // CLAIM: After Delete of a shown replacement, First returns true, keeps the values and Key shows LOCAL.
    begin
        CheckFirstAfterShownRemoval(true, 1, false);
    end;

    [Test]
    procedure AssistEdit_MarkerShownThenDeleteAllThenFirst()
    // CLAIM: The same with DeleteAll.
    begin
        CheckFirstAfterShownRemoval(true, 1, true);
    end;

    [Test]
    procedure AssistEdit_MarkerTwoShownThenDeleteThenFirst()
    // CLAIM: The same after two shown replacements.
    begin
        CheckFirstAfterShownRemoval(true, 2, false);
    end;

    [Test]
    procedure AssistEdit_MarkerTwoShownThenDeleteAllThenFirst()
    // CLAIM: The same after two shown replacements and DeleteAll.
    begin
        CheckFirstAfterShownRemoval(true, 2, true);
    end;

    [Test]
    procedure AssistEdit_PlainShownThenDeleteThenFirst()
    // CLAIM: The same without Marker.
    begin
        CheckFirstAfterShownRemoval(false, 1, false);
    end;

    [Test]
    procedure AssistEdit_PlainShownThenDeleteAllThenFirst()
    // CLAIM: The same without Marker and with DeleteAll.
    begin
        CheckFirstAfterShownRemoval(false, 1, true);
    end;

    [Test]
    procedure AssistEdit_MarkerShownThenDeleteThenMarkerThenKey()
    // CLAIM: After Delete of a shown replacement, Marker raises does-not-exist, Key shows the row, and Close raises a SystemId error.
    begin
        CheckMarkerAfterShownRemoval(true, false);
    end;

    [Test]
    procedure AssistEdit_MarkerShownThenDeleteAllThenMarkerThenKey()
    // CLAIM: After DeleteAll, Key after the Marker error raises a validation error but inserts the row.
    begin
        CheckMarkerAfterShownRemoval(true, true);
    end;

    [Test]
    procedure AssistEdit_PlainShownThenDeleteThenMarkerThenKey()
    // CLAIM: The same without the first Marker.
    begin
        CheckMarkerAfterShownRemoval(false, false);
    end;

    [Test]
    procedure AssistEdit_PlainShownThenDeleteAllThenMarkerThenKey()
    // CLAIM: The same without the first Marker and with DeleteAll.
    begin
        CheckMarkerAfterShownRemoval(false, true);
    end;

    [Test]
    procedure AssistEdit_HostNextPreviousThenDeleteTwice()
    // CLAIM: After host Next and Previous, each Delete and Key shows LOCAL.
    begin
        CheckMoveBeforeRemoval('HostNextPrevious', false);
    end;

    [Test]
    procedure AssistEdit_HostNextPreviousThenDeleteAllTwice()
    // CLAIM: The same with DeleteAll.
    begin
        CheckMoveBeforeRemoval('HostNextPrevious', true);
    end;

    [Test]
    procedure AssistEdit_HostFirstSameRowThenDeleteTwice()
    // CLAIM: After host First on the same row, each Delete and Key shows LOCAL.
    begin
        CheckMoveBeforeRemoval('HostFirstSame', false);
    end;

    [Test]
    procedure AssistEdit_HostNextFirstThenDeleteTwice()
    // CLAIM: After host Next and First, each Delete and Key shows LOCAL.
    begin
        CheckMoveBeforeRemoval('HostNextFirst', false);
    end;

    [Test]
    procedure AssistEdit_HostNextFirstThenDeleteAllTwice()
    // CLAIM: The same with DeleteAll.
    begin
        CheckMoveBeforeRemoval('HostNextFirst', true);
    end;

    [Test]
    procedure AssistEdit_HostGoToKeyTripThenDeleteTwice()
    // CLAIM: After host GoToKey away and back, each Delete and Key shows LOCAL.
    begin
        CheckMoveBeforeRemoval('HostGoToKey', false);
    end;

    [Test]
    procedure AssistEdit_HostGoToKeyTripThenDeleteAllTwice()
    // CLAIM: The same with DeleteAll.
    begin
        CheckMoveBeforeRemoval('HostGoToKey', true);
    end;

    [Test]
    procedure AssistEdit_PartFirstThenDeleteTwice()
    // CLAIM: After part First, each Delete and Key shows LOCAL.
    begin
        CheckMoveBeforeRemoval('PartFirst', false);
    end;

    [Test]
    procedure AssistEdit_PartFirstThenDeleteAllTwice()
    // CLAIM: The same with DeleteAll.
    begin
        CheckMoveBeforeRemoval('PartFirst', true);
    end;

    [Test]
    procedure AssistEdit_PartGoToKeyThenDeleteTwice()
    // CLAIM: After part GoToKey, each Delete and Key shows LOCAL.
    begin
        CheckMoveBeforeRemoval('PartGoToKey', false);
    end;

    [Test]
    procedure AssistEdit_PartGoToKeyThenDeleteAllTwice()
    // CLAIM: The same with DeleteAll.
    begin
        CheckMoveBeforeRemoval('PartGoToKey', true);
    end;

    [Test]
    procedure AssistEdit_PartFilterSetRemovedThenDeleteTwice()
    // CLAIM: After a part filter is set and removed, each Delete and Key shows LOCAL.
    begin
        CheckMoveBeforeRemoval('PartFilter', false);
    end;

    [Test]
    procedure AssistEdit_PartFilterSetRemovedThenDeleteAllTwice()
    // CLAIM: The same with DeleteAll.
    begin
        CheckMoveBeforeRemoval('PartFilter', true);
    end;

    [Test]
    procedure AssistEdit_PartNextThenDeleteTwice()
    // CLAIM: Part Next returns false and shows the row; each Delete and Key shows LOCAL.
    begin
        CheckMoveBeforeRemoval('PartNext', false);
    end;

    [Test]
    procedure AssistEdit_PartNextThenDeleteAllTwice()
    // CLAIM: The same with DeleteAll.
    begin
        CheckMoveBeforeRemoval('PartNext', true);
    end;

    [Test]
    procedure AssistEdit_PartLastThenDeleteTwice()
    // CLAIM: Part Last returns false and shows the row; each Delete and Key shows LOCAL.
    begin
        CheckMoveBeforeRemoval('PartLast', false);
    end;

    [Test]
    procedure AssistEdit_PartLastThenDeleteAllTwice()
    // CLAIM: The same with DeleteAll.
    begin
        CheckMoveBeforeRemoval('PartLast', true);
    end;

    local procedure ShowReplacement(var Host: TestPage "PAG ON Assist Document"; UseMarker: Boolean; AllRows: Boolean)
    var
        Marker: Integer;
    begin
        InsertLinkedDetail(Host);
        Marker := 1;
        if UseMarker then begin
            Host.Detail.Marker.AssistEdit();
            Marker := 2;
        end;
        if not Host.Detail.First() then
            Error('First did not find the linked detail.');
        ReplaceShownRow(Host, AllRows, Marker);
    end;

    local procedure CheckMoveOnShownRow(UseMarker: Boolean; UseGoToKey: Boolean; AllRows: Boolean)
    var
        Host: TestPage "PAG ON Assist Document";
        Detail: Record "PAG ON Assist Detail Row";
    begin
        Initialize();
        ShowReplacement(Host, UseMarker, AllRows);
        if UseGoToKey then begin
            if not Host.Detail.GoToKey('DETAIL-A') then
                Error('GoToKey did not find the shown row.');
        end else
            if not Host.Detail.First() then
                Error('First did not find the shown row.');
        CheckPart(Host, 'DETAIL-A', '1', 'LOCAL');
        Detail.Get('DETAIL-A');
        Detail.TestField(Marker, 1);
        Detail.TestField("Before Assist", 'LOCAL');
        if AllRows then
            Detail.DeleteAll()
        else
            Detail.Delete();
        Host.Detail.Code.AssistEdit();
        CheckOriginalDetail();
        CheckPart(Host, 'DETAIL-A', '1', 'DETAIL-A');
        ReplaceShownRow(Host, AllRows, 1);
        Host.Close();
    end;

    local procedure CheckFirstAfterShownRemoval(UseMarker: Boolean; Replacements: Integer; AllRows: Boolean)
    var
        Host: TestPage "PAG ON Assist Document";
        Detail: Record "PAG ON Assist Detail Row";
    begin
        Initialize();
        ShowReplacement(Host, UseMarker, AllRows);
        if Replacements = 2 then
            ReplaceShownRow(Host, AllRows, 1);
        RemovePositionedDetail(AllRows, 1);
        if not Host.Detail.First() then
            Error('First returned false on the removed row.');
        CheckPart(Host, 'DETAIL-A', '1', 'LOCAL');
        if not Detail.IsEmpty() then
            Error('First stored a detail.');
        CheckKeyAfterRemoval(Host, true);
    end;

    local procedure CheckMarkerAfterShownRemoval(UseMarker: Boolean; AllRows: Boolean)
    var
        Host: TestPage "PAG ON Assist Document";
        Detail: Record "PAG ON Assist Detail Row";
    begin
        Initialize();
        ShowReplacement(Host, UseMarker, AllRows);
        RemovePositionedDetail(AllRows, 1);
        ClearLastError();
        if TryMarker(Host) then
            Error('Marker unexpectedly succeeded after deletion.');
        if GetLastErrorText() <> 'The PAG ON Assist Detail Row does not exist. Identification fields and values: Code=''DETAIL-A''' then
            Error('Unexpected marker error [%1].', GetLastErrorText());
        if not Detail.IsEmpty() then
            Error('Marker recreated the detail.');
        CheckPart(Host, 'DETAIL-A', '1', 'LOCAL');
        if AllRows then begin
            ClearLastError();
            if TryRepeatKey(Host) then
                Error('Key unexpectedly succeeded after the failed Marker.');
            if GetLastErrorText() <> 'Validation error for Field: ,  Message = ''The PAG ON Assist Detail Row does not exist. Identification fields and values: Code=''DETAIL-A''''' then
                Error('Unexpected key error [%1].', GetLastErrorText());
        end else
            Host.Detail.Code.AssistEdit();
        CheckOriginalDetail();
        CheckPart(Host, 'DETAIL-A', '1', 'LOCAL');
        CheckDuplicateKey(Host);
        if AllRows then begin
            Host.Close();
            exit;
        end;
        asserterror Host.Close();
        CheckSystemIdCloseError();
    end;

    local procedure CheckSystemIdCloseError()
    var
        MessageText: Text;
    begin
        MessageText := GetLastErrorText();
        if (GetLastErrorCode() <> 'TestWrapped') or
           (StrPos(MessageText, 'You cannot change the value of the SystemId field.') = 0) or
           (StrPos(MessageText, 'Table: PAG ON Assist Detail Row') = 0) or
           (StrPos(MessageText, 'Identification fields and values:') = 0) or
           (StrPos(MessageText, 'Code=''DETAIL-A''') = 0)
        then
            Error('Unexpected close error [%1] [%2].', GetLastErrorCode(), MessageText);
    end;

    local procedure CheckMoveBeforeRemoval(Move: Text; AllRows: Boolean)
    var
        Host: TestPage "PAG ON Assist Document";
        Header: Record "PAG ON Assist Header";
        Round: Integer;
    begin
        Initialize();
        InsertLinkedDetail(Host);
        if CopyStr(Move, 1, 4) = 'Host' then begin
            Header.Id := 2;
            Header."Detail Code" := 'DETAIL-B';
            Header.Insert();
        end;
        case Move of
            'HostNextPrevious':
                begin
                    if not Host.Next() then
                        Error('Host Next returned false.');
                    if not Host.Previous() then
                        Error('Host Previous returned false.');
                end;
            'HostFirstSame':
                if not Host.First() then
                    Error('Host First returned false.');
            'HostNextFirst':
                begin
                    if not Host.Next() then
                        Error('Host Next returned false.');
                    if not Host.First() then
                        Error('Host First returned false.');
                end;
            'HostGoToKey':
                begin
                    if not Host.GoToKey(2) then
                        Error('The second header was not found.');
                    if not Host.GoToKey(1) then
                        Error('The first header was not found.');
                end;
            'PartFirst':
                if not Host.Detail.First() then
                    Error('Part First returned false.');
            'PartGoToKey':
                if not Host.Detail.GoToKey('DETAIL-A') then
                    Error('Part GoToKey returned false.');
            'PartFilter':
                begin
                    Host.Detail.Filter.SetFilter(Code, 'DETAIL-A');
                    CheckPart(Host, 'DETAIL-A', '1', 'DETAIL-A');
                    Host.Detail.Filter.SetFilter(Code, '');
                end;
            'PartNext':
                if Host.Detail.Next() then
                    Error('Part Next returned true.');
            'PartLast':
                if Host.Detail.Last() then
                    Error('Part Last returned true.');
            else
                Error('Unknown move %1.', Move);
        end;
        CheckPart(Host, 'DETAIL-A', '1', 'DETAIL-A');
        for Round := 1 to 2 do begin
            RemovePositionedDetail(AllRows, 1);
            Host.Detail.Code.AssistEdit();
            CheckOriginalDetail();
            CheckPart(Host, 'DETAIL-A', '1', 'LOCAL');
        end;
        Host.Close();
    end;

    local procedure ReplaceShownRow(var Host: TestPage "PAG ON Assist Document"; AllRows: Boolean; ExpectedMarker: Integer)
    begin
        RemovePositionedDetail(AllRows, ExpectedMarker);
        Host.Detail.Code.AssistEdit();
        CheckOriginalDetail();
        CheckPart(Host, 'DETAIL-A', '1', 'LOCAL');
    end;

    local procedure RemovePositionedDetail(AllRows: Boolean; ExpectedMarker: Integer)
    var
        Detail: Record "PAG ON Assist Detail Row";
    begin
        Detail.Get('DETAIL-A');
        Detail.TestField(Marker, ExpectedMarker);
        Detail.TestField("Before Assist", 'DETAIL-A');
        if AllRows then
            Detail.DeleteAll()
        else
            Detail.Delete();
        if not Detail.IsEmpty() then
            Error('The positioned detail was not removed.');
    end;

    local procedure CheckKeyAfterRemoval(var Host: TestPage "PAG ON Assist Document"; ShowsReturnedRow: Boolean)
    begin
        Host.Detail.Code.AssistEdit();
        CheckOriginalDetail();
        if ShowsReturnedRow then
            CheckPart(Host, 'DETAIL-A', '1', 'LOCAL')
        else
            CheckPart(Host, '', '', '');
        Host.Close();
    end;

    local procedure CheckMarkerAfterRemoval(var Host: TestPage "PAG ON Assist Document")
    var
        Detail: Record "PAG ON Assist Detail Row";
    begin
        ClearLastError();
        if TryMarker(Host) then
            Error('Marker unexpectedly succeeded after deletion.');
        if GetLastErrorText() <> 'The PAG ON Assist Detail Row does not exist. Identification fields and values: Code=''DETAIL-A''' then
            Error('Unexpected marker error [%1].', GetLastErrorText());
        if not Detail.IsEmpty() then
            Error('Marker recreated the detail.');
        CheckPart(Host, '', '', '');
        Host.Close();
    end;

    // Cell table: a shown replacement row, one step, then nothing or a removal and the key action.
    //
    // State "Shown": the part shows the row the key action returned (input LOCAL); the stored row still holds DETAIL-A.
    // State "Saved": the same, followed by First on the part, which stored LOCAL.
    //
    // Build (how the state is made): D removes the shown row with Delete; F also runs a DeleteAll that matches no
    // detail row, before the replacement; G runs it after the replacement; E before the part's First; H runs a
    // DeleteAll that matches nothing on the header table before the replacement; N is D without the sibling detail row.
    //
    // A cell is "<result> <part> <A><sibling>". Result of the step: Y/N return value, M does-not-exist error, - none.
    // Result of the key action: ok, dup (sibling already exists), inv (validation error), closed (page not open).
    // Part: L = DETAIL-A,1,LOCAL; A = DETAIL-A,1,DETAIL-A; E = blank; Bs = DETAIL-B,7,SIB; Bk = DETAIL-B,1,LOCAL; X = closed.
    // A = "Before Assist" of the stored DETAIL-A row: a = DETAIL-A, l = LOCAL, n = no row.
    // Sibling = stored DETAIL-B row: s = SIB with marker 7, k = inserted by the key action, - = no row.
    //
    // Not measured: a part Delete, Modify or SetValue as the step, two steps in a row, other part page types,
    // composite keys, a DeleteAll on any other table than the header and detail tables.

    [Test]
    procedure AssistCell_Shown_NoStep()
    begin
        Cells(false, 0, 'D', '- L as', 'ok L as', 'ok L a-');
        Cells(false, 0, 'F', '- L as', 'ok L as', 'ok L a-');
    end;

    [Test]
    procedure AssistCell_Shown_PartFirst()
    begin
        Cells(false, 1, 'D', 'Y L ls', 'ok A as', 'ok A a-');
        Cells(false, 1, 'F', 'Y L ls', 'ok A as', 'ok A a-');
    end;

    [Test]
    procedure AssistCell_Shown_PartNext()
    begin
        Cells(false, 2, 'D', 'N E ls', 'ok E as', 'ok E a-');
        Cells(false, 2, 'F', 'N L ls', 'ok A as', 'ok A a-');
    end;

    [Test]
    procedure AssistCell_Shown_PartNext_OtherDeleteAllTimes()
    begin
        Cells(false, 2, 'G', 'N L ls', 'ok A as', 'ok A a-');
        Cells(false, 2, 'H', 'N L ls', 'ok A as', 'ok A a-');
        Cells(false, 2, 'E', 'N E ls', 'ok E as', 'ok E a-');
    end;

    [Test]
    procedure AssistCell_Shown_PartLast()
    begin
        Cells(false, 3, 'D', 'N L as', 'ok L as', 'ok L a-');
        Cells(false, 3, 'F', 'N L ls', 'ok A as', 'ok A a-');
    end;

    [Test]
    procedure AssistCell_Shown_PartLast_OtherDeleteAllTimes()
    begin
        Cells(false, 3, 'G', 'N L as', 'ok L as', 'ok L a-');
        Cells(false, 3, 'H', 'N A as', 'ok L as', 'ok L a-');
        Cells(false, 3, 'E', 'N L as', 'ok L as', 'ok L a-');
    end;

    [Test]
    procedure AssistCell_Shown_PartPrevious()
    begin
        Cells(false, 4, 'D', 'N E ls', 'ok E as', 'ok E a-');
        Cells(false, 4, 'F', 'N L ls', 'ok A as', 'ok A a-');
    end;

    [Test]
    procedure AssistCell_Shown_PartGoToKeySame()
    begin
        Cells(false, 5, 'D', 'Y L ls', 'ok A as', 'ok A a-');
        Cells(false, 5, 'F', 'Y L ls', 'ok A as', 'ok A a-');
    end;

    [Test]
    procedure AssistCell_Shown_PartGoToKeyOther()
    begin
        Cells(false, 6, 'D', 'N L ls', 'ok A as', 'ok A a-');
        Cells(false, 6, 'F', 'N L ls', 'ok A as', 'ok A a-');
    end;

    [Test]
    procedure AssistCell_Shown_HostFirst()
    begin
        Cells(false, 7, 'D', 'Y L as', 'ok L as', 'ok L a-');
        Cells(false, 7, 'F', 'Y L ls', 'ok A as', 'ok A a-');
    end;

    [Test]
    procedure AssistCell_Shown_HostFirst_OtherDeleteAllTimes()
    begin
        Cells(false, 7, 'G', 'Y L ls', 'ok A as', 'ok A a-');
        Cells(false, 7, 'H', 'Y L as', 'ok L as', 'ok L a-');
        Cells(false, 7, 'E', 'Y L as', 'ok L as', 'ok L a-');
    end;

    [Test]
    procedure AssistCell_Shown_HostNext()
    begin
        Cells(false, 8, 'D', 'Y Bs ls', 'dup Bs ns', 'ok Bk nk');
        Cells(false, 8, 'F', 'Y Bs ls', 'dup Bs ns', 'ok Bk nk');
        Cells(false, 8, 'N', 'Y E l-', 'ok E nk', 'ok E nk');
    end;

    [Test]
    procedure AssistCell_Shown_HostGoToKeySame()
    begin
        Cells(false, 9, 'D', 'Y L as', 'ok L as', 'ok L a-');
        Cells(false, 9, 'F', 'Y L ls', 'ok A as', 'ok A a-');
    end;

    [Test]
    procedure AssistCell_Shown_HostGoToKeyOther()
    begin
        Cells(false, 10, 'D', 'Y Bs ls', 'dup Bs ns', 'ok Bk nk');
        Cells(false, 10, 'F', 'Y Bs ls', 'dup Bs ns', 'ok Bk nk');
        Cells(false, 10, 'N', 'Y E l-', 'ok E nk', 'ok E nk');
    end;

    [Test]
    procedure AssistCell_Shown_PartFilterSet()
    begin
        Cells(false, 11, 'D', '- L ls', 'ok A as', 'ok A a-');
        Cells(false, 11, 'F', '- L ls', 'ok A as', 'ok A a-');
    end;

    [Test]
    procedure AssistCell_Shown_PartFilterSetRemoved()
    begin
        Cells(false, 12, 'D', '- L ls', 'ok A as', 'ok A a-');
        Cells(false, 12, 'F', '- L ls', 'ok A as', 'ok A a-');
    end;

    [Test]
    procedure AssistCell_Shown_FailedMarker()
    begin
        Cells(false, 13, 'D', 'M L ns', 'ok L as', 'ok L a-');
        Cells(false, 13, 'F', 'M L ns', 'inv L as', 'inv L a-');
    end;

    [Test]
    procedure AssistCell_Shown_FailedMarker_NoSibling()
    begin
        Cells(false, 13, 'N', 'M L n-', 'ok L a-', 'ok L a-');
    end;

    [Test]
    procedure AssistCell_Shown_HostClose()
    begin
        Cells(false, 14, 'D', '- X ls', 'closed X ns', 'closed X n-');
        Cells(false, 14, 'F', '- X ls', 'closed X ns', 'closed X n-');
    end;

    [Test]
    procedure AssistCell_Saved_NoStep()
    begin
        Cells(true, 0, 'D', '- L ls', 'ok A as', 'ok A a-');
        Cells(true, 0, 'F', '- L ls', 'ok A as', 'ok A a-');
    end;

    [Test]
    procedure AssistCell_Saved_PartFirst()
    begin
        Cells(true, 1, 'D', 'Y L ls', 'ok A as', 'ok A a-');
        Cells(true, 1, 'F', 'Y L ls', 'ok A as', 'ok A a-');
    end;

    [Test]
    procedure AssistCell_Saved_PartNext()
    begin
        Cells(true, 2, 'D', 'N L ls', 'ok A as', 'ok A a-');
        Cells(true, 2, 'F', 'N L ls', 'ok A as', 'ok A a-');
    end;

    [Test]
    procedure AssistCell_Saved_PartLast()
    begin
        Cells(true, 3, 'D', 'N L ls', 'ok A as', 'ok A a-');
        Cells(true, 3, 'F', 'N L ls', 'ok A as', 'ok A a-');
    end;

    [Test]
    procedure AssistCell_Saved_PartPrevious()
    begin
        Cells(true, 4, 'D', 'N L ls', 'ok A as', 'ok A a-');
        Cells(true, 4, 'F', 'N L ls', 'ok A as', 'ok A a-');
    end;

    [Test]
    procedure AssistCell_Saved_PartGoToKeySame()
    begin
        Cells(true, 5, 'D', 'Y L ls', 'ok A as', 'ok A a-');
        Cells(true, 5, 'F', 'Y L ls', 'ok A as', 'ok A a-');
    end;

    [Test]
    procedure AssistCell_Saved_PartGoToKeyOther()
    begin
        Cells(true, 6, 'D', 'N L ls', 'ok A as', 'ok A a-');
        Cells(true, 6, 'F', 'N L ls', 'ok A as', 'ok A a-');
    end;

    [Test]
    procedure AssistCell_Saved_HostFirst()
    begin
        Cells(true, 7, 'D', 'Y L ls', 'ok A as', 'ok A a-');
        Cells(true, 7, 'F', 'Y L ls', 'ok A as', 'ok A a-');
    end;

    [Test]
    procedure AssistCell_Saved_HostNext()
    begin
        Cells(true, 8, 'D', 'Y Bs ls', 'dup Bs ns', 'ok Bk nk');
        Cells(true, 8, 'F', 'Y Bs ls', 'dup Bs ns', 'ok Bk nk');
        Cells(true, 8, 'N', 'Y E l-', 'ok E nk', 'ok E nk');
    end;

    [Test]
    procedure AssistCell_Saved_HostGoToKeySame()
    begin
        Cells(true, 9, 'D', 'Y L ls', 'ok A as', 'ok A a-');
        Cells(true, 9, 'F', 'Y L ls', 'ok A as', 'ok A a-');
    end;

    [Test]
    procedure AssistCell_Saved_HostGoToKeyOther()
    begin
        Cells(true, 10, 'D', 'Y Bs ls', 'dup Bs ns', 'ok Bk nk');
        Cells(true, 10, 'F', 'Y Bs ls', 'dup Bs ns', 'ok Bk nk');
        Cells(true, 10, 'N', 'Y E l-', 'ok E nk', 'ok E nk');
    end;

    [Test]
    procedure AssistCell_Saved_PartFilterSet()
    begin
        Cells(true, 11, 'D', '- L ls', 'ok A as', 'ok A a-');
        Cells(true, 11, 'F', '- L ls', 'ok A as', 'ok A a-');
    end;

    [Test]
    procedure AssistCell_Saved_PartFilterSetRemoved()
    begin
        Cells(true, 12, 'D', '- L ls', 'ok A as', 'ok A a-');
        Cells(true, 12, 'F', '- L ls', 'ok A as', 'ok A a-');
    end;

    [Test]
    procedure AssistCell_Saved_FailedMarker()
    begin
        Cells(true, 13, 'D', 'M E ns', 'ok E as', 'ok E a-');
        Cells(true, 13, 'F', 'M E ns', 'ok E as', 'ok E a-');
    end;

    [Test]
    procedure AssistCell_Saved_HostClose()
    begin
        Cells(true, 14, 'D', '- X ls', 'closed X ns', 'closed X n-');
        Cells(true, 14, 'F', '- X ls', 'closed X ns', 'closed X n-');
    end;

    local procedure Cells(Saved: Boolean; Step: Integer; Build: Text; AfterStep: Text; KeyAfterDelete: Text; KeyAfterDeleteAll: Text)
    var
        AfterStepDeleteAll: Text;
    begin
        AfterStepDeleteAll := AfterStep;
        // A failed Marker needs the row gone before the step, so the DeleteAll cell has no sibling from then on.
        if Step = 13 then
            AfterStepDeleteAll := CopyStr(AfterStep, 1, StrLen(AfterStep) - 1) + '-';
        Cell(Saved, Step, Build, 0, AfterStep, '');
        Cell(Saved, Step, Build, 1, AfterStep, KeyAfterDelete);
        Cell(Saved, Step, Build, 2, AfterStepDeleteAll, KeyAfterDeleteAll);
    end;

    local procedure Cell(Saved: Boolean; Step: Integer; Build: Text; Removal: Integer; AfterStep: Text; AfterKey: Text)
    var
        Host: TestPage "PAG ON Assist Document";
        Result: Text;
        Actual: Text;
    begin
        BuildState(Host, Saved, Build);

        if Step = 13 then
            RemoveDetail(Removal = 2);
        ClearLastError();
        if TryStep(Host, Step, Result) then
            Actual := Result
        else
            Actual := ErrorCode();
        Actual += ' ' + Snapshot(Host);
        if Actual <> AfterStep then
            Error('Build %1, removal %2, after the step: %3 instead of %4.', Build, Removal, Actual, AfterStep);

        if Removal <> 0 then begin
            if Step <> 13 then
                RemoveDetail(Removal = 2);
            ClearLastError();
            if TryRepeatKey(Host) then
                Actual := 'ok'
            else
                Actual := ErrorCode();
            Actual += ' ' + Snapshot(Host);
            if Actual <> AfterKey then
                Error('Build %1, removal %2, after the key action: %3 instead of %4.', Build, Removal, Actual, AfterKey);
        end;
        if TryCloseHost(Host) then;
    end;

    local procedure BuildState(var Host: TestPage "PAG ON Assist Document"; Saved: Boolean; Build: Text)
    var
        Header: Record "PAG ON Assist Header";
        Detail: Record "PAG ON Assist Detail Row";
    begin
        Initialize();
        Header.Id := 2;
        Header."Detail Code" := 'DETAIL-B';
        Header.Insert();
        if Build <> 'N' then begin
            Detail.Code := 'DETAIL-B';
            Detail."Before Assist" := 'SIB';
            Detail.Marker := 7;
            Detail.Insert();
        end;
        InsertLinkedDetail(Host);
        if Build = 'E' then
            DeleteAllNoDetail();
        if not Host.Detail.First() then
            Error('First did not find the linked detail.');
        Detail.Get('DETAIL-A');
        Detail.Delete();
        if Build = 'F' then
            DeleteAllNoDetail();
        if Build = 'H' then
            DeleteAllNoHeader();
        Host.Detail.Code.AssistEdit();
        if Build = 'G' then
            DeleteAllNoDetail();
        if Saved then
            if not Host.Detail.First() then
                Error('First did not find the shown row.');
    end;

    local procedure DeleteAllNoDetail()
    var
        Detail: Record "PAG ON Assist Detail Row";
    begin
        Detail.SetRange(Code, 'ZZZ');
        Detail.DeleteAll();
    end;

    local procedure DeleteAllNoHeader()
    var
        Header: Record "PAG ON Assist Header";
    begin
        Header.SetRange(Id, 999);
        Header.DeleteAll();
    end;

    local procedure RemoveDetail(AllRows: Boolean)
    var
        Detail: Record "PAG ON Assist Detail Row";
    begin
        if AllRows then
            Detail.DeleteAll()
        else
            if Detail.Get('DETAIL-A') then
                Detail.Delete();
    end;

    [TryFunction]
    local procedure TryStep(var Host: TestPage "PAG ON Assist Document"; Step: Integer; var Result: Text)
    begin
        Result := '-';
        case Step of
            1:
                Result := YesNo(Host.Detail.First());
            2:
                Result := YesNo(Host.Detail.Next());
            3:
                Result := YesNo(Host.Detail.Last());
            4:
                Result := YesNo(Host.Detail.Previous());
            5:
                Result := YesNo(Host.Detail.GoToKey('DETAIL-A'));
            6:
                Result := YesNo(Host.Detail.GoToKey('DETAIL-B'));
            7:
                Result := YesNo(Host.First());
            8:
                Result := YesNo(Host.Next());
            9:
                Result := YesNo(Host.GoToKey(1));
            10:
                Result := YesNo(Host.GoToKey(2));
            11:
                Host.Detail.Filter.SetFilter(Code, 'DETAIL-A');
            12:
                begin
                    Host.Detail.Filter.SetFilter(Code, 'DETAIL-A');
                    Host.Detail.Filter.SetFilter(Code, '');
                end;
            13:
                TryMarker(Host);
            14:
                Host.Close();
        end;
    end;

    [TryFunction]
    local procedure TryCloseHost(var Host: TestPage "PAG ON Assist Document")
    begin
        Host.Close();
    end;

    local procedure YesNo(Value: Boolean): Text
    begin
        if Value then
            exit('Y');
        exit('N');
    end;

    local procedure ErrorCode(): Text
    var
        Message: Text;
    begin
        Message := GetLastErrorText();
        case Message of
            'The PAG ON Assist Detail Row does not exist. Identification fields and values: Code=''DETAIL-A''':
                exit('M');
            'The record in table PAG ON Assist Detail Row already exists. Identification fields and values: Code=''DETAIL-B''':
                exit('dup');
            'Validation error for Field: ,  Message = ''The PAG ON Assist Detail Row does not exist. Identification fields and values: Code=''DETAIL-A''''':
                exit('inv');
            'The TestPage is not open.':
                exit('closed');
        end;
        exit('[' + Message + ']');
    end;

    local procedure Snapshot(var Host: TestPage "PAG ON Assist Document"): Text
    var
        Detail: Record "PAG ON Assist Detail Row";
        Part: Text;
        Original: Text;
        Sibling: Text;
    begin
        if not TryReadPart(Host, Part) then
            Part := 'X';
        case Part of
            'DETAIL-A,1,LOCAL':
                Part := 'L';
            'DETAIL-A,1,DETAIL-A':
                Part := 'A';
            ',,':
                Part := 'E';
            'DETAIL-B,7,SIB':
                Part := 'Bs';
            'DETAIL-B,1,LOCAL':
                Part := 'Bk';
        end;

        Original := 'n';
        if Detail.Get('DETAIL-A') then begin
            Original := '(' + Detail."Before Assist" + '/' + Format(Detail.Marker) + ')';
            if Original = '(DETAIL-A/1)' then
                Original := 'a';
            if Original = '(LOCAL/1)' then
                Original := 'l';
        end;
        Sibling := '-';
        if Detail.Get('DETAIL-B') then begin
            Sibling := '(' + Detail."Before Assist" + '/' + Format(Detail.Marker) + ')';
            if Sibling = '(SIB/7)' then
                Sibling := 's';
            if Sibling = '(DETAIL-B/1)' then
                Sibling := 'k';
        end;
        exit(Part + ' ' + Original + Sibling);
    end;

    [TryFunction]
    local procedure TryReadPart(var Host: TestPage "PAG ON Assist Document"; var Part: Text)
    begin
        Part := Host.Detail.Code.Value() + ',' + Host.Detail.Marker.Value() + ',' + Host.Detail.AssistInput.Value();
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
