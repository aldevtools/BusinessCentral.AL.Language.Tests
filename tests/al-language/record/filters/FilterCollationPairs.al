// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-entering-criteria-in-filters
// Scope: in-scope. Pairs of spellings (punctuation, expansions, accents, trailing blank) as primary key, Rename target, key and query
//   order, filter value and operand, on Text and Code, on database and temporary records.
// Fixtures used: Probe Observer (codeunit 69160); own tables 99796, 99797 (primary key), 99798, 99799 (related table field), 99801
//   (secondary keys), queries 99796, 99797, test codeunit 99796
// Probe: from al-runner issue 12244. Every literal asserted below is what BC 28.5 produced; the corpus CI matrix checks it on all versions.
// Pairs, by number: 1 A-B/AB, 2 A'B/AB, 3 A_B/AB, 4 A B/AB, 5 A.B/AB, 6 Strasse/Straße, 7 AE/Æ, 8 OE/Œ, 9 a/á, 10 á/à, 11 Ä1/A1,
//   12 'AB '/AB, 13 A.B/A-B, 14 Á-B/ÁB, 15 Á.B/Á-B. The first spelling of a pair is called A, the second B.
// Not measured: a query over a temporary record (a query reads the database), a related table field of a temporary record, and
//   Windows (BC 28.5 on Linux only).
// BC versions: 27, 28, 29

// local object: its own keys, views and triggers are what the test measures
table 99796 "FC Pair Text Key"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Text[20]) { }
    }
    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

// local object: its own keys, views and triggers are what the test measures
table 99797 "FC Pair Code Key"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Code[20]) { }
    }
    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

// local object: its own keys, views and triggers are what the test measures
table 99798 "FC Pair Text Child"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; EntryNo; Integer) { }
        field(2; Ref; Text[20]) { TableRelation = "FC Pair Text Key".K; }
    }
    keys
    {
        key(PK; EntryNo) { Clustered = true; }
    }
}

// local object: its own keys, views and triggers are what the test measures
table 99799 "FC Pair Code Child"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; EntryNo; Integer) { }
        field(2; Ref; Code[20]) { TableRelation = "FC Pair Code Key".K; }
    }
    keys
    {
        key(PK; EntryNo) { Clustered = true; }
    }
}

// local object: its own keys, views and triggers are what the test measures
table 99801 "FC Pair Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; EntryNo; Integer) { }
        field(2; C; Code[20]) { }
        field(3; T; Text[20]) { }
    }
    keys
    {
        key(PK; EntryNo) { Clustered = true; }
        key(KC; C) { }
        key(KT; T) { }
    }
}

// local object: its own keys, views and triggers are what the test measures
query 99796 "FC Pair Query Text"
{
    OrderBy = ascending(T);

    elements
    {
        dataitem(R; "FC Pair Row")
        {
            column(T; T) { }
            column(EntryNo; EntryNo) { }
        }
    }
}

// local object: its own keys, views and triggers are what the test measures
query 99797 "FC Pair Query Code"
{
    OrderBy = ascending(C);

    elements
    {
        dataitem(R; "FC Pair Row")
        {
            column(C; C) { }
            column(EntryNo; EntryNo) { }
        }
    }
}

