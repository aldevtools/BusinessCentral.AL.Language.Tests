// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-consistent-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/codeunit/codeunit-run-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-filtergroup-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 99565-99574 (GRA X, GRA Y, GRA Z, GRA W, GRA Mode, GRA Steps,
//   GRA Inner X, GRA Inner Y, GRA Inner Z, GRA Tests)
// Probe: from al-runner issues 9151, 9157 and 9184 (follow-ups of issue 8970). Same cell shape as ConsistentGuardedRunRecFail.al
//   (the inner codeunit of Codeunit.Run(Id, Rec) marks tables with Consistent(false), then ends or fails), with the record argument
//   shapes those files leave out.
// OBSERVE ONLY: this commit observes; the assertions follow.
// BC versions: 27.5, 28.5, 29.0

table 99565 "GRA X"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; "Date Filter"; Date) { FieldClass = FlowFilter; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 99566 "GRA Y"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; "Date Filter"; Date) { FieldClass = FlowFilter; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

// The table of the record argument that no mark names (unless a cell marks the argument itself).
table 99567 "GRA Z"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; "Date Filter"; Date) { FieldClass = FlowFilter; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

// A third marked table (step fwa).
table 99568 "GRA W"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

// The steps the inner codeunit runs, and a log (a SingleInstance codeunit is not rolled back).
codeunit 99569 "GRA Mode"
{
    SingleInstance = true;

    var
        Steps: Text;
        LogText: Text;

    procedure Set(NewSteps: Text)
    begin
        Steps := NewSteps;
        LogText := '';
    end;

    procedure Get(): Text
    begin
        exit(Steps);
    end;

    procedure Log(Line: Text)
    begin
        LogText += Line + ';';
    end;

    procedure GetLog(): Text
    begin
        exit(LogText);
    end;
}

// The step interpreter: runs the steps of "GRA Mode", comma separated. Same steps as "GRR Steps" of ConsistentGuardedRunRecFail.al:
//   x / y / w: table GRA X / GRA Y / GRA W. f = Consistent(false), t = Consistent(true).
//   a, b, c: three local variables of DoSteps (alive until the run ends).
//   startx: insert a row into GRA X and Consistent(false) on the same local variable of a procedure.
//   rec: the record argument of the run (frec, trec: Consistent on it; modrec: Name := 'modified' and Modify; setrec: SetRange(Name,
//   'other') on it). getfail: Get of a missing GRA Y row. testfield: TestField(Name) on an empty GRA Y record. err: Error.
// The View procedures describe a record: its current filter group, the Id and Name filters of group 0, whether group 0 has a Date
//   Filter, the Name filter of group 2, MarkedOnly, Mark and the count.
codeunit 99570 "GRA Steps"
{
    procedure DoSteps(var RecX: Record "GRA X"; var RecY: Record "GRA Y"; var RecZ: Record "GRA Z"; Kind: Text)
    var
        Mode: Codeunit "GRA Mode";
        XA: Record "GRA X";
        XB: Record "GRA X";
        XC: Record "GRA X";
        YA: Record "GRA Y";
        YC: Record "GRA Y";
        WA: Record "GRA W";
        Step: Text;
    begin
        foreach Step in Mode.Get().Split(',') do
            case Step of
                'startx':
                    StartX();
                'fxa':
                    XA.Consistent(false);
                'fxc':
                    XC.Consistent(false);
                'txa':
                    XA.Consistent(true);
                'txb':
                    XB.Consistent(true);
                'fya':
                    YA.Consistent(false);
                'fyc':
                    YC.Consistent(false);
                'fwa':
                    WA.Consistent(false);
                'frec':
                    case Kind of
                        'x':
                            RecX.Consistent(false);
                        'y':
                            RecY.Consistent(false);
                        'z':
                            RecZ.Consistent(false);
                    end;
                'trec':
                    case Kind of
                        'x':
                            RecX.Consistent(true);
                        'y':
                            RecY.Consistent(true);
                        'z':
                            RecZ.Consistent(true);
                    end;
                'modrec':
                    case Kind of
                        'x':
                            begin
                                RecX.Name := 'modified';
                                RecX.Modify();
                            end;
                        'y':
                            begin
                                RecY.Name := 'modified';
                                RecY.Modify();
                            end;
                        'z':
                            begin
                                RecZ.Name := 'modified';
                                RecZ.Modify();
                            end;
                    end;
                'setrec':
                    RecZ.SetRange(Name, 'other');
                'getfail':
                    YA.Get(999);
                'testfield':
                    TestFieldFails();
                'err':
                    Error('inner failed');
            end;
    end;

    local procedure StartX()
    var
        X: Record "GRA X";
    begin
        X.Init();
        X.Id := 100;
        X.Name := 'state';
        X.Insert();
        X.Consistent(false);
    end;

    local procedure TestFieldFails()
    var
        Y: Record "GRA Y";
    begin
        Y.Init();
        Y.TestField(Name);
    end;

    procedure ViewX(var X: Record "GRA X"): Text
    var
        Group: Integer;
        G0: Text;
        G2: Text;
    begin
        Group := X.FilterGroup();
        X.FilterGroup(0);
        G0 := 'id:' + X.GetFilter(Id) + ' name:' + X.GetFilter(Name) + ' df:' + Format(X.GetFilter("Date Filter") <> '');
        X.FilterGroup(2);
        G2 := X.GetFilter(Name);
        X.FilterGroup(Group);
        exit(StrSubstNo('fg=%1 g0=[%2] g2=[%3] mo=%4 mark=%5 n=%6', Group, G0, G2, X.MarkedOnly(), X.Mark(), X.Count()));
    end;

    procedure ViewY(var Y: Record "GRA Y"): Text
    var
        Group: Integer;
        G0: Text;
        G2: Text;
    begin
        Group := Y.FilterGroup();
        Y.FilterGroup(0);
        G0 := 'id:' + Y.GetFilter(Id) + ' name:' + Y.GetFilter(Name) + ' df:' + Format(Y.GetFilter("Date Filter") <> '');
        Y.FilterGroup(2);
        G2 := Y.GetFilter(Name);
        Y.FilterGroup(Group);
        exit(StrSubstNo('fg=%1 g0=[%2] g2=[%3] mo=%4 mark=%5 n=%6', Group, G0, G2, Y.MarkedOnly(), Y.Mark(), Y.Count()));
    end;

    procedure ViewZ(var Z: Record "GRA Z"): Text
    var
        Group: Integer;
        G0: Text;
        G2: Text;
    begin
        Group := Z.FilterGroup();
        Z.FilterGroup(0);
        G0 := 'id:' + Z.GetFilter(Id) + ' name:' + Z.GetFilter(Name) + ' df:' + Format(Z.GetFilter("Date Filter") <> '');
        Z.FilterGroup(2);
        G2 := Z.GetFilter(Name);
        Z.FilterGroup(Group);
        exit(StrSubstNo('fg=%1 g0=[%2] g2=[%3] mo=%4 mark=%5 n=%6', Group, G0, G2, Z.MarkedOnly(), Z.Mark(), Z.Count()));
    end;
}

// The inner codeunit for a record of GRA X (the table the steps mark first), and for a temporary GRA X record.
codeunit 99571 "GRA Inner X"
{
    TableNo = "GRA X";

    trigger OnRun()
    var
        Steps: Codeunit "GRA Steps";
        Mode: Codeunit "GRA Mode";
        NoY: Record "GRA Y";
        NoZ: Record "GRA Z";
    begin
        Mode.Log('in=' + Rec.Name + ' ' + Steps.ViewX(Rec));
        Steps.DoSteps(Rec, NoY, NoZ, 'x');
    end;
}

// The inner codeunit for a record of GRA Y (the table the steps mark second).
codeunit 99572 "GRA Inner Y"
{
    TableNo = "GRA Y";

    trigger OnRun()
    var
        Steps: Codeunit "GRA Steps";
        Mode: Codeunit "GRA Mode";
        NoX: Record "GRA X";
        NoZ: Record "GRA Z";
    begin
        Mode.Log('in=' + Rec.Name + ' ' + Steps.ViewY(Rec));
        Steps.DoSteps(NoX, Rec, NoZ, 'y');
    end;
}

// The inner codeunit for a record of GRA Z (a table no mark names).
codeunit 99573 "GRA Inner Z"
{
    TableNo = "GRA Z";

    trigger OnRun()
    var
        Steps: Codeunit "GRA Steps";
        Mode: Codeunit "GRA Mode";
        NoX: Record "GRA X";
        NoY: Record "GRA Y";
    begin
        Mode.Log('in=' + Rec.Name + ' ' + Steps.ViewZ(Rec));
        Steps.DoSteps(NoX, NoY, Rec, 'z');
    end;
}

codeunit 99574 "GRA Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Mode: Codeunit "GRA Mode";
        Steps: Codeunit "GRA Steps";

    // Every cell starts with two committed rows in GRA X, GRA Y and GRA Z: Id 1 'caller' and Id 2 'other'. GRA W is empty.
    local procedure Initialize(NewSteps: Text)
    var
        X: Record "GRA X";
        Y: Record "GRA Y";
        Z: Record "GRA Z";
        W: Record "GRA W";
    begin
        X.Consistent(true);
        Y.Consistent(true);
        Z.Consistent(true);
        W.Consistent(true);
        X.DeleteAll();
        Y.DeleteAll();
        Z.DeleteAll();
        W.DeleteAll();
        X.Id := 1;
        X.Name := 'caller';
        X.Insert();
        X.Id := 2;
        X.Name := 'other';
        X.Insert();
        Y.Id := 1;
        Y.Name := 'caller';
        Y.Insert();
        Y.Id := 2;
        Y.Name := 'other';
        Y.Insert();
        Z.Id := 1;
        Z.Name := 'caller';
        Z.Insert();
        Z.Id := 2;
        Z.Name := 'other';
        Z.Insert();
        Commit();
        ClearLastError();
        Mode.Set(NewSteps);
    end;

    local procedure Rows(): Text
    var
        X: Record "GRA X";
        Y: Record "GRA Y";
        Z: Record "GRA Z";
        W: Record "GRA W";
        Names: Text;
    begin
        if X.FindSet() then
            repeat
                Names += X.Name + ';';
            until X.Next() = 0;
        Names += '] y=[';
        if Y.FindSet() then
            repeat
                Names += Y.Name + ';';
            until Y.Next() = 0;
        Names += '] z=[';
        if Z.FindSet() then
            repeat
                Names += Z.Name + ';';
            until Z.Next() = 0;
        exit('x=[' + Names + '] w=' + Format(W.Count()));
    end;

    // The rows a commit made durable: an unrelated error undoes every write since the last commit.
    local procedure DurableRows(): Text
    begin
        asserterror Error('unrelated');
        ClearLastError();
        exit(Rows());
    end;

    // The argument's filters, set by the caller before the run (the record is on the row 'caller'):
    //   '' none; key = SetRange(Id, 1); name = SetRange(Name, 'caller'); filt = SetFilter(Name, 'call*|zzz'); marked = Mark(true)
    //   and MarkedOnly(true); two = SetRange(Id, 1) and SetRange(Name, 'caller'); g2 = SetRange(Name, 'caller') in FilterGroup 2,
    //   back to group 0; cur2 = the same, left in group 2; range = SetRange(Id, 0, 5); expr = SetFilter(Name, '<>zzz');
    //   flow = SetRange("Date Filter", 0D, WorkDate()) on the FlowFilter field; mark = Mark(true) without MarkedOnly.
    local procedure PrepareX(var X: Record "GRA X"; Filter: Text)
    begin
        case Filter of
            'key':
                X.SetRange(Id, 1);
            'name':
                X.SetRange(Name, 'caller');
            'filt':
                X.SetFilter(Name, 'call*|zzz');
            'marked':
                begin
                    X.Mark(true);
                    X.MarkedOnly(true);
                end;
        end;
    end;

    local procedure PrepareY(var Y: Record "GRA Y"; Filter: Text)
    begin
        case Filter of
            'key':
                Y.SetRange(Id, 1);
        end;
    end;

    local procedure PrepareZ(var Z: Record "GRA Z"; Filter: Text)
    begin
        case Filter of
            'key':
                Z.SetRange(Id, 1);
            'name':
                Z.SetRange(Name, 'caller');
            'filt':
                Z.SetFilter(Name, 'call*|zzz');
            'marked':
                begin
                    Z.Mark(true);
                    Z.MarkedOnly(true);
                end;
            'two':
                begin
                    Z.SetRange(Id, 1);
                    Z.SetRange(Name, 'caller');
                end;
            'g2', 'cur2':
                begin
                    Z.FilterGroup(2);
                    Z.SetRange(Name, 'caller');
                    if Filter = 'g2' then
                        Z.FilterGroup(0);
                end;
            'range':
                Z.SetRange(Id, 0, 5);
            'expr':
                Z.SetFilter(Name, '<>zzz');
            'flow':
                Z.SetRange("Date Filter", 0D, WorkDate());
            'mark':
                Z.Mark(true);
        end;
    end;

    // Runs the inner codeunit with the record kind: z / x / y = the row 'caller' of GRA Z / GRA X / GRA Y, tmp = a temporary GRA X
    // record with one row (Id 1, 'temp'). ArgView: the argument's Name and view after the run.
    local procedure RunRec(Kind: Text; Filter: Text; var ArgView: Text) Ok: Boolean
    var
        X: Record "GRA X";
        Y: Record "GRA Y";
        Z: Record "GRA Z";
        TempX: Record "GRA X" temporary;
    begin
        case Kind of
            'z':
                begin
                    Z.Get(1);
                    PrepareZ(Z, Filter);
                    Ok := Codeunit.Run(Codeunit::"GRA Inner Z", Z);
                    ArgView := Z.Name + ' ' + Steps.ViewZ(Z);
                end;
            'x':
                begin
                    X.Get(1);
                    PrepareX(X, Filter);
                    Ok := Codeunit.Run(Codeunit::"GRA Inner X", X);
                    ArgView := X.Name + ' ' + Steps.ViewX(X);
                end;
            'y':
                begin
                    Y.Get(1);
                    PrepareY(Y, Filter);
                    Ok := Codeunit.Run(Codeunit::"GRA Inner Y", Y);
                    ArgView := Y.Name + ' ' + Steps.ViewY(Y);
                end;
            'tmp':
                begin
                    TempX.Id := 1;
                    TempX.Name := 'temp';
                    TempX.Insert();
                    PrepareX(TempX, Filter);
                    Ok := Codeunit.Run(Codeunit::"GRA Inner X", TempX);
                    ArgView := TempX.Name + ' ' + Steps.ViewX(TempX);
                end;
        end;
    end;

    // CallerMarks: the caller marks GRA X with Consistent(false) on its own variable before the run.
    local procedure RunThenEnd(Kind: Text; Filter: Text; CallerMarks: Boolean)
    var
        CallerX: Record "GRA X";
        Ok: Boolean;
        ArgView: Text;
    begin
        if CallerMarks then
            CallerX.Consistent(false);
        Ok := RunRec(Kind, Filter, ArgView);
        Mode.Log('run=' + Format(Ok));
        Mode.Log('text=' + GetLastErrorText());
        Mode.Log('code=' + GetLastErrorCode());
        Mode.Log('arg=' + ArgView);
        ClearLastError();
        Error('END');
    end;

    local procedure CommitThenEnd()
    begin
        Commit();
        Error('END');
    end;

    // The guarded run under asserterror, ending in Error('END'), so a run that raises and one that returns are both read; then a
    // Commit in the caller; then the durable rows.
    local procedure Cell(var Observer: Codeunit "Probe Observer"; Kind: Text; Filter: Text; NewSteps: Text; CallerMarks: Boolean)
    begin
        Initialize(NewSteps);
        asserterror RunThenEnd(Kind, Filter, CallerMarks);
        Observer.ObserveError('run end');
        Observer.Observe('log', Mode.GetLog());
        asserterror CommitThenEnd();
        Observer.ObserveError('commit');
        Observer.Observe('durable rows', DurableRows());
    end;

    // ---- issue 9157: the argument sets the first mark, a database variable the second, no Modify of the argument before ----

    [Test]
    procedure RecZ_MarkRec_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', '', 'frec,fya,err', false);
        Observer.Finish();
    end;

    [Test]
    procedure RecZ_MarkRec_MarkYByA_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', '', 'frec,fya', false);
        Observer.Finish();
    end;

    [Test]
    procedure RecX_MarkRec_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'x', '', 'frec,fya,err', false);
        Observer.Finish();
    end;

    [Test]
    procedure RecXKey_MarkRec_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'x', 'key', 'frec,fya,err', false);
        Observer.Finish();
    end;

    [Test]
    procedure RecY_MarkRec_MarkXByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'y', '', 'frec,fxa,err', false);
        Observer.Finish();
    end;

    [Test]
    procedure RecTemp_MarkRec_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'tmp', '', 'frec,fya,err', false);
        Observer.Finish();
    end;

    [Test]
    procedure RecTemp_MarkRec_MarkYByA_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'tmp', '', 'frec,fya', false);
        Observer.Finish();
    end;

    [Test]
    procedure RecTemp_ModifyRec_MarkRec_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'tmp', '', 'modrec,frec,fya,err', false);
        Observer.Finish();
    end;

    [Test]
    procedure RecZKey_MarkRec_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', 'key', 'frec,fya,err', false);
        Observer.Finish();
    end;

    [Test]
    procedure RecZKey_ModifyRec_MarkRec_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', 'key', 'modrec,frec,fya,err', false);
        Observer.Finish();
    end;

    [Test]
    procedure RecZName_MarkRec_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', 'name', 'frec,fya,err', false);
        Observer.Finish();
    end;

    [Test]
    procedure RecZFilter_MarkRec_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', 'filt', 'frec,fya,err', false);
        Observer.Finish();
    end;

    [Test]
    procedure RecZMarkedOnly_MarkRec_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', 'marked', 'frec,fya,err', false);
        Observer.Finish();
    end;

    [Test]
    procedure RecTempKey_MarkRec_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'tmp', 'key', 'frec,fya,err', false);
        Observer.Finish();
    end;

    [Test]
    procedure RecTempName_MarkRec_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'tmp', 'name', 'frec,fya,err', false);
        Observer.Finish();
    end;

    [Test]
    procedure RecTempFilter_MarkRec_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'tmp', 'filt', 'frec,fya,err', false);
        Observer.Finish();
    end;

    [Test]
    procedure RecTempMarkedOnly_MarkRec_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'tmp', 'marked', 'frec,fya,err', false);
        Observer.Finish();
    end;

    // ---- issue 9184: a mark the argument itself released (Consistent(true) on the argument) ----

    [Test]
    procedure RecX_MarkXByA_TrueXByRec_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'x', '', 'fxa,trec', false);
        Observer.Finish();
    end;

    [Test]
    procedure RecX_MarkXByA_TrueXByRec_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'x', '', 'fxa,trec,fya,err', false);
        Observer.Finish();
    end;

    [Test]
    procedure RecX_MarkXByA_TrueXByRec_MarkYByA_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'x', '', 'fxa,trec,fya', false);
        Observer.Finish();
    end;

    [Test]
    procedure RecXKey_MarkXByA_TrueXByRec_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'x', 'key', 'fxa,trec,fya,err', false);
        Observer.Finish();
    end;

    [Test]
    procedure RecX_MarkXByA_TrueXByRec_MarkXByC_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'x', '', 'fxa,trec,fxc,fya,err', false);
        Observer.Finish();
    end;

    [Test]
    procedure RecX_MarkXByA_TrueXByRec_MarkXByC_MarkYByA_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'x', '', 'fxa,trec,fxc,fya', false);
        Observer.Finish();
    end;

    [Test]
    procedure RecX_MarkXByA_TrueXByRec_MarkXByC_TrueXByA_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'x', '', 'fxa,trec,fxc,txa', false);
        Observer.Finish();
    end;

    [Test]
    procedure RecY_MarkXByA_MarkYByA_TrueYByRec_MarkYByC_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'y', '', 'fxa,fya,trec,fyc,err', false);
        Observer.Finish();
    end;

    [Test]
    procedure RecYKey_MarkXByA_MarkYByA_TrueYByRec_MarkYByC_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'y', 'key', 'fxa,fya,trec,fyc,err', false);
        Observer.Finish();
    end;

    [Test]
    procedure RecY_MarkXByA_MarkYByA_TrueYByRec_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'y', '', 'fxa,fya,trec', false);
        Observer.Finish();
    end;

    [Test]
    procedure RecTemp_MarkXByA_TrueXByRec_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'tmp', '', 'fxa,trec', false);
        Observer.Finish();
    end;

    [Test]
    procedure RecTemp_MarkXByA_TrueXByRec_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'tmp', '', 'fxa,trec,fya,err', false);
        Observer.Finish();
    end;

    // ---- issue 9151: the end path with a record argument of a table no mark names (GRA Z) ----

    [Test]
    procedure RecZKey_StartX_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', 'key', 'startx,err', false);
        Observer.Finish();
    end;

    [Test]
    procedure RecZTwo_StartX_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', 'two', 'startx,err', false);
        Observer.Finish();
    end;

    [Test]
    procedure RecZG2_StartX_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', 'g2', 'startx,err', false);
        Observer.Finish();
    end;

    [Test]
    procedure RecZCur2_StartX_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', 'cur2', 'startx,err', false);
        Observer.Finish();
    end;

    [Test]
    procedure RecZRange_StartX_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', 'range', 'startx,err', false);
        Observer.Finish();
    end;

    [Test]
    procedure RecZExpr_StartX_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', 'expr', 'startx,err', false);
        Observer.Finish();
    end;

    [Test]
    procedure RecZFlow_StartX_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', 'flow', 'startx,err', false);
        Observer.Finish();
    end;

    [Test]
    procedure RecZMark_StartX_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', 'mark', 'startx,err', false);
        Observer.Finish();
    end;

    [Test]
    procedure RecZTwo_StartX_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', 'two', 'startx,fya,err', false);
        Observer.Finish();
    end;

    [Test]
    procedure RecZ_StartX_GetFails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', '', 'startx,getfail', false);
        Observer.Finish();
    end;

    [Test]
    procedure RecZ_StartX_TestFieldFails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', '', 'startx,testfield', false);
        Observer.Finish();
    end;

    [Test]
    procedure RecZTwo_StartX_GetFails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', 'two', 'startx,getfail', false);
        Observer.Finish();
    end;

    [Test]
    procedure RecZ_StartX_MarkYByA_GetFails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', '', 'startx,fya,getfail', false);
        Observer.Finish();
    end;

    [Test]
    procedure RecZ_StartX_MarkYByA_TestFieldFails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', '', 'startx,fya,testfield', false);
        Observer.Finish();
    end;

    [Test]
    procedure RecZ_StartX_MarkYByA_MarkWByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', '', 'startx,fya,fwa,err', false);
        Observer.Finish();
    end;

    [Test]
    procedure RecZ_StartX_MarkYByA_MarkWByA_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', '', 'startx,fya,fwa', false);
        Observer.Finish();
    end;

    [Test]
    procedure RecZ_SetRec_StartX_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', '', 'setrec,startx,err', false);
        Observer.Finish();
    end;

    [Test]
    procedure RecZTwo_StartX_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', 'two', 'startx', false);
        Observer.Finish();
    end;

    [Test]
    procedure RecZExpr_StartX_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', 'expr', 'startx', false);
        Observer.Finish();
    end;

    [Test]
    procedure RecZCur2_StartX_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', 'cur2', 'startx', false);
        Observer.Finish();
    end;

    [Test]
    procedure RecZMark_StartX_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', 'mark', 'startx', false);
        Observer.Finish();
    end;

    [Test]
    procedure RecZ_SetRec_StartX_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', '', 'setrec,startx', false);
        Observer.Finish();
    end;

    [Test]
    procedure RecZTwo_CallerMarks_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', 'two', 'err', true);
        Observer.Finish();
    end;

    [Test]
    procedure RecZTwo_CallerMarks_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', 'two', '', true);
        Observer.Finish();
    end;
}
