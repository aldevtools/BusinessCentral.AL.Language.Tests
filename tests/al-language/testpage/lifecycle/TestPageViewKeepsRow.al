// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/
//   dev-itpro/developer/methods-auto/testpage/testpage-view-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: the objects of TestPageViewKeepsRowPages.al; BC versions: 27.5+
//
// Area: the row a list stands on, and the page code that runs, after the built-in View and Edit on a list, for four forms of OnFindRecord,
// opened on the first row, near the start and in the middle of 60 rows, before and after Next and Previous, First and Close.
// A step is written with its letter and its count, then the answer of the last move, the row and the log: V View, E Edit, N Next, P Previous,
// F First, C Close; in the log F OnFindRecord, N OnNextRecord, R OnAfterGetRecord.
// Result: View and Edit first read the row the client stands on (OnAfterGetRecord) when that code ran for another row last, then ask
// OnFindRecord again and read the row it gives. So an OnFindRecord that answers `=` from the row read last stays on the row of the client.
// Close reads that row by the same rule. Moves over rows the client holds run nothing.
codeunit 87953 "TP View Keeps Row"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP View Row Log";

    local procedure Initialize(StartDay: Integer)
    var
        Row: Record "TP View Row Day";
        Day: Integer;
    begin
        Row.DeleteAll();
        for Day := 1 to 60 do begin
            Row.Day := Day;
            Row.Insert();
        end;
        Log.Start(StartDay);
    end;

    local procedure WalkRemembers(var Pg: TestPage "TP View Row Remembers"; Steps: Text) Result: Text
    var
        Step: Text;
    begin
        Result := 'open:' + Pg.Day.Value() + '[' + Log.Take() + ']';
        foreach Step in Steps.Split(' ') do begin
            Result += ' ' + Step + ':';
            case Step[1] of
                'V':
                    Pg.View().Invoke();
                'E':
                    Pg.Edit().Invoke();
                'F':
                    Result += Format(Pg.First(), 0, 9) + ':';
                'C':
                    Pg.Close();
                'N':
                    Result += MoveRemembers(Pg, Step);
                'P':
                    Result += MoveRemembers(Pg, Step);
            end;
            if Step <> 'C' then
                Result += Pg.Day.Value();
            Result += '[' + Log.Take() + ']';
        end;
    end;

    local procedure MoveRemembers(var Pg: TestPage "TP View Row Remembers"; Step: Text) Answers: Text
    var
        Count: Integer;
        Moved: Boolean;
        i: Integer;
    begin
        Evaluate(Count, CopyStr(Step, 2));
        for i := 1 to Count do
            if Step[1] = 'N' then
                Moved := Pg.Next()
            else
                Moved := Pg.Previous();
        // the answer of the last move
        Answers := Format(Moved, 0, 9) + ':';
    end;

    local procedure WalkFollows(var Pg: TestPage "TP View Row Follows"; Steps: Text) Result: Text
    var
        Step: Text;
    begin
        Result := 'open:' + Pg.Day.Value() + '[' + Log.Take() + ']';
        foreach Step in Steps.Split(' ') do begin
            Result += ' ' + Step + ':';
            case Step[1] of
                'V':
                    Pg.View().Invoke();
                'E':
                    Pg.Edit().Invoke();
                'F':
                    Result += Format(Pg.First(), 0, 9) + ':';
                'C':
                    Pg.Close();
                'N':
                    Result += MoveFollows(Pg, Step);
                'P':
                    Result += MoveFollows(Pg, Step);
            end;
            if Step <> 'C' then
                Result += Pg.Day.Value();
            Result += '[' + Log.Take() + ']';
        end;
    end;

    local procedure MoveFollows(var Pg: TestPage "TP View Row Follows"; Step: Text) Answers: Text
    var
        Count: Integer;
        Moved: Boolean;
        i: Integer;
    begin
        Evaluate(Count, CopyStr(Step, 2));
        for i := 1 to Count do
            if Step[1] = 'N' then
                Moved := Pg.Next()
            else
                Moved := Pg.Previous();
        // the answer of the last move
        Answers := Format(Moved, 0, 9) + ':';
    end;

    local procedure WalkPlain(var Pg: TestPage "TP View Row Plain"; Steps: Text) Result: Text
    var
        Step: Text;
    begin
        Result := 'open:' + Pg.Day.Value() + '[' + Log.Take() + ']';
        foreach Step in Steps.Split(' ') do begin
            Result += ' ' + Step + ':';
            case Step[1] of
                'V':
                    Pg.View().Invoke();
                'E':
                    Pg.Edit().Invoke();
                'F':
                    Result += Format(Pg.First(), 0, 9) + ':';
                'C':
                    Pg.Close();
                'N':
                    Result += MovePlain(Pg, Step);
                'P':
                    Result += MovePlain(Pg, Step);
            end;
            if Step <> 'C' then
                Result += Pg.Day.Value();
            Result += '[' + Log.Take() + ']';
        end;
    end;

    local procedure MovePlain(var Pg: TestPage "TP View Row Plain"; Step: Text) Answers: Text
    var
        Count: Integer;
        Moved: Boolean;
        i: Integer;
    begin
        Evaluate(Count, CopyStr(Step, 2));
        for i := 1 to Count do
            if Step[1] = 'N' then
                Moved := Pg.Next()
            else
                Moved := Pg.Previous();
        // the answer of the last move
        Answers := Format(Moved, 0, 9) + ':';
    end;

    local procedure WalkNoFind(var Pg: TestPage "TP View Row NoFind"; Steps: Text) Result: Text
    var
        Step: Text;
    begin
        Result := 'open:' + Pg.Day.Value() + '[' + Log.Take() + ']';
        foreach Step in Steps.Split(' ') do begin
            Result += ' ' + Step + ':';
            case Step[1] of
                'V':
                    Pg.View().Invoke();
                'E':
                    Pg.Edit().Invoke();
                'F':
                    Result += Format(Pg.First(), 0, 9) + ':';
                'C':
                    Pg.Close();
                'N':
                    Result += MoveNoFind(Pg, Step);
                'P':
                    Result += MoveNoFind(Pg, Step);
            end;
            if Step <> 'C' then
                Result += Pg.Day.Value();
            Result += '[' + Log.Take() + ']';
        end;
    end;

    local procedure MoveNoFind(var Pg: TestPage "TP View Row NoFind"; Step: Text) Answers: Text
    var
        Count: Integer;
        Moved: Boolean;
        i: Integer;
    begin
        Evaluate(Count, CopyStr(Step, 2));
        for i := 1 to Count do
            if Step[1] = 'N' then
                Moved := Pg.Next()
            else
                Moved := Pg.Previous();
        // the answer of the last move
        Answers := Format(Moved, 0, 9) + ':';
    end;

    [Test]
    procedure Remembers_OpenEdit_Day30_VP1C()
    var
        Pg: TestPage "TP View Row Remembers";
    begin
        Initialize(30);
        Pg.OpenEdit();
        Assert.AreEqual('open:30[F=><30;R30;N1:1;R31;N1:1~406~-1:-1;R11;N-1:-1;R10;] V:30[R30;F=30;R30;] P1:true:29[] C:[R29;]', WalkRemembers(Pg, 'V P1 C'), 'walk');
    end;

    [Test]
    procedure Remembers_OpenEdit_Day30_VN1C()
    var
        Pg: TestPage "TP View Row Remembers";
    begin
        Initialize(30);
        Pg.OpenEdit();
        Assert.AreEqual('open:30[F=><30;R30;N1:1;R31;N1:1~406~-1:-1;R11;N-1:-1;R10;] V:30[R30;F=30;R30;] N1:true:31[] C:[R31;]', WalkRemembers(Pg, 'V N1 C'), 'walk');
    end;

    [Test]
    procedure Remembers_OpenEdit_Day30_VP20P1C()
    var
        Pg: TestPage "TP View Row Remembers";
    begin
        Initialize(30);
        Pg.OpenEdit();
        Assert.AreEqual('open:30[F=><30;R30;N1:1;R31;N1:1~406~-1:-1;R11;N-1:-1;R10;] V:30[R30;F=30;R30;] P20:true:10[] P1:false:10[R10;N-1:-1;R9;N-1:-1;R8;~100~1;R2;N-1:-1;R1;N-1:0;] C:[R10;]', WalkRemembers(Pg, 'V P20 P1 C'), 'walk');
    end;

    [Test]
    procedure Remembers_OpenEdit_Day30_VC()
    var
        Pg: TestPage "TP View Row Remembers";
    begin
        Initialize(30);
        Pg.OpenEdit();
        Assert.AreEqual('open:30[F=><30;R30;N1:1;R31;N1:1~406~-1:-1;R11;N-1:-1;R10;] V:30[R30;F=30;R30;] C:[]', WalkRemembers(Pg, 'V C'), 'walk');
    end;

    [Test]
    procedure Remembers_OpenEdit_Day30_P1VP1C()
    var
        Pg: TestPage "TP View Row Remembers";
    begin
        Initialize(30);
        Pg.OpenEdit();
        Assert.AreEqual('open:30[F=><30;R30;N1:1;R31;N1:1~406~-1:-1;R11;N-1:-1;R10;] P1:true:29[] V:29[R29;F=29;R29;] P1:true:28[] C:[R28;]', WalkRemembers(Pg, 'P1 V P1 C'), 'walk');
    end;

    [Test]
    procedure Remembers_OpenEdit_Day30_P20VP1C()
    var
        Pg: TestPage "TP View Row Remembers";
    begin
        Initialize(30);
        Pg.OpenEdit();
        Assert.AreEqual('open:30[F=><30;R30;N1:1;R31;N1:1~406~-1:-1;R11;N-1:-1;R10;] P20:true:10[] V:10[F=10;R10;] P1:false:10[N-1:-1;R9;N-1:-1;R8;N-1:~96~1;R2;N-1:-1;R1;N-1:0;] C:[R10;]', WalkRemembers(Pg, 'P20 V P1 C'), 'walk');
    end;

    [Test]
    procedure Remembers_OpenEdit_Day30_P20P1VP1C()
    var
        Pg: TestPage "TP View Row Remembers";
    begin
        Initialize(30);
        Pg.OpenEdit();
        Assert.AreEqual('open:30[F=><30;R30;N1:1;R31;N1:1~406~-1:-1;R11;N-1:-1;R10;] P20:true:10[] P1:false:10[N-1:-1;R9;N-1:-1;R8;N-1:~96~1;R2;N-1:-1;R1;N-1:0;] V:10[R10;F=10;R10;] P1:true:9[] C:[R9;]', WalkRemembers(Pg, 'P20 P1 V P1 C'), 'walk');
    end;

    [Test]
    procedure Remembers_OpenEdit_Day30_N1VP2C()
    var
        Pg: TestPage "TP View Row Remembers";
    begin
        Initialize(30);
        Pg.OpenEdit();
        Assert.AreEqual('open:30[F=><30;R30;N1:1;R31;N1:1~406~-1:-1;R11;N-1:-1;R10;] N1:true:31[] V:31[R31;F=31;R31;] P2:true:29[] C:[R29;]', WalkRemembers(Pg, 'N1 V P2 C'), 'walk');
    end;

    [Test]
    procedure Remembers_OpenEdit_Day30_N20VN1C()
    var
        Pg: TestPage "TP View Row Remembers";
    begin
        Initialize(30);
        Pg.OpenEdit();
        Assert.AreEqual('open:30[F=><30;R30;N1:1;R31;N1:1~406~-1:-1;R11;N-1:-1;R10;] N20:true:50[R48;R49;N1:1;R50;N1:1;R5~112~:1;R59;N1:1;R60;N1:0;] V:50[R50;F=50;R50;] N1:true:51[] C:[R51;]', WalkRemembers(Pg, 'N20 V N1 C'), 'walk');
    end;

    [Test]
    procedure Remembers_OpenEdit_Day30_VFC()
    var
        Pg: TestPage "TP View Row Remembers";
    begin
        Initialize(30);
        Pg.OpenEdit();
        Assert.AreEqual('open:30[F=><30;R30;N1:1;R31;N1:1~406~-1:-1;R11;N-1:-1;R10;] V:30[R30;F=30;R30;] F:true:1[R10;N-1:-1;R9;N-1:-1;R8;~100~1;R2;N-1:-1;R1;N-1:0;] C:[]', WalkRemembers(Pg, 'V F C'), 'walk');
    end;

    [Test]
    procedure Remembers_OpenEdit_Day30_VEVC()
    var
        Pg: TestPage "TP View Row Remembers";
    begin
        Initialize(30);
        Pg.OpenEdit();
        Assert.AreEqual('open:30[F=><30;R30;N1:1;R31;N1:1~406~-1:-1;R11;N-1:-1;R10;] V:30[R30;F=30;R30;] E:30[F=30;R30;] V:30[F=30;R30;] C:[]', WalkRemembers(Pg, 'V E V C'), 'walk');
    end;

    [Test]
    procedure Remembers_OpenEdit_Day30_VEC()
    var
        Pg: TestPage "TP View Row Remembers";
    begin
        Initialize(30);
        Pg.OpenEdit();
        Assert.AreEqual('open:30[F=><30;R30;N1:1;R31;N1:1~406~-1:-1;R11;N-1:-1;R10;] V:30[R30;F=30;R30;] E:30[F=30;R30;] C:[]', WalkRemembers(Pg, 'V E C'), 'walk');
    end;

    [Test]
    procedure Remembers_OpenEdit_Day30_P20VN1C()
    var
        Pg: TestPage "TP View Row Remembers";
    begin
        Initialize(30);
        Pg.OpenEdit();
        Assert.AreEqual('open:30[F=><30;R30;N1:1;R31;N1:1~406~-1:-1;R11;N-1:-1;R10;] P20:true:10[] V:10[F=10;R10;] N1:true:11[] C:[R11;]', WalkRemembers(Pg, 'P20 V N1 C'), 'walk');
    end;

    [Test]
    procedure Remembers_OpenEdit_Day30_VP20N1C()
    var
        Pg: TestPage "TP View Row Remembers";
    begin
        Initialize(30);
        Pg.OpenEdit();
        Assert.AreEqual('open:30[F=><30;R30;N1:1;R31;N1:1~406~-1:-1;R11;N-1:-1;R10;] V:30[R30;F=30;R30;] P20:true:10[] N1:true:11[] C:[R11;]', WalkRemembers(Pg, 'V P20 N1 C'), 'walk');
    end;

    [Test]
    procedure Remembers_OpenEdit_Day30_VN1EC()
    var
        Pg: TestPage "TP View Row Remembers";
    begin
        Initialize(30);
        Pg.OpenEdit();
        Assert.AreEqual('open:30[F=><30;R30;N1:1;R31;N1:1~406~-1:-1;R11;N-1:-1;R10;] V:30[R30;F=30;R30;] N1:true:31[] E:31[R31;F=31;R31;] C:[]', WalkRemembers(Pg, 'V N1 E C'), 'walk');
    end;

    [Test]
    procedure Remembers_OpenEdit_Day10_VP1C()
    var
        Pg: TestPage "TP View Row Remembers";
    begin
        Initialize(10);
        Pg.OpenEdit();
        Assert.AreEqual('open:10[F=><10;R10;N1:1;R11;N1:1~282~1;R2;N-1:-1;R1;N-1:0;] V:10[R10;F=10;R10;] P1:true:9[] C:[R9;]', WalkRemembers(Pg, 'V P1 C'), 'walk');
    end;

    [Test]
    procedure Remembers_OpenEdit_Day10_VN1C()
    var
        Pg: TestPage "TP View Row Remembers";
    begin
        Initialize(10);
        Pg.OpenEdit();
        Assert.AreEqual('open:10[F=><10;R10;N1:1;R11;N1:1~282~1;R2;N-1:-1;R1;N-1:0;] V:10[R10;F=10;R10;] N1:true:11[] C:[R11;]', WalkRemembers(Pg, 'V N1 C'), 'walk');
    end;

    [Test]
    procedure Remembers_OpenEdit_Day10_VP20P1C()
    var
        Pg: TestPage "TP View Row Remembers";
    begin
        Initialize(10);
        Pg.OpenEdit();
        Assert.AreEqual('open:10[F=><10;R10;N1:1;R11;N1:1~282~1;R2;N-1:-1;R1;N-1:0;] V:10[R10;F=10;R10;] P20:false:1[] P1:false:1[] C:[R1;]', WalkRemembers(Pg, 'V P20 P1 C'), 'walk');
    end;

    [Test]
    procedure Remembers_OpenEdit_Day10_VC()
    var
        Pg: TestPage "TP View Row Remembers";
    begin
        Initialize(10);
        Pg.OpenEdit();
        Assert.AreEqual('open:10[F=><10;R10;N1:1;R11;N1:1~282~1;R2;N-1:-1;R1;N-1:0;] V:10[R10;F=10;R10;] C:[]', WalkRemembers(Pg, 'V C'), 'walk');
    end;

    [Test]
    procedure Remembers_OpenEdit_Day10_P1VP1C()
    var
        Pg: TestPage "TP View Row Remembers";
    begin
        Initialize(10);
        Pg.OpenEdit();
        Assert.AreEqual('open:10[F=><10;R10;N1:1;R11;N1:1~282~1;R2;N-1:-1;R1;N-1:0;] P1:true:9[] V:9[R9;F=9;R9;] P1:true:8[] C:[R8;]', WalkRemembers(Pg, 'P1 V P1 C'), 'walk');
    end;

    [Test]
    procedure Remembers_OpenEdit_Day10_P20VP1C()
    var
        Pg: TestPage "TP View Row Remembers";
    begin
        Initialize(10);
        Pg.OpenEdit();
        Assert.AreEqual('open:10[F=><10;R10;N1:1;R11;N1:1~282~1;R2;N-1:-1;R1;N-1:0;] P20:false:1[] V:1[F=1;R1;] P1:false:1[] C:[]', WalkRemembers(Pg, 'P20 V P1 C'), 'walk');
    end;

    [Test]
    procedure Remembers_OpenEdit_Day10_P20P1VP1C()
    var
        Pg: TestPage "TP View Row Remembers";
    begin
        Initialize(10);
        Pg.OpenEdit();
        Assert.AreEqual('open:10[F=><10;R10;N1:1;R11;N1:1~282~1;R2;N-1:-1;R1;N-1:0;] P20:false:1[] P1:false:1[] V:1[F=1;R1;] P1:false:1[] C:[]', WalkRemembers(Pg, 'P20 P1 V P1 C'), 'walk');
    end;

    [Test]
    procedure Remembers_OpenEdit_Day10_N1VP2C()
    var
        Pg: TestPage "TP View Row Remembers";
    begin
        Initialize(10);
        Pg.OpenEdit();
        Assert.AreEqual('open:10[F=><10;R10;N1:1;R11;N1:1~282~1;R2;N-1:-1;R1;N-1:0;] N1:true:11[] V:11[R11;F=11;R11;] P2:true:9[] C:[R9;]', WalkRemembers(Pg, 'N1 V P2 C'), 'walk');
    end;

    [Test]
    procedure Remembers_OpenEdit_Day10_N20VN1C()
    var
        Pg: TestPage "TP View Row Remembers";
    begin
        Initialize(10);
        Pg.OpenEdit();
        Assert.AreEqual('open:10[F=><10;R10;N1:1;R11;N1:1~282~1;R2;N-1:-1;R1;N-1:0;] N20:true:30[R28;R29;N1:1;R30;N1:1;R3~188~47;N1:1;R48;N1:1;R49;] V:30[R30;F=30;R30;] N1:true:31[] C:[R31;]', WalkRemembers(Pg, 'N20 V N1 C'), 'walk');
    end;

    [Test]
    procedure Remembers_OpenEdit_Day10_VFC()
    var
        Pg: TestPage "TP View Row Remembers";
    begin
        Initialize(10);
        Pg.OpenEdit();
        Assert.AreEqual('open:10[F=><10;R10;N1:1;R11;N1:1~282~1;R2;N-1:-1;R1;N-1:0;] V:10[R10;F=10;R10;] F:true:1[] C:[R1;]', WalkRemembers(Pg, 'V F C'), 'walk');
    end;

    [Test]
    procedure Remembers_OpenEdit_Day10_VEVC()
    var
        Pg: TestPage "TP View Row Remembers";
    begin
        Initialize(10);
        Pg.OpenEdit();
        Assert.AreEqual('open:10[F=><10;R10;N1:1;R11;N1:1~282~1;R2;N-1:-1;R1;N-1:0;] V:10[R10;F=10;R10;] E:10[F=10;R10;] V:10[F=10;R10;] C:[]', WalkRemembers(Pg, 'V E V C'), 'walk');
    end;

    [Test]
    procedure Remembers_OpenEdit_Day10_VEC()
    var
        Pg: TestPage "TP View Row Remembers";
    begin
        Initialize(10);
        Pg.OpenEdit();
        Assert.AreEqual('open:10[F=><10;R10;N1:1;R11;N1:1~282~1;R2;N-1:-1;R1;N-1:0;] V:10[R10;F=10;R10;] E:10[F=10;R10;] C:[]', WalkRemembers(Pg, 'V E C'), 'walk');
    end;

    [Test]
    procedure Remembers_OpenEdit_Day10_P20VN1C()
    var
        Pg: TestPage "TP View Row Remembers";
    begin
        Initialize(10);
        Pg.OpenEdit();
        Assert.AreEqual('open:10[F=><10;R10;N1:1;R11;N1:1~282~1;R2;N-1:-1;R1;N-1:0;] P20:false:1[] V:1[F=1;R1;] N1:true:2[] C:[R2;]', WalkRemembers(Pg, 'P20 V N1 C'), 'walk');
    end;

    [Test]
    procedure Remembers_OpenEdit_Day10_VP20N1C()
    var
        Pg: TestPage "TP View Row Remembers";
    begin
        Initialize(10);
        Pg.OpenEdit();
        Assert.AreEqual('open:10[F=><10;R10;N1:1;R11;N1:1~282~1;R2;N-1:-1;R1;N-1:0;] V:10[R10;F=10;R10;] P20:false:1[] N1:true:2[] C:[R2;]', WalkRemembers(Pg, 'V P20 N1 C'), 'walk');
    end;

    [Test]
    procedure Remembers_OpenEdit_Day10_VN1EC()
    var
        Pg: TestPage "TP View Row Remembers";
    begin
        Initialize(10);
        Pg.OpenEdit();
        Assert.AreEqual('open:10[F=><10;R10;N1:1;R11;N1:1~282~1;R2;N-1:-1;R1;N-1:0;] V:10[R10;F=10;R10;] N1:true:11[] E:11[R11;F=11;R11;] C:[]', WalkRemembers(Pg, 'V N1 E C'), 'walk');
    end;

    [Test]
    procedure Remembers_OpenEdit_Day1_VP1C()
    var
        Pg: TestPage "TP View Row Remembers";
    begin
        Initialize(1);
        Pg.OpenEdit();
        Assert.AreEqual('open:1[F=><1;R1;N1:1;R2;N1:1;R3~181~19;N1:1;R20;R1;N-1:0;] V:1[F=1;R1;] P1:false:1[] C:[]', WalkRemembers(Pg, 'V P1 C'), 'walk');
    end;

    [Test]
    procedure Remembers_OpenEdit_Day1_VN1C()
    var
        Pg: TestPage "TP View Row Remembers";
    begin
        Initialize(1);
        Pg.OpenEdit();
        Assert.AreEqual('open:1[F=><1;R1;N1:1;R2;N1:1;R3~181~19;N1:1;R20;R1;N-1:0;] V:1[F=1;R1;] N1:true:2[] C:[R2;]', WalkRemembers(Pg, 'V N1 C'), 'walk');
    end;

    [Test]
    procedure Remembers_OpenEdit_Day1_VP20P1C()
    var
        Pg: TestPage "TP View Row Remembers";
    begin
        Initialize(1);
        Pg.OpenEdit();
        Assert.AreEqual('open:1[F=><1;R1;N1:1;R2;N1:1;R3~181~19;N1:1;R20;R1;N-1:0;] V:1[F=1;R1;] P20:false:1[] P1:false:1[] C:[]', WalkRemembers(Pg, 'V P20 P1 C'), 'walk');
    end;

    [Test]
    procedure Remembers_OpenEdit_Day1_VC()
    var
        Pg: TestPage "TP View Row Remembers";
    begin
        Initialize(1);
        Pg.OpenEdit();
        Assert.AreEqual('open:1[F=><1;R1;N1:1;R2;N1:1;R3~181~19;N1:1;R20;R1;N-1:0;] V:1[F=1;R1;] C:[]', WalkRemembers(Pg, 'V C'), 'walk');
    end;

    [Test]
    procedure Remembers_OpenEdit_Day1_P1VP1C()
    var
        Pg: TestPage "TP View Row Remembers";
    begin
        Initialize(1);
        Pg.OpenEdit();
        Assert.AreEqual('open:1[F=><1;R1;N1:1;R2;N1:1;R3~181~19;N1:1;R20;R1;N-1:0;] P1:false:1[] V:1[F=1;R1;] P1:false:1[] C:[]', WalkRemembers(Pg, 'P1 V P1 C'), 'walk');
    end;

    [Test]
    procedure Remembers_OpenEdit_Day1_P20VP1C()
    var
        Pg: TestPage "TP View Row Remembers";
    begin
        Initialize(1);
        Pg.OpenEdit();
        Assert.AreEqual('open:1[F=><1;R1;N1:1;R2;N1:1;R3~181~19;N1:1;R20;R1;N-1:0;] P20:false:1[] V:1[F=1;R1;] P1:false:1[] C:[]', WalkRemembers(Pg, 'P20 V P1 C'), 'walk');
    end;

    [Test]
    procedure Remembers_OpenEdit_Day1_P20P1VP1C()
    var
        Pg: TestPage "TP View Row Remembers";
    begin
        Initialize(1);
        Pg.OpenEdit();
        Assert.AreEqual('open:1[F=><1;R1;N1:1;R2;N1:1;R3~181~19;N1:1;R20;R1;N-1:0;] P20:false:1[] P1:false:1[] V:1[F=1;R1;] P1:false:1[] C:[]', WalkRemembers(Pg, 'P20 P1 V P1 C'), 'walk');
    end;

    [Test]
    procedure Remembers_OpenEdit_Day1_N1VP2C()
    var
        Pg: TestPage "TP View Row Remembers";
    begin
        Initialize(1);
        Pg.OpenEdit();
        Assert.AreEqual('open:1[F=><1;R1;N1:1;R2;N1:1;R3~181~19;N1:1;R20;R1;N-1:0;] N1:true:2[] V:2[R2;F=2;R2;] P2:false:1[] C:[R1;]', WalkRemembers(Pg, 'N1 V P2 C'), 'walk');
    end;

    [Test]
    procedure Remembers_OpenEdit_Day1_N20VN1C()
    var
        Pg: TestPage "TP View Row Remembers";
    begin
        Initialize(1);
        Pg.OpenEdit();
        Assert.AreEqual('open:1[F=><1;R1;N1:1;R2;N1:1;R3~181~19;N1:1;R20;R1;N-1:0;] N20:true:21[R19;R20;N1:1;R21;N1:1;R2~188~38;N1:1;R39;N1:1;R40;] V:21[R21;F=21;R21;] N1:true:22[] C:[R22;]', WalkRemembers(Pg, 'N20 V N1 C'), 'walk');
    end;

    [Test]
    procedure Remembers_OpenEdit_Day1_VFC()
    var
        Pg: TestPage "TP View Row Remembers";
    begin
        Initialize(1);
        Pg.OpenEdit();
        Assert.AreEqual('open:1[F=><1;R1;N1:1;R2;N1:1;R3~181~19;N1:1;R20;R1;N-1:0;] V:1[F=1;R1;] F:true:1[] C:[]', WalkRemembers(Pg, 'V F C'), 'walk');
    end;

    [Test]
    procedure Remembers_OpenEdit_Day1_VEVC()
    var
        Pg: TestPage "TP View Row Remembers";
    begin
        Initialize(1);
        Pg.OpenEdit();
        Assert.AreEqual('open:1[F=><1;R1;N1:1;R2;N1:1;R3~181~19;N1:1;R20;R1;N-1:0;] V:1[F=1;R1;] E:1[F=1;R1;] V:1[F=1;R1;] C:[]', WalkRemembers(Pg, 'V E V C'), 'walk');
    end;

    [Test]
    procedure Remembers_OpenEdit_Day1_VEC()
    var
        Pg: TestPage "TP View Row Remembers";
    begin
        Initialize(1);
        Pg.OpenEdit();
        Assert.AreEqual('open:1[F=><1;R1;N1:1;R2;N1:1;R3~181~19;N1:1;R20;R1;N-1:0;] V:1[F=1;R1;] E:1[F=1;R1;] C:[]', WalkRemembers(Pg, 'V E C'), 'walk');
    end;

    [Test]
    procedure Remembers_OpenEdit_Day1_P20VN1C()
    var
        Pg: TestPage "TP View Row Remembers";
    begin
        Initialize(1);
        Pg.OpenEdit();
        Assert.AreEqual('open:1[F=><1;R1;N1:1;R2;N1:1;R3~181~19;N1:1;R20;R1;N-1:0;] P20:false:1[] V:1[F=1;R1;] N1:true:2[] C:[R2;]', WalkRemembers(Pg, 'P20 V N1 C'), 'walk');
    end;

    [Test]
    procedure Remembers_OpenEdit_Day1_VP20N1C()
    var
        Pg: TestPage "TP View Row Remembers";
    begin
        Initialize(1);
        Pg.OpenEdit();
        Assert.AreEqual('open:1[F=><1;R1;N1:1;R2;N1:1;R3~181~19;N1:1;R20;R1;N-1:0;] V:1[F=1;R1;] P20:false:1[] N1:true:2[] C:[R2;]', WalkRemembers(Pg, 'V P20 N1 C'), 'walk');
    end;

    [Test]
    procedure Remembers_OpenEdit_Day1_VN1EC()
    var
        Pg: TestPage "TP View Row Remembers";
    begin
        Initialize(1);
        Pg.OpenEdit();
        Assert.AreEqual('open:1[F=><1;R1;N1:1;R2;N1:1;R3~181~19;N1:1;R20;R1;N-1:0;] V:1[F=1;R1;] N1:true:2[] E:2[R2;F=2;R2;] C:[]', WalkRemembers(Pg, 'V N1 E C'), 'walk');
    end;

    [Test]
    procedure Remembers_OpenView_Day30_EP1C()
    var
        Pg: TestPage "TP View Row Remembers";
    begin
        Initialize(30);
        Pg.OpenView();
        Assert.AreEqual('open:30[F=><30;R30;N1:1;R31;N1:1~406~-1:-1;R11;N-1:-1;R10;] E:30[R30;F=30;R30;] P1:true:29[] C:[R29;]', WalkRemembers(Pg, 'E P1 C'), 'walk');
    end;

    [Test]
    procedure Remembers_OpenView_Day30_EP20P1C()
    var
        Pg: TestPage "TP View Row Remembers";
    begin
        Initialize(30);
        Pg.OpenView();
        Assert.AreEqual('open:30[F=><30;R30;N1:1;R31;N1:1~406~-1:-1;R11;N-1:-1;R10;] E:30[R30;F=30;R30;] P20:true:10[] P1:false:10[R10;N-1:-1;R9;N-1:-1;R8;~100~1;R2;N-1:-1;R1;N-1:0;] C:[R10;]', WalkRemembers(Pg, 'E P20 P1 C'), 'walk');
    end;

    [Test]
    procedure Remembers_OpenView_Day30_EVP1C()
    var
        Pg: TestPage "TP View Row Remembers";
    begin
        Initialize(30);
        Pg.OpenView();
        Assert.AreEqual('open:30[F=><30;R30;N1:1;R31;N1:1~406~-1:-1;R11;N-1:-1;R10;] E:30[R30;F=30;R30;] V:30[F=30;R30;] P1:true:29[] C:[R29;]', WalkRemembers(Pg, 'E V P1 C'), 'walk');
    end;

    [Test]
    procedure Remembers_OpenView_Day30_P20P1C()
    var
        Pg: TestPage "TP View Row Remembers";
    begin
        Initialize(30);
        Pg.OpenView();
        Assert.AreEqual('open:30[F=><30;R30;N1:1;R31;N1:1~406~-1:-1;R11;N-1:-1;R10;] P20:true:10[] P1:false:10[N-1:-1;R9;N-1:-1;R8;N-1:~96~1;R2;N-1:-1;R1;N-1:0;] C:[R10;]', WalkRemembers(Pg, 'P20 P1 C'), 'walk');
    end;

    [Test]
    procedure Follows_OpenEdit_Day30_VP1C()
    var
        Pg: TestPage "TP View Row Follows";
    begin
        Initialize(30);
        Pg.OpenEdit();
        Assert.AreEqual('open:30[F=><30;R30;N1:1;R31;N1:1~406~-1:-1;R11;N-1:-1;R10;] V:30[R30;F=30;R30;] P1:true:29[] C:[R29;]', WalkFollows(Pg, 'V P1 C'), 'walk');
    end;

    [Test]
    procedure Follows_OpenEdit_Day30_VN1C()
    var
        Pg: TestPage "TP View Row Follows";
    begin
        Initialize(30);
        Pg.OpenEdit();
        Assert.AreEqual('open:30[F=><30;R30;N1:1;R31;N1:1~406~-1:-1;R11;N-1:-1;R10;] V:30[R30;F=30;R30;] N1:true:31[] C:[R31;]', WalkFollows(Pg, 'V N1 C'), 'walk');
    end;

    [Test]
    procedure Follows_OpenEdit_Day30_VP20P1C()
    var
        Pg: TestPage "TP View Row Follows";
    begin
        Initialize(30);
        Pg.OpenEdit();
        Assert.AreEqual('open:30[F=><30;R30;N1:1;R31;N1:1~406~-1:-1;R11;N-1:-1;R10;] V:30[R30;F=30;R30;] P20:true:10[] P1:false:10[R10;N-1:-1;R9;N-1:-1;R8;~100~1;R2;N-1:-1;R1;N-1:0;] C:[R10;]', WalkFollows(Pg, 'V P20 P1 C'), 'walk');
    end;

    [Test]
    procedure Follows_OpenEdit_Day30_VC()
    var
        Pg: TestPage "TP View Row Follows";
    begin
        Initialize(30);
        Pg.OpenEdit();
        Assert.AreEqual('open:30[F=><30;R30;N1:1;R31;N1:1~406~-1:-1;R11;N-1:-1;R10;] V:30[R30;F=30;R30;] C:[]', WalkFollows(Pg, 'V C'), 'walk');
    end;

    [Test]
    procedure Follows_OpenEdit_Day30_P1VP1C()
    var
        Pg: TestPage "TP View Row Follows";
    begin
        Initialize(30);
        Pg.OpenEdit();
        Assert.AreEqual('open:30[F=><30;R30;N1:1;R31;N1:1~406~-1:-1;R11;N-1:-1;R10;] P1:true:29[] V:29[R29;F=29;R29;] P1:true:28[] C:[R28;]', WalkFollows(Pg, 'P1 V P1 C'), 'walk');
    end;

    [Test]
    procedure Follows_OpenEdit_Day30_P20VP1C()
    var
        Pg: TestPage "TP View Row Follows";
    begin
        Initialize(30);
        Pg.OpenEdit();
        Assert.AreEqual('open:30[F=><30;R30;N1:1;R31;N1:1~406~-1:-1;R11;N-1:-1;R10;] P20:true:10[] V:10[F=10;R10;] P1:false:10[N-1:-1;R9;N-1:-1;R8;N-1:~96~1;R2;N-1:-1;R1;N-1:0;] C:[R10;]', WalkFollows(Pg, 'P20 V P1 C'), 'walk');
    end;

    [Test]
    procedure Follows_OpenEdit_Day30_P20P1VP1C()
    var
        Pg: TestPage "TP View Row Follows";
    begin
        Initialize(30);
        Pg.OpenEdit();
        Assert.AreEqual('open:30[F=><30;R30;N1:1;R31;N1:1~406~-1:-1;R11;N-1:-1;R10;] P20:true:10[] P1:false:10[N-1:-1;R9;N-1:-1;R8;N-1:~96~1;R2;N-1:-1;R1;N-1:0;] V:10[R10;F=10;R10;] P1:true:9[] C:[R9;]', WalkFollows(Pg, 'P20 P1 V P1 C'), 'walk');
    end;

    [Test]
    procedure Follows_OpenEdit_Day30_N1VP2C()
    var
        Pg: TestPage "TP View Row Follows";
    begin
        Initialize(30);
        Pg.OpenEdit();
        Assert.AreEqual('open:30[F=><30;R30;N1:1;R31;N1:1~406~-1:-1;R11;N-1:-1;R10;] N1:true:31[] V:31[R31;F=31;R31;] P2:true:29[] C:[R29;]', WalkFollows(Pg, 'N1 V P2 C'), 'walk');
    end;

    [Test]
    procedure Follows_OpenEdit_Day30_N20VN1C()
    var
        Pg: TestPage "TP View Row Follows";
    begin
        Initialize(30);
        Pg.OpenEdit();
        Assert.AreEqual('open:30[F=><30;R30;N1:1;R31;N1:1~406~-1:-1;R11;N-1:-1;R10;] N20:true:50[R48;R49;N1:1;R50;N1:1;R5~112~:1;R59;N1:1;R60;N1:0;] V:50[R50;F=50;R50;] N1:true:51[] C:[R51;]', WalkFollows(Pg, 'N20 V N1 C'), 'walk');
    end;

    [Test]
    procedure Follows_OpenEdit_Day30_VFC()
    var
        Pg: TestPage "TP View Row Follows";
    begin
        Initialize(30);
        Pg.OpenEdit();
        Assert.AreEqual('open:30[F=><30;R30;N1:1;R31;N1:1~406~-1:-1;R11;N-1:-1;R10;] V:30[R30;F=30;R30;] F:true:1[R10;N-1:-1;R9;N-1:-1;R8;~100~1;R2;N-1:-1;R1;N-1:0;] C:[]', WalkFollows(Pg, 'V F C'), 'walk');
    end;

    [Test]
    procedure Follows_OpenEdit_Day30_VEVC()
    var
        Pg: TestPage "TP View Row Follows";
    begin
        Initialize(30);
        Pg.OpenEdit();
        Assert.AreEqual('open:30[F=><30;R30;N1:1;R31;N1:1~406~-1:-1;R11;N-1:-1;R10;] V:30[R30;F=30;R30;] E:30[F=30;R30;] V:30[F=30;R30;] C:[]', WalkFollows(Pg, 'V E V C'), 'walk');
    end;

    [Test]
    procedure Follows_OpenEdit_Day30_VEC()
    var
        Pg: TestPage "TP View Row Follows";
    begin
        Initialize(30);
        Pg.OpenEdit();
        Assert.AreEqual('open:30[F=><30;R30;N1:1;R31;N1:1~406~-1:-1;R11;N-1:-1;R10;] V:30[R30;F=30;R30;] E:30[F=30;R30;] C:[]', WalkFollows(Pg, 'V E C'), 'walk');
    end;

    [Test]
    procedure Follows_OpenEdit_Day30_P20VN1C()
    var
        Pg: TestPage "TP View Row Follows";
    begin
        Initialize(30);
        Pg.OpenEdit();
        Assert.AreEqual('open:30[F=><30;R30;N1:1;R31;N1:1~406~-1:-1;R11;N-1:-1;R10;] P20:true:10[] V:10[F=10;R10;] N1:true:11[] C:[R11;]', WalkFollows(Pg, 'P20 V N1 C'), 'walk');
    end;

    [Test]
    procedure Follows_OpenEdit_Day30_VP20N1C()
    var
        Pg: TestPage "TP View Row Follows";
    begin
        Initialize(30);
        Pg.OpenEdit();
        Assert.AreEqual('open:30[F=><30;R30;N1:1;R31;N1:1~406~-1:-1;R11;N-1:-1;R10;] V:30[R30;F=30;R30;] P20:true:10[] N1:true:11[] C:[R11;]', WalkFollows(Pg, 'V P20 N1 C'), 'walk');
    end;

    [Test]
    procedure Follows_OpenEdit_Day30_VN1EC()
    var
        Pg: TestPage "TP View Row Follows";
    begin
        Initialize(30);
        Pg.OpenEdit();
        Assert.AreEqual('open:30[F=><30;R30;N1:1;R31;N1:1~406~-1:-1;R11;N-1:-1;R10;] V:30[R30;F=30;R30;] N1:true:31[] E:31[R31;F=31;R31;] C:[]', WalkFollows(Pg, 'V N1 E C'), 'walk');
    end;

    [Test]
    procedure Follows_OpenEdit_Day10_VP1C()
    var
        Pg: TestPage "TP View Row Follows";
    begin
        Initialize(10);
        Pg.OpenEdit();
        Assert.AreEqual('open:10[F=><10;R10;N1:1;R11;N1:1~282~1;R2;N-1:-1;R1;N-1:0;] V:10[R10;F=10;R10;] P1:true:9[] C:[R9;]', WalkFollows(Pg, 'V P1 C'), 'walk');
    end;

    [Test]
    procedure Follows_OpenEdit_Day10_VN1C()
    var
        Pg: TestPage "TP View Row Follows";
    begin
        Initialize(10);
        Pg.OpenEdit();
        Assert.AreEqual('open:10[F=><10;R10;N1:1;R11;N1:1~282~1;R2;N-1:-1;R1;N-1:0;] V:10[R10;F=10;R10;] N1:true:11[] C:[R11;]', WalkFollows(Pg, 'V N1 C'), 'walk');
    end;

    [Test]
    procedure Follows_OpenEdit_Day10_VP20P1C()
    var
        Pg: TestPage "TP View Row Follows";
    begin
        Initialize(10);
        Pg.OpenEdit();
        Assert.AreEqual('open:10[F=><10;R10;N1:1;R11;N1:1~282~1;R2;N-1:-1;R1;N-1:0;] V:10[R10;F=10;R10;] P20:false:1[] P1:false:1[] C:[R1;]', WalkFollows(Pg, 'V P20 P1 C'), 'walk');
    end;

    [Test]
    procedure Follows_OpenEdit_Day10_VC()
    var
        Pg: TestPage "TP View Row Follows";
    begin
        Initialize(10);
        Pg.OpenEdit();
        Assert.AreEqual('open:10[F=><10;R10;N1:1;R11;N1:1~282~1;R2;N-1:-1;R1;N-1:0;] V:10[R10;F=10;R10;] C:[]', WalkFollows(Pg, 'V C'), 'walk');
    end;

    [Test]
    procedure Follows_OpenEdit_Day10_P1VP1C()
    var
        Pg: TestPage "TP View Row Follows";
    begin
        Initialize(10);
        Pg.OpenEdit();
        Assert.AreEqual('open:10[F=><10;R10;N1:1;R11;N1:1~282~1;R2;N-1:-1;R1;N-1:0;] P1:true:9[] V:9[R9;F=9;R9;] P1:true:8[] C:[R8;]', WalkFollows(Pg, 'P1 V P1 C'), 'walk');
    end;

    [Test]
    procedure Follows_OpenEdit_Day10_P20VP1C()
    var
        Pg: TestPage "TP View Row Follows";
    begin
        Initialize(10);
        Pg.OpenEdit();
        Assert.AreEqual('open:10[F=><10;R10;N1:1;R11;N1:1~282~1;R2;N-1:-1;R1;N-1:0;] P20:false:1[] V:1[F=1;R1;] P1:false:1[] C:[]', WalkFollows(Pg, 'P20 V P1 C'), 'walk');
    end;

    [Test]
    procedure Follows_OpenEdit_Day10_P20P1VP1C()
    var
        Pg: TestPage "TP View Row Follows";
    begin
        Initialize(10);
        Pg.OpenEdit();
        Assert.AreEqual('open:10[F=><10;R10;N1:1;R11;N1:1~282~1;R2;N-1:-1;R1;N-1:0;] P20:false:1[] P1:false:1[] V:1[F=1;R1;] P1:false:1[] C:[]', WalkFollows(Pg, 'P20 P1 V P1 C'), 'walk');
    end;

    [Test]
    procedure Follows_OpenEdit_Day10_N1VP2C()
    var
        Pg: TestPage "TP View Row Follows";
    begin
        Initialize(10);
        Pg.OpenEdit();
        Assert.AreEqual('open:10[F=><10;R10;N1:1;R11;N1:1~282~1;R2;N-1:-1;R1;N-1:0;] N1:true:11[] V:11[R11;F=11;R11;] P2:true:9[] C:[R9;]', WalkFollows(Pg, 'N1 V P2 C'), 'walk');
    end;

    [Test]
    procedure Follows_OpenEdit_Day10_N20VN1C()
    var
        Pg: TestPage "TP View Row Follows";
    begin
        Initialize(10);
        Pg.OpenEdit();
        Assert.AreEqual('open:10[F=><10;R10;N1:1;R11;N1:1~282~1;R2;N-1:-1;R1;N-1:0;] N20:true:30[R28;R29;N1:1;R30;N1:1;R3~188~47;N1:1;R48;N1:1;R49;] V:30[R30;F=30;R30;] N1:true:31[] C:[R31;]', WalkFollows(Pg, 'N20 V N1 C'), 'walk');
    end;

    [Test]
    procedure Follows_OpenEdit_Day10_VFC()
    var
        Pg: TestPage "TP View Row Follows";
    begin
        Initialize(10);
        Pg.OpenEdit();
        Assert.AreEqual('open:10[F=><10;R10;N1:1;R11;N1:1~282~1;R2;N-1:-1;R1;N-1:0;] V:10[R10;F=10;R10;] F:true:1[] C:[R1;]', WalkFollows(Pg, 'V F C'), 'walk');
    end;

    [Test]
    procedure Follows_OpenEdit_Day10_VEVC()
    var
        Pg: TestPage "TP View Row Follows";
    begin
        Initialize(10);
        Pg.OpenEdit();
        Assert.AreEqual('open:10[F=><10;R10;N1:1;R11;N1:1~282~1;R2;N-1:-1;R1;N-1:0;] V:10[R10;F=10;R10;] E:10[F=10;R10;] V:10[F=10;R10;] C:[]', WalkFollows(Pg, 'V E V C'), 'walk');
    end;

    [Test]
    procedure Follows_OpenEdit_Day10_VEC()
    var
        Pg: TestPage "TP View Row Follows";
    begin
        Initialize(10);
        Pg.OpenEdit();
        Assert.AreEqual('open:10[F=><10;R10;N1:1;R11;N1:1~282~1;R2;N-1:-1;R1;N-1:0;] V:10[R10;F=10;R10;] E:10[F=10;R10;] C:[]', WalkFollows(Pg, 'V E C'), 'walk');
    end;

    [Test]
    procedure Follows_OpenEdit_Day10_P20VN1C()
    var
        Pg: TestPage "TP View Row Follows";
    begin
        Initialize(10);
        Pg.OpenEdit();
        Assert.AreEqual('open:10[F=><10;R10;N1:1;R11;N1:1~282~1;R2;N-1:-1;R1;N-1:0;] P20:false:1[] V:1[F=1;R1;] N1:true:2[] C:[R2;]', WalkFollows(Pg, 'P20 V N1 C'), 'walk');
    end;

    [Test]
    procedure Follows_OpenEdit_Day10_VP20N1C()
    var
        Pg: TestPage "TP View Row Follows";
    begin
        Initialize(10);
        Pg.OpenEdit();
        Assert.AreEqual('open:10[F=><10;R10;N1:1;R11;N1:1~282~1;R2;N-1:-1;R1;N-1:0;] V:10[R10;F=10;R10;] P20:false:1[] N1:true:2[] C:[R2;]', WalkFollows(Pg, 'V P20 N1 C'), 'walk');
    end;

    [Test]
    procedure Follows_OpenEdit_Day10_VN1EC()
    var
        Pg: TestPage "TP View Row Follows";
    begin
        Initialize(10);
        Pg.OpenEdit();
        Assert.AreEqual('open:10[F=><10;R10;N1:1;R11;N1:1~282~1;R2;N-1:-1;R1;N-1:0;] V:10[R10;F=10;R10;] N1:true:11[] E:11[R11;F=11;R11;] C:[]', WalkFollows(Pg, 'V N1 E C'), 'walk');
    end;

    [Test]
    procedure Follows_OpenEdit_Day1_VP1C()
    var
        Pg: TestPage "TP View Row Follows";
    begin
        Initialize(1);
        Pg.OpenEdit();
        Assert.AreEqual('open:1[F=><1;R1;N1:1;R2;N1:1;R3~181~19;N1:1;R20;R1;N-1:0;] V:1[F=1;R1;] P1:false:1[] C:[]', WalkFollows(Pg, 'V P1 C'), 'walk');
    end;

    [Test]
    procedure Follows_OpenEdit_Day1_VN1C()
    var
        Pg: TestPage "TP View Row Follows";
    begin
        Initialize(1);
        Pg.OpenEdit();
        Assert.AreEqual('open:1[F=><1;R1;N1:1;R2;N1:1;R3~181~19;N1:1;R20;R1;N-1:0;] V:1[F=1;R1;] N1:true:2[] C:[R2;]', WalkFollows(Pg, 'V N1 C'), 'walk');
    end;

    [Test]
    procedure Follows_OpenEdit_Day1_VP20P1C()
    var
        Pg: TestPage "TP View Row Follows";
    begin
        Initialize(1);
        Pg.OpenEdit();
        Assert.AreEqual('open:1[F=><1;R1;N1:1;R2;N1:1;R3~181~19;N1:1;R20;R1;N-1:0;] V:1[F=1;R1;] P20:false:1[] P1:false:1[] C:[]', WalkFollows(Pg, 'V P20 P1 C'), 'walk');
    end;

    [Test]
    procedure Follows_OpenEdit_Day1_VC()
    var
        Pg: TestPage "TP View Row Follows";
    begin
        Initialize(1);
        Pg.OpenEdit();
        Assert.AreEqual('open:1[F=><1;R1;N1:1;R2;N1:1;R3~181~19;N1:1;R20;R1;N-1:0;] V:1[F=1;R1;] C:[]', WalkFollows(Pg, 'V C'), 'walk');
    end;

    [Test]
    procedure Follows_OpenEdit_Day1_P1VP1C()
    var
        Pg: TestPage "TP View Row Follows";
    begin
        Initialize(1);
        Pg.OpenEdit();
        Assert.AreEqual('open:1[F=><1;R1;N1:1;R2;N1:1;R3~181~19;N1:1;R20;R1;N-1:0;] P1:false:1[] V:1[F=1;R1;] P1:false:1[] C:[]', WalkFollows(Pg, 'P1 V P1 C'), 'walk');
    end;

    [Test]
    procedure Follows_OpenEdit_Day1_P20VP1C()
    var
        Pg: TestPage "TP View Row Follows";
    begin
        Initialize(1);
        Pg.OpenEdit();
        Assert.AreEqual('open:1[F=><1;R1;N1:1;R2;N1:1;R3~181~19;N1:1;R20;R1;N-1:0;] P20:false:1[] V:1[F=1;R1;] P1:false:1[] C:[]', WalkFollows(Pg, 'P20 V P1 C'), 'walk');
    end;

    [Test]
    procedure Follows_OpenEdit_Day1_P20P1VP1C()
    var
        Pg: TestPage "TP View Row Follows";
    begin
        Initialize(1);
        Pg.OpenEdit();
        Assert.AreEqual('open:1[F=><1;R1;N1:1;R2;N1:1;R3~181~19;N1:1;R20;R1;N-1:0;] P20:false:1[] P1:false:1[] V:1[F=1;R1;] P1:false:1[] C:[]', WalkFollows(Pg, 'P20 P1 V P1 C'), 'walk');
    end;

    [Test]
    procedure Follows_OpenEdit_Day1_N1VP2C()
    var
        Pg: TestPage "TP View Row Follows";
    begin
        Initialize(1);
        Pg.OpenEdit();
        Assert.AreEqual('open:1[F=><1;R1;N1:1;R2;N1:1;R3~181~19;N1:1;R20;R1;N-1:0;] N1:true:2[] V:2[R2;F=2;R2;] P2:false:1[] C:[R1;]', WalkFollows(Pg, 'N1 V P2 C'), 'walk');
    end;

    [Test]
    procedure Follows_OpenEdit_Day1_N20VN1C()
    var
        Pg: TestPage "TP View Row Follows";
    begin
        Initialize(1);
        Pg.OpenEdit();
        Assert.AreEqual('open:1[F=><1;R1;N1:1;R2;N1:1;R3~181~19;N1:1;R20;R1;N-1:0;] N20:true:21[R19;R20;N1:1;R21;N1:1;R2~188~38;N1:1;R39;N1:1;R40;] V:21[R21;F=21;R21;] N1:true:22[] C:[R22;]', WalkFollows(Pg, 'N20 V N1 C'), 'walk');
    end;

    [Test]
    procedure Follows_OpenEdit_Day1_VFC()
    var
        Pg: TestPage "TP View Row Follows";
    begin
        Initialize(1);
        Pg.OpenEdit();
        Assert.AreEqual('open:1[F=><1;R1;N1:1;R2;N1:1;R3~181~19;N1:1;R20;R1;N-1:0;] V:1[F=1;R1;] F:true:1[] C:[]', WalkFollows(Pg, 'V F C'), 'walk');
    end;

    [Test]
    procedure Follows_OpenEdit_Day1_VEVC()
    var
        Pg: TestPage "TP View Row Follows";
    begin
        Initialize(1);
        Pg.OpenEdit();
        Assert.AreEqual('open:1[F=><1;R1;N1:1;R2;N1:1;R3~181~19;N1:1;R20;R1;N-1:0;] V:1[F=1;R1;] E:1[F=1;R1;] V:1[F=1;R1;] C:[]', WalkFollows(Pg, 'V E V C'), 'walk');
    end;

    [Test]
    procedure Follows_OpenEdit_Day1_VEC()
    var
        Pg: TestPage "TP View Row Follows";
    begin
        Initialize(1);
        Pg.OpenEdit();
        Assert.AreEqual('open:1[F=><1;R1;N1:1;R2;N1:1;R3~181~19;N1:1;R20;R1;N-1:0;] V:1[F=1;R1;] E:1[F=1;R1;] C:[]', WalkFollows(Pg, 'V E C'), 'walk');
    end;

    [Test]
    procedure Follows_OpenEdit_Day1_P20VN1C()
    var
        Pg: TestPage "TP View Row Follows";
    begin
        Initialize(1);
        Pg.OpenEdit();
        Assert.AreEqual('open:1[F=><1;R1;N1:1;R2;N1:1;R3~181~19;N1:1;R20;R1;N-1:0;] P20:false:1[] V:1[F=1;R1;] N1:true:2[] C:[R2;]', WalkFollows(Pg, 'P20 V N1 C'), 'walk');
    end;

    [Test]
    procedure Follows_OpenEdit_Day1_VP20N1C()
    var
        Pg: TestPage "TP View Row Follows";
    begin
        Initialize(1);
        Pg.OpenEdit();
        Assert.AreEqual('open:1[F=><1;R1;N1:1;R2;N1:1;R3~181~19;N1:1;R20;R1;N-1:0;] V:1[F=1;R1;] P20:false:1[] N1:true:2[] C:[R2;]', WalkFollows(Pg, 'V P20 N1 C'), 'walk');
    end;

    [Test]
    procedure Follows_OpenEdit_Day1_VN1EC()
    var
        Pg: TestPage "TP View Row Follows";
    begin
        Initialize(1);
        Pg.OpenEdit();
        Assert.AreEqual('open:1[F=><1;R1;N1:1;R2;N1:1;R3~181~19;N1:1;R20;R1;N-1:0;] V:1[F=1;R1;] N1:true:2[] E:2[R2;F=2;R2;] C:[]', WalkFollows(Pg, 'V N1 E C'), 'walk');
    end;

    [Test]
    procedure Follows_OpenView_Day30_EP1C()
    var
        Pg: TestPage "TP View Row Follows";
    begin
        Initialize(30);
        Pg.OpenView();
        Assert.AreEqual('open:30[F=><30;R30;N1:1;R31;N1:1~406~-1:-1;R11;N-1:-1;R10;] E:30[R30;F=30;R30;] P1:true:29[] C:[R29;]', WalkFollows(Pg, 'E P1 C'), 'walk');
    end;

    [Test]
    procedure Follows_OpenView_Day30_EP20P1C()
    var
        Pg: TestPage "TP View Row Follows";
    begin
        Initialize(30);
        Pg.OpenView();
        Assert.AreEqual('open:30[F=><30;R30;N1:1;R31;N1:1~406~-1:-1;R11;N-1:-1;R10;] E:30[R30;F=30;R30;] P20:true:10[] P1:false:10[R10;N-1:-1;R9;N-1:-1;R8;~100~1;R2;N-1:-1;R1;N-1:0;] C:[R10;]', WalkFollows(Pg, 'E P20 P1 C'), 'walk');
    end;

    [Test]
    procedure Follows_OpenView_Day30_EVP1C()
    var
        Pg: TestPage "TP View Row Follows";
    begin
        Initialize(30);
        Pg.OpenView();
        Assert.AreEqual('open:30[F=><30;R30;N1:1;R31;N1:1~406~-1:-1;R11;N-1:-1;R10;] E:30[R30;F=30;R30;] V:30[F=30;R30;] P1:true:29[] C:[R29;]', WalkFollows(Pg, 'E V P1 C'), 'walk');
    end;

    [Test]
    procedure Follows_OpenView_Day30_P20P1C()
    var
        Pg: TestPage "TP View Row Follows";
    begin
        Initialize(30);
        Pg.OpenView();
        Assert.AreEqual('open:30[F=><30;R30;N1:1;R31;N1:1~406~-1:-1;R11;N-1:-1;R10;] P20:true:10[] P1:false:10[N-1:-1;R9;N-1:-1;R8;N-1:~96~1;R2;N-1:-1;R1;N-1:0;] C:[R10;]', WalkFollows(Pg, 'P20 P1 C'), 'walk');
    end;

    [Test]
    procedure Plain_OpenEdit_Day1_VP1C()
    var
        Pg: TestPage "TP View Row Plain";
    begin
        Initialize(1);
        Pg.OpenEdit();
        Assert.AreEqual('open:1[F=><1;R1;N1:1;R2;N1:1;R3~181~19;N1:1;R20;R1;N-1:0;] V:1[F=1;R1;] P1:false:1[] C:[]', WalkPlain(Pg, 'V P1 C'), 'walk');
    end;

    [Test]
    procedure Plain_OpenEdit_Day1_VN1C()
    var
        Pg: TestPage "TP View Row Plain";
    begin
        Initialize(1);
        Pg.OpenEdit();
        Assert.AreEqual('open:1[F=><1;R1;N1:1;R2;N1:1;R3~181~19;N1:1;R20;R1;N-1:0;] V:1[F=1;R1;] N1:true:2[] C:[R2;]', WalkPlain(Pg, 'V N1 C'), 'walk');
    end;

    [Test]
    procedure Plain_OpenEdit_Day1_VP20P1C()
    var
        Pg: TestPage "TP View Row Plain";
    begin
        Initialize(1);
        Pg.OpenEdit();
        Assert.AreEqual('open:1[F=><1;R1;N1:1;R2;N1:1;R3~181~19;N1:1;R20;R1;N-1:0;] V:1[F=1;R1;] P20:false:1[] P1:false:1[] C:[]', WalkPlain(Pg, 'V P20 P1 C'), 'walk');
    end;

    [Test]
    procedure Plain_OpenEdit_Day1_VC()
    var
        Pg: TestPage "TP View Row Plain";
    begin
        Initialize(1);
        Pg.OpenEdit();
        Assert.AreEqual('open:1[F=><1;R1;N1:1;R2;N1:1;R3~181~19;N1:1;R20;R1;N-1:0;] V:1[F=1;R1;] C:[]', WalkPlain(Pg, 'V C'), 'walk');
    end;

    [Test]
    procedure Plain_OpenEdit_Day1_P1VP1C()
    var
        Pg: TestPage "TP View Row Plain";
    begin
        Initialize(1);
        Pg.OpenEdit();
        Assert.AreEqual('open:1[F=><1;R1;N1:1;R2;N1:1;R3~181~19;N1:1;R20;R1;N-1:0;] P1:false:1[] V:1[F=1;R1;] P1:false:1[] C:[]', WalkPlain(Pg, 'P1 V P1 C'), 'walk');
    end;

    [Test]
    procedure Plain_OpenEdit_Day1_P20VP1C()
    var
        Pg: TestPage "TP View Row Plain";
    begin
        Initialize(1);
        Pg.OpenEdit();
        Assert.AreEqual('open:1[F=><1;R1;N1:1;R2;N1:1;R3~181~19;N1:1;R20;R1;N-1:0;] P20:false:1[] V:1[F=1;R1;] P1:false:1[] C:[]', WalkPlain(Pg, 'P20 V P1 C'), 'walk');
    end;

    [Test]
    procedure Plain_OpenEdit_Day1_P20P1VP1C()
    var
        Pg: TestPage "TP View Row Plain";
    begin
        Initialize(1);
        Pg.OpenEdit();
        Assert.AreEqual('open:1[F=><1;R1;N1:1;R2;N1:1;R3~181~19;N1:1;R20;R1;N-1:0;] P20:false:1[] P1:false:1[] V:1[F=1;R1;] P1:false:1[] C:[]', WalkPlain(Pg, 'P20 P1 V P1 C'), 'walk');
    end;

    [Test]
    procedure Plain_OpenEdit_Day1_N1VP2C()
    var
        Pg: TestPage "TP View Row Plain";
    begin
        Initialize(1);
        Pg.OpenEdit();
        Assert.AreEqual('open:1[F=><1;R1;N1:1;R2;N1:1;R3~181~19;N1:1;R20;R1;N-1:0;] N1:true:2[] V:2[R2;F=2;R2;] P2:false:1[] C:[R1;]', WalkPlain(Pg, 'N1 V P2 C'), 'walk');
    end;

    [Test]
    procedure Plain_OpenEdit_Day1_N20VN1C()
    var
        Pg: TestPage "TP View Row Plain";
    begin
        Initialize(1);
        Pg.OpenEdit();
        Assert.AreEqual('open:1[F=><1;R1;N1:1;R2;N1:1;R3~181~19;N1:1;R20;R1;N-1:0;] N20:true:21[R19;R20;N1:1;R21;N1:1;R2~188~38;N1:1;R39;N1:1;R40;] V:21[R21;F=21;R21;] N1:true:22[] C:[R22;]', WalkPlain(Pg, 'N20 V N1 C'), 'walk');
    end;

    [Test]
    procedure Plain_OpenEdit_Day1_VFC()
    var
        Pg: TestPage "TP View Row Plain";
    begin
        Initialize(1);
        Pg.OpenEdit();
        Assert.AreEqual('open:1[F=><1;R1;N1:1;R2;N1:1;R3~181~19;N1:1;R20;R1;N-1:0;] V:1[F=1;R1;] F:true:1[] C:[]', WalkPlain(Pg, 'V F C'), 'walk');
    end;

    [Test]
    procedure Plain_OpenEdit_Day1_VEVC()
    var
        Pg: TestPage "TP View Row Plain";
    begin
        Initialize(1);
        Pg.OpenEdit();
        Assert.AreEqual('open:1[F=><1;R1;N1:1;R2;N1:1;R3~181~19;N1:1;R20;R1;N-1:0;] V:1[F=1;R1;] E:1[F=1;R1;] V:1[F=1;R1;] C:[]', WalkPlain(Pg, 'V E V C'), 'walk');
    end;

    [Test]
    procedure Plain_OpenEdit_Day1_VEC()
    var
        Pg: TestPage "TP View Row Plain";
    begin
        Initialize(1);
        Pg.OpenEdit();
        Assert.AreEqual('open:1[F=><1;R1;N1:1;R2;N1:1;R3~181~19;N1:1;R20;R1;N-1:0;] V:1[F=1;R1;] E:1[F=1;R1;] C:[]', WalkPlain(Pg, 'V E C'), 'walk');
    end;

    [Test]
    procedure Plain_OpenEdit_Day1_P20VN1C()
    var
        Pg: TestPage "TP View Row Plain";
    begin
        Initialize(1);
        Pg.OpenEdit();
        Assert.AreEqual('open:1[F=><1;R1;N1:1;R2;N1:1;R3~181~19;N1:1;R20;R1;N-1:0;] P20:false:1[] V:1[F=1;R1;] N1:true:2[] C:[R2;]', WalkPlain(Pg, 'P20 V N1 C'), 'walk');
    end;

    [Test]
    procedure Plain_OpenEdit_Day1_VP20N1C()
    var
        Pg: TestPage "TP View Row Plain";
    begin
        Initialize(1);
        Pg.OpenEdit();
        Assert.AreEqual('open:1[F=><1;R1;N1:1;R2;N1:1;R3~181~19;N1:1;R20;R1;N-1:0;] V:1[F=1;R1;] P20:false:1[] N1:true:2[] C:[R2;]', WalkPlain(Pg, 'V P20 N1 C'), 'walk');
    end;

    [Test]
    procedure Plain_OpenEdit_Day1_VN1EC()
    var
        Pg: TestPage "TP View Row Plain";
    begin
        Initialize(1);
        Pg.OpenEdit();
        Assert.AreEqual('open:1[F=><1;R1;N1:1;R2;N1:1;R3~181~19;N1:1;R20;R1;N-1:0;] V:1[F=1;R1;] N1:true:2[] E:2[R2;F=2;R2;] C:[]', WalkPlain(Pg, 'V N1 E C'), 'walk');
    end;

    [Test]
    procedure Plain_OpenView_Day1_EP1C()
    var
        Pg: TestPage "TP View Row Plain";
    begin
        Initialize(1);
        Pg.OpenView();
        Assert.AreEqual('open:1[F=><1;R1;N1:1;R2;N1:1;R3~181~19;N1:1;R20;R1;N-1:0;] E:1[F=1;R1;] P1:false:1[] C:[]', WalkPlain(Pg, 'E P1 C'), 'walk');
    end;

    [Test]
    procedure Plain_OpenView_Day1_EP20P1C()
    var
        Pg: TestPage "TP View Row Plain";
    begin
        Initialize(1);
        Pg.OpenView();
        Assert.AreEqual('open:1[F=><1;R1;N1:1;R2;N1:1;R3~181~19;N1:1;R20;R1;N-1:0;] E:1[F=1;R1;] P20:false:1[] P1:false:1[] C:[]', WalkPlain(Pg, 'E P20 P1 C'), 'walk');
    end;

    [Test]
    procedure Plain_OpenView_Day1_EVP1C()
    var
        Pg: TestPage "TP View Row Plain";
    begin
        Initialize(1);
        Pg.OpenView();
        Assert.AreEqual('open:1[F=><1;R1;N1:1;R2;N1:1;R3~181~19;N1:1;R20;R1;N-1:0;] E:1[F=1;R1;] V:1[F=1;R1;] P1:false:1[] C:[]', WalkPlain(Pg, 'E V P1 C'), 'walk');
    end;

    [Test]
    procedure Plain_OpenView_Day1_P20P1C()
    var
        Pg: TestPage "TP View Row Plain";
    begin
        Initialize(1);
        Pg.OpenView();
        Assert.AreEqual('open:1[F=><1;R1;N1:1;R2;N1:1;R3~181~19;N1:1;R20;R1;N-1:0;] P20:false:1[] P1:false:1[] C:[]', WalkPlain(Pg, 'P20 P1 C'), 'walk');
    end;

    [Test]
    procedure NoFind_OpenEdit_Day1_VP1C()
    var
        Pg: TestPage "TP View Row NoFind";
    begin
        Initialize(1);
        Pg.OpenEdit();
        Assert.AreEqual('open:1[R1;R2;R3;R4;R5;R6;R7;R8;~74~6;R17;R18;R19;R20;R1;] V:1[R1;] P1:false:1[] C:[]', WalkNoFind(Pg, 'V P1 C'), 'walk');
    end;

    [Test]
    procedure NoFind_OpenEdit_Day1_VN1C()
    var
        Pg: TestPage "TP View Row NoFind";
    begin
        Initialize(1);
        Pg.OpenEdit();
        Assert.AreEqual('open:1[R1;R2;R3;R4;R5;R6;R7;R8;~74~6;R17;R18;R19;R20;R1;] V:1[R1;] N1:true:2[] C:[R2;]', WalkNoFind(Pg, 'V N1 C'), 'walk');
    end;

    [Test]
    procedure NoFind_OpenEdit_Day1_VP20P1C()
    var
        Pg: TestPage "TP View Row NoFind";
    begin
        Initialize(1);
        Pg.OpenEdit();
        Assert.AreEqual('open:1[R1;R2;R3;R4;R5;R6;R7;R8;~74~6;R17;R18;R19;R20;R1;] V:1[R1;] P20:false:1[] P1:false:1[] C:[]', WalkNoFind(Pg, 'V P20 P1 C'), 'walk');
    end;

    [Test]
    procedure NoFind_OpenEdit_Day1_VC()
    var
        Pg: TestPage "TP View Row NoFind";
    begin
        Initialize(1);
        Pg.OpenEdit();
        Assert.AreEqual('open:1[R1;R2;R3;R4;R5;R6;R7;R8;~74~6;R17;R18;R19;R20;R1;] V:1[R1;] C:[]', WalkNoFind(Pg, 'V C'), 'walk');
    end;

    [Test]
    procedure NoFind_OpenEdit_Day1_P1VP1C()
    var
        Pg: TestPage "TP View Row NoFind";
    begin
        Initialize(1);
        Pg.OpenEdit();
        Assert.AreEqual('open:1[R1;R2;R3;R4;R5;R6;R7;R8;~74~6;R17;R18;R19;R20;R1;] P1:false:1[] V:1[R1;] P1:false:1[] C:[]', WalkNoFind(Pg, 'P1 V P1 C'), 'walk');
    end;

    [Test]
    procedure NoFind_OpenEdit_Day1_P20VP1C()
    var
        Pg: TestPage "TP View Row NoFind";
    begin
        Initialize(1);
        Pg.OpenEdit();
        Assert.AreEqual('open:1[R1;R2;R3;R4;R5;R6;R7;R8;~74~6;R17;R18;R19;R20;R1;] P20:false:1[] V:1[R1;] P1:false:1[] C:[]', WalkNoFind(Pg, 'P20 V P1 C'), 'walk');
    end;

    [Test]
    procedure NoFind_OpenEdit_Day1_P20P1VP1C()
    var
        Pg: TestPage "TP View Row NoFind";
    begin
        Initialize(1);
        Pg.OpenEdit();
        Assert.AreEqual('open:1[R1;R2;R3;R4;R5;R6;R7;R8;~74~6;R17;R18;R19;R20;R1;] P20:false:1[] P1:false:1[] V:1[R1;] P1:false:1[] C:[]', WalkNoFind(Pg, 'P20 P1 V P1 C'), 'walk');
    end;

    [Test]
    procedure NoFind_OpenEdit_Day1_N1VP2C()
    var
        Pg: TestPage "TP View Row NoFind";
    begin
        Initialize(1);
        Pg.OpenEdit();
        Assert.AreEqual('open:1[R1;R2;R3;R4;R5;R6;R7;R8;~74~6;R17;R18;R19;R20;R1;] N1:true:2[] V:2[R2;R2;] P2:false:1[] C:[R1;]', WalkNoFind(Pg, 'N1 V P2 C'), 'walk');
    end;

    [Test]
    procedure NoFind_OpenEdit_Day1_N20VN1C()
    var
        Pg: TestPage "TP View Row NoFind";
    begin
        Initialize(1);
        Pg.OpenEdit();
        Assert.AreEqual('open:1[R1;R2;R3;R4;R5;R6;R7;R8;~74~6;R17;R18;R19;R20;R1;] N20:true:21[R19;R20;R21;R22;R23;R24;~88~;R36;R37;R38;R39;R40;] V:21[R21;R21;] N1:true:22[] C:[R22;]', WalkNoFind(Pg, 'N20 V N1 C'), 'walk');
    end;

    [Test]
    procedure NoFind_OpenEdit_Day1_VFC()
    var
        Pg: TestPage "TP View Row NoFind";
    begin
        Initialize(1);
        Pg.OpenEdit();
        Assert.AreEqual('open:1[R1;R2;R3;R4;R5;R6;R7;R8;~74~6;R17;R18;R19;R20;R1;] V:1[R1;] F:true:1[] C:[]', WalkNoFind(Pg, 'V F C'), 'walk');
    end;

    [Test]
    procedure NoFind_OpenEdit_Day1_VEVC()
    var
        Pg: TestPage "TP View Row NoFind";
    begin
        Initialize(1);
        Pg.OpenEdit();
        Assert.AreEqual('open:1[R1;R2;R3;R4;R5;R6;R7;R8;~74~6;R17;R18;R19;R20;R1;] V:1[R1;] E:1[R1;] V:1[R1;] C:[]', WalkNoFind(Pg, 'V E V C'), 'walk');
    end;

    [Test]
    procedure NoFind_OpenEdit_Day1_VEC()
    var
        Pg: TestPage "TP View Row NoFind";
    begin
        Initialize(1);
        Pg.OpenEdit();
        Assert.AreEqual('open:1[R1;R2;R3;R4;R5;R6;R7;R8;~74~6;R17;R18;R19;R20;R1;] V:1[R1;] E:1[R1;] C:[]', WalkNoFind(Pg, 'V E C'), 'walk');
    end;

    [Test]
    procedure NoFind_OpenEdit_Day1_P20VN1C()
    var
        Pg: TestPage "TP View Row NoFind";
    begin
        Initialize(1);
        Pg.OpenEdit();
        Assert.AreEqual('open:1[R1;R2;R3;R4;R5;R6;R7;R8;~74~6;R17;R18;R19;R20;R1;] P20:false:1[] V:1[R1;] N1:true:2[] C:[R2;]', WalkNoFind(Pg, 'P20 V N1 C'), 'walk');
    end;

    [Test]
    procedure NoFind_OpenEdit_Day1_VP20N1C()
    var
        Pg: TestPage "TP View Row NoFind";
    begin
        Initialize(1);
        Pg.OpenEdit();
        Assert.AreEqual('open:1[R1;R2;R3;R4;R5;R6;R7;R8;~74~6;R17;R18;R19;R20;R1;] V:1[R1;] P20:false:1[] N1:true:2[] C:[R2;]', WalkNoFind(Pg, 'V P20 N1 C'), 'walk');
    end;

    [Test]
    procedure NoFind_OpenEdit_Day1_VN1EC()
    var
        Pg: TestPage "TP View Row NoFind";
    begin
        Initialize(1);
        Pg.OpenEdit();
        Assert.AreEqual('open:1[R1;R2;R3;R4;R5;R6;R7;R8;~74~6;R17;R18;R19;R20;R1;] V:1[R1;] N1:true:2[] E:2[R2;R2;] C:[]', WalkNoFind(Pg, 'V N1 E C'), 'walk');
    end;

    [Test]
    procedure NoFind_OpenView_Day1_EP1C()
    var
        Pg: TestPage "TP View Row NoFind";
    begin
        Initialize(1);
        Pg.OpenView();
        Assert.AreEqual('open:1[R1;R2;R3;R4;R5;R6;R7;R8;~74~6;R17;R18;R19;R20;R1;] E:1[R1;] P1:false:1[] C:[]', WalkNoFind(Pg, 'E P1 C'), 'walk');
    end;

    [Test]
    procedure NoFind_OpenView_Day1_EP20P1C()
    var
        Pg: TestPage "TP View Row NoFind";
    begin
        Initialize(1);
        Pg.OpenView();
        Assert.AreEqual('open:1[R1;R2;R3;R4;R5;R6;R7;R8;~74~6;R17;R18;R19;R20;R1;] E:1[R1;] P20:false:1[] P1:false:1[] C:[]', WalkNoFind(Pg, 'E P20 P1 C'), 'walk');
    end;

    [Test]
    procedure NoFind_OpenView_Day1_EVP1C()
    var
        Pg: TestPage "TP View Row NoFind";
    begin
        Initialize(1);
        Pg.OpenView();
        Assert.AreEqual('open:1[R1;R2;R3;R4;R5;R6;R7;R8;~74~6;R17;R18;R19;R20;R1;] E:1[R1;] V:1[R1;] P1:false:1[] C:[]', WalkNoFind(Pg, 'E V P1 C'), 'walk');
    end;

    [Test]
    procedure NoFind_OpenView_Day1_P20P1C()
    var
        Pg: TestPage "TP View Row NoFind";
    begin
        Initialize(1);
        Pg.OpenView();
        Assert.AreEqual('open:1[R1;R2;R3;R4;R5;R6;R7;R8;~74~6;R17;R18;R19;R20;R1;] P20:false:1[] P1:false:1[] C:[]', WalkNoFind(Pg, 'P20 P1 C'), 'walk');
    end;

    [Test]
    procedure Remembers_OpenEdit_Day30_N20P40VP1C()
    var
        Pg: TestPage "TP View Row Remembers";
    begin
        Initialize(30);
        Pg.OpenEdit();
        Assert.AreEqual('open:30[F=><30;R30;N1:1;R31;N1:1~406~-1:-1;R11;N-1:-1;R10;] N20:true:50[R48;R49;N1:1;R50;N1:1;R5~112~:1;R59;N1:1;R60;N1:0;] P40:true:10[] V:10[R10;F=10;R10;] P1:false:10[N-1:-1;R9;N-1:-1;R8;N-1:~96~1;R2;N-1:-1;R1;N-1:0;] C:[R10;]', WalkRemembers(Pg, 'N20 P40 V P1 C'), 'walk');
    end;

    [Test]
    procedure Remembers_OpenEdit_Day30_N20P40VFC()
    var
        Pg: TestPage "TP View Row Remembers";
    begin
        Initialize(30);
        Pg.OpenEdit();
        Assert.AreEqual('open:30[F=><30;R30;N1:1;R31;N1:1~406~-1:-1;R11;N-1:-1;R10;] N20:true:50[R48;R49;N1:1;R50;N1:1;R5~112~:1;R59;N1:1;R60;N1:0;] P40:true:10[] V:10[R10;F=10;R10;] F:true:1[N-1:-1;R9;N-1:-1;R8;N-1:~96~1;R2;N-1:-1;R1;N-1:0;] C:[]', WalkRemembers(Pg, 'N20 P40 V F C'), 'walk');
    end;

    [Test]
    procedure Remembers_OpenEdit_Day30_P20VFC()
    var
        Pg: TestPage "TP View Row Remembers";
    begin
        Initialize(30);
        Pg.OpenEdit();
        Assert.AreEqual('open:30[F=><30;R30;N1:1;R31;N1:1~406~-1:-1;R11;N-1:-1;R10;] P20:true:10[] V:10[F=10;R10;] F:true:1[N-1:-1;R9;N-1:-1;R8;N-1:~96~1;R2;N-1:-1;R1;N-1:0;] C:[]', WalkRemembers(Pg, 'P20 V F C'), 'walk');
    end;

    [Test]
    procedure Remembers_OpenEdit_Day30_VEFC()
    var
        Pg: TestPage "TP View Row Remembers";
    begin
        Initialize(30);
        Pg.OpenEdit();
        Assert.AreEqual('open:30[F=><30;R30;N1:1;R31;N1:1~406~-1:-1;R11;N-1:-1;R10;] V:30[R30;F=30;R30;] E:30[F=30;R30;] F:true:1[R10;N-1:-1;R9;N-1:-1;R8;~100~1;R2;N-1:-1;R1;N-1:0;] C:[]', WalkRemembers(Pg, 'V E F C'), 'walk');
    end;

    [Test]
    procedure Remembers_OpenEdit_Day30_VEP20P1C()
    var
        Pg: TestPage "TP View Row Remembers";
    begin
        Initialize(30);
        Pg.OpenEdit();
        Assert.AreEqual('open:30[F=><30;R30;N1:1;R31;N1:1~406~-1:-1;R11;N-1:-1;R10;] V:30[R30;F=30;R30;] E:30[F=30;R30;] P20:true:10[] P1:false:10[R10;N-1:-1;R9;N-1:-1;R8;~100~1;R2;N-1:-1;R1;N-1:0;] C:[R10;]', WalkRemembers(Pg, 'V E P20 P1 C'), 'walk');
    end;

    [Test]
    procedure Remembers_OpenEdit_Day30_VEP20FC()
    var
        Pg: TestPage "TP View Row Remembers";
    begin
        Initialize(30);
        Pg.OpenEdit();
        Assert.AreEqual('open:30[F=><30;R30;N1:1;R31;N1:1~406~-1:-1;R11;N-1:-1;R10;] V:30[R30;F=30;R30;] E:30[F=30;R30;] P20:true:10[] F:true:1[R10;N-1:-1;R9;N-1:-1;R8;~100~1;R2;N-1:-1;R1;N-1:0;] C:[]', WalkRemembers(Pg, 'V E P20 F C'), 'walk');
    end;

    [Test]
    procedure Follows_OpenEdit_Day30_N20P40VP1C()
    var
        Pg: TestPage "TP View Row Follows";
    begin
        Initialize(30);
        Pg.OpenEdit();
        Assert.AreEqual('open:30[F=><30;R30;N1:1;R31;N1:1~406~-1:-1;R11;N-1:-1;R10;] N20:true:50[R48;R49;N1:1;R50;N1:1;R5~112~:1;R59;N1:1;R60;N1:0;] P40:true:10[] V:10[R10;F=10;R10;] P1:false:10[N-1:-1;R9;N-1:-1;R8;N-1:~96~1;R2;N-1:-1;R1;N-1:0;] C:[R10;]', WalkFollows(Pg, 'N20 P40 V P1 C'), 'walk');
    end;

    [Test]
    procedure Follows_OpenEdit_Day30_N20P40VFC()
    var
        Pg: TestPage "TP View Row Follows";
    begin
        Initialize(30);
        Pg.OpenEdit();
        Assert.AreEqual('open:30[F=><30;R30;N1:1;R31;N1:1~406~-1:-1;R11;N-1:-1;R10;] N20:true:50[R48;R49;N1:1;R50;N1:1;R5~112~:1;R59;N1:1;R60;N1:0;] P40:true:10[] V:10[R10;F=10;R10;] F:true:1[N-1:-1;R9;N-1:-1;R8;N-1:~96~1;R2;N-1:-1;R1;N-1:0;] C:[]', WalkFollows(Pg, 'N20 P40 V F C'), 'walk');
    end;

    [Test]
    procedure Follows_OpenEdit_Day30_P20VFC()
    var
        Pg: TestPage "TP View Row Follows";
    begin
        Initialize(30);
        Pg.OpenEdit();
        Assert.AreEqual('open:30[F=><30;R30;N1:1;R31;N1:1~406~-1:-1;R11;N-1:-1;R10;] P20:true:10[] V:10[F=10;R10;] F:true:1[N-1:-1;R9;N-1:-1;R8;N-1:~96~1;R2;N-1:-1;R1;N-1:0;] C:[]', WalkFollows(Pg, 'P20 V F C'), 'walk');
    end;

    [Test]
    procedure Follows_OpenEdit_Day30_VEFC()
    var
        Pg: TestPage "TP View Row Follows";
    begin
        Initialize(30);
        Pg.OpenEdit();
        Assert.AreEqual('open:30[F=><30;R30;N1:1;R31;N1:1~406~-1:-1;R11;N-1:-1;R10;] V:30[R30;F=30;R30;] E:30[F=30;R30;] F:true:1[R10;N-1:-1;R9;N-1:-1;R8;~100~1;R2;N-1:-1;R1;N-1:0;] C:[]', WalkFollows(Pg, 'V E F C'), 'walk');
    end;

    [Test]
    procedure Follows_OpenEdit_Day30_VEP20P1C()
    var
        Pg: TestPage "TP View Row Follows";
    begin
        Initialize(30);
        Pg.OpenEdit();
        Assert.AreEqual('open:30[F=><30;R30;N1:1;R31;N1:1~406~-1:-1;R11;N-1:-1;R10;] V:30[R30;F=30;R30;] E:30[F=30;R30;] P20:true:10[] P1:false:10[R10;N-1:-1;R9;N-1:-1;R8;~100~1;R2;N-1:-1;R1;N-1:0;] C:[R10;]', WalkFollows(Pg, 'V E P20 P1 C'), 'walk');
    end;

    [Test]
    procedure Follows_OpenEdit_Day30_VEP20FC()
    var
        Pg: TestPage "TP View Row Follows";
    begin
        Initialize(30);
        Pg.OpenEdit();
        Assert.AreEqual('open:30[F=><30;R30;N1:1;R31;N1:1~406~-1:-1;R11;N-1:-1;R10;] V:30[R30;F=30;R30;] E:30[F=30;R30;] P20:true:10[] F:true:1[R10;N-1:-1;R9;N-1:-1;R8;~100~1;R2;N-1:-1;R1;N-1:0;] C:[]', WalkFollows(Pg, 'V E P20 F C'), 'walk');
    end;
}
