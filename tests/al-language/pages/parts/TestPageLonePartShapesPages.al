// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/
//   dev-itpro/developer/devenv-page-part-object (a part without SubPageLink)
// Scope: in-scope (Cloud-compatible)
// Fixtures used: none, the pages below log the rows they read; BC versions: 27.5+
//

// local object: a host and parts without SubPageLink, whose triggers log what they read
table 97692 "TP Lone Shp Host"
{
    fields { field(1; "No."; Code[10]) { } }
    keys { key(PK; "No.") { } }
}

// local object: a host and parts without SubPageLink, whose triggers log what they read
table 97693 "TP Lone Shp Line"
{
    fields { field(1; "No."; Code[10]) { } field(2; Note; Text[30]) { } }
    keys { key(PK; "No.") { } }
}

// local object: a host and parts without SubPageLink, whose triggers log what they read
codeunit 97326 "TP Lone Shp Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;

    [EventSubscriber(ObjectType::Page, Page::"TP Lone Shp Sub", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure OnRow(var Rec: Record "TP Lone Shp Line")
    begin
        Add('sub' + Rec."No.");
    end;
}

// local object: a host and parts without SubPageLink, whose triggers log what they read
pageextension 95890 "TP Lone Shp Ext Ext" extends "TP Lone Shp Ext"
{
    trigger OnAfterGetRecord()
    begin
        Log.Add('ext' + Rec."No.");
    end;

    var
        Log: Codeunit "TP Lone Shp Log";
}

// local object: a host and parts without SubPageLink, whose triggers log what they read
page 95890 "TP Lone Shp Lines"
{
    PageType = ListPart;
    ApplicationArea = All;
    SourceTable = "TP Lone Shp Line";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineNo; Rec."No.") { }
            }
        }
    }

    procedure RowNo(): Text
    begin
        exit(Rec."No.");
    end;
}

// local object: a host and parts without SubPageLink, whose triggers log what they read
page 95891 "TP Lone Shp Ext"
{
    PageType = ListPart;
    ApplicationArea = All;
    SourceTable = "TP Lone Shp Line";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineNo; Rec."No.") { }
            }
        }
    }
}

// local object: a host and parts without SubPageLink, whose triggers log what they read
page 95892 "TP Lone Shp Sub"
{
    PageType = ListPart;
    ApplicationArea = All;
    SourceTable = "TP Lone Shp Line";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineNo; Rec."No.") { }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('own' + Rec."No.");
    end;

    var
        Log: Codeunit "TP Lone Shp Log";
}

// local object: a host and parts without SubPageLink, whose triggers log what they read
page 95893 "TP Lone Shp Act"
{
    PageType = ListPart;
    ApplicationArea = All;
    SourceTable = "TP Lone Shp Line";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineNo; Rec."No.") { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(LogRow)
            {
                trigger OnAction()
                begin
                    Log.Add('act' + Rec."No.");
                end;
            }
            action(NextRow)
            {
                trigger OnAction()
                begin
                    Rec.Next();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    var
        Log: Codeunit "TP Lone Shp Log";
}

// local object: a host and parts without SubPageLink, whose triggers log what they read
page 95894 "TP Lone Shp Calc"
{
    PageType = ListPart;
    ApplicationArea = All;
    SourceTable = "TP Lone Shp Line";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineNo; Rec."No.") { }
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        Seen := Rec."No.";
    end;

    var
        Seen: Text;

    procedure SeenNo(): Text
    begin
        exit(Seen);
    end;
}

// local object: a host and parts without SubPageLink, whose triggers log what they read
page 95895 "TP Lone Shp Card Host"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "TP Lone Shp Host";

    layout
    {
        area(Content)
        {
            part(Lead; "TP Lone Shp Lines") { }
            part(Follow; "TP Lone Shp Lines") { Provider = Lead; SubPageLink = "No." = field("No."); }
            part(Hidden; "TP Lone Shp Lines") { Visible = false; }
            part(Ext; "TP Lone Shp Ext") { }
            part(Sub; "TP Lone Shp Sub") { }
            part(Act; "TP Lone Shp Act") { }
            part(Calc; "TP Lone Shp Calc") { }
        }
    }

    actions
    {
        area(Processing)
        {
            action(AskPart)
            {
                trigger OnAction()
                begin
                    Log.Add('ask' + CurrPage.Lead.Page.RowNo() + '/' + CurrPage.Calc.Page.SeenNo());
                end;
            }
        }
    }

    var
        Log: Codeunit "TP Lone Shp Log";
}

