// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-inherentpermissions-property
// Scope: in-scope
// Object ids 93750-93795 (reports 93750-93776, tables 93789, 93790, permission sets 93791, 93792, test codeunit 93795).
// One report per group and entry point, so no cell runs on an object another cell already loaded (Execute is checked when the session loads an object).

report 93750 "LT RI AN Run"
{
    // no property, group AN, reached through Run.
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = LtRiANRun;

    dataset
    {
        dataitem(Row; "LT RI Row")
        {
            column(AmNum; Id)
            {
            }
            column(AmReq; ReqText)
            {
            }
            column(AmMark; 'AMMARK')
            {
            }
        }
    }

    rendering
    {
        layout(LtRiANRun)
        {
            Type = RDLC;
            LayoutFile = './reports/layouts-saveas/LtAmRdlcText.rdlc';
        }
    }

    var
        ReqText: Text;

    trigger OnPreReport()
    var
        Log: Record "LT RI Log";
    begin
        Log.Name := 'LT RI AN Run';
        Log.Insert();
    end;
}

report 93751 "LT RI AN Modal"
{
    // no property, group AN, reached through Modal.
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = LtRiANModal;

    dataset
    {
        dataitem(Row; "LT RI Row")
        {
            column(AmNum; Id)
            {
            }
            column(AmReq; ReqText)
            {
            }
            column(AmMark; 'AMMARK')
            {
            }
        }
    }

    rendering
    {
        layout(LtRiANModal)
        {
            Type = RDLC;
            LayoutFile = './reports/layouts-saveas/LtAmRdlcText.rdlc';
        }
    }

    var
        ReqText: Text;

    trigger OnPreReport()
    var
        Log: Record "LT RI Log";
    begin
        Log.Name := 'LT RI AN Modal';
        Log.Insert();
    end;
}

report 93752 "LT RI AN Save"
{
    // no property, group AN, reached through Save.
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = LtRiANSave;

    dataset
    {
        dataitem(Row; "LT RI Row")
        {
            column(AmNum; Id)
            {
            }
            column(AmReq; ReqText)
            {
            }
            column(AmMark; 'AMMARK')
            {
            }
        }
    }

    rendering
    {
        layout(LtRiANSave)
        {
            Type = RDLC;
            LayoutFile = './reports/layouts-saveas/LtAmRdlcText.rdlc';
        }
    }

    var
        ReqText: Text;

    trigger OnPreReport()
    var
        Log: Record "LT RI Log";
    begin
        Log.Name := 'LT RI AN Save';
        Log.Insert();
    end;
}

report 93753 "LT RI AP Run"
{
    // InherentPermissions = X, group AP, reached through Run.
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = LtRiAPRun;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT RI Row")
        {
            column(AmNum; Id)
            {
            }
            column(AmReq; ReqText)
            {
            }
            column(AmMark; 'AMMARK')
            {
            }
        }
    }

    rendering
    {
        layout(LtRiAPRun)
        {
            Type = RDLC;
            LayoutFile = './reports/layouts-saveas/LtAmRdlcText.rdlc';
        }
    }

    var
        ReqText: Text;

    trigger OnPreReport()
    var
        Log: Record "LT RI Log";
    begin
        Log.Name := 'LT RI AP Run';
        Log.Insert();
    end;
}

report 93754 "LT RI AP Modal"
{
    // InherentPermissions = X, group AP, reached through Modal.
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = LtRiAPModal;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT RI Row")
        {
            column(AmNum; Id)
            {
            }
            column(AmReq; ReqText)
            {
            }
            column(AmMark; 'AMMARK')
            {
            }
        }
    }

    rendering
    {
        layout(LtRiAPModal)
        {
            Type = RDLC;
            LayoutFile = './reports/layouts-saveas/LtAmRdlcText.rdlc';
        }
    }

    var
        ReqText: Text;

    trigger OnPreReport()
    var
        Log: Record "LT RI Log";
    begin
        Log.Name := 'LT RI AP Modal';
        Log.Insert();
    end;
}

