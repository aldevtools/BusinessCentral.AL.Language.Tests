// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/reportinstance-language-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); Temp Blob (System Application); own enum, table, report and codeunits 50202 - 50206.
// local object: the captions per language, the columns and the trigger that sets the language are what the tests measure.
// Probe (al-runner issue 6924): what an Enum and an Option column write in the dataset when the language of the report is not the language of the session.
//   ReportLanguageNotRunFormats.al has an Option column without captions, and ReportColumn_OptionCaptionML_CaptionPerLanguage (XTablePropsTests.al) changes the
//   session language only. The reporter's reports set CurrReport.Language in OnAfterGetRecord and have an Enum column in the same data item and in a child of it.
// Area (one test per cell):
//   language: 2067 (NLB, in every CaptionML), 1031 (DEU, in every CaptionML), 1036 (French, no caption), 1043 (Dutch of the Netherlands, no caption of its own next to NLB);
//   where it is set: CurrReport.Language in OnInitReport, OnPreReport, OnAfterGetRecord, or in OnAfterGetRecord of the first row and 1033 from the second row on;
//   Language of the report variable; GlobalLanguage in OnPreReport; the session only; the session, with CurrReport.Language := 1033 in OnPreReport; nowhere (control);
//   start: SaveAs of a report variable as Xml; the static Report.SaveAs for OnPreReport with 2067 and 1031.
//   columns: EnumF = Enum field (member Invoice has ENU, NLB and DEU, Plain one Caption, Bare no caption); EnumV = Enum variable; EnumT = Format of the Enum;
//   OptF = Option field with OptionCaptionML; OptC = the same field with OptionCaptionML on the column; OptP = Option field with OptionCaption;
//   OptB = Option field without captions; OptT = Format of OptF; Cap = FieldCaption of the Enum field; EnumK = the Enum field in a child data item.
// Observed: r1 to r4 = the columns of the rows (members Invoice, Plain, Bare and the blank one), langs = the language attribute of every DataItem element;
//   error = the error text when SaveAs returns false; raw = the start of the output when no row was found in it.
// Not measured: an enum value that is no member, an enum extension, translation files, a request page, layouts other than Xml, FormatRegion.
// Results: still measuring (every test ends with Observer.Finish until the values of BC are in).
// BC versions: 27, 28, 29

enum 50202 "LT RLE Kind"
{
    Extensible = false;

    value(0; " ") { Caption = ' ', Locked = true; }
    value(1; Invoice) { CaptionML = ENU = 'Invoice en', NLB = 'Invoice be', DEU = 'Invoice de'; }
    value(2; Plain) { Caption = 'Plain one'; }
    value(3; Bare) { }
}

table 50203 "LT RLE Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Kind; Enum "LT RLE Kind") { CaptionML = ENU = 'Kind en', NLB = 'Kind be', DEU = 'Kind de'; }
        field(3; Opt; Option)
        {
            OptionMembers = " ",Invoice,Plain,Bare;
            OptionCaptionML = ENU = ' ,O1 en,O2 en,O3 en', NLB = ' ,O1 be,O2 be,O3 be', DEU = ' ,O1 de,O2 de,O3 de';
        }
        field(4; OptPlain; Option)
        {
            OptionMembers = " ",Invoice,Plain,Bare;
            OptionCaption = ' ,P1,P2,P3';
        }
        field(5; OptBare; Option)
        {
            OptionMembers = " ",Invoice,Plain,Bare;
        }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

codeunit 50205 "LT RLE Mode"
{
    SingleInstance = true;

    var
        Place: Text;
        LanguageId: Integer;

    procedure SetMode(NewPlace: Text; NewLanguageId: Integer)
    begin
        Place := NewPlace;
        LanguageId := NewLanguageId;
    end;

    procedure Is(Value: Text): Boolean
    begin
        exit(Place = Value);
    end;

    procedure GetLanguageId(): Integer
    begin
        exit(LanguageId);
    end;
}

