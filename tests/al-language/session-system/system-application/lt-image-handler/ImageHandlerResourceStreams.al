// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/devenv-dotnet-introduction
// Scope: in-scope
// Fixtures used: Probe Observer (69160); System Application "Temp Blob"; Base Application "Image Handler Management" (5080); packaged resources under session/res;
//   the report "RXD Decl Word" (80040, reports/html-email-body/RxdDeclFixtures.al)
// Probe (al-runner issue 10021, round 2 of the runner review): the Image Handler Management GetImageSize (the ImageHandler constructor) on
// a stream that is not a Blob: a NavApp.GetResource stream (a text, a binary file, a Word document; with and without an encoding), and the
// streams of Report.RdlcLayout and Report.WordLayout. Observed: Position and EOS before, the result of GetImageSize, Position and EOS after
// it, and what the stream gives next (the bytes a CopyStream into a Temp Blob copies, and EOS). The same after a read of 2 characters.
// No resource holds a PNG: a new resource file would change the NavApp.ListResources results that other tests assert.
// Object id 74959.
// Measured on BC 27.5, 28.5 and 29.0 (the same on all three):
//   - GetImageSize answers Yes with 1x1 on every one of these streams (a text, a binary file, a Word document, the RDLC and the Word layout
//     of a report: none is an image the handler knows).
//   - Every stream is at Position 1 and not at its end before, and the same after GetImageSize; after a read of 2 characters it is at Position 3
//     before and after. The next CopyStream gets the whole file (28, 128, 5451, 2786 and 5894 bytes) or, after the read, 2 bytes less and then EOS Yes.
//   - Not asserted here: a PNG resource (8x4, the same Positions). A new resource file would change the results of the ListResources tests.

using System.Utilities;
using System.Text;
using System.Media;

