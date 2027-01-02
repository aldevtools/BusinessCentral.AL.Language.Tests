// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-getfilter-method
// Scope: in-scope
// Fixtures used: Assert (60021); own objects below
// Probe: measured on local BC 28.5 and 29.0 service tiers; every literal is what both produced. Other versions by the corpus CI matrix.
// Facts: GetFilter on an Enum or Option field shows the caption. It is quoted (inner quotes doubled) when it contains ( ) & | < > = or "..",
// or starts with a quote. Blanks, * ? @ % , and a single dot do not quote it. An empty caption shows the ordinal (Enum) or the member name (Option).
// BC versions: 27, 28, 29

enum 96400 "PKF Kind"
{
    Extensible = true;
    value(0; Plain) { Caption = 'Plain'; }
    value(1; Paren) { Caption = 'Paren (x)'; }
    value(2; Open) { Caption = 'Open('; }
    value(3; Close) { Caption = 'Close)'; }
    value(4; Amp) { Caption = 'A&B'; }
    value(5; Pipe) { Caption = 'A|B'; }
    value(6; Lt) { Caption = 'A<B'; }
    value(7; Gt) { Caption = 'A>B'; }
    value(8; Eq) { Caption = 'A=B'; }
    value(9; DotDot) { Caption = 'A..B'; }
    value(10; Star) { Caption = 'A*B'; }
    value(11; Quest) { Caption = 'A?B'; }
    value(12; At) { Caption = 'A@B'; }
    value(13; Apos) { Caption = 'It''s'; }
    value(14; Comma) { Caption = 'A,B'; }
    value(15; Pct) { Caption = '50%'; }
    value(16; Lead) { Caption = ' Lead'; }
    value(17; Trail) { Caption = 'Trail '; }
    value(18; Empty) { Caption = ''; }
    value(19; Num) { Caption = '7'; }
    value(20; Dup) { Caption = 'Open'; }
    value(21; AposParen) { Caption = 'It''s (x)'; }
    value(22; Quoted) { Caption = '''Q'''; }
    value(23; Dot) { Caption = 'Dot.'; }
    value(24; Two) { Caption = 'Two Words'; }
    value(25; NotEq) { Caption = '<>x'; }
    value(26; From) { Caption = '..x'; }
    value(27; Sub) { Caption = '%1'; }
    value(28; AtFront) { Caption = '@x'; }
    value(29; DQuote) { Caption = '"Q"'; }
}

enumextension 96400 "PKF Kind Ext" extends "PKF Kind"
{
    value(100; ExtParen) { Caption = 'Ext (x)'; }
    value(101; ExtPipe) { Caption = 'Ext|B'; }
}

