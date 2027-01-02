// Fixtures of the ListHeaderFilterListMoves*Tests.al files. The pages are in ListHeaderFilterListMovesPages.al.
// "NLM Trg Row" is "NLM Row" with an OnInsert trigger that changes the row named in "NLM Cfg".
// "NLM Expected" (in ListHeaderFilterListMovesExpected.al) holds the observed texts that the tests refer to by number.

table 53060 "NLM Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Batch; Integer) { }
        field(3; Note; Text[30]) { }
        field(4; Rank; Integer) { }
        field(5; Kind; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 53061 "NLM Trg Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Batch; Integer) { }
        field(3; Note; Text[30]) { }
        field(4; Rank; Integer) { }
        field(5; Kind; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnInsert()
    var
        Cfg: Record "NLM Cfg";
        Other: Record "NLM Trg Row";
    begin
        if not Cfg.Get(-1) then
            exit;
        Other.Get(Cfg."No.");
        Other.Note := 'm';
        Other.Kind := 9;
        Other.Modify();
    end;
}

table 53062 "NLM Cfg"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; "No."; Code[20]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

// singleinstance-shared-on-purpose: pages and tests share this log; each test empties it with Start() first.
// Consecutive reads of rows with rising or falling numbers are written as one run: R1-20.
codeunit 53063 "NLM Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        RunKind: Text;
        RunFrom: Integer;
        RunTo: Integer;
        RunStep: Integer;

    procedure Start()
    begin
        Entries := '';
        RunKind := '';
    end;

    procedure Add(Entry: Text)
    begin
        Flush();
        Entries += Entry + ';';
    end;

    procedure Row(Kind: Text; No: Code[20]; Note: Text)
    var
        Number: Integer;
    begin
        if (CopyStr(No, 1, 1) <> 'K') or (StrLen(No) <> 4) or (Note <> '') then begin
            if Note <> '' then
                Note := '/' + Note;
            Add(Kind + '_' + No + Note);
            exit;
        end;
        Evaluate(Number, CopyStr(No, 2));
        if RunKind = Kind then
            if (Abs(Number - RunTo) = 1) and (RunStep in [0, Number - RunTo]) then begin
                RunStep := Number - RunTo;
                RunTo := Number;
                exit;
            end;
        Flush();
        RunKind := Kind;
        RunFrom := Number;
        RunTo := Number;
        RunStep := 0;
    end;

    local procedure Flush()
    begin
        if RunKind = '' then
            exit;
        Entries += RunKind + Format(RunFrom);
        if RunTo <> RunFrom then
            Entries += '-' + Format(RunTo);
        Entries += ';';
        RunKind := '';
    end;

    procedure Take() Result: Text
    begin
        Flush();
        Result := Entries;
        Entries := '';
    end;

    // Empties both tables and the log, then seeds rows K001.. of batch 1 with Rank 1...
    procedure Seed(Rows: Integer)
    var
        Row: Record "NLM Row";
        TrgRow: Record "NLM Trg Row";
        Cfg: Record "NLM Cfg";
        I: Integer;
    begin
        Row.DeleteAll();
        TrgRow.DeleteAll();
        Cfg.DeleteAll();
        Start();
        for I := 1 to Rows do begin
            Row.Init();
            Row."No." := CopyStr('K' + Format(I, 0, '<Integer,3><Filler Character,0>'), 1, 20);
            Row.Batch := 1;
            Row.Rank := I;
            Row.Insert();
        end;
    end;

    procedure SeedTrg(Rows: Integer)
    var
        TrgRow: Record "NLM Trg Row";
        I: Integer;
    begin
        Seed(0);
        for I := 1 to Rows do begin
            TrgRow.Init();
            TrgRow."No." := CopyStr('K' + Format(I, 0, '<Integer,3><Filler Character,0>'), 1, 20);
            TrgRow.Batch := 1;
            TrgRow.Rank := I;
            TrgRow.Insert();
        end;
    end;

    // The row count, then every row that is not a seeded one: No/Batch/Note/Kind.
    procedure Stored() Result: Text
    var
        Row: Record "NLM Row";
    begin
        Result := Format(Row.Count());
        if Row.FindSet() then
            repeat
                if (CopyStr(Row."No.", 1, 1) <> 'K') or (StrLen(Row."No.") <> 4) or (Row.Note <> '') then
                    Result += StrSubstNo(';%1/%2/%3/%4', Row."No.", Row.Batch, Row.Note, Row.Kind);
            until Row.Next() = 0;
    end;

    procedure StoredTrg() Result: Text
    var
        TrgRow: Record "NLM Trg Row";
    begin
        Result := Format(TrgRow.Count());
        if TrgRow.FindSet() then
            repeat
                if (CopyStr(TrgRow."No.", 1, 1) <> 'K') or (StrLen(TrgRow."No.") <> 4) or (TrgRow.Note <> '') then
                    Result += StrSubstNo(';%1/%2/%3/%4', TrgRow."No.", TrgRow.Batch, TrgRow.Note, TrgRow.Kind);
            until TrgRow.Next() = 0;
    end;
}
