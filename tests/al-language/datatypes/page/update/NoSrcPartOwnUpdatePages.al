// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures used: ALT Universal (60000)
//
// The pages of NoSrcPartOwnUpdate.al (codeunit 62470): a FactBox part WITHOUT a source table whose own procedure sets a
// page global and then calls the part's OWN CurrPage.Update, driven from its host through CurrPage.<part>.Page.<procedure>
// (from an al-runner issue, #10340). TestPageNoSrcPart_Hosts.al has only the HOST call Update; here the part calls it on itself.
//
// The plain part (62450) declares no trigger, so the shape is the one real code has; the parts of cell 15 (62458..62461) each add
// one trigger or one subscriber. Their SetMessage logs "PartSet" before and "PartUpdated" after the Update (procedure code, not a
// trigger) so the log places a part trigger inside or outside the Update call. The log codeunit (62468) is used by test codeunit
// 62470 only; every page that declares it sits above the first codeunit of this file.

// local object: the part's own procedure with its own CurrPage.Update on a page without a SourceTable is the shape under test.
page 62450 "TP NSU Msg Part"
{
    PageType = CardPart;
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(MsgText; MessageText)
            {
                ApplicationArea = All;
                Caption = 'Message Text';
            }
        }
    }

    procedure SetMessage(NewMessage: Text)
    begin
        MessageText := NewMessage;
        CurrPage.Update(false);
    end;

    procedure SetMessageSaved(NewMessage: Text)
    begin
        MessageText := NewMessage;
        CurrPage.Update(true);
    end;

    procedure SetMessageBare(NewMessage: Text)
    begin
        MessageText := NewMessage;
        CurrPage.Update();
    end;

    procedure SetMessageQuiet(NewMessage: Text)
    begin
        MessageText := NewMessage;
    end;

    var
        MessageText: Text;
}

// local object: the base host (List with a SourceTable, the part in FactBoxes); its actions and its Note control are the routes under test.
page 62451 "TP NSU Row List"
{
    PageType = List;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; }
                field(HostMessage; Rec."Text Field") { ApplicationArea = All; }
                field(Note; NoteText)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        CurrPage.MessagePart.Page.SetMessage(NoteText);
                    end;
                }
            }
        }
        area(FactBoxes)
        {
            part(MessagePart; "TP NSU Msg Part") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ShowMsg)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.MessagePart.Page.SetMessage(Rec."Text Field");
                end;
            }
            action(ShowMsgSaved)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.MessagePart.Page.SetMessageSaved(Rec."Text Field");
                end;
            }
            action(ShowMsgBare)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.MessagePart.Page.SetMessageBare(Rec."Text Field");
                end;
            }
            action(ShowMsgQuiet)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.MessagePart.Page.SetMessageQuiet(Rec."Text Field");
                end;
            }
            action(ShowMsgThenError)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.MessagePart.Page.SetMessage(Rec."Text Field");
                    Error('NSU stopped after the part update');
                end;
            }
            action(ShowMsgHostUpdate)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.MessagePart.Page.SetMessage(Rec."Text Field");
                    CurrPage.Update(false);
                end;
            }
        }
    }

    var
        NoteText: Text;
}

// local object: the same part placed in the Content area of a List host (not in FactBoxes).
page 62452 "TP NSU Content List"
{
    PageType = List;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; }
                field(HostMessage; Rec."Text Field") { ApplicationArea = All; }
            }
            part(MessagePart; "TP NSU Msg Part") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ShowMsg)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.MessagePart.Page.SetMessage(Rec."Text Field");
                end;
            }
        }
    }
}

// local object: the same part with Visible = false on its part control.
page 62453 "TP NSU Hidden List"
{
    PageType = List;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; }
                field(HostMessage; Rec."Text Field") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(MessagePart; "TP NSU Msg Part")
            {
                ApplicationArea = All;
                Visible = false;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ShowMsg)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.MessagePart.Page.SetMessage(Rec."Text Field");
                end;
            }
        }
    }
}

