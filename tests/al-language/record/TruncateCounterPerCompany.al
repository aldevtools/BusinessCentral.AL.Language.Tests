// The AutoIncrement counter after Truncate on a table with DataPerCompany = false, with the rows
// inserted in the same transaction and with the rows committed first. The second codeunit holds the
// committed cases on a table per company ("LT Marks Trunc Auto Row").
table 94767 "LT DPC Trunc Auto Row"
{
    DataClassification = CustomerContent;
    DataPerCompany = false;

    fields
    {
        field(1; "No."; Integer) { AutoIncrement = true; }
    }

    keys
    {
        key(PK; "No.") { }
    }
}

codeunit 94767 "LT DPC Trunc Counter"
{
    Subtype = Test;

    [Test]
    procedure Plain_Some()
    begin
        Check('first=1 left=1 3 next=4', Run('some', 'plain', false));
    end;

    [Test]
    procedure Plain_All()
    begin
        Check('first=1 left=next=1', Run('all', 'plain', false));
    end;

    [Test]
    procedure Plain_Off()
    begin
        Check('first=1 left=next=1', Run('off', 'plain', false));
    end;

    [Test]
    procedure Plain_Last()
    begin
        Check('first=1 left=1 2 next=3', Run('last', 'plain', false));
    end;

    [Test]
    procedure Plain_FilterLast()
    begin
        Check('first=1 left=1 2 next=3', Run('filterlast', 'plain', false));
    end;

    [Test]
    procedure ResetTrue_Some()
    begin
        Check('first=1 left=1 3 next=4', Run('some', 'true', false));
    end;

    [Test]
    procedure ResetTrue_None()
    begin
        Check('first=1 left=1 2 3 next=4', Run('none', 'true', false));
    end;

    [Test]
    procedure ResetTrue_All()
    begin
        Check('first=1 left=next=1', Run('all', 'true', false));
    end;

    [Test]
    procedure ResetTrue_Off()
    begin
        Check('first=1 left=next=1', Run('off', 'true', false));
    end;

    [Test]
    procedure ResetTrue_Last()
    begin
        Check('first=1 left=1 2 next=3', Run('last', 'true', false));
    end;

    [Test]
    procedure ResetTrue_Tail()
    begin
        Check('first=1 left=1 next=2', Run('tail', 'true', false));
    end;

    [Test]
    procedure ResetTrue_FilterLast()
    begin
        Check('first=1 left=1 2 next=3', Run('filterlast', 'true', false));
    end;

    [Test]
    procedure ResetFalse_Some()
    begin
        Check('first=1 left=1 3 next=4', Run('some', 'false', false));
    end;

    [Test]
    procedure ResetFalse_All()
    begin
        Check('first=1 left=next=4', Run('all', 'false', false));
    end;

    [Test]
    procedure ResetFalse_Off()
    begin
        Check('first=1 left=next=4', Run('off', 'false', false));
    end;

    [Test]
    procedure ResetFalse_Last()
    begin
        Check('first=1 left=1 2 next=4', Run('last', 'false', false));
    end;

    [Test]
    procedure ResetFalse_FilterLast()
    begin
        Check('first=1 left=1 2 next=4', Run('filterlast', 'false', false));
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure Committed_Plain_Some()
    begin
        Check('first=1 left=1 3 next=4', Run('some', 'plain', true));
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure Committed_Plain_All()
    begin
        Check('first=1 left=next=1', Run('all', 'plain', true));
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure Committed_Plain_Off()
    begin
        Check('first=1 left=next=1', Run('off', 'plain', true));
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure Committed_Plain_Last()
    begin
        Check('first=1 left=1 2 next=3', Run('last', 'plain', true));
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure Committed_Plain_FilterLast()
    begin
        Check('first=1 left=1 2 next=3', Run('filterlast', 'plain', true));
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure Committed_ResetTrue_Some()
    begin
        Check('first=1 left=1 3 next=4', Run('some', 'true', true));
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure Committed_ResetTrue_None()
    begin
        Check('first=1 left=1 2 3 next=4', Run('none', 'true', true));
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure Committed_ResetTrue_All()
    begin
        Check('first=1 left=next=1', Run('all', 'true', true));
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure Committed_ResetTrue_Off()
    begin
        Check('first=1 left=next=1', Run('off', 'true', true));
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure Committed_ResetTrue_Last()
    begin
        Check('first=1 left=1 2 next=3', Run('last', 'true', true));
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure Committed_ResetTrue_Tail()
    begin
        Check('first=1 left=1 next=2', Run('tail', 'true', true));
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure Committed_ResetTrue_FilterLast()
    begin
        Check('first=1 left=1 2 next=3', Run('filterlast', 'true', true));
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure Committed_ResetFalse_Some()
    begin
        Check('first=1 left=1 3 next=4', Run('some', 'false', true));
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure Committed_ResetFalse_All()
    begin
        Check('first=1 left=next=4', Run('all', 'false', true));
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure Committed_ResetFalse_Off()
    begin
        Check('first=1 left=next=4', Run('off', 'false', true));
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure Committed_ResetFalse_Last()
    begin
        Check('first=1 left=1 2 next=4', Run('last', 'false', true));
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure Committed_ResetFalse_FilterLast()
    begin
        Check('first=1 left=1 2 next=4', Run('filterlast', 'false', true));
    end;

    local procedure Run(Marks: Text; Form: Text; Committed: Boolean): Text
    var
        Row: Record "LT DPC Trunc Auto Row";
        Other: Record "LT DPC Trunc Auto Row";
        Kept: Text;
        No: Integer;
        First: Integer;
    begin
        Row.Truncate(true);
        for No := 1 to 3 do begin
            Row."No." := 0;
            Row.Insert();
            if No = 1 then
                First := Row."No.";
        end;
        if Committed then
            Commit();
        case Marks of
            'some', 'off':
                begin
                    Row.Get(First + 1);
                    Row.Mark(true);
                end;
            'all':
                for No := 0 to 2 do begin
                    Row.Get(First + No);
                    Row.Mark(true);
                end;
            'last':
                begin
                    Row.Get(First + 2);
                    Row.Mark(true);
                end;
            'tail':
                for No := 1 to 2 do begin
                    Row.Get(First + No);
                    Row.Mark(true);
                end;
            'filterlast':
                Row.SetRange("No.", First + 2);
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
        exit(StrSubstNo('first=%1 left=%2next=%3', First, Kept, Other."No."));
    end;

    local procedure Check(Expected: Text; Actual: Text)
    begin
        if Expected <> Actual then
            Error('Expected <%1>, got <%2>', Expected, Actual);
    end;
}

