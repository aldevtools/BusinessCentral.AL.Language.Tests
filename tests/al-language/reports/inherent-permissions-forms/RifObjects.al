// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-inherentpermissions-property
// Scope: in-scope
// Fixtures used: own objects of this file
// Probe: al-runner issue 10589 (report properties). Measured in a standalone app on BC 27.5, 28.5 and 29.0.
// Facts:
//   - twin reports without and with InherentPermissions, InherentEntitlements and both, processing-only and with a dataset,
//     and the objects that start them.
// BC versions: 27 - 29
// local object: the twin reports must carry the inherent properties, or not, as compiled, with their own starters.

table 61930 "LT RIF Row"
{
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

table 61931 "LT RIF Side"
{
    fields
    {
        field(1; Id; Integer) { AutoIncrement = true; }
        field(2; Txt; Text[50]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 61940 "LT RIF Trace"
{
    SingleInstance = true;

    var
        Text: Text;
        FromId: Integer;
        ToId: Integer;

    procedure Add(Step: Text)
    begin
        Text += Step + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Text;
        Text := '';
    end;

    procedure Permissions(): Text
    var
        Row: Record "LT RIF Row";
        Side: Record "LT RIF Side";
    begin
        exit(Format(Row.ReadPermission()) + '/' + Format(Row.WritePermission()) + '/' + Format(Side.ReadPermission()) + '/' + Format(Side.WritePermission()));
    end;

    procedure Swap(NewFromId: Integer; NewToId: Integer)
    begin
        FromId := NewFromId;
        ToId := NewToId;
    end;

    procedure Swapped(ReportId: Integer): Integer
    begin
        if ReportId = FromId then
            exit(ToId);
        exit(0);
    end;
}

codeunit 61941 "LT RIF Swap"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterSubstituteReport', '', false, false)]
    local procedure OnAfterSubstitute(ReportId: Integer; RunMode: Option; RequestPageXml: Text; RecordRef: RecordRef; var NewReportId: Integer)
    var
        Trace: Codeunit "LT RIF Trace";
    begin
        if Trace.Swapped(ReportId) <> 0 then
            NewReportId := Trace.Swapped(ReportId);
    end;
}

codeunit 61942 "LT RIF Publisher"
{
    [IntegrationEvent(false, false)]
    procedure OnStart(ReportId: Integer)
    begin
    end;
}

codeunit 61943 "LT RIF Subscriber"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT RIF Publisher", 'OnStart', '', false, false)]
    local procedure Start(ReportId: Integer)
    begin
        Report.Run(ReportId, false);
    end;
}

report 61932 "LT RIF PN"
{
    UsageCategory = None;
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "LT RIF Row")
        {
            trigger OnPreDataItem()
            begin
                Trace.Add('preitem ' + Row.GetFilters());
            end;

            trigger OnAfterGetRecord()
            begin
                Trace.Add('row ' + Format(Id));
            end;
        }
    }

    trigger OnInitReport()
    begin
        Trace.Add('init ' + Trace.Permissions());
    end;

    trigger OnPreReport()
    begin
        Trace.Add('pre ' + Trace.Permissions());
    end;

    trigger OnPostReport()
    var
        Side: Record "LT RIF Side";
    begin
        Side.Txt := 'x';
        Side.Insert();
        Trace.Add('post ' + Trace.Permissions() + ' side ' + Format(Side.Count()));
    end;

    var
        Trace: Codeunit "LT RIF Trace";
}

report 61933 "LT RIF PX"
{
    UsageCategory = None;
    ProcessingOnly = true;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT RIF Row")
        {
            trigger OnPreDataItem()
            begin
                Trace.Add('preitem ' + Row.GetFilters());
            end;

            trigger OnAfterGetRecord()
            begin
                Trace.Add('row ' + Format(Id));
            end;
        }
    }

    trigger OnInitReport()
    begin
        Trace.Add('init ' + Trace.Permissions());
    end;

    trigger OnPreReport()
    begin
        Trace.Add('pre ' + Trace.Permissions());
    end;

    trigger OnPostReport()
    var
        Side: Record "LT RIF Side";
    begin
        Side.Txt := 'x';
        Side.Insert();
        Trace.Add('post ' + Trace.Permissions() + ' side ' + Format(Side.Count()));
    end;

    var
        Trace: Codeunit "LT RIF Trace";
}

report 61934 "LT RIF PE"
{
    UsageCategory = None;
    ProcessingOnly = true;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; "LT RIF Row")
        {
            trigger OnPreDataItem()
            begin
                Trace.Add('preitem ' + Row.GetFilters());
            end;

            trigger OnAfterGetRecord()
            begin
                Trace.Add('row ' + Format(Id));
            end;
        }
    }

    trigger OnInitReport()
    begin
        Trace.Add('init ' + Trace.Permissions());
    end;

    trigger OnPreReport()
    begin
        Trace.Add('pre ' + Trace.Permissions());
    end;

    trigger OnPostReport()
    var
        Side: Record "LT RIF Side";
    begin
        Side.Txt := 'x';
        Side.Insert();
        Trace.Add('post ' + Trace.Permissions() + ' side ' + Format(Side.Count()));
    end;

    var
        Trace: Codeunit "LT RIF Trace";
}

