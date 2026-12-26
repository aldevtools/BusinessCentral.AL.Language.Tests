// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// local object: the pages under test bind one control per AL type and value (page variables, table fields, parts).
// Probe: what TestPage field AsInteger(), AsDecimal(), AsBoolean(), AsDate(), AsTime() and AsDateTime() answer or raise for a
//   control of each type and value, bound to a page variable or a table field, on a page and on a part (al-runner 10736).
// Result: asserted in the three test codeunits of this folder.
// BC versions: 27-29

enum 84380 "LT ASC Kind"
{
    Extensible = false;

    value(0; Zero) { }
    value(1; One) { }
    value(5; Five) { }
}

table 84381 "LT ASC Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { DataClassification = SystemMetadata; }
        field(2; TextEmpty; Text[30]) { DataClassification = SystemMetadata; }
        field(3; TextBlank; Text[30]) { DataClassification = SystemMetadata; }
        field(4; TextWord; Text[30]) { DataClassification = SystemMetadata; }
        field(5; TextNum; Text[30]) { DataClassification = SystemMetadata; }
        field(6; TextDec; Text[30]) { DataClassification = SystemMetadata; }
        field(7; TextYes; Text[30]) { DataClassification = SystemMetadata; }
        field(8; TextTrue; Text[30]) { DataClassification = SystemMetadata; }
        field(9; TextDate; Text[30]) { DataClassification = SystemMetadata; }
        field(10; TextTime; Text[30]) { DataClassification = SystemMetadata; }
        field(11; TextLocalDate; Text[30]) { DataClassification = SystemMetadata; }
        field(12; TextThousand; Text[30]) { DataClassification = SystemMetadata; }
        field(13; TextNegative; Text[30]) { DataClassification = SystemMetadata; }
        field(14; TextNo; Text[30]) { DataClassification = SystemMetadata; }
        field(15; TextZero; Text[30]) { DataClassification = SystemMetadata; }
        field(16; TextFalse; Text[30]) { DataClassification = SystemMetadata; }
        field(17; TextTrueSpaced; Text[30]) { DataClassification = SystemMetadata; }
        field(18; TextIntSpaced; Text[30]) { DataClassification = SystemMetadata; }
        field(19; TextPlus; Text[30]) { DataClassification = SystemMetadata; }
        field(20; TextBig; Text[30]) { DataClassification = SystemMetadata; }
        field(21; TextExp; Text[30]) { DataClassification = SystemMetadata; }
        field(22; CodeEmpty; Code[20]) { DataClassification = SystemMetadata; }
        field(23; CodeWord; Code[20]) { DataClassification = SystemMetadata; }
        field(24; CodeNum; Code[20]) { DataClassification = SystemMetadata; }
        field(25; Int0; Integer) { DataClassification = SystemMetadata; }
        field(26; Int1; Integer) { DataClassification = SystemMetadata; }
        field(27; Int5; Integer) { DataClassification = SystemMetadata; }
        field(28; BigInt5; BigInteger) { DataClassification = SystemMetadata; }
        field(29; Dec0; Decimal) { DataClassification = SystemMetadata; }
        field(30; Dec2; Decimal) { DataClassification = SystemMetadata; }
        field(31; Dec25; Decimal) { DataClassification = SystemMetadata; }
        field(32; Int1000; Integer) { DataClassification = SystemMetadata; }
        field(33; IntNegative; Integer) { DataClassification = SystemMetadata; }
        field(34; DecThousand; Decimal) { DataClassification = SystemMetadata; }
        field(35; Dec27; Decimal) { DataClassification = SystemMetadata; }
        field(36; Dec35; Decimal) { DataClassification = SystemMetadata; }
        field(37; DecNegative; Decimal) { DataClassification = SystemMetadata; }
        field(38; BoolFalse; Boolean) { DataClassification = SystemMetadata; }
        field(39; BoolTrue; Boolean) { DataClassification = SystemMetadata; }
        field(40; DateBlank; Date) { DataClassification = SystemMetadata; }
        field(41; DateSet; Date) { DataClassification = SystemMetadata; }
        field(42; TimeBlank; Time) { DataClassification = SystemMetadata; }
        field(43; TimeSet; Time) { DataClassification = SystemMetadata; }
        field(44; DtBlank; DateTime) { DataClassification = SystemMetadata; }
        field(45; DtSet; DateTime) { DataClassification = SystemMetadata; }
        field(46; Dur0; Duration) { DataClassification = SystemMetadata; }
        field(47; DurSet; Duration) { DataClassification = SystemMetadata; }
        field(48; Opt0; Option) { DataClassification = SystemMetadata; OptionMembers = Zero,One,Two; }
        field(49; Opt1; Option) { DataClassification = SystemMetadata; OptionMembers = Zero,One,Two; }
        field(50; Enum0; Enum "LT ASC Kind") { DataClassification = SystemMetadata; }
        field(51; Enum5; Enum "LT ASC Kind") { DataClassification = SystemMetadata; }
        field(52; GuidNull; Guid) { DataClassification = SystemMetadata; }
        field(53; GuidSet; Guid) { DataClassification = SystemMetadata; }
        field(54; FormulaEmpty; DateFormula) { DataClassification = SystemMetadata; }
        field(55; FormulaSet; DateFormula) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