codeunit 74959 "LT IH Resource Streams"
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
        Observer.Observe(Tag + ' before position', Format(InStr.Position()));
        Observer.Observe(Tag + ' before eos', Format(InStr.EOS()));
        Ok := Mgt.GetImageSize(InStr, Width, Height);
        Observer.Observe(Tag + ' size ok', Format(Ok));
        Observer.Observe(Tag + ' size', Format(Width) + 'x' + Format(Height));
        if not Ok then
            Observer.ObserveError(Tag + ' size error');
        Observer.Observe(Tag + ' after position', Format(InStr.Position()));
        Observer.Observe(Tag + ' after eos', Format(InStr.EOS()));
    end;

    local procedure Next(var Observer: Codeunit "Probe Observer"; Tag: Text; var InStr: InStream)
    var
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
    begin
        TempBlob.CreateOutStream(OutStr);
        CopyStream(OutStr, InStr);
        Observer.Observe(Tag + ' next copy length', Format(TempBlob.Length()));
        Observer.Observe(Tag + ' next eos', Format(InStr.EOS()));
    end;

    // Kind: 1 NavApp.GetResource(Name, InStream), 2 the same with TextEncoding::UTF8, 3 Report.RdlcLayout, 4 Report.WordLayout.
    local procedure Cases(var Observer: Codeunit "Probe Observer"; Tag: Text; Kind: Integer; Name: Text; ReadFirst: Boolean)
    var
        InStr: InStream;
        Part: Text;
    begin
        case Kind of
            1:
                NavApp.GetResource(Name, InStr);
            2:
                NavApp.GetResource(Name, InStr, TextEncoding::UTF8);
            3:
                Report.RdlcLayout(Report::"RXD Decl Word", InStr);
            4:
                Report.WordLayout(Report::"RXD Decl Word", InStr);
        end;
        if ReadFirst then
            InStr.ReadText(Part, 2);
        Size(Observer, Tag, InStr);
        Next(Observer, Tag, InStr);
    end;

    [Test]
    procedure GetImageSize_NavAppGetResource_Text()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cases(Observer, 'text', 1, 'greeting.txt', false);
        Cases(Observer, 'text read', 1, 'greeting.txt', true);
        Cases(Observer, 'text utf8', 2, 'greeting.txt', false);
        Observer.Expect('text before position', '1');
        Observer.Expect('text before eos', 'No');
        Observer.Expect('text size ok', 'Yes');
        Observer.Expect('text size', '1x1');
        Observer.Expect('text after position', '1');
        Observer.Expect('text after eos', 'No');
        Observer.Expect('text next copy length', '28');
        Observer.Expect('text next eos', 'No');
        Observer.Expect('text read before position', '3');
        Observer.Expect('text read before eos', 'No');
        Observer.Expect('text read size ok', 'Yes');
        Observer.Expect('text read size', '1x1');
        Observer.Expect('text read after position', '3');
        Observer.Expect('text read after eos', 'No');
        Observer.Expect('text read next copy length', '26');
        Observer.Expect('text read next eos', 'Yes');
        Observer.Expect('text utf8 before position', '1');
        Observer.Expect('text utf8 before eos', 'No');
        Observer.Expect('text utf8 size ok', 'Yes');
        Observer.Expect('text utf8 size', '1x1');
        Observer.Expect('text utf8 after position', '1');
        Observer.Expect('text utf8 after eos', 'No');
        Observer.Expect('text utf8 next copy length', '28');
        Observer.Expect('text utf8 next eos', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure GetImageSize_NavAppGetResource_Binary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cases(Observer, 'binary', 1, 'y18/high-bytes.bin', false);
        Cases(Observer, 'binary read', 1, 'y18/high-bytes.bin', true);
        Observer.Expect('binary before position', '1');
        Observer.Expect('binary before eos', 'No');
        Observer.Expect('binary size ok', 'Yes');
        Observer.Expect('binary size', '1x1');
        Observer.Expect('binary after position', '1');
        Observer.Expect('binary after eos', 'No');
        Observer.Expect('binary next copy length', '128');
        Observer.Expect('binary next eos', 'No');
        Observer.Expect('binary read before position', '3');
        Observer.Expect('binary read before eos', 'No');
        Observer.Expect('binary read size ok', 'Yes');
        Observer.Expect('binary read size', '1x1');
        Observer.Expect('binary read after position', '3');
        Observer.Expect('binary read after eos', 'No');
        Observer.Expect('binary read next copy length', '126');
        Observer.Expect('binary read next eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure GetImageSize_NavAppGetResource_WordDocument()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cases(Observer, 'docx', 1, 'trl/Y17LayR1.docx', false);
        Cases(Observer, 'docx read', 1, 'trl/Y17LayR1.docx', true);
        Observer.Expect('docx before position', '1');
        Observer.Expect('docx before eos', 'No');
        Observer.Expect('docx size ok', 'Yes');
        Observer.Expect('docx size', '1x1');
        Observer.Expect('docx after position', '1');
        Observer.Expect('docx after eos', 'No');
        Observer.Expect('docx next copy length', '5451');
        Observer.Expect('docx next eos', 'No');
        Observer.Expect('docx read before position', '3');
        Observer.Expect('docx read before eos', 'No');
        Observer.Expect('docx read size ok', 'Yes');
        Observer.Expect('docx read size', '1x1');
        Observer.Expect('docx read after position', '3');
        Observer.Expect('docx read after eos', 'No');
        Observer.Expect('docx read next copy length', '5449');
        Observer.Expect('docx read next eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure GetImageSize_RdlcLayoutStream()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cases(Observer, 'rdlc', 3, '', false);
        Cases(Observer, 'rdlc read', 3, '', true);
        Observer.Expect('rdlc before position', '1');
        Observer.Expect('rdlc before eos', 'No');
        Observer.Expect('rdlc size ok', 'Yes');
        Observer.Expect('rdlc size', '1x1');
        Observer.Expect('rdlc after position', '1');
        Observer.Expect('rdlc after eos', 'No');
        Observer.Expect('rdlc next copy length', '2786');
        Observer.Expect('rdlc next eos', 'No');
        Observer.Expect('rdlc read before position', '3');
        Observer.Expect('rdlc read before eos', 'No');
        Observer.Expect('rdlc read size ok', 'Yes');
        Observer.Expect('rdlc read size', '1x1');
        Observer.Expect('rdlc read after position', '3');
        Observer.Expect('rdlc read after eos', 'No');
        Observer.Expect('rdlc read next copy length', '2784');
        Observer.Expect('rdlc read next eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure GetImageSize_WordLayoutStream()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cases(Observer, 'word', 4, '', false);
        Cases(Observer, 'word read', 4, '', true);
        Observer.Expect('word before position', '1');
        Observer.Expect('word before eos', 'No');
        Observer.Expect('word size ok', 'Yes');
        Observer.Expect('word size', '1x1');
        Observer.Expect('word after position', '1');
        Observer.Expect('word after eos', 'No');
        Observer.Expect('word next copy length', '5894');
        Observer.Expect('word next eos', 'No');
        Observer.Expect('word read before position', '3');
        Observer.Expect('word read before eos', 'No');
        Observer.Expect('word read size ok', 'Yes');
        Observer.Expect('word read size', '1x1');
        Observer.Expect('word read after position', '3');
        Observer.Expect('word read after eos', 'No');
        Observer.Expect('word read next copy length', '5892');
        Observer.Expect('word read next eos', 'Yes');
        Observer.Verify();
    end;
}
