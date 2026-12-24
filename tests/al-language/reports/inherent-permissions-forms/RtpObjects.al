// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-inherentpermissions-property
// Scope: in-scope
// Fixtures used: own objects; tables of RibObjects.al
// Probe: al-runner issue 10589 (report properties). Measured in a standalone app on BC 28.5; 27.5 and 29.0 by the corpus CI.
// Facts:
//   - objects of the TestPermissions matrix (RtpTests.al): four processing-only reports and four dataset reports, the twin N without
//     the inherent properties, X with InherentPermissions = X, E with InherentEntitlements = X, B with both.
// BC versions: 27 - 29

codeunit 61950 "LT RTP Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Add(Tag: Text)
    begin
        Entries += Tag + ' ';
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;

    procedure Rights(): Text
    var
        Row: Record "LT RIB Row";
        Other: Record "LT RIB Other";
    begin
        exit('read=' + Format(Row.ReadPermission(), 0, 2) + ' write=' + Format(Other.WritePermission(), 0, 2));
    end;
}

report 61951 "LT RTP Proc N"
{
    UseRequestPage = false;
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "LT RIB Row")
        {
            column(Id; Id) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('row' + Format(Row.Id));
            end;
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre ' + Log.Rights());
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "LT RTP Log";
}

report 61952 "LT RTP Proc X"
{
    UseRequestPage = false;
    InherentPermissions = X;
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "LT RIB Row")
        {
            column(Id; Id) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('row' + Format(Row.Id));
            end;
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre ' + Log.Rights());
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "LT RTP Log";
}

report 61953 "LT RTP Proc E"
{
    UseRequestPage = false;
    InherentEntitlements = X;
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "LT RIB Row")
        {
            column(Id; Id) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('row' + Format(Row.Id));
            end;
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre ' + Log.Rights());
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "LT RTP Log";
}

report 61954 "LT RTP Proc B"
{
    UseRequestPage = false;
    InherentPermissions = X;
    InherentEntitlements = X;
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "LT RIB Row")
        {
            column(Id; Id) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('row' + Format(Row.Id));
            end;
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre ' + Log.Rights());
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "LT RTP Log";
}

report 61955 "LT RTP Data N"
{
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT RIB Row")
        {
            column(Id; Id) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('row' + Format(Row.Id));
            end;
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre ' + Log.Rights());
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "LT RTP Log";
}

report 61956 "LT RTP Data X"
{
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; "LT RIB Row")
        {
            column(Id; Id) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('row' + Format(Row.Id));
            end;
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre ' + Log.Rights());
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "LT RTP Log";
}

report 61957 "LT RTP Data E"
{
    UseRequestPage = false;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; "LT RIB Row")
        {
            column(Id; Id) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('row' + Format(Row.Id));
            end;
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre ' + Log.Rights());
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "LT RTP Log";
}

report 61958 "LT RTP Data B"
{
    UseRequestPage = false;
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; "LT RIB Row")
        {
            column(Id; Id) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('row' + Format(Row.Id));
            end;
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre ' + Log.Rights());
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "LT RTP Log";
}

codeunit 61959 "LT RTP Compare"
{
    var
        Log: Codeunit "LT RTP Log";

    procedure Run(var Observer: Codeunit "Probe Observer")
    begin
        Compare(Observer, RunOne(Report::"LT RTP Proc N"), RunOne(Report::"LT RTP Proc X"), RunOne(Report::"LT RTP Proc E"), RunOne(Report::"LT RTP Proc B"));
    end;

    procedure Save(var Observer: Codeunit "Probe Observer")
    begin
        Compare(Observer, SaveOne(Report::"LT RTP Data N"), SaveOne(Report::"LT RTP Data X"), SaveOne(Report::"LT RTP Data E"), SaveOne(Report::"LT RTP Data B"));
    end;

    local procedure Compare(var Observer: Codeunit "Probe Observer"; Twin: Text; Permissions: Text; Entitlements: Text; Both: Text)
    begin
        // The rights differ by host, so the twin's own trace is asserted without them.
        Observer.Observe('twin', Twin.Replace('read=1 write=1 ', '').Replace('read=1 write=0 ', '').Replace('read=0 write=1 ', '').Replace('read=0 write=0 ', ''));
        Observer.Observe('InherentPermissions', Permissions);
        Observer.Observe('InherentEntitlements', Entitlements);
        Observer.Observe('both', Both);
        Observer.Expect('twin', 'ok init pre row1 row2 row3 post ');
        Observer.Expect('InherentPermissions', Twin);
        Observer.Expect('InherentEntitlements', Twin);
        Observer.Expect('both', Twin);
        Observer.Verify();
    end;

    local procedure RunOne(ReportId: Integer): Text
    begin
        Seed();
        Report.Run(ReportId, false);
        exit('ok ' + Log.Take());
    end;

    local procedure SaveOne(ReportId: Integer): Text
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Seed();
        TempBlob.CreateOutStream(OutS);
        if not Report.SaveAs(ReportId, '', ReportFormat::Xml, OutS) then
            exit('error ' + GetLastErrorText() + ' ' + Log.Take());
        if not TempBlob.HasValue() then
            exit('empty ' + Log.Take());
        exit('ok ' + Log.Take());
    end;

    local procedure Seed()
    var
        Row: Record "LT RIB Row";
        i: Integer;
    begin
        Row.DeleteAll();
        for i := 1 to 3 do begin
            Row.Init();
            Row.Id := i;
            Row.Insert();
        end;
        Commit();
        ClearLastError();
        Log.Take();
    end;
}
