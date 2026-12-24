// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures used: ALT Universal (60000)
//
// The pages of the Sib_* cells of NoSrcPartOwnUpdate.al (codeunit 62470, al-runner issue 10372): Document and Card hosts with
// row triggers of their own, other parts with row triggers, or both, and a page extension that adds the sourceless part TP NSU Trig Part
// (NoSrcPartOwnUpdatePages.al) and hands the row to it from OnAfterGetCurrRecord or from an action of the extension.

// local object: a linked ListPart with a logged OnAfterGetCurrRecord, the shape of a list factbox beside the sourceless part.
page 69200 "TP NSU Sib Box"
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
                field(BoxNo; Rec."Entry No.") { ApplicationArea = All; }
                field(BoxMessage; Rec."Text Field") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('BoxAGCR');
    end;

    var
        Log: Codeunit "TP NSU Log";
}

// local object: a linked ListPart of the Sib_P130_* host with the page properties of the one on Posted Sales Shipment.
page 69204 "TP NSU Sib P130 Box"
{
    PageType = ListPart;
    SourceTable = "ALT Universal";
    DelayedInsert = true;
    DeleteAllowed = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(BoxNo; Rec."Entry No.") { ApplicationArea = All; }
                field(BoxMessage; Rec."Text Field") { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Base)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('BoxAGCR');
    end;

    var
        Log: Codeunit "TP NSU Log";
}

