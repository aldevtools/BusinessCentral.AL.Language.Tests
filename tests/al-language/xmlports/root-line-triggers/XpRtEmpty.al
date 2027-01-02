// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-xmlport-object
// Scope: in-scope
// Fixtures used: Probe Observer, System Application codeunit "Temp Blob"; tables and seed from XpRtTables.al and page "XP RT Card" from XpRtSteps.al
//   of this folder; codeunits 50375, 50376, xmlports 51398-51399
// local object: what an export leaves behind when a trigger ends it (error text, error code, stream content) is what is under test.
// Probe: written against a local BC 28.5 service tier (standalone extension first, then this file). The corpus CI matrix checks BC 27.5, 28.5 and
//   29.0. Al-runner issue 6924, runner pull request 10570.
//   The root trigger (mode on the first head) or the line trigger (mode on line 10 or 20 of H01) takes one step: 1 Error(''), 2 Error of an empty
//   Text, 3 Error('boom'), 4 Page.Run without a handler, 5 Get of a missing record. "ok" is the result of the used call, "len" the bytes the stream holds after it, "doc" the
//   stream joined with |, "error" and "code" the last error. The _Unused cells call the export as a statement.
// BC versions: 27, 28, 29

codeunit 50376 "XP RT Fail Ctl"
{
    // local object: which step the trigger takes, and at which row.
    SingleInstance = true;

    var
        RootStep: Integer;
        LineStep: Integer;
        At: Integer;

    procedure Set(NewRoot: Integer; NewLine: Integer; NewAt: Integer)
    begin
        RootStep := NewRoot;
        LineStep := NewLine;
        At := NewAt;
    end;

    procedure RootMode(): Integer
    begin
        exit(RootStep);
    end;

    procedure LineAt(): Integer
    begin
        exit(At);
    end;

    procedure LineMode(): Integer
    begin
        exit(LineStep);
    end;
}

xmlport 51398 "XP RT Fail Utf8"
{
    // local object: root table element once and zero with a linked line element.
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;
    Encoding = UTF8;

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
                    Ctl: Codeunit "XP RT Fail Ctl";
                    Empty: Text;
                    Mark: Record "XP RT Mark";
                begin
                    Reference := Format(Line."Line No.") + '/' + Format(Line.Qty);
                    if Line."Line No." = Ctl.LineAt() then
                        case Ctl.LineMode() of
                        1:
                            Error('');
                        2:
                            Error(Empty);
                        3:
                            Error('boom');
                        4:
                            Page.Run(Page::"XP RT Card");
                        5:
                            Mark.Get(999);
                    end;
                end;
            }

            trigger OnAfterGetRecord()
            var
                Ctl: Codeunit "XP RT Fail Ctl";
                Empty: Text;
                Mark: Record "XP RT Mark";
            begin
                DocumentNumber := Document."No.";
                case Ctl.RootMode() of
                    1:
                        Error('');
                    2:
                        Error(Empty);
                    3:
                        Error('boom');
                    4:
                        Page.Run(Page::"XP RT Card");
                    5:
                        Mark.Get(999);
                end;
            end;
        }
    }
}

xmlport 51399 "XP RT Fail U16"
{
    // local object: root table element once and zero with a linked line element.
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
                    Ctl: Codeunit "XP RT Fail Ctl";
                    Empty: Text;
                    Mark: Record "XP RT Mark";
                begin
                    Reference := Format(Line."Line No.") + '/' + Format(Line.Qty);
                    if Line."Line No." = Ctl.LineAt() then
                        case Ctl.LineMode() of
                        1:
                            Error('');
                        2:
                            Error(Empty);
                        3:
                            Error('boom');
                        4:
                            Page.Run(Page::"XP RT Card");
                        5:
                            Mark.Get(999);
                    end;
                end;
            }

            trigger OnAfterGetRecord()
            var
                Ctl: Codeunit "XP RT Fail Ctl";
                Empty: Text;
                Mark: Record "XP RT Mark";
            begin
                DocumentNumber := Document."No.";
                case Ctl.RootMode() of
                    1:
                        Error('');
                    2:
                        Error(Empty);
                    3:
                        Error('boom');
                    4:
                        Page.Run(Page::"XP RT Card");
                    5:
                        Mark.Get(999);
                end;
            end;
        }
    }
}

