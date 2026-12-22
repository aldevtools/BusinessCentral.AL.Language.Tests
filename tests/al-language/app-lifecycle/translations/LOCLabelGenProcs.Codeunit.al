// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-work-with-translation-files
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-maxlength-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), own objects 76280-76294 (LOC LabelGen ...), Translations/AL Language Coverage
//   Tests.da-DK.xlf (its units for this file's labels); codeunit 61123 "LOC LabelGen Lang" of AL Language XApp C with its da-DK,
//   de-DE and nl-NL units; this app's de-DE file has no unit for these Labels, so its tests under 1031 keep reading the base
//   text.
// Probe (al-runner issue 10099; the general rule asked for in the review of AL Runner pull request 10174): LabelMaxLengthShapesDa.al
//   measures a translated Label with MaxLength in seven shapes; under 1030 BC cuts the target to MaxLength in every one, counting
//   UTF-16 units. This file measures the rest of the area, each cell read under GlobalLanguage 1030 (Danish), 1031 (German) and 1033
//   (English) as '<value>|<StrLen>'. Unless noted: MaxLength 3, a unit with maxwidth 3 and the Danish target 'Abcdef'.
//   - declarations: a global of a Subtype = Test codeunit; a local of a local procedure, an internal procedure, OnRun and a
//     procedure with an attribute; a global of a Temporary table and a local of a table procedure; a global of a Card page with a
//     SourceTable, a List page, a CardPart page and a page with no PageType; a global of a report, an xmlport and a query; a global
//     of a table extension, a page extension and a report extension;
//   - maxwidth and target together: a table Label whose unit has no maxwidth; a local Label whose unit has no maxwidth; a page Label
//     whose unit has maxwidth 10; a table Label with the target 'Ab' + U+1F600 + 'cd';
//   - counting: the target 'Ab' + U+1F600 (3 characters, 4 UTF-16 units) and U+1F600 + 'abcd', MaxLength 3; these cells also
//     record the UTF-16 code units, because Probe Observer writes a surrogate code unit as the text \uXXXX;
//   - language: a codeunit Label of AL Language XApp C with a unit in that app's da-DK file ('Abcdef'), de-DE file ('Ghijkl') and
//     nl-NL file ('Mnopqr'); the nl-NL unit is read under 1043 (Dutch) and 1033 by LabelGen_ThirdTranslationFile.
// Facts (measured by the corpus CI on 27.5, 28.5 and 29.0, the same on all three):
//   - Under 1030, every declaration cell, the cells without maxwidth and the page Label with maxwidth 10 read 'Abc' (3): BC cuts
//     the translated target to MaxLength whatever the declaration and the unit's maxwidth.
//   - BC counts UTF-16 code units: 'Ab' + U+1F600 (+ 'cd') becomes 'Ab' and a lone high surrogate (units 65,98,55357), and
//     U+1F600 + 'abcd' becomes U+1F600 + 'a' (units 55357,56832,97), StrLen 3 each. Probe Observer writes each surrogate code
//     unit as the text \uXXXX, so those values are asserted in that form.
//   - Under 1031 (no unit for these Labels) and 1033 every Label returns its source text.
//   - The language cell (LabelGen_SecondTranslationFile): its Label lives in AL Language XApp C, with that app's da-DK, de-DE and
//     nl-NL units; this app's de-DE file has no unit for that Label. It reads 'Abc|3', 'Ghi|3' and 'Lg|2' under 1030, 1031
//     and 1033, and
//     LabelGen_ThirdTranslationFile reads 'Mno|3' and 'Lg|2' under 1043 and 1033: the de-DE and nl-NL targets are cut to
//     MaxLength too.
//   - Under 1031 and 1033 the two counting cells read the source texts and their UTF-16 units ('67,97' and '67,108').
//   All 25 cells are asserted on every version, with no version guard.
// BC versions: 27, 28, 29 by CI

