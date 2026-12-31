// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpart/testpart-data-type
// Scope: in-scope
// Fixtures used: SubformShownLineEditedFixture.al (LT SL E *, 98800-98817)
// Probe for al-runner pull request 12651: what a linked ListPart reads and shows around a host action when the host record
//   was edited before it, per host trigger set, part trigger set and order of steps.
// Result per step: `<step>:<trigger log>=><line the part shows>`; x: the log of the close and Descr of D1 (and D2) in the
//   database. The fixture header explains the steps, the host kinds and the log.
// Test names are the measured cells: <kind>_<order>_<mode of the action under test>. n plain, f Update(false),
//   t Update(true), e Error('boom'), q Error(''). Orders: C clean host; SE served, then edited; ES edited, saved by a host
//   move and back, then an action; SM served, host moved, edited; S3 served, edited, a third action on the saved host;
//   EE served, then two edited actions; UE the served action itself in the mode; MV served, edited, host move; SX no
//   action after the edit; GE line selected again after the edit; MU host moved and back, then the action; FL the part on
//   its first line; EO, DG edited, no action before; V1 edited to empty; S2 line selected again after two actions.
// Measured on BC 28.5 with objects of the same shape in a standalone app.
// Held constant: header D1 with lines 1, 3, 5 and D2 with 2, 4, 6; ascending line key; OpenEdit and GoToKey; the part is
//   on line 3 (FL: line 1); one linked part; the test edits Descr, never the link field.
// Not measured: BC 27.5 and 29.0 (this pull request's CI runs them); a descending, filtered or long view; a second part.

