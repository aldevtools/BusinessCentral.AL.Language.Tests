// The shared trace: one ordered list of text lines that a test codeunit fills from its fixtures and reads back. It replaces the
// private SingleInstance log codeunits and log tables of single test codeunits (CONTRIBUTING.md, "Object consolidation").
// It keeps the lines in memory, so they survive an asserterror (a rolled-back table row would not). WriteTable(true) also writes
// every line to table "SH Trace Entry", for a test that asserts the rollback itself or reads the lines from another session.
// A test calls Reset() first: the instance lives as long as the session and every test codeunit of the session shares it.
// singleinstance-shared-on-purpose: the trace is one fixture for every test codeunit that uses it; each test calls Reset() first.
codeunit 53001 "SH Trace"
{
    SingleInstance = true;

    var
        Lines: List of [Text];
        Answers: Dictionary of [Text, Boolean];
        AlsoToTable: Boolean;

    procedure Reset()
    var
        Entry: Record "SH Trace Entry";
    begin
        Clear(Lines);
        Clear(Answers);
        if AlsoToTable then
            Entry.DeleteAll();
        AlsoToTable := false;
    end;

    procedure WriteTable(On: Boolean)
    begin
        AlsoToTable := On;
    end;

    procedure Add(Line: Text)
    var
        Entry: Record "SH Trace Entry";
    begin
        Lines.Add(Line);
        if AlsoToTable then begin
            Entry.Line := CopyStr(Line, 1, MaxStrLen(Entry.Line));
            Entry.Insert();
        end;
    end;

    procedure SetAnswer(Name: Text; Value: Boolean)
    begin
        Answers.Set(Name, Value);
    end;

    procedure Answer(Name: Text): Boolean
    begin
        if Answers.ContainsKey(Name) then
            exit(Answers.Get(Name));
        exit(true);
    end;

    /// The lines joined as 'a;b;c;' (every line ends with a semicolon).
    procedure Joined() Result: Text
    var
        Line: Text;
    begin
        foreach Line in Lines do
            Result += Line + ';';
    end;

    procedure Count(): Integer
    begin
        exit(Lines.Count());
    end;

    /// The line at Index (1-based).
    procedure Get(Index: Integer): Text
    begin
        exit(Lines.Get(Index));
    end;

    /// The lines as Joined(), then the trace is emptied (the answers stay).
    procedure Take() Result: Text
    begin
        Result := Joined();
        Clear(Lines);
    end;
}

table 53001 "SH Trace Entry"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Seq; Integer) { AutoIncrement = true; }
        field(2; Line; Text[250]) { }
    }

    keys
    {
        key(PK; Seq) { Clustered = true; }
    }
}