codeunit 50375 "XP RT Fail"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";
        Seed: Codeunit "XP RT Seed";
        Ctl: Codeunit "XP RT Fail Ctl";

    [Test]
    procedure Utf8_Root_Empty()
    var
        Head: Record "XP RT Head";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        OutS: OutStream;
        Part: Text;
        Joined: Text;
        Ok: Boolean;
    begin
        Seed.Seed();
        Head.SetRange("No.", 'H01');
        Commit();
        Ctl.Set(1, 0, 0);
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        Ok := Xmlport.Export(Xmlport::"XP RT Fail Utf8", OutS, Head);
        Observer.Observe('ok', Format(Ok, 0, 9));
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        Observer.Observe('len', Format(TempBlob.Length(), 0, 9));
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        while not InS.EOS() do begin
            InS.ReadText(Part);
            if Joined <> '' then
                Joined += '|';
            Joined += Part;
        end;
        Observer.Observe('doc', Joined);
        Ctl.Set(0, 0, 0);
        Observer.Expect('ok', 'false');
        Observer.Expect('error', 'Could not process node Document. The following error occurred: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLDialogException'' was thrown.');
        Observer.Expect('code', 'XmlPortNodeProcess:Dialog');
        Observer.Expect('len', '54');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>');
        Observer.Verify();
    end;

    [Test]
    procedure Utf8_Root_Empty_Unused()
    var
        Head: Record "XP RT Head";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Seed.Seed();
        Head.SetRange("No.", 'H01');
        Commit();
        Ctl.Set(1, 0, 0);
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        asserterror Xmlport.Export(Xmlport::"XP RT Fail Utf8", OutS, Head);
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        Ctl.Set(0, 0, 0);
        Observer.Expect('error', 'Could not process node Document. The following error occurred: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLDialogException'' was thrown.');
        Observer.Expect('code', 'XmlPortNodeProcess:Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure Utf8_Root_EmptyVar()
    var
        Head: Record "XP RT Head";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        OutS: OutStream;
        Part: Text;
        Joined: Text;
        Ok: Boolean;
    begin
        Seed.Seed();
        Head.SetRange("No.", 'H01');
        Commit();
        Ctl.Set(2, 0, 0);
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        Ok := Xmlport.Export(Xmlport::"XP RT Fail Utf8", OutS, Head);
        Observer.Observe('ok', Format(Ok, 0, 9));
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        Observer.Observe('len', Format(TempBlob.Length(), 0, 9));
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        while not InS.EOS() do begin
            InS.ReadText(Part);
            if Joined <> '' then
                Joined += '|';
            Joined += Part;
        end;
        Observer.Observe('doc', Joined);
        Ctl.Set(0, 0, 0);
        Observer.Expect('ok', 'false');
        Observer.Expect('error', 'Could not process node Document. The following error occurred: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLDialogException'' was thrown.');
        Observer.Expect('code', 'XmlPortNodeProcess:Dialog');
        Observer.Expect('len', '54');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>');
        Observer.Verify();
    end;

    [Test]
    procedure Utf8_Root_EmptyVar_Unused()
    var
        Head: Record "XP RT Head";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Seed.Seed();
        Head.SetRange("No.", 'H01');
        Commit();
        Ctl.Set(2, 0, 0);
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        asserterror Xmlport.Export(Xmlport::"XP RT Fail Utf8", OutS, Head);
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        Ctl.Set(0, 0, 0);
        Observer.Expect('error', 'Could not process node Document. The following error occurred: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLDialogException'' was thrown.');
        Observer.Expect('code', 'XmlPortNodeProcess:Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure Utf8_Root_Text()
    var
        Head: Record "XP RT Head";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        OutS: OutStream;
        Part: Text;
        Joined: Text;
        Ok: Boolean;
    begin
        Seed.Seed();
        Head.SetRange("No.", 'H01');
        Commit();
        Ctl.Set(3, 0, 0);
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        Ok := Xmlport.Export(Xmlport::"XP RT Fail Utf8", OutS, Head);
        Observer.Observe('ok', Format(Ok, 0, 9));
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        Observer.Observe('len', Format(TempBlob.Length(), 0, 9));
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        while not InS.EOS() do begin
            InS.ReadText(Part);
            if Joined <> '' then
                Joined += '|';
            Joined += Part;
        end;
        Observer.Observe('doc', Joined);
        Ctl.Set(0, 0, 0);
        Observer.Expect('ok', 'false');
        Observer.Expect('error', 'Could not process node Document. The following error occurred: boom');
        Observer.Expect('code', 'XmlPortNodeProcess:Dialog');
        Observer.Expect('len', '54');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>');
        Observer.Verify();
    end;

    [Test]
    procedure Utf8_Root_Text_Unused()
    var
        Head: Record "XP RT Head";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Seed.Seed();
        Head.SetRange("No.", 'H01');
        Commit();
        Ctl.Set(3, 0, 0);
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        asserterror Xmlport.Export(Xmlport::"XP RT Fail Utf8", OutS, Head);
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        Ctl.Set(0, 0, 0);
        Observer.Expect('error', 'Could not process node Document. The following error occurred: boom');
        Observer.Expect('code', 'XmlPortNodeProcess:Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure Utf8_Root_Page()
    var
        Head: Record "XP RT Head";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        OutS: OutStream;
        Part: Text;
        Joined: Text;
        Ok: Boolean;
    begin
        Seed.Seed();
        Head.SetRange("No.", 'H01');
        Commit();
        Ctl.Set(4, 0, 0);
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        Ok := Xmlport.Export(Xmlport::"XP RT Fail Utf8", OutS, Head);
        Observer.Observe('ok', Format(Ok, 0, 9));
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        Observer.Observe('len', Format(TempBlob.Length(), 0, 9));
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        while not InS.EOS() do begin
            InS.ReadText(Part);
            if Joined <> '' then
                Joined += '|';
            Joined += Part;
        end;
        Observer.Observe('doc', Joined);
        Ctl.Set(0, 0, 0);
        Observer.Expect('ok', 'false');
        Observer.Expect('error', 'Could not process node Document. The following error occurred: Unhandled UI: Page 50371');
        Observer.Expect('code', 'XmlPortNodeProcess:MissingUIHandler');
        Observer.Expect('len', '54');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>');
        Observer.Verify();
    end;

    [Test]
    procedure Utf8_Root_Page_Unused()
    var
        Head: Record "XP RT Head";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Seed.Seed();
        Head.SetRange("No.", 'H01');
        Commit();
        Ctl.Set(4, 0, 0);
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        asserterror Xmlport.Export(Xmlport::"XP RT Fail Utf8", OutS, Head);
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        Ctl.Set(0, 0, 0);
        Observer.Expect('error', 'Could not process node Document. The following error occurred: Unhandled UI: Page 50371');
        Observer.Expect('code', 'XmlPortNodeProcess:MissingUIHandler');
        Observer.Verify();
    end;

    [Test]
    procedure Utf8_Root_Get()
    var
        Head: Record "XP RT Head";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        OutS: OutStream;
        Part: Text;
        Joined: Text;
        Ok: Boolean;
    begin
        Seed.Seed();
        Head.SetRange("No.", 'H01');
        Commit();
        Ctl.Set(5, 0, 0);
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        Ok := Xmlport.Export(Xmlport::"XP RT Fail Utf8", OutS, Head);
        Observer.Observe('ok', Format(Ok, 0, 9));
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        Observer.Observe('len', Format(TempBlob.Length(), 0, 9));
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        while not InS.EOS() do begin
            InS.ReadText(Part);
            if Joined <> '' then
                Joined += '|';
            Joined += Part;
        end;
        Observer.Observe('doc', Joined);
        Ctl.Set(0, 0, 0);
        Observer.Expect('ok', 'false');
        Observer.Expect('error', 'The XP RT Mark does not exist. Identification fields and values: Entry=''999''');
        Observer.Expect('code', 'DB:RecordNotFound');
        Observer.Expect('len', '54');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>');
        Observer.Verify();
    end;

    [Test]
    procedure Utf8_Root_Get_Unused()
    var
        Head: Record "XP RT Head";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Seed.Seed();
        Head.SetRange("No.", 'H01');
        Commit();
        Ctl.Set(5, 0, 0);
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        asserterror Xmlport.Export(Xmlport::"XP RT Fail Utf8", OutS, Head);
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        Ctl.Set(0, 0, 0);
        Observer.Expect('error', 'The XP RT Mark does not exist. Identification fields and values: Entry=''999''');
        Observer.Expect('code', 'DB:RecordNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Utf8_First_Empty()
    var
        Head: Record "XP RT Head";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        OutS: OutStream;
        Part: Text;
        Joined: Text;
        Ok: Boolean;
    begin
        Seed.Seed();
        Head.SetRange("No.", 'H01');
        Commit();
        Ctl.Set(0, 1, 10);
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        Ok := Xmlport.Export(Xmlport::"XP RT Fail Utf8", OutS, Head);
        Observer.Observe('ok', Format(Ok, 0, 9));
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        Observer.Observe('len', Format(TempBlob.Length(), 0, 9));
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        while not InS.EOS() do begin
            InS.ReadText(Part);
            if Joined <> '' then
                Joined += '|';
            Joined += Part;
        end;
        Observer.Observe('doc', Joined);
        Ctl.Set(0, 0, 0);
        Observer.Expect('ok', 'false');
        Observer.Expect('error', 'Could not process node Line. The following error occurred: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLDialogException'' was thrown.');
        Observer.Expect('code', 'XmlPortNodeProcess:Dialog');
        Observer.Expect('len', '135');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Utf8_First_EmptyVar()
    var
        Head: Record "XP RT Head";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        OutS: OutStream;
        Part: Text;
        Joined: Text;
        Ok: Boolean;
    begin
        Seed.Seed();
        Head.SetRange("No.", 'H01');
        Commit();
        Ctl.Set(0, 2, 10);
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        Ok := Xmlport.Export(Xmlport::"XP RT Fail Utf8", OutS, Head);
        Observer.Observe('ok', Format(Ok, 0, 9));
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        Observer.Observe('len', Format(TempBlob.Length(), 0, 9));
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        while not InS.EOS() do begin
            InS.ReadText(Part);
            if Joined <> '' then
                Joined += '|';
            Joined += Part;
        end;
        Observer.Observe('doc', Joined);
        Ctl.Set(0, 0, 0);
        Observer.Expect('ok', 'false');
        Observer.Expect('error', 'Could not process node Line. The following error occurred: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLDialogException'' was thrown.');
        Observer.Expect('code', 'XmlPortNodeProcess:Dialog');
        Observer.Expect('len', '135');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Utf8_First_Text()
    var
        Head: Record "XP RT Head";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        OutS: OutStream;
        Part: Text;
        Joined: Text;
        Ok: Boolean;
    begin
        Seed.Seed();
        Head.SetRange("No.", 'H01');
        Commit();
        Ctl.Set(0, 3, 10);
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        Ok := Xmlport.Export(Xmlport::"XP RT Fail Utf8", OutS, Head);
        Observer.Observe('ok', Format(Ok, 0, 9));
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        Observer.Observe('len', Format(TempBlob.Length(), 0, 9));
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        while not InS.EOS() do begin
            InS.ReadText(Part);
            if Joined <> '' then
                Joined += '|';
            Joined += Part;
        end;
        Observer.Observe('doc', Joined);
        Ctl.Set(0, 0, 0);
        Observer.Expect('ok', 'false');
        Observer.Expect('error', 'Could not process node Line. The following error occurred: boom');
        Observer.Expect('code', 'XmlPortNodeProcess:Dialog');
        Observer.Expect('len', '135');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Utf8_First_Page()
    var
        Head: Record "XP RT Head";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        OutS: OutStream;
        Part: Text;
        Joined: Text;
        Ok: Boolean;
    begin
        Seed.Seed();
        Head.SetRange("No.", 'H01');
        Commit();
        Ctl.Set(0, 4, 10);
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        Ok := Xmlport.Export(Xmlport::"XP RT Fail Utf8", OutS, Head);
        Observer.Observe('ok', Format(Ok, 0, 9));
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        Observer.Observe('len', Format(TempBlob.Length(), 0, 9));
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        while not InS.EOS() do begin
            InS.ReadText(Part);
            if Joined <> '' then
                Joined += '|';
            Joined += Part;
        end;
        Observer.Observe('doc', Joined);
        Ctl.Set(0, 0, 0);
        Observer.Expect('ok', 'false');
        Observer.Expect('error', 'Could not process node Line. The following error occurred: Unhandled UI: Page 50371');
        Observer.Expect('code', 'XmlPortNodeProcess:MissingUIHandler');
        Observer.Expect('len', '135');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Utf8_First_Get()
    var
        Head: Record "XP RT Head";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        OutS: OutStream;
        Part: Text;
        Joined: Text;
        Ok: Boolean;
    begin
        Seed.Seed();
        Head.SetRange("No.", 'H01');
        Commit();
        Ctl.Set(0, 5, 10);
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        Ok := Xmlport.Export(Xmlport::"XP RT Fail Utf8", OutS, Head);
        Observer.Observe('ok', Format(Ok, 0, 9));
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        Observer.Observe('len', Format(TempBlob.Length(), 0, 9));
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        while not InS.EOS() do begin
            InS.ReadText(Part);
            if Joined <> '' then
                Joined += '|';
            Joined += Part;
        end;
        Observer.Observe('doc', Joined);
        Ctl.Set(0, 0, 0);
        Observer.Expect('ok', 'false');
        Observer.Expect('error', 'The XP RT Mark does not exist. Identification fields and values: Entry=''999''');
        Observer.Expect('code', 'DB:RecordNotFound');
        Observer.Expect('len', '135');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Utf8_Second_Empty()
    var
        Head: Record "XP RT Head";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        OutS: OutStream;
        Part: Text;
        Joined: Text;
        Ok: Boolean;
    begin
        Seed.Seed();
        Head.SetRange("No.", 'H01');
        Commit();
        Ctl.Set(0, 1, 20);
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        Ok := Xmlport.Export(Xmlport::"XP RT Fail Utf8", OutS, Head);
        Observer.Observe('ok', Format(Ok, 0, 9));
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        Observer.Observe('len', Format(TempBlob.Length(), 0, 9));
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        while not InS.EOS() do begin
            InS.ReadText(Part);
            if Joined <> '' then
                Joined += '|';
            Joined += Part;
        end;
        Observer.Observe('doc', Joined);
        Ctl.Set(0, 0, 0);
        Observer.Expect('ok', 'false');
        Observer.Expect('error', 'Could not process node Line. The following error occurred: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLDialogException'' was thrown.');
        Observer.Expect('code', 'XmlPortNodeProcess:Dialog');
        Observer.Expect('len', '205');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Utf8_Second_Empty_Unused()
    var
        Head: Record "XP RT Head";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Seed.Seed();
        Head.SetRange("No.", 'H01');
        Commit();
        Ctl.Set(0, 1, 20);
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        asserterror Xmlport.Export(Xmlport::"XP RT Fail Utf8", OutS, Head);
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        Ctl.Set(0, 0, 0);
        Observer.Expect('error', 'Could not process node Line. The following error occurred: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLDialogException'' was thrown.');
        Observer.Expect('code', 'XmlPortNodeProcess:Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure Utf8_Second_Text()
    var
        Head: Record "XP RT Head";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        OutS: OutStream;
        Part: Text;
        Joined: Text;
        Ok: Boolean;
    begin
        Seed.Seed();
        Head.SetRange("No.", 'H01');
        Commit();
        Ctl.Set(0, 3, 20);
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        Ok := Xmlport.Export(Xmlport::"XP RT Fail Utf8", OutS, Head);
        Observer.Observe('ok', Format(Ok, 0, 9));
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        Observer.Observe('len', Format(TempBlob.Length(), 0, 9));
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        while not InS.EOS() do begin
            InS.ReadText(Part);
            if Joined <> '' then
                Joined += '|';
            Joined += Part;
        end;
        Observer.Observe('doc', Joined);
        Ctl.Set(0, 0, 0);
        Observer.Expect('ok', 'false');
        Observer.Expect('error', 'Could not process node Line. The following error occurred: boom');
        Observer.Expect('code', 'XmlPortNodeProcess:Dialog');
        Observer.Expect('len', '205');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Utf8_Second_Text_Unused()
    var
        Head: Record "XP RT Head";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Seed.Seed();
        Head.SetRange("No.", 'H01');
        Commit();
        Ctl.Set(0, 3, 20);
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        asserterror Xmlport.Export(Xmlport::"XP RT Fail Utf8", OutS, Head);
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        Ctl.Set(0, 0, 0);
        Observer.Expect('error', 'Could not process node Line. The following error occurred: boom');
        Observer.Expect('code', 'XmlPortNodeProcess:Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure Utf8_Second_Page()
    var
        Head: Record "XP RT Head";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        OutS: OutStream;
        Part: Text;
        Joined: Text;
        Ok: Boolean;
    begin
        Seed.Seed();
        Head.SetRange("No.", 'H01');
        Commit();
        Ctl.Set(0, 4, 20);
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        Ok := Xmlport.Export(Xmlport::"XP RT Fail Utf8", OutS, Head);
        Observer.Observe('ok', Format(Ok, 0, 9));
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        Observer.Observe('len', Format(TempBlob.Length(), 0, 9));
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        while not InS.EOS() do begin
            InS.ReadText(Part);
            if Joined <> '' then
                Joined += '|';
            Joined += Part;
        end;
        Observer.Observe('doc', Joined);
        Ctl.Set(0, 0, 0);
        Observer.Expect('ok', 'false');
        Observer.Expect('error', 'Could not process node Line. The following error occurred: Unhandled UI: Page 50371');
        Observer.Expect('code', 'XmlPortNodeProcess:MissingUIHandler');
        Observer.Expect('len', '205');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Utf8_Second_Page_Unused()
    var
        Head: Record "XP RT Head";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Seed.Seed();
        Head.SetRange("No.", 'H01');
        Commit();
        Ctl.Set(0, 4, 20);
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        asserterror Xmlport.Export(Xmlport::"XP RT Fail Utf8", OutS, Head);
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        Ctl.Set(0, 0, 0);
        Observer.Expect('error', 'Could not process node Line. The following error occurred: Unhandled UI: Page 50371');
        Observer.Expect('code', 'XmlPortNodeProcess:MissingUIHandler');
        Observer.Verify();
    end;

    [Test]
    procedure Utf8_Second_Get()
    var
        Head: Record "XP RT Head";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        OutS: OutStream;
        Part: Text;
        Joined: Text;
        Ok: Boolean;
    begin
        Seed.Seed();
        Head.SetRange("No.", 'H01');
        Commit();
        Ctl.Set(0, 5, 20);
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        Ok := Xmlport.Export(Xmlport::"XP RT Fail Utf8", OutS, Head);
        Observer.Observe('ok', Format(Ok, 0, 9));
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        Observer.Observe('len', Format(TempBlob.Length(), 0, 9));
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        while not InS.EOS() do begin
            InS.ReadText(Part);
            if Joined <> '' then
                Joined += '|';
            Joined += Part;
        end;
        Observer.Observe('doc', Joined);
        Ctl.Set(0, 0, 0);
        Observer.Expect('ok', 'false');
        Observer.Expect('error', 'The XP RT Mark does not exist. Identification fields and values: Entry=''999''');
        Observer.Expect('code', 'DB:RecordNotFound');
        Observer.Expect('len', '205');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Utf8_Second_Get_Unused()
    var
        Head: Record "XP RT Head";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Seed.Seed();
        Head.SetRange("No.", 'H01');
        Commit();
        Ctl.Set(0, 5, 20);
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        asserterror Xmlport.Export(Xmlport::"XP RT Fail Utf8", OutS, Head);
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        Ctl.Set(0, 0, 0);
        Observer.Expect('error', 'The XP RT Mark does not exist. Identification fields and values: Entry=''999''');
        Observer.Expect('code', 'DB:RecordNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Utf16_Root_Empty()
    var
        Head: Record "XP RT Head";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        OutS: OutStream;
        Part: Text;
        Joined: Text;
        Ok: Boolean;
    begin
        Seed.Seed();
        Head.SetRange("No.", 'H01');
        Commit();
        Ctl.Set(1, 0, 0);
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        Ok := Xmlport.Export(Xmlport::"XP RT Fail U16", OutS, Head);
        Observer.Observe('ok', Format(Ok, 0, 9));
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        Observer.Observe('len', Format(TempBlob.Length(), 0, 9));
        TempBlob.CreateInStream(InS, TextEncoding::UTF16);
        while not InS.EOS() do begin
            InS.ReadText(Part);
            if Joined <> '' then
                Joined += '|';
            Joined += Part;
        end;
        Observer.Observe('doc', Joined);
        Ctl.Set(0, 0, 0);
        Observer.Expect('ok', 'false');
        Observer.Expect('error', 'Could not process node Document. The following error occurred: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLDialogException'' was thrown.');
        Observer.Expect('code', 'XmlPortNodeProcess:Dialog');
        Observer.Expect('len', '112');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>');
        Observer.Verify();
    end;

    [Test]
    procedure Utf16_Root_Empty_Unused()
    var
        Head: Record "XP RT Head";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Seed.Seed();
        Head.SetRange("No.", 'H01');
        Commit();
        Ctl.Set(1, 0, 0);
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        asserterror Xmlport.Export(Xmlport::"XP RT Fail U16", OutS, Head);
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        Ctl.Set(0, 0, 0);
        Observer.Expect('error', 'Could not process node Document. The following error occurred: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLDialogException'' was thrown.');
        Observer.Expect('code', 'XmlPortNodeProcess:Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure Utf16_Root_EmptyVar()
    var
        Head: Record "XP RT Head";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        OutS: OutStream;
        Part: Text;
        Joined: Text;
        Ok: Boolean;
    begin
        Seed.Seed();
        Head.SetRange("No.", 'H01');
        Commit();
        Ctl.Set(2, 0, 0);
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        Ok := Xmlport.Export(Xmlport::"XP RT Fail U16", OutS, Head);
        Observer.Observe('ok', Format(Ok, 0, 9));
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        Observer.Observe('len', Format(TempBlob.Length(), 0, 9));
        TempBlob.CreateInStream(InS, TextEncoding::UTF16);
        while not InS.EOS() do begin
            InS.ReadText(Part);
            if Joined <> '' then
                Joined += '|';
            Joined += Part;
        end;
        Observer.Observe('doc', Joined);
        Ctl.Set(0, 0, 0);
        Observer.Expect('ok', 'false');
        Observer.Expect('error', 'Could not process node Document. The following error occurred: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLDialogException'' was thrown.');
        Observer.Expect('code', 'XmlPortNodeProcess:Dialog');
        Observer.Expect('len', '112');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>');
        Observer.Verify();
    end;

    [Test]
    procedure Utf16_Root_EmptyVar_Unused()
    var
        Head: Record "XP RT Head";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Seed.Seed();
        Head.SetRange("No.", 'H01');
        Commit();
        Ctl.Set(2, 0, 0);
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        asserterror Xmlport.Export(Xmlport::"XP RT Fail U16", OutS, Head);
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        Ctl.Set(0, 0, 0);
        Observer.Expect('error', 'Could not process node Document. The following error occurred: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLDialogException'' was thrown.');
        Observer.Expect('code', 'XmlPortNodeProcess:Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure Utf16_Root_Text()
    var
        Head: Record "XP RT Head";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        OutS: OutStream;
        Part: Text;
        Joined: Text;
        Ok: Boolean;
    begin
        Seed.Seed();
        Head.SetRange("No.", 'H01');
        Commit();
        Ctl.Set(3, 0, 0);
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        Ok := Xmlport.Export(Xmlport::"XP RT Fail U16", OutS, Head);
        Observer.Observe('ok', Format(Ok, 0, 9));
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        Observer.Observe('len', Format(TempBlob.Length(), 0, 9));
        TempBlob.CreateInStream(InS, TextEncoding::UTF16);
        while not InS.EOS() do begin
            InS.ReadText(Part);
            if Joined <> '' then
                Joined += '|';
            Joined += Part;
        end;
        Observer.Observe('doc', Joined);
        Ctl.Set(0, 0, 0);
        Observer.Expect('ok', 'false');
        Observer.Expect('error', 'Could not process node Document. The following error occurred: boom');
        Observer.Expect('code', 'XmlPortNodeProcess:Dialog');
        Observer.Expect('len', '112');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>');
        Observer.Verify();
    end;

    [Test]
    procedure Utf16_Root_Text_Unused()
    var
        Head: Record "XP RT Head";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Seed.Seed();
        Head.SetRange("No.", 'H01');
        Commit();
        Ctl.Set(3, 0, 0);
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        asserterror Xmlport.Export(Xmlport::"XP RT Fail U16", OutS, Head);
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        Ctl.Set(0, 0, 0);
        Observer.Expect('error', 'Could not process node Document. The following error occurred: boom');
        Observer.Expect('code', 'XmlPortNodeProcess:Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure Utf16_Root_Page()
    var
        Head: Record "XP RT Head";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        OutS: OutStream;
        Part: Text;
        Joined: Text;
        Ok: Boolean;
    begin
        Seed.Seed();
        Head.SetRange("No.", 'H01');
        Commit();
        Ctl.Set(4, 0, 0);
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        Ok := Xmlport.Export(Xmlport::"XP RT Fail U16", OutS, Head);
        Observer.Observe('ok', Format(Ok, 0, 9));
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        Observer.Observe('len', Format(TempBlob.Length(), 0, 9));
        TempBlob.CreateInStream(InS, TextEncoding::UTF16);
        while not InS.EOS() do begin
            InS.ReadText(Part);
            if Joined <> '' then
                Joined += '|';
            Joined += Part;
        end;
        Observer.Observe('doc', Joined);
        Ctl.Set(0, 0, 0);
        Observer.Expect('ok', 'false');
        Observer.Expect('error', 'Could not process node Document. The following error occurred: Unhandled UI: Page 50371');
        Observer.Expect('code', 'XmlPortNodeProcess:MissingUIHandler');
        Observer.Expect('len', '112');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>');
        Observer.Verify();
    end;

    [Test]
    procedure Utf16_Root_Page_Unused()
    var
        Head: Record "XP RT Head";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Seed.Seed();
        Head.SetRange("No.", 'H01');
        Commit();
        Ctl.Set(4, 0, 0);
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        asserterror Xmlport.Export(Xmlport::"XP RT Fail U16", OutS, Head);
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        Ctl.Set(0, 0, 0);
        Observer.Expect('error', 'Could not process node Document. The following error occurred: Unhandled UI: Page 50371');
        Observer.Expect('code', 'XmlPortNodeProcess:MissingUIHandler');
        Observer.Verify();
    end;

    [Test]
    procedure Utf16_Root_Get()
    var
        Head: Record "XP RT Head";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        OutS: OutStream;
        Part: Text;
        Joined: Text;
        Ok: Boolean;
    begin
        Seed.Seed();
        Head.SetRange("No.", 'H01');
        Commit();
        Ctl.Set(5, 0, 0);
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        Ok := Xmlport.Export(Xmlport::"XP RT Fail U16", OutS, Head);
        Observer.Observe('ok', Format(Ok, 0, 9));
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        Observer.Observe('len', Format(TempBlob.Length(), 0, 9));
        TempBlob.CreateInStream(InS, TextEncoding::UTF16);
        while not InS.EOS() do begin
            InS.ReadText(Part);
            if Joined <> '' then
                Joined += '|';
            Joined += Part;
        end;
        Observer.Observe('doc', Joined);
        Ctl.Set(0, 0, 0);
        Observer.Expect('ok', 'false');
        Observer.Expect('error', 'The XP RT Mark does not exist. Identification fields and values: Entry=''999''');
        Observer.Expect('code', 'DB:RecordNotFound');
        Observer.Expect('len', '112');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>');
        Observer.Verify();
    end;

    [Test]
    procedure Utf16_Root_Get_Unused()
    var
        Head: Record "XP RT Head";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Seed.Seed();
        Head.SetRange("No.", 'H01');
        Commit();
        Ctl.Set(5, 0, 0);
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        asserterror Xmlport.Export(Xmlport::"XP RT Fail U16", OutS, Head);
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        Ctl.Set(0, 0, 0);
        Observer.Expect('error', 'The XP RT Mark does not exist. Identification fields and values: Entry=''999''');
        Observer.Expect('code', 'DB:RecordNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Utf16_First_Empty()
    var
        Head: Record "XP RT Head";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        OutS: OutStream;
        Part: Text;
        Joined: Text;
        Ok: Boolean;
    begin
        Seed.Seed();
        Head.SetRange("No.", 'H01');
        Commit();
        Ctl.Set(0, 1, 10);
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        Ok := Xmlport.Export(Xmlport::"XP RT Fail U16", OutS, Head);
        Observer.Observe('ok', Format(Ok, 0, 9));
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        Observer.Observe('len', Format(TempBlob.Length(), 0, 9));
        TempBlob.CreateInStream(InS, TextEncoding::UTF16);
        while not InS.EOS() do begin
            InS.ReadText(Part);
            if Joined <> '' then
                Joined += '|';
            Joined += Part;
        end;
        Observer.Observe('doc', Joined);
        Ctl.Set(0, 0, 0);
        Observer.Expect('ok', 'false');
        Observer.Expect('error', 'Could not process node Line. The following error occurred: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLDialogException'' was thrown.');
        Observer.Expect('code', 'XmlPortNodeProcess:Dialog');
        Observer.Expect('len', '274');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Utf16_First_EmptyVar()
    var
        Head: Record "XP RT Head";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        OutS: OutStream;
        Part: Text;
        Joined: Text;
        Ok: Boolean;
    begin
        Seed.Seed();
        Head.SetRange("No.", 'H01');
        Commit();
        Ctl.Set(0, 2, 10);
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        Ok := Xmlport.Export(Xmlport::"XP RT Fail U16", OutS, Head);
        Observer.Observe('ok', Format(Ok, 0, 9));
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        Observer.Observe('len', Format(TempBlob.Length(), 0, 9));
        TempBlob.CreateInStream(InS, TextEncoding::UTF16);
        while not InS.EOS() do begin
            InS.ReadText(Part);
            if Joined <> '' then
                Joined += '|';
            Joined += Part;
        end;
        Observer.Observe('doc', Joined);
        Ctl.Set(0, 0, 0);
        Observer.Expect('ok', 'false');
        Observer.Expect('error', 'Could not process node Line. The following error occurred: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLDialogException'' was thrown.');
        Observer.Expect('code', 'XmlPortNodeProcess:Dialog');
        Observer.Expect('len', '274');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Utf16_First_Text()
    var
        Head: Record "XP RT Head";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        OutS: OutStream;
        Part: Text;
        Joined: Text;
        Ok: Boolean;
    begin
        Seed.Seed();
        Head.SetRange("No.", 'H01');
        Commit();
        Ctl.Set(0, 3, 10);
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        Ok := Xmlport.Export(Xmlport::"XP RT Fail U16", OutS, Head);
        Observer.Observe('ok', Format(Ok, 0, 9));
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        Observer.Observe('len', Format(TempBlob.Length(), 0, 9));
        TempBlob.CreateInStream(InS, TextEncoding::UTF16);
        while not InS.EOS() do begin
            InS.ReadText(Part);
            if Joined <> '' then
                Joined += '|';
            Joined += Part;
        end;
        Observer.Observe('doc', Joined);
        Ctl.Set(0, 0, 0);
        Observer.Expect('ok', 'false');
        Observer.Expect('error', 'Could not process node Line. The following error occurred: boom');
        Observer.Expect('code', 'XmlPortNodeProcess:Dialog');
        Observer.Expect('len', '274');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Utf16_First_Page()
    var
        Head: Record "XP RT Head";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        OutS: OutStream;
        Part: Text;
        Joined: Text;
        Ok: Boolean;
    begin
        Seed.Seed();
        Head.SetRange("No.", 'H01');
        Commit();
        Ctl.Set(0, 4, 10);
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        Ok := Xmlport.Export(Xmlport::"XP RT Fail U16", OutS, Head);
        Observer.Observe('ok', Format(Ok, 0, 9));
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        Observer.Observe('len', Format(TempBlob.Length(), 0, 9));
        TempBlob.CreateInStream(InS, TextEncoding::UTF16);
        while not InS.EOS() do begin
            InS.ReadText(Part);
            if Joined <> '' then
                Joined += '|';
            Joined += Part;
        end;
        Observer.Observe('doc', Joined);
        Ctl.Set(0, 0, 0);
        Observer.Expect('ok', 'false');
        Observer.Expect('error', 'Could not process node Line. The following error occurred: Unhandled UI: Page 50371');
        Observer.Expect('code', 'XmlPortNodeProcess:MissingUIHandler');
        Observer.Expect('len', '274');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Utf16_First_Get()
    var
        Head: Record "XP RT Head";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        OutS: OutStream;
        Part: Text;
        Joined: Text;
        Ok: Boolean;
    begin
        Seed.Seed();
        Head.SetRange("No.", 'H01');
        Commit();
        Ctl.Set(0, 5, 10);
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        Ok := Xmlport.Export(Xmlport::"XP RT Fail U16", OutS, Head);
        Observer.Observe('ok', Format(Ok, 0, 9));
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        Observer.Observe('len', Format(TempBlob.Length(), 0, 9));
        TempBlob.CreateInStream(InS, TextEncoding::UTF16);
        while not InS.EOS() do begin
            InS.ReadText(Part);
            if Joined <> '' then
                Joined += '|';
            Joined += Part;
        end;
        Observer.Observe('doc', Joined);
        Ctl.Set(0, 0, 0);
        Observer.Expect('ok', 'false');
        Observer.Expect('error', 'The XP RT Mark does not exist. Identification fields and values: Entry=''999''');
        Observer.Expect('code', 'DB:RecordNotFound');
        Observer.Expect('len', '274');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Utf16_Second_Empty()
    var
        Head: Record "XP RT Head";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        OutS: OutStream;
        Part: Text;
        Joined: Text;
        Ok: Boolean;
    begin
        Seed.Seed();
        Head.SetRange("No.", 'H01');
        Commit();
        Ctl.Set(0, 1, 20);
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        Ok := Xmlport.Export(Xmlport::"XP RT Fail U16", OutS, Head);
        Observer.Observe('ok', Format(Ok, 0, 9));
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        Observer.Observe('len', Format(TempBlob.Length(), 0, 9));
        TempBlob.CreateInStream(InS, TextEncoding::UTF16);
        while not InS.EOS() do begin
            InS.ReadText(Part);
            if Joined <> '' then
                Joined += '|';
            Joined += Part;
        end;
        Observer.Observe('doc', Joined);
        Ctl.Set(0, 0, 0);
        Observer.Expect('ok', 'false');
        Observer.Expect('error', 'Could not process node Line. The following error occurred: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLDialogException'' was thrown.');
        Observer.Expect('code', 'XmlPortNodeProcess:Dialog');
        Observer.Expect('len', '414');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Utf16_Second_Empty_Unused()
    var
        Head: Record "XP RT Head";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Seed.Seed();
        Head.SetRange("No.", 'H01');
        Commit();
        Ctl.Set(0, 1, 20);
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        asserterror Xmlport.Export(Xmlport::"XP RT Fail U16", OutS, Head);
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        Ctl.Set(0, 0, 0);
        Observer.Expect('error', 'Could not process node Line. The following error occurred: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLDialogException'' was thrown.');
        Observer.Expect('code', 'XmlPortNodeProcess:Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure Utf16_Second_Text()
    var
        Head: Record "XP RT Head";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        OutS: OutStream;
        Part: Text;
        Joined: Text;
        Ok: Boolean;
    begin
        Seed.Seed();
        Head.SetRange("No.", 'H01');
        Commit();
        Ctl.Set(0, 3, 20);
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        Ok := Xmlport.Export(Xmlport::"XP RT Fail U16", OutS, Head);
        Observer.Observe('ok', Format(Ok, 0, 9));
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        Observer.Observe('len', Format(TempBlob.Length(), 0, 9));
        TempBlob.CreateInStream(InS, TextEncoding::UTF16);
        while not InS.EOS() do begin
            InS.ReadText(Part);
            if Joined <> '' then
                Joined += '|';
            Joined += Part;
        end;
        Observer.Observe('doc', Joined);
        Ctl.Set(0, 0, 0);
        Observer.Expect('ok', 'false');
        Observer.Expect('error', 'Could not process node Line. The following error occurred: boom');
        Observer.Expect('code', 'XmlPortNodeProcess:Dialog');
        Observer.Expect('len', '414');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Utf16_Second_Text_Unused()
    var
        Head: Record "XP RT Head";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Seed.Seed();
        Head.SetRange("No.", 'H01');
        Commit();
        Ctl.Set(0, 3, 20);
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        asserterror Xmlport.Export(Xmlport::"XP RT Fail U16", OutS, Head);
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        Ctl.Set(0, 0, 0);
        Observer.Expect('error', 'Could not process node Line. The following error occurred: boom');
        Observer.Expect('code', 'XmlPortNodeProcess:Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure Utf16_Second_Page()
    var
        Head: Record "XP RT Head";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        OutS: OutStream;
        Part: Text;
        Joined: Text;
        Ok: Boolean;
    begin
        Seed.Seed();
        Head.SetRange("No.", 'H01');
        Commit();
        Ctl.Set(0, 4, 20);
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        Ok := Xmlport.Export(Xmlport::"XP RT Fail U16", OutS, Head);
        Observer.Observe('ok', Format(Ok, 0, 9));
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        Observer.Observe('len', Format(TempBlob.Length(), 0, 9));
        TempBlob.CreateInStream(InS, TextEncoding::UTF16);
        while not InS.EOS() do begin
            InS.ReadText(Part);
            if Joined <> '' then
                Joined += '|';
            Joined += Part;
        end;
        Observer.Observe('doc', Joined);
        Ctl.Set(0, 0, 0);
        Observer.Expect('ok', 'false');
        Observer.Expect('error', 'Could not process node Line. The following error occurred: Unhandled UI: Page 50371');
        Observer.Expect('code', 'XmlPortNodeProcess:MissingUIHandler');
        Observer.Expect('len', '414');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Utf16_Second_Page_Unused()
    var
        Head: Record "XP RT Head";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Seed.Seed();
        Head.SetRange("No.", 'H01');
        Commit();
        Ctl.Set(0, 4, 20);
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        asserterror Xmlport.Export(Xmlport::"XP RT Fail U16", OutS, Head);
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        Ctl.Set(0, 0, 0);
        Observer.Expect('error', 'Could not process node Line. The following error occurred: Unhandled UI: Page 50371');
        Observer.Expect('code', 'XmlPortNodeProcess:MissingUIHandler');
        Observer.Verify();
    end;

    [Test]
    procedure Utf16_Second_Get()
    var
        Head: Record "XP RT Head";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        OutS: OutStream;
        Part: Text;
        Joined: Text;
        Ok: Boolean;
    begin
        Seed.Seed();
        Head.SetRange("No.", 'H01');
        Commit();
        Ctl.Set(0, 5, 20);
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        Ok := Xmlport.Export(Xmlport::"XP RT Fail U16", OutS, Head);
        Observer.Observe('ok', Format(Ok, 0, 9));
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        Observer.Observe('len', Format(TempBlob.Length(), 0, 9));
        TempBlob.CreateInStream(InS, TextEncoding::UTF16);
        while not InS.EOS() do begin
            InS.ReadText(Part);
            if Joined <> '' then
                Joined += '|';
            Joined += Part;
        end;
        Observer.Observe('doc', Joined);
        Ctl.Set(0, 0, 0);
        Observer.Expect('ok', 'false');
        Observer.Expect('error', 'The XP RT Mark does not exist. Identification fields and values: Entry=''999''');
        Observer.Expect('code', 'DB:RecordNotFound');
        Observer.Expect('len', '414');
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Utf16_Second_Get_Unused()
    var
        Head: Record "XP RT Head";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Seed.Seed();
        Head.SetRange("No.", 'H01');
        Commit();
        Ctl.Set(0, 5, 20);
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        asserterror Xmlport.Export(Xmlport::"XP RT Fail U16", OutS, Head);
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        Ctl.Set(0, 0, 0);
        Observer.Expect('error', 'The XP RT Mark does not exist. Identification fields and values: Entry=''999''');
        Observer.Expect('code', 'DB:RecordNotFound');
        Observer.Verify();
    end;
}