report 93755 "LT RI AP Save"
{
    // InherentPermissions = X, group AP, reached through Save.
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = LtRiAPSave;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT RI Row")
        {
            column(AmNum; Id)
            {
            }
            column(AmReq; ReqText)
            {
            }
            column(AmMark; 'AMMARK')
            {
            }
        }
    }

    rendering
    {
        layout(LtRiAPSave)
        {
            Type = RDLC;
            LayoutFile = './reports/layouts-saveas/LtAmRdlcText.rdlc';
        }
    }

    var
        ReqText: Text;

    trigger OnPreReport()
    var
        Log: Record "LT RI Log";
    begin
        Log.Name := 'LT RI AP Save';
        Log.Insert();
    end;
}

report 93756 "LT RI AE Run"
{
    // InherentEntitlements = X, group AE, reached through Run.
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = LtRiAERun;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; "LT RI Row")
        {
            column(AmNum; Id)
            {
            }
            column(AmReq; ReqText)
            {
            }
            column(AmMark; 'AMMARK')
            {
            }
        }
    }

    rendering
    {
        layout(LtRiAERun)
        {
            Type = RDLC;
            LayoutFile = './reports/layouts-saveas/LtAmRdlcText.rdlc';
        }
    }

    var
        ReqText: Text;

    trigger OnPreReport()
    var
        Log: Record "LT RI Log";
    begin
        Log.Name := 'LT RI AE Run';
        Log.Insert();
    end;
}

report 93757 "LT RI AE Modal"
{
    // InherentEntitlements = X, group AE, reached through Modal.
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = LtRiAEModal;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; "LT RI Row")
        {
            column(AmNum; Id)
            {
            }
            column(AmReq; ReqText)
            {
            }
            column(AmMark; 'AMMARK')
            {
            }
        }
    }

    rendering
    {
        layout(LtRiAEModal)
        {
            Type = RDLC;
            LayoutFile = './reports/layouts-saveas/LtAmRdlcText.rdlc';
        }
    }

    var
        ReqText: Text;

    trigger OnPreReport()
    var
        Log: Record "LT RI Log";
    begin
        Log.Name := 'LT RI AE Modal';
        Log.Insert();
    end;
}

report 93758 "LT RI AE Save"
{
    // InherentEntitlements = X, group AE, reached through Save.
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = LtRiAESave;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; "LT RI Row")
        {
            column(AmNum; Id)
            {
            }
            column(AmReq; ReqText)
            {
            }
            column(AmMark; 'AMMARK')
            {
            }
        }
    }

    rendering
    {
        layout(LtRiAESave)
        {
            Type = RDLC;
            LayoutFile = './reports/layouts-saveas/LtAmRdlcText.rdlc';
        }
    }

    var
        ReqText: Text;

    trigger OnPreReport()
    var
        Log: Record "LT RI Log";
    begin
        Log.Name := 'LT RI AE Save';
        Log.Insert();
    end;
}

report 93759 "LT RI AB Run"
{
    // both properties, group AB, reached through Run.
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = LtRiABRun;
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; "LT RI Row")
        {
            column(AmNum; Id)
            {
            }
            column(AmReq; ReqText)
            {
            }
            column(AmMark; 'AMMARK')
            {
            }
        }
    }

    rendering
    {
        layout(LtRiABRun)
        {
            Type = RDLC;
            LayoutFile = './reports/layouts-saveas/LtAmRdlcText.rdlc';
        }
    }

    var
        ReqText: Text;

    trigger OnPreReport()
    var
        Log: Record "LT RI Log";
    begin
        Log.Name := 'LT RI AB Run';
        Log.Insert();
    end;
}

report 93760 "LT RI AB Modal"
{
    // both properties, group AB, reached through Modal.
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = LtRiABModal;
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; "LT RI Row")
        {
            column(AmNum; Id)
            {
            }
            column(AmReq; ReqText)
            {
            }
            column(AmMark; 'AMMARK')
            {
            }
        }
    }

    rendering
    {
        layout(LtRiABModal)
        {
            Type = RDLC;
            LayoutFile = './reports/layouts-saveas/LtAmRdlcText.rdlc';
        }
    }

    var
        ReqText: Text;

    trigger OnPreReport()
    var
        Log: Record "LT RI Log";
    begin
        Log.Name := 'LT RI AB Modal';
        Log.Insert();
    end;
}

