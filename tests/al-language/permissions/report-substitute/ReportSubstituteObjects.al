// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-inherentpermissions-property
// Scope: in-scope
// Object ids 63953-64066: table 63953, codeunits 63954 (log) and 63955 (subscriber), permission sets 63957-63959 and 64066, reports 63960-64065 (the test codeunit 63956 is in ReportSubstituteExecute.al). Round 3 adds, at the end of this file, permission sets 64129-64131 and reports 64132-64163.
// Fixtures for LT SubRep Report Substitute (ReportSubstituteExecute.al): 53 pairs of processing reports (UseRequestPage = false, a one-item dataset), O and P.
//   O is the report the test names; the subscriber codeunit replaces O by P in ReportManagement.OnAfterSubstituteReport. P logs 'P' in OnInitReport
//   and calls CurrReport.Quit; O logs 'O' in OnInitReport. Every cell has its own pair, because Execute is checked when the session loads an object.
//   Report name: LT SubRep <entry> <declaration> <set> <O|P>. Entry: Ru Report.Run, Mo Report.RunModal, Ex Report.Execute, Ge Report.GetSubstituteReportId,
//   Wa warm-up. Declaration: Dn neither report has InherentPermissions, Do only O has InherentPermissions = X, Dp only P has it.
//   Set: Sp permission set with Execute on P only, Sb on both, Sn on neither, So on O only, Sx no assignment.
//   All four sets hold tabledata of the row table and Execute on the log and subscriber codeunits, nothing else.
// local object: every object below: a report pair for each cell (Execute is checked when a session loads an object), a subscriber that replaces O by P, and the permission sets; no shared fixture offers them
table 63953 "LT SubRep Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

// Records which OnInitReport ran: one tag per run ('O' or 'P'), separated by ';'. Used by the test codeunit LT SubRep Report Substitute only.
codeunit 63954 "LT SubRep Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Add(Tag: Text)
    begin
        Entries += Tag + ';';
    end;

    procedure Clear()
    begin
        Entries := '';
    end;

    procedure Value(): Text
    begin
        exit(Entries);
    end;
}

// Replaces report FromId by report ToId in OnAfterSubstituteReport; any other report is left alone.
codeunit 63955 "LT SubRep Subscriber"
{
    SingleInstance = true;

    var
        FromId: Integer;
        ToId: Integer;

    procedure Register(NewFromId: Integer; NewToId: Integer)
    begin
        FromId := NewFromId;
        ToId := NewToId;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterSubstituteReport', '', false, false)]
    local procedure SubstituteReport(ReportId: Integer; RunMode: Option Normal,ParametersOnly,Execute,Print,SaveAs,RunModal; var NewReportId: Integer)
    begin
        if ReportId = FromId then
            NewReportId := ToId;
    end;
}

report 63960 "LT SubRep Ru Dn Sp O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

report 63961 "LT SubRep Ru Dn Sp P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

report 63962 "LT SubRep Ru Dn Sb O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

report 63963 "LT SubRep Ru Dn Sb P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

report 63964 "LT SubRep Ru Dn Sn O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

report 63965 "LT SubRep Ru Dn Sn P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

report 63966 "LT SubRep Ru Dn So O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

report 63967 "LT SubRep Ru Dn So P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

report 63968 "LT SubRep Ru Do Sp O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

report 63969 "LT SubRep Ru Do Sp P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

report 63970 "LT SubRep Ru Do Sb O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

report 63971 "LT SubRep Ru Do Sb P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

report 63972 "LT SubRep Ru Do Sn O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

report 63973 "LT SubRep Ru Do Sn P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

report 63974 "LT SubRep Ru Do So O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

report 63975 "LT SubRep Ru Do So P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

report 63976 "LT SubRep Ru Dp Sp O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

report 63977 "LT SubRep Ru Dp Sp P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

report 63978 "LT SubRep Ru Dp Sb O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

report 63979 "LT SubRep Ru Dp Sb P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

report 63980 "LT SubRep Ru Dp Sn O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

report 63981 "LT SubRep Ru Dp Sn P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

report 63982 "LT SubRep Ru Dp So O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

report 63983 "LT SubRep Ru Dp So P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

report 63984 "LT SubRep Ru Dn Sx O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

report 63985 "LT SubRep Ru Dn Sx P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

