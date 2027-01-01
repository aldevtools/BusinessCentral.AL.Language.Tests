// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-next-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-last-method
// Scope: in-scope (Cloud). TestPage.
// local object: the rows a list page and a standalone ListPart load when TestPage.Next() and Last() move past the rows read at the open
// Fixtures used: Probe Observer (codeunit 69160); own table 86076, log codeunits 86076 and 86079, log format codeunit 86080, list page 86077, part page 86078, test codeunits 86077 and 86078
// Probe (al-runtime-rs issue 11066): LT_* on a list page, PT_* on a standalone ListPart, both opened with OpenEdit, the pages having only
//   OnAfterGetRecord and OnAfterGetCurrRecord. The number in a name is the row count. OW: walk with Next to the last row, then with
//   Previous to the first. LA: Last(), then both walks. ST_f: ModifyAll and Commit behind the open page, then the walks. ST_last: Last()
//   first, then ModifyAll and Commit, then the walks.
//   Log: r OnAfterGetRecord, c OnAfterGetCurrRecord. In a walk, [a..b]pattern is the log of the steps onto rows a to b, with numbers
//   relative to the row of the step.
// Result: measured on a local BC 28.5; see the Expect lines.
// BC versions: 27, 28, 29 by CI
table 86076 "LT LB Line"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "Head No."; Code[20]) { }
        field(2; "No."; Integer) { }
        field(3; Val; Code[10]) { }
    }
    keys { key(PK; "Head No.", "No.") { Clustered = true; } }
}

page 86077 "LT LB List"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT LB Line";
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { }
                field(Val; Rec.Val) { }
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT LB Trace";
    begin
        Log.Add('r', Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT LB Trace";
    begin
        Log.Add('c', Rec."No.");
    end;
}