page 84382 "LT ASC Vars"
{
    PageType = Card;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(TextEmpty; TextEmpty) { ApplicationArea = All; }
                field(TextBlank; TextBlank) { ApplicationArea = All; }
                field(TextWord; TextWord) { ApplicationArea = All; }
                field(TextNum; TextNum) { ApplicationArea = All; }
                field(TextDec; TextDec) { ApplicationArea = All; }
                field(TextYes; TextYes) { ApplicationArea = All; }
                field(TextTrue; TextTrue) { ApplicationArea = All; }
                field(TextDate; TextDate) { ApplicationArea = All; }
                field(TextTime; TextTime) { ApplicationArea = All; }
                field(TextLocalDate; TextLocalDate) { ApplicationArea = All; }
                field(TextThousand; TextThousand) { ApplicationArea = All; }
                field(TextNegative; TextNegative) { ApplicationArea = All; }
                field(TextNo; TextNo) { ApplicationArea = All; }
                field(TextZero; TextZero) { ApplicationArea = All; }
                field(TextFalse; TextFalse) { ApplicationArea = All; }
                field(TextTrueSpaced; TextTrueSpaced) { ApplicationArea = All; }
                field(TextIntSpaced; TextIntSpaced) { ApplicationArea = All; }
                field(TextPlus; TextPlus) { ApplicationArea = All; }
                field(TextBig; TextBig) { ApplicationArea = All; }
                field(TextExp; TextExp) { ApplicationArea = All; }
                field(CodeEmpty; CodeEmpty) { ApplicationArea = All; }
                field(CodeWord; CodeWord) { ApplicationArea = All; }
                field(CodeNum; CodeNum) { ApplicationArea = All; }
                field(Int0; Int0) { ApplicationArea = All; }
                field(Int1; Int1) { ApplicationArea = All; }
                field(Int5; Int5) { ApplicationArea = All; }
                field(BigInt5; BigInt5) { ApplicationArea = All; }
                field(Dec0; Dec0) { ApplicationArea = All; }
                field(Dec2; Dec2) { ApplicationArea = All; }
                field(Dec25; Dec25) { ApplicationArea = All; }
                field(Int1000; Int1000) { ApplicationArea = All; }
                field(IntNegative; IntNegative) { ApplicationArea = All; }
                field(DecThousand; DecThousand) { ApplicationArea = All; }
                field(Dec27; Dec27) { ApplicationArea = All; }
                field(Dec35; Dec35) { ApplicationArea = All; }
                field(DecNegative; DecNegative) { ApplicationArea = All; }
                field(BoolFalse; BoolFalse) { ApplicationArea = All; }
                field(BoolTrue; BoolTrue) { ApplicationArea = All; }
                field(DateBlank; DateBlank) { ApplicationArea = All; }
                field(DateSet; DateSet) { ApplicationArea = All; }
                field(TimeBlank; TimeBlank) { ApplicationArea = All; }
                field(TimeSet; TimeSet) { ApplicationArea = All; }
                field(DtBlank; DtBlank) { ApplicationArea = All; }
                field(DtSet; DtSet) { ApplicationArea = All; }
                field(Dur0; Dur0) { ApplicationArea = All; }
                field(DurSet; DurSet) { ApplicationArea = All; }
                field(Opt0; Opt0) { ApplicationArea = All; }
                field(Opt1; Opt1) { ApplicationArea = All; }
                field(Enum0; Enum0) { ApplicationArea = All; }
                field(Enum5; Enum5) { ApplicationArea = All; }
                field(GuidNull; GuidNull) { ApplicationArea = All; }
                field(GuidSet; GuidSet) { ApplicationArea = All; }
                field(FormulaEmpty; FormulaEmpty) { ApplicationArea = All; }
                field(FormulaSet; FormulaSet) { ApplicationArea = All; }
            }
        }
    }

    var
        TextEmpty: Text[30];
        TextBlank: Text[30];
        TextWord: Text[30];
        TextNum: Text[30];
        TextDec: Text[30];
        TextYes: Text[30];
        TextTrue: Text[30];
        TextDate: Text[30];
        TextTime: Text[30];
        TextLocalDate: Text[30];
        TextThousand: Text[30];
        TextNegative: Text[30];
        TextNo: Text[30];
        TextZero: Text[30];
        TextFalse: Text[30];
        TextTrueSpaced: Text[30];
        TextIntSpaced: Text[30];
        TextPlus: Text[30];
        TextBig: Text[30];
        TextExp: Text[30];
        CodeEmpty: Code[20];
        CodeWord: Code[20];
        CodeNum: Code[20];
        Int0: Integer;
        Int1: Integer;
        Int5: Integer;
        BigInt5: BigInteger;
        Dec0: Decimal;
        Dec2: Decimal;
        Dec25: Decimal;
        Int1000: Integer;
        IntNegative: Integer;
        DecThousand: Decimal;
        Dec27: Decimal;
        Dec35: Decimal;
        DecNegative: Decimal;
        BoolFalse: Boolean;
        BoolTrue: Boolean;
        DateBlank: Date;
        DateSet: Date;
        TimeBlank: Time;
        TimeSet: Time;
        DtBlank: DateTime;
        DtSet: DateTime;
        Dur0: Duration;
        DurSet: Duration;
        Opt0: Option Zero,One,Two;
        Opt1: Option Zero,One,Two;
        Enum0: Enum "LT ASC Kind";
        Enum5: Enum "LT ASC Kind";
        GuidNull: Guid;
        GuidSet: Guid;
        FormulaEmpty: DateFormula;
        FormulaSet: DateFormula;

    trigger OnOpenPage()
    begin
        TextBlank := ' ';
        TextWord := 'abc';
        TextNum := '12';
        TextDec := '12.5';
        TextYes := 'Yes';
        TextTrue := 'true';
        TextDate := '2024-02-01';
        TextTime := '10:20:30';
        TextLocalDate := Format(DMY2Date(1, 2, 2024));
        TextThousand := '1,000';
        TextNegative := '-5';
        TextNo := 'No';
        TextZero := '0';
        TextFalse := 'false';
        TextTrueSpaced := ' True ';
        TextIntSpaced := ' 12 ';
        TextPlus := '+12';
        TextBig := '2147483648';
        TextExp := '1e3';
        CodeWord := 'ABC';
        CodeNum := '12';
        Int1 := 1;
        Int5 := 5;
        BigInt5 := 5;
        Dec2 := 2;
        Dec25 := 2.5;
        Int1000 := 1000;
        IntNegative := -5;
        DecThousand := 1234.5;
        Dec27 := 2.7;
        Dec35 := 3.5;
        DecNegative := -2.5;
        BoolTrue := true;
        DateSet := DMY2Date(1, 2, 2024);
        TimeSet := 102030T;
        DtSet := CreateDateTime(DMY2Date(1, 2, 2024), 102030T);
        DurSet := 3000;
        Opt1 := 1;
        Enum5 := "LT ASC Kind"::Five;
        GuidSet := '{11111111-2222-3333-4444-555555555555}';
        Evaluate(FormulaSet, '<1D>');
    end;
}