// local object: a table with a global Label (unit without maxwidth), a Label with a non-BMP target, and a procedure with a local Label.
table 76280 "LOC LabelGen Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Value; Text[50]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    var
        TableNoWidthLbl: Label 'Tn', MaxLength = 3;
        TableNonBmpLbl: Label 'Tb', MaxLength = 3;

    procedure TableNoWidth(): Text
    begin
        exit(TableNoWidthLbl);
    end;

    procedure TableNonBmp(): Text
    begin
        exit(TableNonBmpLbl);
    end;

    procedure TableProcLocal(): Text
    var
        TableProcLocalLbl: Label 'Tp', MaxLength = 3;
    begin
        exit(TableProcLocalLbl);
    end;
}

// local object: a Temporary table with a global Label.
table 76281 "LOC LabelGen Temp"
{
    TableType = Temporary;
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    var
        TempTableLbl: Label 'Tt', MaxLength = 3;

    procedure TempTable(): Text
    begin
        exit(TempTableLbl);
    end;
}

// local object: a table extension with a global Label.
tableextension 76282 "LOC LabelGen Row Ext" extends "LOC LabelGen Row"
{
    var
        TableExtLbl: Label 'Te', MaxLength = 3;

    procedure TableExt(): Text
    begin
        exit(TableExtLbl);
    end;
}

// local object: a Card page with a SourceTable, with a global Label and a Label whose unit has maxwidth 10.
page 76283 "LOC LabelGen Card"
{
    PageType = Card;
    SourceTable = "LOC LabelGen Row";
    UsageCategory = None;

    var
        CardLbl: Label 'Pc', MaxLength = 3;
        CardWideLbl: Label 'Pw', MaxLength = 3;

    procedure CardText(): Text
    begin
        exit(CardLbl);
    end;

    procedure CardWide(): Text
    begin
        exit(CardWideLbl);
    end;
}

// local object: a List page with a global Label.
page 76284 "LOC LabelGen List"
{
    PageType = List;
    SourceTable = "LOC LabelGen Row";
    UsageCategory = None;

    var
        ListLbl: Label 'Pl', MaxLength = 3;

    procedure ListText(): Text
    begin
        exit(ListLbl);
    end;
}

// local object: a CardPart page with a global Label.
page 76285 "LOC LabelGen Part"
{
    PageType = CardPart;
    SourceTable = "LOC LabelGen Row";

    var
        PartLbl: Label 'Pp', MaxLength = 3;

    procedure PartText(): Text
    begin
        exit(PartLbl);
    end;
}

// local object: a page with no PageType property and no SourceTable, with a global Label.
page 76286 "LOC LabelGen Plain"
{
    UsageCategory = None;

    var
        PlainLbl: Label 'Pn', MaxLength = 3;

    procedure PlainText(): Text
    begin
        exit(PlainLbl);
    end;
}

// local object: a page extension with a global Label.
pageextension 76287 "LOC LabelGen Card Ext" extends "LOC LabelGen Card"
{
    var
        PageExtLbl: Label 'Pe', MaxLength = 3;

    procedure PageExt(): Text
    begin
        exit(PageExtLbl);
    end;
}

// local object: a processing-only report with a global Label; the test only calls its procedure.
report 76288 "LOC LabelGen Report"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(Int; Integer)
        {
            DataItemTableView = where(Number = const(1));
        }
    }

    var
        ReportLbl: Label 'Rp', MaxLength = 3;

    procedure ReportText(): Text
    begin
        exit(ReportLbl);
    end;
}

// local object: a report extension with a global Label.
reportextension 76289 "LOC LabelGen Report Ext" extends "LOC LabelGen Report"
{
    var
        ReportExtLbl: Label 'Re', MaxLength = 3;

    procedure ReportExt(): Text
    begin
        exit(ReportExtLbl);
    end;
}

// local object: an xmlport with a global Label; the test only calls its procedure.
xmlport 76290 "LOC LabelGen XmlPort"
{
    schema
    {
        textelement(Root)
        {
            tableelement(Row; "LOC LabelGen Row")
            {
                fieldelement(Id; Row.Id) { }
            }
        }
    }

    var
        XmlPortLbl: Label 'Xp', MaxLength = 3;

    procedure XmlPortText(): Text
    begin
        exit(XmlPortLbl);
    end;
}

// local object: a query with a global Label; the test only calls its procedure.
query 76291 "LOC LabelGen Query"
{
    elements
    {
        dataitem(Row; "LOC LabelGen Row")
        {
            column(Id; Id) { }
        }
    }

    var
        QueryLbl: Label 'Qy', MaxLength = 3;

    procedure QueryText(): Text
    begin
        exit(QueryLbl);
    end;
}

