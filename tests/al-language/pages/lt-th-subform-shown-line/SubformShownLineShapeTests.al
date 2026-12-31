// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpart/testpart-data-type
// Scope: in-scope
// Fixtures used: SubformShownLineShapeFixture.al and SubformShownLineShapeHosts.al (LT SL Shp *, 80850-80878)
// Probe for al-runner pull request 12651: the trace and shown line of a linked ListPart across row counts, part shapes,
// sibling parts, host shapes, a dirty host, host moves and part actions. The line key is "Line No." alone, so a host move
// compares the held line number with the lines of the new link. Held line numbers are 10 apart.
// Trace: R/C host OnAfterGetRecord/OnAfterGetCurrRecord (+ header), M host OnModifyRecord, F host OnFindRecord (+ Which),
//   r/c part, s/d second part, t third part (+ line), f FactBox, A/E action start and end, |n| shown line between two moves.
//   Consecutive rows of one trigger are one range: r10..200. "=>" is the shown line at the end of a step.
// Measured on BC 28.5 with the same objects in a standalone app.
// Held constant: Document page; OpenEdit; line key "Line No."; window of the test page; field() link (except Const_);
//   ascending; actions run from the host page (except ext and Part_).
// Not measured: rows below between 2 and 18; rows above between 22 and 39; a move back without a preceding action in the
//   row-count cells; an OnAfterGetRecord-only part with more than 20 rows above; a part action on a second part.

