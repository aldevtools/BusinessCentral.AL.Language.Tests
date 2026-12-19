// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-consistent-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/codeunit/codeunit-run-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/attributes/devenv-commitbehavior-attribute
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 89277-89287 and 89307
// Probe: al-runner issue 6924; observed first, then asserted, measured on BC 27.5, 28.5 and 29.0 (the same on all three). Follows GRNMode.Codeunit.al:
//   the same nested guarded run that marks tables with Consistent(false) and ends with Error(''), here followed by a WRITE of the outer
//   codeunit: after the nested run dropped, the outer OnRun inserts one row, then ends.
// Area: 102 cells in three matrices (36 + 24 + 42). First matrix, 36 cells, Nested_<Behavior>_<Nested>_<OuterEnd>_Insert<Target>:
//   - Behavior, the CommitBehavior of the local procedure that holds the nested run: Ignore, Plain (no attribute);
//   - Nested: NoArg_Other (Run(), marks CGI Other), Rec_DocTable (Run(Doc), marks the header table through its own variable), Rec_Other
//     (Run(Doc), marks the other table); the nested run inserts a row, marks the table after the insert and ends with Error('');
//   - OuterEnd: ErrEmpty (Error('')), ErrText (Error('check failed')), Ends (normal end);
//   - Target of the outer insert: Same (the table the nested run marked) or Untouched (a third table).
//   Each cell reads the outer return value, its last error, the log, the rows right after the run, and the durable rows after a Commit
//   and an unrelated error.
//   Second matrix of 24 cells, Nested_<Behavior>_<Nested>_<OuterEnd>_<Modify|Delete><Same|Untouched>: the outer codeunit does not insert but
//   MODIFIES or DELETES the row that existed before the run (the setup row of the marked table, or the seed row of the third table).
//   Behavior Ignore with the nested kind NoArg_Other, and Plain with Rec_DocTable (one nested kind per behavior; the insert cells above show
//   that the kind changes nothing).
// Result: the nested run returns No with last error code Dialog and an empty text, and its rows and marks are gone; the outer insert
//   after it raises no error, in the marked table and in the untouched one. The outer run returns No when it ends with an error (its own
//   text; code Dialog) and its inserted row is rolled back with it; it returns Yes when it ends normally and the inserted row is durable.
//   Behavior, nested kind and target table change nothing.
//   Modify and Delete behave the same: no error on the write after the nested run dropped (log 'modified' or 'deleted'), the outer run returns
//   No (code Dialog, text '' or 'check failed') and the change is rolled back with it (row unchanged after the run and after a Commit and an
//   unrelated error), or Yes when the outer ends normally and the changed or deleted row is durable. The table the nested run marked and the
//   untouched table behave the same.
//   Third matrix, 42 cells: Modify and Delete after the nested drop for the other pairs (Ignore with Rec_DocTable and Rec_Other, Plain with
//   NoArg_Other and Rec_Other: outer ends ErrEmpty with Same, Ends with Same and Untouched), and cells with the nested run held by a
//   procedure with [CommitBehavior(CommitBehavior::Error)] (codeunit "CGI Outer Error"): Nested_Error_<Nested>_<ErrEmpty|Ends>_<Insert|Modify|Delete>,
//   all three nested kinds, the table the nested run marked. Result: the same as for Ignore and Plain: no error on the write, outer No and
//   the write rolled back with Error(''), Yes and durable when it ends normally.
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
        WriteKind: Text;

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

    procedure SetWrite(NewWrite: Text)
    begin
        WriteKind := NewWrite;
    end;

    procedure Write(): Text
    begin
        exit(WriteKind);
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

