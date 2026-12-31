// Fixtures for SubformShownLineTests.al: a header, lines in a linked ListPart, host pages and the trigger log.

codeunit 80671 "LT SL Log"
{
    SingleInstance = true;

    var
        Entries: List of [Text];
        LastKind: Text;
        FirstNo: Integer;
        LastNo: Integer;
        Target: Integer;

    // Consecutive rows of one trigger are written as one range: r1-20.
    procedure Row(Kind: Text; No: Integer)
    begin
        if (Kind = LastKind) and (No = LastNo + 1) then begin
            LastNo := No;
            Entries.Set(Entries.Count(), Kind + Format(FirstNo) + '-' + Format(No));
            exit;
        end;
        LastKind := Kind;
        FirstNo := No;
        LastNo := No;
        Entries.Add(Kind + Format(No));
    end;

    procedure Add(Entry: Text)
    begin
        LastKind := '';
        Entries.Add(Entry);
    end;

    procedure Reset()
    begin
        LastKind := '';
        Clear(Entries);
    end;

    procedure Get(): Text
    var
        Entry: Text;
        Result: Text;
    begin
        foreach Entry in Entries do begin
            if Result <> '' then
                Result += ' ';
            Result += Entry;
        end;
        exit(Result);
    end;

    procedure SetTarget(No: Integer)
    begin
        Target := No;
    end;

    procedure GetTarget(): Integer
    begin
        exit(Target);
    end;
}

table 80672 "LT SL Doc"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Descr; Text[30]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 80673 "LT SL Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Doc No."; Code[10]) { }
        field(2; "Line No."; Integer) { }
        field(3; Qty; Integer) { }
    }

    keys
    {
        key(PK; "Doc No.", "Line No.") { Clustered = true; }
    }
}

table 80674 "LT SL Sub"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Doc No."; Code[10]) { }
        field(2; "Line No."; Integer) { }
        field(3; "Sub No."; Integer) { }
    }

    keys
    {
        key(PK; "Doc No.", "Line No.", "Sub No.") { Clustered = true; }
    }
}

// The key is the line number alone: the header link filters a field outside the key.
table 80675 "LT SL Entry"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Doc No."; Code[10]) { }
        field(2; "Line No."; Integer) { }
    }

    keys
    {
        key(PK; "Line No.") { Clustered = true; }
    }
}

page 80676 "LT SL Lines"
{
    PageType = ListPart;
    SourceTable = "LT SL Line";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Row('r', Rec."Line No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Row('c', Rec."Line No.");
    end;

    var
        Log: Codeunit "LT SL Log";
}

page 80677 "LT SL Lines AGR"
{
    PageType = ListPart;
    SourceTable = "LT SL Line";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Row('r', Rec."Line No.");
    end;

    var
        Log: Codeunit "LT SL Log";
}

page 80678 "LT SL Lines None"
{
    PageType = ListPart;
    SourceTable = "LT SL Line";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }
}

