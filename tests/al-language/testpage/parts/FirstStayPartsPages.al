// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-first-method
// Scope: in-scope
// Fixtures used: ALT Parent (60004), ALT Child (60005), ALT Universal (60000)
//
// The pages of FirstStayParts.al (codeunit 62522): hosts on ALT Parent with three parts each, every trigger logged, so a
// TestPage First, Last, Next, Previous, GoToKey, Filter.SetFilter or action shows which host and part triggers BC runs (from an
// al-runner issue, #10369). The parts: a FactBox without a SourceTable (62510, with a subscriber to its
// OnAfterGetCurrRecordEvent in codeunit 62521), a ListPart on ALT Child linked to the host row by SubPageLink (62511) and a
// ListPart on ALT Universal without a link (62512). Hosts 62513..62517 carry all three parts, and so do 62533 and 62534, the
// Worksheet host with InsertAllowed = false and with Editable = false; hosts 62518 and 62519 carry one part each. The log
// codeunit (62520) is used by test codeunit 62522 only; every page that declares it sits above the first codeunit of this file.

// local object: a part without a SourceTable whose triggers are logged is the shape under test.
page 62510 "TP FSP Info Part"
{
    PageType = CardPart;
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(InfoText; InfoText)
            {
                ApplicationArea = All;
                Caption = 'Info Text';
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('S.AGR');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('S.AGCR');
    end;

    var
        Log: Codeunit "TP FSP Log";
        InfoText: Text;
}

// local object: a ListPart linked to the host row by SubPageLink whose triggers are logged with the row they ran on.
page 62511 "TP FSP Linked Part"
{
    PageType = ListPart;
    SourceTable = "ALT Child";
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(ChildNo; Rec."Entry No.")
                {
                    ApplicationArea = All;
                }
                field(ChildCode; Rec."Code")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('L.AGR' + Format(Rec."Entry No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('L.AGCR' + Format(Rec."Entry No."));
    end;

    var
        Log: Codeunit "TP FSP Log";
}

// local object: a ListPart with a SourceTable and no SubPageLink whose triggers are logged with the row they ran on.
page 62512 "TP FSP Free Part"
{
    PageType = ListPart;
    SourceTable = "ALT Universal";
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(FreeNo; Rec."Entry No.")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('U.AGR' + Format(Rec."Entry No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('U.AGCR' + Format(Rec."Entry No."));
    end;

    var
        Log: Codeunit "TP FSP Log";
}

// local object: a List host with logged triggers, the three parts as FactBoxes and an action that calls CurrPage.Update(false).
page 62513 "TP FSP List Host"
{
    PageType = List;
    SourceTable = "ALT Parent";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(ParentNo; Rec."Entry No.")
                {
                    ApplicationArea = All;
                }
                field(ParentCode; Rec."Code")
                {
                    ApplicationArea = All;
                }
            }
        }
        area(FactBoxes)
        {
            part(Info; "TP FSP Info Part")
            {
                ApplicationArea = All;
            }
            part(Linked; "TP FSP Linked Part")
            {
                ApplicationArea = All;
                SubPageLink = "Parent Entry No." = field("Entry No.");
            }
            part(Free; "TP FSP Free Part")
            {
                ApplicationArea = All;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Upd)
            {
                ApplicationArea = All;
                Caption = 'Update';

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR' + Format(Rec."Entry No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR' + Format(Rec."Entry No."));
    end;

    var
        Log: Codeunit "TP FSP Log";
}

// local object: a Card host with logged triggers, the two sourced parts in Content, the FactBox and the Update action.
page 62514 "TP FSP Card Host"
{
    PageType = Card;
    SourceTable = "ALT Parent";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(ParentNo; Rec."Entry No.")
                {
                    ApplicationArea = All;
                }
                field(ParentCode; Rec."Code")
                {
                    ApplicationArea = All;
                }
            }
            part(Linked; "TP FSP Linked Part")
            {
                ApplicationArea = All;
                SubPageLink = "Parent Entry No." = field("Entry No.");
            }
            part(Free; "TP FSP Free Part")
            {
                ApplicationArea = All;
            }
        }
        area(FactBoxes)
        {
            part(Info; "TP FSP Info Part")
            {
                ApplicationArea = All;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Upd)
            {
                ApplicationArea = All;
                Caption = 'Update';

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR' + Format(Rec."Entry No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR' + Format(Rec."Entry No."));
    end;

    var
        Log: Codeunit "TP FSP Log";
}

// local object: a Document host with logged triggers and the three parts, laid out as on the Card host.
page 62515 "TP FSP Doc Host"
{
    PageType = Document;
    SourceTable = "ALT Parent";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(ParentNo; Rec."Entry No.")
                {
                    ApplicationArea = All;
                }
                field(ParentCode; Rec."Code")
                {
                    ApplicationArea = All;
                }
            }
            part(Linked; "TP FSP Linked Part")
            {
                ApplicationArea = All;
                SubPageLink = "Parent Entry No." = field("Entry No.");
            }
            part(Free; "TP FSP Free Part")
            {
                ApplicationArea = All;
            }
        }
        area(FactBoxes)
        {
            part(Info; "TP FSP Info Part")
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR' + Format(Rec."Entry No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR' + Format(Rec."Entry No."));
    end;

    var
        Log: Codeunit "TP FSP Log";
}

// local object: a ListPlus host with logged triggers and the three parts, laid out as on the Card host.
page 62516 "TP FSP ListPlus Host"
{
    PageType = ListPlus;
    SourceTable = "ALT Parent";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(ParentNo; Rec."Entry No.")
                {
                    ApplicationArea = All;
                }
                field(ParentCode; Rec."Code")
                {
                    ApplicationArea = All;
                }
            }
            part(Linked; "TP FSP Linked Part")
            {
                ApplicationArea = All;
                SubPageLink = "Parent Entry No." = field("Entry No.");
            }
            part(Free; "TP FSP Free Part")
            {
                ApplicationArea = All;
            }
        }
        area(FactBoxes)
        {
            part(Info; "TP FSP Info Part")
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR' + Format(Rec."Entry No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR' + Format(Rec."Entry No."));
    end;

    var
        Log: Codeunit "TP FSP Log";
}

