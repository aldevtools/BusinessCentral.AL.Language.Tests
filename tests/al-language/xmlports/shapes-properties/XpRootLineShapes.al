// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-minoccurs-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), System Application codeunit "Temp Blob"; tables XP NMO Head and XP NMO Line (75184-75185,
//   XpNestedMinOnceExport.al); own xmlports 80120-80146, test codeunits 80110-80111.
// local object: the declarations, triggers and assignments of the root and the linked line in an Xml export are what is under test.
// Probe: DRAFT
// BC versions: 27, 28, 29

codeunit 80110 "XP ROZM Shapes"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";

    local procedure SeedRozm()
    var
        Head: Record "XP NMO Head";
        Line: Record "XP NMO Line";
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        Head."No." := 'H1';
        Head.Name := 'Name H1';
        Head.Insert();
        Head."No." := 'H2';
        Head.Name := 'Name H2';
        Head.Insert();
        Head."No." := 'H3';
        Head.Name := 'Name H3';
        Head.Insert();
        Line."Head No." := 'H1';
        Line."Line No." := 10;
        Line.Qty := 5;
        Line.Insert();
        Line."Head No." := 'H1';
        Line."Line No." := 20;
        Line.Qty := 7;
        Line.Insert();
        Line."Head No." := 'H3';
        Line."Line No." := 10;
        Line.Qty := 9;
        Line.Insert();
    end;

    local procedure ExportRozm(PortId: Integer; var Head: Record "XP NMO Head"; Name: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
        Part: Text;
        Result: Text;
    begin
        TempBlob.CreateOutStream(OutS);
        if not Xmlport.Export(PortId, OutS, Head) then begin
            Observer.ObserveError(Name + ' error');
            exit;
        end;
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        while not InS.EOS() do begin
            InS.ReadText(Part);
            if Result <> '' then
                Result += '|';
            Result += Part;
        end;
        Observer.Observe(Name, Result);
    end;

    local procedure ExportThree(PortId: Integer)
    var
        Head: Record "XP NMO Head";
    begin
        SeedRozm();
        Head.Get('H1');
        Head.SetRecFilter();
        ExportRozm(PortId, Head, 'h1 two lines');
        Head.Reset();
        Head.Get('H2');
        Head.SetRecFilter();
        ExportRozm(PortId, Head, 'h2 no lines');
        Head.Reset();
        Head.SetRange("No.", 'NONE');
        ExportRozm(PortId, Head, 'no head');
    end;

    [Test]
    procedure ROZM_RootDecLineBare()
    // XP ROZM RootDecLineBare: root texts MinOccurs = Once + MaxOccurs = Once, bare line and line texts: head with two lines, head without lines, no head.
    begin
        ExportThree(Xmlport::"XP ROZM RootDecLineBare");
        Observer.Finish();
    end;

    [Test]
    procedure ROZM_RootBareLineMinMax()
    // XP ROZM RootBareLineMinMax: bare root texts, line MinOccurs = Once + MaxOccurs = Unbounded, bare line texts: head with two lines, head without lines, no head.
    begin
        ExportThree(Xmlport::"XP ROZM RootBareLineMinMax");
        Observer.Finish();
    end;

    [Test]
    procedure ROZM_RootBareLineMin()
    // XP ROZM RootBareLineMin: bare root texts, line MinOccurs = Once only, bare line texts: head with two lines, head without lines, no head.
    begin
        ExportThree(Xmlport::"XP ROZM RootBareLineMin");
        Observer.Finish();
    end;

    [Test]
    procedure ROZM_RootBareLineMax()
    // XP ROZM RootBareLineMax: bare root texts, line MaxOccurs = Unbounded only, bare line texts: head with two lines, head without lines, no head.
    begin
        ExportThree(Xmlport::"XP ROZM RootBareLineMax");
        Observer.Finish();
    end;

    [Test]
    procedure ROZM_RootTextMinOnly()
    // XP ROZM RootTextMinOnly: root texts with MinOccurs = Once only, bare line and line texts: head with two lines, head without lines, no head.
    begin
        ExportThree(Xmlport::"XP ROZM RootTextMinOnly");
        Observer.Finish();
    end;

    [Test]
    procedure ROZM_RootTextMaxOnly()
    // XP ROZM RootTextMaxOnly: root texts with MaxOccurs = Once only, bare line and line texts: head with two lines, head without lines, no head.
    begin
        ExportThree(Xmlport::"XP ROZM RootTextMaxOnly");
        Observer.Finish();
    end;

    [Test]
    procedure ROZM_RootTextMixed()
    // XP ROZM RootTextMixed: first root text MinOccurs = Once + MaxOccurs = Once, second root text bare, bare line: head with two lines, head without lines, no head.
    begin
        ExportThree(Xmlport::"XP ROZM RootTextMixed");
        Observer.Finish();
    end;

    [Test]
    procedure ROZM_LineTextMinOnly()
    // XP ROZM LineTextMinOnly: bare root texts and line, line texts with MinOccurs = Once only: head with two lines, head without lines, no head.
    begin
        ExportThree(Xmlport::"XP ROZM LineTextMinOnly");
        Observer.Finish();
    end;

    [Test]
    procedure ROZM_LineTextMaxOnly()
    // XP ROZM LineTextMaxOnly: bare root texts and line, line texts with MaxOccurs = Once only: head with two lines, head without lines, no head.
    begin
        ExportThree(Xmlport::"XP ROZM LineTextMaxOnly");
        Observer.Finish();
    end;

    [Test]
    procedure ROZM_LineTextMinMax()
    // XP ROZM LineTextMinMax: bare root texts and line, line texts MinOccurs = Once + MaxOccurs = Once: head with two lines, head without lines, no head.
    begin
        ExportThree(Xmlport::"XP ROZM LineTextMinMax");
        Observer.Finish();
    end;

    [Test]
    procedure ROZM_DecNoLineTrigger()
    // XP ROZM DecNoLineTrigger: all declared as in XP ROZL Utf8 MinOnce, but the line has no OnAfterGetRecord: head with two lines, head without lines, no head.
    begin
        ExportThree(Xmlport::"XP ROZM DecNoLineTrigger");
        Observer.Finish();
    end;

    [Test]
    procedure ROZM_BareNoLineTrigger()
    // XP ROZM BareNoLineTrigger: nothing declared, the line has no OnAfterGetRecord: head with two lines, head without lines, no head.
    begin
        ExportThree(Xmlport::"XP ROZM BareNoLineTrigger");
        Observer.Finish();
    end;

    [Test]
    procedure ROZM_DecNoRootTrigger()
    // XP ROZM DecNoRootTrigger: all declared as in XP ROZL Utf8 MinOnce, but the root has no OnAfterGetRecord: head with two lines, head without lines, no head.
    begin
        ExportThree(Xmlport::"XP ROZM DecNoRootTrigger");
        Observer.Finish();
    end;

    [Test]
    procedure ROZM_DecNoTriggers()
    // XP ROZM DecNoTriggers: all declared as in XP ROZL Utf8 MinOnce, neither root nor line has an OnAfterGetRecord: head with two lines, head without lines, no head.
    begin
        ExportThree(Xmlport::"XP ROZM DecNoTriggers");
        Observer.Finish();
    end;
}

