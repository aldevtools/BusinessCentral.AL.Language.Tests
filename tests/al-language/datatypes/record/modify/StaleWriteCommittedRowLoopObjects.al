// Cells of the stale write of a committed row, second set: 60 rows and a walk with Next, more write kinds, and a page.
// The table is "LT SW Row" (StaleWriteCommittedRowObjects.al).
// Probe (AL Runner issue 12735). Measured on a BC 28.5 service tier with a standalone app; the other versions are checked by the corpus CI.
// BC versions: 27+
//
// Also measured with the standalone app, not in the corpus because it needs an install codeunit: a row that install code
// inserted, with and without Commit in the install code, raises DB:RecordChanged on the stale write too (Get, FindFirst,
// FindSet, FindLast, GetBySystemId, RecordRef.GetBySystemId, a page; Modify, Delete, Rename; a test with and without Commit;
// TransactionModel AutoCommit and AutoRollback).
//
// Not measured: Windows; a row committed by a session that the test started (StartSession is refused under the test runner's
// TestIsolation); a row committed by an earlier test codeunit (test isolation removes it); a table with more than 60 rows.
codeunit 94127 "LT SW Loop Cells"
{
    procedure Seed()
    var
        Row: Record "LT SW Row";
        I: Integer;
    begin
        Row.DeleteAll();
        for I := 1 to 60 do begin
            Row.PK := KeyOf(I);
            Row.N := 1;
            Row.Insert();
        end;
    end;

    procedure KeyOf(I: Integer): Code[10]
    begin
        if I < 10 then
            exit('R0' + Format(I));
        exit('R' + Format(I));
    end;

    local procedure AWrite(Pos: Integer)
    var
        A: Record "LT SW Row";
    begin
        A.Get(KeyOf(Pos));
        A.N += 1;
        A.Modify();
    end;

    local procedure Stored(Pk: Code[10]): Text
    var
        Rd: Record "LT SW Row";
    begin
        if Rd.Get(Pk) then
            exit(Format(Rd.N));
        exit('gone');
    end;

    // B reaches row Pos by Find and Next(Step). Before: A changes the row before B reaches it, else after.
    // An accepted write raises 'DONE at=<key> seen=<N that B held> n=<stored N> z=<stored N of the renamed row>'.
    procedure Loop(How: Text; Pos: Integer; Before: Boolean; Step: Integer; Op: Text)
    var
        B: Record "LT SW Row";
        At: Integer;
        Seen: Integer;
    begin
        case How of
            'findset':
                B.FindSet();
            'findminus':
                B.Find('-');
            'findfirst':
                B.FindFirst();
            'get':
                B.Get(KeyOf(1));
        end;
        if Before then
            AWrite(Pos);
        At := 1;
        while At < Pos do begin
            B.Next(Step);
            At += Step;
        end;
        if not Before then
            AWrite(Pos);
        Seen := B.N;
        case Op of
            'modify':
                begin
                    B.N += 10;
                    B.Modify();
                end;
            'delete':
                B.Delete();
            'rename':
                B.Rename('Z');
        end;
        Error('DONE at=%1 seen=%2 n=%3 z=%4', B.PK, Seen, Stored(KeyOf(Pos)), Stored('Z'));
    end;

    // The row A is inserted by this transaction or committed by the caller.
    procedure OwnRow(Op: Text)
    var
        B: Record "LT SW Row";
        A: Record "LT SW Row";
    begin
        B.Get('A');
        A.Get('A');
        A.N += 1;
        A.Modify();
        if Op = 'delete' then
            B.Delete()
        else
            B.Rename('Z');
        Error('DONE n=%1 z=%2', Stored('A'), Stored('Z'));
    end;

    procedure RefBySystemId()
    var
        A: Record "LT SW Row";
        Seen: Record "LT SW Row";
        Ref: RecordRef;
        F: FieldRef;
        V: Integer;
    begin
        Seen.Get('A');
        Ref.Open(Database::"LT SW Row");
        Ref.GetBySystemId(Seen.SystemId);
        A.Get('A');
        A.N += 1;
        A.Modify();
        F := Ref.Field(2);
        V := F.Value();
        F.Value := V + 10;
        Ref.Modify();
        Error('DONE n=%1', Stored('A'));
    end;

    procedure PageWrite()
    var
        A: Record "LT SW Row";
        Card: TestPage "LT SW Card";
    begin
        Card.OpenEdit();
        Card.GoToKey('A');
        A.Get('A');
        A.N += 1;
        A.Modify();
        Card.N.SetValue(11);
        Card.Close();
        Error('DONE n=%1', Stored('A'));
    end;
}

page 94120 "LT SW Card"
{
    PageType = Card;
    SourceTable = "LT SW Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(PK; Rec.PK)
            {
                ApplicationArea = All;
            }
            field(N; Rec.N)
            {
                ApplicationArea = All;
            }
        }
    }
}
