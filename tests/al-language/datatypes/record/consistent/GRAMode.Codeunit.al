// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-consistent-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/codeunit/codeunit-run-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-filtergroup-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 99565-99587 (GRA X, GRA Y, GRA Z, GRA W, GRA Mode, GRA Steps,
//   GRA Inner X, GRA Inner Y, GRA Inner Z, GRA Tests, GRA List Z, GRA Sheet Z, GRA Kind, GRA V, GRA P, GRA Inner V, GRA Inner P,
//   GRA List V, GRA Run V, GRA Inner N, GRA Outer X, GRA Outer Z, GRA Outer N)
// Probe: from al-runner issues 9151, 9157 and 9184 (follow-ups of issue 8970). Same cell shape as ConsistentGuardedRunRecFail.al
//   (the inner codeunit of Codeunit.Run(Id, Rec) marks tables with Consistent(false), then ends or fails), with the record argument
//   shapes those files leave out.
// Area: Codeunit.Run(Id, Rec) under asserterror, ending in Error('END') (Cell), then a Commit in the caller, then the durable rows.
//   - Argument: RecZ (row 'caller' of GRA Z, a table no step marks unless MarkRec), RecX (row 'caller' of GRA X, the table marked
//     first), RecY (row 'caller' of GRA Y, the table marked second), RecTemp (a temporary GRA X record, one row 'temp').
//   - Filters the caller sets on the argument before the run (the suffix after the kind): Key SetRange(Id, 1); Name
//     SetRange(Name, 'caller'); Filter SetFilter(Name, 'call*|zzz'); MarkedOnly Mark(true) and MarkedOnly(true); Two SetRange(Id, 1)
//     and SetRange(Name, 'caller'); G2 SetRange(Name, 'caller') in FilterGroup 2, back to group 0; Cur2 the same, left in group 2;
//     Range SetRange(Id, 0, 5); Expr SetFilter(Name, '<>zzz'); Flow SetRange("Date Filter", 0D, WorkDate()) on a FlowFilter field;
//     Mark Mark(true) without MarkedOnly.
//   - Steps of the inner codeunit (see "GRA Steps"): MarkRec / TrueXByRec / TrueYByRec = Consistent(false) / Consistent(true) on the
//     argument; ModifyRec = Modify of the argument; SetRec = SetRange(Name, 'other') on the argument; StartX = insert into GRA X and
//     Consistent(false) on the same local variable; MarkXByA, MarkXByC, MarkYByA, MarkYByC, MarkWByA, TrueXByA = Consistent on local
//     variables; Fails = Error('inner failed'); GetFails = Get of a missing GRA Y row; TestFieldFails = TestField on an empty Name;
//     Ends = no error. MarkTempX / TrueTempX / MarkTempZ = Consistent(false) / (true) on a temporary local variable of GRA X / GRA Z.
//   - What the caller does before the run: CallerMarks = Consistent(false) on its variable of GRA X; CallerMarksReleased = the same,
//     then Consistent(true) on that variable; CallerMarksReleasedByB = then Consistent(true) on another variable of GRA X;
//     CallerMarksTemp = Consistent(false) on a temporary GRA X variable; CallerMarksTempReleased = then Consistent(true) on it.
//   - More filters: G2Key SetRange(Id, 1) in FilterGroup 2, back to group 0; G2Mix SetRange(Name, 'caller') in group 2 and
//     SetRange("Date Filter", 0D, WorkDate()) in group 0 (no page; the shape a page view gives).
//   - Page cells: PageZRec / PageZAssign / PageZCopy = the action of the list page GRA List Z (SourceTableView Id 1..5) runs the inner
//     codeunit on Rec, on a variable assigned from Rec (Z := Rec), on a variable that copies Rec (Z.Copy(Rec)); SheetZRec = the action
//     of the Worksheet page GRA Sheet Z (no view) runs it on Rec. The test opens the page with OpenView, goes to the first row
//     ('caller') and invokes the action under asserterror.
//   - Lifted marks (runner PR 9421, clause 4): a mark the argument set (MarkRec), released (TrueXByRec) or marked again (MarkRec
//     after MarkXByA), which a Consistent(true) lifts again inside the run (TrueRec by the argument, TrueXByA by the setter), with
//     controls that leave out the argument's Consistent calls.
//   - Enum shapes: RecV = the row Order '1' 'caller' of GRA V (primary key Enum "Doc Kind" then Code "No."), RecP = the row Id 1
//     'caller' of GRA P (one-field key, Enum Kind outside it). PageMix = SetRange of the Enum field to Order in filter group 2 and
//     SetRange("Date Filter", 0D, WorkDate()) in group 0; PageMixKey adds SetFilter("No.", '1') (GRA V) or SetRange(Id, 1) (GRA P).
//     MarkVByA / TrueVByA / MarkPByA / TruePByA = Consistent on a local variable of the argument's table; these and MarkRec / TrueRec
//     run before the other steps. PageVRec = the action of the list page GRA List V (SourceTableView "Doc Kind" = const(Order))
//     passes the page's Rec to one codeunit method (GRA Run V), which runs GRA Inner V guarded on it.
//   - NoRec (issue 9441): Codeunit.Run of GRA Inner N, without a record, which logs 'in' when OnRun starts and 'out' at its end.
//   - Groups: issue 9157 (the argument sets the first mark, a database variable the second), issue 9184 (a mark the argument itself
//     releases), issue 9151 (the end path with an argument of a table no mark names, more filter shapes, other inner errors).
//   Each cell reads: the run's error, the log (the inner codeunit's view of the argument: Name, current filter group, the Id and Name
//   filters of group 0, whether group 0 has a Date Filter, the Name filter of group 2, MarkedOnly, Mark, count; then the return
//   value, the last error text and code, and the same view of the argument after the run), the error of a later Commit, and the
//   rows that are durable. Every cell starts with two committed rows ('caller', 'other') in GRA X, GRA Y and GRA Z.
// The values are what BC produced. What BC did:
//   - Every cell whose inner codeunit fails (Error, a failing Get, a failing TestField): the guarded run returns No; the last error
//     is the inner error (Dialog 'inner failed'; DB:RecordNotFound; TestField); the marks are dropped, a later Commit does not
//     raise, and only the committed rows are durable. This holds for every argument (RecZ, RecX, RecY, RecTemp), every filter
//     shape above, the argument marking first, with or without a Modify before, a mark the argument released with
//     Consistent(true), two or three marked tables, and a filter the inner codeunit sets on its argument.
//   - The inner codeunit sees the argument with the caller's filters, filter group, MarkedOnly and Mark; after the run the argument
//     has the same view (the inner SetRange(Name, 'other') does not reach the caller's record), and its Name is unchanged.
//   - Every cell whose inner codeunit ends normally while a mark is held: the guarded run raises DB:TableInConsistent naming the
//     table marked first (GRA Z for RecZ_MarkRec_MarkYByA_Ends; GRA X when the first mark is Consistent(false) on a temporary GRA X
//     record, RecTemp_MarkRec_MarkYByA_Ends); the run does not return.
//   - Consistent(true) on the argument does not release a mark set by another variable of the same table (RecX_MarkXByA_TrueXByRec_Ends
//     and RecTemp_MarkXByA_TrueXByRec_Ends raise naming GRA X).
//   - CallerMarks, CallerMarksReleasedByB, CallerMarksTemp: the guarded run raises DB:TableInConsistent naming GRA X before the inner
//     codeunit runs (the log is empty), whether the inner codeunit would fail or end. A mark set on a temporary record names its table.
//   - CallerMarksReleased and CallerMarksTempReleased (released by the same variable): the run behaves as without a caller mark (it
//     returns Yes when the inner codeunit ends without marks; the inner marks decide otherwise).
//   - Marks set inside the run by a temporary local variable count as marks of its table: MarkTempX_Ends raises naming GRA X,
//     MarkTempZ_Ends naming GRA Z; Consistent(true) on the same temporary variable releases it (MarkTempX_TrueTempX_Ends returns Yes);
//     Consistent(true) on the argument does not (RecX_MarkTempX_TrueXByRec_Ends raises naming GRA X).
//   - Page cells: the same outcomes, with the codes wrapped by the TestPage action (TestWrapped:Dialog for the caller's END after a
//     run that returned No, TestWrapped:CSide for the inconsistency error). The inner codeunit sees the page view in filter group 2
//     (Id 1..5) for Rec and for Copy(Rec); a variable assigned from Rec (Z := Rec) carries no filter. The Worksheet page gives the
//     same as the list page without a view.
//   - Lifted marks (clause 4): a mark that a Consistent(true) lifts during the run no longer counts, whoever set, released or marked
//     it again. The result is the same as the control without the argument's Consistent calls: Fails cells return No with Dialog;
//     Ends cells raise naming the first table still marked (GRA Y after X is lifted, GRA W in the fail-arm sequence) or return Yes
//     when nothing is left. Consistent(true) by the setter lifts the mark even when the argument marked the table again
//     (MarkXByA_MarkRec_TrueXByA ends naming GRA Y); Consistent(true) by the argument after MarkXByA_MarkRec does not (the setter
//     still holds X: MarkXByA_MarkRec_TrueRec_MarkYByA_Ends and RecY_MarkXByA_MarkRec_TrueRec_Ends raise naming GRA X).
//   - The same holds for the Enum shapes (RecV, RecP with PageMix and PageMixKey: Fails returns No with Dialog, Ends raises naming
//     GRA X) and for the page cells (PageZRec, SheetZRec, PageVRec: TestWrapped:CSide naming GRA X when a mark is held at the end,
//     TestWrapped:Dialog with the run's Yes or No otherwise). PageVRec: the inner codeunit sees the view Order in filter group 2.
//   - Issue 9441: with a caller mark still held (CallerMarks, CallerMarksReleasedByB, CallerMarksTemp) the guarded run raises
//     DB:TableInConsistent naming GRA X before OnRun runs: the log stays empty (no 'in'), with and without a record argument,
//     whether the inner codeunit would fail, end, or mark itself. Released by the same variable: OnRun runs to its end ('in;out').
//     A mark set inside OnRun raises at the end, after OnRun ran ('in;out', NoRec_StartX_Ends).
// Not measured (a runtime must refuse these): nested (not top-level) runs; a Commit inside the inner codeunit with these argument
//   shapes; a filtered argument of GRA Y other than Key; a record argument passed to a codeunit instance (Codeunit.Run on a variable);
//   reading the argument's fields other than Name after the run; page types other than List and Worksheet; TestPage filters on the
//   page cells; a caller mark released by a temporary variable of the same table.
// local object: the tests must commit (a guarded Codeunit.Run commits), and the inner codeunit is the code under test.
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

