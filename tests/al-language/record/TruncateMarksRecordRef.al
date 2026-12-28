table 94786 "LT Trunc Ref Row"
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

codeunit 94776 "LT Trunc Ref Cells"
{
    Subtype = Test;

    // Rows 1 2 3 4 with row 4 deleted again, so a kept counter gives 5 and a restart gives the highest key plus one.

    [Test]
    procedure RR_Some_Plain()
    begin
        Check('result=- left=1 3 next=4', Run('rr', 'some', 'plain'));
    end;

    [Test]
    procedure RR_Some_True()
    begin
        Check('result=- left=1 3 next=4', Run('rr', 'some', 'true'));
    end;

    [Test]
    procedure RR_Some_False()
    begin
        Check('result=- left=1 3 next=5', Run('rr', 'some', 'false'));
    end;

    [Test]
    procedure RR_Some_Used()
    begin
        Check('result=Yes left=1 3 next=4', Run('rr', 'some', 'used'));
    end;

    [Test]
    procedure RR_None_Plain()
    begin
        Check('result=- left=1 2 3 next=5', Run('rr', 'none', 'plain'));
    end;

    [Test]
    procedure RR_None_True()
    begin
        Check('result=- left=1 2 3 next=5', Run('rr', 'none', 'true'));
    end;

    [Test]
    procedure RR_None_False()
    begin
        Check('result=- left=1 2 3 next=5', Run('rr', 'none', 'false'));
    end;

    [Test]
    procedure RR_None_Used()
    begin
        Check('result=Yes left=1 2 3 next=5', Run('rr', 'none', 'used'));
    end;

    [Test]
    procedure GT_Some_Plain()
    begin
        Check('result=- left=1 3 next=4', Run('gettable', 'some', 'plain'));
    end;

    [Test]
    procedure GT_Some_True()
    begin
        Check('result=- left=1 3 next=4', Run('gettable', 'some', 'true'));
    end;

    [Test]
    procedure GT_Some_False()
    begin
        Check('result=- left=1 3 next=5', Run('gettable', 'some', 'false'));
    end;

    [Test]
    procedure GT_Some_Used()
    begin
        Check('result=Yes left=1 3 next=4', Run('gettable', 'some', 'used'));
    end;

    [Test]
    procedure GT_None_Plain()
    begin
        Check('result=- left=1 2 3 next=5', Run('gettable', 'none', 'plain'));
    end;

    [Test]
    procedure GT_None_True()
    begin
        Check('result=- left=1 2 3 next=5', Run('gettable', 'none', 'true'));
    end;

    [Test]
    procedure GT_None_False()
    begin
        Check('result=- left=1 2 3 next=5', Run('gettable', 'none', 'false'));
    end;

    [Test]
    procedure GT_None_Used()
    begin
        Check('result=Yes left=1 2 3 next=5', Run('gettable', 'none', 'used'));
    end;

    [Test]
    procedure Rec_Some_Plain()
    begin
        Check('result=- left=1 3 next=4', Run('record', 'some', 'plain'));
    end;

    [Test]
    procedure Rec_None_True()
    begin
        Check('result=- left=1 2 3 next=5', Run('record', 'none', 'true'));
    end;

    [Test]
    procedure Rec_None_Used()
    begin
        Check('result=Yes left=1 2 3 next=5', Run('record', 'none', 'used'));
    end;

    [Test]
    procedure Rec_Outside_Plain()
    begin
        // the only marked row is outside the filter
        Check('result=- left=1 2 3 next=4', Run('record', 'outside', 'plain'));
    end;

    [Test]
    procedure Rec_Outside_True()
    begin
        Check('result=- left=1 2 3 next=4', Run('record', 'outside', 'true'));
    end;

    [Test]
    procedure Rec_All_Plain()
    begin
        Check('result=- left=next=1', Run('record', 'all', 'plain'));
    end;

    [Test]
    procedure RR_Off_Plain()
    begin
        Check('result=- left=next=1', Run('rr', 'off', 'plain'));
    end;

    local procedure Run(Source: Text; Marks: Text; Form: Text): Text
    var
        Row: Record "LT Trunc Ref Row";
        Other: Record "LT Trunc Ref Row";
        RecRef: RecordRef;
        Result: Text;
        Kept: Text;
        No: Integer;
        Ok: Boolean;
    begin
        Row.Truncate(true);
        for No := 1 to 4 do begin
            Row."No." := 0;
            Row.Insert();
        end;
        Row.Get(4);
        Row.Delete();
        Result := '-';
        if Source = 'rr' then begin
            RecRef.Open(Database::"LT Trunc Ref Row");
            if Marks in ['some', 'off'] then
                MarkRef(RecRef, 2);
            RecRef.MarkedOnly(Marks <> 'off');
            case Form of
                'plain':
                    RecRef.Truncate();
                'true':
                    RecRef.Truncate(true);
                'false':
                    RecRef.Truncate(false);
                'used':
                    begin
                        Ok := RecRef.Truncate();
                        Result := Format(Ok);
                    end;
            end;
        end else begin
            if Marks in ['some', 'outside'] then
                MarkRow(Row, 2);
            if Marks = 'all' then
                for No := 1 to 3 do
                    MarkRow(Row, No);
            Row.MarkedOnly(true);
            if Marks = 'outside' then
                Row.SetRange("No.", 3);
            if Source = 'gettable' then begin
                RecRef.GetTable(Row);
                case Form of
                    'plain':
                        RecRef.Truncate();
                    'true':
                        RecRef.Truncate(true);
                    'false':
                        RecRef.Truncate(false);
                    'used':
                        begin
                            Ok := RecRef.Truncate();
                            Result := Format(Ok);
                        end;
                end;
            end else
                case Form of
                    'plain':
                        Row.Truncate();
                    'true':
                        Row.Truncate(true);
                    'used':
                        begin
                            Ok := Row.Truncate();
                            Result := Format(Ok);
                        end;
                end;
        end;
        if Other.FindSet() then
            repeat
                Kept += Format(Other."No.") + ' ';
            until Other.Next() = 0;
        Other."No." := 0;
        Other.Insert();
        exit(StrSubstNo('result=%1 left=%2next=%3', Result, Kept, Other."No."));
    end;

    local procedure MarkRow(var Row: Record "LT Trunc Ref Row"; No: Integer)
    begin
        Row.Get(No);
        Row.Mark(true);
    end;

    local procedure MarkRef(var RecRef: RecordRef; No: Integer)
    var
        FldRef: FieldRef;
    begin
        FldRef := RecRef.Field(1);
        FldRef.SetRange(No);
        RecRef.FindFirst();
        RecRef.Mark(true);
        FldRef.SetRange();
    end;

    local procedure Check(Expected: Text; Actual: Text)
    begin
        if Expected <> Actual then
            Error('Expected <%1>, got <%2>', Expected, Actual);
    end;
}
