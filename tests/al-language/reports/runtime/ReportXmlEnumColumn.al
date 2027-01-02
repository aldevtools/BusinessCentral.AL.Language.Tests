// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/reportinstance-saveas-method
// Scope: in-scope
// Fixtures used: Assert (60021); Temp Blob (System Application); own enum, enum extension, table, table extension, reports,
//   report extension and codeunit 59770 - 59775 and 59791 - 59793.
// local object: the sources the report columns are written with are what the tests measure.
// Probe (al-runner issue 12813): which text a column holding an enum value writes in the dataset of Report.SaveAs with ReportFormat::Xml.
// Observed (BC 28.5): the caption only when the column is a field of its own data item (Cat, Row.Cat) or a Format(...) text.
//   Every other source writes the member name: a global variable, an array element, a procedure result, a ternary, an Enum::Value
//   literal, a field of a global or temporary record, a parenthesized field, a parent field written in a child data item.
//   A value no member has writes its number. An Option column writes what Format writes only as a field of its own data item.
//   A procedure of the item's table is a procedure result, with and without parentheses. A column of a report extension, also of
//   a data item it adds, follows the same rule. A blank or empty member name is written as it is.
// Not measured: formats other than Xml, translation files.
// BC versions: 27, 28, 29

enum 59770 "LT RXE Cat"
{
    Extensible = true;

    value(0; Zero) { Caption = 'Zero cap'; }
    value(1; One) { Caption = 'enum-one'; }
    value(2; Blank) { Caption = ' '; }
    value(3; Empty) { Caption = ''; }
    value(4; NoCap) { }
    value(5; "A<B & C") { Caption = 'special'; }
    value(6; " ") { Caption = 'space-name'; }
    value(7; "") { Caption = 'none-name'; }
    value(8; "  ") { }
}

enumextension 59771 "LT RXE Cat Ext" extends "LT RXE Cat"
{
    value(59771; ExtVal) { Caption = 'Ext cap'; }
}

table 59772 "LT RXE Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Cat; Enum "LT RXE Cat") { }
        field(3; Kind; Option)
        {
            OptionMembers = Alpha,Beta,"Two Words",Delta;
            OptionCaption = 'alpha-cap,enum-beta, ,';
        }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    procedure GetCat(): Enum "LT RXE Cat"
    begin
        exit(Cat);
    end;
}

tableextension 59793 "LT RXE Row Ext" extends "LT RXE Row"
{
    fields
    {
        field(59793; ExtCat; Enum "LT RXE Cat") { }
    }
}

report 59791 "LT RXE Owner"
{
    UsageCategory = None;

    dataset
    {
        dataitem(Row; "LT RXE Row")
        {
            DataItemTableView = where(Id = filter(2 | 4 | 8));
            column(TPr; Row.GetCat) { }
            column(TPrBare; GetCat) { }
            column(TPrCall; Row.GetCat()) { }
            column(Upper; ROW.CAT) { }
            column(ExtF; Row.ExtCat) { }
            column(ExtBare; ExtCat) { }
            column(NoneName; GNone) { }
            column(TwoSpaces; GTwo) { }

            trigger OnAfterGetRecord()
            begin
                GNone := Enum::"LT RXE Cat".FromInteger(7);
                GTwo := Enum::"LT RXE Cat".FromInteger(8);
                GEnum := Cat;
            end;
        }
    }

    var
        GNone: Enum "LT RXE Cat";
        GTwo: Enum "LT RXE Cat";

    protected var
        GEnum: Enum "LT RXE Cat";
}