// A list page with a view (SourceTableView puts Id 1..5 into filter group 2). The actions run the inner codeunit on the page's Rec
// (RunRec), on a variable assigned from Rec (RunAssign: Z := Rec) and on a variable that copies Rec (RunCopy: Z.Copy(Rec)), then
// log as the codeunit cells do and end in Error('END').
page 99575 "GRA List Z"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "GRA Z";
    SourceTableView = where(Id = filter(1 .. 5));

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RunRec)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    RunAndLog(Rec);
                end;
            }
            action(RunAssign)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Z: Record "GRA Z";
                begin
                    Z := Rec;
                    RunAndLog(Z);
                end;
            }
            action(RunCopy)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Z: Record "GRA Z";
                begin
                    Z.Copy(Rec);
                    RunAndLog(Z);
                end;
            }
        }
    }

    local procedure RunAndLog(var Z: Record "GRA Z")
    var
        Mode: Codeunit "GRA Mode";
        Steps: Codeunit "GRA Steps";
        Ok: Boolean;
    begin
        Ok := Codeunit.Run(Codeunit::"GRA Inner Z", Z);
        Mode.Log('run=' + Format(Ok));
        Mode.Log('text=' + GetLastErrorText());
        Mode.Log('code=' + GetLastErrorCode());
        Mode.Log('arg=' + Z.Name + ' ' + Steps.ViewZ(Z));
        ClearLastError();
        Error('END');
    end;
}

// A Worksheet page without a view; its action runs the inner codeunit on the page's Rec directly.
page 99576 "GRA Sheet Z"
{
    PageType = Worksheet;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "GRA Z";

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RunRec)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Mode: Codeunit "GRA Mode";
                    Steps: Codeunit "GRA Steps";
                    Ok: Boolean;
                begin
                    Ok := Codeunit.Run(Codeunit::"GRA Inner Z", Rec);
                    Mode.Log('run=' + Format(Ok));
                    Mode.Log('text=' + GetLastErrorText());
                    Mode.Log('code=' + GetLastErrorCode());
                    Mode.Log('arg=' + Rec.Name + ' ' + Steps.ViewZ(Rec));
                    ClearLastError();
                    Error('END');
                end;
            }
        }
    }
}

// Clause (4) of runner PR 9421: the Enum shapes. GRA Kind is the Enum of the page-style filters.
enum 99577 "GRA Kind"
{
    Extensible = false;

    value(0; Quote) { }
    value(1; Order) { }
    value(2; Invoice) { }
}

// A table whose primary key is an Enum field then a Code field (the two-key and page view shapes).
table 99578 "GRA V"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Doc Kind"; Enum "GRA Kind") { }
        field(2; "No."; Code[20]) { }
        field(3; Name; Text[30]) { }
        field(4; "Date Filter"; Date) { FieldClass = FlowFilter; }
    }

    keys
    {
        key(PK; "Doc Kind", "No.") { Clustered = true; }
    }
}

// A table with a one-field primary key and an Enum field outside it (the PageMix shape of a one-field key).
table 99579 "GRA P"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Kind; Enum "GRA Kind") { }
        field(3; Name; Text[30]) { }
        field(4; "Date Filter"; Date) { FieldClass = FlowFilter; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

// A list page of GRA V with a view on the Enum key field (filter group 2). Its action passes the page's Rec to one codeunit method,
// which runs the inner codeunit guarded on it; then the action ends in Error('END').
page 99582 "GRA List V"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "GRA V";
    SourceTableView = where("Doc Kind" = const(Order));
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RunRec)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    RunV: Codeunit "GRA Run V";
                begin
                    RunV.RunPageRec(Rec);
                    Error('END');
                end;
            }
        }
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
        TempXA: Record "GRA X" temporary;
        TempZA: Record "GRA Z" temporary;
        Step: Text;
    begin
        foreach Step in Mode.Get().Split(',') do
            case Step of
                'ftmpx':
                    TempXA.Consistent(false);
                'ttmpx':
                    TempXA.Consistent(true);
                'ftmpz':
                    TempZA.Consistent(false);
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
        if Z.GetFilter(Id) <> '' then
            G2 += ' id:' + Z.GetFilter(Id);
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

// The inner codeunit for a record of GRA V. Before the shared steps it runs, in order, the steps on its own table: frec / trec =
// Consistent(false) / (true) on the argument, foa / toa = on a local variable of GRA V. Then the shared steps of "GRA Steps" (which
// skip these four).
codeunit 99580 "GRA Inner V"
{
    TableNo = "GRA V";

    trigger OnRun()
    var
        Steps: Codeunit "GRA Steps";
        Mode: Codeunit "GRA Mode";
        VA: Record "GRA V";
        NoX: Record "GRA X";
        NoY: Record "GRA Y";
        NoZ: Record "GRA Z";
        Step: Text;
    begin
        Mode.Log('in=' + Rec.Name + ' ' + View(Rec));
        foreach Step in Mode.Get().Split(',') do
            case Step of
                'frec':
                    Rec.Consistent(false);
                'trec':
                    Rec.Consistent(true);
                'foa':
                    VA.Consistent(false);
                'toa':
                    VA.Consistent(true);
            end;
        Steps.DoSteps(NoX, NoY, NoZ, 'v');
    end;

    procedure View(var V: Record "GRA V"): Text
    var
        Group: Integer;
        G0: Text;
        G2: Text;
    begin
        Group := V.FilterGroup();
        V.FilterGroup(0);
        G0 := 'no:' + V.GetFilter("No.") + ' df:' + Format(V.GetFilter("Date Filter") <> '');
        V.FilterGroup(2);
        G2 := V.GetFilter("Doc Kind");
        V.FilterGroup(Group);
        exit(StrSubstNo('fg=%1 g0=[%2] g2=[%3] n=%4', Group, G0, G2, V.Count()));
    end;
}

// The inner codeunit for a record of GRA P; same own-table steps as "GRA Inner V".
codeunit 99581 "GRA Inner P"
{
    TableNo = "GRA P";

    trigger OnRun()
    var
        Steps: Codeunit "GRA Steps";
        Mode: Codeunit "GRA Mode";
        PA: Record "GRA P";
        NoX: Record "GRA X";
        NoY: Record "GRA Y";
        NoZ: Record "GRA Z";
        Step: Text;
    begin
        Mode.Log('in=' + Rec.Name + ' ' + View(Rec));
        foreach Step in Mode.Get().Split(',') do
            case Step of
                'frec':
                    Rec.Consistent(false);
                'trec':
                    Rec.Consistent(true);
                'foa':
                    PA.Consistent(false);
                'toa':
                    PA.Consistent(true);
            end;
        Steps.DoSteps(NoX, NoY, NoZ, 'p');
    end;

    procedure View(var P: Record "GRA P"): Text
    var
        Group: Integer;
        G0: Text;
        G2: Text;
    begin
        Group := P.FilterGroup();
        P.FilterGroup(0);
        G0 := 'id:' + P.GetFilter(Id) + ' df:' + Format(P.GetFilter("Date Filter") <> '');
        P.FilterGroup(2);
        G2 := P.GetFilter(Kind);
        P.FilterGroup(Group);
        exit(StrSubstNo('fg=%1 g0=[%2] g2=[%3] n=%4', Group, G0, G2, P.Count()));
    end;
}

