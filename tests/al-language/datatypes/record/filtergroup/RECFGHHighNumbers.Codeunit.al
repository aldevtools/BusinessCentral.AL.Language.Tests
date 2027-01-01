// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-filtergroup-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 83403 (REC FGH Row), 83404, 83459, 83475, 83478, 83540 (REC FGH codeunits)
// local object: own table with a FlowFilter and a FlowField.
// Probe: al-runner issue 11354. Written against local BC 28.5 on Linux (standalone app); every literal asserted is what that tier produced.
// Facts: a SetRange or SetFilter made while FilterGroup is 256 or higher reaches no reader and no write call, on a stored and on a
//   temporary table, while FilterGroup() returns the number. Groups 0 to 255 and negative groups apply.
//   CopyFilters copies the filters and makes the source's current filter group the current group of the target.
//   CopyFilter puts the field's filter into the target's current group; into a group 256 or higher nothing arrives. From a source in group 256
//   it adds no filter and removes the target's Info: k filter. Copy of a source in group 256 gives the target group 256 and no Info filter.
//   With a filter in group 1, GetRangeMin("No.") called in group 256 returns 'A', the value of the group 1 filter.
// The First_* and Prior_* cells were first calls on their table only in the standalone run, which had one table per cell. In this file the
//   table is shared and earlier tests have used it; that earlier reads and writes do not change the answer rests on that run.
// Filter group 1 stays on the table for the session (RECFG1OtherVariable.Codeunit.al). This table is used by this file only, Seed
//   removes the group 1 filters first, and every test that sets one removes it at its end.
// BC versions: 27.5, 28.5, 29.0 (27.5 and 29.0 are measured by the corpus CI)

table 83403 "REC FGH Row"
{
    Caption = 'FGH Row'; // the error text of G256_RangeMin names the table by its caption
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Info; Text[30]) { }
        field(3; Amt; Integer) { }
        field(4; "Info Filter"; Text[30]) { FieldClass = FlowFilter; }
        field(5; Matches; Integer) { FieldClass = FlowField; CalcFormula = count("REC FGH Row" where(Info = field("Info Filter"))); }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

codeunit 83540 "REC FGH Lib"
{
    procedure ClearGroup1()
    var
        R: Record "REC FGH Row";
    begin
        R.FilterGroup(1);
        R.SetRange("No.");
        R.SetRange(Info);
        R.FilterGroup(0);
    end;

    procedure Seed()
    var
        R: Record "REC FGH Row";
    begin
        ClearGroup1();
        R.DeleteAll();
        Fill(R);
    end;

    procedure SeedTemp(var R: Record "REC FGH Row" temporary)
    begin
        Fill(R);
    end;

    local procedure Fill(var R: Record "REC FGH Row")
    begin
        R.Init(); R."No." := 'A'; R.Info := 'i'; R.Amt := 1; R.Insert();
        R.Init(); R."No." := 'B'; R.Info := 'i'; R.Amt := 10; R.Insert();
        R.Init(); R."No." := 'C'; R.Info := 'k'; R.Amt := 100; R.Insert();
    end;

    procedure S(var R: Record "REC FGH Row"): Text
    begin
        exit(Format(R.Count()) + '/' + Ids(R) + '/' + Format(R.IsEmpty(), 0, 9) + '/' + Sum(R));
    end;

    procedure Ids(var R: Record "REC FGH Row") V: Text
    begin
        if R.FindSet() then
            repeat
                V += R."No.";
            until R.Next() = 0;
        if V = '' then
            V := '-';
    end;

    procedure Sum(var R: Record "REC FGH Row"): Text
    begin
        R.CalcSums(Amt);
        exit(Format(R.Amt, 0, 9));
    end;

    procedure Last(var R: Record "REC FGH Row"): Text
    begin
        if R.FindLast() then
            exit(R."No.");
        exit('-');
    end;

    procedure Infos(var R: Record "REC FGH Row"): Text
    begin
        exit(Info(R, 'A') + Info(R, 'B') + Info(R, 'C'));
    end;

    local procedure Info(var R: Record "REC FGH Row"; N: Code[20]): Text
    begin
        if R.Get(N) then
            exit(R.Info);
        exit('-');
    end;

    procedure Min(var R: Record "REC FGH Row"): Text
    var
        V: Text;
    begin
        if TryMin(R, V) then
            exit(V);
        exit('error');
    end;

    [TryFunction]
    local procedure TryMin(var R: Record "REC FGH Row"; var V: Text)
    begin
        V := R.GetRangeMin("No.");
    end;

    procedure Fresh(): Text
    var
        R: Record "REC FGH Row";
    begin
        exit(S(R));
    end;

    procedure Probe(G: Integer; ClearIt: Boolean; var V: Text)
    var
        R: Record "REC FGH Row";
    begin
        R.FilterGroup(G);
        R.SetRange("No.", 'A');
        V := S(R) + ' ' + R.GetFilters();
        if ClearIt then
            R.SetRange("No.");
    end;

    procedure State(var P: Record "REC FGH Row"): Text
    begin
        exit('group ' + Format(P.FilterGroup()) + ', rows ' + Format(P.Count()) + ', filters [' + P.GetFilters() + ']');
    end;
}