report 50204 "LT RLE Rpt"
{
    UsageCategory = None;

    dataset
    {
        dataitem(Row; "LT RLE Row")
        {
            DataItemTableView = sorting("Entry No.");
            column(EnumF; Kind) { }
            column(EnumV; KindVar) { }
            column(EnumT; Format(Kind)) { }
            column(OptF; Opt) { }
            column(OptC; Opt) { OptionCaptionML = ENU = ' ,C1 en,C2 en,C3 en', NLB = ' ,C1 be,C2 be,C3 be', DEU = ' ,C1 de,C2 de,C3 de'; }
            column(OptP; OptPlain) { }
            column(OptB; OptBare) { }
            column(OptT; Format(Opt)) { }
            column(Cap; FieldCaption(Kind)) { }
            dataitem(Kid; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(EnumK; Row.Kind) { }
            }

            trigger OnAfterGetRecord()
            begin
                KindVar := Kind;
                if Mode.Is('row') then
                    CurrReport.Language := Mode.GetLanguageId();
                if Mode.Is('row then back') then
                    if "Entry No." = 1 then
                        CurrReport.Language := Mode.GetLanguageId()
                    else
                        CurrReport.Language := 1033;
            end;
        }
    }

    var
        Mode: Codeunit "LT RLE Mode";
        KindVar: Enum "LT RLE Kind";

    trigger OnInitReport()
    begin
        if Mode.Is('init') then
            CurrReport.Language := Mode.GetLanguageId();
    end;

    trigger OnPreReport()
    begin
        if Mode.Is('pre') then
            CurrReport.Language := Mode.GetLanguageId();
        if Mode.Is('global') then
            GlobalLanguage(Mode.GetLanguageId());
        if Mode.Is('session, report 1033') then
            CurrReport.Language := 1033;
    end;
}

