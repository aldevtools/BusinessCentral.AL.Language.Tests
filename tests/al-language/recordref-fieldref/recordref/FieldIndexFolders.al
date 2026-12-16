// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-fieldindex-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160, support app); own tables 55708 and 55718, their table extensions 55709 to 55712 and 55719 to 55721 in the folder
//   FieldIndexFolders, test codeunit 55717.
// local object: the files the table extensions are in are what the tests measure.
// Probe (AL Runner issue 10886): in which order does RecordRef.FieldIndex(n) list the fields of table extensions whose files are in different folders, or whose names
//   differ in upper and lower case? A companion of FieldIndexKeyOrder.al of corpus pull request 2321: there the extensions go by the name of the file and then by
//   the place in it, measured with three files of one folder.
// Each cell reads FieldCount (count) and the Number of FieldIndex(1) to FieldIndex(FieldCount), joined by commas (order). Each extension adds one field.
// Folders: the candidate rules, each with another result after field 1:
//   the whole path                            a/Ext3, a/sub/Ext2, aa, b/Ext1    55716,55715,55714,55713
//   the files of a folder before its folders  aa, a/Ext3, a/sub/Ext2, b/Ext1    55714,55716,55715,55713
//   one level of folders after the other      aa, a/Ext3, b/Ext1, a/sub/Ext2    55714,55716,55713,55715
//   the name of the file without its folder   aa, b/Ext1, a/sub/Ext2, a/Ext3    55714,55713,55715,55716
//   the object id                             a/sub/Ext2, b/Ext1, a/Ext3, aa    55715,55713,55716,55714
//   the name of the extension                 a/sub/Ext2, aa, b/Ext1, a/Ext3    55715,55714,55713,55716
//   the field number                          b/Ext1, aa, a/sub/Ext2, a/Ext3    55713,55714,55715,55716
// FileCase: the files Beta.al, alpha.al and gamma.al:
//   the name, upper and lower case alike      alpha, Beta, gamma                55724,55722,55723
//   the name by its character codes           Beta, alpha, gamma                55722,55724,55723
//   the object id                             gamma, alpha, Beta                55723,55724,55722
//   the name of the extension                 gamma, Beta, alpha                55723,55722,55724
//   the field number                          Beta, gamma, alpha                55722,55723,55724
// PREDICTED, not confirmed by a green run: the first rule of each list. There is no measurement behind either.
// Not measured: a folder and a file whose names differ in upper and lower case only, names with other characters than letters and digits.
// BC versions: 27, 28, 29 by CI

table 55708 "LT FXF Folders"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 55718 "LT FXF Case"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 55717 "LT FXF Extension Folder Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure CheckOrder(TableNo: Integer; ExpectedCount: Text; ExpectedOrder: Text)
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        Numbers: Text;
        i: Integer;
    begin
        RR.Open(TableNo);
        for i := 1 to RR.FieldCount() do begin
            if i > 1 then
                Numbers += ',';
            Numbers += Format(RR.FieldIndex(i).Number(), 0, 9);
        end;
        Observer.Observe('count', Format(RR.FieldCount(), 0, 9));
        Observer.Observe('order', Numbers);
        Observer.Expect('count', ExpectedCount);
        Observer.Expect('order', ExpectedOrder);
        Observer.Verify();
    end;

    // Four table extensions in the folders a, a/sub and b and beside them.
    [Test]
    procedure Order_Folders()
    begin
        CheckOrder(Database::"LT FXF Folders", '5', '1,55716,55715,55714,55713');
    end;

    // Three table extensions in one folder; the name of one file starts with a capital letter.
    [Test]
    procedure Order_FileCase()
    begin
        CheckOrder(Database::"LT FXF Case", '4', '1,55724,55722,55723');
    end;
}
