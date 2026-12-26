// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-geturl-clienttype-string-objecttype-integer-recordref-boolean-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own tables 83640 to 83648 and test codeunit 83660
// Probe: al-runner issue 6924 (a partner suite), follow-up of GUPGetUrlPageRecord.Codeunit.al and GetUrlGuidKeyBookmark.al. Measured on BC 27.5, 28.5 and 29.0; every value below is identical on the three.
// Facts: GetUrl(Client, 'My Company', ObjectType, Id, RecordRef | Record [, UseFilters]) for ClientType::Web, Windows and Default, as a matrix:
//   the state of the record (stored row, row that is not inserted, temporary Record, RecordRef.Open(.., true), filter on the key field, filter on a non key field,
//   marked, marked only, marked only without a mark), the forms 5 arguments, UseFilters false and true, the object types Page (21, 0, -1), Report (6, 0, -1),
//   Table (18, 0, -1), Codeunit (80, 0, -1), Query (9150, 0, -1) and XMLport (1, 0, -1). Each result is shown after the base address of the same client
//   type ('<base>'), with %20 written as <sp>; '<empty>' is the empty text.
// Results: only a page with an id other than 0 and -1 gives a URL; every other cell is the empty text, in every state, form and client type, for a Record and for a
//   RecordRef: Page 0 and -1, and Report, Table, Codeunit, Query and XMLport with the ids 0 and -1 and with the ids that exist. For page 21 the state of the
//   record changes nothing but the position: the bookmark is that of the key at the current position (a temporary record and a RecordRef.Open(.., true) give the
//   bookmark of their key as a stored row does), a filter or a mark does not appear in the 5 argument and UseFilters false forms and marked only is not seen, and
//   UseFilters true gives no bookmark: nothing for an unfiltered, marked or temporary record and the filter text of a filter on the record ('filter=' for Web,
//   '$filter=' for Default and Windows).
// The blocker it settles: the shapes that the runner refused after the first GetUrl probes (a temporary, filtered or marked RecordRef, the ids 0 and -1 with a RecordRef).
// BC versions: 27, 28, 29

table 83640 "GUR Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[50]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 83641 "GUR GC10"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Guid) { }
        field(2; "Code"; Code[10]) { }
    }

    keys
    {
        key(PK; Id, "Code") { Clustered = true; }
    }
}

table 83645 "GUR CG10"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Id; Guid) { }
    }

    keys
    {
        key(PK; "Code", Id) { Clustered = true; }
    }
}

table 83642 "GUR GC20"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Guid) { }
        field(2; "Code"; Code[20]) { }
    }

    keys
    {
        key(PK; Id, "Code") { Clustered = true; }
    }
}

table 83646 "GUR CG20"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; Id; Guid) { }
    }

    keys
    {
        key(PK; "Code", Id) { Clustered = true; }
    }
}

table 83643 "GUR GC50"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Guid) { }
        field(2; "Code"; Code[50]) { }
    }

    keys
    {
        key(PK; Id, "Code") { Clustered = true; }
    }
}

table 83647 "GUR CG50"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[50]) { }
        field(2; Id; Guid) { }
    }

    keys
    {
        key(PK; "Code", Id) { Clustered = true; }
    }
}

table 83644 "GUR GC250"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Guid) { }
        field(2; "Code"; Code[250]) { }
    }

    keys
    {
        key(PK; Id, "Code") { Clustered = true; }
    }
}

table 83648 "GUR CG250"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[250]) { }
        field(2; Id; Guid) { }
    }

    keys
    {
        key(PK; "Code", Id) { Clustered = true; }
    }
}

