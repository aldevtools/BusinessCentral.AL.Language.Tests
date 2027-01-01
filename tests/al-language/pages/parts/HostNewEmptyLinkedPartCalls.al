// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-new-method
// Scope: in-scope
// Fixtures used: SH Trace (codeunit 53001); table "HNE Host" of HostNewEmptyLinkedPart.al
// local object: the part page's properties and triggers, the part control's properties and the host page type are under test.
// Fixtures of the HostNew_*Call*, HostNew_*PartProp* and HostNew_*LinkValidate* tests in codeunit "HNE Tests"
// (HostNewEmptyLinkedPart.al): the calls a test makes after New() on a host whose linked part shows no row.
// The hosts log N / C / I and the parts log p.O / p.N / p.R / p.C in the same form as the other fixtures of that codeunit.
// A part's action DumpAct logs act:..., a host's action DumpAct calls the part's procedure Dump, which logs proc:...:
//   h = "Host No.", l = "Line No.", d = Descr, k = Kind, a = Amount, f = Flag of the part's Rec.
// The link-validate table logs t.V (OnValidate of the link field) and t.I (OnInsert).

table 86403 "HNE Line Call"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Host No."; Code[20]) { }
        field(2; "Line No."; Integer) { }
        field(3; Descr; Text[30]) { }
        field(4; Kind; Code[10]) { }
        field(5; Amount; Decimal) { }
        field(6; Flag; Boolean) { }
    }

    keys
    {
        key(PK; "Host No.", "Line No.") { Clustered = true; }
    }
}

table 85451 "HNE Line Val"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Host No."; Code[20])
        {
            trigger OnValidate()
            var
                Log: Codeunit "SH Trace";
            begin
                Log.Add('t.V:' + "Host No." + '/' + Format("Line No.") + '/' + Descr + '/x=' + xRec."Host No.");
            end;
        }
        field(2; "Line No."; Integer) { }
        field(3; Descr; Text[30]) { }
    }

    keys
    {
        key(PK; "Host No.", "Line No.") { Clustered = true; }
    }

    trigger OnInsert()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('t.I:' + "Host No." + '/' + Format("Line No."));
    end;
}

