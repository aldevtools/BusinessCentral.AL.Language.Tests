// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-changecompany-method
//   and https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-open-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Assert. Reads only; writes nothing.
// Probe: al-runner 12177. Which per-company tables of the platform and the Microsoft apps hold a row in "My Company", the other
//   company of the CI database (LT BF Install Tests: Companies_OfTheDatabase_NamesInKeyOrder), and what a read of an empty one answers.
// Which tables the sweep reads: every table of "Table Metadata" with DataPerCompany = true, TableType = Normal and ObsoleteState
//   not Removed, with an id in 1..49999, 100000..196855 or 12586757..2147483647. No app.json of this repository has an idRange
//   there, so no corpus table is read whatever other tests put into it. The ids left out (50000..99999, 196856..12586756) held
//   no other table with a row in the measurement. Each table is opened with RecordRef.Open(Id, false, 'My Company') and
//   listed when IsEmpty is false. The assertion is the list of table ids, not row counts.
// Other corpus tests: none writes a Microsoft table of "My Company" with ChangeCompany. Company-open code of a session started
//   there could; on 28.5 the list was the same after a session started in "My Company" had ended.
// The tables: 61 Electronic Document Format, 77 Report Selections, 244 and 245 (29.0 only), 308 No. Series, 309 No. Series Line,
//   471 Job Queue Category, 472 Job Queue Entry, 1222 to 1227 Data Exchange definitions, 1237 Transformation Rule,
//   1505 Workflow - Table Relation, 1990 Guided Experience Item, 3712 Translation, 3900 to 3905 Retention Policy, 9701 Cue Setup,
//   130452 Test Input, 130454 Test Input Group, 99000765 (29.0 only).
// Measured on 27.5, 28.5 and 29.0 (a standalone Cloud app on the CI setup): the list differs per version. The empty tables of the
//   single tests answer the same on all three.
// Not measured: a permission set other than the CI user's; companies other than "My Company"; a localization other than W1;
//   tables with DataPerCompany = false; obsolete Removed tables.
// BC versions: 27 - 29
codeunit 74546 "LT OC Company Table Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    local procedure TablesWithRows(): Text
    var
        Meta: Record "Table Metadata";
        Ids: TextBuilder;
    begin
        // The three ranges hold no id of any app.json of this repository: the corpus apps use 50000..99999 and ids
        // from 196856 to 12586756.
        Meta.SetRange(ID, 1, 49999);
        AppendTablesWithRows(Meta, Ids);
        Meta.SetRange(ID, 100000, 196855);
        AppendTablesWithRows(Meta, Ids);
        Meta.SetRange(ID, 12586757, 2147483647);
        AppendTablesWithRows(Meta, Ids);
        exit(Ids.ToText());
    end;

    local procedure AppendTablesWithRows(var Meta: Record "Table Metadata"; var Ids: TextBuilder)
    var
        RecRef: RecordRef;
    begin
        Meta.SetRange(DataPerCompany, true);
        Meta.SetRange(TableType, Meta.TableType::Normal);
        Meta.SetFilter(ObsoleteState, '<>%1', Meta.ObsoleteState::Removed);
        Meta.FindSet();
        repeat
            RecRef.Open(Meta.ID, false, 'My Company');
            if not RecRef.IsEmpty() then
                Ids.Append(Format(Meta.ID, 0, 9) + ' ');
            RecRef.Close();
        until Meta.Next() = 0;
    end;

    [Test]
    procedure OtherCompany_PlatformTables_ThoseWithRows()
    var
        Expected: Text;
    begin
#if BC29PLUS // 29.0 adds rows in 244, 245 and 99000765
        Expected := '61 77 244 245 308 309 471 472 1222 1223 1224 1225 1227 1237 1505 1990 3712 3900 3901 3903 3905 9701 130452 130454 99000765 ';
#elif BC28PLUS // 28.5 adds rows in 61, 308, 309, 130452 and 130454
        Expected := '61 77 308 309 471 472 1222 1223 1224 1225 1227 1237 1505 1990 3712 3900 3901 3903 3905 9701 130452 130454 ';
#else
        Expected := '77 471 472 1222 1223 1224 1225 1227 1237 1505 1990 3712 3900 3901 3903 3905 9701 ';