report 93761 "LT RI AB Save"
{
    // both properties, group AB, reached through Save.
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = LtRiABSave;
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; "LT RI Row")
        {
            column(AmNum; Id)
            {
            }
            column(AmReq; ReqText)
            {
            }
            column(AmMark; 'AMMARK')
            {
            }
        }
    }

    rendering
    {
        layout(LtRiABSave)
        {
            Type = RDLC;
            LayoutFile = './reports/layouts-saveas/LtAmRdlcText.rdlc';
        }
    }

    var
        ReqText: Text;

    trigger OnPreReport()
    var
        Log: Record "LT RI Log";
    begin
        Log.Name := 'LT RI AB Save';
        Log.Insert();
    end;
}

report 93762 "LT RI CN Run"
{
    // no property, group CN, reached through Run.
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = LtRiCNRun;

    dataset
    {
        dataitem(Row; "LT RI Row")
        {
            column(AmNum; Id)
            {
            }
            column(AmReq; ReqText)
            {
            }
            column(AmMark; 'AMMARK')
            {
            }
        }
    }

    rendering
    {
        layout(LtRiCNRun)
        {
            Type = RDLC;
            LayoutFile = './reports/layouts-saveas/LtAmRdlcText.rdlc';
        }
    }

    var
        ReqText: Text;

    trigger OnPreReport()
    var
        Log: Record "LT RI Log";
    begin
        Log.Name := 'LT RI CN Run';
        Log.Insert();
    end;
}

report 93763 "LT RI CN Modal"
{
    // no property, group CN, reached through Modal.
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = LtRiCNModal;

    dataset
    {
        dataitem(Row; "LT RI Row")
        {
            column(AmNum; Id)
            {
            }
            column(AmReq; ReqText)
            {
            }
            column(AmMark; 'AMMARK')
            {
            }
        }
    }

    rendering
    {
        layout(LtRiCNModal)
        {
            Type = RDLC;
            LayoutFile = './reports/layouts-saveas/LtAmRdlcText.rdlc';
        }
    }

    var
        ReqText: Text;

    trigger OnPreReport()
    var
        Log: Record "LT RI Log";
    begin
        Log.Name := 'LT RI CN Modal';
        Log.Insert();
    end;
}

report 93764 "LT RI CN Save"
{
    // no property, group CN, reached through Save.
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = LtRiCNSave;

    dataset
    {
        dataitem(Row; "LT RI Row")
        {
            column(AmNum; Id)
            {
            }
            column(AmReq; ReqText)
            {
            }
            column(AmMark; 'AMMARK')
            {
            }
        }
    }

    rendering
    {
        layout(LtRiCNSave)
        {
            Type = RDLC;
            LayoutFile = './reports/layouts-saveas/LtAmRdlcText.rdlc';
        }
    }

    var
        ReqText: Text;

    trigger OnPreReport()
    var
        Log: Record "LT RI Log";
    begin
        Log.Name := 'LT RI CN Save';
        Log.Insert();
    end;
}

report 93765 "LT RI CP Run"
{
    // InherentPermissions = X, group CP, reached through Run.
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = LtRiCPRun;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT RI Row")
        {
            column(AmNum; Id)
            {
            }
            column(AmReq; ReqText)
            {
            }
            column(AmMark; 'AMMARK')
            {
            }
        }
    }

    rendering
    {
        layout(LtRiCPRun)
        {
            Type = RDLC;
            LayoutFile = './reports/layouts-saveas/LtAmRdlcText.rdlc';
        }
    }

    var
        ReqText: Text;

    trigger OnPreReport()
    var
        Log: Record "LT RI Log";
    begin
        Log.Name := 'LT RI CP Run';
        Log.Insert();
    end;
}

report 93766 "LT RI CP Modal"
{
    // InherentPermissions = X, group CP, reached through Modal.
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = LtRiCPModal;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT RI Row")
        {
            column(AmNum; Id)
            {
            }
            column(AmReq; ReqText)
            {
            }
            column(AmMark; 'AMMARK')
            {
            }
        }
    }

    rendering
    {
        layout(LtRiCPModal)
        {
            Type = RDLC;
            LayoutFile = './reports/layouts-saveas/LtAmRdlcText.rdlc';
        }
    }

    var
        ReqText: Text;

    trigger OnPreReport()
    var
        Log: Record "LT RI Log";
    begin
        Log.Name := 'LT RI CP Modal';
        Log.Insert();
    end;
}

