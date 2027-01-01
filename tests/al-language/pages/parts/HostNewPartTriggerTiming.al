// Fixtures of codeunit "HNT Tests" (HostNewPartTriggerTimingTests.al): tables, log, subscriber and the part pages.
// Each part page differs from "HNT P0" in one thing. The hosts are in HostNewPartTriggerTimingHosts.al.
// local object: the triggers of the part page, its properties and the host's link and layout are under test.

table 76007 "HNT Host"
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
        Log: Codeunit "HNT Log";
    begin
        Log.Add('I:' + "No.");
    end;
}

table 76008 "HNT Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Host No."; Code[20]) { }
        field(2; "Line No."; Integer) { }
        field(3; Descr; Text[30]) { }
        field(4; Kind; Code[10]) { }
    }
    keys
    {
        key(PK; "Host No.", "Line No.") { Clustered = true; }
    }
}

codeunit 76132 "HNT Log"
{
    SingleInstance = true;

    var
        Trace: Text;
        Kept: Text;
        Flag: Boolean;

    procedure Reset()
    begin
        Trace := '';
        Kept := '';
        Flag := false;
    end;

    procedure SetFlag(NewFlag: Boolean)
    begin
        Flag := NewFlag;
    end;

    procedure GetFlag(): Boolean
    begin
        exit(Flag);
    end;

    procedure Add(Entry: Text)
    begin
        Trace += Entry + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Trace;
        Trace := '';
    end;

    // Closes one step: its name and the entries logged since the step before.
    procedure Keep(Step: Text; Counts: Text)
    begin
        Kept += Step + '[' + Take() + ']' + Counts + ' ';
    end;

    procedure Result(): Text
    begin
        exit(DelChr(Kept + Take(), '>', ' '));
    end;

    procedure Dump(Tag: Text; Line: Record "HNT Line")
    begin
        Add(Tag + ':' + Line."Host No." + '/' + Format(Line."Line No.") + '/' + Line.Descr + '/' + Line.Kind);
    end;
}

codeunit 76133 "HNT Subs"
{
    [EventSubscriber(ObjectType::Page, Page::"HNT PS", 'OnNewRecordEvent', '', false, false)]
    local procedure PSOnNewRecord(var Rec: Record "HNT Line"; var xRec: Record "HNT Line")
    var
        Log: Codeunit "HNT Log";
    begin
        Log.Add('s.N:' + Rec."Host No." + '/x=' + xRec."Host No.");
    end;
}

// The control part: AutoSplitKey, DelayedInsert, OnOpenPage, OnNewRecord, OnAfterGetRecord, OnAfterGetCurrRecord.
page 77192 "HNT P0"
{
    PageType = ListPart;
    SourceTable = "HNT Line";
    AutoSplitKey = true;
    DelayedInsert = true;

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
            action(DumpAct) { ApplicationArea = All; trigger OnAction() begin Log.Dump('act', Rec); end; }
        }
    }

    trigger OnOpenPage() begin Log.Add('p.O'); end;
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('p.N:' + Rec."Host No." + '/x=' + xRec."Host No."); end;
    trigger OnAfterGetRecord() begin Log.Add('p.R:' + Rec."Host No." + '/' + Format(Rec."Line No.")); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('p.C:' + Rec."Host No." + '/' + Format(Rec."Line No.")); end;

    procedure Dump(Tag: Text)
    begin
        Log.Dump(Tag, Rec);
    end;

    var
        Log: Codeunit "HNT Log";
}

// Editable = false.
page 77193 "HNT P1"
{
    PageType = ListPart;
    SourceTable = "HNT Line";
    AutoSplitKey = true;
    DelayedInsert = true;
    Editable = false;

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
            action(DumpAct) { ApplicationArea = All; trigger OnAction() begin Log.Dump('act', Rec); end; }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('p.N:' + Rec."Host No." + '/x=' + xRec."Host No."); end;
    trigger OnAfterGetRecord() begin Log.Add('p.R:' + Rec."Host No." + '/' + Format(Rec."Line No.")); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('p.C:' + Rec."Host No." + '/' + Format(Rec."Line No.")); end;

    procedure Dump(Tag: Text)
    begin
        Log.Dump(Tag, Rec);
    end;

    var
        Log: Codeunit "HNT Log";
}