page 84383 "LT ASC Fields"
{
    PageType = Card;
    SourceTable = "LT ASC Row";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(TextEmpty; Rec.TextEmpty) { ApplicationArea = All; }
                field(TextBlank; Rec.TextBlank) { ApplicationArea = All; }
                field(TextWord; Rec.TextWord) { ApplicationArea = All; }
                field(TextNum; Rec.TextNum) { ApplicationArea = All; }
                field(TextDec; Rec.TextDec) { ApplicationArea = All; }
                field(TextYes; Rec.TextYes) { ApplicationArea = All; }
                field(TextTrue; Rec.TextTrue) { ApplicationArea = All; }
                field(TextDate; Rec.TextDate) { ApplicationArea = All; }
                field(TextTime; Rec.TextTime) { ApplicationArea = All; }
                field(TextLocalDate; Rec.TextLocalDate) { ApplicationArea = All; }
                field(TextThousand; Rec.TextThousand) { ApplicationArea = All; }
                field(TextNegative; Rec.TextNegative) { ApplicationArea = All; }
                field(TextNo; Rec.TextNo) { ApplicationArea = All; }
                field(TextZero; Rec.TextZero) { ApplicationArea = All; }
                field(TextFalse; Rec.TextFalse) { ApplicationArea = All; }
                field(TextTrueSpaced; Rec.TextTrueSpaced) { ApplicationArea = All; }
                field(TextIntSpaced; Rec.TextIntSpaced) { ApplicationArea = All; }
                field(TextPlus; Rec.TextPlus) { ApplicationArea = All; }
                field(TextBig; Rec.TextBig) { ApplicationArea = All; }
                field(TextExp; Rec.TextExp) { ApplicationArea = All; }
                field(CodeEmpty; Rec.CodeEmpty) { ApplicationArea = All; }
                field(CodeWord; Rec.CodeWord) { ApplicationArea = All; }
                field(CodeNum; Rec.CodeNum) { ApplicationArea = All; }
                field(Int0; Rec.Int0) { ApplicationArea = All; }
                field(Int1; Rec.Int1) { ApplicationArea = All; }
                field(Int5; Rec.Int5) { ApplicationArea = All; }
                field(BigInt5; Rec.BigInt5) { ApplicationArea = All; }
                field(Dec0; Rec.Dec0) { ApplicationArea = All; }
                field(Dec2; Rec.Dec2) { ApplicationArea = All; }
                field(Dec25; Rec.Dec25) { ApplicationArea = All; }
                field(Int1000; Rec.Int1000) { ApplicationArea = All; }
                field(IntNegative; Rec.IntNegative) { ApplicationArea = All; }
                field(DecThousand; Rec.DecThousand) { ApplicationArea = All; }
                field(Dec27; Rec.Dec27) { ApplicationArea = All; }
                field(Dec35; Rec.Dec35) { ApplicationArea = All; }
                field(DecNegative; Rec.DecNegative) { ApplicationArea = All; }
                field(BoolFalse; Rec.BoolFalse) { ApplicationArea = All; }
                field(BoolTrue; Rec.BoolTrue) { ApplicationArea = All; }
                field(DateBlank; Rec.DateBlank) { ApplicationArea = All; }
                field(DateSet; Rec.DateSet) { ApplicationArea = All; }
                field(TimeBlank; Rec.TimeBlank) { ApplicationArea = All; }
                field(TimeSet; Rec.TimeSet) { ApplicationArea = All; }
                field(DtBlank; Rec.DtBlank) { ApplicationArea = All; }
                field(DtSet; Rec.DtSet) { ApplicationArea = All; }
                field(Dur0; Rec.Dur0) { ApplicationArea = All; }
                field(DurSet; Rec.DurSet) { ApplicationArea = All; }
                field(Opt0; Rec.Opt0) { ApplicationArea = All; }
                field(Opt1; Rec.Opt1) { ApplicationArea = All; }
                field(Enum0; Rec.Enum0) { ApplicationArea = All; }
                field(Enum5; Rec.Enum5) { ApplicationArea = All; }
                field(GuidNull; Rec.GuidNull) { ApplicationArea = All; }
                field(GuidSet; Rec.GuidSet) { ApplicationArea = All; }
                field(FormulaEmpty; Rec.FormulaEmpty) { ApplicationArea = All; }
                field(FormulaSet; Rec.FormulaSet) { ApplicationArea = All; }
            }
        }
    }
}

