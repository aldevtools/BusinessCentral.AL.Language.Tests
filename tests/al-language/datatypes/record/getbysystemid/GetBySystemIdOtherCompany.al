// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-getbysystemid-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-getbysystemid-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-changecompany-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own table 64395
// local object: the cells need a table that nothing else writes, with rows in two companies
// Probe (AL Runner issue 10911): GetBySystemId of a Record after ChangeCompany, and of a RecordRef opened with a company name or after
//   RecordRef.ChangeCompany, reads the rows of which company. The other company is the first row of Company that is not CompanyName(), as in
//   StaleModifyLockOtherCompany.al. Rows get a SystemId of the test's choice through Insert(false, true).
//
// Cells. "own" is the session's company, "other" the company the record or RecordRef reads.
//   R1  Record, ChangeCompany(other); a row only in other                         found, other's Name
//   R2  Record, ChangeCompany(other); a row only in own                           not found
//   R3  Record, ChangeCompany(other); the same SystemId in both, Names differ      found, other's Name
//   R4  as R2, the return value unused                                            the error code, and its text with the Guid as <id>
//   F1  RecordRef.Open(table, false, other); as R1
//   F2  RecordRef.Open(table, false, other); as R2
//   F3  RecordRef.Open(table, false, other); as R3
//   F4  RecordRef.Open(table, false, other); as R4
//   F5  RecordRef.Open(table) in own, then RecordRef.ChangeCompany(other); as R3
//   C1  Record, ChangeCompany(CompanyName()); a row only in own                    control: found, own's Name
//   T1  a temporary record, ChangeCompany(other), a row inserted with the null SystemId, GetBySystemId of the null Guid
// PREDICTED, not measured yet: the record reads the company it was changed to, as Get does; T1 finds the row of the temporary record.
// Not measured: SetAutoCalcFields on the row found, a write after the lookup, pages and queries in the other company.
// Object ids 64395-64396.
// BC versions: 27, 28, 29 by CI
table 64395 "SID Co Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 64396 "SID Co GetBySystemId Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        SameIdTxt: Label '{6D1C2B6E-4A1F-4E1B-9C3A-7A51D0A11911}', Locked = true;
        OtherIdTxt: Label '{2F7B5C11-9E0D-4C6A-8B42-1D3E5A9B1911}', Locked = true;

    [Test]
    procedure GetBySystemId_R1_RecordOtherCompany_RowOnlyThere()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "SID Co Row";
        OtherName: Text;
    begin
        OtherName := Setup(Observer, false, true);
        Row.ChangeCompany(OtherName);
        Observer.Observe('found', Format(Row.GetBySystemId(IdOf(OtherIdTxt))));
        Observer.Observe('name', Row.Name);
        Observer.Expect('other company', 'Yes');
        Observer.Expect('found', 'Yes');
        Observer.Expect('name', 'other');
        Observer.Verify();
        CleanUp(OtherName);
    end;

    [Test]
    procedure GetBySystemId_R2_RecordOtherCompany_RowOnlyInOwn()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "SID Co Row";
        OtherName: Text;
    begin
        OtherName := Setup(Observer, true, false);
        Row.ChangeCompany(OtherName);
        Observer.Observe('found', Format(Row.GetBySystemId(IdOf(SameIdTxt))));
        Observer.Expect('other company', 'Yes');
        Observer.Expect('found', 'No');
        Observer.Verify();
        CleanUp(OtherName);
    end;

    [Test]
    procedure GetBySystemId_R3_RecordOtherCompany_SameSystemIdInBoth()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "SID Co Row";
        OtherName: Text;
    begin
        OtherName := Setup(Observer, true, true);
        Row.ChangeCompany(OtherName);
        Observer.Observe('found', Format(Row.GetBySystemId(IdOf(SameIdTxt))));
        Observer.Observe('name', Row.Name);
        Observer.Expect('other company', 'Yes');
        Observer.Expect('found', 'Yes');
        Observer.Expect('name', 'other');
        Observer.Verify();
        CleanUp(OtherName);
    end;

    [Test]
    procedure GetBySystemId_R4_RecordOtherCompany_MissUnused()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "SID Co Row";
        OtherName: Text;
    begin
        OtherName := Setup(Observer, true, false);
        Row.ChangeCompany(OtherName);
        asserterror Row.GetBySystemId(IdOf(SameIdTxt));
        ObserveError(Observer);
        Observer.Expect('other company', 'Yes');
        Observer.Expect('error|code', 'DB:RecordNotFound');
        Observer.Expect('error|text', 'The SID Co Row does not exist. Identification fields and values: <id>');
        Observer.Verify();
        CleanUp(OtherName);
    end;

    [Test]
    procedure GetBySystemId_F1_RecordRefOpenedInOtherCompany_RowOnlyThere()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        OtherName: Text;
    begin
        OtherName := Setup(Observer, false, true);
        RR.Open(Database::"SID Co Row", false, OtherName);
        Observer.Observe('found', Format(RR.GetBySystemId(IdOf(OtherIdTxt))));
        Observer.Observe('name', Format(RR.Field(2).Value));
        RR.Close();
        Observer.Expect('other company', 'Yes');
        Observer.Expect('found', 'Yes');
        Observer.Expect('name', 'other');
        Observer.Verify();
        CleanUp(OtherName);
    end;

    [Test]
    procedure GetBySystemId_F2_RecordRefOpenedInOtherCompany_RowOnlyInOwn()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        OtherName: Text;
    begin
        OtherName := Setup(Observer, true, false);
        RR.Open(Database::"SID Co Row", false, OtherName);
        Observer.Observe('found', Format(RR.GetBySystemId(IdOf(SameIdTxt))));
        RR.Close();
        Observer.Expect('other company', 'Yes');
        Observer.Expect('found', 'No');
        Observer.Verify();
        CleanUp(OtherName);
    end;

    [Test]
    procedure GetBySystemId_F3_RecordRefOpenedInOtherCompany_SameSystemIdInBoth()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        OtherName: Text;
    begin
        OtherName := Setup(Observer, true, true);
        RR.Open(Database::"SID Co Row", false, OtherName);
        Observer.Observe('found', Format(RR.GetBySystemId(IdOf(SameIdTxt))));
        Observer.Observe('name', Format(RR.Field(2).Value));
        RR.Close();
        Observer.Expect('other company', 'Yes');
        Observer.Expect('found', 'Yes');
        Observer.Expect('name', 'other');
        Observer.Verify();
        CleanUp(OtherName);
    end;

    [Test]
    procedure GetBySystemId_F4_RecordRefOpenedInOtherCompany_MissUnused()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        OtherName: Text;
    begin
        OtherName := Setup(Observer, true, false);
        RR.Open(Database::"SID Co Row", false, OtherName);
        asserterror RR.GetBySystemId(IdOf(SameIdTxt));
        ObserveError(Observer);
        RR.Close();
        Observer.Expect('other company', 'Yes');
        Observer.Expect('error|code', 'DB:RecordNotFound');
        Observer.Expect('error|text', 'The SID Co Row does not exist. Identification fields and values: <id>');
        Observer.Verify();
        CleanUp(OtherName);
    end;

    [Test]
    procedure GetBySystemId_F5_RecordRefChangeCompany_SameSystemIdInBoth()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        OtherName: Text;
    begin
        OtherName := Setup(Observer, true, true);
        RR.Open(Database::"SID Co Row");
        RR.ChangeCompany(OtherName);
        Observer.Observe('found', Format(RR.GetBySystemId(IdOf(SameIdTxt))));
        Observer.Observe('name', Format(RR.Field(2).Value));
        RR.Close();
        Observer.Expect('other company', 'Yes');
        Observer.Expect('found', 'Yes');
        Observer.Expect('name', 'other');
        Observer.Verify();
        CleanUp(OtherName);
    end;

    [Test]
    procedure GetBySystemId_C1_RecordChangedToOwnCompany_Control()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "SID Co Row";
        OtherName: Text;
    begin
        OtherName := Setup(Observer, true, false);
        Row.ChangeCompany(CompanyName());
        Observer.Observe('found', Format(Row.GetBySystemId(IdOf(SameIdTxt))));
        Observer.Observe('name', Row.Name);
        Observer.Expect('other company', 'Yes');
        Observer.Expect('found', 'Yes');
        Observer.Expect('name', 'own');
        Observer.Verify();
        CleanUp(OtherName);
    end;

    [Test]
    procedure GetBySystemId_T1_TemporaryRecordOtherCompany_NullGuid()
    var
        Observer: Codeunit "Probe Observer";
        Temp: Record "SID Co Row" temporary;
        NullId: Guid;
        OtherName: Text;
    begin
        OtherName := OtherCompany();
        Observer.Observe('other company', Format(OtherName <> ''));
        Temp.Id := 1;
        Temp.Name := 'temp';
        Temp.Insert();
        Observer.Observe('changecompany', Format(TryChangeCompany(Temp, OtherName)));
        ClearLastError();
        Observer.Observe('found', Format(Temp.GetBySystemId(NullId)));
        Observer.Observe('name', Temp.Name);
        Observer.Expect('other company', 'Yes');
        Observer.Expect('changecompany', 'Yes');
        Observer.Expect('found', 'Yes');
        Observer.Expect('name', 'temp');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryChangeCompany(var Temp: Record "SID Co Row" temporary; Name: Text)
    begin
        Temp.ChangeCompany(Name);
    end;

    // Rows: own (Id 1, Name 'own', SystemId SameIdTxt) when InOwn; in the other company, when InOther, Id 1, Name 'other', with SameIdTxt
    // when InOwn is set too, else OtherIdTxt.
    local procedure Setup(var Observer: Codeunit "Probe Observer"; InOwn: Boolean; InOther: Boolean): Text
    var
        Row: Record "SID Co Row";
        OtherName: Text;
    begin
        OtherName := OtherCompany();
        Observer.Observe('other company', Format(OtherName <> ''));
        CleanUp(OtherName);
        if InOwn then
            InsertRow(Row, 'own', SameIdTxt);
        if InOther then begin
            Row.ChangeCompany(OtherName);
            if InOwn then
                InsertRow(Row, 'other', SameIdTxt)
            else
                InsertRow(Row, 'other', OtherIdTxt);
        end;
        exit(OtherName);
    end;

    local procedure InsertRow(var Row: Record "SID Co Row"; Name: Text; Id: Text)
    begin
        Row.Init();
        Row.Id := 1;
        Row.Name := CopyStr(Name, 1, MaxStrLen(Row.Name));
        Row.SystemId := IdOf(Id);
        Row.Insert(false, true);
    end;

    local procedure ObserveError(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('error|code', GetLastErrorCode());
        Observer.Observe('error|text', GetLastErrorText().Replace(Format(IdOf(SameIdTxt)), '<id>'));
        ClearLastError();
    end;

    local procedure CleanUp(OtherName: Text)
    var
        Row: Record "SID Co Row";
    begin
        Row.DeleteAll();
        if OtherName <> '' then begin
            Row.ChangeCompany(OtherName);
            Row.DeleteAll();
        end;
    end;

    local procedure IdOf(Value: Text): Guid
    var
        G: Guid;
    begin
        Evaluate(G, Value);
        exit(G);
    end;

    local procedure OtherCompany(): Text
    var
        Company: Record Company;
    begin
        Company.SetFilter(Name, '<>%1', CompanyName());
        if Company.FindFirst() then
            exit(Company.Name);
        exit('');
    end;
}