reportextension 59792 "LT RXE Owner Ext" extends "LT RXE Owner"
{
    dataset
    {
        add(Row)
        {
            column(XOwn; Cat) { }
            column(XOwnQ; Row.Cat) { }
            column(XExtF; Row.ExtCat) { }
            column(XVar; XEnum) { }
            column(XBase; GEnum) { }
            column(XTPr; Row.GetCat) { }
            column(XPr; GetX()) { }
            column(XFmt; Format(Cat)) { }
            column(XLit; "LT RXE Cat"::One) { }
            column(XOpt; Kind) { }
            column(XOptV; XOption) { }
        }
        addlast(Row)
        {
            dataitem(XChild; "LT RXE Row")
            {
                DataItemTableView = sorting(Id);
                DataItemLink = Id = field(Id);
                column(COwn; Cat) { }
                column(COwnQ; XChild.Cat) { }
                column(CPar; Row.Cat) { }
                column(CVar; XEnum) { }
                column(CTPr; XChild.GetCat) { }
            }
        }

        modify(Row)
        {
            trigger OnAfterAfterGetRecord()
            begin
                XEnum := Cat;
                XOption := Kind;
            end;
        }
    }

    local procedure GetX(): Enum "LT RXE Cat"
    begin
        exit(XEnum);
    end;

    var
        XEnum: Enum "LT RXE Cat";
        XOption: Option Alpha,Beta,"Two Words",Delta;
}

report 59773 "LT RXE Cells"
{
    UsageCategory = None;

    dataset
    {
        dataitem(Row; "LT RXE Row")
        {
            column(Id; Id) { }
            column(VarEnum; GEnum) { }
            column(ArrEnum; GArr[1]) { }
            column(ProcEnum; GetEnum()) { }
            column(TernEnum; Row.Id > 0 ? GEnum : GEnum) { }
            column(LitEnum; "LT RXE Cat"::One) { }
            column(RecEnum; Cat) { }
            column(QualEnum; Row.Cat) { }
            column(GRecEnum; GRec.Cat) { }
            column(TmpEnum; TmpRec.Cat) { }
            column(FmtVarEnum; Format(GEnum)) { }
            column(FmtRecEnum; Format(Cat)) { }
            column(VarOpt; GOpt) { }
            column(RecOpt; Kind) { }
            column(GRecOpt; GRec.Kind) { }

            trigger OnAfterGetRecord()
            begin
                GEnum := Cat;
                GArr[1] := Cat;
                GOpt := Kind;
                GRec := Row;
                TmpRec := Row;
            end;
        }
    }

    local procedure GetEnum(): Enum "LT RXE Cat"
    begin
        exit(GEnum);
    end;

    var
        GEnum: Enum "LT RXE Cat";
        GArr: array[2] of Enum "LT RXE Cat";
        GOpt: Option Alpha,Beta,"Two Words",Delta;
        GRec: Record "LT RXE Row";
        TmpRec: Record "LT RXE Row" temporary;
}

report 59774 "LT RXE More"
{
    UsageCategory = None;

    dataset
    {
        dataitem(Row; "LT RXE Row")
        {
            DataItemTableView = where(Id = filter(2 | 8 | 9));
            column(Id; Id) { }
            column(VEn; GEnum) { }
            column(REn; Cat) { }
            column(FEn; Format(GEnum)) { }
            column(VOp; GOpt) { }
            column(ROp; Kind) { }
            column(PaEn; (Cat)) { }
            column(TeFld; Id > 0 ? Cat : Cat) { }
            column(PrFld; GetField()) { }

            dataitem(Child; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(ParEn; Row.Cat) { }
                column(ParOp; Row.Kind) { }
            }

            trigger OnAfterGetRecord()
            begin
                GEnum := Cat;
                GOpt := Kind;
            end;
        }
    }

    local procedure GetField(): Enum "LT RXE Cat"
    begin
        exit(Row.Cat);
    end;

    var
        GEnum: Enum "LT RXE Cat";
        GOpt: Option Alpha,Beta,"Two Words",Delta;
}