page 84384 "LT ASC Other"
{
    PageType = Card;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(RoTextEmpty; TextEmpty) { ApplicationArea = All; Editable = false; }
                field(RoInt5; Int5) { ApplicationArea = All; Editable = false; }
                field(BzInt0; Int0) { ApplicationArea = All; BlankZero = true; }
                field(BzDec0; Dec0) { ApplicationArea = All; BlankZero = true; }
                field(ExprText; CopyStr(TextWord, 1, 1)) { ApplicationArea = All; }
                field(ExprInt; Int5 + 1) { ApplicationArea = All; }
            }
        }
    }

    var
        TextEmpty: Text[30];
        TextWord: Text[30];
        Int0: Integer;
        Int5: Integer;
        Dec0: Decimal;

    trigger OnOpenPage()
    begin
        TextWord := 'abc';
        Int5 := 5;
    end;
}

page 84385 "LT ASC Var Part"
{
    PageType = CardPart;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(TextEmpty; TextEmpty) { ApplicationArea = All; }
                field(TextWord; TextWord) { ApplicationArea = All; }
                field(Int5; Int5) { ApplicationArea = All; }
            }
        }
    }

    var
        TextEmpty: Text[30];
        TextWord: Text[30];
        Int5: Integer;

    trigger OnOpenPage()
    begin
        TextWord := 'abc';
        Int5 := 5;
    end;
}

