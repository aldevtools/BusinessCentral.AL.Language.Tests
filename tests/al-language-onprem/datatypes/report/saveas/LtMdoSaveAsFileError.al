// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-maximumdatasetsize-property
// Scope: in-scope, but only for a Target = OnPrem app (a save to a file name)
// Fixtures used: Probe Observer (codeunit 69160); own table 98995, reports 98995 to 98997
// Probe: al-runner issue 10589 (report properties). Measured in a standalone app on BC 28.5; 27.5 and 29.0 by the corpus CI.
// Facts:
//   - an error in a trigger of a report that is saved to a file (Error('text'), or the limit error of a report over its
//     MaximumDatasetSize that the trigger runs): with the result used the answer is false and the error is the last error, as a
//     statement it is raised; no file is there afterwards, whatever the trigger, OnPostReport too.
// BC versions: 27 - 29

table 98995 "LT MDO File Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 98995 "LT MDO File Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        PlannedAt: Text;
        PlannedAct: Text;

    procedure Plan(At: Text; Act: Text)
    begin
        Entries := '';
        PlannedAt := At;
        PlannedAct := Act;
    end;

    procedure Add(Tag: Text)
    begin
        Entries += Tag + ' ';
    end;

    procedure Take(): Text
    begin
        exit(Entries);
    end;

    procedure Here(Tag: Text)
    begin
        Add(Tag);
        if Tag <> PlannedAt then
            exit;
        PlannedAt := '';
        if PlannedAct = 'Run' then
            Report.Run(Report::"LT MDO File Inner", false)
        else
            Error('plain');
    end;
}

