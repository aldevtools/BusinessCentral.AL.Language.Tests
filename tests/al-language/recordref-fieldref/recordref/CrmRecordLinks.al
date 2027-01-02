// Probe: record links, a Blob field, CalcSums and GetBySystemId on a record, an opened RecordRef and a RecordRef filled by GetTable
//   of a table with TableType = CRM (AL Runner issue 11633)
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-addlink-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 59346 (CRM) and 59347 (ordinary), test codeunit 59346
// The test connection is '@@test@@', registered and default; Seed puts rows 1 (one, 10) and 2 (two, 20) into it. In the names: Record is a
//   record variable, Opened a RecordRef after Open, Bound a RecordRef that took a used record by GetTable, NoConn is unregistered after
//   the record or RecordRef was used. Every cell uses local variables. CrmRecordRefOpen.al measures the other methods.
// Reading: whether the measured statements raised, the error code and text, and a value they gave.
// Not measured here: links of a record after ChangeCompany, links across Rename, the events of the table, a table with TableType = CDS.
// BC versions: 27, 28, 29 by CI

// local object: a CRM table with a FlowField and a Blob, which the shared CRM table does not have.
table 59346 "REC CrmLinks Row"
{
    TableType = CRM;
    ExternalName = 'rec_crmlinksrow';
    Caption = 'REC CrmLinks Row Caption';
    DataClassification = SystemMetadata;

    fields
    {
        field(1; EntityId; Guid)
        {
            ExternalName = 'rec_crmlinksrowid';
            ExternalType = 'Uniqueidentifier';
            ExternalAccess = Insert;
            DataClassification = SystemMetadata;
        }
        field(2; Name; Text[100])
        {
            ExternalName = 'rec_name';
            ExternalType = 'String';
            DataClassification = SystemMetadata;
        }
        field(3; Amount; Integer)
        {
            ExternalName = 'rec_amount';
            ExternalType = 'Integer';
            DataClassification = SystemMetadata;
        }
        field(4; Entries; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("REC CrmLinks Side" where("Row Id" = field(EntityId)));
            Editable = false;
        }
        field(5; Picture; Blob)
        {
            ExternalName = 'rec_picture';
            ExternalType = 'Memo';
            DataClassification = SystemMetadata;
        }
    }

    keys
    {
        key(PK; EntityId)
        {
            Clustered = true;
        }
    }
}

// local object: the ordinary table the FlowField counts.
table 59347 "REC CrmLinks Side"
{
    Caption = 'REC CrmLinks Side Caption';
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer)
        {
            DataClassification = SystemMetadata;
        }
        field(2; "Row Id"; Guid)
        {
            DataClassification = SystemMetadata;
        }
    }

    keys
    {
        key(PK; "Entry No.")
        {
            Clustered = true;
        }
    }
}