// local object: Labels local to a local procedure, an internal procedure and a procedure with an attribute, and the counting Labels.
codeunit 76292 "LOC LabelGen Procs"
{
    var
        CountAbLbl: Label 'Ca', MaxLength = 3;
        CountLeadLbl: Label 'Cl', MaxLength = 3;

    procedure ViaLocalProcedure(): Text
    begin
        exit(LocalProcedureLabel());
    end;

    local procedure LocalProcedureLabel(): Text
    var
        LocalProcLbl: Label 'Lp', MaxLength = 3;
    begin
        exit(LocalProcLbl);
    end;

    internal procedure InternalProcedureLabel(): Text
    var
        InternalProcLbl: Label 'Ip', MaxLength = 3;
    begin
        exit(InternalProcLbl);
    end;

    [NonDebuggable]
    procedure AttributeProcedureLabel(): Text
    var
        AttributeProcLbl: Label 'Ap', MaxLength = 3;
    begin
        exit(AttributeProcLbl);
    end;

    procedure LocalNoWidth(): Text
    var
        LocalNoWidthLbl: Label 'Ln', MaxLength = 3;
    begin
        exit(LocalNoWidthLbl);
    end;

    procedure CountAb(): Text
    begin
        exit(CountAbLbl);
    end;

    procedure CountLead(): Text
    begin
        exit(CountLeadLbl);
    end;

}

// local object: OnRun writes its local Label into the record it gets.
codeunit 76293 "LOC LabelGen OnRun"
{
    TableNo = "LOC LabelGen Row";

    trigger OnRun()
    var
        OnRunLbl: Label 'Or', MaxLength = 3;
    begin
        Rec.Value := OnRunLbl;
    end;
}