// local object: a ListPart without a SourceTable (field outside any repeater) as the part type under test.
page 62454 "TP NSU Msg ListPart"
{
    PageType = ListPart;
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(MsgText; MessageText)
            {
                ApplicationArea = All;
                Caption = 'Message Text';
            }
        }
    }

    procedure SetMessage(NewMessage: Text)
    begin
        MessageText := NewMessage;
        CurrPage.Update(false);
    end;

    var
        MessageText: Text;
}

// local object: the List host of the sourceless ListPart.
page 62455 "TP NSU ListPart Host"
{
    PageType = List;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; }
                field(HostMessage; Rec."Text Field") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(MessagePart; "TP NSU Msg ListPart") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ShowMsg)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.MessagePart.Page.SetMessage(Rec."Text Field");
                end;
            }
        }
    }
}

// local object: a Card host with a SourceTable and no page trigger at all.
page 62456 "TP NSU Plain Card"
{
    PageType = Card;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; }
                field(HostMessage; Rec."Text Field") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(MessagePart; "TP NSU Msg Part") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ShowMsg)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.MessagePart.Page.SetMessage(Rec."Text Field");
                end;
            }
        }
    }
}

// local object: a part linked to the host by SubPageLink whose OnAfterGetRecord is logged (cell 11).
page 62457 "TP NSU Linked Part"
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
                field(LinkedNo; Rec."Entry No.") { ApplicationArea = All; }
                field(LinkedMessage; Rec."Text Field") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('LinkedAGR');
    end;

    var
        Log: Codeunit "TP NSU Log";
}

// local object: part with an OnAfterGetCurrRecord trigger (cell 15a).
page 62458 "TP NSU AGCR Part"
{
    PageType = CardPart;
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(MsgText; MessageText) { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('PartAGCR');
    end;

    procedure SetMessage(NewMessage: Text)
    begin
        MessageText := NewMessage;
        Log.Add('PartSet');
        CurrPage.Update(false);
        Log.Add('PartUpdated');
    end;

    var
        Log: Codeunit "TP NSU Log";
        MessageText: Text;
}

// local object: part with an OnAfterGetRecord trigger (cell 15b).
page 62459 "TP NSU AGR Part"
{
    PageType = CardPart;
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(MsgText; MessageText) { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('PartAGR');
    end;

    procedure SetMessage(NewMessage: Text)
    begin
        MessageText := NewMessage;
        Log.Add('PartSet');
        CurrPage.Update(false);
        Log.Add('PartUpdated');
    end;

    var
        Log: Codeunit "TP NSU Log";
        MessageText: Text;
}

// local object: part with no trigger whose OnAfterGetCurrRecordEvent has a subscriber in codeunit 62469 (cell 15c).
page 62460 "TP NSU Sub Part"
{
    PageType = CardPart;
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(MsgText; MessageText) { ApplicationArea = All; }
        }
    }

    procedure SetMessage(NewMessage: Text)
    begin
        MessageText := NewMessage;
        Log.Add('PartSet');
        CurrPage.Update(false);
        Log.Add('PartUpdated');
    end;

    var
        Log: Codeunit "TP NSU Log";
        MessageText: Text;
}

// local object: part with an OnAfterGetCurrRecord trigger AND a subscriber to its OnAfterGetCurrRecordEvent (cell 15d).
page 62461 "TP NSU Both Part"
{
    PageType = CardPart;
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(MsgText; MessageText) { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('PartAGCR');
    end;

    procedure SetMessage(NewMessage: Text)
    begin
        MessageText := NewMessage;
        Log.Add('PartSet');
        CurrPage.Update(false);
        Log.Add('PartUpdated');
    end;

    var
        Log: Codeunit "TP NSU Log";
        MessageText: Text;
}

// local object: List host of the cell 15a part; its action logs "Action" and "ActionEnd" around the call.
page 62462 "TP NSU AGCR Host"
{
    PageType = List;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(MessagePart; "TP NSU AGCR Part") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ShowMsg)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('Action');
                    CurrPage.MessagePart.Page.SetMessage(Rec."Text Field");
                    Log.Add('ActionEnd');
                end;
            }
        }
    }

    var
        Log: Codeunit "TP NSU Log";
}