codeunit 80111 "XP ROZM Triggers"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";

    local procedure SeedRozm()
    var
        Head: Record "XP NMO Head";
        Line: Record "XP NMO Line";
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        Head."No." := 'H1';
        Head.Name := 'Name H1';
        Head.Insert();
        Head."No." := 'H2';
        Head.Name := 'Name H2';
        Head.Insert();
        Head."No." := 'H3';
        Head.Name := 'Name H3';
        Head.Insert();
        Line."Head No." := 'H1';
        Line."Line No." := 10;
        Line.Qty := 5;
        Line.Insert();
        Line."Head No." := 'H1';
        Line."Line No." := 20;
        Line.Qty := 7;
        Line.Insert();
        Line."Head No." := 'H3';
        Line."Line No." := 10;
        Line.Qty := 9;
        Line.Insert();
    end;

    local procedure ExportRozm(PortId: Integer; var Head: Record "XP NMO Head"; Name: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
        Part: Text;
        Result: Text;
    begin
        TempBlob.CreateOutStream(OutS);
        if not Xmlport.Export(PortId, OutS, Head) then begin
            Observer.ObserveError(Name + ' error');
            exit;
        end;
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        while not InS.EOS() do begin
            InS.ReadText(Part);
            if Result <> '' then
                Result += '|';
            Result += Part;
        end;
        Observer.Observe(Name, Result);
    end;

    local procedure ExportThree(PortId: Integer)
    var
        Head: Record "XP NMO Head";
    begin
        SeedRozm();
        Head.Get('H1');
        Head.SetRecFilter();
        ExportRozm(PortId, Head, 'h1 two lines');
        Head.Reset();
        Head.Get('H2');
        Head.SetRecFilter();
        ExportRozm(PortId, Head, 'h2 no lines');
        Head.Reset();
        Head.SetRange("No.", 'NONE');
        ExportRozm(PortId, Head, 'no head');
    end;

    [Test]
    procedure ROZM_RootSetsLineText()
    // XP ROZM RootSetsLineText: all declared; the root trigger sets the line text Reference, the line trigger sets Status: head with two lines, head without lines, no head.
    begin
        ExportThree(Xmlport::"XP ROZM RootSetsLineText");
        Observer.Finish();
    end;

    [Test]
    procedure ROZM_LineSetsRootText()
    // XP ROZM LineSetsRootText: all declared; the line trigger sets the root text SenderID besides Reference: head with two lines, head without lines, no head.
    begin
        ExportThree(Xmlport::"XP ROZM LineSetsRootText");
        Observer.Finish();
    end;

    [Test]
    procedure ROZM_BothSetRootText()
    // XP ROZM BothSetRootText: all declared; root and line trigger both set the root text DocumentNumber: head with two lines, head without lines, no head.
    begin
        ExportThree(Xmlport::"XP ROZM BothSetRootText");
        Observer.Finish();
    end;

    [Test]
    procedure ROZM_BothSetLineText()
    // XP ROZM BothSetLineText: all declared; root and line trigger both set the line text Reference: head with two lines, head without lines, no head.
    begin
        ExportThree(Xmlport::"XP ROZM BothSetLineText");
        Observer.Finish();
    end;

    [Test]
    procedure ROZM_InitSetsSender()
    // XP ROZM InitSetsSender: all declared; OnInitXmlPort sets SenderID: head with two lines, head without lines, no head.
    begin
        ExportThree(Xmlport::"XP ROZM InitSetsSender");
        Observer.Finish();
    end;

    [Test]
    procedure ROZM_PreSetsSender()
    // XP ROZM PreSetsSender: all declared; OnPreXmlPort sets SenderID: head with two lines, head without lines, no head.
    begin
        ExportThree(Xmlport::"XP ROZM PreSetsSender");
        Observer.Finish();
    end;

    [Test]
    procedure ROZM_PreFiltersHead()
    // XP ROZM PreFiltersHead: all declared; OnPreXmlPort sets a filter on the root table element: Document.SetRange("No.", 'H3'): head with two lines, head without lines, no head.
    begin
        ExportThree(Xmlport::"XP ROZM PreFiltersHead");
        Observer.Finish();
    end;

    [Test]
    procedure ROZM_RootProcedure()
    // XP ROZM RootProcedure: all declared; the root trigger calls a procedure of the port that sets DocumentNumber: head with two lines, head without lines, no head.
    begin
        ExportThree(Xmlport::"XP ROZM RootProcedure");
        Observer.Finish();
    end;

    [Test]
    procedure ROZM_RequestPageDefined()
    // XP ROZM RequestPageDefined: all declared; a requestpage section is declared (UseRequestPage = false): head with two lines, head without lines, no head.
    begin
        ExportThree(Xmlport::"XP ROZM RequestPageDefined");
        Observer.Finish();
    end;

    [Test]
    procedure ROZM_RozTempLine()
    // XP ROZM RozTempLine: all declared as in XP ROZL Utf8 MinOnce, line UseTemporary = true: head with two lines, head without lines, no head.
    begin
        ExportThree(Xmlport::"XP ROZM RozTempLine");
        Observer.Finish();
    end;

    [Test]
    procedure ROZM_RozViewLine()
    // XP ROZM RozViewLine: all declared as in XP ROZL Utf8 MinOnce, line SourceTableView = where("Line No." = filter(20)): head with two lines, head without lines, no head.
    begin
        ExportThree(Xmlport::"XP ROZM RozViewLine");
        Observer.Finish();
    end;

    [Test]
    procedure ROZM_NmoTempLine()
    // XP ROZM NmoTempLine: Root > Head > linked line with MinOccurs = Once as XP NMO Linked Min, line UseTemporary = true: head with two lines, head without lines, no head.
    begin
        ExportThree(Xmlport::"XP ROZM NmoTempLine");
        Observer.Finish();
    end;

    [Test]
    procedure ROZM_NmoViewLine()
    // XP ROZM NmoViewLine: Root > Head > linked line with MinOccurs = Once as XP NMO Linked Min, line SourceTableView = where("Line No." = filter(20)): head with two lines, head without lines, no head.
    begin
        ExportThree(Xmlport::"XP ROZM NmoViewLine");
        Observer.Finish();
    end;

    [Test]
    procedure ROZM_Existing_ThreeHeads()
    // XP ROZL Utf8 MinOnce (75208): filters that select three heads, and heads one and three.
    var
        Head: Record "XP NMO Head";
    begin
        SeedRozm();
        ExportRozm(Xmlport::"XP ROZL Utf8 MinOnce", Head, 'all three heads');
        Head.SetFilter("No.", 'H1|H3');
        ExportRozm(Xmlport::"XP ROZL Utf8 MinOnce", Head, 'heads one and three');
        Head.SetFilter("No.", 'H3|H1|H2');
        ExportRozm(Xmlport::"XP ROZL Utf8 MinOnce", Head, 'filter in reverse order');
        Observer.Finish();
    end;

    [Test]
    procedure ROZM_Existing_InstanceForm()
    // XP ROZL Utf8 MinOnce (75208) run as an instance: SetTableView, SetDestination, Export.
    var
        Head: Record "XP NMO Head";
        Xp: XmlPort "XP ROZL Utf8 MinOnce";
    begin
        SeedRozm();
        Head.Get('H1');
        Head.SetRecFilter();
        ExportInstance(Xp, Head, 'view h1');
        Head.Reset();
        Head.Get('H2');
        Head.SetRecFilter();
        ExportInstance(Xp, Head, 'view h2');
        Head.Reset();
        Head.SetRange("No.", 'NONE');
        ExportInstance(Xp, Head, 'view none');
        Observer.Finish();
    end;

    [Test]
    procedure ROZM_Existing_InstanceNoView()
    // XP ROZL Utf8 MinOnce (75208) run as an instance without SetTableView.
    var
        Xp: XmlPort "XP ROZL Utf8 MinOnce";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        SeedRozm();
        TempBlob.CreateOutStream(OutS);
        Xp.SetDestination(OutS);
        Xp.Export();
        ObserveBlob(TempBlob, 'no view');
        Observer.Finish();
    end;

    [Test]
    procedure ROZM_Existing_NoRecordArgument()
    // XP ROZL Utf8 MinOnce (75208) through Xmlport.Export(Id, OutStream) without a record.
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        SeedRozm();
        TempBlob.CreateOutStream(OutS);
        if not Xmlport.Export(Xmlport::"XP ROZL Utf8 MinOnce", OutS) then
            Observer.ObserveError('no record error')
        else
            ObserveBlob(TempBlob, 'no record');
        Observer.Finish();
    end;

    local procedure ExportInstance(var Xp: XmlPort "XP ROZL Utf8 MinOnce"; var Head: Record "XP NMO Head"; Name: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        TempBlob.CreateOutStream(OutS);
        Clear(Xp);
        Xp.SetTableView(Head);
        Xp.SetDestination(OutS);
        Xp.Export();
        ObserveBlob(TempBlob, Name);
    end;

    local procedure ObserveBlob(var TempBlob: Codeunit "Temp Blob"; Name: Text)
    var
        InS: InStream;
        Part: Text;
        Result: Text;
    begin
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        while not InS.EOS() do begin
            InS.ReadText(Part);
            if Result <> '' then
                Result += '|';
            Result += Part;
        end;
        Observer.Observe(Name, Result);
    end;
}

xmlport 80120 "XP ROZM RootDecLineBare"
{
    // local object: root texts MinOccurs = Once + MaxOccurs = Once, bare line and line texts.
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;
    Encoding = UTF8;

    schema
    {
        tableelement(Document; "XP NMO Head")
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
            tableelement(Line; "XP NMO Line")
            {
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference)
                {
                    TextType = Text;
                }
                textelement(Status)
                {
                    TextType = Text;
                }

                trigger OnAfterGetRecord()
                begin
                    Reference := Format(Line."Line No.") + '/' + Format(Line.Qty);
                end;
            }

            trigger OnAfterGetRecord()
            begin
                DocumentNumber := Document."No.";
            end;
        }
    }
}