report 63986 "LT SubRep Mo Dn Sp O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

report 63987 "LT SubRep Mo Dn Sp P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

report 63988 "LT SubRep Mo Dn Sb O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

report 63989 "LT SubRep Mo Dn Sb P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

report 63990 "LT SubRep Mo Dn Sn O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

report 63991 "LT SubRep Mo Dn Sn P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

report 63992 "LT SubRep Mo Dn So O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

report 63993 "LT SubRep Mo Dn So P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

report 63994 "LT SubRep Mo Do Sp O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

report 63995 "LT SubRep Mo Do Sp P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

report 63996 "LT SubRep Mo Do Sb O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

report 63997 "LT SubRep Mo Do Sb P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

report 63998 "LT SubRep Mo Do Sn O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

report 63999 "LT SubRep Mo Do Sn P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

report 64000 "LT SubRep Mo Do So O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

report 64001 "LT SubRep Mo Do So P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

report 64002 "LT SubRep Mo Dp Sp O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

report 64003 "LT SubRep Mo Dp Sp P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

report 64004 "LT SubRep Mo Dp Sb O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

report 64005 "LT SubRep Mo Dp Sb P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

report 64006 "LT SubRep Mo Dp Sn O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

report 64007 "LT SubRep Mo Dp Sn P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

report 64008 "LT SubRep Mo Dp So O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

report 64009 "LT SubRep Mo Dp So P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

report 64010 "LT SubRep Mo Dn Sx O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

report 64011 "LT SubRep Mo Dn Sx P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

report 64012 "LT SubRep Ex Dn Sp O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

report 64013 "LT SubRep Ex Dn Sp P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

report 64014 "LT SubRep Ex Dn Sb O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

report 64015 "LT SubRep Ex Dn Sb P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

report 64016 "LT SubRep Ex Dn Sn O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

report 64017 "LT SubRep Ex Dn Sn P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

report 64018 "LT SubRep Ex Dn So O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

report 64019 "LT SubRep Ex Dn So P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

report 64020 "LT SubRep Ex Do Sp O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

report 64021 "LT SubRep Ex Do Sp P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

report 64022 "LT SubRep Ex Do Sb O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

report 64023 "LT SubRep Ex Do Sb P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

report 64024 "LT SubRep Ex Do Sn O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

report 64025 "LT SubRep Ex Do Sn P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

report 64026 "LT SubRep Ex Do So O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

report 64027 "LT SubRep Ex Do So P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

report 64028 "LT SubRep Ex Dp Sp O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

report 64029 "LT SubRep Ex Dp Sp P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

report 64030 "LT SubRep Ex Dp Sb O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

report 64031 "LT SubRep Ex Dp Sb P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

report 64032 "LT SubRep Ex Dp Sn O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

report 64033 "LT SubRep Ex Dp Sn P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

report 64034 "LT SubRep Ex Dp So O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

report 64035 "LT SubRep Ex Dp So P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

report 64036 "LT SubRep Ex Dn Sx O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

report 64037 "LT SubRep Ex Dn Sx P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

report 64038 "LT SubRep Ge Dn Sp O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

report 64039 "LT SubRep Ge Dn Sp P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

report 64040 "LT SubRep Ge Dn Sb O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

report 64041 "LT SubRep Ge Dn Sb P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

report 64042 "LT SubRep Ge Dn Sn O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

report 64043 "LT SubRep Ge Dn Sn P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

report 64044 "LT SubRep Ge Dn So O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

report 64045 "LT SubRep Ge Dn So P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

report 64046 "LT SubRep Ge Do Sp O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

report 64047 "LT SubRep Ge Do Sp P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

report 64048 "LT SubRep Ge Do Sb O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

report 64049 "LT SubRep Ge Do Sb P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

report 64050 "LT SubRep Ge Do Sn O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

report 64051 "LT SubRep Ge Do Sn P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

report 64052 "LT SubRep Ge Do So O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

report 64053 "LT SubRep Ge Do So P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

report 64054 "LT SubRep Ge Dp Sp O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

report 64055 "LT SubRep Ge Dp Sp P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

report 64056 "LT SubRep Ge Dp Sb O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

report 64057 "LT SubRep Ge Dp Sb P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

report 64058 "LT SubRep Ge Dp Sn O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