codeunit 59775 "LT RXE Column Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Names: Label 'Zero,One,Blank,Empty,NoCap,A&lt;B &amp; C, ,ExtVal,99', Locked = true;
        Captions: Label 'Zero cap,enum-one, ,,NoCap,special,space-name,Ext cap,99', Locked = true;

    local procedure Seed()
    var
        Row: Record "LT RXE Row";
        RecRef: RecordRef;
    begin
        Row.DeleteAll();
        Ins(1, "LT RXE Cat"::Zero, 0);
        Ins(2, "LT RXE Cat"::One, 1);
        Ins(3, "LT RXE Cat"::Blank, 2);
        Ins(4, "LT RXE Cat"::Empty, 3);
        Ins(5, "LT RXE Cat"::NoCap, 0);
        Ins(6, "LT RXE Cat"::"A<B & C", 1);
        Ins(7, "LT RXE Cat"::" ", 2);
        Ins(8, "LT RXE Cat"::ExtVal, 3);
        Ins(9, "LT RXE Cat"::Zero, 0);
        Row.Get(9);
        RecRef.GetTable(Row);
        RecRef.Field(2).Value := 99;
        RecRef.Field(3).Value := 99;
        RecRef.Modify();
    end;

    local procedure Ins(Id: Integer; Cat: Enum "LT RXE Cat"; Kind: Integer)
    var
        Row: Record "LT RXE Row";
    begin
        Row.Id := Id;
        Row.Cat := Cat;
        Row.ExtCat := Cat;
        Row.Kind := Kind;
        Row.Insert();
    end;

    local procedure Save(ReportId: Integer) Xml: Text
    var
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
        InStr: InStream;
    begin
        TempBlob.CreateOutStream(OutStr, TextEncoding::UTF8);
        Report.SaveAs(ReportId, '', ReportFormat::Xml, OutStr);
        TempBlob.CreateInStream(InStr, TextEncoding::UTF8);
        exit(ReadAll(InStr));
    end;

    local procedure ReadAll(InStr: InStream) Xml: Text
    var
        Line: Text;
        Lf: Text[1];
    begin
        Lf[1] := 10;
        while not InStr.EOS() do begin
            InStr.ReadText(Line);
            Xml += Line.Trim() + Lf;
        end;
    end;

    // The values of one column, every row in dataset order, joined by commas.
    local procedure Values(Xml: Text; Name: Text) Result: Text
    var
        Line: Text;
        Lf: Text[1];
        Head: Text;
        Count: Integer;
    begin
        Lf[1] := 10;
        Head := '<Column name="' + Name + '">';
        foreach Line in Xml.Split(Lf) do
            if Line.StartsWith(Head) then begin
                Line := Line.Substring(StrLen(Head) + 1);
                if Count > 0 then
                    Result += ',';
                Result += Line.Substring(1, Line.IndexOf('</Column>') - 1);
                Count += 1;
            end;
    end;

    [Test]
    procedure VariableSourcesWriteTheMemberName()
    var
        Xml: Text;
    begin
        Seed();
        Xml := Save(Report::"LT RXE Cells");
        Assert.AreEqual(Names, Values(Xml, 'VarEnum'), 'global variable');
        Assert.AreEqual(Names, Values(Xml, 'ArrEnum'), 'array element');
        Assert.AreEqual(Names, Values(Xml, 'ProcEnum'), 'procedure result');
        Assert.AreEqual(Names, Values(Xml, 'TernEnum'), 'ternary');
    end;

    [Test]
    procedure LiteralSourceWritesTheMemberName()
    begin
        Seed();
        Assert.AreEqual('One,One,One,One,One,One,One,One,One', Values(Save(Report::"LT RXE Cells"), 'LitEnum'), 'literal');
    end;

    [Test]
    procedure OtherRecordFieldsWriteTheMemberName()
    var
        Xml: Text;
    begin
        Seed();
        Xml := Save(Report::"LT RXE Cells");
        Assert.AreEqual(Names, Values(Xml, 'GRecEnum'), 'global record field');
        Assert.AreEqual(Names, Values(Xml, 'TmpEnum'), 'temporary record field');
    end;

    [Test]
    procedure OwnItemFieldWritesTheCaption()
    var
        Xml: Text;
    begin
        Seed();
        Xml := Save(Report::"LT RXE Cells");
        Assert.AreEqual(Captions, Values(Xml, 'RecEnum'), 'bare field');
        Assert.AreEqual(Captions, Values(Xml, 'QualEnum'), 'field written with its item');
    end;

    [Test]
    procedure FormatInTheColumnWritesItsText()
    var
        Xml: Text;
    begin
        Seed();
        Xml := Save(Report::"LT RXE Cells");
        Assert.AreEqual('Zero cap,enum-one, ,3,NoCap,special,space-name,Ext cap,99', Values(Xml, 'FmtVarEnum'), 'Format of a variable');
        Assert.AreEqual('Zero cap,enum-one, ,3,NoCap,special,space-name,Ext cap,99', Values(Xml, 'FmtRecEnum'), 'Format of a field');
    end;

    [Test]
    procedure OptionColumns()
    var
        Xml: Text;
    begin
        Seed();
        Xml := Save(Report::"LT RXE Cells");
        Assert.AreEqual('Alpha,Beta,Two Words,Delta,Alpha,Beta,Two Words,Delta,99', Values(Xml, 'VarOpt'), 'option variable');
        Assert.AreEqual('alpha-cap,enum-beta, ,Delta,alpha-cap,enum-beta, ,Delta,99', Values(Xml, 'RecOpt'), 'option field');
        Assert.AreEqual('Alpha,Beta,Two Words,Delta,Alpha,Beta,Two Words,Delta,99', Values(Xml, 'GRecOpt'), 'option field of a global');
    end;

    [Test]
    procedure ReportVariableSaveAsWritesTheMemberName()
    var
        TempBlob: Codeunit "Temp Blob";
        Rep: Report "LT RXE Cells";
        OutStr: OutStream;
        InStr: InStream;
        Xml: Text;
    begin
        Seed();
        TempBlob.CreateOutStream(OutStr, TextEncoding::UTF8);
        Rep.SaveAs('', ReportFormat::Xml, OutStr);
        TempBlob.CreateInStream(InStr, TextEncoding::UTF8);
        Xml := ReadAll(InStr);
        Assert.AreEqual(Names, Values(Xml, 'VarEnum'), 'global variable');
        Assert.AreEqual(Captions, Values(Xml, 'RecEnum'), 'own field');
    end;

    [Test]
    procedure SaveAsWithRecordRefWritesTheMemberName()
    var
        Row: Record "LT RXE Row";
        TempBlob: Codeunit "Temp Blob";
        RecRef: RecordRef;
        OutStr: OutStream;
        InStr: InStream;
        Xml: Text;
    begin
        Seed();
        RecRef.GetTable(Row);
        TempBlob.CreateOutStream(OutStr, TextEncoding::UTF8);
        Report.SaveAs(Report::"LT RXE Cells", '', ReportFormat::Xml, OutStr, RecRef);
        TempBlob.CreateInStream(InStr, TextEncoding::UTF8);
        Xml := ReadAll(InStr);
        Assert.AreEqual(Names, Values(Xml, 'VarEnum'), 'global variable');
        Assert.AreEqual(Captions, Values(Xml, 'RecEnum'), 'own field');
    end;

    [Test]
    procedure SessionLanguage1031WritesTheSameTexts()
    var
        Old: Integer;
        Xml: Text;
    begin
        Seed();
        Old := GlobalLanguage();
        GlobalLanguage(1031);
        Xml := Save(Report::"LT RXE Cells");
        GlobalLanguage(Old);
        Assert.AreEqual(Names, Values(Xml, 'VarEnum'), 'global variable');
        Assert.AreEqual(Captions, Values(Xml, 'RecEnum'), 'own field');
    end;

    [Test]
    procedure ParenthesizedTernaryAndProcedureFieldsWriteTheMemberName()
    var
        Xml: Text;
    begin
        Seed();
        Xml := Save(Report::"LT RXE More");
        Assert.AreEqual('One,ExtVal,99', Values(Xml, 'VEn'), 'global variable');
        Assert.AreEqual('One,ExtVal,99', Values(Xml, 'PaEn'), 'parenthesized field');
        Assert.AreEqual('One,ExtVal,99', Values(Xml, 'TeFld'), 'ternary of the field');
        Assert.AreEqual('One,ExtVal,99', Values(Xml, 'PrFld'), 'procedure returning the field');
        Assert.AreEqual('enum-one,Ext cap,99', Values(Xml, 'REn'), 'own field');
        Assert.AreEqual('enum-one,Ext cap,99', Values(Xml, 'FEn'), 'Format of a variable');
    end;

    [Test]
    procedure OwnTableProcedureWritesTheMemberName()
    var
        Xml: Text;
    begin
        Seed();
        Xml := Save(Report::"LT RXE Owner");
        Assert.AreEqual('One,Empty,ExtVal', Values(Xml, 'TPr'), 'written with its item');
        Assert.AreEqual('One,Empty,ExtVal', Values(Xml, 'TPrBare'), 'bare');
        Assert.AreEqual('One,Empty,ExtVal', Values(Xml, 'TPrCall'), 'with parentheses');
    end;

    [Test]
    procedure OwnFieldInOtherCasingAndFromATableExtensionWritesTheCaption()
    var
        Xml: Text;
    begin
        Seed();
        Xml := Save(Report::"LT RXE Owner");
        Assert.AreEqual('enum-one,,Ext cap', Values(Xml, 'Upper'), 'other casing');
        Assert.AreEqual('enum-one,,Ext cap', Values(Xml, 'ExtF'), 'table extension field with its item');
        Assert.AreEqual('enum-one,,Ext cap', Values(Xml, 'ExtBare'), 'bare table extension field');
    end;

    [Test]
    procedure EmptyAndBlankMemberNamesAreWrittenAsTheyAre()
    var
        Xml: Text;
    begin
        Seed();
        Xml := Save(Report::"LT RXE Owner");
        Assert.AreEqual(',,', Values(Xml, 'NoneName'), 'empty name');
        Assert.AreEqual('  ,  ,  ', Values(Xml, 'TwoSpaces'), 'two spaces');
    end;

    [Test]
    procedure ReportExtensionColumnsFollowTheSameRule()
    var
        Xml: Text;
    begin
        Seed();
        Xml := Save(Report::"LT RXE Owner");
        Assert.AreEqual('enum-one,,Ext cap', Values(Xml, 'XOwn'), 'own field');
        Assert.AreEqual('enum-one,,Ext cap', Values(Xml, 'XOwnQ'), 'own field with its item');
        Assert.AreEqual('enum-one,,Ext cap', Values(Xml, 'XExtF'), 'table extension field');
        Assert.AreEqual('One,Empty,ExtVal', Values(Xml, 'XVar'), 'extension variable');
        Assert.AreEqual('One,Empty,ExtVal', Values(Xml, 'XBase'), 'report variable');
        Assert.AreEqual('One,Empty,ExtVal', Values(Xml, 'XTPr'), 'table procedure');
        Assert.AreEqual('One,Empty,ExtVal', Values(Xml, 'XPr'), 'extension procedure');
        Assert.AreEqual('enum-one,3,Ext cap', Values(Xml, 'XFmt'), 'Format');
        Assert.AreEqual('One,One,One', Values(Xml, 'XLit'), 'literal');
        Assert.AreEqual('enum-beta,Delta,Delta', Values(Xml, 'XOpt'), 'option field');
        Assert.AreEqual('Beta,Delta,Delta', Values(Xml, 'XOptV'), 'option variable');
    end;

    [Test]
    procedure DataItemOfAReportExtensionFollowsTheSameRule()
    var
        Xml: Text;
    begin
        Seed();
        Xml := Save(Report::"LT RXE Owner");
        Assert.AreEqual('enum-one,,Ext cap', Values(Xml, 'COwn'), 'own field');
        Assert.AreEqual('enum-one,,Ext cap', Values(Xml, 'COwnQ'), 'own field with its item');
        Assert.AreEqual('One,Empty,ExtVal', Values(Xml, 'CPar'), 'parent field');
        Assert.AreEqual('One,Empty,ExtVal', Values(Xml, 'CVar'), 'extension variable');
        Assert.AreEqual('One,Empty,ExtVal', Values(Xml, 'CTPr'), 'table procedure');
    end;

    [Test]
    procedure ParentFieldInAChildDataItemWritesTheMemberName()
    var
        Xml: Text;
    begin
        Seed();
        Xml := Save(Report::"LT RXE More");
        Assert.AreEqual('One,ExtVal,99', Values(Xml, 'ParEn'), 'parent enum field');
        Assert.AreEqual('Beta,Delta,99', Values(Xml, 'ParOp'), 'parent option field');
        Assert.AreEqual('Beta,Delta,99', Values(Xml, 'VOp'), 'option variable');
        Assert.AreEqual('enum-beta,Delta,99', Values(Xml, 'ROp'), 'own option field');
    end;
}