codeunit 89286 "CGI Outer Write Ignore"
{
    SingleInstance = true;
    TableNo = "CGI Doc";

    trigger OnRun()
    var
        Mode: Codeunit "CGI Mode";
    begin
        RunNested(Rec);
        WriteAfter();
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

    // the outer codeunit modifies or deletes the row that existed before the run, in the table the nested run marked or in one it did not touch
    local procedure WriteAfter()
    var
        Mode: Codeunit "CGI Mode";
        Doc: Record "CGI Doc";
        Other: Record "CGI Other";
        Third: Record "CGI Third";
    begin
        case Mode.Target() of
            'Same':
                if Mode.Nested() = 'Rec_DocTable' then begin
                    Doc.FindFirst();
                    WriteDoc(Doc);
                end else begin
                    Other.FindFirst();
                    WriteOther(Other);
                end;
            'Untouched':
                begin
                    Third.FindFirst();
                    WriteThird(Third);
                end;
        end;
    end;

    local procedure WriteDoc(var Doc: Record "CGI Doc")
    var
        Mode: Codeunit "CGI Mode";
    begin
        if Mode.Write() = 'Modify' then begin
            Doc.Name := 'outer';
            Doc.Modify();
            Mode.Add('modified');
        end else begin
            Doc.Delete();
            Mode.Add('deleted');
        end;
    end;

    local procedure WriteOther(var Other: Record "CGI Other")
    var
        Mode: Codeunit "CGI Mode";
    begin
        if Mode.Write() = 'Modify' then begin
            Other.Name := 'outer';
            Other.Modify();
            Mode.Add('modified');
        end else begin
            Other.Delete();
            Mode.Add('deleted');
        end;
    end;

    local procedure WriteThird(var Third: Record "CGI Third")
    var
        Mode: Codeunit "CGI Mode";
    begin
        if Mode.Write() = 'Modify' then begin
            Third.Name := 'outer';
            Third.Modify();
            Mode.Add('modified');
        end else begin
            Third.Delete();
            Mode.Add('deleted');
        end;
    end;
}

codeunit 89287 "CGI Outer Write Plain"
{
    SingleInstance = true;
    TableNo = "CGI Doc";

    trigger OnRun()
    var
        Mode: Codeunit "CGI Mode";
    begin
        RunNested(Rec);
        WriteAfter();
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

    // the outer codeunit modifies or deletes the row that existed before the run, in the table the nested run marked or in one it did not touch
    local procedure WriteAfter()
    var
        Mode: Codeunit "CGI Mode";
        Doc: Record "CGI Doc";
        Other: Record "CGI Other";
        Third: Record "CGI Third";
    begin
        case Mode.Target() of
            'Same':
                if Mode.Nested() = 'Rec_DocTable' then begin
                    Doc.FindFirst();
                    WriteDoc(Doc);
                end else begin
                    Other.FindFirst();
                    WriteOther(Other);
                end;
            'Untouched':
                begin
                    Third.FindFirst();
                    WriteThird(Third);
                end;
        end;
    end;

    local procedure WriteDoc(var Doc: Record "CGI Doc")
    var
        Mode: Codeunit "CGI Mode";
    begin
        if Mode.Write() = 'Modify' then begin
            Doc.Name := 'outer';
            Doc.Modify();
            Mode.Add('modified');
        end else begin
            Doc.Delete();
            Mode.Add('deleted');
        end;
    end;

    local procedure WriteOther(var Other: Record "CGI Other")
    var
        Mode: Codeunit "CGI Mode";
    begin
        if Mode.Write() = 'Modify' then begin
            Other.Name := 'outer';
            Other.Modify();
            Mode.Add('modified');
        end else begin
            Other.Delete();
            Mode.Add('deleted');
        end;
    end;

    local procedure WriteThird(var Third: Record "CGI Third")
    var
        Mode: Codeunit "CGI Mode";
    begin
        if Mode.Write() = 'Modify' then begin
            Third.Name := 'outer';
            Third.Modify();
            Mode.Add('modified');
        end else begin
            Third.Delete();
            Mode.Add('deleted');
        end;
    end;
}

