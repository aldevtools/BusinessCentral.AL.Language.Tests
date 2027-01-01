// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-fieldindex-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160, support app); own tables 55708, 55718, 55725 and 55726, their table extensions 55709 to 55712, 55719 to 55721 and
//   55727 to 55729 and 55731 to 55737 in the folder FieldIndexFolders, test codeunit 55717.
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
// Chars: the files N.al, N.a.al, N-a.al, N1.al, Na.al and N_a.al of one folder, shown without .al:
//   one string, capital letters by code  N-a, N.a, N, N1, Na, N_a                 55744,55739,55742,55738,55743,55740
//   one string, small letters by code    N-a, N.a, N, N1, N_a, Na                 55744,55739,55742,55738,55740,55743
//   a language order (_ before - and .)  N_a, N-a, N.a, N, N1, Na                 55740,55744,55739,55742,55738,55743
//   the first, without the .al           N, N-a, N.a, N1, Na, N_a                 55742,55744,55739,55738,55743,55740
//   the object id                        N, N-a, Na, N1, N_a, N.a                 55742,55744,55743,55738,55740,55739
//   the name of the extension            Na, N.a, N_a, N, N1, N-a                 55743,55739,55740,55742,55738,55744
//   the field number                     N1, N.a, N_a, N, Na, N-a                 55738,55739,55740,55742,55743,55744
// Parts: the files a.al, datatypes/recordref/fieldindex/FieldIndexFolders/parts/a/X.al, datatypes/recordref/fieldindex/FieldIndexFolders/parts/a-b/X.al and datatypes/recordref/fieldindex/FieldIndexFolders/parts/a1/X.al, shown without .al:
//   the path as one string               a-b/X, a, a/X, a1/X                    55747,55745,55748,55746
//   one string with \ between folders    a-b/X, a, a1/X, a/X                    55747,55745,55746,55748
//   part by part                         a/X, a-b/X, a, a1/X                    55748,55747,55745,55746
//   the object id                        a/X, a1/X, a-b/X, a                    55748,55746,55747,55745
//   the name of the extension            a, a1/X, a/X, a-b/X                    55745,55746,55748,55747
//   the field number                     a, a1/X, a-b/X, a/X                    55745,55746,55747,55748
// MEASURED, the same on 27.5, 28.5 and 29.0 (run 49895300176): the first rule of each list, so the path as one string with its letters as capitals.
// Not measured: a space in the name of a file, a folder and a file whose names differ in upper and lower case only, letters outside a to z, an app compiled on Windows.
// Names: the tests keep the short probe names of FieldIndexKeyOrder.al (Order_<cell>); the CLAIM line of each test states its claim and outcome.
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

table 55725 "LT FXF Chars"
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

table 55726 "LT FXF Parts"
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
    // CLAIM: the table extensions go by the whole path of their file (a/Ext3, a/sub/Ext2, aa, b/Ext1), not by folder level, file name, id or field number:
    //   FieldCount is 5 and FieldIndex(1) to FieldIndex(5) give the fields 1, 55716, 55715, 55714, 55713.
    begin
        CheckOrder(Database::"LT FXF Folders", '5', '1,55716,55715,55714,55713');
    end;

    // Three table extensions in one folder; the name of one file starts with a capital letter.
    [Test]
    procedure Order_FileCase()
    // CLAIM: upper and lower case of a file name count alike (alpha, Beta, gamma):
    //   FieldCount is 4 and FieldIndex(1) to FieldIndex(4) give the fields 1, 55724, 55722, 55723.
    begin
        CheckOrder(Database::"LT FXF Case", '4', '1,55724,55722,55723');
    end;

    // Six table extensions in one folder; the names of the files differ in a dash, a dot, a digit, a letter or an underscore.
    [Test]
    procedure Order_Characters()
    // CLAIM: the file names go by the codes of their characters with letters as capitals, the .al included (N-a, N.a, N, N1, Na, N_a):
    //   FieldCount is 7 and FieldIndex(1) to FieldIndex(7) give the fields 1, 55744, 55739, 55742, 55738, 55743, 55740.
    begin
        CheckOrder(Database::"LT FXF Chars", '7', '1,55744,55739,55742,55738,55743,55740');
    end;

    // Folders and a file whose names begin alike: the characters - and . come before /, so the path as one string is not the order part by part.
    [Test]
    procedure Order_PathParts()
    // CLAIM: the path counts as one string with / between the folders, not part by part (a-b/X, a, a/X, a1/X):
    //   FieldCount is 5 and FieldIndex(1) to FieldIndex(5) give the fields 1, 55747, 55745, 55748, 55746.
    begin
        CheckOrder(Database::"LT FXF Parts", '5', '1,55747,55745,55748,55746');
    end;
}