report 64059 "LT SubRep Ge Dp Sn P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

report 64060 "LT SubRep Ge Dp So O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

report 64061 "LT SubRep Ge Dp So P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

report 64062 "LT SubRep Ge Dn Sx O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

report 64063 "LT SubRep Ge Dn Sx P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

report 64064 "LT SubRep Wa Dn Sx O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

report 64065 "LT SubRep Wa Dn Sx P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

permissionset 63957 "LT SubRep N"
{
    Assignable = true;
    Permissions =
        tabledata "LT SubRep Row" = R,
        codeunit "LT SubRep Log" = X,
        codeunit "LT SubRep Subscriber" = X;
}

permissionset 63958 "LT SubRep P"
{
    Assignable = true;
    Permissions =
        tabledata "LT SubRep Row" = R,
        codeunit "LT SubRep Log" = X,
        codeunit "LT SubRep Subscriber" = X,
        report "LT SubRep Ru Dn Sp P" = X,
        report "LT SubRep Ru Dn Sb P" = X,
        report "LT SubRep Ru Dn Sn P" = X,
        report "LT SubRep Ru Dn So P" = X,
        report "LT SubRep Ru Do Sp P" = X,
        report "LT SubRep Ru Do Sb P" = X,
        report "LT SubRep Ru Do Sn P" = X,
        report "LT SubRep Ru Do So P" = X,
        report "LT SubRep Ru Dp Sp P" = X,
        report "LT SubRep Ru Dp Sb P" = X,
        report "LT SubRep Ru Dp Sn P" = X,
        report "LT SubRep Ru Dp So P" = X,
        report "LT SubRep Ru Dn Sx P" = X,
        report "LT SubRep Mo Dn Sp P" = X,
        report "LT SubRep Mo Dn Sb P" = X,
        report "LT SubRep Mo Dn Sn P" = X,
        report "LT SubRep Mo Dn So P" = X,
        report "LT SubRep Mo Do Sp P" = X,
        report "LT SubRep Mo Do Sb P" = X,
        report "LT SubRep Mo Do Sn P" = X,
        report "LT SubRep Mo Do So P" = X,
        report "LT SubRep Mo Dp Sp P" = X,
        report "LT SubRep Mo Dp Sb P" = X,
        report "LT SubRep Mo Dp Sn P" = X,
        report "LT SubRep Mo Dp So P" = X,
        report "LT SubRep Mo Dn Sx P" = X,
        report "LT SubRep Ex Dn Sp P" = X,
        report "LT SubRep Ex Dn Sb P" = X,
        report "LT SubRep Ex Dn Sn P" = X,
        report "LT SubRep Ex Dn So P" = X,
        report "LT SubRep Ex Do Sp P" = X,
        report "LT SubRep Ex Do Sb P" = X,
        report "LT SubRep Ex Do Sn P" = X,
        report "LT SubRep Ex Do So P" = X,
        report "LT SubRep Ex Dp Sp P" = X,
        report "LT SubRep Ex Dp Sb P" = X,
        report "LT SubRep Ex Dp Sn P" = X,
        report "LT SubRep Ex Dp So P" = X,
        report "LT SubRep Ex Dn Sx P" = X,
        report "LT SubRep Ge Dn Sp P" = X,
        report "LT SubRep Ge Dn Sb P" = X,
        report "LT SubRep Ge Dn Sn P" = X,
        report "LT SubRep Ge Dn So P" = X,
        report "LT SubRep Ge Do Sp P" = X,
        report "LT SubRep Ge Do Sb P" = X,
        report "LT SubRep Ge Do Sn P" = X,
        report "LT SubRep Ge Do So P" = X,
        report "LT SubRep Ge Dp Sp P" = X,
        report "LT SubRep Ge Dp Sb P" = X,
        report "LT SubRep Ge Dp Sn P" = X,
        report "LT SubRep Ge Dp So P" = X,
        report "LT SubRep Ge Dn Sx P" = X,
        report "LT SubRep Wa Dn Sx P" = X;
}

