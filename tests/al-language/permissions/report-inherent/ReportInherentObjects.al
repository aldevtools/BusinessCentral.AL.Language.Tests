// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-inherentpermissions-property
// Scope: in-scope
// Object ids 93750-93795 (reports 93750-93782, table 93790, permission sets 93791-93794, test codeunit 93795).
// One report per group and entry point, so no cell runs on an object another cell already loaded (Execute is checked when the session loads an object).

report 93750 "LT RI AN Run"
{
    // no property, group AN, reached through Run.
    UsageCategory = None;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT RI Row")
        {
        }
    }

    trigger OnPreReport()
    begin
        Error('LT RI ran');
    end;
}

report 93751 "LT RI AN Modal"
{
    // no property, group AN, reached through Modal.
    UsageCategory = None;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT RI Row")
        {
        }
    }

    trigger OnPreReport()
    begin
        Error('LT RI ran');
    end;
}

report 93752 "LT RI AN Save"
{
    // no property, group AN, reached through Save.
    UsageCategory = None;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT RI Row")
        {
        }
    }

    trigger OnPreReport()
    begin
        Error('LT RI ran');
    end;
}

report 93753 "LT RI AP Run"
{
    // InherentPermissions = X, group AP, reached through Run.
    UsageCategory = None;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT RI Row")
        {
        }
    }

    trigger OnPreReport()
    begin
        Error('LT RI ran');
    end;
}

report 93754 "LT RI AP Modal"
{
    // InherentPermissions = X, group AP, reached through Modal.
    UsageCategory = None;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT RI Row")
        {
        }
    }

    trigger OnPreReport()
    begin
        Error('LT RI ran');
    end;
}

report 93755 "LT RI AP Save"
{
    // InherentPermissions = X, group AP, reached through Save.
    UsageCategory = None;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT RI Row")
        {
        }
    }

    trigger OnPreReport()
    begin
        Error('LT RI ran');
    end;
}

report 93756 "LT RI AE Run"
{
    // InherentEntitlements = X, group AE, reached through Run.
    UsageCategory = None;
    UseRequestPage = false;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; "LT RI Row")
        {
        }
    }

    trigger OnPreReport()
    begin
        Error('LT RI ran');
    end;
}

report 93757 "LT RI AE Modal"
{
    // InherentEntitlements = X, group AE, reached through Modal.
    UsageCategory = None;
    UseRequestPage = false;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; "LT RI Row")
        {
        }
    }

    trigger OnPreReport()
    begin
        Error('LT RI ran');
    end;
}

report 93758 "LT RI AE Save"
{
    // InherentEntitlements = X, group AE, reached through Save.
    UsageCategory = None;
    UseRequestPage = false;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; "LT RI Row")
        {
        }
    }

    trigger OnPreReport()
    begin
        Error('LT RI ran');
    end;
}

report 93759 "LT RI AB Run"
{
    // both properties, group AB, reached through Run.
    UsageCategory = None;
    UseRequestPage = false;
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; "LT RI Row")
        {
        }
    }

    trigger OnPreReport()
    begin
        Error('LT RI ran');
    end;
}

report 93760 "LT RI AB Modal"
{
    // both properties, group AB, reached through Modal.
    UsageCategory = None;
    UseRequestPage = false;
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; "LT RI Row")
        {
        }
    }

    trigger OnPreReport()
    begin
        Error('LT RI ran');
    end;
}

report 93761 "LT RI AB Save"
{
    // both properties, group AB, reached through Save.
    UsageCategory = None;
    UseRequestPage = false;
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; "LT RI Row")
        {
        }
    }

    trigger OnPreReport()
    begin
        Error('LT RI ran');
    end;
}

report 93762 "LT RI BN Run"
{
    // no property, group BN, reached through Run.
    UsageCategory = None;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT RI Row")
        {
        }
    }

    trigger OnPreReport()
    begin
        Error('LT RI ran');
    end;
}

report 93763 "LT RI BN Modal"
{
    // no property, group BN, reached through Modal.
    UsageCategory = None;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT RI Row")
        {
        }
    }

    trigger OnPreReport()
    begin
        Error('LT RI ran');
    end;
}

report 93764 "LT RI BN Save"
{
    // no property, group BN, reached through Save.
    UsageCategory = None;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT RI Row")
        {
        }
    }

    trigger OnPreReport()
    begin
        Error('LT RI ran');
    end;
}

report 93765 "LT RI BP Run"
{
    // InherentPermissions = X, group BP, reached through Run.
    UsageCategory = None;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT RI Row")
        {
        }
    }

    trigger OnPreReport()
    begin
        Error('LT RI ran');
    end;
}

report 93766 "LT RI BP Modal"
{
    // InherentPermissions = X, group BP, reached through Modal.
    UsageCategory = None;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT RI Row")
        {
        }
    }

    trigger OnPreReport()
    begin
        Error('LT RI ran');
    end;
}

