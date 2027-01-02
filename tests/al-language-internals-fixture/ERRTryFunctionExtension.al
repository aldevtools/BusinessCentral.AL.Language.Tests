// Fixture of tests/al-language/errors/tryfunction/TryFunctionInExtension.al and of must-not-compile 6407: try functions that
// a table and its extension in another app declare. This app lets the main test app see its internal procedures.
table 61042 "ERR TryFx Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Input; Integer) { }
    }
    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

tableextension 61042 "ERR TryFx Row Ext" extends "ERR TryFx Row"
{
    [TryFunction]
    local procedure TryFixtureLocal()
    begin
        if Input < 0 then
            Error('fixture local %1', Input);
    end;

    [TryFunction]
    internal procedure TryFixtureInternal()
    begin
        if Input < 0 then
            Error('fixture internal %1', Input);
    end;

    [TryFunction]
    protected procedure TryFixtureProtected()
    begin
        if Input < 0 then
            Error('fixture protected %1', Input);
    end;

    [TryFunction]
    procedure TryFixturePublic()
    begin
        if Input < 0 then
            Error('fixture public %1', Input);
    end;
}
