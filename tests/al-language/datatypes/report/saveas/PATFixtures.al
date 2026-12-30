// Fixtures of PATPdfAttachmentTests.Codeunit.al: attachments that OnPreRendering puts into the RenderingPayload of a PDF.
// local object: the reports, report extensions, the payload builder and the reader below are what the tests check.
codeunit 97140 "PAT State"
{
    SingleInstance = true;

    var
        Own: Text;
        Ext: Text;
        Post: Text;
        Log: Text;

    procedure Reset()
    begin
        Own := '';
        Ext := '';
        Post := '';
        Log := '';
    end;

    procedure SetOwn(Value: Text)
    begin
        Own := Value;
    end;

    procedure SetExt(Value: Text)
    begin
        Ext := Value;
    end;

    procedure SetPost(Value: Text)
    begin
        Post := Value;
    end;

    procedure GetOwn(): Text
    begin
        exit(Own);
    end;

    procedure GetExt(): Text
    begin
        exit(Ext);
    end;

    procedure GetPost(): Text
    begin
        exit(Post);
    end;

    procedure AddLog(Value: Text)
    begin
        Log += Value + ';';
    end;

    procedure GetLog(): Text
    begin
        exit(Log);
    end;
}

// Builds the payload of one scenario. 'pre(<scenario>,<n>)' in the log says how many attachments the payload held on entry.
codeunit 97141 "PAT Payload"
{
    procedure Content(Name: Text): Text
    begin
        exit('<doc name="' + Name + '">grü€</doc>');
    end;

    local procedure Add(var Pdf: Codeunit "PDF Document"; Name: Text; Rel: Integer; Primary: Boolean)
    var
        Blob: Codeunit "Temp Blob";
        OutStr: OutStream;
        InStr: InStream;
    begin
        Blob.CreateOutStream(OutStr, TextEncoding::UTF8);
        OutStr.WriteText(Content(Name));
        Blob.CreateInStream(InStr);
        Pdf.AddAttachment(Name, Enum::"PDF Attach. Data Relationship".FromInteger(Rel), 'text/xml', InStr, 'desc of ' + Name, Primary);
    end;

    procedure Apply(Scenario: Text; var Payload: JsonObject)
    var
        State: Codeunit "PAT State";
        Pdf: Codeunit "PDF Document";
        Token: JsonToken;
        Items: JsonArray;
        Item: JsonObject;
        Before: Text;
        i: Integer;
    begin
        Before := 'none';
        if Payload.Contains('attachments') then begin
            Payload.Get('attachments', Token);
            Before := 'n' + Format(Token.AsArray().Count());
        end;
        State.AddLog('pre(' + Scenario + ',' + Before + ')');
        Pdf.Initialize();
        case Scenario of
            '', 'NONE':
                exit;
            'ONE':
                Add(Pdf, 'factur-x.xml', 2, true);
            'ONEDATA':
                Add(Pdf, 'data.xml', 0, false);
            'THREE':
                begin
                    Add(Pdf, 'xrechnung.xml', 2, true);
                    Add(Pdf, 'notes.txt', 0, false);
                    Add(Pdf, 'Alpha.csv', 1, false);
                end;
            'ORDER':
                begin
                    Add(Pdf, 'b.xml', 0, false);
                    Add(Pdf, 'a2.xml', 0, false);
                    Add(Pdf, 'C.xml', 0, false);
                    Add(Pdf, 'a_.xml', 0, false);
                    Add(Pdf, 'a.xml', 0, false);
                    Add(Pdf, 'a-b.xml', 0, false);
                    Add(Pdf, 'a b.xml', 0, false);
                    Add(Pdf, 'B2.xml', 0, false);
                    Add(Pdf, '10.xml', 0, false);
                    Add(Pdf, '9.xml', 0, false);
                    Add(Pdf, '_z.xml', 0, false);
                end;
            'ALPHA':
                Add(Pdf, 'alpha.txt', 0, false);
            'ZULU':
                Add(Pdf, 'zulu.txt', 0, false);
            'PRIMA':
                Add(Pdf, 'factur-x.xml', 0, true);
            'PRIMB':
                Add(Pdf, 'xrechnung.xml', 0, true);
            'REL':
                for i := 0 to 4 do
                    Add(Pdf, 'rel' + Format(i) + '.xml', i, false);
            'DUPAL':
                begin
                    Add(Pdf, 'twice.xml', 0, false);
                    Add(Pdf, 'twice.xml', 0, false);
                end;
            'DUPCASE':
                begin
                    Add(Pdf, 'twice.xml', 0, false);
                    Add(Pdf, 'TWICE.xml', 0, false);
                end;
            'REVCASE':
                begin
                    Add(Pdf, 'TWICE.xml', 0, false);
                    Add(Pdf, 'twice.xml', 0, false);
                end;
            'NONASCII':
                Add(Pdf, 'Rechnung-ä€ж.xml', 0, false);
            'NONASCII2':
                begin
                    Add(Pdf, 'z.xml', 0, false);
                    Add(Pdf, 'ä.xml', 0, false);
                    Add(Pdf, 'a.xml', 0, false);
                end;
            'PRIMOTHER':
                Add(Pdf, 'other.xml', 0, true);
            'PRIMZUG':
                Add(Pdf, 'zugferd-invoice.xml', 0, true);
            'PRIMCASE':
                Add(Pdf, 'Factur-X.xml', 0, true);
            'TWOINV':
                begin
                    Add(Pdf, 'factur-x.xml', 0, true);
                    Add(Pdf, 'xrechnung.xml', 0, false);
                end;
            'TWONOPRIM':
                begin
                    Add(Pdf, 'xrechnung.xml', 0, false);
                    Add(Pdf, 'other.txt', 0, false);
                end;
            'TWOINVNOPRIM':
                begin
                    Add(Pdf, 'factur-x.xml', 0, false);
                    Add(Pdf, 'xrechnung.xml', 0, false);
                end;
            'ZUGNOPRIM':
                Add(Pdf, 'zugferd-invoice.xml', 0, false);
            else
                if Scenario.StartsWith('TWO:') then begin
                    Add(Pdf, 'first.bin', 0, false);
                    Add(Pdf, 'second.bin', 0, false);
                end else
                    if Scenario.StartsWith('PMIME:') then
                        Add(Pdf, 'factur-x.xml', 0, true)
                    else
                        Add(Pdf, 'factur-x.xml', 0, false);
        end;
        Pdf.ToJson(Payload);
        Payload.Get('attachments', Token);
        Items := Token.AsArray();
        Items.Get(0, Token);
        Item := Token.AsObject();
        case Scenario of
            'DUPRAW':
                Items.Add(Item.Clone());
            'MISSFILE':
                Item.Replace('filename', 'C:\no-such-folder\no-such-file.xml');
            'EMPTYFILE':
                Item.Replace('filename', '');
            'NOFILE':
                Item.Remove('filename');
            'NONAME':
                Item.Remove('name');
            'EMPTYNAME':
                Item.Replace('name', '');
            'NOMIME':
                Item.Remove('mimetype');
            'NOREL':
                Item.Remove('relationship');
            'REL4':
                Item.Replace('relationship', '4');
            'REL9':
                Item.Replace('relationship', '9');
            'RELM1':
                Item.Replace('relationship', '-1');
            'RELNAME':
                Item.Replace('relationship', 'Alternative');
            'RELTEXT':
                Item.Replace('relationship', 'abc');
            'RELEMPTY':
                Item.Replace('relationship', '');
            'NODESC':
                Item.Remove('description');
            'EINVNOPRIM':
                Payload.Add('saveformat', '2');
            'EINVNOPRIMOTHER':
                begin
                    Item.Replace('name', 'other.xml');
                    Payload.Add('saveformat', '2');
                end;
            'EINVPRIMABSENT':
                begin
                    Item.Replace('name', 'other.xml');
                    Payload.Add('saveformat', '2');
                    Payload.Add('primaryDocument', 'factur-x.xml');
                end;
            'EINVPRIMDIFF':
                begin
                    Payload.Add('saveformat', '2');
                    Payload.Add('primaryDocument', 'other.xml');
                end;
            'PRIMNOFMT':
                Payload.Add('primaryDocument', 'factur-x.xml');
            'PRIMNOFMTOTHER':
                begin
                    Item.Replace('name', 'other.xml');
                    Payload.Add('primaryDocument', 'other.xml');
                end;
            'PDFA':
                Payload.Add('saveformat', '1');
            'FMT9':
                Payload.Add('saveformat', '9');
            'EINVEMPTY':
                begin
                    Items.RemoveAt(0);
                    Payload.Add('saveformat', '2');
                end;
            'EMPTYARR':
                Items.RemoveAt(0);
        end;
        if Scenario.StartsWith('MIME:') then
            Item.Replace('mimetype', CopyStr(Scenario, 6));
        if Scenario.StartsWith('PMIME:') then
            Item.Replace('mimetype', CopyStr(Scenario, 7));
        if Scenario.StartsWith('TWO:') then begin
            Item.Replace('mimetype', SelectStr(1, CopyStr(Scenario, 5)));
            Items.Get(1, Token);
            Token.AsObject().Replace('mimetype', SelectStr(2, CopyStr(Scenario, 5)));
        end;
    end;
}