table 96415 "PKF Row"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Kind; Enum "PKF Kind") { }
        field(3; OptC; Option)
        {
            OptionMembers = M0,M1,M2,M3,M4,M5,M6,M7,M8,M9,M10,M11;
            OptionCaption = 'Plain,Paren (x),A|B,A&B,It''s,A..B,, Lead,A=B,A*B,It''s (x),Open(';
        }
        field(4; OptN; Option)
        {
            OptionMembers = Plain,"Paren (x)","Open(","A|B","A&B","A..B","A=B","A*B","It's","A<B";
        }
        field(5; Txt; Text[250]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

codeunit 96482 "PKF GetFilter Enum Caption"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure EnumCaption_Plain_Unquoted()
    var
        Row: Record "PKF Row";
    begin
        // caption: 'Plain'
        Fill();
        Row.SetRange(Kind, Row.Kind::Plain);
        AssertKind(Row, 'Plain', 1, 0);
    end;

    [Test]
    procedure EnumCaption_Paren_Quoted()
    var
        Row: Record "PKF Row";
    begin
        // caption: 'Paren (x)'
        Fill();
        Row.SetRange(Kind, Row.Kind::Paren);
        AssertKind(Row, '''Paren (x)''', 1, 1);
    end;

    [Test]
    procedure EnumCaption_Open_Quoted()
    var
        Row: Record "PKF Row";
    begin
        // caption: 'Open('
        Fill();
        Row.SetRange(Kind, Row.Kind::Open);
        AssertKind(Row, '''Open(''', 1, 2);
    end;

    [Test]
    procedure EnumCaption_Close_Quoted()
    var
        Row: Record "PKF Row";
    begin
        // caption: 'Close)'
        Fill();
        Row.SetRange(Kind, Row.Kind::Close);
        AssertKind(Row, '''Close)''', 1, 3);
    end;

    [Test]
    procedure EnumCaption_Amp_Quoted()
    var
        Row: Record "PKF Row";
    begin
        // caption: 'A&B'
        Fill();
        Row.SetRange(Kind, Row.Kind::Amp);
        AssertKind(Row, '''A&B''', 1, 4);
    end;

    [Test]
    procedure EnumCaption_Pipe_Quoted()
    var
        Row: Record "PKF Row";
    begin
        // caption: 'A|B'
        Fill();
        Row.SetRange(Kind, Row.Kind::Pipe);
        AssertKind(Row, '''A|B''', 1, 5);
    end;

    [Test]
    procedure EnumCaption_Lt_Quoted()
    var
        Row: Record "PKF Row";
    begin
        // caption: 'A<B'
        Fill();
        Row.SetRange(Kind, Row.Kind::Lt);
        AssertKind(Row, '''A<B''', 1, 6);
    end;

    [Test]
    procedure EnumCaption_Gt_Quoted()
    var
        Row: Record "PKF Row";
    begin
        // caption: 'A>B'
        Fill();
        Row.SetRange(Kind, Row.Kind::Gt);
        AssertKind(Row, '''A>B''', 1, 7);
    end;

    [Test]
    procedure EnumCaption_Eq_Quoted()
    var
        Row: Record "PKF Row";
    begin
        // caption: 'A=B'
        Fill();
        Row.SetRange(Kind, Row.Kind::Eq);
        AssertKind(Row, '''A=B''', 1, 8);
    end;

    [Test]
    procedure EnumCaption_DotDot_Quoted()
    var
        Row: Record "PKF Row";
    begin
        // caption: 'A..B'
        Fill();
        Row.SetRange(Kind, Row.Kind::DotDot);
        AssertKind(Row, '''A..B''', 1, 9);
    end;

    [Test]
    procedure EnumCaption_Star_Unquoted()
    var
        Row: Record "PKF Row";
    begin
        // caption: 'A*B'
        Fill();
        Row.SetRange(Kind, Row.Kind::Star);
        AssertKind(Row, 'A*B', 1, 10);
    end;

    [Test]
    procedure EnumCaption_Quest_Unquoted()
    var
        Row: Record "PKF Row";
    begin
        // caption: 'A?B'
        Fill();
        Row.SetRange(Kind, Row.Kind::Quest);
        AssertKind(Row, 'A?B', 1, 11);
    end;

    [Test]
    procedure EnumCaption_At_Unquoted()
    var
        Row: Record "PKF Row";
    begin
        // caption: 'A@B'
        Fill();
        Row.SetRange(Kind, Row.Kind::At);
        AssertKind(Row, 'A@B', 1, 12);
    end;

    [Test]
    procedure EnumCaption_Apos_Unquoted()
    var
        Row: Record "PKF Row";
    begin
        // caption: 'It''s'
        Fill();
        Row.SetRange(Kind, Row.Kind::Apos);
        AssertKind(Row, 'It''s', 1, 13);
    end;

    [Test]
    procedure EnumCaption_Comma_Unquoted()
    var
        Row: Record "PKF Row";
    begin
        // caption: 'A,B'
        Fill();
        Row.SetRange(Kind, Row.Kind::Comma);
        AssertKind(Row, 'A,B', 1, 14);
    end;

    [Test]
    procedure EnumCaption_Pct_Unquoted()
    var
        Row: Record "PKF Row";
    begin
        // caption: '50%'
        Fill();
        Row.SetRange(Kind, Row.Kind::Pct);
        AssertKind(Row, '50%', 1, 15);
    end;

    [Test]
    procedure EnumCaption_Lead_Unquoted()
    var
        Row: Record "PKF Row";
    begin
        // caption: ' Lead'
        Fill();
        Row.SetRange(Kind, Row.Kind::Lead);
        AssertKind(Row, ' Lead', 1, 16);
    end;

    [Test]
    procedure EnumCaption_Trail_Unquoted()
    var
        Row: Record "PKF Row";
    begin
        // caption: 'Trail '
        Fill();
        Row.SetRange(Kind, Row.Kind::Trail);
        AssertKind(Row, 'Trail ', 1, 17);
    end;

    [Test]
    procedure EnumCaption_Empty_ShowsOrdinal()
    var
        Row: Record "PKF Row";
    begin
        // caption: ''
        Fill();
        Row.SetRange(Kind, Row.Kind::Empty);
        AssertKind(Row, '18', 1, 18);
    end;

    [Test]
    procedure EnumCaption_Num_Unquoted()
    var
        Row: Record "PKF Row";
    begin
        // caption: '7'
        Fill();
        Row.SetRange(Kind, Row.Kind::Num);
        AssertKind(Row, '7', 1, 19);
    end;

    [Test]
    procedure EnumCaption_Dup_Unquoted()
    var
        Row: Record "PKF Row";
    begin
        // caption: 'Open'
        Fill();
        Row.SetRange(Kind, Row.Kind::Dup);
        AssertKind(Row, 'Open', 1, 20);
    end;

    [Test]
    procedure EnumCaption_AposParen_Quoted()
    var
        Row: Record "PKF Row";
    begin
        // caption: 'It''s (x)'
        Fill();
        Row.SetRange(Kind, Row.Kind::AposParen);
        AssertKind(Row, '''It''''s (x)''', 1, 21);
    end;

    [Test]
    procedure EnumCaption_Quoted_Quoted()
    var
        Row: Record "PKF Row";
    begin
        // caption: '''Q'''
        Fill();
        Row.SetRange(Kind, Row.Kind::Quoted);
        AssertKind(Row, '''''''Q''''''', 1, 22);
    end;

    [Test]
    procedure EnumCaption_Dot_Unquoted()
    var
        Row: Record "PKF Row";
    begin
        // caption: 'Dot.'
        Fill();
        Row.SetRange(Kind, Row.Kind::Dot);
        AssertKind(Row, 'Dot.', 1, 23);
    end;

    [Test]
    procedure EnumCaption_Two_Unquoted()
    var
        Row: Record "PKF Row";
    begin
        // caption: 'Two Words'
        Fill();
        Row.SetRange(Kind, Row.Kind::Two);
        AssertKind(Row, 'Two Words', 1, 24);
    end;

    [Test]
    procedure EnumCaption_NotEq_Quoted()
    var
        Row: Record "PKF Row";
    begin
        // caption: '<>x'
        Fill();
        Row.SetRange(Kind, Row.Kind::NotEq);
        AssertKind(Row, '''<>x''', 1, 25);
    end;

    [Test]
    procedure EnumCaption_From_Quoted()
    var
        Row: Record "PKF Row";
    begin
        // caption: '..x'
        Fill();
        Row.SetRange(Kind, Row.Kind::From);
        AssertKind(Row, '''..x''', 1, 26);
    end;

    [Test]
    procedure EnumCaption_Sub_Unquoted()
    var
        Row: Record "PKF Row";
    begin
        // caption: '%1'
        Fill();
        Row.SetRange(Kind, Row.Kind::Sub);
        AssertKind(Row, '%1', 1, 27);
    end;

    [Test]
    procedure EnumCaption_AtFront_Unquoted()
    var
        Row: Record "PKF Row";
    begin
        // caption: '@x'
        Fill();
        Row.SetRange(Kind, Row.Kind::AtFront);
        AssertKind(Row, '@x', 1, 28);
    end;

    [Test]
    procedure EnumCaption_DQuote_Unquoted()
    var
        Row: Record "PKF Row";
    begin
        // caption: '"Q"'
        Fill();
        Row.SetRange(Kind, Row.Kind::DQuote);
        AssertKind(Row, '"Q"', 1, 29);
    end;

    local procedure AssertKind(var Row: Record "PKF Row"; Expected: Text; ExpectedCount: Integer; ExpectedFirst: Integer)
    var
        Other: Record "PKF Row";
    begin
        Assert.AreEqual(Expected, Row.GetFilter(Kind), 'GetFilter');
        Other.SetFilter(Kind, Row.GetFilter(Kind));
        Assert.AreEqual(Expected, Other.GetFilter(Kind), 'GetFilter after SetFilter of the same text');
        Assert.AreEqual(ExpectedCount, Other.Count(), 'rows the returned text selects');
        if ExpectedCount = 0 then
            exit;
        Other.FindFirst();
        Assert.AreEqual(ExpectedFirst, Other."No.", 'first row');
    end;

    local procedure Fill()
    var
        Row: Record "PKF Row";
        No: Integer;
    begin
        Row.DeleteAll();
        // one row per value: "No." = the ordinal set in Kind, OptC and OptN
        for No := 0 to 29 do
            Insert(No);
        Insert(100);
        Insert(101);
    end;

    local procedure Insert(No: Integer)
    var
        Row: Record "PKF Row";
    begin
        Row.Init();
        Row."No." := No;
        Row.Kind := Enum::"PKF Kind".FromInteger(No);
        Row.OptC := No;
        Row.OptN := No;
        Row.Insert();
    end;
}