// local object: List host of the cell 15b part.
page 62463 "TP NSU AGR Host"
{
    PageType = List;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(MessagePart; "TP NSU AGR Part") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ShowMsg)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('Action');
                    CurrPage.MessagePart.Page.SetMessage(Rec."Text Field");
                    Log.Add('ActionEnd');
                end;
            }
        }
    }

    var
        Log: Codeunit "TP NSU Log";
}

// local object: List host of the cell 15c part.
page 62464 "TP NSU Sub Host"
{
    PageType = List;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(MessagePart; "TP NSU Sub Part") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ShowMsg)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('Action');
                    CurrPage.MessagePart.Page.SetMessage(Rec."Text Field");
                    Log.Add('ActionEnd');
                end;
            }
        }
    }

    var
        Log: Codeunit "TP NSU Log";
}

// local object: List host of the cell 15d part.
page 62465 "TP NSU Both Host"
{
    PageType = List;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(MessagePart; "TP NSU Both Part") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ShowMsg)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('Action');
                    CurrPage.MessagePart.Page.SetMessage(Rec."Text Field");
                    Log.Add('ActionEnd');
                end;
            }
        }
    }

    var
        Log: Codeunit "TP NSU Log";
}

// local object: a Card host with a SourceTable, OnAfterGetCurrRecord and OnAfterGetRecord (logged), a SubPageLink part and the
// sourceless FactBox (cell 11); its action logs "Action" and "ActionEnd" around the call.
page 62466 "TP NSU Logged Card"
{
    PageType = Card;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; }
                field(HostMessage; Rec."Text Field") { ApplicationArea = All; }
            }
            part(Linked; "TP NSU Linked Part")
            {
                ApplicationArea = All;
                SubPageLink = "Entry No." = field("Entry No.");
            }
        }
        area(FactBoxes)
        {
            part(MessagePart; "TP NSU Msg Part") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ShowMsg)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('Action');
                    CurrPage.MessagePart.Page.SetMessage(Rec."Text Field");
                    Log.Add('ActionEnd');
                end;
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('HostAGCR');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('HostAGR');
    end;

    var
        Log: Codeunit "TP NSU Log";
}

// local object: a Card host WITHOUT a SourceTable with the sourceless FactBox (cell 16).
page 62467 "TP NSU NoSrc Card"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(HostNote; HostNote) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(MessagePart; "TP NSU Msg Part") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ShowMsg)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.MessagePart.Page.SetMessage('Hello from the host');
                end;
            }
        }
    }

    var
        HostNote: Text;
}

// local object: the base host's shape with UpdatePropagation = Both on the part control (cell 18).
page 62471 "TP NSU Propagate List"
{
    PageType = List;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(MessagePart; "TP NSU Msg Part")
            {
                ApplicationArea = All;
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ShowMsg)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.MessagePart.Page.SetMessage(Rec."Text Field");
                end;
            }
        }
    }
}

// local object: the base host's shape whose page extension (62473) adds a logged OnAfterGetCurrRecord (cell 19).
page 62472 "TP NSU Ext Host"
{
    PageType = List;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(MessagePart; "TP NSU Msg Part") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ShowMsg)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('Action');
                    CurrPage.MessagePart.Page.SetMessage(Rec."Text Field");
                    Log.Add('ActionEnd');
                end;
            }
        }
    }

    var
        Log: Codeunit "TP NSU Log";
}

// local object: the page extension of cell 19, a host trigger declared outside the host page.
pageextension 62473 "TP NSU Ext Host AGCR" extends "TP NSU Ext Host"
{
    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "TP NSU Log";
    begin
        Log.Add('ExtAGCR');
    end;
}