report 97140 "PAT Own Trigger"
{
    DefaultLayout = RDLC;
    RDLCLayout = './reports/pdf-attachments/PATReport.rdl';

    dataset
    {
        dataitem(Loop; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(Value; Loop.Number) { }
        }
    }

    // With a Post scenario set, the report runs itself once more from here.
    trigger OnPostReport()
    var
        State: Codeunit "PAT State";
        Reader: Codeunit "PAT Reader";
        Inner: Text;
        Saved: Text;
    begin
        State.AddLog('post');
        Inner := State.GetPost();
        if Inner = '' then
            exit;
        State.SetPost('');
        Saved := State.GetOwn();
        State.SetOwn(Inner);
        State.AddLog('inner:' + Reader.Observe(Report::"PAT Own Trigger", false));
        State.SetOwn(Saved);
    end;

    trigger OnPreRendering(var RenderingPayload: JsonObject)
    var
        State: Codeunit "PAT State";
        Payload: Codeunit "PAT Payload";
    begin
        Payload.Apply(State.GetOwn(), RenderingPayload);
    end;
}

report 97141 "PAT Plain"
{
    DefaultLayout = RDLC;
    RDLCLayout = './reports/pdf-attachments/PATReport.rdl';

    dataset
    {
        dataitem(Loop; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(Value; Loop.Number) { }
        }
    }
}