// local object: a linked ListPart of the Sib_P130_* host with the page properties of the one on Posted Sales Shipment.
page 69205 "TP NSU Sib P130 Lines"
{
    PageType = ListPart;
    SourceTable = "ALT Universal";
    AutoSplitKey = true;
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

    actions
    {
        area(Processing)
        {
            action(Base)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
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

// local object: document host with logged OnOpenPage and OnAfterGetRecord.
page 69190 "TP NSU Sib Agr Doc"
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
            action(Base)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('HostOpen');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('HostAGR');
    end;

    var
        Log: Codeunit "TP NSU Log";
}

// local object: adds the sourceless part to TP NSU Sib Agr Doc, feeds it from OnAfterGetCurrRecord or from its own action.
pageextension 69191 "TP NSU Sib Agr Doc Ext" extends "TP NSU Sib Agr Doc"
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

    actions
    {
        addlast(Processing)
        {
            action(SibShowMsg)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    ExtLog.Add('Action');
                    Fire(6);
                    ExtLog.Add('ActionEnd');
                end;
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        ExtLog.Add('ExtAGCR');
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
        ExtLog: Codeunit "TP NSU Log";
        Mode: Codeunit "TP NSU Trig Mode";
        ShowPart: Boolean;
}

// local object: document host, a linked subform with a logged OnAfterGetRecord.
page 69192 "TP NSU Sib Sub Doc"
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
            part(Lines; "TP NSU Linked Part")
            {
                ApplicationArea = All;
                SubPageLink = "Entry No." = field("Entry No.");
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
            action(Base)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
        }
    }
}

// local object: adds the sourceless part to TP NSU Sib Sub Doc, feeds it from OnAfterGetCurrRecord or from its own action.
pageextension 69193 "TP NSU Sib Sub Doc Ext" extends "TP NSU Sib Sub Doc"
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

    actions
    {
        addlast(Processing)
        {
            action(SibShowMsg)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    ExtLog.Add('Action');
                    Fire(6);
                    ExtLog.Add('ActionEnd');
                end;
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        ExtLog.Add('ExtAGCR');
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
        ExtLog: Codeunit "TP NSU Log";
        Mode: Codeunit "TP NSU Trig Mode";
        ShowPart: Boolean;
}

// local object: document host, a linked list factbox with a logged OnAfterGetCurrRecord.
page 69194 "TP NSU Sib Box Doc"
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
            part(Box; "TP NSU Sib Box")
            {
                ApplicationArea = All;
                SubPageLink = "Entry No." = field("Entry No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Base)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
        }
    }
}

// local object: adds the sourceless part to TP NSU Sib Box Doc, feeds it from OnAfterGetCurrRecord or from its own action.
pageextension 69195 "TP NSU Sib Box Doc Ext" extends "TP NSU Sib Box Doc"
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

    actions
    {
        addlast(Processing)
        {
            action(SibShowMsg)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    ExtLog.Add('Action');
                    Fire(6);
                    ExtLog.Add('ActionEnd');
                end;
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        ExtLog.Add('ExtAGCR');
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
        ExtLog: Codeunit "TP NSU Log";
        Mode: Codeunit "TP NSU Trig Mode";
        ShowPart: Boolean;
}

// local object: document host with logged OnOpenPage and OnAfterGetRecord, a linked subform with a logged OnAfterGetRecord, a linked list factbox with a logged OnAfterGetCurrRecord.
page 69196 "TP NSU Sib All Doc"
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
            part(Lines; "TP NSU Linked Part")
            {
                ApplicationArea = All;
                SubPageLink = "Entry No." = field("Entry No.");
            }
        }
        area(FactBoxes)
        {
            part(Box; "TP NSU Sib Box")
            {
                ApplicationArea = All;
                SubPageLink = "Entry No." = field("Entry No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Base)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('HostOpen');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('HostAGR');
    end;

    var
        Log: Codeunit "TP NSU Log";
}

// local object: adds the sourceless part to TP NSU Sib All Doc, feeds it from OnAfterGetCurrRecord or from its own action.
pageextension 69197 "TP NSU Sib All Doc Ext" extends "TP NSU Sib All Doc"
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

    actions
    {
        addlast(Processing)
        {
            action(SibShowMsg)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    ExtLog.Add('Action');
                    Fire(6);
                    ExtLog.Add('ActionEnd');
                end;
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        ExtLog.Add('ExtAGCR');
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
        ExtLog: Codeunit "TP NSU Log";
        Mode: Codeunit "TP NSU Trig Mode";
        ShowPart: Boolean;
}

// local object: card host with logged OnOpenPage and OnAfterGetRecord, a linked subform with a logged OnAfterGetRecord, a linked list factbox with a logged OnAfterGetCurrRecord.
page 69198 "TP NSU Sib All Card"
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
            part(Lines; "TP NSU Linked Part")
            {
                ApplicationArea = All;
                SubPageLink = "Entry No." = field("Entry No.");
            }
        }
        area(FactBoxes)
        {
            part(Box; "TP NSU Sib Box")
            {
                ApplicationArea = All;
                SubPageLink = "Entry No." = field("Entry No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Base)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('HostOpen');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('HostAGR');
    end;

    var
        Log: Codeunit "TP NSU Log";
}

// local object: adds the sourceless part to TP NSU Sib All Card, feeds it from OnAfterGetCurrRecord or from its own action.
pageextension 69199 "TP NSU Sib All Card Ext" extends "TP NSU Sib All Card"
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

    actions
    {
        addlast(Processing)
        {
            action(SibShowMsg)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    ExtLog.Add('Action');
                    Fire(6);
                    ExtLog.Add('ActionEnd');
                end;
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        ExtLog.Add('ExtAGCR');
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
        ExtLog: Codeunit "TP NSU Log";
        Mode: Codeunit "TP NSU Trig Mode";
        ShowPart: Boolean;
}

// The shape of Posted Sales Shipment: InsertAllowed = false, a subform with two rows (both "Boolean Field" false), a
// factbox with no row (const(true)) and UpdatePropagation = Both, and a Notes system part.
// local object: document host with logged OnOpenPage and OnAfterGetRecord, a linked subform with a logged OnAfterGetRecord, a linked list factbox with a logged OnAfterGetCurrRecord.
page 69202 "TP NSU Sib P130 Doc"
{
    PageType = Document;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; }
            }
            part(Lines; "TP NSU Sib P130 Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Boolean Field" = field("Boolean Field");
            }
        }
        area(FactBoxes)
        {
            systempart(Notes; Notes) { ApplicationArea = All; }
            part(Box; "TP NSU Sib P130 Box")
            {
                ApplicationArea = All;
                UpdatePropagation = Both;
                SubPageLink = "Entry No." = field("Entry No."), "Boolean Field" = const(true);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Base)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('HostOpen');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('HostAGR');
    end;

    var
        Log: Codeunit "TP NSU Log";
}

// local object: adds the sourceless part to TP NSU Sib P130 Doc, feeds it from OnAfterGetCurrRecord or from its own action.
pageextension 69203 "TP NSU Sib P130 Doc Ext" extends "TP NSU Sib P130 Doc"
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

    actions
    {
        addlast(Processing)
        {
            action(SibShowMsg)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    ExtLog.Add('Action');
                    Fire(6);
                    ExtLog.Add('ActionEnd');
                end;
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        ExtLog.Add('ExtAGCR');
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
        ExtLog: Codeunit "TP NSU Log";
        Mode: Codeunit "TP NSU Trig Mode";
        ShowPart: Boolean;
}
