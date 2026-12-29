// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-xmlport-object
// Scope: in-scope
// Fixtures used: Probe Observer, System Application codeunit "Temp Blob"; tables, seed, export helper and "XP RT U16 Base" from the XpRt*.al
//   files of this folder; page 50371, report 50371, codeunits 50371-50372, xmlports 51382-51383
// local object: the statements written in the root and line triggers of an Xml export are what is under test.
// Probe: written against a local BC 28.5 service tier (standalone extension first, then this file). The corpus CI matrix checks BC 27.5, 28.5 and
//   29.0. Al-runner issue 6924, runner pull request 10570 (XmlPort export, root with linked lines, trigger bodies run on export).
//   Each cell takes one step inside the root trigger (first head) or the line trigger (line 20): Insert, Modify, Delete, DeleteAll, Error, failed
//   Get, Insert or Commit then Error, Message, currXMLport Skip, Break and Quit, a nested Xmlport.Export, Page.Run, Report.Run without and with
//   a request page. "doc" is the export with its result used, "error" is the statement form. "rows" is the "XP RT Mark" rows after the export,
//   "durable" the rows after a following asserterror.
// BC versions: 27, 28, 29

page 50371 "XP RT Card"
{
    // local object: the page a trigger opens.
    PageType = Card;
}

report 50371 "XP RT Rep"
{
    // local object: the report a trigger runs; it inserts row 30 when it runs.
    ProcessingOnly = true;
    UsageCategory = None;

    trigger OnPreReport()
    var
        Mark: Record "XP RT Mark";
    begin
        Mark.Entry := 30;
        Mark.Insert();
    end;
}

codeunit 50371 "XP RT Ctl"
{
    // local object: which step the trigger takes, and at which row.
    SingleInstance = true;

    var
        Root: Integer;
        Line: Integer;
        AtHead: Code[10];
        AtLine: Integer;
        Seen: Text;

    procedure Set(NewRoot: Integer; NewLine: Integer; NewAtHead: Code[10]; NewAtLine: Integer)
    begin
        Root := NewRoot;
        Line := NewLine;
        AtHead := NewAtHead;
        AtLine := NewAtLine;
        Seen := '';
    end;

    procedure RootMode(): Integer
    begin
        exit(Root);
    end;

    procedure LineMode(): Integer
    begin
        exit(Line);
    end;

    procedure At(): Code[10]
    begin
        exit(AtHead);
    end;

    procedure LineAt(): Integer
    begin
        exit(AtLine);
    end;

    procedure AddMessage(Value: Text)
    begin
        Seen += '[' + Value + ']';
    end;

    procedure Messages(): Text
    begin
        exit(Seen);
    end;
}