codeunit 50206 "LT RLE Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Mode: Codeunit "LT RLE Mode";

    local procedure Initialize()
    var
        Row: Record "LT RLE Row";
    begin
        Row.DeleteAll(false);
        Seed(1, Enum::"LT RLE Kind"::Invoice);
        Seed(2, Enum::"LT RLE Kind"::Plain);
        Seed(3, Enum::"LT RLE Kind"::Bare);
        Seed(4, Enum::"LT RLE Kind"::" ");
    end;

    local procedure Seed(EntryNo: Integer; Kind: Enum "LT RLE Kind")
    var
        Row: Record "LT RLE Row";
    begin
        Row.Init();
        Row."Entry No." := EntryNo;
        Row.Kind := Kind;
        Row.Opt := Kind.AsInteger();
        Row.OptPlain := Kind.AsInteger();
        Row.OptBare := Kind.AsInteger();
        Row.Insert(false);
    end;

    local procedure Run(var Observer: Codeunit "Probe Observer"; Place: Text; LanguageId: Integer; Static: Boolean)
    var
        TempBlob: Codeunit "Temp Blob";
        Rpt: Report "LT RLE Rpt";
        OutS: OutStream;
        SessionLanguage: Integer;
        Saved: Boolean;
        ErrorText: Text;
    begin
        Initialize();
        Mode.SetMode(Place, LanguageId);
        TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
        SessionLanguage := GlobalLanguage();
        GlobalLanguage(1033);
        if Place in ['session', 'session, report 1033'] then
            GlobalLanguage(LanguageId);
        if Place = 'variable' then
            Rpt.Language := LanguageId;
        if Static then
            Saved := Report.SaveAs(Report::"LT RLE Rpt", '', ReportFormat::Xml, OutS)
        else
            Saved := Rpt.SaveAs('', ReportFormat::Xml, OutS);
        if not Saved then
            ErrorText := GetLastErrorText();
        GlobalLanguage(SessionLanguage);
        Mode.SetMode('', 0);
        Observer.Observe('saved', Format(Saved, 0, 9));
        if not Saved then
            Observer.Observe('error', ErrorText);
        ObserveDataset(Observer, TempBlob);
    end;

    // The columns of a row in one line, "<name>=<value>;...": the elements are <Column name="x">value</Column> or <Column name="x" />.
    local procedure ObserveDataset(var Observer: Codeunit "Probe Observer"; var TempBlob: Codeunit "Temp Blob")
    var
        InS: InStream;
        Line: Text;
        Raw: Text;
        RowText: Text;
        Langs: Text;
        RowNo: Integer;
    begin
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        while not InS.EOS() do begin
            InS.ReadText(Line);
            Raw += Line;
            Line := Line.Trim();
            if Line.StartsWith('<DataItem ') then
                Langs += Between(Line, 'language="', '"') + ' ';
            if Line.StartsWith('<Column name="') then begin
                if Line.StartsWith('<Column name="EnumF"') then begin
                    if RowNo > 0 then
                        Observer.Observe('r' + Format(RowNo), RowText);
                    RowNo += 1;
                    RowText := '';
                end;
                RowText += Between(Line, 'name="', '"') + '=' + Between(Line, '>', '</Column>') + ';';
            end;
        end;
        if RowNo > 0 then
            Observer.Observe('r' + Format(RowNo), RowText)
        else
            Observer.Observe('raw', CopyStr(Raw, 1, 1200));
        Observer.Observe('langs', Langs.TrimEnd());
    end;

    local procedure Between(Line: Text; StartMark: Text; EndMark: Text): Text
    var
        Rest: Text;
        EndPos: Integer;
    begin
        if not Line.Contains(StartMark) then
            exit('');
        Rest := Line.Substring(Line.IndexOf(StartMark) + StrLen(StartMark));
        EndPos := Rest.IndexOf(EndMark);
        if EndPos = 0 then
            exit(Rest);
        exit(CopyStr(Rest, 1, EndPos - 1));
    end;

    [Test]
    procedure EnumColumn_NoLanguage()
    // CLAIM: control: the session language is 1033 and the report sets nothing: the Enum and Option columns.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 'none', 1033, false);
        Observer.Finish();
    end;

    [Test]
    procedure EnumColumn_OnInitReport_2067()
    // CLAIM: CurrReport.Language is set to 2067 in OnInitReport (with captions): the Enum and Option columns.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 'init', 2067, false);
        Observer.Finish();
    end;

    [Test]
    procedure EnumColumn_OnInitReport_1031()
    // CLAIM: CurrReport.Language is set to 1031 in OnInitReport (with captions): the Enum and Option columns.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 'init', 1031, false);
        Observer.Finish();
    end;

    [Test]
    procedure EnumColumn_OnInitReport_1036()
    // CLAIM: CurrReport.Language is set to 1036 in OnInitReport (without a caption): the Enum and Option columns.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 'init', 1036, false);
        Observer.Finish();
    end;

    [Test]
    procedure EnumColumn_OnInitReport_1043()
    // CLAIM: CurrReport.Language is set to 1043 in OnInitReport (without a caption, NLB has one): the Enum and Option columns.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 'init', 1043, false);
        Observer.Finish();
    end;

    [Test]
    procedure EnumColumn_OnPreReport_2067()
    // CLAIM: CurrReport.Language is set to 2067 in OnPreReport (with captions): the Enum and Option columns.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 'pre', 2067, false);
        Observer.Finish();
    end;

    [Test]
    procedure EnumColumn_OnPreReport_1031()
    // CLAIM: CurrReport.Language is set to 1031 in OnPreReport (with captions): the Enum and Option columns.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 'pre', 1031, false);
        Observer.Finish();
    end;

    [Test]
    procedure EnumColumn_OnPreReport_1036()
    // CLAIM: CurrReport.Language is set to 1036 in OnPreReport (without a caption): the Enum and Option columns.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 'pre', 1036, false);
        Observer.Finish();
    end;

    [Test]
    procedure EnumColumn_OnPreReport_1043()
    // CLAIM: CurrReport.Language is set to 1043 in OnPreReport (without a caption, NLB has one): the Enum and Option columns.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 'pre', 1043, false);
        Observer.Finish();
    end;

    [Test]
    procedure EnumColumn_OnAfterGetRecord_2067()
    // CLAIM: CurrReport.Language is set to 2067 in OnAfterGetRecord of the parent data item (with captions): the Enum and Option columns.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 'row', 2067, false);
        Observer.Finish();
    end;

    [Test]
    procedure EnumColumn_OnAfterGetRecord_1031()
    // CLAIM: CurrReport.Language is set to 1031 in OnAfterGetRecord of the parent data item (with captions): the Enum and Option columns.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 'row', 1031, false);
        Observer.Finish();
    end;

    [Test]
    procedure EnumColumn_OnAfterGetRecord_1036()
    // CLAIM: CurrReport.Language is set to 1036 in OnAfterGetRecord of the parent data item (without a caption): the Enum and Option columns.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 'row', 1036, false);
        Observer.Finish();
    end;

    [Test]
    procedure EnumColumn_OnAfterGetRecord_1043()
    // CLAIM: CurrReport.Language is set to 1043 in OnAfterGetRecord of the parent data item (without a caption, NLB has one): the Enum and Option columns.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 'row', 1043, false);
        Observer.Finish();
    end;

    [Test]
    procedure EnumColumn_FirstRowOnly_2067()
    // CLAIM: CurrReport.Language is set to 2067 in OnAfterGetRecord of the first row, and to 1033 from the second row on (with captions): the Enum and Option columns.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 'row then back', 2067, false);
        Observer.Finish();
    end;

    [Test]
    procedure EnumColumn_FirstRowOnly_1031()
    // CLAIM: CurrReport.Language is set to 1031 in OnAfterGetRecord of the first row, and to 1033 from the second row on (with captions): the Enum and Option columns.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 'row then back', 1031, false);
        Observer.Finish();
    end;

    [Test]
    procedure EnumColumn_FirstRowOnly_1036()
    // CLAIM: CurrReport.Language is set to 1036 in OnAfterGetRecord of the first row, and to 1033 from the second row on (without a caption): the Enum and Option columns.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 'row then back', 1036, false);
        Observer.Finish();
    end;

    [Test]
    procedure EnumColumn_FirstRowOnly_1043()
    // CLAIM: CurrReport.Language is set to 1043 in OnAfterGetRecord of the first row, and to 1033 from the second row on (without a caption, NLB has one): the Enum and Option columns.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 'row then back', 1043, false);
        Observer.Finish();
    end;

    [Test]
    procedure EnumColumn_ReportVariable_2067()
    // CLAIM: Language of the report variable is set to 2067 before SaveAs (with captions): the Enum and Option columns.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 'variable', 2067, false);
        Observer.Finish();
    end;

    [Test]
    procedure EnumColumn_ReportVariable_1031()
    // CLAIM: Language of the report variable is set to 1031 before SaveAs (with captions): the Enum and Option columns.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 'variable', 1031, false);
        Observer.Finish();
    end;

    [Test]
    procedure EnumColumn_ReportVariable_1036()
    // CLAIM: Language of the report variable is set to 1036 before SaveAs (without a caption): the Enum and Option columns.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 'variable', 1036, false);
        Observer.Finish();
    end;

    [Test]
    procedure EnumColumn_ReportVariable_1043()
    // CLAIM: Language of the report variable is set to 1043 before SaveAs (without a caption, NLB has one): the Enum and Option columns.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 'variable', 1043, false);
        Observer.Finish();
    end;

    [Test]
    procedure EnumColumn_GlobalLanguageInReport_2067()
    // CLAIM: OnPreReport sets GlobalLanguage to 2067 (with captions): the Enum and Option columns.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 'global', 2067, false);
        Observer.Finish();
    end;

    [Test]
    procedure EnumColumn_GlobalLanguageInReport_1031()
    // CLAIM: OnPreReport sets GlobalLanguage to 1031 (with captions): the Enum and Option columns.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 'global', 1031, false);
        Observer.Finish();
    end;

    [Test]
    procedure EnumColumn_GlobalLanguageInReport_1036()
    // CLAIM: OnPreReport sets GlobalLanguage to 1036 (without a caption): the Enum and Option columns.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 'global', 1036, false);
        Observer.Finish();
    end;

    [Test]
    procedure EnumColumn_GlobalLanguageInReport_1043()
    // CLAIM: OnPreReport sets GlobalLanguage to 1043 (without a caption, NLB has one): the Enum and Option columns.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 'global', 1043, false);
        Observer.Finish();
    end;

    [Test]
    procedure EnumColumn_SessionOnly_2067()
    // CLAIM: GlobalLanguage is 2067 before SaveAs and the report sets nothing (with captions): the Enum and Option columns.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 'session', 2067, false);
        Observer.Finish();
    end;

    [Test]
    procedure EnumColumn_SessionOnly_1031()
    // CLAIM: GlobalLanguage is 1031 before SaveAs and the report sets nothing (with captions): the Enum and Option columns.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 'session', 1031, false);
        Observer.Finish();
    end;

    [Test]
    procedure EnumColumn_SessionOnly_1036()
    // CLAIM: GlobalLanguage is 1036 before SaveAs and the report sets nothing (without a caption): the Enum and Option columns.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 'session', 1036, false);
        Observer.Finish();
    end;

    [Test]
    procedure EnumColumn_SessionOnly_1043()
    // CLAIM: GlobalLanguage is 1043 before SaveAs and the report sets nothing (without a caption, NLB has one): the Enum and Option columns.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 'session', 1043, false);
        Observer.Finish();
    end;

    [Test]
    procedure EnumColumn_SessionButReport1033_2067()
    // CLAIM: GlobalLanguage is 2067 before SaveAs and OnPreReport sets CurrReport.Language to 1033 (with captions): the Enum and Option columns.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 'session, report 1033', 2067, false);
        Observer.Finish();
    end;

    [Test]
    procedure EnumColumn_SessionButReport1033_1031()
    // CLAIM: GlobalLanguage is 1031 before SaveAs and OnPreReport sets CurrReport.Language to 1033 (with captions): the Enum and Option columns.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 'session, report 1033', 1031, false);
        Observer.Finish();
    end;

    [Test]
    procedure EnumColumn_SessionButReport1033_1036()
    // CLAIM: GlobalLanguage is 1036 before SaveAs and OnPreReport sets CurrReport.Language to 1033 (without a caption): the Enum and Option columns.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 'session, report 1033', 1036, false);
        Observer.Finish();
    end;

    [Test]
    procedure EnumColumn_SessionButReport1033_1043()
    // CLAIM: GlobalLanguage is 1043 before SaveAs and OnPreReport sets CurrReport.Language to 1033 (without a caption, NLB has one): the Enum and Option columns.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 'session, report 1033', 1043, false);
        Observer.Finish();
    end;

    [Test]
    procedure EnumColumn_OnPreReport_2067_StaticSaveAs()
    // CLAIM: CurrReport.Language is set to 2067 in OnPreReport (with captions), started by the static Report.SaveAs: the Enum and Option columns.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 'pre', 2067, true);
        Observer.Finish();
    end;

    [Test]
    procedure EnumColumn_OnPreReport_1031_StaticSaveAs()
    // CLAIM: CurrReport.Language is set to 1031 in OnPreReport (with captions), started by the static Report.SaveAs: the Enum and Option columns.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 'pre', 1031, true);
        Observer.Finish();
    end;
}
