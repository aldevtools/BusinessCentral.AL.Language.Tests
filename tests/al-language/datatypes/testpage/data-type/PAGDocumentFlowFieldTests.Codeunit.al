// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/devenv-testing-pages
// Scope: in-scope (Cloud-compatible)
// Fixtures used: local behavior-defining objects
// BC versions: 27.5+
// Committed header writes survive a clean Document refresh with or without a modal, including restored assignments.
// The edited host saves first. Layout cases vary list count, source, link matches and adjacent CardParts.

codeunit 51723 "PAG DocumentFlowField Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure CalculatedFieldDoesNotSaveStaleDocument()
    var
        Header: Record "Action Header Row";
        Document: TestPage "Action Header Document";
    begin
        Initialize();
        Seed(Header, 1);
        Document.OpenView();
        Document.GoToRecord(Header);
        Document.CalculateAndWrite.Invoke();
        Header.Get(1);
        Header.TestField(Description, 'Written by action');
        Document.Description.AssertEquals('Written by action');
        Document.Close();
    end;

    local procedure Seed(var Header: Record "Action Header Row"; Id: Integer)
    var
        Link: Record "Action Link Row";
    begin
        Header.Id := Id;
        Header.Description := 'Original';
        Header.Insert();
        Link.Id := Id;
        Link.Code := 'RELATED';
        Link.Insert();
        Commit();
    end;

    local procedure Initialize()
    var
        ProbeTable1: Record "Action Header Row";
        ProbeTable2: Record "Action Link Row";
        PartDetail: Record "PAG Doc Action Detail";
        PartHeader: Record "PAG Doc Action Header";
        Derived: Record "PAG Doc Derived Detail";
        AlternateHead: Record "PAG Alternate Head";
        AlternateLine: Record "PAG Alternate Line";
    begin
        AlternateLine.DeleteAll();
        AlternateHead.DeleteAll();
        Derived.DeleteAll();
        PartDetail.DeleteAll();
        PartHeader.DeleteAll();
        ProbeTable2.DeleteAll();
        ProbeTable1.DeleteAll();
    end;

    [Test]
    [HandlerFunctions('CloseWorkspace')]
    procedure CleanViewDocumentWithPartsAndModalKeepsCommittedWrite()
    // CLAIM: A view-mode Document with linked parts retains the committed header write and refreshes the header after a modal action.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc Action Host";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 1);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.WriteWithModal.Invoke();
        VerifySaved(Header, Host);
    end;

    [Test]
    procedure CleanViewDocumentWithPartsKeepsCommittedWriteWithoutModal()
    // CLAIM: The same separate-buffer commit and header refresh also work without a modal page.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc Action Host";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 2);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.WriteWithoutModal.Invoke();
        VerifySaved(Header, Host);
    end;

    [Test]
    [HandlerFunctions('CloseWorkspace')]
    procedure DirtyDocumentWithPartsSavesEditBeforeAction()
    // CLAIM: An edited Document saves the client edit before the action writes the header.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc Action Host";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 3);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Host.Description.SetValue('Pending client edit');
        Host.WriteWithModal.Invoke();
        Header.Get(3);
        Header.TestField(Description, 'Stored by action');
        Header.TestField(Saves, 2);
        Host.Close();
    end;

    [Test]
    procedure CleanViewDocumentKeepsCommittedWriteAfterRestoringAField()
    // CLAIM: An action that restores an assigned stored field to its old value leaves the independent commit intact.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc Action Host";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 4);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.WriteAfterRestoringField.Invoke();
        VerifySaved(Header, Host);
    end;

    [ModalPageHandler]
    procedure CloseWorkspace(var Workspace: TestPage "PAG Doc Action Modal")
    begin
        Workspace.LabelText.AssertEquals('Existing line');
        Workspace.OK().Invoke();
    end;

    local procedure VerifySaved(var Header: Record "PAG Doc Action Header"; var Host: TestPage "PAG Doc Action Host")
    begin
        Header.Get(Header.Id);
        Header.TestField(Description, 'Stored by action');
        Header.TestField(Saves, 1);
        Host.Description.AssertEquals('Stored by action');
        Host.Lines.LabelText.AssertEquals('Existing line');
        Host.Close();
    end;

    local procedure SeedActionSaveHeader(var Header: Record "PAG Doc Action Header"; Id: Integer)
    var
        Detail: Record "PAG Doc Action Detail";
    begin
        Header.Id := Id;
        Header.Description := 'Original';
        Header.Insert();
        Detail.Id := Id;
        Detail.LabelText := 'Existing line';
        Detail.Insert();
        Commit();
    end;

    [Test]
    procedure DocumentOneCardPartKeepsCommittedWrite()
    // CLAIM: The One Fact Document keeps the worker's single write and refreshes the header.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc One Fact";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 11);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.WriteHeader.Invoke();
        Header.Get(11);
        Header.TestField(Description, 'Stored by action');
        Header.TestField(Saves, 1);
        Host.Description.AssertEquals('Stored by action');
        Host.Lines.LabelText.AssertEquals('Existing line');
        Host.Close();
    end;

    [Test]
    procedure DocumentTwoListPartsKeepsCommittedWrite()
    // CLAIM: The Two Lists Document keeps the worker's single write and refreshes the header.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc Two Lists";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 12);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.WriteHeader.Invoke();
        Header.Get(12);
        Header.TestField(Description, 'Stored by action');
        Header.TestField(Saves, 1);
        Host.Description.AssertEquals('Stored by action');
        Host.SecondLines.LabelText.AssertEquals('Existing line');
        Host.Close();
    end;

    [Test]
    procedure DocumentNonKeyLinkKeepsCommittedWrite()
    // CLAIM: The Other Link Document keeps the worker's single write and refreshes the header.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc Other Link";
        Other: Record "PAG Doc Action Detail";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 13);
        Other.Id := 0;
        Other.LabelText := 'Other line';
        Other.Insert();
        Commit();
        Clear(Other);
        Other.Id := 1;
        Other.LabelText := 'Updated link';
        Other.Insert();
        Commit();
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.WriteHeader.Invoke();
        Header.Get(13);
        Header.TestField(Description, 'Stored by action');
        Header.TestField(Saves, 1);
        Host.Description.AssertEquals('Stored by action');
        Host.Lines.LabelText.AssertEquals('Updated link');
        Host.Close();
    end;

    [Test]
    procedure DocumentSameTableListKeepsCommittedWrite()
    // CLAIM: The Header Link Document keeps the worker's single write and refreshes the header.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc Header Link";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 14);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.WriteHeader.Invoke();
        Header.Get(14);
        Header.TestField(Description, 'Stored by action');
        Header.TestField(Saves, 1);
        Host.Description.AssertEquals('Stored by action');
        Host.Lines.Description.AssertEquals('Stored by action');
        Host.Close();
    end;

    [Test]
    procedure DocumentNoCardPartsKeepsCommittedWrite()
    // CLAIM: The List Only Document keeps the worker's single write and refreshes the header.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc List Only";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 15);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.WriteHeader.Invoke();
        Header.Get(15);
        Header.TestField(Description, 'Stored by action');
        Header.TestField(Saves, 1);
        Host.Description.AssertEquals('Stored by action');
        Host.Lines.LabelText.AssertEquals('Existing line');
        Host.Close();
    end;

    [Test]
    procedure DocumentEmptyListKeepsCommittedWrite()
    // CLAIM: The Other Link Document keeps the worker's single write and refreshes the header.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc Other Link";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 16);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.WriteHeader.Invoke();
        Header.Get(16);
        Header.TestField(Description, 'Stored by action');
        Header.TestField(Saves, 1);
        Host.Description.AssertEquals('Stored by action');
        if Host.Lines.First() then
            Error('Expected no linked detail.');
        Host.Close();
    end;

    [Test]
    procedure DocumentRestoredCounterKeepsCommittedWrite()
    // CLAIM: The One Fact Document keeps the worker's single write and refreshes the header.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc One Fact";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 17);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.RestoreCounter.Invoke();
        Header.Get(17);
        Header.TestField(Description, 'Stored by action');
        Header.TestField(Saves, 1);
        Host.Description.AssertEquals('Stored by action');
        Host.Lines.LabelText.AssertEquals('Existing line');
        Host.Close();
    end;

    [Test]
    [HandlerFunctions('CloseWorkspace')]
    procedure DocumentMixedPartsKeepsCommittedWrite()
    // CLAIM: Mixed field links, constant filters and hidden parts do not cause a second save after a modal.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc Mixed Parts";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 18);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.WriteHeader.Invoke();
        Header.Get(18);
        Header.TestField(Description, 'Stored by action');
        Header.TestField(Saves, 1);
        Host.Description.AssertEquals('Stored by action');
        Host.Lines.LabelText.AssertEquals('Existing line');
        Host.Close();
    end;

    [Test]
    procedure Document_Action_AssignNoParts_KeepsCommittedWrite()
    // CLAIM: Without parts, direct assignment of the lookup leaves the committed description intact.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc NoParts Write";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 31);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.AssignLink.Invoke();

        Header.Get(31);
        Header.TestField(Description, 'Stored by action');
        Header.TestField(Saves, 1);
        Host.Description.AssertEquals('Stored by action');
        Host.Close();
    end;

    [Test]
    procedure Document_Action_ValidateNoParts_RejectsCodeLookup()
    // CLAIM: Without parts, Validate rejects the Code lookup before either header write.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc NoParts Write";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 31);
        Host.OpenView();
        Host.GoToRecord(Header);
        asserterror Host.ValidateLink.Invoke();
        if GetLastErrorText() <> 'The type of the Related Code FlowField in the PAG Doc Action Header table must be Decimal.' then
            Error('Unexpected validation error [%1].', GetLastErrorText());

        Header.Get(31);
        Header.TestField(Description, 'Original');
        Header.TestField(Saves, 0);
    end;

    [Test]
    procedure Document_Action_AssignLinked_KeepsCommittedWrite()
    // CLAIM: With a linked list and CardPart, direct assignment of the lookup leaves the committed description intact.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc Linked Write";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 31);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.AssignLink.Invoke();

        Header.Get(31);
        Header.TestField(Description, 'Stored by action');
        Header.TestField(Saves, 1);
        Host.Description.AssertEquals('Stored by action');
        Host.Close();
    end;

    [Test]
    procedure Document_Action_ValidateLinked_RejectsCodeLookup()
    // CLAIM: With a linked list and CardPart, Validate rejects the Code lookup before either header write.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc Linked Write";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 31);
        Host.OpenView();
        Host.GoToRecord(Header);
        asserterror Host.ValidateLink.Invoke();
        if GetLastErrorText() <> 'The type of the Related Code FlowField in the PAG Doc Action Header table must be Decimal.' then
            Error('Unexpected validation error [%1].', GetLastErrorText());

        Header.Get(31);
        Header.TestField(Description, 'Original');
        Header.TestField(Saves, 0);
    end;

    [Test]
    procedure Document_Action_TwoCards_KeepsCommittedWrite()
    // CLAIM: With 1 list part(s) and 2 CardPart(s) the action writes the stored description once.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc Two Cards";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 31);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.WriteHeader.Invoke();

        Header.Get(31);
        Header.TestField(Description, 'Stored by action');
        Header.TestField(Saves, 1);
        Host.Description.AssertEquals('Stored by action');
        Host.Close();
    end;

    [Test]
    procedure Document_Action_SevenCards_KeepsCommittedWrite()
    // CLAIM: With 1 list part(s) and 7 CardPart(s) the action writes the stored description once.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc Seven Cards";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 31);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.WriteHeader.Invoke();

        Header.Get(31);
        Header.TestField(Description, 'Stored by action');
        Header.TestField(Saves, 1);
        Host.Description.AssertEquals('Stored by action');
        Host.Close();
    end;

    [Test]
    procedure Document_Action_NineCards_KeepsCommittedWrite()
    // CLAIM: With 1 list part(s) and 9 CardPart(s) the action writes the stored description once.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc Nine Cards";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 31);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.WriteHeader.Invoke();

        Header.Get(31);
        Header.TestField(Description, 'Stored by action');
        Header.TestField(Saves, 1);
        Host.Description.AssertEquals('Stored by action');
        Host.Close();
    end;

    [Test]
    procedure Document_Action_OnlyCard_KeepsCommittedWrite()
    // CLAIM: With 0 list part(s) and 1 CardPart(s) the action writes the stored description once.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc Only Card";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 31);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.WriteHeader.Invoke();

        Header.Get(31);
        Header.TestField(Description, 'Stored by action');
        Header.TestField(Saves, 1);
        Host.Description.AssertEquals('Stored by action');
        Host.Close();
    end;

    [Test]
    procedure Document_Action_ThreeLists_KeepsCommittedWrite()
    // CLAIM: With 3 list part(s) and 1 CardPart(s) the action writes the stored description once.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc Three Lists";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 31);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.WriteHeader.Invoke();

        Header.Get(31);
        Header.TestField(Description, 'Stored by action');
        Header.TestField(Saves, 1);
        Host.Description.AssertEquals('Stored by action');
        Host.Close();
    end;

    [Test]
    procedure Document_Action_HiddenCard_KeepsCommittedWrite()
    // CLAIM: One expression-hidden CardPart next to a list leaves a single stored write.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc Hidden Card";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 31);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.WriteHeader.Invoke();

        Header.Get(31);
        Header.TestField(Description, 'Stored by action');
        Header.TestField(Saves, 1);
        Host.Description.AssertEquals('Stored by action');
        Host.Close();
    end;

    [Test]
    procedure Document_Action_Propagation_KeepsCommittedWrite()
    // CLAIM: The linked list with UpdatePropagation = Both leaves the committed header intact.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc Propagation";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 31);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.WriteHeader.Invoke();

        Header.Get(31);
        Header.TestField(Description, 'Stored by action');
        Header.TestField(Saves, 1);
        Host.Description.AssertEquals('Stored by action');
        Host.Close();
    end;

    [Test]
    procedure Document_Action_ReadOnly_KeepsCommittedWrite()
    // CLAIM: The linked list with Editable = false leaves the committed header intact.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc ReadOnly";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 31);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.WriteHeader.Invoke();

        Header.Get(31);
        Header.TestField(Description, 'Stored by action');
        Header.TestField(Saves, 1);
        Host.Description.AssertEquals('Stored by action');
        Host.Close();
    end;

    [Test]
    procedure Document_Action_Disabled_KeepsCommittedWrite()
    // CLAIM: The linked list with Enabled = false leaves the committed header intact.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc Disabled";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 31);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.WriteHeader.Invoke();

        Header.Get(31);
        Header.TestField(Description, 'Stored by action');
        Header.TestField(Saves, 1);
        Host.Description.AssertEquals('Stored by action');
        Host.Close();
    end;

    [Test]
    procedure Document_Action_Sorted_KeepsCommittedWrite()
    // CLAIM: The linked list with SubPageView = sorting(Id) leaves the committed header intact.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc Sorted";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 31);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.WriteHeader.Invoke();

        Header.Get(31);
        Header.TestField(Description, 'Stored by action');
        Header.TestField(Saves, 1);
        Host.Description.AssertEquals('Stored by action');
        Host.Close();
    end;

    [Test]
    procedure Document_Action_Rows2_KeepsCommittedWrite()
    // CLAIM: The linked view matches 2 details while the header is written once.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc Multiple Rows";
        Detail: Record "PAG Doc Action Detail";
        Index: Integer;
    begin
        Initialize();
        SeedActionSaveHeader(Header, 31);
        Detail.Get(31);
        Detail.SequenceNo := 31;
        Detail.Modify();
        for Index := 2 to 2 do begin
            Detail.Id := 31 + Index;
            Detail.Insert();
        end;
        Commit();
        Detail.SetRange(SequenceNo, 31);
        if Detail.Count() <> 2 then
            Error('Wrong detail count.');
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.WriteHeader.Invoke();

        Header.Get(31);
        Header.TestField(Description, 'Stored by action');
        Header.TestField(Saves, 1);
        Host.Description.AssertEquals('Stored by action');
        Host.Lines.LabelText.AssertEquals('Existing line');
        Host.Close();
    end;

    [Test]
    procedure Document_Action_Rows257_KeepsCommittedWrite()
    // CLAIM: The linked view matches 257 details while the header is written once.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc Multiple Rows";
        Detail: Record "PAG Doc Action Detail";
        Index: Integer;
    begin
        Initialize();
        SeedActionSaveHeader(Header, 31);
        Detail.Get(31);
        Detail.SequenceNo := 31;
        Detail.Modify();
        for Index := 2 to 257 do begin
            Detail.Id := 31 + Index;
            Detail.Insert();
        end;
        Commit();
        Detail.SetRange(SequenceNo, 31);
        if Detail.Count() <> 257 then
            Error('Wrong detail count.');
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.WriteHeader.Invoke();

        Header.Get(31);
        Header.TestField(Description, 'Stored by action');
        Header.TestField(Saves, 1);
        Host.Description.AssertEquals('Stored by action');
        Host.Lines.LabelText.AssertEquals('Existing line');
        Host.Close();
    end;

    [Test]
    [HandlerFunctions('CloseWorkspace')]
    procedure Document_Action_MixedLabelLookup_KeepsCommittedWrite()
    // CLAIM: The mixed Document calculates Detail Label and retains the single committed header write.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc Mixed Parts";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 31);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.ReadLabelLookup.Invoke();

        Header.Get(31);
        Header.TestField(Description, 'Stored by action');
        Header.TestField(Saves, 1);
        Host.Description.AssertEquals('Stored by action');
        Host.Close();
    end;

    [Test]
    [HandlerFunctions('CloseWorkspace')]
    procedure Document_Action_MixedNonKeyLookup_KeepsCommittedWrite()
    // CLAIM: The mixed Document calculates By Sequence and retains the single committed header write.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc Mixed Parts";
        Detail: Record "PAG Doc Action Detail";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 31);
        Detail.Get(31);
        Detail.SequenceNo := 31;
        Detail.Modify();
        Commit();
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.ReadNonKeyLookup.Invoke();

        Header.Get(31);
        Header.TestField(Description, 'Stored by action');
        Header.TestField(Saves, 1);
        Host.Description.AssertEquals('Stored by action');
        Host.Close();
    end;

    [Test]
    [HandlerFunctions('CloseWorkspace')]
    procedure Document_Action_MixedSum_KeepsCommittedWrite()
    // CLAIM: The mixed Document calculates Total Sequence and retains the single committed header write.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc Mixed Parts";
        Detail: Record "PAG Doc Action Detail";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 31);
        Detail.Get(31);
        Detail.SequenceNo := 31;
        Detail.Modify();
        Commit();
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.ReadSum.Invoke();

        Header.Get(31);
        Header.TestField(Description, 'Stored by action');
        Header.TestField(Saves, 1);
        Host.Description.AssertEquals('Stored by action');
        Host.Close();
    end;

    [Test]
    [HandlerFunctions('CloseWorkspace')]
    procedure Document_Action_MixedCount_KeepsCommittedWrite()
    // CLAIM: The mixed Document calculates Detail Count and retains the single committed header write.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc Mixed Parts";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 31);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.ReadCount.Invoke();

        Header.Get(31);
        Header.TestField(Description, 'Stored by action');
        Header.TestField(Saves, 1);
        Host.Description.AssertEquals('Stored by action');
        Host.Close();
    end;

    [Test]
    [HandlerFunctions('CloseWorkspace')]
    procedure Document_Action_MixedExist_KeepsCommittedWrite()
    // CLAIM: The mixed Document calculates Has Detail and retains the single committed header write.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc Mixed Parts";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 31);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.ReadExist.Invoke();

        Header.Get(31);
        Header.TestField(Description, 'Stored by action');
        Header.TestField(Saves, 1);
        Host.Description.AssertEquals('Stored by action');
        Host.Close();
    end;

    [Test]
    [HandlerFunctions('CloseWorkspace')]
    procedure Document_Action_MixedNegatedSum_KeepsCommittedWrite()
    // CLAIM: The mixed Document calculates Negative Sequence and retains the single committed header write.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc Mixed Parts";
        Detail: Record "PAG Doc Action Detail";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 31);
        Detail.Get(31);
        Detail.SequenceNo := 31;
        Detail.Modify();
        Commit();
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.ReadNegatedSum.Invoke();

        Header.Get(31);
        Header.TestField(Description, 'Stored by action');
        Header.TestField(Saves, 1);
        Host.Description.AssertEquals('Stored by action');
        Host.Close();
    end;

    [Test]
    [HandlerFunctions('CloseWorkspace')]
    procedure Document_Action_TwoFlowFields_KeepsCommittedWrite()
    // CLAIM: Two changed calculated fields still leave the action as the only writer.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc Mixed Parts";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 31);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.ReadTwo.Invoke();

        Header.Get(31);
        Header.TestField(Description, 'Stored by action');
        Header.TestField(Saves, 1);
        Host.Description.AssertEquals('Stored by action');
        Host.Close();
    end;

    [Test]
    [HandlerFunctions('CloseWorkspace')]
    procedure Document_Action_OtherPair_KeepsCommittedWrite()
    // CLAIM: The mixed layout with a text link still preserves the committed change.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc OtherPair";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 31);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.WriteHeader.Invoke();

        Header.Get(31);
        Header.TestField(Description, 'Stored by action');
        Header.TestField(Saves, 1);
        Host.Description.AssertEquals('Stored by action');
        Host.Close();
    end;

    [Test]
    [HandlerFunctions('CloseWorkspace')]
    procedure Document_Action_OtherFilter_KeepsCommittedWrite()
    // CLAIM: The mixed layout with a matching label filter still preserves the committed change.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc OtherFilter";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 31);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.WriteHeader.Invoke();

        Header.Get(31);
        Header.TestField(Description, 'Stored by action');
        Header.TestField(Saves, 1);
        Host.Description.AssertEquals('Stored by action');
        Host.Close();
    end;

    [Test]
    [HandlerFunctions('CloseWorkspace')]
    procedure Document_Action_OtherView_KeepsCommittedWrite()
    // CLAIM: The mixed layout with a descending view still preserves the committed change.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc OtherView";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 31);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.WriteHeader.Invoke();

        Header.Get(31);
        Header.TestField(Description, 'Stored by action');
        Header.TestField(Saves, 1);
        Host.Description.AssertEquals('Stored by action');
        Host.Close();
    end;

    [Test]
    procedure Document_Action_NoCardsAssigned_KeepsCommittedWrite()
    // CLAIM: A self-assignment on a list-only Document does not introduce another write.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc No Cards";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 31);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.WriteAssigned.Invoke();

        Header.Get(31);
        Header.TestField(Description, 'Stored by action');
        Header.TestField(Saves, 1);
        Host.Description.AssertEquals('Stored by action');
        Host.Close();
    end;

    [Test]
    procedure Document_Action_SourceView_KeepsCommittedWrite()
    // CLAIM: The list with SourceTableView retains its detail and the single committed header write.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc SourceView";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 31);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.WriteHeader.Invoke();

        Header.Get(31);
        Header.TestField(Description, 'Stored by action');
        Header.TestField(Saves, 1);
        Host.Description.AssertEquals('Stored by action');
        Host.Lines.LabelText.AssertEquals('Existing line');
        Host.Close();
    end;

    [Test]
    procedure Document_Action_AfterGet_KeepsCommittedWrite()
    // CLAIM: The list with OnAfterGetRecord retains its detail and the single committed header write.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc AfterGet";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 31);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.WriteHeader.Invoke();

        Header.Get(31);
        Header.TestField(Description, 'Stored by action');
        Header.TestField(Saves, 1);
        Host.Description.AssertEquals('Stored by action');
        Host.Lines.LabelText.AssertEquals('Existing line');
        Host.Close();
    end;

    [Test]
    procedure Document_Action_AfterCurrent_KeepsCommittedWrite()
    // CLAIM: The list with OnAfterGetCurrRecord retains its detail and the single committed header write.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc AfterCurrent";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 31);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.WriteHeader.Invoke();

        Header.Get(31);
        Header.TestField(Description, 'Stored by action');
        Header.TestField(Saves, 1);
        Host.Description.AssertEquals('Stored by action');
        Host.Lines.LabelText.AssertEquals('Existing line');
        Host.Close();
    end;

    [Test]
    procedure Document_Action_Extended_KeepsCommittedWrite()
    // CLAIM: The list with a page extension retains its detail and the single committed header write.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc Extended";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 31);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.WriteHeader.Invoke();

        Header.Get(31);
        Header.TestField(Description, 'Stored by action');
        Header.TestField(Saves, 1);
        Host.Description.AssertEquals('Stored by action');
        Host.Lines.LabelText.AssertEquals('Existing line');
        Host.Close();
    end;

    [Test]
    procedure Document_Action_Subscribed_KeepsCommittedWrite()
    // CLAIM: The list with a page event subscriber retains its detail and the single committed header write.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc Subscribed";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 31);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.WriteHeader.Invoke();

        Header.Get(31);
        Header.TestField(Description, 'Stored by action');
        Header.TestField(Saves, 1);
        Host.Description.AssertEquals('Stored by action');
        Host.Lines.LabelText.AssertEquals('Existing line');
        Host.Close();
    end;

    [Test]
    procedure Document_Action_Derived_KeepsCommittedWrite()
    // CLAIM: The list with an insert trigger on the part table retains its detail and the single committed header write.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc Derived";
        Derived: Record "PAG Doc Derived Detail";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 31);
        Derived.Id := 31;
        Derived.Insert(true);
        Commit();
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.WriteHeader.Invoke();

        Header.Get(31);
        Header.TestField(Description, 'Stored by action');
        Header.TestField(Saves, 1);
        Host.Description.AssertEquals('Stored by action');
        Host.Lines.LabelText.AssertEquals('Derived line');
        Host.Close();
    end;

    [Test]
    procedure Document_Action_LinkedCodeList_KeepsCommittedWrite()
    // CLAIM: A list on the original lookup table leaves the committed description visible and stored.
    var
        Header: Record "Action Header Row";
        Document: TestPage "PAG Direct Linked Document";
    begin
        Initialize();
        Seed(Header, 1);
        Document.OpenView();
        Document.GoToRecord(Header);
        Document.CalculateAndWrite.Invoke();
        Header.Get(1);
        Header.TestField(Description, 'Written by action');
        Document.Description.AssertEquals('Written by action');
        Document.Close();
    end;

    [Test]
    procedure Document_Action_BoundCalculated_KeepsCommittedWrite()
    // CLAIM: With a control bound to the calculated lookup, only the action writes the header.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc Host Bound";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 41);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.WriteHeader.Invoke();
        Header.Get(41);
        Header.TestField(Description, 'Stored by action');
        Header.TestField(Saves, 1);
        Host.Description.AssertEquals('Stored by action');
        Host.Close();
    end;

    [Test]
    procedure Document_Action_BoundAssigned_KeepsCommittedWrite()
    // CLAIM: With a control bound to the assigned lookup, only the action writes the header.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc Host Bound";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 41);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.AssignLink.Invoke();
        Header.Get(41);
        Header.TestField(Description, 'Stored by action');
        Header.TestField(Saves, 1);
        Host.Description.AssertEquals('Stored by action');
        Host.Close();
    end;

    [Test]
    procedure Document_Action_ReadRow_KeepsCommittedWrite()
    // CLAIM: With a host OnAfterGetRecord read, only the action writes the header.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc Host ReadRow";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 41);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.WriteHeader.Invoke();
        Header.Get(41);
        Header.TestField(Description, 'Stored by action');
        Header.TestField(Saves, 1);
        Host.Description.AssertEquals('Stored by action');
        Host.Close();
    end;

    [Test]
    procedure Document_Action_ReadCurrent_KeepsCommittedWrite()
    // CLAIM: With a host OnAfterGetCurrRecord read, only the action writes the header.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc Host ReadCurrent";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 41);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.WriteHeader.Invoke();
        Header.Get(41);
        Header.TestField(Description, 'Stored by action');
        Header.TestField(Saves, 1);
        Host.Description.AssertEquals('Stored by action');
        Host.Close();
    end;

    [Test]
    procedure Document_Action_HostView_KeepsCommittedWrite()
    // CLAIM: With a sorted host view, only the action writes the header.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc Host HostView";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 41);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.WriteHeader.Invoke();
        Header.Get(41);
        Header.TestField(Description, 'Stored by action');
        Header.TestField(Saves, 1);
        Host.Description.AssertEquals('Stored by action');
        Host.Close();
    end;

    [Test]
    procedure Document_Action_Extension_KeepsCommittedWrite()
    // CLAIM: With an extension row trigger, only the action writes the header.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc Host Extension";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 41);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.WriteHeader.Invoke();
        Header.Get(41);
        Header.TestField(Description, 'Stored by action');
        Header.TestField(Saves, 1);
        Host.Description.AssertEquals('Stored by action');
        Host.Close();
    end;

    [Test]
    procedure Document_Action_Subscriber_KeepsCommittedWrite()
    // CLAIM: With a host event subscriber, only the action writes the header.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc Host Subscriber";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 41);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.WriteHeader.Invoke();
        Header.Get(41);
        Header.TestField(Description, 'Stored by action');
        Header.TestField(Saves, 1);
        Host.Description.AssertEquals('Stored by action');
        Host.Close();
    end;

    [Test]
    procedure Document_Action_RenamedFields_KeepsCommittedWrite()
    // CLAIM: Renaming the lookup, key, counter and detail fields leaves the action as the only writer.
    var
        Head: Record "PAG Alternate Head";
        Line: Record "PAG Alternate Line";
        Host: TestPage "PAG Alternate Document";
    begin
        Initialize();
        Head.Number := 42;
        Head.Narrative := 'Initial';
        Head.Insert();
        Line.Number := 42;
        Line.Reference := 'SECOND';
        Line.DisplayText := 'Shown';
        Line.Insert();
        Commit();
        Host.OpenView();
        Host.GoToRecord(Head);
        Host.WriteHeader.Invoke();
        Head.Get(42);
        Head.TestField(Narrative, 'Changed');
        Head.TestField(Revisions, 1);
        Host.Narrative.AssertEquals('Changed');
        Host.Lines.DisplayText.AssertEquals('Shown');
        Host.Close();
    end;
}