// local object: a Worksheet host with logged triggers, a repeater and the three parts as FactBoxes.
page 62517 "TP FSP Wks Host"
{
    PageType = Worksheet;
    SourceTable = "ALT Parent";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(ParentNo; Rec."Entry No.")
                {
                    ApplicationArea = All;
                }
                field(ParentCode; Rec."Code")
                {
                    ApplicationArea = All;
                }
            }
        }
        area(FactBoxes)
        {
            part(Info; "TP FSP Info Part")
            {
                ApplicationArea = All;
            }
            part(Linked; "TP FSP Linked Part")
            {
                ApplicationArea = All;
                SubPageLink = "Parent Entry No." = field("Entry No.");
            }
            part(Free; "TP FSP Free Part")
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR' + Format(Rec."Entry No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR' + Format(Rec."Entry No."));
    end;

    var
        Log: Codeunit "TP FSP Log";
}

// local object: a List host without triggers whose only part is the sourceless FactBox (the shape of the al-runner issue).
page 62518 "TP FSP List Info Host"
{
    PageType = List;
    SourceTable = "ALT Parent";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(ParentNo; Rec."Entry No.")
                {
                    ApplicationArea = All;
                }
            }
        }
        area(FactBoxes)
        {
            part(Info; "TP FSP Info Part")
            {
                ApplicationArea = All;
            }
        }
    }
}

// local object: a Card host with logged triggers whose only part is the linked ListPart (the shape of the al-runner issue).
page 62519 "TP FSP Card Linked Host"
{
    PageType = Card;
    SourceTable = "ALT Parent";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(ParentNo; Rec."Entry No.")
                {
                    ApplicationArea = All;
                }
            }
            part(Linked; "TP FSP Linked Part")
            {
                ApplicationArea = All;
                SubPageLink = "Parent Entry No." = field("Entry No.");
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR' + Format(Rec."Entry No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR' + Format(Rec."Entry No."));
    end;

    var
        Log: Codeunit "TP FSP Log";
}

// local object: the Worksheet host of 62517 with InsertAllowed = false.
page 62533 "TP FSP Wks NoInsert Host"
{
    PageType = Worksheet;
    InsertAllowed = false;
    SourceTable = "ALT Parent";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(ParentNo; Rec."Entry No.")
                {
                    ApplicationArea = All;
                }
                field(ParentCode; Rec."Code")
                {
                    ApplicationArea = All;
                }
            }
        }
        area(FactBoxes)
        {
            part(Info; "TP FSP Info Part")
            {
                ApplicationArea = All;
            }
            part(Linked; "TP FSP Linked Part")
            {
                ApplicationArea = All;
                SubPageLink = "Parent Entry No." = field("Entry No.");
            }
            part(Free; "TP FSP Free Part")
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR' + Format(Rec."Entry No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR' + Format(Rec."Entry No."));
    end;

    var
        Log: Codeunit "TP FSP Log";
}