page 84386 "LT ASC Field Part"
{
    PageType = CardPart;
    SourceTable = "LT ASC Row";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(TextEmpty; Rec.TextEmpty) { ApplicationArea = All; }
                field(TextWord; Rec.TextWord) { ApplicationArea = All; }
                field(Int5; Rec.Int5) { ApplicationArea = All; }
            }
        }
    }
}

page 84387 "LT ASC Host"
{
    PageType = Card;
    SourceTable = "LT ASC Row";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(TextEmpty; HostTextEmpty) { ApplicationArea = All; }
                field(TextWord; HostTextWord) { ApplicationArea = All; }
                field(Int5; HostInt5) { ApplicationArea = All; }
            }
            part(VarPart; "LT ASC Var Part") { ApplicationArea = All; }
            part(FieldPart; "LT ASC Field Part") { ApplicationArea = All; SubPageLink = "No." = field("No."); }
        }
    }

    var
        HostTextEmpty: Text[30];
        HostTextWord: Text[30];
        HostInt5: Integer;

    trigger OnOpenPage()
    begin
        HostTextWord := 'abc';
        HostInt5 := 5;
    end;
}

page 84388 "LT ASC List"
{
    PageType = List;
    SourceTable = "LT ASC Row";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(TextEmpty; Rec.TextEmpty) { ApplicationArea = All; }
                field(TextWord; Rec.TextWord) { ApplicationArea = All; }
                field(Int5; Rec.Int5) { ApplicationArea = All; }
            }
        }
    }
}

