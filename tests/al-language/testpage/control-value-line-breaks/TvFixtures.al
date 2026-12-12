// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testing-pages
// Scope: in-scope
// Fixtures of TvValueLineBreaksTests.al: table 70286 "TV Rec" (a Text[100] and a Text[2048] field), the SingleInstance codeunit 70287 "TV Cfg"
// (hands a text to the page variables and records what an OnValidate trigger received), the Card page 70288 "TV Card" and the List page 70289
// "TV List". Every text control exists in these forms: a field of the table, a Text variable (plain, MultiLine, MultiLine with
// ExtendedDatatype = RichContent) and a Text[30] variable.
// BC versions: 27 - 29

table 70286 "TV Rec"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Short; Text[100]) { }
        field(3; Mid; Text[2048]) { }
    }
    keys
    {
        key(PK; Id) { }
    }
}

codeunit 70287 "TV Cfg"
{
    SingleInstance = true;

    var
        Txt: Text;
        Got: Text;

    procedure SetTxt(NewTxt: Text)
    begin
        Txt := NewTxt;
    end;

    procedure GetTxt(): Text
    begin
        exit(Txt);
    end;

    procedure SetGot(NewGot: Text)
    begin
        Got := NewGot;
    end;

    procedure GetGot(): Text
    begin
        exit(Got);
    end;
}

page 70288 "TV Card"
{
    PageType = Card;
    SourceTable = "TV Rec";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(ShortF; Rec.Short)
            {
                ApplicationArea = All;
            }
            field(MidF; Rec.Mid)
            {
                ApplicationArea = All;
            }
            field(VarF; VarTxt)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    Cfg.SetGot(VarTxt);
                end;
            }
            field(VarMultiF; VarTxt)
            {
                ApplicationArea = All;
                MultiLine = true;
            }
            field(VarRichF; VarTxt)
            {
                ApplicationArea = All;
                MultiLine = true;
                ExtendedDatatype = RichContent;
            }
            field(Var30F; Var30)
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnOpenPage()
    begin
        VarTxt := Cfg.GetTxt();
        Var30 := CopyStr(Cfg.GetTxt(), 1, 30);
    end;

    var
        Cfg: Codeunit "TV Cfg";
        VarTxt: Text;
        Var30: Text[30];
}

page 70289 "TV List"
{
    PageType = List;
    SourceTable = "TV Rec";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rep)
            {
                field(ShortF; Rec.Short)
                {
                    ApplicationArea = All;
                }
                field(MidF; Rec.Mid)
                {
                    ApplicationArea = All;
                }
                field(VarF; VarTxt)
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        VarTxt := Cfg.GetTxt();
    end;

    var
        Cfg: Codeunit "TV Cfg";
        VarTxt: Text;
}