page 85450 "HNE Act Lines"
{
    PageType = ListPart;
    SourceTable = "HNE Line Call";
    AutoSplitKey = true;
    DelayedInsert = true;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(DescrCtl; Rec.Descr) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
                field(LineCtl; Rec."Line No.") { ApplicationArea = All; }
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
                    AddRec('act');
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('p.O');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('p.N:' + Rec."Host No." + '/x=' + xRec."Host No.");
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('p.R:' + Rec."Host No." + '/' + Format(Rec."Line No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('p.C:' + Rec."Host No." + '/' + Format(Rec."Line No."));
    end;

    procedure Dump(Tag: Text)
    begin
        AddRec(Tag);
    end;

    local procedure AddRec(Tag: Text)
    begin
        Log.Add(Tag + ':h=' + Rec."Host No." + ',l=' + Format(Rec."Line No.") + ',d=' + Rec.Descr + ',k=' + Rec.Kind +
            ',a=' + Format(Rec.Amount, 0, 9) + ',f=' + Format(Rec.Flag, 0, 9));
    end;

    var
        Log: Codeunit "SH Trace";
}

page 85485 "HNE Act Lines CurrOnly"
{
    PageType = ListPart;
    SourceTable = "HNE Line Call";
    AutoSplitKey = true;
    DelayedInsert = true;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(DescrCtl; Rec.Descr) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
                field(LineCtl; Rec."Line No.") { ApplicationArea = All; }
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
                    AddRec('act');
                end;
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('p.C:' + Rec."Host No." + '/' + Format(Rec."Line No."));
    end;

    procedure Dump(Tag: Text)
    begin
        AddRec(Tag);
    end;

    local procedure AddRec(Tag: Text)
    begin
        Log.Add(Tag + ':h=' + Rec."Host No." + ',l=' + Format(Rec."Line No.") + ',d=' + Rec.Descr + ',k=' + Rec.Kind +
            ',a=' + Format(Rec.Amount, 0, 9) + ',f=' + Format(Rec.Flag, 0, 9));
    end;

    var
        Log: Codeunit "SH Trace";
}

page 85486 "HNE Act Lines NewOnly"
{
    PageType = ListPart;
    SourceTable = "HNE Line Call";
    UsageCategory = None;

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
                    AddRec('act');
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
        AddRec(Tag);
    end;

    local procedure AddRec(Tag: Text)
    begin
        Log.Add(Tag + ':h=' + Rec."Host No." + ',l=' + Format(Rec."Line No.") + ',d=' + Rec.Descr + ',k=' + Rec.Kind +
            ',a=' + Format(Rec.Amount, 0, 9) + ',f=' + Format(Rec.Flag, 0, 9));
    end;

    var
        Log: Codeunit "SH Trace";
}

page 85487 "HNE Act Lines View"
{
    PageType = ListPart;
    SourceTable = "HNE Line Call";
    SourceTableView = where(Kind = const('B'));
    AutoSplitKey = true;
    DelayedInsert = true;
    UsageCategory = None;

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

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('p.N:' + Rec."Host No." + '/x=' + xRec."Host No.");
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('p.R:' + Rec."Host No." + '/' + Format(Rec."Line No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('p.C:' + Rec."Host No." + '/' + Format(Rec."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
}

page 85488 "HNE Act Lines Sort"
{
    PageType = ListPart;
    SourceTable = "HNE Line Call";
    SourceTableView = sorting("Host No.", "Line No.") order(descending);
    AutoSplitKey = true;
    DelayedInsert = true;
    UsageCategory = None;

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

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('p.N:' + Rec."Host No." + '/x=' + xRec."Host No.");
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('p.R:' + Rec."Host No." + '/' + Format(Rec."Line No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('p.C:' + Rec."Host No." + '/' + Format(Rec."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
}

page 85489 "HNE Act Lines NoSplit"
{
    PageType = ListPart;
    SourceTable = "HNE Line Call";
    DelayedInsert = true;
    UsageCategory = None;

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

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('p.N:' + Rec."Host No." + '/x=' + xRec."Host No.");
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('p.R:' + Rec."Host No." + '/' + Format(Rec."Line No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('p.C:' + Rec."Host No." + '/' + Format(Rec."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
}

page 85490 "HNE Act Lines NoDelay"
{
    PageType = ListPart;
    SourceTable = "HNE Line Call";
    AutoSplitKey = true;
    UsageCategory = None;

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

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('p.N:' + Rec."Host No." + '/x=' + xRec."Host No.");
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('p.R:' + Rec."Host No." + '/' + Format(Rec."Line No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('p.C:' + Rec."Host No." + '/' + Format(Rec."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
}

page 85491 "HNE Act Lines Temp"
{
    PageType = ListPart;
    SourceTable = "HNE Line Call";
    SourceTableTemporary = true;
    AutoSplitKey = true;
    DelayedInsert = true;
    UsageCategory = None;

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

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('p.N:' + Rec."Host No." + '/x=' + xRec."Host No.");
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('p.R:' + Rec."Host No." + '/' + Format(Rec."Line No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('p.C:' + Rec."Host No." + '/' + Format(Rec."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
}

page 85492 "HNE Act Lines Val"
{
    PageType = ListPart;
    SourceTable = "HNE Line Val";
    AutoSplitKey = true;
    DelayedInsert = true;
    UsageCategory = None;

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
}

page 86431 "HNE Call Document"
{
    PageType = Document;
    SourceTable = "HNE Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(NoCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            part(Lines; "HNE Act Lines") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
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
        Log: Codeunit "SH Trace";
}

page 85460 "HNE Call Card"
{
    PageType = Card;
    SourceTable = "HNE Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(NoCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            part(Lines; "HNE Act Lines") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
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
        Log: Codeunit "SH Trace";
}

page 85461 "HNE Call ListPlus"
{
    PageType = ListPlus;
    SourceTable = "HNE Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(NoCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            part(Lines; "HNE Act Lines") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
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
        Log: Codeunit "SH Trace";
}

page 86432 "HNE Call TwoParts"
{
    PageType = Document;
    SourceTable = "HNE Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(NoCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            part(Lines; "HNE Act Lines") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
            part(Lines8; "HNE Act Lines CurrOnly") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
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
        Log: Codeunit "SH Trace";
}

page 86433 "HNE Call NewOnly"
{
    PageType = Document;
    SourceTable = "HNE Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(NoCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            part(Lines; "HNE Act Lines NewOnly") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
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
        Log: Codeunit "SH Trace";
}

page 86434 "HNE Call CurrOnly"
{
    PageType = Document;
    SourceTable = "HNE Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(NoCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            part(Lines; "HNE Act Lines CurrOnly") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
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
        Log: Codeunit "SH Trace";
}

page 86424 "HNE Call Val"
{
    PageType = Document;
    SourceTable = "HNE Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(NoCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            part(Lines; "HNE Act Lines Val") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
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
        Log: Codeunit "SH Trace";
}

page 86425 "HNE Call Disabled"
{
    PageType = Document;
    SourceTable = "HNE Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(NoCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            part(Lines; "HNE Act Lines") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); Enabled = false; }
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
        Log: Codeunit "SH Trace";
}

page 86426 "HNE Call View"
{
    PageType = Document;
    SourceTable = "HNE Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(NoCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            part(Lines; "HNE Act Lines View") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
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
        Log: Codeunit "SH Trace";
}

page 86427 "HNE Call Sort"
{
    PageType = Document;
    SourceTable = "HNE Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(NoCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            part(Lines; "HNE Act Lines Sort") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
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
        Log: Codeunit "SH Trace";
}

page 86428 "HNE Call NoSplit"
{
    PageType = Document;
    SourceTable = "HNE Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(NoCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            part(Lines; "HNE Act Lines NoSplit") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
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
        Log: Codeunit "SH Trace";
}

page 86429 "HNE Call NoDelay"
{
    PageType = Document;
    SourceTable = "HNE Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(NoCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            part(Lines; "HNE Act Lines NoDelay") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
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
        Log: Codeunit "SH Trace";
}

page 86430 "HNE Call Temp"
{
    PageType = Document;
    SourceTable = "HNE Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(NoCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            part(Lines; "HNE Act Lines Temp") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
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
        Log: Codeunit "SH Trace";
}