// local object: a host and parts without SubPageLink, whose triggers log what they read
page 95896 "TP Lone Shp Document Host"
{
    PageType = Document;
    ApplicationArea = All;
    SourceTable = "TP Lone Shp Host";

    layout
    {
        area(Content)
        {
            part(Lead; "TP Lone Shp Lines") { }
            part(Follow; "TP Lone Shp Lines") { Provider = Lead; SubPageLink = "No." = field("No."); }
            part(Hidden; "TP Lone Shp Lines") { Visible = false; }
            part(Ext; "TP Lone Shp Ext") { }
            part(Sub; "TP Lone Shp Sub") { }
            part(Act; "TP Lone Shp Act") { }
            part(Calc; "TP Lone Shp Calc") { }
        }
    }

    actions
    {
        area(Processing)
        {
            action(AskPart)
            {
                trigger OnAction()
                begin
                    Log.Add('ask' + CurrPage.Lead.Page.RowNo() + '/' + CurrPage.Calc.Page.SeenNo());
                end;
            }
        }
    }

    var
        Log: Codeunit "TP Lone Shp Log";
}

// local object: a host and parts without SubPageLink, whose triggers log what they read
page 95897 "TP Lone Shp ListPlus Host"
{
    PageType = ListPlus;
    ApplicationArea = All;
    SourceTable = "TP Lone Shp Host";

    layout
    {
        area(Content)
        {
            part(Lead; "TP Lone Shp Lines") { }
            part(Follow; "TP Lone Shp Lines") { Provider = Lead; SubPageLink = "No." = field("No."); }
            part(Hidden; "TP Lone Shp Lines") { Visible = false; }
            part(Ext; "TP Lone Shp Ext") { }
            part(Sub; "TP Lone Shp Sub") { }
            part(Act; "TP Lone Shp Act") { }
            part(Calc; "TP Lone Shp Calc") { }
        }
    }

    actions
    {
        area(Processing)
        {
            action(AskPart)
            {
                trigger OnAction()
                begin
                    Log.Add('ask' + CurrPage.Lead.Page.RowNo() + '/' + CurrPage.Calc.Page.SeenNo());
                end;
            }
        }
    }

    var
        Log: Codeunit "TP Lone Shp Log";
}

// local object: a host and parts without SubPageLink, whose triggers log what they read
page 95898 "TP Lone Shp NavigatePage Host"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "TP Lone Shp Host";

    layout
    {
        area(Content)
        {
            part(Lead; "TP Lone Shp Lines") { }
            part(Follow; "TP Lone Shp Lines") { Provider = Lead; SubPageLink = "No." = field("No."); }
            part(Hidden; "TP Lone Shp Lines") { Visible = false; }
            part(Ext; "TP Lone Shp Ext") { }
            part(Sub; "TP Lone Shp Sub") { }
            part(Act; "TP Lone Shp Act") { }
            part(Calc; "TP Lone Shp Calc") { }
        }
    }

    actions
    {
        area(Processing)
        {
            action(AskPart)
            {
                trigger OnAction()
                begin
                    Log.Add('ask' + CurrPage.Lead.Page.RowNo() + '/' + CurrPage.Calc.Page.SeenNo());
                end;
            }
        }
    }

    var
        Log: Codeunit "TP Lone Shp Log";
}

// local object: a host and parts without SubPageLink, whose triggers log what they read
page 95899 "TP Lone Shp Worksheet Host"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "TP Lone Shp Host";

    layout
    {
        area(Content)
        {
            part(Lead; "TP Lone Shp Lines") { }
            part(Follow; "TP Lone Shp Lines") { Provider = Lead; SubPageLink = "No." = field("No."); }
            part(Hidden; "TP Lone Shp Lines") { Visible = false; }
            part(Ext; "TP Lone Shp Ext") { }
            part(Sub; "TP Lone Shp Sub") { }
            part(Act; "TP Lone Shp Act") { }
            part(Calc; "TP Lone Shp Calc") { }
        }
    }

    actions
    {
        area(Processing)
        {
            action(AskPart)
            {
                trigger OnAction()
                begin
                    Log.Add('ask' + CurrPage.Lead.Page.RowNo() + '/' + CurrPage.Calc.Page.SeenNo());
                end;
            }
        }
    }

    var
        Log: Codeunit "TP Lone Shp Log";
}

