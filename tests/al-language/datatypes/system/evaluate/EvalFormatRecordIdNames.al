// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-evaluate-method
// Scope: in-scope
// Fixtures used: Assert (60021), tables 62011 "Zq Pick Zeta" and 62012 "Zq Pick Alpha". The lower id has the later name on purpose.
// Probe: which table Evaluate picks for the table name in a RecordId text, with format numbers 0, 1, 2 and 9 (all four gave the
//   same result). Measured on BC 28.5; every literal asserted is what that run produced, with the fixture table ids of this app.
// A cell is 'T:' or 'F:' (the result of Evaluate), the table number and Format of the RecordId after the call.
//   The variable starts as the "Zq Pick Zeta" row 'START'.
// Culture: session language 1033, set by each test and restored.
// Not measured: other session languages.
// BC versions: 28.5 measured (27 and 29 by CI)

table 62011 "Zq Pick Zeta"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Code[20]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 62012 "Zq Pick Alpha"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Code[20]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 62054 "Eval Format RecordId Names"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        SavedLanguage: Integer;

    [Test]
    procedure NameTextPicksNameValueBufferInAnySpelling()
    begin
        BeginLanguage();
        Check('Name', 'T:823 Name/Value Buffer');
        Check('name', 'T:823 Name/Value Buffer');
        Check('NAME', 'T:823 Name/Value Buffer');
        Check(' Name ', 'T:823 Name/Value Buffer');
        Check('"Name"', 'T:823 Name/Value Buffer');
        Check('Name:', 'T:823 Name/Value Buffer');
        EndLanguage();
    end;

    [Test]
    procedure NameTextWithKey()
    begin
        BeginLanguage();
        Check('Name: 1', 'T:823 Name/Value Buffer: 1');
        Check('name: 1', 'T:823 Name/Value Buffer: 1');
        Check('"Name": 1', 'T:823 Name/Value Buffer: 1');
        EndLanguage();
    end;

    [Test]
    procedure NameTextWithKeyOfWrongTypeRejected()
    begin
        BeginLanguage();
        Check('Name: abc', 'F:62011 Zq Pick Zeta: START');
        EndLanguage();
    end;

    [Test]
    procedure NamePrefixPicksNameValueBuffer()
    begin
        BeginLanguage();
        Check('Nam', 'T:823 Name/Value Buffer');
        Check('Name/', 'T:823 Name/Value Buffer');
        EndLanguage();
    end;

    [Test]
    procedure FullTableNameWithSlash()
    begin
        BeginLanguage();
        Check('Name/Value Buffer', 'T:823 Name/Value Buffer');
        Check('Name/Value Buffer: 1', 'T:823 Name/Value Buffer: 1');
        EndLanguage();
    end;

    [Test]
    procedure NameThatStartsNoTableRejected()
    begin
        BeginLanguage();
        Check('Names', 'F:62011 Zq Pick Zeta: START');
        Check('Qq Nothing', 'F:62011 Zq Pick Zeta: START');
        Check('Qq Nothing: 1', 'F:62011 Zq Pick Zeta: START');
        EndLanguage();
    end;

    [Test]
    procedure ExactNameOfPlatformTableInteger()
    begin
        BeginLanguage();
        Check('Integer', 'T:2000000026 Integer');
        Check('Integer: 1', 'T:2000000026 Integer: 1');
        EndLanguage();
    end;

    [Test]
    procedure ExactNameOfPlatformTableAllObj()
    begin
        BeginLanguage();
        Check('AllObj', 'T:2000000038 AllObj');
        EndLanguage();
    end;

    [Test]
    procedure ExactNameOfPlatformTableField()
    begin
        BeginLanguage();
        Check('Field', 'T:2000000041 Field');
        EndLanguage();
    end;

    [Test]
    procedure ExactNameOfPlatformTableDate()
    begin
        BeginLanguage();
        Check('Date', 'T:2000000007 Date');
        EndLanguage();
    end;

    [Test]
    procedure ExactNameOfPlatformTableSession()
    begin
        BeginLanguage();
        Check('Session', 'T:2000000009 Session');
        EndLanguage();
    end;

    [Test]
    procedure ExactNameOfPlatformTableCompany()
    begin
        BeginLanguage();
        Check('Company', 'T:2000000006 Company');
        EndLanguage();
    end;

    [Test]
    procedure ExactNameOfPlatformTableUser()
    begin
        BeginLanguage();
        Check('User', 'T:2000000120 User');
        EndLanguage();
    end;

    [Test]
    procedure PrefixIntegPicksLowestTableId()
    begin
        BeginLanguage();
        Check('Integ: 1', 'T:5335 Integration Table Mapping: 1');
        EndLanguage();
    end;

    [Test]
    procedure PrefixCustPicksLowestTableId()
    begin
        BeginLanguage();
        Check('Cust', 'T:6 Customer Price Group');
        Check('Cust: 10000', 'T:6 Customer Price Group: 10000');
        EndLanguage();
    end;

    [Test]
    procedure PrefixPaymentPicksLowestTableId()
    begin
        BeginLanguage();
        Check('Payment', 'T:3 Payment Terms');
        Check('Payment: X', 'T:3 Payment Terms: X');
        EndLanguage();
    end;

    [Test]
    procedure PrefixSalesPicksLowestTableId()
    begin
        BeginLanguage();
        Check('Sales', 'T:13 Salesperson/Purchaser');
        EndLanguage();
    end;

    [Test]
    procedure PrefixOneLetterPicksLowestTableId()
    begin
        BeginLanguage();
        Check('A', 'T:47 Aging Band Buffer');
        EndLanguage();
    end;

    [Test]
    procedure ExactNameOfOwnTable()
    begin
        BeginLanguage();
        Check('Zq Pick Zeta: A', 'T:62011 Zq Pick Zeta: A');
        EndLanguage();
    end;

    [Test]
    procedure SharedPrefixPicksLowestIdNotFirstName()
    begin
        BeginLanguage();
        Check('Zq Pick: A', 'T:62011 Zq Pick Zeta: A');
        Check('zq pick: a', 'T:62011 Zq Pick Zeta: A');
        Check('"Zq Pick": A', 'T:62011 Zq Pick Zeta: A');
        Check('Zq Pick', 'T:62011 Zq Pick Zeta');
        Check('Zq: A', 'T:62011 Zq Pick Zeta: A');
        Check('Zq', 'T:62011 Zq Pick Zeta');
        EndLanguage();
    end;

    [Test]
    procedure PrefixOfOneOwnTableOnly()
    begin
        BeginLanguage();
        Check('Zq Pick A: A', 'T:62012 Zq Pick Alpha: A');
        EndLanguage();
    end;

    [Test]
    procedure TableNumberAsName()
    begin
        BeginLanguage();
        Check('62012: A', 'T:62012 Zq Pick Alpha: A');
        EndLanguage();
    end;

    local procedure Check(Input: Text; Expected: Text)
    begin
        CheckFormat(Input, 0, Expected);
        CheckFormat(Input, 1, Expected);
        CheckFormat(Input, 2, Expected);
        CheckFormat(Input, 9, Expected);
    end;

    local procedure CheckFormat(Input: Text; FormatNo: Integer; Expected: Text)
    var
        Row: Record "Zq Pick Zeta";
        Value: RecordId;
        Actual: Text;
    begin
        Row.Id := 'START';
        Value := Row.RecordId();
        if Evaluate(Value, Input, FormatNo) then
            Actual := 'T:'
        else
            Actual := 'F:';
        Actual += Format(Value.TableNo()) + ' ' + Format(Value);
        Assert.AreEqual(Expected, Actual, StrSubstNo('[%1] format %2', Input, FormatNo));
    end;

    local procedure BeginLanguage()
    begin
        SavedLanguage := GlobalLanguage();
        GlobalLanguage(1033);
    end;

    local procedure EndLanguage()
    begin
        GlobalLanguage(SavedLanguage);
    end;
}