report 93767 "LT RI CP Save"
{
    // InherentPermissions = X, group CP, reached through Save.
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = LtRiCPSave;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT RI Row")
        {
            column(AmNum; Id)
            {
            }
            column(AmReq; ReqText)
            {
            }
            column(AmMark; 'AMMARK')
            {
            }
        }
    }

    rendering
    {
        layout(LtRiCPSave)
        {
            Type = RDLC;
            LayoutFile = './reports/layouts-saveas/LtAmRdlcText.rdlc';
        }
    }

    var
        ReqText: Text;

    trigger OnPreReport()
    var
        Log: Record "LT RI Log";
    begin
        Log.Name := 'LT RI CP Save';
        Log.Insert();
    end;
}

report 93768 "LT RI CE Run"
{
    // InherentEntitlements = X, group CE, reached through Run.
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = LtRiCERun;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; "LT RI Row")
        {
            column(AmNum; Id)
            {
            }
            column(AmReq; ReqText)
            {
            }
            column(AmMark; 'AMMARK')
            {
            }
        }
    }

    rendering
    {
        layout(LtRiCERun)
        {
            Type = RDLC;
            LayoutFile = './reports/layouts-saveas/LtAmRdlcText.rdlc';
        }
    }

    var
        ReqText: Text;

    trigger OnPreReport()
    var
        Log: Record "LT RI Log";
    begin
        Log.Name := 'LT RI CE Run';
        Log.Insert();
    end;
}

report 93769 "LT RI CE Modal"
{
    // InherentEntitlements = X, group CE, reached through Modal.
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = LtRiCEModal;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; "LT RI Row")
        {
            column(AmNum; Id)
            {
            }
            column(AmReq; ReqText)
            {
            }
            column(AmMark; 'AMMARK')
            {
            }
        }
    }

    rendering
    {
        layout(LtRiCEModal)
        {
            Type = RDLC;
            LayoutFile = './reports/layouts-saveas/LtAmRdlcText.rdlc';
        }
    }

    var
        ReqText: Text;

    trigger OnPreReport()
    var
        Log: Record "LT RI Log";
    begin
        Log.Name := 'LT RI CE Modal';
        Log.Insert();
    end;
}

report 93770 "LT RI CE Save"
{
    // InherentEntitlements = X, group CE, reached through Save.
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = LtRiCESave;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; "LT RI Row")
        {
            column(AmNum; Id)
            {
            }
            column(AmReq; ReqText)
            {
            }
            column(AmMark; 'AMMARK')
            {
            }
        }
    }

    rendering
    {
        layout(LtRiCESave)
        {
            Type = RDLC;
            LayoutFile = './reports/layouts-saveas/LtAmRdlcText.rdlc';
        }
    }

    var
        ReqText: Text;

    trigger OnPreReport()
    var
        Log: Record "LT RI Log";
    begin
        Log.Name := 'LT RI CE Save';
        Log.Insert();
    end;
}

report 93771 "LT RI CB Run"
{
    // both properties, group CB, reached through Run.
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = LtRiCBRun;
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; "LT RI Row")
        {
            column(AmNum; Id)
            {
            }
            column(AmReq; ReqText)
            {
            }
            column(AmMark; 'AMMARK')
            {
            }
        }
    }

    rendering
    {
        layout(LtRiCBRun)
        {
            Type = RDLC;
            LayoutFile = './reports/layouts-saveas/LtAmRdlcText.rdlc';
        }
    }

    var
        ReqText: Text;

    trigger OnPreReport()
    var
        Log: Record "LT RI Log";
    begin
        Log.Name := 'LT RI CB Run';
        Log.Insert();
    end;
}

report 93772 "LT RI CB Modal"
{
    // both properties, group CB, reached through Modal.
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = LtRiCBModal;
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; "LT RI Row")
        {
            column(AmNum; Id)
            {
            }
            column(AmReq; ReqText)
            {
            }
            column(AmMark; 'AMMARK')
            {
            }
        }
    }

    rendering
    {
        layout(LtRiCBModal)
        {
            Type = RDLC;
            LayoutFile = './reports/layouts-saveas/LtAmRdlcText.rdlc';
        }
    }

    var
        ReqText: Text;

    trigger OnPreReport()
    var
        Log: Record "LT RI Log";
    begin
        Log.Name := 'LT RI CB Modal';
        Log.Insert();
    end;
}

