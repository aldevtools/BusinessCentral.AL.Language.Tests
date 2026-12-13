// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-subpagelink-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects declared in this file (PG EPV *)
// local object: the parts' SourceTableView and SubPageLink forms, their source tables and the actions that read Rec are under test; the
//   SingleInstance log is owned by test codeunit 76194 only.
// Probe (al-runner issue 10025): what Rec holds in the code of a ListPart that shows NO row when the part declares a SourceTableView or
//   its SubPageLink names a field outside the part table's primary key. EmptyPartRecLink.al measures the part with neither: Rec holds
//   the single values of the link on the key fields. Base Application page 520 "Item Availability by Lot No." links its temporary
//   ListPart 514 by "Item No." = field("No."), a field outside the key of table 520 "Availability Info. Buffer", and calls a procedure
//   of the part from the host.
// Area (one cell per test, one observation per test): the part's SourceTableView (a const outside the key, a const on a key field, a
//   sort only), a const and a field() link on a field outside the key, a link field wholly outside the key, a temporary against a
//   stored source table, InsertAllowed = false against the default; read by an action of the part invoked through the TestPart, by
//   an action of the host that calls a procedure of the part, and by the part's OnAfterGetCurrRecord; the host a Card or a Document,
//   opened by OpenView, OpenEdit, OpenNew, or run by Page.Run behind TestPage.Trap (SetTableView of one row or of a range of two
//   rows, with SetRecord on the second row or without it), and moved by GoToRecord; the part in the content area or the FactBoxes
//   area; a SourceTableView const and a link const on the same key field, of the same value and of another value.
// BC versions: 27-29

table 76170 "PG EPV Head"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { DataClassification = SystemMetadata; }
        field(2; Name; Text[30]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

// The rows of the parts: the key is "Item No.", Line; "Show Line" and Kind are outside it.
table 76171 "PG EPV Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Item No."; Code[20]) { DataClassification = SystemMetadata; }
        field(2; Line; Integer) { DataClassification = SystemMetadata; }
        field(3; "Show Line"; Boolean) { DataClassification = SystemMetadata; }
        field(4; Kind; Code[20]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Item No.", Line) { Clustered = true; }
    }
}

// A table keyed by an entry number, as table 520 "Availability Info. Buffer": "Item No." is outside the key.
table 76172 "PG EPV Entry"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { DataClassification = SystemMetadata; }
        field(2; "Item No."; Code[20]) { DataClassification = SystemMetadata; }
        field(3; Kind; Code[20]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

// A ListPart: temporary, a SourceTableView on a field outside the key (the shape of al-runner issue 10025).
page 76173 "PG EPV Part View Temp"
{
    PageType = ListPart;
    SourceTable = "PG EPV Row";
    SourceTableTemporary = true;
    SourceTableView = where("Show Line" = const(true));
    InsertAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(LineCtl; Rec.Line) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadRec)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG EPV Log";
                begin
                    Log.AddAction('act=' + Rec."Item No." + '/' + Format(Rec.Line) + '/' + Format(Rec."Show Line", 0, 9) + '/' + Rec.Kind);
                end;
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PG EPV Log";
    begin
        Log.AddCurr('agcr=' + Rec."Item No." + '/' + Format(Rec.Line) + '/' + Format(Rec."Show Line", 0, 9) + '/' + Rec.Kind);
    end;

    // What the host reads of the part's Rec through CurrPage.<part>.Page.
    procedure RecText(): Text
    begin
        exit('proc=' + Rec."Item No." + '/' + Format(Rec.Line) + '/' + Format(Rec."Show Line", 0, 9) + '/' + Rec.Kind);
    end;
}

// A ListPart: temporary, no SourceTableView.
page 76174 "PG EPV Part Temp"
{
    PageType = ListPart;
    SourceTable = "PG EPV Row";
    SourceTableTemporary = true;
    InsertAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(LineCtl; Rec.Line) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadRec)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG EPV Log";
                begin
                    Log.AddAction('act=' + Rec."Item No." + '/' + Format(Rec.Line) + '/' + Format(Rec."Show Line", 0, 9) + '/' + Rec.Kind);
                end;
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PG EPV Log";
    begin
        Log.AddCurr('agcr=' + Rec."Item No." + '/' + Format(Rec.Line) + '/' + Format(Rec."Show Line", 0, 9) + '/' + Rec.Kind);
    end;

    // What the host reads of the part's Rec through CurrPage.<part>.Page.
    procedure RecText(): Text
    begin
        exit('proc=' + Rec."Item No." + '/' + Format(Rec.Line) + '/' + Format(Rec."Show Line", 0, 9) + '/' + Rec.Kind);
    end;
}

// A ListPart: stored, a SourceTableView on a field outside the key.
page 76175 "PG EPV Part View"
{
    PageType = ListPart;
    SourceTable = "PG EPV Row";
    SourceTableView = where("Show Line" = const(true));
    InsertAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(LineCtl; Rec.Line) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadRec)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG EPV Log";
                begin
                    Log.AddAction('act=' + Rec."Item No." + '/' + Format(Rec.Line) + '/' + Format(Rec."Show Line", 0, 9) + '/' + Rec.Kind);
                end;
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PG EPV Log";
    begin
        Log.AddCurr('agcr=' + Rec."Item No." + '/' + Format(Rec.Line) + '/' + Format(Rec."Show Line", 0, 9) + '/' + Rec.Kind);
    end;

    // What the host reads of the part's Rec through CurrPage.<part>.Page.
    procedure RecText(): Text
    begin
        exit('proc=' + Rec."Item No." + '/' + Format(Rec.Line) + '/' + Format(Rec."Show Line", 0, 9) + '/' + Rec.Kind);
    end;
}