codeunit 80851 "LT SL Shape Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT SL Shp Log";

    // PK_/VW_aNN_bMM: NN lines above the held line, MM below. An action on the held line, then D2 and back.
    [Test] procedure PK_a00_b00()
    begin Assert.AreEqual('ACT RD1 A E RD1 RD1 CD1 r10 r10 c10 => 10 | on D2 5 | BACK RD1 CD1 r10 r10 c10 => 10', Rows(0, 0), 'key order, only line'); end;

    [Test] procedure PK_a01_b00()
    begin Assert.AreEqual('ACT RD1 A E RD1 RD1 CD1 r20..10 r20 r20 c20 => 20 | on D2 15 | BACK RD1 CD1 r20..10 r20 r20 c20 => 20', Rows(1, 0), 'key order, 1 above'); end;

    [Test] procedure PK_a19_b00()
    begin Assert.AreEqual('ACT RD1 A E RD1 RD1 CD1 r200..10 r200 r200 c200 => 200 | on D2 195 | BACK RD1 CD1 r200..10 r200 r200 c200 => 200', Rows(19, 0), 'key order, 19 above'); end;

    [Test] procedure PK_a20_b00()
    begin Assert.AreEqual('ACT RD1 A E RD1 RD1 CD1 r210..10 r210 r210 c210 => 210 | on D2 205 | BACK RD1 CD1 r210..10 r210 r210 c210 => 210', Rows(20, 0), 'key order, 20 above'); end;

    [Test] procedure PK_a21_b00()
    begin Assert.AreEqual('ACT RD1 A E RD1 RD1 CD1 r220..20 r220 r20..10 r220 r220 c220 => 220 | on D2 215 | BACK RD1 CD1 r220..20 r220 r20..10 r220 r220 c220 => 220', Rows(21, 0), 'key order, 21 above'); end;

    [Test] procedure PK_a40_b00()
    begin Assert.AreEqual('ACT RD1 A E RD1 RD1 CD1 r410..210 r410 r210..10 r410 r10 r410 c410 => 410 | on D2 405 | BACK RD1 CD1 r410..210 r410 r210..10 r410 r410 c410 => 410', Rows(40, 0), 'key order, 40 above'); end;

    [Test] procedure PK_a41_b00()
    begin Assert.AreEqual('ACT RD1 A E RD1 RD1 CD1 r420..220 r420 r220..20 r420 r20..10 r420 r420 c420 => 420 | on D2 415 | BACK RD1 CD1 r420..220 r420 r220..20 r420 r420 c420 => 420', Rows(41, 0), 'key order, 41 above'); end;

    [Test] procedure PK_a00_b01()
    begin Assert.AreEqual('ACT RD1 A E RD1 RD1 CD1 r10..20 r10 r10 c10 => 10 | on D2 5 | BACK RD1 CD1 r10..20 r10 r10 c10 => 10', Rows(0, 1), 'key order, 1 below'); end;

    [Test] procedure PK_a00_b25()
    begin Assert.AreEqual('ACT RD1 A E RD1 RD1 CD1 r10..200 r10 r10 c10 => 10 | on D2 5 | BACK RD1 CD1 r10..200 r10 r200..260 r10 r10 c10 => 10', Rows(0, 25), 'key order, 25 below'); end;

    [Test] procedure PK_a01_b01()
    begin Assert.AreEqual('ACT RD1 A E RD1 RD1 CD1 r20..30 r20..10 r20 r20 c20 => 20 | on D2 15 | BACK RD1 CD1 r20..30 r20..10 r20 r20 c20 => 20', Rows(1, 1), 'key order, 1 above 1 below'); end;

    [Test] procedure PK_a01_b25()
    begin Assert.AreEqual('ACT RD1 A E RD1 RD1 CD1 r20..210 r20..10 r20 r20 c20 => 20 | on D2 15 | BACK RD1 CD1 r20..210 r20..10 r20 r210..270 r20 r20 c20 => 20', Rows(1, 25), 'key order, 1 above 25 below'); end;

    [Test] procedure PK_a21_b01()
    begin Assert.AreEqual('ACT RD1 A E RD1 RD1 CD1 r220..230 r220..20 r220 r20..10 r220 r220 c220 => 220 | on D2 215 | BACK RD1 CD1 r220..230 r220..20 r220 r20..10 r220 r220 c220 => 220', Rows(21, 1), 'key order, 21 above 1 below'); end;

    [Test] procedure PK_a21_b25()
    begin Assert.AreEqual('ACT RD1 A E RD1 RD1 CD1 r220..410 r220..20 r220 r220 c220 => 220 | on D2 215 | BACK RD1 CD1 r220..410 r220..20 r220 r220 c220 => 220', Rows(21, 25), 'key order, 21 above 25 below'); end;

    [Test] procedure PK_a41_b01()
    begin Assert.AreEqual('ACT RD1 A E RD1 RD1 CD1 r420..430 r420..220 r420 r220..20 r420 r20..10 r420 r420 c420 => 420 | on D2 415 | BACK RD1 CD1 r420..430 r420..220 r420 r220..20 r420 r420 c420 => 420', Rows(41, 1), 'key order, 41 above 1 below'); end;

    [Test] procedure PK_a41_b25()
    begin Assert.AreEqual('ACT RD1 A E RD1 RD1 CD1 r420..610 r420..220 r420 r420 c420 => 420 | on D2 415 | BACK RD1 CD1 r420..610 r420..220 r420 r420 c420 => 420', Rows(41, 25), 'key order, 41 above 25 below'); end;

    [Test] procedure VW_a00_b00()
    begin Assert.AreEqual('ACT RD1 A E RD1 RD1 CD1 r10 r10 r10 r10 c10 => 10 | on D2 5 | BACK RD1 CD1 r10 r10 r10 c10 => 10', Sorted(0, 0), 'sorting(Qty), only line'); end;

    [Test] procedure VW_a01_b00()
    begin Assert.AreEqual('ACT RD1 A E RD1 RD1 CD1 r20 r20..10 r20 r20 r20 c20 => 20 | on D2 15 | BACK RD1 CD1 r20..10 r20 r20 r20 c20 => 20', Sorted(1, 0), 'sorting(Qty), 1 above'); end;

    [Test] procedure VW_a19_b00()
    begin Assert.AreEqual('ACT RD1 A E RD1 RD1 CD1 r200 r200..10 r200 r200 r200 c200 => 200 | on D2 195 | BACK RD1 CD1 r200..10 r200 r200 r200 c200 => 200', Sorted(19, 0), 'sorting(Qty), 19 above'); end;

    [Test] procedure VW_a20_b00()
    begin Assert.AreEqual('ACT RD1 A E RD1 RD1 CD1 r210 r210..10 r210 r210 r210 c210 => 210 | on D2 205 | BACK RD1 CD1 r210..10 r210 r210 r210 c210 => 210', Sorted(20, 0), 'sorting(Qty), 20 above'); end;

    [Test] procedure VW_a21_b00()
    begin Assert.AreEqual('ACT RD1 A E RD1 RD1 CD1 r220 r220..20 r220 r20..10 r220 r220 r220 c220 => 220 | on D2 215 | BACK RD1 CD1 r220..20 r220 r20..10 r220 r220 r220 c220 => 220', Sorted(21, 0), 'sorting(Qty), 21 above'); end;

    [Test] procedure VW_a40_b00()
    begin Assert.AreEqual('ACT RD1 A E RD1 RD1 CD1 r410 r410..210 r410 r210..10 r410 r10 r410 r410 c410 => 410 | on D2 405 | BACK RD1 CD1 r410..210 r410 r210..10 r410 r410 r410 c410 => 410', Sorted(40, 0), 'sorting(Qty), 40 above'); end;

    [Test] procedure VW_a41_b00()
    begin Assert.AreEqual('ACT RD1 A E RD1 RD1 CD1 r420 r420..220 r420 r220..20 r420 r20..10 r420 r420 r420 c420 => 420 | on D2 415 | BACK RD1 CD1 r420..220 r420 r220..20 r420 r420 r420 c420 => 420', Sorted(41, 0), 'sorting(Qty), 41 above'); end;

    [Test] procedure VW_a00_b25()
    begin Assert.AreEqual('ACT RD1 A E RD1 RD1 CD1 r10 r10..200 r10 r10 r10 c10 => 10 | on D2 5 | BACK RD1 CD1 r10..200 r10 r200..260 r10 r10 r10 c10 => 10', Sorted(0, 25), 'sorting(Qty), 25 below'); end;

    [Test] procedure VW_a21_b25()
    begin Assert.AreEqual('ACT RD1 A E RD1 RD1 CD1 r220 r220..410 r220..20 r220 r220 r220 c220 => 220 | on D2 215 | BACK RD1 CD1 r220..410 r220..20 r220 r220 r220 c220 => 220', Sorted(21, 25), 'sorting(Qty), 21 above 25 below'); end;

    [Test] procedure VW_a41_b01()
    begin Assert.AreEqual('ACT RD1 A E RD1 RD1 CD1 r420 r420..430 r420..220 r420 r220..20 r420 r20..10 r420 r420 r420 c420 => 420 | on D2 415 | BACK RD1 CD1 r420..430 r420..220 r420 r220..20 r420 r420 r420 c420 => 420', Sorted(41, 1), 'sorting(Qty), 41 above 1 below'); end;

    // A dirty or clean host, and each way an action can ask for an update. Both_: part with both row triggers; Agr_: OnAfterGetRecord only.
    [Test] procedure Both_dirty_none()
    begin Assert.AreEqual('MD1 RD1 A E RD1 RD1 CD1 r20..30 r20..10 r20 r20 c20 => 20', HostBoth('none', true), 'dirty host, no Update'); end;

    [Test] procedure Both_dirty_upd()
    begin Assert.AreEqual('MD1 RD1 A E RD1 RD1 CD1 r20..30 r20..10 r20 r20 c20 => 20', HostBoth('upd', true), 'dirty host, Update()'); end;

    [Test] procedure Both_dirty_updT()
    begin Assert.AreEqual('MD1 RD1 A E RD1 RD1 CD1 r20..30 r20..10 r20 r20 c20 => 20', HostBoth('updT', true), 'dirty host, Update(true)'); end;

    [Test] procedure Both_dirty_updF()
    begin Assert.AreEqual('MD1 RD1 A E RD1 RD1 CD1 r20..30 r20..10 r20 r20 c20 => 20', HostBoth('updF', true), 'dirty host, Update(false)'); end;

    [Test] procedure Both_dirty_ext()
    begin Assert.AreEqual('MD1 RD1 A E RD1 RD1 CD1 r20..30 r20..10 r20 r20 c20 => 20', HostBoth('ext', true), 'dirty host, page extension OnAfterAction'); end;

    [Test] procedure Both_clean_upd()
    begin Assert.AreEqual('RD1 A E RD1 RD1 CD1 r20..30 r20..10 r20 r20 c20 => 20', HostBoth('upd', false), 'clean host, Update()'); end;

    [Test] procedure Both_clean_ext()
    begin Assert.AreEqual('RD1 A E RD1 RD1 CD1 r20..30 r20..10 r20 r20 c20 => 20', HostBoth('ext', false), 'clean host, page extension OnAfterAction'); end;

    [Test] procedure Agr_dirty_none()
    begin Assert.AreEqual('MD1 r20 RD1 A E RD1 RD1 CD1 r20..30 r20..10 => 20', HostAgr('none', true), 'dirty host, no Update'); end;

    [Test] procedure Agr_dirty_upd()
    begin Assert.AreEqual('MD1 r20 RD1 A E RD1 RD1 CD1 r20..30 r20..10 => 20', HostAgr('upd', true), 'dirty host, Update()'); end;

    [Test] procedure Agr_dirty_updT()
    begin Assert.AreEqual('MD1 r20 RD1 A E RD1 RD1 CD1 r20..30 r20..10 => 20', HostAgr('updT', true), 'dirty host, Update(true)'); end;

    [Test] procedure Agr_dirty_updF()
    begin Assert.AreEqual('MD1 r20 RD1 A E RD1 RD1 CD1 r20..30 r20..10 => 20', HostAgr('updF', true), 'dirty host, Update(false)'); end;

    [Test] procedure Agr_dirty_ext()
    begin Assert.AreEqual('MD1 r20 RD1 A E RD1 RD1 CD1 r20..30 r20..10 => 20', HostAgr('ext', true), 'dirty host, page extension OnAfterAction'); end;

    [Test] procedure Agr_clean_upd()
    begin Assert.AreEqual('r20 RD1 A E RD1 RD1 CD1 r20..30 r20..10 => 20', HostAgr('upd', false), 'clean host, Update()'); end;

    [Test] procedure Agr_clean_updT()
    begin Assert.AreEqual('r20 RD1 A E RD1 RD1 CD1 r20..30 r20..10 => 20', HostAgr('updT', false), 'clean host, Update(true)'); end;

    [Test] procedure Agr_clean_updF()
    begin Assert.AreEqual('r20 RD1 A E RD1 RD1 CD1 r20..30 r20..10 => 20', HostAgr('updF', false), 'clean host, Update(false)'); end;

    [Test] procedure Agr_clean_ext()
    begin Assert.AreEqual('r20 RD1 A E RD1 RD1 CD1 r20..30 r20..10 => 20', HostAgr('ext', false), 'clean host, page extension OnAfterAction'); end;

    // Sibling parts: H1-H7 x nothing deleted, shown line, line above, line below. An action, then D2.
    [Test] procedure H1_none()
    begin Assert.AreEqual('ACT RD1 A E RD1 RD1 CD1 r20..30 r20..10 r20 r20 c20 => 20 | D2 RD1 CD1 RD2 CD2 r25..35 r25..15 r25 r25 c25 => 25', H1(0), 'one part'); end;

    [Test] procedure H1_delShown()
    begin Assert.AreEqual('ACT RD1 A E RD1 r10 r10 c10 RD1 CD1 r10 r30 r10 r10 c10 => 10 | D2 RD1 CD1 RD2 CD2 r15..35 r15 r15 c15 => 15', H1(20), 'one part, shown line deleted'); end;

    [Test] procedure H1_delAbove()
    begin Assert.AreEqual('ACT RD1 A E RD1 RD1 CD1 r20..30 r20 r20 c20 => 20 | D2 RD1 CD1 RD2 CD2 r25..35 r25..15 r25 r25 c25 => 25', H1(10), 'one part, line above deleted'); end;

    [Test] procedure H1_delBelow()
    begin Assert.AreEqual('ACT RD1 A E RD1 RD1 CD1 r20..10 r20 r20 c20 => 20 | D2 RD1 CD1 RD2 CD2 r25..35 r25..15 r25 r25 c25 => 25', H1(30), 'one part, line below deleted'); end;

    [Test] procedure H2_none()
    begin Assert.AreEqual('ACT r20 RD1 A E RD1 RD1 CD1 r20..30 r20..10 => 20 | D2 RD1 CD1 RD2 CD2 r15..35 r15 => 15', H2(0), 'AGR part'); end;

    [Test] procedure H2_delShown()
    begin Assert.AreEqual('ACT r20 RD1 A E RD1 RD1 CD1 r10 r10 r30 r10 => 10 | D2 RD1 CD1 RD2 CD2 r15..35 r15 => 15', H2(20), 'AGR part, shown line deleted'); end;

    [Test] procedure H2_delAbove()
    begin Assert.AreEqual('ACT r20 RD1 A E RD1 RD1 CD1 r20..30 r20 => 20 | D2 RD1 CD1 RD2 CD2 r25..35 r25..15 => 25', H2(10), 'AGR part, line above deleted'); end;

    [Test] procedure H2_delBelow()
    begin Assert.AreEqual('ACT r20 RD1 A E RD1 RD1 CD1 r20..10 => 20 | D2 RD1 CD1 RD2 CD2 r15..35 r15 => 15', H2(30), 'AGR part, line below deleted'); end;

    [Test] procedure H3_none()
    begin Assert.AreEqual('ACT r20 RD1 A E RD1 RD1 CD1 r20..30 r20..10 fD1 => 20 | D2 RD1 CD1 RD2 CD2 r15..35 r15 => 15', H3(0), 'AGR part and FactBox'); end;

    [Test] procedure H3_delShown()
    begin Assert.AreEqual('ACT r20 RD1 A E RD1 RD1 CD1 r10 r10 r30 r10 fD1 => 10 | D2 RD1 CD1 RD2 CD2 r15..35 r15 => 15', H3(20), 'AGR part and FactBox, shown line deleted'); end;

    [Test] procedure H3_delAbove()
    begin Assert.AreEqual('ACT r20 RD1 A E RD1 RD1 CD1 r20..30 r20 fD1 => 20 | D2 RD1 CD1 RD2 CD2 r25..35 r25..15 => 25', H3(10), 'AGR part and FactBox, line above deleted'); end;

    [Test] procedure H3_delBelow()
    begin Assert.AreEqual('ACT r20 RD1 A E RD1 RD1 CD1 r20..10 fD1 => 20 | D2 RD1 CD1 RD2 CD2 r15..35 r15 => 15', H3(30), 'AGR part and FactBox, line below deleted'); end;

    [Test] procedure H4_none()
    begin Assert.AreEqual('ACT RD1 A E RD1 RD1 CD1 r20..30 r20..10 r20 r20 c20 fD1 => 20 | D2 RD1 CD1 RD2 CD2 r25..35 r25..15 r25 r25 c25 => 25', H4(0), 'part and FactBox'); end;

    [Test] procedure H4_delShown()
    begin Assert.AreEqual('ACT RD1 A E RD1 r10 r10 c10 RD1 CD1 r10 r30 r10 r10 c10 fD1 => 10 | D2 RD1 CD1 RD2 CD2 r15..35 r15 r15 c15 => 15', H4(20), 'part and FactBox, shown line deleted'); end;

    [Test] procedure H4_delAbove()
    begin Assert.AreEqual('ACT RD1 A E RD1 RD1 CD1 r20..30 r20 r20 c20 fD1 => 20 | D2 RD1 CD1 RD2 CD2 r25..35 r25..15 r25 r25 c25 => 25', H4(10), 'part and FactBox, line above deleted'); end;

    [Test] procedure H4_delBelow()
    begin Assert.AreEqual('ACT RD1 A E RD1 RD1 CD1 r20..10 r20 r20 c20 fD1 => 20 | D2 RD1 CD1 RD2 CD2 r25..35 r25..15 r25 r25 c25 => 25', H4(30), 'part and FactBox, line below deleted'); end;

    [Test] procedure H5_none()
    begin Assert.AreEqual('ACT r20 s20 RD1 A E RD1 RD1 CD1 r20..30 r20..10 s20..30 s20..10 => 20/20 | D2 RD1 CD1 RD2 CD2 r15..35 r15 s15..35 s15 => 15/15', H5(0), 'two AGR parts'); end;

    [Test] procedure H5_delShown()
    begin Assert.AreEqual('ACT r20 s20 RD1 A E RD1 RD1 CD1 r10 r10 r30 r10 s10 s10 s30 s10 => 10/10 | D2 RD1 CD1 RD2 CD2 r15..35 r15 s15..35 s15 => 15/15', H5(20), 'two AGR parts, shown line deleted'); end;

    [Test] procedure H5_delAbove()
    begin Assert.AreEqual('ACT r20 s20 RD1 A E RD1 RD1 CD1 r20..30 r20 s20..30 s20 => 20/20 | D2 RD1 CD1 RD2 CD2 r25..35 r25..15 s25..35 s25..15 => 25/25', H5(10), 'two AGR parts, line above deleted'); end;

    [Test] procedure H5_delBelow()
    begin Assert.AreEqual('ACT r20 s20 RD1 A E RD1 RD1 CD1 r20..10 s20..10 => 20/20 | D2 RD1 CD1 RD2 CD2 r15..35 r15 s15..35 s15 => 15/15', H5(30), 'two AGR parts, line below deleted'); end;

    [Test] procedure H6_none()
    begin Assert.AreEqual('ACT r20 s20 t20 RD1 A E RD1 RD1 CD1 r20..30 r20..10 s20..30 s20..10 t20..30 t20..10 => 20/20/20 | D2 RD1 CD1 RD2 CD2 r15..35 r15 s15..35 s15 t15..35 t15 => 15/15/15', H6(0), 'three AGR parts'); end;

    [Test] procedure H6_delShown()
    begin Assert.AreEqual('ACT r20 s20 t20 RD1 A E RD1 RD1 CD1 r10 r10 r30 r10 s10 s10 s30 s10 t10 t10 t30 t10 => 10/10/10 | D2 RD1 CD1 RD2 CD2 r15..35 r15 s15..35 s15 t15..35 t15 => 15/15/15', H6(20), 'three AGR parts, shown line deleted'); end;

    [Test] procedure H6_delAbove()
    begin Assert.AreEqual('ACT r20 s20 t20 RD1 A E RD1 RD1 CD1 r20..30 r20 s20..30 s20 t20..30 t20 => 20/20/20 | D2 RD1 CD1 RD2 CD2 r25..35 r25..15 s25..35 s25..15 t25..35 t25..15 => 25/25/25', H6(10), 'three AGR parts, line above deleted'); end;

    [Test] procedure H6_delBelow()
    begin Assert.AreEqual('ACT r20 s20 t20 RD1 A E RD1 RD1 CD1 r20..10 s20..10 t20..10 => 20/20/20 | D2 RD1 CD1 RD2 CD2 r15..35 r15 s15..35 s15 t15..35 t15 => 15/15/15', H6(30), 'three AGR parts, line below deleted'); end;

    [Test] procedure H7_none()
    begin Assert.AreEqual('ACT RD1 A E RD1 RD1 CD1 r20..30 r20..10 r20 r20 c20 s20..30 s20..10 s20 s20 d20 => 20/20 | D2 RD1 CD1 RD2 CD2 r25..35 r25..15 r25 r25 c25 s25..35 s25..15 s25 s25 d25 => 25/25', H7(0), 'two parts'); end;

    [Test] procedure H7_delShown()
    begin Assert.AreEqual('ACT RD1 A E RD1 r10 r10 c10 s10 s10 d10 RD1 CD1 r10 r30 r10 r10 c10 s10 s30 s10 s10 d10 => 10/10 | D2 RD1 CD1 RD2 CD2 r15..35 r15 r15 c15 s15..35 s15 s15 d15 => 15/15', H7(20), 'two parts, shown line deleted'); end;

    [Test] procedure H7_delAbove()
    begin Assert.AreEqual('ACT RD1 A E RD1 RD1 CD1 r20..30 r20 r20 c20 s20..30 s20 s20 d20 => 20/20 | D2 RD1 CD1 RD2 CD2 r25..35 r25..15 r25 r25 c25 s25..35 s25..15 s25 s25 d25 => 25/25', H7(10), 'two parts, line above deleted'); end;

    [Test] procedure H7_delBelow()
    begin Assert.AreEqual('ACT RD1 A E RD1 RD1 CD1 r20..10 r20 r20 c20 s20..10 s20 s20 d20 => 20/20 | D2 RD1 CD1 RD2 CD2 r25..35 r25..15 r25 r25 c25 s25..35 s25..15 s25 s25 d25 => 25/25', H7(30), 'two parts, line below deleted'); end;

    // Host moves by GoToRecord (Rec_) and GoToKey (Key_) away from D1 line 30 and back.
    [Test] procedure Rec_around()
    begin Assert.AreEqual('GO RD1 CD1 RD2 CD2 r35..25 r35 r35 c35 => 35 | BACK RD1 CD1 r40..50 r40..10 r40 r40 c40 => 40', MoveBoth('around', true, 'D2'), 'GoToRecord, new lines around'); end;

    [Test] procedure Rec_below()
    begin Assert.AreEqual('GO RD1 CD1 RD2 CD2 r15..5 r15 r15 c15 => 15 | BACK RD1 CD1 r20..50 r20..10 r20 r20 c20 => 20', MoveBoth('below', true, 'D2'), 'GoToRecord, new lines before the held one'); end;

    [Test] procedure Rec_above()
    begin Assert.AreEqual('GO RD1 CD1 RD2 CD2 r60..70 r60 r60 c60 => 60 | BACK RD1 CD1 r50..10 r50 r50 c50 => 50', MoveBoth('above', true, 'D2'), 'GoToRecord, new lines after the held one'); end;

    [Test] procedure Rec_mix()
    begin Assert.AreEqual('GO RD1 CD1 RD2 CD2 r45 r70 r45 r5 r45 r45 c45 => 45 | BACK RD1 CD1 r50..10 r50 r50 c50 => 50', MoveBoth('mix', true, 'D2'), 'GoToRecord, lines 5, 45, 70'); end;

    [Test] procedure Rec_nolines()
    begin Assert.AreEqual('GO RD1 CD1 RD2 CD2 c0 c0 c0 => 0 | BACK RD1 CD1 r10..50 r10 r10 c10 => 10', MoveBoth('none', true, 'D2'), 'GoToRecord, no lines'); end;

    [Test] procedure Rec_same()
    begin Assert.AreEqual('GO RD1 CD1 => 30 | BACK RD1 CD1 => 30', MoveBoth('around', true, 'D1'), 'GoToRecord, same record'); end;

    [Test] procedure Key_around()
    begin Assert.AreEqual('GO RD1 CD1 RD2 CD2 r35..25 r35 r35 c35 => 35 | BACK RD1 CD1 r40..50 r40..10 r40 r40 c40 => 40', MoveBoth('around', false, 'D2'), 'GoToKey, new lines around'); end;

    [Test] procedure Key_below()
    begin Assert.AreEqual('GO RD1 CD1 RD2 CD2 r15..5 r15 r15 c15 => 15 | BACK RD1 CD1 r20..50 r20..10 r20 r20 c20 => 20', MoveBoth('below', false, 'D2'), 'GoToKey, new lines before the held one'); end;

    [Test] procedure Key_above()
    begin Assert.AreEqual('GO RD1 CD1 RD2 CD2 r60..70 r60 r60 c60 => 60 | BACK RD1 CD1 r50..10 r50 r50 c50 => 50', MoveBoth('above', false, 'D2'), 'GoToKey, new lines after the held one'); end;

    [Test] procedure Key_mix()
    begin Assert.AreEqual('GO RD1 CD1 RD2 CD2 r45 r70 r45 r5 r45 r45 c45 => 45 | BACK RD1 CD1 r50..10 r50 r50 c50 => 50', MoveBoth('mix', false, 'D2'), 'GoToKey, lines 5, 45, 70'); end;

    [Test] procedure Key_nolines()
    begin Assert.AreEqual('GO RD1 CD1 RD2 CD2 c0 c0 c0 => 0 | BACK RD1 CD1 r10..50 r10 r10 c10 => 10', MoveBoth('none', false, 'D2'), 'GoToKey, no lines'); end;

    [Test] procedure Key_same()
    begin Assert.AreEqual('GO RD1 CD1 => 30 | BACK RD1 CD1 => 30', MoveBoth('around', false, 'D1'), 'GoToKey, same record'); end;

    [Test] procedure Agr_Rec_mix()
    begin Assert.AreEqual('GO RD1 CD1 RD2 CD2 r45 r70 r45 r5 => 45 | BACK RD1 CD1 r10..50 r10 => 10', MoveAgr('mix', true), 'GoToRecord, AGR part'); end;

    [Test] procedure Agr_Key_mix()
    begin Assert.AreEqual('GO RD1 CD1 RD2 CD2 r45 r70 r45 r5 => 45 | BACK RD1 CD1 r10..50 r10 => 10', MoveAgr('mix', false), 'GoToKey, AGR part'); end;

    // Hidden part, host and link shapes; _del deletes the shown line by an action, _move goes to D2 and back.
    [Test] procedure Vis_open_del()
    begin Assert.AreEqual('RD1 A E RD1 RD1 CD1 r10 r30 r10 r10 c10 | SHOW RD1 RD1 r10 r30 r10 r10 c10 RD1 CD1 r10 r30 r10 r10 c10 => 10', Vis(true, true), 'part hidden since open, delete'); end;

    [Test] procedure Vis_open_move()
    begin Assert.AreEqual('RD1 CD1 RD2 CD2 r15..35 r15 r15 c15 RD1 CD1 r20..30 r20..10 r20 r20 c20 | SHOW RD1 RD1 r20..30 r20..10 r20 r20 c20 RD1 CD1 r20..30 r20..10 r20 r20 c20 => 20', Vis(false, true), 'part hidden since open, move'); end;

    [Test] procedure Vis_later_del()
    begin Assert.AreEqual('RD1 A E RD1 r10 r10 c10 RD1 CD1 r10 r30 r10 r10 c10 | SHOW RD1 RD1 r10 r30 r10 r10 c10 RD1 CD1 r10 r30 r10 r10 c10 => 10', Vis(true, false), 'part hidden later, delete'); end;

    [Test] procedure Vis_later_move()
    begin Assert.AreEqual('RD1 CD1 RD2 CD2 r25..35 r25..15 r25 r25 c25 RD1 CD1 r30..10 r30 r30 c30 | SHOW RD1 RD1 r30..10 r30 r30 c30 RD1 CD1 r30..10 r30 r30 c30 => 30', Vis(false, false), 'part hidden later, move'); end;

    [Test] procedure NoAgr_del()
    begin Assert.AreEqual('A E r10 r10 c10 r10 r30 r10 r10 c10 => 10', NoAgr(true), 'host without row triggers, delete'); end;

    [Test] procedure NoAgr_move()
    begin Assert.AreEqual('r25..35 r25..15 r25 r25 c25 |25| r30..10 r30 r30 c30 => 30', NoAgr(false), 'host without row triggers, move'); end;

    [Test] procedure Temp_del()
    begin Assert.AreEqual('RD1 A E RD1 r10 r10 c10 RD1 CD1 r10 r30 r10 r10 c10 => 10', Temp(true), 'temporary host, delete'); end;

    [Test] procedure Temp_move()
    begin Assert.AreEqual('RD1 CD1 RD2 CD2 r25..35 r25..15 r25 r25 c25 |25| RD1 CD1 r30..10 r30 r30 c30 => 30', Temp(false), 'temporary host, move'); end;

    [Test] procedure Find_del()
    begin Assert.AreEqual('RD1 A E RD1 r10 r10 c10 F= RD1 CD1 r10 r30 r10 r10 c10 => 10', Find(true), 'host OnFindRecord, delete'); end;

    [Test] procedure Find_move()
    begin Assert.AreEqual('F- RD1 CD1 RD2 CD2 r25..35 r25..15 r25 r25 c25 |25| F- RD1 CD1 r30..10 r30 r30 c30 => 30', Find(false), 'host OnFindRecord, move'); end;

    [Test] procedure Const_del()
    begin Assert.AreEqual('RD1 A E RD1 r10 r10 c10 RD1 CD1 r10 r30 r10 r10 c10 => 10', ConstLink(true), 'const link, delete'); end;

    [Test] procedure Const_move()
    begin Assert.AreEqual('RD1 CD1 RD2 CD2 |20| RD1 CD1 => 20', ConstLink(false), 'const link, move'); end;

    [Test] procedure Filter_del()
    begin Assert.AreEqual('RD1 A E RD1 r10 r10 c10 RD1 CD1 r10 r30 r10 r10 c10 => 10', Filtered(true), 'filter on the part, delete'); end;

    [Test] procedure Filter_move()
    begin Assert.AreEqual('RD1 CD1 RD2 CD2 r25..35 r25..15 r25 r25 c25 |25| RD1 CD1 r30..10 r30 r30 c30 => 30', Filtered(false), 'filter on the part, move'); end;

    // An action on the part, then a host action that changes nothing, then D2 and back.
    [Test] procedure Part_both_del()
    begin Assert.AreEqual('PART r20 A E r30 r10 r10 c10 r30 r30 r10 r30 r30 c30 => 30 | HOST RD1 A E RD1 RD1 CD1 r30 r10 r30 r30 c30 => 30 | MOVE RD1 CD1 RD2 CD2 r35..15 r35 r35 c35 RD1 CD1 r30 r10 r30 r30 c30 => 30', PartBoth('del', false), 'part action deletes'); end;

    [Test] procedure Part_both_del_upd()
    begin Assert.AreEqual('PART r20 A E r30 r10 r10 c10 r30 r30 r10 r30 r30 c30 => 30 | HOST RD1 A E RD1 RD1 CD1 r30 r10 r30 r30 c30 => 30 | MOVE RD1 CD1 RD2 CD2 r35..15 r35 r35 c35 RD1 CD1 r30 r10 r30 r30 c30 => 30', PartBoth('del', true), 'part action deletes, Update(false)'); end;

    [Test] procedure Part_both_ins()
    begin Assert.AreEqual('PART r20 A E r20 r20..30 r20 r17 r10..20 r20 c20 => 20 | HOST RD1 A E RD1 RD1 CD1 r20..30 r20 r17 r10..20 r20 c20 => 20 | MOVE RD1 CD1 RD2 CD2 r25..35 r25..15 r25 r25 c25 RD1 CD1 r30..20 r17 r10 r30 r30 c30 => 30', PartBoth('ins', false), 'part action inserts'); end;

    [Test] procedure Part_both_ins_upd()
    begin Assert.AreEqual('PART r20 A E r20 r20..30 r20 r17 r10..20 r20 c20 => 20 | HOST RD1 A E RD1 RD1 CD1 r20..30 r20 r17 r10..20 r20 c20 => 20 | MOVE RD1 CD1 RD2 CD2 r25..35 r25..15 r25 r25 c25 RD1 CD1 r30..20 r17 r10 r30 r30 c30 => 30', PartBoth('ins', true), 'part action inserts, Update(false)'); end;

    [Test] procedure Part_both_mod()
    begin Assert.AreEqual('PART r20 A E r20 r20..30 r20..10 r20 r20 c20 => 20 | HOST RD1 A E RD1 RD1 CD1 r20..30 r20..10 r20 r20 c20 => 20 | MOVE RD1 CD1 RD2 CD2 r25..35 r25..15 r25 r25 c25 RD1 CD1 r30..10 r30 r30 c30 => 30', PartBoth('mod', false), 'part action modifies'); end;

    [Test] procedure Part_both_mod_upd()
    begin Assert.AreEqual('PART r20 A E r20 r20..30 r20..10 r20 r20 c20 => 20 | HOST RD1 A E RD1 RD1 CD1 r20..30 r20..10 r20 r20 c20 => 20 | MOVE RD1 CD1 RD2 CD2 r25..35 r25..15 r25 r25 c25 RD1 CD1 r30..10 r30 r30 c30 => 30', PartBoth('mod', true), 'part action modifies, Update(false)'); end;

    [Test] procedure Part_agr_del()
    begin Assert.AreEqual('PART r20 r20 A E r30 r30 r10 => 30 | HOST r30 RD1 A E RD1 RD1 CD1 r30 r10 => 30 | MOVE RD1 CD1 RD2 CD2 r15..35 r15 RD1 CD1 r30 r10 => 30', PartAgr('del', false), 'AGR part action deletes'); end;

    [Test] procedure Part_agr_del_upd()
    begin Assert.AreEqual('PART r20 r20 A E r30 r30 r10 => 30 | HOST r30 RD1 A E RD1 RD1 CD1 r30 r10 => 30 | MOVE RD1 CD1 RD2 CD2 r15..35 r15 RD1 CD1 r30 r10 => 30', PartAgr('del', true), 'AGR part action deletes, Update(false)'); end;

    [Test] procedure Part_agr_ins()
    begin Assert.AreEqual('PART r20 r20 A E r20 r20..30 r20 r17 r10 => 20 | HOST r20 RD1 A E RD1 RD1 CD1 r20..30 r20 r17 r10 => 20 | MOVE RD1 CD1 RD2 CD2 r15..35 r15 RD1 CD1 r17 r20..30 r17 r10 => 17', PartAgr('ins', false), 'AGR part action inserts'); end;

    [Test] procedure Part_agr_mod_upd()
    begin Assert.AreEqual('PART r20 r20 A E r20 r20..30 r20..10 => 20 | HOST r20 RD1 A E RD1 RD1 CD1 r20..30 r20..10 => 20 | MOVE RD1 CD1 RD2 CD2 r15..35 r15 RD1 CD1 r20..30 r20..10 => 20', PartAgr('mod', true), 'AGR part action modifies, Update(false)'); end;

    local procedure Init()
    var
        Doc: Record "LT SL Shp Doc";
        Line: Record "LT SL Shp Line";
    begin
        Doc.DeleteAll();
        Line.DeleteAll();
        Doc."No." := 'D1';
        Doc.Insert();
        Doc."No." := 'D2';
        Doc.Insert();
        Log.SetEffect('', 0);
        Log.SetShow(true);
        Log.Reset();
    end;

    local procedure Add(DocNo: Code[10]; No: Integer)
    var
        Line: Record "LT SL Shp Line";
    begin
        Line."Line No." := No;
        Line."Doc No." := DocNo;
        Line.Qty := No;
        Line.Insert();
    end;

    // D1: 10,20,30. D2: 15,25,35.
    local procedure Three()
    var
        I: Integer;
    begin
        Init();
        for I := 1 to 3 do begin
            Add('D1', I * 10);
            Add('D2', I * 10 + 5);
        end;
    end;

    local procedure Fill(Above: Integer; Below: Integer): Integer
    var
        I: Integer;
    begin
        Init();
        for I := 1 to Above + 1 + Below do
            Add('D1', I * 10);
        Add('D2', (Above + 1) * 10 - 5);
        exit((Above + 1) * 10);
    end;

    local procedure Rows(Above: Integer; Below: Integer) Out: Text
    var
        Host: TestPage "LT SL Shp H1";
        Held: Integer;
    begin
        Held := Fill(Above, Below);
        Host.OpenEdit();
        Host.GoToKey('D1');
        Host.Lines.GoToKey(Held);
        Log.Reset();
        Host.Act.Invoke();
        Out := 'ACT ' + Log.Get() + ' => ' + Host.Lines."Line No.".Value();
        Host.GoToKey('D2');
        Out += ' | on D2 ' + Host.Lines."Line No.".Value();
        Log.Reset();
        Host.GoToKey('D1');
        Out += ' | BACK ' + Log.Get() + ' => ' + Host.Lines."Line No.".Value();
    end;

    local procedure Sorted(Above: Integer; Below: Integer) Out: Text
    var
        Host: TestPage "LT SL Shp HView";
        Held: Integer;
    begin
        Held := Fill(Above, Below);
        Host.OpenEdit();
        Host.GoToKey('D1');
        Host.Lines.GoToKey(Held);
        Log.Reset();
        Host.Act.Invoke();
        Out := 'ACT ' + Log.Get() + ' => ' + Host.Lines."Line No.".Value();
        Host.GoToKey('D2');
        Out += ' | on D2 ' + Host.Lines."Line No.".Value();
        Log.Reset();
        Host.GoToKey('D1');
        Out += ' | BACK ' + Log.Get() + ' => ' + Host.Lines."Line No.".Value();
    end;

    local procedure HostBoth(Which: Text; Dirty: Boolean): Text
    var
        Host: TestPage "LT SL Shp H1";
    begin
        Three();
        Host.OpenEdit();
        Host.GoToKey('D1');
        Host.Lines.GoToKey(20);
        if Dirty then
            Host.Descr.SetValue('x');
        Log.Reset();
        case Which of
            'none':
                Host.Act.Invoke();
            'upd':
                Host.ActUpd.Invoke();
            'updT':
                Host.ActUpdT.Invoke();
            'updF':
                Host.ActUpdF.Invoke();
            'ext':
                Host.NoCode.Invoke();
        end;
        exit(Log.Get() + ' => ' + Host.Lines."Line No.".Value());
    end;

    local procedure HostAgr(Which: Text; Dirty: Boolean): Text
    var
        Host: TestPage "LT SL Shp H2";
    begin
        Three();
        Host.OpenEdit();
        Host.GoToKey('D1');
        Host.Lines.GoToKey(20);
        if Dirty then
            Host.Descr.SetValue('x');
        Log.Reset();
        case Which of
            'none':
                Host.Act.Invoke();
            'upd':
                Host.ActUpd.Invoke();
            'updT':
                Host.ActUpdT.Invoke();
            'updF':
                Host.ActUpdF.Invoke();
            'ext':
                Host.NoCode.Invoke();
        end;
        exit(Log.Get() + ' => ' + Host.Lines."Line No.".Value());
    end;

    local procedure Effect(Del: Integer)
    begin
        Three();
        if Del <> 0 then
            Log.SetEffect('del', Del);
    end;

    local procedure H1(Del: Integer) Out: Text
    var
        Host: TestPage "LT SL Shp H1";
    begin
        Effect(Del);
        Host.OpenEdit();
        Host.GoToKey('D1');
        Host.Lines.GoToKey(20);
        Log.Reset();
        Host.Act.Invoke();
        Out := 'ACT ' + Log.Get() + ' => ' + Host.Lines."Line No.".Value();
        Log.Reset();
        Host.GoToKey('D2');
        Out += ' | D2 ' + Log.Get() + ' => ' + Host.Lines."Line No.".Value();
    end;

    local procedure H2(Del: Integer) Out: Text
    var
        Host: TestPage "LT SL Shp H2";
    begin
        Effect(Del);
        Host.OpenEdit();
        Host.GoToKey('D1');
        Host.Lines.GoToKey(20);
        Log.Reset();
        Host.Act.Invoke();
        Out := 'ACT ' + Log.Get() + ' => ' + Host.Lines."Line No.".Value();
        Log.Reset();
        Host.GoToKey('D2');
        Out += ' | D2 ' + Log.Get() + ' => ' + Host.Lines."Line No.".Value();
    end;

    local procedure H3(Del: Integer) Out: Text
    var
        Host: TestPage "LT SL Shp H3";
    begin
        Effect(Del);
        Host.OpenEdit();
        Host.GoToKey('D1');
        Host.Lines.GoToKey(20);
        Log.Reset();
        Host.Act.Invoke();
        Out := 'ACT ' + Log.Get() + ' => ' + Host.Lines."Line No.".Value();
        Log.Reset();
        Host.GoToKey('D2');
        Out += ' | D2 ' + Log.Get() + ' => ' + Host.Lines."Line No.".Value();
    end;

    local procedure H4(Del: Integer) Out: Text
    var
        Host: TestPage "LT SL Shp H4";
    begin
        Effect(Del);
        Host.OpenEdit();
        Host.GoToKey('D1');
        Host.Lines.GoToKey(20);
        Log.Reset();
        Host.Act.Invoke();
        Out := 'ACT ' + Log.Get() + ' => ' + Host.Lines."Line No.".Value();
        Log.Reset();
        Host.GoToKey('D2');
        Out += ' | D2 ' + Log.Get() + ' => ' + Host.Lines."Line No.".Value();
    end;

    local procedure H5(Del: Integer) Out: Text
    var
        Host: TestPage "LT SL Shp H5";
    begin
        Effect(Del);
        Host.OpenEdit();
        Host.GoToKey('D1');
        Host.Lines.GoToKey(20);
        Host.Lines2.GoToKey(20);
        Log.Reset();
        Host.Act.Invoke();
        Out := 'ACT ' + Log.Get() + ' => ' + Host.Lines."Line No.".Value() + '/' + Host.Lines2."Line No.".Value();
        Log.Reset();
        Host.GoToKey('D2');
        Out += ' | D2 ' + Log.Get() + ' => ' + Host.Lines."Line No.".Value() + '/' + Host.Lines2."Line No.".Value();
    end;

    local procedure H6(Del: Integer) Out: Text
    var
        Host: TestPage "LT SL Shp H6";
    begin
        Effect(Del);
        Host.OpenEdit();
        Host.GoToKey('D1');
        Host.Lines.GoToKey(20);
        Host.Lines2.GoToKey(20);
        Host.Lines3.GoToKey(20);
        Log.Reset();
        Host.Act.Invoke();
        Out := 'ACT ' + Log.Get() + ' => ' + Host.Lines."Line No.".Value() + '/' + Host.Lines2."Line No.".Value() + '/' + Host.Lines3."Line No.".Value();
        Log.Reset();
        Host.GoToKey('D2');
        Out += ' | D2 ' + Log.Get() + ' => ' + Host.Lines."Line No.".Value() + '/' + Host.Lines2."Line No.".Value() + '/' + Host.Lines3."Line No.".Value();
    end;

    local procedure H7(Del: Integer) Out: Text
    var
        Host: TestPage "LT SL Shp H7";
    begin
        Effect(Del);
        Host.OpenEdit();
        Host.GoToKey('D1');
        Host.Lines.GoToKey(20);
        Host.Lines2.GoToKey(20);
        Log.Reset();
        Host.Act.Invoke();
        Out := 'ACT ' + Log.Get() + ' => ' + Host.Lines."Line No.".Value() + '/' + Host.Lines2."Line No.".Value();
        Log.Reset();
        Host.GoToKey('D2');
        Out += ' | D2 ' + Log.Get() + ' => ' + Host.Lines."Line No.".Value() + '/' + Host.Lines2."Line No.".Value();
    end;

    // D1: 10..50, shown line 30. D2 by shape.
    local procedure Shape(S: Text)
    var
        I: Integer;
    begin
        Init();
        for I := 1 to 5 do
            Add('D1', I * 10);
        case S of
            'around':
                begin
                    Add('D2', 25);
                    Add('D2', 35);
                end;
            'below':
                begin
                    Add('D2', 5);
                    Add('D2', 15);
                end;
            'above':
                begin
                    Add('D2', 60);
                    Add('D2', 70);
                end;
            'mix':
                begin
                    Add('D2', 5);
                    Add('D2', 45);
                    Add('D2', 70);
                end;
        end;
    end;

    local procedure MoveBoth(S: Text; ByRecord: Boolean; Target: Code[10]) Out: Text
    var
        Host: TestPage "LT SL Shp H1";
        Doc: Record "LT SL Shp Doc";
    begin
        Shape(S);
        Host.OpenEdit();
        Host.GoToKey('D1');
        Host.Lines.GoToKey(30);
        Log.Reset();
        Doc.Get(Target);
        if ByRecord then
            Host.GoToRecord(Doc)
        else
            Host.GoToKey(Target);
        Out := 'GO ' + Log.Get() + ' => ' + Host.Lines."Line No.".Value();
        Log.Reset();
        Doc.Get('D1');
        if ByRecord then
            Host.GoToRecord(Doc)
        else
            Host.GoToKey('D1');
        Out += ' | BACK ' + Log.Get() + ' => ' + Host.Lines."Line No.".Value();
    end;

    local procedure MoveAgr(S: Text; ByRecord: Boolean) Out: Text
    var
        Host: TestPage "LT SL Shp H2";
        Doc: Record "LT SL Shp Doc";
    begin
        Shape(S);
        Host.OpenEdit();
        Host.GoToKey('D1');
        Host.Lines.GoToKey(30);
        Log.Reset();
        Doc.Get('D2');
        if ByRecord then
            Host.GoToRecord(Doc)
        else
            Host.GoToKey('D2');
        Out := 'GO ' + Log.Get() + ' => ' + Host.Lines."Line No.".Value();
        Log.Reset();
        Doc.Get('D1');
        if ByRecord then
            Host.GoToRecord(Doc)
        else
            Host.GoToKey('D1');
        Out += ' | BACK ' + Log.Get() + ' => ' + Host.Lines."Line No.".Value();
    end;

    local procedure Setup(Del: Boolean)
    begin
        Three();
        if Del then
            Log.SetEffect('del', 20);
    end;

    local procedure Vis(Del: Boolean; HiddenAtOpen: Boolean) Out: Text
    var
        Host: TestPage "LT SL Shp HVis";
    begin
        Setup(Del);
        Log.SetShow(not HiddenAtOpen);
        Host.OpenEdit();
        Host.GoToKey('D1');
        if not HiddenAtOpen then begin
            Host.Lines.GoToKey(20);
            Host.Hide.Invoke();
        end;
        Log.Reset();
        if Del then
            Host.Act.Invoke()
        else begin
            Host.GoToKey('D2');
            Host.GoToKey('D1');
        end;
        Out := Log.Get();
        Log.Reset();
        Host.Show.Invoke();
        Out += ' | SHOW ' + Log.Get() + ' => ' + Host.Lines."Line No.".Value();
    end;

    local procedure NoAgr(Del: Boolean): Text
    var
        Host: TestPage "LT SL Shp HNoAGR";
    begin
        Setup(Del);
        Host.OpenEdit();
        Host.GoToKey('D1');
        Host.Lines.GoToKey(20);
        Log.Reset();
        if Del then
            Host.Act.Invoke()
        else begin
            Host.GoToKey('D2');
            Log.Add('|' + Host.Lines."Line No.".Value() + '|');
            Host.GoToKey('D1');
        end;
        exit(Log.Get() + ' => ' + Host.Lines."Line No.".Value());
    end;

    local procedure Temp(Del: Boolean): Text
    var
        Host: TestPage "LT SL Shp HTemp";
    begin
        Setup(Del);
        Host.OpenEdit();
        Host.GoToKey('D1');
        Host.Lines.GoToKey(20);
        Log.Reset();
        if Del then
            Host.Act.Invoke()
        else begin
            Host.GoToKey('D2');
            Log.Add('|' + Host.Lines."Line No.".Value() + '|');
            Host.GoToKey('D1');
        end;
        exit(Log.Get() + ' => ' + Host.Lines."Line No.".Value());
    end;

    local procedure Find(Del: Boolean): Text
    var
        Host: TestPage "LT SL Shp HFind";
    begin
        Setup(Del);
        Host.OpenEdit();
        Host.GoToKey('D1');
        Host.Lines.GoToKey(20);
        Log.Reset();
        if Del then
            Host.Act.Invoke()
        else begin
            Host.GoToKey('D2');
            Log.Add('|' + Host.Lines."Line No.".Value() + '|');
            Host.GoToKey('D1');
        end;
        exit(Log.Get() + ' => ' + Host.Lines."Line No.".Value());
    end;

    local procedure ConstLink(Del: Boolean): Text
    var
        Host: TestPage "LT SL Shp HConst";
    begin
        Setup(Del);
        Host.OpenEdit();
        Host.GoToKey('D1');
        Host.Lines.GoToKey(20);
        Log.Reset();
        if Del then
            Host.Act.Invoke()
        else begin
            Host.GoToKey('D2');
            Log.Add('|' + Host.Lines."Line No.".Value() + '|');
            Host.GoToKey('D1');
        end;
        exit(Log.Get() + ' => ' + Host.Lines."Line No.".Value());
    end;

    local procedure Filtered(Del: Boolean): Text
    var
        Host: TestPage "LT SL Shp H1";
    begin
        Setup(Del);
        Host.OpenEdit();
        Host.GoToKey('D1');
        Host.Lines.Filter.SetFilter(Tag, '<>Z');
        Host.Lines.GoToKey(20);
        Log.Reset();
        if Del then
            Host.Act.Invoke()
        else begin
            Host.GoToKey('D2');
            Log.Add('|' + Host.Lines."Line No.".Value() + '|');
            Host.GoToKey('D1');
        end;
        exit(Log.Get() + ' => ' + Host.Lines."Line No.".Value());
    end;

    local procedure PartBoth(EffectKind: Text; Upd: Boolean) Out: Text
    var
        Host: TestPage "LT SL Shp H1";
    begin
        Three();
        if EffectKind = 'ins' then
            Log.SetEffect(EffectKind, 17)
        else
            Log.SetEffect(EffectKind, 20);
        Host.OpenEdit();
        Host.GoToKey('D1');
        Host.Lines.GoToKey(20);
        Log.Reset();
        if Upd then
            Host.Lines.PartActUpd.Invoke()
        else
            Host.Lines.PartAct.Invoke();
        Out := 'PART ' + Log.Get() + ' => ' + Host.Lines."Line No.".Value();
        Log.SetEffect('', 0);
        Log.Reset();
        Host.Act.Invoke();
        Out += ' | HOST ' + Log.Get() + ' => ' + Host.Lines."Line No.".Value();
        Log.Reset();
        Host.GoToKey('D2');
        Host.GoToKey('D1');
        Out += ' | MOVE ' + Log.Get() + ' => ' + Host.Lines."Line No.".Value();
    end;

    local procedure PartAgr(EffectKind: Text; Upd: Boolean) Out: Text
    var
        Host: TestPage "LT SL Shp H2";
    begin
        Three();
        if EffectKind = 'ins' then
            Log.SetEffect(EffectKind, 17)
        else
            Log.SetEffect(EffectKind, 20);
        Host.OpenEdit();
        Host.GoToKey('D1');
        Host.Lines.GoToKey(20);
        Log.Reset();
        if Upd then
            Host.Lines.PartActUpd.Invoke()
        else
            Host.Lines.PartAct.Invoke();
        Out := 'PART ' + Log.Get() + ' => ' + Host.Lines."Line No.".Value();
        Log.SetEffect('', 0);
        Log.Reset();
        Host.Act.Invoke();
        Out += ' | HOST ' + Log.Get() + ' => ' + Host.Lines."Line No.".Value();
        Log.Reset();
        Host.GoToKey('D2');
        Host.GoToKey('D1');
        Out += ' | MOVE ' + Log.Get() + ' => ' + Host.Lines."Line No.".Value();
    end;
}