// local object: the plain part without Editable = false (cell 20).
page 62474 "TP NSU Editable Part"
{
    PageType = CardPart;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(MsgText; MessageText)
            {
                ApplicationArea = All;
                Caption = 'Message Text';
            }
        }
    }

    procedure SetMessage(NewMessage: Text)
    begin
        MessageText := NewMessage;
        CurrPage.Update(false);
    end;

    var
        MessageText: Text;
}

// local object: the base host's shape with the editable part (cell 20).
page 62475 "TP NSU Editable Host"
{
    PageType = List;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(MessagePart; "TP NSU Editable Part") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ShowMsg)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.MessagePart.Page.SetMessage(Rec."Text Field");
                end;
            }
        }
    }
}

// local object: a Document host with a SourceTable and the sourceless FactBox (cell 21).
page 62476 "TP NSU Doc Host"
{
    PageType = Document;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(MessagePart; "TP NSU Msg Part") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ShowMsg)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.MessagePart.Page.SetMessage(Rec."Text Field");
                end;
            }
        }
    }
}

// local object: a ListPlus host with a SourceTable and the sourceless FactBox (cell 22).
page 62477 "TP NSU ListPlus Host"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(MessagePart; "TP NSU Msg Part") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ShowMsg)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.MessagePart.Page.SetMessage(Rec."Text Field");
                end;
            }
        }
    }
}

// local object: a Worksheet host with a SourceTable and the sourceless FactBox (cell 23).
page 62478 "TP NSU Worksheet Host"
{
    PageType = Worksheet;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(MessagePart; "TP NSU Msg Part") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ShowMsg)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.MessagePart.Page.SetMessage(Rec."Text Field");
                end;
            }
        }
    }
}

// local object: a List host whose OnAfterGetCurrRecordEvent has a logged subscriber in codeunit 62469 (cell 25).
page 62479 "TP NSU Host Sub List"
{
    PageType = List;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(MessagePart; "TP NSU Msg Part") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ShowMsg)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('Action');
                    CurrPage.MessagePart.Page.SetMessage(Rec."Text Field");
                    Log.Add('ActionEnd');
                end;
            }
        }
    }

    var
        Log: Codeunit "TP NSU Log";
}

// local object: a List host WITHOUT a SourceTable with the sourceless FactBox (cell 26).
page 62480 "TP NSU NoSrc List"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(HostNote; HostNote) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(MessagePart; "TP NSU Msg Part") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ShowMsg)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.MessagePart.Page.SetMessage('Hello from the host');
                end;
            }
        }
    }

    var
        HostNote: Text;
}

// local object: the plain part's shape whose page extension (62482) adds a logged OnAfterGetCurrRecord (cell 27); SetMessage
// logs "PartSet" and "PartUpdated" around the Update.
page 62481 "TP NSU Ext Part"
{
    PageType = CardPart;
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(MsgText; MessageText)
            {
                ApplicationArea = All;
                Caption = 'Message Text';
            }
        }
    }

    procedure SetMessage(NewMessage: Text)
    begin
        MessageText := NewMessage;
        Log.Add('PartSet');
        CurrPage.Update(false);
        Log.Add('PartUpdated');
    end;

    var
        Log: Codeunit "TP NSU Log";
        MessageText: Text;
}

// local object: the page extension of cell 27, a part trigger declared outside the part page.
pageextension 62482 "TP NSU Ext Part AGCR" extends "TP NSU Ext Part"
{
    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "TP NSU Log";
    begin
        Log.Add('ExtPartAGCR');
    end;
}

// local object: List host of the cell 27 part; its action logs "Action" and "ActionEnd" around the call.
page 62483 "TP NSU Ext Part Host"
{
    PageType = List;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(MessagePart; "TP NSU Ext Part") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ShowMsg)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('Action');
                    CurrPage.MessagePart.Page.SetMessage(Rec."Text Field");
                    Log.Add('ActionEnd');
                end;
            }
        }
    }

    var
        Log: Codeunit "TP NSU Log";
}