permissionset 63959 "LT SubRep B"
{
    Assignable = true;
    Permissions =
        tabledata "LT SubRep Row" = R,
        codeunit "LT SubRep Log" = X,
        codeunit "LT SubRep Subscriber" = X,
        report "LT SubRep Ru Dn Sp O" = X,
        report "LT SubRep Ru Dn Sb O" = X,
        report "LT SubRep Ru Dn Sn O" = X,
        report "LT SubRep Ru Dn So O" = X,
        report "LT SubRep Ru Do Sp O" = X,
        report "LT SubRep Ru Do Sb O" = X,
        report "LT SubRep Ru Do Sn O" = X,
        report "LT SubRep Ru Do So O" = X,
        report "LT SubRep Ru Dp Sp O" = X,
        report "LT SubRep Ru Dp Sb O" = X,
        report "LT SubRep Ru Dp Sn O" = X,
        report "LT SubRep Ru Dp So O" = X,
        report "LT SubRep Ru Dn Sx O" = X,
        report "LT SubRep Mo Dn Sp O" = X,
        report "LT SubRep Mo Dn Sb O" = X,
        report "LT SubRep Mo Dn Sn O" = X,
        report "LT SubRep Mo Dn So O" = X,
        report "LT SubRep Mo Do Sp O" = X,
        report "LT SubRep Mo Do Sb O" = X,
        report "LT SubRep Mo Do Sn O" = X,
        report "LT SubRep Mo Do So O" = X,
        report "LT SubRep Mo Dp Sp O" = X,
        report "LT SubRep Mo Dp Sb O" = X,
        report "LT SubRep Mo Dp Sn O" = X,
        report "LT SubRep Mo Dp So O" = X,
        report "LT SubRep Mo Dn Sx O" = X,
        report "LT SubRep Ex Dn Sp O" = X,
        report "LT SubRep Ex Dn Sb O" = X,
        report "LT SubRep Ex Dn Sn O" = X,
        report "LT SubRep Ex Dn So O" = X,
        report "LT SubRep Ex Do Sp O" = X,
        report "LT SubRep Ex Do Sb O" = X,
        report "LT SubRep Ex Do Sn O" = X,
        report "LT SubRep Ex Do So O" = X,
        report "LT SubRep Ex Dp Sp O" = X,
        report "LT SubRep Ex Dp Sb O" = X,
        report "LT SubRep Ex Dp Sn O" = X,
        report "LT SubRep Ex Dp So O" = X,
        report "LT SubRep Ex Dn Sx O" = X,
        report "LT SubRep Ge Dn Sp O" = X,
        report "LT SubRep Ge Dn Sb O" = X,
        report "LT SubRep Ge Dn Sn O" = X,
        report "LT SubRep Ge Dn So O" = X,
        report "LT SubRep Ge Do Sp O" = X,
        report "LT SubRep Ge Do Sb O" = X,
        report "LT SubRep Ge Do Sn O" = X,
        report "LT SubRep Ge Do So O" = X,
        report "LT SubRep Ge Dp Sp O" = X,
        report "LT SubRep Ge Dp Sb O" = X,
        report "LT SubRep Ge Dp Sn O" = X,
        report "LT SubRep Ge Dp So O" = X,
        report "LT SubRep Ge Dn Sx O" = X,
        report "LT SubRep Wa Dn Sx O" = X,
        report "LT SubRep Ru Dn Sp P" = X,
        report "LT SubRep Ru Dn Sb P" = X,
        report "LT SubRep Ru Dn Sn P" = X,
        report "LT SubRep Ru Dn So P" = X,
        report "LT SubRep Ru Do Sp P" = X,
        report "LT SubRep Ru Do Sb P" = X,
        report "LT SubRep Ru Do Sn P" = X,
        report "LT SubRep Ru Do So P" = X,
        report "LT SubRep Ru Dp Sp P" = X,
        report "LT SubRep Ru Dp Sb P" = X,
        report "LT SubRep Ru Dp Sn P" = X,
        report "LT SubRep Ru Dp So P" = X,
        report "LT SubRep Ru Dn Sx P" = X,
        report "LT SubRep Mo Dn Sp P" = X,
        report "LT SubRep Mo Dn Sb P" = X,
        report "LT SubRep Mo Dn Sn P" = X,
        report "LT SubRep Mo Dn So P" = X,
        report "LT SubRep Mo Do Sp P" = X,
        report "LT SubRep Mo Do Sb P" = X,
        report "LT SubRep Mo Do Sn P" = X,
        report "LT SubRep Mo Do So P" = X,
        report "LT SubRep Mo Dp Sp P" = X,
        report "LT SubRep Mo Dp Sb P" = X,
        report "LT SubRep Mo Dp Sn P" = X,
        report "LT SubRep Mo Dp So P" = X,
        report "LT SubRep Mo Dn Sx P" = X,
        report "LT SubRep Ex Dn Sp P" = X,
        report "LT SubRep Ex Dn Sb P" = X,
        report "LT SubRep Ex Dn Sn P" = X,
        report "LT SubRep Ex Dn So P" = X,
        report "LT SubRep Ex Do Sp P" = X,
        report "LT SubRep Ex Do Sb P" = X,
        report "LT SubRep Ex Do Sn P" = X,
        report "LT SubRep Ex Do So P" = X,
        report "LT SubRep Ex Dp Sp P" = X,
        report "LT SubRep Ex Dp Sb P" = X,
        report "LT SubRep Ex Dp Sn P" = X,
        report "LT SubRep Ex Dp So P" = X,
        report "LT SubRep Ex Dn Sx P" = X,
        report "LT SubRep Ge Dn Sp P" = X,
        report "LT SubRep Ge Dn Sb P" = X,
        report "LT SubRep Ge Dn Sn P" = X,
        report "LT SubRep Ge Dn So P" = X,
        report "LT SubRep Ge Do Sp P" = X,
        report "LT SubRep Ge Do Sb P" = X,
        report "LT SubRep Ge Do Sn P" = X,
        report "LT SubRep Ge Do So P" = X,
        report "LT SubRep Ge Dp Sp P" = X,
        report "LT SubRep Ge Dp Sb P" = X,
        report "LT SubRep Ge Dp Sn P" = X,
        report "LT SubRep Ge Dp So P" = X,
        report "LT SubRep Ge Dn Sx P" = X,
        report "LT SubRep Wa Dn Sx P" = X;
}