xmlport 80121 "XP ROZM RootBareLineMinMax"
{
    // local object: bare root texts, line MinOccurs = Once + MaxOccurs = Unbounded, bare line texts.
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;
    Encoding = UTF8;

    schema
    {
        tableelement(Document; "XP NMO Head")
        {
            MaxOccurs = Once;
            MinOccurs = Zero;
            textelement(SenderID)
            {
                TextType = Text;
            }
            textelement(DocumentNumber)
            {
                TextType = Text;
            }
            tableelement(Line; "XP NMO Line")
            {
                MinOccurs = Once;
                MaxOccurs = Unbounded;
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference)
                {
                    TextType = Text;
                }
                textelement(Status)
                {
                    TextType = Text;
                }

                trigger OnAfterGetRecord()
                begin
                    Reference := Format(Line."Line No.") + '/' + Format(Line.Qty);
                end;
            }

            trigger OnAfterGetRecord()
            begin
                DocumentNumber := Document."No.";
            end;
        }
    }
}

xmlport 80122 "XP ROZM RootBareLineMin"
{
    // local object: bare root texts, line MinOccurs = Once only, bare line texts.
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;
    Encoding = UTF8;

    schema
    {
        tableelement(Document; "XP NMO Head")
        {
            MaxOccurs = Once;
            MinOccurs = Zero;
            textelement(SenderID)
            {
                TextType = Text;
            }
            textelement(DocumentNumber)
            {
                TextType = Text;
            }
            tableelement(Line; "XP NMO Line")
            {
                MinOccurs = Once;
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference)
                {
                    TextType = Text;
                }
                textelement(Status)
                {
                    TextType = Text;
                }

                trigger OnAfterGetRecord()
                begin
                    Reference := Format(Line."Line No.") + '/' + Format(Line.Qty);
                end;
            }

            trigger OnAfterGetRecord()
            begin
                DocumentNumber := Document."No.";
            end;
        }
    }
}