report 61935 "LT RIF PB"
{
    UsageCategory = None;
    ProcessingOnly = true;
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; "LT RIF Row")
        {
            trigger OnPreDataItem()
            begin
                Trace.Add('preitem ' + Row.GetFilters());
            end;

            trigger OnAfterGetRecord()
            begin
                Trace.Add('row ' + Format(Id));
            end;
        }
    }

    trigger OnInitReport()
    begin
        Trace.Add('init ' + Trace.Permissions());
    end;

    trigger OnPreReport()
    begin
        Trace.Add('pre ' + Trace.Permissions());
    end;

    trigger OnPostReport()
    var
        Side: Record "LT RIF Side";
    begin
        Side.Txt := 'x';
        Side.Insert();
        Trace.Add('post ' + Trace.Permissions() + ' side ' + Format(Side.Count()));
    end;

    var
        Trace: Codeunit "LT RIF Trace";
}

report 61936 "LT RIF PT"
{
    UsageCategory = None;
    ProcessingOnly = true;

    trigger OnPreReport()
    var
        Trace: Codeunit "LT RIF Trace";
    begin
        Trace.Add('substitution source');
    end;
}

report 61937 "LT RIF SN"
{
    UsageCategory = None;

    dataset
    {
        dataitem(Row; "LT RIF Row")
        {
            column(RowId; Id) { }

            trigger OnPreDataItem()
            begin
                Trace.Add('preitem ' + Row.GetFilters());
            end;

            trigger OnAfterGetRecord()
            begin
                Trace.Add('row ' + Format(Id));
            end;
        }
    }

    trigger OnInitReport()
    begin
        Trace.Add('init ' + Trace.Permissions());
    end;

    trigger OnPreReport()
    begin
        Trace.Add('pre ' + Trace.Permissions());
    end;

    trigger OnPostReport()
    var
        Side: Record "LT RIF Side";
    begin
        Side.Txt := 'x';
        Side.Insert();
        Trace.Add('post ' + Trace.Permissions() + ' side ' + Format(Side.Count()));
    end;

    var
        Trace: Codeunit "LT RIF Trace";
}

report 61938 "LT RIF SX"
{
    UsageCategory = None;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT RIF Row")
        {
            column(RowId; Id) { }

            trigger OnPreDataItem()
            begin
                Trace.Add('preitem ' + Row.GetFilters());
            end;

            trigger OnAfterGetRecord()
            begin
                Trace.Add('row ' + Format(Id));
            end;
        }
    }

    trigger OnInitReport()
    begin
        Trace.Add('init ' + Trace.Permissions());
    end;

    trigger OnPreReport()
    begin
        Trace.Add('pre ' + Trace.Permissions());
    end;

    trigger OnPostReport()
    var
        Side: Record "LT RIF Side";
    begin
        Side.Txt := 'x';
        Side.Insert();
        Trace.Add('post ' + Trace.Permissions() + ' side ' + Format(Side.Count()));
    end;

    var
        Trace: Codeunit "LT RIF Trace";
}

report 61939 "LT RIF SE"
{
    UsageCategory = None;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; "LT RIF Row")
        {
            column(RowId; Id) { }

            trigger OnPreDataItem()
            begin
                Trace.Add('preitem ' + Row.GetFilters());
            end;

            trigger OnAfterGetRecord()
            begin
                Trace.Add('row ' + Format(Id));
            end;
        }
    }

    trigger OnInitReport()
    begin
        Trace.Add('init ' + Trace.Permissions());
    end;

    trigger OnPreReport()
    begin
        Trace.Add('pre ' + Trace.Permissions());
    end;

    trigger OnPostReport()
    var
        Side: Record "LT RIF Side";
    begin
        Side.Txt := 'x';
        Side.Insert();
        Trace.Add('post ' + Trace.Permissions() + ' side ' + Format(Side.Count()));
    end;

    var
        Trace: Codeunit "LT RIF Trace";
}

report 61945 "LT RIF SB"
{
    UsageCategory = None;
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; "LT RIF Row")
        {
            column(RowId; Id) { }

            trigger OnPreDataItem()
            begin
                Trace.Add('preitem ' + Row.GetFilters());
            end;

            trigger OnAfterGetRecord()
            begin
                Trace.Add('row ' + Format(Id));
            end;
        }
    }

    trigger OnInitReport()
    begin
        Trace.Add('init ' + Trace.Permissions());
    end;

    trigger OnPreReport()
    begin
        Trace.Add('pre ' + Trace.Permissions());
    end;

    trigger OnPostReport()
    var
        Side: Record "LT RIF Side";
    begin
        Side.Txt := 'x';
        Side.Insert();
        Trace.Add('post ' + Trace.Permissions() + ' side ' + Format(Side.Count()));
    end;

    var
        Trace: Codeunit "LT RIF Trace";
}
