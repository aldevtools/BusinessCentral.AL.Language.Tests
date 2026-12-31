// Fixtures for SubformShownLineViewTests.al: linked ListParts that have a view or a filter of their own, and their host pages.

codeunit 80823 "LT SL View Log"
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
        E: Text;
        Result: Text;
    begin
        foreach E in Entries do
            if Result = '' then
                Result := E
            else
                Result += ' ' + E;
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

table 80810 "LT SL View Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Doc Type"; Option) { OptionMembers = Quote,Order; }
        field(2; "Doc No."; Code[10]) { }
        field(3; "Line No."; Integer) { }
        field(4; "Sort No."; Integer) { }
        field(5; Grp; Integer) { }
    }

    keys
    {
        key(PK; "Doc Type", "Doc No.", "Line No.") { Clustered = true; }
        key(SortKey; "Doc Type", "Doc No.", "Sort No.") { }
    }

    procedure DeleteLine(DocNo: Code[10]; LineNo: Integer)
    begin
        Get("Doc Type"::Order, DocNo, LineNo);
        Delete();
    end;

    procedure RenameToQuote(DocNo: Code[10]; LineNo: Integer)
    begin
        Get("Doc Type"::Order, DocNo, LineNo);
        Rename("Doc Type"::Quote, DocNo, LineNo);
    end;

    procedure SetGroup9(DocNo: Code[10]; LineNo: Integer)
    begin
        Get("Doc Type"::Order, DocNo, LineNo);
        Grp := 9;
        Modify();
    end;
}

page 80811 "LT SL View Plain Lines"
{
    PageType = ListPart;
    SourceTable = "LT SL View Line";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Grp; Rec.Grp) { ApplicationArea = All; }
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
        Log: Codeunit "LT SL View Log";
}

page 80812 "LT SL View Where Lines"
{
    PageType = ListPart;
    SourceTable = "LT SL View Line";
    SourceTableView = where("Doc Type" = const(Order));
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
        Log: Codeunit "LT SL View Log";
}

page 80813 "LT SL View Sorted Lines"
{
    PageType = ListPart;
    SourceTable = "LT SL View Line";
    SourceTableView = sorting("Doc Type", "Doc No.", "Sort No.");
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
        Log: Codeunit "LT SL View Log";
}

page 80814 "LT SL View Desc Lines"
{
    PageType = ListPart;
    SourceTable = "LT SL View Line";
    SourceTableView = sorting("Doc Type", "Doc No.", "Sort No.") order(descending) where("Doc Type" = const(Order));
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
        Log: Codeunit "LT SL View Log";
}

page 80815 "LT SL View Open2 Lines"
{
    PageType = ListPart;
    SourceTable = "LT SL View Line";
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

    trigger OnOpenPage()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Grp, 0);
        Rec.FilterGroup(0);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Row('r', Rec."Line No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Row('c', Rec."Line No.");
    end;

    var
        Log: Codeunit "LT SL View Log";
}

page 80816 "LT SL View Plain Doc"
{
    PageType = Document;
    SourceTable = "LT SL Doc";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT SL View Plain Lines")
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
            action(ToQuote)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Line: Record "LT SL View Line";
                begin
                    Log.Add('A');
                    Line.RenameToQuote(Rec."No.", Log.GetTarget());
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
        Log: Codeunit "LT SL View Log";
}

page 80817 "LT SL View Where Doc"
{
    PageType = Document;
    SourceTable = "LT SL Doc";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT SL View Where Lines")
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
            action(Del)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Line: Record "LT SL View Line";
                begin
                    Log.Add('A');
                    Line.DeleteLine(Rec."No.", Log.GetTarget());
                    Log.Add('E');
                end;
            }
            action(ToQuote)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Line: Record "LT SL View Line";
                begin
                    Log.Add('A');
                    Line.RenameToQuote(Rec."No.", Log.GetTarget());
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
        Log: Codeunit "LT SL View Log";
}

page 80818 "LT SL View Sorted Doc"
{
    PageType = Document;
    SourceTable = "LT SL Doc";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT SL View Sorted Lines")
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
            action(Del)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Line: Record "LT SL View Line";
                begin
                    Log.Add('A');
                    Line.DeleteLine(Rec."No.", Log.GetTarget());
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
        Log: Codeunit "LT SL View Log";
}

page 80819 "LT SL View Desc Doc"
{
    PageType = Document;
    SourceTable = "LT SL Doc";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT SL View Desc Lines")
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
            action(Del)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Line: Record "LT SL View Line";
                begin
                    Log.Add('A');
                    Line.DeleteLine(Rec."No.", Log.GetTarget());
                    Log.Add('E');
                end;
            }
            action(ToQuote)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Line: Record "LT SL View Line";
                begin
                    Log.Add('A');
                    Line.RenameToQuote(Rec."No.", Log.GetTarget());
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
        Log: Codeunit "LT SL View Log";
}

page 80820 "LT SL View Part Doc"
{
    PageType = Document;
    SourceTable = "LT SL Doc";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT SL View Plain Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                SubPageView = sorting("Doc Type", "Doc No.", "Sort No.") order(descending) where("Doc Type" = const(Order));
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
        Log: Codeunit "LT SL View Log";
}

page 80821 "LT SL View Open2 Doc"
{
    PageType = Document;
    SourceTable = "LT SL Doc";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT SL View Open2 Lines")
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
            action(LeaveGroup)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Line: Record "LT SL View Line";
                begin
                    Log.Add('A');
                    Line.SetGroup9(Rec."No.", Log.GetTarget());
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
        Log: Codeunit "LT SL View Log";
}