xmlport 80123 "XP ROZM RootBareLineMax"
{
    // local object: bare root texts, line MaxOccurs = Unbounded only, bare line texts.
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;
    Encoding = UTF8;

    schema
    {
        tableelement(Document; "XP NMO Head")
        {
            MaxOccurs = Once;
            MinOccurs = Zero;
            textelement(SenderID)
            {
                TextType = Text;
            }
            textelement(DocumentNumber)
            {
                TextType = Text;
            }
            tableelement(Line; "XP NMO Line")
            {
                MaxOccurs = Unbounded;
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference)
                {
                    TextType = Text;
                }
                textelement(Status)
                {
                    TextType = Text;
                }

                trigger OnAfterGetRecord()
                begin
                    Reference := Format(Line."Line No.") + '/' + Format(Line.Qty);
                end;
            }

            trigger OnAfterGetRecord()
            begin
                DocumentNumber := Document."No.";
            end;
        }
    }
}

xmlport 80124 "XP ROZM RootTextMinOnly"
{
    // local object: root texts with MinOccurs = Once only, bare line and line texts.
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;
    Encoding = UTF8;

    schema
    {
        tableelement(Document; "XP NMO Head")
        {
            MaxOccurs = Once;
            MinOccurs = Zero;
            textelement(SenderID)
            {
                TextType = Text;
                MinOccurs = Once;
            }
            textelement(DocumentNumber)
            {
                TextType = Text;
                MinOccurs = Once;
            }
            tableelement(Line; "XP NMO Line")
            {
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference)
                {
                    TextType = Text;
                }
                textelement(Status)
                {
                    TextType = Text;
                }

                trigger OnAfterGetRecord()
                begin
                    Reference := Format(Line."Line No.") + '/' + Format(Line.Qty);
                end;
            }

            trigger OnAfterGetRecord()
            begin
                DocumentNumber := Document."No.";
            end;
        }
    }
}

