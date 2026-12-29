// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-web-services
// Scope: in-scope
// Fixtures used: al-language-xapp-a and -b (webservices/*.xml, LtWsxXa.al, LtWsxXb.al)
// Probe: the "Tenant Web Service" rows that publishing an app with a TenantWebServiceCollection XML file creates.
// Measured on a standalone app set (BC 28.5); first reported with cells on 27.5 and 29.2 by pri-kise (al-runner 12210).
// Facts:
//  - One row per entry (CodeUnit, Page, Query), Published as declared, also for an object id that no object has.
//  - A file that fails the format check gives no row at all, not even for its valid entries, and the publish succeeds:
//    ObjectType "Codeunit", "PAGE", "page", "Report"; Published "True" or empty; a missing ObjectType, ServiceName,
//    ObjectID or Published; an unknown element. Elements may come in any order; ObjectType 5 and spaces around
//    ObjectID and Published are accepted. (Published "1" fails the publish, so no test can carry it.)
//  - The service name is stored verbatim and compared case-sensitively. The later entry wins for the same type and name,
//    inside one file and across apps (XApp B is published after XApp A).
//  - Rows exist when the declaring app's install code runs.
// Not measured: an empty ServiceName beside other entries in the corpus (it gives a row with an empty name), republish,
// upgrade, uninstall, publish order reversed, apps without a dependency (measured standalone only, same result).
// BC versions: 27 - 29

