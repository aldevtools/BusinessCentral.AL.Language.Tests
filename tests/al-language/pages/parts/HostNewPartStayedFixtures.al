// Fixtures of "HNS Tests" (HostNewPartStayedTests.al): a host with a linked list part, and New() called on the host.
// The parts log their triggers with the record and xRec as "host no./line no.".
table 76010 "HNS Host"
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
}

table 76011 "HNS Line"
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

codeunit 76140 "HNS Log"
{
    SingleInstance = true;

    var
        Trace: Text;

    procedure Reset()
    begin
        Trace := '';
    end;

    procedure Add(Entry: Text)
    begin
        Trace += Entry + ';';
    end;

    procedure Take() Res: Text
    begin
        Res := Trace;
        Trace := '';
    end;
}

// Part with OnAfterGetCurrRecord only.
page 77240 "HNS Part CU"
{
    PageType = ListPart;
    SourceTable = "HNS Line";
    AutoSplitKey = true;
    DelayedInsert = true;
    UsageCategory = None;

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
            action(DumpAct)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('act:' + Rec."Host No." + '/' + Format(Rec."Line No.") + '/x=' + xRec."Host No." + '/' + Format(xRec."Line No."));
                end;
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Rec."Host No." + '/' + Format(Rec."Line No.") + '/x=' + xRec."Host No." + '/' + Format(xRec."Line No."));
    end;

    var
        Log: Codeunit "HNS Log";
}

// Part with OnFindRecord and OnNewRecord.
page 77241 "HNS Part FN"
{
    PageType = ListPart;
    SourceTable = "HNS Line";
    AutoSplitKey = true;
    DelayedInsert = true;
    UsageCategory = None;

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
            action(DumpAct)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('act:' + Rec."Host No." + '/' + Format(Rec."Line No.") + '/x=' + xRec."Host No." + '/' + Format(xRec."Line No."));
                end;
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
        FoundText: Text;
    begin
        Found := Rec.Find(Which);
        FoundText := 'No';
        if Found then
            FoundText := 'Yes';
        Log.Add('F' + Which + '=' + FoundText + ':' + Rec."Host No." + '/' + Format(Rec."Line No.") + '/x=' + xRec."Host No." + '/' + Format(xRec."Line No."));
        exit(Found);
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N:' + Rec."Host No." + '/' + Format(Rec."Line No.") + '/x=' + xRec."Host No." + '/' + Format(xRec."Line No."));
    end;

    var
        Log: Codeunit "HNS Log";
}

// Part with OnFindRecord and OnAfterGetCurrRecord.
page 77242 "HNS Part FC"
{
    PageType = ListPart;
    SourceTable = "HNS Line";
    AutoSplitKey = true;
    DelayedInsert = true;
    UsageCategory = None;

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
            action(DumpAct)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('act:' + Rec."Host No." + '/' + Format(Rec."Line No.") + '/x=' + xRec."Host No." + '/' + Format(xRec."Line No."));
                end;
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
        FoundText: Text;
    begin
        Found := Rec.Find(Which);
        FoundText := 'No';
        if Found then
            FoundText := 'Yes';
        Log.Add('F' + Which + '=' + FoundText + ':' + Rec."Host No." + '/' + Format(Rec."Line No.") + '/x=' + xRec."Host No." + '/' + Format(xRec."Line No."));
        exit(Found);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Rec."Host No." + '/' + Format(Rec."Line No.") + '/x=' + xRec."Host No." + '/' + Format(xRec."Line No."));
    end;

    var
        Log: Codeunit "HNS Log";
}

page 77243 "HNS DO CU"
{
    PageType = Document;
    SourceTable = "HNS Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(NoCtl; Rec."No.") { ApplicationArea = All; }
            part(Lines; "HNS Part CU") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Look)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "HNS Log";
                begin
                    Log.Add('h.act:' + Rec."No.");
                end;
            }
        }
    }
}

page 77244 "HNS DO FN"
{
    PageType = Document;
    SourceTable = "HNS Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(NoCtl; Rec."No.") { ApplicationArea = All; }
            part(Lines; "HNS Part FN") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Look)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "HNS Log";
                begin
                    Log.Add('h.act:' + Rec."No.");
                end;
            }
        }
    }
}

page 77245 "HNS DO FC"
{
    PageType = Document;
    SourceTable = "HNS Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(NoCtl; Rec."No.") { ApplicationArea = All; }
            part(Lines; "HNS Part FC") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Look)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "HNS Log";
                begin
                    Log.Add('h.act:' + Rec."No.");
                end;
            }
        }
    }
}

page 77246 "HNS LI CU"
{
    PageType = List;
    SourceTable = "HNS Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows) { field(NoCtl; Rec."No.") { ApplicationArea = All; } }
            part(Lines; "HNS Part CU") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Look)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "HNS Log";
                begin
                    Log.Add('h.act:' + Rec."No.");
                end;
            }
        }
    }
}

page 77247 "HNS DO CU Delayed"
{
    PageType = Document;
    SourceTable = "HNS Host";
    DelayedInsert = true;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(NoCtl; Rec."No.") { ApplicationArea = All; }
            part(Lines; "HNS Part CU") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Look)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "HNS Log";
                begin
                    Log.Add('h.act:' + Rec."No.");
                end;
            }
        }
    }
}