codeunit 59346 "REC CrmLinks Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Record_AddLink()
    // CLAIM: On a record variable: AddLink, then HasLinks: no error, reads YesYes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        LinkId: Integer;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Row.FindFirst();
        asserterror begin
            LinkId := Row.AddLink('http://a', 'a');
            Held := Format(LinkId > 0) + Format(Row.HasLinks());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesYes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_AddLinkRow()
    // CLAIM: On a record variable: the Record Link row AddLink writes: no error, reads REC CrmLinks Row: {00000000-0000-0000-0000-000000000001}http://aa<>.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        Link: Record "Record Link";
        LinkId: Integer;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Row.FindFirst();
        asserterror begin
            LinkId := Row.AddLink('http://a', 'a');
            Link.Get(LinkId);
            Held := Format(Link."Record ID") + Link.URL1 + Link.Description + '<' + Link.Company + '>';
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=REC CrmLinks Row: {00000000-0000-0000-0000-000000000001}http://aa<>');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_HasLinksOtherRow()
    // CLAIM: On a record variable: HasLinks on the next row, which has none: no error, reads No.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        LinkId: Integer;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Row.FindFirst();
        asserterror begin
            LinkId := Row.AddLink('http://a', 'a');
            Row.Next();
            Held := Format(Row.HasLinks());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=No');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_DeleteLink()
    // CLAIM: On a record variable: DeleteLink of the only link: no error, reads Yes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        LinkId: Integer;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Row.FindFirst();
        asserterror begin
            LinkId := Row.AddLink('http://a', 'a');
            Row.DeleteLink(LinkId);
            Held := Format(Row.HasLinks());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_DeleteLinkOfTwo()
    // CLAIM: On a record variable: DeleteLink of the second of two links: no error, reads YesYes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        Link: Record "Record Link";
        LinkId: Integer;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Row.FindFirst();
        asserterror begin
            LinkId := Row.AddLink('http://a', 'a');
            LinkId := Row.AddLink('http://b');
            Row.DeleteLink(LinkId);
            Held := Format(Row.HasLinks()) + Format(Link.Get(LinkId));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesYes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_DeleteLinks()
    // CLAIM: On a record variable: DeleteLinks of two links: no error, reads NoNo.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        Link: Record "Record Link";
        LinkId: Integer;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Row.FindFirst();
        asserterror begin
            LinkId := Row.AddLink('http://a', 'a');
            LinkId := Row.AddLink('http://b');
            Row.DeleteLinks();
            Held := Format(Row.HasLinks()) + Format(Link.Get(LinkId));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=NoNo');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_DeleteKeepsLink()
    // CLAIM: On a record variable: Delete of a row with a link: no error, reads Yes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        Link: Record "Record Link";
        LinkId: Integer;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Row.FindFirst();
        asserterror begin
            LinkId := Row.AddLink('http://a', 'a');
            Row.Delete();
            Held := Format(Link.Get(LinkId));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_LinksNoConn()
    // CLAIM: On a record variable: the link methods after the connection was unregistered: no error, reads YesNo.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        LinkId: Integer;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Row.FindFirst();
        Disconnect('LTCRL');
        asserterror begin
            LinkId := Row.AddLink('http://a', 'a');
            Held := Format(Row.HasLinks());
            Row.DeleteLinks();
            Held += Format(Row.HasLinks());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesNo');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_CopyLinksFromPlain()
    // CLAIM: On a record variable: CopyLinks from a record of an ordinary table: no error, reads Yeshttp://pp<>1.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        Side: Record "REC CrmLinks Side";
        Link: Record "Record Link";
        LinkId: Integer;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Row.FindFirst();
        Side.FindFirst();
        LinkId := Side.AddLink('http://p', 'p');
        asserterror begin
            Row.CopyLinks(Side);
            Held := Format(Row.HasLinks());
            Link.SetRange("Record ID", Row.RecordId());
            Link.FindFirst();
            Held += Link.URL1 + Link.Description + '<' + Link.Company + '>' + Format(Link.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yeshttp://pp<>1');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_CopyLinksSameTable()
    // CLAIM: On a record variable: CopyLinks from another row of the table: no error, reads YesYes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        Other: Record "REC CrmLinks Row";
        LinkId: Integer;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Row.FindFirst();
        Other.FindLast();
        LinkId := Other.AddLink('http://p', 'p');
        asserterror begin
            Row.CopyLinks(Other);
            Held := Format(Row.HasLinks()) + Format(Other.HasLinks());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesYes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_CopyLinksToPlain()
    // CLAIM: On a record variable: CopyLinks of it into a record of an ordinary table: no error, reads Yes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        Side: Record "REC CrmLinks Side";
        LinkId: Integer;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Row.FindFirst();
        Side.FindFirst();
        LinkId := Row.AddLink('http://a', 'a');
        asserterror begin
            Side.CopyLinks(Row);
            Held := Format(Side.HasLinks());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Opened_AddLink()
    // CLAIM: On an opened RecordRef: AddLink, then HasLinks: no error, reads YesYes.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        LinkId: Integer;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Ref.Open(59346);
        Ref.FindFirst();
        asserterror begin
            LinkId := Ref.AddLink('http://a', 'a');
            Held := Format(LinkId > 0) + Format(Ref.HasLinks());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesYes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Opened_AddLinkRow()
    // CLAIM: On an opened RecordRef: the Record Link row AddLink writes: no error, reads REC CrmLinks Row: {00000000-0000-0000-0000-000000000001}http://aa<>.
    var
        Observer: Codeunit "Probe Observer";
        Link: Record "Record Link";
        Ref: RecordRef;
        LinkId: Integer;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Ref.Open(59346);
        Ref.FindFirst();
        asserterror begin
            LinkId := Ref.AddLink('http://a', 'a');
            Link.Get(LinkId);
            Held := Format(Link."Record ID") + Link.URL1 + Link.Description + '<' + Link.Company + '>';
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=REC CrmLinks Row: {00000000-0000-0000-0000-000000000001}http://aa<>');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Opened_HasLinksOtherRow()
    // CLAIM: On an opened RecordRef: HasLinks on the next row, which has none: no error, reads No.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        LinkId: Integer;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Ref.Open(59346);
        Ref.FindFirst();
        asserterror begin
            LinkId := Ref.AddLink('http://a', 'a');
            Ref.Next();
            Held := Format(Ref.HasLinks());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=No');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Opened_DeleteLink()
    // CLAIM: On an opened RecordRef: DeleteLink of the only link: no error, reads Yes.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        LinkId: Integer;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Ref.Open(59346);
        Ref.FindFirst();
        asserterror begin
            LinkId := Ref.AddLink('http://a', 'a');
            Ref.DeleteLink(LinkId);
            Held := Format(Ref.HasLinks());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Opened_DeleteLinkOfTwo()
    // CLAIM: On an opened RecordRef: DeleteLink of the second of two links: no error, reads YesYes.
    var
        Observer: Codeunit "Probe Observer";
        Link: Record "Record Link";
        Ref: RecordRef;
        LinkId: Integer;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Ref.Open(59346);
        Ref.FindFirst();
        asserterror begin
            LinkId := Ref.AddLink('http://a', 'a');
            LinkId := Ref.AddLink('http://b');
            Ref.DeleteLink(LinkId);
            Held := Format(Ref.HasLinks()) + Format(Link.Get(LinkId));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesYes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Opened_DeleteLinks()
    // CLAIM: On an opened RecordRef: DeleteLinks of two links: no error, reads NoNo.
    var
        Observer: Codeunit "Probe Observer";
        Link: Record "Record Link";
        Ref: RecordRef;
        LinkId: Integer;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Ref.Open(59346);
        Ref.FindFirst();
        asserterror begin
            LinkId := Ref.AddLink('http://a', 'a');
            LinkId := Ref.AddLink('http://b');
            Ref.DeleteLinks();
            Held := Format(Ref.HasLinks()) + Format(Link.Get(LinkId));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=NoNo');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Opened_DeleteKeepsLink()
    // CLAIM: On an opened RecordRef: Delete of a row with a link: no error, reads Yes.
    var
        Observer: Codeunit "Probe Observer";
        Link: Record "Record Link";
        Ref: RecordRef;
        LinkId: Integer;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Ref.Open(59346);
        Ref.FindFirst();
        asserterror begin
            LinkId := Ref.AddLink('http://a', 'a');
            Ref.Delete();
            Held := Format(Link.Get(LinkId));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Opened_LinksNoConn()
    // CLAIM: On an opened RecordRef: the link methods after the connection was unregistered: no error, reads YesNo.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        LinkId: Integer;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Ref.Open(59346);
        Ref.FindFirst();
        Disconnect('LTCRL');
        asserterror begin
            LinkId := Ref.AddLink('http://a', 'a');
            Held := Format(Ref.HasLinks());
            Ref.DeleteLinks();
            Held += Format(Ref.HasLinks());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesNo');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Opened_CopyLinksFromPlain()
    // CLAIM: On an opened RecordRef: CopyLinks from a record of an ordinary table: no error, reads Yeshttp://pp<>1.
    var
        Observer: Codeunit "Probe Observer";
        Side: Record "REC CrmLinks Side";
        Link: Record "Record Link";
        Ref: RecordRef;
        LinkId: Integer;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Ref.Open(59346);
        Ref.FindFirst();
        Side.FindFirst();
        LinkId := Side.AddLink('http://p', 'p');
        asserterror begin
            Ref.CopyLinks(Side);
            Held := Format(Ref.HasLinks());
            Link.SetRange("Record ID", Ref.RecordId());
            Link.FindFirst();
            Held += Link.URL1 + Link.Description + '<' + Link.Company + '>' + Format(Link.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yeshttp://pp<>1');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Opened_CopyLinksSameTable()
    // CLAIM: On an opened RecordRef: CopyLinks from another row of the table: no error, reads YesYes.
    var
        Observer: Codeunit "Probe Observer";
        Other: Record "REC CrmLinks Row";
        Ref: RecordRef;
        LinkId: Integer;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Ref.Open(59346);
        Ref.FindFirst();
        Other.FindLast();
        LinkId := Other.AddLink('http://p', 'p');
        asserterror begin
            Ref.CopyLinks(Other);
            Held := Format(Ref.HasLinks()) + Format(Other.HasLinks());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesYes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Opened_CopyLinksToPlain()
    // CLAIM: On an opened RecordRef: CopyLinks of it into a record of an ordinary table: no error, reads Yes.
    var
        Observer: Codeunit "Probe Observer";
        Side: Record "REC CrmLinks Side";
        Ref: RecordRef;
        LinkId: Integer;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Ref.Open(59346);
        Ref.FindFirst();
        Side.FindFirst();
        LinkId := Ref.AddLink('http://a', 'a');
        asserterror begin
            Side.CopyLinks(Ref);
            Held := Format(Side.HasLinks());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Bound_AddLink()
    // CLAIM: On a RecordRef that took a record by GetTable: AddLink, then HasLinks: no error, reads YesYes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        Ref: RecordRef;
        LinkId: Integer;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Row.FindFirst();
        Ref.GetTable(Row);
        asserterror begin
            LinkId := Ref.AddLink('http://a', 'a');
            Held := Format(LinkId > 0) + Format(Ref.HasLinks());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesYes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Bound_AddLinkRow()
    // CLAIM: On a RecordRef that took a record by GetTable: the Record Link row AddLink writes: no error, reads REC CrmLinks Row: {00000000-0000-0000-0000-000000000001}http://aa<>.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        Link: Record "Record Link";
        Ref: RecordRef;
        LinkId: Integer;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Row.FindFirst();
        Ref.GetTable(Row);
        asserterror begin
            LinkId := Ref.AddLink('http://a', 'a');
            Link.Get(LinkId);
            Held := Format(Link."Record ID") + Link.URL1 + Link.Description + '<' + Link.Company + '>';
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=REC CrmLinks Row: {00000000-0000-0000-0000-000000000001}http://aa<>');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Bound_HasLinksOtherRow()
    // CLAIM: On a RecordRef that took a record by GetTable: HasLinks on the next row, which has none: no error, reads No.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        Ref: RecordRef;
        LinkId: Integer;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Row.FindFirst();
        Ref.GetTable(Row);
        asserterror begin
            LinkId := Ref.AddLink('http://a', 'a');
            Ref.Next();
            Held := Format(Ref.HasLinks());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=No');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Bound_DeleteLink()
    // CLAIM: On a RecordRef that took a record by GetTable: DeleteLink of the only link: no error, reads Yes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        Ref: RecordRef;
        LinkId: Integer;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Row.FindFirst();
        Ref.GetTable(Row);
        asserterror begin
            LinkId := Ref.AddLink('http://a', 'a');
            Ref.DeleteLink(LinkId);
            Held := Format(Ref.HasLinks());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Bound_DeleteLinkOfTwo()
    // CLAIM: On a RecordRef that took a record by GetTable: DeleteLink of the second of two links: no error, reads YesYes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        Link: Record "Record Link";
        Ref: RecordRef;
        LinkId: Integer;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Row.FindFirst();
        Ref.GetTable(Row);
        asserterror begin
            LinkId := Ref.AddLink('http://a', 'a');
            LinkId := Ref.AddLink('http://b');
            Ref.DeleteLink(LinkId);
            Held := Format(Ref.HasLinks()) + Format(Link.Get(LinkId));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesYes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Bound_DeleteLinks()
    // CLAIM: On a RecordRef that took a record by GetTable: DeleteLinks of two links: no error, reads NoNo.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        Link: Record "Record Link";
        Ref: RecordRef;
        LinkId: Integer;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Row.FindFirst();
        Ref.GetTable(Row);
        asserterror begin
            LinkId := Ref.AddLink('http://a', 'a');
            LinkId := Ref.AddLink('http://b');
            Ref.DeleteLinks();
            Held := Format(Ref.HasLinks()) + Format(Link.Get(LinkId));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=NoNo');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Bound_DeleteKeepsLink()
    // CLAIM: On a RecordRef that took a record by GetTable: Delete of a row with a link: no error, reads Yes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        Link: Record "Record Link";
        Ref: RecordRef;
        LinkId: Integer;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Row.FindFirst();
        Ref.GetTable(Row);
        asserterror begin
            LinkId := Ref.AddLink('http://a', 'a');
            Ref.Delete();
            Held := Format(Link.Get(LinkId));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Bound_LinksNoConn()
    // CLAIM: On a RecordRef that took a record by GetTable: the link methods after the connection was unregistered: no error, reads YesNo.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        Ref: RecordRef;
        LinkId: Integer;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Row.FindFirst();
        Ref.GetTable(Row);
        Disconnect('LTCRL');
        asserterror begin
            LinkId := Ref.AddLink('http://a', 'a');
            Held := Format(Ref.HasLinks());
            Ref.DeleteLinks();
            Held += Format(Ref.HasLinks());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesNo');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Bound_CopyLinksFromPlain()
    // CLAIM: On a RecordRef that took a record by GetTable: CopyLinks from a record of an ordinary table: no error, reads Yeshttp://pp<>1.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        Side: Record "REC CrmLinks Side";
        Link: Record "Record Link";
        Ref: RecordRef;
        LinkId: Integer;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Row.FindFirst();
        Ref.GetTable(Row);
        Side.FindFirst();
        LinkId := Side.AddLink('http://p', 'p');
        asserterror begin
            Ref.CopyLinks(Side);
            Held := Format(Ref.HasLinks());
            Link.SetRange("Record ID", Ref.RecordId());
            Link.FindFirst();
            Held += Link.URL1 + Link.Description + '<' + Link.Company + '>' + Format(Link.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yeshttp://pp<>1');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Bound_CopyLinksSameTable()
    // CLAIM: On a RecordRef that took a record by GetTable: CopyLinks from another row of the table: no error, reads YesYes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        Other: Record "REC CrmLinks Row";
        Ref: RecordRef;
        LinkId: Integer;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Row.FindFirst();
        Ref.GetTable(Row);
        Other.FindLast();
        LinkId := Other.AddLink('http://p', 'p');
        asserterror begin
            Ref.CopyLinks(Other);
            Held := Format(Ref.HasLinks()) + Format(Other.HasLinks());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesYes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Bound_CopyLinksToPlain()
    // CLAIM: On a RecordRef that took a record by GetTable: CopyLinks of it into a record of an ordinary table: no error, reads Yes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        Side: Record "REC CrmLinks Side";
        Ref: RecordRef;
        LinkId: Integer;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Row.FindFirst();
        Ref.GetTable(Row);
        Side.FindFirst();
        LinkId := Ref.AddLink('http://a', 'a');
        asserterror begin
            Side.CopyLinks(Ref);
            Held := Format(Side.HasLinks());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_HasLinksUnused()
    // CLAIM: HasLinks on a record that was not used before: no error, reads No.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        asserterror begin
            Held := Format(Row.HasLinks());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=No');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_HasLinksUnusedNoConn()
    // CLAIM: HasLinks on a record that was not used before, without a connection: raises Argument.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Disconnect('LTCRL');
        asserterror begin
            Held := Format(Row.HasLinks());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; value=');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_CalcBlob()
    // CLAIM: On a record variable: CalcFields or CalcField of a Blob with a value: no error, reads Yeshello.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        Source: InStream;
        Out: OutStream;
        Part: Text;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Row.FindFirst();
        Row.Picture.CreateOutStream(Out);
        Out.WriteText('hello');
        Row.Modify();
        Clear(Row);
        Row.FindFirst();
        asserterror begin
            Held := Format(Row.CalcFields(Picture));
            Row.Picture.CreateInStream(Source);
            Source.ReadText(Part);
            Held += Part;
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yeshello');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_CalcBlobEmpty()
    // CLAIM: On a record variable: CalcFields or CalcField of an empty Blob: no error, reads YesNo.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Row.FindFirst();
        asserterror begin
            Held := Format(Row.CalcFields(Picture));
            Held += Format(Row.Picture.HasValue());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesNo');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_CalcBlobNoConn()
    // CLAIM: On a record variable: CalcFields or CalcField of a Blob after the connection was unregistered: no error, reads Yeshello.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        Source: InStream;
        Out: OutStream;
        Part: Text;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Row.FindFirst();
        Row.Picture.CreateOutStream(Out);
        Out.WriteText('hello');
        Row.Modify();
        Clear(Row);
        Row.FindFirst();
        Disconnect('LTCRL');
        asserterror begin
            Held := Format(Row.CalcFields(Picture));
            Row.Picture.CreateInStream(Source);
            Source.ReadText(Part);
            Held += Part;
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yeshello');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_CalcBlobStatement()
    // CLAIM: On a record variable: CalcFields of a Blob, as a statement: no error, reads hello.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        Source: InStream;
        Out: OutStream;
        Part: Text;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Row.FindFirst();
        Row.Picture.CreateOutStream(Out);
        Out.WriteText('hello');
        Row.Modify();
        Clear(Row);
        Row.FindFirst();
        asserterror begin
            Row.CalcFields(Picture);
            Row.Picture.CreateInStream(Source);
            Source.ReadText(Part);
            Held += Part;
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=hello');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_CalcBlobAndFlowField()
    // CLAIM: On a record variable: CalcFields of a Blob and a FlowField: no error, reads Yes2hello.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        Source: InStream;
        Out: OutStream;
        Part: Text;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Row.FindFirst();
        Row.Picture.CreateOutStream(Out);
        Out.WriteText('hello');
        Row.Modify();
        Clear(Row);
        Row.FindFirst();
        asserterror begin
            Held := Format(Row.CalcFields(Picture, Entries)) + Format(Row.Entries);
            Row.Picture.CreateInStream(Source);
            Source.ReadText(Part);
            Held += Part;
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes2hello');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_CalcBlobMissingRow()
    // CLAIM: On a record variable: CalcFields of a Blob when no row has the key: no error, reads YesNo.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Row.EntityId := IdOf(9);
        asserterror begin
            Held := Format(Row.CalcFields(Picture)) + Format(Row.Picture.HasValue());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesNo');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_BlobNotCalculated()
    // CLAIM: On a record variable: a Blob that was not calculated: no error, reads Yes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        Source: InStream;
        Out: OutStream;
        Part: Text;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Row.FindFirst();
        Row.Picture.CreateOutStream(Out);
        Out.WriteText('hello');
        Row.Modify();
        Clear(Row);
        Row.FindFirst();
        asserterror begin
            Held := Format(Row.Picture.HasValue());
            Row.Picture.CreateInStream(Source);
            Source.ReadText(Part);
            Held += Part;
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_AutoCalcBlob()
    // CLAIM: SetAutoCalcFields of a Blob, then FindFirst: no error, reads hello.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        Source: InStream;
        Out: OutStream;
        Part: Text;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Row.FindFirst();
        Row.Picture.CreateOutStream(Out);
        Out.WriteText('hello');
        Row.Modify();
        Clear(Row);
        asserterror begin
            Row.SetAutoCalcFields(Picture);
            Row.FindFirst();
            Row.Picture.CreateInStream(Source);
            Source.ReadText(Part);
            Held += Part;
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=hello');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_AutoCalcBlobUsed()
    // CLAIM: the result of SetAutoCalcFields of a Blob: no error, reads Yes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        Out: OutStream;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Row.FindFirst();
        Row.Picture.CreateOutStream(Out);
        Out.WriteText('hello');
        Row.Modify();
        Clear(Row);
        asserterror begin
            Held := Format(Row.SetAutoCalcFields(Picture));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_CalcSums()
    // CLAIM: CalcSums of a record: no error, reads Yes30.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        asserterror begin
            Held := Format(Row.CalcSums(Amount)) + Format(Row.Amount);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes30');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_CalcSumsFiltered()
    // CLAIM: CalcSums of a record under a filter: no error, reads 20.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Row.SetRange(Name, 'two');
        asserterror begin
            Row.CalcSums(Amount);
            Held := Format(Row.Amount);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=20');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_CalcSumsNoConn()
    // CLAIM: CalcSums of a used record after the connection was unregistered: no error, reads 30.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Row.FindFirst();
        Disconnect('LTCRL');
        asserterror begin
            Row.CalcSums(Amount);
            Held := Format(Row.Amount);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=30');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Opened_CalcBlob()
    // CLAIM: On an opened RecordRef: CalcFields or CalcField of a Blob with a value: no error, reads Yeshello.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        Ref: RecordRef;
        Source: InStream;
        Out: OutStream;
        Part: Text;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Row.FindFirst();
        Row.Picture.CreateOutStream(Out);
        Out.WriteText('hello');
        Row.Modify();
        Clear(Row);
        Ref.Open(59346);
        Ref.FindFirst();
        asserterror begin
            Held := Format(Ref.Field(5).CalcField());
            Ref.SetTable(Row);
            Row.Picture.CreateInStream(Source);
            Source.ReadText(Part);
            Held += Part;
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yeshello');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Opened_CalcBlobEmpty()
    // CLAIM: On an opened RecordRef: CalcFields or CalcField of an empty Blob: no error, reads YesNo.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Ref.Open(59346);
        Ref.FindFirst();
        asserterror begin
            Held := Format(Ref.Field(5).CalcField());
            Ref.SetTable(Row);
            Held += Format(Row.Picture.HasValue());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesNo');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Opened_CalcBlobNoConn()
    // CLAIM: On an opened RecordRef: CalcFields or CalcField of a Blob after the connection was unregistered: no error, reads Yes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        Ref: RecordRef;
        Out: OutStream;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Row.FindFirst();
        Row.Picture.CreateOutStream(Out);
        Out.WriteText('hello');
        Row.Modify();
        Clear(Row);
        Ref.Open(59346);
        Ref.FindFirst();
        Disconnect('LTCRL');
        asserterror begin
            Held := Format(Ref.Field(5).CalcField());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Opened_AutoCalcBlob()
    // CLAIM: On an opened RecordRef: SetAutoCalcFields of a Blob, then FindFirst: no error, reads hello.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        Ref: RecordRef;
        Source: InStream;
        Out: OutStream;
        Part: Text;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Row.FindFirst();
        Row.Picture.CreateOutStream(Out);
        Out.WriteText('hello');
        Row.Modify();
        Clear(Row);
        Ref.Open(59346);
        Ref.FindFirst();
        asserterror begin
            Ref.SetAutoCalcFields(5);
            Ref.FindFirst();
            Ref.SetTable(Row);
            Row.Picture.CreateInStream(Source);
            Source.ReadText(Part);
            Held += Part;
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=hello');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Opened_CalcSum()
    // CLAIM: On an opened RecordRef: FieldRef.CalcSum: no error, reads Yes30.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Ref.Open(59346);
        Ref.FindFirst();
        asserterror begin
            Held := Format(Ref.Field(3).CalcSum()) + Format(Ref.Field(3).Value());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes30');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Opened_CalcSumFiltered()
    // CLAIM: On an opened RecordRef: FieldRef.CalcSum under a filter: no error, reads Yes20.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Ref.Open(59346);
        Ref.FindFirst();
        Ref.Field(2).SetRange('two');
        asserterror begin
            Held := Format(Ref.Field(3).CalcSum()) + Format(Ref.Field(3).Value());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes20');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Opened_CalcSumNoConn()
    // CLAIM: On an opened RecordRef: FieldRef.CalcSum after the connection was unregistered: no error, reads Yes30.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Ref.Open(59346);
        Ref.FindFirst();
        Disconnect('LTCRL');
        asserterror begin
            Held := Format(Ref.Field(3).CalcSum()) + Format(Ref.Field(3).Value());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes30');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Opened_CalcFlowField()
    // CLAIM: On an opened RecordRef: FieldRef.CalcField of a FlowField: no error, reads Yes2.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Ref.Open(59346);
        Ref.FindFirst();
        asserterror begin
            Held := Format(Ref.Field(4).CalcField()) + Format(Ref.Field(4).Value());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes2');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Opened_CalcFlowFieldNoConn()
    // CLAIM: On an opened RecordRef: FieldRef.CalcField of a FlowField after the connection was unregistered: no error, reads Yes2.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Ref.Open(59346);
        Ref.FindFirst();
        Disconnect('LTCRL');
        asserterror begin
            Held := Format(Ref.Field(4).CalcField()) + Format(Ref.Field(4).Value());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes2');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Bound_CalcBlob()
    // CLAIM: On a RecordRef that took a record by GetTable: CalcFields or CalcField of a Blob with a value: no error, reads Yeshello.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        Ref: RecordRef;
        Source: InStream;
        Out: OutStream;
        Part: Text;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Row.FindFirst();
        Row.Picture.CreateOutStream(Out);
        Out.WriteText('hello');
        Row.Modify();
        Clear(Row);
        Row.FindFirst();
        Ref.GetTable(Row);
        asserterror begin
            Held := Format(Ref.Field(5).CalcField());
            Ref.SetTable(Row);
            Row.Picture.CreateInStream(Source);
            Source.ReadText(Part);
            Held += Part;
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yeshello');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Bound_CalcBlobEmpty()
    // CLAIM: On a RecordRef that took a record by GetTable: CalcFields or CalcField of an empty Blob: no error, reads YesNo.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Row.FindFirst();
        Ref.GetTable(Row);
        asserterror begin
            Held := Format(Ref.Field(5).CalcField());
            Ref.SetTable(Row);
            Held += Format(Row.Picture.HasValue());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesNo');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Bound_CalcBlobNoConn()
    // CLAIM: On a RecordRef that took a record by GetTable: CalcFields or CalcField of a Blob after the connection was unregistered: no error, reads Yes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        Ref: RecordRef;
        Out: OutStream;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Row.FindFirst();
        Row.Picture.CreateOutStream(Out);
        Out.WriteText('hello');
        Row.Modify();
        Clear(Row);
        Row.FindFirst();
        Ref.GetTable(Row);
        Disconnect('LTCRL');
        asserterror begin
            Held := Format(Ref.Field(5).CalcField());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Bound_AutoCalcBlob()
    // CLAIM: On a RecordRef that took a record by GetTable: SetAutoCalcFields of a Blob, then FindFirst: no error, reads hello.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        Ref: RecordRef;
        Source: InStream;
        Out: OutStream;
        Part: Text;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Row.FindFirst();
        Row.Picture.CreateOutStream(Out);
        Out.WriteText('hello');
        Row.Modify();
        Clear(Row);
        Row.FindFirst();
        Ref.GetTable(Row);
        asserterror begin
            Ref.SetAutoCalcFields(5);
            Ref.FindFirst();
            Ref.SetTable(Row);
            Row.Picture.CreateInStream(Source);
            Source.ReadText(Part);
            Held += Part;
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=hello');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Bound_CalcSum()
    // CLAIM: On a RecordRef that took a record by GetTable: FieldRef.CalcSum: no error, reads Yes30.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Row.FindFirst();
        Ref.GetTable(Row);
        asserterror begin
            Held := Format(Ref.Field(3).CalcSum()) + Format(Ref.Field(3).Value());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes30');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Bound_CalcSumFiltered()
    // CLAIM: On a RecordRef that took a record by GetTable: FieldRef.CalcSum under a filter: no error, reads Yes20.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Row.FindFirst();
        Ref.GetTable(Row);
        Ref.Field(2).SetRange('two');
        asserterror begin
            Held := Format(Ref.Field(3).CalcSum()) + Format(Ref.Field(3).Value());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes20');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Bound_CalcSumNoConn()
    // CLAIM: On a RecordRef that took a record by GetTable: FieldRef.CalcSum after the connection was unregistered: no error, reads Yes30.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Row.FindFirst();
        Ref.GetTable(Row);
        Disconnect('LTCRL');
        asserterror begin
            Held := Format(Ref.Field(3).CalcSum()) + Format(Ref.Field(3).Value());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes30');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Bound_CalcFlowField()
    // CLAIM: On a RecordRef that took a record by GetTable: FieldRef.CalcField of a FlowField: no error, reads Yes2.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Row.FindFirst();
        Ref.GetTable(Row);
        asserterror begin
            Held := Format(Ref.Field(4).CalcField()) + Format(Ref.Field(4).Value());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes2');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Bound_CalcFlowFieldNoConn()
    // CLAIM: On a RecordRef that took a record by GetTable: FieldRef.CalcField of a FlowField after the connection was unregistered: no error, reads Yes2.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Row.FindFirst();
        Ref.GetTable(Row);
        Disconnect('LTCRL');
        asserterror begin
            Held := Format(Ref.Field(4).CalcField()) + Format(Ref.Field(4).Value());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes2');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_GetBySystemIdKept()
    // CLAIM: On a record variable: GetBySystemId of an id InsertWithSystemId kept: no error, reads Yeskept.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Row.EntityId := IdOf(7);
        Row.Name := 'kept';
        Row.SystemId := IdOf(9);
        Row.Insert(false, true);
        Clear(Row);
        Row.FindFirst();
        asserterror begin
            Held := Format(Row.GetBySystemId(IdOf(9))) + Row.Name;
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yeskept');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_GetBySystemIdAfterError()
    // CLAIM: On a record variable: GetBySystemId of the null Guid after a caught error that came after an Insert: no error, reads Yesone.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        asserterror begin
            Row.EntityId := IdOf(6);
            Row.Insert();
            Error('caught');
        end;
        Clear(Row);
        Row.FindFirst();
        asserterror begin
            Held := Format(Row.GetBySystemId(IdOf(0))) + Row.Name;
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yesone');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_GetBySystemIdNoConn()
    // CLAIM: On a record variable: GetBySystemId of the null Guid after the connection was unregistered: no error, reads Yesone.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Row.FindFirst();
        Disconnect('LTCRL');
        asserterror begin
            Held := Format(Row.GetBySystemId(IdOf(0))) + Row.Name;
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yesone');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_GetBySystemIdNullStatement()
    // CLAIM: On a record variable: GetBySystemId of the null Guid as a statement: no error, reads one.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Clear(Row);
        Row.FindFirst();
        asserterror begin
            Row.GetBySystemId(IdOf(0));
            Held := Row.Name;
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=one');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_GetBySystemIdOtherStatement()
    // CLAIM: On a record variable: GetBySystemId of an id no row has as a statement: raises DB:RecordNotFound.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Clear(Row);
        Row.FindFirst();
        asserterror begin
            Row.GetBySystemId(IdOf(8));
            Held := Row.Name;
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=DB:RecordNotFound; text=The REC CrmLinks Row Caption does not exist. Identification fields and values: {x}; value=');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_CalcSumNullId()
    // CLAIM: On a record variable: the sum under a filter on the null SystemId: no error, reads 30.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Row.FindFirst();
        Row.SetRange(SystemId, IdOf(0));
        asserterror begin
            Row.CalcSums(Amount);
            Held := Format(Row.Amount);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=30');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Opened_GetBySystemIdKept()
    // CLAIM: On an opened RecordRef: GetBySystemId of an id InsertWithSystemId kept: no error, reads Yeskept.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Row.EntityId := IdOf(7);
        Row.Name := 'kept';
        Row.SystemId := IdOf(9);
        Row.Insert(false, true);
        Clear(Row);
        Ref.Open(59346);
        Ref.FindFirst();
        asserterror begin
            Held := Format(Ref.GetBySystemId(IdOf(9))) + Format(Ref.Field(2).Value());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yeskept');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Opened_GetBySystemIdAfterError()
    // CLAIM: On an opened RecordRef: GetBySystemId of the null Guid after a caught error that came after an Insert: no error, reads Yesone.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        asserterror begin
            Row.EntityId := IdOf(6);
            Row.Insert();
            Error('caught');
        end;
        Clear(Row);
        Ref.Open(59346);
        Ref.FindFirst();
        asserterror begin
            Held := Format(Ref.GetBySystemId(IdOf(0))) + Format(Ref.Field(2).Value());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yesone');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Opened_GetBySystemIdNoConn()
    // CLAIM: On an opened RecordRef: GetBySystemId of the null Guid after the connection was unregistered: no error, reads Yesone.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Ref.Open(59346);
        Ref.FindFirst();
        Disconnect('LTCRL');
        asserterror begin
            Held := Format(Ref.GetBySystemId(IdOf(0))) + Format(Ref.Field(2).Value());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yesone');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Opened_GetBySystemIdNullStatement()
    // CLAIM: On an opened RecordRef: GetBySystemId of the null Guid as a statement: no error, reads one.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Clear(Row);
        Ref.Open(59346);
        Ref.FindFirst();
        asserterror begin
            Ref.GetBySystemId(IdOf(0));
            Held := Format(Ref.Field(2).Value());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=one');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Opened_GetBySystemIdOtherStatement()
    // CLAIM: On an opened RecordRef: GetBySystemId of an id no row has as a statement: raises DB:RecordNotFound.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Clear(Row);
        Ref.Open(59346);
        Ref.FindFirst();
        asserterror begin
            Ref.GetBySystemId(IdOf(8));
            Held := Format(Ref.Field(2).Value());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=DB:RecordNotFound; text=The REC CrmLinks Row Caption does not exist. Identification fields and values: {x}; value=');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Opened_CalcSumNullId()
    // CLAIM: On an opened RecordRef: the sum under a filter on the null SystemId: no error, reads 30.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Ref.Open(59346);
        Ref.FindFirst();
        Ref.Field(Ref.SystemIdNo()).SetRange(IdOf(0));
        asserterror begin
            Ref.Field(3).CalcSum();
            Held := Format(Ref.Field(3).Value());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=30');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Bound_GetBySystemIdKept()
    // CLAIM: On a RecordRef that took a record by GetTable: GetBySystemId of an id InsertWithSystemId kept: no error, reads Yeskept.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Row.EntityId := IdOf(7);
        Row.Name := 'kept';
        Row.SystemId := IdOf(9);
        Row.Insert(false, true);
        Clear(Row);
        Row.FindFirst();
        Ref.GetTable(Row);
        asserterror begin
            Held := Format(Ref.GetBySystemId(IdOf(9))) + Format(Ref.Field(2).Value());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yeskept');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Bound_GetBySystemIdAfterError()
    // CLAIM: On a RecordRef that took a record by GetTable: GetBySystemId of the null Guid after a caught error that came after an Insert: no error, reads Yesone.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        asserterror begin
            Row.EntityId := IdOf(6);
            Row.Insert();
            Error('caught');
        end;
        Clear(Row);
        Row.FindFirst();
        Ref.GetTable(Row);
        asserterror begin
            Held := Format(Ref.GetBySystemId(IdOf(0))) + Format(Ref.Field(2).Value());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yesone');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Bound_GetBySystemIdNoConn()
    // CLAIM: On a RecordRef that took a record by GetTable: GetBySystemId of the null Guid after the connection was unregistered: no error, reads Yesone.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Row.FindFirst();
        Ref.GetTable(Row);
        Disconnect('LTCRL');
        asserterror begin
            Held := Format(Ref.GetBySystemId(IdOf(0))) + Format(Ref.Field(2).Value());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yesone');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Bound_GetBySystemIdNullStatement()
    // CLAIM: On a RecordRef that took a record by GetTable: GetBySystemId of the null Guid as a statement: no error, reads one.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Clear(Row);
        Row.FindFirst();
        Ref.GetTable(Row);
        asserterror begin
            Ref.GetBySystemId(IdOf(0));
            Held := Format(Ref.Field(2).Value());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=one');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Bound_GetBySystemIdOtherStatement()
    // CLAIM: On a RecordRef that took a record by GetTable: GetBySystemId of an id no row has as a statement: raises DB:RecordNotFound.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Clear(Row);
        Row.FindFirst();
        Ref.GetTable(Row);
        asserterror begin
            Ref.GetBySystemId(IdOf(8));
            Held := Format(Ref.Field(2).Value());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=DB:RecordNotFound; text=The REC CrmLinks Row Caption does not exist. Identification fields and values: {x}; value=');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Bound_CalcSumNullId()
    // CLAIM: On a RecordRef that took a record by GetTable: the sum under a filter on the null SystemId: no error, reads 30.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmLinks Row";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRL');
        Seed();
        Row.FindFirst();
        Ref.GetTable(Row);
        Ref.Field(Ref.SystemIdNo()).SetRange(IdOf(0));
        asserterror begin
            Ref.Field(3).CalcSum();
            Held := Format(Ref.Field(3).Value());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=30');
        LeaveDisconnected();
        Observer.Verify();
    end;

    local procedure Initialize()
    var
        Side: Record "REC CrmLinks Side";
        EntryNo: Integer;
    begin
        LeaveDisconnected();
        // Two entries for row 1, one for row 2; committed, so that the asserterror of a cell keeps them.
        Side.DeleteAll();
        for EntryNo := 1 to 3 do begin
            Side."Entry No." := EntryNo;
            Side."Row Id" := IdOf((EntryNo + 1) div 2);
            Side.Insert();
        end;
        Commit();
        ClearLastError();
    end;

    // Every test ends here, before Verify: no connection stays registered for the next test or codeunit.
    local procedure LeaveDisconnected()
    begin
        if HasTableConnection(TableConnectionType::CRM, 'LTCRL') then
            Disconnect('LTCRL');
    end;

    local procedure Connect(Name: Text)
    begin
        RegisterTableConnection(TableConnectionType::CRM, Name, '@@test@@');
        SetDefaultTableConnection(TableConnectionType::CRM, Name);
    end;

    local procedure Disconnect(Name: Text)
    begin
        UnregisterTableConnection(TableConnectionType::CRM, Name);
    end;

    // Rows 1 (one, 10) and 2 (two, 20) in the default connection.
    local procedure Seed()
    var
        Seeded: Record "REC CrmLinks Row";
    begin
        Seeded.EntityId := IdOf(1);
        Seeded.Name := 'one';
        Seeded.Amount := 10;
        Seeded.Insert();
        Seeded.EntityId := IdOf(2);
        Seeded.Name := 'two';
        Seeded.Amount := 20;
        Seeded.Insert();
    end;

    local procedure IdOf(Number: Integer) Id: Guid
    begin
        Evaluate(Id, '{00000000-0000-0000-0000-00000000000' + Format(Number) + '}');
    end;

    local procedure Outcome(): Text
    begin
        if GetLastErrorText() = 'cell done' then
            exit('raised=No; code=; text=');
        exit('raised=Yes; code=' + GetLastErrorCode() + '; text=' + GetLastErrorText());
    end;
}