// A ListPart: stored, no SourceTableView.
page 76176 "PG EPV Part"
{
    PageType = ListPart;
    SourceTable = "PG EPV Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(LineCtl; Rec.Line) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadRec)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG EPV Log";
                begin
                    Log.AddAction('act=' + Rec."Item No." + '/' + Format(Rec.Line) + '/' + Format(Rec."Show Line", 0, 9) + '/' + Rec.Kind);
                end;
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PG EPV Log";
    begin
        Log.AddCurr('agcr=' + Rec."Item No." + '/' + Format(Rec.Line) + '/' + Format(Rec."Show Line", 0, 9) + '/' + Rec.Kind);
    end;

    // What the host reads of the part's Rec through CurrPage.<part>.Page.
    procedure RecText(): Text
    begin
        exit('proc=' + Rec."Item No." + '/' + Format(Rec.Line) + '/' + Format(Rec."Show Line", 0, 9) + '/' + Rec.Kind);
    end;
}

// A ListPart: temporary, a SourceTableView on the second key field.
page 76177 "PG EPV Part KeyView Temp"
{
    PageType = ListPart;
    SourceTable = "PG EPV Row";
    SourceTableTemporary = true;
    SourceTableView = where(Line = const(7));
    InsertAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(LineCtl; Rec.Line) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadRec)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG EPV Log";
                begin
                    Log.AddAction('act=' + Rec."Item No." + '/' + Format(Rec.Line) + '/' + Format(Rec."Show Line", 0, 9) + '/' + Rec.Kind);
                end;
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PG EPV Log";
    begin
        Log.AddCurr('agcr=' + Rec."Item No." + '/' + Format(Rec.Line) + '/' + Format(Rec."Show Line", 0, 9) + '/' + Rec.Kind);
    end;

    // What the host reads of the part's Rec through CurrPage.<part>.Page.
    procedure RecText(): Text
    begin
        exit('proc=' + Rec."Item No." + '/' + Format(Rec.Line) + '/' + Format(Rec."Show Line", 0, 9) + '/' + Rec.Kind);
    end;
}

// A ListPart: temporary, a SourceTableView that only sorts.
page 76178 "PG EPV Part Sorted Temp"
{
    PageType = ListPart;
    SourceTable = "PG EPV Row";
    SourceTableTemporary = true;
    SourceTableView = sorting(Line) order(descending);
    InsertAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(LineCtl; Rec.Line) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadRec)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG EPV Log";
                begin
                    Log.AddAction('act=' + Rec."Item No." + '/' + Format(Rec.Line) + '/' + Format(Rec."Show Line", 0, 9) + '/' + Rec.Kind);
                end;
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PG EPV Log";
    begin
        Log.AddCurr('agcr=' + Rec."Item No." + '/' + Format(Rec.Line) + '/' + Format(Rec."Show Line", 0, 9) + '/' + Rec.Kind);
    end;

    // What the host reads of the part's Rec through CurrPage.<part>.Page.
    procedure RecText(): Text
    begin
        exit('proc=' + Rec."Item No." + '/' + Format(Rec.Line) + '/' + Format(Rec."Show Line", 0, 9) + '/' + Rec.Kind);
    end;
}

// A ListPart: temporary, a table whose key is an entry number: every link field is outside the key (page 520's shape).
page 76179 "PG EPV Part Entry Temp"
{
    PageType = ListPart;
    SourceTable = "PG EPV Entry";
    SourceTableTemporary = true;
    InsertAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(EntryCtl; Rec."Entry No.") { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadRec)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG EPV Log";
                begin
                    Log.AddAction('act=' + Format(Rec."Entry No.") + '/' + Rec."Item No." + '/' + Rec.Kind);
                end;
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PG EPV Log";
    begin
        Log.AddCurr('agcr=' + Format(Rec."Entry No.") + '/' + Rec."Item No." + '/' + Rec.Kind);
    end;

    // What the host reads of the part's Rec through CurrPage.<part>.Page.
    procedure RecText(): Text
    begin
        exit('proc=' + Format(Rec."Entry No.") + '/' + Rec."Item No." + '/' + Rec.Kind);
    end;
}

// A ListPart: temporary, a SourceTableView filter() of one value on the second key field.
page 76195 "PG EPV Part KeyFilter Temp"
{
    PageType = ListPart;
    SourceTable = "PG EPV Row";
    SourceTableTemporary = true;
    SourceTableView = where(Line = filter(7));
    InsertAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(LineCtl; Rec.Line) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadRec)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG EPV Log";
                begin
                    Log.AddAction('act=' + Rec."Item No." + '/' + Format(Rec.Line) + '/' + Format(Rec."Show Line", 0, 9) + '/' + Rec.Kind);
                end;
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PG EPV Log";
    begin
        Log.AddCurr('agcr=' + Rec."Item No." + '/' + Format(Rec.Line) + '/' + Format(Rec."Show Line", 0, 9) + '/' + Rec.Kind);
    end;

    // What the host reads of the part's Rec through CurrPage.<part>.Page.
    procedure RecText(): Text
    begin
        exit('proc=' + Rec."Item No." + '/' + Format(Rec.Line) + '/' + Format(Rec."Show Line", 0, 9) + '/' + Rec.Kind);
    end;
}

// A ListPart: temporary, a SourceTableView filter() of a range on the second key field.
page 76196 "PG EPV Part KeyRange Temp"
{
    PageType = ListPart;
    SourceTable = "PG EPV Row";
    SourceTableTemporary = true;
    SourceTableView = where(Line = filter(1 .. 5));
    InsertAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(LineCtl; Rec.Line) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadRec)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG EPV Log";
                begin
                    Log.AddAction('act=' + Rec."Item No." + '/' + Format(Rec.Line) + '/' + Format(Rec."Show Line", 0, 9) + '/' + Rec.Kind);
                end;
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PG EPV Log";
    begin
        Log.AddCurr('agcr=' + Rec."Item No." + '/' + Format(Rec.Line) + '/' + Format(Rec."Show Line", 0, 9) + '/' + Rec.Kind);
    end;

    // What the host reads of the part's Rec through CurrPage.<part>.Page.
    procedure RecText(): Text
    begin
        exit('proc=' + Rec."Item No." + '/' + Format(Rec.Line) + '/' + Format(Rec."Show Line", 0, 9) + '/' + Rec.Kind);
    end;
}