// local object: an in-memory trigger log (SingleInstance) instead of the ALT Trigger Log table: cell 9 reads it after a rolled-back error.
codeunit 62468 "TP NSU Log"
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

// local object: the subscribers of cells 15c and 15d (the part page's OnAfterGetCurrRecordEvent) and of cell 25 (the host's).
codeunit 62469 "TP NSU Part Subs"
{
    [EventSubscriber(ObjectType::Page, Page::"TP NSU Sub Part", 'OnAfterGetCurrRecordEvent', '', false, false)]
    local procedure SubPartOnAfterGetCurrRecord()
    var
        Log: Codeunit "TP NSU Log";
    begin
        Log.Add('SubAGCR');
    end;

    [EventSubscriber(ObjectType::Page, Page::"TP NSU Both Part", 'OnAfterGetCurrRecordEvent', '', false, false)]
    local procedure BothPartOnAfterGetCurrRecord()
    var
        Log: Codeunit "TP NSU Log";
    begin
        Log.Add('SubAGCR');
    end;

    [EventSubscriber(ObjectType::Page, Page::"TP NSU Host Sub List", 'OnAfterGetCurrRecordEvent', '', false, false)]
    local procedure HostSubListOnAfterGetCurrRecord()
    var
        Log: Codeunit "TP NSU Log";
    begin
        Log.Add('HostSubAGCR');
    end;
}

// local object: a host with a SourceTable and no PageType property, with the sourceless FactBox (cell 28).
page 62484 "TP NSU Blank Host"
{
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(MessagePart; "TP NSU Msg Part") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ShowMsg)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.MessagePart.Page.SetMessage(Rec."Text Field");
                end;
            }
        }
    }
}

// local object: a host without a SourceTable and without a PageType property, with the sourceless FactBox (cell 29).
page 62485 "TP NSU NoSrc Blank Host"
{
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(HostNote; HostNote) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(MessagePart; "TP NSU Msg Part") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ShowMsg)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.MessagePart.Page.SetMessage('Hello from the host');
                end;
            }
        }
    }

    var
        HostNote: Text;
}

// local object: the sourceless part with PageType = Card instead of CardPart (cell 32).
page 62486 "TP NSU Card Msg Part"
{
    PageType = Card;
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(MsgText; MessageText)
            {
                ApplicationArea = All;
                Caption = 'Message Text';
            }
        }
    }

    procedure SetMessage(NewMessage: Text)
    begin
        MessageText := NewMessage;
        CurrPage.Update(false);
    end;

    var
        MessageText: Text;
}

// local object: a List host whose FactBox is the Card-type sourceless part (cell 32).
page 62487 "TP NSU Card Part Host"
{
    PageType = List;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(MessagePart; "TP NSU Card Msg Part") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ShowMsg)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.MessagePart.Page.SetMessage(Rec."Text Field");
                end;
            }
        }
    }
}

// ---- Writer NST (al-runner issue 6924): the part's own CurrPage.Update asked from a host row trigger. See the header of
// NoSrcPartOwnUpdate.al. Pages 62488, 62490..62494 and codeunit 62489.

// local object: the sourceless part of writer NST; it logs around its own Update, and SetSourceRecord takes the row as a Variant
// (the partner shape: a procedure that reads the record it is handed and calls CurrPage.Update(false)).
page 62488 "TP NSU Trig Part"
{
    PageType = CardPart;
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(MsgText; MessageText)
            {
                ApplicationArea = All;
                Caption = 'Message Text';
            }
        }
    }

    procedure SetMessage(NewMessage: Text)
    begin
        MessageText := NewMessage;
        Log.Add('PartSet');
        CurrPage.Update(false);
        Log.Add('PartUpdated');
    end;

    procedure SetMessageSaved(NewMessage: Text)
    begin
        MessageText := NewMessage;
        Log.Add('PartSet');
        CurrPage.Update(true);
        Log.Add('PartUpdated');
    end;

    procedure SetMessageQuiet(NewMessage: Text)
    begin
        MessageText := NewMessage;
        Log.Add('PartSet');
    end;

    procedure SetSourceRecord(SourceRecord: Variant)
    var
        Row: Record "ALT Universal";
        RecRef: RecordRef;
    begin
        RecRef.GetTable(SourceRecord);
        RecRef.SetTable(Row);
        MessageText := Row."Text Field";
        Log.Add('PartSet');
        CurrPage.Update(false);
        Log.Add('PartUpdated');
    end;

    var
        Log: Codeunit "TP NSU Log";
        MessageText: Text;
}

