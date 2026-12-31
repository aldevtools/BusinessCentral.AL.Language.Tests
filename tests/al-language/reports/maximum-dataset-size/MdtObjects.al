// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-maximumdatasetsize-property
// Scope: in-scope
// Fixtures used: none (virtual table Integer)
// Probe: al-runner issue 12595 (TryFunction and the cancel of a report over its MaximumDatasetSize). Measured on BC 28.5.
// Facts:
//   - reports over MaximumDatasetSize = 2 with five rows, one report that raises its own Error, one quiet report, and the codeunits
//     that start them in the ways of MdtTests.al.
// BC versions: 27 - 29

report 61980 "LT MDT Limit"
{
    UsageCategory = None;
    UseRequestPage = false;
    ProcessingOnly = false;
    MaximumDatasetSize = 2;

    dataset
    {
        dataitem(I; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 5));
            column(Num; Number) { }
        }
    }
}

report 61981 "LT MDT Proc"
{
    UsageCategory = None;
    UseRequestPage = false;
    ProcessingOnly = true;
    MaximumDatasetSize = 2;

    dataset
    {
        dataitem(I; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 5));
            column(Num; Number) { }
        }
    }
}

report 61982 "LT MDT Raises"
{
    UsageCategory = None;
    UseRequestPage = false;
    ProcessingOnly = true;

    dataset
    {
        dataitem(I; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 5));

            trigger OnAfterGetRecord()
            begin
                Error('own error');
            end;
        }
    }
}

report 61983 "LT MDT Outer"
{
    UsageCategory = None;
    UseRequestPage = false;
    ProcessingOnly = true;

    dataset
    {
        dataitem(I; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));

            trigger OnAfterGetRecord()
            var
                Calls: Codeunit "LT MDT Calls";
                Log: Codeunit "LT MDT Log";
                Ok: Boolean;
            begin
                Ok := Calls.TryGo('proc');
                Log.Note('inner try=' + Format(Ok));
            end;
        }
    }
}

report 61984 "LT MDT Quiet"
{
    UsageCategory = None;
    UseRequestPage = false;

    dataset
    {
        dataitem(I; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
            column(Num; Number) { }
        }
    }
}

codeunit 61985 "LT MDT Log"
{
    SingleInstance = true;

    var
        Notes: Text;

    procedure Reset()
    begin
        Notes := '';
    end;

    procedure Note(What: Text)
    begin
        Notes += What + ';';
    end;

    procedure Taken(): Text
    begin
        exit(Notes);
    end;
}

codeunit 61986 "LT MDT Go"
{
    trigger OnRun()
    var
        Calls: Codeunit "LT MDT Calls";
    begin
        Calls.Go('proc');
    end;
}

codeunit 61987 "LT MDT Try Go"
{
    trigger OnRun()
    var
        Calls: Codeunit "LT MDT Calls";
        Log: Codeunit "LT MDT Log";
        Ok: Boolean;
    begin
        Ok := Calls.TryGo('proc');
        Log.Note('try=' + Format(Ok));
    end;
}

codeunit 61988 "LT MDT Calls"
{
    var
        Log: Codeunit "LT MDT Log";

    procedure Go(What: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        Lim: Report "LT MDT Limit";
        Proc: Report "LT MDT Proc";
        OutS: OutStream;
        Ok: Boolean;
    begin
        TempBlob.CreateOutStream(OutS);
        case What of
            'proc':
                Report.Run(Report::"LT MDT Proc", false, false);
            'procmodal':
                Report.RunModal(Report::"LT MDT Proc", false, false);
            'procvar':
                begin
                    Proc.UseRequestPage(false);
                    Proc.Run();
                end;
            'procvarmodal':
                begin
                    Proc.UseRequestPage(false);
                    Proc.RunModal();
                end;
            'saveas':
                Report.SaveAs(Report::"LT MDT Limit", '', ReportFormat::Xml, OutS);
            'saveasvar':
                Lim.SaveAs('', ReportFormat::Xml, OutS);
            'saveasused':
                begin
                    Ok := Report.SaveAs(Report::"LT MDT Limit", '', ReportFormat::Xml, OutS);
                    Log.Note('saveas=' + Format(Ok));
                end;
            'execute':
                Report.Execute(Report::"LT MDT Proc", '');
            'raises':
                Report.Run(Report::"LT MDT Raises", false, false);
            'error':
                Error('plain error');
            'copied':
                // The text of the cancel, raised again by Error.
                begin
                    asserterror Report.Run(Report::"LT MDT Proc", false, false);
                    Error(GetLastErrorText());
                end;
            'asserted':
                begin
                    asserterror Report.Run(Report::"LT MDT Proc", false, false);
                    Log.Note('asserted ' + GetLastErrorCode());
                end;
            'guarded':
                begin
                    Ok := Codeunit.Run(Codeunit::"LT MDT Go");
                    Log.Note('guarded=' + Format(Ok) + ' ' + GetLastErrorCode());
                end;
            'unguarded':
                Codeunit.Run(Codeunit::"LT MDT Go");
            'nested':
                begin
                    Ok := TryGo('proc');
                    Log.Note('nested=' + Format(Ok));
                end;
            'outer':
                Report.Run(Report::"LT MDT Outer", false, false);
        end;
        Log.Note('after');
    end;

    [TryFunction]
    procedure TryGo(What: Text)
    begin
        Go(What);
    end;
}
