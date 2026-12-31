// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-system-tables
// Scope: in-scope. App Package ID and App Runtime Package ID of Field rows across apps: fields a table extension adds, when the
//   extension belongs to a dependency app or the extended table does, and the fields of a dependency app's own table.
// Fixtures used: Probe Observer (codeunit 69160); cross-app fixture A table 61101 (LT BW XA Base); cross-app fixture B table
//   extensions 61110 (fields 61110, 61111, on A's table) and 61388 (field 61389, on Customer); this app's table extension 83950
//   (field 83950, on A's table)
// Probe: from al-runner issues 12731 and 8089. One standalone test app with two dependency apps, BC on Linux 28.5, 2026-12-31.
// What BC did:
//   - A field a table extension adds carries the ids of the AllObj row of that table extension, whichever app owns the extension
//     and the table, read by Get, by a read that filters TableNo and No., and by a scan of the table.
//   - A field a table declares itself reads as the null Guid through Get and through a read that filters TableNo and No.; a scan
//     that filters TableNo only reads the ids of the table's app. A system field reads the table app's ids through Get.
//   - A filter on App Package ID or App Runtime Package ID keeps the fields of that app: its extension fields wherever they are,
//     and, for its own tables, the declared and system fields. A filter on the null Guid keeps none of them.
// Not measured: Windows; an app published other than as a dependency of the test app; a second extension of one app on one
//   table; RecordRef reads; FieldError or Format of these columns.
// BC versions: 27, 28, 29
codeunit 77805 "Field App Pkg Id Cross App"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        APackage: Guid;
        ARuntime: Guid;
        BPackage: Guid;
        BRuntime: Guid;
        MainPackage: Guid;
        MainRuntime: Guid;

    local procedure Init(var Observer: Codeunit "Probe Observer")
    var
        AllObj: Record AllObj;
        ModuleB: ModuleInfo;
    begin
        AllObj.Get(AllObj."Object Type"::Table, 61101);
        APackage := AllObj."App Package ID";
        ARuntime := AllObj."App Runtime Package ID";
        AllObj.Get(AllObj."Object Type"::TableExtension, 61110);
        BPackage := AllObj."App Package ID";
        BRuntime := AllObj."App Runtime Package ID";
        AllObj.Get(AllObj."Object Type"::Codeunit, Codeunit::"Field App Pkg Id Cross App");
        MainPackage := AllObj."App Package ID";
        MainRuntime := AllObj."App Runtime Package ID";
        Observer.Observe('b allobj is module b', Format(NavApp.GetModuleInfo('c87ced6d-11a6-4ad2-87c7-ac10083d0a2f', ModuleB) and (ModuleB.PackageId() = BPackage)));
        Observer.Expect('b allobj is module b', 'Yes');
    end;

    local procedure Who(Id: Guid; A: Guid; B: Guid; Main: Guid): Text
    begin
        case true of
            IsNullGuid(Id):
                exit('null');
            Id = A:
                exit('A');
            Id = B:
                exit('B');
            Id = Main:
                exit('main');
        end;
        exit('other');
    end;

    local procedure Ids(var FieldRec: Record Field): Text
    begin
        exit(Who(FieldRec."App Package ID", APackage, BPackage, MainPackage) + '/' +
          Who(FieldRec."App Runtime Package ID", ARuntime, BRuntime, MainRuntime));
    end;

    local procedure ByGet(TableId: Integer; FieldId: Integer): Text
    var
        FieldRec: Record Field;
    begin
        FieldRec.Get(TableId, FieldId);
        exit(Ids(FieldRec));
    end;

    local procedure ByKeyFilter(TableId: Integer; FieldId: Integer): Text
    var
        FieldRec: Record Field;
    begin
        FieldRec.SetRange(TableNo, TableId);
        FieldRec.SetRange("No.", FieldId);
        FieldRec.FindFirst();
        exit(Ids(FieldRec));
    end;

    local procedure ByScan(TableId: Integer; FieldId: Integer): Text
    var
        FieldRec: Record Field;
    begin
        FieldRec.SetRange(TableNo, TableId);
        if FieldRec.FindSet() then
            repeat
                if FieldRec."No." = FieldId then
                    exit(Ids(FieldRec));
            until FieldRec.Next() = 0;
        exit('not found');
    end;

    local procedure ObserveReads(var Observer: Codeunit "Probe Observer"; Tag: Text; TableId: Integer; FieldId: Integer; Expected: Text)
    begin
        Observer.Observe(Tag + ' get', ByGet(TableId, FieldId));
        Observer.Observe(Tag + ' key filter', ByKeyFilter(TableId, FieldId));
        Observer.Observe(Tag + ' scan', ByScan(TableId, FieldId));
        Observer.Expect(Tag + ' get', Expected);
        Observer.Expect(Tag + ' key filter', Expected);
        Observer.Expect(Tag + ' scan', Expected);
    end;

    local procedure Kept(var FieldRec: Record Field; FieldId: Integer): Text
    var
        One: Record Field;
    begin
        One.CopyFilters(FieldRec);
        One.SetRange("No.", FieldId);
        exit(Format(not One.IsEmpty()));
    end;

    [Test]
    procedure ExtensionFields_CarryTheExtensionAppsIds()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Init(Observer);
        ObserveReads(Observer, 'b ext on a table', 61101, 61110, 'B/B');
        ObserveReads(Observer, 'b ext on base table', Database::Customer, 61389, 'B/B');
        ObserveReads(Observer, 'main ext on a table', 61101, 83950, 'main/main');
        Observer.Verify();
    end;

    [Test]
    procedure DependencyTable_DeclaredAndSystemFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Init(Observer);
        Observer.Observe('declared get', ByGet(61101, 2));
        Observer.Observe('declared key filter', ByKeyFilter(61101, 2));
        Observer.Observe('declared scan', ByScan(61101, 2));
        Observer.Observe('system get', ByGet(61101, 2000000000));
        Observer.Observe('system key filter', ByKeyFilter(61101, 2000000000));
        Observer.Observe('system scan', ByScan(61101, 2000000000));
        Observer.Expect('declared get', 'null/null');
        Observer.Expect('declared key filter', 'null/null');
        Observer.Expect('declared scan', 'A/A');
        Observer.Expect('system get', 'A/A');
        Observer.Expect('system key filter', 'A/A');
        Observer.Expect('system scan', 'A/A');
        Observer.Verify();
    end;

    [Test]
    procedure PackageFilter_KeepsTheFieldsOfThatApp()
    var
        FieldRec: Record Field;
        Observer: Codeunit "Probe Observer";
    begin
        Init(Observer);
        FieldRec.SetRange(TableNo, 61101);
        FieldRec.SetRange("App Package ID", BPackage);
        Observer.Observe('b package on a table', Kept(FieldRec, 61110) + Kept(FieldRec, 61111) + Kept(FieldRec, 2) + Kept(FieldRec, 83950) + Kept(FieldRec, 2000000000));
        Observer.Expect('b package on a table', 'YesYesNoNoNo');
        FieldRec.SetRange("App Package ID", APackage);
        Observer.Observe('a package on a table', Kept(FieldRec, 61110) + Kept(FieldRec, 61111) + Kept(FieldRec, 2) + Kept(FieldRec, 83950) + Kept(FieldRec, 2000000000));
        Observer.Expect('a package on a table', 'NoNoYesNoYes');
        FieldRec.SetFilter("App Package ID", '<>%1', APackage);
        Observer.Observe('not a package on a table', Kept(FieldRec, 61110) + Kept(FieldRec, 61111) + Kept(FieldRec, 2) + Kept(FieldRec, 83950) + Kept(FieldRec, 2000000000));
        Observer.Expect('not a package on a table', 'YesYesNoYesNo');

        FieldRec.SetRange("App Package ID");
        FieldRec.SetRange("App Runtime Package ID", BRuntime);
        Observer.Observe('b runtime on a table', Kept(FieldRec, 61110) + Kept(FieldRec, 61111) + Kept(FieldRec, 2) + Kept(FieldRec, 83950) + Kept(FieldRec, 2000000000));
        Observer.Expect('b runtime on a table', 'YesYesNoNoNo');

        FieldRec.Reset();
        FieldRec.SetRange(TableNo, Database::Customer);
        FieldRec.SetRange("App Package ID", BPackage);
        Observer.Observe('b package on base table', Kept(FieldRec, 61389) + Kept(FieldRec, 1));
        Observer.Expect('b package on base table', 'YesNo');
        Observer.Verify();
    end;

    [Test]
    procedure PackageFilter_NoTableNo_ReachesBothTables()
    var
        FieldRec: Record Field;
        Observer: Codeunit "Probe Observer";
        SawOnATable: Boolean;
        SawOnCustomer: Boolean;
        SawPlatform: Boolean;
    begin
        Init(Observer);
        FieldRec.SetRange("App Package ID", BPackage);
        FieldRec.SetRange(Class, FieldRec.Class::Normal);
        if FieldRec.FindSet() then
            repeat
                if (FieldRec.TableNo = 61101) and (FieldRec."No." = 61110) then
                    SawOnATable := true;
                if (FieldRec.TableNo = Database::Customer) and (FieldRec."No." = 61389) then
                    SawOnCustomer := true;
                if FieldRec.TableNo >= 2000000000 then
                    SawPlatform := true;
            until FieldRec.Next() = 0;
        Observer.Observe('b field on a table', Format(SawOnATable));
        Observer.Observe('b field on customer', Format(SawOnCustomer));
        Observer.Observe('platform row', Format(SawPlatform));
        Observer.Expect('b field on a table', 'Yes');
        Observer.Expect('b field on customer', 'Yes');
        Observer.Expect('platform row', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure NullFilter_KeepsNoDeclaredField()
    var
        FieldRec: Record Field;
        Observer: Codeunit "Probe Observer";
        NullId: Guid;
    begin
        Init(Observer);
        FieldRec.SetRange(TableNo, 61101);
        FieldRec.SetRange("App Package ID", NullId);
        Observer.Observe('a table rows with null package', Format(FieldRec.Count()));
        FieldRec.SetRange(TableNo, Database::Customer);
        FieldRec.SetRange("No.", 1);
        Observer.Observe('customer field 1 with null package', Format(FieldRec.Count()));
        Observer.Expect('a table rows with null package', '0');
        Observer.Expect('customer field 1 with null package', '0');
        Observer.Verify();
    end;
}