xmlport 80125 "XP ROZM RootTextMaxOnly"
{
    // local object: root texts with MaxOccurs = Once only, bare line and line texts.
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;
    Encoding = UTF8;

    schema
    {
        tableelement(Document; "XP NMO Head")
        {
            MaxOccurs = Once;
            MinOccurs = Zero;
            textelement(SenderID)
            {
                TextType = Text;
                MaxOccurs = Once;
            }
            textelement(DocumentNumber)
            {
                TextType = Text;
                MaxOccurs = Once;
            }
            tableelement(Line; "XP NMO Line")
            {
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference)
                {
                    TextType = Text;
                }
                textelement(Status)
                {
                    TextType = Text;
                }

                trigger OnAfterGetRecord()
                begin
                    Reference := Format(Line."Line No.") + '/' + Format(Line.Qty);
                end;
            }

            trigger OnAfterGetRecord()
            begin
                DocumentNumber := Document."No.";
            end;
        }
    }
}

xmlport 80126 "XP ROZM RootTextMixed"
{
    // local object: first root text MinOccurs = Once + MaxOccurs = Once, second root text bare, bare line.
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;
    Encoding = UTF8;

    schema
    {
        tableelement(Document; "XP NMO Head")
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
            }
            tableelement(Line; "XP NMO Line")
            {
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference)
                {
                    TextType = Text;
                }
                textelement(Status)
                {
                    TextType = Text;
                }

                trigger OnAfterGetRecord()
                begin
                    Reference := Format(Line."Line No.") + '/' + Format(Line.Qty);
                end;
            }

            trigger OnAfterGetRecord()
            begin
                DocumentNumber := Document."No.";
            end;
        }
    }
}

xmlport 80127 "XP ROZM LineTextMinOnly"
{
    // local object: bare root texts and line, line texts with MinOccurs = Once only.
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;
    Encoding = UTF8;

    schema
    {
        tableelement(Document; "XP NMO Head")
        {
            MaxOccurs = Once;
            MinOccurs = Zero;
            textelement(SenderID)
            {
                TextType = Text;
            }
            textelement(DocumentNumber)
            {
                TextType = Text;
            }
            tableelement(Line; "XP NMO Line")
            {
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference)
                {
                    TextType = Text;
                    MinOccurs = Once;
                }
                textelement(Status)
                {
                    TextType = Text;
                    MinOccurs = Once;
                }

                trigger OnAfterGetRecord()
                begin
                    Reference := Format(Line."Line No.") + '/' + Format(Line.Qty);
                end;
            }

            trigger OnAfterGetRecord()
            begin
                DocumentNumber := Document."No.";
            end;
        }
    }
}

xmlport 80128 "XP ROZM LineTextMaxOnly"
{
    // local object: bare root texts and line, line texts with MaxOccurs = Once only.
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;
    Encoding = UTF8;

    schema
    {
        tableelement(Document; "XP NMO Head")
        {
            MaxOccurs = Once;
            MinOccurs = Zero;
            textelement(SenderID)
            {
                TextType = Text;
            }
            textelement(DocumentNumber)
            {
                TextType = Text;
            }
            tableelement(Line; "XP NMO Line")
            {
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference)
                {
                    TextType = Text;
                    MaxOccurs = Once;
                }
                textelement(Status)
                {
                    TextType = Text;
                    MaxOccurs = Once;
                }

                trigger OnAfterGetRecord()
                begin
                    Reference := Format(Line."Line No.") + '/' + Format(Line.Qty);
                end;
            }

            trigger OnAfterGetRecord()
            begin
                DocumentNumber := Document."No.";
            end;
        }
    }
}