// A ListPart: stored, a SourceTableView outside the key, InsertAllowed left at its default.
page 76180 "PG EPV Part View Insert"
{
    PageType = ListPart;
    SourceTable = "PG EPV Row";
    SourceTableView = where("Show Line" = const(true));
    DeleteAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(LineCtl; Rec.Line) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadRec)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG EPV Log";
                begin
                    Log.AddAction('act=' + Rec."Item No." + '/' + Format(Rec.Line) + '/' + Format(Rec."Show Line", 0, 9) + '/' + Rec.Kind);
                end;
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PG EPV Log";
    begin
        Log.AddCurr('agcr=' + Rec."Item No." + '/' + Format(Rec.Line) + '/' + Format(Rec."Show Line", 0, 9) + '/' + Rec.Kind);
    end;

    // What the host reads of the part's Rec through CurrPage.<part>.Page.
    procedure RecText(): Text
    begin
        exit('proc=' + Rec."Item No." + '/' + Format(Rec.Line) + '/' + Format(Rec."Show Line", 0, 9) + '/' + Rec.Kind);
    end;
}

// A Card host: a SourceTableView outside the key, linked by the key field and by a const on a field outside the key (the repro's Lines).
page 76182 "PG EPV Card ViewNonKey"
{
    PageType = Card;
    SourceTable = "PG EPV Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
            part(Box; "PG EPV Part View Temp")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), "Show Line" = const(true);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadBox)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG EPV Log";
                begin
                    Log.AddProc(CurrPage.Box.Page.RecText());
                end;
            }
        }
    }
}

// A Card host: a SourceTableView outside the key, linked by the key field (the repro's ViewLines).
page 76183 "PG EPV Card View"
{
    PageType = Card;
    SourceTable = "PG EPV Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
            part(Box; "PG EPV Part View Temp")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadBox)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG EPV Log";
                begin
                    Log.AddProc(CurrPage.Box.Page.RecText());
                end;
            }
        }
    }
}

// A Card host: no SourceTableView, linked by the key field and by a const outside the key (the repro's KeyLines).
page 76184 "PG EPV Card NonKey"
{
    PageType = Card;
    SourceTable = "PG EPV Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
            part(Box; "PG EPV Part Temp")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), "Show Line" = const(true);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadBox)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG EPV Log";
                begin
                    Log.AddProc(CurrPage.Box.Page.RecText());
                end;
            }
        }
    }
}

// A Card host: no SourceTableView, linked by the key field only (the repro's PlainLines, the measured shape).
page 76185 "PG EPV Card Key"
{
    PageType = Card;
    SourceTable = "PG EPV Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
            part(Box; "PG EPV Part Temp")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadBox)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG EPV Log";
                begin
                    Log.AddProc(CurrPage.Box.Page.RecText());
                end;
            }
        }
    }
}

// A Card host: the ViewNonKey part over a stored table.
page 76186 "PG EPV Card ViewNonKey St"
{
    PageType = Card;
    SourceTable = "PG EPV Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
            part(Box; "PG EPV Part View")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), "Show Line" = const(true);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadBox)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG EPV Log";
                begin
                    Log.AddProc(CurrPage.Box.Page.RecText());
                end;
            }
        }
    }
}

// A Card host: the NonKey part over a stored table.
page 76187 "PG EPV Card NonKey St"
{
    PageType = Card;
    SourceTable = "PG EPV Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
            part(Box; "PG EPV Part")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), "Show Line" = const(true);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadBox)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG EPV Log";
                begin
                    Log.AddProc(CurrPage.Box.Page.RecText());
                end;
            }
        }
    }
}

// A Card host: linked by the key field and by a field() on a field outside the key.
page 76188 "PG EPV Card NonKeyField"
{
    PageType = Card;
    SourceTable = "PG EPV Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
            part(Box; "PG EPV Part Temp")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), Kind = field("No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadBox)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG EPV Log";
                begin
                    Log.AddProc(CurrPage.Box.Page.RecText());
                end;
            }
        }
    }
}

// A Card host: a SourceTableView const on the second key field, linked by the first.
page 76189 "PG EPV Card KeyView"
{
    PageType = Card;
    SourceTable = "PG EPV Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
            part(Box; "PG EPV Part KeyView Temp")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadBox)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG EPV Log";
                begin
                    Log.AddProc(CurrPage.Box.Page.RecText());
                end;
            }
        }
    }
}

// A Card host: a SourceTableView that only sorts, linked by the key field.
page 76190 "PG EPV Card Sorted"
{
    PageType = Card;
    SourceTable = "PG EPV Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
            part(Box; "PG EPV Part Sorted Temp")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadBox)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG EPV Log";
                begin
                    Log.AddProc(CurrPage.Box.Page.RecText());
                end;
            }
        }
    }
}

// A Card host: linked by a field() on a field outside the key, the only link.
page 76191 "PG EPV Card Entry"
{
    PageType = Card;
    SourceTable = "PG EPV Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
            part(Box; "PG EPV Part Entry Temp")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadBox)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG EPV Log";
                begin
                    Log.AddProc(CurrPage.Box.Page.RecText());
                end;
            }
        }
    }
}

// A Card host: the ViewNonKey part over a stored table with InsertAllowed at its default.
page 76192 "PG EPV Card ViewInsert"
{
    PageType = Card;
    SourceTable = "PG EPV Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
            part(Box; "PG EPV Part View Insert")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), "Show Line" = const(true);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadBox)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG EPV Log";
                begin
                    Log.AddProc(CurrPage.Box.Page.RecText());
                end;
            }
        }
    }
}

