// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/devenv-dotnet-introduction
// Scope: in-scope
// Fixtures used: Probe Observer (69160), "LT IH Images" (72991); System Application "Temp Blob", "Base64 Convert"; Base Application "Image Handler Management" (5080)
// Probe (al-runner issue 10021, round 1 of the runner review): the InStream state at the ImageHandler constructor (Image Handler Management
// GetImageSize) for streams that do not simply read a Blob from its start: a stream that was never created, one that a Report layout
// call left, one after Base64 Convert ToBase64 (with and without line breaks), after HttpContent WriteFrom, and one that HttpContent
// ReadAs wrote. Then what GetImageSize leaves for the next reader of the same InStream: HttpContent WriteFrom, ToBase64 and CopyStream
// after a GetImageSize. Every step reads the PNG 8 x 4 of "LT IH Images" (95 bytes). Object id 74953.
// Measured on BC 27.5, 28.5 and 29.0 (the same on all three, with one difference):
//   - A stream that was never created, and one that Report RdlcLayout or WordLayout left on a processing-only report (they return false),
//     give false and the error "variable not initialized" with the code NotInitialized.
//   - A stream that ToBase64 (with or without line breaks) read: GetImageSize gives 8x4. After ToBase64 the stream is at Position 1 and not
//     at its end on BC 28 and 29, and at the end (Position 96, EOS Yes) on BC 27.
//   - After HttpContent WriteFrom(InStream) the stream is at Position 1 and GetImageSize gives 8x4; the content holds the 95 bytes.
//   - A stream from HttpContent ReadAs gives 8x4 at Position 1, and after a read of 2 characters at Position 3. A second ReadAs of the same
//     content gives an empty stream.
//   - GetImageSize leaves the stream at its start: after it HttpContent WriteFrom, ToBase64 and CopyStream still see all 95 bytes.

using System.Media;
using System.Utilities;
using System.Text;

report 74954 "LT IH Proc Report"
{
    ProcessingOnly = true;
}

codeunit 74953 "LT IH Stream States"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Size(var Observer: Codeunit "Probe Observer"; Tag: Text; var InStr: InStream)
    var
        Mgt: Codeunit "Image Handler Management";
        Width: Integer;
        Height: Integer;
        Ok: Boolean;
    begin
        Width := -1;
        Height := -1;
        ClearLastError();
        Ok := Mgt.GetImageSize(InStr, Width, Height);
        Observer.Observe(Tag + ' size ok', Format(Ok));
        Observer.Observe(Tag + ' size', Format(Width) + 'x' + Format(Height));
        if not Ok then
            Observer.ObserveError(Tag + ' size error');
    end;

    local procedure State(var Observer: Codeunit "Probe Observer"; Tag: Text; var InStr: InStream)
    begin
        Observer.Observe(Tag + ' position', Format(InStr.Position));
        Observer.Observe(Tag + ' eos', Format(InStr.EOS));
    end;

    [Test]
    procedure GetImageSize_NeverCreatedStream()
    var
        Observer: Codeunit "Probe Observer";
        InStr: InStream;
    begin
        Size(Observer, 'never created', InStr);
        Observer.Expect('never created size ok', 'No');
        Observer.Expect('never created size', '-1x-1');
        Observer.Expect('never created size error|text', 'Microsoft.Dynamics.Nav.Runtime.NavInStream variable not initialized.');
        Observer.Expect('never created size error|code', 'NotInitialized');
        Observer.Verify();
    end;

    [Test]
    procedure GetImageSize_AfterRdlcLayoutOfProcessingOnlyReport()
    var
        Observer: Codeunit "Probe Observer";
        InStr: InStream;
        Got: Boolean;
    begin
        Got := Report.RdlcLayout(Report::"LT IH Proc Report", InStr);
        Observer.Observe('rdlc layout got', Format(Got));
        Size(Observer, 'after rdlc layout', InStr);
        Observer.Expect('rdlc layout got', 'No');
        Observer.Expect('after rdlc layout size ok', 'No');
        Observer.Expect('after rdlc layout size', '-1x-1');
        Observer.Expect('after rdlc layout size error|text', 'Microsoft.Dynamics.Nav.Runtime.NavInStream variable not initialized.');
        Observer.Expect('after rdlc layout size error|code', 'NotInitialized');
        Observer.Verify();
    end;

    [Test]
    procedure GetImageSize_AfterWordLayoutOfProcessingOnlyReport()
    var
        Observer: Codeunit "Probe Observer";
        InStr: InStream;
        Got: Boolean;
    begin
        Got := Report.WordLayout(Report::"LT IH Proc Report", InStr);
        Observer.Observe('word layout got', Format(Got));
        Size(Observer, 'after word layout', InStr);
        Observer.Expect('word layout got', 'No');
        Observer.Expect('after word layout size ok', 'No');
        Observer.Expect('after word layout size', '-1x-1');
        Observer.Expect('after word layout size error|text', 'Microsoft.Dynamics.Nav.Runtime.NavInStream variable not initialized.');
        Observer.Expect('after word layout size error|code', 'NotInitialized');
        Observer.Verify();
    end;

    [Test]
    procedure GetImageSize_AfterToBase64()
    var
        Observer: Codeunit "Probe Observer";
        Images: Codeunit "LT IH Images";
        Base64: Codeunit "Base64 Convert";
        Source: Codeunit "Temp Blob";
        InStr: InStream;
        Text: Text;
    begin
        Images.Load('png8x4', Source);
        Source.CreateInStream(InStr);
        Text := Base64.ToBase64(InStr);
        Observer.Observe('plain text length', Format(StrLen(Text)));
        State(Observer, 'after plain', InStr);
        Size(Observer, 'after plain', InStr);
        State(Observer, 'after plain size', InStr);

        Source.CreateInStream(InStr);
        Text := Base64.ToBase64(InStr, false);
        Observer.Observe('no breaks text length', Format(StrLen(Text)));
        State(Observer, 'after no breaks', InStr);
        Size(Observer, 'after no breaks', InStr);
        State(Observer, 'after no breaks size', InStr);

        Source.CreateInStream(InStr);
        Text := Base64.ToBase64(InStr, true);
        Observer.Observe('breaks text length', Format(StrLen(Text)));
        State(Observer, 'after breaks', InStr);
        Size(Observer, 'after breaks', InStr);
        State(Observer, 'after breaks size', InStr);
        Observer.Expect('plain text length', '128');