xmlport 80129 "XP ROZM LineTextMinMax"
{
    // local object: bare root texts and line, line texts MinOccurs = Once + MaxOccurs = Once.
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;
    Encoding = UTF8;

    schema
    {
        tableelement(Document; "XP NMO Head")
        {
            MaxOccurs = Once;
            MinOccurs = Zero;
            textelement(SenderID)
            {
                TextType = Text;
            }
            textelement(DocumentNumber)
            {
                TextType = Text;
            }
            tableelement(Line; "XP NMO Line")
            {
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference)
                {
                    TextType = Text;
                    MinOccurs = Once;
                    MaxOccurs = Once;
                }
                textelement(Status)
                {
                    TextType = Text;
                    MinOccurs = Once;
                    MaxOccurs = Once;
                }

                trigger OnAfterGetRecord()
                begin
                    Reference := Format(Line."Line No.") + '/' + Format(Line.Qty);
                end;
            }

            trigger OnAfterGetRecord()
            begin
                DocumentNumber := Document."No.";
            end;
        }
    }
}

xmlport 80130 "XP ROZM DecNoLineTrigger"
{
    // local object: all declared as in XP ROZL Utf8 MinOnce, but the line has no OnAfterGetRecord.
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;
    Encoding = UTF8;

    schema
    {
        tableelement(Document; "XP NMO Head")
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
            tableelement(Line; "XP NMO Line")
            {
                MinOccurs = Once;
                MaxOccurs = Unbounded;
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference)
                {
                    TextType = Text;
                }
                textelement(Status)
                {
                    TextType = Text;
                }
            }

            trigger OnAfterGetRecord()
            begin
                DocumentNumber := Document."No.";
            end;
        }
    }
}

xmlport 80131 "XP ROZM BareNoLineTrigger"
{
    // local object: nothing declared, the line has no OnAfterGetRecord.
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;
    Encoding = UTF8;

    schema
    {
        tableelement(Document; "XP NMO Head")
        {
            MaxOccurs = Once;
            MinOccurs = Zero;
            textelement(SenderID)
            {
                TextType = Text;
            }
            textelement(DocumentNumber)
            {
                TextType = Text;
            }
            tableelement(Line; "XP NMO Line")
            {
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference)
                {
                    TextType = Text;
                }
                textelement(Status)
                {
                    TextType = Text;
                }
            }

            trigger OnAfterGetRecord()
            begin
                DocumentNumber := Document."No.";
            end;
        }
    }
}

xmlport 80132 "XP ROZM DecNoRootTrigger"
{
    // local object: all declared as in XP ROZL Utf8 MinOnce, but the root has no OnAfterGetRecord.
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;
    Encoding = UTF8;

    schema
    {
        tableelement(Document; "XP NMO Head")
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
            tableelement(Line; "XP NMO Line")
            {
                MinOccurs = Once;
                MaxOccurs = Unbounded;
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference)
                {
                    TextType = Text;
                }
                textelement(Status)
                {
                    TextType = Text;
                }

                trigger OnAfterGetRecord()
                begin
                    Reference := Format(Line."Line No.") + '/' + Format(Line.Qty);
                end;
            }
        }
    }
}

xmlport 80133 "XP ROZM DecNoTriggers"
{
    // local object: all declared as in XP ROZL Utf8 MinOnce, neither root nor line has an OnAfterGetRecord.
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;
    Encoding = UTF8;

    schema
    {
        tableelement(Document; "XP NMO Head")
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
            tableelement(Line; "XP NMO Line")
            {
                MinOccurs = Once;
                MaxOccurs = Unbounded;
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference)
                {
                    TextType = Text;
                }
                textelement(Status)
                {
                    TextType = Text;
                }
            }
        }
    }
}

xmlport 80134 "XP ROZM RootSetsLineText"
{
    // local object: all declared; the root trigger sets the line text Reference, the line trigger sets Status.
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;
    Encoding = UTF8;

    schema
    {
        tableelement(Document; "XP NMO Head")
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
            tableelement(Line; "XP NMO Line")
            {
                MinOccurs = Once;
                MaxOccurs = Unbounded;
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference)
                {
                    TextType = Text;
                }
                textelement(Status)
                {
                    TextType = Text;
                }

                trigger OnAfterGetRecord()
                begin
                    Status := Format(Line."Line No.");
                end;
            }

            trigger OnAfterGetRecord()
            begin
                DocumentNumber := Document."No.";
                Reference := 'root ' + Document."No.";
            end;
        }
    }
}

