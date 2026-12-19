namespace ALLanguage.IsolationProbe;

// The pages of the cells of SdSaveValuesFailed.Codeunit.al (AL Runner PR 10477 fix round 2).
page 57910 "LT SD SV Failed Card"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SaveValues = true;

    layout
    {
        area(Content)
        {
            field(EC; EV)
            {
                ApplicationArea = All;
                trigger OnValidate()
                begin
                    Cnt += 1;
                end;
            }
            field(CntC; Cnt)
            {
                ApplicationArea = All;
                Editable = false;
            }
        }
    }

    var
        EV: Text[30];
        Cnt: Integer;
}

page 57911 "LT SD SV Failed Modal"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SaveValues = true;

    layout
    {
        area(Content)
        {
            field(EC; EV)
            {
                ApplicationArea = All;
                trigger OnValidate()
                begin
                    Cnt += 1;
                end;
            }
            field(CntC; Cnt)
            {
                ApplicationArea = All;
                Editable = false;
            }
        }
    }

    var
        EV: Text[30];
        Cnt: Integer;
}

page 57912 "LT SD SV Failed Card Req"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SaveValues = true;

    layout
    {
        area(Content)
        {
            field(EC; EV)
            {
                ApplicationArea = All;
                trigger OnValidate()
                begin
                    Cnt += 1;
                end;
            }
            field(CntC; Cnt)
            {
                ApplicationArea = All;
                Editable = false;
            }
        }
    }

    var
        EV: Text[30];
        Cnt: Integer;
}

report 57915 "LT SD SV Failed Report"
{
    ProcessingOnly = true;
    UsageCategory = None;

    requestpage
    {
        SaveValues = true;

        layout
        {
            area(Content)
            {
                field(EC; EV) { ApplicationArea = All; }
            }
        }
    }

    var
        EV: Text[30];
}

report 57916 "LT SD SV Failed Report Req"
{
    ProcessingOnly = true;
    UsageCategory = None;

    requestpage
    {
        SaveValues = true;

        layout
        {
            area(Content)
            {
                field(EC; EV) { ApplicationArea = All; }
            }
        }
    }

    var
        EV: Text[30];
}
