// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-new-method
// Scope: in-scope
// Fixtures used: this folder only
//
// Fixtures of HostMoveTests.al: a host table with keys H1, H2, H3, a line table, and parts that write every trigger into
// one SingleInstance log. The triggers are the fact under test, so the pages differ only in type and in part triggers.

table 97984 "HM Host"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[30]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnInsert()
    var
        Log: Codeunit "HM Log";
    begin
        Log.Add('I:' + "No.");
    end;
}

table 97985 "HM Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Host No."; Code[20]) { }
        field(2; "Line No."; Integer) { }
        field(3; Descr; Text[30]) { }
    }
    keys
    {
        key(PK; "Host No.", "Line No.") { Clustered = true; }
    }
}

codeunit 97963 "HM Log"
{
    SingleInstance = true;

    var
        Trace: Text;
        Kept: Text;

    procedure Reset()
    begin
        Trace := '';
        Kept := '';
    end;

    procedure Add(Step: Text)
    begin
        Trace += Step + ';';
    end;

    procedure Take() Res: Text
    begin
        Res := Trace;
        Trace := '';
    end;

    procedure Keep(Step: Text)
    begin
        Kept += Step;
    end;

    procedure KeptText(): Text
    begin
        exit(Kept);
    end;

    procedure Dump(Tag: Text; Rec: Record "HM Line")
    begin
        Add(Tag + ':h=' + Rec."Host No." + ',l=' + Format(Rec."Line No.") + ',d=' + Rec.Descr);
    end;
}

page 97345 "HM PNC"
{
    PageType = ListPart;
    SourceTable = "HM Line";
    ApplicationArea = All;
    AutoSplitKey = true;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(Rows) { field(DescrCtl; Rec.Descr) { ApplicationArea = All; } }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DumpAct) { ApplicationArea = All; trigger OnAction() begin Log.Dump('act', Rec); end; }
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

    procedure Dump(Tag: Text)
    begin
        Log.Dump(Tag, Rec);
    end;

    var
        Log: Codeunit "HM Log";
}

page 97346 "HM PN"
{
    PageType = ListPart;
    SourceTable = "HM Line";
    ApplicationArea = All;
    AutoSplitKey = true;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(Rows) { field(DescrCtl; Rec.Descr) { ApplicationArea = All; } }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DumpAct) { ApplicationArea = All; trigger OnAction() begin Log.Dump('act', Rec); end; }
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
        Log: Codeunit "HM Log";
}

page 97347 "HM PC"
{
    PageType = ListPart;
    SourceTable = "HM Line";
    ApplicationArea = All;
    AutoSplitKey = true;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(Rows) { field(DescrCtl; Rec.Descr) { ApplicationArea = All; } }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DumpAct) { ApplicationArea = All; trigger OnAction() begin Log.Dump('act', Rec); end; }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('p.C:' + Rec."Host No." + '/' + Format(Rec."Line No."));
    end;

    procedure Dump(Tag: Text)
    begin
        Log.Dump(Tag, Rec);
    end;

    var
        Log: Codeunit "HM Log";
}

page 97348 "HM PF"
{
    PageType = ListPart;
    SourceTable = "HM Line";
    ApplicationArea = All;
    AutoSplitKey = true;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(Rows) { field(DescrCtl; Rec.Descr) { ApplicationArea = All; } }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DumpAct) { ApplicationArea = All; trigger OnAction() begin Log.Dump('act', Rec); end; }
        }
    }

    trigger OnFindRecord(Which: Text) Found: Boolean
    begin
        Found := Rec.Find(Which);
        Log.Add('p.F:' + Which + '/' + Rec."Host No." + '/' + Format(Found));
    end;

    procedure Dump(Tag: Text)
    begin
        Log.Dump(Tag, Rec);
    end;

    var
        Log: Codeunit "HM Log";
}

page 97350 "HM Doc"
{
    PageType = Document;
    SourceTable = "HM Host";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(NoCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            part(Lines; "HM PNC") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DumpAct) { ApplicationArea = All; trigger OnAction() begin CurrPage.Lines.Page.Dump('proc'); end; }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('N:' + Rec."No."); end;

    trigger OnAfterGetCurrRecord() begin Log.Add('C:' + Rec."No."); end;

    var
        Log: Codeunit "HM Log";
}

page 97351 "HM LP"
{
    PageType = ListPlus;
    SourceTable = "HM Host";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(NoCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            part(Lines; "HM PNC") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DumpAct) { ApplicationArea = All; trigger OnAction() begin CurrPage.Lines.Page.Dump('proc'); end; }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('N:' + Rec."No."); end;

    trigger OnAfterGetCurrRecord() begin Log.Add('C:' + Rec."No."); end;

    var
        Log: Codeunit "HM Log";
}

page 97352 "HM LI"
{
    PageType = List;
    SourceTable = "HM Host";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "HM PNC") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DumpAct) { ApplicationArea = All; trigger OnAction() begin CurrPage.Lines.Page.Dump('proc'); end; }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('N:' + Rec."No."); end;

    trigger OnAfterGetCurrRecord() begin Log.Add('C:' + Rec."No."); end;

    var
        Log: Codeunit "HM Log";
}

page 97353 "HM WS"
{
    PageType = Worksheet;
    SourceTable = "HM Host";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "HM PNC") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DumpAct) { ApplicationArea = All; trigger OnAction() begin CurrPage.Lines.Page.Dump('proc'); end; }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('N:' + Rec."No."); end;

    trigger OnAfterGetCurrRecord() begin Log.Add('C:' + Rec."No."); end;

    var
        Log: Codeunit "HM Log";
}

page 97354 "HM DocN"
{
    PageType = Document;
    SourceTable = "HM Host";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(NoCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            part(Lines; "HM PN") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DumpAct) { ApplicationArea = All; trigger OnAction() begin CurrPage.Lines.Page.Dump('proc'); end; }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('N:' + Rec."No."); end;

    trigger OnAfterGetCurrRecord() begin Log.Add('C:' + Rec."No."); end;

    var
        Log: Codeunit "HM Log";
}

page 97355 "HM DocC"
{
    PageType = Document;
    SourceTable = "HM Host";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(NoCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            part(Lines; "HM PC") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DumpAct) { ApplicationArea = All; trigger OnAction() begin CurrPage.Lines.Page.Dump('proc'); end; }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('N:' + Rec."No."); end;

    trigger OnAfterGetCurrRecord() begin Log.Add('C:' + Rec."No."); end;

    var
        Log: Codeunit "HM Log";
}

page 97356 "HM DocF"
{
    PageType = Document;
    SourceTable = "HM Host";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(NoCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            part(Lines; "HM PF") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DumpAct) { ApplicationArea = All; trigger OnAction() begin CurrPage.Lines.Page.Dump('proc'); end; }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('N:' + Rec."No."); end;

    trigger OnAfterGetCurrRecord() begin Log.Add('C:' + Rec."No."); end;

    var
        Log: Codeunit "HM Log";
}
