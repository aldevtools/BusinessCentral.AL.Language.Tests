// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfilter/testfilter-setfilter-method
// Scope: in-scope
// Objects shared by the FilterCaptionText*.al files: enums, an enum extension, tables with Enum and Option captions, pages.

enum 96600 "PKL Kind"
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
    value(31; QuestEnd) { Caption = 'A?'; }
    value(32; AtLower) { Caption = 'a@b'; }
    value(33; Twelve) { Caption = '12'; }
    value(34; CommaStar) { Caption = 'A,B*'; }
    value(35; CommaQuest) { Caption = 'A,B?'; }
    value(36; CommaAt) { Caption = 'A,@b'; }
    value(37; CommaNum) { Caption = '1,2'; }
}

enumextension 96600 "PKL Kind Ext" extends "PKL Kind"
{
    value(100; ExtParen) { Caption = 'Ext (x)'; }
    value(101; ExtPipe) { Caption = 'Ext|B'; }
}

enum 96601 "PKL Lead Only"
{
    value(0; Plain) { Caption = 'Plain'; }
    value(1; Lead) { Caption = ' Lead'; }
}

enum 96602 "PKL Lead Both"
{
    value(0; Plain) { Caption = 'Plain'; }
    value(1; NoLead) { Caption = 'Lead'; }
    value(2; Lead) { Caption = ' Lead'; }
}

table 96603 "PKL Row"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Kind; Enum "PKL Kind") { }
        field(3; OptC; Option)
        {
            OptionMembers = M0,M1,M2,M3,M4,M5,M6,M7,M8,M9,M10,M11,M12,M13,M14;
            OptionCaption = 'Plain,Paren (x),A|B,A&B,It''s,A..B,, Lead,A=B,A*B,It''s (x),Open(,A?,a@b,12';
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

table 96604 "PKL Lead Row"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; OnlyE; Enum "PKL Lead Only") { }
        field(3; BothE; Enum "PKL Lead Both") { }
        field(4; OnlyO; Option)
        {
            OptionMembers = M0,M1;
            OptionCaption = 'Plain, Lead';
        }
        field(5; BothO; Option)
        {
            OptionMembers = M0,M1,M2;
            OptionCaption = 'Plain,Lead, Lead';
        }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

page 96612 "PKL List"
{
    PageType = List;
    SourceTable = "PKL Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
                field(OptC; Rec.OptC) { ApplicationArea = All; }
                field(OptN; Rec.OptN) { ApplicationArea = All; }
            }
        }
    }
}

page 96613 "PKL Card"
{
    PageType = Card;
    SourceTable = "PKL Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Kind; Rec.Kind) { ApplicationArea = All; }
            field(OptC; Rec.OptC) { ApplicationArea = All; }
            field(OptN; Rec.OptN) { ApplicationArea = All; }
        }
    }
}

page 96614 "PKL Part"
{
    PageType = ListPart;
    SourceTable = "PKL Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
                field(OptC; Rec.OptC) { ApplicationArea = All; }
                field(OptN; Rec.OptN) { ApplicationArea = All; }
            }
        }
    }
}

page 96615 "PKL Host"
{
    PageType = Card;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            part(Lines; "PKL Part") { ApplicationArea = All; }
        }
    }
}

page 96616 "PKL Modal"
{
    PageType = List;
    SourceTable = "PKL Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
                field(OptC; Rec.OptC) { ApplicationArea = All; }
                field(OptN; Rec.OptN) { ApplicationArea = All; }
            }
        }
    }
}

page 96617 "PKL Find List"
{
    PageType = List;
    SourceTable = "PKL Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
                field(OptC; Rec.OptC) { ApplicationArea = All; }
                field(OptN; Rec.OptN) { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(Rec.Find(Which));
    end;
}

page 96618 "PKL NoCtl List"
{
    PageType = List;
    SourceTable = "PKL Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
            }
        }
    }
}

codeunit 96607 "PKL Fill"
{
    procedure Fill()
    var
        Row: Record "PKL Row";
        Ordinal: Integer;
    begin
        // one row per enum value; "No." = ordinal + 1; OptC and OptN stay at their first member
        Row.DeleteAll();
        foreach Ordinal in Enum::"PKL Kind".Ordinals() do begin
            Row.Init();
            Row."No." := Ordinal + 1;
            Row.Kind := Enum::"PKL Kind".FromInteger(Ordinal);
            Row.Insert();
        end;
    end;

    procedure FillOptions()
    var
        Row: Record "PKL Row";
        i: Integer;
    begin
        // one row per OptC member; "No." = ordinal + 1; OptN follows up to 9
        Row.DeleteAll();
        for i := 0 to 14 do begin
            Row.Init();
            Row."No." := i + 1;
            Row.OptC := i;
            if i <= 9 then
                Row.OptN := i;
            Row.Insert();
        end;
    end;

    procedure FillMixed()
    var
        Row: Record "PKL Row";
        i: Integer;
    begin
        // page cells: "No." 1..15 carry OptC/OptN member i-1, and every enum value has a row ("No." = ordinal + 1)
        Fill();
        for i := 0 to 14 do
            if Row.Get(i + 1) then begin
                Row.OptC := i;
                if i <= 9 then
                    Row.OptN := i;
                Row.Modify();
            end else begin
                Row.Init();
                Row."No." := i + 1;
                Row.OptC := i;
                Row.Insert();
            end;
    end;

    procedure FillLead()
    var
        Row: Record "PKL Lead Row";
        i: Integer;
        Only: Integer;
    begin
        Row.DeleteAll();
        for i := 0 to 2 do begin
            Row.Init();
            Row."No." := i + 1;
            if i = 0 then
                Only := 0
            else
                Only := 1;
            Row.OnlyE := Enum::"PKL Lead Only".FromInteger(Only);
            Row.BothE := Enum::"PKL Lead Both".FromInteger(i);
            Row.OnlyO := Only;
            Row.BothO := i;
            Row.Insert();
        end;
    end;

    // 'ALL' when the filtered rows are as many as an unfiltered record variable counts, else their "No." list
    procedure Nos(var Row: Record "PKL Row"): Text
    var
        Out: Text;
        Total: Record "PKL Row";
    begin
        if Row.Count() = Total.Count() then
            exit('ALL');
        if Row.FindSet() then
            repeat
                Out += Format(Row."No.") + ';';
            until Row.Next() = 0;
        exit(Out);
    end;
}
