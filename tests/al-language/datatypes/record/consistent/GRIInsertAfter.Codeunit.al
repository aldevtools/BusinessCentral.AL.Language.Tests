// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-consistent-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/codeunit/codeunit-run-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/attributes/devenv-commitbehavior-attribute
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 89277-89285
// Probe: al-runner issue 6924; observed first, then asserted, measured on BC 27.5, 28.5 and 29.0 (the same on all three). Follows GRNMode.Codeunit.al:
//   the same nested guarded run that marks tables with Consistent(false) and ends with Error(''), here followed by a WRITE of the outer
//   codeunit: after the nested run dropped, the outer OnRun inserts one row, then ends.
// Area: matrix of 36 cells, Nested_<Behavior>_<Nested>_<OuterEnd>_Insert<Target>:
//   - Behavior, the CommitBehavior of the local procedure that holds the nested run: Ignore, Plain (no attribute);
//   - Nested: NoArg_Other (Run(), marks CGI Other), Rec_DocTable (Run(Doc), marks the header table through its own variable), Rec_Other
//     (Run(Doc), marks the other table); the nested run inserts a row, marks the table after the insert and ends with Error('');
//   - OuterEnd: ErrEmpty (Error('')), ErrText (Error('check failed')), Ends (normal end);
//   - Target of the outer insert: Same (the table the nested run marked) or Untouched (a third table).
//   Each cell reads the outer return value, its last error, the log, the rows right after the run, and the durable rows after a Commit
//   and an unrelated error.
// Result: the nested run returns No with last error code Dialog and an empty text, and its rows and marks are gone; the outer insert
//   after it raises no error, in the marked table and in the untouched one. The outer run returns No when it ends with an error (its own
//   text; code Dialog) and its inserted row is rolled back with it; it returns Yes when it ends normally and the inserted row is durable.
//   Behavior, nested kind and target table change nothing.
// BC versions: 27, 28, 29

table 89277 "CGI Doc"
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

table 89278 "CGI Other"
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

table 89279 "CGI Third"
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

