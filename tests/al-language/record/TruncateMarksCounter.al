table 94770 "LT Trunc Gap Row"
{
    fields
    {
        field(1; "No."; Integer) { AutoIncrement = true; }
    }
    keys
    {
        key(PK; "No.") { }
    }
}

table 94771 "LT Trunc Gap Code Row"
{
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Seq; Integer) { AutoIncrement = true; }
    }
    keys
    {
        key(PK; "Code") { }
    }
}

table 94772 "LT Trunc Gap Glob Row"
{
    fields
    {
        field(1; "No."; Integer) { }
    }
    keys
    {
        key(PK; "No.") { }
    }

    trigger OnDelete()
    var
        Log: Codeunit "LT Trunc Gap Log";
    begin
        Log.Seen('trigger ');
    end;
}

codeunit 94783 "LT Trunc Gap Log"
{
    SingleInstance = true;

    var
        Events: Text;

    procedure Clear()
    begin
        Events := '';
    end;

    procedure Seen(What: Text)
    begin
        Events += What;
    end;

    procedure Get(): Text
    begin
        exit(Events);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure Setup(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    begin
        if TableId = Database::"LT Trunc Gap Glob Row" then
            OnDatabaseDelete := true;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseDelete', '', false, false)]
    local procedure Deleted(RecRef: RecordRef)
    begin
        if RecRef.Number = Database::"LT Trunc Gap Glob Row" then
            Events += 'event ';
    end;
}

codeunit 94784 "LT Trunc Gap Counter"
{
    Subtype = Test;

    [Test]
    procedure Gap_All()
    begin
        Check('left=next=1', Run('all', 'plain'));
    end;

    [Test]
    procedure Gap_Empty()
    begin
        Check('left=next=1', Run('empty', 'plain'));
    end;

    [Test]
    procedure Gap_Filter()
    begin
        Check('left=2 next=3', Run('filter', 'plain'));
    end;

    [Test]
    procedure Gap_FilterTrue()
    begin
        Check('left=2 next=3', Run('filter', 'true'));
    end;

    [Test]
    procedure Gap_FilterFalse()
    begin
        Check('left=2 next=4', Run('filter', 'false'));
    end;

    [Test]
    procedure Gap_FilterNothing()
    begin
        Check('left=1 2 next=3', Run('nothing', 'plain'));
    end;

    [Test]
    procedure Gap_MarkedNone()
    begin
        // MarkedOnly on a variable without any mark
        Check('left=1 2 next=4', Run('marked', 'plain'));
    end;

    [Test]
    procedure Gap_Used()
    begin
        Check('left=2 next=3', Run('filter', 'used'));
    end;

    [Test]
    procedure High_Removed()
    begin
        Check('left=1 2 3 next=4', Run('high', 'plain'));
    end;

    [Test]
    procedure Negative_Kept()
    begin
        Check('left=-5 next=1', Run('negative', 'plain'));
    end;

    [Test]
    procedure NonKey_LastRemoved()
    begin
        Check('left=A1 B2 next=3', RunCode('C'));
    end;

    [Test]
    procedure NonKey_FirstRemoved()
    begin
        Check('left=B2 C3 next=4', RunCode('A'));
    end;

    local procedure Run(Shape: Text; Form: Text): Text
    var
        Row: Record "LT Trunc Gap Row";
        Other: Record "LT Trunc Gap Row";
        Kept: Text;
        No: Integer;
    begin
        Row.Truncate(true);
        for No := 1 to 3 do begin
            Row."No." := 0;
            Row.Insert();
        end;
        case Shape of
            'all', 'filter', 'nothing', 'marked':
                begin
                    Row.Get(3);
                    Row.Delete();
                end;
            'empty':
                Row.DeleteAll();
            'high':
                begin
                    Row."No." := 100;
                    Row.Insert();
                end;
            'negative':
                begin
                    Row."No." := -5;
                    Row.Insert();
                end;
        end;
        Row.Reset();
        case Shape of
            'filter':
                Row.SetRange("No.", 1);
            'nothing':
                Row.SetRange("No.", 9);
            'marked':
                Row.MarkedOnly(true);
            'high':
                Row.SetRange("No.", 100);
            'negative':
                Row.SetFilter("No.", '>0');
        end;
        case Form of
            'plain':
                Row.Truncate();
            'true':
                Row.Truncate(true);
            'false':
                Row.Truncate(false);
            'used':
                if not Row.Truncate() then
                    Error('Truncate answered false');
        end;
        if Other.FindSet() then
            repeat
                Kept += Format(Other."No.") + ' ';
            until Other.Next() = 0;
        Other."No." := 0;
        Other.Insert();
        exit(StrSubstNo('left=%1next=%2', Kept, Other."No."));
    end;

    local procedure RunCode(Removed: Code[10]): Text
    var
        Row: Record "LT Trunc Gap Code Row";
        Kept: Text;
    begin
        Row.Truncate(true);
        AddCode('A');
        AddCode('B');
        AddCode('C');
        Row.SetRange("Code", Removed);
        Row.Truncate();
        Row.Reset();
        if Row.FindSet() then
            repeat
                Kept += Row."Code" + Format(Row.Seq) + ' ';
            until Row.Next() = 0;
        exit(StrSubstNo('left=%1next=%2', Kept, AddCode('Z')));
    end;

    local procedure AddCode(NewCode: Code[10]): Integer
    var
        Row: Record "LT Trunc Gap Code Row";
    begin
        Row."Code" := NewCode;
        Row.Insert();
        exit(Row.Seq);
    end;

    local procedure Check(Expected: Text; Actual: Text)
    begin
        if Expected <> Actual then
            Error('Expected <%1>, got <%2>', Expected, Actual);
    end;
}

codeunit 94775 "LT Trunc Gap Global"
{
    Subtype = Test;

    [Test]
    procedure Glob_FilterTrue()
    begin
        Check('result=- left=1 events=', Run('true', true));
    end;

    [Test]
    procedure Glob_FilterFalse()
    begin
        Check('result=- left=1 events=', Run('false', true));
    end;

    [Test]
    procedure Glob_FalseUsed()
    begin
        Check('result=Yes left=events=', Run('usedfalse', false));
    end;

    [Test]
    procedure Glob_TrueUsedFilter()
    begin
        Check('result=Yes left=1 events=', Run('usedtrue', true));
    end;

    local procedure Run(Form: Text; Filtered: Boolean): Text
    var
        Row: Record "LT Trunc Gap Glob Row";
        Log: Codeunit "LT Trunc Gap Log";
        Result: Text;
        Kept: Text;
        No: Integer;
    begin
        Row.DeleteAll();
        for No := 1 to 3 do begin
            Row."No." := No;
            Row.Insert();
        end;
        if Filtered then
            Row.SetRange("No.", 2, 3);
        Log.Clear();
        Result := '-';
        case Form of
            'true':
                Row.Truncate(true);
            'false':
                Row.Truncate(false);
            'usedfalse':
                Result := Format(Row.Truncate(false));
            'usedtrue':
                Result := Format(Row.Truncate(true));
        end;
        Row.Reset();
        if Row.FindSet() then
            repeat
                Kept += Format(Row."No.") + ' ';
            until Row.Next() = 0;
        exit(StrSubstNo('result=%1 left=%2events=%3', Result, Kept, Log.Get()));
    end;

    local procedure Check(Expected: Text; Actual: Text)
    begin
        if Expected <> Actual then
            Error('Expected <%1>, got <%2>', Expected, Actual);
    end;
}