codeunit 81001 "LT WSX Rows"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    local procedure Rows(Name: Text): Text
    var
        TenantWebService: Record "Tenant Web Service";
        Result: Text;
    begin
        TenantWebService.SetRange("Service Name", Name);
        if TenantWebService.FindSet() then
            repeat
                Result += StrSubstNo('[%1] %2 %3 %4;', TenantWebService."Service Name", Format(TenantWebService."Object Type"),
                    TenantWebService."Object ID", Format(TenantWebService.Published, 0, 9));
            until TenantWebService.Next() = 0;
        exit(Result);
    end;

    [Test]
    procedure EntryOfEachType_CreatesRow()
    begin
        Assert.AreEqual('[LtWsxCu] Codeunit 65010 true;', Rows('LtWsxCu'), 'codeunit');
        Assert.AreEqual('[LtWsxPage] Page 65010 true;', Rows('LtWsxPage'), 'page');
        Assert.AreEqual('[LtWsxQuery] Query 65010 true;', Rows('LtWsxQuery'), 'query');
        Assert.AreEqual('[LtWsxOff] Codeunit 65010 false;', Rows('LtWsxOff'), 'unpublished codeunit');
        Assert.AreEqual('[LtWsxPageOff] Page 65010 false;', Rows('LtWsxPageOff'), 'unpublished page');
        Assert.AreEqual('', Rows('LtWsxAbsent'), 'name in no file');
    end;

    [Test]
    procedure EntryOfMissingObject_CreatesRow()
    begin
        Assert.AreEqual('[LtWsxMissing] Codeunit 65029 true;', Rows('LtWsxMissing'), 'codeunit');
        Assert.AreEqual('[LtWsxMissingPage] Page 65029 true;', Rows('LtWsxMissingPage'), 'page');
        Assert.AreEqual('[LtWsxMissingQry] Query 65029 true;', Rows('LtWsxMissingQry'), 'query');
        Assert.AreEqual('[LtWsxIdZero] Codeunit 0 true;', Rows('LtWsxIdZero'), 'object id 0');
    end;

    [Test]
    procedure RowFields_ExcludeFlags()
    var
        TenantWebService: Record "Tenant Web Service";
    begin
        TenantWebService.Get(TenantWebService."Object Type"::Codeunit, 'LtWsxCu');
        Assert.IsFalse(TenantWebService.ExcludeFieldsOutsideRepeater, 'plain entry, outside repeater');
        Assert.IsFalse(TenantWebService.ExcludeNonEditableFlowFields, 'plain entry, flow fields');
        TenantWebService.Get(TenantWebService."Object Type"::Codeunit, 'LtWsxExtras');
        Assert.IsTrue(TenantWebService.ExcludeFieldsOutsideRepeater, 'declared, outside repeater');
        Assert.IsTrue(TenantWebService.ExcludeNonEditableFlowFields, 'declared, flow fields');
    end;

    [Test]
    procedure ServiceName_StoredVerbatim_SameKeyLastWins()
    begin
        Assert.AreEqual('[  LtWsxPad  ] Codeunit 65010 true;', Rows('  LtWsxPad  '), 'name with spaces');
        Assert.AreEqual('', Rows('LtWsxPad'), 'name without spaces');
        Assert.AreEqual('[LtWsxDup] Codeunit 65011 true;', Rows('LtWsxDup'), 'same type and name twice');
        Assert.AreEqual('[LtWsxTypes] Codeunit 65010 true;[LtWsxTypes] Page 65010 true;', Rows('LtWsxTypes'), 'same name, two types');
    end;

    [Test]
    procedure ServiceName_CaseSensitive()
    var
        TenantWebService: Record "Tenant Web Service";
    begin
        Assert.IsFalse(TenantWebService.Get(TenantWebService."Object Type"::Codeunit, 'ltwsxcu'), 'Get in lower case');
        TenantWebService.SetRange("Service Name", 'LTWSXCU');
        Assert.AreEqual(0, TenantWebService.Count(), 'SetRange in upper case');
        TenantWebService.SetFilter("Service Name", 'ltwsxcu');
        Assert.AreEqual(0, TenantWebService.Count(), 'filter in lower case');
        TenantWebService.SetFilter("Service Name", '@ltwsxcu');
        Assert.AreEqual(1, TenantWebService.Count(), 'filter with @');
        Assert.AreEqual('[LtWsxCase] Codeunit 65010 true;', Rows('LtWsxCase'), 'app A spelling');
        Assert.AreEqual('[LTWSXCASE] Codeunit 65030 true;', Rows('LTWSXCASE'), 'app B spelling');
        TenantWebService.Reset();
        TenantWebService.Init();
        TenantWebService."Object Type" := TenantWebService."Object Type"::Codeunit;
        TenantWebService."Service Name" := 'ltwsxCU';
        TenantWebService."Object ID" := 65011;
        Assert.IsTrue(TenantWebService.Insert(), 'insert that differs only in case');
    end;

    [Test]
    procedure SecondApp_SameTypeAndName_Replaces()
    begin
        Assert.AreEqual('[LtWsxShared] Codeunit 65030 true;', Rows('LtWsxShared'), 'object id of app B');
        Assert.AreEqual('[LtWsxRedeclOn] Codeunit 65030 true;', Rows('LtWsxRedeclOn'), 'A unpublished, B published');
        Assert.AreEqual('[LtWsxRedeclOff] Codeunit 65030 false;', Rows('LtWsxRedeclOff'), 'A published, B unpublished');
        Assert.AreEqual('[LtWsxBOnly] Codeunit 65030 true;', Rows('LtWsxBOnly'), 'declared by B only');
        Assert.AreEqual('[LtWsxKind] Codeunit 65030 true;[LtWsxKind] Query 65010 true;', Rows('LtWsxKind'), 'A query, B codeunit');
    end;

    [Test]
    procedure Format_AcceptedForms()
    begin
        Assert.AreEqual('[LtWsxTypeNum] Codeunit 65010 true;', Rows('LtWsxTypeNum'), 'ObjectType 5, spaces around true');
        Assert.AreEqual('[LtWsxOrder] Codeunit 65010 true;', Rows('LtWsxOrder'), 'elements in another order');
    end;

    local procedure AssertRejected(Suffix: Text)
    begin
        Assert.AreEqual('', Rows('LtWsxBefore' + Suffix), Suffix + ': valid entry before');
        Assert.AreEqual('', Rows('LtWsxV' + Suffix), Suffix + ': the entry');
        Assert.AreEqual('', Rows('LtWsxAfter' + Suffix), Suffix + ': valid entry after');
    end;

    [Test]
    procedure Format_WrongSpelling_WholeFileGivesNoRow()
    begin
        AssertRejected('TypeMixed');
        AssertRejected('TypeUpper');
        AssertRejected('TypeLower');
        AssertRejected('TypeReport');
        AssertRejected('PubTrue');
        AssertRejected('PubEmpty');
    end;

    [Test]
    procedure Format_MissingOrUnknownElement_WholeFileGivesNoRow()
    begin
        AssertRejected('NoPub');
        AssertRejected('NoId');
        AssertRejected('NoType');
        AssertRejected('NoName');
        AssertRejected('Unknown');
    end;

    [Test]
    procedure InstallCode_SeesRowsOfItsOwnApp()
    var
        Log: Record "LT WSX Log";
    begin
        Log.Get('XA');
        Assert.AreEqual(
            'LtWsxCu: id=65010 pub=true; LtWsxShared: id=65010 pub=true; LtWsxBOnly: none; LtWsxRedeclOn: id=65010 pub=false; LtWsxRedeclOff: id=65010 pub=true; ',
            Log.Info, 'install code of app A');
        Log.Get('XB');
        Assert.AreEqual(
            'LtWsxCu: id=65010 pub=true; LtWsxShared: id=65030 pub=true; LtWsxBOnly: id=65030 pub=true; LtWsxRedeclOn: id=65030 pub=true; LtWsxRedeclOff: id=65030 pub=false; ',
            Log.Info, 'install code of app B');
    end;

    [Test]
    procedure WebServiceAggregate_ListsTheRows()
    var
        TempWebServiceAggregate: Record "Web Service Aggregate" temporary;
        TenantWebService: Record "Tenant Web Service";
        WebServiceManagement: Codeunit "Web Service Management";
    begin
        WebServiceManagement.LoadRecords(TempWebServiceAggregate);
        TempWebServiceAggregate.SetFilter("Service Name", '@ltwsx*');
        TenantWebService.SetFilter("Service Name", '@ltwsx*');
        Assert.AreEqual(TenantWebService.Count(), TempWebServiceAggregate.Count(), 'one row per tenant row');
        TempWebServiceAggregate.Get(TempWebServiceAggregate."Object Type"::Page, 'LtWsxPageOff');
        Assert.AreEqual(65010, TempWebServiceAggregate."Object ID", 'object id');
        Assert.IsFalse(TempWebServiceAggregate.Published, 'unpublished is listed');
        Assert.IsFalse(TempWebServiceAggregate."All Tenants", 'tenant row');
        TempWebServiceAggregate.Get(TempWebServiceAggregate."Object Type"::Query, 'LtWsxQuery');
        Assert.IsTrue(TempWebServiceAggregate.Published, 'published query');
        Assert.IsFalse(TempWebServiceAggregate."All Tenants", 'tenant row, query');
    end;
}