page 80679 "LT SL Lines Two"
{
    PageType = ListPart;
    SourceTable = "LT SL Line";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Row('s', Rec."Line No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Row('t', Rec."Line No.");
    end;

    var
        Log: Codeunit "LT SL Log";
}

page 80762 "LT SL Subs"
{
    PageType = ListPart;
    SourceTable = "LT SL Sub";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field("Sub No."; Rec."Sub No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Row('p', Rec."Line No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Row('q', Rec."Line No.");
    end;

    var
        Log: Codeunit "LT SL Log";
}

page 80681 "LT SL Entries"
{
    PageType = ListPart;
    SourceTable = "LT SL Entry";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Row('r', Rec."Line No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Row('c', Rec."Line No.");
    end;

    var
        Log: Codeunit "LT SL Log";
}

page 80682 "LT SL Document"
{
    PageType = Document;
    SourceTable = "LT SL Doc";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Descr; Rec.Descr) { ApplicationArea = All; }
            part(Lines; "LT SL Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nop)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A');
                    Log.Add('E');
                end;
            }
            action(ModLine)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Line: Record "LT SL Line";
                begin
                    Log.Add('A');
                    Line.Get(Rec."No.", Log.GetTarget());
                    Line.Qty += 1;
                    Line.Modify();
                    Log.Add('E');
                end;
            }
            action(DelLine)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Line: Record "LT SL Line";
                begin
                    Log.Add('A');
                    Line.Get(Rec."No.", Log.GetTarget());
                    Line.Delete();
                    Log.Add('E');
                end;
            }
            action(InsBefore)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Line: Record "LT SL Line";
                begin
                    Log.Add('A');
                    Line.Init();
                    Line."Doc No." := Rec."No.";
                    Line."Line No." := Log.GetTarget() - 5;
                    Line.Insert();
                    Log.Add('E');
                end;
            }
            action(UpdF)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A');
                    CurrPage.Update(false);
                    Log.Add('E');
                end;
            }
            action(Save)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A');
                    CurrPage.SaveRecord();
                    Log.Add('E');
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Rec."No.");
    end;

    var
        Log: Codeunit "LT SL Log";
}

pageextension 80691 "LT SL Document Ext" extends "LT SL Document"
{
    actions
    {
        addlast(Processing)
        {
            action(NopX)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "LT SL Log";
                begin
                    Log.Add('A');
                    Log.Add('E');
                end;
            }
        }
    }
}

page 80683 "LT SL Card"
{
    PageType = Card;
    SourceTable = "LT SL Doc";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT SL Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nop)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A');
                    Log.Add('E');
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Rec."No.");
    end;

    var
        Log: Codeunit "LT SL Log";
}

page 80684 "LT SL ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT SL Doc";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT SL Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nop)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A');
                    Log.Add('E');
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Rec."No.");
    end;

    var
        Log: Codeunit "LT SL Log";
}

page 80685 "LT SL Provider"
{
    PageType = Document;
    SourceTable = "LT SL Doc";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT SL Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
            }
            part(Subs; "LT SL Subs")
            {
                ApplicationArea = All;
                Provider = Lines;
                SubPageLink = "Doc No." = field("Doc No."), "Line No." = field("Line No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nop)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A');
                    Log.Add('E');
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Rec."No.");
    end;

    var
        Log: Codeunit "LT SL Log";
}

page 80763 "LT SL Provider Hidden"
{
    PageType = Document;
    SourceTable = "LT SL Doc";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT SL Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
            }
            part(Subs; "LT SL Subs")
            {
                ApplicationArea = All;
                Provider = Lines;
                SubPageLink = "Doc No." = field("Doc No."), "Line No." = field("Line No.");
                Visible = false;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nop)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A');
                    Log.Add('E');
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Rec."No.");
    end;

    var
        Log: Codeunit "LT SL Log";
}

page 80764 "LT SL Two Subforms"
{
    PageType = Document;
    SourceTable = "LT SL Doc";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT SL Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
            }
            part(Lines2; "LT SL Lines Two")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nop)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A');
                    Log.Add('E');
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Rec."No.");
    end;

    var
        Log: Codeunit "LT SL Log";
}

page 80765 "LT SL Document AGR"
{
    PageType = Document;
    SourceTable = "LT SL Doc";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT SL Lines AGR")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nop)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A');
                    Log.Add('E');
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Rec."No.");
    end;

    var
        Log: Codeunit "LT SL Log";
}

page 80766 "LT SL Document None"
{
    PageType = Document;
    SourceTable = "LT SL Doc";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT SL Lines None")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nop)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A');
                    Log.Add('E');
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Rec."No.");
    end;

    var
        Log: Codeunit "LT SL Log";
}

page 80767 "LT SL Document Entries"
{
    PageType = Document;
    SourceTable = "LT SL Doc";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT SL Entries")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Rec."No.");
    end;

    var
        Log: Codeunit "LT SL Log";
}
