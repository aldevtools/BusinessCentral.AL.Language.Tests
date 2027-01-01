// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures of NoSrcPartOwnUpdate.al (al-runner issue 10372).
// local object: the shape of the host, the page extension and the parts beside the hidden one are what is under test.

// A hidden list part with a source table and a view, which asks for its own Update too.
page 87408 "HSP Queue Part"
{
    PageType = ListPart;
    SourceTable = "ALT Universal";
    SourceTableView = order(descending) where("Entry No." = filter(<> 0));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(QueueNo; Rec."Entry No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('QueueAGR');
    end;

    procedure SetRow(RowNo: Integer)
    begin
        Rec.SetRange("Entry No.", RowNo);
        Log.Add('QueueSet');
        CurrPage.Update(false);
    end;

    var
        Log: Codeunit "TP NSU Log";
}

// A List that is not editable, over a sorted view, as a list of posted documents.
page 87407 "HSP List Host"
{
    PageType = List;
    SourceTable = "ALT Universal";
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
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; }
            }
        }
    }
}

pageextension 87407 "HSP List Host Ext" extends "HSP List Host"
{
    layout
    {
        addlast(FactBoxes)
        {
            part(Queue; "HSP Queue Part")
            {
                ApplicationArea = All;
                Visible = ShowPart;
            }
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
        CurrPage.Queue.Page.SetRow(Rec."Entry No.");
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

pageextension 87408 "HSP Two Apps Ext" extends "XA HSP Doc"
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
                CurrPage.MessagePart.Page.SetMessage(Rec.Message);
            2:
                CurrPage.MessagePart.Page.SetMessageSaved(Rec.Message);
            3:
                CurrPage.MessagePart.Page.SetMessageQuiet(Rec.Message);
            4:
                CurrPage.MessagePart.Page.SetMessage(Rec.Message);
        end;
    end;

    var
        ExtLog: Codeunit "TP NSU Log";
        Mode: Codeunit "TP NSU Trig Mode";
        ShowPart: Boolean;
}
