// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/
//   dev-itpro/developer/methods-auto/record/record-getbysystemid-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-changecompany-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-setautocalcfields-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own tables 64397..64399, own test codeunit 64397
// Probe (AL Runner issue 10911): what comes with a GetBySystemId after ChangeCompany. GetBySystemIdOtherCompany.al (corpus PR 2351) measured
//   the lookup itself and lists these as not measured. Same setup: the other company is the first row of Company that is not CompanyName(); the
//   rows get a SystemId of the test's choice through Insert(false, true), the same one in both companies, with other values.
// Rows: own Id 1, Name 'own', Note 'note-own', one line of Amount 10; other Id 1, Name 'other', Note 'note-other', one line of Amount 200.
// Cells. "own" is the session's company, "other" the company the record or RecordRef reads.
//   A1 SetAutoCalcFields(Total) before the lookup; A2 CalcFields after it; A3 control: A1 with Get(1).
//   W1 Modify, W2 Delete, W3 Rename, each after the lookup: which company's row changed.
//   F1 a filter that excludes the row; F2 SetLoadFields(Name).
//   S1 a table with DataPerCompany = false.
//   U2 the rows committed before the lookup (in every other cell they are uncommitted).
//   P1 the own row read first, then ChangeCompany on the same variable.
//   RF1 RecordRef: CalcField of the FlowField; RF2 RecordRef Modify; RF3 RecordRef and the DataPerCompany = false table; RF4
//   RecordRef.GetTable of a record changed to the other company, then GetBySystemId.
// MEASURED in run 51053300487, the same on BC 27.5, 28.5 and 29.0: all 15 cells as written here; everything follows the record's company,
//   as after Get.
// BC versions: 27, 28, 29 by CI

// local object: the source rows, per company.
table 64397 "SID FX Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Total; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = sum("SID FX Line".Amount where(RowId = field(Id)));
        }
        field(4; Note; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

// local object: what the FlowField sums.
table 64398 "SID FX Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; EntryNo; Integer) { }
        field(2; RowId; Integer) { }
        field(3; Amount; Integer) { }
    }

    keys
    {
        key(PK; EntryNo) { Clustered = true; }
    }
}