codeunit 96483 "PKF GetFilter Option Caption"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure OptionCaption_0_Plain_Unquoted()
    var
        Row: Record "PKF Row";
    begin
        // text: 'Plain'
        Fill();
        Row.SetRange(OptC, 0);
        AssertOptC(Row, 'Plain', 1, 0);
    end;

    [Test]
    procedure OptionCaption_1_ParenX_Quoted()
    var
        Row: Record "PKF Row";
    begin
        // text: 'Paren (x)'
        Fill();
        Row.SetRange(OptC, 1);
        AssertOptC(Row, '''Paren (x)''', 1, 1);
    end;

    [Test]
    procedure OptionCaption_2_AB_Quoted()
    var
        Row: Record "PKF Row";
    begin
        // text: 'A|B'
        Fill();
        Row.SetRange(OptC, 2);
        AssertOptC(Row, '''A|B''', 1, 2);
    end;

    [Test]
    procedure OptionCaption_3_AB_Quoted()
    var
        Row: Record "PKF Row";
    begin
        // text: 'A&B'
        Fill();
        Row.SetRange(OptC, 3);
        AssertOptC(Row, '''A&B''', 1, 3);
    end;

    [Test]
    procedure OptionCaption_4_ItS_Unquoted()
    var
        Row: Record "PKF Row";
    begin
        // text: 'It''s'
        Fill();
        Row.SetRange(OptC, 4);
        AssertOptC(Row, 'It''s', 1, 4);
    end;

    [Test]
    procedure OptionCaption_5_AB_Quoted()
    var
        Row: Record "PKF Row";
    begin
        // text: 'A..B'
        Fill();
        Row.SetRange(OptC, 5);
        AssertOptC(Row, '''A..B''', 1, 5);
    end;

    [Test]
    procedure OptionCaption_6_Blank_ShowsMemberName()
    var
        Row: Record "PKF Row";
    begin
        // text: ''
        Fill();
        Row.SetRange(OptC, 6);
        AssertOptC(Row, 'M6', 1, 6);
    end;

    [Test]
    procedure OptionCaption_7_Lead_Unquoted()
    var
        Row: Record "PKF Row";
    begin
        // text: ' Lead'
        Fill();
        Row.SetRange(OptC, 7);
        AssertOptC(Row, ' Lead', 1, 7);
    end;

    [Test]
    procedure OptionCaption_8_AB_Quoted()
    var
        Row: Record "PKF Row";
    begin
        // text: 'A=B'
        Fill();
        Row.SetRange(OptC, 8);
        AssertOptC(Row, '''A=B''', 1, 8);
    end;

    [Test]
    procedure OptionCaption_9_AB_Unquoted()
    var
        Row: Record "PKF Row";
    begin
        // text: 'A*B'
        Fill();
        Row.SetRange(OptC, 9);
        AssertOptC(Row, 'A*B', 1, 9);
    end;

    [Test]
    procedure OptionCaption_10_ItSX_Quoted()
    var
        Row: Record "PKF Row";
    begin
        // text: 'It''s (x)'
        Fill();
        Row.SetRange(OptC, 10);
        AssertOptC(Row, '''It''''s (x)''', 1, 10);
    end;

    [Test]
    procedure OptionCaption_11_Open_Quoted()
    var
        Row: Record "PKF Row";
    begin
        // text: 'Open('
        Fill();
        Row.SetRange(OptC, 11);
        AssertOptC(Row, '''Open(''', 1, 11);
    end;

    [Test]
    procedure OptionMember_0_Plain_Unquoted()
    var
        Row: Record "PKF Row";
    begin
        // text: 'Plain'
        Fill();
        Row.SetRange(OptN, 0);
        AssertOptN(Row, 'Plain', 1, 0);
    end;

    [Test]
    procedure OptionMember_1_ParenX_Quoted()
    var
        Row: Record "PKF Row";
    begin
        // text: 'Paren (x)'
        Fill();
        Row.SetRange(OptN, 1);
        AssertOptN(Row, '''Paren (x)''', 1, 1);
    end;

    [Test]
    procedure OptionMember_2_Open_Quoted()
    var
        Row: Record "PKF Row";
    begin
        // text: 'Open('
        Fill();
        Row.SetRange(OptN, 2);
        AssertOptN(Row, '''Open(''', 1, 2);
    end;

    [Test]
    procedure OptionMember_3_AB_Quoted()
    var
        Row: Record "PKF Row";
    begin
        // text: 'A|B'
        Fill();
        Row.SetRange(OptN, 3);
        AssertOptN(Row, '''A|B''', 1, 3);
    end;

    [Test]
    procedure OptionMember_4_AB_Quoted()
    var
        Row: Record "PKF Row";
    begin
        // text: 'A&B'
        Fill();
        Row.SetRange(OptN, 4);
        AssertOptN(Row, '''A&B''', 1, 4);
    end;

    [Test]
    procedure OptionMember_5_AB_Quoted()
    var
        Row: Record "PKF Row";
    begin
        // text: 'A..B'
        Fill();
        Row.SetRange(OptN, 5);
        AssertOptN(Row, '''A..B''', 1, 5);
    end;

    [Test]
    procedure OptionMember_6_AB_Quoted()
    var
        Row: Record "PKF Row";
    begin
        // text: 'A=B'
        Fill();
        Row.SetRange(OptN, 6);
        AssertOptN(Row, '''A=B''', 1, 6);
    end;

    [Test]
    procedure OptionMember_7_AB_Unquoted()
    var
        Row: Record "PKF Row";
    begin
        // text: 'A*B'
        Fill();
        Row.SetRange(OptN, 7);
        AssertOptN(Row, 'A*B', 1, 7);
    end;

    [Test]
    procedure OptionMember_8_ItS_Unquoted()
    var
        Row: Record "PKF Row";
    begin
        // text: 'It''s'
        Fill();
        Row.SetRange(OptN, 8);
        AssertOptN(Row, 'It''s', 1, 8);
    end;

    [Test]
    procedure OptionMember_9_AB_Quoted()
    var
        Row: Record "PKF Row";
    begin
        // text: 'A<B'
        Fill();
        Row.SetRange(OptN, 9);
        AssertOptN(Row, '''A<B''', 1, 9);
    end;

    local procedure AssertOptC(var Row: Record "PKF Row"; Expected: Text; ExpectedCount: Integer; ExpectedFirst: Integer)
    var
        Other: Record "PKF Row";
    begin
        Assert.AreEqual(Expected, Row.GetFilter(OptC), 'GetFilter');
        Other.SetFilter(OptC, Row.GetFilter(OptC));
        Assert.AreEqual(Expected, Other.GetFilter(OptC), 'GetFilter after SetFilter of the same text');
        Assert.AreEqual(ExpectedCount, Other.Count(), 'rows the returned text selects');
        if ExpectedCount = 0 then
            exit;
        Other.FindFirst();
        Assert.AreEqual(ExpectedFirst, Other."No.", 'first row');
    end;

    local procedure AssertOptN(var Row: Record "PKF Row"; Expected: Text; ExpectedCount: Integer; ExpectedFirst: Integer)
    var
        Other: Record "PKF Row";
    begin
        Assert.AreEqual(Expected, Row.GetFilter(OptN), 'GetFilter');
        Other.SetFilter(OptN, Row.GetFilter(OptN));
        Assert.AreEqual(Expected, Other.GetFilter(OptN), 'GetFilter after SetFilter of the same text');
        Assert.AreEqual(ExpectedCount, Other.Count(), 'rows the returned text selects');
        if ExpectedCount = 0 then
            exit;
        Other.FindFirst();
        Assert.AreEqual(ExpectedFirst, Other."No.", 'first row');
    end;

    local procedure Fill()
    var
        Row: Record "PKF Row";
        No: Integer;
    begin
        Row.DeleteAll();
        // one row per value: "No." = the ordinal set in Kind, OptC and OptN
        for No := 0 to 29 do
            Insert(No);
        Insert(100);
        Insert(101);
    end;

    local procedure Insert(No: Integer)
    var
        Row: Record "PKF Row";
    begin
        Row.Init();
        Row."No." := No;
        Row.Kind := Enum::"PKF Kind".FromInteger(No);
        Row.OptC := No;
        Row.OptN := No;
        Row.Insert();
    end;
}