reportextension 97140 "PAT Plain Ext" extends "PAT Plain"
{
    trigger OnPreRendering(var RenderingPayload: JsonObject)
    var
        State: Codeunit "PAT State";
        Payload: Codeunit "PAT Payload";
    begin
        Payload.Apply(State.GetExt(), RenderingPayload);
    end;
}

report 97142 "PAT Both"
{
    DefaultLayout = RDLC;
    RDLCLayout = './reports/pdf-attachments/PATReport.rdl';

    dataset
    {
        dataitem(Loop; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(Value; Loop.Number) { }
        }
    }

    trigger OnPreRendering(var RenderingPayload: JsonObject)
    var
        State: Codeunit "PAT State";
        Payload: Codeunit "PAT Payload";
    begin
        State.AddLog('own');
        Payload.Apply(State.GetOwn(), RenderingPayload);
    end;
}

reportextension 97141 "PAT Both Ext" extends "PAT Both"
{
    trigger OnPreRendering(var RenderingPayload: JsonObject)
    var
        State: Codeunit "PAT State";
        Payload: Codeunit "PAT Payload";
    begin
        State.AddLog('ext');
        Payload.Apply(State.GetExt(), RenderingPayload);
    end;
}

// Saves a report as PDF and reads the result back with "PDF Document", and the PDF objects from its bytes.
codeunit 97142 "PAT Reader"
{
    var
        Blob: Codeunit "Temp Blob";
        Out: Text;

    [TryFunction]
    local procedure TrySave(ReportId: Integer; UseVariable: Boolean)
    var
        Own: Report "PAT Own Trigger";
        Plain: Report "PAT Plain";
        Both: Report "PAT Both";
        OutStr: OutStream;
    begin
        Blob.CreateOutStream(OutStr);
        if not UseVariable then begin
            Report.SaveAs(ReportId, '', ReportFormat::Pdf, OutStr);
            exit;
        end;
        case ReportId of
            Report::"PAT Own Trigger":
                Own.SaveAs('', ReportFormat::Pdf, OutStr);
            Report::"PAT Plain":
                Plain.SaveAs('', ReportFormat::Pdf, OutStr);
            Report::"PAT Both":
                Both.SaveAs('', ReportFormat::Pdf, OutStr);
        end;
    end;

    [TryFunction]
    local procedure TryNames()
    var
        Pdf: Codeunit "PDF Document";
        InStr: InStream;
        Names: List of [Text];
        Name: Text;
    begin
        Blob.CreateInStream(InStr);
        Names := Pdf.GetAttachmentNames(InStr);
        Out += '|count=' + Format(Names.Count()) + '|names=';
        foreach Name in Names do
            Out += '[' + Name + ']';
    end;

    [TryFunction]
    local procedure TryStream()
    var
        Pdf: Codeunit "PDF Document";
        Attachment: Codeunit "Temp Blob";
        InStr: InStream;
        Data: InStream;
        Found: Boolean;
        Content: Text;
    begin
        Blob.CreateInStream(InStr);
        Found := Pdf.GetDocumentAttachmentStream(InStr, Attachment);
        Out += '|found=' + Format(Found, 0, 9) + '|len=' + Format(Attachment.Length(), 0, 9);
        if Attachment.HasValue() then begin
            Attachment.CreateInStream(Data, TextEncoding::UTF8);
            Data.ReadText(Content);
            Out += '|content=' + Content;
        end;
    end;

    // Saves into an emptied Blob.
    procedure Observe(ReportId: Integer; UseVariable: Boolean): Text
    begin
        Clear(Blob);
        exit(ObserveOverEarlierContent(ReportId, UseVariable));
    end;

    procedure BlobLength(): Integer
    begin
        exit(Blob.Length());
    end;

    // Saves into the Blob as it is: it still holds what the save before wrote.
    procedure ObserveOverEarlierContent(ReportId: Integer; UseVariable: Boolean): Text
    begin
        Out := '';
        if not TrySave(ReportId, UseVariable) then
            exit('save=ERR{' + GetLastErrorText() + '}code=' + GetLastErrorCode() + '|hasvalue=' + Format(Blob.HasValue(), 0, 9));
        Out := 'save=ok';
        if not TryNames() then
            Out += '|names=ERR{' + GetLastErrorText() + '}';
        if not TryStream() then
            Out += '|stream=ERR{' + GetLastErrorText() + '}';
        exit(Out);
    end;

    local procedure Between(Line: Text; Before: Text; After: Text): Text
    var
        Rest: Text;
    begin
        if StrPos(Line, Before) = 0 then
            exit('<absent>');
        Rest := CopyStr(Line, StrPos(Line, Before) + StrLen(Before));
        if StrPos(Rest, After) = 0 then
            exit(Rest);
        exit(CopyStr(Rest, 1, StrPos(Rest, After) - 1));
    end;

    // The file specifications, embedded file types, XMP invoice and PDF/A entries and the catalog /AF array of the saved PDF.
    procedure PdfFacts(): Text
    var
        InStr: InStream;
        Line: Text;
        Specs: Text;
        Types: Text;
        Xmp: Text;
        AF: Text;
    begin
        Blob.CreateInStream(InStr, TextEncoding::Windows);
        while not InStr.EOS() do begin
            InStr.ReadText(Line);
            if StrPos(Line, '/Type/Filespec') > 0 then
                Specs += '[desc=' + Between(Line, '/Desc(', ')/Type') + ' rel=' + Between(Line, '/AFRelationship/', '>>') + ']';
            if StrPos(Line, '/Type/EmbeddedFile') > 0 then
                Types += '[' + Between(Line, '/Type/EmbeddedFile', '/Params') + ']';
            if StrPos(Line, 'fx:DocumentFileName>') > 0 then
                Xmp += '[file=' + Between(Line, 'fx:DocumentFileName>', '<') + ']';
            if StrPos(Line, 'fx:ConformanceLevel>') > 0 then
                Xmp += '[level=' + Between(Line, 'fx:ConformanceLevel>', '<') + ']';
            if StrPos(Line, 'pdfaid:part>') > 0 then
                Xmp += '[part=' + Between(Line, 'pdfaid:part>', '<') + ']';
            if StrPos(Line, 'pdfaid:conformance>') > 0 then
                Xmp += '[conformance=' + Between(Line, 'pdfaid:conformance>', '<') + ']';
            if StrPos(Line, '/Type/Catalog') > 0 then
                AF := Format(StrPos(Line, '/AF[') > 0, 0, 9);
        end;
        exit('specs=' + Specs + ' types=' + Types + ' xmp=' + Xmp + ' catalogAF=' + AF);
    end;
}
