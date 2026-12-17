// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-consistent-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/codeunit/codeunit-run-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/attributes/devenv-commitbehavior-attribute
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 82134-82143 (GRN Doc, GRN Other, GRN Third, GRN Mode, GRN Inner Rec,
//   GRN Inner, GRN Outer Ignore, GRN Outer Error, GRN Outer Plain, GRN Tests)
// Probe: from a partner suite (al-runner issue 6924). A document check codeunit (SingleInstance, TableNo = the document header) is
//   run guarded by its caller (Ok := Check.Run(Header)). Its OnRun calls a local [CommitBehavior(CommitBehavior::Ignore)] procedure
//   that runs a posting preview guarded with the header as record argument (Valid := Post.Run(Header), the posting codeunit a
//   global of the check codeunit). The cells use no preview code: the nested codeunit only marks tables with Consistent(false)
//   (the header table through its own variable, or other tables) and ends with Error(''), as the preview posting ends; the
//   check codeunit then ends with Error(text) or Error('').
//   The nested shape measured so far (GRCMode.Codeunit.al, Preview_OuterGuardedRun_InnerStartsStateAndFails) has no record
//   argument and a CommitBehavior::Error procedure; GRRMode.Codeunit.al lists nested runs with a record argument as not measured.
// Area: a guarded run (Var.Run(Doc)) of an outer SingleInstance codeunit with TableNo, which nests a second guarded run in a local
//   procedure; the matrix (3 x 4 x 3 = 36 cells, Nested_<Behavior>_<Nested>_<OuterEnd>):
//   - Behavior, the CommitBehavior of that local procedure: Ignore, Error, Plain (no attribute);
//   - Nested, the nested run and what it marks: NoArg_Other (GRN Inner, Run(), marks GRN Other), Rec_DocTable (GRN Inner Rec,
//     Run(Doc), marks GRN Doc through its own global variable, not through the argument), Rec_Other (Run(Doc), marks GRN Other),
//     Rec_OtherTwo (Run(Doc), marks GRN Other, then GRN Third); the nested run inserts one row in each table it marks, marks it
//     after the insert and ends with Error('');
//   - OuterEnd, how the outer OnRun ends after the nested run: ErrEmpty (Error('')), ErrText (Error('check failed')), Ends.
//   Each cell reads the return value of the outer run, its last error (text and code), the log the outer codeunit wrote right
//   after the nested run (its return value, last error code and text), whether a Commit in the caller raises, and the durable rows.
// Result: measured on 27.5, 28.5 and 29.0, identical on all three for all 36 cells: the nested run returns No with last error
//   code Dialog and an empty text, its rows are rolled back and its Consistent(false) marks are dropped with it (shown by the
//   caller's Commit not raising: no cell reads a mark inside the outer codeunit after the nested run); the outer
//   run then returns No with its own error (code Dialog, text empty or check failed), Yes for Ends; a Commit in the caller
//   does not raise; only the doc row of the setup is durable. CommitBehavior (Ignore, Error, none), the record argument and
//   the marked table (the run's own table, another table, two tables) change nothing.
// Not measured: other call forms of either run (Codeunit.Run(Id, Rec), Codeunit.Run(Id)); a Commit or a write in the outer
//   codeunit before or after the nested run; marks the caller or the outer codeunit set; a nested run that ends normally with a
//   mark held; a nested run that marks through its record argument; a read of the marks inside the outer codeunit after the
//   nested run; a caller that does not commit after the run.
// local object: the tests must commit (a guarded Codeunit.Run commits), and the codeunits are the code under test.
// BC versions: 27.5, 28.5, 29.0

table 82134 "GRN Doc"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { AutoIncrement = true; }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 82135 "GRN Other"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { AutoIncrement = true; }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 82136 "GRN Third"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { AutoIncrement = true; }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

// The cell's nested run and outer end, and the log the outer codeunit writes (kept in memory: a failed run rolls back table rows).
codeunit 82137 "GRN Mode"
{
    SingleInstance = true;

    var
        NestedKind: Text;
        EndKind: Text;
        LogText: Text;

    procedure Set(NewNested: Text; NewEnd: Text)
    begin
        NestedKind := NewNested;
        EndKind := NewEnd;
        LogText := '';
    end;

    procedure Nested(): Text
    begin
        exit(NestedKind);
    end;

    procedure OuterEnd(): Text
    begin
        exit(EndKind);
    end;

    procedure Add(Line: Text)
    begin
        LogText += Line + ';';
    end;

    procedure Log(): Text
    begin
        exit(LogText);
    end;
}

// The nested run with a record argument (the posting codeunit's shape): marks through its own variables, then Error('').
codeunit 82138 "GRN Inner Rec"
{
    TableNo = "GRN Doc";

    trigger OnRun()
    var
        Mode: Codeunit "GRN Mode";
    begin
        case Mode.Nested() of
            'Rec_DocTable':
                MarkDoc();
            'Rec_Other':
                MarkOther();
            'Rec_OtherTwo':
                begin
                    MarkOther();
                    MarkThird();
                end;
        end;
        Error('');
    end;

    var
        DocMarker: Record "GRN Doc";

    local procedure MarkDoc()
    begin
        DocMarker.Init();
        DocMarker.Id := 0;
        DocMarker.Name := 'nested';
        DocMarker.Insert();
        DocMarker.Consistent(false);
    end;

    local procedure MarkOther()
    var
        Other: Record "GRN Other";
    begin
        Other.Init();
        Other.Id := 0;
        Other.Name := 'nested';
        Other.Insert();
        Other.Consistent(false);
    end;

    local procedure MarkThird()
    var
        Third: Record "GRN Third";
    begin
        Third.Init();
        Third.Id := 0;
        Third.Name := 'nested';
        Third.Insert();
        Third.Consistent(false);
    end;
}

// The nested run without a record argument: marks GRN Other, then Error('').
codeunit 82139 "GRN Inner"
{
    trigger OnRun()
    var
        Other: Record "GRN Other";
    begin
        Other.Init();
        Other.Id := 0;
        Other.Name := 'nested';
        Other.Insert();
        Other.Consistent(false);
        Error('');
    end;
}

// The check codeunit: the nested run in a local procedure with [CommitBehavior(CommitBehavior::Ignore)], then the cell's end.
codeunit 82140 "GRN Outer Ignore"
{
    SingleInstance = true;
    TableNo = "GRN Doc";

    trigger OnRun()
    var
        Mode: Codeunit "GRN Mode";
    begin
        RunNested(Rec);
        case Mode.OuterEnd() of
            'ErrEmpty':
                Error('');
            'ErrText':
                Error('check failed');
        end;
    end;

    var
        InnerRec: Codeunit "GRN Inner Rec";
        Inner: Codeunit "GRN Inner";

    [CommitBehavior(CommitBehavior::Ignore)]
    local procedure RunNested(var Doc: Record "GRN Doc")
    var
        Mode: Codeunit "GRN Mode";
        Ok: Boolean;
    begin
        ClearLastError();
        if Mode.Nested() = 'NoArg_Other' then
            Ok := Inner.Run()
        else
            Ok := InnerRec.Run(Doc);
        Mode.Add('nested=' + Format(Ok) + ' code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
    end;
}

// The check codeunit: the nested run in a local procedure with [CommitBehavior(CommitBehavior::Error)], then the cell's end.
codeunit 82141 "GRN Outer Error"
{
    SingleInstance = true;
    TableNo = "GRN Doc";

    trigger OnRun()
    var
        Mode: Codeunit "GRN Mode";
    begin
        RunNested(Rec);
        case Mode.OuterEnd() of
            'ErrEmpty':
                Error('');
            'ErrText':
                Error('check failed');
        end;
    end;

    var
        InnerRec: Codeunit "GRN Inner Rec";
        Inner: Codeunit "GRN Inner";

    [CommitBehavior(CommitBehavior::Error)]
    local procedure RunNested(var Doc: Record "GRN Doc")
    var
        Mode: Codeunit "GRN Mode";
        Ok: Boolean;
    begin
        ClearLastError();
        if Mode.Nested() = 'NoArg_Other' then
            Ok := Inner.Run()
        else
            Ok := InnerRec.Run(Doc);
        Mode.Add('nested=' + Format(Ok) + ' code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
    end;
}

// The check codeunit: the nested run in a local procedure without a CommitBehavior attribute, then the cell's end.
codeunit 82142 "GRN Outer Plain"
{
    SingleInstance = true;
    TableNo = "GRN Doc";

    trigger OnRun()
    var
        Mode: Codeunit "GRN Mode";
    begin
        RunNested(Rec);
        case Mode.OuterEnd() of
            'ErrEmpty':
                Error('');
            'ErrText':
                Error('check failed');
        end;
    end;

    var
        InnerRec: Codeunit "GRN Inner Rec";
        Inner: Codeunit "GRN Inner";

    local procedure RunNested(var Doc: Record "GRN Doc")
    var
        Mode: Codeunit "GRN Mode";
        Ok: Boolean;
    begin
        ClearLastError();
        if Mode.Nested() = 'NoArg_Other' then
            Ok := Inner.Run()
        else
            Ok := InnerRec.Run(Doc);
        Mode.Add('nested=' + Format(Ok) + ' code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
    end;
}

codeunit 82143 "GRN Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Initialize(Nested: Text; OuterEnd: Text)
    var
        Doc: Record "GRN Doc";
        Other: Record "GRN Other";
        Third: Record "GRN Third";
        Mode: Codeunit "GRN Mode";
    begin
        Doc.Consistent(true);
        Other.Consistent(true);
        Third.Consistent(true);
        Doc.DeleteAll();
        Other.DeleteAll();
        Third.DeleteAll();
        Doc.Init();
        Doc.Id := 0;
        Doc.Name := 'doc';
        Doc.Insert();
        Commit();
        ClearLastError();
        Mode.Set(Nested, OuterEnd);
    end;

    local procedure Rows(): Text
    var
        Doc: Record "GRN Doc";
        Other: Record "GRN Other";
        Third: Record "GRN Third";
        Names: Text;
    begin
        if Doc.FindSet() then
            repeat
                Names += Doc.Name + ';';
            until Doc.Next() = 0;
        exit('doc=[' + Names + '] other=' + Format(Other.Count()) + ' third=' + Format(Third.Count()));
    end;

    // The rows a commit made durable: an unrelated error undoes every write since the last commit.
    local procedure DurableRows(): Text
    begin
        asserterror Error('unrelated');
        ClearLastError();
        exit(Rows());
    end;

    local procedure Cell(Behavior: Text; var Observer: Codeunit "Probe Observer")
    var
        Doc: Record "GRN Doc";
        OuterIgnore: Codeunit "GRN Outer Ignore";
        OuterError: Codeunit "GRN Outer Error";
        OuterPlain: Codeunit "GRN Outer Plain";
        Mode: Codeunit "GRN Mode";
        Ok: Boolean;
    begin
        Doc.FindFirst();
        case Behavior of
            'Ignore':
                Ok := OuterIgnore.Run(Doc);
            'Error':
                Ok := OuterError.Run(Doc);
            'Plain':
                Ok := OuterPlain.Run(Doc);
        end;
        Observer.Observe('outer run', Format(Ok));
        Observer.ObserveError('last error');
        Observer.Observe('log', Mode.Log());
        Commit();
        Observer.Observe('commit', 'done');
        Observer.Observe('durable rows', DurableRows());
    end;

    [Test]
    procedure Nested_Ignore_NoArg_Other_ErrEmpty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('NoArg_Other', 'ErrEmpty');
        Cell('Ignore', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=0 third=0');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Ignore_NoArg_Other_ErrText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('NoArg_Other', 'ErrText');
        Cell('Ignore', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', 'check failed');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=0 third=0');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Ignore_NoArg_Other_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('NoArg_Other', 'Ends');
        Cell('Ignore', Observer);
        Observer.Expect('outer run', 'Yes');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=0 third=0');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Ignore_Rec_DocTable_ErrEmpty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Rec_DocTable', 'ErrEmpty');
        Cell('Ignore', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=0 third=0');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Ignore_Rec_DocTable_ErrText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Rec_DocTable', 'ErrText');
        Cell('Ignore', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', 'check failed');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=0 third=0');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Ignore_Rec_DocTable_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Rec_DocTable', 'Ends');
        Cell('Ignore', Observer);
        Observer.Expect('outer run', 'Yes');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=0 third=0');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Ignore_Rec_Other_ErrEmpty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Rec_Other', 'ErrEmpty');
        Cell('Ignore', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=0 third=0');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Ignore_Rec_Other_ErrText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Rec_Other', 'ErrText');
        Cell('Ignore', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', 'check failed');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=0 third=0');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Ignore_Rec_Other_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Rec_Other', 'Ends');
        Cell('Ignore', Observer);
        Observer.Expect('outer run', 'Yes');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=0 third=0');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Ignore_Rec_OtherTwo_ErrEmpty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Rec_OtherTwo', 'ErrEmpty');
        Cell('Ignore', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=0 third=0');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Ignore_Rec_OtherTwo_ErrText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Rec_OtherTwo', 'ErrText');
        Cell('Ignore', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', 'check failed');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=0 third=0');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Ignore_Rec_OtherTwo_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Rec_OtherTwo', 'Ends');
        Cell('Ignore', Observer);
        Observer.Expect('outer run', 'Yes');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=0 third=0');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Error_NoArg_Other_ErrEmpty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('NoArg_Other', 'ErrEmpty');
        Cell('Error', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=0 third=0');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Error_NoArg_Other_ErrText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('NoArg_Other', 'ErrText');
        Cell('Error', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', 'check failed');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=0 third=0');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Error_NoArg_Other_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('NoArg_Other', 'Ends');
        Cell('Error', Observer);
        Observer.Expect('outer run', 'Yes');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=0 third=0');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Error_Rec_DocTable_ErrEmpty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Rec_DocTable', 'ErrEmpty');
        Cell('Error', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=0 third=0');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Error_Rec_DocTable_ErrText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Rec_DocTable', 'ErrText');
        Cell('Error', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', 'check failed');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=0 third=0');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Error_Rec_DocTable_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Rec_DocTable', 'Ends');
        Cell('Error', Observer);
        Observer.Expect('outer run', 'Yes');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=0 third=0');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Error_Rec_Other_ErrEmpty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Rec_Other', 'ErrEmpty');
        Cell('Error', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=0 third=0');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Error_Rec_Other_ErrText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Rec_Other', 'ErrText');
        Cell('Error', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', 'check failed');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=0 third=0');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Error_Rec_Other_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Rec_Other', 'Ends');
        Cell('Error', Observer);
        Observer.Expect('outer run', 'Yes');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=0 third=0');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Error_Rec_OtherTwo_ErrEmpty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Rec_OtherTwo', 'ErrEmpty');
        Cell('Error', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=0 third=0');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Error_Rec_OtherTwo_ErrText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Rec_OtherTwo', 'ErrText');
        Cell('Error', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', 'check failed');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=0 third=0');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Error_Rec_OtherTwo_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Rec_OtherTwo', 'Ends');
        Cell('Error', Observer);
        Observer.Expect('outer run', 'Yes');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=0 third=0');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Plain_NoArg_Other_ErrEmpty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('NoArg_Other', 'ErrEmpty');
        Cell('Plain', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=0 third=0');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Plain_NoArg_Other_ErrText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('NoArg_Other', 'ErrText');
        Cell('Plain', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', 'check failed');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=0 third=0');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Plain_NoArg_Other_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('NoArg_Other', 'Ends');
        Cell('Plain', Observer);
        Observer.Expect('outer run', 'Yes');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=0 third=0');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Plain_Rec_DocTable_ErrEmpty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Rec_DocTable', 'ErrEmpty');
        Cell('Plain', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=0 third=0');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Plain_Rec_DocTable_ErrText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Rec_DocTable', 'ErrText');
        Cell('Plain', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', 'check failed');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=0 third=0');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Plain_Rec_DocTable_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Rec_DocTable', 'Ends');
        Cell('Plain', Observer);
        Observer.Expect('outer run', 'Yes');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=0 third=0');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Plain_Rec_Other_ErrEmpty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Rec_Other', 'ErrEmpty');
        Cell('Plain', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=0 third=0');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Plain_Rec_Other_ErrText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Rec_Other', 'ErrText');
        Cell('Plain', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', 'check failed');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=0 third=0');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Plain_Rec_Other_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Rec_Other', 'Ends');
        Cell('Plain', Observer);
        Observer.Expect('outer run', 'Yes');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=0 third=0');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Plain_Rec_OtherTwo_ErrEmpty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Rec_OtherTwo', 'ErrEmpty');
        Cell('Plain', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=0 third=0');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Plain_Rec_OtherTwo_ErrText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Rec_OtherTwo', 'ErrText');
        Cell('Plain', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', 'check failed');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=0 third=0');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Plain_Rec_OtherTwo_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Rec_OtherTwo', 'Ends');
        Cell('Plain', Observer);
        Observer.Expect('outer run', 'Yes');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=0 third=0');
        Observer.Verify();
    end;
}