report 98995 "LT MDO File Inner"
{
    UseRequestPage = false;
    ProcessingOnly = true;
    MaximumDatasetSize = 2;

    dataset
    {
        dataitem(Row; "LT MDO File Row")
        {
            column(Id; Id) { }

            trigger OnPreDataItem()
            begin
                Log.Add('iPreDI');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('iAG' + Format(Row.Id));
            end;
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('iInit');
    end;

    trigger OnPreReport()
    begin
        Log.Add('iPre');
    end;

    var
        Log: Codeunit "LT MDO File Log";
}

report 98996 "LT MDO Outer None File"
{
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT MDO File Row")
        {
            column(Id; Id) { }

            trigger OnPreDataItem()
            begin
                Log.Here('PreDI');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Here('AG' + Format(Row.Id));
            end;

            trigger OnPostDataItem()
            begin
                Log.Here('PostDI');
            end;
        }
    }

    trigger OnInitReport()
    begin
        Log.Here('Init');
    end;

    trigger OnPreReport()
    begin
        Log.Here('Pre');
    end;

    trigger OnPostReport()
    begin
        Log.Here('Post');
    end;

    var
        Log: Codeunit "LT MDO File Log";
}

report 98997 "LT MDO Outer Word File"
{
    UseRequestPage = false;
    DefaultRenderingLayout = MainLayout;

    dataset
    {
        dataitem(Row; "LT MDO File Row")
        {
            column(Id; Id) { }

            trigger OnPreDataItem()
            begin
                Log.Here('PreDI');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Here('AG' + Format(Row.Id));
            end;

            trigger OnPostDataItem()
            begin
                Log.Here('PostDI');
            end;
        }
    }

    rendering
    {
        layout(MainLayout)
        {
            Type = Word;
            LayoutFile = './reports/layouts-saveas/LtMdoFileWord.docx';
        }
    }

    trigger OnInitReport()
    begin
        Log.Here('Init');
    end;

    trigger OnPreReport()
    begin
        Log.Here('Pre');
    end;

    trigger OnPostReport()
    begin
        Log.Here('Post');
    end;

    var
        Log: Codeunit "LT MDO File Log";
}

codeunit 98996 "LT MDO File Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT MDO File Log";
        LimitTxt: Label 'The operation has been canceled because the number of processed rows exceeded the maximum allowed number of rows (2). Refine your filters to include less data and try again.', Locked = true;

    [Test]
    procedure MDO_None_FileXml_Init()
    begin
        FileUsed(Report::"LT MDO Outer None File", ReportFormat::Xml, 'Init', 'Run', 'Run used');
        FileStatement(Report::"LT MDO Outer None File", ReportFormat::Xml, 'Init', 'Run', 'Run statement');
        FileUsed(Report::"LT MDO Outer None File", ReportFormat::Xml, 'Init', 'Err', 'Error used');
        FileStatement(Report::"LT MDO Outer None File", ReportFormat::Xml, 'Init', 'Err', 'Error statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Error used', 'answer=0 error=plain content=- side=0 log=Init ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=- side=0 log=Init ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_None_FileXml_Pre()
    begin
        FileUsed(Report::"LT MDO Outer None File", ReportFormat::Xml, 'Pre', 'Run', 'Run used');
        FileStatement(Report::"LT MDO Outer None File", ReportFormat::Xml, 'Pre', 'Run', 'Run statement');
        FileUsed(Report::"LT MDO Outer None File", ReportFormat::Xml, 'Pre', 'Err', 'Error used');
        FileStatement(Report::"LT MDO Outer None File", ReportFormat::Xml, 'Pre', 'Err', 'Error statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Error used', 'answer=0 error=plain content=- side=0 log=Init Pre ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=- side=0 log=Init Pre ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_None_FileXml_AG2()
    begin
        FileUsed(Report::"LT MDO Outer None File", ReportFormat::Xml, 'AG2', 'Run', 'Run used');
        FileStatement(Report::"LT MDO Outer None File", ReportFormat::Xml, 'AG2', 'Run', 'Run statement');
        FileUsed(Report::"LT MDO Outer None File", ReportFormat::Xml, 'AG2', 'Err', 'Error used');
        FileStatement(Report::"LT MDO Outer None File", ReportFormat::Xml, 'AG2', 'Err', 'Error statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=0 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Error used', 'answer=0 error=plain content=- side=0 log=Init Pre PreDI AG1 AG2 ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=- side=0 log=Init Pre PreDI AG1 AG2 ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_None_FileXml_Post()
    begin
        FileUsed(Report::"LT MDO Outer None File", ReportFormat::Xml, 'Post', 'Run', 'Run used');
        FileStatement(Report::"LT MDO Outer None File", ReportFormat::Xml, 'Post', 'Run', 'Run statement');
        FileUsed(Report::"LT MDO Outer None File", ReportFormat::Xml, 'Post', 'Err', 'Error used');
        FileStatement(Report::"LT MDO Outer None File", ReportFormat::Xml, 'Post', 'Err', 'Error statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Error used', 'answer=0 error=plain content=- side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=- side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Word_FileWord_Init()
    begin
        FileUsed(Report::"LT MDO Outer Word File", ReportFormat::Word, 'Init', 'Run', 'Run used');
        FileStatement(Report::"LT MDO Outer Word File", ReportFormat::Word, 'Init', 'Run', 'Run statement');
        FileUsed(Report::"LT MDO Outer Word File", ReportFormat::Word, 'Init', 'Err', 'Error used');
        FileStatement(Report::"LT MDO Outer Word File", ReportFormat::Word, 'Init', 'Err', 'Error statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Error used', 'answer=0 error=plain content=- side=0 log=Init ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=- side=0 log=Init ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Word_FileWord_Pre()
    begin
        FileUsed(Report::"LT MDO Outer Word File", ReportFormat::Word, 'Pre', 'Run', 'Run used');
        FileStatement(Report::"LT MDO Outer Word File", ReportFormat::Word, 'Pre', 'Run', 'Run statement');
        FileUsed(Report::"LT MDO Outer Word File", ReportFormat::Word, 'Pre', 'Err', 'Error used');
        FileStatement(Report::"LT MDO Outer Word File", ReportFormat::Word, 'Pre', 'Err', 'Error statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Error used', 'answer=0 error=plain content=- side=0 log=Init Pre ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=- side=0 log=Init Pre ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Word_FileWord_AG2()
    begin
        FileUsed(Report::"LT MDO Outer Word File", ReportFormat::Word, 'AG2', 'Run', 'Run used');
        FileStatement(Report::"LT MDO Outer Word File", ReportFormat::Word, 'AG2', 'Run', 'Run statement');
        FileUsed(Report::"LT MDO Outer Word File", ReportFormat::Word, 'AG2', 'Err', 'Error used');
        FileStatement(Report::"LT MDO Outer Word File", ReportFormat::Word, 'AG2', 'Err', 'Error statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=0 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Error used', 'answer=0 error=plain content=- side=0 log=Init Pre PreDI AG1 AG2 ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=- side=0 log=Init Pre PreDI AG1 AG2 ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Word_FileWord_Post()
    begin
        FileUsed(Report::"LT MDO Outer Word File", ReportFormat::Word, 'Post', 'Run', 'Run used');
        FileStatement(Report::"LT MDO Outer Word File", ReportFormat::Word, 'Post', 'Run', 'Run statement');
        FileUsed(Report::"LT MDO Outer Word File", ReportFormat::Word, 'Post', 'Err', 'Error used');
        FileStatement(Report::"LT MDO Outer Word File", ReportFormat::Word, 'Post', 'Err', 'Error statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Error used', 'answer=0 error=plain content=- side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=- side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    local procedure Prepare(At: Text; Act: Text) Name: Text
    var
        Row: Record "LT MDO File Row";
        i: Integer;
    begin
        Row.DeleteAll();
        for i := 1 to 3 do begin
            Row.Id := i;
            Row.Insert();
        end;
        Commit();
        Log.Plan(At, Act);
        ClearLastError();
        exit(TemporaryPath() + DelChr(Format(CreateGuid()), '=', '{}-') + '.out');
    end;

    local procedure FileUsed(ReportId: Integer; Fmt: ReportFormat; At: Text; Act: Text; Name: Text)
    var
        FileName: Text;
        Ok: Boolean;
    begin
        FileName := Prepare(At, Act);
        if Fmt = ReportFormat::Word then
            Ok := Report.SaveAsWord(ReportId, FileName)
        else
            Ok := Report.SaveAsXml(ReportId, FileName);
        Note(Name, Format(Ok, 0, 2), FileName);
    end;

    local procedure FileStatement(ReportId: Integer; Fmt: ReportFormat; At: Text; Act: Text; Name: Text)
    var
        FileName: Text;
    begin
        FileName := Prepare(At, Act);
        asserterror SaveThenStop(ReportId, Fmt, FileName);
        Note(Name, 'raised', FileName);
    end;

    local procedure SaveThenStop(ReportId: Integer; Fmt: ReportFormat; FileName: Text)
    begin
        if Fmt = ReportFormat::Word then
            Report.SaveAsWord(ReportId, FileName)
        else
            Report.SaveAsXml(ReportId, FileName);
        Error('no error');
    end;

    local procedure Note(Name: Text; Answer: Text; FileName: Text)
    var
        ErrorText: Text;
        Content: Text;
    begin
        ErrorText := GetLastErrorText();
        if (ErrorText = LimitTxt) and (GetLastErrorCode() = 'AL:OperationCanceled') then
            ErrorText := 'limit';
        Content := '-';
        if Exists(FileName) then
            Content := 'file';
        Observer.Observe(Name, 'answer=' + Answer + ' error=' + ErrorText + ' content=' + Content + ' side=0 log=' + Log.Take());
    end;
}