#if BC28PLUS
        Observer.Expect('after plain position', '1');
#else
        Observer.Expect('after plain position', '96');
#endif
#if BC28PLUS
        Observer.Expect('after plain eos', 'No');
#else
        Observer.Expect('after plain eos', 'Yes');
#endif
        Observer.Expect('after plain size ok', 'Yes');
        Observer.Expect('after plain size', '8x4');
#if BC28PLUS
        Observer.Expect('after plain size position', '1');
#else
        Observer.Expect('after plain size position', '96');
#endif
#if BC28PLUS
        Observer.Expect('after plain size eos', 'No');
#else
        Observer.Expect('after plain size eos', 'Yes');
#endif
        Observer.Expect('no breaks text length', '128');
#if BC28PLUS
        Observer.Expect('after no breaks position', '1');
#else
        Observer.Expect('after no breaks position', '96');
#endif
#if BC28PLUS
        Observer.Expect('after no breaks eos', 'No');
#else
        Observer.Expect('after no breaks eos', 'Yes');
#endif
        Observer.Expect('after no breaks size ok', 'Yes');
        Observer.Expect('after no breaks size', '8x4');
#if BC28PLUS
        Observer.Expect('after no breaks size position', '1');
#else
        Observer.Expect('after no breaks size position', '96');
#endif
#if BC28PLUS
        Observer.Expect('after no breaks size eos', 'No');
#else
        Observer.Expect('after no breaks size eos', 'Yes');
#endif
        Observer.Expect('breaks text length', '130');
#if BC28PLUS
        Observer.Expect('after breaks position', '1');
#else
        Observer.Expect('after breaks position', '96');
#endif
#if BC28PLUS
        Observer.Expect('after breaks eos', 'No');
#else
        Observer.Expect('after breaks eos', 'Yes');
#endif
        Observer.Expect('after breaks size ok', 'Yes');
        Observer.Expect('after breaks size', '8x4');
#if BC28PLUS
        Observer.Expect('after breaks size position', '1');
#else
        Observer.Expect('after breaks size position', '96');
#endif
#if BC28PLUS
        Observer.Expect('after breaks size eos', 'No');