codeunit 94768 "LT Marks Trunc Commit Counter"
{
    Subtype = Test;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure Committed_Plain_Some()
    begin
        Check('first=1 left=1 3 next=4', Run('some', 'plain'));
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure Committed_Plain_All()
    begin
        Check('first=1 left=next=1', Run('all', 'plain'));
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure Committed_Plain_Off()
    begin
        Check('first=1 left=next=1', Run('off', 'plain'));
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure Committed_Plain_Last()
    begin
        Check('first=1 left=1 2 next=3', Run('last', 'plain'));
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure Committed_Plain_FilterLast()
    begin
        Check('first=1 left=1 2 next=3', Run('filterlast', 'plain'));
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure Committed_ResetTrue_Some()
    begin
        Check('first=1 left=1 3 next=4', Run('some', 'true'));
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure Committed_ResetTrue_None()
    begin
        Check('first=1 left=1 2 3 next=4', Run('none', 'true'));
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure Committed_ResetTrue_All()
    begin
        Check('first=1 left=next=1', Run('all', 'true'));
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure Committed_ResetTrue_Off()
    begin
        Check('first=1 left=next=1', Run('off', 'true'));
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure Committed_ResetTrue_Last()
    begin
        Check('first=1 left=1 2 next=3', Run('last', 'true'));
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure Committed_ResetTrue_Tail()
    begin
        Check('first=1 left=1 next=2', Run('tail', 'true'));
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure Committed_ResetTrue_FilterLast()
    begin
        Check('first=1 left=1 2 next=3', Run('filterlast', 'true'));
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure Committed_ResetFalse_Some()
    begin
        Check('first=1 left=1 3 next=4', Run('some', 'false'));
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure Committed_ResetFalse_All()
    begin
        Check('first=1 left=next=4', Run('all', 'false'));
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure Committed_ResetFalse_Off()
    begin
        Check('first=1 left=next=4', Run('off', 'false'));
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure Committed_ResetFalse_Last()
    begin
        Check('first=1 left=1 2 next=4', Run('last', 'false'));
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure Committed_ResetFalse_FilterLast()
    begin
        Check('first=1 left=1 2 next=4', Run('filterlast', 'false'));
    end;

    local procedure Run(Marks: Text; Form: Text): Text
    var
        Row: Record "LT Marks Trunc Auto Row";
        Other: Record "LT Marks Trunc Auto Row";
        Kept: Text;
        No: Integer;
        First: Integer;
    begin
        Row.Truncate(true);
        for No := 1 to 3 do begin
            Row."No." := 0;
            Row.Insert();
            if No = 1 then
                First := Row."No.";
        end;
        Commit();
        case Marks of
            'some', 'off':
                begin
                    Row.Get(First + 1);
                    Row.Mark(true);
                end;
            'all':
                for No := 0 to 2 do begin
                    Row.Get(First + No);
                    Row.Mark(true);
                end;
            'last':
                begin
                    Row.Get(First + 2);
                    Row.Mark(true);
                end;
            'tail':
                for No := 1 to 2 do begin
                    Row.Get(First + No);
                    Row.Mark(true);
                end;
            'filterlast':
                Row.SetRange("No.", First + 2);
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
        exit(StrSubstNo('first=%1 left=%2next=%3', First, Kept, Other."No."));
    end;

    local procedure Check(Expected: Text; Actual: Text)
    begin
        if Expected <> Actual then
            Error('Expected <%1>, got <%2>', Expected, Actual);
    end;
}
