// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/report-saveas-method
// Scope: in-scope
// Fixtures used: used by test codeunit 52328 "Test Report Document Ready"
// Facts: a manually bound subscriber of codeunit ReportManagement, event OnAfterDocumentReady, records what the event passes and, by mode,
//   writes to TargetStream or sets Success. The reports differ only in their layout.
// local object: the subscriber and its reports belong to this topic only.

codeunit 52326 "LT DocReady Log"
{
    SingleInstance = true;

    var
        CallCount: Integer;
        Mode: Integer;
        SuccessOnEntry: Boolean;
        DocType: Text;
        Document: Text;

    procedure Reset(NewMode: Integer)
    begin
        CallCount := 0;
        Mode := NewMode;
        SuccessOnEntry := false;
        DocType := '';
        Document := '';
    end;

    procedure Add(NewDocType: Text; NewSuccess: Boolean; NewDocument: Text)
    begin
        CallCount += 1;
        DocType := NewDocType;
        SuccessOnEntry := NewSuccess;
        Document := NewDocument;
    end;

    procedure Calls(): Integer
    begin
        exit(CallCount);
    end;

    procedure GetMode(): Integer
    begin
        exit(Mode);
    end;

    procedure GetSuccessOnEntry(): Boolean
    begin
        exit(SuccessOnEntry);
    end;

    procedure GetDocType(): Text
    begin
        exit(DocType);
    end;

    procedure GetDocument(): Text
    begin
        exit(Document);
    end;

    // Length and the first bytes of a stream; a byte outside printable ASCII is written as #nnn#.
    procedure Describe(var TempBlob: Codeunit "Temp Blob"): Text
    var
        InStr: InStream;
        B: Byte;
        Head: Text;
        C: Char;
        I: Integer;
        N: Integer;
    begin
        TempBlob.CreateInStream(InStr);
        while (N < 8) and (not InStr.EOS) do begin
            InStr.Read(B);
            C := B;
            I := B;
            if (I >= 32) and (I < 127) then
                Head += Format(C)
            else
                Head += '#' + Format(I) + '#';
            N += 1;
        end;
        exit(StrSubstNo('len=%1 head=%2', TempBlob.Length(), Head));
    end;
}

codeunit 52327 "LT DocReady Subscriber"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterDocumentReady', '', false, false)]
    local procedure OnReady(ObjectId: Integer; ObjectPayload: JsonObject; DocumentStream: InStream; var TargetStream: OutStream; var Success: Boolean)
    var
        Log: Codeunit "LT DocReady Log";
        TempBlob: Codeunit "Temp Blob";
        Copy: OutStream;
        Token: JsonToken;
        DocType: Text;
        SuccessOnEntry: Boolean;
    begin
        if not (ObjectId in [52329 .. 52333]) then
            exit;
        SuccessOnEntry := Success;
        if ObjectPayload.Get('documenttype', Token) then
            DocType := Token.AsValue().AsText();
        TempBlob.CreateOutStream(Copy);
        CopyStream(Copy, DocumentStream);
        Log.Add(DocType, SuccessOnEntry, Log.Describe(TempBlob));
        if Log.GetMode() in [1, 3, 4] then
            TargetStream.WriteText('SUB');
        if Log.GetMode() in [2, 3] then
            Success := true;
        if Log.GetMode() = 4 then
            Success := false;
    end;
}

report 52329 "LT DocReady No Layout"
{
    UsageCategory = None;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
            column(Number; Number) { }
        }
    }
}

report 52330 "LT DocReady Rdlc"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = ReadyRdlc;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
            column(AmNum; Number) { }
            column(AmReq; 'v') { }
            column(AmMark; 'v') { }
        }
    }

    rendering
    {
        layout(ReadyRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/layouts-saveas/LtAmRdlcText.rdlc';
        }
    }
}

report 52331 "LT DocReady Word"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = ReadyWord;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
            column(Number; Number) { }
        }
    }

    rendering
    {
        layout(ReadyWord)
        {
            Type = Word;
            LayoutFile = './reports/layouts-saveas/LtXmsWord.docx';
        }
    }
}

report 52332 "LT DocReady Excel"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = ReadyExcel;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
            column(Number; Number) { }
        }
    }

    rendering
    {
        layout(ReadyExcel)
        {
            Type = Excel;
            LayoutFile = './reports/layouts-saveas/LtXmsExcel.xlsx';
        }
    }
}

report 52333 "LT DocReady Processing"
{
    UsageCategory = None;
    UseRequestPage = false;
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
        }
    }
}
