// Pages of NoSrcPartHostMove.al (al-runner issue 11548).

// local object: the part page is under test: ListPart, no triggers.
page 58810 "LT GKM List"
{
    PageType = ListPart;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(V; Txt)
            {
                ApplicationArea = All;
                Caption = 'V';
            }
        }
    }

    procedure SetTxt(NewTxt: Text)
    begin
        Txt := NewTxt;
    end;

    procedure GetTxt(): Text
    begin
        exit(Txt);
    end;

    var
        Txt: Text;
}

// local object: the part page is under test: ListPart with OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord.
page 58811 "LT GKM Log List"
{
    PageType = ListPart;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(V; Txt)
            {
                ApplicationArea = All;
                Caption = 'V';
            }
        }
    }

    trigger OnOpenPage()
    begin
        Txt := 'open';
        Log.Add('po');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('pa');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('pc');
    end;

    procedure SetTxt(NewTxt: Text)
    begin
        Txt := NewTxt;
    end;

    procedure GetTxt(): Text
    begin
        exit(Txt);
    end;

    var
        Log: Codeunit "SH Trace";
        Txt: Text;
}

// local object: the part page is under test: ListPart that also has OnFindRecord and OnNextRecord.
page 58812 "LT GKM Find List"
{
    PageType = ListPart;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(V; Txt)
            {
                ApplicationArea = All;
                Caption = 'V';
            }
        }
    }

    trigger OnOpenPage()
    begin
        Txt := 'open';
        Log.Add('po');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('pa');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('pc');
    end;

    trigger OnFindRecord(Which: Text): Boolean
    begin
        Log.Add('pf' + Which);
        exit(true);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    begin
        Log.Add('pn' + Format(Steps));
        exit(0);
    end;

    procedure SetTxt(NewTxt: Text)
    begin
        Txt := NewTxt;
    end;

    procedure GetTxt(): Text
    begin
        exit(Txt);
    end;

    var
        Log: Codeunit "SH Trace";
        Txt: Text;
}

// local object: the part page is under test: CardPart, no triggers.
page 58813 "LT GKM Card"
{
    PageType = CardPart;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(V; Txt)
            {
                ApplicationArea = All;
                Caption = 'V';
            }
        }
    }

    procedure SetTxt(NewTxt: Text)
    begin
        Txt := NewTxt;
    end;

    procedure GetTxt(): Text
    begin
        exit(Txt);
    end;

    var
        Txt: Text;
}

// local object: the part page is under test: CardPart with OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord.
page 58814 "LT GKM Log Card"
{
    PageType = CardPart;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(V; Txt)
            {
                ApplicationArea = All;
                Caption = 'V';
            }
        }
    }

    trigger OnOpenPage()
    begin
        Txt := 'open';
        Log.Add('po');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('pa');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('pc');
    end;

    procedure SetTxt(NewTxt: Text)
    begin
        Txt := NewTxt;
    end;

    procedure GetTxt(): Text
    begin
        exit(Txt);
    end;

    var
        Log: Codeunit "SH Trace";
        Txt: Text;
}

// local object: the part page is under test: CardPart that also has OnFindRecord and OnNextRecord.
page 58815 "LT GKM Find Card"
{
    PageType = CardPart;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(V; Txt)
            {
                ApplicationArea = All;
                Caption = 'V';
            }
        }
    }

    trigger OnOpenPage()
    begin
        Txt := 'open';
        Log.Add('po');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('pa');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('pc');
    end;

    trigger OnFindRecord(Which: Text): Boolean
    begin
        Log.Add('pf' + Which);
        exit(true);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    begin
        Log.Add('pn' + Format(Steps));
        exit(0);
    end;

    procedure SetTxt(NewTxt: Text)
    begin
        Txt := NewTxt;
    end;

    procedure GetTxt(): Text
    begin
        exit(Txt);
    end;

    var
        Log: Codeunit "SH Trace";
        Txt: Text;
}

// local object: the part page is under test: ListPart WITH a source table (control).
page 58816 "LT GKM Row List"
{
    PageType = ListPart;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(V; Txt)
                {
                    ApplicationArea = All;
                    Caption = 'V';
                }
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Txt := 'open';
        Log.Add('po');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('pa');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('pc');
    end;

    procedure SetTxt(NewTxt: Text)
    begin
        Txt := NewTxt;
    end;

    procedure GetTxt(): Text
    begin
        exit(Txt);
    end;

    var
        Log: Codeunit "SH Trace";
        Txt: Text;
}