codeunit 83404 "REC FGH Each Group"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Got: Text;
        Lib: Codeunit "REC FGH Lib";

    [Test]
    procedure Group_0()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Seed();
        Observer.Observe('g', Probe(0));
        Observer.Expect('g', 'grp=0 count=1 ids=A filters=[No.: A] filter=[A] has=Yes g0count=1 g0filters=[No.: A]');
        Observer.Verify();
    end;

    [Test]
    procedure Group_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Seed();
        Observer.Observe('g', Probe(1));
        Observer.Expect('g', 'grp=1 count=1 ids=A filters=[No.: A] filter=[A] has=Yes g0count=1 g0filters=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Group_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Seed();
        Observer.Observe('g', Probe(2));
        Observer.Expect('g', 'grp=2 count=1 ids=A filters=[No.: A] filter=[A] has=Yes g0count=1 g0filters=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Group_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Seed();
        Observer.Observe('g', Probe(3));
        Observer.Expect('g', 'grp=3 count=1 ids=A filters=[No.: A] filter=[A] has=Yes g0count=1 g0filters=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Group_4()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Seed();
        Observer.Observe('g', Probe(4));
        Observer.Expect('g', 'grp=4 count=1 ids=A filters=[No.: A] filter=[A] has=Yes g0count=1 g0filters=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Group_5()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Seed();
        Observer.Observe('g', Probe(5));
        Observer.Expect('g', 'grp=5 count=1 ids=A filters=[No.: A] filter=[A] has=Yes g0count=1 g0filters=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Group_6()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Seed();
        Observer.Observe('g', Probe(6));
        Observer.Expect('g', 'grp=6 count=1 ids=A filters=[No.: A] filter=[A] has=Yes g0count=1 g0filters=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Group_7()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Seed();
        Observer.Observe('g', Probe(7));
        Observer.Expect('g', 'grp=7 count=1 ids=A filters=[No.: A] filter=[A] has=Yes g0count=1 g0filters=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Group_8()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Seed();
        Observer.Observe('g', Probe(8));
        Observer.Expect('g', 'grp=8 count=1 ids=A filters=[No.: A] filter=[A] has=Yes g0count=1 g0filters=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Group_9()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Seed();
        Observer.Observe('g', Probe(9));
        Observer.Expect('g', 'grp=9 count=1 ids=A filters=[No.: A] filter=[A] has=Yes g0count=1 g0filters=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Group_10()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Seed();
        Observer.Observe('g', Probe(10));
        Observer.Expect('g', 'grp=10 count=1 ids=A filters=[No.: A] filter=[A] has=Yes g0count=1 g0filters=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Group_254()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Seed();
        Observer.Observe('g', Probe(254));
        Observer.Expect('g', 'grp=254 count=1 ids=A filters=[No.: A] filter=[A] has=Yes g0count=1 g0filters=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Group_255()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Seed();
        Observer.Observe('g', Probe(255));
        Observer.Expect('g', 'grp=255 count=1 ids=A filters=[No.: A] filter=[A] has=Yes g0count=1 g0filters=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Group_256()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Seed();
        Observer.Observe('g', Probe(256));
        Observer.Expect('g', 'grp=256 count=3 ids=ABC filters=[] filter=[] has=No g0count=3 g0filters=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Group_257()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Seed();
        Observer.Observe('g', Probe(257));
        Observer.Expect('g', 'grp=257 count=3 ids=ABC filters=[] filter=[] has=No g0count=3 g0filters=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Group_258()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Seed();
        Observer.Observe('g', Probe(258));
        Observer.Expect('g', 'grp=258 count=3 ids=ABC filters=[] filter=[] has=No g0count=3 g0filters=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Group_265()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Seed();
        Observer.Observe('g', Probe(265));
        Observer.Expect('g', 'grp=265 count=3 ids=ABC filters=[] filter=[] has=No g0count=3 g0filters=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Group_266()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Seed();
        Observer.Observe('g', Probe(266));
        Observer.Expect('g', 'grp=266 count=3 ids=ABC filters=[] filter=[] has=No g0count=3 g0filters=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Group_511()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Seed();
        Observer.Observe('g', Probe(511));
        Observer.Expect('g', 'grp=511 count=3 ids=ABC filters=[] filter=[] has=No g0count=3 g0filters=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Group_512()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Seed();
        Observer.Observe('g', Probe(512));
        Observer.Expect('g', 'grp=512 count=3 ids=ABC filters=[] filter=[] has=No g0count=3 g0filters=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Group_1000()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Seed();
        Observer.Observe('g', Probe(1000));
        Observer.Expect('g', 'grp=1000 count=3 ids=ABC filters=[] filter=[] has=No g0count=3 g0filters=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Group_65536()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Seed();
        Observer.Observe('g', Probe(65536));
        Observer.Expect('g', 'grp=65536 count=3 ids=ABC filters=[] filter=[] has=No g0count=3 g0filters=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Group_Minus1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Seed();
        Observer.Observe('g', Probe(-1));
        Observer.Expect('g', 'grp=-1 count=1 ids=A filters=[No.: A] filter=[A] has=Yes g0count=1 g0filters=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Group_Minus2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Seed();
        Observer.Observe('g', Probe(-2));
        Observer.Expect('g', 'grp=-2 count=1 ids=A filters=[No.: A] filter=[A] has=Yes g0count=1 g0filters=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Group_Minus256()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Seed();
        Observer.Observe('g', Probe(-256));
        Observer.Expect('g', 'grp=-256 count=1 ids=A filters=[No.: A] filter=[A] has=Yes g0count=1 g0filters=[]');
        Observer.Verify();
    end;

    [Test]
    procedure G256_Then_Group0()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.FilterGroup(256);
        R.SetRange("No.", 'A');
        R.FilterGroup(0);
        Observer.Observe('count', Format(R.Count()));
        Observer.Observe('filters', R.GetFilters());
        R.FilterGroup(256);
        Observer.Observe('filters256', R.GetFilters());
        Observer.Observe('count256', Format(R.Count()));
        Observer.Expect('count', '3');
        Observer.Expect('filters', '');
        Observer.Expect('filters256', '');
        Observer.Expect('count256', '3');
        Observer.Verify();
    end;

    [Test]
    procedure G256_With_Group2()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.FilterGroup(2);
        R.SetFilter("No.", 'A|B');
        R.FilterGroup(256);
        R.SetRange("No.", 'A');
        Observer.Observe('count', Format(R.Count()));
        R.FilterGroup(2);
        Observer.Observe('filters2', R.GetFilters());
        Observer.Observe('count2', Format(R.Count()));
        R.FilterGroup(0);
        Observer.Observe('count0', Format(R.Count()));
        Observer.Expect('count', '2');
        Observer.Expect('filters2', 'No.: A|B');
        Observer.Expect('count2', '2');
        Observer.Expect('count0', '2');
        Observer.Verify();
    end;

    [Test]
    procedure G256_With_Group0()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.SetFilter("No.", 'B|C');
        R.FilterGroup(256);
        R.SetRange("No.", 'A');
        Observer.Observe('count', Format(R.Count()));
        Observer.Observe('filters', R.GetFilters());
        R.FilterGroup(0);
        Observer.Observe('filters0', R.GetFilters());
        Observer.Expect('count', '2');
        Observer.Expect('filters', '');
        Observer.Expect('filters0', 'No.: B|C');
        Observer.Verify();
    end;

    [Test]
    procedure G256_Reads()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.FilterGroup(256);
        R.SetRange("No.", 'A');
        Observer.Observe('find', Format(R.FindFirst()) + R."No.");
        Observer.Observe('last', Format(R.FindLast()) + R."No.");
        Observer.Observe('next', Lib.Ids(R));
        Observer.Observe('empty', Format(R.IsEmpty()));
        Observer.Observe('get', Format(R.Get('B')));
        Observer.Expect('find', 'YesA');
        Observer.Expect('last', 'YesC');
        Observer.Expect('next', 'ABC');
        Observer.Expect('empty', 'No');
        Observer.Expect('get', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure G256_CalcSums()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.FilterGroup(256);
        R.SetRange("No.", 'A');
        R.CalcSums(Amt);
        Observer.Observe('sum', Format(R.Amt));
        Observer.Expect('sum', '111');
        Observer.Verify();
    end;

    [Test]
    procedure G256_ModifyAll()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.FilterGroup(256);
        R.SetRange("No.", 'A');
        R.ModifyAll(Info, 'x');
        R2.SetRange(Info, 'x');
        Observer.Observe('changed', Format(R2.Count()));
        Observer.Expect('changed', '3');
        Observer.Verify();
    end;

    [Test]
    procedure G256_DeleteAll()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.FilterGroup(256);
        R.SetRange("No.", 'A');
        R.DeleteAll();
        Observer.Observe('left', Format(R2.Count()));
        Observer.Expect('left', '0');
        Observer.Verify();
    end;

    [Test]
    procedure G256_Reset()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.FilterGroup(256);
        R.SetRange("No.", 'A');
        R.Reset();
        Observer.Observe('group', Format(R.FilterGroup()));
        Observer.Observe('filters', R.GetFilters());
        Observer.Expect('group', '0');
        Observer.Expect('filters', '');
        Observer.Verify();
    end;

    [Test]
    procedure G256_SetFilter()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.FilterGroup(256);
        R.SetFilter("No.", '>A');
        Observer.Observe('count', Format(R.Count()));
        Observer.Observe('filters', R.GetFilters());
        Observer.Expect('count', '3');
        Observer.Expect('filters', '');
        Observer.Verify();
    end;

    [Test]
    procedure G256_FilterNoRow()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.FilterGroup(256);
        R.SetRange("No.", 'Z');
        Observer.Observe('count', Format(R.Count()));
        Observer.Observe('find', Format(R.FindFirst()));
        Observer.Observe('empty', Format(R.IsEmpty()));
        Observer.Expect('count', '3');
        Observer.Expect('find', 'Yes');
        Observer.Expect('empty', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure G256_RangeMin()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.FilterGroup(256);
        R.SetRange("No.", 'A');
        asserterror Error('%1', R.GetRangeMin("No."));
        Observer.ObserveError('min');
        Observer.Expect('min|text', 'Specify a filter for the No. field in the FGH Row table.');
        Observer.Expect('min|code', 'DB:NoFilter');
        Observer.Verify();
    end;

    [Test]
    procedure G256_CopyFilters()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.FilterGroup(256);
        R.SetRange("No.", 'A');
        R.FilterGroup(0);
        R2.CopyFilters(R);
        Observer.Observe('count', Format(R2.Count()));
        R2.FilterGroup(256);
        Observer.Observe('filters256', R2.GetFilters());
        Observer.Expect('count', '3');
        Observer.Expect('filters256', '');
        Observer.Verify();
    end;

    [Test]
    procedure G256_CopyFiltersInGroup()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.FilterGroup(256);
        R.SetRange("No.", 'A');
        R2.CopyFilters(R);
        Observer.Observe('group', Format(R2.FilterGroup()));
        Observer.Observe('count', Format(R2.Count()));
        Observer.Observe('filters', R2.GetFilters());
        Observer.Expect('group', '256');
        Observer.Expect('count', '3');
        Observer.Expect('filters', '');
        Observer.Verify();
    end;

    [Test]
    procedure G256_SetView()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.FilterGroup(256);
        R.SetView('where("No."=filter(A))');
        Observer.Observe('count', Format(R.Count()));
        Observer.Observe('filters', R.GetFilters());
        Observer.Observe('view', R.GetView(false));
        Observer.Expect('count', '3');
        Observer.Expect('filters', '');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1)');
        Observer.Verify();
    end;

    [Test]
    procedure G256_GetView()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.FilterGroup(256);
        R.SetRange("No.", 'A');
        Observer.Observe('view', R.GetView(false));
        Observer.Observe('position', Format(R.HasFilter()));
        Observer.Expect('view', 'VERSION(1) SORTING(Field1)');
        Observer.Expect('position', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure G256_SetRecFilter()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.Get('A');
        R.FilterGroup(256);
        R.SetRecFilter();
        Observer.Observe('count', Format(R.Count()));
        Observer.Observe('filters', R.GetFilters());
        Observer.Expect('count', '3');
        Observer.Expect('filters', '');
        Observer.Verify();
    end;

    [Test]
    procedure G256_RecordRef()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Lib.Seed();
        RR.Open(Database::"REC FGH Row");
        RR.FilterGroup(256);
        FR := RR.Field(1);
        FR.SetRange('A');
        Observer.Observe('group', Format(RR.FilterGroup()));
        Observer.Observe('count', Format(RR.Count()));
        Observer.Observe('filters', RR.GetFilters());
        Observer.Observe('getfilter', FR.GetFilter());
        RR.FilterGroup(0);
        Observer.Observe('count0', Format(RR.Count()));
        Observer.Expect('group', '256');
        Observer.Expect('count', '3');
        Observer.Expect('filters', '');
        Observer.Expect('getfilter', '');
        Observer.Expect('count0', '3');
        Observer.Verify();
    end;

    [Test]
    procedure G256_FlowFilter()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.FilterGroup(256);
        R.SetRange("Info Filter", 'none');
        R.FilterGroup(0);
        R.Get('A');
        R.FilterGroup(256);
        R.CalcFields(Matches);
        Observer.Observe('matches', Format(R.Matches));
        Observer.Observe('filter', R.GetFilter("Info Filter"));
        Observer.Expect('matches', '3');
        Observer.Expect('filter', '');
        Observer.Verify();
    end;

    local procedure Probe(G: Integer): Text
    begin
        ClearLastError();
        Got := '';
        if not TryProbe(G) then
            exit(Got + ' ERR ' + GetLastErrorText() + ' | ' + GetLastErrorCode());
        exit(Got);
    end;

    [TryFunction]
    local procedure TryProbe(G: Integer)
    var
        R: Record "REC FGH Row";
    begin
        R.FilterGroup(G);
        Got += 'grp=' + Format(R.FilterGroup(), 0, 9);
        R.SetRange("No.", 'A');
        Got += ' count=' + Format(R.Count());
        Got += ' ids=' + Lib.Ids(R);
        Got += ' filters=[' + R.GetFilters() + ']';
        Got += ' filter=[' + R.GetFilter("No.") + ']';
        Got += ' has=' + Format(R.HasFilter());
        R.FilterGroup(0);
        Got += ' g0count=' + Format(R.Count());
        Got += ' g0filters=[' + R.GetFilters() + ']';
        R.FilterGroup(G);
        R.SetRange("No.");
        R.FilterGroup(0);
    end;
}

codeunit 83459 "REC FGH Dropped Filters"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Lib: Codeunit "REC FGH Lib";

    [Test]
    procedure Seq_255()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC FGH Row";
    begin
        Lib.Seed();
        Observer.Observe('start', Lib.Fresh());
        R.FilterGroup(255); R.SetRange("No.", 'B');
        Observer.Observe('B', Lib.S(R));
        Observer.Observe('min', Lib.Min(R));
        R.FilterGroup(0);
        Observer.Observe('B.g0', Lib.S(R));
        Observer.Observe('B.new', Lib.Fresh());
        R.FilterGroup(255); R.SetRange("No.", 'C');
        Observer.Observe('C', Lib.S(R));
        Observer.Observe('C.min', Lib.Min(R));
        Observer.Observe('C.new', Lib.Fresh());
        R.FilterGroup(255); R.SetRange("No.");
        Observer.Observe('clr', Lib.S(R));
        Observer.Observe('clr.new', Lib.Fresh());
        R.FilterGroup(255); R.SetRange("No.", 'A');
        Observer.Observe('A', Lib.S(R));
        Observer.Observe('A.new', Lib.Fresh());
        Expected1(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure Seq_256()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC FGH Row";
    begin
        Lib.Seed();
        Observer.Observe('start', Lib.Fresh());
        R.FilterGroup(256); R.SetRange("No.", 'B');
        Observer.Observe('B', Lib.S(R));
        Observer.Observe('min', Lib.Min(R));
        R.FilterGroup(0);
        Observer.Observe('B.g0', Lib.S(R));
        Observer.Observe('B.new', Lib.Fresh());
        R.FilterGroup(256); R.SetRange("No.", 'C');
        Observer.Observe('C', Lib.S(R));
        Observer.Observe('C.min', Lib.Min(R));
        Observer.Observe('C.new', Lib.Fresh());
        R.FilterGroup(256); R.SetRange("No.");
        Observer.Observe('clr', Lib.S(R));
        Observer.Observe('clr.new', Lib.Fresh());
        R.FilterGroup(256); R.SetRange("No.", 'A');
        Observer.Observe('A', Lib.S(R));
        Observer.Observe('A.new', Lib.Fresh());
        Expected2(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure Seq_257()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC FGH Row";
    begin
        Lib.Seed();
        Observer.Observe('start', Lib.Fresh());
        R.FilterGroup(257); R.SetRange("No.", 'B');
        Observer.Observe('B', Lib.S(R));
        Observer.Observe('min', Lib.Min(R));
        R.FilterGroup(0);
        Observer.Observe('B.g0', Lib.S(R));
        Observer.Observe('B.new', Lib.Fresh());
        R.FilterGroup(257); R.SetRange("No.", 'C');
        Observer.Observe('C', Lib.S(R));
        Observer.Observe('C.min', Lib.Min(R));
        Observer.Observe('C.new', Lib.Fresh());
        R.FilterGroup(257); R.SetRange("No.");
        Observer.Observe('clr', Lib.S(R));
        Observer.Observe('clr.new', Lib.Fresh());
        R.FilterGroup(257); R.SetRange("No.", 'A');
        Observer.Observe('A', Lib.S(R));
        Observer.Observe('A.new', Lib.Fresh());
        Expected2(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure Seq_511()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC FGH Row";
    begin
        Lib.Seed();
        Observer.Observe('start', Lib.Fresh());
        R.FilterGroup(511); R.SetRange("No.", 'B');
        Observer.Observe('B', Lib.S(R));
        Observer.Observe('min', Lib.Min(R));
        R.FilterGroup(0);
        Observer.Observe('B.g0', Lib.S(R));
        Observer.Observe('B.new', Lib.Fresh());
        R.FilterGroup(511); R.SetRange("No.", 'C');
        Observer.Observe('C', Lib.S(R));
        Observer.Observe('C.min', Lib.Min(R));
        Observer.Observe('C.new', Lib.Fresh());
        R.FilterGroup(511); R.SetRange("No.");
        Observer.Observe('clr', Lib.S(R));
        Observer.Observe('clr.new', Lib.Fresh());
        R.FilterGroup(511); R.SetRange("No.", 'A');
        Observer.Observe('A', Lib.S(R));
        Observer.Observe('A.new', Lib.Fresh());
        Expected2(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure Seq_512()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC FGH Row";
    begin
        Lib.Seed();
        Observer.Observe('start', Lib.Fresh());
        R.FilterGroup(512); R.SetRange("No.", 'B');
        Observer.Observe('B', Lib.S(R));
        Observer.Observe('min', Lib.Min(R));
        R.FilterGroup(0);
        Observer.Observe('B.g0', Lib.S(R));
        Observer.Observe('B.new', Lib.Fresh());
        R.FilterGroup(512); R.SetRange("No.", 'C');
        Observer.Observe('C', Lib.S(R));
        Observer.Observe('C.min', Lib.Min(R));
        Observer.Observe('C.new', Lib.Fresh());
        R.FilterGroup(512); R.SetRange("No.");
        Observer.Observe('clr', Lib.S(R));
        Observer.Observe('clr.new', Lib.Fresh());
        R.FilterGroup(512); R.SetRange("No.", 'A');
        Observer.Observe('A', Lib.S(R));
        Observer.Observe('A.new', Lib.Fresh());
        Expected2(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure Seq_768()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC FGH Row";
    begin
        Lib.Seed();
        Observer.Observe('start', Lib.Fresh());
        R.FilterGroup(768); R.SetRange("No.", 'B');
        Observer.Observe('B', Lib.S(R));
        Observer.Observe('min', Lib.Min(R));
        R.FilterGroup(0);
        Observer.Observe('B.g0', Lib.S(R));
        Observer.Observe('B.new', Lib.Fresh());
        R.FilterGroup(768); R.SetRange("No.", 'C');
        Observer.Observe('C', Lib.S(R));
        Observer.Observe('C.min', Lib.Min(R));
        Observer.Observe('C.new', Lib.Fresh());
        R.FilterGroup(768); R.SetRange("No.");
        Observer.Observe('clr', Lib.S(R));
        Observer.Observe('clr.new', Lib.Fresh());
        R.FilterGroup(768); R.SetRange("No.", 'A');
        Observer.Observe('A', Lib.S(R));
        Observer.Observe('A.new', Lib.Fresh());
        Expected2(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure Seq_65536()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC FGH Row";
    begin
        Lib.Seed();
        Observer.Observe('start', Lib.Fresh());
        R.FilterGroup(65536); R.SetRange("No.", 'B');
        Observer.Observe('B', Lib.S(R));
        Observer.Observe('min', Lib.Min(R));
        R.FilterGroup(0);
        Observer.Observe('B.g0', Lib.S(R));
        Observer.Observe('B.new', Lib.Fresh());
        R.FilterGroup(65536); R.SetRange("No.", 'C');
        Observer.Observe('C', Lib.S(R));
        Observer.Observe('C.min', Lib.Min(R));
        Observer.Observe('C.new', Lib.Fresh());
        R.FilterGroup(65536); R.SetRange("No.");
        Observer.Observe('clr', Lib.S(R));
        Observer.Observe('clr.new', Lib.Fresh());
        R.FilterGroup(65536); R.SetRange("No.", 'A');
        Observer.Observe('A', Lib.S(R));
        Observer.Observe('A.new', Lib.Fresh());
        Expected2(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure Seq_Minus255()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC FGH Row";
    begin
        Lib.Seed();
        Observer.Observe('start', Lib.Fresh());
        R.FilterGroup(-255); R.SetRange("No.", 'B');
        Observer.Observe('B', Lib.S(R));
        Observer.Observe('min', Lib.Min(R));
        R.FilterGroup(0);
        Observer.Observe('B.g0', Lib.S(R));
        Observer.Observe('B.new', Lib.Fresh());
        R.FilterGroup(-255); R.SetRange("No.", 'C');
        Observer.Observe('C', Lib.S(R));
        Observer.Observe('C.min', Lib.Min(R));
        Observer.Observe('C.new', Lib.Fresh());
        R.FilterGroup(-255); R.SetRange("No.");
        Observer.Observe('clr', Lib.S(R));
        Observer.Observe('clr.new', Lib.Fresh());
        R.FilterGroup(-255); R.SetRange("No.", 'A');
        Observer.Observe('A', Lib.S(R));
        Observer.Observe('A.new', Lib.Fresh());
        Expected1(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure Seq_Minus256()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC FGH Row";
    begin
        Lib.Seed();
        Observer.Observe('start', Lib.Fresh());
        R.FilterGroup(-256); R.SetRange("No.", 'B');
        Observer.Observe('B', Lib.S(R));
        Observer.Observe('min', Lib.Min(R));
        R.FilterGroup(0);
        Observer.Observe('B.g0', Lib.S(R));
        Observer.Observe('B.new', Lib.Fresh());
        R.FilterGroup(-256); R.SetRange("No.", 'C');
        Observer.Observe('C', Lib.S(R));
        Observer.Observe('C.min', Lib.Min(R));
        Observer.Observe('C.new', Lib.Fresh());
        R.FilterGroup(-256); R.SetRange("No.");
        Observer.Observe('clr', Lib.S(R));
        Observer.Observe('clr.new', Lib.Fresh());
        R.FilterGroup(-256); R.SetRange("No.", 'A');
        Observer.Observe('A', Lib.S(R));
        Observer.Observe('A.new', Lib.Fresh());
        Expected1(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure Seq_Minus257()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC FGH Row";
    begin
        Lib.Seed();
        Observer.Observe('start', Lib.Fresh());
        R.FilterGroup(-257); R.SetRange("No.", 'B');
        Observer.Observe('B', Lib.S(R));
        Observer.Observe('min', Lib.Min(R));
        R.FilterGroup(0);
        Observer.Observe('B.g0', Lib.S(R));
        Observer.Observe('B.new', Lib.Fresh());
        R.FilterGroup(-257); R.SetRange("No.", 'C');
        Observer.Observe('C', Lib.S(R));
        Observer.Observe('C.min', Lib.Min(R));
        Observer.Observe('C.new', Lib.Fresh());
        R.FilterGroup(-257); R.SetRange("No.");
        Observer.Observe('clr', Lib.S(R));
        Observer.Observe('clr.new', Lib.Fresh());
        R.FilterGroup(-257); R.SetRange("No.", 'A');
        Observer.Observe('A', Lib.S(R));
        Observer.Observe('A.new', Lib.Fresh());
        Expected1(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure First_Count()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.FilterGroup(256); R.SetRange("No.", 'B');
        Observer.Observe('B', Format(R.Count()));
        R.FilterGroup(256); R.SetRange("No.", 'Z');
        Observer.Observe('Z', Format(R.Count()));
        Observer.Observe('B.new2', Format(R2.Count()));
        Observer.Expect('B', '3');
        Observer.Expect('Z', '3');
        Observer.Expect('B.new2', '3');
        Observer.Verify();
    end;

    [Test]
    procedure First_FindSet()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.FilterGroup(256); R.SetRange("No.", 'B');
        Observer.Observe('B', Lib.Ids(R));
        R.FilterGroup(256); R.SetRange("No.", 'Z');
        Observer.Observe('Z', Lib.Ids(R));
        Observer.Observe('B.new2', Lib.Ids(R2));
        Observer.Expect('B', 'ABC');
        Observer.Expect('Z', 'ABC');
        Observer.Expect('B.new2', 'ABC');
        Observer.Verify();
    end;

    [Test]
    procedure First_IsEmpty()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.FilterGroup(256); R.SetRange("No.", 'B');
        Observer.Observe('B', Format(R.IsEmpty(), 0, 9));
        R.FilterGroup(256); R.SetRange("No.", 'Z');
        Observer.Observe('Z', Format(R.IsEmpty(), 0, 9));
        Observer.Observe('B.new2', Format(R2.IsEmpty(), 0, 9));
        Observer.Expect('B', 'false');
        Observer.Expect('Z', 'false');
        Observer.Expect('B.new2', 'false');
        Observer.Verify();
    end;

    [Test]
    procedure First_CalcSums()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.FilterGroup(256); R.SetRange("No.", 'B');
        Observer.Observe('B', Lib.Sum(R));
        R.FilterGroup(256); R.SetRange("No.", 'Z');
        Observer.Observe('Z', Lib.Sum(R));
        Observer.Observe('B.new2', Lib.Sum(R2));
        Observer.Expect('B', '111');
        Observer.Expect('Z', '111');
        Observer.Expect('B.new2', '111');
        Observer.Verify();
    end;

    [Test]
    procedure First_FindLast()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.FilterGroup(256); R.SetRange("No.", 'B');
        Observer.Observe('B', Lib.Last(R));
        R.FilterGroup(256); R.SetRange("No.", 'Z');
        Observer.Observe('Z', Lib.Last(R));
        Observer.Observe('B.new2', Lib.Last(R2));
        Observer.Expect('B', 'C');
        Observer.Expect('Z', 'C');
        Observer.Expect('B.new2', 'C');
        Observer.Verify();
    end;

    [Test]
    procedure Temp_Count()
    var
        Observer: Codeunit "Probe Observer";
        Tmp: Record "REC FGH Row" temporary;
    begin
        Lib.Seed();
        Lib.SeedTemp(Tmp);
        Tmp.FilterGroup(256); Tmp.SetRange("No.", 'B');
        Observer.Observe('B', Format(Tmp.Count()));
        Tmp.FilterGroup(256); Tmp.SetRange("No.", 'Z');
        Observer.Observe('Z', Format(Tmp.Count()));
        Tmp.Reset();
        Observer.Observe('reset', Format(Tmp.Count()));
        Observer.Observe('stored.new', Lib.Fresh());
        Observer.Expect('B', '3');
        Observer.Expect('Z', '3');
        Observer.Expect('reset', '3');
        Observer.Expect('stored.new', '3/ABC/false/111');
        Observer.Verify();
    end;

    [Test]
    procedure Temp_FindSet()
    var
        Observer: Codeunit "Probe Observer";
        Tmp: Record "REC FGH Row" temporary;
    begin
        Lib.Seed();
        Lib.SeedTemp(Tmp);
        Tmp.FilterGroup(256); Tmp.SetRange("No.", 'B');
        Observer.Observe('B', Lib.Ids(Tmp));
        Tmp.FilterGroup(256); Tmp.SetRange("No.", 'Z');
        Observer.Observe('Z', Lib.Ids(Tmp));
        Tmp.Reset();
        Observer.Observe('reset', Lib.Ids(Tmp));
        Observer.Observe('stored.new', Lib.Fresh());
        Observer.Expect('B', 'ABC');
        Observer.Expect('Z', 'ABC');
        Observer.Expect('reset', 'ABC');
        Observer.Expect('stored.new', '3/ABC/false/111');
        Observer.Verify();
    end;

    [Test]
    procedure Temp_IsEmpty()
    var
        Observer: Codeunit "Probe Observer";
        Tmp: Record "REC FGH Row" temporary;
    begin
        Lib.Seed();
        Lib.SeedTemp(Tmp);
        Tmp.FilterGroup(256); Tmp.SetRange("No.", 'B');
        Observer.Observe('B', Format(Tmp.IsEmpty(), 0, 9));
        Tmp.FilterGroup(256); Tmp.SetRange("No.", 'Z');
        Observer.Observe('Z', Format(Tmp.IsEmpty(), 0, 9));
        Tmp.Reset();
        Observer.Observe('reset', Format(Tmp.IsEmpty(), 0, 9));
        Observer.Observe('stored.new', Lib.Fresh());
        Observer.Expect('B', 'false');
        Observer.Expect('Z', 'false');
        Observer.Expect('reset', 'false');
        Observer.Expect('stored.new', '3/ABC/false/111');
        Observer.Verify();
    end;

    [Test]
    procedure Temp_CalcSums()
    var
        Observer: Codeunit "Probe Observer";
        Tmp: Record "REC FGH Row" temporary;
    begin
        Lib.Seed();
        Lib.SeedTemp(Tmp);
        Tmp.FilterGroup(256); Tmp.SetRange("No.", 'B');
        Observer.Observe('B', Lib.Sum(Tmp));
        Tmp.FilterGroup(256); Tmp.SetRange("No.", 'Z');
        Observer.Observe('Z', Lib.Sum(Tmp));
        Tmp.Reset();
        Observer.Observe('reset', Lib.Sum(Tmp));
        Observer.Observe('stored.new', Lib.Fresh());
        Observer.Expect('B', '111');
        Observer.Expect('Z', '111');
        Observer.Expect('reset', '111');
        Observer.Expect('stored.new', '3/ABC/false/111');
        Observer.Verify();
    end;

    [Test]
    procedure Temp_FindLast()
    var
        Observer: Codeunit "Probe Observer";
        Tmp: Record "REC FGH Row" temporary;
    begin
        Lib.Seed();
        Lib.SeedTemp(Tmp);
        Tmp.FilterGroup(256); Tmp.SetRange("No.", 'B');
        Observer.Observe('B', Lib.Last(Tmp));
        Tmp.FilterGroup(256); Tmp.SetRange("No.", 'Z');
        Observer.Observe('Z', Lib.Last(Tmp));
        Tmp.Reset();
        Observer.Observe('reset', Lib.Last(Tmp));
        Observer.Observe('stored.new', Lib.Fresh());
        Observer.Expect('B', 'C');
        Observer.Expect('Z', 'C');
        Observer.Expect('reset', 'C');
        Observer.Expect('stored.new', '3/ABC/false/111');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyAll_Stored()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.FilterGroup(256); R.SetRange("No.", 'B');
        R.ModifyAll(Info, 'x');
        Observer.Observe('infos', Lib.Infos(R2));
        Expected3(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure ModifyAll_StoredAfterRead()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.FilterGroup(256); R.SetRange("No.", 'B');
        Observer.Observe('B', Lib.S(R));
        R.ModifyAll(Info, 'x');
        Observer.Observe('infos', Lib.Infos(R2));
        Expected4(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure ModifyAll_Temp()
    var
        Observer: Codeunit "Probe Observer";
        Tmp: Record "REC FGH Row" temporary;
    begin
        Lib.Seed();
        Lib.SeedTemp(Tmp);
        Tmp.FilterGroup(256); Tmp.SetRange("No.", 'B');
        Tmp.ModifyAll(Info, 'x');
        Tmp.Reset();
        Observer.Observe('infos', Lib.Infos(Tmp));
        Expected3(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure ModifyAll_NewRecordUnderHigh()
    var
        Observer: Codeunit "Probe Observer";
        R, R2, R3: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.FilterGroup(256); R.SetRange("No.", 'B');
        Observer.Observe('B', Lib.S(R));
        R2.ModifyAll(Info, 'x');
        Observer.Observe('infos', Lib.Infos(R3));
        Expected4(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAll_Stored()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.FilterGroup(256); R.SetRange("No.", 'B');
        R.DeleteAll();
        Observer.Observe('infos', Lib.Infos(R2));
        Expected5(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAll_StoredAfterRead()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.FilterGroup(256); R.SetRange("No.", 'B');
        Observer.Observe('B', Lib.S(R));
        R.DeleteAll();
        Observer.Observe('infos', Lib.Infos(R2));
        Expected6(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAll_Temp()
    var
        Observer: Codeunit "Probe Observer";
        Tmp: Record "REC FGH Row" temporary;
    begin
        Lib.Seed();
        Lib.SeedTemp(Tmp);
        Tmp.FilterGroup(256); Tmp.SetRange("No.", 'B');
        Tmp.DeleteAll();
        Tmp.Reset();
        Observer.Observe('infos', Lib.Infos(Tmp));
        Expected5(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAll_NewRecordUnderHigh()
    var
        Observer: Codeunit "Probe Observer";
        R, R2, R3: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.FilterGroup(256); R.SetRange("No.", 'B');
        Observer.Observe('B', Lib.S(R));
        R2.DeleteAll();
        Observer.Observe('infos', Lib.Infos(R3));
        Expected6(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure Two_SameGroup()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.FilterGroup(256); R.SetRange("No.", 'A');
        R2.FilterGroup(256); R2.SetRange("No.", 'B');
        Observer.Observe('R', Lib.S(R));
        Observer.Observe('R2', Lib.S(R2));
        Observer.Observe('new', Lib.Fresh());
        R2.FilterGroup(256); R2.SetRange("No.");
        Observer.Observe('clr2.R', Lib.S(R));
        Observer.Observe('clr2.R2', Lib.S(R2));
        Observer.Observe('clr2.new', Lib.Fresh());
        R.Reset();
        Observer.Observe('reset.R', Lib.S(R));
        Observer.Observe('reset.new', Lib.Fresh());
        Observer.Expect('R', '3/ABC/false/111');
        Observer.Expect('R2', '3/ABC/false/111');
        Observer.Expect('new', '3/ABC/false/111');
        Observer.Expect('clr2.R', '3/ABC/false/111');
        Observer.Expect('clr2.R2', '3/ABC/false/111');
        Observer.Expect('clr2.new', '3/ABC/false/111');
        Observer.Expect('reset.R', '3/ABC/false/111');
        Observer.Expect('reset.new', '3/ABC/false/111');
        Observer.Verify();
    end;

    [Test]
    procedure Two_OtherGroup()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.FilterGroup(256); R.SetRange("No.", 'A');
        R2.FilterGroup(300); R2.SetRange("No.", 'B');
        Observer.Observe('R', Lib.S(R));
        Observer.Observe('R2', Lib.S(R2));
        Observer.Observe('new', Lib.Fresh());
        R.FilterGroup(300); R.SetRange("No.", 'C');
        Observer.Observe('R300', Lib.S(R));
        Observer.Observe('R300.R2', Lib.S(R2));
        Observer.Expect('R', '3/ABC/false/111');
        Observer.Expect('R2', '3/ABC/false/111');
        Observer.Expect('new', '3/ABC/false/111');
        Observer.Expect('R300', '3/ABC/false/111');
        Observer.Expect('R300.R2', '3/ABC/false/111');
        Observer.Verify();
    end;

    [Test]
    procedure Two_OtherField()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.FilterGroup(256); R.SetRange("No.", 'A');
        R2.FilterGroup(256); R2.SetRange(Info, 'i');
        Observer.Observe('R', Lib.S(R));
        Observer.Observe('R2', Lib.S(R2));
        Observer.Observe('new', Lib.Fresh());
        Observer.Expect('R', '3/ABC/false/111');
        Observer.Expect('R2', '3/ABC/false/111');
        Observer.Expect('new', '3/ABC/false/111');
        Observer.Verify();
    end;

    [Test]
    procedure SameVar_OtherField()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.FilterGroup(256); R.SetRange(Info, 'i');
        Observer.Observe('info', Lib.S(R));
        R.FilterGroup(256); R.SetRange("No.", 'A');
        Observer.Observe('both', Lib.S(R));
        R.FilterGroup(256); R.SetRange("No.");
        Observer.Observe('clrNo', Lib.S(R));
        Observer.Observe('new', Lib.Fresh());
        Observer.Expect('info', '3/ABC/false/111');
        Observer.Expect('both', '3/ABC/false/111');
        Observer.Expect('clrNo', '3/ABC/false/111');
        Observer.Expect('new', '3/ABC/false/111');
        Observer.Verify();
    end;

    [Test]
    procedure ClearVar()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.FilterGroup(256); R.SetRange("No.", 'A');
        Observer.Observe('R', Lib.S(R));
        Clear(R);
        Observer.Observe('cleared', Lib.S(R));
        Observer.Observe('new', Lib.Fresh());
        Observer.Expect('R', '3/ABC/false/111');
        Observer.Expect('cleared', '3/ABC/false/111');
        Observer.Expect('new', '3/ABC/false/111');
        Observer.Verify();
    end;

    [Test]
    procedure Reset()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.FilterGroup(256); R.SetRange("No.", 'A');
        Observer.Observe('R', Lib.S(R));
        R.Reset();
        Observer.Observe('reset', Lib.S(R));
        Observer.Observe('new', Lib.Fresh());
        Observer.Expect('R', '3/ABC/false/111');
        Observer.Expect('reset', '3/ABC/false/111');
        Observer.Expect('new', '3/ABC/false/111');
        Observer.Verify();
    end;

    [Test]
    procedure SetFilterThenRange()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.FilterGroup(256); R.SetFilter("No.", '>A');
        Observer.Observe('gt', Lib.S(R));
        R.FilterGroup(256); R.SetRange("No.", 'Z');
        Observer.Observe('Z', Lib.S(R));
        Observer.Observe('new', Lib.Fresh());
        Observer.Expect('gt', '3/ABC/false/111');
        Observer.Expect('Z', '3/ABC/false/111');
        Observer.Expect('new', '3/ABC/false/111');
        Observer.Verify();
    end;

    [Test]
    procedure WithLowGroups()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.SetFilter("No.", 'A|B');
        R.FilterGroup(256); R.SetRange("No.", 'B');
        Observer.Observe('and', Lib.S(R));
        R.FilterGroup(0); R.SetRange("No.");
        Observer.Observe('lowclr', Lib.S(R));
        Observer.Observe('new', Lib.Fresh());
        Observer.Expect('and', '2/AB/false/11');
        Observer.Expect('lowclr', '3/ABC/false/111');
        Observer.Expect('new', '3/ABC/false/111');
        Observer.Verify();
    end;

    [Test]
    procedure FreshLowFilterUnderHigh()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.FilterGroup(256); R.SetRange("No.", 'A');
        Observer.Observe('R', Lib.S(R));
        R2.FilterGroup(0); R2.SetRange("No.", 'B');
        Observer.Observe('R2', Lib.S(R2));
        R2.FilterGroup(0); R2.SetRange("No.");
        Observer.Observe('R2clr', Lib.S(R2));
        Observer.Observe('R.after', Lib.S(R));
        Observer.Observe('new', Lib.Fresh());
        Observer.Expect('R', '3/ABC/false/111');
        Observer.Expect('R2', '1/B/false/10');
        Observer.Expect('R2clr', '3/ABC/false/111');
        Observer.Expect('R.after', '3/ABC/false/111');
        Observer.Expect('new', '3/ABC/false/111');
        Observer.Verify();
    end;

    [Test]
    procedure Seq_65535()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC FGH Row";
    begin
        Lib.Seed();
        Observer.Observe('start', Lib.Fresh());
        R.FilterGroup(65535); R.SetRange("No.", 'B');
        Observer.Observe('B', Lib.S(R));
        Observer.Observe('min', Lib.Min(R));
        R.FilterGroup(0);
        Observer.Observe('B.g0', Lib.S(R));
        Observer.Observe('B.new', Lib.Fresh());
        R.FilterGroup(65535); R.SetRange("No.", 'C');
        Observer.Observe('C', Lib.S(R));
        Observer.Observe('C.min', Lib.Min(R));
        Observer.Observe('C.new', Lib.Fresh());
        R.FilterGroup(65535); R.SetRange("No.");
        Observer.Observe('clr', Lib.S(R));
        Observer.Observe('clr.new', Lib.Fresh());
        R.FilterGroup(65535); R.SetRange("No.", 'A');
        Observer.Observe('A', Lib.S(R));
        Observer.Observe('A.new', Lib.Fresh());
        Expected2(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure Seq_65537()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC FGH Row";
    begin
        Lib.Seed();
        Observer.Observe('start', Lib.Fresh());
        R.FilterGroup(65537); R.SetRange("No.", 'B');
        Observer.Observe('B', Lib.S(R));
        Observer.Observe('min', Lib.Min(R));
        R.FilterGroup(0);
        Observer.Observe('B.g0', Lib.S(R));
        Observer.Observe('B.new', Lib.Fresh());
        R.FilterGroup(65537); R.SetRange("No.", 'C');
        Observer.Observe('C', Lib.S(R));
        Observer.Observe('C.min', Lib.Min(R));
        Observer.Observe('C.new', Lib.Fresh());
        R.FilterGroup(65537); R.SetRange("No.");
        Observer.Observe('clr', Lib.S(R));
        Observer.Observe('clr.new', Lib.Fresh());
        R.FilterGroup(65537); R.SetRange("No.", 'A');
        Observer.Observe('A', Lib.S(R));
        Observer.Observe('A.new', Lib.Fresh());
        Expected2(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure Seq_131073()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC FGH Row";
    begin
        Lib.Seed();
        Observer.Observe('start', Lib.Fresh());
        R.FilterGroup(131073); R.SetRange("No.", 'B');
        Observer.Observe('B', Lib.S(R));
        Observer.Observe('min', Lib.Min(R));
        R.FilterGroup(0);
        Observer.Observe('B.g0', Lib.S(R));
        Observer.Observe('B.new', Lib.Fresh());
        R.FilterGroup(131073); R.SetRange("No.", 'C');
        Observer.Observe('C', Lib.S(R));
        Observer.Observe('C.min', Lib.Min(R));
        Observer.Observe('C.new', Lib.Fresh());
        R.FilterGroup(131073); R.SetRange("No.");
        Observer.Observe('clr', Lib.S(R));
        Observer.Observe('clr.new', Lib.Fresh());
        R.FilterGroup(131073); R.SetRange("No.", 'A');
        Observer.Observe('A', Lib.S(R));
        Observer.Observe('A.new', Lib.Fresh());
        Expected2(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure Seq_2147483647()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC FGH Row";
    begin
        Lib.Seed();
        Observer.Observe('start', Lib.Fresh());
        R.FilterGroup(2147483647); R.SetRange("No.", 'B');
        Observer.Observe('B', Lib.S(R));
        Observer.Observe('min', Lib.Min(R));
        R.FilterGroup(0);
        Observer.Observe('B.g0', Lib.S(R));
        Observer.Observe('B.new', Lib.Fresh());
        R.FilterGroup(2147483647); R.SetRange("No.", 'C');
        Observer.Observe('C', Lib.S(R));
        Observer.Observe('C.min', Lib.Min(R));
        Observer.Observe('C.new', Lib.Fresh());
        R.FilterGroup(2147483647); R.SetRange("No.");
        Observer.Observe('clr', Lib.S(R));
        Observer.Observe('clr.new', Lib.Fresh());
        R.FilterGroup(2147483647); R.SetRange("No.", 'A');
        Observer.Observe('A', Lib.S(R));
        Observer.Observe('A.new', Lib.Fresh());
        Expected2(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure Seq_Minus3()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC FGH Row";
    begin
        Lib.Seed();
        Observer.Observe('start', Lib.Fresh());
        R.FilterGroup(-3); R.SetRange("No.", 'B');
        Observer.Observe('B', Lib.S(R));
        Observer.Observe('min', Lib.Min(R));
        R.FilterGroup(0);
        Observer.Observe('B.g0', Lib.S(R));
        Observer.Observe('B.new', Lib.Fresh());
        R.FilterGroup(-3); R.SetRange("No.", 'C');
        Observer.Observe('C', Lib.S(R));
        Observer.Observe('C.min', Lib.Min(R));
        Observer.Observe('C.new', Lib.Fresh());
        R.FilterGroup(-3); R.SetRange("No.");
        Observer.Observe('clr', Lib.S(R));
        Observer.Observe('clr.new', Lib.Fresh());
        R.FilterGroup(-3); R.SetRange("No.", 'A');
        Observer.Observe('A', Lib.S(R));
        Observer.Observe('A.new', Lib.Fresh());
        Expected1(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure Seq_Minus65536()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC FGH Row";
    begin
        Lib.Seed();
        Observer.Observe('start', Lib.Fresh());
        R.FilterGroup(-65536); R.SetRange("No.", 'B');
        Observer.Observe('B', Lib.S(R));
        Observer.Observe('min', Lib.Min(R));
        R.FilterGroup(0);
        Observer.Observe('B.g0', Lib.S(R));
        Observer.Observe('B.new', Lib.Fresh());
        R.FilterGroup(-65536); R.SetRange("No.", 'C');
        Observer.Observe('C', Lib.S(R));
        Observer.Observe('C.min', Lib.Min(R));
        Observer.Observe('C.new', Lib.Fresh());
        R.FilterGroup(-65536); R.SetRange("No.");
        Observer.Observe('clr', Lib.S(R));
        Observer.Observe('clr.new', Lib.Fresh());
        R.FilterGroup(-65536); R.SetRange("No.", 'A');
        Observer.Observe('A', Lib.S(R));
        Observer.Observe('A.new', Lib.Fresh());
        Expected1(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure Seq_Minus2147483647()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC FGH Row";
    begin
        Lib.Seed();
        Observer.Observe('start', Lib.Fresh());
        R.FilterGroup(-2147483647); R.SetRange("No.", 'B');
        Observer.Observe('B', Lib.S(R));
        Observer.Observe('min', Lib.Min(R));
        R.FilterGroup(0);
        Observer.Observe('B.g0', Lib.S(R));
        Observer.Observe('B.new', Lib.Fresh());
        R.FilterGroup(-2147483647); R.SetRange("No.", 'C');
        Observer.Observe('C', Lib.S(R));
        Observer.Observe('C.min', Lib.Min(R));
        Observer.Observe('C.new', Lib.Fresh());
        R.FilterGroup(-2147483647); R.SetRange("No.");
        Observer.Observe('clr', Lib.S(R));
        Observer.Observe('clr.new', Lib.Fresh());
        R.FilterGroup(-2147483647); R.SetRange("No.", 'A');
        Observer.Observe('A', Lib.S(R));
        Observer.Observe('A.new', Lib.Fresh());
        Expected1(Observer);
        Observer.Verify();
    end;

    local procedure Expected1(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Expect('start', '3/ABC/false/111');
        Observer.Expect('B', '1/B/false/10');
        Observer.Expect('min', 'B');
        Observer.Expect('B.g0', '1/B/false/10');
        Observer.Expect('B.new', '3/ABC/false/111');
        Observer.Expect('C', '1/C/false/100');
        Observer.Expect('C.min', 'C');
        Observer.Expect('C.new', '3/ABC/false/111');
        Observer.Expect('clr', '3/ABC/false/111');
        Observer.Expect('clr.new', '3/ABC/false/111');
        Observer.Expect('A', '1/A/false/1');
        Observer.Expect('A.new', '3/ABC/false/111');
    end;

    local procedure Expected2(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Expect('start', '3/ABC/false/111');
        Observer.Expect('B', '3/ABC/false/111');
        Observer.Expect('min', 'error');
        Observer.Expect('B.g0', '3/ABC/false/111');
        Observer.Expect('B.new', '3/ABC/false/111');
        Observer.Expect('C', '3/ABC/false/111');
        Observer.Expect('C.min', 'error');
        Observer.Expect('C.new', '3/ABC/false/111');
        Observer.Expect('clr', '3/ABC/false/111');
        Observer.Expect('clr.new', '3/ABC/false/111');
        Observer.Expect('A', '3/ABC/false/111');
        Observer.Expect('A.new', '3/ABC/false/111');
    end;

    local procedure Expected3(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Expect('infos', 'xxx');
    end;

    local procedure Expected4(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Expect('B', '3/ABC/false/111');
        Observer.Expect('infos', 'xxx');
    end;

    local procedure Expected5(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Expect('infos', '---');
    end;

    local procedure Expected6(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Expect('B', '3/ABC/false/111');
        Observer.Expect('infos', '---');
    end;
}

codeunit 83475 "REC FGH Earlier Calls"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Lib: Codeunit "REC FGH Lib";

    [Test]
    procedure Prior_None()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.FilterGroup(256); R.SetRange("No.", 'B');
        Observer.Observe('B', Lib.S(R));
        Observer.Observe('B.new', Lib.Fresh());
        R.FilterGroup(256); R.SetRange("No.", 'C');
        Observer.Observe('C', Lib.S(R));
        Observer.Observe('C.new', Lib.Fresh());
        Expected1(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure Prior_CountSameVar()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC FGH Row";
    begin
        Lib.Seed();
        Observer.Observe('pre', Format(R.Count()));
        R.FilterGroup(256); R.SetRange("No.", 'B');
        Observer.Observe('B', Lib.S(R));
        Observer.Observe('B.new', Lib.Fresh());
        R.FilterGroup(256); R.SetRange("No.", 'C');
        Observer.Observe('C', Lib.S(R));
        Observer.Observe('C.new', Lib.Fresh());
        Observer.Expect('pre', '3');
        Observer.Expect('B', '3/ABC/false/111');
        Observer.Expect('B.new', '3/ABC/false/111');
        Observer.Expect('C', '3/ABC/false/111');
        Observer.Expect('C.new', '3/ABC/false/111');
        Observer.Verify();
    end;

    [Test]
    procedure Prior_CountOtherCodeunit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC FGH Row";
    begin
        Lib.Seed();
        Observer.Observe('pre', Lib.Fresh());
        R.FilterGroup(256); R.SetRange("No.", 'B');
        Observer.Observe('B', Lib.S(R));
        Observer.Observe('B.new', Lib.Fresh());
        R.FilterGroup(256); R.SetRange("No.", 'C');
        Observer.Observe('C', Lib.S(R));
        Observer.Observe('C.new', Lib.Fresh());
        Observer.Expect('pre', '3/ABC/false/111');
        Observer.Expect('B', '3/ABC/false/111');
        Observer.Expect('B.new', '3/ABC/false/111');
        Observer.Expect('C', '3/ABC/false/111');
        Observer.Expect('C.new', '3/ABC/false/111');
        Observer.Verify();
    end;

    [Test]
    procedure Prior_Low0ReadKeep()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R2.FilterGroup(0); R2.SetRange("No.", 'A');
        Observer.Observe('pre', Lib.S(R2));
        R.FilterGroup(256); R.SetRange("No.", 'B');
        Observer.Observe('B', Lib.S(R));
        Observer.Observe('B.new', Lib.Fresh());
        R.FilterGroup(256); R.SetRange("No.", 'C');
        Observer.Observe('C', Lib.S(R));
        Observer.Observe('C.new', Lib.Fresh());
        Expected2(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure Prior_Low0ReadClear()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R2.FilterGroup(0); R2.SetRange("No.", 'A');
        Observer.Observe('pre', Lib.S(R2));
        R2.FilterGroup(0); R2.SetRange("No.");
        R.FilterGroup(256); R.SetRange("No.", 'B');
        Observer.Observe('B', Lib.S(R));
        Observer.Observe('B.new', Lib.Fresh());
        R.FilterGroup(256); R.SetRange("No.", 'C');
        Observer.Observe('C', Lib.S(R));
        Observer.Observe('C.new', Lib.Fresh());
        Expected2(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure Prior_Low5ReadKeep()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R2.FilterGroup(5); R2.SetRange("No.", 'A');
        Observer.Observe('pre', Lib.S(R2));
        R.FilterGroup(256); R.SetRange("No.", 'B');
        Observer.Observe('B', Lib.S(R));
        Observer.Observe('B.new', Lib.Fresh());
        R.FilterGroup(256); R.SetRange("No.", 'C');
        Observer.Observe('C', Lib.S(R));
        Observer.Observe('C.new', Lib.Fresh());
        Expected2(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure Prior_Low5ReadClear()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R2.FilterGroup(5); R2.SetRange("No.", 'A');
        Observer.Observe('pre', Lib.S(R2));
        R2.FilterGroup(5); R2.SetRange("No.");
        R.FilterGroup(256); R.SetRange("No.", 'B');
        Observer.Observe('B', Lib.S(R));
        Observer.Observe('B.new', Lib.Fresh());
        R.FilterGroup(256); R.SetRange("No.", 'C');
        Observer.Observe('C', Lib.S(R));
        Observer.Observe('C.new', Lib.Fresh());
        Expected2(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure Prior_Low5WriteClearNoRead()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R2.FilterGroup(5); R2.SetRange("No.", 'A');
        R2.FilterGroup(5); R2.SetRange("No.");
        R.FilterGroup(256); R.SetRange("No.", 'B');
        Observer.Observe('B', Lib.S(R));
        Observer.Observe('B.new', Lib.Fresh());
        R.FilterGroup(256); R.SetRange("No.", 'C');
        Observer.Observe('C', Lib.S(R));
        Observer.Observe('C.new', Lib.Fresh());
        Expected1(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure Prior_Low5ClearOnly()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R2.FilterGroup(5); R2.SetRange("No.");
        R.FilterGroup(256); R.SetRange("No.", 'B');
        Observer.Observe('B', Lib.S(R));
        Observer.Observe('B.new', Lib.Fresh());
        R.FilterGroup(256); R.SetRange("No.", 'C');
        Observer.Observe('C', Lib.S(R));
        Observer.Observe('C.new', Lib.Fresh());
        Expected1(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure Prior_Low0ClearOnly()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R2.FilterGroup(0); R2.SetRange("No.");
        R.FilterGroup(256); R.SetRange("No.", 'B');
        Observer.Observe('B', Lib.S(R));
        Observer.Observe('B.new', Lib.Fresh());
        R.FilterGroup(256); R.SetRange("No.", 'C');
        Observer.Observe('C', Lib.S(R));
        Observer.Observe('C.new', Lib.Fresh());
        Expected1(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure Prior_HighClearFirst()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R2.FilterGroup(256); R2.SetRange("No.");
        R.FilterGroup(256); R.SetRange("No.", 'B');
        Observer.Observe('B', Lib.S(R));
        Observer.Observe('B.new', Lib.Fresh());
        R.FilterGroup(256); R.SetRange("No.", 'C');
        Observer.Observe('C', Lib.S(R));
        Observer.Observe('C.new', Lib.Fresh());
        Expected1(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure Prior_LowClearSameVar()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.FilterGroup(5); R.SetRange("No.", 'A');
        R.FilterGroup(5); R.SetRange("No.");
        R.FilterGroup(256); R.SetRange("No.", 'B');
        Observer.Observe('B', Lib.S(R));
        Observer.Observe('B.new', Lib.Fresh());
        R.FilterGroup(256); R.SetRange("No.", 'C');
        Observer.Observe('C', Lib.S(R));
        Observer.Observe('C.new', Lib.Fresh());
        Expected1(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure Prior_LowClearOtherField()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R2.FilterGroup(5); R2.SetRange(Info, 'i'); R2.SetRange(Info);
        R.FilterGroup(256); R.SetRange("No.", 'B');
        Observer.Observe('B', Lib.S(R));
        Observer.Observe('B.new', Lib.Fresh());
        R.FilterGroup(256); R.SetRange("No.", 'C');
        Observer.Observe('C', Lib.S(R));
        Observer.Observe('C.new', Lib.Fresh());
        Expected1(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure Prior_None_255()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.FilterGroup(255); R.SetRange("No.", 'B');
        Observer.Observe('B', Lib.S(R));
        Observer.Observe('B.new', Lib.Fresh());
        R.FilterGroup(255); R.SetRange("No.", 'C');
        Observer.Observe('C', Lib.S(R));
        Observer.Observe('C.new', Lib.Fresh());
        Observer.Expect('B', '1/B/false/10');
        Observer.Expect('B.new', '3/ABC/false/111');
        Observer.Expect('C', '1/C/false/100');
        Observer.Expect('C.new', '3/ABC/false/111');
        Observer.Verify();
    end;

    [Test]
    procedure Prior_Low5ReadClear_255()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R2.FilterGroup(5); R2.SetRange("No.", 'A');
        Observer.Observe('pre', Lib.S(R2));
        R2.FilterGroup(5); R2.SetRange("No.");
        R.FilterGroup(255); R.SetRange("No.", 'B');
        Observer.Observe('B', Lib.S(R));
        Observer.Observe('B.new', Lib.Fresh());
        R.FilterGroup(255); R.SetRange("No.", 'C');
        Observer.Observe('C', Lib.S(R));
        Observer.Observe('C.new', Lib.Fresh());
        Observer.Expect('pre', '1/A/false/1');
        Observer.Expect('B', '1/B/false/10');
        Observer.Expect('B.new', '3/ABC/false/111');
        Observer.Expect('C', '1/C/false/100');
        Observer.Expect('C.new', '3/ABC/false/111');
        Observer.Verify();
    end;

    [Test]
    procedure Asc_Clear_EveryGroup()
    var
        Observer: Codeunit "Probe Observer";
        V: Text;
    begin
        Lib.Seed();
        Lib.Probe(0, true, V);
        Observer.Observe('0', V);
        Lib.Probe(1, true, V);
        Observer.Observe('1', V);
        Lib.Probe(5, true, V);
        Observer.Observe('5', V);
        Lib.Probe(10, true, V);
        Observer.Observe('10', V);
        Lib.Probe(254, true, V);
        Observer.Observe('254', V);
        Lib.Probe(255, true, V);
        Observer.Observe('255', V);
        Lib.Probe(256, true, V);
        Observer.Observe('256', V);
        Lib.Probe(257, true, V);
        Observer.Observe('257', V);
        Lib.Probe(512, true, V);
        Observer.Observe('512', V);
        Lib.Probe(-1, true, V);
        Observer.Observe('m1', V);
        Lib.Probe(-2, true, V);
        Observer.Observe('m2', V);
        Lib.Probe(-256, true, V);
        Observer.Observe('m256', V);
        Lib.ClearGroup1();
        Observer.Expect('0', '1/A/false/1 No.: A');
        Observer.Expect('1', '1/A/false/1 No.: A');
        Observer.Expect('5', '1/A/false/1 No.: A');
        Observer.Expect('10', '1/A/false/1 No.: A');
        Observer.Expect('254', '1/A/false/1 No.: A');
        Observer.Expect('255', '1/A/false/1 No.: A');
        Observer.Expect('256', '3/ABC/false/111 ');
        Observer.Expect('257', '3/ABC/false/111 ');
        Observer.Expect('512', '3/ABC/false/111 ');
        Observer.Expect('m1', '1/A/false/1 No.: A');
        Observer.Expect('m2', '1/A/false/1 No.: A');
        Observer.Expect('m256', '1/A/false/1 No.: A');
        Observer.Verify();
    end;

    [Test]
    procedure Desc_Clear_EveryGroup()
    var
        Observer: Codeunit "Probe Observer";
        V: Text;
    begin
        Lib.Seed();
        Lib.Probe(-256, true, V);
        Observer.Observe('m256', V);
        Lib.Probe(-2, true, V);
        Observer.Observe('m2', V);
        Lib.Probe(-1, true, V);
        Observer.Observe('m1', V);
        Lib.Probe(512, true, V);
        Observer.Observe('512', V);
        Lib.Probe(257, true, V);
        Observer.Observe('257', V);
        Lib.Probe(256, true, V);
        Observer.Observe('256', V);
        Lib.Probe(255, true, V);
        Observer.Observe('255', V);
        Lib.Probe(254, true, V);
        Observer.Observe('254', V);
        Lib.Probe(10, true, V);
        Observer.Observe('10', V);
        Lib.Probe(5, true, V);
        Observer.Observe('5', V);
        Lib.Probe(1, true, V);
        Observer.Observe('1', V);
        Lib.Probe(0, true, V);
        Observer.Observe('0', V);
        Lib.ClearGroup1();
        Observer.Expect('m256', '1/A/false/1 No.: A');
        Observer.Expect('m2', '1/A/false/1 No.: A');
        Observer.Expect('m1', '1/A/false/1 No.: A');
        Observer.Expect('512', '3/ABC/false/111 ');
        Observer.Expect('257', '3/ABC/false/111 ');
        Observer.Expect('256', '3/ABC/false/111 ');
        Observer.Expect('255', '1/A/false/1 No.: A');
        Observer.Expect('254', '1/A/false/1 No.: A');
        Observer.Expect('10', '1/A/false/1 No.: A');
        Observer.Expect('5', '1/A/false/1 No.: A');
        Observer.Expect('1', '1/A/false/1 No.: A');
        Observer.Expect('0', '1/A/false/1 No.: A');
        Observer.Verify();
    end;

    [Test]
    procedure Global_Keep()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R2.FilterGroup(1); R2.SetRange("No.", 'A');
        Observer.Observe('start', Lib.Fresh());
        R.FilterGroup(256); R.SetRange("No.", 'B');
        Observer.Observe('B', Lib.S(R));
        Observer.Observe('min', Lib.Min(R));
        R.FilterGroup(0);
        Observer.Observe('B.g0', Lib.S(R));
        Observer.Observe('B.new', Lib.Fresh());
        R.FilterGroup(256); R.SetRange("No.", 'C');
        Observer.Observe('C', Lib.S(R));
        Observer.Observe('C.min', Lib.Min(R));
        Observer.Observe('C.new', Lib.Fresh());
        R.FilterGroup(256); R.SetRange("No.");
        Observer.Observe('clr', Lib.S(R));
        Observer.Observe('clr.new', Lib.Fresh());
        R.FilterGroup(256); R.SetRange("No.", 'A');
        Observer.Observe('A', Lib.S(R));
        Observer.Observe('A.new', Lib.Fresh());
        Lib.ClearGroup1();
        Expected3(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure Global_Clear()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R2.FilterGroup(1); R2.SetRange("No.", 'A');
        Observer.Observe('pre', Lib.Fresh());
        R2.FilterGroup(1); R2.SetRange("No.");
        Observer.Observe('start', Lib.Fresh());
        R.FilterGroup(256); R.SetRange("No.", 'B');
        Observer.Observe('B', Lib.S(R));
        Observer.Observe('min', Lib.Min(R));
        R.FilterGroup(0);
        Observer.Observe('B.g0', Lib.S(R));
        Observer.Observe('B.new', Lib.Fresh());
        R.FilterGroup(256); R.SetRange("No.", 'C');
        Observer.Observe('C', Lib.S(R));
        Observer.Observe('C.min', Lib.Min(R));
        Observer.Observe('C.new', Lib.Fresh());
        R.FilterGroup(256); R.SetRange("No.");
        Observer.Observe('clr', Lib.S(R));
        Observer.Observe('clr.new', Lib.Fresh());
        R.FilterGroup(256); R.SetRange("No.", 'A');
        Observer.Observe('A', Lib.S(R));
        Observer.Observe('A.new', Lib.Fresh());
        Lib.ClearGroup1();
        Observer.Expect('pre', '1/A/false/1');
        Observer.Expect('start', '3/ABC/false/111');
        Observer.Expect('B', '3/ABC/false/111');
        Observer.Expect('min', 'error');
        Observer.Expect('B.g0', '3/ABC/false/111');
        Observer.Expect('B.new', '3/ABC/false/111');
        Observer.Expect('C', '3/ABC/false/111');
        Observer.Expect('C.min', 'error');
        Observer.Expect('C.new', '3/ABC/false/111');
        Observer.Expect('clr', '3/ABC/false/111');
        Observer.Expect('clr.new', '3/ABC/false/111');
        Observer.Expect('A', '3/ABC/false/111');
        Observer.Expect('A.new', '3/ABC/false/111');
        Observer.Verify();
    end;

    [Test]
    procedure Global_SameVar()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.FilterGroup(1); R.SetRange("No.", 'A');
        Observer.Observe('start', Lib.Fresh());
        R.FilterGroup(256); R.SetRange("No.", 'B');
        Observer.Observe('B', Lib.S(R));
        Observer.Observe('min', Lib.Min(R));
        R.FilterGroup(0);
        Observer.Observe('B.g0', Lib.S(R));
        Observer.Observe('B.new', Lib.Fresh());
        R.FilterGroup(256); R.SetRange("No.", 'C');
        Observer.Observe('C', Lib.S(R));
        Observer.Observe('C.min', Lib.Min(R));
        Observer.Observe('C.new', Lib.Fresh());
        R.FilterGroup(256); R.SetRange("No.");
        Observer.Observe('clr', Lib.S(R));
        Observer.Observe('clr.new', Lib.Fresh());
        R.FilterGroup(256); R.SetRange("No.", 'A');
        Observer.Observe('A', Lib.S(R));
        Observer.Observe('A.new', Lib.Fresh());
        Lib.ClearGroup1();
        Expected3(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure Global_SetAfter()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.FilterGroup(256); R.SetRange("No.", 'B');
        Observer.Observe('B', Lib.S(R));
        R2.FilterGroup(1); R2.SetRange("No.", 'A');
        Observer.Observe('R', Lib.S(R));
        Observer.Observe('new', Lib.Fresh());
        R2.FilterGroup(1); R2.SetRange("No.");
        Observer.Observe('R.clr', Lib.S(R));
        Observer.Observe('new.clr', Lib.Fresh());
        Lib.ClearGroup1();
        Observer.Expect('B', '3/ABC/false/111');
        Observer.Expect('R', '1/A/false/1');
        Observer.Expect('new', '1/A/false/1');
        Observer.Expect('R.clr', '3/ABC/false/111');
        Observer.Expect('new.clr', '3/ABC/false/111');
        Observer.Verify();
    end;

    [Test]
    procedure Global_Keep_255()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R2.FilterGroup(1); R2.SetRange("No.", 'A');
        Observer.Observe('start', Lib.Fresh());
        R.FilterGroup(255); R.SetRange("No.", 'B');
        Observer.Observe('B', Lib.S(R));
        Observer.Observe('min', Lib.Min(R));
        R.FilterGroup(0);
        Observer.Observe('B.g0', Lib.S(R));
        Observer.Observe('B.new', Lib.Fresh());
        R.FilterGroup(255); R.SetRange("No.", 'C');
        Observer.Observe('C', Lib.S(R));
        Observer.Observe('C.min', Lib.Min(R));
        Observer.Observe('C.new', Lib.Fresh());
        R.FilterGroup(255); R.SetRange("No.");
        Observer.Observe('clr', Lib.S(R));
        Observer.Observe('clr.new', Lib.Fresh());
        R.FilterGroup(255); R.SetRange("No.", 'A');
        Observer.Observe('A', Lib.S(R));
        Observer.Observe('A.new', Lib.Fresh());
        Lib.ClearGroup1();
        Observer.Expect('start', '1/A/false/1');
        Observer.Expect('B', '0/-/true/0');
        Observer.Expect('min', 'error');
        Observer.Expect('B.g0', '0/-/true/0');
        Observer.Expect('B.new', '1/A/false/1');
        Observer.Expect('C', '0/-/true/0');
        Observer.Expect('C.min', 'error');
        Observer.Expect('C.new', '1/A/false/1');
        Observer.Expect('clr', '1/A/false/1');
        Observer.Expect('clr.new', '1/A/false/1');
        Observer.Expect('A', '1/A/false/1');
        Observer.Expect('A.new', '1/A/false/1');
        Observer.Verify();
    end;

    [Test]
    procedure Global_ModifyAll()
    var
        Observer: Codeunit "Probe Observer";
        R, R2, R3: Record "REC FGH Row";
    begin
        Lib.Seed();
        R2.FilterGroup(1); R2.SetRange("No.", 'A');
        R.FilterGroup(256); R.SetRange("No.", 'B');
        R.ModifyAll(Info, 'x');
        R2.FilterGroup(1); R2.SetRange("No.");
        Observer.Observe('infos', Lib.Infos(R3));
        Lib.ClearGroup1();
        Observer.Expect('infos', 'xik');
        Observer.Verify();
    end;

    [Test]
    procedure Global_DeleteAll()
    var
        Observer: Codeunit "Probe Observer";
        R, R2, R3: Record "REC FGH Row";
    begin
        Lib.Seed();
        R2.FilterGroup(1); R2.SetRange("No.", 'A');
        R.FilterGroup(256); R.SetRange("No.", 'B');
        R.DeleteAll();
        R2.FilterGroup(1); R2.SetRange("No.");
        Observer.Observe('infos', Lib.Infos(R3));
        Lib.ClearGroup1();
        Observer.Expect('infos', '-ik');
        Observer.Verify();
    end;

    local procedure Expected1(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Expect('B', '3/ABC/false/111');
        Observer.Expect('B.new', '3/ABC/false/111');
        Observer.Expect('C', '3/ABC/false/111');
        Observer.Expect('C.new', '3/ABC/false/111');
    end;

    local procedure Expected2(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Expect('pre', '1/A/false/1');
        Observer.Expect('B', '3/ABC/false/111');
        Observer.Expect('B.new', '3/ABC/false/111');
        Observer.Expect('C', '3/ABC/false/111');
        Observer.Expect('C.new', '3/ABC/false/111');
    end;

    local procedure Expected3(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Expect('start', '1/A/false/1');
        Observer.Expect('B', '1/A/false/1');
        Observer.Expect('min', 'A');
        Observer.Expect('B.g0', '1/A/false/1');
        Observer.Expect('B.new', '1/A/false/1');
        Observer.Expect('C', '1/A/false/1');
        Observer.Expect('C.min', 'A');
        Observer.Expect('C.new', '1/A/false/1');
        Observer.Expect('clr', '1/A/false/1');
        Observer.Expect('clr.new', '1/A/false/1');
        Observer.Expect('A', '1/A/false/1');
        Observer.Expect('A.new', '1/A/false/1');
    end;
}

codeunit 83478 "REC FGH Filter Copies"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Lib: Codeunit "REC FGH Lib";

    [Test]
    procedure CopyFilter_IntoGroup10()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.SetRange(Info, 'i');
        R2.FilterGroup(10);
        R.CopyFilter(Info, R2.Info);
        Observer.Observe('target', Lib.State(R2));
        R2.FilterGroup(0);
        Observer.Observe('g0', Lib.State(R2));
        Expected1(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure CopyFilter_IntoGroup255()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.SetRange(Info, 'i');
        R2.FilterGroup(255);
        R.CopyFilter(Info, R2.Info);
        Observer.Observe('target', Lib.State(R2));
        R2.FilterGroup(0);
        Observer.Observe('g0', Lib.State(R2));
        Expected2(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure CopyFilter_IntoGroup256()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.SetRange(Info, 'i');
        R2.FilterGroup(256);
        R.CopyFilter(Info, R2.Info);
        Observer.Observe('target', Lib.State(R2));
        R2.FilterGroup(0);
        Observer.Observe('g0', Lib.State(R2));
        Expected3(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure CopyFilter_IntoGroup300()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.SetRange(Info, 'i');
        R2.FilterGroup(300);
        R.CopyFilter(Info, R2.Info);
        Observer.Observe('target', Lib.State(R2));
        R2.FilterGroup(0);
        Observer.Observe('g0', Lib.State(R2));
        Observer.Expect('target', 'group 300, rows 3, filters []');
        Observer.Expect('g0', 'group 0, rows 3, filters []');
        Observer.Verify();
    end;

    [Test]
    procedure CopyFilter_IntoGroup256_FilteredTarget()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.SetRange(Info, 'i');
        R2.SetRange(Info, 'k');
        R2.FilterGroup(256);
        R.CopyFilter(Info, R2.Info);
        Observer.Observe('target', Lib.State(R2));
        R2.FilterGroup(0);
        Observer.Observe('g0', Lib.State(R2));
        Observer.Expect('target', 'group 256, rows 1, filters []');
        Observer.Expect('g0', 'group 0, rows 1, filters [Info: k]');
        Observer.Verify();
    end;

    [Test]
    procedure CopyFilter_FromGroup256_FilteredTarget()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.FilterGroup(256);
        R.SetRange(Info, 'i');
        R2.SetRange(Info, 'k');
        R.CopyFilter(Info, R2.Info);
        Observer.Observe('target', Lib.State(R2));
        R2.FilterGroup(0);
        Observer.Observe('g0', Lib.State(R2));
        Observer.Expect('target', 'group 0, rows 3, filters []');
        Observer.Expect('g0', 'group 0, rows 3, filters []');
        Observer.Verify();
    end;

    [Test]
    procedure CopyFilters_Group1_IntoGroup0()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.FilterGroup(1);
        R.SetRange(Info, 'i');
        R2.FilterGroup(0);
        R2.CopyFilters(R);
        Observer.Observe('target', Lib.State(R2));
        R2.FilterGroup(0);
        Observer.Observe('g0', Lib.State(R2));
        Lib.ClearGroup1();
        Observer.Expect('target', 'group 1, rows 2, filters [Info: i]');
        Observer.Expect('g0', 'group 0, rows 2, filters []');
        Observer.Verify();
    end;

    [Test]
    procedure CopyFilters_Group2_IntoGroup0()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.FilterGroup(2);
        R.SetRange(Info, 'i');
        R2.FilterGroup(0);
        R2.CopyFilters(R);
        Observer.Observe('target', Lib.State(R2));
        R2.FilterGroup(0);
        Observer.Observe('g0', Lib.State(R2));
        Observer.Expect('target', 'group 2, rows 2, filters [Info: i]');
        Observer.Expect('g0', 'group 0, rows 2, filters []');
        Observer.Verify();
    end;

    [Test]
    procedure CopyFilters_Group10_IntoGroup0()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.FilterGroup(10);
        R.SetRange(Info, 'i');
        R2.FilterGroup(0);
        R2.CopyFilters(R);
        Observer.Observe('target', Lib.State(R2));
        R2.FilterGroup(0);
        Observer.Observe('g0', Lib.State(R2));
        Expected1(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure CopyFilters_Group255_IntoGroup0()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.FilterGroup(255);
        R.SetRange(Info, 'i');
        R2.FilterGroup(0);
        R2.CopyFilters(R);
        Observer.Observe('target', Lib.State(R2));
        R2.FilterGroup(0);
        Observer.Observe('g0', Lib.State(R2));
        Expected2(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure CopyFilters_Group256_IntoGroup0()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.FilterGroup(256);
        R.SetRange(Info, 'i');
        R2.FilterGroup(0);
        R2.CopyFilters(R);
        Observer.Observe('target', Lib.State(R2));
        R2.FilterGroup(0);
        Observer.Observe('g0', Lib.State(R2));
        Expected3(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure CopyFilters_Group0_IntoGroup10()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.FilterGroup(0);
        R.SetRange(Info, 'i');
        R2.FilterGroup(10);
        R2.CopyFilters(R);
        Observer.Observe('target', Lib.State(R2));
        R2.FilterGroup(0);
        Observer.Observe('g0', Lib.State(R2));
        Expected4(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure CopyFilters_Group0_IntoGroup256()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.FilterGroup(0);
        R.SetRange(Info, 'i');
        R2.FilterGroup(256);
        R2.CopyFilters(R);
        Observer.Observe('target', Lib.State(R2));
        R2.FilterGroup(0);
        Observer.Observe('g0', Lib.State(R2));
        Expected4(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure CopyFilters_Group10_IntoGroup20()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.FilterGroup(10);
        R.SetRange(Info, 'i');
        R2.FilterGroup(20);
        R2.CopyFilters(R);
        Observer.Observe('target', Lib.State(R2));
        R2.FilterGroup(0);
        Observer.Observe('g0', Lib.State(R2));
        Expected1(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure CopyFilters_Group256_IntoGroup10()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.FilterGroup(256);
        R.SetRange(Info, 'i');
        R2.FilterGroup(10);
        R2.CopyFilters(R);
        Observer.Observe('target', Lib.State(R2));
        R2.FilterGroup(0);
        Observer.Observe('g0', Lib.State(R2));
        Expected3(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure CopyFilters_Group10_IntoGroup256()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.FilterGroup(10);
        R.SetRange(Info, 'i');
        R2.FilterGroup(256);
        R2.CopyFilters(R);
        Observer.Observe('target', Lib.State(R2));
        R2.FilterGroup(0);
        Observer.Observe('g0', Lib.State(R2));
        Expected1(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure CopyFilters_Group256_IntoGroup300()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.FilterGroup(256);
        R.SetRange(Info, 'i');
        R2.FilterGroup(300);
        R2.CopyFilters(R);
        Observer.Observe('target', Lib.State(R2));
        R2.FilterGroup(0);
        Observer.Observe('g0', Lib.State(R2));
        Expected3(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure CopyFilters_GroupMinus1_IntoGroup0()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.FilterGroup(-1);
        R.SetRange(Info, 'i');
        R2.FilterGroup(0);
        R2.CopyFilters(R);
        Observer.Observe('target', Lib.State(R2));
        R2.FilterGroup(0);
        Observer.Observe('g0', Lib.State(R2));
        Observer.Expect('target', 'group -1, rows 2, filters [Info: i]');
        Observer.Expect('g0', 'group 0, rows 2, filters []');
        Observer.Verify();
    end;

    [Test]
    procedure CopyFilters_UnfilteredGroup10_IntoGroup0()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.SetRange(Info, 'i');
        R.FilterGroup(10);
        R2.CopyFilters(R);
        Observer.Observe('target', Lib.State(R2));
        R2.FilterGroup(0);
        Observer.Observe('g0', Lib.State(R2));
        Observer.Expect('target', 'group 10, rows 2, filters []');
        Observer.Expect('g0', 'group 0, rows 2, filters [Info: i]');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_FromGroup256()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "REC FGH Row";
    begin
        Lib.Seed();
        R.FilterGroup(256);
        R.SetRange(Info, 'i');
        R2.Copy(R);
        Observer.Observe('target', Lib.State(R2));
        R2.FilterGroup(0);
        Observer.Observe('g0', Lib.State(R2));
        Expected3(Observer);
        Observer.Verify();
    end;

    local procedure Expected1(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Expect('target', 'group 10, rows 2, filters [Info: i]');
        Observer.Expect('g0', 'group 0, rows 2, filters []');
    end;

    local procedure Expected2(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Expect('target', 'group 255, rows 2, filters [Info: i]');
        Observer.Expect('g0', 'group 0, rows 2, filters []');
    end;

    local procedure Expected3(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Expect('target', 'group 256, rows 3, filters []');
        Observer.Expect('g0', 'group 0, rows 3, filters []');
    end;

    local procedure Expected4(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Expect('target', 'group 0, rows 2, filters [Info: i]');
        Observer.Expect('g0', 'group 0, rows 2, filters [Info: i]');
    end;
}