// A Card host: a SourceTableView filter() of one value on the second key field, linked by the first.
page 76197 "PG EPV Card KeyFilter"
{
    PageType = Card;
    SourceTable = "PG EPV Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
            part(Box; "PG EPV Part KeyFilter Temp")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadBox)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG EPV Log";
                begin
                    Log.AddProc(CurrPage.Box.Page.RecText());
                end;
            }
        }
    }
}

// A Card host: a SourceTableView filter() of a range on the second key field, linked by the first.
page 76198 "PG EPV Card KeyRange"
{
    PageType = Card;
    SourceTable = "PG EPV Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
            part(Box; "PG EPV Part KeyRange Temp")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadBox)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG EPV Log";
                begin
                    Log.AddProc(CurrPage.Box.Page.RecText());
                end;
            }
        }
    }
}

// A Document host: the ViewNonKey part on a Document host.
page 76193 "PG EPV Document"
{
    PageType = Document;
    SourceTable = "PG EPV Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
            part(Box; "PG EPV Part View Temp")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), "Show Line" = const(true);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadBox)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG EPV Log";
                begin
                    Log.AddProc(CurrPage.Box.Page.RecText());
                end;
            }
        }
    }
}

// A Card host: the ViewNonKey part as a FactBox.
page 76199 "PG EPV Card Box ViewNonKey"
{
    PageType = Card;
    SourceTable = "PG EPV Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Box; "PG EPV Part View Temp")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), "Show Line" = const(true);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadBox)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG EPV Log";
                begin
                    Log.AddProc(CurrPage.Box.Page.RecText());
                end;
            }
        }
    }
}

// A Card host: the KeyView part as a FactBox.
page 76209 "PG EPV Card Box KeyView"
{
    PageType = Card;
    SourceTable = "PG EPV Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Box; "PG EPV Part KeyView Temp")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadBox)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG EPV Log";
                begin
                    Log.AddProc(CurrPage.Box.Page.RecText());
                end;
            }
        }
    }
}

// A Card host: the NonKeyField link on a FactBox.
page 76210 "PG EPV Card Box NonKeyField"
{
    PageType = Card;
    SourceTable = "PG EPV Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Box; "PG EPV Part Temp")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), Kind = field("No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadBox)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG EPV Log";
                begin
                    Log.AddProc(CurrPage.Box.Page.RecText());
                end;
            }
        }
    }
}

// A Card host: a SourceTableView const on the second key field, linked by the first and by a const of the same value on the second.
page 76211 "PG EPV Card KeyViewLinkSame"
{
    PageType = Card;
    SourceTable = "PG EPV Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
            part(Box; "PG EPV Part KeyView Temp")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), Line = const(7);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadBox)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG EPV Log";
                begin
                    Log.AddProc(CurrPage.Box.Page.RecText());
                end;
            }
        }
    }
}

// A Card host: a SourceTableView const on the second key field, linked by the first and by a const of another value on the second.
page 76212 "PG EPV Card KeyViewLinkOther"
{
    PageType = Card;
    SourceTable = "PG EPV Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
            part(Box; "PG EPV Part KeyView Temp")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."), Line = const(3);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadBox)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG EPV Log";
                begin
                    Log.AddProc(CurrPage.Box.Page.RecText());
                end;
            }
        }
    }
}

codeunit 76181 "PG EPV Log"
{
    SingleInstance = true;

    var
        ActionLines: Text;
        CurrLines: Text;
        ProcLines: Text;

    procedure Reset()
    begin
        ActionLines := '';
        CurrLines := '';
        ProcLines := '';
    end;

    procedure AddAction(Line: Text)
    begin
        if ActionLines <> '' then
            ActionLines += ' | ';
        ActionLines += Line;
    end;

    procedure AddCurr(Line: Text)
    begin
        if CurrLines <> '' then
            CurrLines += ' | ';
        CurrLines += Line;
    end;

    procedure AddProc(Line: Text)
    begin
        if ProcLines <> '' then
            ProcLines += ' | ';
        ProcLines += Line;
    end;

    procedure ActionLog(): Text
    begin
        exit(ActionLines);
    end;

    procedure CurrLog(): Text
    begin
        exit(CurrLines);
    end;

    procedure ProcLog(): Text
    begin
        exit(ProcLines);
    end;
}