codeunit 81002 "LT WSX Change"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure ModifyAndDelete_TakeEffect()
    var
        TenantWebService: Record "Tenant Web Service";
    begin
        TenantWebService.Get(TenantWebService."Object Type"::Codeunit, 'LtWsxCu');
        TenantWebService.Published := false;
        TenantWebService."Object ID" := 65011;
        TenantWebService.Modify();
        TenantWebService.Get(TenantWebService."Object Type"::Page, 'LtWsxPage');
        TenantWebService.Delete();
        Commit();
        TenantWebService.Get(TenantWebService."Object Type"::Query, 'LtWsxQuery');
        TenantWebService.Delete();
        TenantWebService.Get(TenantWebService."Object Type"::Codeunit, 'LtWsxCu');
        Assert.AreEqual(65011, TenantWebService."Object ID", 'modified object id');
        Assert.IsFalse(TenantWebService.Published, 'modified published');
        Assert.IsFalse(TenantWebService.Get(TenantWebService."Object Type"::Page, 'LtWsxPage'), 'deleted page');
        Assert.IsFalse(TenantWebService.Get(TenantWebService."Object Type"::Query, 'LtWsxQuery'), 'deleted query');
    end;
}

codeunit 81003 "LT WSX After"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure NextCodeunit_SeesDeclaredRows()
    var
        TenantWebService: Record "Tenant Web Service";
    begin
        TenantWebService.Get(TenantWebService."Object Type"::Codeunit, 'LtWsxCu');
        Assert.AreEqual(65010, TenantWebService."Object ID", 'object id');
        Assert.IsTrue(TenantWebService.Published, 'published');
        Assert.IsTrue(TenantWebService.Get(TenantWebService."Object Type"::Page, 'LtWsxPage'), 'page row');
        Assert.IsTrue(TenantWebService.Get(TenantWebService."Object Type"::Query, 'LtWsxQuery'), 'query row');
    end;
}
