// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-sourcetabletemporary-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects 94480 - 94495
// local object: the page's triggers and properties are what the tests check
// BC versions: 27.5, 28.5, 29.0
// Probe: observed on the corpus CI matrix; every literal asserted is what the BC service tier produced.
// Facts: a Worksheet over a temporary table (Insert/Modify/DeleteAllowed false). A header field's OnValidate or an action runs Reset,
//   DeleteAll, inserts keys, optionally FindFirst/FindLast/Get and CurrPage.Update. Cells vary: a page that is empty at the open or
//   holds 1, 2, 3 or 20 rows (some or all gone afterwards, or all kept), 0 to 45 rows afterwards, OpenView/OpenEdit, and pages with
//   OnAfterGetRecord, OnAfterGetCurrRecord, both, neither, and both without OnOpenPage. Log: O = OnOpenPage, R<key> =
//   OnAfterGetRecord, C<key> = OnAfterGetCurrRecord, T / E = start / end of the trigger that refills.
// Result (BC 27.5, 28.5, 29.0 alike): in every cell the page shows the row Rec is on when the trigger ends and lists exactly
//   the new rows. Exception: a header field that keeps the keys or writes nothing keeps the client's row (PgwrGoneTests.al).
//   Otherwise, cells that differ only in the CurrPage.Update call (false, true, none) or in OpenView against OpenEdit record the same values; no Find records what FindLast does.
//   With both row triggers or only OnAfterGetCurrRecord the reads end in OnAfterGetCurrRecord of the shown row (except a header field that touches no row with no CurrPage.Update,
//   which reads nothing); with only
//   OnAfterGetRecord they end with the rows read. The order of the reads is in each test.
// Names: E_ = empty at the open, G_ = the page held rows. Fld / Act = the header field or the action refills. View / Edit = OpenView /
//   OpenEdit. Page: AGR = only OnAfterGetRecord, AGCR = only OnAfterGetCurrRecord, BOTH, NONE, BARE = both and no OnOpenPage.
//   N<n> = n rows after. H<h>_S<s> = h rows held, the client on row s; then All<n> = n new keys, ShownGone / OneOtherGone /
//   OthersGone = the shown row, one other row, or every other row is gone, Kept = no row changes, NoRefill = the trigger touches
//   nothing, Touched = it modifies each row. NoFind / First / Last / Get102 =
//   the Find the refill ends with. NoUpd / UpdF / UpdT = no CurrPage.Update, Update(false), Update(true).
// Not measured: OpenNew, a table with another key or a filter, a part or a modal page, a page with OnFindRecord or OnNextRecord,
//   more than 45 rows, a page that held rows and ends with none, a second refill.

table 94480 "PGWR Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Key"; Integer) { }
    }

    keys
    {
        key(PK; "Key") { Clustered = true; }
    }
}

// singleinstance-shared-on-purpose: every test starts with Setup, which resets all of its state.
codeunit 94486 "PGWR Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        NewKeys: List of [Integer];
        OpenCount: Integer;
        FindMode: Integer;
        UpdateMode: Integer;
        NoRefill: Boolean;
        Touch: Boolean;

    // Find: 0 no Find, 1 FindFirst, 2 FindLast, 3 Get(102). Update: 0 no call, 1 CurrPage.Update(false), 2 CurrPage.Update(true).
    procedure Setup(RowsAtOpen: Integer; NewFind: Integer; NewUpdate: Integer)
    begin
        Entries := '';
        Clear(NewKeys);
        OpenCount := RowsAtOpen;
        FindMode := NewFind;
        UpdateMode := NewUpdate;
        NoRefill := false;
        Touch := false;
    end;

    procedure SetNoRefill()
    begin
        NoRefill := true;
    end;

    procedure Skips(): Boolean
    begin
        exit(NoRefill);
    end;

    procedure SetTouch()
    begin
        Touch := true;
    end;

    procedure Touches(): Boolean
    begin
        exit(Touch);
    end;

    procedure AddKey(NewKey: Integer)
    begin
        NewKeys.Add(NewKey);
    end;

    procedure Keys(): List of [Integer]
    begin
        exit(NewKeys);
    end;

    procedure RowsAtOpen(): Integer
    begin
        exit(OpenCount);
    end;

    procedure Find(): Integer
    begin
        exit(FindMode);
    end;

    procedure Update(): Integer
    begin
        exit(UpdateMode);
    end;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;
}

