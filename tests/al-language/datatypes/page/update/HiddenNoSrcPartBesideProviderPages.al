// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures of HiddenNoSrcPartBesideProvider.al (al-runner issue 10372).
// local object: the hosts, the Provider link and the parts are the shape under test; the log and the switches are read by their triggers.

codeunit 87204 "HPV State"
{
    SingleInstance = true;

    var
        Entries: Text;
        SiteNo: Integer;
        CallNo: Integer;
        ShowMessage: Boolean;
        ShowDetail: Boolean;
        ShowLines: Boolean;

    procedure Set(NewSite: Integer; NewCall: Integer; NewShowLines: Boolean; NewShowDetail: Boolean)
    begin
        Entries := '';
        SiteNo := NewSite;
        CallNo := NewCall;
        ShowLines := NewShowLines;
        ShowDetail := NewShowDetail;
        ShowMessage := false;
    end;

    procedure ShowMessageFromNow()
    begin
        ShowMessage := true;
    end;

    procedure Wants(Site: Integer): Boolean
    begin
        exit(Site = SiteNo);
    end;

    procedure CallKind(): Integer
    begin
        exit(CallNo);
    end;

    procedure MessageShown(): Boolean
    begin
        exit(ShowMessage);
    end;

    procedure DetailShown(): Boolean
    begin
        exit(ShowDetail);
    end;

    procedure LinesShown(): Boolean
    begin
        exit(ShowLines);
    end;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;
}

// The part without a source table that asks for its own Update.
page 87204 "HPV Message Part"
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
        State.Add('Ps');
        CurrPage.Update(false);
        State.Add('Pu');
    end;

    procedure SetMessageSaved(NewMessage: Text)
    begin
        MessageText := NewMessage;
        State.Add('Ps');
        CurrPage.Update(true);
        State.Add('Pu');
    end;

    procedure SetMessageQuiet(NewMessage: Text)
    begin
        MessageText := NewMessage;
        State.Add('Ps');
    end;

    procedure SetSourceRecord(SourceRecord: Variant)
    var
        Row: Record "ALT Universal";
        RecRef: RecordRef;
    begin
        RecRef.GetTable(SourceRecord);
        RecRef.SetTable(Row);
        MessageText := Row."Text Field";
        State.Add('Ps');
        CurrPage.Update(false);
        State.Add('Pu');
    end;

    var
        State: Codeunit "HPV State";
        MessageText: Text;
}

// The subform: the Provider of the detail part.
page 87205 "HPV Lines Part"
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
                field(LineNo; Rec."Entry No.") { ApplicationArea = All; }
                field(LineText; Rec."Text Field") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        State.Add('L' + Format(Rec."Entry No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        State.Add('Lc' + Format(Rec."Entry No."));
    end;

    var
        State: Codeunit "HPV State";
}

// The list part that is linked to the current row of the subform.
page 87206 "HPV Detail Part"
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
                field(DetailNo; Rec."Entry No.") { ApplicationArea = All; }
                field(DetailText; Rec."Text Field") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        State.Add('D' + Format(Rec."Entry No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        State.Add('Dc' + Format(Rec."Entry No."));
    end;

    procedure Prepare()
    begin
        State.Add('Dp');
    end;

    var
        State: Codeunit "HPV State";
}

// The Provider link comes from the page extension that also adds the asking part, as in the reported pages.
page 87207 "HPV Document"
{
    PageType = Document;
    SourceTable = "ALT Universal";
    InsertAllowed = false;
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
            part(Lines; "HPV Lines Part")
            {
                ApplicationArea = All;
                SubPageLink = "Boolean Field" = const(false), "Integer Field" = field("Entry No.");
                Visible = ShowLines;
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
        State.Add('Ho');
        ShowLines := State.LinesShown();
    end;

    trigger OnAfterGetRecord()
    begin
        State.Add('Hr');
    end;

    var
        State: Codeunit "HPV State";
        ShowLines: Boolean;
}

pageextension 87207 "HPV Document Ext" extends "HPV Document"
{
    layout
    {
        addlast(FactBoxes)
        {
            part(Detail; "HPV Detail Part")
            {
                ApplicationArea = All;
                Provider = Lines;
                SubPageLink = "Boolean Field" = const(true), "Integer Field" = field("Entry No.");
                Visible = ShowDetail;
            }
            part(MessagePart; "HPV Message Part")
            {
                ApplicationArea = All;
                Visible = ShowMessage;
            }
        }
    }

    actions
    {
        addlast(Processing)
        {
            action(Ask)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    State.Add('Act');
                    Fire(2);
                    State.Add('End');
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        State.Add('Eo');
        ShowDetail := State.DetailShown();
        CurrPage.Detail.Page.Prepare();
    end;

    trigger OnAfterGetCurrRecord()
    begin
        State.Add('Ec');
        ShowMessage := State.MessageShown();
        Fire(1);
    end;

    local procedure Fire(Site: Integer)
    begin
        if not State.Wants(Site) then
            exit;
        case State.CallKind() of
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
        State: Codeunit "HPV State";
        ShowMessage: Boolean;
        ShowDetail: Boolean;
}

// The Provider link is on the base page; the extension adds only the asking part.
page 87208 "HPV Card"
{
    PageType = Card;
    SourceTable = "ALT Universal";
    InsertAllowed = false;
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
            part(Lines; "HPV Lines Part")
            {
                ApplicationArea = All;
                SubPageLink = "Boolean Field" = const(false), "Integer Field" = field("Entry No.");
                Visible = ShowLines;
            }
        }
        area(FactBoxes)
        {
            part(Detail; "HPV Detail Part")
            {
                ApplicationArea = All;
                Provider = Lines;
                SubPageLink = "Boolean Field" = const(true), "Integer Field" = field("Entry No.");
                Visible = ShowDetail;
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
        State.Add('Ho');
        ShowLines := State.LinesShown();
        ShowDetail := State.DetailShown();
    end;

    trigger OnAfterGetRecord()
    begin
        State.Add('Hr');
    end;

    var
        State: Codeunit "HPV State";
        ShowLines: Boolean;
        ShowDetail: Boolean;
}

pageextension 87208 "HPV Card Ext" extends "HPV Card"
{
    layout
    {
        addlast(FactBoxes)
        {
            part(MessagePart; "HPV Message Part")
            {
                ApplicationArea = All;
                Visible = ShowMessage;
            }
        }
    }

    actions
    {
        addlast(Processing)
        {
            action(Ask)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    State.Add('Act');
                    Fire(2);
                    State.Add('End');
                end;
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        State.Add('Ec');
        ShowMessage := State.MessageShown();
        Fire(1);
    end;

    local procedure Fire(Site: Integer)
    begin
        if not State.Wants(Site) then
            exit;
        case State.CallKind() of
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
        State: Codeunit "HPV State";
        ShowMessage: Boolean;
}