page 86078 "LT LB Part"
{
    PageType = ListPart;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT LB Line";
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { }
                field(Val; Rec.Val) { }
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT LB Part Trace";
    begin
        Log.Add('r', Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT LB Part Trace";
    begin
        Log.Add('c', Rec."No.");
    end;
}

codeunit 86076 "LT LB Trace"
{
    SingleInstance = true;

    var
        Kinds: List of [Text];
        Nums: List of [Integer];

    procedure Reset()
    begin
        Clear(Kinds);
        Clear(Nums);
    end;

    procedure Add(Kind: Text; Num: Integer)
    begin
        Kinds.Add(Kind);
        Nums.Add(Num);
    end;

    procedure Drain(var ToKinds: List of [Text]; var ToNums: List of [Integer])
    var
        I: Integer;
    begin
        for I := 1 to Kinds.Count() do begin
            ToKinds.Add(Kinds.Get(I));
            ToNums.Add(Nums.Get(I));
        end;
        Reset();
    end;
}

codeunit 86079 "LT LB Part Trace"
{
    SingleInstance = true;

    var
        Kinds: List of [Text];
        Nums: List of [Integer];

    procedure Reset()
    begin
        Clear(Kinds);
        Clear(Nums);
    end;

    procedure Add(Kind: Text; Num: Integer)
    begin
        Kinds.Add(Kind);
        Nums.Add(Num);
    end;

    procedure Drain(var ToKinds: List of [Text]; var ToNums: List of [Integer])
    var
        I: Integer;
    begin
        for I := 1 to Kinds.Count() do begin
            ToKinds.Add(Kinds.Get(I));
            ToNums.Add(Nums.Get(I));
        end;
        Reset();
    end;
}

codeunit 86080 "LT LB Format"
{
    var
        LastPat: array[2] of Text;
        PatFrom: array[2] of Integer;
        PatTo: array[2] of Integer;
        Acc: array[2] of Text;

    local procedure Follows(Kinds: List of [Text]; Nums: List of [Integer]; J: Integer; Kind: Text; Dir: Integer): Boolean
    begin
        if J >= Kinds.Count() then
            exit(false);
        if Kinds.Get(J + 1) <> Kind then
            exit(false);
        exit(Nums.Get(J + 1) - Nums.Get(J) = Dir);
    end;

    local procedure Show(Num: Integer; Base: Integer): Text
    begin
        if Base = 0 then
            exit(Format(Num));
        if Num >= Base then
            exit('+' + Format(Num - Base));
        exit('-' + Format(Base - Num));
    end;

    procedure Render(Kinds: List of [Text]; Nums: List of [Integer]; Base: Integer) Result: Text
    var
        I: Integer;
        J: Integer;
        Dir: Integer;
    begin
        I := 1;
        while I <= Kinds.Count() do begin
            J := I;
            Dir := 0;
            if Follows(Kinds, Nums, I, Kinds.Get(I), 1) then
                Dir := 1
            else
                if Follows(Kinds, Nums, I, Kinds.Get(I), -1) then
                    Dir := -1;
            if Dir <> 0 then
                while Follows(Kinds, Nums, J, Kinds.Get(I), Dir) do
                    J += 1;
            if Result <> '' then
                Result += ';';
            Result += Kinds.Get(I) + Show(Nums.Get(I), Base);
            if J > I then
                Result += '..' + Show(Nums.Get(J), Base);
            I := J + 1;
        end;
    end;

    procedure RleReset()
    begin
        Clear(LastPat);
        Clear(PatFrom);
        Clear(PatTo);
        Clear(Acc);
    end;

    procedure Rle(Ch: Integer; Pos: Integer; Pat: Text)
    begin
        if (PatFrom[Ch] <> 0) and (Pat = LastPat[Ch]) then begin
            PatTo[Ch] := Pos;
            exit;
        end;
        Flush(Ch);
        LastPat[Ch] := Pat;
        PatFrom[Ch] := Pos;
        PatTo[Ch] := Pos;
    end;

    local procedure Flush(Ch: Integer)
    begin
        if PatFrom[Ch] = 0 then
            exit;
        if PatFrom[Ch] = PatTo[Ch] then
            Acc[Ch] += '[' + Format(PatFrom[Ch]) + ']' + LastPat[Ch] + ' '
        else
            Acc[Ch] += '[' + Format(PatFrom[Ch]) + '..' + Format(PatTo[Ch]) + ']' + LastPat[Ch] + ' ';
        PatFrom[Ch] := 0;
    end;

    procedure RleTake(Ch: Integer) Result: Text
    begin
        Flush(Ch);
        Result := Acc[Ch];
        Acc[Ch] := '';
    end;
}

codeunit 86077 "W LT"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Got: Text;
        Fmt: Codeunit "LT LB Format";
        Log: Codeunit "LT LB Trace";

    local procedure Take(Base: Integer): Text
    var
        Kinds: List of [Text];
        Nums: List of [Integer];
    begin
        Log.Drain(Kinds, Nums);
        exit(Fmt.Render(Kinds, Nums, Base));
    end;

    local procedure Note(Name: Text; Value: Text)
    begin
        Got += Name + '=' + Value + '~';
    end;

    local procedure Verify(Expected: Text)
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Got);
        Observer.Expect('cell', Expected);
        Observer.Verify();
    end;

    local procedure Initialize(N: Integer)
    var
        Line: Record "LT LB Line";
        I: Integer;
    begin
        Line.DeleteAll();
        for I := 1 to N do begin
            Line."Head No." := 'H2';
            Line."No." := I;
            Line.Val := 'OLD';
            Line.Insert();
        end;
        Commit();
        Log.Reset();
        Got := '';
    end;

    local procedure DbModAll()
    var
        Line: Record "LT LB Line";
    begin
        Line.ModifyAll(Val, 'NEW');
        Commit();
    end;

    local procedure Open(var Pg: TestPage "LT LB List"; N: Integer)
    begin
        Initialize(N);
        Pg.OpenEdit();
        Note('open', Take(0));
        Rd(Pg, 'rd');
    end;

    local procedure Rd(var Pg: TestPage "LT LB List"; Name: Text)
    begin
        Note(Name, Pg.Val.Value() + '@' + Pg."No.".Value() + ' | ' + Take(0));
    end;

    local procedure Walk(var Pg: TestPage "LT LB List"; Name: Text; Forward: Boolean)
    var
        Line: Record "LT LB Line";
        Pos: Integer;
        Steps: Integer;
        Moved: Boolean;
    begin
        Line.FindLast();
        Fmt.RleReset();
        Evaluate(Pos, Pg."No.".Value());
        Moved := true;
        while Moved and not (Forward and (Pos = Line."No.")) do begin
            if Forward then
                Moved := Pg.Next()
            else
                Moved := Pg.Previous();
            if Moved then begin
                Evaluate(Pos, Pg."No.".Value());
                Fmt.Rle(1, Pos, Take(Pos));
                Fmt.Rle(2, Pos, Pg.Val.Value());
                Steps += 1;
            end;
        end;
        Note(Name + ' log', Fmt.RleTake(1));
        Note(Name + ' val', Fmt.RleTake(2));
        Note(Name + ' end', Format(Steps) + ' | ' + Take(0));
    end;

    local procedure OW(N: Integer; Expected: Text)
    var
        Pg: TestPage "LT LB List";
    begin
        Open(Pg, N);
        Walk(Pg, 'w', true);
        Walk(Pg, 'b', false);
        Verify(Expected);
    end;

    local procedure LA(N: Integer; Expected: Text)
    var
        Pg: TestPage "LT LB List";
    begin
        Open(Pg, N);
        Pg.Last();
        Rd(Pg, 'stand');
        Walk(Pg, 'b', false);
        Walk(Pg, 'w', true);
        Verify(Expected);
    end;

    local procedure ST(N: Integer; AtLast: Boolean; Expected: Text)
    var
        Pg: TestPage "LT LB List";
    begin
        Open(Pg, N);
        if AtLast then
            Pg.Last();
        Rd(Pg, 'stand');
        DbModAll();
        Walk(Pg, 'b', false);
        Walk(Pg, 'w', true);
        Walk(Pg, 'b2', false);
        Verify(Expected);
    end;

    [Test]
    procedure LT_OW_20()
    begin
        OW(20, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~w log=[2..20]r+0;r+0;c+0 ~w val=[2..20]OLD ~w end=19 | ~b log=[19..1]r+0;r+0;c+0 ~b val=[19..1]OLD ~b end=19 | ~');
    end;

    [Test]
    procedure LT_LA_20()
    begin
        LA(20, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~stand=OLD@20 | c0;r20;r20;c20~b log=[19..1]r+0;r+0;c+0 ~b val=[19..1]OLD ~b end=19 | ~w log=[2..20]r+0;r+0;c+0 ~w val=[2..20]OLD ~w end=19 | ~');
    end;

    [Test]
    procedure LT_ST_f_20()
    begin
        ST(20, false, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~stand=OLD@1 | ~b log=~b val=~b end=0 | ~w log=[2..20]r+0;r+0;c+0 ~w val=[2..20]NEW ~w end=19 | ~b2 log=[19..1]r+0;r+0;c+0 ~b2 val=[19..1]NEW ~b2 end=19 | ~');
    end;

    [Test]
    procedure LT_ST_last_20()
    begin
        ST(20, true, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~stand=OLD@20 | c0;r20;r20;c20~b log=[19..1]r+0;r+0;c+0 ~b val=[19..1]NEW ~b end=19 | ~w log=[2..20]r+0;r+0;c+0 ~w val=[2..20]NEW ~w end=19 | ~b2 log=[19..1]r+0;r+0;c+0 ~b2 val=[19..1]NEW ~b2 end=19 | ~');
    end;

    [Test]
    procedure LT_OW_21()
    begin
        OW(21, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~w log=[2..19]r+0;r+0;c+0 [20]r+0..+1;r+0;r+0;c+0 [21]r+0;r+0;c+0 ~w val=[2..21]OLD ~w end=20 | ~b log=[20..1]r+0;r+0;c+0 ~b val=[20..1]OLD ~b end=20 | ~');
    end;

    [Test]
    procedure LT_LA_21()
    begin
        LA(21, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~stand=OLD@21 | r20..21;c0;r21;r21;c21~b log=[20..1]r+0;r+0;c+0 ~b val=[20..1]OLD ~b end=20 | ~w log=[2..21]r+0;r+0;c+0 ~w val=[2..21]OLD ~w end=20 | ~');
    end;

    [Test]
    procedure LT_ST_f_21()
    begin
        ST(21, false, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~stand=OLD@1 | ~b log=~b val=~b end=0 | ~w log=[2..19]r+0;r+0;c+0 [20]r+0..+1;r+0;r+0;c+0 [21]r+0;r+0;c+0 ~w val=[2..21]NEW ~w end=20 | ~b2 log=[20..1]r+0;r+0;c+0 ~b2 val=[20..1]NEW ~b2 end=20 | ~');
    end;

    [Test]
    procedure LT_ST_last_21()
    begin
        ST(21, true, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~stand=OLD@21 | r20..21;c0;r21;r21;c21~b log=[20..1]r+0;r+0;c+0 ~b val=[20..1]NEW ~b end=20 | ~w log=[2..21]r+0;r+0;c+0 ~w val=[2..21]NEW ~w end=20 | ~b2 log=[20..1]r+0;r+0;c+0 ~b2 val=[20..1]NEW ~b2 end=20 | ~');
    end;

    [Test]
    procedure LT_OW_39()
    begin
        OW(39, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~w log=[2..19]r+0;r+0;c+0 [20]r+0..+19;r+0;r+0;c+0 [21..39]r+0;r+0;c+0 ~w val=[2..39]OLD ~w end=38 | ~b log=[38..1]r+0;r+0;c+0 ~b val=[38..1]OLD ~b end=38 | ~');
    end;

    [Test]
    procedure LT_LA_39()
    begin
        LA(39, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~stand=OLD@39 | r20..39;c0;r39;r39;c39~b log=[38..1]r+0;r+0;c+0 ~b val=[38..1]OLD ~b end=38 | ~w log=[2..39]r+0;r+0;c+0 ~w val=[2..39]OLD ~w end=38 | ~');
    end;

    [Test]
    procedure LT_ST_f_39()
    begin
        ST(39, false, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~stand=OLD@1 | ~b log=~b val=~b end=0 | ~w log=[2..19]r+0;r+0;c+0 [20]r+0..+19;r+0;r+0;c+0 [21..39]r+0;r+0;c+0 ~w val=[2..39]NEW ~w end=38 | ~b2 log=[38..1]r+0;r+0;c+0 ~b2 val=[38..1]NEW ~b2 end=38 | ~');
    end;

    [Test]
    procedure LT_ST_last_39()
    begin
        ST(39, true, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~stand=OLD@39 | r20..39;c0;r39;r39;c39~b log=[38..1]r+0;r+0;c+0 ~b val=[38..1]NEW ~b end=38 | ~w log=[2..39]r+0;r+0;c+0 ~w val=[2..39]NEW ~w end=38 | ~b2 log=[38..1]r+0;r+0;c+0 ~b2 val=[38..1]NEW ~b2 end=38 | ~');
    end;

    [Test]
    procedure LT_OW_40()
    begin
        OW(40, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~w log=[2..19]r+0;r+0;c+0 [20]r+0..+20;r+0;r+0;c+0 [21..39]r+0;r+0;c+0 [40]r+0;r+0;r+0;c+0 ~w val=[2..40]OLD ~w end=39 | ~b log=[39..1]r+0;r+0;c+0 ~b val=[39..1]OLD ~b end=39 | ~');
    end;

    [Test]
    procedure LT_LA_40()
    begin
        LA(40, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~stand=OLD@40 | r20..40;c0;r40;r40;c40~b log=[39..1]r+0;r+0;c+0 ~b val=[39..1]OLD ~b end=39 | ~w log=[2..40]r+0;r+0;c+0 ~w val=[2..40]OLD ~w end=39 | ~');
    end;

    [Test]
    procedure LT_ST_f_40()
    begin
        ST(40, false, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~stand=OLD@1 | ~b log=~b val=~b end=0 | ~w log=[2..19]r+0;r+0;c+0 [20]r+0..+20;r+0;r+0;c+0 [21..39]r+0;r+0;c+0 [40]r+0;r+0;r+0;c+0 ~w val=[2..40]NEW ~w end=39 | ~b2 log=[39..1]r+0;r+0;c+0 ~b2 val=[39..1]NEW ~b2 end=39 | ~');
    end;

    [Test]
    procedure LT_ST_last_40()
    begin
        ST(40, true, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~stand=OLD@40 | r20..40;c0;r40;r40;c40~b log=[39..1]r+0;r+0;c+0 ~b val=[39..1]NEW ~b end=39 | ~w log=[2..40]r+0;r+0;c+0 ~w val=[2..40]NEW ~w end=39 | ~b2 log=[39..1]r+0;r+0;c+0 ~b2 val=[39..1]NEW ~b2 end=39 | ~');
    end;

    [Test]
    procedure LT_OW_41()
    begin
        OW(41, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~w log=[2..19]r+0;r+0;c+0 [20]r+0..+20;r+0;r+0;c+0 [21..39]r+0;r+0;c+0 [40]r+0..+1;r+0;r+0;c+0 [41]r+0;r+0;c+0 ~w val=[2..41]OLD ~w end=40 | ~b log=[40..1]r+0;r+0;c+0 ~b val=[40..1]OLD ~b end=40 | ~');
    end;

    [Test]
    procedure LT_LA_41()
    begin
        LA(41, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~stand=OLD@41 | r20..41;c0;r41;r41;c41~b log=[40..1]r+0;r+0;c+0 ~b val=[40..1]OLD ~b end=40 | ~w log=[2..41]r+0;r+0;c+0 ~w val=[2..41]OLD ~w end=40 | ~');
    end;

    [Test]
    procedure LT_ST_f_41()
    begin
        ST(41, false, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~stand=OLD@1 | ~b log=~b val=~b end=0 | ~w log=[2..19]r+0;r+0;c+0 [20]r+0..+20;r+0;r+0;c+0 [21..39]r+0;r+0;c+0 [40]r+0..+1;r+0;r+0;c+0 [41]r+0;r+0;c+0 ~w val=[2..41]NEW ~w end=40 | ~b2 log=[40..1]r+0;r+0;c+0 ~b2 val=[40..1]NEW ~b2 end=40 | ~');
    end;

    [Test]
    procedure LT_ST_last_41()
    begin
        ST(41, true, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~stand=OLD@41 | r20..41;c0;r41;r41;c41~b log=[40..1]r+0;r+0;c+0 ~b val=[40..1]NEW ~b end=40 | ~w log=[2..41]r+0;r+0;c+0 ~w val=[2..41]NEW ~w end=40 | ~b2 log=[40..1]r+0;r+0;c+0 ~b2 val=[40..1]NEW ~b2 end=40 | ~');
    end;

    [Test]
    procedure LT_OW_60()
    begin
        OW(60, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~w log=[2..19]r+0;r+0;c+0 [20]r+0..+20;r+0;r+0;c+0 [21..39]r+0;r+0;c+0 [40]r+0..+20;r+0;r+0;c+0 [41..59]r+0;r+0;c+0 [60]r+0;r+0;r+0;c+0 ~w val=[2..60]OLD ~w end=59 | ~b log=[59..1]r+0;r+0;c+0 ~b val=[59..1]OLD ~b end=59 | ~');
    end;

    [Test]
    procedure LT_LA_60()
    begin
        LA(60, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~stand=OLD@60 | r20..60;c0;r60;r60;c60~b log=[59..1]r+0;r+0;c+0 ~b val=[59..1]OLD ~b end=59 | ~w log=[2..60]r+0;r+0;c+0 ~w val=[2..60]OLD ~w end=59 | ~');
    end;

    [Test]
    procedure LT_ST_f_60()
    begin
        ST(60, false, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~stand=OLD@1 | ~b log=~b val=~b end=0 | ~w log=[2..19]r+0;r+0;c+0 [20]r+0..+20;r+0;r+0;c+0 [21..39]r+0;r+0;c+0 [40]r+0..+20;r+0;r+0;c+0 [41..59]r+0;r+0;c+0 [60]r+0;r+0;r+0;c+0 ~w val=[2..60]NEW ~w end=59 | ~b2 log=[59..1]r+0;r+0;c+0 ~b2 val=[59..1]NEW ~b2 end=59 | ~');
    end;

    [Test]
    procedure LT_ST_last_60()
    begin
        ST(60, true, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~stand=OLD@60 | r20..60;c0;r60;r60;c60~b log=[59..1]r+0;r+0;c+0 ~b val=[59..1]NEW ~b end=59 | ~w log=[2..60]r+0;r+0;c+0 ~w val=[2..60]NEW ~w end=59 | ~b2 log=[59..1]r+0;r+0;c+0 ~b2 val=[59..1]NEW ~b2 end=59 | ~');
    end;

    [Test]
    procedure LT_OW_100()
    begin
        OW(100, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~w log=[2..19]r+0;r+0;c+0 [20]r+0..+20;r+0;r+0;c+0 [21..39]r+0;r+0;c+0 [40]r+0..+20;r+0;r+0;c+0 [41..59]r+0;r+0;c+0 [60]r+0..+20;r+0;r+0;c+0 [61..79]r+0;r+0;c+0 [80]r+0..+20;r+0;r+0;c+0 [81..99]r+0;r+0;c+0 [100]r+0;r+0;r+0;c+0 ~w val=[2..100]OLD ~w end=99 | ~b log=[99..1]r+0;r+0;c+0 ~b val=[99..1]OLD ~b end=99 | ~');
    end;

    [Test]
    procedure LT_LA_100()
    begin
        LA(100, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~stand=OLD@100 | r20..100;c0;r100;r100;c100~b log=[99..1]r+0;r+0;c+0 ~b val=[99..1]OLD ~b end=99 | ~w log=[2..100]r+0;r+0;c+0 ~w val=[2..100]OLD ~w end=99 | ~');
    end;

    [Test]
    procedure LT_ST_f_100()
    begin
        ST(100, false, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~stand=OLD@1 | ~b log=~b val=~b end=0 | ~w log=[2..19]r+0;r+0;c+0 [20]r+0..+20;r+0;r+0;c+0 [21..39]r+0;r+0;c+0 [40]r+0..+20;r+0;r+0;c+0 [41..59]r+0;r+0;c+0 [60]r+0..+20;r+0;r+0;c+0 [61..79]r+0;r+0;c+0 [80]r+0..+20;r+0;r+0;c+0 [81..99]r+0;r+0;c+0 [100]r+0;r+0;r+0;c+0 ~w val=[2..100]NEW ~w end=99 | ~b2 log=[99..1]r+0;r+0;c+0 ~b2 val=[99..1]NEW ~b2 end=99 | ~');
    end;

    [Test]
    procedure LT_ST_last_100()
    begin
        ST(100, true, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~stand=OLD@100 | r20..100;c0;r100;r100;c100~b log=[99..1]r+0;r+0;c+0 ~b val=[99..1]NEW ~b end=99 | ~w log=[2..100]r+0;r+0;c+0 ~w val=[2..100]NEW ~w end=99 | ~b2 log=[99..1]r+0;r+0;c+0 ~b2 val=[99..1]NEW ~b2 end=99 | ~');
    end;

    [Test]
    procedure LT_OW_200()
    begin
        OW(200, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~w log=[2..19]r+0;r+0;c+0 [20]r+0..+20;r+0;r+0;c+0 [21..39]r+0;r+0;c+0 [40]r+0..+20;r+0;r+0;c+0 [41..59]r+0;r+0;c+0 [60]r+0..+20;r+0;r+0;c+0 [61..79]r+0;r+0;c+0 [80]r+0..+20;r+0;r+0;c+0 [81..99]r+0;r+0;c+0 [100]r+0..+20;r+0;r+0;c+0 [101..119]r+0;r+0;c+0 [120]r+0..+20;r+0;r+0;c+0 [121..139]r+0;r+0;c+0 [140]r+0..+20;r+0;r+0;c+0 [141..159]r+0;r+0;c+0 [160]r+0..+20;r+0;r+0;c+0 [161..179]r+0;r+0;c+0 [180]r+0..+20;r+0;r+0;c+0 [181..199]r+0;r+0;c+0 [200]r+0;r+0;r+0;c+0 ~w val=[2..200]OLD ~w end=199 | ~b log=[199..1]r+0;r+0;c+0 ~b val=[199..1]OLD ~b end=199 | ~');
    end;

    [Test]
    procedure LT_LA_200()
    begin
        LA(200, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~stand=OLD@200 | r20..200;c0;r200;r200;c200~b log=[199..1]r+0;r+0;c+0 ~b val=[199..1]OLD ~b end=199 | ~w log=[2..200]r+0;r+0;c+0 ~w val=[2..200]OLD ~w end=199 | ~');
    end;

    [Test]
    procedure LT_ST_f_200()
    begin
        ST(200, false, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~stand=OLD@1 | ~b log=~b val=~b end=0 | ~w log=[2..19]r+0;r+0;c+0 [20]r+0..+20;r+0;r+0;c+0 [21..39]r+0;r+0;c+0 [40]r+0..+20;r+0;r+0;c+0 [41..59]r+0;r+0;c+0 [60]r+0..+20;r+0;r+0;c+0 [61..79]r+0;r+0;c+0 [80]r+0..+20;r+0;r+0;c+0 [81..99]r+0;r+0;c+0 [100]r+0..+20;r+0;r+0;c+0 [101..119]r+0;r+0;c+0 [120]r+0..+20;r+0;r+0;c+0 [121..139]r+0;r+0;c+0 [140]r+0..+20;r+0;r+0;c+0 [141..159]r+0;r+0;c+0 [160]r+0..+20;r+0;r+0;c+0 [161..179]r+0;r+0;c+0 [180]r+0..+20;r+0;r+0;c+0 [181..199]r+0;r+0;c+0 [200]r+0;r+0;r+0;c+0 ~w val=[2..200]NEW ~w end=199 | ~b2 log=[199..1]r+0;r+0;c+0 ~b2 val=[199..1]NEW ~b2 end=199 | ~');
    end;

    [Test]
    procedure LT_ST_last_200()
    begin
        ST(200, true, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~stand=OLD@200 | r20..200;c0;r200;r200;c200~b log=[199..1]r+0;r+0;c+0 ~b val=[199..1]NEW ~b end=199 | ~w log=[2..200]r+0;r+0;c+0 ~w val=[2..200]NEW ~w end=199 | ~b2 log=[199..1]r+0;r+0;c+0 ~b2 val=[199..1]NEW ~b2 end=199 | ~');
    end;
}

codeunit 86078 "W PT"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Got: Text;
        Fmt: Codeunit "LT LB Format";
        Log: Codeunit "LT LB Part Trace";

    local procedure Take(Base: Integer): Text
    var
        Kinds: List of [Text];
        Nums: List of [Integer];
    begin
        Log.Drain(Kinds, Nums);
        exit(Fmt.Render(Kinds, Nums, Base));
    end;

    local procedure Note(Name: Text; Value: Text)
    begin
        Got += Name + '=' + Value + '~';
    end;

    local procedure Verify(Expected: Text)
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Got);
        Observer.Expect('cell', Expected);
        Observer.Verify();
    end;

    local procedure Initialize(N: Integer)
    var
        Line: Record "LT LB Line";
        I: Integer;
    begin
        Line.DeleteAll();
        for I := 1 to N do begin
            Line."Head No." := 'H2';
            Line."No." := I;
            Line.Val := 'OLD';
            Line.Insert();
        end;
        Commit();
        Log.Reset();
        Got := '';
    end;

    local procedure DbModAll()
    var
        Line: Record "LT LB Line";
    begin
        Line.ModifyAll(Val, 'NEW');
        Commit();
    end;

    local procedure Open(var Pg: TestPage "LT LB Part"; N: Integer)
    begin
        Initialize(N);
        Pg.OpenEdit();
        Note('open', Take(0));
        Rd(Pg, 'rd');
    end;

    local procedure Rd(var Pg: TestPage "LT LB Part"; Name: Text)
    begin
        Note(Name, Pg.Val.Value() + '@' + Pg."No.".Value() + ' | ' + Take(0));
    end;

    local procedure Walk(var Pg: TestPage "LT LB Part"; Name: Text; Forward: Boolean)
    var
        Line: Record "LT LB Line";
        Pos: Integer;
        Steps: Integer;
        Moved: Boolean;
    begin
        Line.FindLast();
        Fmt.RleReset();
        Evaluate(Pos, Pg."No.".Value());
        Moved := true;
        while Moved and not (Forward and (Pos = Line."No.")) do begin
            if Forward then
                Moved := Pg.Next()
            else
                Moved := Pg.Previous();
            if Moved then begin
                Evaluate(Pos, Pg."No.".Value());
                Fmt.Rle(1, Pos, Take(Pos));
                Fmt.Rle(2, Pos, Pg.Val.Value());
                Steps += 1;
            end;
        end;
        Note(Name + ' log', Fmt.RleTake(1));
        Note(Name + ' val', Fmt.RleTake(2));
        Note(Name + ' end', Format(Steps) + ' | ' + Take(0));
    end;

    local procedure OW(N: Integer; Expected: Text)
    var
        Pg: TestPage "LT LB Part";
    begin
        Open(Pg, N);
        Walk(Pg, 'w', true);
        Walk(Pg, 'b', false);
        Verify(Expected);
    end;

    local procedure LA(N: Integer; Expected: Text)
    var
        Pg: TestPage "LT LB Part";
    begin
        Open(Pg, N);
        Pg.Last();
        Rd(Pg, 'stand');
        Walk(Pg, 'b', false);
        Walk(Pg, 'w', true);
        Verify(Expected);
    end;

    local procedure ST(N: Integer; AtLast: Boolean; Expected: Text)
    var
        Pg: TestPage "LT LB Part";
    begin
        Open(Pg, N);
        if AtLast then
            Pg.Last();
        Rd(Pg, 'stand');
        DbModAll();
        Walk(Pg, 'b', false);
        Walk(Pg, 'w', true);
        Walk(Pg, 'b2', false);
        Verify(Expected);
    end;

    [Test]
    procedure PT_OW_20()
    begin
        OW(20, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~w log=[2..20]r+0;r+0;c+0 ~w val=[2..20]OLD ~w end=19 | ~b log=[19..1]r+0;r+0;c+0 ~b val=[19..1]OLD ~b end=19 | ~');
    end;

    [Test]
    procedure PT_LA_20()
    begin
        LA(20, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~stand=OLD@20 | c0;r20;r20;c20~b log=[19..1]r+0;r+0;c+0 ~b val=[19..1]OLD ~b end=19 | ~w log=[2..20]r+0;r+0;c+0 ~w val=[2..20]OLD ~w end=19 | ~');
    end;

    [Test]
    procedure PT_ST_f_20()
    begin
        ST(20, false, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~stand=OLD@1 | ~b log=~b val=~b end=0 | ~w log=[2..20]r+0;r+0;c+0 ~w val=[2..20]NEW ~w end=19 | ~b2 log=[19..1]r+0;r+0;c+0 ~b2 val=[19..1]NEW ~b2 end=19 | ~');
    end;

    [Test]
    procedure PT_ST_last_20()
    begin
        ST(20, true, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~stand=OLD@20 | c0;r20;r20;c20~b log=[19..1]r+0;r+0;c+0 ~b val=[19..1]NEW ~b end=19 | ~w log=[2..20]r+0;r+0;c+0 ~w val=[2..20]NEW ~w end=19 | ~b2 log=[19..1]r+0;r+0;c+0 ~b2 val=[19..1]NEW ~b2 end=19 | ~');
    end;

    [Test]
    procedure PT_OW_21()
    begin
        OW(21, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~w log=[2..19]r+0;r+0;c+0 [20]r+0..+1;r+0;r+0;c+0 [21]r+0;r+0;c+0 ~w val=[2..21]OLD ~w end=20 | ~b log=[20..1]r+0;r+0;c+0 ~b val=[20..1]OLD ~b end=20 | ~');
    end;

    [Test]
    procedure PT_LA_21()
    begin
        LA(21, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~stand=OLD@21 | r20..21;c0;r21;r21;c21~b log=[20..1]r+0;r+0;c+0 ~b val=[20..1]OLD ~b end=20 | ~w log=[2..21]r+0;r+0;c+0 ~w val=[2..21]OLD ~w end=20 | ~');
    end;

    [Test]
    procedure PT_ST_f_21()
    begin
        ST(21, false, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~stand=OLD@1 | ~b log=~b val=~b end=0 | ~w log=[2..19]r+0;r+0;c+0 [20]r+0..+1;r+0;r+0;c+0 [21]r+0;r+0;c+0 ~w val=[2..21]NEW ~w end=20 | ~b2 log=[20..1]r+0;r+0;c+0 ~b2 val=[20..1]NEW ~b2 end=20 | ~');
    end;

    [Test]
    procedure PT_ST_last_21()
    begin
        ST(21, true, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~stand=OLD@21 | r20..21;c0;r21;r21;c21~b log=[20..1]r+0;r+0;c+0 ~b val=[20..1]NEW ~b end=20 | ~w log=[2..21]r+0;r+0;c+0 ~w val=[2..21]NEW ~w end=20 | ~b2 log=[20..1]r+0;r+0;c+0 ~b2 val=[20..1]NEW ~b2 end=20 | ~');
    end;

    [Test]
    procedure PT_OW_39()
    begin
        OW(39, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~w log=[2..19]r+0;r+0;c+0 [20]r+0..+19;r+0;r+0;c+0 [21..39]r+0;r+0;c+0 ~w val=[2..39]OLD ~w end=38 | ~b log=[38..1]r+0;r+0;c+0 ~b val=[38..1]OLD ~b end=38 | ~');
    end;

    [Test]
    procedure PT_LA_39()
    begin
        LA(39, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~stand=OLD@39 | r20..39;c0;r39;r39;c39~b log=[38..1]r+0;r+0;c+0 ~b val=[38..1]OLD ~b end=38 | ~w log=[2..39]r+0;r+0;c+0 ~w val=[2..39]OLD ~w end=38 | ~');
    end;

    [Test]
    procedure PT_ST_f_39()
    begin
        ST(39, false, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~stand=OLD@1 | ~b log=~b val=~b end=0 | ~w log=[2..19]r+0;r+0;c+0 [20]r+0..+19;r+0;r+0;c+0 [21..39]r+0;r+0;c+0 ~w val=[2..39]NEW ~w end=38 | ~b2 log=[38..1]r+0;r+0;c+0 ~b2 val=[38..1]NEW ~b2 end=38 | ~');
    end;

    [Test]
    procedure PT_ST_last_39()
    begin
        ST(39, true, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~stand=OLD@39 | r20..39;c0;r39;r39;c39~b log=[38..1]r+0;r+0;c+0 ~b val=[38..1]NEW ~b end=38 | ~w log=[2..39]r+0;r+0;c+0 ~w val=[2..39]NEW ~w end=38 | ~b2 log=[38..1]r+0;r+0;c+0 ~b2 val=[38..1]NEW ~b2 end=38 | ~');
    end;

    [Test]
    procedure PT_OW_40()
    begin
        OW(40, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~w log=[2..19]r+0;r+0;c+0 [20]r+0..+20;r+0;r+0;c+0 [21..39]r+0;r+0;c+0 [40]r+0;r+0;r+0;c+0 ~w val=[2..40]OLD ~w end=39 | ~b log=[39..1]r+0;r+0;c+0 ~b val=[39..1]OLD ~b end=39 | ~');
    end;

    [Test]
    procedure PT_LA_40()
    begin
        LA(40, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~stand=OLD@40 | r20..40;c0;r40;r40;c40~b log=[39..1]r+0;r+0;c+0 ~b val=[39..1]OLD ~b end=39 | ~w log=[2..40]r+0;r+0;c+0 ~w val=[2..40]OLD ~w end=39 | ~');
    end;

    [Test]
    procedure PT_ST_f_40()
    begin
        ST(40, false, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~stand=OLD@1 | ~b log=~b val=~b end=0 | ~w log=[2..19]r+0;r+0;c+0 [20]r+0..+20;r+0;r+0;c+0 [21..39]r+0;r+0;c+0 [40]r+0;r+0;r+0;c+0 ~w val=[2..40]NEW ~w end=39 | ~b2 log=[39..1]r+0;r+0;c+0 ~b2 val=[39..1]NEW ~b2 end=39 | ~');
    end;

    [Test]
    procedure PT_ST_last_40()
    begin
        ST(40, true, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~stand=OLD@40 | r20..40;c0;r40;r40;c40~b log=[39..1]r+0;r+0;c+0 ~b val=[39..1]NEW ~b end=39 | ~w log=[2..40]r+0;r+0;c+0 ~w val=[2..40]NEW ~w end=39 | ~b2 log=[39..1]r+0;r+0;c+0 ~b2 val=[39..1]NEW ~b2 end=39 | ~');
    end;

    [Test]
    procedure PT_OW_41()
    begin
        OW(41, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~w log=[2..19]r+0;r+0;c+0 [20]r+0..+20;r+0;r+0;c+0 [21..39]r+0;r+0;c+0 [40]r+0..+1;r+0;r+0;c+0 [41]r+0;r+0;c+0 ~w val=[2..41]OLD ~w end=40 | ~b log=[40..1]r+0;r+0;c+0 ~b val=[40..1]OLD ~b end=40 | ~');
    end;

    [Test]
    procedure PT_LA_41()
    begin
        LA(41, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~stand=OLD@41 | r20..41;c0;r41;r41;c41~b log=[40..1]r+0;r+0;c+0 ~b val=[40..1]OLD ~b end=40 | ~w log=[2..41]r+0;r+0;c+0 ~w val=[2..41]OLD ~w end=40 | ~');
    end;

    [Test]
    procedure PT_ST_f_41()
    begin
        ST(41, false, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~stand=OLD@1 | ~b log=~b val=~b end=0 | ~w log=[2..19]r+0;r+0;c+0 [20]r+0..+20;r+0;r+0;c+0 [21..39]r+0;r+0;c+0 [40]r+0..+1;r+0;r+0;c+0 [41]r+0;r+0;c+0 ~w val=[2..41]NEW ~w end=40 | ~b2 log=[40..1]r+0;r+0;c+0 ~b2 val=[40..1]NEW ~b2 end=40 | ~');
    end;

    [Test]
    procedure PT_ST_last_41()
    begin
        ST(41, true, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~stand=OLD@41 | r20..41;c0;r41;r41;c41~b log=[40..1]r+0;r+0;c+0 ~b val=[40..1]NEW ~b end=40 | ~w log=[2..41]r+0;r+0;c+0 ~w val=[2..41]NEW ~w end=40 | ~b2 log=[40..1]r+0;r+0;c+0 ~b2 val=[40..1]NEW ~b2 end=40 | ~');
    end;

    [Test]
    procedure PT_OW_60()
    begin
        OW(60, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~w log=[2..19]r+0;r+0;c+0 [20]r+0..+20;r+0;r+0;c+0 [21..39]r+0;r+0;c+0 [40]r+0..+20;r+0;r+0;c+0 [41..59]r+0;r+0;c+0 [60]r+0;r+0;r+0;c+0 ~w val=[2..60]OLD ~w end=59 | ~b log=[59..1]r+0;r+0;c+0 ~b val=[59..1]OLD ~b end=59 | ~');
    end;

    [Test]
    procedure PT_LA_60()
    begin
        LA(60, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~stand=OLD@60 | r20..60;c0;r60;r60;c60~b log=[59..1]r+0;r+0;c+0 ~b val=[59..1]OLD ~b end=59 | ~w log=[2..60]r+0;r+0;c+0 ~w val=[2..60]OLD ~w end=59 | ~');
    end;

    [Test]
    procedure PT_ST_f_60()
    begin
        ST(60, false, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~stand=OLD@1 | ~b log=~b val=~b end=0 | ~w log=[2..19]r+0;r+0;c+0 [20]r+0..+20;r+0;r+0;c+0 [21..39]r+0;r+0;c+0 [40]r+0..+20;r+0;r+0;c+0 [41..59]r+0;r+0;c+0 [60]r+0;r+0;r+0;c+0 ~w val=[2..60]NEW ~w end=59 | ~b2 log=[59..1]r+0;r+0;c+0 ~b2 val=[59..1]NEW ~b2 end=59 | ~');
    end;

    [Test]
    procedure PT_ST_last_60()
    begin
        ST(60, true, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~stand=OLD@60 | r20..60;c0;r60;r60;c60~b log=[59..1]r+0;r+0;c+0 ~b val=[59..1]NEW ~b end=59 | ~w log=[2..60]r+0;r+0;c+0 ~w val=[2..60]NEW ~w end=59 | ~b2 log=[59..1]r+0;r+0;c+0 ~b2 val=[59..1]NEW ~b2 end=59 | ~');
    end;

    [Test]
    procedure PT_OW_100()
    begin
        OW(100, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~w log=[2..19]r+0;r+0;c+0 [20]r+0..+20;r+0;r+0;c+0 [21..39]r+0;r+0;c+0 [40]r+0..+20;r+0;r+0;c+0 [41..59]r+0;r+0;c+0 [60]r+0..+20;r+0;r+0;c+0 [61..79]r+0;r+0;c+0 [80]r+0..+20;r+0;r+0;c+0 [81..99]r+0;r+0;c+0 [100]r+0;r+0;r+0;c+0 ~w val=[2..100]OLD ~w end=99 | ~b log=[99..1]r+0;r+0;c+0 ~b val=[99..1]OLD ~b end=99 | ~');
    end;

    [Test]
    procedure PT_LA_100()
    begin
        LA(100, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~stand=OLD@100 | r20..100;c0;r100;r100;c100~b log=[99..1]r+0;r+0;c+0 ~b val=[99..1]OLD ~b end=99 | ~w log=[2..100]r+0;r+0;c+0 ~w val=[2..100]OLD ~w end=99 | ~');
    end;

    [Test]
    procedure PT_ST_f_100()
    begin
        ST(100, false, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~stand=OLD@1 | ~b log=~b val=~b end=0 | ~w log=[2..19]r+0;r+0;c+0 [20]r+0..+20;r+0;r+0;c+0 [21..39]r+0;r+0;c+0 [40]r+0..+20;r+0;r+0;c+0 [41..59]r+0;r+0;c+0 [60]r+0..+20;r+0;r+0;c+0 [61..79]r+0;r+0;c+0 [80]r+0..+20;r+0;r+0;c+0 [81..99]r+0;r+0;c+0 [100]r+0;r+0;r+0;c+0 ~w val=[2..100]NEW ~w end=99 | ~b2 log=[99..1]r+0;r+0;c+0 ~b2 val=[99..1]NEW ~b2 end=99 | ~');
    end;

    [Test]
    procedure PT_ST_last_100()
    begin
        ST(100, true, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~stand=OLD@100 | r20..100;c0;r100;r100;c100~b log=[99..1]r+0;r+0;c+0 ~b val=[99..1]NEW ~b end=99 | ~w log=[2..100]r+0;r+0;c+0 ~w val=[2..100]NEW ~w end=99 | ~b2 log=[99..1]r+0;r+0;c+0 ~b2 val=[99..1]NEW ~b2 end=99 | ~');
    end;

    [Test]
    procedure PT_OW_200()
    begin
        OW(200, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~w log=[2..19]r+0;r+0;c+0 [20]r+0..+20;r+0;r+0;c+0 [21..39]r+0;r+0;c+0 [40]r+0..+20;r+0;r+0;c+0 [41..59]r+0;r+0;c+0 [60]r+0..+20;r+0;r+0;c+0 [61..79]r+0;r+0;c+0 [80]r+0..+20;r+0;r+0;c+0 [81..99]r+0;r+0;c+0 [100]r+0..+20;r+0;r+0;c+0 [101..119]r+0;r+0;c+0 [120]r+0..+20;r+0;r+0;c+0 [121..139]r+0;r+0;c+0 [140]r+0..+20;r+0;r+0;c+0 [141..159]r+0;r+0;c+0 [160]r+0..+20;r+0;r+0;c+0 [161..179]r+0;r+0;c+0 [180]r+0..+20;r+0;r+0;c+0 [181..199]r+0;r+0;c+0 [200]r+0;r+0;r+0;c+0 ~w val=[2..200]OLD ~w end=199 | ~b log=[199..1]r+0;r+0;c+0 ~b val=[199..1]OLD ~b end=199 | ~');
    end;

    [Test]
    procedure PT_LA_200()
    begin
        LA(200, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~stand=OLD@200 | r20..200;c0;r200;r200;c200~b log=[199..1]r+0;r+0;c+0 ~b val=[199..1]OLD ~b end=199 | ~w log=[2..200]r+0;r+0;c+0 ~w val=[2..200]OLD ~w end=199 | ~');
    end;

    [Test]
    procedure PT_ST_f_200()
    begin
        ST(200, false, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~stand=OLD@1 | ~b log=~b val=~b end=0 | ~w log=[2..19]r+0;r+0;c+0 [20]r+0..+20;r+0;r+0;c+0 [21..39]r+0;r+0;c+0 [40]r+0..+20;r+0;r+0;c+0 [41..59]r+0;r+0;c+0 [60]r+0..+20;r+0;r+0;c+0 [61..79]r+0;r+0;c+0 [80]r+0..+20;r+0;r+0;c+0 [81..99]r+0;r+0;c+0 [100]r+0..+20;r+0;r+0;c+0 [101..119]r+0;r+0;c+0 [120]r+0..+20;r+0;r+0;c+0 [121..139]r+0;r+0;c+0 [140]r+0..+20;r+0;r+0;c+0 [141..159]r+0;r+0;c+0 [160]r+0..+20;r+0;r+0;c+0 [161..179]r+0;r+0;c+0 [180]r+0..+20;r+0;r+0;c+0 [181..199]r+0;r+0;c+0 [200]r+0;r+0;r+0;c+0 ~w val=[2..200]NEW ~w end=199 | ~b2 log=[199..1]r+0;r+0;c+0 ~b2 val=[199..1]NEW ~b2 end=199 | ~');
    end;

    [Test]
    procedure PT_ST_last_200()
    begin
        ST(200, true, 'open=r1..20;r1;r1;c1~rd=OLD@1 | ~stand=OLD@200 | r20..200;c0;r200;r200;c200~b log=[199..1]r+0;r+0;c+0 ~b val=[199..1]NEW ~b end=199 | ~w log=[2..200]r+0;r+0;c+0 ~w val=[2..200]NEW ~w end=199 | ~b2 log=[199..1]r+0;r+0;c+0 ~b2 val=[199..1]NEW ~b2 end=199 | ~');
    end;
}
