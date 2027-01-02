// @expect AL0161 | 'TryFixtureInternal()' is inaccessible due to its protection level
// @expect AL0118 | The name 'TryFixtureLocal' does not exist in the current context
// @depends AL Internals Test Fixture
// A table extension assigns the result of an internal and of a local [TryFunction] of an extension in another app that does not show it its internal procedures. Protected and public ones compile: tests/al-language/errors/tryfunction/TryFunctionInExtension.al.
tableextension 50000 "MNC Other App Ext" extends "ERR TryFx Row"
{
    procedure Assign()
    var
        Result: Boolean;
    begin
        Result := TryFixtureInternal();
        Result := TryFixtureLocal();
    end;
}