permissionset 64066 "LT SubRep O"
{
    Assignable = true;
    Permissions =
        tabledata "LT SubRep Row" = R,
        codeunit "LT SubRep Log" = X,
        codeunit "LT SubRep Subscriber" = X,
        report "LT SubRep Ru Dn Sp O" = X,
        report "LT SubRep Ru Dn Sb O" = X,
        report "LT SubRep Ru Dn Sn O" = X,
        report "LT SubRep Ru Dn So O" = X,
        report "LT SubRep Ru Do Sp O" = X,
        report "LT SubRep Ru Do Sb O" = X,
        report "LT SubRep Ru Do Sn O" = X,
        report "LT SubRep Ru Do So O" = X,
        report "LT SubRep Ru Dp Sp O" = X,
        report "LT SubRep Ru Dp Sb O" = X,
        report "LT SubRep Ru Dp Sn O" = X,
        report "LT SubRep Ru Dp So O" = X,
        report "LT SubRep Ru Dn Sx O" = X,
        report "LT SubRep Mo Dn Sp O" = X,
        report "LT SubRep Mo Dn Sb O" = X,
        report "LT SubRep Mo Dn Sn O" = X,
        report "LT SubRep Mo Dn So O" = X,
        report "LT SubRep Mo Do Sp O" = X,
        report "LT SubRep Mo Do Sb O" = X,
        report "LT SubRep Mo Do Sn O" = X,
        report "LT SubRep Mo Do So O" = X,
        report "LT SubRep Mo Dp Sp O" = X,
        report "LT SubRep Mo Dp Sb O" = X,
        report "LT SubRep Mo Dp Sn O" = X,
        report "LT SubRep Mo Dp So O" = X,
        report "LT SubRep Mo Dn Sx O" = X,
        report "LT SubRep Ex Dn Sp O" = X,
        report "LT SubRep Ex Dn Sb O" = X,
        report "LT SubRep Ex Dn Sn O" = X,
        report "LT SubRep Ex Dn So O" = X,
        report "LT SubRep Ex Do Sp O" = X,
        report "LT SubRep Ex Do Sb O" = X,
        report "LT SubRep Ex Do Sn O" = X,
        report "LT SubRep Ex Do So O" = X,
        report "LT SubRep Ex Dp Sp O" = X,
        report "LT SubRep Ex Dp Sb O" = X,
        report "LT SubRep Ex Dp Sn O" = X,
        report "LT SubRep Ex Dp So O" = X,
        report "LT SubRep Ex Dn Sx O" = X,
        report "LT SubRep Ge Dn Sp O" = X,
        report "LT SubRep Ge Dn Sb O" = X,
        report "LT SubRep Ge Dn Sn O" = X,
        report "LT SubRep Ge Dn So O" = X,
        report "LT SubRep Ge Do Sp O" = X,
        report "LT SubRep Ge Do Sb O" = X,
        report "LT SubRep Ge Do Sn O" = X,
        report "LT SubRep Ge Do So O" = X,
        report "LT SubRep Ge Dp Sp O" = X,
        report "LT SubRep Ge Dp Sb O" = X,
        report "LT SubRep Ge Dp Sn O" = X,
        report "LT SubRep Ge Dp So O" = X,
        report "LT SubRep Ge Dn Sx O" = X,
        report "LT SubRep Wa Dn Sx O" = X;
}