xmlport 80135 "XP ROZM LineSetsRootText"
{
    // local object: all declared; the line trigger sets the root text SenderID besides Reference.
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;
    Encoding = UTF8;

    schema
    {
        tableelement(Document; "XP NMO Head")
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
            tableelement(Line; "XP NMO Line")
            {
                MinOccurs = Once;
                MaxOccurs = Unbounded;
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference)
                {
                    TextType = Text;
                }
                textelement(Status)
                {
                    TextType = Text;
                }

                trigger OnAfterGetRecord()
                begin
                    Reference := Format(Line."Line No.") + '/' + Format(Line.Qty);
                    SenderID := 'line ' + Format(Line."Line No.");
                end;
            }

            trigger OnAfterGetRecord()
            begin
                DocumentNumber := Document."No.";
            end;
        }
    }
}

xmlport 80136 "XP ROZM BothSetRootText"
{
    // local object: all declared; root and line trigger both set the root text DocumentNumber.
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;
    Encoding = UTF8;

    schema
    {
        tableelement(Document; "XP NMO Head")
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
            tableelement(Line; "XP NMO Line")
            {
                MinOccurs = Once;
                MaxOccurs = Unbounded;
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference)
                {
                    TextType = Text;
                }
                textelement(Status)
                {
                    TextType = Text;
                }

                trigger OnAfterGetRecord()
                begin
                    Reference := Format(Line."Line No.") + '/' + Format(Line.Qty);
                    DocumentNumber := 'line ' + Format(Line."Line No.");
                end;
            }

            trigger OnAfterGetRecord()
            begin
                DocumentNumber := 'root ' + Document."No.";
            end;
        }
    }
}

xmlport 80137 "XP ROZM BothSetLineText"
{
    // local object: all declared; root and line trigger both set the line text Reference.
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;
    Encoding = UTF8;

    schema
    {
        tableelement(Document; "XP NMO Head")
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
            tableelement(Line; "XP NMO Line")
            {
                MinOccurs = Once;
                MaxOccurs = Unbounded;
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference)
                {
                    TextType = Text;
                }
                textelement(Status)
                {
                    TextType = Text;
                }

                trigger OnAfterGetRecord()
                begin
                    Reference := 'line ' + Format(Line."Line No.");
                end;
            }

            trigger OnAfterGetRecord()
            begin
                DocumentNumber := Document."No.";
                Reference := 'root ' + Document."No.";
            end;
        }
    }
}

xmlport 80138 "XP ROZM InitSetsSender"
{
    // local object: all declared; OnInitXmlPort sets SenderID.
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;
    Encoding = UTF8;

    schema
    {
        tableelement(Document; "XP NMO Head")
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
            tableelement(Line; "XP NMO Line")
            {
                MinOccurs = Once;
                MaxOccurs = Unbounded;
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference)
                {
                    TextType = Text;
                }
                textelement(Status)
                {
                    TextType = Text;
                }

                trigger OnAfterGetRecord()
                begin
                    Reference := Format(Line."Line No.") + '/' + Format(Line.Qty);
                end;
            }

            trigger OnAfterGetRecord()
            begin
                DocumentNumber := Document."No.";
            end;
        }
    }

    var

    trigger OnInitXmlPort()
    begin
        SenderID := 'init';
    end;
}

xmlport 80139 "XP ROZM PreSetsSender"
{
    // local object: all declared; OnPreXmlPort sets SenderID.
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;
    Encoding = UTF8;

    schema
    {
        tableelement(Document; "XP NMO Head")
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
            tableelement(Line; "XP NMO Line")
            {
                MinOccurs = Once;
                MaxOccurs = Unbounded;
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference)
                {
                    TextType = Text;
                }
                textelement(Status)
                {
                    TextType = Text;
                }

                trigger OnAfterGetRecord()
                begin
                    Reference := Format(Line."Line No.") + '/' + Format(Line.Qty);
                end;
            }

            trigger OnAfterGetRecord()
            begin
                DocumentNumber := Document."No.";
            end;
        }
    }

    var

    trigger OnPreXmlPort()
    begin
        SenderID := 'pre';
    end;
}

xmlport 80140 "XP ROZM PreFiltersHead"
{
    // local object: all declared; OnPreXmlPort sets a filter on the root table element: Document.SetRange("No.", 'H3').
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;
    Encoding = UTF8;

    schema
    {
        tableelement(Document; "XP NMO Head")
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
            tableelement(Line; "XP NMO Line")
            {
                MinOccurs = Once;
                MaxOccurs = Unbounded;
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference)
                {
                    TextType = Text;
                }
                textelement(Status)
                {
                    TextType = Text;
                }

                trigger OnAfterGetRecord()
                begin
                    Reference := Format(Line."Line No.") + '/' + Format(Line.Qty);
                end;
            }

            trigger OnAfterGetRecord()
            begin
                DocumentNumber := Document."No.";
            end;
        }
    }

    var

    trigger OnPreXmlPort()
    begin
        Document.SetRange("No.", 'H3');
    end;
}