// local object: the Worksheet host of 62517 with Editable = false.
page 62534 "TP FSP Wks ReadOnly Host"
{
    PageType = Worksheet;
    Editable = false;
    SourceTable = "ALT Parent";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(ParentNo; Rec."Entry No.")
                {
                    ApplicationArea = All;
                }
                field(ParentCode; Rec."Code")
                {
                    ApplicationArea = All;
                }
            }
        }
        area(FactBoxes)
        {
            part(Info; "TP FSP Info Part")
            {
                ApplicationArea = All;
            }
            part(Linked; "TP FSP Linked Part")
            {
                ApplicationArea = All;
                SubPageLink = "Parent Entry No." = field("Entry No.");
            }
            part(Free; "TP FSP Free Part")
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR' + Format(Rec."Entry No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR' + Format(Rec."Entry No."));
    end;

    var
        Log: Codeunit "TP FSP Log";
}

// local object: a host without a PageType (BC opens it as a Card page), laid out and logged as the Card host.
page 62535 "TP FSP NoType Host"
{
    SourceTable = "ALT Parent";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(ParentNo; Rec."Entry No.")
                {
                    ApplicationArea = All;
                }
                field(ParentCode; Rec."Code")
                {
                    ApplicationArea = All;
                }
            }
            part(Linked; "TP FSP Linked Part")
            {
                ApplicationArea = All;
                SubPageLink = "Parent Entry No." = field("Entry No.");
            }
            part(Free; "TP FSP Free Part")
            {
                ApplicationArea = All;
            }
        }
        area(FactBoxes)
        {
            part(Info; "TP FSP Info Part")
            {
                ApplicationArea = All;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Upd)
            {
                ApplicationArea = All;
                Caption = 'Update';

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR' + Format(Rec."Entry No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR' + Format(Rec."Entry No."));
    end;

    var
        Log: Codeunit "TP FSP Log";
}

// local object: the trigger log the pages above write and test codeunit 62522 alone reads and resets.
codeunit 62520 "TP FSP Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Reset()
    begin
        Entries := '';
    end;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take(): Text
    var
        Result: Text;
    begin
        Result := Entries;
        Entries := '';
        exit(Result);
    end;
}

// local object: a subscriber to the sourceless part's OnAfterGetCurrRecordEvent, logged next to the part's own trigger.
codeunit 62521 "TP FSP Info Sub"
{
    [EventSubscriber(ObjectType::Page, Page::"TP FSP Info Part", 'OnAfterGetCurrRecordEvent', '', false, false)]
    local procedure InfoPartOnAfterGetCurrRecord()
    var
        Log: Codeunit "TP FSP Log";
    begin
        Log.Add('S.Sub');
    end;
}