// local object: permission set with Execute on the P reports of the InherentPermissions = X pairs and nothing else (the set LT SubRep N is the set with Execute on neither)
permissionset 64129 "LT SubRep Db P"
{
    Assignable = true;
    Permissions =
        tabledata "LT SubRep Row" = R,
        codeunit "LT SubRep Log" = X,
        codeunit "LT SubRep Subscriber" = X,
        report "LT SubRep Ru Db Sp P" = X,
        report "LT SubRep Mo Db Sp P" = X,
        report "LT SubRep Ex Db Sp P" = X,
        report "LT SubRep Ge Db Sp P" = X;
}

// local object: permission set with Execute on both reports of the InherentPermissions = X pairs and nothing else (the set LT SubRep N is the set with Execute on neither)
permissionset 64130 "LT SubRep Db B"
{
    Assignable = true;
    Permissions =
        tabledata "LT SubRep Row" = R,
        codeunit "LT SubRep Log" = X,
        codeunit "LT SubRep Subscriber" = X,
        report "LT SubRep Ru Db Sb O" = X,
        report "LT SubRep Ru Db Sb P" = X,
        report "LT SubRep Mo Db Sb O" = X,
        report "LT SubRep Mo Db Sb P" = X,
        report "LT SubRep Ex Db Sb O" = X,
        report "LT SubRep Ex Db Sb P" = X,
        report "LT SubRep Ge Db Sb O" = X,
        report "LT SubRep Ge Db Sb P" = X;
}

// local object: permission set with Execute on the O reports of the InherentPermissions = X pairs and nothing else (the set LT SubRep N is the set with Execute on neither)
permissionset 64131 "LT SubRep Db O"
{
    Assignable = true;
    Permissions =
        tabledata "LT SubRep Row" = R,
        codeunit "LT SubRep Log" = X,
        codeunit "LT SubRep Subscriber" = X,
        report "LT SubRep Ru Db So O" = X,
        report "LT SubRep Mo Db So O" = X,
        report "LT SubRep Ex Db So O" = X,
        report "LT SubRep Ge Db So O" = X;
}

// local object: O report of the pair for Report.Run under the set Sp, InherentPermissions = X on both reports of the pair
report 64132 "LT SubRep Ru Db Sp O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

// local object: P report of the pair for Report.Run under the set Sp, InherentPermissions = X on both reports of the pair
report 64133 "LT SubRep Ru Db Sp P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

// local object: O report of the pair for Report.Run under the set Sb, InherentPermissions = X on both reports of the pair
report 64134 "LT SubRep Ru Db Sb O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

// local object: P report of the pair for Report.Run under the set Sb, InherentPermissions = X on both reports of the pair
report 64135 "LT SubRep Ru Db Sb P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

// local object: O report of the pair for Report.Run under the set Sn, InherentPermissions = X on both reports of the pair
report 64136 "LT SubRep Ru Db Sn O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

// local object: P report of the pair for Report.Run under the set Sn, InherentPermissions = X on both reports of the pair
report 64137 "LT SubRep Ru Db Sn P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

// local object: O report of the pair for Report.Run under the set So, InherentPermissions = X on both reports of the pair
report 64138 "LT SubRep Ru Db So O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

// local object: P report of the pair for Report.Run under the set So, InherentPermissions = X on both reports of the pair
report 64139 "LT SubRep Ru Db So P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

