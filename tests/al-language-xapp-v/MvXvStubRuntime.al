// Cross-app fixture V depends on fixture B only (B holds the Moved stub of fixture A's table 95846, MvXbNsStub.al, and does not
// propagate A). These codeunits use the stub by its namespace-qualified name, which compiles from an app on B only and binds the
// stub (must-not-compile cases 4133, 4134). The main test app runs them by id and reads table 95846 through A's live table
// (MvMovedStubShapes.al, al-runner PR 10276, review round 3). The rows they write tell what such a Record reads and writes at run time.
// local object: the run time of a Record bound to a Moved stub is under test.
namespace ALLanguage.MovedProbe;

codeunit 95860 "LT MV XV Stub Insert"
{
    trigger OnRun()
    var
        Row: Record ALLanguage.MovedProbe."LT MV XA Ns Row";
    begin
        Row.Init();
        Row.Id := 1;
        Row.Name := 'from V';
        Row.Insert();
        Row.Reset();
        Row.Init();
        Row.Id := 2;
        Row.Name := CopyStr('count=' + Format(Row.Count()), 1, 30);
        Row.Insert();
    end;
}

codeunit 95861 "LT MV XV Stub Get"
{
    trigger OnRun()
    var
        Row: Record ALLanguage.MovedProbe."LT MV XA Ns Row";
        Found: Boolean;
        Seen: Text;
    begin
        Found := Row.Get(10);
        Seen := Row.Name;
        Row.Init();
        Row.Id := 11;
        Row.Name := CopyStr('get=' + Format(Found) + ':' + Seen, 1, 30);
        Row.Insert();
    end;
}

codeunit 95862 "LT MV XV Stub Field"
{
    trigger OnRun()
    var
        Row: Record ALLanguage.MovedProbe."LT MV XA Ns Row";
        Row2: Record ALLanguage.MovedProbe."LT MV XA Ns Row";
        Stored: Text;
    begin
        Row.Init();
        Row.Id := 20;
        Row."Stub Note" := 'note';
        Row.Name := CopyStr('mem=' + Row."Stub Note", 1, 30);
        Row.Insert();
        Row2.Get(20);
        Stored := Row2."Stub Note";
        Row2.Init();
        Row2.Id := 21;
        Row2.Name := CopyStr('db=' + Stored, 1, 30);
        Row2.Insert();
    end;
}