xmlport 80141 "XP ROZM RootProcedure"
{
    // local object: all declared; the root trigger calls a procedure of the port that sets DocumentNumber.
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;
    Encoding = UTF8;

    schema
    {
        tableelement(Document; "XP NMO Head")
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
            tableelement(Line; "XP NMO Line")
            {
                MinOccurs = Once;
                MaxOccurs = Unbounded;
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference)
                {
                    TextType = Text;
                }
                textelement(Status)
                {
                    TextType = Text;
                }

                trigger OnAfterGetRecord()
                begin
                    Reference := Format(Line."Line No.") + '/' + Format(Line.Qty);
                end;
            }

            trigger OnAfterGetRecord()
            begin
                SetNumber();
            end;
        }
    }

    var

    local procedure SetNumber()
    begin
        DocumentNumber := Document."No.";
    end;
}

xmlport 80142 "XP ROZM RequestPageDefined"
{
    // local object: all declared; a requestpage section is declared (UseRequestPage = false).
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;
    Encoding = UTF8;

    schema
    {
        tableelement(Document; "XP NMO Head")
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
            tableelement(Line; "XP NMO Line")
            {
                MinOccurs = Once;
                MaxOccurs = Unbounded;
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference)
                {
                    TextType = Text;
                }
                textelement(Status)
                {
                    TextType = Text;
                }

                trigger OnAfterGetRecord()
                begin
                    Reference := Format(Line."Line No.") + '/' + Format(Line.Qty);
                end;
            }

            trigger OnAfterGetRecord()
            begin
                DocumentNumber := Document."No.";
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(Opt; OptVar)
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    var
        OptVar: Boolean;
}

xmlport 80143 "XP ROZM RozTempLine"
{
    // local object: all declared as in XP ROZL Utf8 MinOnce, line UseTemporary = true.
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;
    Encoding = UTF8;

    schema
    {
        tableelement(Document; "XP NMO Head")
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
            tableelement(Line; "XP NMO Line")
            {
                MinOccurs = Once;
                MaxOccurs = Unbounded;
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                UseTemporary = true;
                textelement(Reference)
                {
                    TextType = Text;
                }
                textelement(Status)
                {
                    TextType = Text;
                }

                trigger OnAfterGetRecord()
                begin
                    Reference := Format(Line."Line No.") + '/' + Format(Line.Qty);
                end;
            }

            trigger OnAfterGetRecord()
            begin
                DocumentNumber := Document."No.";
            end;
        }
    }
}

xmlport 80144 "XP ROZM RozViewLine"
{
    // local object: all declared as in XP ROZL Utf8 MinOnce, line SourceTableView = where("Line No." = filter(20)).
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;
    Encoding = UTF8;

    schema
    {
        tableelement(Document; "XP NMO Head")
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
            tableelement(Line; "XP NMO Line")
            {
                MinOccurs = Once;
                MaxOccurs = Unbounded;
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                SourceTableView = where("Line No." = filter(20));
                textelement(Reference)
                {
                    TextType = Text;
                }
                textelement(Status)
                {
                    TextType = Text;
                }

                trigger OnAfterGetRecord()
                begin
                    Reference := Format(Line."Line No.") + '/' + Format(Line.Qty);
                end;
            }

            trigger OnAfterGetRecord()
            begin
                DocumentNumber := Document."No.";
            end;
        }
    }
}

xmlport 80145 "XP ROZM NmoTempLine"
{
    // local object: Root > Head > linked line with MinOccurs = Once as XP NMO Linked Min, line UseTemporary = true.
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;
    Encoding = UTF8;

    schema
    {
        textelement(Root)
        {
            tableelement(Head; "XP NMO Head")
            {
                fieldattribute(No; Head."No.") { }
                tableelement(Line; "XP NMO Line")
                {
                    LinkTable = Head;
                    LinkFields = "Head No." = field("No.");
                    MinOccurs = Once;
                    UseTemporary = true;
                    fieldattribute(LineNo; Line."Line No.") { }
                    fieldelement(Qty; Line.Qty) { }
                }
            }
        }
    }
}

xmlport 80146 "XP ROZM NmoViewLine"
{
    // local object: Root > Head > linked line with MinOccurs = Once as XP NMO Linked Min, line SourceTableView = where("Line No." = filter(20)).
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;
    Encoding = UTF8;

    schema
    {
        textelement(Root)
        {
            tableelement(Head; "XP NMO Head")
            {
                fieldattribute(No; Head."No.") { }
                tableelement(Line; "XP NMO Line")
                {
                    LinkTable = Head;
                    LinkFields = "Head No." = field("No.");
                    MinOccurs = Once;
                    SourceTableView = where("Line No." = filter(20));
                    fieldattribute(LineNo; Line."Line No.") { }
                    fieldelement(Qty; Line.Qty) { }
                }
            }
        }
    }
}