// local object: the cell's choice of host trigger, part procedure and part visibility, read by the host pages of writer NST
// (SingleInstance, so the host's triggers see what the test set before the open).
codeunit 62489 "TP NSU Trig Mode"
{
    SingleInstance = true;

    var
        SiteNo: Integer;
        CallNo: Integer;
        Show: Boolean;

    procedure Set(NewSite: Integer; NewCall: Integer; NewShow: Boolean)
    begin
        SiteNo := NewSite;
        CallNo := NewCall;
        Show := NewShow;
    end;

    procedure Wants(Site: Integer): Boolean
    begin
        exit(Site = SiteNo);
    end;

    procedure CallKind(): Integer
    begin
        exit(CallNo);
    end;

    procedure ShowPart(): Boolean
    begin
        exit(Show);
    end;
}

// local object: the partner shape's base page, a Document over ALT Universal with a FactBox of its own and no row trigger;
// the sourceless part and the trigger that feeds it come from page extension 62491.
page 62490 "TP NSU Trig Doc"
{
    PageType = Document;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(BasePart; "TP NSU Msg Part") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ShowMsg)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('Action');
                    Log.Add('ActionEnd');
                end;
            }
        }
    }

    var
        Log: Codeunit "TP NSU Log";
}

// local object: the partner shape, a page extension that adds the sourceless part with Visible bound to an extension global and
// declares OnAfterGetCurrRecord, which sets that global and hands the row to the part.
pageextension 62491 "TP NSU Trig Doc Ext" extends "TP NSU Trig Doc"
{
    layout
    {
        addlast(FactBoxes)
        {
            part(MessagePart; "TP NSU Trig Part")
            {
                ApplicationArea = All;
                Visible = ShowPart;
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('ExtAGCR');
        ShowPart := Mode.ShowPart();
        Fire(3);
    end;

    local procedure Fire(Site: Integer)
    begin
        if not Mode.Wants(Site) then
            exit;
        case Mode.CallKind() of
            1:
                CurrPage.MessagePart.Page.SetMessage(Rec."Text Field");
            2:
                CurrPage.MessagePart.Page.SetMessageSaved(Rec."Text Field");
            3:
                CurrPage.MessagePart.Page.SetMessageQuiet(Rec."Text Field");
            4:
                CurrPage.MessagePart.Page.SetSourceRecord(Rec);
        end;
    end;

    var
        Log: Codeunit "TP NSU Log";
        Mode: Codeunit "TP NSU Trig Mode";
        ShowPart: Boolean;
}

// local object: a Document host over ALT Universal whose own row triggers (OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord)
// hand the row to the sourceless part TP NSU Trig Part, the trigger and the part procedure chosen by codeunit 62489 (writer NST).
page 62492 "TP NSU Trig Doc Base"
{
    PageType = Document;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(MessagePart; "TP NSU Trig Part") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ShowMsg)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('Action');
                    Log.Add('ActionEnd');
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('HostOpen');
        Fire(1);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('HostAGR');
        Fire(2);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('HostAGCR');
        Fire(3);
    end;

    local procedure Fire(Site: Integer)
    begin
        if not Mode.Wants(Site) then
            exit;
        case Mode.CallKind() of
            1:
                CurrPage.MessagePart.Page.SetMessage(Rec."Text Field");
            2:
                CurrPage.MessagePart.Page.SetMessageSaved(Rec."Text Field");
            3:
                CurrPage.MessagePart.Page.SetMessageQuiet(Rec."Text Field");
            4:
                CurrPage.MessagePart.Page.SetSourceRecord(Rec);
        end;
    end;

    var
        Log: Codeunit "TP NSU Log";
        Mode: Codeunit "TP NSU Trig Mode";
}

// local object: a List host over ALT Universal whose own row triggers (OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord)
// hand the row to the sourceless part TP NSU Trig Part, the trigger and the part procedure chosen by codeunit 62489 (writer NST).
page 62493 "TP NSU Trig List"
{
    PageType = List;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(MessagePart; "TP NSU Trig Part") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ShowMsg)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('Action');
                    Log.Add('ActionEnd');
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('HostOpen');
        Fire(1);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('HostAGR');
        Fire(2);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('HostAGCR');
        Fire(3);
    end;

    local procedure Fire(Site: Integer)
    begin
        if not Mode.Wants(Site) then
            exit;
        case Mode.CallKind() of
            1:
                CurrPage.MessagePart.Page.SetMessage(Rec."Text Field");
            2:
                CurrPage.MessagePart.Page.SetMessageSaved(Rec."Text Field");
            3:
                CurrPage.MessagePart.Page.SetMessageQuiet(Rec."Text Field");
            4:
                CurrPage.MessagePart.Page.SetSourceRecord(Rec);
        end;
    end;

    var
        Log: Codeunit "TP NSU Log";
        Mode: Codeunit "TP NSU Trig Mode";
}

// local object: a Card host over ALT Universal whose own row triggers (OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord)
// hand the row to the sourceless part TP NSU Trig Part, the trigger and the part procedure chosen by codeunit 62489 (writer NST).
page 62494 "TP NSU Trig Card"
{
    PageType = Card;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(MessagePart; "TP NSU Trig Part") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ShowMsg)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('Action');
                    Log.Add('ActionEnd');
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('HostOpen');
        Fire(1);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('HostAGR');
        Fire(2);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('HostAGCR');
        Fire(3);
    end;

    local procedure Fire(Site: Integer)
    begin
        if not Mode.Wants(Site) then
            exit;
        case Mode.CallKind() of
            1:
                CurrPage.MessagePart.Page.SetMessage(Rec."Text Field");
            2:
                CurrPage.MessagePart.Page.SetMessageSaved(Rec."Text Field");
            3:
                CurrPage.MessagePart.Page.SetMessageQuiet(Rec."Text Field");
            4:
                CurrPage.MessagePart.Page.SetSourceRecord(Rec);
        end;
    end;

    var
        Log: Codeunit "TP NSU Log";
        Mode: Codeunit "TP NSU Trig Mode";
}

