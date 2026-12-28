// Truncate under Mark and MarkedOnly where the call passes ResetAutoIncrement, where its Boolean result is used, where the
// global OnDatabaseDelete event is enabled for the table, and what the AutoIncrement counter gives afterwards
// (al-runner issues 12343 and 12344).
//
// Each test records the whole outcome in one text: the result of the call, the last error, the rows left, the view of the
// variable (MarkedOnly and Count) and, after the deleted keys were inserted again, the rows the variable still has marked.
// The states are: one row marked, none marked, all marked, two marked plus a filter on keys 2..3 (all with MarkedOnly on),
// and as controls the marks with MarkedOnly off, without and with the filter.
//
// Not measured: a temporary table (pinned to refuse truncation elsewhere), a table with Media fields, a subscribed
// OnBeforeDelete or OnAfterDelete event, a marks view with a FlowField filter, a counter above gaps left by earlier deletes.
table 94765 "LT Marks Trunc Glob Row"
{
    DataClassification = CustomerContent;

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
        Log: Codeunit "LT Marks Trunc Log";
    begin
        Log.Ran("No.");
    end;
}

table 94766 "LT Marks Trunc Auto Row"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "No."; Integer) { AutoIncrement = true; }
    }

    keys
    {
        key(PK; "No.") { }
    }
}