// local object: the host page type, the area of its part and the part are under test.
page 58820 "LT GKM Doc Cont PL"
{
    PageType = Document;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(No; Rec."Entry No.") { ApplicationArea = All; }
            part(Sub; "LT GKM List") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Mark)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Sub.Page.SetTxt('marked');
                end;
            }
            action(Ask)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('ask=' + CurrPage.Sub.Page.GetTxt());
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('ho');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('ha' + Format(Rec."Entry No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hc' + Format(Rec."Entry No."));
        if Log.Answer('Write') then
            CurrPage.Sub.Page.SetTxt('r' + Format(Rec."Entry No."));
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the host page type, the area of its part and the part are under test.
page 58821 "LT GKM Doc Cont LL"
{
    PageType = Document;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(No; Rec."Entry No.") { ApplicationArea = All; }
            part(Sub; "LT GKM Log List") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Mark)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Sub.Page.SetTxt('marked');
                end;
            }
            action(Ask)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('ask=' + CurrPage.Sub.Page.GetTxt());
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('ho');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('ha' + Format(Rec."Entry No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hc' + Format(Rec."Entry No."));
        if Log.Answer('Write') then
            CurrPage.Sub.Page.SetTxt('r' + Format(Rec."Entry No."));
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the host page type, the area of its part and the part are under test.
page 58822 "LT GKM Doc Cont FL"
{
    PageType = Document;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(No; Rec."Entry No.") { ApplicationArea = All; }
            part(Sub; "LT GKM Find List") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Mark)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Sub.Page.SetTxt('marked');
                end;
            }
            action(Ask)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('ask=' + CurrPage.Sub.Page.GetTxt());
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('ho');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('ha' + Format(Rec."Entry No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hc' + Format(Rec."Entry No."));
        if Log.Answer('Write') then
            CurrPage.Sub.Page.SetTxt('r' + Format(Rec."Entry No."));
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the host page type, the area of its part and the part are under test.
page 58823 "LT GKM Doc Cont PC"
{
    PageType = Document;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(No; Rec."Entry No.") { ApplicationArea = All; }
            part(Sub; "LT GKM Card") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Mark)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Sub.Page.SetTxt('marked');
                end;
            }
            action(Ask)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('ask=' + CurrPage.Sub.Page.GetTxt());
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('ho');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('ha' + Format(Rec."Entry No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hc' + Format(Rec."Entry No."));
        if Log.Answer('Write') then
            CurrPage.Sub.Page.SetTxt('r' + Format(Rec."Entry No."));
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the host page type, the area of its part and the part are under test.
page 58824 "LT GKM Doc Cont LC"
{
    PageType = Document;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(No; Rec."Entry No.") { ApplicationArea = All; }
            part(Sub; "LT GKM Log Card") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Mark)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Sub.Page.SetTxt('marked');
                end;
            }
            action(Ask)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('ask=' + CurrPage.Sub.Page.GetTxt());
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('ho');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('ha' + Format(Rec."Entry No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hc' + Format(Rec."Entry No."));
        if Log.Answer('Write') then
            CurrPage.Sub.Page.SetTxt('r' + Format(Rec."Entry No."));
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the host page type, the area of its part and the part are under test.
page 58825 "LT GKM Doc Cont FC"
{
    PageType = Document;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(No; Rec."Entry No.") { ApplicationArea = All; }
            part(Sub; "LT GKM Find Card") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Mark)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Sub.Page.SetTxt('marked');
                end;
            }
            action(Ask)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('ask=' + CurrPage.Sub.Page.GetTxt());
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('ho');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('ha' + Format(Rec."Entry No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hc' + Format(Rec."Entry No."));
        if Log.Answer('Write') then
            CurrPage.Sub.Page.SetTxt('r' + Format(Rec."Entry No."));
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the host page type, the area of its part and the part are under test.
page 58826 "LT GKM Doc Cont SL"
{
    PageType = Document;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(No; Rec."Entry No.") { ApplicationArea = All; }
            part(Sub; "LT GKM Row List") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Mark)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Sub.Page.SetTxt('marked');
                end;
            }
            action(Ask)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('ask=' + CurrPage.Sub.Page.GetTxt());
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('ho');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('ha' + Format(Rec."Entry No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hc' + Format(Rec."Entry No."));
        if Log.Answer('Write') then
            CurrPage.Sub.Page.SetTxt('r' + Format(Rec."Entry No."));
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the host page type, the area of its part and the part are under test.
page 58827 "LT GKM Doc Fact PL"
{
    PageType = Document;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(No; Rec."Entry No.") { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(Sub; "LT GKM List") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Mark)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Sub.Page.SetTxt('marked');
                end;
            }
            action(Ask)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('ask=' + CurrPage.Sub.Page.GetTxt());
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('ho');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('ha' + Format(Rec."Entry No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hc' + Format(Rec."Entry No."));
        if Log.Answer('Write') then
            CurrPage.Sub.Page.SetTxt('r' + Format(Rec."Entry No."));
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the host page type, the area of its part and the part are under test.
page 58828 "LT GKM Doc Fact LL"
{
    PageType = Document;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(No; Rec."Entry No.") { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(Sub; "LT GKM Log List") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Mark)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Sub.Page.SetTxt('marked');
                end;
            }
            action(Ask)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('ask=' + CurrPage.Sub.Page.GetTxt());
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('ho');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('ha' + Format(Rec."Entry No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hc' + Format(Rec."Entry No."));
        if Log.Answer('Write') then
            CurrPage.Sub.Page.SetTxt('r' + Format(Rec."Entry No."));
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the host page type, the area of its part and the part are under test.
page 58829 "LT GKM Doc Fact LC"
{
    PageType = Document;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(No; Rec."Entry No.") { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(Sub; "LT GKM Log Card") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Mark)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Sub.Page.SetTxt('marked');
                end;
            }
            action(Ask)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('ask=' + CurrPage.Sub.Page.GetTxt());
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('ho');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('ha' + Format(Rec."Entry No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hc' + Format(Rec."Entry No."));
        if Log.Answer('Write') then
            CurrPage.Sub.Page.SetTxt('r' + Format(Rec."Entry No."));
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the host page type, the area of its part and the part are under test.
page 58830 "LT GKM Doc Fact SL"
{
    PageType = Document;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(No; Rec."Entry No.") { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(Sub; "LT GKM Row List") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Mark)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Sub.Page.SetTxt('marked');
                end;
            }
            action(Ask)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('ask=' + CurrPage.Sub.Page.GetTxt());
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('ho');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('ha' + Format(Rec."Entry No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hc' + Format(Rec."Entry No."));
        if Log.Answer('Write') then
            CurrPage.Sub.Page.SetTxt('r' + Format(Rec."Entry No."));
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the host page type, the area of its part and the part are under test.
page 58831 "LT GKM Card Cont PL"
{
    PageType = Card;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(No; Rec."Entry No.") { ApplicationArea = All; }
            part(Sub; "LT GKM List") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Mark)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Sub.Page.SetTxt('marked');
                end;
            }
            action(Ask)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('ask=' + CurrPage.Sub.Page.GetTxt());
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('ho');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('ha' + Format(Rec."Entry No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hc' + Format(Rec."Entry No."));
        if Log.Answer('Write') then
            CurrPage.Sub.Page.SetTxt('r' + Format(Rec."Entry No."));
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the host page type, the area of its part and the part are under test.
page 58832 "LT GKM Card Cont LL"
{
    PageType = Card;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(No; Rec."Entry No.") { ApplicationArea = All; }
            part(Sub; "LT GKM Log List") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Mark)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Sub.Page.SetTxt('marked');
                end;
            }
            action(Ask)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('ask=' + CurrPage.Sub.Page.GetTxt());
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('ho');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('ha' + Format(Rec."Entry No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hc' + Format(Rec."Entry No."));
        if Log.Answer('Write') then
            CurrPage.Sub.Page.SetTxt('r' + Format(Rec."Entry No."));
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the host page type, the area of its part and the part are under test.
page 58833 "LT GKM Card Cont LC"
{
    PageType = Card;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(No; Rec."Entry No.") { ApplicationArea = All; }
            part(Sub; "LT GKM Log Card") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Mark)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Sub.Page.SetTxt('marked');
                end;
            }
            action(Ask)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('ask=' + CurrPage.Sub.Page.GetTxt());
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('ho');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('ha' + Format(Rec."Entry No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hc' + Format(Rec."Entry No."));
        if Log.Answer('Write') then
            CurrPage.Sub.Page.SetTxt('r' + Format(Rec."Entry No."));
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the host page type, the area of its part and the part are under test.
page 58834 "LT GKM Card Fact PL"
{
    PageType = Card;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(No; Rec."Entry No.") { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(Sub; "LT GKM List") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Mark)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Sub.Page.SetTxt('marked');
                end;
            }
            action(Ask)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('ask=' + CurrPage.Sub.Page.GetTxt());
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('ho');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('ha' + Format(Rec."Entry No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hc' + Format(Rec."Entry No."));
        if Log.Answer('Write') then
            CurrPage.Sub.Page.SetTxt('r' + Format(Rec."Entry No."));
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the host page type, the area of its part and the part are under test.
page 58835 "LT GKM Card Fact LL"
{
    PageType = Card;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(No; Rec."Entry No.") { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(Sub; "LT GKM Log List") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Mark)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Sub.Page.SetTxt('marked');
                end;
            }
            action(Ask)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('ask=' + CurrPage.Sub.Page.GetTxt());
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('ho');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('ha' + Format(Rec."Entry No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hc' + Format(Rec."Entry No."));
        if Log.Answer('Write') then
            CurrPage.Sub.Page.SetTxt('r' + Format(Rec."Entry No."));
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the host page type, the area of its part and the part are under test.
page 58836 "LT GKM Card Fact LC"
{
    PageType = Card;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(No; Rec."Entry No.") { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(Sub; "LT GKM Log Card") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Mark)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Sub.Page.SetTxt('marked');
                end;
            }
            action(Ask)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('ask=' + CurrPage.Sub.Page.GetTxt());
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('ho');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('ha' + Format(Rec."Entry No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hc' + Format(Rec."Entry No."));
        if Log.Answer('Write') then
            CurrPage.Sub.Page.SetTxt('r' + Format(Rec."Entry No."));
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the host page type, the area of its part and the part are under test.
page 58837 "LT GKM Plus Cont PL"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(No; Rec."Entry No.") { ApplicationArea = All; }
            part(Sub; "LT GKM List") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Mark)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Sub.Page.SetTxt('marked');
                end;
            }
            action(Ask)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('ask=' + CurrPage.Sub.Page.GetTxt());
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('ho');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('ha' + Format(Rec."Entry No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hc' + Format(Rec."Entry No."));
        if Log.Answer('Write') then
            CurrPage.Sub.Page.SetTxt('r' + Format(Rec."Entry No."));
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the host page type, the area of its part and the part are under test.
page 58838 "LT GKM Plus Cont LL"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(No; Rec."Entry No.") { ApplicationArea = All; }
            part(Sub; "LT GKM Log List") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Mark)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Sub.Page.SetTxt('marked');
                end;
            }
            action(Ask)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('ask=' + CurrPage.Sub.Page.GetTxt());
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('ho');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('ha' + Format(Rec."Entry No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hc' + Format(Rec."Entry No."));
        if Log.Answer('Write') then
            CurrPage.Sub.Page.SetTxt('r' + Format(Rec."Entry No."));
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the host page type, the area of its part and the part are under test.
page 58839 "LT GKM Plus Cont LC"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(No; Rec."Entry No.") { ApplicationArea = All; }
            part(Sub; "LT GKM Log Card") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Mark)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Sub.Page.SetTxt('marked');
                end;
            }
            action(Ask)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('ask=' + CurrPage.Sub.Page.GetTxt());
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('ho');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('ha' + Format(Rec."Entry No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hc' + Format(Rec."Entry No."));
        if Log.Answer('Write') then
            CurrPage.Sub.Page.SetTxt('r' + Format(Rec."Entry No."));
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the host page type, the area of its part and the part are under test.
page 58840 "LT GKM Plus Fact PL"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(No; Rec."Entry No.") { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(Sub; "LT GKM List") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Mark)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Sub.Page.SetTxt('marked');
                end;
            }
            action(Ask)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('ask=' + CurrPage.Sub.Page.GetTxt());
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('ho');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('ha' + Format(Rec."Entry No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hc' + Format(Rec."Entry No."));
        if Log.Answer('Write') then
            CurrPage.Sub.Page.SetTxt('r' + Format(Rec."Entry No."));
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the host page type, the area of its part and the part are under test.
page 58841 "LT GKM Plus Fact LL"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(No; Rec."Entry No.") { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(Sub; "LT GKM Log List") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Mark)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Sub.Page.SetTxt('marked');
                end;
            }
            action(Ask)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('ask=' + CurrPage.Sub.Page.GetTxt());
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('ho');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('ha' + Format(Rec."Entry No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hc' + Format(Rec."Entry No."));
        if Log.Answer('Write') then
            CurrPage.Sub.Page.SetTxt('r' + Format(Rec."Entry No."));
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the host page type, the area of its part and the part are under test.
page 58842 "LT GKM Plus Fact LC"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(No; Rec."Entry No.") { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(Sub; "LT GKM Log Card") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Mark)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Sub.Page.SetTxt('marked');
                end;
            }
            action(Ask)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('ask=' + CurrPage.Sub.Page.GetTxt());
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('ho');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('ha' + Format(Rec."Entry No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hc' + Format(Rec."Entry No."));
        if Log.Answer('Write') then
            CurrPage.Sub.Page.SetTxt('r' + Format(Rec."Entry No."));
    end;

    var
        Log: Codeunit "SH Trace";
}