// local object: one table for all companies.
table 64399 "SID FX Shared"
{
    DataClassification = SystemMetadata;
    DataPerCompany = false;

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

codeunit 64397 "SID FX Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        IdTxt: Label '{9A1C2B6E-4A1F-4E1B-9C3A-7A51D0A11912}', Locked = true;

    [Test]
    procedure GetBySystemId_A1_SetAutoCalcFields_SumsOtherCompany()
    // CLAIM: (A1) SetAutoCalcFields before ChangeCompany and GetBySystemId: the FlowField holds the other company's sum.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "SID FX Row";
        OtherName: Text;
    begin
        OtherName := Setup(Observer);
        Row.SetAutoCalcFields(Total);
        Row.ChangeCompany(OtherName);
        Observer.Observe('found', Format(Row.GetBySystemId(IdOf(IdTxt))));
        Observer.Observe('name', Row.Name);
        Observer.Observe('total', Format(Row.Total));
        Observer.Expect('other company', 'Yes');
        Observer.Expect('found', 'Yes');
        Observer.Expect('name', 'other');
        Observer.Expect('total', '200');
        Observer.Verify();
        CleanUp(OtherName);
    end;

    [Test]
    procedure GetBySystemId_A2_CalcFieldsAfterLookup_SumsOtherCompany()
    // CLAIM: (A2) CalcFields after the lookup in the other company gives the other company's sum.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "SID FX Row";
        OtherName: Text;
    begin
        OtherName := Setup(Observer);
        Row.ChangeCompany(OtherName);
        Observer.Observe('found', Format(Row.GetBySystemId(IdOf(IdTxt))));
        Row.CalcFields(Total);
        Observer.Observe('name', Row.Name);
        Observer.Observe('total', Format(Row.Total));
        Observer.Expect('other company', 'Yes');
        Observer.Expect('found', 'Yes');
        Observer.Expect('name', 'other');
        Observer.Expect('total', '200');
        Observer.Verify();
        CleanUp(OtherName);
    end;

    [Test]
    procedure GetBySystemId_A3_SetAutoCalcFieldsWithGet_Control_SumsOtherCompany()
    // CLAIM: (A3) The control of A1 with Get(1): the other company's sum.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "SID FX Row";
        OtherName: Text;
    begin
        OtherName := Setup(Observer);
        Row.SetAutoCalcFields(Total);
        Row.ChangeCompany(OtherName);
        Observer.Observe('found', Format(Row.Get(1)));
        Observer.Observe('name', Row.Name);
        Observer.Observe('total', Format(Row.Total));
        Observer.Expect('other company', 'Yes');
        Observer.Expect('found', 'Yes');
        Observer.Expect('name', 'other');
        Observer.Expect('total', '200');
        Observer.Verify();
        CleanUp(OtherName);
    end;

    [Test]
    procedure GetBySystemId_W1_ModifyAfterLookup_ModifiesOtherCompanyRow()
    // CLAIM: (W1) Modify after the lookup in the other company changes the other company's row only.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "SID FX Row";
        OtherName: Text;
    begin
        OtherName := Setup(Observer);
        Row.ChangeCompany(OtherName);
        Observer.Observe('found', Format(Row.GetBySystemId(IdOf(IdTxt))));
        Row.Name := 'changed';
        Row.Modify();
        Observer.Observe('own', Describe(''));
        Observer.Observe('other', Describe(OtherName));
        Observer.Expect('other company', 'Yes');
        Observer.Expect('found', 'Yes');
        Observer.Expect('own', '1=own');
        Observer.Expect('other', '1=changed');
        Observer.Verify();
        CleanUp(OtherName);
    end;

    [Test]
    procedure GetBySystemId_W2_DeleteAfterLookup_DeletesOtherCompanyRow()
    // CLAIM: (W2) Delete after the lookup in the other company deletes the other company's row only.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "SID FX Row";
        OtherName: Text;
    begin
        OtherName := Setup(Observer);
        Row.ChangeCompany(OtherName);
        Observer.Observe('found', Format(Row.GetBySystemId(IdOf(IdTxt))));
        Row.Delete();
        Observer.Observe('own', Describe(''));
        Observer.Observe('other', Describe(OtherName));
        Observer.Expect('other company', 'Yes');
        Observer.Expect('found', 'Yes');
        Observer.Expect('own', '1=own');
        Observer.Expect('other', '');
        Observer.Verify();
        CleanUp(OtherName);
    end;

    [Test]
    procedure GetBySystemId_W3_RenameAfterLookup_RenamesOtherCompanyRow()
    // CLAIM: (W3) Rename after the lookup in the other company renames the other company's row only.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "SID FX Row";
        OtherName: Text;
    begin
        OtherName := Setup(Observer);
        Row.ChangeCompany(OtherName);
        Observer.Observe('found', Format(Row.GetBySystemId(IdOf(IdTxt))));
        Row.Rename(2);
        Observer.Observe('own', Describe(''));
        Observer.Observe('other', Describe(OtherName));
        Observer.Expect('other company', 'Yes');
        Observer.Expect('found', 'Yes');
        Observer.Expect('own', '1=own');
        Observer.Expect('other', '2=other');
        Observer.Verify();
        CleanUp(OtherName);
    end;

    [Test]
    procedure GetBySystemId_F1_FilterThatExcludes_StillFindsRow()
    // CLAIM: (F1) A filter that excludes the row does not stop GetBySystemId in the other company.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "SID FX Row";
        OtherName: Text;
    begin
        OtherName := Setup(Observer);
        Row.ChangeCompany(OtherName);
        Row.SetRange(Name, 'zzz');
        Observer.Observe('found', Format(Row.GetBySystemId(IdOf(IdTxt))));
        Observer.Observe('name', Row.Name);
        Observer.Expect('other company', 'Yes');
        Observer.Expect('found', 'Yes');
        Observer.Expect('name', 'other');
        Observer.Verify();
        CleanUp(OtherName);
    end;

    [Test]
    procedure GetBySystemId_F2_SetLoadFields_ReadsOtherCompanyRow()
    // CLAIM: (F2) With SetLoadFields(Name), the lookup in the other company gives that company's values, a field not loaded included.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "SID FX Row";
        OtherName: Text;
    begin
        OtherName := Setup(Observer);
        Row.ChangeCompany(OtherName);
        Row.SetLoadFields(Name);
        Observer.Observe('found', Format(Row.GetBySystemId(IdOf(IdTxt))));
        Observer.Observe('name', Row.Name);
        Observer.Observe('note', Row.Note);
        Observer.Expect('other company', 'Yes');
        Observer.Expect('found', 'Yes');
        Observer.Expect('name', 'other');
        Observer.Expect('note', 'note-other');
        Observer.Verify();
        CleanUp(OtherName);
    end;

    [Test]
    procedure GetBySystemId_S1_DataPerCompanyFalse_FindsSharedRow()
    // CLAIM: (S1) On a table with DataPerCompany = false, ChangeCompany and GetBySystemId find the one row.
    var
        Observer: Codeunit "Probe Observer";
        Shared: Record "SID FX Shared";
        OtherName: Text;
    begin
        OtherName := Setup(Observer);
        Shared.ChangeCompany(OtherName);
        Observer.Observe('found', Format(Shared.GetBySystemId(IdOf(IdTxt))));
        Observer.Observe('name', Shared.Name);
        Observer.Expect('other company', 'Yes');
        Observer.Expect('found', 'Yes');
        Observer.Expect('name', 'shared');
        Observer.Verify();
        CleanUp(OtherName);
    end;

    [Test]
    procedure GetBySystemId_U2_CommittedRows_ReadsOtherCompanyRow()
    // CLAIM: (U2) With the rows committed before the lookup, GetBySystemId after ChangeCompany reads the other company.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "SID FX Row";
        OtherName: Text;
    begin
        OtherName := Setup(Observer);
        Commit();
        Row.ChangeCompany(OtherName);
        Observer.Observe('found', Format(Row.GetBySystemId(IdOf(IdTxt))));
        Observer.Observe('name', Row.Name);
        CleanUp(OtherName);
        Commit();
        Observer.Expect('other company', 'Yes');
        Observer.Expect('found', 'Yes');
        Observer.Expect('name', 'other');
        Observer.Verify();
        CleanUp(OtherName);
    end;

    [Test]
    procedure GetBySystemId_P1_OwnRowLoadedFirst_ReadsOtherCompanyRow()
    // CLAIM: (P1) On a variable that holds the own row, ChangeCompany and GetBySystemId read the other company.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "SID FX Row";
        OtherName: Text;
    begin
        OtherName := Setup(Observer);
        Row.Get(1);
        Row.ChangeCompany(OtherName);
        Observer.Observe('found', Format(Row.GetBySystemId(IdOf(IdTxt))));
        Observer.Observe('name', Row.Name);
        Observer.Expect('other company', 'Yes');
        Observer.Expect('found', 'Yes');
        Observer.Expect('name', 'other');
        Observer.Verify();
        CleanUp(OtherName);
    end;

    [Test]
    procedure GetBySystemId_RF1_RecordRefCalcField_SumsOtherCompany()
    // CLAIM: (RF1) On a RecordRef opened in the other company, CalcField after GetBySystemId gives that company's sum.
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        OtherName: Text;
    begin
        OtherName := Setup(Observer);
        RR.Open(Database::"SID FX Row", false, OtherName);
        Observer.Observe('found', Format(RR.GetBySystemId(IdOf(IdTxt))));
        RR.Field(3).CalcField();
        Observer.Observe('name', Format(RR.Field(2).Value));
        Observer.Observe('total', Format(RR.Field(3).Value));
        RR.Close();
        Observer.Expect('other company', 'Yes');
        Observer.Expect('found', 'Yes');
        Observer.Expect('name', 'other');
        Observer.Expect('total', '200');
        Observer.Verify();
        CleanUp(OtherName);
    end;

    [Test]
    procedure GetBySystemId_RF2_RecordRefModify_ModifiesOtherCompanyRow()
    // CLAIM: (RF2) Modify through a RecordRef after GetBySystemId in the other company changes that company's row only.
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        OtherName: Text;
    begin
        OtherName := Setup(Observer);
        RR.Open(Database::"SID FX Row", false, OtherName);
        Observer.Observe('found', Format(RR.GetBySystemId(IdOf(IdTxt))));
        RR.Field(2).Value := 'changed';
        RR.Modify();
        RR.Close();
        Observer.Observe('own', Describe(''));
        Observer.Observe('other', Describe(OtherName));
        Observer.Expect('other company', 'Yes');
        Observer.Expect('found', 'Yes');
        Observer.Expect('own', '1=own');
        Observer.Expect('other', '1=changed');
        Observer.Verify();
        CleanUp(OtherName);
    end;

    [Test]
    procedure GetBySystemId_RF3_RecordRefDataPerCompanyFalse_FindsSharedRow()
    // CLAIM: (RF3) A RecordRef opened in the other company on a DataPerCompany = false table finds the one row.
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        OtherName: Text;
    begin
        OtherName := Setup(Observer);
        RR.Open(Database::"SID FX Shared", false, OtherName);
        Observer.Observe('found', Format(RR.GetBySystemId(IdOf(IdTxt))));
        Observer.Observe('name', Format(RR.Field(2).Value));
        RR.Close();
        Observer.Expect('other company', 'Yes');
        Observer.Expect('found', 'Yes');
        Observer.Expect('name', 'shared');
        Observer.Verify();
        CleanUp(OtherName);
    end;

    [Test]
    procedure GetBySystemId_RF4_GetTableOfChangedRecord_ReadsOtherCompanyRow()
    // CLAIM: (RF4) RecordRef.GetTable of a record changed to the other company keeps that company for GetBySystemId.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "SID FX Row";
        RR: RecordRef;
        OtherName: Text;
    begin
        OtherName := Setup(Observer);
        Row.ChangeCompany(OtherName);
        RR.GetTable(Row);
        Observer.Observe('found', Format(RR.GetBySystemId(IdOf(IdTxt))));
        Observer.Observe('name', Format(RR.Field(2).Value));
        RR.Close();
        Observer.Expect('other company', 'Yes');
        Observer.Expect('found', 'Yes');
        Observer.Expect('name', 'other');
        Observer.Verify();
        CleanUp(OtherName);
    end;

    local procedure Setup(var Observer: Codeunit "Probe Observer"): Text
    var
        Shared: Record "SID FX Shared";
        OtherName: Text;
    begin
        OtherName := OtherCompany();
        Observer.Observe('other company', Format(OtherName <> ''));
        CleanUp(OtherName);
        InsertRows('', 'own', 10);
        InsertRows(OtherName, 'other', 200);
        Shared.Init();
        Shared.Id := 1;
        Shared.Name := 'shared';
        Shared.SystemId := IdOf(IdTxt);
        Shared.Insert(false, true);
        exit(OtherName);
    end;

    // The row and its line in the given company; '' is the own company.
    local procedure InsertRows(Company: Text; Name: Text; Amount: Integer)
    var
        Row: Record "SID FX Row";
        Line: Record "SID FX Line";
    begin
        if Company <> '' then begin
            Row.ChangeCompany(Company);
            Line.ChangeCompany(Company);
        end;
        Row.Init();
        Row.Id := 1;
        Row.Name := CopyStr(Name, 1, MaxStrLen(Row.Name));
        Row.Note := CopyStr('note-' + Name, 1, MaxStrLen(Row.Note));
        Row.SystemId := IdOf(IdTxt);
        Row.Insert(false, true);
        Line.EntryNo := 1;
        Line.RowId := 1;
        Line.Amount := Amount;
        Line.Insert();
    end;

    // Id=Name of every row of the company; '' is the own company.
    local procedure Describe(Company: Text): Text
    var
        Row: Record "SID FX Row";
        Rows: Text;
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        if Row.FindSet() then
            repeat
                if Rows <> '' then
                    Rows += ',';
                Rows += Format(Row.Id) + '=' + Row.Name;
            until Row.Next() = 0;
        exit(Rows);
    end;

    local procedure CleanUp(OtherName: Text)
    var
        Row: Record "SID FX Row";
        Line: Record "SID FX Line";
        Shared: Record "SID FX Shared";
    begin
        Row.DeleteAll();
        Line.DeleteAll();
        Shared.DeleteAll();
        if OtherName <> '' then begin
            Row.ChangeCompany(OtherName);
            Row.DeleteAll();
            Line.ChangeCompany(OtherName);
            Line.DeleteAll();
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