// local object: O report of the pair for Report.RunModal under the set Sp, InherentPermissions = X on both reports of the pair
report 64140 "LT SubRep Mo Db Sp O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

// local object: P report of the pair for Report.RunModal under the set Sp, InherentPermissions = X on both reports of the pair
report 64141 "LT SubRep Mo Db Sp P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

// local object: O report of the pair for Report.RunModal under the set Sb, InherentPermissions = X on both reports of the pair
report 64142 "LT SubRep Mo Db Sb O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

// local object: P report of the pair for Report.RunModal under the set Sb, InherentPermissions = X on both reports of the pair
report 64143 "LT SubRep Mo Db Sb P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

// local object: O report of the pair for Report.RunModal under the set Sn, InherentPermissions = X on both reports of the pair
report 64144 "LT SubRep Mo Db Sn O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

// local object: P report of the pair for Report.RunModal under the set Sn, InherentPermissions = X on both reports of the pair
report 64145 "LT SubRep Mo Db Sn P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

// local object: O report of the pair for Report.RunModal under the set So, InherentPermissions = X on both reports of the pair
report 64146 "LT SubRep Mo Db So O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

// local object: P report of the pair for Report.RunModal under the set So, InherentPermissions = X on both reports of the pair
report 64147 "LT SubRep Mo Db So P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

// local object: O report of the pair for Report.Execute under the set Sp, InherentPermissions = X on both reports of the pair
report 64148 "LT SubRep Ex Db Sp O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

// local object: P report of the pair for Report.Execute under the set Sp, InherentPermissions = X on both reports of the pair
report 64149 "LT SubRep Ex Db Sp P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

// local object: O report of the pair for Report.Execute under the set Sb, InherentPermissions = X on both reports of the pair
report 64150 "LT SubRep Ex Db Sb O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

// local object: P report of the pair for Report.Execute under the set Sb, InherentPermissions = X on both reports of the pair
report 64151 "LT SubRep Ex Db Sb P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

// local object: O report of the pair for Report.Execute under the set Sn, InherentPermissions = X on both reports of the pair
report 64152 "LT SubRep Ex Db Sn O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

// local object: P report of the pair for Report.Execute under the set Sn, InherentPermissions = X on both reports of the pair
report 64153 "LT SubRep Ex Db Sn P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

// local object: O report of the pair for Report.Execute under the set So, InherentPermissions = X on both reports of the pair
report 64154 "LT SubRep Ex Db So O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

// local object: P report of the pair for Report.Execute under the set So, InherentPermissions = X on both reports of the pair
report 64155 "LT SubRep Ex Db So P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

// local object: O report of the pair for Report.GetSubstituteReportId under the set Sp, InherentPermissions = X on both reports of the pair
report 64156 "LT SubRep Ge Db Sp O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

// local object: P report of the pair for Report.GetSubstituteReportId under the set Sp, InherentPermissions = X on both reports of the pair
report 64157 "LT SubRep Ge Db Sp P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

// local object: O report of the pair for Report.GetSubstituteReportId under the set Sb, InherentPermissions = X on both reports of the pair
report 64158 "LT SubRep Ge Db Sb O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

// local object: P report of the pair for Report.GetSubstituteReportId under the set Sb, InherentPermissions = X on both reports of the pair
report 64159 "LT SubRep Ge Db Sb P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

// local object: O report of the pair for Report.GetSubstituteReportId under the set Sn, InherentPermissions = X on both reports of the pair
report 64160 "LT SubRep Ge Db Sn O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

// local object: P report of the pair for Report.GetSubstituteReportId under the set Sn, InherentPermissions = X on both reports of the pair
report 64161 "LT SubRep Ge Db Sn P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}

// local object: O report of the pair for Report.GetSubstituteReportId under the set So, InherentPermissions = X on both reports of the pair
report 64162 "LT SubRep Ge Db So O"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('O');
    end;
}

// local object: P report of the pair for Report.GetSubstituteReportId under the set So, InherentPermissions = X on both reports of the pair
report 64163 "LT SubRep Ge Db So P"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT SubRep Row")
        {
        }
    }

    trigger OnInitReport()
    var
        Log: Codeunit "LT SubRep Log";
    begin
        Log.Add('P');
        CurrReport.Quit();
    end;
}