codeunit 99796 "Filter Collation Pairs"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Spellings(First: Boolean): List of [Text]
    var
        Result: List of [Text];
        Pair: Text;
    begin
        foreach Pair in 'A-B/AB,A''B/AB,A_B/AB,A B/AB,A.B/AB,Strasse/Straße,AE/Æ,OE/Œ,a/á,á/à,Ä1/A1,AB /AB,A.B/A-B,Á-B/ÁB,Á.B/Á-B'.Split(',') do
            if First then
                Result.Add(Pair.Split('/').Get(1))
            else
                Result.Add(Pair.Split('/').Get(2));
        exit(Result);
    end;

    local procedure Check(Observed: Text; Expected: Text)
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('result', Observed);
        Observer.Expect('result', Expected);
        Observer.Verify();
    end;

    // Insert A, then B, as primary key: whether the second Insert succeeds, the key order, whether Get(B) finds a row, the error.
    local procedure TextKeys(var R: Record "FC Pair Text Key"): Text
    var
        Row: Text;
        Result: Text;
        N: Integer;
        Second: Boolean;
    begin
        for N := 1 to Spellings(true).Count() do begin
            R.Reset();
            R.DeleteAll();
            R.K := CopyStr(Spellings(true).Get(N), 1, 20);
            R.Insert();
            R.K := CopyStr(Spellings(false).Get(N), 1, 20);
            Second := R.Insert();
            Row := '';
            if R.FindSet() then
                repeat
                    Row += '|' + R.K;
                until R.Next() = 0;
            if not R.Get(CopyStr(Spellings(false).Get(N), 1, 20)) then
                Row += ' noGetB';
            if not Second then begin
                R.K := CopyStr(Spellings(false).Get(N), 1, 20);
                // Reading the table sends a buffered Insert to the database, inside the asserterror.
                asserterror begin
                    R.Insert();
                    if R.IsEmpty() then;
                end;
                Row += ' ' + GetLastErrorText();
            end;
            Result += Format(N) + Row + '; ';
        end;
        exit(Result);
    end;

    local procedure CodeKeys(var R: Record "FC Pair Code Key"): Text
    var
        Row: Text;
        Result: Text;
        N: Integer;
        Second: Boolean;
    begin
        for N := 1 to Spellings(true).Count() do begin
            R.Reset();
            R.DeleteAll();
            R.K := CopyStr(Spellings(true).Get(N), 1, 20);
            R.Insert();
            R.K := CopyStr(Spellings(false).Get(N), 1, 20);
            Second := R.Insert();
            Row := '';
            if R.FindSet() then
                repeat
                    Row += '|' + R.K;
                until R.Next() = 0;
            if not R.Get(CopyStr(Spellings(false).Get(N), 1, 20)) then
                Row += ' noGetB';
            if not Second then begin
                R.K := CopyStr(Spellings(false).Get(N), 1, 20);
                // Reading the table sends a buffered Insert to the database, inside the asserterror.
                asserterror begin
                    R.Insert();
                    if R.IsEmpty() then;
                end;
                Row += ' ' + GetLastErrorText();
            end;
            Result += Format(N) + Row + '; ';
        end;
        exit(Result);
    end;

    // Insert A, Rename it to B: the stored keys, whether Get(A) still finds the row, the related table field (database only), or the error.
    local procedure TextRenames(var R: Record "FC Pair Text Key"; WithChild: Boolean): Text
    var
        Child: Record "FC Pair Text Child";
        Row: Text;
        Result: Text;
        N: Integer;
    begin
        for N := 1 to Spellings(true).Count() do begin
            R.Reset();
            R.DeleteAll();
            R.K := CopyStr(Spellings(true).Get(N), 1, 20);
            R.Insert();
            if WithChild then begin
                Child.DeleteAll();
                Child.EntryNo := 1;
                Child.Ref := R.K;
                Child.Insert();
            end;
            Row := '';
            if R.Rename(CopyStr(Spellings(false).Get(N), 1, 20)) then begin
                if R.FindSet() then
                    repeat
                        Row += '|' + R.K;
                    until R.Next() = 0;
                if not R.Get(CopyStr(Spellings(true).Get(N), 1, 20)) then
                    Row += ' noGetA';
                if WithChild then begin
                    Child.Get(1);
                    Row += ' child ' + Child.Ref;
                end;
            end else begin
                asserterror R.Rename(CopyStr(Spellings(false).Get(N), 1, 20));
                Row += ' ' + GetLastErrorText();
            end;
            Result += Format(N) + Row + '; ';
        end;
        exit(Result);
    end;

    local procedure CodeRenames(var R: Record "FC Pair Code Key"; WithChild: Boolean): Text
    var
        Child: Record "FC Pair Code Child";
        Row: Text;
        Result: Text;
        N: Integer;
    begin
        for N := 1 to Spellings(true).Count() do begin
            R.Reset();
            R.DeleteAll();
            R.K := CopyStr(Spellings(true).Get(N), 1, 20);
            R.Insert();
            if WithChild then begin
                Child.DeleteAll();
                Child.EntryNo := 1;
                Child.Ref := R.K;
                Child.Insert();
            end;
            Row := '';
            if R.Rename(CopyStr(Spellings(false).Get(N), 1, 20)) then begin
                if R.FindSet() then
                    repeat
                        Row += '|' + R.K;
                    until R.Next() = 0;
                if not R.Get(CopyStr(Spellings(true).Get(N), 1, 20)) then
                    Row += ' noGetA';
                if WithChild then begin
                    Child.Get(1);
                    Row += ' child ' + Child.Ref;
                end;
            end else begin
                asserterror R.Rename(CopyStr(Spellings(false).Get(N), 1, 20));
                Row += ' ' + GetLastErrorText();
            end;
            Result += Format(N) + Row + '; ';
        end;
        exit(Result);
    end;

    local procedure Add(var R: Record "FC Pair Row"; EntryNo: Integer; V: Text)
    begin
        R.Init();
        R.EntryNo := EntryNo;
        R.C := CopyStr(V, 1, 20);
        R.T := CopyStr(V, 1, 20);
        R.Insert();
    end;

    local procedure Values(var R: Record "FC Pair Row"; ForCode: Boolean) Result: Text
    begin
        if R.FindSet() then
            repeat
                if ForCode then
                    Result += '|' + R.C
                else
                    Result += '|' + R.T;
            until R.Next() = 0;
    end;

    // B is inserted first, then A, on a secondary key: the key order, the rows of SetRange(A) and of SetFilter('<>A').
    local procedure Secondary(var R: Record "FC Pair Row"; ForCode: Boolean) Result: Text
    var
        N: Integer;
    begin
        for N := 1 to Spellings(true).Count() do begin
            R.Reset();
            R.DeleteAll();
            Add(R, 1, Spellings(false).Get(N));
            Add(R, 2, Spellings(true).Get(N));
            if ForCode then
                R.SetCurrentKey(C)
            else
                R.SetCurrentKey(T);
            Result += Format(N) + Values(R, ForCode) + ' eq';
            if ForCode then
                R.SetRange(C, CopyStr(Spellings(true).Get(N), 1, 20))
            else
                R.SetRange(T, CopyStr(Spellings(true).Get(N), 1, 20));
            Result += Values(R, ForCode) + ' ne';
            if ForCode then
                R.SetFilter(C, '<>%1', Spellings(true).Get(N))
            else
                R.SetFilter(T, '<>%1', Spellings(true).Get(N));
            Result += Values(R, ForCode) + '; ';
        end;
    end;

    local procedure QueryValues(ForCode: Boolean) Result: Text
    var
        QT: Query "FC Pair Query Text";
        QC: Query "FC Pair Query Code";
    begin
        if ForCode then begin
            QC.Open();
            while QC.Read() do
                Result += '|' + QC.C;
            QC.Close();
        end else begin
            QT.Open();
            while QT.Read() do
                Result += '|' + QT.T;
            QT.Close();
        end;
    end;

    local procedure QueryPairs(ForCode: Boolean) Result: Text
    var
        R: Record "FC Pair Row";
        N: Integer;
    begin
        for N := 1 to Spellings(true).Count() do begin
            R.DeleteAll();
            Add(R, 1, Spellings(false).Get(N));
            Add(R, 2, Spellings(true).Get(N));
            Result += Format(N) + QueryValues(ForCode) + '; ';
        end;
    end;

    local procedure SeedMixed(var R: Record "FC Pair Row"; ForCode: Boolean)
    var
        V: Text;
        N: Integer;
    begin
        R.Reset();
        R.DeleteAll();
        foreach V in 'x ,x,Á-B,ÁB,Ä.B,Ä-B,ÄB,.AB,-AB,AC,AA,A1,A.B,A B,A_B,A''B,A-B,AB'.Split(',') do begin
            N += 1;
            Add(R, N, V);
        end;
        if ForCode then
            R.SetCurrentKey(C)
        else
            R.SetCurrentKey(T);
    end;

    // What the operators = and < answer for (A, B).
    local procedure TextOperators(): Text
    var
        A: Text[20];
        B: Text[20];
        Result: Text;
        N: Integer;
    begin
        for N := 1 to Spellings(true).Count() do begin
            A := CopyStr(Spellings(true).Get(N), 1, 20);
            B := CopyStr(Spellings(false).Get(N), 1, 20);
            Result += Format(N) + ' =' + Format(A = B, 0, 2) + ' <' + Format(A < B, 0, 2) + '; ';
        end;
        exit(Result);
    end;

    local procedure CodeOperators(): Text
    var
        A: Code[20];
        B: Code[20];
        Result: Text;
        N: Integer;
    begin
        for N := 1 to Spellings(true).Count() do begin
            A := CopyStr(Spellings(true).Get(N), 1, 20);
            B := CopyStr(Spellings(false).Get(N), 1, 20);
            Result += Format(N) + ' =' + Format(A = B, 0, 2) + ' <' + Format(A < B, 0, 2) + '; ';
        end;
        exit(Result);
    end;

    local procedure Exists(TableName: Text; K: Text): Text
    begin
        exit(' The record in table ' + TableName + ' already exists. Identification fields and values: K=''' + K + '''');
    end;

    local procedure TextKeysExpected(): Text
    begin
        exit('1|AB|A-B; 2|AB|A''B; 3|A_B|AB; 4|A B|AB; 5|A.B|AB; 6|Strasse' + Exists('FC Pair Text Key', 'Straße') +
            '; 7|AE' + Exists('FC Pair Text Key', 'Æ') + '; 8|OE' + Exists('FC Pair Text Key', 'Œ') +
            '; 9|a|á; 10|á|à; 11|A1|Ä1; 12|AB ' + Exists('FC Pair Text Key', 'AB') + '; 13|A.B|A-B; 14|ÁB|Á-B; 15|Á.B|Á-B; ');
    end;

    local procedure CodeKeysExpected(): Text
    begin
        exit('1|AB|A-B; 2|AB|A''B; 3|A_B|AB; 4|A B|AB; 5|A.B|AB; 6|STRAßE|STRASSE; 7|AE' + Exists('FC Pair Code Key', 'Æ') +
            '; 8|OE' + Exists('FC Pair Code Key', 'Œ') +
            '; 9|A|Á; 10|Á|À; 11|A1|Ä1; 12|AB' + Exists('FC Pair Code Key', 'AB') + '; 13|A.B|A-B; 14|ÁB|Á-B; 15|Á.B|Á-B; ');
    end;

    local procedure TextSecondaryExpected(): Text
    begin
        exit('1|AB|A-B eq|A-B ne|AB; 2|AB|A''B eq|A''B ne|AB; 3|A_B|AB eq|A_B ne|AB; 4|A B|AB eq|A B ne|AB; 5|A.B|AB eq|A.B ne|AB; ' +
            '6|Straße|Strasse eq|Straße|Strasse ne; 7|Æ|AE eq|Æ|AE ne; 8|Œ|OE eq|Œ|OE ne; 9|a|á eq|a ne|á; 10|á|à eq|á ne|à; ' +
            '11|A1|Ä1 eq|Ä1 ne|A1; 12|AB|AB  eq|AB|AB  ne; 13|A.B|A-B eq|A.B ne|A-B; 14|ÁB|Á-B eq|Á-B ne|ÁB; 15|Á.B|Á-B eq|Á.B ne|Á-B; ');
    end;

    local procedure CodeSecondaryExpected(): Text
    begin
        exit('1|AB|A-B eq|A-B ne|AB; 2|AB|A''B eq|A''B ne|AB; 3|A_B|AB eq|A_B ne|AB; 4|A B|AB eq|A B ne|AB; 5|A.B|AB eq|A.B ne|AB; ' +
            '6|STRAßE|STRASSE eq|STRASSE ne|STRAßE; 7|Æ|AE eq|Æ|AE ne; 8|Œ|OE eq|Œ|OE ne; 9|A|Á eq|A ne|Á; 10|Á|À eq|Á ne|À; ' +
            '11|A1|Ä1 eq|Ä1 ne|A1; 12|AB|AB eq|AB|AB ne; 13|A.B|A-B eq|A.B ne|A-B; 14|ÁB|Á-B eq|Á-B ne|ÁB; 15|Á.B|Á-B eq|Á.B ne|Á-B; ');
    end;

    [Test]
    procedure TextPrimaryKeyPairs()
    var
        R: Record "FC Pair Text Key";
    begin
        Check(TextKeys(R), TextKeysExpected());
    end;

    [Test]
    procedure CodePrimaryKeyPairs()
    var
        R: Record "FC Pair Code Key";
    begin
        Check(CodeKeys(R), CodeKeysExpected());
    end;

    [Test]
    procedure TemporaryTextPrimaryKeyPairs()
    var
        R: Record "FC Pair Text Key" temporary;
    begin
        Check(TextKeys(R), TextKeysExpected());
    end;

    [Test]
    procedure TemporaryCodePrimaryKeyPairs()
    var
        R: Record "FC Pair Code Key" temporary;
    begin
        Check(CodeKeys(R), CodeKeysExpected());
    end;

    [Test]
    procedure TextRenamePairs()
    var
        R: Record "FC Pair Text Key";
    begin
        Check(TextRenames(R, true),
            '1|AB noGetA child AB; 2|AB noGetA child AB; 3|AB noGetA child AB; 4|AB noGetA child AB; 5|AB noGetA child AB; ' +
            '6|Straße child Straße; 7|Æ child Æ; 8|Œ child Œ; 9|á noGetA child á; 10|à noGetA child à; 11|A1 noGetA child A1; ' +
            '12|AB child AB; 13|A-B noGetA child A-B; 14|ÁB noGetA child ÁB; 15|Á-B noGetA child Á-B; ');
    end;

    [Test]
    procedure CodeRenamePairs()
    var
        R: Record "FC Pair Code Key";
    begin
        Check(CodeRenames(R, true),
            '1|AB noGetA child AB; 2|AB noGetA child AB; 3|AB noGetA child AB; 4|AB noGetA child AB; 5|AB noGetA child AB; ' +
            '6|STRAßE noGetA child STRAßE; 7|Æ child Æ; 8|Œ child Œ; 9|Á noGetA child Á; 10|À noGetA child À; 11|A1 noGetA child A1; ' +
            '12|AB child AB; 13|A-B noGetA child A-B; 14|ÁB noGetA child ÁB; 15|Á-B noGetA child Á-B; ');
    end;

    [Test]
    procedure TemporaryTextRenamePairs()
    var
        R: Record "FC Pair Text Key" temporary;
    begin
        Check(TextRenames(R, false),
            '1|AB noGetA; 2|AB noGetA; 3|AB noGetA; 4|AB noGetA; 5|AB noGetA; 6|Straße; 7|Æ; 8|Œ; 9|á noGetA; 10|à noGetA; ' +
            '11|A1 noGetA; 12|AB; 13|A-B noGetA; 14|ÁB noGetA; 15|Á-B noGetA; ');
    end;

    [Test]
    procedure TemporaryCodeRenamePairs()
    var
        R: Record "FC Pair Code Key" temporary;
    begin
        Check(CodeRenames(R, false),
            '1|AB noGetA; 2|AB noGetA; 3|AB noGetA; 4|AB noGetA; 5|AB noGetA; 6|STRAßE noGetA; 7|Æ; 8|Œ; 9|Á noGetA; 10|À noGetA; ' +
            '11|A1 noGetA; 12|AB; 13|A-B noGetA; 14|ÁB noGetA; 15|Á-B noGetA; ');
    end;

    [Test]
    procedure TextSecondaryKeyPairs()
    var
        R: Record "FC Pair Row";
    begin
        Check(Secondary(R, false), TextSecondaryExpected());
    end;

    [Test]
    procedure CodeSecondaryKeyPairs()
    var
        R: Record "FC Pair Row";
    begin
        Check(Secondary(R, true), CodeSecondaryExpected());
    end;

    [Test]
    procedure TemporaryTextSecondaryKeyPairs()
    var
        R: Record "FC Pair Row" temporary;
    begin
        Check(Secondary(R, false), TextSecondaryExpected());
    end;

    [Test]
    procedure TemporaryCodeSecondaryKeyPairs()
    var
        R: Record "FC Pair Row" temporary;
    begin
        Check(Secondary(R, true), CodeSecondaryExpected());
    end;

    [Test]
    procedure TextQueryPairs()
    begin
        Check(QueryPairs(false),
            '1|AB|A-B; 2|AB|A''B; 3|A_B|AB; 4|A B|AB; 5|A.B|AB; 6|Straße|Strasse; 7|Æ|AE; 8|Œ|OE; 9|a|á; 10|á|à; 11|A1|Ä1; ' +
            '12|AB|AB ; 13|A.B|A-B; 14|ÁB|Á-B; 15|Á.B|Á-B; ');
    end;

    [Test]
    procedure CodeQueryPairs()
    begin
        Check(QueryPairs(true),
            '1|AB|A-B; 2|AB|A''B; 3|A_B|AB; 4|A B|AB; 5|A.B|AB; 6|STRAßE|STRASSE; 7|Æ|AE; 8|Œ|OE; 9|A|Á; 10|Á|À; 11|A1|Ä1; ' +
            '12|AB|AB; 13|A.B|A-B; 14|ÁB|Á-B; 15|Á.B|Á-B; ');
    end;

    [Test]
    procedure TextMixedKeyAndQueryOrder()
    var
        R: Record "FC Pair Row";
        Temp: Record "FC Pair Row" temporary;
        Result: Text;
    begin
        SeedMixed(Temp, false);
        SeedMixed(R, false);
        Result := 'key' + Values(R, false) + ' query' + QueryValues(false) + ' temporary' + Values(Temp, false);
        Check(Result,
            'key|.AB|A B|A.B|Ä.B|A_B|A1|AA|AB|-AB|A''B|A-B|ÁB|Á-B|ÄB|Ä-B|AC|x |x' +
            ' query|.AB|A B|A.B|Ä.B|A_B|A1|AA|AB|-AB|A''B|A-B|ÁB|Á-B|ÄB|Ä-B|AC|x |x' +
            ' temporary|.AB|A B|A.B|Ä.B|A_B|A1|AA|AB|A''B|A-B|-AB|ÁB|Á-B|ÄB|Ä-B|AC|x |x');
    end;

    [Test]
    procedure CodeMixedKeyAndQueryOrder()
    var
        R: Record "FC Pair Row";
        Temp: Record "FC Pair Row" temporary;
        Result: Text;
    begin
        SeedMixed(Temp, true);
        SeedMixed(R, true);
        Result := 'key' + Values(R, true) + ' query' + QueryValues(true) + ' temporary' + Values(Temp, true);
        Check(Result,
            'key|.AB|A B|A.B|Ä.B|A_B|A1|AA|AB|-AB|A''B|A-B|ÁB|Á-B|ÄB|Ä-B|AC|X|X' +
            ' query|.AB|A B|A.B|Ä.B|A_B|A1|AA|AB|-AB|A''B|A-B|ÁB|Á-B|ÄB|Ä-B|AC|X|X' +
            ' temporary|.AB|A B|A.B|Ä.B|A_B|A1|AA|AB|A''B|A-B|-AB|ÁB|Á-B|ÄB|Ä-B|AC|X|X');
    end;

    [Test]
    procedure TextOperatorPairs()
    begin
        Check(TextOperators(),
            '1 =0 <1; 2 =0 <1; 3 =0 <1; 4 =0 <1; 5 =0 <1; 6 =0 <1; 7 =0 <1; 8 =0 <1; 9 =0 <1; 10 =0 <1; 11 =0 <0; 12 =0 <0; ' +
            '13 =0 <0; 14 =0 <1; 15 =0 <0; ');
    end;

    [Test]
    procedure CodeOperatorPairs()
    begin
        Check(CodeOperators(),
            '1 =0 <1; 2 =0 <1; 3 =0 <1; 4 =0 <1; 5 =0 <1; 6 =0 <1; 7 =0 <1; 8 =0 <1; 9 =0 <1; 10 =0 <1; 11 =0 <0; 12 =1 <0; ' +
            '13 =0 <0; 14 =0 <1; 15 =0 <0; ');
    end;
}
