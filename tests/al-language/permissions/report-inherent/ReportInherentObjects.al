// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-inherentpermissions-property
// Scope: in-scope
// Object ids 93750-93767 (reports 93750-93764, table 93765, permission sets 93766, 93767).
// One report per shape and entry point, so no cell runs on an object another cell already loaded (Execute is checked when the session loads an object).

report 93750 "LT RI N Run"
{
    // no property, reached through Run.
    UsageCategory = None;
    UseRequestPage = false;

    dataset
    {
    }

    trigger OnPreReport()
    begin
        Error('LT RI ran');
    end;
}

report 93751 "LT RI N Modal"
{
    // no property, reached through Modal.
    UsageCategory = None;
    UseRequestPage = false;

    dataset
    {
    }

    trigger OnPreReport()
    begin
        Error('LT RI ran');
    end;
}

report 93752 "LT RI N Save"
{
    // no property, reached through Save.
    UsageCategory = None;
    UseRequestPage = false;

    dataset
    {
    }

    trigger OnPreReport()
    begin
        Error('LT RI ran');
    end;
}

report 93753 "LT RI P Run"
{
    // InherentPermissions = X, reached through Run.
    UsageCategory = None;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
    }

    trigger OnPreReport()
    begin
        Error('LT RI ran');
    end;
}

report 93754 "LT RI P Modal"
{
    // InherentPermissions = X, reached through Modal.
    UsageCategory = None;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
    }

    trigger OnPreReport()
    begin
        Error('LT RI ran');
    end;
}

report 93755 "LT RI P Save"
{
    // InherentPermissions = X, reached through Save.
    UsageCategory = None;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
    }

    trigger OnPreReport()
    begin
        Error('LT RI ran');
    end;
}

report 93756 "LT RI E Run"
{
    // InherentEntitlements = X, reached through Run.
    UsageCategory = None;
    UseRequestPage = false;
    InherentEntitlements = X;

    dataset
    {
    }

    trigger OnPreReport()
    begin
        Error('LT RI ran');
    end;
}

report 93757 "LT RI E Modal"
{
    // InherentEntitlements = X, reached through Modal.
    UsageCategory = None;
    UseRequestPage = false;
    InherentEntitlements = X;

    dataset
    {
    }

    trigger OnPreReport()
    begin
        Error('LT RI ran');
    end;
}

report 93758 "LT RI E Save"
{
    // InherentEntitlements = X, reached through Save.
    UsageCategory = None;
    UseRequestPage = false;
    InherentEntitlements = X;

    dataset
    {
    }

    trigger OnPreReport()
    begin
        Error('LT RI ran');
    end;
}

report 93759 "LT RI B Run"
{
    // both, reached through Run.
    UsageCategory = None;
    UseRequestPage = false;
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
    }

    trigger OnPreReport()
    begin
        Error('LT RI ran');
    end;
}

report 93760 "LT RI B Modal"
{
    // both, reached through Modal.
    UsageCategory = None;
    UseRequestPage = false;
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
    }

    trigger OnPreReport()
    begin
        Error('LT RI ran');
    end;
}

report 93761 "LT RI B Save"
{
    // both, reached through Save.
    UsageCategory = None;
    UseRequestPage = false;
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
    }

    trigger OnPreReport()
    begin
        Error('LT RI ran');
    end;
}

report 93762 "LT RI C Run"
{
    // no property, control run with Execute granted, reached through Run.
    UsageCategory = None;
    UseRequestPage = false;

    dataset
    {
    }

    trigger OnPreReport()
    begin
        Error('LT RI ran');
    end;
}

report 93763 "LT RI C Modal"
{
    // no property, control run with Execute granted, reached through Modal.
    UsageCategory = None;
    UseRequestPage = false;

    dataset
    {
    }

    trigger OnPreReport()
    begin
        Error('LT RI ran');
    end;
}

report 93764 "LT RI C Save"
{
    // no property, control run with Execute granted, reached through Save.
    UsageCategory = None;
    UseRequestPage = false;

    dataset
    {
    }

    trigger OnPreReport()
    begin
        Error('LT RI ran');
    end;
}

table 93765 "LT RI Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Data; Blob) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

permissionset 93766 "LT RI No Exec"
{
    Assignable = true;
    Permissions = tabledata "LT RI Row" = RIMD;
}

permissionset 93767 "LT RI Exec"
{
    Assignable = true;
    Permissions =
        tabledata "LT RI Row" = RIMD,
        report "LT RI C Run" = X,
        report "LT RI C Modal" = X,
        report "LT RI C Save" = X;
}
