// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-sourcetabletemporary-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects 93870 - 93885
// local object: the page's triggers and properties are what the tests check
// BC versions: 27.5, 28.5, 29.0
// Observe round: no value is asserted yet.

table 93870 "PGWR Row"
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
codeunit 93876 "PGWR Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        NewKeys: List of [Integer];
        OpenCount: Integer;
        FindMode: Integer;
        UpdateMode: Integer;

    // Find: 0 no Find, 1 FindFirst, 2 FindLast, 3 Get(102). Update: 0 no call, 1 CurrPage.Update(false), 2 CurrPage.Update(true).
    procedure Setup(RowsAtOpen: Integer; NewFind: Integer; NewUpdate: Integer)
    begin
        Entries := '';
        Clear(NewKeys);
        OpenCount := RowsAtOpen;
        FindMode := NewFind;
        UpdateMode := NewUpdate;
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

page 93871 "PGWR Row Trigger"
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

page 93872 "PGWR Curr Trigger"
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

page 93873 "PGWR Both Triggers"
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

page 93874 "PGWR No Triggers"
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

page 93875 "PGWR No Open Trigger"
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