report 93773 "LT RI CB Save"
{
    // both properties, group CB, reached through Save.
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = LtRiCBSave;
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; "LT RI Row")
        {
            column(AmNum; Id)
            {
            }
            column(AmReq; ReqText)
            {
            }
            column(AmMark; 'AMMARK')
            {
            }
        }
    }

    rendering
    {
        layout(LtRiCBSave)
        {
            Type = RDLC;
            LayoutFile = './reports/layouts-saveas/LtAmRdlcText.rdlc';
        }
    }

    var
        ReqText: Text;

    trigger OnPreReport()
    var
        Log: Record "LT RI Log";
    begin
        Log.Name := 'LT RI CB Save';
        Log.Insert();
    end;
}

report 93774 "LT RI U Run"
{
    // no property, group U, reached through Run.
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = LtRiURun;

    dataset
    {
        dataitem(Row; "LT RI Row")
        {
            column(AmNum; Id)
            {
            }
            column(AmReq; ReqText)
            {
            }
            column(AmMark; 'AMMARK')
            {
            }
        }
    }

    rendering
    {
        layout(LtRiURun)
        {
            Type = RDLC;
            LayoutFile = './reports/layouts-saveas/LtAmRdlcText.rdlc';
        }
    }

    var
        ReqText: Text;

    trigger OnPreReport()
    var
        Log: Record "LT RI Log";
    begin
        Log.Name := 'LT RI U Run';
        Log.Insert();
    end;
}

report 93775 "LT RI U Modal"
{
    // no property, group U, reached through Modal.
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = LtRiUModal;

    dataset
    {
        dataitem(Row; "LT RI Row")
        {
            column(AmNum; Id)
            {
            }
            column(AmReq; ReqText)
            {
            }
            column(AmMark; 'AMMARK')
            {
            }
        }
    }

    rendering
    {
        layout(LtRiUModal)
        {
            Type = RDLC;
            LayoutFile = './reports/layouts-saveas/LtAmRdlcText.rdlc';
        }
    }

    var
        ReqText: Text;

    trigger OnPreReport()
    var
        Log: Record "LT RI Log";
    begin
        Log.Name := 'LT RI U Modal';
        Log.Insert();
    end;
}

report 93776 "LT RI U Save"
{
    // no property, group U, reached through Save.
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = LtRiUSave;

    dataset
    {
        dataitem(Row; "LT RI Row")
        {
            column(AmNum; Id)
            {
            }
            column(AmReq; ReqText)
            {
            }
            column(AmMark; 'AMMARK')
            {
            }
        }
    }

    rendering
    {
        layout(LtRiUSave)
        {
            Type = RDLC;
            LayoutFile = './reports/layouts-saveas/LtAmRdlcText.rdlc';
        }
    }

    var
        ReqText: Text;

    trigger OnPreReport()
    var
        Log: Record "LT RI Log";
    begin
        Log.Name := 'LT RI U Save';
        Log.Insert();
    end;
}

table 93789 "LT RI Log"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Name; Text[50]) { }
    }
    keys { key(PK; Name) { Clustered = true; } }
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
    Permissions = tabledata "LT RI Row" = RIMD,
        tabledata "LT RI Log" = RIMD;
}

permissionset 93792 "LT RI C"
{
    Assignable = true;
    Permissions =
        tabledata "LT RI Row" = RIMD,
        tabledata "LT RI Log" = RIMD,
        codeunit * = X,
        table "Report Layout Selection" = X,
        report "LT RI CN Run" = X,
        report "LT RI CN Modal" = X,
        report "LT RI CN Save" = X,
        report "LT RI CP Run" = X,
        report "LT RI CP Modal" = X,
        report "LT RI CP Save" = X,
        report "LT RI CE Run" = X,
        report "LT RI CE Modal" = X,
        report "LT RI CE Save" = X,
        report "LT RI CB Run" = X,
        report "LT RI CB Modal" = X,
        report "LT RI CB Save" = X    ;
}
