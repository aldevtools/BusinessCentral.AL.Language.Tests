// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures used: ALT Universal (60000)
//
// The pages of the Cnt_* cells of NoSrcPartOwnUpdate.al (al-runner issue 10372): the Sib_All_* Document with two and with three
// of each thing beside the sourceless part. The parts reuse the pages of NoSrcPartOwnUpdatePages.al and
// NoSrcPartOwnUpdateSiblingsPages.al.

// local object: a Document host with logged OnOpenPage and OnAfterGetRecord, two linked subforms with a logged OnAfterGetRecord,
// two linked list factboxes with a logged OnAfterGetCurrRecord and two sourceless factboxes, each link with two field() entries.
page 69220 "TP NSU Cnt Two Doc"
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
            part(Lines1; "TP NSU Linked Part")
            {
                ApplicationArea = All;
                SubPageLink = "Entry No." = field("Entry No."), "Text Field" = field("Text Field");
            }
            part(Lines2; "TP NSU Linked Part")
            {
                ApplicationArea = All;
                SubPageLink = "Entry No." = field("Entry No."), "Text Field" = field("Text Field");
            }
        }
        area(FactBoxes)
        {
            part(Box1; "TP NSU Sib Box")
            {
                ApplicationArea = All;
                SubPageLink = "Entry No." = field("Entry No."), "Text Field" = field("Text Field");
            }
            part(Box2; "TP NSU Sib Box")
            {
                ApplicationArea = All;
                SubPageLink = "Entry No." = field("Entry No."), "Text Field" = field("Text Field");
            }
            part(BasePart1; "TP NSU Msg Part") { ApplicationArea = All; }
            part(BasePart2; "TP NSU Msg Part") { ApplicationArea = All; }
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

// local object: adds the sourceless part to TP NSU Cnt Two Doc, with one more that never show, feeds it from OnAfterGetCurrRecord or
// from its own action.
pageextension 69222 "TP NSU Cnt Two Doc Ext1" extends "TP NSU Cnt Two Doc"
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
            part(OtherPart2; "TP NSU Trig Part")
            {
                ApplicationArea = All;
                Visible = ShowOther;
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
        ExtLog.Add('ExtAGCR1');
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
            3:
                CurrPage.MessagePart.Page.SetMessageQuiet(Rec."Text Field");
        end;
    end;

    var
        ExtLog: Codeunit "TP NSU Log";
        Mode: Codeunit "TP NSU Trig Mode";
        ShowPart: Boolean;
        ShowOther: Boolean;
}

// local object: one more page extension of TP NSU Cnt Two Doc with a logged OnAfterGetCurrRecord.
pageextension 69223 "TP NSU Cnt Two Doc Ext2" extends "TP NSU Cnt Two Doc"
{
    trigger OnAfterGetCurrRecord()
    begin
        ExtLog.Add('ExtAGCR2');
    end;

    var
        ExtLog: Codeunit "TP NSU Log";
}

// local object: a Document host with logged OnOpenPage and OnAfterGetRecord, three linked subforms with a logged OnAfterGetRecord,
// three linked list factboxes with a logged OnAfterGetCurrRecord and three sourceless factboxes, each link with three field() entries.
page 69221 "TP NSU Cnt Three Doc"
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
            part(Lines1; "TP NSU Linked Part")
            {
                ApplicationArea = All;
                SubPageLink = "Entry No." = field("Entry No."), "Text Field" = field("Text Field"), "Boolean Field" = field("Boolean Field");
            }
            part(Lines2; "TP NSU Linked Part")
            {
                ApplicationArea = All;
                SubPageLink = "Entry No." = field("Entry No."), "Text Field" = field("Text Field"), "Boolean Field" = field("Boolean Field");
            }
            part(Lines3; "TP NSU Linked Part")
            {
                ApplicationArea = All;
                SubPageLink = "Entry No." = field("Entry No."), "Text Field" = field("Text Field"), "Boolean Field" = field("Boolean Field");
            }
        }
        area(FactBoxes)
        {
            part(Box1; "TP NSU Sib Box")
            {
                ApplicationArea = All;
                SubPageLink = "Entry No." = field("Entry No."), "Text Field" = field("Text Field"), "Boolean Field" = field("Boolean Field");
            }
            part(Box2; "TP NSU Sib Box")
            {
                ApplicationArea = All;
                SubPageLink = "Entry No." = field("Entry No."), "Text Field" = field("Text Field"), "Boolean Field" = field("Boolean Field");
            }
            part(Box3; "TP NSU Sib Box")
            {
                ApplicationArea = All;
                SubPageLink = "Entry No." = field("Entry No."), "Text Field" = field("Text Field"), "Boolean Field" = field("Boolean Field");
            }
            part(BasePart1; "TP NSU Msg Part") { ApplicationArea = All; }
            part(BasePart2; "TP NSU Msg Part") { ApplicationArea = All; }
            part(BasePart3; "TP NSU Msg Part") { ApplicationArea = All; }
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

// local object: adds the sourceless part to TP NSU Cnt Three Doc, with two more that never show, feeds it from OnAfterGetCurrRecord or
// from its own action.
pageextension 69224 "TP NSU Cnt Three Doc Ext1" extends "TP NSU Cnt Three Doc"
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
            part(OtherPart2; "TP NSU Trig Part")
            {
                ApplicationArea = All;
                Visible = ShowOther;
            }
            part(OtherPart3; "TP NSU Trig Part")
            {
                ApplicationArea = All;
                Visible = ShowOther;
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
        ExtLog.Add('ExtAGCR1');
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
            3:
                CurrPage.MessagePart.Page.SetMessageQuiet(Rec."Text Field");
        end;
    end;

    var
        ExtLog: Codeunit "TP NSU Log";
        Mode: Codeunit "TP NSU Trig Mode";
        ShowPart: Boolean;
        ShowOther: Boolean;
}

// local object: one more page extension of TP NSU Cnt Three Doc with a logged OnAfterGetCurrRecord.
pageextension 69225 "TP NSU Cnt Three Doc Ext2" extends "TP NSU Cnt Three Doc"
{
    trigger OnAfterGetCurrRecord()
    begin
        ExtLog.Add('ExtAGCR2');
    end;

    var
        ExtLog: Codeunit "TP NSU Log";
}

// local object: one more page extension of TP NSU Cnt Three Doc with a logged OnAfterGetCurrRecord.
pageextension 69226 "TP NSU Cnt Three Doc Ext3" extends "TP NSU Cnt Three Doc"
{
    trigger OnAfterGetCurrRecord()
    begin
        ExtLog.Add('ExtAGCR3');
    end;

    var
        ExtLog: Codeunit "TP NSU Log";
}

// local object: a Document host with logged OnOpenPage and OnAfterGetRecord, three linked subforms with a logged OnAfterGetRecord,
// three linked list factboxes with a logged OnAfterGetCurrRecord and three sourceless factboxes, each link with two field() entries.
page 69227 "TP NSU Cnt 3L2 Doc"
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
            part(Lines1; "TP NSU Linked Part")
            {
                ApplicationArea = All;
                SubPageLink = "Entry No." = field("Entry No."), "Text Field" = field("Text Field");
            }
            part(Lines2; "TP NSU Linked Part")
            {
                ApplicationArea = All;
                SubPageLink = "Entry No." = field("Entry No."), "Text Field" = field("Text Field");
            }
            part(Lines3; "TP NSU Linked Part")
            {
                ApplicationArea = All;
                SubPageLink = "Entry No." = field("Entry No."), "Text Field" = field("Text Field");
            }
        }
        area(FactBoxes)
        {
            part(Box1; "TP NSU Sib Box")
            {
                ApplicationArea = All;
                SubPageLink = "Entry No." = field("Entry No."), "Text Field" = field("Text Field");
            }
            part(Box2; "TP NSU Sib Box")
            {
                ApplicationArea = All;
                SubPageLink = "Entry No." = field("Entry No."), "Text Field" = field("Text Field");
            }
            part(Box3; "TP NSU Sib Box")
            {
                ApplicationArea = All;
                SubPageLink = "Entry No." = field("Entry No."), "Text Field" = field("Text Field");
            }
            part(BasePart1; "TP NSU Msg Part") { ApplicationArea = All; }
            part(BasePart2; "TP NSU Msg Part") { ApplicationArea = All; }
            part(BasePart3; "TP NSU Msg Part") { ApplicationArea = All; }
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

// local object: adds the sourceless part to TP NSU Cnt 3L2 Doc, with two more that never show, feeds it from OnAfterGetCurrRecord or
// from its own action.
pageextension 69229 "TP NSU Cnt 3L2 Doc Ext1" extends "TP NSU Cnt 3L2 Doc"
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
            part(OtherPart2; "TP NSU Trig Part")
            {
                ApplicationArea = All;
                Visible = ShowOther;
            }
            part(OtherPart3; "TP NSU Trig Part")
            {
                ApplicationArea = All;
                Visible = ShowOther;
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
        ExtLog.Add('ExtAGCR1');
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
            3:
                CurrPage.MessagePart.Page.SetMessageQuiet(Rec."Text Field");
        end;
    end;

    var
        ExtLog: Codeunit "TP NSU Log";
        Mode: Codeunit "TP NSU Trig Mode";
        ShowPart: Boolean;
        ShowOther: Boolean;
}

// local object: one more page extension of TP NSU Cnt 3L2 Doc with a logged OnAfterGetCurrRecord.
pageextension 69230 "TP NSU Cnt 3L2 Doc Ext2" extends "TP NSU Cnt 3L2 Doc"
{
    trigger OnAfterGetCurrRecord()
    begin
        ExtLog.Add('ExtAGCR2');
    end;

    var
        ExtLog: Codeunit "TP NSU Log";
}

// local object: one more page extension of TP NSU Cnt 3L2 Doc with a logged OnAfterGetCurrRecord.
pageextension 69231 "TP NSU Cnt 3L2 Doc Ext3" extends "TP NSU Cnt 3L2 Doc"
{
    trigger OnAfterGetCurrRecord()
    begin
        ExtLog.Add('ExtAGCR3');
    end;

    var
        ExtLog: Codeunit "TP NSU Log";
}

// local object: a Document host with logged OnOpenPage and OnAfterGetRecord, two linked subforms with a logged OnAfterGetRecord,
// two linked list factboxes with a logged OnAfterGetCurrRecord and two sourceless factboxes, each link with three field() entries.
page 69228 "TP NSU Cnt 2L3 Doc"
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
            part(Lines1; "TP NSU Linked Part")
            {
                ApplicationArea = All;
                SubPageLink = "Entry No." = field("Entry No."), "Text Field" = field("Text Field"), "Boolean Field" = field("Boolean Field");
            }
            part(Lines2; "TP NSU Linked Part")
            {
                ApplicationArea = All;
                SubPageLink = "Entry No." = field("Entry No."), "Text Field" = field("Text Field"), "Boolean Field" = field("Boolean Field");
            }
        }
        area(FactBoxes)
        {
            part(Box1; "TP NSU Sib Box")
            {
                ApplicationArea = All;
                SubPageLink = "Entry No." = field("Entry No."), "Text Field" = field("Text Field"), "Boolean Field" = field("Boolean Field");
            }
            part(Box2; "TP NSU Sib Box")
            {
                ApplicationArea = All;
                SubPageLink = "Entry No." = field("Entry No."), "Text Field" = field("Text Field"), "Boolean Field" = field("Boolean Field");
            }
            part(BasePart1; "TP NSU Msg Part") { ApplicationArea = All; }
            part(BasePart2; "TP NSU Msg Part") { ApplicationArea = All; }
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

// local object: adds the sourceless part to TP NSU Cnt 2L3 Doc, with one more that never show, feeds it from OnAfterGetCurrRecord or
// from its own action.
pageextension 69232 "TP NSU Cnt 2L3 Doc Ext1" extends "TP NSU Cnt 2L3 Doc"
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
            part(OtherPart2; "TP NSU Trig Part")
            {
                ApplicationArea = All;
                Visible = ShowOther;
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
        ExtLog.Add('ExtAGCR1');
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
            3:
                CurrPage.MessagePart.Page.SetMessageQuiet(Rec."Text Field");
        end;
    end;

    var
        ExtLog: Codeunit "TP NSU Log";
        Mode: Codeunit "TP NSU Trig Mode";
        ShowPart: Boolean;
        ShowOther: Boolean;
}

// local object: one more page extension of TP NSU Cnt 2L3 Doc with a logged OnAfterGetCurrRecord.
pageextension 69233 "TP NSU Cnt 2L3 Doc Ext2" extends "TP NSU Cnt 2L3 Doc"
{
    trigger OnAfterGetCurrRecord()
    begin
        ExtLog.Add('ExtAGCR2');
    end;

    var
        ExtLog: Codeunit "TP NSU Log";
}
