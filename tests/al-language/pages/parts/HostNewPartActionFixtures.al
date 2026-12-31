// Fixtures of "HNPA Tests": a List and a Worksheet host with a linked list part, and New() followed by a part action.
// The group variants differ only in the group or part around the same part: none (T), group Editable = false (GF), group
// Editable = variable that is false (GV), part Editable = false (PE), group Editable = variable that is true (GT).
table 95600 "HNPA Host"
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
        Log: Codeunit "HNPA Log";
    begin
        Log.Add('I:' + "No.");
    end;
}

table 95601 "HNPA Line"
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

codeunit 95600 "HNPA Log"
{
    SingleInstance = true;

    var
        Trace: Text;
        Kept: Text;

    // Hosts H1, H2 and H3, each with one line or with none.
    procedure Init(WithLines: Boolean)
    var
        Host: Record "HNPA Host";
        Line: Record "HNPA Line";
        i: Integer;
    begin
        Host.DeleteAll();
        Line.DeleteAll();
        for i := 1 to 3 do begin
            Host."No." := 'H' + Format(i);
            Host.Name := 'n' + Host."No.";
            Host.Insert();
            if WithLines then begin
                Line."Host No." := Host."No.";
                Line."Line No." := 10000;
                Line.Descr := 'L' + Host."No.";
                Line.Insert();
            end;
        end;
        Commit();
        ClearLastError();
        Trace := '';
        Kept := '';
    end;

    procedure Add(Entry: Text)
    begin
        Trace += Entry + ';';
    end;

    local procedure Take() Res: Text
    begin
        Res := Trace;
        Trace := '';
    end;

    // Closes a step: its name, the triggers it ran, and the stored host and line rows after it.
    procedure Step(Name: Text)
    begin
        Kept += Name + '[' + Take() + ']{' + Stored() + '} ';
    end;

    // The Document host cells: one host H1 with one line, and after each step only the row counts.
    procedure InitOne()
    var
        Host: Record "HNPA Host";
        Line: Record "HNPA Line";
    begin
        Host.DeleteAll();
        Line.DeleteAll();
        Host."No." := 'H1';
        Host.Name := 'L1';
        Host.Insert();
        Line."Host No." := 'H1';
        Line."Line No." := 10000;
        Line.Descr := 'L1';
        Line.Kind := 'A';
        Line.Insert();
        Trace := '';
        Kept := '';
    end;

    procedure CountStep(Name: Text)
    var
        Host: Record "HNPA Host";
        Line: Record "HNPA Line";
    begin
        Kept += Name + '[' + Take() + ']h' + Format(Host.Count()) + 'l' + Format(Line.Count()) + ' ';
    end;

    procedure KeptText(): Text
    begin
        exit(Kept);
    end;

    procedure Dump(Tag: Text; Rec: Record "HNPA Line")
    begin
        Add(Tag + ':h=' + Rec."Host No." + ',l=' + Format(Rec."Line No.") + ',d=' + Rec.Descr + ',k=' + Rec.Kind +
            ',a=' + Format(Rec.Amount, 0, 9) + ',f=' + Format(Rec.Flag, 0, 9));
    end;

    procedure Result(): Text
    begin
        exit(StrSubstNo('%1REST[%2] %3', Kept, Take(), GetLastErrorText()));
    end;

    local procedure Stored() Res: Text
    var
        Host: Record "HNPA Host";
        Line: Record "HNPA Line";
    begin
        Res := 'h=';
        if Host.FindSet() then
            repeat
                Res += '<' + Host."No." + '>';
            until Host.Next() = 0;
        Res += ' l=';
        if Line.FindSet() then
            repeat
                Res += '<' + Line."Host No." + '/' + Format(Line."Line No.") + '/' + Line.Descr + '>';
            until Line.Next() = 0;
    end;
}

page 95600 "HNPA Part"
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
                    Log.Add('act:' + Rec."Host No." + '/' + Format(Rec."Line No.") + '/' + Rec.Descr);
                end;
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('p.N:' + Rec."Host No." + '/' + Format(Rec."Line No.") + '/x=' + xRec."Host No.");
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('p.R:' + Rec."Host No." + '/' + Format(Rec."Line No.") + '/x=' + xRec."Host No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('p.C:' + Rec."Host No." + '/' + Format(Rec."Line No.") + '/x=' + xRec."Host No.");
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('p.OIR:' + Rec."Host No." + '/' + Format(Rec."Line No.") + '/x=' + xRec."Host No.");
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('p.M:' + Rec."Host No." + '/' + Format(Rec."Line No.") + '/x=' + xRec."Host No.");
        exit(true);
    end;

    var
        Log: Codeunit "HNPA Log";
}

page 95601 "HNPA List T"
{
    PageType = List;
    SourceTable = "HNPA Host";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "HNPA Part") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N:' + Rec."No." + '/x=' + xRec."No.");
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R:' + Rec."No." + '/x=' + xRec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Rec."No." + '/x=' + xRec."No.");
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('OIR:' + Rec."No." + '/x=' + xRec."No.");
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('M:' + Rec."No." + '/x=' + xRec."No.");
        exit(true);
    end;

    var
        Log: Codeunit "HNPA Log";
}