// local object: a ListPart on ALT Child the hosts show with a SubPageView and no SubPageLink; its triggers log V. and the row they ran on.
page 62523 "TP FSP View Part"
{
    PageType = ListPart;
    SourceTable = "ALT Child";
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(VNo; Rec."Entry No.")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('V.AGR' + Format(Rec."Entry No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('V.AGCR' + Format(Rec."Entry No."));
    end;

    var
        Log: Codeunit "TP FSP Log";
}

// local object: a ListPart on ALT Child the hosts link by a field outside their primary key (Code); its triggers log K. and the row they ran on.
page 62524 "TP FSP Code Link Part"
{
    PageType = ListPart;
    SourceTable = "ALT Child";
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(KNo; Rec."Entry No.")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('K.AGR' + Format(Rec."Entry No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('K.AGCR' + Format(Rec."Entry No."));
    end;

    var
        Log: Codeunit "TP FSP Log";
}

// local object: a ListPart on ALT Child the hosts link by a const term only; its triggers log C. and the row they ran on.
page 62525 "TP FSP Const Link Part"
{
    PageType = ListPart;
    SourceTable = "ALT Child";
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(CNo; Rec."Entry No.")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('C.AGR' + Format(Rec."Entry No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C.AGCR' + Format(Rec."Entry No."));
    end;

    var
        Log: Codeunit "TP FSP Log";
}

// local object: a ListPart on ALT Child with a SourceTableView of its own, linked by the hosts; its triggers log O. and the row they ran on.
page 62526 "TP FSP Own View Part"
{
    PageType = ListPart;
    SourceTable = "ALT Child";
    SourceTableView = sorting("Entry No.") order(descending);
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(ONo; Rec."Entry No.")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('O.AGR' + Format(Rec."Entry No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('O.AGCR' + Format(Rec."Entry No."));
    end;

    var
        Log: Codeunit "TP FSP Log";
}

// local object: a linked ListPart on ALT Child the hosts hide with a Visible expression; its triggers log X. and the row they ran on.
page 62527 "TP FSP Hidden Part"
{
    PageType = ListPart;
    SourceTable = "ALT Child";
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(XNo; Rec."Entry No.")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('X.AGR' + Format(Rec."Entry No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('X.AGCR' + Format(Rec."Entry No."));
    end;

    var
        Log: Codeunit "TP FSP Log";
}

// local object: a CardPart on ALT Child that page extensions add to the hosts' FactBoxes, linked by the hosts; its triggers log
// D. and the row they ran on.
page 62528 "TP FSP Src Card Part"
{
    PageType = CardPart;
    SourceTable = "ALT Child";
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(DNo; Rec."Entry No.")
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('D.AGR' + Format(Rec."Entry No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('D.AGCR' + Format(Rec."Entry No."));
    end;

    var
        Log: Codeunit "TP FSP Log";
}

// local object: a List host with logged triggers whose FactBoxes are the parts of the other kinds (SubPageView, a link by Code,
// a const link, an own SourceTableView, hidden by a Visible expression); its page extension adds the sourced CardPart.
page 62529 "TP FSP List Wide Host"
{
    PageType = List;
    SourceTable = "ALT Parent";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(ParentNo; Rec."Entry No.")
                {
                    ApplicationArea = All;
                }
                field(ParentCode; Rec."Code")
                {
                    ApplicationArea = All;
                }
            }
        }
        area(FactBoxes)
        {
            part(ViewPart; "TP FSP View Part")
            {
                ApplicationArea = All;
                SubPageView = where("Code" = filter('C*'));
            }
            part(CodeLink; "TP FSP Code Link Part")
            {
                ApplicationArea = All;
                SubPageLink = "Code" = field("Code");
            }
            part(ConstLink; "TP FSP Const Link Part")
            {
                ApplicationArea = All;
                SubPageLink = "Parent Entry No." = const(1);
            }
            part(OwnView; "TP FSP Own View Part")
            {
                ApplicationArea = All;
                SubPageLink = "Parent Entry No." = field("Entry No.");
            }
            part(Hidden; "TP FSP Hidden Part")
            {
                ApplicationArea = All;
                SubPageLink = "Parent Entry No." = field("Entry No.");
                Visible = ShowHidden;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR' + Format(Rec."Entry No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR' + Format(Rec."Entry No."));
    end;

    var
        Log: Codeunit "TP FSP Log";
        ShowHidden: Boolean;
}

// local object: a Card host with logged triggers and the parts of the List Wide host in Content; its page extension adds the
// sourced CardPart to the FactBoxes.
page 62530 "TP FSP Card Wide Host"
{
    PageType = Card;
    SourceTable = "ALT Parent";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(ParentNo; Rec."Entry No.")
                {
                    ApplicationArea = All;
                }
                field(ParentCode; Rec."Code")
                {
                    ApplicationArea = All;
                }
            }
            part(ViewPart; "TP FSP View Part")
            {
                ApplicationArea = All;
                SubPageView = where("Code" = filter('C*'));
            }
            part(CodeLink; "TP FSP Code Link Part")
            {
                ApplicationArea = All;
                SubPageLink = "Code" = field("Code");
            }
            part(ConstLink; "TP FSP Const Link Part")
            {
                ApplicationArea = All;
                SubPageLink = "Parent Entry No." = const(1);
            }
            part(OwnView; "TP FSP Own View Part")
            {
                ApplicationArea = All;
                SubPageLink = "Parent Entry No." = field("Entry No.");
            }
            part(Hidden; "TP FSP Hidden Part")
            {
                ApplicationArea = All;
                SubPageLink = "Parent Entry No." = field("Entry No.");
                Visible = ShowHidden;
            }
        }
        area(FactBoxes)
        {
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR' + Format(Rec."Entry No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR' + Format(Rec."Entry No."));
    end;

    var
        Log: Codeunit "TP FSP Log";
        ShowHidden: Boolean;
}

// local object: the page extension that adds the sourced CardPart, linked by the host's Entry No., to the List Wide host.
pageextension 62531 "TP FSP List Wide Ext" extends "TP FSP List Wide Host"
{
    layout
    {
        addfirst(FactBoxes)
        {
            part(SrcCard; "TP FSP Src Card Part")
            {
                ApplicationArea = All;
                SubPageLink = "Parent Entry No." = field("Entry No.");
            }
        }
    }
}

// local object: the page extension that adds the sourced CardPart, linked by the host's Entry No., to the Card Wide host.
pageextension 62532 "TP FSP Card Wide Ext" extends "TP FSP Card Wide Host"
{
    layout
    {
        addfirst(FactBoxes)
        {
            part(SrcCard; "TP FSP Src Card Part")
            {
                ApplicationArea = All;
                SubPageLink = "Parent Entry No." = field("Entry No.");
            }
        }
    }
}