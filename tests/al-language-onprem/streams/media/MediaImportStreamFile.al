// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/media/media-importstream-method
// Scope: in-scope (OnPrem app: File.Create and File.Open are Scope = OnPrem)
// Fixtures used: Probe Observer (69160), table "LT Media Source Row" (MediaImportStreamSources.al)
// BC versions: 27.5, 28.5, 29.0

// Area: the position of a File InStream after Media.ImportStream.
codeunit 98806 "LT Media Import File"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Src: File;

    local procedure Content(Kind: Text) T: Text
    begin
        case Kind of
            'PNG':
                begin
                    T += 'iVBORw0KGgoAAAANSUhEUgAAAAMAAAACCAIAAAASFvFNAAAAEElEQVR4nGP4z8AAQQxwFgBB0gX7h/C5SAAAAABJRU5ErkJggg==';
                end;
            'JPG':
                begin
                    T += '/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAgGBgcGBQgHBwcJCQgKDBQNDAsLDBkSEw8UHRofHh0aHBwgJC4nICIsIxwcKDcpLDAxNDQ0Hyc5PTgyPC4zNDL/2wBDAQkJCQwLDBgNDRgyIRwhMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIy';
                    T += 'MjIyMjIyMjL/wAARCAACAAMDASIAAhEBAxEB/8QAHwAAAQUBAQEBAQEAAAAAAAAAAAECAwQFBgcICQoL/8QAtRAAAgEDAwIEAwUFBAQAAAF9AQIDAAQRBRIhMUEGE1FhByJxFDKBkaEII0KxwRVS0fAkM2JyggkKFhcYGRolJicoKSo0NTY3ODk6Q0RFRkdISUpTVFVW';
                    T += 'V1hZWmNkZWZnaGlqc3R1dnd4eXqDhIWGh4iJipKTlJWWl5iZmqKjpKWmp6ipqrKztLW2t7i5usLDxMXGx8jJytLT1NXW19jZ2uHi4+Tl5ufo6erx8vP09fb3+Pn6/8QAHwEAAwEBAQEBAQEBAQAAAAAAAAECAwQFBgcICQoL/8QAtREAAgECBAQDBAcFBAQAAQJ3AAEC';
                    T += 'AxEEBSExBhJBUQdhcRMiMoEIFEKRobHBCSMzUvAVYnLRChYkNOEl8RcYGRomJygpKjU2Nzg5OkNERUZHSElKU1RVVldYWVpjZGVmZ2hpanN0dXZ3eHl6goOEhYaHiImKkpOUlZaXmJmaoqOkpaanqKmqsrO0tba3uLm6wsPExcbHyMnK0tPU1dbX2Nna4uPk5ebn6Onq';
                    T += '8vP09fb3+Pn6/9oADAMBAAIRAxEAPwDi6KKK+ZP3E//Z';
                end;
            'DOCX':
                begin
                    T += 'UEsDBBQAAAAAAAAAIVB5bjPXrQEAAK0BAAATAAAAW0NvbnRlbnRfVHlwZXNdLnhtbDw/eG1sIHZlcnNpb249IjEuMCIgZW5jb2Rpbmc9IlVURi04IiBzdGFuZGFsb25lPSJ5ZXMiPz48VHlwZXMgeG1sbnM9Imh0dHA6Ly9zY2hlbWFzLm9wZW54bWxmb3JtYXRzLm9y';
                    T += 'Zy9wYWNrYWdlLzIwMDYvY29udGVudC10eXBlcyI+PERlZmF1bHQgRXh0ZW5zaW9uPSJyZWxzIiBDb250ZW50VHlwZT0iYXBwbGljYXRpb24vdm5kLm9wZW54bWxmb3JtYXRzLXBhY2thZ2UucmVsYXRpb25zaGlwcyt4bWwiLz48RGVmYXVsdCBFeHRlbnNpb249Inht';
                    T += 'bCIgQ29udGVudFR5cGU9ImFwcGxpY2F0aW9uL3htbCIvPjxPdmVycmlkZSBQYXJ0TmFtZT0iL3dvcmQvZG9jdW1lbnQueG1sIiBDb250ZW50VHlwZT0iYXBwbGljYXRpb24vdm5kLm9wZW54bWxmb3JtYXRzLW9mZmljZWRvY3VtZW50LndvcmRwcm9jZXNzaW5nbWwu';
                    T += 'ZG9jdW1lbnQubWFpbit4bWwiLz48L1R5cGVzPlBLAwQUAAAAAAAAACFQm/036ikBAAApAQAACwAAAF9yZWxzLy5yZWxzPD94bWwgdmVyc2lvbj0iMS4wIiBlbmNvZGluZz0iVVRGLTgiIHN0YW5kYWxvbmU9InllcyI/PjxSZWxhdGlvbnNoaXBzIHhtbG5zPSJodHRw';
                    T += 'Oi8vc2NoZW1hcy5vcGVueG1sZm9ybWF0cy5vcmcvcGFja2FnZS8yMDA2L3JlbGF0aW9uc2hpcHMiPjxSZWxhdGlvbnNoaXAgSWQ9InJJZDEiIFR5cGU9Imh0dHA6Ly9zY2hlbWFzLm9wZW54bWxmb3JtYXRzLm9yZy9vZmZpY2VEb2N1bWVudC8yMDA2L3JlbGF0aW9u';
                    T += 'c2hpcHMvb2ZmaWNlRG9jdW1lbnQiIFRhcmdldD0id29yZC9kb2N1bWVudC54bWwiLz48L1JlbGF0aW9uc2hpcHM+UEsDBBQAAAAAAAAAIVB5eIgvgQIAAIECAAARAAAAd29yZC9kb2N1bWVudC54bWw8P3htbCB2ZXJzaW9uPSIxLjAiIGVuY29kaW5nPSJVVEYtOCIg';
                    T += 'c3RhbmRhbG9uZT0ieWVzIj8+PHc6ZG9jdW1lbnQgeG1sbnM6dz0iaHR0cDovL3NjaGVtYXMub3BlbnhtbGZvcm1hdHMub3JnL3dvcmRwcm9jZXNzaW5nbWwvMjAwNi9tYWluIj48dzpib2R5Pjx3OnA+PHc6cj48dzp0PnByb2JlIHRleHQgcHJvYmUgdGV4dCBwcm9i';
                    T += 'ZSB0ZXh0IHByb2JlIHRleHQgcHJvYmUgdGV4dCBwcm9iZSB0ZXh0IHByb2JlIHRleHQgcHJvYmUgdGV4dCBwcm9iZSB0ZXh0IHByb2JlIHRleHQgcHJvYmUgdGV4dCBwcm9iZSB0ZXh0IHByb2JlIHRleHQgcHJvYmUgdGV4dCBwcm9iZSB0ZXh0IHByb2JlIHRleHQg';
                    T += 'cHJvYmUgdGV4dCBwcm9iZSB0ZXh0IHByb2JlIHRleHQgcHJvYmUgdGV4dCBwcm9iZSB0ZXh0IHByb2JlIHRleHQgcHJvYmUgdGV4dCBwcm9iZSB0ZXh0IHByb2JlIHRleHQgcHJvYmUgdGV4dCBwcm9iZSB0ZXh0IHByb2JlIHRleHQgcHJvYmUgdGV4dCBwcm9iZSB0';
                    T += 'ZXh0IHByb2JlIHRleHQgcHJvYmUgdGV4dCBwcm9iZSB0ZXh0IHByb2JlIHRleHQgcHJvYmUgdGV4dCBwcm9iZSB0ZXh0IHByb2JlIHRleHQgcHJvYmUgdGV4dCBwcm9iZSB0ZXh0IHByb2JlIHRleHQgPC93OnQ+PC93OnI+PC93OnA+PC93OmJvZHk+PC93OmRvY3Vt';
                    T += 'ZW50PlBLAQIUAxQAAAAAAAAAIVB5bjPXrQEAAK0BAAATAAAAAAAAAAAAAACAAQAAAABbQ29udGVudF9UeXBlc10ueG1sUEsBAhQDFAAAAAAAAAAhUJv9N+opAQAAKQEAAAsAAAAAAAAAAAAAAIAB3gEAAF9yZWxzLy5yZWxzUEsBAhQDFAAAAAAAAAAhUHl4iC+BAgAA';
                    T += 'gQIAABEAAAAAAAAAAAAAAIABMAMAAHdvcmQvZG9jdW1lbnQueG1sUEsFBgAAAAADAAMAuQAAAOAFAAAAAA==';
                end;
        end;
    end;

    local procedure Make(Source: Text; Kind: Text; var InS: InStream)
    var
        Base64: Codeunit "Base64 Convert";
        OutS: OutStream;
        Name: Text;
    begin
        Clear(Src);
        Name := TemporaryPath() + 'bi-media-' + DelChr(Format(CreateGuid()), '=', '{}-') + '.bin';
        Src.Create(Name);
        Src.CreateOutStream(OutS);
        Base64.FromBase64(Content(Kind), OutS);
        Src.Close();
        Src.Open(Name);
        Src.CreateInStream(InS);
    end;

    // Half: read half of the stream byte by byte first. UseSet: import into a MediaSet, then import the same stream again.
    local procedure Cell(Source: Text; Content: Text; Half: Boolean; UseSet: Boolean; Expected: Text)
    var
        Observer: Codeunit "Probe Observer";
        Target, Exp : Codeunit "Temp Blob";
        Row: Record "LT Media Source Row" temporary;
        InS: InStream;
        OutS, ExpS : OutStream;
        Full, Pos0, Pos1, I : Integer;
        B: Byte;
        R: Text;
    begin
        Make(Source, Content, InS);
        Full := InS.Length();
        if Half then
            for I := 1 to Full div 2 do
                InS.Read(B);
        Row.Init();
        Row.Id := 1;
        Row.Insert();
        Pos0 := InS.Position();
        if UseSet then
            Row.Docs.ImportStream(InS, '')
        else
            Row.Doc.ImportStream(InS, '');
        Pos1 := InS.Position();
        R := StrSubstNo('len=%1|pos=%2>%3|eos=%4', Format(Full, 0, 9), Format(Pos0, 0, 9), Format(Pos1, 0, 9), InS.EOS());
        if UseSet then
            R += '|count=' + Format(Row.Docs.Count());
        if UseSet then begin
            Row.Docs.ImportStream(InS, '');
            R += StrSubstNo('|second: count=%1,pos=%2', Row.Docs.Count(), Format(InS.Position(), 0, 9));
        end else begin
            Exp.CreateOutStream(ExpS);
            Row.Doc.ExportStream(ExpS);
            // The stored length of a picture depends on the host (LTUSAppLogoMatrixImport.Codeunit.al), so only that it is stored is asserted.
            if Content <> 'DOCX' then
                R += '|stored=' + Format(Exp.Length() > 0)
            else
                if Half then
                    R += '|medialen=' + Format(Exp.Length(), 0, 9)
                else
                    R += '|media=' + Rel(Exp.Length(), Full);
            Target.CreateOutStream(OutS);
            CopyStream(OutS, InS);
            R += StrSubstNo('|copy=%1|pos=%2|eos=%3', Format(Target.Length(), 0, 9), Format(InS.Position(), 0, 9), InS.EOS());
        end;
        Observer.Observe('result', R);
        Observer.Expect('result', Expected);
        Observer.Verify();
    end;

    // Control: CopyStream twice without an import. Skip: bytes read first.
    local procedure CopyOnly(Source: Text; Content: Text; Skip: Integer; Expected: Text)
    var
        Observer: Codeunit "Probe Observer";
        Target: Codeunit "Temp Blob";
        InS: InStream;
        OutS: OutStream;
        R: Text;
        I: Integer;
        B: Byte;
    begin
        Make(Source, Content, InS);
        for I := 1 to Skip do
            InS.Read(B);
        R := StrSubstNo('len=%1|pos=%2', Format(InS.Length(), 0, 9), Format(InS.Position(), 0, 9));
        for I := 1 to 2 do begin
            Clear(Target);
            Target.CreateOutStream(OutS);
            CopyStream(OutS, InS);
            R += StrSubstNo('|copy=%1|pos=%2|eos=%3', Format(Target.Length(), 0, 9), Format(InS.Position(), 0, 9), InS.EOS());
        end;
        Observer.Observe('result', R);
        Observer.Expect('result', Expected);
        Observer.Verify();
    end;

    local procedure Rel(V: Integer; Full: Integer): Text
    begin
        if V = 0 then
            exit('zero');
        if V = Full then
            exit('full');
        exit('other');
    end;

    [Test]
    procedure FILE_PNG()
    begin
        Cell('FILE', 'PNG', false, false, 'len=73|pos=1>1|eos=No|stored=Yes|copy=73|pos=74|eos=Yes');
    end;

    [Test]
    procedure FILE_JPG()
    begin
        Cell('FILE', 'JPG', false, false, 'len=633|pos=1>1|eos=No|stored=Yes|copy=633|pos=634|eos=Yes');
    end;

    [Test]
    procedure FILE_DOCX()
    begin
        Cell('FILE', 'DOCX', false, false, 'len=1711|pos=1>1|eos=No|media=full|copy=1711|pos=1712|eos=Yes');
    end;

    [Test]
    procedure FILE_PNG_HALF()
    begin
        Cell('FILE', 'PNG', true, false, 'len=73|pos=37>37|eos=No|stored=Yes|copy=37|pos=74|eos=Yes');
    end;

    [Test]
    procedure FILE_PNG_SET()
    begin
        Cell('FILE', 'PNG', false, true, 'len=73|pos=1>1|eos=No|count=1|second: count=2,pos=1');
    end;

    [Test]
    procedure FILE_PNG_NO_IMPORT()
    begin
        CopyOnly('FILE', 'PNG', 0, 'len=73|pos=1|copy=73|pos=74|eos=Yes|copy=0|pos=74|eos=Yes');
    end;
}