page 95602 "HNPA List GF"
{
    PageType = List;
    SourceTable = "HNPA Host";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
            group(Grp)
            {
                Editable = false;
                part(Lines; "HNPA Part") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N:' + Rec."No." + '/x=' + xRec."No.");
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R:' + Rec."No." + '/x=' + xRec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Rec."No." + '/x=' + xRec."No.");
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('OIR:' + Rec."No." + '/x=' + xRec."No.");
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('M:' + Rec."No." + '/x=' + xRec."No.");
        exit(true);
    end;

    var
        Log: Codeunit "HNPA Log";
}

page 95603 "HNPA List GV"
{
    PageType = List;
    SourceTable = "HNPA Host";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
            group(Grp)
            {
                Editable = Flag;
                part(Lines; "HNPA Part") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Flag := false;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N:' + Rec."No." + '/x=' + xRec."No.");
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R:' + Rec."No." + '/x=' + xRec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Rec."No." + '/x=' + xRec."No.");
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('OIR:' + Rec."No." + '/x=' + xRec."No.");
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('M:' + Rec."No." + '/x=' + xRec."No.");
        exit(true);
    end;

    var
        Log: Codeunit "HNPA Log";
        Flag: Boolean;
}

page 95604 "HNPA List PE"
{
    PageType = List;
    SourceTable = "HNPA Host";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "HNPA Part") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); Editable = false; }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N:' + Rec."No." + '/x=' + xRec."No.");
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R:' + Rec."No." + '/x=' + xRec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Rec."No." + '/x=' + xRec."No.");
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('OIR:' + Rec."No." + '/x=' + xRec."No.");
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('M:' + Rec."No." + '/x=' + xRec."No.");
        exit(true);
    end;

    var
        Log: Codeunit "HNPA Log";
}

page 95605 "HNPA List GT"
{
    PageType = List;
    SourceTable = "HNPA Host";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
            group(Grp)
            {
                Editable = Flag;
                part(Lines; "HNPA Part") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Flag := true;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N:' + Rec."No." + '/x=' + xRec."No.");
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R:' + Rec."No." + '/x=' + xRec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Rec."No." + '/x=' + xRec."No.");
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('OIR:' + Rec."No." + '/x=' + xRec."No.");
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('M:' + Rec."No." + '/x=' + xRec."No.");
        exit(true);
    end;

    var
        Log: Codeunit "HNPA Log";
        Flag: Boolean;
}

page 95606 "HNPA Sheet T"
{
    PageType = Worksheet;
    SourceTable = "HNPA Host";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "HNPA Part") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N:' + Rec."No." + '/x=' + xRec."No.");
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R:' + Rec."No." + '/x=' + xRec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Rec."No." + '/x=' + xRec."No.");
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('OIR:' + Rec."No." + '/x=' + xRec."No.");
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('M:' + Rec."No." + '/x=' + xRec."No.");
        exit(true);
    end;

    var
        Log: Codeunit "HNPA Log";
}

page 95607 "HNPA Sheet GF"
{
    PageType = Worksheet;
    SourceTable = "HNPA Host";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
            group(Grp)
            {
                Editable = false;
                part(Lines; "HNPA Part") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N:' + Rec."No." + '/x=' + xRec."No.");
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R:' + Rec."No." + '/x=' + xRec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Rec."No." + '/x=' + xRec."No.");
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('OIR:' + Rec."No." + '/x=' + xRec."No.");
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('M:' + Rec."No." + '/x=' + xRec."No.");
        exit(true);
    end;

    var
        Log: Codeunit "HNPA Log";
}

page 95608 "HNPA Sheet GV"
{
    PageType = Worksheet;
    SourceTable = "HNPA Host";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
            group(Grp)
            {
                Editable = Flag;
                part(Lines; "HNPA Part") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Flag := false;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N:' + Rec."No." + '/x=' + xRec."No.");
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R:' + Rec."No." + '/x=' + xRec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Rec."No." + '/x=' + xRec."No.");
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('OIR:' + Rec."No." + '/x=' + xRec."No.");
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('M:' + Rec."No." + '/x=' + xRec."No.");
        exit(true);
    end;

    var
        Log: Codeunit "HNPA Log";
        Flag: Boolean;
}

page 95609 "HNPA Sheet PE"
{
    PageType = Worksheet;
    SourceTable = "HNPA Host";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "HNPA Part") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); Editable = false; }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N:' + Rec."No." + '/x=' + xRec."No.");
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R:' + Rec."No." + '/x=' + xRec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Rec."No." + '/x=' + xRec."No.");
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('OIR:' + Rec."No." + '/x=' + xRec."No.");
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('M:' + Rec."No." + '/x=' + xRec."No.");
        exit(true);
    end;

    var
        Log: Codeunit "HNPA Log";
}

page 95610 "HNPA Sheet GT"
{
    PageType = Worksheet;
    SourceTable = "HNPA Host";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
            group(Grp)
            {
                Editable = Flag;
                part(Lines; "HNPA Part") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Flag := true;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N:' + Rec."No." + '/x=' + xRec."No.");
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R:' + Rec."No." + '/x=' + xRec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Rec."No." + '/x=' + xRec."No.");
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('OIR:' + Rec."No." + '/x=' + xRec."No.");
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('M:' + Rec."No." + '/x=' + xRec."No.");
        exit(true);
    end;

    var
        Log: Codeunit "HNPA Log";
        Flag: Boolean;
}