#endif
        Assert.AreEqual(Expected, TablesWithRows(), 'per-company tables that hold a row in My Company');
    end;

    [Test]
    procedure OtherCompany_CompanyInformation_IsEmpty()
    var
        Setup: Record "Company Information";
    begin
        Setup.ChangeCompany('My Company');
        Assert.AreEqual(0, Setup.Count(), 'Count');
        Assert.IsTrue(Setup.IsEmpty(), 'IsEmpty');
        Assert.IsFalse(Setup.Get(), 'Get');
    end;

    [Test]
    procedure OtherCompany_GeneralLedgerSetup_IsEmpty()
    var
        Setup: Record "General Ledger Setup";
    begin
        Setup.ChangeCompany('My Company');
        Assert.AreEqual(0, Setup.Count(), 'Count');
        Assert.IsTrue(Setup.IsEmpty(), 'IsEmpty');
        Assert.IsFalse(Setup.Get(), 'Get');
    end;

    [Test]
    procedure OtherCompany_SourceCodeSetup_IsEmpty()
    var
        Setup: Record "Source Code Setup";
    begin
        Setup.ChangeCompany('My Company');
        Assert.AreEqual(0, Setup.Count(), 'Count');
        Assert.IsTrue(Setup.IsEmpty(), 'IsEmpty');
        Assert.IsFalse(Setup.Get(), 'Get');
    end;

    [Test]
    procedure OtherCompany_SalesReceivablesSetup_IsEmpty()
    var
        Setup: Record "Sales & Receivables Setup";
    begin
        Setup.ChangeCompany('My Company');
        Assert.AreEqual(0, Setup.Count(), 'Count');
        Assert.IsTrue(Setup.IsEmpty(), 'IsEmpty');
        Assert.IsFalse(Setup.Get(), 'Get');
    end;

    [Test]
    procedure OtherCompany_ChangeLogSetup_IsEmpty()
    var
        Setup: Record "Change Log Setup";
    begin
        Setup.ChangeCompany('My Company');
        Assert.AreEqual(0, Setup.Count(), 'Count');
        Assert.IsTrue(Setup.IsEmpty(), 'IsEmpty');
        Assert.IsFalse(Setup.Get(), 'Get');
    end;

    [Test]
    procedure OtherCompany_FieldMonitoringSetup_IsEmpty()
    var
        Setup: Record "Field Monitoring Setup";
    begin
        Setup.ChangeCompany('My Company');
        Assert.AreEqual(0, Setup.Count(), 'Count');
        Assert.IsTrue(Setup.IsEmpty(), 'IsEmpty');
        Assert.IsFalse(Setup.Get(), 'Get');
    end;

    [Test]
    procedure OtherCompany_CdsConnectionSetup_IsEmpty()
    var
        Setup: Record "CDS Connection Setup";
    begin
        Setup.ChangeCompany('My Company');
        Assert.AreEqual(0, Setup.Count(), 'Count');
        Assert.IsTrue(Setup.IsEmpty(), 'IsEmpty');
        Assert.IsFalse(Setup.Get(), 'Get');
    end;

    [Test]
    procedure OtherCompany_CrmConnectionSetup_IsEmpty()
    var
        Setup: Record "CRM Connection Setup";
    begin
        Setup.ChangeCompany('My Company');
        Assert.AreEqual(0, Setup.Count(), 'Count');
        Assert.IsTrue(Setup.IsEmpty(), 'IsEmpty');
        Assert.IsFalse(Setup.Get(), 'Get');
    end;

    [Test]
    procedure OtherCompany_UserLogin_HoldsNoRowOfTheUser()
    var
        RecRef: RecordRef;
        UserSid: FieldRef;
    begin
        // "User Login" (9008) is Access = Internal, so it is read through a RecordRef, filtered on its key field.
        RecRef.Open(9008, false, 'My Company');
        UserSid := RecRef.Field(1);
        UserSid.SetRange(UserSecurityId());
        Assert.AreEqual(0, RecRef.Count(), 'Count');
        Assert.IsTrue(RecRef.IsEmpty(), 'IsEmpty');
        Assert.IsFalse(RecRef.FindFirst(), 'FindFirst');
    end;
}
