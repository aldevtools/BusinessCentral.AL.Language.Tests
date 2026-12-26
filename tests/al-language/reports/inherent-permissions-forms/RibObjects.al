// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-inherentpermissions-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: al-runner issue 10589 (report properties). Measured in a standalone app on BC 27.5, 28.5 and 29.0.
// Facts:
//   - tables, the four twin reports and a calling codeunit.
// BC versions: 27 - 29
// local object: the twin reports must carry the inherent properties, or not, as compiled; their tables belong to the trace.

table 61920 "LT RIB Row"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Data; Blob) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 61921 "LT RIB Other"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Pre; Integer) { }
        field(3; Hits; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

report 61922 "LT RIB N"
{
    UsageCategory = None;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT RIB Row")
        {
            column(Id; Id) { }

            trigger OnAfterGetRecord()
            var
                Other: Record "LT RIB Other";
            begin
                Other.Get(1);
                Other.Hits += 1;
                Other.Modify();
            end;
        }
    }

    trigger OnPreReport()
    var
        Other: Record "LT RIB Other";
    begin
        Other.Get(1);
        Other.Pre += 1;
        Other.Modify();
    end;
}

report 61923 "LT RIB X"
{
    UsageCategory = None;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT RIB Row")
        {
            column(Id; Id) { }

            trigger OnAfterGetRecord()
            var
                Other: Record "LT RIB Other";
            begin
                Other.Get(1);
                Other.Hits += 1;
                Other.Modify();
            end;
        }
    }

    trigger OnPreReport()
    var
        Other: Record "LT RIB Other";
    begin
        Other.Get(1);
        Other.Pre += 1;
        Other.Modify();
    end;
}

report 61924 "LT RIB E"
{
    UsageCategory = None;
    UseRequestPage = false;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; "LT RIB Row")
        {
            column(Id; Id) { }

            trigger OnAfterGetRecord()
            var
                Other: Record "LT RIB Other";
            begin
                Other.Get(1);
                Other.Hits += 1;
                Other.Modify();
            end;
        }
    }

    trigger OnPreReport()
    var
        Other: Record "LT RIB Other";
    begin
        Other.Get(1);
        Other.Pre += 1;
        Other.Modify();
    end;
}

report 61925 "LT RIB B"
{
    UsageCategory = None;
    UseRequestPage = false;
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; "LT RIB Row")
        {
            column(Id; Id) { }

            trigger OnAfterGetRecord()
            var
                Other: Record "LT RIB Other";
            begin
                Other.Get(1);
                Other.Hits += 1;
                Other.Modify();
            end;
        }
    }

    trigger OnPreReport()
    var
        Other: Record "LT RIB Other";
    begin
        Other.Get(1);
        Other.Pre += 1;
        Other.Modify();
    end;
}

codeunit 61926 "LT RIB Caller"
{
    procedure Save(ReportId: Integer; var Saved: Text)
    var
        Holder: Record "LT RIB Row" temporary;
        OutS: OutStream;
    begin
        Holder.Data.CreateOutStream(OutS);
        if not Report.SaveAs(ReportId, '', ReportFormat::Xml, OutS) then
            Error('SaveAs answered false');
        Saved := 'bytes=' + Format(Holder.Data.HasValue());
    end;
}
