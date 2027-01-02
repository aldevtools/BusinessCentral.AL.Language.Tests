// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/option/option-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); the OVM Cell objects (OVMCell*.al)
// Probe (al-runner issues 11408 and 11444): what a subscriber whose `var` Option parameter has no members sees, by the
// variable handed to the publisher: record fields with captions (own OptionCaption, and set by a table extension `modify`)
// through `var` and by-value parameters, array elements, named-return and temporary record fields, memberless variables
// holding a number outside the list, an error after the subscriber wrote, and a table procedure as the caller.
// MP publishes `var Value: Option`, WP publishes `var Value: Option First,Second,Third`.
codeunit 89113 "OVM Cell Place Tests"
{
    Subtype = Test;

    var
        GRow: Record "OVM Cell Row";
        GTemp: Record "OVM Cell Row" temporary;

    [Test]
    procedure CaptionFields_Local_MemberlessPublisher()
    var
        Observer: Codeunit "Probe Observer";
        MP: Codeunit "OVM Cell MP";
        WP: Codeunit "OVM Cell WP";
        Seen: Text;
        Row: Record "OVM Cell Row";
        ByV: Text;
    begin
        Clear(Seen);
        Row.OptCap := Row.OptCap::Second;
        Via2MP(Row.OptCap, 0, Seen);
        Observer.Observe('local.OptCap via2 m0', Seen + ' after=' + Format(Row.OptCap) + '/' + Format(Row.OptCap, 0, 2));
        Clear(Seen);
        Row.OptCap := Row.OptCap::Second;
        Via2MP(Row.OptCap, 2, Seen);
        Observer.Observe('local.OptCap via2 m2', Seen + ' after=' + Format(Row.OptCap) + '/' + Format(Row.OptCap, 0, 2));
        Clear(Seen);
        Row.OptCap := Row.OptCap::Second;
        ByV := ViaByMP(Row.OptCap, 2, Seen);
        Observer.Observe('local.OptCap byvalue m2', Seen + ' inner=' + ByV + ' after=' + Format(Row.OptCap) + '/' + Format(Row.OptCap, 0, 2));
        Clear(Seen);
        Row.SameCap := Row.SameCap::Second;
        Via1MP(Row.SameCap, 2, Seen);
        Observer.Observe('local.SameCap via1 m2', Seen + ' after=' + Format(Row.SameCap) + '/' + Format(Row.SameCap, 0, 2));
        Clear(Seen);
        Row.ModCap := Row.ModCap::Second;
        MP.E1(Row.ModCap, 2, Seen);
        Observer.Observe('local.ModCap direct m2', Seen + ' after=' + Format(Row.ModCap) + '/' + Format(Row.ModCap, 0, 2));
        Clear(Seen);
        Row.ModCap := Row.ModCap::Second;
        Via1MP(Row.ModCap, 2, Seen);
        Observer.Observe('local.ModCap via1 m2', Seen + ' after=' + Format(Row.ModCap) + '/' + Format(Row.ModCap, 0, 2));
        Observer.Expect('local.OptCap via2 m0', 'A[Two/1] after=Two/1');
        Observer.Expect('local.OptCap via2 m2', 'A[Two/1] after=Three/2');
        Observer.Expect('local.OptCap byvalue m2', 'A[Second/1] inner=Third/2 after=Two/1');
        Observer.Expect('local.SameCap via1 m2', 'A[Second/1] after=Third/2');
        Observer.Expect('local.ModCap direct m2', 'A[Two/1] after=Three/2');
        Observer.Expect('local.ModCap via1 m2', 'A[Two/1] after=Three/2');
        Observer.Verify();
    end;

    [Test]
    procedure CaptionFields_Global_MemberlessPublisher()
    var
        Observer: Codeunit "Probe Observer";
        MP: Codeunit "OVM Cell MP";
        WP: Codeunit "OVM Cell WP";
        Seen: Text;
        Row: Record "OVM Cell Row";
        ByV: Text;
    begin
        Clear(Seen);
        GRow.OptCap := GRow.OptCap::Second;
        Via1MP(GRow.OptCap, 2, Seen);
        Observer.Observe('global.OptCap via1 m2', Seen + ' after=' + Format(GRow.OptCap) + '/' + Format(GRow.OptCap, 0, 2));
        Clear(Seen);
        GRow.OptCap := GRow.OptCap::Second;
        MP.E1(GRow.OptCap, 2, Seen);
        Observer.Observe('global.OptCap direct m2', Seen + ' after=' + Format(GRow.OptCap) + '/' + Format(GRow.OptCap, 0, 2));
        Clear(Seen);
        GRow.ModCap := GRow.ModCap::Second;
        Via1MP(GRow.ModCap, 2, Seen);
        Observer.Observe('global.ModCap via1 m2', Seen + ' after=' + Format(GRow.ModCap) + '/' + Format(GRow.ModCap, 0, 2));
        Observer.Expect('global.OptCap via1 m2', 'A[Two/1] after=Three/2');
        Observer.Expect('global.OptCap direct m2', 'A[Two/1] after=Three/2');
        Observer.Expect('global.ModCap via1 m2', 'A[Two/1] after=Three/2');
        Observer.Verify();
    end;

    [Test]
    procedure CaptionFields_NumberOutsideTheMembers_MemberlessPublisher()
    var
        Observer: Codeunit "Probe Observer";
        Seen: Text;
        Row: Record "OVM Cell Row";
    begin
        Row.OptCap := Row.OptCap::Second;
        Via1MP(Row.OptCap, 7, Seen);
        Observer.Observe('local.OptCap via1 m7', Seen + ' after=' + Format(Row.OptCap) + '/' + Format(Row.OptCap, 0, 2));
        Clear(Seen);
        GRow.OptCap := GRow.OptCap::Second;
        Via1MP(GRow.OptCap, 7, Seen);
        Observer.Observe('global.OptCap via1 m7', Seen + ' after=' + Format(GRow.OptCap) + '/' + Format(GRow.OptCap, 0, 2));
        Clear(Seen);
        Row.OptCap := Row.OptCap::Second;
        HandRowMP(Row, 7, Seen);
        Observer.Observe('var record.OptCap m7', Seen + ' after=' + Format(Row.OptCap) + '/' + Format(Row.OptCap, 0, 2));
        Observer.Expect('local.OptCap via1 m7', 'A[Two/1] after=7/7');
        Observer.Expect('global.OptCap via1 m7', 'A[Two/1] after=7/7');
        Observer.Expect('var record.OptCap m7', 'A[Two/1] after=7/7');
        Observer.Verify();
    end;

    [Test]
    procedure Places_MemberlessPublisher()
    var
        Observer: Codeunit "Probe Observer";
        MP: Codeunit "OVM Cell MP";
        WP: Codeunit "OVM Cell WP";
        Seen: Text;
        A: array[2] of Option First,Second,Third;
        Inner: Text;
        Ret: Record "OVM Cell Row";
    begin
        Clear(Seen);
        A[2] := A[2]::Second;
        ElemMP(A, 0, Seen);
        Observer.Observe('var-array element m0', Seen + ' after=' + Format(A[2]) + '/' + Format(A[2], 0, 2));
        Clear(Seen);
        Ret := GetRowMP(0, Seen, Inner);
        Observer.Observe('named-return record field m0', Seen + ' inner=' + Inner + ' returned=' + Format(Ret.Opt) + '/' + Format(Ret.Opt, 0, 2));
        Clear(Seen);
        GTemp.Opt := GTemp.Opt::Second;
        Via1MP(GTemp.Opt, 0, Seen);
        Observer.Observe('global temp field via1 m0', Seen + ' after=' + Format(GTemp.Opt) + '/' + Format(GTemp.Opt, 0, 2));
        Clear(Seen);
        GTemp.Opt := GTemp.Opt::Second;
        MP.E1(GTemp.Opt, 0, Seen);
        Observer.Observe('global temp field direct m0', Seen + ' after=' + Format(GTemp.Opt) + '/' + Format(GTemp.Opt, 0, 2));
        Clear(Seen);
        A[2] := A[2]::Second;
        ElemMP(A, 2, Seen);
        Observer.Observe('var-array element m2', Seen + ' after=' + Format(A[2]) + '/' + Format(A[2], 0, 2));
        Clear(Seen);
        Ret := GetRowMP(2, Seen, Inner);
        Observer.Observe('named-return record field m2', Seen + ' inner=' + Inner + ' returned=' + Format(Ret.Opt) + '/' + Format(Ret.Opt, 0, 2));
        Clear(Seen);
        GTemp.Opt := GTemp.Opt::Second;
        Via1MP(GTemp.Opt, 2, Seen);
        Observer.Observe('global temp field via1 m2', Seen + ' after=' + Format(GTemp.Opt) + '/' + Format(GTemp.Opt, 0, 2));
        Clear(Seen);
        GTemp.Opt := GTemp.Opt::Second;
        MP.E1(GTemp.Opt, 2, Seen);
        Observer.Observe('global temp field direct m2', Seen + ' after=' + Format(GTemp.Opt) + '/' + Format(GTemp.Opt, 0, 2));
        Clear(Seen);
        A[2] := A[2]::Second;
        ElemMP(A, 7, Seen);
        Observer.Observe('var-array element m7', Seen + ' after=' + Format(A[2]) + '/' + Format(A[2], 0, 2));
        Clear(Seen);
        Ret := GetRowMP(7, Seen, Inner);
        Observer.Observe('named-return record field m7', Seen + ' inner=' + Inner + ' returned=' + Format(Ret.Opt) + '/' + Format(Ret.Opt, 0, 2));
        Clear(Seen);
        GTemp.Opt := GTemp.Opt::Second;
        Via1MP(GTemp.Opt, 7, Seen);
        Observer.Observe('global temp field via1 m7', Seen + ' after=' + Format(GTemp.Opt) + '/' + Format(GTemp.Opt, 0, 2));
        Clear(Seen);
        GTemp.Opt := GTemp.Opt::Second;
        MP.E1(GTemp.Opt, 7, Seen);
        Observer.Observe('global temp field direct m7', Seen + ' after=' + Format(GTemp.Opt) + '/' + Format(GTemp.Opt, 0, 2));
        Clear(Seen);
        A[2] := A[2]::Second;
        ElemMP(A, -1, Seen);
        Observer.Observe('var-array element m-1', Seen + ' after=' + Format(A[2]) + '/' + Format(A[2], 0, 2));
        Clear(Seen);
        Ret := GetRowMP(-1, Seen, Inner);
        Observer.Observe('named-return record field m-1', Seen + ' inner=' + Inner + ' returned=' + Format(Ret.Opt) + '/' + Format(Ret.Opt, 0, 2));
        Clear(Seen);
        GTemp.Opt := GTemp.Opt::Second;
        Via1MP(GTemp.Opt, -1, Seen);
        Observer.Observe('global temp field via1 m-1', Seen + ' after=' + Format(GTemp.Opt) + '/' + Format(GTemp.Opt, 0, 2));
        Clear(Seen);
        GTemp.Opt := GTemp.Opt::Second;
        MP.E1(GTemp.Opt, -1, Seen);
        Observer.Observe('global temp field direct m-1', Seen + ' after=' + Format(GTemp.Opt) + '/' + Format(GTemp.Opt, 0, 2));
        Observer.Expect('var-array element m0', 'A[Second/1] after=Second/1');
        Observer.Expect('named-return record field m0', 'A[Second/1] inner=Second/1 returned=Second/1');
        Observer.Expect('global temp field via1 m0', 'A[Second/1] after=Second/1');
        Observer.Expect('global temp field direct m0', 'A[Second/1] after=Second/1');
        Observer.Expect('var-array element m2', 'A[Second/1] after=Third/2');
        Observer.Expect('named-return record field m2', 'A[Second/1] inner=Third/2 returned=Third/2');
        Observer.Expect('global temp field via1 m2', 'A[Second/1] after=Third/2');
        Observer.Expect('global temp field direct m2', 'A[Second/1] after=Third/2');
        Observer.Expect('var-array element m7', 'A[Second/1] after=7/7');
        Observer.Expect('named-return record field m7', 'A[Second/1] inner=7/7 returned=7/7');
        Observer.Expect('global temp field via1 m7', 'A[Second/1] after=7/7');
        Observer.Expect('global temp field direct m7', 'A[Second/1] after=7/7');
        Observer.Expect('var-array element m-1', 'A[Second/1] after=-1/-1');
        Observer.Expect('named-return record field m-1', 'A[Second/1] inner=-1/-1 returned=-1/-1');
        Observer.Expect('global temp field via1 m-1', 'A[Second/1] after=-1/-1');
        Observer.Expect('global temp field direct m-1', 'A[Second/1] after=-1/-1');
        Observer.Verify();
    end;

    [Test]
    procedure MemberlessVariableAndHop_MemberlessPublisher()
    var
        Observer: Codeunit "Probe Observer";
        MP: Codeunit "OVM Cell MP";
        WP: Codeunit "OVM Cell WP";
        Seen: Text;
        M: Option;
        Row: Record "OVM Cell Row";
        V: Option First,Second,Third;
    begin
        Clear(Seen);
        M := 1;
        Via1MP(M, 0, Seen);
        Observer.Observe('MP memberless-local=1 hop m0', Seen + ' after=' + Format(M) + '/' + Format(M, 0, 2));
        Clear(Seen);
        M := 1;
        Via1MP(M, 2, Seen);
        Observer.Observe('MP memberless-local=1 hop m2', Seen + ' after=' + Format(M) + '/' + Format(M, 0, 2));
        Clear(Seen);
        M := 1;
        Via1MP(M, 7, Seen);
        Observer.Observe('MP memberless-local=1 hop m7', Seen + ' after=' + Format(M) + '/' + Format(M, 0, 2));
        Clear(Seen);
        M := 7;
        Via1MP(M, 0, Seen);
        Observer.Observe('MP memberless-local=7 hop m0', Seen + ' after=' + Format(M) + '/' + Format(M, 0, 2));
        Clear(Seen);
        M := 7;
        Via1MP(M, 2, Seen);
        Observer.Observe('MP memberless-local=7 hop m2', Seen + ' after=' + Format(M) + '/' + Format(M, 0, 2));
        Clear(Seen);
        M := 7;
        Via1MP(M, 7, Seen);
        Observer.Observe('MP memberless-local=7 hop m7', Seen + ' after=' + Format(M) + '/' + Format(M, 0, 2));
        Clear(Seen);
        M := -1;
        Via1MP(M, 0, Seen);
        Observer.Observe('MP memberless-local=-1 hop m0', Seen + ' after=' + Format(M) + '/' + Format(M, 0, 2));
        Clear(Seen);
        M := -1;
        Via1MP(M, 2, Seen);
        Observer.Observe('MP memberless-local=-1 hop m2', Seen + ' after=' + Format(M) + '/' + Format(M, 0, 2));
        Clear(Seen);
        M := -1;
        Via1MP(M, 7, Seen);
        Observer.Observe('MP memberless-local=-1 hop m7', Seen + ' after=' + Format(M) + '/' + Format(M, 0, 2));
        Clear(Seen);
        GRow.Opt := GRow.Opt::Second;
        Via1MP(GRow.Opt, 7, Seen);
        Observer.Observe('MP global field hop m7', Seen + ' after=' + Format(GRow.Opt) + '/' + Format(GRow.Opt, 0, 2));
        Clear(Seen);
        GRow.SameCap := GRow.SameCap::Second;
        Via1MP(GRow.SameCap, 7, Seen);
        Observer.Observe('MP same-caption field hop m7', Seen + ' after=' + Format(GRow.SameCap) + '/' + Format(GRow.SameCap, 0, 2));
        Clear(Seen);
        GRow.Opt := GRow.Opt::Second;
        Via1MP(GRow.Opt, -1, Seen);
        Observer.Observe('MP global field hop m-1', Seen + ' after=' + Format(GRow.Opt) + '/' + Format(GRow.Opt, 0, 2));
        Clear(Seen);
        GRow.SameCap := GRow.SameCap::Second;
        Via1MP(GRow.SameCap, -1, Seen);
        Observer.Observe('MP same-caption field hop m-1', Seen + ' after=' + Format(GRow.SameCap) + '/' + Format(GRow.SameCap, 0, 2));
        Clear(Seen);
        M := 1;
        asserterror Via1MP(M, 90, Seen);
        Observer.Observe('MP memberless-local hop error-after-write', Seen + ' err=' + GetLastErrorText() + ' after=' + Format(M) + '/' + Format(M, 0, 2));
        Clear(Seen);
        GRow.Opt := GRow.Opt::Second;
        asserterror Via1MP(GRow.Opt, 90, Seen);
        Observer.Observe('MP global field hop error-after-write', Seen + ' err=' + GetLastErrorText() + ' after=' + Format(GRow.Opt) + '/' + Format(GRow.Opt, 0, 2));
        Clear(Seen);
        Row.SameCap := Row.SameCap::Second;
        asserterror Via1MP(Row.SameCap, 90, Seen);
        Observer.Observe('MP same-caption field hop error-after-write', Seen + ' err=' + GetLastErrorText() + ' after=' + Format(Row.SameCap) + '/' + Format(Row.SameCap, 0, 2));
        Clear(Seen);
        V := V::Second;
        asserterror MP.E1(V, 90, Seen);
        Observer.Observe('MP local direct error-after-write', Seen + ' err=' + GetLastErrorText() + ' after=' + Format(V) + '/' + Format(V, 0, 2));
        Observer.Expect('MP memberless-local=1 hop m0', 'A[Second/1] after=1/1');
        Observer.Expect('MP memberless-local=1 hop m2', 'A[Second/1] after=2/2');
        Observer.Expect('MP memberless-local=1 hop m7', 'A[Second/1] after=7/7');
        Observer.Expect('MP memberless-local=7 hop m0', 'A[7/7] after=7/7');
        Observer.Expect('MP memberless-local=7 hop m2', 'A[7/7] after=2/2');
        Observer.Expect('MP memberless-local=7 hop m7', 'A[7/7] after=7/7');
        Observer.Expect('MP memberless-local=-1 hop m0', 'A[-1/-1] after=-1/-1');
        Observer.Expect('MP memberless-local=-1 hop m2', 'A[-1/-1] after=2/2');
        Observer.Expect('MP memberless-local=-1 hop m7', 'A[-1/-1] after=7/7');
        Observer.Expect('MP global field hop m7', 'A[Second/1] after=7/7');
        Observer.Expect('MP same-caption field hop m7', 'A[Second/1] after=7/7');
        Observer.Expect('MP global field hop m-1', 'A[Second/1] after=-1/-1');
        Observer.Expect('MP same-caption field hop m-1', 'A[Second/1] after=-1/-1');
        Observer.Expect('MP memberless-local hop error-after-write', 'A[Second/1] err=boom after=2/2');
        Observer.Expect('MP global field hop error-after-write', 'A[Second/1] err=boom after=Third/2');
        Observer.Expect('MP same-caption field hop error-after-write', 'A[Second/1] err=boom after=Third/2');
        Observer.Expect('MP local direct error-after-write', 'A[Second/1] err=boom after=Third/2');
        Observer.Verify();
    end;

    [Test]
    procedure CaptionFields_Local_WithMembersPublisher()
    var
        Observer: Codeunit "Probe Observer";
        MP: Codeunit "OVM Cell MP";
        WP: Codeunit "OVM Cell WP";
        Seen: Text;
        Row: Record "OVM Cell Row";
        ByV: Text;
    begin
        Clear(Seen);
        Row.OptCap := Row.OptCap::Second;
        Via2WP(Row.OptCap, 0, Seen);
        Observer.Observe('local.OptCap via2 m0', Seen + ' after=' + Format(Row.OptCap) + '/' + Format(Row.OptCap, 0, 2));
        Clear(Seen);
        Row.OptCap := Row.OptCap::Second;
        Via2WP(Row.OptCap, 2, Seen);
        Observer.Observe('local.OptCap via2 m2', Seen + ' after=' + Format(Row.OptCap) + '/' + Format(Row.OptCap, 0, 2));
        Clear(Seen);
        Row.OptCap := Row.OptCap::Second;
        ByV := ViaByWP(Row.OptCap, 2, Seen);
        Observer.Observe('local.OptCap byvalue m2', Seen + ' inner=' + ByV + ' after=' + Format(Row.OptCap) + '/' + Format(Row.OptCap, 0, 2));
        Clear(Seen);
        Row.SameCap := Row.SameCap::Second;
        Via1WP(Row.SameCap, 2, Seen);
        Observer.Observe('local.SameCap via1 m2', Seen + ' after=' + Format(Row.SameCap) + '/' + Format(Row.SameCap, 0, 2));
        Clear(Seen);
        Row.ModCap := Row.ModCap::Second;
        WP.E1(Row.ModCap, 2, Seen);
        Observer.Observe('local.ModCap direct m2', Seen + ' after=' + Format(Row.ModCap) + '/' + Format(Row.ModCap, 0, 2));
        Clear(Seen);
        Row.ModCap := Row.ModCap::Second;
        Via1WP(Row.ModCap, 2, Seen);
        Observer.Observe('local.ModCap via1 m2', Seen + ' after=' + Format(Row.ModCap) + '/' + Format(Row.ModCap, 0, 2));
        Observer.Expect('local.OptCap via2 m0', 'A[Two/1] after=Two/1');
        Observer.Expect('local.OptCap via2 m2', 'A[Two/1] after=Three/2');
        Observer.Expect('local.OptCap byvalue m2', 'A[Second/1] inner=Third/2 after=Two/1');
        Observer.Expect('local.SameCap via1 m2', 'A[Second/1] after=Third/2');
        Observer.Expect('local.ModCap direct m2', 'A[Two/1] after=Three/2');
        Observer.Expect('local.ModCap via1 m2', 'A[Two/1] after=Three/2');
        Observer.Verify();
    end;

    [Test]
    procedure CaptionFields_Global_WithMembersPublisher()
    var
        Observer: Codeunit "Probe Observer";
        MP: Codeunit "OVM Cell MP";
        WP: Codeunit "OVM Cell WP";
        Seen: Text;
        Row: Record "OVM Cell Row";
        ByV: Text;
    begin
        Clear(Seen);
        GRow.OptCap := GRow.OptCap::Second;
        Via1WP(GRow.OptCap, 2, Seen);
        Observer.Observe('global.OptCap via1 m2', Seen + ' after=' + Format(GRow.OptCap) + '/' + Format(GRow.OptCap, 0, 2));
        Clear(Seen);
        GRow.OptCap := GRow.OptCap::Second;
        WP.E1(GRow.OptCap, 2, Seen);
        Observer.Observe('global.OptCap direct m2', Seen + ' after=' + Format(GRow.OptCap) + '/' + Format(GRow.OptCap, 0, 2));
        Clear(Seen);
        GRow.ModCap := GRow.ModCap::Second;
        Via1WP(GRow.ModCap, 2, Seen);
        Observer.Observe('global.ModCap via1 m2', Seen + ' after=' + Format(GRow.ModCap) + '/' + Format(GRow.ModCap, 0, 2));
        Observer.Expect('global.OptCap via1 m2', 'A[Two/1] after=Three/2');
        Observer.Expect('global.OptCap direct m2', 'A[Two/1] after=Three/2');
        Observer.Expect('global.ModCap via1 m2', 'A[Two/1] after=Three/2');
        Observer.Verify();
    end;

    [Test]
    procedure Places_WithMembersPublisher()
    var
        Observer: Codeunit "Probe Observer";
        MP: Codeunit "OVM Cell MP";
        WP: Codeunit "OVM Cell WP";
        Seen: Text;
        A: array[2] of Option First,Second,Third;
        Inner: Text;
        Ret: Record "OVM Cell Row";
    begin
        Clear(Seen);
        A[2] := A[2]::Second;
        ElemWP(A, 0, Seen);
        Observer.Observe('var-array element m0', Seen + ' after=' + Format(A[2]) + '/' + Format(A[2], 0, 2));
        Clear(Seen);
        Ret := GetRowWP(0, Seen, Inner);
        Observer.Observe('named-return record field m0', Seen + ' inner=' + Inner + ' returned=' + Format(Ret.Opt) + '/' + Format(Ret.Opt, 0, 2));
        Clear(Seen);
        GTemp.Opt := GTemp.Opt::Second;
        Via1WP(GTemp.Opt, 0, Seen);
        Observer.Observe('global temp field via1 m0', Seen + ' after=' + Format(GTemp.Opt) + '/' + Format(GTemp.Opt, 0, 2));
        Clear(Seen);
        GTemp.Opt := GTemp.Opt::Second;
        WP.E1(GTemp.Opt, 0, Seen);
        Observer.Observe('global temp field direct m0', Seen + ' after=' + Format(GTemp.Opt) + '/' + Format(GTemp.Opt, 0, 2));
        Clear(Seen);
        A[2] := A[2]::Second;
        ElemWP(A, 2, Seen);
        Observer.Observe('var-array element m2', Seen + ' after=' + Format(A[2]) + '/' + Format(A[2], 0, 2));
        Clear(Seen);
        Ret := GetRowWP(2, Seen, Inner);
        Observer.Observe('named-return record field m2', Seen + ' inner=' + Inner + ' returned=' + Format(Ret.Opt) + '/' + Format(Ret.Opt, 0, 2));
        Clear(Seen);
        GTemp.Opt := GTemp.Opt::Second;
        Via1WP(GTemp.Opt, 2, Seen);
        Observer.Observe('global temp field via1 m2', Seen + ' after=' + Format(GTemp.Opt) + '/' + Format(GTemp.Opt, 0, 2));
        Clear(Seen);
        GTemp.Opt := GTemp.Opt::Second;
        WP.E1(GTemp.Opt, 2, Seen);
        Observer.Observe('global temp field direct m2', Seen + ' after=' + Format(GTemp.Opt) + '/' + Format(GTemp.Opt, 0, 2));
        Clear(Seen);
        A[2] := A[2]::Second;
        ElemWP(A, 7, Seen);
        Observer.Observe('var-array element m7', Seen + ' after=' + Format(A[2]) + '/' + Format(A[2], 0, 2));
        Clear(Seen);
        Ret := GetRowWP(7, Seen, Inner);
        Observer.Observe('named-return record field m7', Seen + ' inner=' + Inner + ' returned=' + Format(Ret.Opt) + '/' + Format(Ret.Opt, 0, 2));
        Clear(Seen);
        GTemp.Opt := GTemp.Opt::Second;
        Via1WP(GTemp.Opt, 7, Seen);
        Observer.Observe('global temp field via1 m7', Seen + ' after=' + Format(GTemp.Opt) + '/' + Format(GTemp.Opt, 0, 2));
        Clear(Seen);
        GTemp.Opt := GTemp.Opt::Second;
        WP.E1(GTemp.Opt, 7, Seen);
        Observer.Observe('global temp field direct m7', Seen + ' after=' + Format(GTemp.Opt) + '/' + Format(GTemp.Opt, 0, 2));
        Clear(Seen);
        A[2] := A[2]::Second;
        ElemWP(A, -1, Seen);
        Observer.Observe('var-array element m-1', Seen + ' after=' + Format(A[2]) + '/' + Format(A[2], 0, 2));
        Clear(Seen);
        Ret := GetRowWP(-1, Seen, Inner);
        Observer.Observe('named-return record field m-1', Seen + ' inner=' + Inner + ' returned=' + Format(Ret.Opt) + '/' + Format(Ret.Opt, 0, 2));
        Clear(Seen);
        GTemp.Opt := GTemp.Opt::Second;
        Via1WP(GTemp.Opt, -1, Seen);
        Observer.Observe('global temp field via1 m-1', Seen + ' after=' + Format(GTemp.Opt) + '/' + Format(GTemp.Opt, 0, 2));
        Clear(Seen);
        GTemp.Opt := GTemp.Opt::Second;
        WP.E1(GTemp.Opt, -1, Seen);
        Observer.Observe('global temp field direct m-1', Seen + ' after=' + Format(GTemp.Opt) + '/' + Format(GTemp.Opt, 0, 2));
        Observer.Expect('var-array element m0', 'A[Second/1] after=Second/1');
        Observer.Expect('named-return record field m0', 'A[Second/1] inner=Second/1 returned=Second/1');
        Observer.Expect('global temp field via1 m0', 'A[Second/1] after=Second/1');
        Observer.Expect('global temp field direct m0', 'A[Second/1] after=Second/1');
        Observer.Expect('var-array element m2', 'A[Second/1] after=Third/2');
        Observer.Expect('named-return record field m2', 'A[Second/1] inner=Third/2 returned=Third/2');
        Observer.Expect('global temp field via1 m2', 'A[Second/1] after=Third/2');
        Observer.Expect('global temp field direct m2', 'A[Second/1] after=Third/2');
        Observer.Expect('var-array element m7', 'A[Second/1] after=7/7');
        Observer.Expect('named-return record field m7', 'A[Second/1] inner=7/7 returned=7/7');
        Observer.Expect('global temp field via1 m7', 'A[Second/1] after=7/7');
        Observer.Expect('global temp field direct m7', 'A[Second/1] after=7/7');
        Observer.Expect('var-array element m-1', 'A[Second/1] after=-1/-1');
        Observer.Expect('named-return record field m-1', 'A[Second/1] inner=-1/-1 returned=-1/-1');
        Observer.Expect('global temp field via1 m-1', 'A[Second/1] after=-1/-1');
        Observer.Expect('global temp field direct m-1', 'A[Second/1] after=-1/-1');
        Observer.Verify();
    end;

    [Test]
    procedure MemberlessVariableAndHop_WithMembersPublisher()
    var
        Observer: Codeunit "Probe Observer";
        MP: Codeunit "OVM Cell MP";
        WP: Codeunit "OVM Cell WP";
        Seen: Text;
        M: Option;
        Row: Record "OVM Cell Row";
        V: Option First,Second,Third;
    begin
        Clear(Seen);
        M := 1;
        Via1WP(M, 0, Seen);
        Observer.Observe('WP memberless-local=1 hop m0', Seen + ' after=' + Format(M) + '/' + Format(M, 0, 2));
        Clear(Seen);
        M := 1;
        Via1WP(M, 2, Seen);
        Observer.Observe('WP memberless-local=1 hop m2', Seen + ' after=' + Format(M) + '/' + Format(M, 0, 2));
        Clear(Seen);
        M := 1;
        Via1WP(M, 7, Seen);
        Observer.Observe('WP memberless-local=1 hop m7', Seen + ' after=' + Format(M) + '/' + Format(M, 0, 2));
        Clear(Seen);
        M := 7;
        Via1WP(M, 0, Seen);
        Observer.Observe('WP memberless-local=7 hop m0', Seen + ' after=' + Format(M) + '/' + Format(M, 0, 2));
        Clear(Seen);
        M := 7;
        Via1WP(M, 2, Seen);
        Observer.Observe('WP memberless-local=7 hop m2', Seen + ' after=' + Format(M) + '/' + Format(M, 0, 2));
        Clear(Seen);
        M := 7;
        Via1WP(M, 7, Seen);
        Observer.Observe('WP memberless-local=7 hop m7', Seen + ' after=' + Format(M) + '/' + Format(M, 0, 2));
        Clear(Seen);
        M := -1;
        Via1WP(M, 0, Seen);
        Observer.Observe('WP memberless-local=-1 hop m0', Seen + ' after=' + Format(M) + '/' + Format(M, 0, 2));
        Clear(Seen);
        M := -1;
        Via1WP(M, 2, Seen);
        Observer.Observe('WP memberless-local=-1 hop m2', Seen + ' after=' + Format(M) + '/' + Format(M, 0, 2));
        Clear(Seen);
        M := -1;
        Via1WP(M, 7, Seen);
        Observer.Observe('WP memberless-local=-1 hop m7', Seen + ' after=' + Format(M) + '/' + Format(M, 0, 2));
        Clear(Seen);
        GRow.Opt := GRow.Opt::Second;
        Via1WP(GRow.Opt, 7, Seen);
        Observer.Observe('WP global field hop m7', Seen + ' after=' + Format(GRow.Opt) + '/' + Format(GRow.Opt, 0, 2));
        Clear(Seen);
        GRow.SameCap := GRow.SameCap::Second;
        Via1WP(GRow.SameCap, 7, Seen);
        Observer.Observe('WP same-caption field hop m7', Seen + ' after=' + Format(GRow.SameCap) + '/' + Format(GRow.SameCap, 0, 2));
        Clear(Seen);
        GRow.Opt := GRow.Opt::Second;
        Via1WP(GRow.Opt, -1, Seen);
        Observer.Observe('WP global field hop m-1', Seen + ' after=' + Format(GRow.Opt) + '/' + Format(GRow.Opt, 0, 2));
        Clear(Seen);
        GRow.SameCap := GRow.SameCap::Second;
        Via1WP(GRow.SameCap, -1, Seen);
        Observer.Observe('WP same-caption field hop m-1', Seen + ' after=' + Format(GRow.SameCap) + '/' + Format(GRow.SameCap, 0, 2));
        Clear(Seen);
        M := 1;
        asserterror Via1WP(M, 90, Seen);
        Observer.Observe('WP memberless-local hop error-after-write', Seen + ' err=' + GetLastErrorText() + ' after=' + Format(M) + '/' + Format(M, 0, 2));
        Clear(Seen);
        GRow.Opt := GRow.Opt::Second;
        asserterror Via1WP(GRow.Opt, 90, Seen);
        Observer.Observe('WP global field hop error-after-write', Seen + ' err=' + GetLastErrorText() + ' after=' + Format(GRow.Opt) + '/' + Format(GRow.Opt, 0, 2));
        Clear(Seen);
        Row.SameCap := Row.SameCap::Second;
        asserterror Via1WP(Row.SameCap, 90, Seen);
        Observer.Observe('WP same-caption field hop error-after-write', Seen + ' err=' + GetLastErrorText() + ' after=' + Format(Row.SameCap) + '/' + Format(Row.SameCap, 0, 2));
        Clear(Seen);
        V := V::Second;
        asserterror WP.E1(V, 90, Seen);
        Observer.Observe('WP local direct error-after-write', Seen + ' err=' + GetLastErrorText() + ' after=' + Format(V) + '/' + Format(V, 0, 2));
        Observer.Expect('WP memberless-local=1 hop m0', 'A[Second/1] after=1/1');
        Observer.Expect('WP memberless-local=1 hop m2', 'A[Second/1] after=2/2');
        Observer.Expect('WP memberless-local=1 hop m7', 'A[Second/1] after=7/7');
        Observer.Expect('WP memberless-local=7 hop m0', 'A[7/7] after=7/7');
        Observer.Expect('WP memberless-local=7 hop m2', 'A[7/7] after=2/2');
        Observer.Expect('WP memberless-local=7 hop m7', 'A[7/7] after=7/7');
        Observer.Expect('WP memberless-local=-1 hop m0', 'A[-1/-1] after=-1/-1');
        Observer.Expect('WP memberless-local=-1 hop m2', 'A[-1/-1] after=2/2');
        Observer.Expect('WP memberless-local=-1 hop m7', 'A[-1/-1] after=7/7');
        Observer.Expect('WP global field hop m7', 'A[Second/1] after=7/7');
        Observer.Expect('WP same-caption field hop m7', 'A[Second/1] after=7/7');
        Observer.Expect('WP global field hop m-1', 'A[Second/1] after=-1/-1');
        Observer.Expect('WP same-caption field hop m-1', 'A[Second/1] after=-1/-1');
        Observer.Expect('WP memberless-local hop error-after-write', 'A[Second/1] err=boom after=2/2');
        Observer.Expect('WP global field hop error-after-write', 'A[Second/1] err=boom after=Third/2');
        Observer.Expect('WP same-caption field hop error-after-write', 'A[Second/1] err=boom after=Third/2');
        Observer.Expect('WP local direct error-after-write', 'A[Second/1] err=boom after=Third/2');
        Observer.Verify();
    end;

    [Test]
    procedure TableProcedureRaisesItsGlobal()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "OVM Cell Row";
    begin
        Observer.Observe('table global write 2', Row.RaiseGlobal(2));
        Observer.Expect('table global write 2', 'A[Second/1] after=Third/2');
        Observer.Verify();
    end;

    local procedure HandRowMP(var R: Record "OVM Cell Row"; Mode: Integer; var Seen: Text)
    var
        P: Codeunit "OVM Cell MP";
    begin
        P.E1(R.OptCap, Mode, Seen);
    end;

    local procedure Via1MP(var V: Option First,Second,Third; Mode: Integer; var Seen: Text)
    var
        P: Codeunit "OVM Cell MP";
    begin
        P.E1(V, Mode, Seen);
    end;

    local procedure Via2MP(var V: Option First,Second,Third; Mode: Integer; var Seen: Text)
    begin
        Via1MP(V, Mode, Seen);
    end;

    local procedure ViaByMP(V: Option First,Second,Third; Mode: Integer; var Seen: Text): Text
    var
        P: Codeunit "OVM Cell MP";
    begin
        P.E1(V, Mode, Seen);
        exit(Format(V) + '/' + Format(V, 0, 2));
    end;

    [Test]
    procedure HopNumberOutside_BusinessEventPublisher()
    var
        Observer: Codeunit "Probe Observer";
        Seen: Text;
        V: Option First,Second,Third;
    begin
        V := 7;
        ViaBusinessWP(V, 0, Seen);
        Observer.Observe('WP business event members-local=7 hop m0', Seen + ' after=' + Format(V) + '/' + Format(V, 0, 2));
        Observer.Expect('WP business event members-local=7 hop m0', 'A[7/7] after=7/7');
        Observer.Verify();
    end;

    local procedure ViaBusinessWP(var V: Option First,Second,Third; Mode: Integer; var Seen: Text)
    var
        P: Codeunit "OVM Cell WP";
    begin
        P.B1(V, Mode, Seen);
    end;

    local procedure Via1WP(var V: Option First,Second,Third; Mode: Integer; var Seen: Text)
    var
        P: Codeunit "OVM Cell WP";
    begin
        P.E1(V, Mode, Seen);
    end;

    local procedure Via2WP(var V: Option First,Second,Third; Mode: Integer; var Seen: Text)
    begin
        Via1WP(V, Mode, Seen);
    end;

    local procedure ViaByWP(V: Option First,Second,Third; Mode: Integer; var Seen: Text): Text
    var
        P: Codeunit "OVM Cell WP";
    begin
        P.E1(V, Mode, Seen);
        exit(Format(V) + '/' + Format(V, 0, 2));
    end;

    local procedure ElemMP(var A: array[2] of Option First,Second,Third; Mode: Integer; var Seen: Text)
    var
        P: Codeunit "OVM Cell MP";
    begin
        P.E1(A[2], Mode, Seen);
    end;

    local procedure GetRowMP(Mode: Integer; var Seen: Text; var Inner: Text) Res: Record "OVM Cell Row"
    var
        P: Codeunit "OVM Cell MP";
    begin
        Res.Opt := Res.Opt::Second;
        P.E1(Res.Opt, Mode, Seen);
        Inner := Format(Res.Opt) + '/' + Format(Res.Opt, 0, 2);
    end;

    local procedure ElemWP(var A: array[2] of Option First,Second,Third; Mode: Integer; var Seen: Text)
    var
        P: Codeunit "OVM Cell WP";
    begin
        P.E1(A[2], Mode, Seen);
    end;

    local procedure GetRowWP(Mode: Integer; var Seen: Text; var Inner: Text) Res: Record "OVM Cell Row"
    var
        P: Codeunit "OVM Cell WP";
    begin
        Res.Opt := Res.Opt::Second;
        P.E1(Res.Opt, Mode, Seen);
        Inner := Format(Res.Opt) + '/' + Format(Res.Opt, 0, 2);
    end;

}
