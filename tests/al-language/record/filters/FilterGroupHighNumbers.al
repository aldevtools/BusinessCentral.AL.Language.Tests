// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-filtergroup-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160, support app); own objects 83403-83404
// local object: own table with a FlowFilter and a FlowField.
// Probe: written against local BC 28.5 on Linux (standalone app); every literal asserted is what that tier produced.
// Facts: a filter set in a filter group of 256 or higher is not applied and not reported, while FilterGroup() returns the number.
// Groups 0 to 255 and the negative groups -1, -2 and -256 apply.
// Version differences: none measured (27 and 29 by the CI of the pull request).
// BC versions: 27+

table 83403 "BV2 FG Row"
{
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Info; Text[30]) { }
        field(3; Amt; Integer) { }
        field(4; "Info Filter"; Text[30]) { FieldClass = FlowFilter; }
        field(5; Matches; Integer) { FieldClass = FlowField; CalcFormula = count("BV2 FG Row" where(Info = field("Info Filter"))); }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

codeunit 83404 "BV2 Filter Groups"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Got: Text;

    [Test]
    procedure Group_0()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Init();
        Observer.Observe('g', Probe(0));
        Observer.Expect('g', 'grp=0 count=1 ids=A filters=[No.: A] filter=[A] has=Yes g0count=1 g0filters=[No.: A]');
        Observer.Verify();
    end;

    [Test]
    procedure Group_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Init();
        Observer.Observe('g', Probe(1));
        Observer.Expect('g', 'grp=1 count=1 ids=A filters=[No.: A] filter=[A] has=Yes g0count=1 g0filters=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Group_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Init();
        Observer.Observe('g', Probe(2));
        Observer.Expect('g', 'grp=2 count=1 ids=A filters=[No.: A] filter=[A] has=Yes g0count=1 g0filters=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Group_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Init();
        Observer.Observe('g', Probe(3));
        Observer.Expect('g', 'grp=3 count=1 ids=A filters=[No.: A] filter=[A] has=Yes g0count=1 g0filters=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Group_4()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Init();
        Observer.Observe('g', Probe(4));
        Observer.Expect('g', 'grp=4 count=1 ids=A filters=[No.: A] filter=[A] has=Yes g0count=1 g0filters=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Group_5()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Init();
        Observer.Observe('g', Probe(5));
        Observer.Expect('g', 'grp=5 count=1 ids=A filters=[No.: A] filter=[A] has=Yes g0count=1 g0filters=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Group_6()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Init();
        Observer.Observe('g', Probe(6));
        Observer.Expect('g', 'grp=6 count=1 ids=A filters=[No.: A] filter=[A] has=Yes g0count=1 g0filters=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Group_7()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Init();
        Observer.Observe('g', Probe(7));
        Observer.Expect('g', 'grp=7 count=1 ids=A filters=[No.: A] filter=[A] has=Yes g0count=1 g0filters=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Group_8()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Init();
        Observer.Observe('g', Probe(8));
        Observer.Expect('g', 'grp=8 count=1 ids=A filters=[No.: A] filter=[A] has=Yes g0count=1 g0filters=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Group_9()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Init();
        Observer.Observe('g', Probe(9));
        Observer.Expect('g', 'grp=9 count=1 ids=A filters=[No.: A] filter=[A] has=Yes g0count=1 g0filters=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Group_10()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Init();
        Observer.Observe('g', Probe(10));
        Observer.Expect('g', 'grp=10 count=1 ids=A filters=[No.: A] filter=[A] has=Yes g0count=1 g0filters=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Group_254()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Init();
        Observer.Observe('g', Probe(254));
        Observer.Expect('g', 'grp=254 count=1 ids=A filters=[No.: A] filter=[A] has=Yes g0count=1 g0filters=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Group_255()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Init();
        Observer.Observe('g', Probe(255));
        Observer.Expect('g', 'grp=255 count=1 ids=A filters=[No.: A] filter=[A] has=Yes g0count=1 g0filters=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Group_256()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Init();
        Observer.Observe('g', Probe(256));
        Observer.Expect('g', 'grp=256 count=3 ids=ABC filters=[] filter=[] has=No g0count=3 g0filters=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Group_257()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Init();
        Observer.Observe('g', Probe(257));
        Observer.Expect('g', 'grp=257 count=3 ids=ABC filters=[] filter=[] has=No g0count=3 g0filters=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Group_258()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Init();
        Observer.Observe('g', Probe(258));
        Observer.Expect('g', 'grp=258 count=3 ids=ABC filters=[] filter=[] has=No g0count=3 g0filters=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Group_265()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Init();
        Observer.Observe('g', Probe(265));
        Observer.Expect('g', 'grp=265 count=3 ids=ABC filters=[] filter=[] has=No g0count=3 g0filters=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Group_266()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Init();
        Observer.Observe('g', Probe(266));
        Observer.Expect('g', 'grp=266 count=3 ids=ABC filters=[] filter=[] has=No g0count=3 g0filters=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Group_511()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Init();
        Observer.Observe('g', Probe(511));
        Observer.Expect('g', 'grp=511 count=3 ids=ABC filters=[] filter=[] has=No g0count=3 g0filters=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Group_512()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Init();
        Observer.Observe('g', Probe(512));
        Observer.Expect('g', 'grp=512 count=3 ids=ABC filters=[] filter=[] has=No g0count=3 g0filters=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Group_1000()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Init();
        Observer.Observe('g', Probe(1000));
        Observer.Expect('g', 'grp=1000 count=3 ids=ABC filters=[] filter=[] has=No g0count=3 g0filters=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Group_65536()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Init();
        Observer.Observe('g', Probe(65536));
        Observer.Expect('g', 'grp=65536 count=3 ids=ABC filters=[] filter=[] has=No g0count=3 g0filters=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Group_Minus1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Init();
        Observer.Observe('g', Probe(-1));
        Observer.Expect('g', 'grp=-1 count=1 ids=A filters=[No.: A] filter=[A] has=Yes g0count=1 g0filters=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Group_Minus2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Init();
        Observer.Observe('g', Probe(-2));
        Observer.Expect('g', 'grp=-2 count=1 ids=A filters=[No.: A] filter=[A] has=Yes g0count=1 g0filters=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Group_Minus256()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Init();
        Observer.Observe('g', Probe(-256));
        Observer.Expect('g', 'grp=-256 count=1 ids=A filters=[No.: A] filter=[A] has=Yes g0count=1 g0filters=[]');
        Observer.Verify();
    end;

    [Test]
    procedure G256_Then_Group0()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "BV2 FG Row";
    begin
        Init();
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
        R, R2: Record "BV2 FG Row";
    begin
        Init();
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
        R, R2: Record "BV2 FG Row";
    begin
        Init();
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
        R, R2: Record "BV2 FG Row";
    begin
        Init();
        R.FilterGroup(256);
        R.SetRange("No.", 'A');
        Observer.Observe('find', Format(R.FindFirst()) + R."No.");
        Observer.Observe('last', Format(R.FindLast()) + R."No.");
        Observer.Observe('next', Ids(R));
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
        R, R2: Record "BV2 FG Row";
    begin
        Init();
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
        R, R2: Record "BV2 FG Row";
    begin
        Init();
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
        R, R2: Record "BV2 FG Row";
    begin
        Init();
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
        R, R2: Record "BV2 FG Row";
    begin
        Init();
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
        R, R2: Record "BV2 FG Row";
    begin
        Init();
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
        R, R2: Record "BV2 FG Row";
    begin
        Init();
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
        R, R2: Record "BV2 FG Row";
    begin
        Init();
        R.FilterGroup(256);
        R.SetRange("No.", 'A');
        asserterror Error('%1', R.GetRangeMin("No."));
        Observer.ObserveError('min');
        Observer.Expect('min|text', 'Specify a filter for the No. field in the BV2 FG Row table.');
        Observer.Expect('min|code', 'DB:NoFilter');
        Observer.Verify();
    end;

    [Test]
    procedure G256_CopyFilters()
    var
        Observer: Codeunit "Probe Observer";
        R, R2: Record "BV2 FG Row";
    begin
        Init();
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
        R, R2: Record "BV2 FG Row";
    begin
        Init();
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
        R, R2: Record "BV2 FG Row";
    begin
        Init();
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
        R, R2: Record "BV2 FG Row";
    begin
        Init();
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
        R, R2: Record "BV2 FG Row";
    begin
        Init();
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
        R, R2: Record "BV2 FG Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Init();
        RR.Open(Database::"BV2 FG Row");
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
        R, R2: Record "BV2 FG Row";
    begin
        Init();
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

    local procedure Init()
    var
        R: Record "BV2 FG Row";
    begin
        R.DeleteAll();
        R.Init(); R."No." := 'A'; R.Info := 'i'; R.Amt := 1; R.Insert();
        R.Init(); R."No." := 'B'; R.Info := 'i'; R.Amt := 10; R.Insert();
        R.Init(); R."No." := 'C'; R.Info := 'k'; R.Amt := 100; R.Insert();
    end;

    local procedure Ids(var R: Record "BV2 FG Row") S: Text
    begin
        if R.FindSet() then
            repeat
                S += R."No.";
            until R.Next() = 0;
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
        R: Record "BV2 FG Row";
    begin
        R.FilterGroup(G);
        Got += 'grp=' + Format(R.FilterGroup(), 0, 9);
        R.SetRange("No.", 'A');
        Got += ' count=' + Format(R.Count());
        Got += ' ids=' + Ids(R);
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