codeunit 98803 "LT SL E Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;

    // Both database rows in the result.
    local procedure Two(Cell: Text; Kind: Text; Steps: Text; Mode: Text; Expected: Text)
    var
        Driver: Codeunit "LT SL E Driver";
    begin
        Assert.AreEqual(Expected, Driver.Run(Kind, Steps, Mode, false), 'cell ' + Cell);
    end;

    // D1 alone in the result.
    local procedure One(Cell: Text; Kind: Text; Steps: Text; Mode: Text; Expected: Text)
    var
        Driver: Codeunit "LT SL E Driver";
    begin
        Assert.AreEqual(Expected, Driver.Run(Kind, Steps, Mode, true), 'cell ' + Cell);
    end;

    [Test]
    procedure R_SE_n() begin Two('R_SE_n', 'R', 'gsdm+-', 'n', ' | g:=>3 | s:r3 A E r3 r5 r3 r1=>3 | d:=>3 | m:r3 A E r3 r5 r3 r1=>3 | +:r2 r4 r6 r2=>2 | -:r3 r5 r3 r1=>3 | x:r3 db x1/'); end;
    [Test]
    procedure R_SE_f() begin Two('R_SE_f', 'R', 'gsdm+-', 'f', ' | g:=>3 | s:r3 A E r3 r5 r3 r1=>3 | d:=>3 | m:r3 A E r3 r5 r3 r1=>3 | +:r2 r4 r6 r2=>2 | -:r3 r5 r3 r1=>3 | x:r3 db x1/'); end;
    [Test]
    procedure R_SE_t() begin Two('R_SE_t', 'R', 'gsdm+-', 't', ' | g:=>3 | s:r3 A E r3 r5 r3 r1=>3 | d:=>3 | m:r3 A E r3 r5 r3 r1=>3 | +:r2 r4 r6 r2=>2 | -:r3 r5 r3 r1=>3 | x:r3 db x1/'); end;
    [Test]
    procedure R_SE_e() begin Two('R_SE_e', 'R', 'gsdm+-', 'e', ' | g:=>3 | s:r3 A E r3 r5 r3 r1=>3 | d:=>3 | m:r3 A=>3 | +:r4 r6 r4 r2=>4 | -:r3 r5 r3 r1=>3 | x:r3 db /'); end;
    [Test]
    procedure R_SE_q() begin Two('R_SE_q', 'R', 'gsdm+-', 'q', ' | g:=>3 | s:r3 A E r3 r5 r3 r1=>3 | d:=>3 | m:r3 A r3 r5 r3 r1=>3 | +:r2 r4 r6 r2=>2 | -:r3 r5 r3 r1=>3 | x:r3 db x1/'); end;
    [Test]
    procedure R_ES_n() begin Two('R_ES_n', 'R', 'gds+-gm+', 'n', ' | g:=>3 | d:=>3 | s:r3 A E r3 r5 r3 r1=>3 | +:r2 r4 r6 r2=>2 | -:r3 r5 r3 r1=>3 | g:=>3 | m:r3 A E r3 r5 r3 r1=>3 | +:r2 r4 r6 r2=>2 | x: db x1/'); end;
    [Test]
    procedure R_ES_f() begin Two('R_ES_f', 'R', 'gds+-gm+', 'f', ' | g:=>3 | d:=>3 | s:r3 A E r3 r5 r3 r1=>3 | +:r2 r4 r6 r2=>2 | -:r3 r5 r3 r1=>3 | g:=>3 | m:r3 A E r3 r5 r3 r1=>3 | +:r2 r4 r6 r2=>2 | x: db x1/'); end;
    [Test]
    procedure R_ES_t() begin Two('R_ES_t', 'R', 'gds+-gm+', 't', ' | g:=>3 | d:=>3 | s:r3 A E r3 r5 r3 r1=>3 | +:r2 r4 r6 r2=>2 | -:r3 r5 r3 r1=>3 | g:=>3 | m:r3 A E r3 r5 r3 r1=>3 | +:r2 r4 r6 r2=>2 | x: db x1/'); end;
    [Test]
    procedure R_ES_e() begin Two('R_ES_e', 'R', 'gds+-gm+', 'e', ' | g:=>3 | d:=>3 | s:r3 A E r3 r5 r3 r1=>3 | +:r2 r4 r6 r2=>2 | -:r3 r5 r3 r1=>3 | g:=>3 | m:r3 A=>3 | +:r4 r6 r4 r2=>4 | x:r4 db /'); end;
    [Test]
    procedure R_ES_q() begin Two('R_ES_q', 'R', 'gds+-gm+', 'q', ' | g:=>3 | d:=>3 | s:r3 A E r3 r5 r3 r1=>3 | +:r2 r4 r6 r2=>2 | -:r3 r5 r3 r1=>3 | g:=>3 | m:r3 A r3 r5 r3 r1=>3 | +:r2 r4 r6 r2=>2 | x: db x1/'); end;
    [Test]
    procedure R_SM_n() begin Two('R_SM_n', 'R', 'gs+dm-', 'n', ' | g:=>3 | s:r3 A E r3 r5 r3 r1=>3 | +:r2 r4 r6 r2=>2 | d:=>2 | m:A E r2 r4 r6 r2=>2 | -:r3 r5 r3 r1=>3 | x:r3 db /x1'); end;
    [Test]
    procedure R_SM_f() begin Two('R_SM_f', 'R', 'gs+dm-', 'f', ' | g:=>3 | s:r3 A E r3 r5 r3 r1=>3 | +:r2 r4 r6 r2=>2 | d:=>2 | m:A E r2 r4 r6 r2=>2 | -:r3 r5 r3 r1=>3 | x:r3 db /x1'); end;
    [Test]
    procedure R_SM_t() begin Two('R_SM_t', 'R', 'gs+dm-', 't', ' | g:=>3 | s:r3 A E r3 r5 r3 r1=>3 | +:r2 r4 r6 r2=>2 | d:=>2 | m:A E r2 r4 r6 r2=>2 | -:r3 r5 r3 r1=>3 | x:r3 db /x1'); end;
    [Test]
    procedure R_SM_e() begin Two('R_SM_e', 'R', 'gs+dm-', 'e', ' | g:=>3 | s:r3 A E r3 r5 r3 r1=>3 | +:r2 r4 r6 r2=>2 | d:=>2 | m:A=>2 | -:r3 r5 r3 r1=>3 | x:r3 db /'); end;
    [Test]
    procedure R_S3_n() begin Two('R_S3_n', 'R', 'gsdsm+-', 'n', ' | g:=>3 | s:r3 A E r3 r5 r3 r1=>3 | d:=>3 | s:r3 A E r3 r5 r3 r1=>3 | m:r3 A E r3 r5 r3 r1=>3 | +:r2 r4 r6 r2=>2 | -:r3 r5 r3 r1=>3 | x:r3 db x1/'); end;
    [Test]
    procedure R_S3_f() begin Two('R_S3_f', 'R', 'gsdsm+-', 'f', ' | g:=>3 | s:r3 A E r3 r5 r3 r1=>3 | d:=>3 | s:r3 A E r3 r5 r3 r1=>3 | m:r3 A E r3 r5 r3 r1=>3 | +:r2 r4 r6 r2=>2 | -:r3 r5 r3 r1=>3 | x:r3 db x1/'); end;
    [Test]
    procedure R_S3_t() begin Two('R_S3_t', 'R', 'gsdsm+-', 't', ' | g:=>3 | s:r3 A E r3 r5 r3 r1=>3 | d:=>3 | s:r3 A E r3 r5 r3 r1=>3 | m:r3 A E r3 r5 r3 r1=>3 | +:r2 r4 r6 r2=>2 | -:r3 r5 r3 r1=>3 | x:r3 db x1/'); end;
    [Test]
    procedure R_S3_e() begin Two('R_S3_e', 'R', 'gsdsm+-', 'e', ' | g:=>3 | s:r3 A E r3 r5 r3 r1=>3 | d:=>3 | s:r3 A E r3 r5 r3 r1=>3 | m:r3 A=>3 | +:r4 r6 r4 r2=>4 | -:r3 r5 r3 r1=>3 | x:r3 db /'); end;
    [Test]
    procedure R_EE_n() begin Two('R_EE_n', 'R', 'gsdsdm+', 'n', ' | g:=>3 | s:r3 A E r3 r5 r3 r1=>3 | d:=>3 | s:r3 A E r3 r5 r3 r1=>3 | d:=>3 | m:r3 A E r3 r5 r3 r1=>3 | +:r2 r4 r6 r2=>2 | x: db x2/'); end;
    [Test]
    procedure R_EE_f() begin Two('R_EE_f', 'R', 'gsdsdm+', 'f', ' | g:=>3 | s:r3 A E r3 r5 r3 r1=>3 | d:=>3 | s:r3 A E r3 r5 r3 r1=>3 | d:=>3 | m:r3 A E r3 r5 r3 r1=>3 | +:r2 r4 r6 r2=>2 | x: db x2/'); end;
    [Test]
    procedure R_EE_t() begin Two('R_EE_t', 'R', 'gsdsdm+', 't', ' | g:=>3 | s:r3 A E r3 r5 r3 r1=>3 | d:=>3 | s:r3 A E r3 r5 r3 r1=>3 | d:=>3 | m:r3 A E r3 r5 r3 r1=>3 | +:r2 r4 r6 r2=>2 | x: db x2/'); end;
    [Test]
    procedure R_EE_e() begin Two('R_EE_e', 'R', 'gsdsdm+', 'e', ' | g:=>3 | s:r3 A E r3 r5 r3 r1=>3 | d:=>3 | s:r3 A E r3 r5 r3 r1=>3 | d:=>3 | m:r3 A=>3 | +:r4 r6 r4 r2=>4 | x:r4 db /'); end;
    [Test]
    procedure R_UE_f() begin Two('R_UE_f', 'R', 'gmdm+-', 'f', ' | g:=>3 | m:r3 A E r3 r5 r3 r1=>3 | d:=>3 | m:r3 A E r3 r5 r3 r1=>3 | +:r2 r4 r6 r2=>2 | -:r3 r5 r3 r1=>3 | x:r3 db x1/'); end;
    [Test]
    procedure R_UE_t() begin Two('R_UE_t', 'R', 'gmdm+-', 't', ' | g:=>3 | m:r3 A E r3 r5 r3 r1=>3 | d:=>3 | m:r3 A E r3 r5 r3 r1=>3 | +:r2 r4 r6 r2=>2 | -:r3 r5 r3 r1=>3 | x:r3 db x1/'); end;
    [Test]
    procedure R_UE_e() begin Two('R_UE_e', 'R', 'gmdm+-', 'e', ' | g:=>3 | m:r3 A=>3 | d:r3 r5 r3 r1=>3 | m:r3 A=>3 | +:r4 r6 r4 r2=>4 | -:r3 r5 r3 r1=>3 | x:r3 db /'); end;
    [Test]
    procedure R_UE_q() begin Two('R_UE_q', 'R', 'gmdm+-', 'q', ' | g:=>3 | m:r3 A r3 r5 r3 r1=>3 | d:=>3 | m:r3 A r3 r5 r3 r1=>3 | +:r2 r4 r6 r2=>2 | -:r3 r5 r3 r1=>3 | x:r3 db x1/'); end;
    [Test]
    procedure R_MV_n() begin Two('R_MV_n', 'R', 'gsd+-s', 'n', ' | g:=>3 | s:r3 A E r3 r5 r3 r1=>3 | d:=>3 | +:r2 r4 r6 r2=>2 | -:r3 r5 r3 r1=>3 | s:r3 A E r3 r5 r3 r1=>3 | x:r3 db x1/'); end;
    [Test]
    procedure R_SX_n() begin Two('R_SX_n', 'R', 'gsd', 'n', ' | g:=>3 | s:r3 A E r3 r5 r3 r1=>3 | d:=>3 | x:r3 db x1/'); end;
    [Test]
    procedure R_GE_n() begin Two('R_GE_n', 'R', 'gsdgm+', 'n', ' | g:=>3 | s:r3 A E r3 r5 r3 r1=>3 | d:=>3 | g:=>3 | m:r3 A E r3 r5 r3 r1=>3 | +:r2 r4 r6 r2=>2 | x: db x1/'); end;
    [Test]
    procedure R_GE_f() begin Two('R_GE_f', 'R', 'gsdgm+', 'f', ' | g:=>3 | s:r3 A E r3 r5 r3 r1=>3 | d:=>3 | g:=>3 | m:r3 A E r3 r5 r3 r1=>3 | +:r2 r4 r6 r2=>2 | x: db x1/'); end;
    [Test]
    procedure B_SE_n() begin Two('B_SE_n', 'B', 'gsdm+-', 'n', ' | g:r3 r3 c3=>3 | s:A E r3 r5 r3 r1 r3 r3 c3=>3 | d:=>3 | m:A E r3 r5 r3 r1 r3 r3 c3=>3 | +:r4 r6 r4 r2 r4 r4 c4=>4 | -:r5 r3 r1 r5 r5 c5=>5 | x: db x1/'); end;
    [Test]
    procedure B_SE_f() begin Two('B_SE_f', 'B', 'gsdm+-', 'f', ' | g:r3 r3 c3=>3 | s:A E r3 r5 r3 r1 r3 r3 c3=>3 | d:=>3 | m:A E r3 r5 r3 r1 r3 r3 c3=>3 | +:r4 r6 r4 r2 r4 r4 c4=>4 | -:r5 r3 r1 r5 r5 c5=>5 | x: db x1/'); end;
    [Test]
    procedure B_SE_t() begin Two('B_SE_t', 'B', 'gsdm+-', 't', ' | g:r3 r3 c3=>3 | s:A E r3 r5 r3 r1 r3 r3 c3=>3 | d:=>3 | m:A E r3 r5 r3 r1 r3 r3 c3=>3 | +:r4 r6 r4 r2 r4 r4 c4=>4 | -:r5 r3 r1 r5 r5 c5=>5 | x: db x1/'); end;
    [Test]
    procedure B_SE_e() begin Two('B_SE_e', 'B', 'gsdm+-', 'e', ' | g:r3 r3 c3=>3 | s:A E r3 r5 r3 r1 r3 r3 c3=>3 | d:=>3 | m:A=>3 | +:r4 r6 r4 r2 r4 r4 c4=>4 | -:r5 r3 r1 r5 r5 c5=>5 | x: db /'); end;
    [Test]
    procedure B_SE_q() begin Two('B_SE_q', 'B', 'gsdm+-', 'q', ' | g:r3 r3 c3=>3 | s:A E r3 r5 r3 r1 r3 r3 c3=>3 | d:=>3 | m:A r3 r5 r3 r1 r3 r3 c3=>3 | +:r4 r6 r4 r2 r4 r4 c4=>4 | -:r5 r3 r1 r5 r5 c5=>5 | x: db x1/'); end;
    [Test]
    procedure B_ES_n() begin Two('B_ES_n', 'B', 'gds+-gm+', 'n', ' | g:r3 r3 c3=>3 | d:=>3 | s:A E r3 r5 r3 r1 r3 r3 c3=>3 | +:r4 r6 r4 r2 r4 r4 c4=>4 | -:r5 r3 r1 r5 r5 c5=>5 | g:r1 r1 c1 r3 r3 c3=>3 | m:A E r3 r5 r3 r1 r3 r3 c3=>3 | +:r4 r6 r4 r2 r4 r4 c4=>4 | x: db x1/'); end;
    [Test]
    procedure B_ES_f() begin Two('B_ES_f', 'B', 'gds+-gm+', 'f', ' | g:r3 r3 c3=>3 | d:=>3 | s:A E r3 r5 r3 r1 r3 r3 c3=>3 | +:r4 r6 r4 r2 r4 r4 c4=>4 | -:r5 r3 r1 r5 r5 c5=>5 | g:r1 r1 c1 r3 r3 c3=>3 | m:A E r3 r5 r3 r1 r3 r3 c3=>3 | +:r4 r6 r4 r2 r4 r4 c4=>4 | x: db x1/'); end;
    [Test]
    procedure B_ES_t() begin Two('B_ES_t', 'B', 'gds+-gm+', 't', ' | g:r3 r3 c3=>3 | d:=>3 | s:A E r3 r5 r3 r1 r3 r3 c3=>3 | +:r4 r6 r4 r2 r4 r4 c4=>4 | -:r5 r3 r1 r5 r5 c5=>5 | g:r1 r1 c1 r3 r3 c3=>3 | m:A E r3 r5 r3 r1 r3 r3 c3=>3 | +:r4 r6 r4 r2 r4 r4 c4=>4 | x: db x1/'); end;
    [Test]
    procedure B_ES_e() begin Two('B_ES_e', 'B', 'gds+-gm+', 'e', ' | g:r3 r3 c3=>3 | d:=>3 | s:A E r3 r5 r3 r1 r3 r3 c3=>3 | +:r4 r6 r4 r2 r4 r4 c4=>4 | -:r5 r3 r1 r5 r5 c5=>5 | g:r1 r1 c1 r3 r3 c3=>3 | m:A=>3 | +:r4 r6 r4 r2 r4 r4 c4=>4 | x: db /'); end;
    [Test]
    procedure B_SM_n() begin Two('B_SM_n', 'B', 'gs+dm-', 'n', ' | g:r3 r3 c3=>3 | s:A E r3 r5 r3 r1 r3 r3 c3=>3 | +:r4 r6 r4 r2 r4 r4 c4=>4 | d:=>4 | m:A E r4 r6 r4 r2 r4 r4 c4=>4 | -:r5 r3 r1 r5 r5 c5=>5 | x: db /x1'); end;
    [Test]
    procedure B_SM_f() begin Two('B_SM_f', 'B', 'gs+dm-', 'f', ' | g:r3 r3 c3=>3 | s:A E r3 r5 r3 r1 r3 r3 c3=>3 | +:r4 r6 r4 r2 r4 r4 c4=>4 | d:=>4 | m:A E r4 r6 r4 r2 r4 r4 c4=>4 | -:r5 r3 r1 r5 r5 c5=>5 | x: db /x1'); end;
    [Test]
    procedure B_SM_e() begin Two('B_SM_e', 'B', 'gs+dm-', 'e', ' | g:r3 r3 c3=>3 | s:A E r3 r5 r3 r1 r3 r3 c3=>3 | +:r4 r6 r4 r2 r4 r4 c4=>4 | d:=>4 | m:A=>4 | -:r5 r3 r1 r5 r5 c5=>5 | x: db /'); end;
    [Test]
    procedure B_S3_n() begin Two('B_S3_n', 'B', 'gsdsm+-', 'n', ' | g:r3 r3 c3=>3 | s:A E r3 r5 r3 r1 r3 r3 c3=>3 | d:=>3 | s:A E r3 r5 r3 r1 r3 r3 c3=>3 | m:A E r3 r5 r3 r1 r3 r3 c3=>3 | +:r4 r6 r4 r2 r4 r4 c4=>4 | -:r5 r3 r1 r5 r5 c5=>5 | x: db x1/'); end;
    [Test]
    procedure B_S3_f() begin Two('B_S3_f', 'B', 'gsdsm+-', 'f', ' | g:r3 r3 c3=>3 | s:A E r3 r5 r3 r1 r3 r3 c3=>3 | d:=>3 | s:A E r3 r5 r3 r1 r3 r3 c3=>3 | m:A E r3 r5 r3 r1 r3 r3 c3=>3 | +:r4 r6 r4 r2 r4 r4 c4=>4 | -:r5 r3 r1 r5 r5 c5=>5 | x: db x1/'); end;
    [Test]
    procedure B_S3_e() begin Two('B_S3_e', 'B', 'gsdsm+-', 'e', ' | g:r3 r3 c3=>3 | s:A E r3 r5 r3 r1 r3 r3 c3=>3 | d:=>3 | s:A E r3 r5 r3 r1 r3 r3 c3=>3 | m:A=>3 | +:r4 r6 r4 r2 r4 r4 c4=>4 | -:r5 r3 r1 r5 r5 c5=>5 | x: db /'); end;
    [Test]
    procedure B_EE_n() begin Two('B_EE_n', 'B', 'gsdsdm+', 'n', ' | g:r3 r3 c3=>3 | s:A E r3 r5 r3 r1 r3 r3 c3=>3 | d:=>3 | s:A E r3 r5 r3 r1 r3 r3 c3=>3 | d:=>3 | m:A E r3 r5 r3 r1 r3 r3 c3=>3 | +:r4 r6 r4 r2 r4 r4 c4=>4 | x: db x2/'); end;
    [Test]
    procedure B_EE_t() begin Two('B_EE_t', 'B', 'gsdsdm+', 't', ' | g:r3 r3 c3=>3 | s:A E r3 r5 r3 r1 r3 r3 c3=>3 | d:=>3 | s:A E r3 r5 r3 r1 r3 r3 c3=>3 | d:=>3 | m:A E r3 r5 r3 r1 r3 r3 c3=>3 | +:r4 r6 r4 r2 r4 r4 c4=>4 | x: db x2/'); end;
    [Test]
    procedure B_UE_f() begin Two('B_UE_f', 'B', 'gmdm+-', 'f', ' | g:r3 r3 c3=>3 | m:A E r3 r5 r3 r1 r3 r3 c3=>3 | d:=>3 | m:A E r3 r5 r3 r1 r3 r3 c3=>3 | +:r4 r6 r4 r2 r4 r4 c4=>4 | -:r5 r3 r1 r5 r5 c5=>5 | x: db x1/'); end;
    [Test]
    procedure B_UE_e() begin Two('B_UE_e', 'B', 'gmdm+-', 'e', ' | g:r3 r3 c3=>3 | m:A=>3 | d:r3 r5 r3 r1 r3 r3 c3=>3 | m:A=>3 | +:r4 r6 r4 r2 r4 r4 c4=>4 | -:r5 r3 r1 r5 r5 c5=>5 | x: db /'); end;
    [Test]
    procedure B_MV_n() begin Two('B_MV_n', 'B', 'gsd+-s', 'n', ' | g:r3 r3 c3=>3 | s:A E r3 r5 r3 r1 r3 r3 c3=>3 | d:=>3 | +:r4 r6 r4 r2 r4 r4 c4=>4 | -:r5 r3 r1 r5 r5 c5=>5 | s:A E r5 r3 r1 r5 r5 c5=>5 | x: db x1/'); end;
    [Test]
    procedure B_SX_n() begin Two('B_SX_n', 'B', 'gsd', 'n', ' | g:r3 r3 c3=>3 | s:A E r3 r5 r3 r1 r3 r3 c3=>3 | d:=>3 | x: db x1/'); end;
    [Test]
    procedure B_GE_n() begin Two('B_GE_n', 'B', 'gsdgm+', 'n', ' | g:r3 r3 c3=>3 | s:A E r3 r5 r3 r1 r3 r3 c3=>3 | d:=>3 | g:r1 r1 c1 r3 r3 c3=>3 | m:A E r3 r5 r3 r1 r3 r3 c3=>3 | +:r4 r6 r4 r2 r4 r4 c4=>4 | x: db x1/'); end;
    [Test]
    procedure C_SE_n() begin Two('C_SE_n', 'C', 'gsdm+-', 'n', ' | g:c3=>3 | s:A E c3=>3 | d:=>3 | m:A E c3=>3 | +:c4=>4 | -:c5=>5 | x: db x1/'); end;
    [Test]
    procedure C_SE_f() begin Two('C_SE_f', 'C', 'gsdm+-', 'f', ' | g:c3=>3 | s:A E c3=>3 | d:=>3 | m:A E c3=>3 | +:c4=>4 | -:c5=>5 | x: db x1/'); end;
    [Test]
    procedure C_SE_t() begin Two('C_SE_t', 'C', 'gsdm+-', 't', ' | g:c3=>3 | s:A E c3=>3 | d:=>3 | m:A E c3=>3 | +:c4=>4 | -:c5=>5 | x: db x1/'); end;
    [Test]
    procedure C_SE_e() begin Two('C_SE_e', 'C', 'gsdm+-', 'e', ' | g:c3=>3 | s:A E c3=>3 | d:=>3 | m:A=>3 | +:c4=>4 | -:c5=>5 | x: db /'); end;
    [Test]
    procedure C_ES_n() begin Two('C_ES_n', 'C', 'gds+-gm+', 'n', ' | g:c3=>3 | d:=>3 | s:A E c3=>3 | +:c4=>4 | -:c5=>5 | g:c1 c3=>3 | m:A E c3=>3 | +:c4=>4 | x: db x1/'); end;
    [Test]
    procedure C_ES_f() begin Two('C_ES_f', 'C', 'gds+-gm+', 'f', ' | g:c3=>3 | d:=>3 | s:A E c3=>3 | +:c4=>4 | -:c5=>5 | g:c1 c3=>3 | m:A E c3=>3 | +:c4=>4 | x: db x1/'); end;
    [Test]
    procedure C_ES_e() begin Two('C_ES_e', 'C', 'gds+-gm+', 'e', ' | g:c3=>3 | d:=>3 | s:A E c3=>3 | +:c4=>4 | -:c5=>5 | g:c1 c3=>3 | m:A=>3 | +:c4=>4 | x: db /'); end;
    [Test]
    procedure C_SM_n() begin Two('C_SM_n', 'C', 'gs+dm-', 'n', ' | g:c3=>3 | s:A E c3=>3 | +:c4=>4 | d:=>4 | m:A E c4=>4 | -:c5=>5 | x: db /x1'); end;
    [Test]
    procedure C_S3_n() begin Two('C_S3_n', 'C', 'gsdsm+-', 'n', ' | g:c3=>3 | s:A E c3=>3 | d:=>3 | s:A E c3=>3 | m:A E c3=>3 | +:c4=>4 | -:c5=>5 | x: db x1/'); end;
    [Test]
    procedure C_MV_n() begin Two('C_MV_n', 'C', 'gsd+-s', 'n', ' | g:c3=>3 | s:A E c3=>3 | d:=>3 | +:c4=>4 | -:c5=>5 | s:A E c5=>5 | x: db x1/'); end;
    [Test]
    procedure N_SE_n() begin Two('N_SE_n', 'N', 'gsdm+-', 'n', ' | g:=>3 | s:A E=>3 | d:=>3 | m:A E=>3 | +:=>2 | -:=>3 | x: db x1/'); end;
    [Test]
    procedure N_SE_f() begin Two('N_SE_f', 'N', 'gsdm+-', 'f', ' | g:=>3 | s:A E=>3 | d:=>3 | m:A E=>3 | +:=>2 | -:=>3 | x: db x1/'); end;
    [Test]
    procedure N_SE_t() begin Two('N_SE_t', 'N', 'gsdm+-', 't', ' | g:=>3 | s:A E=>3 | d:=>3 | m:A E=>3 | +:=>2 | -:=>3 | x: db x1/'); end;
    [Test]
    procedure N_SE_e() begin Two('N_SE_e', 'N', 'gsdm+-', 'e', ' | g:=>3 | s:A E=>3 | d:=>3 | m:A=>3 | +:=>4 | -:=>3 | x: db /'); end;
    [Test]
    procedure N_ES_n() begin Two('N_ES_n', 'N', 'gds+-gm+', 'n', ' | g:=>3 | d:=>3 | s:A E=>3 | +:=>2 | -:=>3 | g:=>3 | m:A E=>3 | +:=>2 | x: db x1/'); end;
    [Test]
    procedure N_ES_f() begin Two('N_ES_f', 'N', 'gds+-gm+', 'f', ' | g:=>3 | d:=>3 | s:A E=>3 | +:=>2 | -:=>3 | g:=>3 | m:A E=>3 | +:=>2 | x: db x1/'); end;
    [Test]
    procedure N_ES_e() begin Two('N_ES_e', 'N', 'gds+-gm+', 'e', ' | g:=>3 | d:=>3 | s:A E=>3 | +:=>2 | -:=>3 | g:=>3 | m:A=>3 | +:=>4 | x: db /'); end;
    [Test]
    procedure N_SM_n() begin Two('N_SM_n', 'N', 'gs+dm-', 'n', ' | g:=>3 | s:A E=>3 | +:=>2 | d:=>2 | m:A E=>2 | -:=>3 | x: db /x1'); end;
    [Test]
    procedure N_SM_e() begin Two('N_SM_e', 'N', 'gs+dm-', 'e', ' | g:=>3 | s:A E=>3 | +:=>2 | d:=>2 | m:A=>2 | -:=>3 | x: db /'); end;
    [Test]
    procedure N_S3_n() begin Two('N_S3_n', 'N', 'gsdsm+-', 'n', ' | g:=>3 | s:A E=>3 | d:=>3 | s:A E=>3 | m:A E=>3 | +:=>2 | -:=>3 | x: db x1/'); end;
    [Test]
    procedure N_MV_n() begin Two('N_MV_n', 'N', 'gsd+-s', 'n', ' | g:=>3 | s:A E=>3 | d:=>3 | +:=>2 | -:=>3 | s:A E=>3 | x: db x1/'); end;
    [Test]
    procedure H_SE_n() begin Two('H_SE_n', 'H', 'gsdm+-', 'n', ' | g:=>3 | s:r3 H A E H H K r3 r5 r3 r1=>3 | d:=>3 | m:r3 H A E H H K r3 r5 r3 r1=>3 | +:H K r2 r4 r6 r2=>2 | -:H K r3 r5 r3 r1=>3 | x:r3 db x1/'); end;
    [Test]
    procedure H_SE_f() begin Two('H_SE_f', 'H', 'gsdm+-', 'f', ' | g:=>3 | s:r3 H A E H H K r3 r5 r3 r1=>3 | d:=>3 | m:r3 H A E H H K r3 r5 r3 r1=>3 | +:H K r2 r4 r6 r2=>2 | -:H K r3 r5 r3 r1=>3 | x:r3 db x1/'); end;
    [Test]
    procedure H_SE_t() begin Two('H_SE_t', 'H', 'gsdm+-', 't', ' | g:=>3 | s:r3 H A E H H K r3 r5 r3 r1=>3 | d:=>3 | m:r3 H A E H H K r3 r5 r3 r1=>3 | +:H K r2 r4 r6 r2=>2 | -:H K r3 r5 r3 r1=>3 | x:r3 db x1/'); end;
    [Test]
    procedure H_SE_e() begin Two('H_SE_e', 'H', 'gsdm+-', 'e', ' | g:=>3 | s:r3 H A E H H K r3 r5 r3 r1=>3 | d:=>3 | m:r3 H A=>3 | +:H K H K r4 r6 r4 r2=>4 | -:H K r3 r5 r3 r1=>3 | x:r3 db /'); end;
    [Test]
    procedure H_SE_q() begin Two('H_SE_q', 'H', 'gsdm+-', 'q', ' | g:=>3 | s:r3 H A E H H K r3 r5 r3 r1=>3 | d:=>3 | m:r3 H A H K r3 r5 r3 r1=>3 | +:H K r2 r4 r6 r2=>2 | -:H K r3 r5 r3 r1=>3 | x:r3 db x1/'); end;
    [Test]
    procedure H_ES_n() begin Two('H_ES_n', 'H', 'gds+-gm+', 'n', ' | g:=>3 | d:=>3 | s:r3 H A E H H K r3 r5 r3 r1=>3 | +:H K r2 r4 r6 r2=>2 | -:H K r3 r5 r3 r1=>3 | g:=>3 | m:r3 H A E H H K r3 r5 r3 r1=>3 | +:H K r2 r4 r6 r2=>2 | x: db x1/'); end;
    [Test]
    procedure H_ES_f() begin Two('H_ES_f', 'H', 'gds+-gm+', 'f', ' | g:=>3 | d:=>3 | s:r3 H A E H H K r3 r5 r3 r1=>3 | +:H K r2 r4 r6 r2=>2 | -:H K r3 r5 r3 r1=>3 | g:=>3 | m:r3 H A E H H K r3 r5 r3 r1=>3 | +:H K r2 r4 r6 r2=>2 | x: db x1/'); end;
    [Test]
    procedure H_ES_e() begin Two('H_ES_e', 'H', 'gds+-gm+', 'e', ' | g:=>3 | d:=>3 | s:r3 H A E H H K r3 r5 r3 r1=>3 | +:H K r2 r4 r6 r2=>2 | -:H K r3 r5 r3 r1=>3 | g:=>3 | m:r3 H A=>3 | +:H K H K r4 r6 r4 r2=>4 | x:r4 db /'); end;
    [Test]
    procedure H_SM_n() begin Two('H_SM_n', 'H', 'gs+dm-', 'n', ' | g:=>3 | s:r3 H A E H H K r3 r5 r3 r1=>3 | +:H K r2 r4 r6 r2=>2 | d:=>2 | m:H A E H H K r2 r4 r6 r2=>2 | -:H K r3 r5 r3 r1=>3 | x:r3 db /x1'); end;
    [Test]
    procedure H_SM_f() begin Two('H_SM_f', 'H', 'gs+dm-', 'f', ' | g:=>3 | s:r3 H A E H H K r3 r5 r3 r1=>3 | +:H K r2 r4 r6 r2=>2 | d:=>2 | m:H A E H H K r2 r4 r6 r2=>2 | -:H K r3 r5 r3 r1=>3 | x:r3 db /x1'); end;
    [Test]
    procedure H_S3_n() begin Two('H_S3_n', 'H', 'gsdsm+-', 'n', ' | g:=>3 | s:r3 H A E H H K r3 r5 r3 r1=>3 | d:=>3 | s:r3 H A E H H K r3 r5 r3 r1=>3 | m:r3 H A E H H K r3 r5 r3 r1=>3 | +:H K r2 r4 r6 r2=>2 | -:H K r3 r5 r3 r1=>3 | x:r3 db x1/'); end;
    [Test]
    procedure H_S3_f() begin Two('H_S3_f', 'H', 'gsdsm+-', 'f', ' | g:=>3 | s:r3 H A E H H K r3 r5 r3 r1=>3 | d:=>3 | s:r3 H A E H H K r3 r5 r3 r1=>3 | m:r3 H A E H H K r3 r5 r3 r1=>3 | +:H K r2 r4 r6 r2=>2 | -:H K r3 r5 r3 r1=>3 | x:r3 db x1/'); end;
    [Test]
    procedure H_EE_f() begin Two('H_EE_f', 'H', 'gsdsdm+', 'f', ' | g:=>3 | s:r3 H A E H H K r3 r5 r3 r1=>3 | d:=>3 | s:r3 H A E H H K r3 r5 r3 r1=>3 | d:=>3 | m:r3 H A E H H K r3 r5 r3 r1=>3 | +:H K r2 r4 r6 r2=>2 | x: db x2/'); end;
    [Test]
    procedure H_MV_n() begin Two('H_MV_n', 'H', 'gsd+-s', 'n', ' | g:=>3 | s:r3 H A E H H K r3 r5 r3 r1=>3 | d:=>3 | +:H K r2 r4 r6 r2=>2 | -:H K r3 r5 r3 r1=>3 | s:r3 H A E H H K r3 r5 r3 r1=>3 | x:r3 db x1/'); end;
    [Test]
    procedure K_SE_n() begin Two('K_SE_n', 'K', 'gsdm+-', 'n', ' | g:=>3 | s:r3 A E K r3 r5 r3 r1=>3 | d:=>3 | m:r3 A E K r3 r5 r3 r1=>3 | +:K r2 r4 r6 r2=>2 | -:K r3 r5 r3 r1=>3 | x:r3 db x1/'); end;
    [Test]
    procedure K_SE_f() begin Two('K_SE_f', 'K', 'gsdm+-', 'f', ' | g:=>3 | s:r3 A E K r3 r5 r3 r1=>3 | d:=>3 | m:r3 A E K r3 r5 r3 r1=>3 | +:K r2 r4 r6 r2=>2 | -:K r3 r5 r3 r1=>3 | x:r3 db x1/'); end;
    [Test]
    procedure K_SE_t() begin Two('K_SE_t', 'K', 'gsdm+-', 't', ' | g:=>3 | s:r3 A E K r3 r5 r3 r1=>3 | d:=>3 | m:r3 A E K r3 r5 r3 r1=>3 | +:K r2 r4 r6 r2=>2 | -:K r3 r5 r3 r1=>3 | x:r3 db x1/'); end;
    [Test]
    procedure K_SE_e() begin Two('K_SE_e', 'K', 'gsdm+-', 'e', ' | g:=>3 | s:r3 A E K r3 r5 r3 r1=>3 | d:=>3 | m:r3 A=>3 | +:K K r4 r6 r4 r2=>4 | -:K r3 r5 r3 r1=>3 | x:r3 db /'); end;
    [Test]
    procedure K_SE_q() begin Two('K_SE_q', 'K', 'gsdm+-', 'q', ' | g:=>3 | s:r3 A E K r3 r5 r3 r1=>3 | d:=>3 | m:r3 A K r3 r5 r3 r1=>3 | +:K r2 r4 r6 r2=>2 | -:K r3 r5 r3 r1=>3 | x:r3 db x1/'); end;
    [Test]
    procedure K_S3_f() begin Two('K_S3_f', 'K', 'gsdsm+-', 'f', ' | g:=>3 | s:r3 A E K r3 r5 r3 r1=>3 | d:=>3 | s:r3 A E K r3 r5 r3 r1=>3 | m:r3 A E K r3 r5 r3 r1=>3 | +:K r2 r4 r6 r2=>2 | -:K r3 r5 r3 r1=>3 | x:r3 db x1/'); end;
    [Test]
    procedure K_EE_f() begin Two('K_EE_f', 'K', 'gsdsdm+', 'f', ' | g:=>3 | s:r3 A E K r3 r5 r3 r1=>3 | d:=>3 | s:r3 A E K r3 r5 r3 r1=>3 | d:=>3 | m:r3 A E K r3 r5 r3 r1=>3 | +:K r2 r4 r6 r2=>2 | x: db x2/'); end;
    [Test]
    procedure K_ES_f() begin Two('K_ES_f', 'K', 'gds+-gm+', 'f', ' | g:=>3 | d:=>3 | s:r3 A E K r3 r5 r3 r1=>3 | +:K r2 r4 r6 r2=>2 | -:K r3 r5 r3 r1=>3 | g:=>3 | m:r3 A E K r3 r5 r3 r1=>3 | +:K r2 r4 r6 r2=>2 | x: db x1/'); end;
    [Test]
    procedure K_MV_n() begin Two('K_MV_n', 'K', 'gsd+-s', 'n', ' | g:=>3 | s:r3 A E K r3 r5 r3 r1=>3 | d:=>3 | +:K r2 r4 r6 r2=>2 | -:K r3 r5 r3 r1=>3 | s:r3 A E K r3 r5 r3 r1=>3 | x:r3 db x1/'); end;
    [Test]
    procedure F_SE_n() begin Two('F_SE_n', 'F', 'gsdm+-', 'n', ' | g:=>3 | s:r3 A E r3 r5 r3 r1=>3 | d:=>3 | m:r3 A E r3 r5 r3 r1=>3 | +:r2 r4 r6 r2=>2 | -:r3 r5 r3 r1=>3 | x:r3 db x1/'); end;
    [Test]
    procedure F_SE_f() begin Two('F_SE_f', 'F', 'gsdm+-', 'f', ' | g:=>3 | s:r3 A E r3 r5 r3 r1=>3 | d:=>3 | m:r3 A E r3 r5 r3 r1=>3 | +:r2 r4 r6 r2=>2 | -:r3 r5 r3 r1=>3 | x:r3 db x1/'); end;
    [Test]
    procedure F_SE_t() begin Two('F_SE_t', 'F', 'gsdm+-', 't', ' | g:=>3 | s:r3 A E r3 r5 r3 r1=>3 | d:=>3 | m:r3 A E r3 r5 r3 r1=>3 | +:r2 r4 r6 r2=>2 | -:r3 r5 r3 r1=>3 | x:r3 db x1/'); end;
    [Test]
    procedure F_SE_e() begin Two('F_SE_e', 'F', 'gsdm+-', 'e', ' | g:=>3 | s:r3 A E r3 r5 r3 r1=>3 | d:=>3 | m:r3 A=>3 | +:r4 r6 r4 r2=>4 | -:r3 r5 r3 r1=>3 | x:r3 db /'); end;
    [Test]
    procedure F_SE_q() begin Two('F_SE_q', 'F', 'gsdm+-', 'q', ' | g:=>3 | s:r3 A E r3 r5 r3 r1=>3 | d:=>3 | m:r3 A r3 r5 r3 r1=>3 | +:r2 r4 r6 r2=>2 | -:r3 r5 r3 r1=>3 | x:r3 db x1/'); end;
    [Test]
    procedure F_S3_f() begin Two('F_S3_f', 'F', 'gsdsm+-', 'f', ' | g:=>3 | s:r3 A E r3 r5 r3 r1=>3 | d:=>3 | s:r3 A E r3 r5 r3 r1=>3 | m:r3 A E r3 r5 r3 r1=>3 | +:r2 r4 r6 r2=>2 | -:r3 r5 r3 r1=>3 | x:r3 db x1/'); end;
    [Test]
    procedure F_EE_f() begin Two('F_EE_f', 'F', 'gsdsdm+', 'f', ' | g:=>3 | s:r3 A E r3 r5 r3 r1=>3 | d:=>3 | s:r3 A E r3 r5 r3 r1=>3 | d:=>3 | m:r3 A E r3 r5 r3 r1=>3 | +:r2 r4 r6 r2=>2 | x: db x2/'); end;
    [Test]
    procedure F_MV_n() begin Two('F_MV_n', 'F', 'gsd+-s', 'n', ' | g:=>3 | s:r3 A E r3 r5 r3 r1=>3 | d:=>3 | +:r2 r4 r6 r2=>2 | -:r3 r5 r3 r1=>3 | s:r3 A E r3 r5 r3 r1=>3 | x:r3 db x1/'); end;
    [Test]
    procedure G_SE_n() begin Two('G_SE_n', 'G', 'gsdm+-', 'n', ' | g:r3 r3 c3=>3 | s:H A E H H r3 r5 r3 r1 r3 r3 c3=>3 | d:=>3 | m:H A E H H r3 r5 r3 r1 r3 r3 c3=>3 | +:H r4 r6 r4 r2 r4 r4 c4=>4 | -:H r5 r3 r1 r5 r5 c5=>5 | x: db x1/'); end;
    [Test]
    procedure G_SE_f() begin Two('G_SE_f', 'G', 'gsdm+-', 'f', ' | g:r3 r3 c3=>3 | s:H A E H H r3 r5 r3 r1 r3 r3 c3=>3 | d:=>3 | m:H A E H H r3 r5 r3 r1 r3 r3 c3=>3 | +:H r4 r6 r4 r2 r4 r4 c4=>4 | -:H r5 r3 r1 r5 r5 c5=>5 | x: db x1/'); end;
    [Test]
    procedure G_SE_t() begin Two('G_SE_t', 'G', 'gsdm+-', 't', ' | g:r3 r3 c3=>3 | s:H A E H H r3 r5 r3 r1 r3 r3 c3=>3 | d:=>3 | m:H A E H H r3 r5 r3 r1 r3 r3 c3=>3 | +:H r4 r6 r4 r2 r4 r4 c4=>4 | -:H r5 r3 r1 r5 r5 c5=>5 | x: db x1/'); end;
    [Test]
    procedure G_SE_e() begin Two('G_SE_e', 'G', 'gsdm+-', 'e', ' | g:r3 r3 c3=>3 | s:H A E H H r3 r5 r3 r1 r3 r3 c3=>3 | d:=>3 | m:H A=>3 | +:H H r4 r6 r4 r2 r4 r4 c4=>4 | -:H r5 r3 r1 r5 r5 c5=>5 | x: db /'); end;
    [Test]
    procedure G_SE_q() begin Two('G_SE_q', 'G', 'gsdm+-', 'q', ' | g:r3 r3 c3=>3 | s:H A E H H r3 r5 r3 r1 r3 r3 c3=>3 | d:=>3 | m:H A H r3 r5 r3 r1 r3 r3 c3=>3 | +:H r4 r6 r4 r2 r4 r4 c4=>4 | -:H r5 r3 r1 r5 r5 c5=>5 | x: db x1/'); end;
    [Test]
    procedure G_S3_f() begin Two('G_S3_f', 'G', 'gsdsm+-', 'f', ' | g:r3 r3 c3=>3 | s:H A E H H r3 r5 r3 r1 r3 r3 c3=>3 | d:=>3 | s:H A E H H r3 r5 r3 r1 r3 r3 c3=>3 | m:H A E H H r3 r5 r3 r1 r3 r3 c3=>3 | +:H r4 r6 r4 r2 r4 r4 c4=>4 | -:H r5 r3 r1 r5 r5 c5=>5 | x: db x1/'); end;
    [Test]
    procedure G_EE_f() begin Two('G_EE_f', 'G', 'gsdsdm+', 'f', ' | g:r3 r3 c3=>3 | s:H A E H H r3 r5 r3 r1 r3 r3 c3=>3 | d:=>3 | s:H A E H H r3 r5 r3 r1 r3 r3 c3=>3 | d:=>3 | m:H A E H H r3 r5 r3 r1 r3 r3 c3=>3 | +:H r4 r6 r4 r2 r4 r4 c4=>4 | x: db x2/'); end;
    [Test]
    procedure G_MV_n() begin Two('G_MV_n', 'G', 'gsd+-s', 'n', ' | g:r3 r3 c3=>3 | s:H A E H H r3 r5 r3 r1 r3 r3 c3=>3 | d:=>3 | +:H r4 r6 r4 r2 r4 r4 c4=>4 | -:H r5 r3 r1 r5 r5 c5=>5 | s:H A E H H r5 r3 r1 r5 r5 c5=>5 | x: db x1/'); end;
    [Test]
    procedure L_SE_n() begin Two('L_SE_n', 'L', 'gsdm+-', 'n', ' | g:=>3 | s:r3 H A E H H r3 r5 r3 r1=>3 | d:=>3 | m:M r3 H A E H H r4 r6 r4 r2=>4 | +:H=>4 | -:H=>4 | x:r4 db x1/'); end;
    [Test]
    procedure L_SE_f() begin Two('L_SE_f', 'L', 'gsdm+-', 'f', ' | g:=>3 | s:r3 H A E H H r3 r5 r3 r1=>3 | d:=>3 | m:M r3 H A E H H r4 r6 r4 r2=>4 | +:H=>4 | -:H=>4 | x:r4 db x1/'); end;
    [Test]
    procedure L_SE_t() begin Two('L_SE_t', 'L', 'gsdm+-', 't', ' | g:=>3 | s:r3 H A E H H r3 r5 r3 r1=>3 | d:=>3 | m:M r3 H A E H H r4 r6 r4 r2=>4 | +:H=>4 | -:H=>4 | x:r4 db x1/'); end;
    [Test]
    procedure L_SE_e() begin Two('L_SE_e', 'L', 'gsdm+-', 'e', ' | g:=>3 | s:r3 H A E H H r3 r5 r3 r1=>3 | d:=>3 | m:M r3 H A=>3 | +:H H r4 r6 r4 r2=>4 | -:H r3 r5 r3 r1=>3 | x:r3 db /'); end;
    [Test]
    procedure L_SE_q() begin Two('L_SE_q', 'L', 'gsdm+-', 'q', ' | g:=>3 | s:r3 H A E H H r3 r5 r3 r1=>3 | d:=>3 | m:M r3 H A H r4 r6 r4 r2=>4 | +:H=>4 | -:H=>4 | x:r4 db x1/'); end;
    [Test]
    procedure L_S3_f() begin Two('L_S3_f', 'L', 'gsdsm+-', 'f', ' | g:=>3 | s:r3 H A E H H r3 r5 r3 r1=>3 | d:=>3 | s:M r3 H A E H H r4 r6 r4 r2=>4 | m:r4 H A E H H r4 r6 r4 r2=>4 | +:H=>4 | -:H=>4 | x:r4 db x1/'); end;
    [Test]
    procedure H_V1_n() begin Two('H_V1_n', 'H', 'gs1m+-', 'n', ' | g:=>3 | s:r3 H A E H H K r3 r5 r3 r1=>3 | 1:=>3 | m:r3 H A E H H K r3 r5 r3 r1=>3 | +:H K r2 r4 r6 r2=>2 | -:H K r3 r5 r3 r1=>3 | x:r3 db /'); end;
    [Test]
    procedure H_V1_f() begin Two('H_V1_f', 'H', 'gs1m+-', 'f', ' | g:=>3 | s:r3 H A E H H K r3 r5 r3 r1=>3 | 1:=>3 | m:r3 H A E H H K r3 r5 r3 r1=>3 | +:H K r2 r4 r6 r2=>2 | -:H K r3 r5 r3 r1=>3 | x:r3 db /'); end;
    [Test]
    procedure H_S2_n() begin Two('H_S2_n', 'H', 'gsdsgm+', 'n', ' | g:=>3 | s:r3 H A E H H K r3 r5 r3 r1=>3 | d:=>3 | s:r3 H A E H H K r3 r5 r3 r1=>3 | g:=>3 | m:r3 H A E H H K r3 r5 r3 r1=>3 | +:H K r2 r4 r6 r2=>2 | x: db x1/'); end;
    [Test]
    procedure H_S2_f() begin Two('H_S2_f', 'H', 'gsdsgm+', 'f', ' | g:=>3 | s:r3 H A E H H K r3 r5 r3 r1=>3 | d:=>3 | s:r3 H A E H H K r3 r5 r3 r1=>3 | g:=>3 | m:r3 H A E H H K r3 r5 r3 r1=>3 | +:H K r2 r4 r6 r2=>2 | x: db x1/'); end;
    [Test]
    procedure H_S3_e() begin Two('H_S3_e', 'H', 'gsdsm+-', 'e', ' | g:=>3 | s:r3 H A E H H K r3 r5 r3 r1=>3 | d:=>3 | s:r3 H A E H H K r3 r5 r3 r1=>3 | m:r3 H A=>3 | +:H K H K r4 r6 r4 r2=>4 | -:H K r3 r5 r3 r1=>3 | x:r3 db /'); end;
    [Test]
    procedure H_EE_e() begin Two('H_EE_e', 'H', 'gsdmsm+', 'e', ' | g:=>3 | s:r3 H A E H H K r3 r5 r3 r1=>3 | d:=>3 | m:r3 H A=>3 | s:H K r3 r5 r3 r1 r3 H A E H H K r3 r5 r3 r1=>3 | m:r3 H A=>3 | +:H K H K r4 r6 r4 r2=>4 | x:r4 db /'); end;
    [Test]
    procedure H_GE_f() begin Two('H_GE_f', 'H', 'gsdgm+', 'f', ' | g:=>3 | s:r3 H A E H H K r3 r5 r3 r1=>3 | d:=>3 | g:=>3 | m:r3 H A E H H K r3 r5 r3 r1=>3 | +:H K r2 r4 r6 r2=>2 | x: db x1/'); end;
    [Test]
    procedure H_GE_n() begin Two('H_GE_n', 'H', 'gsdgm+', 'n', ' | g:=>3 | s:r3 H A E H H K r3 r5 r3 r1=>3 | d:=>3 | g:=>3 | m:r3 H A E H H K r3 r5 r3 r1=>3 | +:H K r2 r4 r6 r2=>2 | x: db x1/'); end;
    [Test]
    procedure H_DG_f() begin Two('H_DG_f', 'H', 'gdm+-', 'f', ' | g:=>3 | d:=>3 | m:r3 H A E H H K r3 r5 r3 r1=>3 | +:H K r2 r4 r6 r2=>2 | -:H K r3 r5 r3 r1=>3 | x:r3 db x1/'); end;
    [Test]
    procedure H_DG_n() begin Two('H_DG_n', 'H', 'gdm+-', 'n', ' | g:=>3 | d:=>3 | m:r3 H A E H H K r3 r5 r3 r1=>3 | +:H K r2 r4 r6 r2=>2 | -:H K r3 r5 r3 r1=>3 | x:r3 db x1/'); end;
    [Test]
    procedure X_C_n() begin One('X_C_n', 'X', 'gm+-', 'n', ' | g:=>3 | m:r3 A E r3 r5 r3 r1=>3 | +:r2 r4 r6 r2=>2 | -:r3 r5 r3 r1=>3 | x:r3 db '); end;
    [Test]
    procedure X_C_f() begin One('X_C_f', 'X', 'gm+-', 'f', ' | g:=>3 | m:r3 A E r3 r5 r3 r1=>3 | +:r2 r4 r6 r2=>2 | -:r3 r5 r3 r1=>3 | x:r3 db '); end;
    [Test]
    procedure X_SE_n() begin One('X_SE_n', 'X', 'gsdm+-', 'n', ' | g:=>3 | s:r3 A E r3 r5 r3 r1=>3 | d:=>3 | m:r3 A E r3 r5 r3 r1=>3 | +:r2 r4 r6 r2=>2 | -:r3 r5 r3 r1=>3 | x:r3 db x1'); end;
    [Test]
    procedure X_SE_f() begin One('X_SE_f', 'X', 'gsdm+-', 'f', ' | g:=>3 | s:r3 A E r3 r5 r3 r1=>3 | d:=>3 | m:r3 A E r3 r5 r3 r1=>3 | +:r2 r4 r6 r2=>2 | -:r3 r5 r3 r1=>3 | x:r3 db x1'); end;
    [Test]
    procedure X_SE_t() begin One('X_SE_t', 'X', 'gsdm+-', 't', ' | g:=>3 | s:r3 A E r3 r5 r3 r1=>3 | d:=>3 | m:r3 A E r3 r5 r3 r1=>3 | +:r2 r4 r6 r2=>2 | -:r3 r5 r3 r1=>3 | x:r3 db x1'); end;
    [Test]
    procedure X_MU_f() begin One('X_MU_f', 'X', 'g+-m+', 'f', ' | g:=>3 | +:r2 r4 r6 r2=>2 | -:r3 r5 r3 r1=>3 | m:r3 A E r3 r5 r3 r1=>3 | +:r2 r4 r6 r2=>2 | x: db '); end;
    [Test]
    procedure Y_C_n() begin One('Y_C_n', 'Y', 'gm+-', 'n', ' | g:=>3 | m:r3 A E r3 r5 r3 r1=>3 | +:r2 r4 r6 r2=>2 | -:r3 r5 r3 r1=>3 | x:r3 db '); end;
    [Test]
    procedure Y_C_f() begin One('Y_C_f', 'Y', 'gm+-', 'f', ' | g:=>3 | m:r3 A E r3 r5 r3 r1=>3 | +:r2 r4 r6 r2=>2 | -:r3 r5 r3 r1=>3 | x:r3 db '); end;
    [Test]
    procedure Y_SE_n() begin One('Y_SE_n', 'Y', 'gsdm+-', 'n', ' | g:=>3 | s:r3 A E r3 r5 r3 r1=>3 | d:=>3 | m:r3 A E r3 r5 r3 r1=>3 | +:r2 r4 r6 r2=>2 | -:r3 r5 r3 r1=>3 | x:r3 db x1'); end;
    [Test]
    procedure Y_SE_f() begin One('Y_SE_f', 'Y', 'gsdm+-', 'f', ' | g:=>3 | s:r3 A E r3 r5 r3 r1=>3 | d:=>3 | m:r3 A E r3 r5 r3 r1=>3 | +:r2 r4 r6 r2=>2 | -:r3 r5 r3 r1=>3 | x:r3 db x1'); end;
    [Test]
    procedure Y_SE_t() begin One('Y_SE_t', 'Y', 'gsdm+-', 't', ' | g:=>3 | s:r3 A E r3 r5 r3 r1=>3 | d:=>3 | m:r3 A E r3 r5 r3 r1=>3 | +:r2 r4 r6 r2=>2 | -:r3 r5 r3 r1=>3 | x:r3 db x1'); end;
    [Test]
    procedure Y_MU_f() begin One('Y_MU_f', 'Y', 'g+-m+', 'f', ' | g:=>3 | +:r2 r4 r6 r2=>2 | -:r3 r5 r3 r1=>3 | m:r3 A E r3 r5 r3 r1=>3 | +:r2 r4 r6 r2=>2 | x: db '); end;
    [Test]
    procedure W_C_n() begin One('W_C_n', 'W', 'gm+-', 'n', ' | g:=>3 | m:r3 H A E H H r3 r5 r3 r1=>3 | +:H r2 r4 r6 r2=>2 | -:H r3 r5 r3 r1=>3 | x:r3 db '); end;
    [Test]
    procedure W_C_f() begin One('W_C_f', 'W', 'gm+-', 'f', ' | g:=>3 | m:r3 H A E H H r3 r5 r3 r1=>3 | +:H r2 r4 r6 r2=>2 | -:H r3 r5 r3 r1=>3 | x:r3 db '); end;
    [Test]
    procedure W_SE_n() begin One('W_SE_n', 'W', 'gsdm+-', 'n', ' | g:=>3 | s:r3 H A E H H r3 r5 r3 r1=>3 | d:=>3 | m:r3 H A E H H r3 r5 r3 r1=>3 | +:H r2 r4 r6 r2=>2 | -:H r3 r5 r3 r1=>3 | x:r3 db x1'); end;
    [Test]
    procedure W_SE_f() begin One('W_SE_f', 'W', 'gsdm+-', 'f', ' | g:=>3 | s:r3 H A E H H r3 r5 r3 r1=>3 | d:=>3 | m:r3 H A E H H r3 r5 r3 r1=>3 | +:H r2 r4 r6 r2=>2 | -:H r3 r5 r3 r1=>3 | x:r3 db x1'); end;
    [Test]
    procedure W_SE_t() begin One('W_SE_t', 'W', 'gsdm+-', 't', ' | g:=>3 | s:r3 H A E H H r3 r5 r3 r1=>3 | d:=>3 | m:r3 H A E H H r3 r5 r3 r1=>3 | +:H r2 r4 r6 r2=>2 | -:H r3 r5 r3 r1=>3 | x:r3 db x1'); end;
    [Test]
    procedure W_MU_f() begin One('W_MU_f', 'W', 'g+-m+', 'f', ' | g:=>3 | +:H r2 r4 r6 r2=>2 | -:H r3 r5 r3 r1=>3 | m:r3 H A E H H r3 r5 r3 r1=>3 | +:H r2 r4 r6 r2=>2 | x: db '); end;
    [Test]
    procedure V_C_n() begin One('V_C_n', 'V', 'gm+-', 'n', ' | g:=>3 | m:r3 A E K r3 r5 r3 r1=>3 | +:K r2 r4 r6 r2=>2 | -:K r3 r5 r3 r1=>3 | x:r3 db '); end;
    [Test]
    procedure V_C_f() begin One('V_C_f', 'V', 'gm+-', 'f', ' | g:=>3 | m:r3 A E K r3 r5 r3 r1=>3 | +:K r2 r4 r6 r2=>2 | -:K r3 r5 r3 r1=>3 | x:r3 db '); end;
    [Test]
    procedure V_SE_n() begin One('V_SE_n', 'V', 'gsdm+-', 'n', ' | g:=>3 | s:r3 A E K r3 r5 r3 r1=>3 | d:=>3 | m:r3 A E K r3 r5 r3 r1=>3 | +:K r2 r4 r6 r2=>2 | -:K r3 r5 r3 r1=>3 | x:r3 db x1'); end;
    [Test]
    procedure V_SE_f() begin One('V_SE_f', 'V', 'gsdm+-', 'f', ' | g:=>3 | s:r3 A E K r3 r5 r3 r1=>3 | d:=>3 | m:r3 A E K r3 r5 r3 r1=>3 | +:K r2 r4 r6 r2=>2 | -:K r3 r5 r3 r1=>3 | x:r3 db x1'); end;
    [Test]
    procedure V_SE_t() begin One('V_SE_t', 'V', 'gsdm+-', 't', ' | g:=>3 | s:r3 A E K r3 r5 r3 r1=>3 | d:=>3 | m:r3 A E K r3 r5 r3 r1=>3 | +:K r2 r4 r6 r2=>2 | -:K r3 r5 r3 r1=>3 | x:r3 db x1'); end;
    [Test]
    procedure V_MU_f() begin One('V_MU_f', 'V', 'g+-m+', 'f', ' | g:=>3 | +:K r2 r4 r6 r2=>2 | -:K r3 r5 r3 r1=>3 | m:r3 A E K r3 r5 r3 r1=>3 | +:K r2 r4 r6 r2=>2 | x: db '); end;
    [Test]
    procedure T_C_n() begin One('T_C_n', 'T', 'gm+-', 'n', ' | g:r3 r3 c3=>3 | m:A E r3 r5 r3 r1 r3 r3 c3=>3 | +:r4 r6 r4 r2 r4 r4 c4=>4 | -:r5 r3 r1 r5 r5 c5=>5 | x: db '); end;
    [Test]
    procedure T_C_f() begin One('T_C_f', 'T', 'gm+-', 'f', ' | g:r3 r3 c3=>3 | m:A E r3 r5 r3 r1 r3 r3 c3=>3 | +:r4 r6 r4 r2 r4 r4 c4=>4 | -:r5 r3 r1 r5 r5 c5=>5 | x: db '); end;
    [Test]
    procedure T_SE_n() begin One('T_SE_n', 'T', 'gsdm+-', 'n', ' | g:r3 r3 c3=>3 | s:A E r3 r5 r3 r1 r3 r3 c3=>3 | d:=>3 | m:A E r3 r5 r3 r1 r3 r3 c3=>3 | +:r4 r6 r4 r2 r4 r4 c4=>4 | -:r5 r3 r1 r5 r5 c5=>5 | x: db x1'); end;
    [Test]
    procedure T_SE_f() begin One('T_SE_f', 'T', 'gsdm+-', 'f', ' | g:r3 r3 c3=>3 | s:A E r3 r5 r3 r1 r3 r3 c3=>3 | d:=>3 | m:A E r3 r5 r3 r1 r3 r3 c3=>3 | +:r4 r6 r4 r2 r4 r4 c4=>4 | -:r5 r3 r1 r5 r5 c5=>5 | x: db x1'); end;
    [Test]
    procedure T_FL_n() begin One('T_FL_n', 'T', 'm+-', 'n', ' | m:A E r1 r3 r5 r1 r1 c1=>1 | +:r2 r4 r6 r2 r2 c2=>2 | -:r3 r5 r3 r1 r3 r3 c3=>3 | x: db '); end;
    [Test]
    procedure T_MU_f() begin One('T_MU_f', 'T', 'g+-m+', 'f', ' | g:r3 r3 c3=>3 | +:r4 r6 r4 r2 r4 r4 c4=>4 | -:r5 r3 r1 r5 r5 c5=>5 | m:A E r5 r3 r1 r5 r5 c5=>5 | +:r6 r4 r2 r6 r6 c6=>6 | x: db '); end;
    [Test]
    procedure F_C_n() begin One('F_C_n', 'F', 'gm+-', 'n', ' | g:=>3 | m:r3 A E r3 r5 r3 r1=>3 | +:r2 r4 r6 r2=>2 | -:r3 r5 r3 r1=>3 | x:r3 db '); end;
    [Test]
    procedure F_C_f() begin One('F_C_f', 'F', 'gm+-', 'f', ' | g:=>3 | m:r3 A E r3 r5 r3 r1=>3 | +:r2 r4 r6 r2=>2 | -:r3 r5 r3 r1=>3 | x:r3 db '); end;
    [Test]
    procedure F_C_t() begin One('F_C_t', 'F', 'gm+-', 't', ' | g:=>3 | m:r3 A E r3 r5 r3 r1=>3 | +:r2 r4 r6 r2=>2 | -:r3 r5 r3 r1=>3 | x:r3 db '); end;
    [Test]
    procedure F_C_e() begin One('F_C_e', 'F', 'gm+-', 'e', ' | g:=>3 | m:r3 A=>3 | +:r4 r6 r4 r2=>4 | -:r3 r5 r3 r1=>3 | x:r3 db '); end;
    [Test]
    procedure F_C_q() begin One('F_C_q', 'F', 'gm+-', 'q', ' | g:=>3 | m:r3 A r3 r5 r3 r1=>3 | +:r2 r4 r6 r2=>2 | -:r3 r5 r3 r1=>3 | x:r3 db '); end;
    [Test]
    procedure F_MU_f() begin One('F_MU_f', 'F', 'g+-m+', 'f', ' | g:=>3 | +:r2 r4 r6 r2=>2 | -:r3 r5 r3 r1=>3 | m:r3 A E r3 r5 r3 r1=>3 | +:r2 r4 r6 r2=>2 | x: db '); end;
    [Test]
    procedure F_FL_n() begin One('F_FL_n', 'F', 'm+-', 'n', ' | m:A E r1 r3 r5 r1=>1 | +:r2 r4 r6 r2=>2 | -:r3 r5 r3 r1=>3 | x:r3 db '); end;
    [Test]
    procedure F_FL_f() begin One('F_FL_f', 'F', 'm+-', 'f', ' | m:A E r1 r3 r5 r1=>1 | +:r2 r4 r6 r2=>2 | -:r3 r5 r3 r1=>3 | x:r3 db '); end;
    [Test]
    procedure F_EO_n() begin One('F_EO_n', 'F', 'gdm+-', 'n', ' | g:=>3 | d:=>3 | m:r3 A E r3 r5 r3 r1=>3 | +:r2 r4 r6 r2=>2 | -:r3 r5 r3 r1=>3 | x:r3 db x1'); end;
    [Test]
    procedure F_EO_f() begin One('F_EO_f', 'F', 'gdm+-', 'f', ' | g:=>3 | d:=>3 | m:r3 A E r3 r5 r3 r1=>3 | +:r2 r4 r6 r2=>2 | -:r3 r5 r3 r1=>3 | x:r3 db x1'); end;
}