// ---- al-runner issue 10372: the part's own CurrPage.Update beyond the cells above. Pages 62497..62499, 62502, 62503, 62505, 62506,
// codeunit 62504.

// local object: the helper codeunit a part procedure calls before its Update.
codeunit 62504 "TP NSU Body Helper"
{
    procedure Decorate(Value: Text): Text
    var
        Log: Codeunit "TP NSU Log";
    begin
        Log.Add('Helper');
        exit('<' + Value + '>');
    end;
}

// local object: a part procedure that calls a codeunit; a part trigger that changes the global the part shows.
page 62502 "TP NSU Body Part"
{
    PageType = CardPart;
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(MsgText; MessageText)
            {
                ApplicationArea = All;
                Caption = 'Message Text';
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('PartAGCR');
        MessageText += '!';
    end;

    procedure SetMessage(NewMessage: Text)
    begin
        MessageText := Helper.Decorate(NewMessage);
        Log.Add('PartSet');
        CurrPage.Update(false);
        Log.Add('PartUpdated');
    end;

    var
        Log: Codeunit "TP NSU Log";
        MessageText: Text;
        Helper: Codeunit "TP NSU Body Helper";
}

// local object: a List host over the part with the richer body.
page 62503 "TP NSU Body Host"
{
    PageType = List;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(MessagePart; "TP NSU Body Part") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ShowMsg)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('Action');
                    CurrPage.MessagePart.Page.SetMessage(Rec."Text Field");
                    Log.Add('ActionEnd');
                end;
            }
        }
    }

    var
        Log: Codeunit "TP NSU Log";
}