codeunit 76294 "LOC LabelGen Tests"
{
    Subtype = Test;

    var
        TestGlobalLbl: Label 'Tg', MaxLength = 3;

    // Each test starts in English with empty tables, so a test that failed before it restored the language cannot leave the next
    // one in another language.
    local procedure Initialize()
    var
        Row: Record "LOC LabelGen Row";
    begin
        GlobalLanguage(1033);
        Row.DeleteAll();
    end;

    local procedure Reading(Value: Text): Text
    begin
        exit(Value + '|' + Format(StrLen(Value)));
    end;

    // The UTF-16 code units of the value, as decimal numbers separated by commas.
    local procedure Units(Value: Text): Text
    var
        I: Integer;
        Code: Integer;
        Result: Text;
    begin
        for I := 1 to StrLen(Value) do begin
            Code := Value[I];
            if I > 1 then
                Result += ',';
            Result += Format(Code);
        end;
        exit(Result);
    end;

    local procedure Languages(var Lang: List of [Integer])
    begin
        Lang.Add(1030);
        Lang.Add(1031);
        Lang.Add(1033);
    end;

    local procedure Prefix(Language: Integer): Text
    begin
        exit('l' + Format(Language) + '_');
    end;

    // Reads one cell under each language: Which selects the Label; WithUnits adds the UTF-16 code units.
    local procedure ReadCell(var Observer: Codeunit "Probe Observer"; Name: Text; Which: Integer; WithUnits: Boolean)
    var
        Lang: List of [Integer];
    begin
        Languages(Lang);
        ReadCellIn(Observer, Name, Which, WithUnits, Lang);
    end;

    // Reads one cell under each language of Lang, in that order, and restores the language it found.
    local procedure ReadCellIn(var Observer: Codeunit "Probe Observer"; Name: Text; Which: Integer; WithUnits: Boolean;
        Lang: List of [Integer])
    var
        Original: Integer;
        Language: Integer;
        Value: Text;
    begin
        Original := GlobalLanguage();
        foreach Language in Lang do begin
            GlobalLanguage(Language);
            Value := LabelText(Which);
            Observer.Observe(Prefix(Language) + Name, Reading(Value));
            if WithUnits then
                Observer.Observe(Prefix(Language) + Name + '_units', Units(Value));
        end;
        GlobalLanguage(Original);
    end;

    local procedure LabelText(Which: Integer): Text
    var
        Row: Record "LOC LabelGen Row";
        TempRow: Record "LOC LabelGen Row" temporary;
        TempTable: Record "LOC LabelGen Temp";
        Procs: Codeunit "LOC LabelGen Procs";
        CardPage: Page "LOC LabelGen Card";
        ListPage: Page "LOC LabelGen List";
        PartPage: Page "LOC LabelGen Part";
        PlainPage: Page "LOC LabelGen Plain";
        Rep: Report "LOC LabelGen Report";
        Port: XmlPort "LOC LabelGen XmlPort";
        Qry: Query "LOC LabelGen Query";
        LangLabels: Codeunit "LOC LabelGen Lang";
    begin
        case Which of
            1:
                exit(TestGlobalLbl);
            2:
                exit(Procs.ViaLocalProcedure());
            3:
                exit(Procs.InternalProcedureLabel());
            4:
                begin
                    Codeunit.Run(Codeunit::"LOC LabelGen OnRun", TempRow);
                    exit(TempRow.Value);
                end;
            5:
                exit(Procs.AttributeProcedureLabel());
            6:
                exit(TempTable.TempTable());
            7:
                exit(Row.TableProcLocal());
            8:
                exit(CardPage.CardText());
            9:
                exit(ListPage.ListText());
            10:
                exit(PartPage.PartText());
            11:
                exit(PlainPage.PlainText());
            12:
                exit(Rep.ReportText());
            13:
                exit(Port.XmlPortText());
            14:
                exit(Qry.QueryText());
            15:
                exit(Row.TableExt());
            16:
                exit(CardPage.PageExt());
            17:
                exit(Rep.ReportExt());
            18:
                exit(Row.TableNoWidth());
            19:
                exit(Procs.LocalNoWidth());
            20:
                exit(CardPage.CardWide());
            21:
                exit(Row.TableNonBmp());
            22:
                exit(Procs.CountAb());
            23:
                exit(Procs.CountLead());
            24:
                exit(LangLabels.Language());
        end;
    end;

    [Test]
    procedure LabelGen_TestCodeunitGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ReadCell(Observer, 'test_codeunit_global', 1, false);
        Observer.Expect('l1030_test_codeunit_global', 'Abc|3');
        Observer.Expect('l1031_test_codeunit_global', 'Tg|2');
        Observer.Expect('l1033_test_codeunit_global', 'Tg|2');
        Observer.Verify();
    end;

    [Test]
    procedure LabelGen_LocalOfLocalProcedure()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ReadCell(Observer, 'local_procedure', 2, false);
        Observer.Expect('l1030_local_procedure', 'Abc|3');
        Observer.Expect('l1031_local_procedure', 'Lp|2');
        Observer.Expect('l1033_local_procedure', 'Lp|2');
        Observer.Verify();
    end;

    [Test]
    procedure LabelGen_LocalOfInternalProcedure()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ReadCell(Observer, 'internal_procedure', 3, false);
        Observer.Expect('l1030_internal_procedure', 'Abc|3');
        Observer.Expect('l1031_internal_procedure', 'Ip|2');
        Observer.Expect('l1033_internal_procedure', 'Ip|2');
        Observer.Verify();
    end;

    [Test]
    procedure LabelGen_LocalOfOnRun()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ReadCell(Observer, 'onrun', 4, false);
        Observer.Expect('l1030_onrun', 'Abc|3');
        Observer.Expect('l1031_onrun', 'Or|2');
        Observer.Expect('l1033_onrun', 'Or|2');
        Observer.Verify();
    end;

    [Test]
    procedure LabelGen_LocalOfAttributeProcedure()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ReadCell(Observer, 'attribute_procedure', 5, false);
        Observer.Expect('l1030_attribute_procedure', 'Abc|3');
        Observer.Expect('l1031_attribute_procedure', 'Ap|2');
        Observer.Expect('l1033_attribute_procedure', 'Ap|2');
        Observer.Verify();
    end;

    [Test]
    procedure LabelGen_TemporaryTableGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ReadCell(Observer, 'temporary_table', 6, false);
        Observer.Expect('l1030_temporary_table', 'Abc|3');
        Observer.Expect('l1031_temporary_table', 'Tt|2');
        Observer.Expect('l1033_temporary_table', 'Tt|2');
        Observer.Verify();
    end;

    [Test]
    procedure LabelGen_LocalOfTableProcedure()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ReadCell(Observer, 'table_procedure_local', 7, false);
        Observer.Expect('l1030_table_procedure_local', 'Abc|3');
        Observer.Expect('l1031_table_procedure_local', 'Tp|2');
        Observer.Expect('l1033_table_procedure_local', 'Tp|2');
        Observer.Verify();
    end;

    [Test]
    procedure LabelGen_CardPageWithSourceTable()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ReadCell(Observer, 'card_page', 8, false);
        Observer.Expect('l1030_card_page', 'Abc|3');
        Observer.Expect('l1031_card_page', 'Pc|2');
        Observer.Expect('l1033_card_page', 'Pc|2');
        Observer.Verify();
    end;

    [Test]
    procedure LabelGen_ListPage()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ReadCell(Observer, 'list_page', 9, false);
        Observer.Expect('l1030_list_page', 'Abc|3');
        Observer.Expect('l1031_list_page', 'Pl|2');
        Observer.Expect('l1033_list_page', 'Pl|2');
        Observer.Verify();
    end;

    [Test]
    procedure LabelGen_CardPartPage()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ReadCell(Observer, 'cardpart_page', 10, false);
        Observer.Expect('l1030_cardpart_page', 'Abc|3');
        Observer.Expect('l1031_cardpart_page', 'Pp|2');
        Observer.Expect('l1033_cardpart_page', 'Pp|2');
        Observer.Verify();
    end;

    [Test]
    procedure LabelGen_PageWithoutPageType()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ReadCell(Observer, 'page_no_pagetype', 11, false);
        Observer.Expect('l1030_page_no_pagetype', 'Abc|3');
        Observer.Expect('l1031_page_no_pagetype', 'Pn|2');
        Observer.Expect('l1033_page_no_pagetype', 'Pn|2');
        Observer.Verify();
    end;

    [Test]
    procedure LabelGen_ReportGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ReadCell(Observer, 'report', 12, false);
        Observer.Expect('l1030_report', 'Abc|3');
        Observer.Expect('l1031_report', 'Rp|2');
        Observer.Expect('l1033_report', 'Rp|2');
        Observer.Verify();
    end;

    [Test]
    procedure LabelGen_XmlPortGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ReadCell(Observer, 'xmlport', 13, false);
        Observer.Expect('l1030_xmlport', 'Abc|3');
        Observer.Expect('l1031_xmlport', 'Xp|2');
        Observer.Expect('l1033_xmlport', 'Xp|2');
        Observer.Verify();
    end;

    [Test]
    procedure LabelGen_QueryGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ReadCell(Observer, 'query', 14, false);
        Observer.Expect('l1030_query', 'Abc|3');
        Observer.Expect('l1031_query', 'Qy|2');
        Observer.Expect('l1033_query', 'Qy|2');
        Observer.Verify();
    end;

    [Test]
    procedure LabelGen_TableExtensionGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ReadCell(Observer, 'table_extension', 15, false);
        Observer.Expect('l1030_table_extension', 'Abc|3');
        Observer.Expect('l1031_table_extension', 'Te|2');
        Observer.Expect('l1033_table_extension', 'Te|2');
        Observer.Verify();
    end;

    [Test]
    procedure LabelGen_PageExtensionGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ReadCell(Observer, 'page_extension', 16, false);
        Observer.Expect('l1030_page_extension', 'Abc|3');
        Observer.Expect('l1031_page_extension', 'Pe|2');
        Observer.Expect('l1033_page_extension', 'Pe|2');
        Observer.Verify();
    end;

    [Test]
    procedure LabelGen_ReportExtensionGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ReadCell(Observer, 'report_extension', 17, false);
        Observer.Expect('l1030_report_extension', 'Abc|3');
        Observer.Expect('l1031_report_extension', 'Re|2');
        Observer.Expect('l1033_report_extension', 'Re|2');
        Observer.Verify();
    end;

    [Test]
    procedure LabelGen_TableLabelWithoutMaxWidth()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ReadCell(Observer, 'table_no_maxwidth', 18, false);
        Observer.Expect('l1030_table_no_maxwidth', 'Abc|3');
        Observer.Expect('l1031_table_no_maxwidth', 'Tn|2');
        Observer.Expect('l1033_table_no_maxwidth', 'Tn|2');
        Observer.Verify();
    end;

    [Test]
    procedure LabelGen_LocalLabelWithoutMaxWidth()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ReadCell(Observer, 'local_no_maxwidth', 19, false);
        Observer.Expect('l1030_local_no_maxwidth', 'Abc|3');
        Observer.Expect('l1031_local_no_maxwidth', 'Ln|2');
        Observer.Expect('l1033_local_no_maxwidth', 'Ln|2');
        Observer.Verify();
    end;

    [Test]
    procedure LabelGen_PageLabelMaxWidthTen()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ReadCell(Observer, 'page_maxwidth_ten', 20, false);
        Observer.Expect('l1030_page_maxwidth_ten', 'Abc|3');
        Observer.Expect('l1031_page_maxwidth_ten', 'Pw|2');
        Observer.Expect('l1033_page_maxwidth_ten', 'Pw|2');
        Observer.Verify();
    end;

    [Test]
    procedure LabelGen_TableLabelNonBmpTarget()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ReadCell(Observer, 'table_non_bmp', 21, true);
        Observer.Expect('l1030_table_non_bmp', 'Ab\uD83D|3');
        Observer.Expect('l1030_table_non_bmp_units', '65,98,55357');
        Observer.Expect('l1031_table_non_bmp', 'Tb|2');
        Observer.Expect('l1031_table_non_bmp_units', '84,98');
        Observer.Expect('l1033_table_non_bmp', 'Tb|2');
        Observer.Expect('l1033_table_non_bmp_units', '84,98');
        Observer.Verify();
    end;

    [Test]
    procedure LabelGen_CountThreeCharsFourUnits()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ReadCell(Observer, 'count_ab_smiley', 22, true);
        Observer.Expect('l1030_count_ab_smiley', 'Ab\uD83D|3');
        Observer.Expect('l1030_count_ab_smiley_units', '65,98,55357');
        Observer.Expect('l1031_count_ab_smiley', 'Ca|2');
        Observer.Expect('l1031_count_ab_smiley_units', '67,97');
        Observer.Expect('l1033_count_ab_smiley', 'Ca|2');
        Observer.Expect('l1033_count_ab_smiley_units', '67,97');
        Observer.Verify();
    end;

    [Test]
    procedure LabelGen_CountLeadingNonBmp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ReadCell(Observer, 'count_smiley_abcd', 23, true);
        Observer.Expect('l1030_count_smiley_abcd', '\uD83D\uDE00a|3');
        Observer.Expect('l1030_count_smiley_abcd_units', '55357,56832,97');
        Observer.Expect('l1031_count_smiley_abcd', 'Cl|2');
        Observer.Expect('l1031_count_smiley_abcd_units', '67,108');
        Observer.Expect('l1033_count_smiley_abcd', 'Cl|2');
        Observer.Expect('l1033_count_smiley_abcd_units', '67,108');
        Observer.Verify();
    end;

    [Test]
    procedure LabelGen_SecondTranslationFile()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ReadCell(Observer, 'second_language', 24, false);
        Observer.Expect('l1030_second_language', 'Abc|3');
        Observer.Expect('l1031_second_language', 'Ghi|3');
        Observer.Expect('l1033_second_language', 'Lg|2');
        Observer.Verify();
    end;

    // The same Label with a third translation file of AL Language XApp C: its nl-NL unit ('Mnopqr'), read under 1043 (Dutch), then
    // under 1033.
    [Test]
    procedure LabelGen_ThirdTranslationFile()
    var
        Observer: Codeunit "Probe Observer";
        Lang: List of [Integer];
    begin
        Initialize();
        Lang.Add(1043);
        Lang.Add(1033);
        ReadCellIn(Observer, 'third_language', 24, false, Lang);
        Observer.Expect('l1043_third_language', 'Mno|3');
        Observer.Expect('l1033_third_language', 'Lg|2');
        Observer.Verify();
    end;
}
