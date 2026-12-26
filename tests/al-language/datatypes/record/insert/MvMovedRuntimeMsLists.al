// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-movedto-property
// Scope: in-scope
// Fixtures used: "LT MVR List Reader" (codeunit 56908)
// Probe: al-runner corpus bump probe. Microsoft's eight tables that moved from Base Application to Business Foundation: every list row names
//   Business Foundation, and Base Application's package holds none of them. Fields 5900 and 5901 of "Reason Code" are
//   the exception: their rows name Base Application's package.
// BC versions: 27, 28, 29 (values measured on BC 28.5)

codeunit 56907 "LT MVR MS List Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure Table230_ListRowsNameBusinessFoundation()
    var
        Reader: Codeunit "LT MVR List Reader";
    begin
        Assert.AreEqual('[TableData|Source Code|Business Foundation][Table|Source Code|Business Foundation]', Reader.Rows('AllObj', 230), 'AllObj');
        Assert.AreEqual('[TableData|Source Code|Source Code|Normal|Business Foundation|Business Foundation][Table|Source Code|Source Code|Normal|Business Foundation|Business Foundation]', Reader.Rows('WithCaption', 230), 'AllObjWithCaption');
        Assert.AreEqual('[Source Code|Source Code|No|Business Foundation]', Reader.Rows('TableMeta', 230), 'Table Metadata');
    end;

    [Test]
    procedure Table231_ListRowsNameBusinessFoundation()
    var
        Reader: Codeunit "LT MVR List Reader";
    begin
        Assert.AreEqual('[TableData|Reason Code|Business Foundation][Table|Reason Code|Business Foundation]', Reader.Rows('AllObj', 231), 'AllObj');
        Assert.AreEqual('[TableData|Reason Code|Reason Code|Normal|Business Foundation|Business Foundation][Table|Reason Code|Reason Code|Normal|Business Foundation|Business Foundation]', Reader.Rows('WithCaption', 231), 'AllObjWithCaption');
        Assert.AreEqual('[Reason Code|Reason Code|No|Business Foundation]', Reader.Rows('TableMeta', 231), 'Table Metadata');
    end;

    [Test]
    procedure Table242_ListRowsNameBusinessFoundation()
    var
        Reader: Codeunit "LT MVR List Reader";
    begin
        Assert.AreEqual('[TableData|Source Code Setup|Business Foundation][Table|Source Code Setup|Business Foundation]', Reader.Rows('AllObj', 242), 'AllObj');
        Assert.AreEqual('[TableData|Source Code Setup|Source Code Setup|Normal|Business Foundation|Business Foundation][Table|Source Code Setup|Source Code Setup|Normal|Business Foundation|Business Foundation]', Reader.Rows('WithCaption', 242), 'AllObjWithCaption');
        Assert.AreEqual('[Source Code Setup|Source Code Setup|No|Business Foundation]', Reader.Rows('TableMeta', 242), 'Table Metadata');
    end;

    [Test]
    procedure Table308_ListRowsNameBusinessFoundation()
    var
        Reader: Codeunit "LT MVR List Reader";
    begin
        Assert.AreEqual('[TableData|No. Series|Business Foundation][Table|No. Series|Business Foundation]', Reader.Rows('AllObj', 308), 'AllObj');
        Assert.AreEqual('[TableData|No. Series|No. Series|Normal|Business Foundation|Business Foundation][Table|No. Series|No. Series|Normal|Business Foundation|Business Foundation]', Reader.Rows('WithCaption', 308), 'AllObjWithCaption');
        Assert.AreEqual('[No. Series|No. Series|No|Business Foundation]', Reader.Rows('TableMeta', 308), 'Table Metadata');
    end;

    [Test]
    procedure Table309_ListRowsNameBusinessFoundation()
    var
        Reader: Codeunit "LT MVR List Reader";
    begin
        Assert.AreEqual('[TableData|No. Series Line|Business Foundation][Table|No. Series Line|Business Foundation]', Reader.Rows('AllObj', 309), 'AllObj');
        Assert.AreEqual('[TableData|No. Series Line|No. Series Line|Normal|Business Foundation|Business Foundation][Table|No. Series Line|No. Series Line|Normal|Business Foundation|Business Foundation]', Reader.Rows('WithCaption', 309), 'AllObjWithCaption');
        Assert.AreEqual('[No. Series Line|No. Series Line|No|Business Foundation]', Reader.Rows('TableMeta', 309), 'Table Metadata');
    end;

    [Test]
    procedure Table310_ListRowsNameBusinessFoundation()
    var
        Reader: Codeunit "LT MVR List Reader";
    begin
        Assert.AreEqual('[TableData|No. Series Relationship|Business Foundation][Table|No. Series Relationship|Business Foundation]', Reader.Rows('AllObj', 310), 'AllObj');
        Assert.AreEqual('[TableData|No. Series Relationship|No. Series Relationship|Normal|Business Foundation|Business Foundation][Table|No. Series Relationship|No. Series Relationship|Normal|Business Foundation|Business Foundation]', Reader.Rows('WithCaption', 310), 'AllObjWithCaption');
        Assert.AreEqual('[No. Series Relationship|No. Series Relationship|No|Business Foundation]', Reader.Rows('TableMeta', 310), 'Table Metadata');
    end;

    [Test]
    procedure Table1263_ListRowsNameBusinessFoundation()
    var
        Reader: Codeunit "LT MVR List Reader";
    begin
        Assert.AreEqual('[TableData|No. Series Tenant|Business Foundation][Table|No. Series Tenant|Business Foundation]', Reader.Rows('AllObj', 1263), 'AllObj');
        Assert.AreEqual('[TableData|No. Series Tenant|No. Series Tenant|Normal|Business Foundation|Business Foundation][Table|No. Series Tenant|No. Series Tenant|Normal|Business Foundation|Business Foundation]', Reader.Rows('WithCaption', 1263), 'AllObjWithCaption');
        Assert.AreEqual('[No. Series Tenant|No. Series Tenant|No|Business Foundation]', Reader.Rows('TableMeta', 1263), 'Table Metadata');
    end;

    [Test]
    procedure Table6635_ListRowsNameBusinessFoundation()
    var
        Reader: Codeunit "LT MVR List Reader";
    begin
        Assert.AreEqual('[TableData|Return Reason|Business Foundation][Table|Return Reason|Business Foundation]', Reader.Rows('AllObj', 6635), 'AllObj');
        Assert.AreEqual('[TableData|Return Reason|Return Reason|Normal|Business Foundation|Business Foundation][Table|Return Reason|Return Reason|Normal|Business Foundation|Business Foundation]', Reader.Rows('WithCaption', 6635), 'AllObjWithCaption');
        Assert.AreEqual('[Return Reason|Return Reason|No|Business Foundation]', Reader.Rows('TableMeta', 6635), 'Table Metadata');
    end;

    [Test]
    procedure Table231_FieldAndKeyRowsNameBusinessFoundation()
    var
        FieldRec: Record Field;
        KeyRec: Record "Key";
        Info: ModuleInfo;
        Base: ModuleInfo;
    begin
        NavApp.GetModuleInfo('f3552374-a1f2-4356-848e-196002525837', Info);
        FieldRec.SetRange(TableNo, 231);
        Assert.IsFalse(FieldRec.IsEmpty(), 'field rows');
        FieldRec.SetFilter("App Package ID", '<>%1', Info.PackageId());
        NavApp.GetModuleInfo('437dbf0e-84ff-417a-965d-ed2bb9650972', Base);
        Assert.AreEqual(2, FieldRec.Count(), 'field rows of another package');
        FieldRec.SetRange("App Package ID", Base.PackageId());
        FieldRec.SetRange("No.", 5900, 5901);
        Assert.AreEqual(2, FieldRec.Count(), 'fields 5900 and 5901 in Base Application''s package');
        KeyRec.SetRange(TableNo, 231);
        Assert.IsFalse(KeyRec.IsEmpty(), 'key rows');
        #if BC28PLUS
        KeyRec.SetFilter("Source App ID", '<>%1', Info.Id());
        Assert.AreEqual(0, KeyRec.Count(), 'key rows of another app');
        #endif
    end;

    [Test]
    procedure Table308_FieldAndKeyRowsNameBusinessFoundation()
    var
        FieldRec: Record Field;
        KeyRec: Record "Key";
        Info: ModuleInfo;
    begin
        NavApp.GetModuleInfo('f3552374-a1f2-4356-848e-196002525837', Info);
        FieldRec.SetRange(TableNo, 308);
        Assert.IsFalse(FieldRec.IsEmpty(), 'field rows');
        FieldRec.SetFilter("App Package ID", '<>%1', Info.PackageId());
        Assert.AreEqual(0, FieldRec.Count(), 'field rows of another package');
        KeyRec.SetRange(TableNo, 308);
        Assert.IsFalse(KeyRec.IsEmpty(), 'key rows');
        #if BC28PLUS
        KeyRec.SetFilter("Source App ID", '<>%1', Info.Id());
        Assert.AreEqual(0, KeyRec.Count(), 'key rows of another app');
        #endif
    end;

    [Test]
    procedure Table1263_FieldAndKeyRowsNameBusinessFoundation()
    var
        FieldRec: Record Field;
        KeyRec: Record "Key";
        Info: ModuleInfo;
    begin
        NavApp.GetModuleInfo('f3552374-a1f2-4356-848e-196002525837', Info);
        FieldRec.SetRange(TableNo, 1263);
        Assert.IsFalse(FieldRec.IsEmpty(), 'field rows');
        FieldRec.SetFilter("App Package ID", '<>%1', Info.PackageId());
        Assert.AreEqual(0, FieldRec.Count(), 'field rows of another package');
        KeyRec.SetRange(TableNo, 1263);
        Assert.IsFalse(KeyRec.IsEmpty(), 'key rows');
        #if BC28PLUS
        KeyRec.SetFilter("Source App ID", '<>%1', Info.Id());
        Assert.AreEqual(0, KeyRec.Count(), 'key rows of another app');
        #endif
    end;

    [Test]
    procedure MovedTableRows_InBaseApplicationPackage()
    var
        AllObj: Record AllObj;
        AllObjCap: Record AllObjWithCaption;
        Info: ModuleInfo;
    begin
        NavApp.GetModuleInfo('437dbf0e-84ff-417a-965d-ed2bb9650972', Info);
        AllObj.SetRange("App Package ID", Info.PackageId());
        AllObj.SetFilter("Object ID", '230|231|242|308|309|310|1263|6635');
        AllObj.SetRange("Object Type", AllObj."Object Type"::Table);
        Assert.AreEqual(0, AllObj.Count(), 'AllObj Table rows');
        AllObj.SetRange("Object Type", AllObj."Object Type"::TableData);
        Assert.AreEqual(0, AllObj.Count(), 'AllObj TableData rows');
        AllObjCap.SetRange("App Package ID", Info.PackageId());
        AllObjCap.SetFilter("Object ID", '230|231|242|308|309|310|1263|6635');
        AllObjCap.SetRange("Object Type", AllObjCap."Object Type"::Table);
        Assert.AreEqual(0, AllObjCap.Count(), 'AllObjWithCaption Table rows');
    end;

    [Test]
    procedure MovedTableRows_InBusinessFoundationPackage()
    var
        AllObj: Record AllObj;
        AllObjCap: Record AllObjWithCaption;
        Info: ModuleInfo;
    begin
        NavApp.GetModuleInfo('f3552374-a1f2-4356-848e-196002525837', Info);
        AllObj.SetRange("App Package ID", Info.PackageId());
        AllObj.SetFilter("Object ID", '230|231|242|308|309|310|1263|6635');
        AllObj.SetRange("Object Type", AllObj."Object Type"::Table);
        Assert.AreEqual(8, AllObj.Count(), 'AllObj Table rows');
        AllObj.SetRange("Object Type", AllObj."Object Type"::TableData);
        Assert.AreEqual(8, AllObj.Count(), 'AllObj TableData rows');
        AllObjCap.SetRange("App Package ID", Info.PackageId());
        AllObjCap.SetFilter("Object ID", '230|231|242|308|309|310|1263|6635');
        AllObjCap.SetRange("Object Type", AllObjCap."Object Type"::Table);
        Assert.AreEqual(8, AllObjCap.Count(), 'AllObjWithCaption Table rows');
    end;
}