// What the action of "GRA List V" calls: runs the inner codeunit guarded on the page's Rec itself and logs the outcome.
codeunit 99583 "GRA Run V"
{
    procedure RunPageRec(var PageRec: Record "GRA V")
    var
        Mode: Codeunit "GRA Mode";
        InnerV: Codeunit "GRA Inner V";
        Ok: Boolean;
    begin
        Ok := Codeunit.Run(Codeunit::"GRA Inner V", PageRec);
        Mode.Log('run=' + Format(Ok));
        Mode.Log('text=' + GetLastErrorText());
        Mode.Log('code=' + GetLastErrorCode());
        Mode.Log('arg=' + PageRec.Name + ' ' + InnerV.View(PageRec));
        ClearLastError();
    end;
}

// An inner codeunit without a record (issue 9441): logs 'in' when OnRun starts and 'out' after the shared steps.
codeunit 99584 "GRA Inner N"
{
    trigger OnRun()
    var
        Steps: Codeunit "GRA Steps";
        Mode: Codeunit "GRA Mode";
        NoX: Record "GRA X";
        NoY: Record "GRA Y";
        NoZ: Record "GRA Z";
    begin
        Mode.Log('in');
        Steps.DoSteps(NoX, NoY, NoZ, 'n');
        Mode.Log('out');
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
            'g2':
                begin
                    X.FilterGroup(2);
                    X.SetRange(Name, 'caller');
                    X.FilterGroup(0);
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
            'g2key':
                begin
                    Z.FilterGroup(2);
                    Z.SetRange(Id, 1);
                    Z.FilterGroup(0);
                end;
            'g2mix':
                begin
                    Z.FilterGroup(2);
                    Z.SetRange(Name, 'caller');
                    Z.FilterGroup(0);
                    Z.SetRange("Date Filter", 0D, WorkDate());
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
    // record with one row (Id 1, 'temp'), v / p = the row 'caller' of GRA V / GRA P, n = no record (GRA Inner N). ArgView: the
    // argument's Name and view after the run.
    local procedure RunRec(Kind: Text; Filter: Text; var ArgView: Text) Ok: Boolean
    var
        X: Record "GRA X";
        Y: Record "GRA Y";
        Z: Record "GRA Z";
        TempX: Record "GRA X" temporary;
        V: Record "GRA V";
        P: Record "GRA P";
        InnerV: Codeunit "GRA Inner V";
        InnerP: Codeunit "GRA Inner P";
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
            'v':
                begin
                    V.Get(V."Doc Kind"::Order, '1');
                    PrepareV(V, Filter);
                    Ok := Codeunit.Run(Codeunit::"GRA Inner V", V);
                    ArgView := V.Name + ' ' + InnerV.View(V);
                end;
            'p':
                begin
                    P.Get(1);
                    PrepareP(P, Filter);
                    Ok := Codeunit.Run(Codeunit::"GRA Inner P", P);
                    ArgView := P.Name + ' ' + InnerP.View(P);
                end;
            'n':
                begin
                    Ok := Codeunit.Run(Codeunit::"GRA Inner N");
                    ArgView := 'none';
                end;
        end;
    end;

    // CallerMode, what the caller does before the run: '' nothing; mark = Consistent(false) on its variable CallerX of GRA X;
    // markrel = the same, then Consistent(true) on CallerX; markrelb = the same, then Consistent(true) on another variable CallerXB;
    // tmpmark = Consistent(false) on a temporary GRA X variable; tmpmarkrel = the same, then Consistent(true) on it.
    local procedure RunThenEnd(Kind: Text; Filter: Text; CallerMode: Text)
    var
        CallerX: Record "GRA X";
        CallerXB: Record "GRA X";
        TempCallerX: Record "GRA X" temporary;
        Ok: Boolean;
        ArgView: Text;
    begin
        case CallerMode of
            'mark':
                CallerX.Consistent(false);
            'markrel':
                begin
                    CallerX.Consistent(false);
                    CallerX.Consistent(true);
                end;
            'markrelb':
                begin
                    CallerX.Consistent(false);
                    CallerXB.Consistent(true);
                end;
            'tmpmark':
                TempCallerX.Consistent(false);
            'tmpmarkrel':
                begin
                    TempCallerX.Consistent(false);
                    TempCallerX.Consistent(true);
                end;
        end;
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
    local procedure Cell(var Observer: Codeunit "Probe Observer"; Kind: Text; Filter: Text; NewSteps: Text; CallerMode: Text)
    begin
        Initialize(NewSteps);
        asserterror RunThenEnd(Kind, Filter, CallerMode);
        Observer.ObserveError('run end');
        Observer.Observe('log', Mode.GetLog());
        asserterror CommitThenEnd();
        Observer.ObserveError('commit');
        Observer.Observe('durable rows', DurableRows());
    end;

    // The page cells: the page opens on the row 'caller' (the first row), the action runs the inner codeunit and ends in
    // Error('END'); then a Commit in the caller; then the durable rows. Action: rec, assign, copy (GRA List Z), sheet (GRA Sheet Z).
    local procedure PageCell(var Observer: Codeunit "Probe Observer"; ActionName: Text; NewSteps: Text)
    var
        ListZ: TestPage "GRA List Z";
        SheetZ: TestPage "GRA Sheet Z";
    begin
        Initialize(NewSteps);
        if ActionName = 'sheet' then begin
            SheetZ.OpenView();
            SheetZ.First();
            asserterror SheetZ.RunRec.Invoke();
            Observer.ObserveError('run end');
            SheetZ.Close();
        end else begin
            ListZ.OpenView();
            ListZ.First();
            case ActionName of
                'rec':
                    asserterror ListZ.RunRec.Invoke();
                'assign':
                    asserterror ListZ.RunAssign.Invoke();
                'copy':
                    asserterror ListZ.RunCopy.Invoke();
            end;
            Observer.ObserveError('run end');
            ListZ.Close();
        end;
        Observer.Observe('log', Mode.GetLog());
        asserterror CommitThenEnd();
        Observer.ObserveError('commit');
        Observer.Observe('durable rows', DurableRows());
    end;

    // The cells with a GRA V or GRA P argument: as Initialize, plus committed rows in GRA V (Order '1' 'caller', Order '2' 'other',
    // Quote '1' 'quote') and in GRA P (Id 1 Order 'caller', Id 2 Quote 'other').
    local procedure InitializeVP(NewSteps: Text)
    var
        V: Record "GRA V";
        P: Record "GRA P";
    begin
        Initialize(NewSteps);
        V.Consistent(true);
        P.Consistent(true);
        V.DeleteAll();
        P.DeleteAll();
        V."Doc Kind" := V."Doc Kind"::Order;
        V."No." := '1';
        V.Name := 'caller';
        V.Insert();
        V."No." := '2';
        V.Name := 'other';
        V.Insert();
        V."Doc Kind" := V."Doc Kind"::Quote;
        V."No." := '1';
        V.Name := 'quote';
        V.Insert();
        P.Id := 1;
        P.Kind := P.Kind::Order;
        P.Name := 'caller';
        P.Insert();
        P.Id := 2;
        P.Kind := P.Kind::Quote;
        P.Name := 'other';
        P.Insert();
        Commit();
    end;

    // pagemix = SetRange of the Enum field to Order in FilterGroup 2, back to group 0, and SetRange("Date Filter", 0D, WorkDate());
    // pagemixkey = the same plus SetFilter("No.", '1') (GRA V) or SetRange(Id, 1) (GRA P) in group 0.
    local procedure PrepareV(var V: Record "GRA V"; Filter: Text)
    begin
        V.FilterGroup(2);
        V.SetRange("Doc Kind", V."Doc Kind"::Order);
        V.FilterGroup(0);
        V.SetRange("Date Filter", 0D, WorkDate());
        if Filter = 'pagemixkey' then
            V.SetFilter("No.", '1');
    end;

    local procedure PrepareP(var P: Record "GRA P"; Filter: Text)
    begin
        P.FilterGroup(2);
        P.SetRange(Kind, P.Kind::Order);
        P.FilterGroup(0);
        P.SetRange("Date Filter", 0D, WorkDate());
        if Filter = 'pagemixkey' then
            P.SetRange(Id, 1);
    end;

    // The GRA V / GRA P cells: same reads as Cell, with the rows of GRA V and GRA P after the run.
    local procedure CellVP(var Observer: Codeunit "Probe Observer"; Kind: Text; Filter: Text; NewSteps: Text)
    begin
        InitializeVP(NewSteps);
        asserterror RunThenEnd(Kind, Filter, '');
        Observer.ObserveError('run end');
        Observer.Observe('log', Mode.GetLog());
        asserterror CommitThenEnd();
        Observer.ObserveError('commit');
        Observer.Observe('durable rows', DurableRows() + ' ' + RowsVP());
    end;

    local procedure RowsVP(): Text
    var
        V: Record "GRA V";
        P: Record "GRA P";
    begin
        exit(StrSubstNo('v=%1 p=%2', V.Count(), P.Count()));
    end;

    // The page view cells: GRA List V opens on its first row ('caller'), the action passes the page's Rec to "GRA Run V".
    local procedure PageVCell(var Observer: Codeunit "Probe Observer"; NewSteps: Text)
    var
        ListV: TestPage "GRA List V";
    begin
        InitializeVP(NewSteps);
        ListV.OpenView();
        ListV.First();
        asserterror ListV.RunRec.Invoke();
        Observer.ObserveError('run end');
        ListV.Close();
        Observer.Observe('log', Mode.GetLog());
        asserterror CommitThenEnd();
        Observer.ObserveError('commit');
        Observer.Observe('durable rows', DurableRows() + ' ' + RowsVP());
    end;

    // ---- issue 9157: the argument sets the first mark, a database variable the second, no Modify of the argument before ----

    [Test]
    procedure RecZ_MarkRec_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', '', 'frec,fya,err', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZ_MarkRec_MarkYByA_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', '', 'frec,fya', '');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA Z table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'DB:TableInConsistent');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecX_MarkRec_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'x', '', 'frec,fya,err', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecXKey_MarkRec_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'x', 'key', 'frec,fya,err', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id:1 name: df:No] g2=[] mo=No mark=No n=1;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id:1 name: df:No] g2=[] mo=No mark=No n=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecY_MarkRec_MarkXByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'y', '', 'frec,fxa,err', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecTemp_MarkRec_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'tmp', '', 'frec,fya,err', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=temp fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=1;run=No;text=inner failed;code=Dialog;arg=temp fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecTemp_MarkRec_MarkYByA_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'tmp', '', 'frec,fya', '');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA X table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'DB:TableInConsistent');
        Observer.Expect('log', 'in=temp fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecTemp_ModifyRec_MarkRec_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'tmp', '', 'modrec,frec,fya,err', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=temp fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=1;run=No;text=inner failed;code=Dialog;arg=temp fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZKey_MarkRec_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', 'key', 'frec,fya,err', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id:1 name: df:No] g2=[] mo=No mark=No n=1;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id:1 name: df:No] g2=[] mo=No mark=No n=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZKey_ModifyRec_MarkRec_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', 'key', 'modrec,frec,fya,err', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id:1 name: df:No] g2=[] mo=No mark=No n=1;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id:1 name: df:No] g2=[] mo=No mark=No n=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZName_MarkRec_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', 'name', 'frec,fya,err', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name:caller df:No] g2=[] mo=No mark=No n=1;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id: name:caller df:No] g2=[] mo=No mark=No n=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZFilter_MarkRec_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', 'filt', 'frec,fya,err', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name:call*|zzz df:No] g2=[] mo=No mark=No n=1;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id: name:call*|zzz df:No] g2=[] mo=No mark=No n=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZMarkedOnly_MarkRec_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', 'marked', 'frec,fya,err', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=Yes mark=Yes n=1;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id: name: df:No] g2=[] mo=Yes mark=Yes n=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecTempKey_MarkRec_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'tmp', 'key', 'frec,fya,err', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=temp fg=0 g0=[id:1 name: df:No] g2=[] mo=No mark=No n=1;run=No;text=inner failed;code=Dialog;arg=temp fg=0 g0=[id:1 name: df:No] g2=[] mo=No mark=No n=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecTempName_MarkRec_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'tmp', 'name', 'frec,fya,err', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=temp fg=0 g0=[id: name:caller df:No] g2=[] mo=No mark=No n=0;run=No;text=inner failed;code=Dialog;arg=temp fg=0 g0=[id: name:caller df:No] g2=[] mo=No mark=No n=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecTempFilter_MarkRec_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'tmp', 'filt', 'frec,fya,err', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=temp fg=0 g0=[id: name:call*|zzz df:No] g2=[] mo=No mark=No n=0;run=No;text=inner failed;code=Dialog;arg=temp fg=0 g0=[id: name:call*|zzz df:No] g2=[] mo=No mark=No n=0;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecTempMarkedOnly_MarkRec_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'tmp', 'marked', 'frec,fya,err', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=temp fg=0 g0=[id: name: df:No] g2=[] mo=Yes mark=Yes n=1;run=No;text=inner failed;code=Dialog;arg=temp fg=0 g0=[id: name: df:No] g2=[] mo=Yes mark=Yes n=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    // ---- issue 9184: a mark the argument itself released (Consistent(true) on the argument) ----

    [Test]
    procedure RecX_MarkXByA_TrueXByRec_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'x', '', 'fxa,trec', '');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA X table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'DB:TableInConsistent');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecX_MarkXByA_TrueXByRec_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'x', '', 'fxa,trec,fya,err', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecX_MarkXByA_TrueXByRec_MarkYByA_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'x', '', 'fxa,trec,fya', '');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA X table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'DB:TableInConsistent');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecXKey_MarkXByA_TrueXByRec_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'x', 'key', 'fxa,trec,fya,err', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id:1 name: df:No] g2=[] mo=No mark=No n=1;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id:1 name: df:No] g2=[] mo=No mark=No n=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecX_MarkXByA_TrueXByRec_MarkXByC_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'x', '', 'fxa,trec,fxc,fya,err', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecX_MarkXByA_TrueXByRec_MarkXByC_MarkYByA_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'x', '', 'fxa,trec,fxc,fya', '');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA X table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'DB:TableInConsistent');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecX_MarkXByA_TrueXByRec_MarkXByC_TrueXByA_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'x', '', 'fxa,trec,fxc,txa', '');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA X table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'DB:TableInConsistent');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecY_MarkXByA_MarkYByA_TrueYByRec_MarkYByC_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'y', '', 'fxa,fya,trec,fyc,err', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecYKey_MarkXByA_MarkYByA_TrueYByRec_MarkYByC_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'y', 'key', 'fxa,fya,trec,fyc,err', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id:1 name: df:No] g2=[] mo=No mark=No n=1;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id:1 name: df:No] g2=[] mo=No mark=No n=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecY_MarkXByA_MarkYByA_TrueYByRec_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'y', '', 'fxa,fya,trec', '');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA X table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'DB:TableInConsistent');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecTemp_MarkXByA_TrueXByRec_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'tmp', '', 'fxa,trec', '');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA X table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'DB:TableInConsistent');
        Observer.Expect('log', 'in=temp fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecTemp_MarkXByA_TrueXByRec_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'tmp', '', 'fxa,trec,fya,err', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=temp fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=1;run=No;text=inner failed;code=Dialog;arg=temp fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    // ---- issue 9151: the end path with a record argument of a table no mark names (GRA Z) ----

    [Test]
    procedure RecZKey_StartX_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', 'key', 'startx,err', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id:1 name: df:No] g2=[] mo=No mark=No n=1;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id:1 name: df:No] g2=[] mo=No mark=No n=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZTwo_StartX_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', 'two', 'startx,err', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id:1 name:caller df:No] g2=[] mo=No mark=No n=1;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id:1 name:caller df:No] g2=[] mo=No mark=No n=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZG2_StartX_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', 'g2', 'startx,err', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[caller] mo=No mark=No n=1;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id: name: df:No] g2=[caller] mo=No mark=No n=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZCur2_StartX_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', 'cur2', 'startx,err', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=2 g0=[id: name: df:No] g2=[caller] mo=No mark=No n=1;run=No;text=inner failed;code=Dialog;arg=caller fg=2 g0=[id: name: df:No] g2=[caller] mo=No mark=No n=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZRange_StartX_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', 'range', 'startx,err', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id:0..5 name: df:No] g2=[] mo=No mark=No n=2;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id:0..5 name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZExpr_StartX_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', 'expr', 'startx,err', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name:<>zzz df:No] g2=[] mo=No mark=No n=2;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id: name:<>zzz df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZFlow_StartX_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', 'flow', 'startx,err', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:Yes] g2=[] mo=No mark=No n=2;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id: name: df:Yes] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZMark_StartX_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', 'mark', 'startx,err', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=Yes n=2;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=Yes n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZTwo_StartX_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', 'two', 'startx,fya,err', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id:1 name:caller df:No] g2=[] mo=No mark=No n=1;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id:1 name:caller df:No] g2=[] mo=No mark=No n=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZ_StartX_GetFails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', '', 'startx,getfail', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;run=No;text=The GRA Y does not exist. Identification fields and values: Id=''999'';code=DB:RecordNotFound;arg=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZ_StartX_TestFieldFails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', '', 'startx,testfield', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;run=No;text=Name must have a value in GRA Y: Id=0. It cannot be zero or empty.;code=TestField;arg=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZTwo_StartX_GetFails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', 'two', 'startx,getfail', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id:1 name:caller df:No] g2=[] mo=No mark=No n=1;run=No;text=The GRA Y does not exist. Identification fields and values: Id=''999'';code=DB:RecordNotFound;arg=caller fg=0 g0=[id:1 name:caller df:No] g2=[] mo=No mark=No n=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZ_StartX_MarkYByA_GetFails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', '', 'startx,fya,getfail', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;run=No;text=The GRA Y does not exist. Identification fields and values: Id=''999'';code=DB:RecordNotFound;arg=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZ_StartX_MarkYByA_TestFieldFails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', '', 'startx,fya,testfield', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;run=No;text=Name must have a value in GRA Y: Id=0. It cannot be zero or empty.;code=TestField;arg=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZ_StartX_MarkYByA_MarkWByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', '', 'startx,fya,fwa,err', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZ_StartX_MarkYByA_MarkWByA_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', '', 'startx,fya,fwa', '');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA X table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'DB:TableInConsistent');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZ_SetRec_StartX_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', '', 'setrec,startx,err', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZTwo_StartX_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', 'two', 'startx', '');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA X table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'DB:TableInConsistent');
        Observer.Expect('log', 'in=caller fg=0 g0=[id:1 name:caller df:No] g2=[] mo=No mark=No n=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZExpr_StartX_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', 'expr', 'startx', '');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA X table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'DB:TableInConsistent');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name:<>zzz df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZCur2_StartX_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', 'cur2', 'startx', '');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA X table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'DB:TableInConsistent');
        Observer.Expect('log', 'in=caller fg=2 g0=[id: name: df:No] g2=[caller] mo=No mark=No n=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZMark_StartX_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', 'mark', 'startx', '');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA X table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'DB:TableInConsistent');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=Yes n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZ_SetRec_StartX_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', '', 'setrec,startx', '');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA X table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'DB:TableInConsistent');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZTwo_CallerMarks_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', 'two', 'err', 'mark');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA X table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'DB:TableInConsistent');
        Observer.Expect('log', '');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZTwo_CallerMarks_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', 'two', '', 'mark');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA X table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'DB:TableInConsistent');
        Observer.Expect('log', '');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    // ---- runner PR 9421 follow-up: caller marks released before the run, marks by temporary records, group 2 filters set in
    //      code, and the page cells ----

    [Test]
    procedure RecZ_CallerMarksReleased_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', '', 'err', 'markrel');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZ_CallerMarksReleased_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', '', '', 'markrel');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;run=Yes;text=;code=;arg=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZ_CallerMarksReleased_StartX_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', '', 'startx,err', 'markrel');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZ_CallerMarksReleased_StartX_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', '', 'startx', 'markrel');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA X table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'DB:TableInConsistent');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZTwo_CallerMarksReleased_StartX_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', 'two', 'startx,fya,err', 'markrel');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id:1 name:caller df:No] g2=[] mo=No mark=No n=1;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id:1 name:caller df:No] g2=[] mo=No mark=No n=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZ_CallerMarksReleasedByB_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', '', 'err', 'markrelb');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA X table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'DB:TableInConsistent');
        Observer.Expect('log', '');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZ_CallerMarksReleasedByB_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', '', '', 'markrelb');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA X table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'DB:TableInConsistent');
        Observer.Expect('log', '');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZ_CallerMarksTemp_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', '', 'err', 'tmpmark');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA X table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'DB:TableInConsistent');
        Observer.Expect('log', '');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZ_CallerMarksTemp_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', '', '', 'tmpmark');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA X table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'DB:TableInConsistent');
        Observer.Expect('log', '');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZ_CallerMarksTempReleased_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', '', '', 'tmpmarkrel');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;run=Yes;text=;code=;arg=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZ_MarkTempX_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', '', 'ftmpx,err', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZ_MarkTempX_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', '', 'ftmpx', '');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA X table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'DB:TableInConsistent');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZ_MarkTempX_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', '', 'ftmpx,fya,err', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZ_MarkTempX_MarkYByA_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', '', 'ftmpx,fya', '');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA X table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'DB:TableInConsistent');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZ_MarkTempX_TrueTempX_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', '', 'ftmpx,ttmpx', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;run=Yes;text=;code=;arg=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZ_MarkTempZ_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', '', 'ftmpz', '');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA Z table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'DB:TableInConsistent');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZ_MarkTempZ_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', '', 'ftmpz,fya,err', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecX_MarkTempX_TrueXByRec_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'x', '', 'ftmpx,trec', '');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA X table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'DB:TableInConsistent');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZG2_StartX_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', 'g2', 'startx', '');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA X table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'DB:TableInConsistent');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[caller] mo=No mark=No n=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZG2_MarkRec_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', 'g2', 'frec,fya,err', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[caller] mo=No mark=No n=1;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id: name: df:No] g2=[caller] mo=No mark=No n=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZG2Key_StartX_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', 'g2key', 'startx,err', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[ id:1] mo=No mark=No n=1;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id: name: df:No] g2=[ id:1] mo=No mark=No n=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZG2Key_StartX_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', 'g2key', 'startx', '');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA X table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'DB:TableInConsistent');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[ id:1] mo=No mark=No n=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZG2Mix_StartX_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', 'g2mix', 'startx,fya,err', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:Yes] g2=[caller] mo=No mark=No n=1;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id: name: df:Yes] g2=[caller] mo=No mark=No n=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZG2Mix_StartX_MarkYByA_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', 'g2mix', 'startx,fya', '');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA X table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'DB:TableInConsistent');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:Yes] g2=[caller] mo=No mark=No n=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecXG2_MarkXByA_TrueXByRec_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'x', 'g2', 'fxa,trec,fya,err', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[caller] mo=No mark=No n=1;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id: name: df:No] g2=[caller] mo=No mark=No n=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure PageZRec_StartX_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        PageCell(Observer, 'rec', 'startx,fya,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[ id:1..5] mo=No mark=No n=2;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id: name: df:No] g2=[ id:1..5] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure PageZRec_StartX_MarkYByA_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        PageCell(Observer, 'rec', 'startx,fya');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA X table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[ id:1..5] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure PageZAssign_StartX_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        PageCell(Observer, 'assign', 'startx,fya,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure PageZAssign_StartX_MarkYByA_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        PageCell(Observer, 'assign', 'startx,fya');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA X table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure PageZCopy_StartX_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        PageCell(Observer, 'copy', 'startx,fya,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[ id:1..5] mo=No mark=No n=2;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id: name: df:No] g2=[ id:1..5] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure PageZCopy_StartX_MarkYByA_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        PageCell(Observer, 'copy', 'startx,fya');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA X table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[ id:1..5] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure PageZCopy_MarkRec_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        PageCell(Observer, 'copy', 'frec,fya,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[ id:1..5] mo=No mark=No n=2;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id: name: df:No] g2=[ id:1..5] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure SheetZRec_StartX_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        PageCell(Observer, 'sheet', 'startx,fya,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure SheetZRec_StartX_MarkYByA_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        PageCell(Observer, 'sheet', 'startx,fya');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA X table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure SheetZRec_MarkRec_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        PageCell(Observer, 'sheet', 'frec,fya,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    // ---- runner PR 9421, clause (4): a mark the argument set, released or marked again, lifted again during the run ----

    [Test]
    procedure RecX_MarkXByA_TrueXByRec_TrueXByA_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'x', '', 'fxa,trec,txa,fya,err', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecX_MarkXByA_TrueXByRec_TrueXByA_MarkYByA_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'x', '', 'fxa,trec,txa,fya', '');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA Y table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'DB:TableInConsistent');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecX_MarkXByA_TrueXByRec_TrueXByA_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'x', '', 'fxa,trec,txa', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;run=Yes;text=;code=;arg=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecX_MarkXByA_TrueXByA_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'x', '', 'fxa,txa,fya,err', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecX_MarkXByA_TrueXByA_MarkYByA_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'x', '', 'fxa,txa,fya', '');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA Y table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'DB:TableInConsistent');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecXKey_MarkXByA_TrueXByRec_TrueXByA_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'x', 'key', 'fxa,trec,txa,fya,err', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id:1 name: df:No] g2=[] mo=No mark=No n=1;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id:1 name: df:No] g2=[] mo=No mark=No n=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecXKey_MarkXByA_TrueXByRec_TrueXByA_MarkYByA_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'x', 'key', 'fxa,trec,txa,fya', '');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA Y table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'DB:TableInConsistent');
        Observer.Expect('log', 'in=caller fg=0 g0=[id:1 name: df:No] g2=[] mo=No mark=No n=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecTemp_MarkXByA_TrueXByRec_TrueXByA_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'tmp', '', 'fxa,trec,txa,fya,err', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=temp fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=1;run=No;text=inner failed;code=Dialog;arg=temp fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecTemp_MarkXByA_TrueXByRec_TrueXByA_MarkYByA_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'tmp', '', 'fxa,trec,txa,fya', '');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA Y table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'DB:TableInConsistent');
        Observer.Expect('log', 'in=temp fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZ_MarkRec_TrueRec_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', '', 'frec,trec,fya,err', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZ_MarkRec_TrueRec_MarkYByA_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', '', 'frec,trec,fya', '');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA Y table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'DB:TableInConsistent');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZ_MarkRec_TrueRec_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', '', 'frec,trec', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;run=Yes;text=;code=;arg=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZKey_MarkRec_TrueRec_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', 'key', 'frec,trec,fya,err', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id:1 name: df:No] g2=[] mo=No mark=No n=1;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id:1 name: df:No] g2=[] mo=No mark=No n=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecX_MarkRec_TrueRec_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'x', '', 'frec,trec,fya,err', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecX_MarkRec_TrueRec_MarkYByA_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'x', '', 'frec,trec,fya', '');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA Y table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'DB:TableInConsistent');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecTemp_MarkRec_TrueRec_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'tmp', '', 'frec,trec,fya,err', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=temp fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=1;run=No;text=inner failed;code=Dialog;arg=temp fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecTemp_MarkRec_TrueRec_MarkYByA_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'tmp', '', 'frec,trec,fya', '');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA Y table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'DB:TableInConsistent');
        Observer.Expect('log', 'in=temp fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecY_MarkXByA_MarkRec_TrueRec_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'y', '', 'fxa,frec,trec,err', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecY_MarkXByA_MarkRec_TrueRec_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'y', '', 'fxa,frec,trec', '');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA X table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'DB:TableInConsistent');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecX_MarkXByA_MarkRec_TrueXByA_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'x', '', 'fxa,frec,txa,fya,err', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecX_MarkXByA_MarkRec_TrueXByA_MarkYByA_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'x', '', 'fxa,frec,txa,fya', '');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA Y table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'DB:TableInConsistent');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecX_MarkXByA_MarkRec_TrueRec_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'x', '', 'fxa,frec,trec,fya,err', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecX_MarkXByA_MarkRec_TrueRec_MarkYByA_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'x', '', 'fxa,frec,trec,fya', '');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA X table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'DB:TableInConsistent');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecX_MarkXByA_MarkRec_TrueRec_TrueXByA_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'x', '', 'fxa,frec,trec,txa,fya,err', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecX_MarkXByA_MarkRec_TrueRec_TrueXByA_MarkYByA_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'x', '', 'fxa,frec,trec,txa,fya', '');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA Y table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'DB:TableInConsistent');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecX_MarkXByA_MarkRec_TrueRec_TrueXByA_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'x', '', 'fxa,frec,trec,txa', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;run=Yes;text=;code=;arg=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecX_MarkXByA_TrueXByRec_MarkRec_TrueXByA_MarkYByA_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'x', '', 'fxa,trec,frec,txa,fya', '');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA Y table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'DB:TableInConsistent');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecX_MarkXByA_TrueXByRec_TrueXByA_MarkWByA_MarkYByA_MarkYByC_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'x', '', 'fxa,trec,txa,fwa,fya,fyc,err', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecX_MarkXByA_TrueXByRec_TrueXByA_MarkWByA_MarkYByA_MarkYByC_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'x', '', 'fxa,trec,txa,fwa,fya,fyc', '');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA W table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'DB:TableInConsistent');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecX_MarkXByA_TrueXByA_MarkWByA_MarkYByA_MarkYByC_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'x', '', 'fxa,txa,fwa,fya,fyc,err', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZKey_MarkRec_TrueRec_StartX_TrueXByB_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', 'key', 'frec,trec,startx,txb,fya,err', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id:1 name: df:No] g2=[] mo=No mark=No n=1;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id:1 name: df:No] g2=[] mo=No mark=No n=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZKey_MarkRec_TrueRec_StartX_TrueXByB_MarkYByA_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', 'key', 'frec,trec,startx,txb,fya', '');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA X table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'DB:TableInConsistent');
        Observer.Expect('log', 'in=caller fg=0 g0=[id:1 name: df:No] g2=[] mo=No mark=No n=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZKey_StartX_TrueXByB_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', 'key', 'startx,txb,fya,err', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id:1 name: df:No] g2=[] mo=No mark=No n=1;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id:1 name: df:No] g2=[] mo=No mark=No n=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecXKey_MarkXByA_TrueXByRec_TrueXByA_StartX_TrueXByB_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'x', 'key', 'fxa,trec,txa,startx,txb,fya,err', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id:1 name: df:No] g2=[] mo=No mark=No n=1;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id:1 name: df:No] g2=[] mo=No mark=No n=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure PageZRec_MarkRec_TrueRec_StartX_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        PageCell(Observer, 'rec', 'frec,trec,startx');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA X table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[ id:1..5] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure PageZRec_MarkRec_TrueRec_StartX_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        PageCell(Observer, 'rec', 'frec,trec,startx,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[ id:1..5] mo=No mark=No n=2;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id: name: df:No] g2=[ id:1..5] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure PageZRec_MarkRec_TrueRec_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        PageCell(Observer, 'rec', 'frec,trec');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[ id:1..5] mo=No mark=No n=2;run=Yes;text=;code=;arg=caller fg=0 g0=[id: name: df:No] g2=[ id:1..5] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure SheetZRec_MarkRec_TrueRec_StartX_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        PageCell(Observer, 'sheet', 'frec,trec,startx');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA X table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    // ---- clause (4) with the Enum shapes: GRA V (Enum then Code key), GRA P (Enum outside a one-field key), page GRA List V ----

    [Test]
    procedure RecVPageMix_MarkRec_TrueRec_StartX_MarkYByA_MarkYByC_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CellVP(Observer, 'v', 'pagemix', 'frec,trec,startx,fya,fyc,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[no: df:Yes] g2=[Order] n=2;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[no: df:Yes] g2=[Order] n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0 v=3 p=2');
        Observer.Verify();
    end;

    [Test]
    procedure RecVPageMix_MarkRec_TrueRec_StartX_MarkYByA_MarkYByC_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CellVP(Observer, 'v', 'pagemix', 'frec,trec,startx,fya,fyc');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA X table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'DB:TableInConsistent');
        Observer.Expect('log', 'in=caller fg=0 g0=[no: df:Yes] g2=[Order] n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0 v=3 p=2');
        Observer.Verify();
    end;

    [Test]
    procedure RecVPageMix_StartX_MarkYByA_MarkYByC_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CellVP(Observer, 'v', 'pagemix', 'startx,fya,fyc,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[no: df:Yes] g2=[Order] n=2;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[no: df:Yes] g2=[Order] n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0 v=3 p=2');
        Observer.Verify();
    end;

    [Test]
    procedure RecVPageMix_MarkVByA_TrueVByRec_TrueVByA_StartX_MarkYByA_MarkYByC_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CellVP(Observer, 'v', 'pagemix', 'foa,trec,toa,startx,fya,fyc,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[no: df:Yes] g2=[Order] n=2;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[no: df:Yes] g2=[Order] n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0 v=3 p=2');
        Observer.Verify();
    end;

    [Test]
    procedure RecVPageMix_MarkVByA_TrueVByRec_TrueVByA_StartX_MarkYByA_MarkYByC_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CellVP(Observer, 'v', 'pagemix', 'foa,trec,toa,startx,fya,fyc');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA X table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'DB:TableInConsistent');
        Observer.Expect('log', 'in=caller fg=0 g0=[no: df:Yes] g2=[Order] n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0 v=3 p=2');
        Observer.Verify();
    end;

    [Test]
    procedure RecVPageMix_MarkVByA_TrueVByA_StartX_MarkYByA_MarkYByC_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CellVP(Observer, 'v', 'pagemix', 'foa,toa,startx,fya,fyc,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[no: df:Yes] g2=[Order] n=2;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[no: df:Yes] g2=[Order] n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0 v=3 p=2');
        Observer.Verify();
    end;

    [Test]
    procedure RecVPageMix_MarkVByA_MarkRec_TrueRec_TrueVByA_StartX_MarkYByA_MarkYByC_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CellVP(Observer, 'v', 'pagemix', 'foa,frec,trec,toa,startx,fya,fyc,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[no: df:Yes] g2=[Order] n=2;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[no: df:Yes] g2=[Order] n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0 v=3 p=2');
        Observer.Verify();
    end;

    [Test]
    procedure RecVPageMixKey_MarkRec_TrueRec_StartX_MarkYByA_MarkYByC_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CellVP(Observer, 'v', 'pagemixkey', 'frec,trec,startx,fya,fyc,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[no:1 df:Yes] g2=[Order] n=1;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[no:1 df:Yes] g2=[Order] n=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0 v=3 p=2');
        Observer.Verify();
    end;

    [Test]
    procedure RecVPageMixKey_MarkVByA_TrueVByRec_TrueVByA_StartX_MarkYByA_MarkYByC_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CellVP(Observer, 'v', 'pagemixkey', 'foa,trec,toa,startx,fya,fyc,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[no:1 df:Yes] g2=[Order] n=1;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[no:1 df:Yes] g2=[Order] n=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0 v=3 p=2');
        Observer.Verify();
    end;

    [Test]
    procedure RecPPageMix_MarkRec_TrueRec_StartX_MarkYByA_MarkYByC_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CellVP(Observer, 'p', 'pagemix', 'frec,trec,startx,fya,fyc,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: df:Yes] g2=[Order] n=1;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id: df:Yes] g2=[Order] n=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0 v=3 p=2');
        Observer.Verify();
    end;

    [Test]
    procedure RecPPageMix_MarkRec_TrueRec_StartX_MarkYByA_MarkYByC_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CellVP(Observer, 'p', 'pagemix', 'frec,trec,startx,fya,fyc');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA X table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'DB:TableInConsistent');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: df:Yes] g2=[Order] n=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0 v=3 p=2');
        Observer.Verify();
    end;

    [Test]
    procedure RecPPageMix_StartX_MarkYByA_MarkYByC_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CellVP(Observer, 'p', 'pagemix', 'startx,fya,fyc,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: df:Yes] g2=[Order] n=1;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id: df:Yes] g2=[Order] n=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0 v=3 p=2');
        Observer.Verify();
    end;

    [Test]
    procedure RecPPageMix_MarkPByA_TruePByRec_TruePByA_StartX_MarkYByA_MarkYByC_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CellVP(Observer, 'p', 'pagemix', 'foa,trec,toa,startx,fya,fyc,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: df:Yes] g2=[Order] n=1;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id: df:Yes] g2=[Order] n=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0 v=3 p=2');
        Observer.Verify();
    end;

    [Test]
    procedure RecPPageMixKey_MarkPByA_TruePByRec_TruePByA_StartX_MarkYByA_MarkYByC_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CellVP(Observer, 'p', 'pagemixkey', 'foa,trec,toa,startx,fya,fyc,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id:1 df:Yes] g2=[Order] n=1;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id:1 df:Yes] g2=[Order] n=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0 v=3 p=2');
        Observer.Verify();
    end;

    [Test]
    procedure PageVRec_MarkRec_TrueRec_StartX_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        PageVCell(Observer, 'frec,trec,startx');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA X table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('log', 'in=caller fg=0 g0=[no: df:No] g2=[Order] n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0 v=3 p=2');
        Observer.Verify();
    end;

    [Test]
    procedure PageVRec_StartX_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        PageVCell(Observer, 'startx');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA X table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('log', 'in=caller fg=0 g0=[no: df:No] g2=[Order] n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0 v=3 p=2');
        Observer.Verify();
    end;

    [Test]
    procedure PageVRec_MarkVByA_TrueVByRec_TrueVByA_StartX_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        PageVCell(Observer, 'foa,trec,toa,startx');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA X table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('log', 'in=caller fg=0 g0=[no: df:No] g2=[Order] n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0 v=3 p=2');
        Observer.Verify();
    end;

    [Test]
    procedure PageVRec_MarkVByA_TrueVByA_StartX_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        PageVCell(Observer, 'foa,toa,startx');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA X table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('log', 'in=caller fg=0 g0=[no: df:No] g2=[Order] n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0 v=3 p=2');
        Observer.Verify();
    end;

    [Test]
    procedure PageVRec_MarkRec_TrueRec_StartX_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        PageVCell(Observer, 'frec,trec,startx,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[no: df:No] g2=[Order] n=2;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[no: df:No] g2=[Order] n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0 v=3 p=2');
        Observer.Verify();
    end;

    [Test]
    procedure PageVRec_MarkRec_TrueRec_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        PageVCell(Observer, 'frec,trec');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[no: df:No] g2=[Order] n=2;run=Yes;text=;code=;arg=caller fg=0 g0=[no: df:No] g2=[Order] n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0 v=3 p=2');
        Observer.Verify();
    end;

    // ---- issue 9441: a caller mark and the point the guarded run raises (OnRun logs in first and out last) ----

    [Test]
    procedure NoRec_CallerMarks_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'n', '', '', 'mark');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA X table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'DB:TableInConsistent');
        Observer.Expect('log', '');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure NoRec_CallerMarks_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'n', '', 'err', 'mark');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA X table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'DB:TableInConsistent');
        Observer.Expect('log', '');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure NoRec_CallerMarksReleased_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'n', '', '', 'markrel');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in;out;run=Yes;text=;code=;arg=none;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure NoRec_CallerMarksReleasedByB_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'n', '', '', 'markrelb');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA X table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'DB:TableInConsistent');
        Observer.Expect('log', '');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure NoRec_CallerMarksReleasedByB_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'n', '', 'err', 'markrelb');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA X table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'DB:TableInConsistent');
        Observer.Expect('log', '');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure NoRec_CallerMarksTemp_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'n', '', '', 'tmpmark');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA X table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'DB:TableInConsistent');
        Observer.Expect('log', '');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure NoRec_CallerMarksTempReleased_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'n', '', '', 'tmpmarkrel');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in;out;run=Yes;text=;code=;arg=none;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure NoRec_StartX_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'n', '', 'startx', '');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA X table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'DB:TableInConsistent');
        Observer.Expect('log', 'in;out;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure NoRec_StartX_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'n', '', 'startx,err', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in;run=No;text=inner failed;code=Dialog;arg=none;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZ_CallerMarksReleasedByB_StartX_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', '', 'startx', 'markrelb');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA X table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'DB:TableInConsistent');
        Observer.Expect('log', '');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZ_CallerMarksTemp_StartX_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', '', 'startx,err', 'tmpmark');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA X table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'DB:TableInConsistent');
        Observer.Expect('log', '');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    // ---- review round 1: page Rec and a Key filter with a temporary-record mark, the page view filter alone, Worksheet with one mark ----
    // (Appended here so the lines above stay valid; the file header describes the shared shapes.)
    //   - MarkTempX (ftmpx) with the page's Rec as the argument: GRA List Z (PageZRec), GRA Sheet Z (SheetZRec), GRA List V through
    //     GRA Run V (PageVRec); and with the Key filter (RecZKey) before MarkYByA.
    //   - G2 = only the Enum field set to Order in FilterGroup 2, back to group 0, no Date Filter (RecVG2 on GRA V, RecPG2 on GRA P).
    //   - SheetZRec_StartX: the Worksheet page with one mark.
    // What BC did (same on 27.5, 28.5 and 29.0): Fails cells return No with Dialog 'inner failed' (TestWrapped:Dialog for the
    //   caller's END on the page cells); Ends cells raise DB:TableInConsistent naming GRA X (TestWrapped:CSide on the page cells),
    //   also when the temporary-record mark is the only mark (PageZRec, PageVRec, SheetZRec MarkTempX_Ends) and when it comes before
    //   MarkYByA (RecZKey). The inner codeunit sees the G2 filter in filter group 2 and nothing in group 0. A later Commit does not
    //   raise; only the committed rows are durable. The lifted mark with the G2 filter (RecVG2_MarkRec_TrueRec_StartX) gives the same
    //   as its control without frec,trec.

    // The G2 cells: the argument is the row Order '1' 'caller' of GRA V (v) or Id 1 'caller' of GRA P (p), with only the Enum field
    // set to Order in FilterGroup 2, back to group 0 (the filter a page view sets in code, nothing else). Same reads as CellVP.
    local procedure CellG2(var Observer: Codeunit "Probe Observer"; Kind: Text; NewSteps: Text)
    begin
        InitializeVP(NewSteps);
        asserterror RunG2ThenEnd(Kind);
        Observer.ObserveError('run end');
        Observer.Observe('log', Mode.GetLog());
        asserterror CommitThenEnd();
        Observer.ObserveError('commit');
        Observer.Observe('durable rows', DurableRows() + ' ' + RowsVP());
    end;

    local procedure RunG2ThenEnd(Kind: Text)
    var
        V: Record "GRA V";
        P: Record "GRA P";
        InnerV: Codeunit "GRA Inner V";
        InnerP: Codeunit "GRA Inner P";
        Ok: Boolean;
        ArgView: Text;
    begin
        case Kind of
            'v':
                begin
                    V.Get(V."Doc Kind"::Order, '1');
                    V.FilterGroup(2);
                    V.SetRange("Doc Kind", V."Doc Kind"::Order);
                    V.FilterGroup(0);
                    Ok := Codeunit.Run(Codeunit::"GRA Inner V", V);
                    ArgView := V.Name + ' ' + InnerV.View(V);
                end;
            'p':
                begin
                    P.Get(1);
                    P.FilterGroup(2);
                    P.SetRange(Kind, P.Kind::Order);
                    P.FilterGroup(0);
                    Ok := Codeunit.Run(Codeunit::"GRA Inner P", P);
                    ArgView := P.Name + ' ' + InnerP.View(P);
                end;
        end;
        Mode.Log('run=' + Format(Ok));
        Mode.Log('text=' + GetLastErrorText());
        Mode.Log('code=' + GetLastErrorCode());
        Mode.Log('arg=' + ArgView);
        ClearLastError();
        Error('END');
    end;

    [Test]
    procedure PageZRec_MarkTempX_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        PageCell(Observer, 'rec', 'ftmpx,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[ id:1..5] mo=No mark=No n=2;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id: name: df:No] g2=[ id:1..5] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure PageZRec_MarkTempX_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        PageCell(Observer, 'rec', 'ftmpx');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA X table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[ id:1..5] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure PageVRec_MarkTempX_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        PageVCell(Observer, 'ftmpx,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[no: df:No] g2=[Order] n=2;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[no: df:No] g2=[Order] n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0 v=3 p=2');
        Observer.Verify();
    end;

    [Test]
    procedure PageVRec_MarkTempX_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        PageVCell(Observer, 'ftmpx');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA X table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('log', 'in=caller fg=0 g0=[no: df:No] g2=[Order] n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0 v=3 p=2');
        Observer.Verify();
    end;

    [Test]
    procedure SheetZRec_MarkTempX_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        PageCell(Observer, 'sheet', 'ftmpx,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure SheetZRec_MarkTempX_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        PageCell(Observer, 'sheet', 'ftmpx');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA X table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZKey_MarkTempX_MarkYByA_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', 'key', 'ftmpx,fya,err', '');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id:1 name: df:No] g2=[] mo=No mark=No n=1;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id:1 name: df:No] g2=[] mo=No mark=No n=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZKey_MarkTempX_MarkYByA_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'z', 'key', 'ftmpx,fya', '');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA X table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'DB:TableInConsistent');
        Observer.Expect('log', 'in=caller fg=0 g0=[id:1 name: df:No] g2=[] mo=No mark=No n=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecVG2_StartX_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CellG2(Observer, 'v', 'startx,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[no: df:No] g2=[Order] n=2;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[no: df:No] g2=[Order] n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0 v=3 p=2');
        Observer.Verify();
    end;

    [Test]
    procedure RecVG2_StartX_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CellG2(Observer, 'v', 'startx');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA X table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'DB:TableInConsistent');
        Observer.Expect('log', 'in=caller fg=0 g0=[no: df:No] g2=[Order] n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0 v=3 p=2');
        Observer.Verify();
    end;

    [Test]
    procedure RecVG2_MarkRec_TrueRec_StartX_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CellG2(Observer, 'v', 'frec,trec,startx,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[no: df:No] g2=[Order] n=2;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[no: df:No] g2=[Order] n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0 v=3 p=2');
        Observer.Verify();
    end;

    [Test]
    procedure RecVG2_MarkRec_TrueRec_StartX_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CellG2(Observer, 'v', 'frec,trec,startx');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA X table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'DB:TableInConsistent');
        Observer.Expect('log', 'in=caller fg=0 g0=[no: df:No] g2=[Order] n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0 v=3 p=2');
        Observer.Verify();
    end;

    [Test]
    procedure RecPG2_StartX_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CellG2(Observer, 'p', 'startx,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: df:No] g2=[Order] n=1;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id: df:No] g2=[Order] n=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0 v=3 p=2');
        Observer.Verify();
    end;

    [Test]
    procedure RecPG2_StartX_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CellG2(Observer, 'p', 'startx');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA X table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'DB:TableInConsistent');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: df:No] g2=[Order] n=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0 v=3 p=2');
        Observer.Verify();
    end;

    [Test]
    procedure SheetZRec_StartX_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        PageCell(Observer, 'sheet', 'startx,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;run=No;text=inner failed;code=Dialog;arg=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure SheetZRec_StartX_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        PageCell(Observer, 'sheet', 'startx');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRA X table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('log', 'in=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    // ---- runner PR 9421 clause (5): the outer run of a nested drop, with a record argument ----
    // The outer codeunit (GRA Outer X / GRA Outer Z, TableNo; GRA Outer N without a record, the control) runs GRA Inner N inside a
    // [CommitBehavior(CommitBehavior::Error)] procedure, logs the nested result, then raises Error(''), like "GRC Outer" of
    // ConsistentGuardedRunEnd.al. The caller runs the outer codeunit guarded: x = the row 'caller' of GRA X, xkey = the same with
    // SetRange(Id, 1), tmp = a temporary GRA X record (one row 'temp'), z = the row 'caller' of GRA Z, n = no record.
    // What BC did: a nested drop (the nested run fails, with or without a mark: nested=No Dialog) and then the outer Error('') gives
    //   run=No with code Dialog and an empty text, the same with every argument (GRA X, Key filter, temporary, GRA Z) as without one.
    //   When the nested codeunit ends holding a mark (StartX_Ends), the nested run does not return (no 'nested=' line): the outer run
    //   returns No with DB:TableInConsistent naming GRA X, with and without an argument. A later Commit does not raise; only the
    //   committed rows are durable.
    local procedure CellOuter(var Observer: Codeunit "Probe Observer"; Kind: Text; NewSteps: Text)
    begin
        Initialize(NewSteps);
        asserterror RunOuterThenEnd(Kind);
        Observer.ObserveError('run end');
        Observer.Observe('log', Mode.GetLog());
        asserterror CommitThenEnd();
        Observer.ObserveError('commit');
        Observer.Observe('durable rows', DurableRows());
    end;

    local procedure RunOuterThenEnd(Kind: Text)
    var
        X: Record "GRA X";
        Z: Record "GRA Z";
        TempX: Record "GRA X" temporary;
        Ok: Boolean;
        ArgView: Text;
    begin
        case Kind of
            'x', 'xkey':
                begin
                    X.Get(1);
                    if Kind = 'xkey' then
                        X.SetRange(Id, 1);
                    Ok := Codeunit.Run(Codeunit::"GRA Outer X", X);
                    ArgView := X.Name + ' ' + Steps.ViewX(X);
                end;
            'tmp':
                begin
                    TempX.Id := 1;
                    TempX.Name := 'temp';
                    TempX.Insert();
                    Ok := Codeunit.Run(Codeunit::"GRA Outer X", TempX);
                    ArgView := TempX.Name + ' ' + Steps.ViewX(TempX);
                end;
            'z':
                begin
                    Z.Get(1);
                    Ok := Codeunit.Run(Codeunit::"GRA Outer Z", Z);
                    ArgView := Z.Name + ' ' + Steps.ViewZ(Z);
                end;
            'n':
                begin
                    Ok := Codeunit.Run(Codeunit::"GRA Outer N");
                    ArgView := 'none';
                end;
        end;
        Mode.Log('run=' + Format(Ok));
        Mode.Log('text=' + GetLastErrorText());
        Mode.Log('code=' + GetLastErrorCode());
        Mode.Log('arg=' + ArgView);
        ClearLastError();
        Error('END');
    end;

    [Test]
    procedure RecX_OuterNestedDrop_StartX_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CellOuter(Observer, 'x', 'startx,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in;nested=No Dialog;run=No;text=;code=Dialog;arg=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecXKey_OuterNestedDrop_StartX_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CellOuter(Observer, 'xkey', 'startx,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in;nested=No Dialog;run=No;text=;code=Dialog;arg=caller fg=0 g0=[id:1 name: df:No] g2=[] mo=No mark=No n=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecTemp_OuterNestedDrop_StartX_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CellOuter(Observer, 'tmp', 'startx,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in;nested=No Dialog;run=No;text=;code=Dialog;arg=temp fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecZ_OuterNestedDrop_StartX_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CellOuter(Observer, 'z', 'startx,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in;nested=No Dialog;run=No;text=;code=Dialog;arg=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure NoRec_OuterNestedDrop_StartX_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CellOuter(Observer, 'n', 'startx,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in;nested=No Dialog;run=No;text=;code=Dialog;arg=none;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecX_OuterNested_StartX_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CellOuter(Observer, 'x', 'startx');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in;out;run=No;text=The transaction cannot be completed because it will cause inconsistencies in the GRA X table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.;code=DB:TableInConsistent;arg=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure NoRec_OuterNested_StartX_Ends()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CellOuter(Observer, 'n', 'startx');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in;out;run=No;text=The transaction cannot be completed because it will cause inconsistencies in the GRA X table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.;code=DB:TableInConsistent;arg=none;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure RecX_OuterNested_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CellOuter(Observer, 'x', 'err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in;nested=No Dialog;run=No;text=;code=Dialog;arg=caller fg=0 g0=[id: name: df:No] g2=[] mo=No mark=No n=2;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;

    [Test]
    procedure NoRec_OuterNested_Fails()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CellOuter(Observer, 'n', 'err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'in;nested=No Dialog;run=No;text=;code=Dialog;arg=none;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=[caller;other;] y=[caller;other;] z=[caller;other;] w=0');
        Observer.Verify();
    end;
}

// Clause (5) of runner PR 9421: the outer codeunit of a nested drop with a record argument of GRA X. Its OnRun runs GRA Inner N in a
// [CommitBehavior(CommitBehavior::Error)] procedure, logs the nested result and its last error code, then raises Error('').
codeunit 99585 "GRA Outer X"
{
    TableNo = "GRA X";

    trigger OnRun()
    begin
        PreviewStart();
        Error('');
    end;

    [CommitBehavior(CommitBehavior::Error)]
    local procedure PreviewStart()
    var
        Mode: Codeunit "GRA Mode";
        Inner: Codeunit "GRA Inner N";
        InnerResult: Boolean;
    begin
        InnerResult := Inner.Run();
        Mode.Log('nested=' + Format(InnerResult) + ' ' + GetLastErrorCode());
    end;
}

// The same with a record argument of GRA Z (a table no step marks).
codeunit 99586 "GRA Outer Z"
{
    TableNo = "GRA Z";

    trigger OnRun()
    begin
        PreviewStart();
        Error('');
    end;

    [CommitBehavior(CommitBehavior::Error)]
    local procedure PreviewStart()
    var
        Mode: Codeunit "GRA Mode";
        Inner: Codeunit "GRA Inner N";
        InnerResult: Boolean;
    begin
        InnerResult := Inner.Run();
        Mode.Log('nested=' + Format(InnerResult) + ' ' + GetLastErrorCode());
    end;
}

// The control without a record argument.
codeunit 99587 "GRA Outer N"
{
    trigger OnRun()
    begin
        PreviewStart();
        Error('');
    end;

    [CommitBehavior(CommitBehavior::Error)]
    local procedure PreviewStart()
    var
        Mode: Codeunit "GRA Mode";
        Inner: Codeunit "GRA Inner N";
        InnerResult: Boolean;
    begin
        InnerResult := Inner.Run();
        Mode.Log('nested=' + Format(InnerResult) + ' ' + GetLastErrorCode());
    end;
}