page 94481 "PGWR Row Trigger"
{
    PageType = Worksheet;
    SourceTable = "PGWR Row";
    SourceTableTemporary = true;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Zone; Zone)
            {
                Caption = 'Zone';

                trigger OnValidate()
                begin
                    Refill();
                end;
            }
            repeater(Lines)
            {
                Editable = false;
                field(RowKey; Rec."Key") { Caption = 'Key'; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fill)
            {
                Caption = 'Fill';

                trigger OnAction()
                begin
                    Refill();
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        I: Integer;
    begin
        Log.Add('O');
        for I := 1 to Log.RowsAtOpen() do begin
            Rec."Key" := I * 10;
            Rec.Insert();
        end;
        if Rec.FindFirst() then;
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec."Key"));
    end;

    var
        Log: Codeunit "PGWR Log";
        Zone: Code[10];

    local procedure Refill()
    var
        NewKey: Integer;
    begin
        Log.Add('T');
        if Log.Skips() then begin
            Log.Add('E');
            exit;
        end;
        Rec.Reset();
        if Log.Touches() then begin
            if Rec.FindSet() then
                repeat
                    Rec.Modify();
                until Rec.Next() = 0;
        end else begin
            Rec.DeleteAll();
            foreach NewKey in Log.Keys() do begin
                Rec."Key" := NewKey;
                Rec.Insert();
            end;
        end;
        case Log.Find() of
            1:
                if Rec.FindFirst() then;
            2:
                if Rec.FindLast() then;
            3:
                if Rec.Get(102) then;
        end;
        case Log.Update() of
            1:
                CurrPage.Update(false);
            2:
                CurrPage.Update(true);
        end;
        Log.Add('E');
    end;
}

page 94482 "PGWR Curr Trigger"
{
    PageType = Worksheet;
    SourceTable = "PGWR Row";
    SourceTableTemporary = true;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Zone; Zone)
            {
                Caption = 'Zone';

                trigger OnValidate()
                begin
                    Refill();
                end;
            }
            repeater(Lines)
            {
                Editable = false;
                field(RowKey; Rec."Key") { Caption = 'Key'; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fill)
            {
                Caption = 'Fill';

                trigger OnAction()
                begin
                    Refill();
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        I: Integer;
    begin
        Log.Add('O');
        for I := 1 to Log.RowsAtOpen() do begin
            Rec."Key" := I * 10;
            Rec.Insert();
        end;
        if Rec.FindFirst() then;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec."Key"));
    end;

    var
        Log: Codeunit "PGWR Log";
        Zone: Code[10];

    local procedure Refill()
    var
        NewKey: Integer;
    begin
        Log.Add('T');
        Rec.Reset();
        Rec.DeleteAll();
        foreach NewKey in Log.Keys() do begin
            Rec."Key" := NewKey;
            Rec.Insert();
        end;
        case Log.Find() of
            1:
                if Rec.FindFirst() then;
            2:
                if Rec.FindLast() then;
            3:
                if Rec.Get(102) then;
        end;
        case Log.Update() of
            1:
                CurrPage.Update(false);
            2:
                CurrPage.Update(true);
        end;
        Log.Add('E');
    end;
}

