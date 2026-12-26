// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-permissions-property
// Scope: in-scope
// Fixtures used: tests/al-language/objects/permissionset/properties/permissions/PermErrorAppName.al (the tests). A table and a codeunit that do one operation on a record reference.
// Probe: al-runner permission error text, "which app name does BC print"; see PermErrorAppName.al.
// BC versions: 27, 28, 29
// local object: a table and a codeunit of this app are what the permission error names (standing rule 2).

table 99680 "LT PEN B Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Code[10]) { }
        field(2; Val; Text[30]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

// Runs one operation on the record reference it gets, so the operation is done by code of this app.
codeunit 99681 "LT PEN B Ops"
{
    procedure Exec(var R: RecordRef; Op: Integer)
    begin
        case Op of
            1:
                R.FindFirst();
            2:
                R.Insert();
            3:
                R.Modify();
            4:
                R.Delete();
        end;
    end;
}