codeunit 50372 "XP RT Steps"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";
        Seed: Codeunit "XP RT Seed";
        Exp: Codeunit "XP RT Export";
        Ctl: Codeunit "XP RT Ctl";

    local procedure Prepare(var Head: Record "XP RT Head"; First: Code[10]; Last: Code[10])
    var
        Mark: Record "XP RT Mark";
    begin
        Seed.Seed();
        Mark.DeleteAll();
        Mark.Entry := 1;
        Mark.Insert();
        Head.Reset();
        Head.SetRange("No.", First, Last);
        Commit();
    end;

    local procedure Rows(): Text
    var
        Mark: Record "XP RT Mark";
        Result: Text;
    begin
        if Mark.FindSet() then
            repeat
                Result += Format(Mark.Entry) + ';';
            until Mark.Next() = 0;
        exit(Result);
    end;

    local procedure Cell(PortId: Integer; Utf16: Boolean; RootMode: Integer; LineMode: Integer; AtHead: Code[10]; First: Code[10]; Last: Code[10])
    var
        Head: Record "XP RT Head";
    begin
        Prepare(Head, First, Last);
        Ctl.Set(RootMode, LineMode, AtHead, 20);
        Observer.Observe('doc', Exp.ExportHead(PortId, Head, Utf16));
        Ctl.Set(0, 0, '', 0);
        Observer.Observe('rows', Rows());
        asserterror Error('');
        Observer.Observe('durable', Rows());
        if Ctl.Messages() <> '' then
            Observer.Observe('messages', Ctl.Messages());
    end;

    local procedure Statement(PortId: Integer; RootMode: Integer; LineMode: Integer)
    var
        Head: Record "XP RT Head";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Prepare(Head, 'H04', 'H04');
        Ctl.Set(RootMode, LineMode, 'H04', 20);
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        asserterror Xmlport.Export(PortId, OutS, Head);
        Observer.Observe('error', GetLastErrorText());
        Ctl.Set(0, 0, '', 0);
        Observer.Observe('rows', Rows());
    end;

    // The export with its result unused; the last error is 'no raise' when the statement does not raise.
    local procedure Unused(PortId: Integer; RootMode: Integer; LineMode: Integer)
    var
        Head: Record "XP RT Head";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Prepare(Head, 'H04', 'H04');
        Ctl.Set(RootMode, LineMode, 'H04', 20);
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        asserterror
        begin
            Xmlport.Export(PortId, OutS, Head);
            Error('no raise');
        end;
        Observer.Observe('error', GetLastErrorText());
        Ctl.Set(0, 0, '', 0);
        Observer.Observe('rows', Rows());
    end;

    [PageHandler]
    procedure CardHandler(var Card: TestPage "XP RT Card")
    begin
        Ctl.AddMessage('page');
    end;

    [RequestPageHandler]
    procedure RequestHandler(var Request: TestRequestPage "XP RT Rep")
    begin
        Ctl.AddMessage('request');
        Request.OK().Invoke();
    end;

    [MessageHandler]
    procedure Msg(Message: Text[1024])
    begin
        Ctl.AddMessage(Message);
    end;

    [Test]
    procedure Root_Utf16_Insert()
    begin
        Cell(Xmlport::"XP RT U16 Steps", true, 1, 0, 'H01', 'H01', 'H03');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('rows', '1;20;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Root_Utf16_Modify()
    begin
        Cell(Xmlport::"XP RT U16 Steps", true, 2, 0, 'H01', 'H01', 'H03');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('rows', '1;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Root_Utf16_Delete()
    begin
        Cell(Xmlport::"XP RT U16 Steps", true, 3, 0, 'H01', 'H01', 'H03');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('rows', '');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Root_Utf16_DeleteAll()
    begin
        Cell(Xmlport::"XP RT U16 Steps", true, 4, 0, 'H01', 'H01', 'H03');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('rows', '');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Root_Utf16_Error()
    begin
        Cell(Xmlport::"XP RT U16 Steps", true, 5, 0, 'H01', 'H01', 'H03');
        Observer.Expect('doc', 'ERROR: Could not process node Document. The following error occurred: direct');
        Observer.Expect('rows', '1;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Root_Utf16_Error_Unused()
    begin
        Statement(Xmlport::"XP RT U16 Steps", 5, 0);
        Observer.Expect('error', 'Could not process node Document. The following error occurred: direct');
        Observer.Expect('rows', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Root_Utf16_GetFail()
    begin
        Cell(Xmlport::"XP RT U16 Steps", true, 6, 0, 'H01', 'H01', 'H03');
        Observer.Expect('doc', 'ERROR: The XP RT Mark does not exist. Identification fields and values: Entry=''999''');
        Observer.Expect('rows', '1;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Root_Utf16_InsertError()
    begin
        Cell(Xmlport::"XP RT U16 Steps", true, 7, 0, 'H01', 'H01', 'H03');
        Observer.Expect('doc', 'ERROR: Could not process node Document. The following error occurred: after insert');
        Observer.Expect('rows', '1;20;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Root_Utf16_InsertError_Unused()
    begin
        Statement(Xmlport::"XP RT U16 Steps", 7, 0);
        Observer.Expect('error', 'Could not process node Document. The following error occurred: after insert');
        Observer.Expect('rows', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Root_Utf16_CommitError()
    begin
        Cell(Xmlport::"XP RT U16 Steps", true, 8, 0, 'H01', 'H01', 'H03');
        Observer.Expect('doc', 'ERROR: Could not process node Document. The following error occurred: after commit');
        Observer.Expect('rows', '1;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Root_Utf16_InsertCommitError()
    begin
        Cell(Xmlport::"XP RT U16 Steps", true, 9, 0, 'H01', 'H01', 'H03');
        Observer.Expect('doc', 'ERROR: Could not process node Document. The following error occurred: after insert commit');
        Observer.Expect('rows', '1;20;');
        Observer.Expect('durable', '1;20;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Msg')]
    procedure Root_Utf16_Message()
    begin
        Cell(Xmlport::"XP RT U16 Steps", true, 10, 0, 'H01', 'H01', 'H03');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('rows', '1;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Root_Utf16_Skip()
    begin
        Cell(Xmlport::"XP RT U16 Steps", true, 11, 0, 'H01', 'H01', 'H03');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>');
        Observer.Expect('rows', '1;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Root_Utf16_Break()
    begin
        Cell(Xmlport::"XP RT U16 Steps", true, 12, 0, 'H01', 'H01', 'H03');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>');
        Observer.Expect('rows', '1;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Root_Utf16_Quit()
    begin
        Cell(Xmlport::"XP RT U16 Steps", true, 13, 0, 'H01', 'H01', 'H03');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>');
        Observer.Expect('rows', '1;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Root_Utf16_Nested()
    begin
        Cell(Xmlport::"XP RT U16 Steps", true, 14, 0, 'H01', 'H01', 'H03');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('rows', '1;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Root_Utf16_PageRun()
    begin
        Cell(Xmlport::"XP RT U16 Steps", true, 15, 0, 'H01', 'H01', 'H03');
        Observer.Expect('doc', 'ERROR: Could not process node Document. The following error occurred: Unhandled UI: Page 50371');
        Observer.Expect('rows', '1;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Root_Utf16_PageRun_Unused()
    begin
        Unused(Xmlport::"XP RT U16 Steps", 15, 0);
        Observer.Expect('error', 'Could not process node Document. The following error occurred: Unhandled UI: Page 50371');
        Observer.Expect('rows', '1;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure Root_Utf16_PageRun_Handled()
    begin
        Cell(Xmlport::"XP RT U16 Steps", true, 15, 0, 'H01', 'H01', 'H03');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('rows', '1;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Root_Utf16_ReportRun()
    begin
        Cell(Xmlport::"XP RT U16 Steps", true, 16, 0, 'H01', 'H01', 'H03');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('rows', '1;30;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Root_Utf16_ReportRun_Unused()
    begin
        Unused(Xmlport::"XP RT U16 Steps", 16, 0);
        Observer.Expect('error', 'no raise');
        Observer.Expect('rows', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Root_Utf16_ReportRequest()
    begin
        Cell(Xmlport::"XP RT U16 Steps", true, 17, 0, 'H01', 'H01', 'H03');
        Observer.Expect('doc', 'ERROR: Could not process node Document. The following error occurred: Unhandled UI: RequestPage 50371');
        Observer.Expect('rows', '1;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Root_Utf16_ReportRequest_Unused()
    begin
        Unused(Xmlport::"XP RT U16 Steps", 17, 0);
        Observer.Expect('error', 'Could not process node Document. The following error occurred: Unhandled UI: RequestPage 50371');
        Observer.Expect('rows', '1;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RequestHandler')]
    procedure Root_Utf16_ReportRequest_Handled()
    begin
        Cell(Xmlport::"XP RT U16 Steps", true, 17, 0, 'H01', 'H01', 'H03');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('rows', '1;30;');
        Observer.Expect('durable', '1;30;');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf16_Insert()
    begin
        Cell(Xmlport::"XP RT U16 Steps", true, 0, 1, 'H04', 'H04', 'H04');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>30/1</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('rows', '1;20;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf16_Modify()
    begin
        Cell(Xmlport::"XP RT U16 Steps", true, 0, 2, 'H04', 'H04', 'H04');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>30/1</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('rows', '1;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf16_Delete()
    begin
        Cell(Xmlport::"XP RT U16 Steps", true, 0, 3, 'H04', 'H04', 'H04');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>30/1</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('rows', '');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf16_DeleteAll()
    begin
        Cell(Xmlport::"XP RT U16 Steps", true, 0, 4, 'H04', 'H04', 'H04');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>30/1</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('rows', '');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf16_Error()
    begin
        Cell(Xmlport::"XP RT U16 Steps", true, 0, 5, 'H04', 'H04', 'H04');
        Observer.Expect('doc', 'ERROR: Could not process node Line. The following error occurred: direct');
        Observer.Expect('rows', '1;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf16_Error_Unused()
    begin
        Statement(Xmlport::"XP RT U16 Steps", 0, 5);
        Observer.Expect('error', 'Could not process node Line. The following error occurred: direct');
        Observer.Expect('rows', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf16_GetFail()
    begin
        Cell(Xmlport::"XP RT U16 Steps", true, 0, 6, 'H04', 'H04', 'H04');
        Observer.Expect('doc', 'ERROR: The XP RT Mark does not exist. Identification fields and values: Entry=''999''');
        Observer.Expect('rows', '1;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf16_InsertError()
    begin
        Cell(Xmlport::"XP RT U16 Steps", true, 0, 7, 'H04', 'H04', 'H04');
        Observer.Expect('doc', 'ERROR: Could not process node Line. The following error occurred: after insert');
        Observer.Expect('rows', '1;20;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf16_InsertError_Unused()
    begin
        Statement(Xmlport::"XP RT U16 Steps", 0, 7);
        Observer.Expect('error', 'Could not process node Line. The following error occurred: after insert');
        Observer.Expect('rows', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf16_CommitError()
    begin
        Cell(Xmlport::"XP RT U16 Steps", true, 0, 8, 'H04', 'H04', 'H04');
        Observer.Expect('doc', 'ERROR: Could not process node Line. The following error occurred: after commit');
        Observer.Expect('rows', '1;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf16_InsertCommitError()
    begin
        Cell(Xmlport::"XP RT U16 Steps", true, 0, 9, 'H04', 'H04', 'H04');
        Observer.Expect('doc', 'ERROR: Could not process node Line. The following error occurred: after insert commit');
        Observer.Expect('rows', '1;20;');
        Observer.Expect('durable', '1;20;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Msg')]
    procedure Line_Utf16_Message()
    begin
        Cell(Xmlport::"XP RT U16 Steps", true, 0, 10, 'H04', 'H04', 'H04');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>30/1</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('rows', '1;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf16_Skip()
    begin
        Cell(Xmlport::"XP RT U16 Steps", true, 0, 11, 'H04', 'H04', 'H04');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>30/1</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('rows', '1;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf16_Break()
    begin
        Cell(Xmlport::"XP RT U16 Steps", true, 0, 12, 'H04', 'H04', 'H04');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('rows', '1;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf16_Quit()
    begin
        Cell(Xmlport::"XP RT U16 Steps", true, 0, 13, 'H04', 'H04', 'H04');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('rows', '1;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf16_Nested()
    begin
        Cell(Xmlport::"XP RT U16 Steps", true, 0, 14, 'H04', 'H04', 'H04');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>30/1</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('rows', '1;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf16_PageRun()
    begin
        Cell(Xmlport::"XP RT U16 Steps", true, 0, 15, 'H04', 'H04', 'H04');
        Observer.Expect('doc', 'ERROR: Could not process node Line. The following error occurred: Unhandled UI: Page 50371');
        Observer.Expect('rows', '1;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf16_PageRun_Unused()
    begin
        Unused(Xmlport::"XP RT U16 Steps", 0, 15);
        Observer.Expect('error', 'Could not process node Line. The following error occurred: Unhandled UI: Page 50371');
        Observer.Expect('rows', '1;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure Line_Utf16_PageRun_Handled()
    begin
        Cell(Xmlport::"XP RT U16 Steps", true, 0, 15, 'H04', 'H04', 'H04');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>30/1</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('rows', '1;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf16_ReportRun()
    begin
        Cell(Xmlport::"XP RT U16 Steps", true, 0, 16, 'H04', 'H04', 'H04');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>30/1</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('rows', '1;30;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf16_ReportRun_Unused()
    begin
        Unused(Xmlport::"XP RT U16 Steps", 0, 16);
        Observer.Expect('error', 'no raise');
        Observer.Expect('rows', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf16_ReportRequest()
    begin
        Cell(Xmlport::"XP RT U16 Steps", true, 0, 17, 'H04', 'H04', 'H04');
        Observer.Expect('doc', 'ERROR: Could not process node Line. The following error occurred: Unhandled UI: RequestPage 50371');
        Observer.Expect('rows', '1;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf16_ReportRequest_Unused()
    begin
        Unused(Xmlport::"XP RT U16 Steps", 0, 17);
        Observer.Expect('error', 'Could not process node Line. The following error occurred: Unhandled UI: RequestPage 50371');
        Observer.Expect('rows', '1;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RequestHandler')]
    procedure Line_Utf16_ReportRequest_Handled()
    begin
        Cell(Xmlport::"XP RT U16 Steps", true, 0, 17, 'H04', 'H04', 'H04');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>30/1</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('rows', '1;30;');
        Observer.Expect('durable', '1;30;');
        Observer.Verify();
    end;

    [Test]
    procedure Root_Utf16_SkipSecond()
    begin
        Cell(Xmlport::"XP RT U16 Steps", true, 11, 0, 'H02', 'H01', 'H03');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('rows', '1;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Root_Utf16_QuitSecond()
    begin
        Cell(Xmlport::"XP RT U16 Steps", true, 13, 0, 'H02', 'H01', 'H03');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('rows', '1;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Root_Utf8_Insert()
    begin
        Cell(Xmlport::"XP RT Utf8 Steps", false, 1, 0, 'H01', 'H01', 'H03');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('rows', '1;20;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Root_Utf8_Modify()
    begin
        Cell(Xmlport::"XP RT Utf8 Steps", false, 2, 0, 'H01', 'H01', 'H03');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('rows', '1;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Root_Utf8_Delete()
    begin
        Cell(Xmlport::"XP RT Utf8 Steps", false, 3, 0, 'H01', 'H01', 'H03');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('rows', '');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Root_Utf8_DeleteAll()
    begin
        Cell(Xmlport::"XP RT Utf8 Steps", false, 4, 0, 'H01', 'H01', 'H03');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('rows', '');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Root_Utf8_Error()
    begin
        Cell(Xmlport::"XP RT Utf8 Steps", false, 5, 0, 'H01', 'H01', 'H03');
        Observer.Expect('doc', 'ERROR: Could not process node Document. The following error occurred: direct');
        Observer.Expect('rows', '1;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Root_Utf8_Error_Unused()
    begin
        Statement(Xmlport::"XP RT Utf8 Steps", 5, 0);
        Observer.Expect('error', 'Could not process node Document. The following error occurred: direct');
        Observer.Expect('rows', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Root_Utf8_GetFail()
    begin
        Cell(Xmlport::"XP RT Utf8 Steps", false, 6, 0, 'H01', 'H01', 'H03');
        Observer.Expect('doc', 'ERROR: The XP RT Mark does not exist. Identification fields and values: Entry=''999''');
        Observer.Expect('rows', '1;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Root_Utf8_InsertError()
    begin
        Cell(Xmlport::"XP RT Utf8 Steps", false, 7, 0, 'H01', 'H01', 'H03');
        Observer.Expect('doc', 'ERROR: Could not process node Document. The following error occurred: after insert');
        Observer.Expect('rows', '1;20;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Root_Utf8_InsertError_Unused()
    begin
        Statement(Xmlport::"XP RT Utf8 Steps", 7, 0);
        Observer.Expect('error', 'Could not process node Document. The following error occurred: after insert');
        Observer.Expect('rows', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Root_Utf8_CommitError()
    begin
        Cell(Xmlport::"XP RT Utf8 Steps", false, 8, 0, 'H01', 'H01', 'H03');
        Observer.Expect('doc', 'ERROR: Could not process node Document. The following error occurred: after commit');
        Observer.Expect('rows', '1;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Root_Utf8_InsertCommitError()
    begin
        Cell(Xmlport::"XP RT Utf8 Steps", false, 9, 0, 'H01', 'H01', 'H03');
        Observer.Expect('doc', 'ERROR: Could not process node Document. The following error occurred: after insert commit');
        Observer.Expect('rows', '1;20;');
        Observer.Expect('durable', '1;20;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Msg')]
    procedure Root_Utf8_Message()
    begin
        Cell(Xmlport::"XP RT Utf8 Steps", false, 10, 0, 'H01', 'H01', 'H03');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('rows', '1;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Root_Utf8_Skip()
    begin
        Cell(Xmlport::"XP RT Utf8 Steps", false, 11, 0, 'H01', 'H01', 'H03');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>');
        Observer.Expect('rows', '1;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Root_Utf8_Break()
    begin
        Cell(Xmlport::"XP RT Utf8 Steps", false, 12, 0, 'H01', 'H01', 'H03');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>');
        Observer.Expect('rows', '1;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Root_Utf8_Quit()
    begin
        Cell(Xmlport::"XP RT Utf8 Steps", false, 13, 0, 'H01', 'H01', 'H03');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>');
        Observer.Expect('rows', '1;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Root_Utf8_Nested()
    begin
        Cell(Xmlport::"XP RT Utf8 Steps", false, 14, 0, 'H01', 'H01', 'H03');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('rows', '1;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Root_Utf8_PageRun()
    begin
        Cell(Xmlport::"XP RT Utf8 Steps", false, 15, 0, 'H01', 'H01', 'H03');
        Observer.Expect('doc', 'ERROR: Could not process node Document. The following error occurred: Unhandled UI: Page 50371');
        Observer.Expect('rows', '1;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Root_Utf8_PageRun_Unused()
    begin
        Unused(Xmlport::"XP RT Utf8 Steps", 15, 0);
        Observer.Expect('error', 'Could not process node Document. The following error occurred: Unhandled UI: Page 50371');
        Observer.Expect('rows', '1;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure Root_Utf8_PageRun_Handled()
    begin
        Cell(Xmlport::"XP RT Utf8 Steps", false, 15, 0, 'H01', 'H01', 'H03');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('rows', '1;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Root_Utf8_ReportRun()
    begin
        Cell(Xmlport::"XP RT Utf8 Steps", false, 16, 0, 'H01', 'H01', 'H03');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('rows', '1;30;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Root_Utf8_ReportRun_Unused()
    begin
        Unused(Xmlport::"XP RT Utf8 Steps", 16, 0);
        Observer.Expect('error', 'no raise');
        Observer.Expect('rows', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Root_Utf8_ReportRequest()
    begin
        Cell(Xmlport::"XP RT Utf8 Steps", false, 17, 0, 'H01', 'H01', 'H03');
        Observer.Expect('doc', 'ERROR: Could not process node Document. The following error occurred: Unhandled UI: RequestPage 50371');
        Observer.Expect('rows', '1;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Root_Utf8_ReportRequest_Unused()
    begin
        Unused(Xmlport::"XP RT Utf8 Steps", 17, 0);
        Observer.Expect('error', 'Could not process node Document. The following error occurred: Unhandled UI: RequestPage 50371');
        Observer.Expect('rows', '1;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RequestHandler')]
    procedure Root_Utf8_ReportRequest_Handled()
    begin
        Cell(Xmlport::"XP RT Utf8 Steps", false, 17, 0, 'H01', 'H01', 'H03');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('rows', '1;30;');
        Observer.Expect('durable', '1;30;');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf8_Insert()
    begin
        Cell(Xmlport::"XP RT Utf8 Steps", false, 0, 1, 'H04', 'H04', 'H04');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>30/1</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('rows', '1;20;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf8_Modify()
    begin
        Cell(Xmlport::"XP RT Utf8 Steps", false, 0, 2, 'H04', 'H04', 'H04');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>30/1</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('rows', '1;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf8_Delete()
    begin
        Cell(Xmlport::"XP RT Utf8 Steps", false, 0, 3, 'H04', 'H04', 'H04');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>30/1</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('rows', '');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf8_DeleteAll()
    begin
        Cell(Xmlport::"XP RT Utf8 Steps", false, 0, 4, 'H04', 'H04', 'H04');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>30/1</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('rows', '');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf8_Error()
    begin
        Cell(Xmlport::"XP RT Utf8 Steps", false, 0, 5, 'H04', 'H04', 'H04');
        Observer.Expect('doc', 'ERROR: Could not process node Line. The following error occurred: direct');
        Observer.Expect('rows', '1;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf8_Error_Unused()
    begin
        Statement(Xmlport::"XP RT Utf8 Steps", 0, 5);
        Observer.Expect('error', 'Could not process node Line. The following error occurred: direct');
        Observer.Expect('rows', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf8_GetFail()
    begin
        Cell(Xmlport::"XP RT Utf8 Steps", false, 0, 6, 'H04', 'H04', 'H04');
        Observer.Expect('doc', 'ERROR: The XP RT Mark does not exist. Identification fields and values: Entry=''999''');
        Observer.Expect('rows', '1;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf8_InsertError()
    begin
        Cell(Xmlport::"XP RT Utf8 Steps", false, 0, 7, 'H04', 'H04', 'H04');
        Observer.Expect('doc', 'ERROR: Could not process node Line. The following error occurred: after insert');
        Observer.Expect('rows', '1;20;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf8_InsertError_Unused()
    begin
        Statement(Xmlport::"XP RT Utf8 Steps", 0, 7);
        Observer.Expect('error', 'Could not process node Line. The following error occurred: after insert');
        Observer.Expect('rows', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf8_CommitError()
    begin
        Cell(Xmlport::"XP RT Utf8 Steps", false, 0, 8, 'H04', 'H04', 'H04');
        Observer.Expect('doc', 'ERROR: Could not process node Line. The following error occurred: after commit');
        Observer.Expect('rows', '1;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf8_InsertCommitError()
    begin
        Cell(Xmlport::"XP RT Utf8 Steps", false, 0, 9, 'H04', 'H04', 'H04');
        Observer.Expect('doc', 'ERROR: Could not process node Line. The following error occurred: after insert commit');
        Observer.Expect('rows', '1;20;');
        Observer.Expect('durable', '1;20;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Msg')]
    procedure Line_Utf8_Message()
    begin
        Cell(Xmlport::"XP RT Utf8 Steps", false, 0, 10, 'H04', 'H04', 'H04');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>30/1</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('rows', '1;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf8_Skip()
    begin
        Cell(Xmlport::"XP RT Utf8 Steps", false, 0, 11, 'H04', 'H04', 'H04');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>30/1</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('rows', '1;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf8_Break()
    begin
        Cell(Xmlport::"XP RT Utf8 Steps", false, 0, 12, 'H04', 'H04', 'H04');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('rows', '1;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf8_Quit()
    begin
        Cell(Xmlport::"XP RT Utf8 Steps", false, 0, 13, 'H04', 'H04', 'H04');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('rows', '1;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf8_Nested()
    begin
        Cell(Xmlport::"XP RT Utf8 Steps", false, 0, 14, 'H04', 'H04', 'H04');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>30/1</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('rows', '1;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf8_PageRun()
    begin
        Cell(Xmlport::"XP RT Utf8 Steps", false, 0, 15, 'H04', 'H04', 'H04');
        Observer.Expect('doc', 'ERROR: Could not process node Line. The following error occurred: Unhandled UI: Page 50371');
        Observer.Expect('rows', '1;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf8_PageRun_Unused()
    begin
        Unused(Xmlport::"XP RT Utf8 Steps", 0, 15);
        Observer.Expect('error', 'Could not process node Line. The following error occurred: Unhandled UI: Page 50371');
        Observer.Expect('rows', '1;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure Line_Utf8_PageRun_Handled()
    begin
        Cell(Xmlport::"XP RT Utf8 Steps", false, 0, 15, 'H04', 'H04', 'H04');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>30/1</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('rows', '1;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf8_ReportRun()
    begin
        Cell(Xmlport::"XP RT Utf8 Steps", false, 0, 16, 'H04', 'H04', 'H04');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>30/1</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('rows', '1;30;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf8_ReportRun_Unused()
    begin
        Unused(Xmlport::"XP RT Utf8 Steps", 0, 16);
        Observer.Expect('error', 'no raise');
        Observer.Expect('rows', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf8_ReportRequest()
    begin
        Cell(Xmlport::"XP RT Utf8 Steps", false, 0, 17, 'H04', 'H04', 'H04');
        Observer.Expect('doc', 'ERROR: Could not process node Line. The following error occurred: Unhandled UI: RequestPage 50371');
        Observer.Expect('rows', '1;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf8_ReportRequest_Unused()
    begin
        Unused(Xmlport::"XP RT Utf8 Steps", 0, 17);
        Observer.Expect('error', 'Could not process node Line. The following error occurred: Unhandled UI: RequestPage 50371');
        Observer.Expect('rows', '1;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RequestHandler')]
    procedure Line_Utf8_ReportRequest_Handled()
    begin
        Cell(Xmlport::"XP RT Utf8 Steps", false, 0, 17, 'H04', 'H04', 'H04');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>30/1</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('rows', '1;30;');
        Observer.Expect('durable', '1;30;');
        Observer.Verify();
    end;

    [Test]
    procedure Root_Utf8_SkipSecond()
    begin
        Cell(Xmlport::"XP RT Utf8 Steps", false, 11, 0, 'H02', 'H01', 'H03');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('rows', '1;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;

    [Test]
    procedure Root_Utf8_QuitSecond()
    begin
        Cell(Xmlport::"XP RT Utf8 Steps", false, 13, 0, 'H02', 'H01', 'H03');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('rows', '1;');
        Observer.Expect('durable', '1;');
        Observer.Verify();
    end;
}

xmlport 51382 "XP RT U16 Steps"
{
    // local object: U16 port, root once and zero with a linked line element.
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;

    schema
    {
        tableelement(Document; "XP RT Head")
        {
            MaxOccurs = Once;
            MinOccurs = Zero;
            textelement(SenderID)
            {
                TextType = Text;
                MinOccurs = Once;
                MaxOccurs = Once;
            }
            textelement(DocumentNumber)
            {
                TextType = Text;
                MinOccurs = Once;
                MaxOccurs = Once;
            }
            tableelement(Line; "XP RT Line")
            {
                MaxOccurs = Unbounded;
                MinOccurs = Once;
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference) { }
                textelement(Status) { }

                trigger OnAfterGetRecord()
                var
                    Head: Record "XP RT Head";
                    Mark: Record "XP RT Mark";
                    Ctl: Codeunit "XP RT Ctl";
                    TempBlob: Codeunit "Temp Blob";
                    OutS: OutStream;
                begin
                    Reference := Format(Line."Line No.") + '/' + Format(Line.Qty);
                    if Line."Line No." = Ctl.LineAt() then
                        case Ctl.LineMode() of
                            1:
                                begin
                                    Mark.Entry := 20;
                                    Mark.Insert();
                                end;
                            2:
                                begin
                                    Mark.Get(1);
                                    Mark.Modify();
                                end;
                            3:
                                begin
                                    Mark.Get(1);
                                    Mark.Delete();
                                end;
                            4:
                                begin
                                    Mark.DeleteAll();
                                end;
                            5:
                                begin
                                    Error('direct');
                                end;
                            6:
                                begin
                                    Mark.Get(999);
                                end;
                            7:
                                begin
                                    Mark.Entry := 20;
                                    Mark.Insert();
                                    Error('after insert');
                                end;
                            8:
                                begin
                                    Commit();
                                    Error('after commit');
                                end;
                            9:
                                begin
                                    Mark.Entry := 20;
                                    Mark.Insert();
                                    Commit();
                                    Error('after insert commit');
                                end;
                            10:
                                begin
                                    Message('m %1', Line."Line No.");
                                end;
                            11:
                                begin
                                    currXMLport.Skip();
                                end;
                            12:
                                begin
                                    currXMLport.Break();
                                end;
                            13:
                                begin
                                    currXMLport.Quit();
                                end;
                            14:
                                begin
                                    TempBlob.CreateOutStream(OutS);
                                    Head.SetRange("No.", 'H03');
                                    Xmlport.Export(Xmlport::"XP RT U16 Base", OutS, Head);
                                end;
                            15:
                                begin
                                    Page.Run(Page::"XP RT Card");
                                end;
                            16:
                                begin
                                    Report.Run(Report::"XP RT Rep", false);
                                end;
                            17:
                                begin
                                    Report.Run(Report::"XP RT Rep");
                                end;
                        end;
                end;
            }

            trigger OnAfterGetRecord()
                var
                    Head: Record "XP RT Head";
                    Mark: Record "XP RT Mark";
                    Ctl: Codeunit "XP RT Ctl";
                    TempBlob: Codeunit "Temp Blob";
                    OutS: OutStream;
            begin
                DocumentNumber := Document."No.";
                if Document."No." = Ctl.At() then
                    case Ctl.RootMode() of
                        1:
                            begin
                                Mark.Entry := 20;
                                Mark.Insert();
                            end;
                        2:
                            begin
                                Mark.Get(1);
                                Mark.Modify();
                            end;
                        3:
                            begin
                                Mark.Get(1);
                                Mark.Delete();
                            end;
                        4:
                            begin
                                Mark.DeleteAll();
                            end;
                        5:
                            begin
                                Error('direct');
                            end;
                        6:
                            begin
                                Mark.Get(999);
                            end;
                        7:
                            begin
                                Mark.Entry := 20;
                                Mark.Insert();
                                Error('after insert');
                            end;
                        8:
                            begin
                                Commit();
                                Error('after commit');
                            end;
                        9:
                            begin
                                Mark.Entry := 20;
                                Mark.Insert();
                                Commit();
                                Error('after insert commit');
                            end;
                        10:
                            begin
                                Message('m %1', Document."No.");
                            end;
                        11:
                            begin
                                currXMLport.Skip();
                            end;
                        12:
                            begin
                                currXMLport.Break();
                            end;
                        13:
                            begin
                                currXMLport.Quit();
                            end;
                        14:
                            begin
                                TempBlob.CreateOutStream(OutS);
                                Head.SetRange("No.", 'H03');
                                Xmlport.Export(Xmlport::"XP RT U16 Base", OutS, Head);
                            end;
                        15:
                            begin
                                Page.Run(Page::"XP RT Card");
                            end;
                        16:
                            begin
                                Report.Run(Report::"XP RT Rep", false);
                            end;
                        17:
                            begin
                                Report.Run(Report::"XP RT Rep");
                            end;
                    end;
            end;
        }
    }
}

xmlport 51383 "XP RT Utf8 Steps"
{
    // local object: Utf8 port, root once and zero with a linked line element.
    Format = Xml;
    FormatEvaluate = Legacy;
    Encoding = UTF8;
    UseRequestPage = false;
    Direction = Export;

    schema
    {
        tableelement(Document; "XP RT Head")
        {
            MaxOccurs = Once;
            MinOccurs = Zero;
            textelement(SenderID)
            {
                TextType = Text;
                MinOccurs = Once;
                MaxOccurs = Once;
            }
            textelement(DocumentNumber)
            {
                TextType = Text;
                MinOccurs = Once;
                MaxOccurs = Once;
            }
            tableelement(Line; "XP RT Line")
            {
                MaxOccurs = Unbounded;
                MinOccurs = Once;
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference) { }
                textelement(Status) { }

                trigger OnAfterGetRecord()
                var
                    Head: Record "XP RT Head";
                    Mark: Record "XP RT Mark";
                    Ctl: Codeunit "XP RT Ctl";
                    TempBlob: Codeunit "Temp Blob";
                    OutS: OutStream;
                begin
                    Reference := Format(Line."Line No.") + '/' + Format(Line.Qty);
                    if Line."Line No." = Ctl.LineAt() then
                        case Ctl.LineMode() of
                            1:
                                begin
                                    Mark.Entry := 20;
                                    Mark.Insert();
                                end;
                            2:
                                begin
                                    Mark.Get(1);
                                    Mark.Modify();
                                end;
                            3:
                                begin
                                    Mark.Get(1);
                                    Mark.Delete();
                                end;
                            4:
                                begin
                                    Mark.DeleteAll();
                                end;
                            5:
                                begin
                                    Error('direct');
                                end;
                            6:
                                begin
                                    Mark.Get(999);
                                end;
                            7:
                                begin
                                    Mark.Entry := 20;
                                    Mark.Insert();
                                    Error('after insert');
                                end;
                            8:
                                begin
                                    Commit();
                                    Error('after commit');
                                end;
                            9:
                                begin
                                    Mark.Entry := 20;
                                    Mark.Insert();
                                    Commit();
                                    Error('after insert commit');
                                end;
                            10:
                                begin
                                    Message('m %1', Line."Line No.");
                                end;
                            11:
                                begin
                                    currXMLport.Skip();
                                end;
                            12:
                                begin
                                    currXMLport.Break();
                                end;
                            13:
                                begin
                                    currXMLport.Quit();
                                end;
                            14:
                                begin
                                    TempBlob.CreateOutStream(OutS);
                                    Head.SetRange("No.", 'H03');
                                    Xmlport.Export(Xmlport::"XP RT U16 Base", OutS, Head);
                                end;
                            15:
                                begin
                                    Page.Run(Page::"XP RT Card");
                                end;
                            16:
                                begin
                                    Report.Run(Report::"XP RT Rep", false);
                                end;
                            17:
                                begin
                                    Report.Run(Report::"XP RT Rep");
                                end;
                        end;
                end;
            }

            trigger OnAfterGetRecord()
                var
                    Head: Record "XP RT Head";
                    Mark: Record "XP RT Mark";
                    Ctl: Codeunit "XP RT Ctl";
                    TempBlob: Codeunit "Temp Blob";
                    OutS: OutStream;
            begin
                DocumentNumber := Document."No.";
                if Document."No." = Ctl.At() then
                    case Ctl.RootMode() of
                        1:
                            begin
                                Mark.Entry := 20;
                                Mark.Insert();
                            end;
                        2:
                            begin
                                Mark.Get(1);
                                Mark.Modify();
                            end;
                        3:
                            begin
                                Mark.Get(1);
                                Mark.Delete();
                            end;
                        4:
                            begin
                                Mark.DeleteAll();
                            end;
                        5:
                            begin
                                Error('direct');
                            end;
                        6:
                            begin
                                Mark.Get(999);
                            end;
                        7:
                            begin
                                Mark.Entry := 20;
                                Mark.Insert();
                                Error('after insert');
                            end;
                        8:
                            begin
                                Commit();
                                Error('after commit');
                            end;
                        9:
                            begin
                                Mark.Entry := 20;
                                Mark.Insert();
                                Commit();
                                Error('after insert commit');
                            end;
                        10:
                            begin
                                Message('m %1', Document."No.");
                            end;
                        11:
                            begin
                                currXMLport.Skip();
                            end;
                        12:
                            begin
                                currXMLport.Break();
                            end;
                        13:
                            begin
                                currXMLport.Quit();
                            end;
                        14:
                            begin
                                TempBlob.CreateOutStream(OutS);
                                Head.SetRange("No.", 'H03');
                                Xmlport.Export(Xmlport::"XP RT U16 Base", OutS, Head);
                            end;
                        15:
                            begin
                                Page.Run(Page::"XP RT Card");
                            end;
                        16:
                            begin
                                Report.Run(Report::"XP RT Rep", false);
                            end;
                        17:
                            begin
                                Report.Run(Report::"XP RT Rep");
                            end;
                    end;
            end;
        }
    }
}