page 94483 "PGWR Both Triggers"
{
    PageType = Worksheet;
    SourceTable = "PGWR Row";
    SourceTableTemporary = true;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Zone; Zone)
            {
                Caption = 'Zone';

                trigger OnValidate()
                begin
                    Refill();
                end;
            }
            repeater(Lines)
            {
                Editable = false;
                field(RowKey; Rec."Key") { Caption = 'Key'; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fill)
            {
                Caption = 'Fill';

                trigger OnAction()
                begin
                    Refill();
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        I: Integer;
    begin
        Log.Add('O');
        for I := 1 to Log.RowsAtOpen() do begin
            Rec."Key" := I * 10;
            Rec.Insert();
        end;
        if Rec.FindFirst() then;
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec."Key"));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec."Key"));
    end;

    var
        Log: Codeunit "PGWR Log";
        Zone: Code[10];

    local procedure Refill()
    var
        NewKey: Integer;
    begin
        Log.Add('T');
        if Log.Skips() then begin
            Log.Add('E');
            exit;
        end;
        Rec.Reset();
        if Log.Touches() then begin
            if Rec.FindSet() then
                repeat
                    Rec.Modify();
                until Rec.Next() = 0;
        end else begin
            Rec.DeleteAll();
            foreach NewKey in Log.Keys() do begin
                Rec."Key" := NewKey;
                Rec.Insert();
            end;
        end;
        case Log.Find() of
            1:
                if Rec.FindFirst() then;
            2:
                if Rec.FindLast() then;
            3:
                if Rec.Get(102) then;
        end;
        case Log.Update() of
            1:
                CurrPage.Update(false);
            2:
                CurrPage.Update(true);
        end;
        Log.Add('E');
    end;
}

page 94484 "PGWR No Triggers"
{
    PageType = Worksheet;
    SourceTable = "PGWR Row";
    SourceTableTemporary = true;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Zone; Zone)
            {
                Caption = 'Zone';

                trigger OnValidate()
                begin
                    Refill();
                end;
            }
            repeater(Lines)
            {
                Editable = false;
                field(RowKey; Rec."Key") { Caption = 'Key'; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fill)
            {
                Caption = 'Fill';

                trigger OnAction()
                begin
                    Refill();
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        I: Integer;
    begin
        Log.Add('O');
        for I := 1 to Log.RowsAtOpen() do begin
            Rec."Key" := I * 10;
            Rec.Insert();
        end;
        if Rec.FindFirst() then;
    end;

    var
        Log: Codeunit "PGWR Log";
        Zone: Code[10];

    local procedure Refill()
    var
        NewKey: Integer;
    begin
        Log.Add('T');
        Rec.Reset();
        Rec.DeleteAll();
        foreach NewKey in Log.Keys() do begin
            Rec."Key" := NewKey;
            Rec.Insert();
        end;
        case Log.Find() of
            1:
                if Rec.FindFirst() then;
            2:
                if Rec.FindLast() then;
            3:
                if Rec.Get(102) then;
        end;
        case Log.Update() of
            1:
                CurrPage.Update(false);
            2:
                CurrPage.Update(true);
        end;
        Log.Add('E');
    end;
}

page 94485 "PGWR No Open Trigger"
{
    PageType = Worksheet;
    SourceTable = "PGWR Row";
    SourceTableTemporary = true;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Zone; Zone)
            {
                Caption = 'Zone';

                trigger OnValidate()
                begin
                    Refill();
                end;
            }
            repeater(Lines)
            {
                Editable = false;
                field(RowKey; Rec."Key") { Caption = 'Key'; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fill)
            {
                Caption = 'Fill';

                trigger OnAction()
                begin
                    Refill();
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec."Key"));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec."Key"));
    end;

    var
        Log: Codeunit "PGWR Log";
        Zone: Code[10];

    local procedure Refill()
    var
        NewKey: Integer;
    begin
        Log.Add('T');
        Rec.Reset();
        Rec.DeleteAll();
        foreach NewKey in Log.Keys() do begin
            Rec."Key" := NewKey;
            Rec.Insert();
        end;
        case Log.Find() of
            1:
                if Rec.FindFirst() then;
            2:
                if Rec.FindLast() then;
            3:
                if Rec.Get(102) then;
        end;
        case Log.Update() of
            1:
                CurrPage.Update(false);
            2:
                CurrPage.Update(true);
        end;
        Log.Add('E');
    end;
}