codeunit 76194 "PG EPV Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "PG EPV Log";

    // Heads A and B; no row in any part's table.
    local procedure Initialize()
    var
        Head: Record "PG EPV Head";
        Row: Record "PG EPV Row";
        Entry: Record "PG EPV Entry";
    begin
        Head.DeleteAll();
        Row.DeleteAll();
        Entry.DeleteAll();
        Head."No." := 'A';
        Head.Insert();
        Head."No." := 'B';
        Head.Insert();
        Log.Reset();
    end;

    [Test]
    procedure EmptyPart_ViewNonKey_OpenView_PartActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card ViewNonKey";
    begin
        Initialize();
        Card.OpenView();
        Card.Box.ReadRec.Invoke();
        Card.Close();
        Observer.Observe('action', Log.ActionLog());
        Observer.Expect('action', 'act=A/0/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ViewNonKey_OpenEdit_PartActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card ViewNonKey";
    begin
        Initialize();
        Card.OpenEdit();
        Card.Box.ReadRec.Invoke();
        Card.Close();
        Observer.Observe('action', Log.ActionLog());
        Observer.Expect('action', 'act=A/0/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ViewNonKey_OpenView_HostActionReadsPartRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card ViewNonKey";
    begin
        Initialize();
        Card.OpenView();
        Card.ReadBox.Invoke();
        Card.Close();
        Observer.Observe('proc', Log.ProcLog());
        Observer.Expect('proc', 'proc=A/0/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_View_OpenView_PartActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card View";
    begin
        Initialize();
        Card.OpenView();
        Card.Box.ReadRec.Invoke();
        Card.Close();
        Observer.Observe('action', Log.ActionLog());
        Observer.Expect('action', 'act=A/0/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_View_OpenEdit_PartActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card View";
    begin
        Initialize();
        Card.OpenEdit();
        Card.Box.ReadRec.Invoke();
        Card.Close();
        Observer.Observe('action', Log.ActionLog());
        Observer.Expect('action', 'act=A/0/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_View_OpenView_HostActionReadsPartRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card View";
    begin
        Initialize();
        Card.OpenView();
        Card.ReadBox.Invoke();
        Card.Close();
        Observer.Observe('proc', Log.ProcLog());
        Observer.Expect('proc', 'proc=A/0/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_NonKey_OpenView_PartActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card NonKey";
    begin
        Initialize();
        Card.OpenView();
        Card.Box.ReadRec.Invoke();
        Card.Close();
        Observer.Observe('action', Log.ActionLog());
        Observer.Expect('action', 'act=A/0/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_NonKey_OpenEdit_PartActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card NonKey";
    begin
        Initialize();
        Card.OpenEdit();
        Card.Box.ReadRec.Invoke();
        Card.Close();
        Observer.Observe('action', Log.ActionLog());
        Observer.Expect('action', 'act=A/0/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_NonKey_OpenView_HostActionReadsPartRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card NonKey";
    begin
        Initialize();
        Card.OpenView();
        Card.ReadBox.Invoke();
        Card.Close();
        Observer.Observe('proc', Log.ProcLog());
        Observer.Expect('proc', 'proc=A/0/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_Key_OpenView_PartActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card Key";
    begin
        Initialize();
        Card.OpenView();
        Card.Box.ReadRec.Invoke();
        Card.Close();
        Observer.Observe('action', Log.ActionLog());
        Observer.Expect('action', 'act=A/0/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_Key_OpenEdit_PartActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card Key";
    begin
        Initialize();
        Card.OpenEdit();
        Card.Box.ReadRec.Invoke();
        Card.Close();
        Observer.Observe('action', Log.ActionLog());
        Observer.Expect('action', 'act=A/0/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_Key_OpenView_HostActionReadsPartRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card Key";
    begin
        Initialize();
        Card.OpenView();
        Card.ReadBox.Invoke();
        Card.Close();
        Observer.Observe('proc', Log.ProcLog());
        Observer.Expect('proc', 'proc=A/0/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ViewNonKeyStored_OpenView_PartActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card ViewNonKey St";
    begin
        Initialize();
        Card.OpenView();
        Card.Box.ReadRec.Invoke();
        Card.Close();
        Observer.Observe('action', Log.ActionLog());
        Observer.Expect('action', 'act=A/0/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ViewNonKeyStored_OpenEdit_PartActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card ViewNonKey St";
    begin
        Initialize();
        Card.OpenEdit();
        Card.Box.ReadRec.Invoke();
        Card.Close();
        Observer.Observe('action', Log.ActionLog());
        Observer.Expect('action', 'act=A/0/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ViewNonKeyStored_OpenView_HostActionReadsPartRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card ViewNonKey St";
    begin
        Initialize();
        Card.OpenView();
        Card.ReadBox.Invoke();
        Card.Close();
        Observer.Observe('proc', Log.ProcLog());
        Observer.Expect('proc', 'proc=A/0/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_NonKeyStored_OpenView_PartActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card NonKey St";
    begin
        Initialize();
        Card.OpenView();
        Card.Box.ReadRec.Invoke();
        Card.Close();
        Observer.Observe('action', Log.ActionLog());
        Observer.Expect('action', 'act=A/0/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_NonKeyStored_OpenEdit_PartActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card NonKey St";
    begin
        Initialize();
        Card.OpenEdit();
        Card.Box.ReadRec.Invoke();
        Card.Close();
        Observer.Observe('action', Log.ActionLog());
        Observer.Expect('action', 'act=A/0/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_NonKeyStored_OpenView_HostActionReadsPartRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card NonKey St";
    begin
        Initialize();
        Card.OpenView();
        Card.ReadBox.Invoke();
        Card.Close();
        Observer.Observe('proc', Log.ProcLog());
        Observer.Expect('proc', 'proc=A/0/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_NonKeyField_OpenView_PartActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card NonKeyField";
    begin
        Initialize();
        Card.OpenView();
        Card.Box.ReadRec.Invoke();
        Card.Close();
        Observer.Observe('action', Log.ActionLog());
        Observer.Expect('action', 'act=A/0/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_NonKeyField_OpenEdit_PartActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card NonKeyField";
    begin
        Initialize();
        Card.OpenEdit();
        Card.Box.ReadRec.Invoke();
        Card.Close();
        Observer.Observe('action', Log.ActionLog());
        Observer.Expect('action', 'act=A/0/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_NonKeyField_OpenView_HostActionReadsPartRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card NonKeyField";
    begin
        Initialize();
        Card.OpenView();
        Card.ReadBox.Invoke();
        Card.Close();
        Observer.Observe('proc', Log.ProcLog());
        Observer.Expect('proc', 'proc=A/0/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_KeyView_OpenView_PartActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card KeyView";
    begin
        Initialize();
        Card.OpenView();
        Card.Box.ReadRec.Invoke();
        Card.Close();
        Observer.Observe('action', Log.ActionLog());
        Observer.Expect('action', 'act=A/7/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_KeyView_OpenEdit_PartActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card KeyView";
    begin
        Initialize();
        Card.OpenEdit();
        Card.Box.ReadRec.Invoke();
        Card.Close();
        Observer.Observe('action', Log.ActionLog());
        Observer.Expect('action', 'act=A/7/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_KeyView_OpenView_HostActionReadsPartRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card KeyView";
    begin
        Initialize();
        Card.OpenView();
        Card.ReadBox.Invoke();
        Card.Close();
        Observer.Observe('proc', Log.ProcLog());
        Observer.Expect('proc', 'proc=A/7/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_Sorted_OpenView_PartActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card Sorted";
    begin
        Initialize();
        Card.OpenView();
        Card.Box.ReadRec.Invoke();
        Card.Close();
        Observer.Observe('action', Log.ActionLog());
        Observer.Expect('action', 'act=A/0/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_Sorted_OpenEdit_PartActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card Sorted";
    begin
        Initialize();
        Card.OpenEdit();
        Card.Box.ReadRec.Invoke();
        Card.Close();
        Observer.Observe('action', Log.ActionLog());
        Observer.Expect('action', 'act=A/0/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_Sorted_OpenView_HostActionReadsPartRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card Sorted";
    begin
        Initialize();
        Card.OpenView();
        Card.ReadBox.Invoke();
        Card.Close();
        Observer.Observe('proc', Log.ProcLog());
        Observer.Expect('proc', 'proc=A/0/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_Entry_OpenView_PartActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card Entry";
    begin
        Initialize();
        Card.OpenView();
        Card.Box.ReadRec.Invoke();
        Card.Close();
        Observer.Observe('action', Log.ActionLog());
        Observer.Expect('action', 'act=0//');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_Entry_OpenEdit_PartActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card Entry";
    begin
        Initialize();
        Card.OpenEdit();
        Card.Box.ReadRec.Invoke();
        Card.Close();
        Observer.Observe('action', Log.ActionLog());
        Observer.Expect('action', 'act=0//');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_Entry_OpenView_HostActionReadsPartRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card Entry";
    begin
        Initialize();
        Card.OpenView();
        Card.ReadBox.Invoke();
        Card.Close();
        Observer.Observe('proc', Log.ProcLog());
        Observer.Expect('proc', 'proc=0//');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ViewInsert_OpenView_PartActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card ViewInsert";
    begin
        Initialize();
        Card.OpenView();
        Card.Box.ReadRec.Invoke();
        Card.Close();
        Observer.Observe('action', Log.ActionLog());
        Observer.Expect('action', 'act=A/0/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ViewInsert_OpenEdit_PartActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card ViewInsert";
    begin
        Initialize();
        Card.OpenEdit();
        Card.Box.ReadRec.Invoke();
        Card.Close();
        Observer.Observe('action', Log.ActionLog());
        Observer.Expect('action', 'act=A/0/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ViewInsert_OpenView_HostActionReadsPartRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card ViewInsert";
    begin
        Initialize();
        Card.OpenView();
        Card.ReadBox.Invoke();
        Card.Close();
        Observer.Observe('proc', Log.ProcLog());
        Observer.Expect('proc', 'proc=A/0/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_KeyFilter_OpenView_PartActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card KeyFilter";
    begin
        Initialize();
        Card.OpenView();
        Card.Box.ReadRec.Invoke();
        Card.Close();
        Observer.Observe('action', Log.ActionLog());
        Observer.Expect('action', 'act=A/7/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_KeyFilter_OpenEdit_PartActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card KeyFilter";
    begin
        Initialize();
        Card.OpenEdit();
        Card.Box.ReadRec.Invoke();
        Card.Close();
        Observer.Observe('action', Log.ActionLog());
        Observer.Expect('action', 'act=A/7/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_KeyFilter_OpenView_HostActionReadsPartRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card KeyFilter";
    begin
        Initialize();
        Card.OpenView();
        Card.ReadBox.Invoke();
        Card.Close();
        Observer.Observe('proc', Log.ProcLog());
        Observer.Expect('proc', 'proc=A/7/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_KeyRange_OpenView_PartActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card KeyRange";
    begin
        Initialize();
        Card.OpenView();
        Card.Box.ReadRec.Invoke();
        Card.Close();
        Observer.Observe('action', Log.ActionLog());
        Observer.Expect('action', 'act=A/0/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_KeyRange_OpenEdit_PartActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card KeyRange";
    begin
        Initialize();
        Card.OpenEdit();
        Card.Box.ReadRec.Invoke();
        Card.Close();
        Observer.Observe('action', Log.ActionLog());
        Observer.Expect('action', 'act=A/0/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_KeyRange_OpenView_HostActionReadsPartRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card KeyRange";
    begin
        Initialize();
        Card.OpenView();
        Card.ReadBox.Invoke();
        Card.Close();
        Observer.Observe('proc', Log.ProcLog());
        Observer.Expect('proc', 'proc=A/0/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ViewNonKey_RunTrapSetRecord_HostActionReadsPartRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card ViewNonKey";
        Head: Record "PG EPV Head";
        CardPage: Page "PG EPV Card ViewNonKey";
    begin
        Initialize();
        Head.Get('B');
        Head.SetRecFilter();
        CardPage.SetTableView(Head);
        CardPage.SetRecord(Head);
        Card.Trap();
        CardPage.Run();
        Card.ReadBox.Invoke();
        Card.Close();
        Observer.Observe('proc', Log.ProcLog());
        Observer.Expect('proc', 'proc=B/0/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ViewNonKey_RunTrapSetRecord_PartActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card ViewNonKey";
        Head: Record "PG EPV Head";
        CardPage: Page "PG EPV Card ViewNonKey";
    begin
        Initialize();
        Head.Get('B');
        Head.SetRecFilter();
        CardPage.SetTableView(Head);
        CardPage.SetRecord(Head);
        Card.Trap();
        CardPage.Run();
        Card.Box.ReadRec.Invoke();
        Card.Close();
        Observer.Observe('action', Log.ActionLog());
        Observer.Expect('action', 'act=B/0/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ViewNonKey_OpenEdit_HostActionReadsPartRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card ViewNonKey";
    begin
        Initialize();
        Card.OpenEdit();
        Card.ReadBox.Invoke();
        Card.Close();
        Observer.Observe('proc', Log.ProcLog());
        Observer.Expect('proc', 'proc=A/0/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ViewNonKey_OpenViewGoToRecord_PartActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card ViewNonKey";
        Head: Record "PG EPV Head";
    begin
        Initialize();
        Card.OpenView();
        Head.Get('B');
        Card.GoToRecord(Head);
        Card.Box.ReadRec.Invoke();
        Card.Close();
        Observer.Observe('action', Log.ActionLog());
        Observer.Expect('action', 'act=B/0/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ViewNonKey_OpenNew_PartActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card ViewNonKey";
    begin
        Initialize();
        Card.OpenNew();
        Card.Box.ReadRec.Invoke();
        Card.Close();
        Observer.Observe('action', Log.ActionLog());
        Observer.Expect('action', 'act=/0/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ViewNonKey_PartActionTwice()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card ViewNonKey";
    begin
        Initialize();
        Card.OpenView();
        Card.Box.ReadRec.Invoke();
        Card.Box.ReadRec.Invoke();
        Card.Close();
        Observer.Observe('action', Log.ActionLog());
        Observer.Expect('action', 'act=A/0/false/ | act=A/0/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ViewNonKey_OpenView_OnAfterGetCurrRecordReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card ViewNonKey";
    begin
        Initialize();
        Card.OpenView();
        Card.Close();
        Observer.Observe('agcr', Log.CurrLog());
        Observer.Expect('agcr', 'agcr=A/0/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_NonKeyField_OpenView_OnAfterGetCurrRecordReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card NonKeyField";
    begin
        Initialize();
        Card.OpenView();
        Card.Close();
        Observer.Observe('agcr', Log.CurrLog());
        Observer.Expect('agcr', 'agcr=A/0/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_Entry_OpenView_OnAfterGetCurrRecordReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card Entry";
    begin
        Initialize();
        Card.OpenView();
        Card.Close();
        Observer.Observe('agcr', Log.CurrLog());
        Observer.Expect('agcr', 'agcr=0//');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_KeyView_OpenView_OnAfterGetCurrRecordReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card KeyView";
    begin
        Initialize();
        Card.OpenView();
        Card.Close();
        Observer.Observe('agcr', Log.CurrLog());
        Observer.Expect('agcr', 'agcr=A/7/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ViewNonKey_OpenEdit_OnAfterGetCurrRecordReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card ViewNonKey";
    begin
        Initialize();
        Card.OpenEdit();
        Card.Close();
        Observer.Observe('agcr', Log.CurrLog());
        Observer.Expect('agcr', 'agcr=A/0/false/ | agcr=A/0/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ViewNonKeyStored_RowOutsideView_PartActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card ViewNonKey St";
        Row: Record "PG EPV Row";
    begin
        Initialize();
        Row."Item No." := 'A';
        Row.Line := 1;
        Row."Show Line" := false;
        Row.Kind := 'K';
        Row.Insert();
        Card.OpenView();
        Card.Box.ReadRec.Invoke();
        Card.Close();
        Observer.Observe('action', Log.ActionLog());
        Observer.Expect('action', 'act=A/0/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_DocViewNonKey_OpenView_PartActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Doc: TestPage "PG EPV Document";
    begin
        Initialize();
        Doc.OpenView();
        Doc.Box.ReadRec.Invoke();
        Doc.Close();
        Observer.Observe('action', Log.ActionLog());
        Observer.Expect('action', 'act=A/0/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_DocViewNonKey_OpenEdit_PartActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Doc: TestPage "PG EPV Document";
    begin
        Initialize();
        Doc.OpenEdit();
        Doc.Box.ReadRec.Invoke();
        Doc.Close();
        Observer.Observe('action', Log.ActionLog());
        Observer.Expect('action', 'act=A/0/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_BoxViewNonKey_OpenView_PartActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card Box ViewNonKey";
    begin
        Initialize();
        Card.OpenView();
        Card.Box.ReadRec.Invoke();
        Card.Close();
        Observer.Observe('action', Log.ActionLog());
        Observer.Expect('action', 'act=A/0/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_BoxViewNonKey_OpenEdit_PartActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card Box ViewNonKey";
    begin
        Initialize();
        Card.OpenEdit();
        Card.Box.ReadRec.Invoke();
        Card.Close();
        Observer.Observe('action', Log.ActionLog());
        Observer.Expect('action', 'act=A/0/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_BoxViewNonKey_OpenView_HostActionReadsPartRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card Box ViewNonKey";
    begin
        Initialize();
        Card.OpenView();
        Card.ReadBox.Invoke();
        Card.Close();
        Observer.Observe('proc', Log.ProcLog());
        Observer.Expect('proc', 'proc=A/0/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_BoxKeyView_OpenView_PartActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card Box KeyView";
    begin
        Initialize();
        Card.OpenView();
        Card.Box.ReadRec.Invoke();
        Card.Close();
        Observer.Observe('action', Log.ActionLog());
        Observer.Expect('action', 'act=A/7/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_BoxKeyView_OpenEdit_PartActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card Box KeyView";
    begin
        Initialize();
        Card.OpenEdit();
        Card.Box.ReadRec.Invoke();
        Card.Close();
        Observer.Observe('action', Log.ActionLog());
        Observer.Expect('action', 'act=A/7/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_BoxKeyView_OpenView_HostActionReadsPartRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card Box KeyView";
    begin
        Initialize();
        Card.OpenView();
        Card.ReadBox.Invoke();
        Card.Close();
        Observer.Observe('proc', Log.ProcLog());
        Observer.Expect('proc', 'proc=A/7/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_BoxNonKeyField_OpenView_PartActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card Box NonKeyField";
    begin
        Initialize();
        Card.OpenView();
        Card.Box.ReadRec.Invoke();
        Card.Close();
        Observer.Observe('action', Log.ActionLog());
        Observer.Expect('action', 'act=A/0/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_BoxNonKeyField_OpenEdit_PartActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card Box NonKeyField";
    begin
        Initialize();
        Card.OpenEdit();
        Card.Box.ReadRec.Invoke();
        Card.Close();
        Observer.Observe('action', Log.ActionLog());
        Observer.Expect('action', 'act=A/0/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_BoxNonKeyField_OpenView_HostActionReadsPartRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card Box NonKeyField";
    begin
        Initialize();
        Card.OpenView();
        Card.ReadBox.Invoke();
        Card.Close();
        Observer.Observe('proc', Log.ProcLog());
        Observer.Expect('proc', 'proc=A/0/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_KeyViewLinkSame_OpenView_PartActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card KeyViewLinkSame";
    begin
        Initialize();
        Card.OpenView();
        Card.Box.ReadRec.Invoke();
        Card.Close();
        Observer.Observe('action', Log.ActionLog());
        Observer.Expect('action', 'act=A/7/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_KeyViewLinkSame_OpenEdit_PartActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card KeyViewLinkSame";
    begin
        Initialize();
        Card.OpenEdit();
        Card.Box.ReadRec.Invoke();
        Card.Close();
        Observer.Observe('action', Log.ActionLog());
        Observer.Expect('action', 'act=A/7/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_KeyViewLinkSame_OpenView_HostActionReadsPartRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card KeyViewLinkSame";
    begin
        Initialize();
        Card.OpenView();
        Card.ReadBox.Invoke();
        Card.Close();
        Observer.Observe('proc', Log.ProcLog());
        Observer.Expect('proc', 'proc=A/7/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_KeyViewLinkOther_OpenView_PartActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card KeyViewLinkOther";
    begin
        Initialize();
        Card.OpenView();
        Card.Box.ReadRec.Invoke();
        Card.Close();
        Observer.Observe('action', Log.ActionLog());
        Observer.Expect('action', 'act=A/0/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_KeyViewLinkOther_OpenEdit_PartActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card KeyViewLinkOther";
    begin
        Initialize();
        Card.OpenEdit();
        Card.Box.ReadRec.Invoke();
        Card.Close();
        Observer.Observe('action', Log.ActionLog());
        Observer.Expect('action', 'act=A/0/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_KeyViewLinkOther_OpenView_HostActionReadsPartRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card KeyViewLinkOther";
    begin
        Initialize();
        Card.OpenView();
        Card.ReadBox.Invoke();
        Card.Close();
        Observer.Observe('proc', Log.ProcLog());
        Observer.Expect('proc', 'proc=A/0/false/');
        Observer.Verify();
    end;


    [Test]
    procedure EmptyPart_ViewNonKey_RunTrapViewOfB_HostActionReadsPartRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card ViewNonKey";
        Head: Record "PG EPV Head";
        CardPage: Page "PG EPV Card ViewNonKey";
    begin
        Initialize();
        Head.Get('B');
        Head.SetRecFilter();
        CardPage.SetTableView(Head);
        Card.Trap();
        CardPage.Run();
        Card.ReadBox.Invoke();
        Card.Close();
        Observer.Observe('proc', Log.ProcLog());
        Observer.Expect('proc', 'proc=B/0/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ViewNonKey_RunTrapViewOfB_PartActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card ViewNonKey";
        Head: Record "PG EPV Head";
        CardPage: Page "PG EPV Card ViewNonKey";
    begin
        Initialize();
        Head.Get('B');
        Head.SetRecFilter();
        CardPage.SetTableView(Head);
        Card.Trap();
        CardPage.Run();
        Card.Box.ReadRec.Invoke();
        Card.Close();
        Observer.Observe('action', Log.ActionLog());
        Observer.Expect('action', 'act=B/0/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ViewNonKey_RunTrapViewAToBSetRecordB_HostActionReadsPartRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card ViewNonKey";
        Head: Record "PG EPV Head";
        CardPage: Page "PG EPV Card ViewNonKey";
    begin
        Initialize();
        Head.SetRange("No.", 'A', 'B');
        CardPage.SetTableView(Head);
        Head.Get('B');
        CardPage.SetRecord(Head);
        Card.Trap();
        CardPage.Run();
        Card.ReadBox.Invoke();
        Card.Close();
        Observer.Observe('proc', Log.ProcLog());
        Observer.Expect('proc', 'proc=B/0/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ViewNonKey_RunTrapViewAToBSetRecordB_PartActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card ViewNonKey";
        Head: Record "PG EPV Head";
        CardPage: Page "PG EPV Card ViewNonKey";
    begin
        Initialize();
        Head.SetRange("No.", 'A', 'B');
        CardPage.SetTableView(Head);
        Head.Get('B');
        CardPage.SetRecord(Head);
        Card.Trap();
        CardPage.Run();
        Card.Box.ReadRec.Invoke();
        Card.Close();
        Observer.Observe('action', Log.ActionLog());
        Observer.Expect('action', 'act=B/0/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ViewNonKey_RunTrapViewAToB_HostActionReadsPartRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card ViewNonKey";
        Head: Record "PG EPV Head";
        CardPage: Page "PG EPV Card ViewNonKey";
    begin
        Initialize();
        Head.SetRange("No.", 'A', 'B');
        CardPage.SetTableView(Head);
        Card.Trap();
        CardPage.Run();
        Card.ReadBox.Invoke();
        Card.Close();
        Observer.Observe('proc', Log.ProcLog());
        Observer.Expect('proc', 'proc=A/0/false/');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ViewNonKey_RunTrapViewAToB_PartActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "PG EPV Card ViewNonKey";
        Head: Record "PG EPV Head";
        CardPage: Page "PG EPV Card ViewNonKey";
    begin
        Initialize();
        Head.SetRange("No.", 'A', 'B');
        CardPage.SetTableView(Head);
        Card.Trap();
        CardPage.Run();
        Card.Box.ReadRec.Invoke();
        Card.Close();
        Observer.Observe('action', Log.ActionLog());
        Observer.Expect('action', 'act=A/0/false/');
        Observer.Verify();
    end;

}
