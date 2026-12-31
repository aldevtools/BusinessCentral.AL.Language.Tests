// Fixtures of "HNPA Tests", Document host cells. The hosts differ only in the part: OnNewRecord alone (New), OnNewRecord
// and OnFindRecord (Find), no page trigger but an OnNewRecordEvent subscriber (Sub), OnNewRecord alone without
// AutoSplitKey and DelayedInsert (Plain).
page 95611 "HNPA Part New"
{
    PageType = ListPart;
    SourceTable = "HNPA Line";
    AutoSplitKey = true;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(DescrCtl; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DumpAct)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Dump('act', Rec);
                end;
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('p.N:' + Rec."Host No." + '/x=' + xRec."Host No.");
    end;

    procedure Dump(Tag: Text)
    begin
        Log.Dump(Tag, Rec);
    end;

    var
        Log: Codeunit "HNPA Log";
}

page 95612 "HNPA Part Find"
{
    PageType = ListPart;
    SourceTable = "HNPA Line";
    AutoSplitKey = true;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(DescrCtl; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DumpAct)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Dump('act', Rec);
                end;
            }
        }
    }

    trigger OnFindRecord(Which: Text) Found: Boolean
    begin
        Found := Rec.Find(Which);
        Log.Add('p.F:' + Which + '/' + Rec."Host No." + '/' + Format(Found));
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('p.N:' + Rec."Host No." + '/x=' + xRec."Host No.");
    end;

    procedure Dump(Tag: Text)
    begin
        Log.Dump(Tag, Rec);
    end;

    var
        Log: Codeunit "HNPA Log";
}

page 95613 "HNPA Part Sub"
{
    PageType = ListPart;
    SourceTable = "HNPA Line";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(DescrCtl; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DumpAct)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Dump('act', Rec);
                end;
            }
        }
    }

    procedure Dump(Tag: Text)
    begin
        Log.Dump(Tag, Rec);
    end;

    var
        Log: Codeunit "HNPA Log";
}

codeunit 91282 "HNPA Subs"
{
    [EventSubscriber(ObjectType::Page, Page::"HNPA Part Sub", 'OnNewRecordEvent', '', false, false)]
    local procedure OnNewPartRecord(var Rec: Record "HNPA Line"; var xRec: Record "HNPA Line")
    var
        Log: Codeunit "HNPA Log";
    begin
        Log.Add('s.N:' + Rec."Host No." + '/x=' + xRec."Host No.");
    end;
}

page 95614 "HNPA Part Plain"
{
    PageType = ListPart;
    SourceTable = "HNPA Line";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(DescrCtl; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DumpAct)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Dump('act', Rec);
                end;
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('p.N:' + Rec."Host No." + '/x=' + xRec."Host No.");
    end;

    procedure Dump(Tag: Text)
    begin
        Log.Dump(Tag, Rec);
    end;

    var
        Log: Codeunit "HNPA Log";
}

page 95615 "HNPA Doc New"
{
    PageType = Document;
    SourceTable = "HNPA Host";

    layout
    {
        area(Content)
        {
            field(NoCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            part(Lines; "HNPA Part New") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DumpAct)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.Dump('proc');
                end;
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N:' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Rec."No.");
    end;

    var
        Log: Codeunit "HNPA Log";
}

page 95616 "HNPA Doc Find"
{
    PageType = Document;
    SourceTable = "HNPA Host";

    layout
    {
        area(Content)
        {
            field(NoCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            part(Lines; "HNPA Part Find") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DumpAct)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.Dump('proc');
                end;
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N:' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Rec."No.");
    end;

    var
        Log: Codeunit "HNPA Log";
}

page 95617 "HNPA Doc Sub"
{
    PageType = Document;
    SourceTable = "HNPA Host";

    layout
    {
        area(Content)
        {
            field(NoCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            part(Lines; "HNPA Part Sub") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DumpAct)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.Dump('proc');
                end;
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N:' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Rec."No.");
    end;

    var
        Log: Codeunit "HNPA Log";
}

page 95618 "HNPA Doc Plain"
{
    PageType = Document;
    SourceTable = "HNPA Host";

    layout
    {
        area(Content)
        {
            field(NoCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            part(Lines; "HNPA Part Plain") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DumpAct)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.Dump('proc');
                end;
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N:' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Rec."No.");
    end;

    var
        Log: Codeunit "HNPA Log";
}