// local object: a host and parts without SubPageLink, whose triggers log what they read
page 95900 "TP Lone Shp Dialog Host"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "TP Lone Shp Host";

    layout
    {
        area(Content)
        {
            part(Lead; "TP Lone Shp Lines") { }
            part(Follow; "TP Lone Shp Lines") { Provider = Lead; SubPageLink = "No." = field("No."); }
            part(Hidden; "TP Lone Shp Lines") { Visible = false; }
            part(Ext; "TP Lone Shp Ext") { }
            part(Sub; "TP Lone Shp Sub") { }
            part(Act; "TP Lone Shp Act") { }
            part(Calc; "TP Lone Shp Calc") { }
        }
    }

    actions
    {
        area(Processing)
        {
            action(AskPart)
            {
                trigger OnAction()
                begin
                    Log.Add('ask' + CurrPage.Lead.Page.RowNo() + '/' + CurrPage.Calc.Page.SeenNo());
                end;
            }
        }
    }

    var
        Log: Codeunit "TP Lone Shp Log";
}

// local object: a host and parts without SubPageLink, whose triggers log what they read
page 95901 "TP Lone Shp Sourceless Host"
{
    PageType = Card;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            part(Lead; "TP Lone Shp Lines") { }
            part(Hidden; "TP Lone Shp Lines") { Visible = false; }
            part(Ext; "TP Lone Shp Ext") { }
            part(Sub; "TP Lone Shp Sub") { }
            part(Act; "TP Lone Shp Act") { }
            part(Calc; "TP Lone Shp Calc") { }
        }
    }

    actions
    {
        area(Processing)
        {
            action(AskPart)
            {
                trigger OnAction()
                begin
                    Log.Add('ask' + CurrPage.Lead.Page.RowNo() + '/' + CurrPage.Calc.Page.SeenNo());
                end;
            }
        }
    }

    var
        Log: Codeunit "TP Lone Shp Log";
}

// local object: a host and parts without SubPageLink, whose triggers log what they read
page 95902 "TP Lone Shp Get Lines"
{
    PageType = ListPart;
    SourceTable = "TP Lone Shp Line";
    SourceTableTemporary = true;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineNo; Rec."No.") { }
            }
        }
    }

    trigger OnOpenPage()
    begin
        AddLine('A1');
        AddLine('B2');
        AddLine('B3');
        Rec.Get('B2');
    end;

    local procedure AddLine(LineNo: Code[10])
    begin
        Rec."No." := LineNo;
        Rec.Insert();
    end;
}

// local object: a host and parts without SubPageLink, whose triggers log what they read
page 95903 "TP Lone Shp Get Card Host"
{
    PageType = Card;
    SourceTable = "TP Lone Shp Host";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { }
            part(Lines; "TP Lone Shp Get Lines") { }
        }
    }
}

// local object: a host and parts without SubPageLink, whose triggers log what they read
page 95904 "TP Lone Shp Get Document Host"
{
    PageType = Document;
    SourceTable = "TP Lone Shp Host";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { }
            part(Lines; "TP Lone Shp Get Lines") { }
        }
    }
}

// local object: a host and parts without SubPageLink, whose triggers log what they read
page 95905 "TP Lone Shp Get ListPlus Host"
{
    PageType = ListPlus;
    SourceTable = "TP Lone Shp Host";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { }
            part(Lines; "TP Lone Shp Get Lines") { }
        }
    }
}

// local object: a host and parts without SubPageLink, whose triggers log what they read
page 95906 "TP Lone Shp Quiet Lines"
{
    PageType = ListPart;
    SourceTable = "TP Lone Shp Line";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineNo; Rec."No.") { }
            }
        }
    }
}

// local object: a host and parts without SubPageLink, whose triggers log what they read
page 95907 "TP Lone Shp Quiet Host"
{
    PageType = Card;
    SourceTable = "TP Lone Shp Host";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { }
            part(Lines; "TP Lone Shp Quiet Lines") { }
            part(Filled; "TP Lone Shp Get Lines") { }
            part(Away; "TP Lone Shp Quiet Lines") { Visible = false; }
        }
    }
}