// InsertAllowed = false.
page 77194 "HNT P2"
{
    PageType = ListPart;
    SourceTable = "HNT Line";
    AutoSplitKey = true;
    DelayedInsert = true;
    InsertAllowed = false;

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
            action(DumpAct) { ApplicationArea = All; trigger OnAction() begin Log.Dump('act', Rec); end; }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('p.N:' + Rec."Host No." + '/x=' + xRec."Host No."); end;
    trigger OnAfterGetRecord() begin Log.Add('p.R:' + Rec."Host No." + '/' + Format(Rec."Line No.")); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('p.C:' + Rec."Host No." + '/' + Format(Rec."Line No.")); end;

    procedure Dump(Tag: Text)
    begin
        Log.Dump(Tag, Rec);
    end;

    var
        Log: Codeunit "HNT Log";
}

// OnFindRecord and OnNewRecord.
page 77195 "HNT FN"
{
    PageType = ListPart;
    SourceTable = "HNT Line";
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

    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('p.N:' + Rec."Host No." + '/x=' + xRec."Host No."); end;

    procedure Dump(Tag: Text)
    begin
        Log.Dump(Tag, Rec);
    end;

    var
        Log: Codeunit "HNT Log";
}

// OnFindRecord and OnAfterGetCurrRecord.
page 77196 "HNT FC"
{
    PageType = ListPart;
    SourceTable = "HNT Line";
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

    trigger OnAfterGetCurrRecord() begin Log.Add('p.C:' + Rec."Host No." + '/' + Format(Rec."Line No.")); end;

    procedure Dump(Tag: Text)
    begin
        Log.Dump(Tag, Rec);
    end;

    var
        Log: Codeunit "HNT Log";
}

// OnFindRecord, OnNewRecord and OnAfterGetCurrRecord.
page 77197 "HNT FNC"
{
    PageType = ListPart;
    SourceTable = "HNT Line";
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

    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('p.N:' + Rec."Host No." + '/x=' + xRec."Host No."); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('p.C:' + Rec."Host No." + '/' + Format(Rec."Line No.")); end;

    procedure Dump(Tag: Text)
    begin
        Log.Dump(Tag, Rec);
    end;

    var
        Log: Codeunit "HNT Log";
}

// The control of "HNT FN": OnNewRecord.
page 77198 "HNT EN"
{
    PageType = ListPart;
    SourceTable = "HNT Line";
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

    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('p.N:' + Rec."Host No." + '/x=' + xRec."Host No."); end;

    procedure Dump(Tag: Text)
    begin
        Log.Dump(Tag, Rec);
    end;

    var
        Log: Codeunit "HNT Log";
}

// The control of "HNT FC": OnAfterGetCurrRecord.
page 77199 "HNT EC"
{
    PageType = ListPart;
    SourceTable = "HNT Line";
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

    trigger OnAfterGetCurrRecord() begin Log.Add('p.C:' + Rec."Host No." + '/' + Format(Rec."Line No.")); end;

    procedure Dump(Tag: Text)
    begin
        Log.Dump(Tag, Rec);
    end;

    var
        Log: Codeunit "HNT Log";
}

// The control of "HNT FNC": OnNewRecord and OnAfterGetCurrRecord.
page 77200 "HNT ENC"
{
    PageType = ListPart;
    SourceTable = "HNT Line";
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

    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('p.N:' + Rec."Host No." + '/x=' + xRec."Host No."); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('p.C:' + Rec."Host No." + '/' + Format(Rec."Line No.")); end;

    procedure Dump(Tag: Text)
    begin
        Log.Dump(Tag, Rec);
    end;

    var
        Log: Codeunit "HNT Log";
}

// OnNewRecord in the page only; no AutoSplitKey, no DelayedInsert.
page 77201 "HNT PN"
{
    PageType = ListPart;
    SourceTable = "HNT Line";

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

    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('p.N:' + Rec."Host No." + '/x=' + xRec."Host No."); end;

    procedure Dump(Tag: Text)
    begin
        Log.Dump(Tag, Rec);
    end;

    var
        Log: Codeunit "HNT Log";
}

// No page trigger; OnNewRecord by the subscriber in codeunit "HNT Subs" only. No AutoSplitKey, no DelayedInsert.
page 77202 "HNT PS"
{
    PageType = ListPart;
    SourceTable = "HNT Line";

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

    procedure Dump(Tag: Text)
    begin
        Log.Dump(Tag, Rec);
    end;

    var
        Log: Codeunit "HNT Log";
}