report 93767 "LT RI BP Save"
{
    // InherentPermissions = X, group BP, reached through Save.
    UsageCategory = None;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT RI Row")
        {
        }
    }

    trigger OnPreReport()
    begin
        Error('LT RI ran');
    end;
}

report 93768 "LT RI BE Run"
{
    // InherentEntitlements = X, group BE, reached through Run.
    UsageCategory = None;
    UseRequestPage = false;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; "LT RI Row")
        {
        }
    }

    trigger OnPreReport()
    begin
        Error('LT RI ran');
    end;
}

report 93769 "LT RI BE Modal"
{
    // InherentEntitlements = X, group BE, reached through Modal.
    UsageCategory = None;
    UseRequestPage = false;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; "LT RI Row")
        {
        }
    }

    trigger OnPreReport()
    begin
        Error('LT RI ran');
    end;
}

report 93770 "LT RI BE Save"
{
    // InherentEntitlements = X, group BE, reached through Save.
    UsageCategory = None;
    UseRequestPage = false;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; "LT RI Row")
        {
        }
    }

    trigger OnPreReport()
    begin
        Error('LT RI ran');
    end;
}

report 93771 "LT RI BB Run"
{
    // both properties, group BB, reached through Run.
    UsageCategory = None;
    UseRequestPage = false;
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; "LT RI Row")
        {
        }
    }

    trigger OnPreReport()
    begin
        Error('LT RI ran');
    end;
}

report 93772 "LT RI BB Modal"
{
    // both properties, group BB, reached through Modal.
    UsageCategory = None;
    UseRequestPage = false;
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; "LT RI Row")
        {
        }
    }

    trigger OnPreReport()
    begin
        Error('LT RI ran');
    end;
}

report 93773 "LT RI BB Save"
{
    // both properties, group BB, reached through Save.
    UsageCategory = None;
    UseRequestPage = false;
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; "LT RI Row")
        {
        }
    }

    trigger OnPreReport()
    begin
        Error('LT RI ran');
    end;
}

report 93774 "LT RI X Run"
{
    // no property, group X, reached through Run.
    UsageCategory = None;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT RI Row")
        {
        }
    }

    trigger OnPreReport()
    begin
        Error('LT RI ran');
    end;
}

report 93775 "LT RI X Modal"
{
    // no property, group X, reached through Modal.
    UsageCategory = None;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT RI Row")
        {
        }
    }

    trigger OnPreReport()
    begin
        Error('LT RI ran');
    end;
}

report 93776 "LT RI X Save"
{
    // no property, group X, reached through Save.
    UsageCategory = None;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT RI Row")
        {
        }
    }

    trigger OnPreReport()
    begin
        Error('LT RI ran');
    end;
}

report 93777 "LT RI C Run"
{
    // no property, group C, reached through Run.
    UsageCategory = None;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT RI Row")
        {
        }
    }

    trigger OnPreReport()
    begin
        Error('LT RI ran');
    end;
}

report 93778 "LT RI C Modal"
{
    // no property, group C, reached through Modal.
    UsageCategory = None;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT RI Row")
        {
        }
    }

    trigger OnPreReport()
    begin
        Error('LT RI ran');
    end;
}

report 93779 "LT RI C Save"
{
    // no property, group C, reached through Save.
    UsageCategory = None;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT RI Row")
        {
        }
    }

    trigger OnPreReport()
    begin
        Error('LT RI ran');
    end;
}

report 93780 "LT RI U Run"
{
    // no property, group U, reached through Run.
    UsageCategory = None;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT RI Row")
        {
        }
    }

    trigger OnPreReport()
    begin
        Error('LT RI ran');
    end;
}

report 93781 "LT RI U Modal"
{
    // no property, group U, reached through Modal.
    UsageCategory = None;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT RI Row")
        {
        }
    }

    trigger OnPreReport()
    begin
        Error('LT RI ran');
    end;
}

report 93782 "LT RI U Save"
{
    // no property, group U, reached through Save.
    UsageCategory = None;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT RI Row")
        {
        }
    }

    trigger OnPreReport()
    begin
        Error('LT RI ran');
    end;
}

table 93790 "LT RI Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Data; Blob) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

permissionset 93791 "LT RI A"
{
    Assignable = true;
    Permissions = tabledata "LT RI Row" = RIMD;
}

permissionset 93792 "LT RI B"
{
    Assignable = true;
    Permissions =
        tabledata "LT RI Row" = RIMD,
        codeunit ReportManagement = X;
}

permissionset 93793 "LT RI X"
{
    Assignable = true;
    Permissions =
        tabledata "LT RI Row" = RIMD,
        report "LT RI X Run" = X,
        report "LT RI X Modal" = X,
        report "LT RI X Save" = X;
}

permissionset 93794 "LT RI C"
{
    Assignable = true;
    Permissions =
        tabledata "LT RI Row" = RIMD,
        codeunit ReportManagement = X,
        report "LT RI C Run" = X,
        report "LT RI C Modal" = X,
        report "LT RI C Save" = X;
}