codeunit 94763 "LT Marks Trunc Log"
{
    SingleInstance = true;

    var
        Events: Text;
        Triggers: Text;

    procedure Clear()
    begin
        Events := '';
        Triggers := '';
    end;

    procedure Ran(No: Integer)
    begin
        Triggers += Format(No) + ' ';
    end;

    procedure Seen(): Text
    begin
        exit('events=' + Events + 'triggers=' + Triggers);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure Setup(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    begin
        if TableId = Database::"LT Marks Trunc Glob Row" then
            OnDatabaseDelete := true;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseDelete', '', false, false)]
    local procedure Deleted(RecRef: RecordRef)
    var
        FldRef: FieldRef;
    begin
        if RecRef.Number <> Database::"LT Marks Trunc Glob Row" then
            exit;
        FldRef := RecRef.Field(1);
        Events += Format(FldRef.Value) + ' ';
    end;
}

codeunit 94764 "LT Marks Trunc Result"
{
    Subtype = Test;

    [Test]
    procedure ResetTrue_Some()
    begin
        Check('result=- error= left=1 3 only=Yes count=0 marks=2 ', Run('some', 'true'));
    end;

    [Test]
    procedure ResetTrue_None()
    begin
        Check('result=- error= left=1 2 3 only=Yes count=0 marks=', Run('none', 'true'));
    end;

    [Test]
    procedure ResetTrue_All()
    begin
        Check('result=- error= left=only=Yes count=0 marks=1 2 3 ', Run('all', 'true'));
    end;

    [Test]
    procedure ResetTrue_Filter()
    begin
        Check('result=- error= left=1 3 only=Yes count=0 marks=1 2 ', Run('filter', 'true'));
    end;

    [Test]
    procedure ResetTrue_Off()
    begin
        Check('result=- error= left=only=No count=0 marks=2 ', Run('off', 'true'));
    end;

    [Test]
    procedure ResetTrue_OffFilter()
    begin
        Check('result=- error= left=1 only=No count=0 marks=1 2 ', Run('offfilter', 'true'));
    end;

    [Test]
    procedure ResetFalse_Some()
    begin
        Check('result=- error= left=1 3 only=Yes count=0 marks=2 ', Run('some', 'false'));
    end;

    [Test]
    procedure ResetFalse_None()
    begin
        Check('result=- error= left=1 2 3 only=Yes count=0 marks=', Run('none', 'false'));
    end;

    [Test]
    procedure ResetFalse_All()
    begin
        Check('result=- error= left=only=Yes count=0 marks=1 2 3 ', Run('all', 'false'));
    end;

    [Test]
    procedure ResetFalse_Filter()
    begin
        Check('result=- error= left=1 3 only=Yes count=0 marks=1 2 ', Run('filter', 'false'));
    end;

    [Test]
    procedure ResetFalse_Off()
    begin
        Check('result=- error= left=only=No count=0 marks=2 ', Run('off', 'false'));
    end;

    [Test]
    procedure ResetFalse_OffFilter()
    begin
        Check('result=- error= left=1 only=No count=0 marks=1 2 ', Run('offfilter', 'false'));
    end;

    [Test]
    procedure IfResult_Some()
    begin
        Check('result=then error= left=1 3 only=Yes count=0 marks=2 ', Run('some', 'if'));
    end;

    [Test]
    procedure IfResult_None()
    begin
        Check('result=then error= left=1 2 3 only=Yes count=0 marks=', Run('none', 'if'));
    end;

    [Test]
    procedure IfResult_All()
    begin
        Check('result=then error= left=only=Yes count=0 marks=1 2 3 ', Run('all', 'if'));
    end;

    [Test]
    procedure IfResult_Filter()
    begin
        Check('result=then error= left=1 3 only=Yes count=0 marks=1 2 ', Run('filter', 'if'));
    end;

    [Test]
    procedure IfResult_Off()
    begin
        Check('result=then error= left=only=No count=0 marks=2 ', Run('off', 'if'));
    end;

    [Test]
    procedure IfResult_OffFilter()
    begin
        Check('result=then error= left=1 only=No count=0 marks=1 2 ', Run('offfilter', 'if'));
    end;

    [Test]
    procedure Assigned_Some()
    begin
        Check('result=Yes error= left=1 3 only=Yes count=0 marks=2 ', Run('some', 'assign'));
    end;

    [Test]
    procedure Assigned_None()
    begin
        Check('result=Yes error= left=1 2 3 only=Yes count=0 marks=', Run('none', 'assign'));
    end;

    [Test]
    procedure Assigned_All()
    begin
        Check('result=Yes error= left=only=Yes count=0 marks=1 2 3 ', Run('all', 'assign'));
    end;

    [Test]
    procedure Assigned_Filter()
    begin
        Check('result=Yes error= left=1 3 only=Yes count=0 marks=1 2 ', Run('filter', 'assign'));
    end;

    [Test]
    procedure Assigned_Off()
    begin
        Check('result=Yes error= left=only=No count=0 marks=2 ', Run('off', 'assign'));
    end;

    [Test]
    procedure Assigned_OffFilter()
    begin
        Check('result=Yes error= left=1 only=No count=0 marks=1 2 ', Run('offfilter', 'assign'));
    end;

    local procedure Run(Marks: Text; Form: Text): Text
    var
        Row: Record "LT Marks Sum Row";
        Other: Record "LT Marks Sum Row";
        Ok: Boolean;
        Result: Text;
        View: Text;
        Kept: Text;
        No: Integer;
    begin
        Row.DeleteAll();
        for No := 1 to 3 do begin
            Row.Init();
            Row."No." := No;
            Row.Insert();
        end;
        case Marks of
            'some', 'off':
                MarkRow(Row, 2);
            'all':
                for No := 1 to 3 do
                    MarkRow(Row, No);
            'filter', 'offfilter':
                begin
                    MarkRow(Row, 1);
                    MarkRow(Row, 2);
                end;
        end;
        Row.MarkedOnly(not (Marks in ['off', 'offfilter']));
        if Marks in ['filter', 'offfilter'] then
            Row.SetRange("No.", 2, 3);
        ClearLastError();
        Result := '-';
        case Form of
            'true':
                Row.Truncate(true);
            'false':
                Row.Truncate(false);
            'if':
                if Row.Truncate() then
                    Result := 'then'
                else
                    Result := 'else';
            'assign':
                begin
                    Ok := Row.Truncate();
                    Result := Format(Ok);
                end;
        end;
        View := StrSubstNo('only=%1 count=%2', Row.MarkedOnly(), Row.Count());
        if Other.FindSet() then
            repeat
                Kept += Format(Other."No.") + ' ';
            until Other.Next() = 0;
        // The rows come back under the same keys, so that the marks the variable still holds are visible.
        for No := 1 to 3 do
            if not Other.Get(No) then begin
                Other."No." := No;
                Other.Insert();
            end;
        View += ' marks=';
        for No := 1 to 3 do begin
            Row.Get(No);
            if Row.Mark() then
                View += Format(No) + ' ';
        end;
        exit(StrSubstNo('result=%1 error=%2 left=%3%4', Result, GetLastErrorText(), Kept, View));
    end;

    local procedure MarkRow(var Row: Record "LT Marks Sum Row"; No: Integer)
    begin
        Row.Get(No);
        Row.Mark(true);
    end;

    local procedure Check(Expected: Text; Actual: Text)
    begin
        if Expected <> Actual then
            Error('Expected <%1>, got <%2>', Expected, Actual);
    end;
}

codeunit 94765 "LT Marks Trunc Global"
{
    Subtype = Test;

    [Test]
    procedure Global_Some()
    begin
        Check('result=- error= left=1 3 events=triggers= only=Yes count=0 marks=2 ', Run('some', 'statement'));
    end;

    [Test]
    procedure Global_None()
    begin
        Check('result=- error= left=1 2 3 events=triggers= only=Yes count=0 marks=', Run('none', 'statement'));
    end;

    [Test]
    procedure Global_All()
    begin
        Check('result=- error= left=events=triggers= only=Yes count=0 marks=1 2 3 ', Run('all', 'statement'));
    end;

    [Test]
    procedure Global_Filter()
    begin
        Check('result=- error= left=1 3 events=triggers= only=Yes count=0 marks=1 2 ', Run('filter', 'statement'));
    end;

    [Test]
    procedure Global_Off()
    begin
        Check('result=- error= left=events=triggers= only=No count=0 marks=2 ', Run('off', 'statement'));
    end;

    [Test]
    procedure Global_OffFilter()
    begin
        Check('result=- error= left=1 events=triggers= only=No count=0 marks=1 2 ', Run('offfilter', 'statement'));
    end;

    [Test]
    procedure GlobalAssigned_Some()
    begin
        Check('result=Yes error= left=1 3 events=triggers= only=Yes count=0 marks=2 ', Run('some', 'assign'));
    end;

    [Test]
    procedure GlobalAssigned_None()
    begin
        Check('result=Yes error= left=1 2 3 events=triggers= only=Yes count=0 marks=', Run('none', 'assign'));
    end;

    [Test]
    procedure GlobalAssigned_All()
    begin
        Check('result=Yes error= left=events=triggers= only=Yes count=0 marks=1 2 3 ', Run('all', 'assign'));
    end;

    [Test]
    procedure GlobalAssigned_Filter()
    begin
        Check('result=Yes error= left=1 3 events=triggers= only=Yes count=0 marks=1 2 ', Run('filter', 'assign'));
    end;

    [Test]
    procedure GlobalAssigned_Off()
    begin
        Check('result=Yes error= left=events=triggers= only=No count=0 marks=2 ', Run('off', 'assign'));
    end;

    [Test]
    procedure GlobalAssigned_OffFilter()
    begin
        Check('result=Yes error= left=1 events=triggers= only=No count=0 marks=1 2 ', Run('offfilter', 'assign'));
    end;

    [Test]
    procedure GlobalResetTrue_Some()
    begin
        Check('result=- error= left=1 3 events=triggers= only=Yes count=0 marks=2 ', Run('some', 'true'));
    end;

    [Test]
    procedure GlobalResetTrue_Off()
    begin
        Check('result=- error= left=events=triggers= only=No count=0 marks=2 ', Run('off', 'true'));
    end;

    local procedure Run(Marks: Text; Form: Text): Text
    var
        Row: Record "LT Marks Trunc Glob Row";
        Other: Record "LT Marks Trunc Glob Row";
        Log: Codeunit "LT Marks Trunc Log";
        Ok: Boolean;
        Result: Text;
        View: Text;
        Kept: Text;
        No: Integer;
    begin
        Row.DeleteAll();
        for No := 1 to 3 do begin
            Row.Init();
            Row."No." := No;
            Row.Insert();
        end;
        case Marks of
            'some', 'off':
                MarkRow(Row, 2);
            'all':
                for No := 1 to 3 do
                    MarkRow(Row, No);
            'filter', 'offfilter':
                begin
                    MarkRow(Row, 1);
                    MarkRow(Row, 2);
                end;
        end;
        Row.MarkedOnly(not (Marks in ['off', 'offfilter']));
        if Marks in ['filter', 'offfilter'] then
            Row.SetRange("No.", 2, 3);
        ClearLastError();
        Log.Clear();
        Result := '-';
        case Form of
            'statement':
                Row.Truncate();
            'true':
                Row.Truncate(true);
            'assign':
                begin
                    Ok := Row.Truncate();
                    Result := Format(Ok);
                end;
        end;
        View := StrSubstNo('%1 only=%2 count=%3', Log.Seen(), Row.MarkedOnly(), Row.Count());
        if Other.FindSet() then
            repeat
                Kept += Format(Other."No.") + ' ';
            until Other.Next() = 0;
        for No := 1 to 3 do
            if not Other.Get(No) then begin
                Other."No." := No;
                Other.Insert();
            end;
        View += ' marks=';
        for No := 1 to 3 do begin
            Row.Get(No);
            if Row.Mark() then
                View += Format(No) + ' ';
        end;
        exit(StrSubstNo('result=%1 error=%2 left=%3%4', Result, GetLastErrorText(), Kept, View));
    end;

    local procedure MarkRow(var Row: Record "LT Marks Trunc Glob Row"; No: Integer)
    begin
        Row.Get(No);
        Row.Mark(true);
    end;

    local procedure Check(Expected: Text; Actual: Text)
    begin
        if Expected <> Actual then
            Error('Expected <%1>, got <%2>', Expected, Actual);
    end;
}

codeunit 94766 "LT Marks Trunc Counter"
{
    Subtype = Test;

    [Test]
    procedure Counter_Plain_Some()
    begin
        Check('left=1 3 next=4', Run('some', 'plain'));
    end;

    [Test]
    procedure Counter_Plain_All()
    begin
        Check('left=next=1', Run('all', 'plain'));
    end;

    [Test]
    procedure Counter_Plain_Off()
    begin
        Check('left=next=1', Run('off', 'plain'));
    end;

    [Test]
    procedure Counter_Plain_Last()
    begin
        Check('left=1 2 next=3', Run('last', 'plain'));
    end;

    [Test]
    procedure Counter_ResetTrue_Some()
    begin
        Check('left=1 3 next=4', Run('some', 'true'));
    end;

    [Test]
    procedure Counter_ResetTrue_None()
    begin
        Check('left=1 2 3 next=4', Run('none', 'true'));
    end;

    [Test]
    procedure Counter_ResetTrue_All()
    begin
        Check('left=next=1', Run('all', 'true'));
    end;

    [Test]
    procedure Counter_ResetTrue_Off()
    begin
        Check('left=next=1', Run('off', 'true'));
    end;

    [Test]
    procedure Counter_ResetTrue_Last()
    begin
        Check('left=1 2 next=3', Run('last', 'true'));
    end;

    [Test]
    procedure Counter_ResetTrue_Tail()
    begin
        Check('left=1 next=2', Run('tail', 'true'));
    end;

    [Test]
    procedure Counter_ResetTrue_FilterLast()
    begin
        Check('left=1 2 next=3', Run('filterlast', 'true'));
    end;

    [Test]
    procedure Counter_ResetFalse_Some()
    begin
        Check('left=1 3 next=4', Run('some', 'false'));
    end;

    [Test]
    procedure Counter_ResetFalse_All()
    begin
        Check('left=next=4', Run('all', 'false'));
    end;

    [Test]
    procedure Counter_ResetFalse_Off()
    begin
        Check('left=next=4', Run('off', 'false'));
    end;

    [Test]
    procedure Counter_ResetFalse_Last()
    begin
        Check('left=1 2 next=4', Run('last', 'false'));
    end;

    local procedure Run(Marks: Text; Form: Text): Text
    var
        Row: Record "LT Marks Trunc Auto Row";
        Other: Record "LT Marks Trunc Auto Row";
        Kept: Text;
        No: Integer;
    begin
        Row.Truncate(true);
        for No := 1 to 3 do begin
            Row."No." := 0;
            Row.Insert();
        end;
        case Marks of
            'some', 'off':
                begin
                    Row.Get(2);
                    Row.Mark(true);
                end;
            'all':
                for No := 1 to 3 do begin
                    Row.Get(No);
                    Row.Mark(true);
                end;
            'last':
                begin
                    Row.Get(3);
                    Row.Mark(true);
                end;
            'tail':
                for No := 2 to 3 do begin
                    Row.Get(No);
                    Row.Mark(true);
                end;
            'filterlast':
                Row.SetRange("No.", 3);
        end;
        Row.MarkedOnly(not (Marks in ['off', 'filterlast']));
        case Form of
            'plain':
                Row.Truncate();
            'true':
                Row.Truncate(true);
            'false':
                Row.Truncate(false);
        end;
        if Other.FindSet() then
            repeat
                Kept += Format(Other."No.") + ' ';
            until Other.Next() = 0;
        Other."No." := 0;
        Other.Insert();
        exit(StrSubstNo('left=%1next=%2', Kept, Other."No."));
    end;

    local procedure Check(Expected: Text; Actual: Text)
    begin
        if Expected <> Actual then
            Error('Expected <%1>, got <%2>', Expected, Actual);
    end;
}