codeunit 89280 "CGI Mode"
{
    SingleInstance = true;

    var
        NestedKind: Text;
        EndKind: Text;
        TargetKind: Text;
        LogText: Text;

    procedure Set(NewNested: Text; NewEnd: Text; NewTarget: Text)
    begin
        NestedKind := NewNested;
        EndKind := NewEnd;
        TargetKind := NewTarget;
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

    procedure Target(): Text
    begin
        exit(TargetKind);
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

codeunit 89281 "CGI Inner Rec"
{
    TableNo = "CGI Doc";

    trigger OnRun()
    var
        Mode: Codeunit "CGI Mode";
    begin
        case Mode.Nested() of
            'Rec_DocTable':
                MarkDoc();
            'Rec_Other':
                MarkOther();
        end;
        Error('');
    end;

    var
        DocMarker: Record "CGI Doc";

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
        Other: Record "CGI Other";
    begin
        Other.Init();
        Other.Id := 0;
        Other.Name := 'nested';
        Other.Insert();
        Other.Consistent(false);
    end;
}

codeunit 89282 "CGI Inner"
{
    trigger OnRun()
    var
        Other: Record "CGI Other";
    begin
        Other.Init();
        Other.Id := 0;
        Other.Name := 'nested';
        Other.Insert();
        Other.Consistent(false);
        Error('');
    end;
}

codeunit 89283 "CGI Outer Ignore"
{
    SingleInstance = true;
    TableNo = "CGI Doc";

    trigger OnRun()
    var
        Mode: Codeunit "CGI Mode";
    begin
        RunNested(Rec);
        InsertAfter();
        case Mode.OuterEnd() of
            'ErrEmpty':
                Error('');
            'ErrText':
                Error('check failed');
        end;
    end;

    var
        InnerRec: Codeunit "CGI Inner Rec";
        Inner: Codeunit "CGI Inner";

    [CommitBehavior(CommitBehavior::Ignore)]
    local procedure RunNested(var Doc: Record "CGI Doc")
    var
        Mode: Codeunit "CGI Mode";
        Ok: Boolean;
    begin
        ClearLastError();
        if Mode.Nested() = 'NoArg_Other' then
            Ok := Inner.Run()
        else
            Ok := InnerRec.Run(Doc);
        Mode.Add('nested=' + Format(Ok) + ' code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
    end;

    // the outer codeunit writes one row after the nested run dropped: into the table the nested run marked, or into one it did not touch
    local procedure InsertAfter()
    var
        Mode: Codeunit "CGI Mode";
        Doc: Record "CGI Doc";
        Other: Record "CGI Other";
        Third: Record "CGI Third";
    begin
        case Mode.Target() of
            'Same':
                if Mode.Nested() = 'Rec_DocTable' then begin
                    Doc.Init();
                    Doc.Id := 0;
                    Doc.Name := 'outer';
                    Doc.Insert();
                end else begin
                    Other.Init();
                    Other.Id := 0;
                    Other.Name := 'outer';
                    Other.Insert();
                end;
            'Untouched':
                begin
                    Third.Init();
                    Third.Id := 0;
                    Third.Name := 'outer';
                    Third.Insert();
                end;
        end;
        Mode.Add('inserted');
    end;
}

codeunit 89284 "CGI Outer Plain"
{
    SingleInstance = true;
    TableNo = "CGI Doc";

    trigger OnRun()
    var
        Mode: Codeunit "CGI Mode";
    begin
        RunNested(Rec);
        InsertAfter();
        case Mode.OuterEnd() of
            'ErrEmpty':
                Error('');
            'ErrText':
                Error('check failed');
        end;
    end;

    var
        InnerRec: Codeunit "CGI Inner Rec";
        Inner: Codeunit "CGI Inner";

    local procedure RunNested(var Doc: Record "CGI Doc")
    var
        Mode: Codeunit "CGI Mode";
        Ok: Boolean;
    begin
        ClearLastError();
        if Mode.Nested() = 'NoArg_Other' then
            Ok := Inner.Run()
        else
            Ok := InnerRec.Run(Doc);
        Mode.Add('nested=' + Format(Ok) + ' code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
    end;

    // the outer codeunit writes one row after the nested run dropped: into the table the nested run marked, or into one it did not touch
    local procedure InsertAfter()
    var
        Mode: Codeunit "CGI Mode";
        Doc: Record "CGI Doc";
        Other: Record "CGI Other";
        Third: Record "CGI Third";
    begin
        case Mode.Target() of
            'Same':
                if Mode.Nested() = 'Rec_DocTable' then begin
                    Doc.Init();
                    Doc.Id := 0;
                    Doc.Name := 'outer';
                    Doc.Insert();
                end else begin
                    Other.Init();
                    Other.Id := 0;
                    Other.Name := 'outer';
                    Other.Insert();
                end;
            'Untouched':
                begin
                    Third.Init();
                    Third.Id := 0;
                    Third.Name := 'outer';
                    Third.Insert();
                end;
        end;
        Mode.Add('inserted');
    end;
}

codeunit 89285 "CGI Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Initialize(Nested: Text; OuterEnd: Text; Target: Text)
    var
        Doc: Record "CGI Doc";
        Other: Record "CGI Other";
        Third: Record "CGI Third";
        Mode: Codeunit "CGI Mode";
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
        Mode.Set(Nested, OuterEnd, Target);
    end;

    local procedure Rows(): Text
    var
        Doc: Record "CGI Doc";
        Other: Record "CGI Other";
        Third: Record "CGI Third";
        D: Text;
        O: Text;
        T: Text;
    begin
        if Doc.FindSet() then
            repeat
                D += Doc.Name + ';';
            until Doc.Next() = 0;
        if Other.FindSet() then
            repeat
                O += Other.Name + ';';
            until Other.Next() = 0;
        if Third.FindSet() then
            repeat
                T += Third.Name + ';';
            until Third.Next() = 0;
        exit('doc=[' + D + '] other=[' + O + '] third=[' + T + ']');
    end;

    local procedure DurableRows(): Text
    begin
        asserterror Error('unrelated');
        ClearLastError();
        exit(Rows());
    end;

    local procedure Cell(Behavior: Text; var Observer: Codeunit "Probe Observer")
    var
        Doc: Record "CGI Doc";
        OuterIgnore: Codeunit "CGI Outer Ignore";
        OuterPlain: Codeunit "CGI Outer Plain";
        Mode: Codeunit "CGI Mode";
        Ok: Boolean;
    begin
        Doc.FindFirst();
        if Behavior = 'Ignore' then
            Ok := OuterIgnore.Run(Doc)
        else
            Ok := OuterPlain.Run(Doc);
        Observer.Observe('outer run', Format(Ok));
        Observer.ObserveError('last error');
        Observer.Observe('log', Mode.Log());
        Observer.Observe('rows after run', Rows());
        Commit();
        Observer.Observe('commit', 'done');
        Observer.Observe('durable rows', DurableRows());
    end;
    [Test]
    procedure Nested_Ignore_NoArg_Other_ErrEmpty_InsertSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('NoArg_Other', 'ErrEmpty', 'Same');
        Cell('Ignore', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;inserted;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[] third=[]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[] third=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Ignore_NoArg_Other_ErrEmpty_InsertUntouched()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('NoArg_Other', 'ErrEmpty', 'Untouched');
        Cell('Ignore', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;inserted;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[] third=[]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[] third=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Ignore_NoArg_Other_ErrText_InsertSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('NoArg_Other', 'ErrText', 'Same');
        Cell('Ignore', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', 'check failed');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;inserted;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[] third=[]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[] third=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Ignore_NoArg_Other_ErrText_InsertUntouched()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('NoArg_Other', 'ErrText', 'Untouched');
        Cell('Ignore', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', 'check failed');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;inserted;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[] third=[]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[] third=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Ignore_NoArg_Other_Ends_InsertSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('NoArg_Other', 'Ends', 'Same');
        Cell('Ignore', Observer);
        Observer.Expect('outer run', 'Yes');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;inserted;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[outer;] third=[]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[outer;] third=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Ignore_NoArg_Other_Ends_InsertUntouched()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('NoArg_Other', 'Ends', 'Untouched');
        Cell('Ignore', Observer);
        Observer.Expect('outer run', 'Yes');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;inserted;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[] third=[outer;]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[] third=[outer;]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Ignore_Rec_DocTable_ErrEmpty_InsertSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Rec_DocTable', 'ErrEmpty', 'Same');
        Cell('Ignore', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;inserted;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[] third=[]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[] third=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Ignore_Rec_DocTable_ErrEmpty_InsertUntouched()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Rec_DocTable', 'ErrEmpty', 'Untouched');
        Cell('Ignore', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;inserted;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[] third=[]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[] third=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Ignore_Rec_DocTable_ErrText_InsertSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Rec_DocTable', 'ErrText', 'Same');
        Cell('Ignore', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', 'check failed');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;inserted;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[] third=[]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[] third=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Ignore_Rec_DocTable_ErrText_InsertUntouched()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Rec_DocTable', 'ErrText', 'Untouched');
        Cell('Ignore', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', 'check failed');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;inserted;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[] third=[]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[] third=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Ignore_Rec_DocTable_Ends_InsertSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Rec_DocTable', 'Ends', 'Same');
        Cell('Ignore', Observer);
        Observer.Expect('outer run', 'Yes');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;inserted;');
        Observer.Expect('rows after run', 'doc=[doc;outer;] other=[] third=[]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;outer;] other=[] third=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Ignore_Rec_DocTable_Ends_InsertUntouched()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Rec_DocTable', 'Ends', 'Untouched');
        Cell('Ignore', Observer);
        Observer.Expect('outer run', 'Yes');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;inserted;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[] third=[outer;]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[] third=[outer;]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Ignore_Rec_Other_ErrEmpty_InsertSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Rec_Other', 'ErrEmpty', 'Same');
        Cell('Ignore', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;inserted;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[] third=[]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[] third=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Ignore_Rec_Other_ErrEmpty_InsertUntouched()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Rec_Other', 'ErrEmpty', 'Untouched');
        Cell('Ignore', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;inserted;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[] third=[]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[] third=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Ignore_Rec_Other_ErrText_InsertSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Rec_Other', 'ErrText', 'Same');
        Cell('Ignore', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', 'check failed');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;inserted;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[] third=[]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[] third=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Ignore_Rec_Other_ErrText_InsertUntouched()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Rec_Other', 'ErrText', 'Untouched');
        Cell('Ignore', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', 'check failed');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;inserted;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[] third=[]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[] third=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Ignore_Rec_Other_Ends_InsertSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Rec_Other', 'Ends', 'Same');
        Cell('Ignore', Observer);
        Observer.Expect('outer run', 'Yes');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;inserted;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[outer;] third=[]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[outer;] third=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Ignore_Rec_Other_Ends_InsertUntouched()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Rec_Other', 'Ends', 'Untouched');
        Cell('Ignore', Observer);
        Observer.Expect('outer run', 'Yes');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;inserted;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[] third=[outer;]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[] third=[outer;]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Plain_NoArg_Other_ErrEmpty_InsertSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('NoArg_Other', 'ErrEmpty', 'Same');
        Cell('Plain', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;inserted;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[] third=[]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[] third=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Plain_NoArg_Other_ErrEmpty_InsertUntouched()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('NoArg_Other', 'ErrEmpty', 'Untouched');
        Cell('Plain', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;inserted;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[] third=[]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[] third=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Plain_NoArg_Other_ErrText_InsertSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('NoArg_Other', 'ErrText', 'Same');
        Cell('Plain', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', 'check failed');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;inserted;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[] third=[]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[] third=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Plain_NoArg_Other_ErrText_InsertUntouched()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('NoArg_Other', 'ErrText', 'Untouched');
        Cell('Plain', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', 'check failed');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;inserted;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[] third=[]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[] third=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Plain_NoArg_Other_Ends_InsertSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('NoArg_Other', 'Ends', 'Same');
        Cell('Plain', Observer);
        Observer.Expect('outer run', 'Yes');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;inserted;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[outer;] third=[]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[outer;] third=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Plain_NoArg_Other_Ends_InsertUntouched()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('NoArg_Other', 'Ends', 'Untouched');
        Cell('Plain', Observer);
        Observer.Expect('outer run', 'Yes');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;inserted;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[] third=[outer;]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[] third=[outer;]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Plain_Rec_DocTable_ErrEmpty_InsertSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Rec_DocTable', 'ErrEmpty', 'Same');
        Cell('Plain', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;inserted;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[] third=[]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[] third=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Plain_Rec_DocTable_ErrEmpty_InsertUntouched()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Rec_DocTable', 'ErrEmpty', 'Untouched');
        Cell('Plain', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;inserted;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[] third=[]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[] third=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Plain_Rec_DocTable_ErrText_InsertSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Rec_DocTable', 'ErrText', 'Same');
        Cell('Plain', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', 'check failed');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;inserted;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[] third=[]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[] third=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Plain_Rec_DocTable_ErrText_InsertUntouched()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Rec_DocTable', 'ErrText', 'Untouched');
        Cell('Plain', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', 'check failed');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;inserted;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[] third=[]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[] third=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Plain_Rec_DocTable_Ends_InsertSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Rec_DocTable', 'Ends', 'Same');
        Cell('Plain', Observer);
        Observer.Expect('outer run', 'Yes');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;inserted;');
        Observer.Expect('rows after run', 'doc=[doc;outer;] other=[] third=[]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;outer;] other=[] third=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Plain_Rec_DocTable_Ends_InsertUntouched()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Rec_DocTable', 'Ends', 'Untouched');
        Cell('Plain', Observer);
        Observer.Expect('outer run', 'Yes');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;inserted;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[] third=[outer;]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[] third=[outer;]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Plain_Rec_Other_ErrEmpty_InsertSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Rec_Other', 'ErrEmpty', 'Same');
        Cell('Plain', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;inserted;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[] third=[]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[] third=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Plain_Rec_Other_ErrEmpty_InsertUntouched()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Rec_Other', 'ErrEmpty', 'Untouched');
        Cell('Plain', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;inserted;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[] third=[]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[] third=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Plain_Rec_Other_ErrText_InsertSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Rec_Other', 'ErrText', 'Same');
        Cell('Plain', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', 'check failed');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;inserted;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[] third=[]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[] third=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Plain_Rec_Other_ErrText_InsertUntouched()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Rec_Other', 'ErrText', 'Untouched');
        Cell('Plain', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', 'check failed');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;inserted;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[] third=[]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[] third=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Plain_Rec_Other_Ends_InsertSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Rec_Other', 'Ends', 'Same');
        Cell('Plain', Observer);
        Observer.Expect('outer run', 'Yes');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;inserted;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[outer;] third=[]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[outer;] third=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Plain_Rec_Other_Ends_InsertUntouched()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize('Rec_Other', 'Ends', 'Untouched');
        Cell('Plain', Observer);
        Observer.Expect('outer run', 'Yes');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;inserted;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[] third=[outer;]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[] third=[outer;]');
        Observer.Verify();
    end;

}