codeunit 83660 "GUR GetUrl Matrix"
{
    Subtype = Test;
    TestPermissions = Disabled;


    var
        Observer: Codeunit "Probe Observer";
        Part: Integer;
        OnlyForm: Integer;

    local procedure Obs(Name: Text; Value: Text)
    begin
        Observer.Observe(Name, Value);
    end;


    local procedure Rel(Url: Text; Base: Text): Text
    begin
        if Url = '' then
            exit('<empty>');
        if Base.EndsWith('/') then
            Base := CopyStr(Base, 1, StrLen(Base) - 1);
        if Url.StartsWith(Base) then
            Url := '<base>' + CopyStr(Url, StrLen(Base) + 1);
        exit(Url.Replace('%20', '<sp>'));
    end;

    [TryFunction]
    local procedure TryRef(Form: Integer; Client: ClientType; OT: ObjectType; Id: Integer; var RecRef: RecordRef; var R: Text)
    begin
        case Form of
            1:
                R := GetUrl(Client, 'My Company', OT, Id, RecRef);
            2:
                R := GetUrl(Client, 'My Company', OT, Id, RecRef, false);
            3:
                R := GetUrl(Client, 'My Company', OT, Id, RecRef, true);
        end;
    end;

    [TryFunction]
    local procedure TryRow(Form: Integer; Client: ClientType; OT: ObjectType; Id: Integer; var Row: Record "GUR Row"; var R: Text)
    begin
        case Form of
            1:
                R := GetUrl(Client, 'My Company', OT, Id, Row);
            2:
                R := GetUrl(Client, 'My Company', OT, Id, Row, false);
            3:
                R := GetUrl(Client, 'My Company', OT, Id, Row, true);
        end;
    end;

    local procedure RefUrl(Form: Integer; Client: ClientType; OT: ObjectType; Id: Integer; var RecRef: RecordRef): Text
    var
        R: Text;
    begin
        ClearLastError();
        if TryRef(Form, Client, OT, Id, RecRef, R) then
            exit('ok|' + Rel(R, GetUrl(Client)));
        exit('error|' + GetLastErrorCode() + '|' + GetLastErrorText());
    end;

    local procedure RowUrl(Form: Integer; Client: ClientType; OT: ObjectType; Id: Integer; var Row: Record "GUR Row"): Text
    var
        R: Text;
    begin
        ClearLastError();
        if TryRow(Form, Client, OT, Id, Row, R) then
            exit('ok|' + Rel(R, GetUrl(Client)));
        exit('error|' + GetLastErrorCode() + '|' + GetLastErrorText());
    end;

    local procedure InPart(State: Text): Boolean
    begin
        if Part = 0 then
            exit(true);
        case State of
            'stored', 'notstored', 'temp', 'opentemp':
                exit(Part = 1);
            'filtpk', 'filtname', 'marked':
                exit(Part = 2);
        end;
        exit(Part = 3);
    end;

    local procedure AllForms(State: Text; Client: ClientType; OT: ObjectType; Id: Integer; var RecRef: RecordRef)
    begin
        if not InPart(State) then
            exit;
        if (OnlyForm = 0) or (OnlyForm = 1) then
            Obs(State + ' 5', RefUrl(1, Client, OT, Id, RecRef));
        if (OnlyForm = 0) or (OnlyForm = 2) then
            Obs(State + ' false', RefUrl(2, Client, OT, Id, RecRef));
        if (OnlyForm = 0) or (OnlyForm = 3) then
            Obs(State + ' true', RefUrl(3, Client, OT, Id, RecRef));
    end;

    local procedure AllRowForms(State: Text; Client: ClientType; OT: ObjectType; Id: Integer; var Row: Record "GUR Row")
    begin
        if not InPart(State) then
            exit;
        Obs(State + ' 5', RowUrl(1, Client, OT, Id, Row));
        Obs(State + ' false', RowUrl(2, Client, OT, Id, Row));
        Obs(State + ' true', RowUrl(3, Client, OT, Id, Row));
    end;

    local procedure Seed()
    var
        Row: Record "GUR Row";
    begin
        Row.DeleteAll();
        Row.Init();
        Row."No." := 'A1';
        Row.Name := 'x';
        Row.Insert();
        Row.Init();
        Row."No." := 'B2';
        Row.Name := 'y';
        Row.Insert();
    end;

    local procedure RunRef(Client: ClientType; OT: ObjectType; Id: Integer; PartNo: Integer)
    var
        Row: Record "GUR Row";
        Tmp: Record "GUR Row" temporary;
        RecRef: RecordRef;
    begin
        Seed();
        Part := PartNo;
        Row.Get('A1');
        RecRef.GetTable(Row);
        AllForms('stored', Client, OT, Id, RecRef);
        Clear(Row);
        Row."No." := 'N1';
        RecRef.GetTable(Row);
        AllForms('notstored', Client, OT, Id, RecRef);
        Tmp."No." := 'T1';
        Tmp.Insert();
        RecRef.GetTable(Tmp);
        AllForms('temp', Client, OT, Id, RecRef);
        Clear(RecRef);
        RecRef.Open(83640, true);
        RecRef.Field(1).Value := 'T2';
        RecRef.Insert();
        AllForms('opentemp', Client, OT, Id, RecRef);
        Clear(RecRef);
        Row.Reset();
        Row.SetRange("No.", 'A1');
        Row.FindFirst();
        RecRef.GetTable(Row);
        AllForms('filtpk', Client, OT, Id, RecRef);
        Row.Reset();
        Row.SetRange(Name, 'x');
        Row.FindFirst();
        RecRef.GetTable(Row);
        AllForms('filtname', Client, OT, Id, RecRef);
        Row.Reset();
        Row.Get('A1');
        RecRef.GetTable(Row);
        RecRef.Mark(true);
        AllForms('marked', Client, OT, Id, RecRef);
        RecRef.MarkedOnly(true);
        AllForms('markedonly', Client, OT, Id, RecRef);
        Clear(RecRef);
        Row.Reset();
        Row.Get('A1');
        RecRef.GetTable(Row);
        RecRef.MarkedOnly(true);
        AllForms('markedonly nomarks', Client, OT, Id, RecRef);
        Seed();
    end;

    local procedure RunRec(Client: ClientType; OT: ObjectType; Id: Integer; PartNo: Integer)
    var
        Row: Record "GUR Row";
        Tmp: Record "GUR Row" temporary;
    begin
        Seed();
        Part := PartNo;
        Row.Get('A1');
        AllRowForms('stored', Client, OT, Id, Row);
        Clear(Row);
        Row."No." := 'N1';
        AllRowForms('notstored', Client, OT, Id, Row);
        Tmp."No." := 'T1';
        Tmp.Insert();
        AllRowForms('temp', Client, OT, Id, Tmp);
        Row.Reset();
        Row.SetRange("No.", 'A1');
        Row.FindFirst();
        AllRowForms('filtpk', Client, OT, Id, Row);
        Row.Reset();
        Row.SetRange(Name, 'x');
        Row.FindFirst();
        AllRowForms('filtname', Client, OT, Id, Row);
        Row.Reset();
        Row.Get('A1');
        Row.Mark(true);
        AllRowForms('marked', Client, OT, Id, Row);
        Row.MarkedOnly(true);
        AllRowForms('markedonly', Client, OT, Id, Row);
        Seed();
    end;

    [Test]
    procedure Web_Page21_Ref_P1()
    begin
        Clear(Observer);
        RunRef(ClientType::Web, ObjectType::Page, 21, 1);
        Observer.Expect('stored 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('stored false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('stored true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('notstored 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3buEYBAAJ7%2f04AMQ%3d%3d');
        Observer.Expect('notstored false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3buEYBAAJ7%2f04AMQ%3d%3d');
        Observer.Expect('notstored true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('temp 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3buEYBAAJ7%2f1QAMQ%3d%3d');
        Observer.Expect('temp false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3buEYBAAJ7%2f1QAMQ%3d%3d');
        Observer.Expect('temp true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('opentemp 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3buEYBAAJ7%2f1QAMg%3d%3d');
        Observer.Expect('opentemp false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3buEYBAAJ7%2f1QAMg%3d%3d');
        Observer.Expect('opentemp true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Page21_Ref_P2()
    begin
        Clear(Observer);
        RunRef(ClientType::Web, ObjectType::Page, 21, 2);
        Observer.Expect('filtpk 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('filtpk false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('filtpk true', 'ok|<base>/?company=My<sp>Company&page=21&filter=%27No.%27<sp>IS<sp>%27A1%27');
        Observer.Expect('filtname 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('filtname false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('filtname true', 'ok|<base>/?company=My<sp>Company&page=21&filter=%27Name%27<sp>IS<sp>%27x%27');
        Observer.Expect('marked 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('marked false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('marked true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Page21_Ref_P3()
    begin
        Clear(Observer);
        RunRef(ClientType::Web, ObjectType::Page, 21, 3);
        Observer.Expect('markedonly 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('markedonly false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('markedonly true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('markedonly nomarks 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('markedonly nomarks false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('markedonly nomarks true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Page21_Rec_P1()
    begin
        Clear(Observer);
        RunRec(ClientType::Web, ObjectType::Page, 21, 1);
        Observer.Expect('stored 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('stored false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('stored true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('notstored 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3buEYBAAJ7%2f04AMQ%3d%3d');
        Observer.Expect('notstored false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3buEYBAAJ7%2f04AMQ%3d%3d');
        Observer.Expect('notstored true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('temp 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3buEYBAAJ7%2f1QAMQ%3d%3d');
        Observer.Expect('temp false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3buEYBAAJ7%2f1QAMQ%3d%3d');
        Observer.Expect('temp true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Page21_Rec_P2()
    begin
        Clear(Observer);
        RunRec(ClientType::Web, ObjectType::Page, 21, 2);
        Observer.Expect('filtpk 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('filtpk false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('filtpk true', 'ok|<base>/?company=My<sp>Company&page=21&filter=%27No.%27<sp>IS<sp>%27A1%27');
        Observer.Expect('filtname 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('filtname false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('filtname true', 'ok|<base>/?company=My<sp>Company&page=21&filter=%27Name%27<sp>IS<sp>%27x%27');
        Observer.Expect('marked 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('marked false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('marked true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Page21_Rec_P3()
    begin
        Clear(Observer);
        RunRec(ClientType::Web, ObjectType::Page, 21, 3);
        Observer.Expect('markedonly 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('markedonly false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('markedonly true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Page0_Ref_P1()
    begin
        Clear(Observer);
        RunRef(ClientType::Web, ObjectType::Page, 0, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Expect('opentemp 5', 'ok|<empty>');
        Observer.Expect('opentemp false', 'ok|<empty>');
        Observer.Expect('opentemp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Page0_Ref_P2()
    begin
        Clear(Observer);
        RunRef(ClientType::Web, ObjectType::Page, 0, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Page0_Ref_P3()
    begin
        Clear(Observer);
        RunRef(ClientType::Web, ObjectType::Page, 0, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Expect('markedonly nomarks 5', 'ok|<empty>');
        Observer.Expect('markedonly nomarks false', 'ok|<empty>');
        Observer.Expect('markedonly nomarks true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Page0_Rec_P1()
    begin
        Clear(Observer);
        RunRec(ClientType::Web, ObjectType::Page, 0, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Page0_Rec_P2()
    begin
        Clear(Observer);
        RunRec(ClientType::Web, ObjectType::Page, 0, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Page0_Rec_P3()
    begin
        Clear(Observer);
        RunRec(ClientType::Web, ObjectType::Page, 0, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Pagem1_Ref_P1()
    begin
        Clear(Observer);
        RunRef(ClientType::Web, ObjectType::Page, -1, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Expect('opentemp 5', 'ok|<empty>');
        Observer.Expect('opentemp false', 'ok|<empty>');
        Observer.Expect('opentemp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Pagem1_Ref_P2()
    begin
        Clear(Observer);
        RunRef(ClientType::Web, ObjectType::Page, -1, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Pagem1_Ref_P3()
    begin
        Clear(Observer);
        RunRef(ClientType::Web, ObjectType::Page, -1, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Expect('markedonly nomarks 5', 'ok|<empty>');
        Observer.Expect('markedonly nomarks false', 'ok|<empty>');
        Observer.Expect('markedonly nomarks true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Pagem1_Rec_P1()
    begin
        Clear(Observer);
        RunRec(ClientType::Web, ObjectType::Page, -1, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Pagem1_Rec_P2()
    begin
        Clear(Observer);
        RunRec(ClientType::Web, ObjectType::Page, -1, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Pagem1_Rec_P3()
    begin
        Clear(Observer);
        RunRec(ClientType::Web, ObjectType::Page, -1, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Report6_Ref_P1()
    begin
        Clear(Observer);
        RunRef(ClientType::Web, ObjectType::Report, 6, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Expect('opentemp 5', 'ok|<empty>');
        Observer.Expect('opentemp false', 'ok|<empty>');
        Observer.Expect('opentemp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Report6_Ref_P2()
    begin
        Clear(Observer);
        RunRef(ClientType::Web, ObjectType::Report, 6, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Report6_Ref_P3()
    begin
        Clear(Observer);
        RunRef(ClientType::Web, ObjectType::Report, 6, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Expect('markedonly nomarks 5', 'ok|<empty>');
        Observer.Expect('markedonly nomarks false', 'ok|<empty>');
        Observer.Expect('markedonly nomarks true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Report6_Rec_P1()
    begin
        Clear(Observer);
        RunRec(ClientType::Web, ObjectType::Report, 6, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Report6_Rec_P2()
    begin
        Clear(Observer);
        RunRec(ClientType::Web, ObjectType::Report, 6, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Report6_Rec_P3()
    begin
        Clear(Observer);
        RunRec(ClientType::Web, ObjectType::Report, 6, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Report0_Ref_P1()
    begin
        Clear(Observer);
        RunRef(ClientType::Web, ObjectType::Report, 0, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Expect('opentemp 5', 'ok|<empty>');
        Observer.Expect('opentemp false', 'ok|<empty>');
        Observer.Expect('opentemp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Report0_Ref_P2()
    begin
        Clear(Observer);
        RunRef(ClientType::Web, ObjectType::Report, 0, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Report0_Ref_P3()
    begin
        Clear(Observer);
        RunRef(ClientType::Web, ObjectType::Report, 0, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Expect('markedonly nomarks 5', 'ok|<empty>');
        Observer.Expect('markedonly nomarks false', 'ok|<empty>');
        Observer.Expect('markedonly nomarks true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Report0_Rec_P1()
    begin
        Clear(Observer);
        RunRec(ClientType::Web, ObjectType::Report, 0, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Report0_Rec_P2()
    begin
        Clear(Observer);
        RunRec(ClientType::Web, ObjectType::Report, 0, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Report0_Rec_P3()
    begin
        Clear(Observer);
        RunRec(ClientType::Web, ObjectType::Report, 0, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Reportm1_Ref_P1()
    begin
        Clear(Observer);
        RunRef(ClientType::Web, ObjectType::Report, -1, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Expect('opentemp 5', 'ok|<empty>');
        Observer.Expect('opentemp false', 'ok|<empty>');
        Observer.Expect('opentemp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Reportm1_Ref_P2()
    begin
        Clear(Observer);
        RunRef(ClientType::Web, ObjectType::Report, -1, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Reportm1_Ref_P3()
    begin
        Clear(Observer);
        RunRef(ClientType::Web, ObjectType::Report, -1, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Expect('markedonly nomarks 5', 'ok|<empty>');
        Observer.Expect('markedonly nomarks false', 'ok|<empty>');
        Observer.Expect('markedonly nomarks true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Reportm1_Rec_P1()
    begin
        Clear(Observer);
        RunRec(ClientType::Web, ObjectType::Report, -1, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Reportm1_Rec_P2()
    begin
        Clear(Observer);
        RunRec(ClientType::Web, ObjectType::Report, -1, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Reportm1_Rec_P3()
    begin
        Clear(Observer);
        RunRec(ClientType::Web, ObjectType::Report, -1, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Table18_Ref_P1()
    begin
        Clear(Observer);
        RunRef(ClientType::Web, ObjectType::Table, 18, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Expect('opentemp 5', 'ok|<empty>');
        Observer.Expect('opentemp false', 'ok|<empty>');
        Observer.Expect('opentemp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Table18_Ref_P2()
    begin
        Clear(Observer);
        RunRef(ClientType::Web, ObjectType::Table, 18, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Table18_Ref_P3()
    begin
        Clear(Observer);
        RunRef(ClientType::Web, ObjectType::Table, 18, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Expect('markedonly nomarks 5', 'ok|<empty>');
        Observer.Expect('markedonly nomarks false', 'ok|<empty>');
        Observer.Expect('markedonly nomarks true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Table18_Rec_P1()
    begin
        Clear(Observer);
        RunRec(ClientType::Web, ObjectType::Table, 18, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Table18_Rec_P2()
    begin
        Clear(Observer);
        RunRec(ClientType::Web, ObjectType::Table, 18, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Table18_Rec_P3()
    begin
        Clear(Observer);
        RunRec(ClientType::Web, ObjectType::Table, 18, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Table0_Ref_P1()
    begin
        Clear(Observer);
        RunRef(ClientType::Web, ObjectType::Table, 0, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Expect('opentemp 5', 'ok|<empty>');
        Observer.Expect('opentemp false', 'ok|<empty>');
        Observer.Expect('opentemp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Table0_Ref_P2()
    begin
        Clear(Observer);
        RunRef(ClientType::Web, ObjectType::Table, 0, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Table0_Ref_P3()
    begin
        Clear(Observer);
        RunRef(ClientType::Web, ObjectType::Table, 0, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Expect('markedonly nomarks 5', 'ok|<empty>');
        Observer.Expect('markedonly nomarks false', 'ok|<empty>');
        Observer.Expect('markedonly nomarks true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Table0_Rec_P1()
    begin
        Clear(Observer);
        RunRec(ClientType::Web, ObjectType::Table, 0, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Table0_Rec_P2()
    begin
        Clear(Observer);
        RunRec(ClientType::Web, ObjectType::Table, 0, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Table0_Rec_P3()
    begin
        Clear(Observer);
        RunRec(ClientType::Web, ObjectType::Table, 0, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Tablem1_Ref_P1()
    begin
        Clear(Observer);
        RunRef(ClientType::Web, ObjectType::Table, -1, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Expect('opentemp 5', 'ok|<empty>');
        Observer.Expect('opentemp false', 'ok|<empty>');
        Observer.Expect('opentemp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Tablem1_Ref_P2()
    begin
        Clear(Observer);
        RunRef(ClientType::Web, ObjectType::Table, -1, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Tablem1_Ref_P3()
    begin
        Clear(Observer);
        RunRef(ClientType::Web, ObjectType::Table, -1, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Expect('markedonly nomarks 5', 'ok|<empty>');
        Observer.Expect('markedonly nomarks false', 'ok|<empty>');
        Observer.Expect('markedonly nomarks true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Tablem1_Rec_P1()
    begin
        Clear(Observer);
        RunRec(ClientType::Web, ObjectType::Table, -1, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Tablem1_Rec_P2()
    begin
        Clear(Observer);
        RunRec(ClientType::Web, ObjectType::Table, -1, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Tablem1_Rec_P3()
    begin
        Clear(Observer);
        RunRec(ClientType::Web, ObjectType::Table, -1, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Codeunit80_Ref_P1()
    begin
        Clear(Observer);
        RunRef(ClientType::Web, ObjectType::Codeunit, 80, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Expect('opentemp 5', 'ok|<empty>');
        Observer.Expect('opentemp false', 'ok|<empty>');
        Observer.Expect('opentemp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Codeunit80_Ref_P2()
    begin
        Clear(Observer);
        RunRef(ClientType::Web, ObjectType::Codeunit, 80, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Codeunit80_Ref_P3()
    begin
        Clear(Observer);
        RunRef(ClientType::Web, ObjectType::Codeunit, 80, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Expect('markedonly nomarks 5', 'ok|<empty>');
        Observer.Expect('markedonly nomarks false', 'ok|<empty>');
        Observer.Expect('markedonly nomarks true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Codeunit80_Rec_P1()
    begin
        Clear(Observer);
        RunRec(ClientType::Web, ObjectType::Codeunit, 80, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Codeunit80_Rec_P2()
    begin
        Clear(Observer);
        RunRec(ClientType::Web, ObjectType::Codeunit, 80, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Codeunit80_Rec_P3()
    begin
        Clear(Observer);
        RunRec(ClientType::Web, ObjectType::Codeunit, 80, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Codeunit0_Ref_P1()
    begin
        Clear(Observer);
        RunRef(ClientType::Web, ObjectType::Codeunit, 0, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Expect('opentemp 5', 'ok|<empty>');
        Observer.Expect('opentemp false', 'ok|<empty>');
        Observer.Expect('opentemp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Codeunit0_Ref_P2()
    begin
        Clear(Observer);
        RunRef(ClientType::Web, ObjectType::Codeunit, 0, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Codeunit0_Ref_P3()
    begin
        Clear(Observer);
        RunRef(ClientType::Web, ObjectType::Codeunit, 0, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Expect('markedonly nomarks 5', 'ok|<empty>');
        Observer.Expect('markedonly nomarks false', 'ok|<empty>');
        Observer.Expect('markedonly nomarks true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Codeunit0_Rec_P1()
    begin
        Clear(Observer);
        RunRec(ClientType::Web, ObjectType::Codeunit, 0, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Codeunit0_Rec_P2()
    begin
        Clear(Observer);
        RunRec(ClientType::Web, ObjectType::Codeunit, 0, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Codeunit0_Rec_P3()
    begin
        Clear(Observer);
        RunRec(ClientType::Web, ObjectType::Codeunit, 0, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Codeunitm1_Ref_P1()
    begin
        Clear(Observer);
        RunRef(ClientType::Web, ObjectType::Codeunit, -1, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Expect('opentemp 5', 'ok|<empty>');
        Observer.Expect('opentemp false', 'ok|<empty>');
        Observer.Expect('opentemp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Codeunitm1_Ref_P2()
    begin
        Clear(Observer);
        RunRef(ClientType::Web, ObjectType::Codeunit, -1, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Codeunitm1_Ref_P3()
    begin
        Clear(Observer);
        RunRef(ClientType::Web, ObjectType::Codeunit, -1, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Expect('markedonly nomarks 5', 'ok|<empty>');
        Observer.Expect('markedonly nomarks false', 'ok|<empty>');
        Observer.Expect('markedonly nomarks true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Codeunitm1_Rec_P1()
    begin
        Clear(Observer);
        RunRec(ClientType::Web, ObjectType::Codeunit, -1, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Codeunitm1_Rec_P2()
    begin
        Clear(Observer);
        RunRec(ClientType::Web, ObjectType::Codeunit, -1, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Codeunitm1_Rec_P3()
    begin
        Clear(Observer);
        RunRec(ClientType::Web, ObjectType::Codeunit, -1, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Query9150_Ref_P1()
    begin
        Clear(Observer);
        RunRef(ClientType::Web, ObjectType::Query, 9150, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Expect('opentemp 5', 'ok|<empty>');
        Observer.Expect('opentemp false', 'ok|<empty>');
        Observer.Expect('opentemp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Query9150_Ref_P2()
    begin
        Clear(Observer);
        RunRef(ClientType::Web, ObjectType::Query, 9150, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Query9150_Ref_P3()
    begin
        Clear(Observer);
        RunRef(ClientType::Web, ObjectType::Query, 9150, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Expect('markedonly nomarks 5', 'ok|<empty>');
        Observer.Expect('markedonly nomarks false', 'ok|<empty>');
        Observer.Expect('markedonly nomarks true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Query9150_Rec_P1()
    begin
        Clear(Observer);
        RunRec(ClientType::Web, ObjectType::Query, 9150, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Query9150_Rec_P2()
    begin
        Clear(Observer);
        RunRec(ClientType::Web, ObjectType::Query, 9150, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Query9150_Rec_P3()
    begin
        Clear(Observer);
        RunRec(ClientType::Web, ObjectType::Query, 9150, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Query0_Ref_P1()
    begin
        Clear(Observer);
        RunRef(ClientType::Web, ObjectType::Query, 0, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Expect('opentemp 5', 'ok|<empty>');
        Observer.Expect('opentemp false', 'ok|<empty>');
        Observer.Expect('opentemp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Query0_Ref_P2()
    begin
        Clear(Observer);
        RunRef(ClientType::Web, ObjectType::Query, 0, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Query0_Ref_P3()
    begin
        Clear(Observer);
        RunRef(ClientType::Web, ObjectType::Query, 0, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Expect('markedonly nomarks 5', 'ok|<empty>');
        Observer.Expect('markedonly nomarks false', 'ok|<empty>');
        Observer.Expect('markedonly nomarks true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Query0_Rec_P1()
    begin
        Clear(Observer);
        RunRec(ClientType::Web, ObjectType::Query, 0, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Query0_Rec_P2()
    begin
        Clear(Observer);
        RunRec(ClientType::Web, ObjectType::Query, 0, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Query0_Rec_P3()
    begin
        Clear(Observer);
        RunRec(ClientType::Web, ObjectType::Query, 0, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Querym1_Ref_P1()
    begin
        Clear(Observer);
        RunRef(ClientType::Web, ObjectType::Query, -1, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Expect('opentemp 5', 'ok|<empty>');
        Observer.Expect('opentemp false', 'ok|<empty>');
        Observer.Expect('opentemp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Querym1_Ref_P2()
    begin
        Clear(Observer);
        RunRef(ClientType::Web, ObjectType::Query, -1, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Querym1_Ref_P3()
    begin
        Clear(Observer);
        RunRef(ClientType::Web, ObjectType::Query, -1, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Expect('markedonly nomarks 5', 'ok|<empty>');
        Observer.Expect('markedonly nomarks false', 'ok|<empty>');
        Observer.Expect('markedonly nomarks true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Querym1_Rec_P1()
    begin
        Clear(Observer);
        RunRec(ClientType::Web, ObjectType::Query, -1, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Querym1_Rec_P2()
    begin
        Clear(Observer);
        RunRec(ClientType::Web, ObjectType::Query, -1, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_Querym1_Rec_P3()
    begin
        Clear(Observer);
        RunRec(ClientType::Web, ObjectType::Query, -1, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_XMLport1_Ref_P1()
    begin
        Clear(Observer);
        RunRef(ClientType::Web, ObjectType::XMLport, 1, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Expect('opentemp 5', 'ok|<empty>');
        Observer.Expect('opentemp false', 'ok|<empty>');
        Observer.Expect('opentemp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_XMLport1_Ref_P2()
    begin
        Clear(Observer);
        RunRef(ClientType::Web, ObjectType::XMLport, 1, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_XMLport1_Ref_P3()
    begin
        Clear(Observer);
        RunRef(ClientType::Web, ObjectType::XMLport, 1, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Expect('markedonly nomarks 5', 'ok|<empty>');
        Observer.Expect('markedonly nomarks false', 'ok|<empty>');
        Observer.Expect('markedonly nomarks true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_XMLport1_Rec_P1()
    begin
        Clear(Observer);
        RunRec(ClientType::Web, ObjectType::XMLport, 1, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_XMLport1_Rec_P2()
    begin
        Clear(Observer);
        RunRec(ClientType::Web, ObjectType::XMLport, 1, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_XMLport1_Rec_P3()
    begin
        Clear(Observer);
        RunRec(ClientType::Web, ObjectType::XMLport, 1, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_XMLport0_Ref_P1()
    begin
        Clear(Observer);
        RunRef(ClientType::Web, ObjectType::XMLport, 0, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Expect('opentemp 5', 'ok|<empty>');
        Observer.Expect('opentemp false', 'ok|<empty>');
        Observer.Expect('opentemp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_XMLport0_Ref_P2()
    begin
        Clear(Observer);
        RunRef(ClientType::Web, ObjectType::XMLport, 0, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_XMLport0_Ref_P3()
    begin
        Clear(Observer);
        RunRef(ClientType::Web, ObjectType::XMLport, 0, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Expect('markedonly nomarks 5', 'ok|<empty>');
        Observer.Expect('markedonly nomarks false', 'ok|<empty>');
        Observer.Expect('markedonly nomarks true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_XMLport0_Rec_P1()
    begin
        Clear(Observer);
        RunRec(ClientType::Web, ObjectType::XMLport, 0, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_XMLport0_Rec_P2()
    begin
        Clear(Observer);
        RunRec(ClientType::Web, ObjectType::XMLport, 0, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_XMLport0_Rec_P3()
    begin
        Clear(Observer);
        RunRec(ClientType::Web, ObjectType::XMLport, 0, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_XMLportm1_Ref_P1()
    begin
        Clear(Observer);
        RunRef(ClientType::Web, ObjectType::XMLport, -1, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Expect('opentemp 5', 'ok|<empty>');
        Observer.Expect('opentemp false', 'ok|<empty>');
        Observer.Expect('opentemp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_XMLportm1_Ref_P2()
    begin
        Clear(Observer);
        RunRef(ClientType::Web, ObjectType::XMLport, -1, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_XMLportm1_Ref_P3()
    begin
        Clear(Observer);
        RunRef(ClientType::Web, ObjectType::XMLport, -1, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Expect('markedonly nomarks 5', 'ok|<empty>');
        Observer.Expect('markedonly nomarks false', 'ok|<empty>');
        Observer.Expect('markedonly nomarks true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_XMLportm1_Rec_P1()
    begin
        Clear(Observer);
        RunRec(ClientType::Web, ObjectType::XMLport, -1, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_XMLportm1_Rec_P2()
    begin
        Clear(Observer);
        RunRec(ClientType::Web, ObjectType::XMLport, -1, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Web_XMLportm1_Rec_P3()
    begin
        Clear(Observer);
        RunRec(ClientType::Web, ObjectType::XMLport, -1, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Page21_Ref_P1()
    begin
        Clear(Observer);
        RunRef(ClientType::Windows, ObjectType::Page, 21, 1);
        Observer.Expect('stored 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('stored false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('stored true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('notstored 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f04AMQ%3d%3d');
        Observer.Expect('notstored false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f04AMQ%3d%3d');
        Observer.Expect('notstored true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('temp 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f1QAMQ%3d%3d');
        Observer.Expect('temp false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f1QAMQ%3d%3d');
        Observer.Expect('temp true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('opentemp 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f1QAMg%3d%3d');
        Observer.Expect('opentemp false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f1QAMg%3d%3d');
        Observer.Expect('opentemp true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Page21_Ref_P2()
    begin
        Clear(Observer);
        RunRef(ClientType::Windows, ObjectType::Page, 21, 2);
        Observer.Expect('filtpk 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('filtpk false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('filtpk true', 'ok|<base>My<sp>Company/runpage?page=21&$filter=%27No.%27<sp>IS<sp>%27A1%27');
        Observer.Expect('filtname 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('filtname false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('filtname true', 'ok|<base>My<sp>Company/runpage?page=21&$filter=%27Name%27<sp>IS<sp>%27x%27');
        Observer.Expect('marked 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('marked false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('marked true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Page21_Ref_P3()
    begin
        Clear(Observer);
        RunRef(ClientType::Windows, ObjectType::Page, 21, 3);
        Observer.Expect('markedonly 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('markedonly false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('markedonly true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('markedonly nomarks 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('markedonly nomarks false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('markedonly nomarks true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Page21_Rec_P1()
    begin
        Clear(Observer);
        RunRec(ClientType::Windows, ObjectType::Page, 21, 1);
        Observer.Expect('stored 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('stored false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('stored true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('notstored 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f04AMQ%3d%3d');
        Observer.Expect('notstored false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f04AMQ%3d%3d');
        Observer.Expect('notstored true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('temp 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f1QAMQ%3d%3d');
        Observer.Expect('temp false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f1QAMQ%3d%3d');
        Observer.Expect('temp true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Page21_Rec_P2()
    begin
        Clear(Observer);
        RunRec(ClientType::Windows, ObjectType::Page, 21, 2);
        Observer.Expect('filtpk 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('filtpk false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('filtpk true', 'ok|<base>My<sp>Company/runpage?page=21&$filter=%27No.%27<sp>IS<sp>%27A1%27');
        Observer.Expect('filtname 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('filtname false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('filtname true', 'ok|<base>My<sp>Company/runpage?page=21&$filter=%27Name%27<sp>IS<sp>%27x%27');
        Observer.Expect('marked 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('marked false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('marked true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Page21_Rec_P3()
    begin
        Clear(Observer);
        RunRec(ClientType::Windows, ObjectType::Page, 21, 3);
        Observer.Expect('markedonly 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('markedonly false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('markedonly true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Page0_Ref_P1()
    begin
        Clear(Observer);
        RunRef(ClientType::Windows, ObjectType::Page, 0, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Expect('opentemp 5', 'ok|<empty>');
        Observer.Expect('opentemp false', 'ok|<empty>');
        Observer.Expect('opentemp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Page0_Ref_P2()
    begin
        Clear(Observer);
        RunRef(ClientType::Windows, ObjectType::Page, 0, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Page0_Ref_P3()
    begin
        Clear(Observer);
        RunRef(ClientType::Windows, ObjectType::Page, 0, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Expect('markedonly nomarks 5', 'ok|<empty>');
        Observer.Expect('markedonly nomarks false', 'ok|<empty>');
        Observer.Expect('markedonly nomarks true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Page0_Rec_P1()
    begin
        Clear(Observer);
        RunRec(ClientType::Windows, ObjectType::Page, 0, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Page0_Rec_P2()
    begin
        Clear(Observer);
        RunRec(ClientType::Windows, ObjectType::Page, 0, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Page0_Rec_P3()
    begin
        Clear(Observer);
        RunRec(ClientType::Windows, ObjectType::Page, 0, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Pagem1_Ref_P1()
    begin
        Clear(Observer);
        RunRef(ClientType::Windows, ObjectType::Page, -1, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Expect('opentemp 5', 'ok|<empty>');
        Observer.Expect('opentemp false', 'ok|<empty>');
        Observer.Expect('opentemp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Pagem1_Ref_P2()
    begin
        Clear(Observer);
        RunRef(ClientType::Windows, ObjectType::Page, -1, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Pagem1_Ref_P3()
    begin
        Clear(Observer);
        RunRef(ClientType::Windows, ObjectType::Page, -1, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Expect('markedonly nomarks 5', 'ok|<empty>');
        Observer.Expect('markedonly nomarks false', 'ok|<empty>');
        Observer.Expect('markedonly nomarks true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Pagem1_Rec_P1()
    begin
        Clear(Observer);
        RunRec(ClientType::Windows, ObjectType::Page, -1, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Pagem1_Rec_P2()
    begin
        Clear(Observer);
        RunRec(ClientType::Windows, ObjectType::Page, -1, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Pagem1_Rec_P3()
    begin
        Clear(Observer);
        RunRec(ClientType::Windows, ObjectType::Page, -1, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Report6_Ref_P1()
    begin
        Clear(Observer);
        RunRef(ClientType::Windows, ObjectType::Report, 6, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Expect('opentemp 5', 'ok|<empty>');
        Observer.Expect('opentemp false', 'ok|<empty>');
        Observer.Expect('opentemp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Report6_Ref_P2()
    begin
        Clear(Observer);
        RunRef(ClientType::Windows, ObjectType::Report, 6, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Report6_Ref_P3()
    begin
        Clear(Observer);
        RunRef(ClientType::Windows, ObjectType::Report, 6, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Expect('markedonly nomarks 5', 'ok|<empty>');
        Observer.Expect('markedonly nomarks false', 'ok|<empty>');
        Observer.Expect('markedonly nomarks true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Report6_Rec_P1()
    begin
        Clear(Observer);
        RunRec(ClientType::Windows, ObjectType::Report, 6, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Report6_Rec_P2()
    begin
        Clear(Observer);
        RunRec(ClientType::Windows, ObjectType::Report, 6, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Report6_Rec_P3()
    begin
        Clear(Observer);
        RunRec(ClientType::Windows, ObjectType::Report, 6, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Report0_Ref_P1()
    begin
        Clear(Observer);
        RunRef(ClientType::Windows, ObjectType::Report, 0, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Expect('opentemp 5', 'ok|<empty>');
        Observer.Expect('opentemp false', 'ok|<empty>');
        Observer.Expect('opentemp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Report0_Ref_P2()
    begin
        Clear(Observer);
        RunRef(ClientType::Windows, ObjectType::Report, 0, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Report0_Ref_P3()
    begin
        Clear(Observer);
        RunRef(ClientType::Windows, ObjectType::Report, 0, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Expect('markedonly nomarks 5', 'ok|<empty>');
        Observer.Expect('markedonly nomarks false', 'ok|<empty>');
        Observer.Expect('markedonly nomarks true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Report0_Rec_P1()
    begin
        Clear(Observer);
        RunRec(ClientType::Windows, ObjectType::Report, 0, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Report0_Rec_P2()
    begin
        Clear(Observer);
        RunRec(ClientType::Windows, ObjectType::Report, 0, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Report0_Rec_P3()
    begin
        Clear(Observer);
        RunRec(ClientType::Windows, ObjectType::Report, 0, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Reportm1_Ref_P1()
    begin
        Clear(Observer);
        RunRef(ClientType::Windows, ObjectType::Report, -1, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Expect('opentemp 5', 'ok|<empty>');
        Observer.Expect('opentemp false', 'ok|<empty>');
        Observer.Expect('opentemp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Reportm1_Ref_P2()
    begin
        Clear(Observer);
        RunRef(ClientType::Windows, ObjectType::Report, -1, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Reportm1_Ref_P3()
    begin
        Clear(Observer);
        RunRef(ClientType::Windows, ObjectType::Report, -1, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Expect('markedonly nomarks 5', 'ok|<empty>');
        Observer.Expect('markedonly nomarks false', 'ok|<empty>');
        Observer.Expect('markedonly nomarks true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Reportm1_Rec_P1()
    begin
        Clear(Observer);
        RunRec(ClientType::Windows, ObjectType::Report, -1, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Reportm1_Rec_P2()
    begin
        Clear(Observer);
        RunRec(ClientType::Windows, ObjectType::Report, -1, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Reportm1_Rec_P3()
    begin
        Clear(Observer);
        RunRec(ClientType::Windows, ObjectType::Report, -1, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Table18_Ref_P1()
    begin
        Clear(Observer);
        RunRef(ClientType::Windows, ObjectType::Table, 18, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Expect('opentemp 5', 'ok|<empty>');
        Observer.Expect('opentemp false', 'ok|<empty>');
        Observer.Expect('opentemp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Table18_Ref_P2()
    begin
        Clear(Observer);
        RunRef(ClientType::Windows, ObjectType::Table, 18, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Table18_Ref_P3()
    begin
        Clear(Observer);
        RunRef(ClientType::Windows, ObjectType::Table, 18, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Expect('markedonly nomarks 5', 'ok|<empty>');
        Observer.Expect('markedonly nomarks false', 'ok|<empty>');
        Observer.Expect('markedonly nomarks true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Table18_Rec_P1()
    begin
        Clear(Observer);
        RunRec(ClientType::Windows, ObjectType::Table, 18, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Table18_Rec_P2()
    begin
        Clear(Observer);
        RunRec(ClientType::Windows, ObjectType::Table, 18, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Table18_Rec_P3()
    begin
        Clear(Observer);
        RunRec(ClientType::Windows, ObjectType::Table, 18, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Table0_Ref_P1()
    begin
        Clear(Observer);
        RunRef(ClientType::Windows, ObjectType::Table, 0, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Expect('opentemp 5', 'ok|<empty>');
        Observer.Expect('opentemp false', 'ok|<empty>');
        Observer.Expect('opentemp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Table0_Ref_P2()
    begin
        Clear(Observer);
        RunRef(ClientType::Windows, ObjectType::Table, 0, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Table0_Ref_P3()
    begin
        Clear(Observer);
        RunRef(ClientType::Windows, ObjectType::Table, 0, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Expect('markedonly nomarks 5', 'ok|<empty>');
        Observer.Expect('markedonly nomarks false', 'ok|<empty>');
        Observer.Expect('markedonly nomarks true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Table0_Rec_P1()
    begin
        Clear(Observer);
        RunRec(ClientType::Windows, ObjectType::Table, 0, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Table0_Rec_P2()
    begin
        Clear(Observer);
        RunRec(ClientType::Windows, ObjectType::Table, 0, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Table0_Rec_P3()
    begin
        Clear(Observer);
        RunRec(ClientType::Windows, ObjectType::Table, 0, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Tablem1_Ref_P1()
    begin
        Clear(Observer);
        RunRef(ClientType::Windows, ObjectType::Table, -1, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Expect('opentemp 5', 'ok|<empty>');
        Observer.Expect('opentemp false', 'ok|<empty>');
        Observer.Expect('opentemp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Tablem1_Ref_P2()
    begin
        Clear(Observer);
        RunRef(ClientType::Windows, ObjectType::Table, -1, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Tablem1_Ref_P3()
    begin
        Clear(Observer);
        RunRef(ClientType::Windows, ObjectType::Table, -1, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Expect('markedonly nomarks 5', 'ok|<empty>');
        Observer.Expect('markedonly nomarks false', 'ok|<empty>');
        Observer.Expect('markedonly nomarks true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Tablem1_Rec_P1()
    begin
        Clear(Observer);
        RunRec(ClientType::Windows, ObjectType::Table, -1, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Tablem1_Rec_P2()
    begin
        Clear(Observer);
        RunRec(ClientType::Windows, ObjectType::Table, -1, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Tablem1_Rec_P3()
    begin
        Clear(Observer);
        RunRec(ClientType::Windows, ObjectType::Table, -1, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Codeunit80_Ref_P1()
    begin
        Clear(Observer);
        RunRef(ClientType::Windows, ObjectType::Codeunit, 80, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Expect('opentemp 5', 'ok|<empty>');
        Observer.Expect('opentemp false', 'ok|<empty>');
        Observer.Expect('opentemp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Codeunit80_Ref_P2()
    begin
        Clear(Observer);
        RunRef(ClientType::Windows, ObjectType::Codeunit, 80, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Codeunit80_Ref_P3()
    begin
        Clear(Observer);
        RunRef(ClientType::Windows, ObjectType::Codeunit, 80, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Expect('markedonly nomarks 5', 'ok|<empty>');
        Observer.Expect('markedonly nomarks false', 'ok|<empty>');
        Observer.Expect('markedonly nomarks true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Codeunit80_Rec_P1()
    begin
        Clear(Observer);
        RunRec(ClientType::Windows, ObjectType::Codeunit, 80, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Codeunit80_Rec_P2()
    begin
        Clear(Observer);
        RunRec(ClientType::Windows, ObjectType::Codeunit, 80, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Codeunit80_Rec_P3()
    begin
        Clear(Observer);
        RunRec(ClientType::Windows, ObjectType::Codeunit, 80, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Codeunit0_Ref_P1()
    begin
        Clear(Observer);
        RunRef(ClientType::Windows, ObjectType::Codeunit, 0, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Expect('opentemp 5', 'ok|<empty>');
        Observer.Expect('opentemp false', 'ok|<empty>');
        Observer.Expect('opentemp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Codeunit0_Ref_P2()
    begin
        Clear(Observer);
        RunRef(ClientType::Windows, ObjectType::Codeunit, 0, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Codeunit0_Ref_P3()
    begin
        Clear(Observer);
        RunRef(ClientType::Windows, ObjectType::Codeunit, 0, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Expect('markedonly nomarks 5', 'ok|<empty>');
        Observer.Expect('markedonly nomarks false', 'ok|<empty>');
        Observer.Expect('markedonly nomarks true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Codeunit0_Rec_P1()
    begin
        Clear(Observer);
        RunRec(ClientType::Windows, ObjectType::Codeunit, 0, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Codeunit0_Rec_P2()
    begin
        Clear(Observer);
        RunRec(ClientType::Windows, ObjectType::Codeunit, 0, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Codeunit0_Rec_P3()
    begin
        Clear(Observer);
        RunRec(ClientType::Windows, ObjectType::Codeunit, 0, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Codeunitm1_Ref_P1()
    begin
        Clear(Observer);
        RunRef(ClientType::Windows, ObjectType::Codeunit, -1, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Expect('opentemp 5', 'ok|<empty>');
        Observer.Expect('opentemp false', 'ok|<empty>');
        Observer.Expect('opentemp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Codeunitm1_Ref_P2()
    begin
        Clear(Observer);
        RunRef(ClientType::Windows, ObjectType::Codeunit, -1, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Codeunitm1_Ref_P3()
    begin
        Clear(Observer);
        RunRef(ClientType::Windows, ObjectType::Codeunit, -1, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Expect('markedonly nomarks 5', 'ok|<empty>');
        Observer.Expect('markedonly nomarks false', 'ok|<empty>');
        Observer.Expect('markedonly nomarks true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Codeunitm1_Rec_P1()
    begin
        Clear(Observer);
        RunRec(ClientType::Windows, ObjectType::Codeunit, -1, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Codeunitm1_Rec_P2()
    begin
        Clear(Observer);
        RunRec(ClientType::Windows, ObjectType::Codeunit, -1, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Codeunitm1_Rec_P3()
    begin
        Clear(Observer);
        RunRec(ClientType::Windows, ObjectType::Codeunit, -1, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Query9150_Ref_P1()
    begin
        Clear(Observer);
        RunRef(ClientType::Windows, ObjectType::Query, 9150, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Expect('opentemp 5', 'ok|<empty>');
        Observer.Expect('opentemp false', 'ok|<empty>');
        Observer.Expect('opentemp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Query9150_Ref_P2()
    begin
        Clear(Observer);
        RunRef(ClientType::Windows, ObjectType::Query, 9150, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Query9150_Ref_P3()
    begin
        Clear(Observer);
        RunRef(ClientType::Windows, ObjectType::Query, 9150, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Expect('markedonly nomarks 5', 'ok|<empty>');
        Observer.Expect('markedonly nomarks false', 'ok|<empty>');
        Observer.Expect('markedonly nomarks true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Query9150_Rec_P1()
    begin
        Clear(Observer);
        RunRec(ClientType::Windows, ObjectType::Query, 9150, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Query9150_Rec_P2()
    begin
        Clear(Observer);
        RunRec(ClientType::Windows, ObjectType::Query, 9150, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Query9150_Rec_P3()
    begin
        Clear(Observer);
        RunRec(ClientType::Windows, ObjectType::Query, 9150, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Query0_Ref_P1()
    begin
        Clear(Observer);
        RunRef(ClientType::Windows, ObjectType::Query, 0, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Expect('opentemp 5', 'ok|<empty>');
        Observer.Expect('opentemp false', 'ok|<empty>');
        Observer.Expect('opentemp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Query0_Ref_P2()
    begin
        Clear(Observer);
        RunRef(ClientType::Windows, ObjectType::Query, 0, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Query0_Ref_P3()
    begin
        Clear(Observer);
        RunRef(ClientType::Windows, ObjectType::Query, 0, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Expect('markedonly nomarks 5', 'ok|<empty>');
        Observer.Expect('markedonly nomarks false', 'ok|<empty>');
        Observer.Expect('markedonly nomarks true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Query0_Rec_P1()
    begin
        Clear(Observer);
        RunRec(ClientType::Windows, ObjectType::Query, 0, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Query0_Rec_P2()
    begin
        Clear(Observer);
        RunRec(ClientType::Windows, ObjectType::Query, 0, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Query0_Rec_P3()
    begin
        Clear(Observer);
        RunRec(ClientType::Windows, ObjectType::Query, 0, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Querym1_Ref_P1()
    begin
        Clear(Observer);
        RunRef(ClientType::Windows, ObjectType::Query, -1, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Expect('opentemp 5', 'ok|<empty>');
        Observer.Expect('opentemp false', 'ok|<empty>');
        Observer.Expect('opentemp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Querym1_Ref_P2()
    begin
        Clear(Observer);
        RunRef(ClientType::Windows, ObjectType::Query, -1, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Querym1_Ref_P3()
    begin
        Clear(Observer);
        RunRef(ClientType::Windows, ObjectType::Query, -1, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Expect('markedonly nomarks 5', 'ok|<empty>');
        Observer.Expect('markedonly nomarks false', 'ok|<empty>');
        Observer.Expect('markedonly nomarks true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Querym1_Rec_P1()
    begin
        Clear(Observer);
        RunRec(ClientType::Windows, ObjectType::Query, -1, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Querym1_Rec_P2()
    begin
        Clear(Observer);
        RunRec(ClientType::Windows, ObjectType::Query, -1, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_Querym1_Rec_P3()
    begin
        Clear(Observer);
        RunRec(ClientType::Windows, ObjectType::Query, -1, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_XMLport1_Ref_P1()
    begin
        Clear(Observer);
        RunRef(ClientType::Windows, ObjectType::XMLport, 1, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Expect('opentemp 5', 'ok|<empty>');
        Observer.Expect('opentemp false', 'ok|<empty>');
        Observer.Expect('opentemp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_XMLport1_Ref_P2()
    begin
        Clear(Observer);
        RunRef(ClientType::Windows, ObjectType::XMLport, 1, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_XMLport1_Ref_P3()
    begin
        Clear(Observer);
        RunRef(ClientType::Windows, ObjectType::XMLport, 1, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Expect('markedonly nomarks 5', 'ok|<empty>');
        Observer.Expect('markedonly nomarks false', 'ok|<empty>');
        Observer.Expect('markedonly nomarks true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_XMLport1_Rec_P1()
    begin
        Clear(Observer);
        RunRec(ClientType::Windows, ObjectType::XMLport, 1, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_XMLport1_Rec_P2()
    begin
        Clear(Observer);
        RunRec(ClientType::Windows, ObjectType::XMLport, 1, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_XMLport1_Rec_P3()
    begin
        Clear(Observer);
        RunRec(ClientType::Windows, ObjectType::XMLport, 1, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_XMLport0_Ref_P1()
    begin
        Clear(Observer);
        RunRef(ClientType::Windows, ObjectType::XMLport, 0, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Expect('opentemp 5', 'ok|<empty>');
        Observer.Expect('opentemp false', 'ok|<empty>');
        Observer.Expect('opentemp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_XMLport0_Ref_P2()
    begin
        Clear(Observer);
        RunRef(ClientType::Windows, ObjectType::XMLport, 0, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_XMLport0_Ref_P3()
    begin
        Clear(Observer);
        RunRef(ClientType::Windows, ObjectType::XMLport, 0, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Expect('markedonly nomarks 5', 'ok|<empty>');
        Observer.Expect('markedonly nomarks false', 'ok|<empty>');
        Observer.Expect('markedonly nomarks true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_XMLport0_Rec_P1()
    begin
        Clear(Observer);
        RunRec(ClientType::Windows, ObjectType::XMLport, 0, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_XMLport0_Rec_P2()
    begin
        Clear(Observer);
        RunRec(ClientType::Windows, ObjectType::XMLport, 0, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_XMLport0_Rec_P3()
    begin
        Clear(Observer);
        RunRec(ClientType::Windows, ObjectType::XMLport, 0, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_XMLportm1_Ref_P1()
    begin
        Clear(Observer);
        RunRef(ClientType::Windows, ObjectType::XMLport, -1, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Expect('opentemp 5', 'ok|<empty>');
        Observer.Expect('opentemp false', 'ok|<empty>');
        Observer.Expect('opentemp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_XMLportm1_Ref_P2()
    begin
        Clear(Observer);
        RunRef(ClientType::Windows, ObjectType::XMLport, -1, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_XMLportm1_Ref_P3()
    begin
        Clear(Observer);
        RunRef(ClientType::Windows, ObjectType::XMLport, -1, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Expect('markedonly nomarks 5', 'ok|<empty>');
        Observer.Expect('markedonly nomarks false', 'ok|<empty>');
        Observer.Expect('markedonly nomarks true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_XMLportm1_Rec_P1()
    begin
        Clear(Observer);
        RunRec(ClientType::Windows, ObjectType::XMLport, -1, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_XMLportm1_Rec_P2()
    begin
        Clear(Observer);
        RunRec(ClientType::Windows, ObjectType::XMLport, -1, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_XMLportm1_Rec_P3()
    begin
        Clear(Observer);
        RunRec(ClientType::Windows, ObjectType::XMLport, -1, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Page21_Ref_P1()
    begin
        Clear(Observer);
        RunRef(ClientType::Default, ObjectType::Page, 21, 1);
        Observer.Expect('stored 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('stored false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('stored true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('notstored 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f04AMQ%3d%3d');
        Observer.Expect('notstored false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f04AMQ%3d%3d');
        Observer.Expect('notstored true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('temp 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f1QAMQ%3d%3d');
        Observer.Expect('temp false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f1QAMQ%3d%3d');
        Observer.Expect('temp true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('opentemp 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f1QAMg%3d%3d');
        Observer.Expect('opentemp false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f1QAMg%3d%3d');
        Observer.Expect('opentemp true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Page21_Ref_P2()
    begin
        Clear(Observer);
        RunRef(ClientType::Default, ObjectType::Page, 21, 2);
        Observer.Expect('filtpk 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('filtpk false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('filtpk true', 'ok|<base>My<sp>Company/runpage?page=21&$filter=%27No.%27<sp>IS<sp>%27A1%27');
        Observer.Expect('filtname 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('filtname false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('filtname true', 'ok|<base>My<sp>Company/runpage?page=21&$filter=%27Name%27<sp>IS<sp>%27x%27');
        Observer.Expect('marked 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('marked false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('marked true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Page21_Ref_P3()
    begin
        Clear(Observer);
        RunRef(ClientType::Default, ObjectType::Page, 21, 3);
        Observer.Expect('markedonly 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('markedonly false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('markedonly true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('markedonly nomarks 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('markedonly nomarks false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('markedonly nomarks true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Page21_Rec_P1()
    begin
        Clear(Observer);
        RunRec(ClientType::Default, ObjectType::Page, 21, 1);
        Observer.Expect('stored 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('stored false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('stored true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('notstored 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f04AMQ%3d%3d');
        Observer.Expect('notstored false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f04AMQ%3d%3d');
        Observer.Expect('notstored true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('temp 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f1QAMQ%3d%3d');
        Observer.Expect('temp false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f1QAMQ%3d%3d');
        Observer.Expect('temp true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Page21_Rec_P2()
    begin
        Clear(Observer);
        RunRec(ClientType::Default, ObjectType::Page, 21, 2);
        Observer.Expect('filtpk 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('filtpk false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('filtpk true', 'ok|<base>My<sp>Company/runpage?page=21&$filter=%27No.%27<sp>IS<sp>%27A1%27');
        Observer.Expect('filtname 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('filtname false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('filtname true', 'ok|<base>My<sp>Company/runpage?page=21&$filter=%27Name%27<sp>IS<sp>%27x%27');
        Observer.Expect('marked 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('marked false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('marked true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Page21_Rec_P3()
    begin
        Clear(Observer);
        RunRec(ClientType::Default, ObjectType::Page, 21, 3);
        Observer.Expect('markedonly 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('markedonly false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3buEYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('markedonly true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Page0_Ref_P1()
    begin
        Clear(Observer);
        RunRef(ClientType::Default, ObjectType::Page, 0, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Expect('opentemp 5', 'ok|<empty>');
        Observer.Expect('opentemp false', 'ok|<empty>');
        Observer.Expect('opentemp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Page0_Ref_P2()
    begin
        Clear(Observer);
        RunRef(ClientType::Default, ObjectType::Page, 0, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Page0_Ref_P3()
    begin
        Clear(Observer);
        RunRef(ClientType::Default, ObjectType::Page, 0, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Expect('markedonly nomarks 5', 'ok|<empty>');
        Observer.Expect('markedonly nomarks false', 'ok|<empty>');
        Observer.Expect('markedonly nomarks true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Page0_Rec_P1()
    begin
        Clear(Observer);
        RunRec(ClientType::Default, ObjectType::Page, 0, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Page0_Rec_P2()
    begin
        Clear(Observer);
        RunRec(ClientType::Default, ObjectType::Page, 0, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Page0_Rec_P3()
    begin
        Clear(Observer);
        RunRec(ClientType::Default, ObjectType::Page, 0, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Pagem1_Ref_P1()
    begin
        Clear(Observer);
        RunRef(ClientType::Default, ObjectType::Page, -1, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Expect('opentemp 5', 'ok|<empty>');
        Observer.Expect('opentemp false', 'ok|<empty>');
        Observer.Expect('opentemp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Pagem1_Ref_P2()
    begin
        Clear(Observer);
        RunRef(ClientType::Default, ObjectType::Page, -1, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Pagem1_Ref_P3()
    begin
        Clear(Observer);
        RunRef(ClientType::Default, ObjectType::Page, -1, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Expect('markedonly nomarks 5', 'ok|<empty>');
        Observer.Expect('markedonly nomarks false', 'ok|<empty>');
        Observer.Expect('markedonly nomarks true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Pagem1_Rec_P1()
    begin
        Clear(Observer);
        RunRec(ClientType::Default, ObjectType::Page, -1, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Pagem1_Rec_P2()
    begin
        Clear(Observer);
        RunRec(ClientType::Default, ObjectType::Page, -1, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Pagem1_Rec_P3()
    begin
        Clear(Observer);
        RunRec(ClientType::Default, ObjectType::Page, -1, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Report6_Ref_P1()
    begin
        Clear(Observer);
        RunRef(ClientType::Default, ObjectType::Report, 6, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Expect('opentemp 5', 'ok|<empty>');
        Observer.Expect('opentemp false', 'ok|<empty>');
        Observer.Expect('opentemp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Report6_Ref_P2()
    begin
        Clear(Observer);
        RunRef(ClientType::Default, ObjectType::Report, 6, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Report6_Ref_P3()
    begin
        Clear(Observer);
        RunRef(ClientType::Default, ObjectType::Report, 6, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Expect('markedonly nomarks 5', 'ok|<empty>');
        Observer.Expect('markedonly nomarks false', 'ok|<empty>');
        Observer.Expect('markedonly nomarks true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Report6_Rec_P1()
    begin
        Clear(Observer);
        RunRec(ClientType::Default, ObjectType::Report, 6, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Report6_Rec_P2()
    begin
        Clear(Observer);
        RunRec(ClientType::Default, ObjectType::Report, 6, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Report6_Rec_P3()
    begin
        Clear(Observer);
        RunRec(ClientType::Default, ObjectType::Report, 6, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Report0_Ref_P1()
    begin
        Clear(Observer);
        RunRef(ClientType::Default, ObjectType::Report, 0, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Expect('opentemp 5', 'ok|<empty>');
        Observer.Expect('opentemp false', 'ok|<empty>');
        Observer.Expect('opentemp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Report0_Ref_P2()
    begin
        Clear(Observer);
        RunRef(ClientType::Default, ObjectType::Report, 0, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Report0_Ref_P3()
    begin
        Clear(Observer);
        RunRef(ClientType::Default, ObjectType::Report, 0, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Expect('markedonly nomarks 5', 'ok|<empty>');
        Observer.Expect('markedonly nomarks false', 'ok|<empty>');
        Observer.Expect('markedonly nomarks true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Report0_Rec_P1()
    begin
        Clear(Observer);
        RunRec(ClientType::Default, ObjectType::Report, 0, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Report0_Rec_P2()
    begin
        Clear(Observer);
        RunRec(ClientType::Default, ObjectType::Report, 0, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Report0_Rec_P3()
    begin
        Clear(Observer);
        RunRec(ClientType::Default, ObjectType::Report, 0, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Reportm1_Ref_P1()
    begin
        Clear(Observer);
        RunRef(ClientType::Default, ObjectType::Report, -1, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Expect('opentemp 5', 'ok|<empty>');
        Observer.Expect('opentemp false', 'ok|<empty>');
        Observer.Expect('opentemp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Reportm1_Ref_P2()
    begin
        Clear(Observer);
        RunRef(ClientType::Default, ObjectType::Report, -1, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Reportm1_Ref_P3()
    begin
        Clear(Observer);
        RunRef(ClientType::Default, ObjectType::Report, -1, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Expect('markedonly nomarks 5', 'ok|<empty>');
        Observer.Expect('markedonly nomarks false', 'ok|<empty>');
        Observer.Expect('markedonly nomarks true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Reportm1_Rec_P1()
    begin
        Clear(Observer);
        RunRec(ClientType::Default, ObjectType::Report, -1, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Reportm1_Rec_P2()
    begin
        Clear(Observer);
        RunRec(ClientType::Default, ObjectType::Report, -1, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Reportm1_Rec_P3()
    begin
        Clear(Observer);
        RunRec(ClientType::Default, ObjectType::Report, -1, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Table18_Ref_P1()
    begin
        Clear(Observer);
        RunRef(ClientType::Default, ObjectType::Table, 18, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Expect('opentemp 5', 'ok|<empty>');
        Observer.Expect('opentemp false', 'ok|<empty>');
        Observer.Expect('opentemp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Table18_Ref_P2()
    begin
        Clear(Observer);
        RunRef(ClientType::Default, ObjectType::Table, 18, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Table18_Ref_P3()
    begin
        Clear(Observer);
        RunRef(ClientType::Default, ObjectType::Table, 18, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Expect('markedonly nomarks 5', 'ok|<empty>');
        Observer.Expect('markedonly nomarks false', 'ok|<empty>');
        Observer.Expect('markedonly nomarks true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Table18_Rec_P1()
    begin
        Clear(Observer);
        RunRec(ClientType::Default, ObjectType::Table, 18, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Table18_Rec_P2()
    begin
        Clear(Observer);
        RunRec(ClientType::Default, ObjectType::Table, 18, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Table18_Rec_P3()
    begin
        Clear(Observer);
        RunRec(ClientType::Default, ObjectType::Table, 18, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Table0_Ref_P1()
    begin
        Clear(Observer);
        RunRef(ClientType::Default, ObjectType::Table, 0, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Expect('opentemp 5', 'ok|<empty>');
        Observer.Expect('opentemp false', 'ok|<empty>');
        Observer.Expect('opentemp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Table0_Ref_P2()
    begin
        Clear(Observer);
        RunRef(ClientType::Default, ObjectType::Table, 0, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Table0_Ref_P3()
    begin
        Clear(Observer);
        RunRef(ClientType::Default, ObjectType::Table, 0, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Expect('markedonly nomarks 5', 'ok|<empty>');
        Observer.Expect('markedonly nomarks false', 'ok|<empty>');
        Observer.Expect('markedonly nomarks true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Table0_Rec_P1()
    begin
        Clear(Observer);
        RunRec(ClientType::Default, ObjectType::Table, 0, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Table0_Rec_P2()
    begin
        Clear(Observer);
        RunRec(ClientType::Default, ObjectType::Table, 0, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Table0_Rec_P3()
    begin
        Clear(Observer);
        RunRec(ClientType::Default, ObjectType::Table, 0, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Tablem1_Ref_P1()
    begin
        Clear(Observer);
        RunRef(ClientType::Default, ObjectType::Table, -1, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Expect('opentemp 5', 'ok|<empty>');
        Observer.Expect('opentemp false', 'ok|<empty>');
        Observer.Expect('opentemp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Tablem1_Ref_P2()
    begin
        Clear(Observer);
        RunRef(ClientType::Default, ObjectType::Table, -1, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Tablem1_Ref_P3()
    begin
        Clear(Observer);
        RunRef(ClientType::Default, ObjectType::Table, -1, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Expect('markedonly nomarks 5', 'ok|<empty>');
        Observer.Expect('markedonly nomarks false', 'ok|<empty>');
        Observer.Expect('markedonly nomarks true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Tablem1_Rec_P1()
    begin
        Clear(Observer);
        RunRec(ClientType::Default, ObjectType::Table, -1, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Tablem1_Rec_P2()
    begin
        Clear(Observer);
        RunRec(ClientType::Default, ObjectType::Table, -1, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Tablem1_Rec_P3()
    begin
        Clear(Observer);
        RunRec(ClientType::Default, ObjectType::Table, -1, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Codeunit80_Ref_P1()
    begin
        Clear(Observer);
        RunRef(ClientType::Default, ObjectType::Codeunit, 80, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Expect('opentemp 5', 'ok|<empty>');
        Observer.Expect('opentemp false', 'ok|<empty>');
        Observer.Expect('opentemp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Codeunit80_Ref_P2()
    begin
        Clear(Observer);
        RunRef(ClientType::Default, ObjectType::Codeunit, 80, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Codeunit80_Ref_P3()
    begin
        Clear(Observer);
        RunRef(ClientType::Default, ObjectType::Codeunit, 80, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Expect('markedonly nomarks 5', 'ok|<empty>');
        Observer.Expect('markedonly nomarks false', 'ok|<empty>');
        Observer.Expect('markedonly nomarks true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Codeunit80_Rec_P1()
    begin
        Clear(Observer);
        RunRec(ClientType::Default, ObjectType::Codeunit, 80, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Codeunit80_Rec_P2()
    begin
        Clear(Observer);
        RunRec(ClientType::Default, ObjectType::Codeunit, 80, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Codeunit80_Rec_P3()
    begin
        Clear(Observer);
        RunRec(ClientType::Default, ObjectType::Codeunit, 80, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Codeunit0_Ref_P1()
    begin
        Clear(Observer);
        RunRef(ClientType::Default, ObjectType::Codeunit, 0, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Expect('opentemp 5', 'ok|<empty>');
        Observer.Expect('opentemp false', 'ok|<empty>');
        Observer.Expect('opentemp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Codeunit0_Ref_P2()
    begin
        Clear(Observer);
        RunRef(ClientType::Default, ObjectType::Codeunit, 0, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Codeunit0_Ref_P3()
    begin
        Clear(Observer);
        RunRef(ClientType::Default, ObjectType::Codeunit, 0, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Expect('markedonly nomarks 5', 'ok|<empty>');
        Observer.Expect('markedonly nomarks false', 'ok|<empty>');
        Observer.Expect('markedonly nomarks true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Codeunit0_Rec_P1()
    begin
        Clear(Observer);
        RunRec(ClientType::Default, ObjectType::Codeunit, 0, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Codeunit0_Rec_P2()
    begin
        Clear(Observer);
        RunRec(ClientType::Default, ObjectType::Codeunit, 0, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Codeunit0_Rec_P3()
    begin
        Clear(Observer);
        RunRec(ClientType::Default, ObjectType::Codeunit, 0, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Codeunitm1_Ref_P1()
    begin
        Clear(Observer);
        RunRef(ClientType::Default, ObjectType::Codeunit, -1, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Expect('opentemp 5', 'ok|<empty>');
        Observer.Expect('opentemp false', 'ok|<empty>');
        Observer.Expect('opentemp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Codeunitm1_Ref_P2()
    begin
        Clear(Observer);
        RunRef(ClientType::Default, ObjectType::Codeunit, -1, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Codeunitm1_Ref_P3()
    begin
        Clear(Observer);
        RunRef(ClientType::Default, ObjectType::Codeunit, -1, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Expect('markedonly nomarks 5', 'ok|<empty>');
        Observer.Expect('markedonly nomarks false', 'ok|<empty>');
        Observer.Expect('markedonly nomarks true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Codeunitm1_Rec_P1()
    begin
        Clear(Observer);
        RunRec(ClientType::Default, ObjectType::Codeunit, -1, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Codeunitm1_Rec_P2()
    begin
        Clear(Observer);
        RunRec(ClientType::Default, ObjectType::Codeunit, -1, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Codeunitm1_Rec_P3()
    begin
        Clear(Observer);
        RunRec(ClientType::Default, ObjectType::Codeunit, -1, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Query9150_Ref_P1()
    begin
        Clear(Observer);
        RunRef(ClientType::Default, ObjectType::Query, 9150, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Expect('opentemp 5', 'ok|<empty>');
        Observer.Expect('opentemp false', 'ok|<empty>');
        Observer.Expect('opentemp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Query9150_Ref_P2()
    begin
        Clear(Observer);
        RunRef(ClientType::Default, ObjectType::Query, 9150, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Query9150_Ref_P3()
    begin
        Clear(Observer);
        RunRef(ClientType::Default, ObjectType::Query, 9150, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Expect('markedonly nomarks 5', 'ok|<empty>');
        Observer.Expect('markedonly nomarks false', 'ok|<empty>');
        Observer.Expect('markedonly nomarks true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Query9150_Rec_P1()
    begin
        Clear(Observer);
        RunRec(ClientType::Default, ObjectType::Query, 9150, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Query9150_Rec_P2()
    begin
        Clear(Observer);
        RunRec(ClientType::Default, ObjectType::Query, 9150, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Query9150_Rec_P3()
    begin
        Clear(Observer);
        RunRec(ClientType::Default, ObjectType::Query, 9150, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Query0_Ref_P1()
    begin
        Clear(Observer);
        RunRef(ClientType::Default, ObjectType::Query, 0, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Expect('opentemp 5', 'ok|<empty>');
        Observer.Expect('opentemp false', 'ok|<empty>');
        Observer.Expect('opentemp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Query0_Ref_P2()
    begin
        Clear(Observer);
        RunRef(ClientType::Default, ObjectType::Query, 0, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Query0_Ref_P3()
    begin
        Clear(Observer);
        RunRef(ClientType::Default, ObjectType::Query, 0, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Expect('markedonly nomarks 5', 'ok|<empty>');
        Observer.Expect('markedonly nomarks false', 'ok|<empty>');
        Observer.Expect('markedonly nomarks true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Query0_Rec_P1()
    begin
        Clear(Observer);
        RunRec(ClientType::Default, ObjectType::Query, 0, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Query0_Rec_P2()
    begin
        Clear(Observer);
        RunRec(ClientType::Default, ObjectType::Query, 0, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Query0_Rec_P3()
    begin
        Clear(Observer);
        RunRec(ClientType::Default, ObjectType::Query, 0, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Querym1_Ref_P1()
    begin
        Clear(Observer);
        RunRef(ClientType::Default, ObjectType::Query, -1, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Expect('opentemp 5', 'ok|<empty>');
        Observer.Expect('opentemp false', 'ok|<empty>');
        Observer.Expect('opentemp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Querym1_Ref_P2()
    begin
        Clear(Observer);
        RunRef(ClientType::Default, ObjectType::Query, -1, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Querym1_Ref_P3()
    begin
        Clear(Observer);
        RunRef(ClientType::Default, ObjectType::Query, -1, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Expect('markedonly nomarks 5', 'ok|<empty>');
        Observer.Expect('markedonly nomarks false', 'ok|<empty>');
        Observer.Expect('markedonly nomarks true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Querym1_Rec_P1()
    begin
        Clear(Observer);
        RunRec(ClientType::Default, ObjectType::Query, -1, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Querym1_Rec_P2()
    begin
        Clear(Observer);
        RunRec(ClientType::Default, ObjectType::Query, -1, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_Querym1_Rec_P3()
    begin
        Clear(Observer);
        RunRec(ClientType::Default, ObjectType::Query, -1, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_XMLport1_Ref_P1()
    begin
        Clear(Observer);
        RunRef(ClientType::Default, ObjectType::XMLport, 1, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Expect('opentemp 5', 'ok|<empty>');
        Observer.Expect('opentemp false', 'ok|<empty>');
        Observer.Expect('opentemp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_XMLport1_Ref_P2()
    begin
        Clear(Observer);
        RunRef(ClientType::Default, ObjectType::XMLport, 1, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_XMLport1_Ref_P3()
    begin
        Clear(Observer);
        RunRef(ClientType::Default, ObjectType::XMLport, 1, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Expect('markedonly nomarks 5', 'ok|<empty>');
        Observer.Expect('markedonly nomarks false', 'ok|<empty>');
        Observer.Expect('markedonly nomarks true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_XMLport1_Rec_P1()
    begin
        Clear(Observer);
        RunRec(ClientType::Default, ObjectType::XMLport, 1, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_XMLport1_Rec_P2()
    begin
        Clear(Observer);
        RunRec(ClientType::Default, ObjectType::XMLport, 1, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_XMLport1_Rec_P3()
    begin
        Clear(Observer);
        RunRec(ClientType::Default, ObjectType::XMLport, 1, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_XMLport0_Ref_P1()
    begin
        Clear(Observer);
        RunRef(ClientType::Default, ObjectType::XMLport, 0, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Expect('opentemp 5', 'ok|<empty>');
        Observer.Expect('opentemp false', 'ok|<empty>');
        Observer.Expect('opentemp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_XMLport0_Ref_P2()
    begin
        Clear(Observer);
        RunRef(ClientType::Default, ObjectType::XMLport, 0, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_XMLport0_Ref_P3()
    begin
        Clear(Observer);
        RunRef(ClientType::Default, ObjectType::XMLport, 0, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Expect('markedonly nomarks 5', 'ok|<empty>');
        Observer.Expect('markedonly nomarks false', 'ok|<empty>');
        Observer.Expect('markedonly nomarks true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_XMLport0_Rec_P1()
    begin
        Clear(Observer);
        RunRec(ClientType::Default, ObjectType::XMLport, 0, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_XMLport0_Rec_P2()
    begin
        Clear(Observer);
        RunRec(ClientType::Default, ObjectType::XMLport, 0, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_XMLport0_Rec_P3()
    begin
        Clear(Observer);
        RunRec(ClientType::Default, ObjectType::XMLport, 0, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_XMLportm1_Ref_P1()
    begin
        Clear(Observer);
        RunRef(ClientType::Default, ObjectType::XMLport, -1, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Expect('opentemp 5', 'ok|<empty>');
        Observer.Expect('opentemp false', 'ok|<empty>');
        Observer.Expect('opentemp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_XMLportm1_Ref_P2()
    begin
        Clear(Observer);
        RunRef(ClientType::Default, ObjectType::XMLport, -1, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_XMLportm1_Ref_P3()
    begin
        Clear(Observer);
        RunRef(ClientType::Default, ObjectType::XMLport, -1, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Expect('markedonly nomarks 5', 'ok|<empty>');
        Observer.Expect('markedonly nomarks false', 'ok|<empty>');
        Observer.Expect('markedonly nomarks true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_XMLportm1_Rec_P1()
    begin
        Clear(Observer);
        RunRec(ClientType::Default, ObjectType::XMLport, -1, 1);
        Observer.Expect('stored 5', 'ok|<empty>');
        Observer.Expect('stored false', 'ok|<empty>');
        Observer.Expect('stored true', 'ok|<empty>');
        Observer.Expect('notstored 5', 'ok|<empty>');
        Observer.Expect('notstored false', 'ok|<empty>');
        Observer.Expect('notstored true', 'ok|<empty>');
        Observer.Expect('temp 5', 'ok|<empty>');
        Observer.Expect('temp false', 'ok|<empty>');
        Observer.Expect('temp true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_XMLportm1_Rec_P2()
    begin
        Clear(Observer);
        RunRec(ClientType::Default, ObjectType::XMLport, -1, 2);
        Observer.Expect('filtpk 5', 'ok|<empty>');
        Observer.Expect('filtpk false', 'ok|<empty>');
        Observer.Expect('filtpk true', 'ok|<empty>');
        Observer.Expect('filtname 5', 'ok|<empty>');
        Observer.Expect('filtname false', 'ok|<empty>');
        Observer.Expect('filtname true', 'ok|<empty>');
        Observer.Expect('marked 5', 'ok|<empty>');
        Observer.Expect('marked false', 'ok|<empty>');
        Observer.Expect('marked true', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Default_XMLportm1_Rec_P3()
    begin
        Clear(Observer);
        RunRec(ClientType::Default, ObjectType::XMLport, -1, 3);
        Observer.Expect('markedonly 5', 'ok|<empty>');
        Observer.Expect('markedonly false', 'ok|<empty>');
        Observer.Expect('markedonly true', 'ok|<empty>');
        Observer.Verify();
    end;

}