#else
        Observer.Expect('after breaks size eos', 'Yes');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure GetImageSize_AfterHttpContentWriteFrom()
    var
        Observer: Codeunit "Probe Observer";
        Images: Codeunit "LT IH Images";
        Base64: Codeunit "Base64 Convert";
        Source: Codeunit "Temp Blob";
        Content: HttpContent;
        InStr: InStream;
        Back: InStream;
    begin
        Images.Load('png8x4', Source);
        Source.CreateInStream(InStr);
        Content.WriteFrom(InStr);
        State(Observer, 'after write from', InStr);
        Size(Observer, 'after write from', InStr);
        State(Observer, 'after write from size', InStr);
        Content.ReadAs(Back);
        Observer.Observe('content bytes', Format(StrLen(Base64.ToBase64(Back))));
        Observer.Expect('after write from position', '1');
        Observer.Expect('after write from eos', 'No');
        Observer.Expect('after write from size ok', 'Yes');
        Observer.Expect('after write from size', '8x4');
        Observer.Expect('after write from size position', '1');
        Observer.Expect('after write from size eos', 'No');
        Observer.Expect('content bytes', '128');
        Observer.Verify();
    end;

    [Test]
    procedure GetImageSize_HttpContentReadAs()
    var
        Observer: Codeunit "Probe Observer";
        Images: Codeunit "LT IH Images";
        Base64: Codeunit "Base64 Convert";
        Source: Codeunit "Temp Blob";
        Content: HttpContent;
        InStr: InStream;
        Back: InStream;
        Again: InStream;
    begin
        Images.Load('png8x4', Source);
        Source.CreateInStream(InStr);
        Content.WriteFrom(InStr);
        Content.ReadAs(Back);
        State(Observer, 'read as', Back);
        Size(Observer, 'read as', Back);
        State(Observer, 'read as size', Back);
        Size(Observer, 'read as twice', Back);
        State(Observer, 'read as twice', Back);
        Content.ReadAs(Again);
        Observer.Observe('read as again bytes', Format(StrLen(Base64.ToBase64(Again))));
        Observer.Expect('read as position', '1');
        Observer.Expect('read as eos', 'No');
        Observer.Expect('read as size ok', 'Yes');
        Observer.Expect('read as size', '8x4');
        Observer.Expect('read as size position', '1');
        Observer.Expect('read as size eos', 'No');
        Observer.Expect('read as twice size ok', 'Yes');
        Observer.Expect('read as twice size', '8x4');
        Observer.Expect('read as twice position', '1');
        Observer.Expect('read as twice eos', 'No');
        Observer.Expect('read as again bytes', '0');
        Observer.Verify();
    end;

    [Test]
    procedure GetImageSize_HttpContentReadAs_ReadFirst()
    var
        Observer: Codeunit "Probe Observer";
        Images: Codeunit "LT IH Images";
        Source: Codeunit "Temp Blob";
        Content: HttpContent;
        InStr: InStream;
        Back: InStream;
        Part: Text;
    begin
        Images.Load('png8x4', Source);
        Source.CreateInStream(InStr);
        Content.WriteFrom(InStr);
        Content.ReadAs(Back);
        Back.ReadText(Part, 2);
        State(Observer, 'read as after read', Back);
        Size(Observer, 'read as after read', Back);
        State(Observer, 'read as after read size', Back);
        Observer.Expect('read as after read position', '3');
        Observer.Expect('read as after read eos', 'No');
        Observer.Expect('read as after read size ok', 'Yes');
        Observer.Expect('read as after read size', '8x4');
        Observer.Expect('read as after read size position', '3');
        Observer.Expect('read as after read size eos', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure GetImageSize_ThenNextReader()
    var
        Observer: Codeunit "Probe Observer";
        Images: Codeunit "LT IH Images";
        Base64: Codeunit "Base64 Convert";
        Source: Codeunit "Temp Blob";
        Target: Codeunit "Temp Blob";
        Content: HttpContent;
        InStr: InStream;
        Back: InStream;
        OutStr: OutStream;
    begin
        Images.Load('png8x4', Source);
        Source.CreateInStream(InStr);
        Size(Observer, 'then write from', InStr);
        Content.WriteFrom(InStr);
        Content.ReadAs(Back);
        Observer.Observe('write from after size bytes', Format(StrLen(Base64.ToBase64(Back))));

        Source.CreateInStream(InStr);
        Size(Observer, 'then to base64', InStr);
        Observer.Observe('to base64 after size length', Format(StrLen(Base64.ToBase64(InStr))));

        Source.CreateInStream(InStr);
        Size(Observer, 'then copy', InStr);
        Target.CreateOutStream(OutStr);
        CopyStream(OutStr, InStr);
        Observer.Observe('copy after size length', Format(Target.Length()));
        Observer.Expect('then write from size ok', 'Yes');
        Observer.Expect('then write from size', '8x4');
        Observer.Expect('write from after size bytes', '128');
        Observer.Expect('then to base64 size ok', 'Yes');
        Observer.Expect('then to base64 size', '8x4');
        Observer.Expect('to base64 after size length', '128');
        Observer.Expect('then copy size ok', 'Yes');
        Observer.Expect('then copy size', '8x4');
        Observer.Expect('copy after size length', '95');
        Observer.Verify();
    end;

    [Test]
    procedure HttpContentReadAs_Twice()
    var
        Observer: Codeunit "Probe Observer";
        Images: Codeunit "LT IH Images";
        Base64: Codeunit "Base64 Convert";
        Source: Codeunit "Temp Blob";
        Content: HttpContent;
        InStr: InStream;
        First: InStream;
        Second: InStream;
    begin
        Images.Load('png8x4', Source);
        Source.CreateInStream(InStr);
        Content.WriteFrom(InStr);
        Content.ReadAs(First);
        State(Observer, 'first', First);
        Observer.Observe('first bytes', Format(StrLen(Base64.ToBase64(First))));
        State(Observer, 'first after to base64', First);
        Content.ReadAs(Second);
        State(Observer, 'second', Second);
        Observer.Observe('second bytes', Format(StrLen(Base64.ToBase64(Second))));
        Observer.Expect('first position', '1');
        Observer.Expect('first eos', 'No');
        Observer.Expect('first bytes', '128');
        Observer.Expect('first after to base64 position', '1');
        Observer.Expect('first after to base64 eos', 'No');
        Observer.Expect('second position', '1');
        Observer.Expect('second eos', 'Yes');
        Observer.Expect('second bytes', '0');
        Observer.Verify();
    end;
}