codeunit 89307 "CGI Outer Error"
{
    SingleInstance = true;
    TableNo = "CGI Doc";

    trigger OnRun()
    var
        Mode: Codeunit "CGI Mode";
    begin
        RunNested(Rec);
        WriteAfter();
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

    [CommitBehavior(CommitBehavior::Error)]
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

    // the outer codeunit inserts (a new row), modifies or deletes (the row that existed before the run) after the nested run dropped,
    // in the table the nested run marked
    local procedure WriteAfter()
    var
        Mode: Codeunit "CGI Mode";
        Doc: Record "CGI Doc";
        Other: Record "CGI Other";
    begin
        if Mode.Nested() = 'Rec_DocTable' then
            WriteDoc(Doc)
        else
            WriteOther(Other);
    end;

    local procedure WriteDoc(var Doc: Record "CGI Doc")
    var
        Mode: Codeunit "CGI Mode";
    begin
        case Mode.Write() of
            'Insert':
                begin
                    Doc.Init();
                    Doc.Id := 0;
                    Doc.Name := 'outer';
                    Doc.Insert();
                    Mode.Add('inserted');
                end;
            'Modify':
                begin
                    Doc.FindFirst();
                    Doc.Name := 'outer';
                    Doc.Modify();
                    Mode.Add('modified');
                end;
            'Delete':
                begin
                    Doc.FindFirst();
                    Doc.Delete();
                    Mode.Add('deleted');
                end;
        end;
    end;

    local procedure WriteOther(var Other: Record "CGI Other")
    var
        Mode: Codeunit "CGI Mode";
    begin
        case Mode.Write() of
            'Insert':
                begin
                    Other.Init();
                    Other.Id := 0;
                    Other.Name := 'outer';
                    Other.Insert();
                    Mode.Add('inserted');
                end;
            'Modify':
                begin
                    Other.FindFirst();
                    Other.Name := 'outer';
                    Other.Modify();
                    Mode.Add('modified');
                end;
            'Delete':
                begin
                    Other.FindFirst();
                    Other.Delete();
                    Mode.Add('deleted');
                end;
        end;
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

    local procedure InitializeWrite(Nested: Text; OuterEnd: Text; Target: Text; Write: Text)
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
        Other.Init();
        Other.Id := 0;
        Other.Name := 'seed';
        Other.Insert();
        Third.Init();
        Third.Id := 0;
        Third.Name := 'seed';
        Third.Insert();
        Commit();
        ClearLastError();
        Mode.Set(Nested, OuterEnd, Target);
        Mode.SetWrite(Write);
    end;

    local procedure WriteCell(Behavior: Text; var Observer: Codeunit "Probe Observer")
    var
        Doc: Record "CGI Doc";
        OuterIgnore: Codeunit "CGI Outer Write Ignore";
        OuterPlain: Codeunit "CGI Outer Write Plain";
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

    local procedure ErrorCell(var Observer: Codeunit "Probe Observer")
    var
        Doc: Record "CGI Doc";
        Outer: Codeunit "CGI Outer Error";
        Mode: Codeunit "CGI Mode";
        Ok: Boolean;
    begin
        Doc.FindFirst();
        Ok := Outer.Run(Doc);
        Observer.Observe('outer run', Format(Ok));
        Observer.ObserveError('last error');
        Observer.Observe('log', Mode.Log());
        Observer.Observe('rows after run', Rows());
        Commit();
        Observer.Observe('commit', 'done');
        Observer.Observe('durable rows', DurableRows());
    end;

    [Test]
    procedure Nested_Ignore_NoArg_Other_ErrEmpty_ModifySame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeWrite('NoArg_Other', 'ErrEmpty', 'Same', 'Modify');
        WriteCell('Ignore', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;modified;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[seed;] third=[seed;]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[seed;] third=[seed;]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Ignore_NoArg_Other_ErrEmpty_ModifyUntouched()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeWrite('NoArg_Other', 'ErrEmpty', 'Untouched', 'Modify');
        WriteCell('Ignore', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;modified;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[seed;] third=[seed;]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[seed;] third=[seed;]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Ignore_NoArg_Other_ErrText_ModifySame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeWrite('NoArg_Other', 'ErrText', 'Same', 'Modify');
        WriteCell('Ignore', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', 'check failed');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;modified;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[seed;] third=[seed;]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[seed;] third=[seed;]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Ignore_NoArg_Other_ErrText_ModifyUntouched()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeWrite('NoArg_Other', 'ErrText', 'Untouched', 'Modify');
        WriteCell('Ignore', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', 'check failed');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;modified;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[seed;] third=[seed;]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[seed;] third=[seed;]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Ignore_NoArg_Other_Ends_ModifySame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeWrite('NoArg_Other', 'Ends', 'Same', 'Modify');
        WriteCell('Ignore', Observer);
        Observer.Expect('outer run', 'Yes');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;modified;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[outer;] third=[seed;]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[outer;] third=[seed;]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Ignore_NoArg_Other_Ends_ModifyUntouched()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeWrite('NoArg_Other', 'Ends', 'Untouched', 'Modify');
        WriteCell('Ignore', Observer);
        Observer.Expect('outer run', 'Yes');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;modified;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[seed;] third=[outer;]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[seed;] third=[outer;]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Ignore_NoArg_Other_ErrEmpty_DeleteSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeWrite('NoArg_Other', 'ErrEmpty', 'Same', 'Delete');
        WriteCell('Ignore', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;deleted;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[seed;] third=[seed;]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[seed;] third=[seed;]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Ignore_NoArg_Other_ErrEmpty_DeleteUntouched()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeWrite('NoArg_Other', 'ErrEmpty', 'Untouched', 'Delete');
        WriteCell('Ignore', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;deleted;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[seed;] third=[seed;]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[seed;] third=[seed;]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Ignore_NoArg_Other_ErrText_DeleteSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeWrite('NoArg_Other', 'ErrText', 'Same', 'Delete');
        WriteCell('Ignore', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', 'check failed');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;deleted;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[seed;] third=[seed;]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[seed;] third=[seed;]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Ignore_NoArg_Other_ErrText_DeleteUntouched()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeWrite('NoArg_Other', 'ErrText', 'Untouched', 'Delete');
        WriteCell('Ignore', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', 'check failed');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;deleted;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[seed;] third=[seed;]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[seed;] third=[seed;]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Ignore_NoArg_Other_Ends_DeleteSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeWrite('NoArg_Other', 'Ends', 'Same', 'Delete');
        WriteCell('Ignore', Observer);
        Observer.Expect('outer run', 'Yes');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;deleted;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[] third=[seed;]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[] third=[seed;]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Ignore_NoArg_Other_Ends_DeleteUntouched()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeWrite('NoArg_Other', 'Ends', 'Untouched', 'Delete');
        WriteCell('Ignore', Observer);
        Observer.Expect('outer run', 'Yes');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;deleted;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[seed;] third=[]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[seed;] third=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Plain_Rec_DocTable_ErrEmpty_ModifySame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeWrite('Rec_DocTable', 'ErrEmpty', 'Same', 'Modify');
        WriteCell('Plain', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;modified;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[seed;] third=[seed;]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[seed;] third=[seed;]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Plain_Rec_DocTable_ErrEmpty_ModifyUntouched()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeWrite('Rec_DocTable', 'ErrEmpty', 'Untouched', 'Modify');
        WriteCell('Plain', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;modified;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[seed;] third=[seed;]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[seed;] third=[seed;]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Plain_Rec_DocTable_ErrText_ModifySame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeWrite('Rec_DocTable', 'ErrText', 'Same', 'Modify');
        WriteCell('Plain', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', 'check failed');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;modified;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[seed;] third=[seed;]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[seed;] third=[seed;]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Plain_Rec_DocTable_ErrText_ModifyUntouched()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeWrite('Rec_DocTable', 'ErrText', 'Untouched', 'Modify');
        WriteCell('Plain', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', 'check failed');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;modified;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[seed;] third=[seed;]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[seed;] third=[seed;]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Plain_Rec_DocTable_Ends_ModifySame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeWrite('Rec_DocTable', 'Ends', 'Same', 'Modify');
        WriteCell('Plain', Observer);
        Observer.Expect('outer run', 'Yes');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;modified;');
        Observer.Expect('rows after run', 'doc=[outer;] other=[seed;] third=[seed;]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[outer;] other=[seed;] third=[seed;]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Plain_Rec_DocTable_Ends_ModifyUntouched()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeWrite('Rec_DocTable', 'Ends', 'Untouched', 'Modify');
        WriteCell('Plain', Observer);
        Observer.Expect('outer run', 'Yes');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;modified;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[seed;] third=[outer;]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[seed;] third=[outer;]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Plain_Rec_DocTable_ErrEmpty_DeleteSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeWrite('Rec_DocTable', 'ErrEmpty', 'Same', 'Delete');
        WriteCell('Plain', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;deleted;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[seed;] third=[seed;]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[seed;] third=[seed;]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Plain_Rec_DocTable_ErrEmpty_DeleteUntouched()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeWrite('Rec_DocTable', 'ErrEmpty', 'Untouched', 'Delete');
        WriteCell('Plain', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;deleted;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[seed;] third=[seed;]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[seed;] third=[seed;]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Plain_Rec_DocTable_ErrText_DeleteSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeWrite('Rec_DocTable', 'ErrText', 'Same', 'Delete');
        WriteCell('Plain', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', 'check failed');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;deleted;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[seed;] third=[seed;]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[seed;] third=[seed;]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Plain_Rec_DocTable_ErrText_DeleteUntouched()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeWrite('Rec_DocTable', 'ErrText', 'Untouched', 'Delete');
        WriteCell('Plain', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', 'check failed');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;deleted;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[seed;] third=[seed;]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[seed;] third=[seed;]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Plain_Rec_DocTable_Ends_DeleteSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeWrite('Rec_DocTable', 'Ends', 'Same', 'Delete');
        WriteCell('Plain', Observer);
        Observer.Expect('outer run', 'Yes');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;deleted;');
        Observer.Expect('rows after run', 'doc=[] other=[seed;] third=[seed;]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[] other=[seed;] third=[seed;]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Plain_Rec_DocTable_Ends_DeleteUntouched()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeWrite('Rec_DocTable', 'Ends', 'Untouched', 'Delete');
        WriteCell('Plain', Observer);
        Observer.Expect('outer run', 'Yes');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;deleted;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[seed;] third=[]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[seed;] third=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Ignore_Rec_DocTable_ErrEmpty_ModifySame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeWrite('Rec_DocTable', 'ErrEmpty', 'Same', 'Modify');
        WriteCell('Ignore', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;modified;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[seed;] third=[seed;]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[seed;] third=[seed;]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Ignore_Rec_DocTable_Ends_ModifySame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeWrite('Rec_DocTable', 'Ends', 'Same', 'Modify');
        WriteCell('Ignore', Observer);
        Observer.Expect('outer run', 'Yes');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;modified;');
        Observer.Expect('rows after run', 'doc=[outer;] other=[seed;] third=[seed;]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[outer;] other=[seed;] third=[seed;]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Ignore_Rec_DocTable_Ends_ModifyUntouched()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeWrite('Rec_DocTable', 'Ends', 'Untouched', 'Modify');
        WriteCell('Ignore', Observer);
        Observer.Expect('outer run', 'Yes');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;modified;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[seed;] third=[outer;]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[seed;] third=[outer;]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Ignore_Rec_DocTable_ErrEmpty_DeleteSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeWrite('Rec_DocTable', 'ErrEmpty', 'Same', 'Delete');
        WriteCell('Ignore', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;deleted;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[seed;] third=[seed;]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[seed;] third=[seed;]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Ignore_Rec_DocTable_Ends_DeleteSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeWrite('Rec_DocTable', 'Ends', 'Same', 'Delete');
        WriteCell('Ignore', Observer);
        Observer.Expect('outer run', 'Yes');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;deleted;');
        Observer.Expect('rows after run', 'doc=[] other=[seed;] third=[seed;]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[] other=[seed;] third=[seed;]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Ignore_Rec_DocTable_Ends_DeleteUntouched()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeWrite('Rec_DocTable', 'Ends', 'Untouched', 'Delete');
        WriteCell('Ignore', Observer);
        Observer.Expect('outer run', 'Yes');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;deleted;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[seed;] third=[]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[seed;] third=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Ignore_Rec_Other_ErrEmpty_ModifySame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeWrite('Rec_Other', 'ErrEmpty', 'Same', 'Modify');
        WriteCell('Ignore', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;modified;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[seed;] third=[seed;]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[seed;] third=[seed;]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Ignore_Rec_Other_Ends_ModifySame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeWrite('Rec_Other', 'Ends', 'Same', 'Modify');
        WriteCell('Ignore', Observer);
        Observer.Expect('outer run', 'Yes');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;modified;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[outer;] third=[seed;]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[outer;] third=[seed;]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Ignore_Rec_Other_Ends_ModifyUntouched()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeWrite('Rec_Other', 'Ends', 'Untouched', 'Modify');
        WriteCell('Ignore', Observer);
        Observer.Expect('outer run', 'Yes');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;modified;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[seed;] third=[outer;]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[seed;] third=[outer;]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Ignore_Rec_Other_ErrEmpty_DeleteSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeWrite('Rec_Other', 'ErrEmpty', 'Same', 'Delete');
        WriteCell('Ignore', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;deleted;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[seed;] third=[seed;]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[seed;] third=[seed;]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Ignore_Rec_Other_Ends_DeleteSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeWrite('Rec_Other', 'Ends', 'Same', 'Delete');
        WriteCell('Ignore', Observer);
        Observer.Expect('outer run', 'Yes');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;deleted;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[] third=[seed;]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[] third=[seed;]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Ignore_Rec_Other_Ends_DeleteUntouched()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeWrite('Rec_Other', 'Ends', 'Untouched', 'Delete');
        WriteCell('Ignore', Observer);
        Observer.Expect('outer run', 'Yes');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;deleted;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[seed;] third=[]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[seed;] third=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Plain_NoArg_Other_ErrEmpty_ModifySame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeWrite('NoArg_Other', 'ErrEmpty', 'Same', 'Modify');
        WriteCell('Plain', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;modified;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[seed;] third=[seed;]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[seed;] third=[seed;]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Plain_NoArg_Other_Ends_ModifySame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeWrite('NoArg_Other', 'Ends', 'Same', 'Modify');
        WriteCell('Plain', Observer);
        Observer.Expect('outer run', 'Yes');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;modified;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[outer;] third=[seed;]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[outer;] third=[seed;]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Plain_NoArg_Other_Ends_ModifyUntouched()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeWrite('NoArg_Other', 'Ends', 'Untouched', 'Modify');
        WriteCell('Plain', Observer);
        Observer.Expect('outer run', 'Yes');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;modified;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[seed;] third=[outer;]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[seed;] third=[outer;]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Plain_NoArg_Other_ErrEmpty_DeleteSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeWrite('NoArg_Other', 'ErrEmpty', 'Same', 'Delete');
        WriteCell('Plain', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;deleted;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[seed;] third=[seed;]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[seed;] third=[seed;]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Plain_NoArg_Other_Ends_DeleteSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeWrite('NoArg_Other', 'Ends', 'Same', 'Delete');
        WriteCell('Plain', Observer);
        Observer.Expect('outer run', 'Yes');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;deleted;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[] third=[seed;]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[] third=[seed;]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Plain_NoArg_Other_Ends_DeleteUntouched()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeWrite('NoArg_Other', 'Ends', 'Untouched', 'Delete');
        WriteCell('Plain', Observer);
        Observer.Expect('outer run', 'Yes');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;deleted;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[seed;] third=[]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[seed;] third=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Plain_Rec_Other_ErrEmpty_ModifySame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeWrite('Rec_Other', 'ErrEmpty', 'Same', 'Modify');
        WriteCell('Plain', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;modified;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[seed;] third=[seed;]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[seed;] third=[seed;]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Plain_Rec_Other_Ends_ModifySame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeWrite('Rec_Other', 'Ends', 'Same', 'Modify');
        WriteCell('Plain', Observer);
        Observer.Expect('outer run', 'Yes');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;modified;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[outer;] third=[seed;]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[outer;] third=[seed;]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Plain_Rec_Other_Ends_ModifyUntouched()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeWrite('Rec_Other', 'Ends', 'Untouched', 'Modify');
        WriteCell('Plain', Observer);
        Observer.Expect('outer run', 'Yes');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;modified;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[seed;] third=[outer;]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[seed;] third=[outer;]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Plain_Rec_Other_ErrEmpty_DeleteSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeWrite('Rec_Other', 'ErrEmpty', 'Same', 'Delete');
        WriteCell('Plain', Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;deleted;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[seed;] third=[seed;]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[seed;] third=[seed;]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Plain_Rec_Other_Ends_DeleteSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeWrite('Rec_Other', 'Ends', 'Same', 'Delete');
        WriteCell('Plain', Observer);
        Observer.Expect('outer run', 'Yes');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;deleted;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[] third=[seed;]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[] third=[seed;]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Plain_Rec_Other_Ends_DeleteUntouched()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeWrite('Rec_Other', 'Ends', 'Untouched', 'Delete');
        WriteCell('Plain', Observer);
        Observer.Expect('outer run', 'Yes');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;deleted;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[seed;] third=[]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[seed;] third=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Error_NoArg_Other_ErrEmpty_Insert()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "CGI Mode";
    begin
        Initialize('NoArg_Other', 'ErrEmpty', 'Same');
        Mode.SetWrite('Insert');
        ErrorCell(Observer);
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
    procedure Nested_Error_NoArg_Other_ErrEmpty_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeWrite('NoArg_Other', 'ErrEmpty', 'Same', 'Modify');
        ErrorCell(Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;modified;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[seed;] third=[seed;]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[seed;] third=[seed;]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Error_NoArg_Other_ErrEmpty_Delete()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeWrite('NoArg_Other', 'ErrEmpty', 'Same', 'Delete');
        ErrorCell(Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;deleted;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[seed;] third=[seed;]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[seed;] third=[seed;]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Error_NoArg_Other_Ends_Insert()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "CGI Mode";
    begin
        Initialize('NoArg_Other', 'Ends', 'Same');
        Mode.SetWrite('Insert');
        ErrorCell(Observer);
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
    procedure Nested_Error_NoArg_Other_Ends_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeWrite('NoArg_Other', 'Ends', 'Same', 'Modify');
        ErrorCell(Observer);
        Observer.Expect('outer run', 'Yes');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;modified;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[outer;] third=[seed;]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[outer;] third=[seed;]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Error_NoArg_Other_Ends_Delete()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeWrite('NoArg_Other', 'Ends', 'Same', 'Delete');
        ErrorCell(Observer);
        Observer.Expect('outer run', 'Yes');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;deleted;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[] third=[seed;]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[] third=[seed;]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Error_Rec_DocTable_ErrEmpty_Insert()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "CGI Mode";
    begin
        Initialize('Rec_DocTable', 'ErrEmpty', 'Same');
        Mode.SetWrite('Insert');
        ErrorCell(Observer);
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
    procedure Nested_Error_Rec_DocTable_ErrEmpty_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeWrite('Rec_DocTable', 'ErrEmpty', 'Same', 'Modify');
        ErrorCell(Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;modified;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[seed;] third=[seed;]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[seed;] third=[seed;]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Error_Rec_DocTable_ErrEmpty_Delete()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeWrite('Rec_DocTable', 'ErrEmpty', 'Same', 'Delete');
        ErrorCell(Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;deleted;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[seed;] third=[seed;]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[seed;] third=[seed;]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Error_Rec_DocTable_Ends_Insert()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "CGI Mode";
    begin
        Initialize('Rec_DocTable', 'Ends', 'Same');
        Mode.SetWrite('Insert');
        ErrorCell(Observer);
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
    procedure Nested_Error_Rec_DocTable_Ends_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeWrite('Rec_DocTable', 'Ends', 'Same', 'Modify');
        ErrorCell(Observer);
        Observer.Expect('outer run', 'Yes');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;modified;');
        Observer.Expect('rows after run', 'doc=[outer;] other=[seed;] third=[seed;]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[outer;] other=[seed;] third=[seed;]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Error_Rec_DocTable_Ends_Delete()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeWrite('Rec_DocTable', 'Ends', 'Same', 'Delete');
        ErrorCell(Observer);
        Observer.Expect('outer run', 'Yes');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;deleted;');
        Observer.Expect('rows after run', 'doc=[] other=[seed;] third=[seed;]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[] other=[seed;] third=[seed;]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Error_Rec_Other_ErrEmpty_Insert()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "CGI Mode";
    begin
        Initialize('Rec_Other', 'ErrEmpty', 'Same');
        Mode.SetWrite('Insert');
        ErrorCell(Observer);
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
    procedure Nested_Error_Rec_Other_ErrEmpty_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeWrite('Rec_Other', 'ErrEmpty', 'Same', 'Modify');
        ErrorCell(Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;modified;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[seed;] third=[seed;]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[seed;] third=[seed;]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Error_Rec_Other_ErrEmpty_Delete()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeWrite('Rec_Other', 'ErrEmpty', 'Same', 'Delete');
        ErrorCell(Observer);
        Observer.Expect('outer run', 'No');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;deleted;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[seed;] third=[seed;]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[seed;] third=[seed;]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Error_Rec_Other_Ends_Insert()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "CGI Mode";
    begin
        Initialize('Rec_Other', 'Ends', 'Same');
        Mode.SetWrite('Insert');
        ErrorCell(Observer);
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
    procedure Nested_Error_Rec_Other_Ends_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeWrite('Rec_Other', 'Ends', 'Same', 'Modify');
        ErrorCell(Observer);
        Observer.Expect('outer run', 'Yes');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;modified;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[outer;] third=[seed;]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[outer;] third=[seed;]');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_Error_Rec_Other_Ends_Delete()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeWrite('Rec_Other', 'Ends', 'Same', 'Delete');
        ErrorCell(Observer);
        Observer.Expect('outer run', 'Yes');
        Observer.Expect('last error|text', '');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('log', 'nested=No code=Dialog text=;deleted;');
        Observer.Expect('rows after run', 'doc=[doc;] other=[] third=[seed;]');
        Observer.Expect('commit', 'done');
        Observer.Expect('durable rows', 'doc=[doc;] other=[] third=[seed;]');
        Observer.Verify();
    end;
}
