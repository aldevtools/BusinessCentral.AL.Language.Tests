// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-inherentpermissions-property
// Scope: in-scope
// Object ids 93750-93795 (reports 93750-93782, tables 93789, 93790, permission sets 93791-93794, test codeunit 93795).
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

report 93762 "LT RI BN Run"
{
    // no property, group BN, reached through Run.
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = LtRiBNRun;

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
        layout(LtRiBNRun)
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
        Log.Name := 'LT RI BN Run';
        Log.Insert();
    end;
}

report 93763 "LT RI BN Modal"
{
    // no property, group BN, reached through Modal.
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = LtRiBNModal;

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
        layout(LtRiBNModal)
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
        Log.Name := 'LT RI BN Modal';
        Log.Insert();
    end;
}

report 93764 "LT RI BN Save"
{
    // no property, group BN, reached through Save.
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = LtRiBNSave;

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
        layout(LtRiBNSave)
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
        Log.Name := 'LT RI BN Save';
        Log.Insert();
    end;
}

report 93765 "LT RI BP Run"
{
    // InherentPermissions = X, group BP, reached through Run.
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = LtRiBPRun;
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
        layout(LtRiBPRun)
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
        Log.Name := 'LT RI BP Run';
        Log.Insert();
    end;
}

report 93766 "LT RI BP Modal"
{
    // InherentPermissions = X, group BP, reached through Modal.
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = LtRiBPModal;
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
        layout(LtRiBPModal)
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
        Log.Name := 'LT RI BP Modal';
        Log.Insert();
    end;
}

report 93767 "LT RI BP Save"
{
    // InherentPermissions = X, group BP, reached through Save.
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = LtRiBPSave;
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
        layout(LtRiBPSave)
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
        Log.Name := 'LT RI BP Save';
        Log.Insert();
    end;
}

report 93768 "LT RI BE Run"
{
    // InherentEntitlements = X, group BE, reached through Run.
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = LtRiBERun;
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
        layout(LtRiBERun)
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
        Log.Name := 'LT RI BE Run';
        Log.Insert();
    end;
}

report 93769 "LT RI BE Modal"
{
    // InherentEntitlements = X, group BE, reached through Modal.
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = LtRiBEModal;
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
        layout(LtRiBEModal)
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
        Log.Name := 'LT RI BE Modal';
        Log.Insert();
    end;
}

report 93770 "LT RI BE Save"
{
    // InherentEntitlements = X, group BE, reached through Save.
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = LtRiBESave;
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
        layout(LtRiBESave)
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
        Log.Name := 'LT RI BE Save';
        Log.Insert();
    end;
}

report 93771 "LT RI BB Run"
{
    // both properties, group BB, reached through Run.
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = LtRiBBRun;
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
        layout(LtRiBBRun)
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
        Log.Name := 'LT RI BB Run';
        Log.Insert();
    end;
}

report 93772 "LT RI BB Modal"
{
    // both properties, group BB, reached through Modal.
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = LtRiBBModal;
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
        layout(LtRiBBModal)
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
        Log.Name := 'LT RI BB Modal';
        Log.Insert();
    end;
}

report 93773 "LT RI BB Save"
{
    // both properties, group BB, reached through Save.
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = LtRiBBSave;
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
        layout(LtRiBBSave)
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
        Log.Name := 'LT RI BB Save';
        Log.Insert();
    end;
}

report 93774 "LT RI X Run"
{
    // no property, group X, reached through Run.
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = LtRiXRun;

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
        layout(LtRiXRun)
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
        Log.Name := 'LT RI X Run';
        Log.Insert();
    end;
}

report 93775 "LT RI X Modal"
{
    // no property, group X, reached through Modal.
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = LtRiXModal;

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
        layout(LtRiXModal)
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
        Log.Name := 'LT RI X Modal';
        Log.Insert();
    end;
}

report 93776 "LT RI X Save"
{
    // no property, group X, reached through Save.
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = LtRiXSave;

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
        layout(LtRiXSave)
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
        Log.Name := 'LT RI X Save';
        Log.Insert();
    end;
}

report 93777 "LT RI C Run"
{
    // no property, group C, reached through Run.
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = LtRiCRun;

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
        layout(LtRiCRun)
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
        Log.Name := 'LT RI C Run';
        Log.Insert();
    end;
}

report 93778 "LT RI C Modal"
{
    // no property, group C, reached through Modal.
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = LtRiCModal;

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
        layout(LtRiCModal)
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
        Log.Name := 'LT RI C Modal';
        Log.Insert();
    end;
}

report 93779 "LT RI C Save"
{
    // no property, group C, reached through Save.
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = LtRiCSave;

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
        layout(LtRiCSave)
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
        Log.Name := 'LT RI C Save';
        Log.Insert();
    end;
}

report 93780 "LT RI U Run"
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

report 93781 "LT RI U Modal"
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

report 93782 "LT RI U Save"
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

permissionset 93792 "LT RI B"
{
    Assignable = true;
    Permissions =
        tabledata "LT RI Row" = RIMD,
        tabledata "LT RI Log" = RIMD,
        codeunit * = X;
}

permissionset 93793 "LT RI X"
{
    Assignable = true;
    Permissions =
        tabledata "LT RI Row" = RIMD,
        tabledata "LT RI Log" = RIMD,
        report "LT RI X Run" = X,
        report "LT RI X Modal" = X,
        report "LT RI X Save" = X;
}

permissionset 93794 "LT RI C"
{
    Assignable = true;
    Permissions =
        tabledata "LT RI Row" = RIMD,
        tabledata "LT RI Log" = RIMD,
        codeunit * = X,
        report "LT RI C Run" = X,
        report "LT RI C Modal" = X,
        report "LT RI C Save" = X;
}
