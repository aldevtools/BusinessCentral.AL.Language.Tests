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
    begin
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
}