// local object: a List host with OnFindRecord and OnNextRecord.
page 62497 "TP NSU Find List"
{
    PageType = List;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(MessagePart; "TP NSU Trig Part") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ShowMsg)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('Action');
                    CurrPage.MessagePart.Page.SetMessage(Rec."Text Field");
                    Log.Add('ActionEnd');
                end;
            }

            action(ShowMsgSaved)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('Action');
                    CurrPage.MessagePart.Page.SetMessageSaved(Rec."Text Field");
                    Log.Add('ActionEnd');
                end;
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    begin
        Log.Add('HostFind');
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    begin
        Log.Add('HostNext');
        exit(Rec.Next(Steps));
    end;

    var
        Log: Codeunit "TP NSU Log";
}

// local object: a List host with OnFindRecord and OnNextRecord whose OnAfterGetCurrRecord calls the part.
page 62505 "TP NSU Find AGCR List"
{
    PageType = List;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(MessagePart; "TP NSU Trig Part") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ShowMsg)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('Action');
                    CurrPage.MessagePart.Page.SetMessage(Rec."Text Field");
                    Log.Add('ActionEnd');
                end;
            }

            action(ShowMsgSaved)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('Action');
                    CurrPage.MessagePart.Page.SetMessageSaved(Rec."Text Field");
                    Log.Add('ActionEnd');
                end;
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('HostAGCR');
        CurrPage.MessagePart.Page.SetMessage(Rec."Text Field");
    end;

    trigger OnFindRecord(Which: Text): Boolean
    begin
        Log.Add('HostFind');
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    begin
        Log.Add('HostNext');
        exit(Rec.Next(Steps));
    end;

    var
        Log: Codeunit "TP NSU Log";
}

// local object: a NavigatePage host.
page 62498 "TP NSU Navigate Host"
{
    PageType = NavigatePage;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; }
            }
            part(MessagePart; "TP NSU Trig Part") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ShowMsg)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('Action');
                    CurrPage.MessagePart.Page.SetMessage(Rec."Text Field");
                    Log.Add('ActionEnd');
                end;
            }

            action(ShowMsgSaved)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('Action');
                    CurrPage.MessagePart.Page.SetMessageSaved(Rec."Text Field");
                    Log.Add('ActionEnd');
                end;
            }
        }
    }

    var
        Log: Codeunit "TP NSU Log";
}

// local object: a NavigatePage host whose OnAfterGetCurrRecord calls the part.
page 62506 "TP NSU Navigate AGCR Host"
{
    PageType = NavigatePage;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; }
            }
            part(MessagePart; "TP NSU Trig Part") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ShowMsg)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('Action');
                    CurrPage.MessagePart.Page.SetMessage(Rec."Text Field");
                    Log.Add('ActionEnd');
                end;
            }

            action(ShowMsgSaved)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('Action');
                    CurrPage.MessagePart.Page.SetMessageSaved(Rec."Text Field");
                    Log.Add('ActionEnd');
                end;
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('HostAGCR');
        CurrPage.MessagePart.Page.SetMessage(Rec."Text Field");
    end;

    var
        Log: Codeunit "TP NSU Log";
}

// local object: a StandardDialog host.
page 62499 "TP NSU Dialog Host"
{
    PageType = StandardDialog;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; }
            }
            part(MessagePart; "TP NSU Trig Part") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ShowMsg)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('Action');
                    CurrPage.MessagePart.Page.SetMessage(Rec."Text Field");
                    Log.Add('ActionEnd');
                end;
            }

            action(ShowMsgSaved)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('Action');
                    CurrPage.MessagePart.Page.SetMessageSaved(Rec."Text Field");
                    Log.Add('ActionEnd');
                end;
            }
        }
    }

    var
        Log: Codeunit "TP NSU Log";
}
