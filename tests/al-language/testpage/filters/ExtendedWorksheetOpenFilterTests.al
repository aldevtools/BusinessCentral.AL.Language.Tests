// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-setrange-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); ExtendedWorksheetOpenFilterFixtures.al; "XA HXB Host" and "XA HXB Prov" of
//   ExtendedWorksheetBlankCellFixtures.al
// Probe: what happens to a filter group 0 filter that a card part of a Worksheet over a temporary host table sets on its own
//   record (al-runner issue 8230).
// Rule measured, first half (every cell except H_, HP_ and V_ opens a host that has no rows): a filter that the part's OnOpenPage sets is
//   visible in OnOpenPage and is gone at the part's first OnAfterGetCurrRecord of the open. This holds for a filter that no row
//   passes, that another row passes or that the linked row passes, for SubPageLink field and const, a Provider and a temporary
//   part table. Every later moment equals the same part without a filter. A filter that an action of the part sets after the
//   open stays, with one measured exception: SetRange("Entry No.", 3) (the primary key, a row that the link does not select)
//   set after the host has rows is removed.
// Second half (H_, HP_, V_ cells): when the host opens with rows (stored in its OnOpenPage), the filter that the part's
//   OnOpenPage sets stays. So the first half holds only for a host that opens empty. H = OpenEdit, HP = through a Provider,
//   V = OpenView. These cells were measured on BC 28.5 only.
// Log: moment[trigger:Entry No.,Group No.,FInt,first letter of Note{filters};]. O = OnOpenPage, R = OnAfterGetRecord,
//   C = OnAfterGetCurrRecord, D = the part's Dump action. Moments: o = open, f = the host action that adds three rows,
//   2 / 3 = GoToKey(2) / GoToKey(3), t = First, n = Next, d = Dump, a / b / x / y = a part action that sets "Entry No." = 99 /
//   "Entry No." = 3 / FInt = 5 / FInt = 30 and calls CurrPage.Update(false), A / B = a / b without CurrPage.Update.
// Test names: F = link by field, C / C2 = link by const(1) / const(2), P = through a Provider, T = temporary part table, X = a
//   filter set after the open. _G3 = GoToKey(3) before GoToKey(2); _ALL / _ONLY3 / _EMPTY = part rows 1,2,3 / 3 / none
//   (otherwise rows 1 and 3); _BEFORE / _AFTER = the action runs before / after the host has rows.
// Results on BC 28.5 and 29.0 (standalone app).
// BC versions: 27 - 29

namespace AlLanguage.TestPage;

codeunit 93986 "XA HXO Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "XA HXO Log";
        Observer: Codeunit "Probe Observer";

    // Link by field, filter set in OnOpenPage

    [Test]
    procedure F_NONE()
    begin
        Field('', 'std', 'f2tn3d', 'o[O:0,0,0,i{};C:0,0,0,i{};]f[R:1,1,10,r{};C:1,1,10,r{};]2[C:0,0,0,i{};]t[R:1,1,10,r{};C:1,1,10,r{};]n[C:0,0,0,i{};]3[R:1,1,10,r{};C:1,1,10,r{};C:0,0,0,i{};R:3,3,30,r{};C:3,3,30,r{};]d[R:3,3,30,r{};D:3,3,30,r{};R:3,3,30,r{};R:3,3,30,r{};C:3,3,30,r{};]');
    end;

    [Test]
    procedure F_NOKEY()
    begin
        Field('NOKEY', 'std', 'f2tn3d', 'o[O:0,0,0,i{Entry No.: 99};C:0,0,0,i{};]f[R:1,1,10,r{};C:1,1,10,r{};]2[C:0,0,0,i{};]t[R:1,1,10,r{};C:1,1,10,r{};]n[C:0,0,0,i{};]3[R:1,1,10,r{};C:1,1,10,r{};C:0,0,0,i{};R:3,3,30,r{};C:3,3,30,r{};]d[R:3,3,30,r{};D:3,3,30,r{};R:3,3,30,r{};R:3,3,30,r{};C:3,3,30,r{};]');
    end;

    [Test]
    procedure F_NOINT()
    begin
        Field('NOINT', 'std', 'f2tn3d', 'o[O:0,0,0,i{FInt: 5};C:0,0,0,i{};]f[R:1,1,10,r{};C:1,1,10,r{};]2[C:0,0,0,i{};]t[R:1,1,10,r{};C:1,1,10,r{};]n[C:0,0,0,i{};]3[R:1,1,10,r{};C:1,1,10,r{};C:0,0,0,i{};R:3,3,30,r{};C:3,3,30,r{};]d[R:3,3,30,r{};D:3,3,30,r{};R:3,3,30,r{};R:3,3,30,r{};C:3,3,30,r{};]');
    end;

    [Test]
    procedure F_OTHKEY()
    begin
        Field('OTHKEY', 'std', 'f2tn3d', 'o[O:0,0,0,i{Entry No.: 3};C:0,0,0,i{};]f[R:1,1,10,r{};C:1,1,10,r{};]2[C:0,0,0,i{};]t[R:1,1,10,r{};C:1,1,10,r{};]n[C:0,0,0,i{};]3[R:1,1,10,r{};C:1,1,10,r{};C:0,0,0,i{};R:3,3,30,r{};C:3,3,30,r{};]d[R:3,3,30,r{};D:3,3,30,r{};R:3,3,30,r{};R:3,3,30,r{};C:3,3,30,r{};]');
    end;

    [Test]
    procedure F_OTHINT()
    begin
        Field('OTHINT', 'std', 'f2tn3d', 'o[O:0,0,0,i{FInt: 30};C:0,0,0,i{};]f[R:1,1,10,r{};C:1,1,10,r{};]2[C:0,0,0,i{};]t[R:1,1,10,r{};C:1,1,10,r{};]n[C:0,0,0,i{};]3[R:1,1,10,r{};C:1,1,10,r{};C:0,0,0,i{};R:3,3,30,r{};C:3,3,30,r{};]d[R:3,3,30,r{};D:3,3,30,r{};R:3,3,30,r{};R:3,3,30,r{};C:3,3,30,r{};]');
    end;

    [Test]
    procedure F_MATKEY()
    begin
        Field('MATKEY', 'std', 'f2tn3d', 'o[O:0,0,0,i{Entry No.: 1};C:0,0,0,i{};]f[R:1,1,10,r{};C:1,1,10,r{};]2[C:0,0,0,i{};]t[R:1,1,10,r{};C:1,1,10,r{};]n[C:0,0,0,i{};]3[R:1,1,10,r{};C:1,1,10,r{};C:0,0,0,i{};R:3,3,30,r{};C:3,3,30,r{};]d[R:3,3,30,r{};D:3,3,30,r{};R:3,3,30,r{};R:3,3,30,r{};C:3,3,30,r{};]');
    end;

    [Test]
    procedure F_MATINT()
    begin
        Field('MATINT', 'std', 'f2tn3d', 'o[O:0,0,0,i{FInt: 10};C:0,0,0,i{};]f[R:1,1,10,r{};C:1,1,10,r{};]2[C:0,0,0,i{};]t[R:1,1,10,r{};C:1,1,10,r{};]n[C:0,0,0,i{};]3[R:1,1,10,r{};C:1,1,10,r{};C:0,0,0,i{};R:3,3,30,r{};C:3,3,30,r{};]d[R:3,3,30,r{};D:3,3,30,r{};R:3,3,30,r{};R:3,3,30,r{};C:3,3,30,r{};]');
    end;

    [Test]
    procedure F_NONE_G3()
    begin
        Field('', 'std', 'f32tnd', 'o[O:0,0,0,i{};C:0,0,0,i{};]f[R:1,1,10,r{};C:1,1,10,r{};]3[C:0,0,0,i{};R:3,3,30,r{};C:3,3,30,r{};]2[R:1,1,10,r{};C:1,1,10,r{};C:0,0,0,i{};]t[R:1,1,10,r{};C:1,1,10,r{};]n[C:0,0,0,i{};]d[D:0,0,0,i{};C:0,0,0,i{};]');
    end;

    [Test]
    procedure F_NOKEY_G3()
    begin
        Field('NOKEY', 'std', 'f32tnd', 'o[O:0,0,0,i{Entry No.: 99};C:0,0,0,i{};]f[R:1,1,10,r{};C:1,1,10,r{};]3[C:0,0,0,i{};R:3,3,30,r{};C:3,3,30,r{};]2[R:1,1,10,r{};C:1,1,10,r{};C:0,0,0,i{};]t[R:1,1,10,r{};C:1,1,10,r{};]n[C:0,0,0,i{};]d[D:0,0,0,i{};C:0,0,0,i{};]');
    end;

    [Test]
    procedure F_NOINT_G3()
    begin
        Field('NOINT', 'std', 'f32tnd', 'o[O:0,0,0,i{FInt: 5};C:0,0,0,i{};]f[R:1,1,10,r{};C:1,1,10,r{};]3[C:0,0,0,i{};R:3,3,30,r{};C:3,3,30,r{};]2[R:1,1,10,r{};C:1,1,10,r{};C:0,0,0,i{};]t[R:1,1,10,r{};C:1,1,10,r{};]n[C:0,0,0,i{};]d[D:0,0,0,i{};C:0,0,0,i{};]');
    end;

    [Test]
    procedure F_OTHKEY_G3()
    begin
        Field('OTHKEY', 'std', 'f32tnd', 'o[O:0,0,0,i{Entry No.: 3};C:0,0,0,i{};]f[R:1,1,10,r{};C:1,1,10,r{};]3[C:0,0,0,i{};R:3,3,30,r{};C:3,3,30,r{};]2[R:1,1,10,r{};C:1,1,10,r{};C:0,0,0,i{};]t[R:1,1,10,r{};C:1,1,10,r{};]n[C:0,0,0,i{};]d[D:0,0,0,i{};C:0,0,0,i{};]');
    end;

    [Test]
    procedure F_OTHINT_G3()
    begin
        Field('OTHINT', 'std', 'f32tnd', 'o[O:0,0,0,i{FInt: 30};C:0,0,0,i{};]f[R:1,1,10,r{};C:1,1,10,r{};]3[C:0,0,0,i{};R:3,3,30,r{};C:3,3,30,r{};]2[R:1,1,10,r{};C:1,1,10,r{};C:0,0,0,i{};]t[R:1,1,10,r{};C:1,1,10,r{};]n[C:0,0,0,i{};]d[D:0,0,0,i{};C:0,0,0,i{};]');
    end;

    [Test]
    procedure F_MATKEY_G3()
    begin
        Field('MATKEY', 'std', 'f32tnd', 'o[O:0,0,0,i{Entry No.: 1};C:0,0,0,i{};]f[R:1,1,10,r{};C:1,1,10,r{};]3[C:0,0,0,i{};R:3,3,30,r{};C:3,3,30,r{};]2[R:1,1,10,r{};C:1,1,10,r{};C:0,0,0,i{};]t[R:1,1,10,r{};C:1,1,10,r{};]n[C:0,0,0,i{};]d[D:0,0,0,i{};C:0,0,0,i{};]');
    end;

    [Test]
    procedure F_NONE_ALL()
    begin
        Field('', 'all', 'f2tn3d', 'o[O:0,0,0,i{};C:0,0,0,i{};]f[R:1,1,10,r{};C:1,1,10,r{};]2[R:2,2,20,r{};C:2,2,20,r{};]t[R:1,1,10,r{};C:1,1,10,r{};]n[R:2,2,20,r{};C:2,2,20,r{};]3[R:1,1,10,r{};C:1,1,10,r{};R:2,2,20,r{};C:2,2,20,r{};R:3,3,30,r{};C:3,3,30,r{};]d[R:3,3,30,r{};D:3,3,30,r{};R:3,3,30,r{};R:3,3,30,r{};C:3,3,30,r{};]');
    end;

    [Test]
    procedure F_NOKEY_ALL()
    begin
        Field('NOKEY', 'all', 'f2tn3d', 'o[O:0,0,0,i{Entry No.: 99};C:0,0,0,i{};]f[R:1,1,10,r{};C:1,1,10,r{};]2[R:2,2,20,r{};C:2,2,20,r{};]t[R:1,1,10,r{};C:1,1,10,r{};]n[R:2,2,20,r{};C:2,2,20,r{};]3[R:1,1,10,r{};C:1,1,10,r{};R:2,2,20,r{};C:2,2,20,r{};R:3,3,30,r{};C:3,3,30,r{};]d[R:3,3,30,r{};D:3,3,30,r{};R:3,3,30,r{};R:3,3,30,r{};C:3,3,30,r{};]');
    end;

    [Test]
    procedure F_OTHKEY_ALL()
    begin
        Field('OTHKEY', 'all', 'f2tn3d', 'o[O:0,0,0,i{Entry No.: 3};C:0,0,0,i{};]f[R:1,1,10,r{};C:1,1,10,r{};]2[R:2,2,20,r{};C:2,2,20,r{};]t[R:1,1,10,r{};C:1,1,10,r{};]n[R:2,2,20,r{};C:2,2,20,r{};]3[R:1,1,10,r{};C:1,1,10,r{};R:2,2,20,r{};C:2,2,20,r{};R:3,3,30,r{};C:3,3,30,r{};]d[R:3,3,30,r{};D:3,3,30,r{};R:3,3,30,r{};R:3,3,30,r{};C:3,3,30,r{};]');
    end;

    [Test]
    procedure F_MATKEY_ALL()
    begin
        Field('MATKEY', 'all', 'f2tn3d', 'o[O:0,0,0,i{Entry No.: 1};C:0,0,0,i{};]f[R:1,1,10,r{};C:1,1,10,r{};]2[R:2,2,20,r{};C:2,2,20,r{};]t[R:1,1,10,r{};C:1,1,10,r{};]n[R:2,2,20,r{};C:2,2,20,r{};]3[R:1,1,10,r{};C:1,1,10,r{};R:2,2,20,r{};C:2,2,20,r{};R:3,3,30,r{};C:3,3,30,r{};]d[R:3,3,30,r{};D:3,3,30,r{};R:3,3,30,r{};R:3,3,30,r{};C:3,3,30,r{};]');
    end;

    [Test]
    procedure F_NOKEY_ONLY3()
    begin
        Field('NOKEY', 'only3', 'f2tn3d', 'o[O:0,0,0,i{Entry No.: 99};C:0,0,0,i{};]f[C:0,0,0,i{};]2[C:0,0,0,i{};]t[C:0,0,0,i{};]n[C:0,0,0,i{};]3[C:0,0,0,i{};C:0,0,0,i{};R:3,3,30,r{};C:3,3,30,r{};]d[R:3,3,30,r{};D:3,3,30,r{};R:3,3,30,r{};R:3,3,30,r{};C:3,3,30,r{};]');
    end;

    [Test]
    procedure F_OTHKEY_ONLY3()
    begin
        Field('OTHKEY', 'only3', 'f2tn3d', 'o[O:0,0,0,i{Entry No.: 3};C:0,0,0,i{};]f[C:0,0,0,i{};]2[C:0,0,0,i{};]t[C:0,0,0,i{};]n[C:0,0,0,i{};]3[C:0,0,0,i{};C:0,0,0,i{};R:3,3,30,r{};C:3,3,30,r{};]d[R:3,3,30,r{};D:3,3,30,r{};R:3,3,30,r{};R:3,3,30,r{};C:3,3,30,r{};]');
    end;

    [Test]
    procedure F_NOKEY_EMPTY()
    begin
        Field('NOKEY', 'empty', 'f2tn3d', 'o[O:0,0,0,i{Entry No.: 99};C:0,0,0,i{};]f[C:0,0,0,i{};]2[C:0,0,0,i{};]t[C:0,0,0,i{};]n[C:0,0,0,i{};]3[C:0,0,0,i{};C:0,0,0,i{};C:0,0,0,i{};]d[D:0,0,0,i{};C:0,0,0,i{};]');
    end;

    // Link by const

    [Test]
    procedure C_NONE()
    begin
        ConstOne('', 'f2tn3d', 'o[O:0,0,0,i{};C:0,0,0,i{};]f[R:1,1,10,r{};C:1,1,10,r{};]2[]t[]n[]3[]d[R:1,1,10,r{};D:1,1,10,r{};R:1,1,10,r{};R:1,1,10,r{};C:1,1,10,r{};]');
    end;

    [Test]
    procedure C_NOKEY()
    begin
        ConstOne('NOKEY', 'f2tn3d', 'o[O:0,0,0,i{Entry No.: 99};C:0,0,0,i{};]f[R:1,1,10,r{};C:1,1,10,r{};]2[]t[]n[]3[]d[R:1,1,10,r{};D:1,1,10,r{};R:1,1,10,r{};R:1,1,10,r{};C:1,1,10,r{};]');
    end;

    [Test]
    procedure C_OTHKEY()
    begin
        ConstOne('OTHKEY', 'f2tn3d', 'o[O:0,0,0,i{Entry No.: 3};C:0,0,0,i{};]f[R:1,1,10,r{};C:1,1,10,r{};]2[]t[]n[]3[]d[R:1,1,10,r{};D:1,1,10,r{};R:1,1,10,r{};R:1,1,10,r{};C:1,1,10,r{};]');
    end;

    [Test]
    procedure C_MATKEY()
    begin
        ConstOne('MATKEY', 'f2tn3d', 'o[O:0,0,0,i{Entry No.: 1};C:0,0,0,i{};]f[R:1,1,10,r{};C:1,1,10,r{};]2[]t[]n[]3[]d[R:1,1,10,r{};D:1,1,10,r{};R:1,1,10,r{};R:1,1,10,r{};C:1,1,10,r{};]');
    end;

    [Test]
    procedure C_NOKEY_G3()
    begin
        ConstOne('NOKEY', 'f32tnd', 'o[O:0,0,0,i{Entry No.: 99};C:0,0,0,i{};]f[R:1,1,10,r{};C:1,1,10,r{};]3[]2[]t[]n[]d[R:1,1,10,r{};D:1,1,10,r{};R:1,1,10,r{};R:1,1,10,r{};C:1,1,10,r{};]');
    end;

    [Test]
    procedure C_OTHKEY_G3()
    begin
        ConstOne('OTHKEY', 'f32tnd', 'o[O:0,0,0,i{Entry No.: 3};C:0,0,0,i{};]f[R:1,1,10,r{};C:1,1,10,r{};]3[]2[]t[]n[]d[R:1,1,10,r{};D:1,1,10,r{};R:1,1,10,r{};R:1,1,10,r{};C:1,1,10,r{};]');
    end;

    [Test]
    procedure C2_NOKEY()
    begin
        ConstTwo('NOKEY', 'f2tn3d', 'o[O:0,0,0,i{Entry No.: 99};C:0,0,0,i{};]f[C:0,0,0,i{};]2[]t[]n[]3[]d[D:0,0,0,i{};C:0,0,0,i{};]');
    end;

    [Test]
    procedure C2_OTHKEY()
    begin
        ConstTwo('OTHKEY', 'f2tn3d', 'o[O:0,0,0,i{Entry No.: 3};C:0,0,0,i{};]f[C:0,0,0,i{};]2[]t[]n[]3[]d[D:0,0,0,i{};C:0,0,0,i{};]');
    end;

    // Through a Provider

    [Test]
    procedure P_NONE()
    begin
        Provided('', 'std', 'f2tn3d', 'o[O:0,0,0,i{};C:0,0,0,i{};]f[R:1,1,10,r{};C:1,1,10,r{};]2[C:0,0,0,i{};]t[R:1,1,10,r{};C:1,1,10,r{};]n[C:0,0,0,i{};]3[R:1,1,10,r{};C:1,1,10,r{};C:0,0,0,i{};R:3,3,30,r{};C:3,3,30,r{};]d[R:3,3,30,r{};D:3,3,30,r{};R:3,3,30,r{};R:3,3,30,r{};C:3,3,30,r{};]');
    end;

    [Test]
    procedure P_NOKEY()
    begin
        Provided('NOKEY', 'std', 'f2tn3d', 'o[O:0,0,0,i{Entry No.: 99};C:0,0,0,i{};]f[R:1,1,10,r{};C:1,1,10,r{};]2[C:0,0,0,i{};]t[R:1,1,10,r{};C:1,1,10,r{};]n[C:0,0,0,i{};]3[R:1,1,10,r{};C:1,1,10,r{};C:0,0,0,i{};R:3,3,30,r{};C:3,3,30,r{};]d[R:3,3,30,r{};D:3,3,30,r{};R:3,3,30,r{};R:3,3,30,r{};C:3,3,30,r{};]');
    end;

    [Test]
    procedure P_NOINT()
    begin
        Provided('NOINT', 'std', 'f2tn3d', 'o[O:0,0,0,i{FInt: 5};C:0,0,0,i{};]f[R:1,1,10,r{};C:1,1,10,r{};]2[C:0,0,0,i{};]t[R:1,1,10,r{};C:1,1,10,r{};]n[C:0,0,0,i{};]3[R:1,1,10,r{};C:1,1,10,r{};C:0,0,0,i{};R:3,3,30,r{};C:3,3,30,r{};]d[R:3,3,30,r{};D:3,3,30,r{};R:3,3,30,r{};R:3,3,30,r{};C:3,3,30,r{};]');
    end;

    [Test]
    procedure P_OTHKEY()
    begin
        Provided('OTHKEY', 'std', 'f2tn3d', 'o[O:0,0,0,i{Entry No.: 3};C:0,0,0,i{};]f[R:1,1,10,r{};C:1,1,10,r{};]2[C:0,0,0,i{};]t[R:1,1,10,r{};C:1,1,10,r{};]n[C:0,0,0,i{};]3[R:1,1,10,r{};C:1,1,10,r{};C:0,0,0,i{};R:3,3,30,r{};C:3,3,30,r{};]d[R:3,3,30,r{};D:3,3,30,r{};R:3,3,30,r{};R:3,3,30,r{};C:3,3,30,r{};]');
    end;

    [Test]
    procedure P_MATKEY()
    begin
        Provided('MATKEY', 'std', 'f2tn3d', 'o[O:0,0,0,i{Entry No.: 1};C:0,0,0,i{};]f[R:1,1,10,r{};C:1,1,10,r{};]2[C:0,0,0,i{};]t[R:1,1,10,r{};C:1,1,10,r{};]n[C:0,0,0,i{};]3[R:1,1,10,r{};C:1,1,10,r{};C:0,0,0,i{};R:3,3,30,r{};C:3,3,30,r{};]d[R:3,3,30,r{};D:3,3,30,r{};R:3,3,30,r{};R:3,3,30,r{};C:3,3,30,r{};]');
    end;

    [Test]
    procedure P_NOKEY_G3()
    begin
        Provided('NOKEY', 'std', 'f32tnd', 'o[O:0,0,0,i{Entry No.: 99};C:0,0,0,i{};]f[R:1,1,10,r{};C:1,1,10,r{};]3[C:0,0,0,i{};R:3,3,30,r{};C:3,3,30,r{};]2[R:1,1,10,r{};C:1,1,10,r{};C:0,0,0,i{};]t[R:1,1,10,r{};C:1,1,10,r{};]n[C:0,0,0,i{};]d[D:0,0,0,i{};C:0,0,0,i{};]');
    end;

    [Test]
    procedure P_NOKEY_ALL()
    begin
        Provided('NOKEY', 'all', 'f2tn3d', 'o[O:0,0,0,i{Entry No.: 99};C:0,0,0,i{};]f[R:1,1,10,r{};C:1,1,10,r{};]2[R:2,2,20,r{};C:2,2,20,r{};]t[R:1,1,10,r{};C:1,1,10,r{};]n[R:2,2,20,r{};C:2,2,20,r{};]3[R:1,1,10,r{};C:1,1,10,r{};R:2,2,20,r{};C:2,2,20,r{};R:3,3,30,r{};C:3,3,30,r{};]d[R:3,3,30,r{};D:3,3,30,r{};R:3,3,30,r{};R:3,3,30,r{};C:3,3,30,r{};]');
    end;

    // Temporary part table

    [Test]
    procedure T_NONE()
    begin
        Temporary('', 'std', 'f2tn3d', 'o[O:0,0,0,i{};C:0,0,0,i{};]f[R:1,1,10,r{};C:1,1,10,r{};]2[C:0,0,0,i{};]t[R:1,1,10,r{};C:1,1,10,r{};]n[C:0,0,0,i{};]3[R:1,1,10,r{};C:1,1,10,r{};C:0,0,0,i{};R:3,3,30,r{};C:3,3,30,r{};]d[R:3,3,30,r{};D:3,3,30,r{};R:3,3,30,r{};R:3,3,30,r{};C:3,3,30,r{};]');
    end;

    [Test]
    procedure T_NOKEY()
    begin
        Temporary('NOKEY', 'std', 'f2tn3d', 'o[O:0,0,0,i{Entry No.: 99};C:0,0,0,i{};]f[R:1,1,10,r{};C:1,1,10,r{};]2[C:0,0,0,i{};]t[R:1,1,10,r{};C:1,1,10,r{};]n[C:0,0,0,i{};]3[R:1,1,10,r{};C:1,1,10,r{};C:0,0,0,i{};R:3,3,30,r{};C:3,3,30,r{};]d[R:3,3,30,r{};D:3,3,30,r{};R:3,3,30,r{};R:3,3,30,r{};C:3,3,30,r{};]');
    end;

    [Test]
    procedure T_NOINT()
    begin
        Temporary('NOINT', 'std', 'f2tn3d', 'o[O:0,0,0,i{FInt: 5};C:0,0,0,i{};]f[R:1,1,10,r{};C:1,1,10,r{};]2[C:0,0,0,i{};]t[R:1,1,10,r{};C:1,1,10,r{};]n[C:0,0,0,i{};]3[R:1,1,10,r{};C:1,1,10,r{};C:0,0,0,i{};R:3,3,30,r{};C:3,3,30,r{};]d[R:3,3,30,r{};D:3,3,30,r{};R:3,3,30,r{};R:3,3,30,r{};C:3,3,30,r{};]');
    end;

    [Test]
    procedure T_OTHKEY()
    begin
        Temporary('OTHKEY', 'std', 'f2tn3d', 'o[O:0,0,0,i{Entry No.: 3};C:0,0,0,i{};]f[R:1,1,10,r{};C:1,1,10,r{};]2[C:0,0,0,i{};]t[R:1,1,10,r{};C:1,1,10,r{};]n[C:0,0,0,i{};]3[R:1,1,10,r{};C:1,1,10,r{};C:0,0,0,i{};R:3,3,30,r{};C:3,3,30,r{};]d[R:3,3,30,r{};D:3,3,30,r{};R:3,3,30,r{};R:3,3,30,r{};C:3,3,30,r{};]');
    end;

    [Test]
    procedure T_MATKEY()
    begin
        Temporary('MATKEY', 'std', 'f2tn3d', 'o[O:0,0,0,i{Entry No.: 1};C:0,0,0,i{};]f[R:1,1,10,r{};C:1,1,10,r{};]2[C:0,0,0,i{};]t[R:1,1,10,r{};C:1,1,10,r{};]n[C:0,0,0,i{};]3[R:1,1,10,r{};C:1,1,10,r{};C:0,0,0,i{};R:3,3,30,r{};C:3,3,30,r{};]d[R:3,3,30,r{};D:3,3,30,r{};R:3,3,30,r{};R:3,3,30,r{};C:3,3,30,r{};]');
    end;

    [Test]
    procedure T_NOKEY_G3()
    begin
        Temporary('NOKEY', 'std', 'f32tnd', 'o[O:0,0,0,i{Entry No.: 99};C:0,0,0,i{};]f[R:1,1,10,r{};C:1,1,10,r{};]3[C:0,0,0,i{};R:3,3,30,r{};C:3,3,30,r{};]2[R:1,1,10,r{};C:1,1,10,r{};C:0,0,0,i{};]t[R:1,1,10,r{};C:1,1,10,r{};]n[C:0,0,0,i{};]d[D:0,0,0,i{};C:0,0,0,i{};]');
    end;

    // Filter set by a part action after the open

    [Test]
    procedure X_NONE_A_BEFORE()
    begin
        Field('', 'std', 'af2tn3d', 'o[O:0,0,0,i{};C:0,0,0,i{};]a[R:0,0,0,i{};C:99,0,0,i{Entry No.: 99};]f[C:99,0,0,i{Entry No.: 99};]2[C:99,0,0,i{Entry No.: 99};]t[C:99,0,0,i{Entry No.: 99};]n[C:99,0,0,i{Entry No.: 99};]3[C:99,0,0,i{Entry No.: 99};C:99,0,0,i{Entry No.: 99};C:99,0,0,i{Entry No.: 99};]d[D:99,0,0,i{Entry No.: 99};C:99,0,0,i{Entry No.: 99};]');
    end;

    [Test]
    procedure X_NONE_A_AFTER()
    begin
        Field('', 'std', 'fa2tn3d', 'o[O:0,0,0,i{};C:0,0,0,i{};]f[R:1,1,10,r{};C:1,1,10,r{};]a[R:1,1,10,r{};C:99,0,0,i{Entry No.: 99};]2[C:99,0,0,i{Entry No.: 99};]t[C:99,0,0,i{Entry No.: 99};]n[C:99,0,0,i{Entry No.: 99};]3[C:99,0,0,i{Entry No.: 99};C:99,0,0,i{Entry No.: 99};C:99,0,0,i{Entry No.: 99};]d[D:99,0,0,i{Entry No.: 99};C:99,0,0,i{Entry No.: 99};]');
    end;

    [Test]
    procedure X_NONE_B_BEFORE()
    begin
        Field('', 'std', 'bf2tn3d', 'o[O:0,0,0,i{};C:0,0,0,i{};]b[R:0,0,0,i{};C:3,0,0,i{Entry No.: 3};]f[C:3,0,0,i{Entry No.: 3};]2[C:3,0,0,i{Entry No.: 3};]t[C:3,0,0,i{Entry No.: 3};]n[C:3,0,0,i{Entry No.: 3};]3[C:3,0,0,i{Entry No.: 3};C:3,0,0,i{Entry No.: 3};R:3,3,30,r{Entry No.: 3};C:3,3,30,r{Entry No.: 3};]d[R:3,3,30,r{Entry No.: 3};D:3,3,30,r{Entry No.: 3};R:3,3,30,r{Entry No.: 3};R:3,3,30,r{Entry No.: 3};C:3,3,30,r{Entry No.: 3};]');
    end;

    [Test]
    procedure X_NONE_B_AFTER()
    begin
        Field('', 'std', 'fb2tn3d', 'o[O:0,0,0,i{};C:0,0,0,i{};]f[R:1,1,10,r{};C:1,1,10,r{};]b[R:1,1,10,r{};R:1,1,10,r{};C:1,1,10,r{};]2[C:0,0,0,i{};]t[R:1,1,10,r{};C:1,1,10,r{};]n[C:0,0,0,i{};]3[R:1,1,10,r{};C:1,1,10,r{};C:0,0,0,i{};R:3,3,30,r{};C:3,3,30,r{};]d[R:3,3,30,r{};D:3,3,30,r{};R:3,3,30,r{};R:3,3,30,r{};C:3,3,30,r{};]');
    end;

    [Test]
    procedure X_NOKEY_A_BEFORE()
    begin
        Field('NOKEY', 'std', 'af2tn3d', 'o[O:0,0,0,i{Entry No.: 99};C:0,0,0,i{};]a[R:0,0,0,i{};C:99,0,0,i{Entry No.: 99};]f[C:99,0,0,i{Entry No.: 99};]2[C:99,0,0,i{Entry No.: 99};]t[C:99,0,0,i{Entry No.: 99};]n[C:99,0,0,i{Entry No.: 99};]3[C:99,0,0,i{Entry No.: 99};C:99,0,0,i{Entry No.: 99};C:99,0,0,i{Entry No.: 99};]d[D:99,0,0,i{Entry No.: 99};C:99,0,0,i{Entry No.: 99};]');
    end;

    [Test]
    procedure X_NOKEY_A_AFTER()
    begin
        Field('NOKEY', 'std', 'fa2tn3d', 'o[O:0,0,0,i{Entry No.: 99};C:0,0,0,i{};]f[R:1,1,10,r{};C:1,1,10,r{};]a[R:1,1,10,r{};C:99,0,0,i{Entry No.: 99};]2[C:99,0,0,i{Entry No.: 99};]t[C:99,0,0,i{Entry No.: 99};]n[C:99,0,0,i{Entry No.: 99};]3[C:99,0,0,i{Entry No.: 99};C:99,0,0,i{Entry No.: 99};C:99,0,0,i{Entry No.: 99};]d[D:99,0,0,i{Entry No.: 99};C:99,0,0,i{Entry No.: 99};]');
    end;

    [Test]
    procedure X_NOKEY_B_BEFORE()
    begin
        Field('NOKEY', 'std', 'bf2tn3d', 'o[O:0,0,0,i{Entry No.: 99};C:0,0,0,i{};]b[R:0,0,0,i{};C:3,0,0,i{Entry No.: 3};]f[C:3,0,0,i{Entry No.: 3};]2[C:3,0,0,i{Entry No.: 3};]t[C:3,0,0,i{Entry No.: 3};]n[C:3,0,0,i{Entry No.: 3};]3[C:3,0,0,i{Entry No.: 3};C:3,0,0,i{Entry No.: 3};R:3,3,30,r{Entry No.: 3};C:3,3,30,r{Entry No.: 3};]d[R:3,3,30,r{Entry No.: 3};D:3,3,30,r{Entry No.: 3};R:3,3,30,r{Entry No.: 3};R:3,3,30,r{Entry No.: 3};C:3,3,30,r{Entry No.: 3};]');
    end;

    [Test]
    procedure X_NOKEY_B_AFTER()
    begin
        Field('NOKEY', 'std', 'fb2tn3d', 'o[O:0,0,0,i{Entry No.: 99};C:0,0,0,i{};]f[R:1,1,10,r{};C:1,1,10,r{};]b[R:1,1,10,r{};R:1,1,10,r{};C:1,1,10,r{};]2[C:0,0,0,i{};]t[R:1,1,10,r{};C:1,1,10,r{};]n[C:0,0,0,i{};]3[R:1,1,10,r{};C:1,1,10,r{};C:0,0,0,i{};R:3,3,30,r{};C:3,3,30,r{};]d[R:3,3,30,r{};D:3,3,30,r{};R:3,3,30,r{};R:3,3,30,r{};C:3,3,30,r{};]');
    end;

    [Test]
    procedure X_OTHKEY_A_AFTER()
    begin
        Field('OTHKEY', 'std', 'fa2tn3d', 'o[O:0,0,0,i{Entry No.: 3};C:0,0,0,i{};]f[R:1,1,10,r{};C:1,1,10,r{};]a[R:1,1,10,r{};C:99,0,0,i{Entry No.: 99};]2[C:99,0,0,i{Entry No.: 99};]t[C:99,0,0,i{Entry No.: 99};]n[C:99,0,0,i{Entry No.: 99};]3[C:99,0,0,i{Entry No.: 99};C:99,0,0,i{Entry No.: 99};C:99,0,0,i{Entry No.: 99};]d[D:99,0,0,i{Entry No.: 99};C:99,0,0,i{Entry No.: 99};]');
    end;

    [Test]
    procedure X_NOINT_X_AFTER()
    begin
        Field('NOINT', 'std', 'fx2tn3d', 'o[O:0,0,0,i{FInt: 5};C:0,0,0,i{};]f[R:1,1,10,r{};C:1,1,10,r{};]x[R:1,1,10,r{};C:0,0,0,i{FInt: 5};]2[C:0,0,0,i{FInt: 5};]t[C:0,0,0,i{FInt: 5};]n[C:0,0,0,i{FInt: 5};]3[C:0,0,0,i{FInt: 5};C:0,0,0,i{FInt: 5};C:0,0,0,i{FInt: 5};]d[D:0,0,0,i{FInt: 5};C:0,0,0,i{FInt: 5};]');
    end;

    [Test]
    procedure X_NOINT_Y_AFTER()
    begin
        Field('NOINT', 'std', 'fy2tn3d', 'o[O:0,0,0,i{FInt: 5};C:0,0,0,i{};]f[R:1,1,10,r{};C:1,1,10,r{};]y[R:1,1,10,r{};C:0,0,0,i{FInt: 30};]2[C:0,0,0,i{FInt: 30};]t[C:0,0,0,i{FInt: 30};]n[C:0,0,0,i{FInt: 30};]3[C:0,0,0,i{FInt: 30};C:0,0,0,i{FInt: 30};R:3,3,30,r{FInt: 30};C:3,3,30,r{FInt: 30};]d[R:3,3,30,r{FInt: 30};D:3,3,30,r{FInt: 30};R:3,3,30,r{FInt: 30};R:3,3,30,r{FInt: 30};C:3,3,30,r{FInt: 30};]');
    end;

    [Test]
    procedure X_NONE_A_G3()
    begin
        Field('', 'std', 'fa32tnd', 'o[O:0,0,0,i{};C:0,0,0,i{};]f[R:1,1,10,r{};C:1,1,10,r{};]a[R:1,1,10,r{};C:99,0,0,i{Entry No.: 99};]3[C:99,0,0,i{Entry No.: 99};C:99,0,0,i{Entry No.: 99};]2[C:99,0,0,i{Entry No.: 99};C:99,0,0,i{Entry No.: 99};]t[C:99,0,0,i{Entry No.: 99};]n[C:99,0,0,i{Entry No.: 99};]d[D:99,0,0,i{Entry No.: 99};C:99,0,0,i{Entry No.: 99};]');
    end;

    [Test]
    procedure X_NONE_B_G3()
    begin
        Field('', 'std', 'fb32tnd', 'o[O:0,0,0,i{};C:0,0,0,i{};]f[R:1,1,10,r{};C:1,1,10,r{};]b[R:1,1,10,r{};R:1,1,10,r{};C:1,1,10,r{};]3[C:0,0,0,i{};R:3,3,30,r{};C:3,3,30,r{};]2[R:1,1,10,r{};C:1,1,10,r{};C:0,0,0,i{};]t[R:1,1,10,r{};C:1,1,10,r{};]n[C:0,0,0,i{};]d[D:0,0,0,i{};C:0,0,0,i{};]');
    end;

    [Test]
    procedure X_NOKEY_B_G3()
    begin
        Field('NOKEY', 'std', 'fb32tnd', 'o[O:0,0,0,i{Entry No.: 99};C:0,0,0,i{};]f[R:1,1,10,r{};C:1,1,10,r{};]b[R:1,1,10,r{};R:1,1,10,r{};C:1,1,10,r{};]3[C:0,0,0,i{};R:3,3,30,r{};C:3,3,30,r{};]2[R:1,1,10,r{};C:1,1,10,r{};C:0,0,0,i{};]t[R:1,1,10,r{};C:1,1,10,r{};]n[C:0,0,0,i{};]d[D:0,0,0,i{};C:0,0,0,i{};]');
    end;

    [Test]
    procedure X_NONE_A_QUIET()
    begin
        Field('', 'std', 'fA2tn3d', 'o[O:0,0,0,i{};C:0,0,0,i{};]f[R:1,1,10,r{};C:1,1,10,r{};]A[R:1,1,10,r{};C:99,0,0,i{Entry No.: 99};]2[C:99,0,0,i{Entry No.: 99};]t[C:99,0,0,i{Entry No.: 99};]n[C:99,0,0,i{Entry No.: 99};]3[C:99,0,0,i{Entry No.: 99};C:99,0,0,i{Entry No.: 99};C:99,0,0,i{Entry No.: 99};]d[D:99,0,0,i{Entry No.: 99};C:99,0,0,i{Entry No.: 99};]');
    end;

    [Test]
    procedure X_NONE_B_QUIET()
    begin
        Field('', 'std', 'fB2tn3d', 'o[O:0,0,0,i{};C:0,0,0,i{};]f[R:1,1,10,r{};C:1,1,10,r{};]B[R:1,1,10,r{};R:1,1,10,r{};C:1,1,10,r{};]2[C:0,0,0,i{};]t[R:1,1,10,r{};C:1,1,10,r{};]n[C:0,0,0,i{};]3[R:1,1,10,r{};C:1,1,10,r{};C:0,0,0,i{};R:3,3,30,r{};C:3,3,30,r{};]d[R:3,3,30,r{};D:3,3,30,r{};R:3,3,30,r{};R:3,3,30,r{};C:3,3,30,r{};]');
    end;

    [Test]
    procedure X_NOKEY_A_QUIET()
    begin
        Field('NOKEY', 'std', 'fA2tn3d', 'o[O:0,0,0,i{Entry No.: 99};C:0,0,0,i{};]f[R:1,1,10,r{};C:1,1,10,r{};]A[R:1,1,10,r{};C:99,0,0,i{Entry No.: 99};]2[C:99,0,0,i{Entry No.: 99};]t[C:99,0,0,i{Entry No.: 99};]n[C:99,0,0,i{Entry No.: 99};]3[C:99,0,0,i{Entry No.: 99};C:99,0,0,i{Entry No.: 99};C:99,0,0,i{Entry No.: 99};]d[D:99,0,0,i{Entry No.: 99};C:99,0,0,i{Entry No.: 99};]');
    end;

    [Test]
    procedure X_NOKEY_B_QUIET()
    begin
        Field('NOKEY', 'std', 'fB2tn3d', 'o[O:0,0,0,i{Entry No.: 99};C:0,0,0,i{};]f[R:1,1,10,r{};C:1,1,10,r{};]B[R:1,1,10,r{};R:1,1,10,r{};C:1,1,10,r{};]2[C:0,0,0,i{};]t[R:1,1,10,r{};C:1,1,10,r{};]n[C:0,0,0,i{};]3[R:1,1,10,r{};C:1,1,10,r{};C:0,0,0,i{};R:3,3,30,r{};C:3,3,30,r{};]d[R:3,3,30,r{};D:3,3,30,r{};R:3,3,30,r{};R:3,3,30,r{};C:3,3,30,r{};]');
    end;

    local procedure Field(Op: Text; Data: Text; Steps: Text; Expected: Text)
    var
        P: TestPage "XA HXO Host Field";
        I: Integer;
        S: Text;
    begin
        Log.Initialize(Op, Data);
        P.OpenEdit();
        Log.Mark('o');
        for I := 1 to StrLen(Steps) do begin
            S := CopyStr(Steps, I, 1);
            case S of
                'f':
                    P.Fill.Invoke();
                '2':
                    P.GoToKey(2);
                '3':
                    P.GoToKey(3);
                't':
                    P.First();
                'n':
                    P.Next();
                'd':
                    P.Info.Dump.Invoke();
                'a':
                    P.Info.ToNoKey.Invoke();
                'b':
                    P.Info.ToOtherKey.Invoke();
                'x':
                    P.Info.ToNoInt.Invoke();
                'y':
                    P.Info.ToOtherInt.Invoke();
                'A':
                    P.Info.SetNoKey.Invoke();
                'B':
                    P.Info.SetOtherKey.Invoke();
            end;
            Log.Mark(S);
        end;
        Check(Expected);
    end;

    local procedure ConstOne(Op: Text; Steps: Text; Expected: Text)
    var
        P: TestPage "XA HXO Host Const";
        I: Integer;
        S: Text;
    begin
        Log.Initialize(Op, 'std');
        P.OpenEdit();
        Log.Mark('o');
        for I := 1 to StrLen(Steps) do begin
            S := CopyStr(Steps, I, 1);
            case S of
                'f':
                    P.Fill.Invoke();
                '2':
                    P.GoToKey(2);
                '3':
                    P.GoToKey(3);
                't':
                    P.First();
                'n':
                    P.Next();
                'd':
                    P.Info.Dump.Invoke();
            end;
            Log.Mark(S);
        end;
        Check(Expected);
    end;

    local procedure ConstTwo(Op: Text; Steps: Text; Expected: Text)
    var
        P: TestPage "XA HXO Host Const Two";
        I: Integer;
        S: Text;
    begin
        Log.Initialize(Op, 'std');
        P.OpenEdit();
        Log.Mark('o');
        for I := 1 to StrLen(Steps) do begin
            S := CopyStr(Steps, I, 1);
            case S of
                'f':
                    P.Fill.Invoke();
                '2':
                    P.GoToKey(2);
                '3':
                    P.GoToKey(3);
                't':
                    P.First();
                'n':
                    P.Next();
                'd':
                    P.Info.Dump.Invoke();
            end;
            Log.Mark(S);
        end;
        Check(Expected);
    end;

    local procedure Provided(Op: Text; Data: Text; Steps: Text; Expected: Text)
    var
        P: TestPage "XA HXO Host Provider";
        I: Integer;
        S: Text;
    begin
        Log.Initialize(Op, Data);
        P.OpenEdit();
        Log.Mark('o');
        for I := 1 to StrLen(Steps) do begin
            S := CopyStr(Steps, I, 1);
            case S of
                'f':
                    P.Fill.Invoke();
                '2':
                    P.GoToKey(2);
                '3':
                    P.GoToKey(3);
                't':
                    P.First();
                'n':
                    P.Next();
                'd':
                    P.Info.Dump.Invoke();
            end;
            Log.Mark(S);
        end;
        Check(Expected);
    end;

    local procedure Temporary(Op: Text; Data: Text; Steps: Text; Expected: Text)
    var
        P: TestPage "XA HXO Host Temp";
        I: Integer;
        S: Text;
    begin
        Log.Initialize(Op, Data);
        P.OpenEdit();
        Log.Mark('o');
        for I := 1 to StrLen(Steps) do begin
            S := CopyStr(Steps, I, 1);
            case S of
                'f':
                    P.Fill.Invoke();
                '2':
                    P.GoToKey(2);
                '3':
                    P.GoToKey(3);
                't':
                    P.First();
                'n':
                    P.Next();
                'd':
                    P.Info.Dump.Invoke();
            end;
            Log.Mark(S);
        end;
        Check(Expected);
    end;

    // The host opens with rows

    [Test]
    procedure H_NONE()
    begin
        Rows('', '2tn3d', 'o[O:0,0,0,i{};R:1,1,10,r{};C:1,1,10,r{};]2[C:0,0,0,i{};]t[R:1,1,10,r{};C:1,1,10,r{};]n[C:0,0,0,i{};]3[R:1,1,10,r{};C:1,1,10,r{};C:0,0,0,i{};R:3,3,30,r{};C:3,3,30,r{};]d[R:3,3,30,r{};D:3,3,30,r{};R:3,3,30,r{};R:3,3,30,r{};C:3,3,30,r{};]');
    end;

    [Test]
    procedure H_NOKEY()
    begin
        Rows('NOKEY', '2tn3d', 'o[O:0,0,0,i{Entry No.: 99};C:99,0,0,i{Entry No.: 99};]2[C:99,0,0,i{Entry No.: 99};]t[C:99,0,0,i{Entry No.: 99};]n[C:99,0,0,i{Entry No.: 99};]3[C:99,0,0,i{Entry No.: 99};C:99,0,0,i{Entry No.: 99};C:99,0,0,i{Entry No.: 99};]d[D:99,0,0,i{Entry No.: 99};C:99,0,0,i{Entry No.: 99};]');
    end;

    [Test]
    procedure H_NOINT()
    begin
        Rows('NOINT', '2tn3d', 'o[O:0,0,0,i{FInt: 5};C:0,0,0,i{FInt: 5};]2[C:0,0,0,i{FInt: 5};]t[C:0,0,0,i{FInt: 5};]n[C:0,0,0,i{FInt: 5};]3[C:0,0,0,i{FInt: 5};C:0,0,0,i{FInt: 5};C:0,0,0,i{FInt: 5};]d[D:0,0,0,i{FInt: 5};C:0,0,0,i{FInt: 5};]');
    end;

    [Test]
    procedure H_OTHKEY()
    begin
        Rows('OTHKEY', '2tn3d', 'o[O:0,0,0,i{Entry No.: 3};C:3,0,0,i{Entry No.: 3};]2[C:3,0,0,i{Entry No.: 3};]t[C:3,0,0,i{Entry No.: 3};]n[C:3,0,0,i{Entry No.: 3};]3[C:3,0,0,i{Entry No.: 3};C:3,0,0,i{Entry No.: 3};R:3,3,30,r{Entry No.: 3};C:3,3,30,r{Entry No.: 3};]d[R:3,3,30,r{Entry No.: 3};D:3,3,30,r{Entry No.: 3};R:3,3,30,r{Entry No.: 3};R:3,3,30,r{Entry No.: 3};C:3,3,30,r{Entry No.: 3};]');
    end;

    [Test]
    procedure H_OTHINT()
    begin
        Rows('OTHINT', '2tn3d', 'o[O:0,0,0,i{FInt: 30};C:0,0,0,i{FInt: 30};]2[C:0,0,0,i{FInt: 30};]t[C:0,0,0,i{FInt: 30};]n[C:0,0,0,i{FInt: 30};]3[C:0,0,0,i{FInt: 30};C:0,0,0,i{FInt: 30};R:3,3,30,r{FInt: 30};C:3,3,30,r{FInt: 30};]d[R:3,3,30,r{FInt: 30};D:3,3,30,r{FInt: 30};R:3,3,30,r{FInt: 30};R:3,3,30,r{FInt: 30};C:3,3,30,r{FInt: 30};]');
    end;

    [Test]
    procedure H_MATKEY()
    begin
        Rows('MATKEY', '2tn3d', 'o[O:0,0,0,i{Entry No.: 1};R:1,1,10,r{Entry No.: 1};C:1,1,10,r{Entry No.: 1};]2[C:1,0,0,i{Entry No.: 1};]t[R:1,1,10,r{Entry No.: 1};C:1,1,10,r{Entry No.: 1};]n[C:1,0,0,i{Entry No.: 1};]3[R:1,1,10,r{Entry No.: 1};C:1,1,10,r{Entry No.: 1};C:1,0,0,i{Entry No.: 1};C:1,0,0,i{Entry No.: 1};]d[D:1,0,0,i{Entry No.: 1};C:1,0,0,i{Entry No.: 1};]');
    end;

    [Test]
    procedure H_NONE_G3()
    begin
        Rows('', '32tnd', 'o[O:0,0,0,i{};R:1,1,10,r{};C:1,1,10,r{};]3[C:0,0,0,i{};R:3,3,30,r{};C:3,3,30,r{};]2[R:1,1,10,r{};C:1,1,10,r{};C:0,0,0,i{};]t[R:1,1,10,r{};C:1,1,10,r{};]n[C:0,0,0,i{};]d[D:0,0,0,i{};C:0,0,0,i{};]');
    end;

    [Test]
    procedure H_NOKEY_G3()
    begin
        Rows('NOKEY', '32tnd', 'o[O:0,0,0,i{Entry No.: 99};C:99,0,0,i{Entry No.: 99};]3[C:99,0,0,i{Entry No.: 99};C:99,0,0,i{Entry No.: 99};]2[C:99,0,0,i{Entry No.: 99};C:99,0,0,i{Entry No.: 99};]t[C:99,0,0,i{Entry No.: 99};]n[C:99,0,0,i{Entry No.: 99};]d[D:99,0,0,i{Entry No.: 99};C:99,0,0,i{Entry No.: 99};]');
    end;

    [Test]
    procedure H_OTHKEY_G3()
    begin
        Rows('OTHKEY', '32tnd', 'o[O:0,0,0,i{Entry No.: 3};C:3,0,0,i{Entry No.: 3};]3[C:3,0,0,i{Entry No.: 3};R:3,3,30,r{Entry No.: 3};C:3,3,30,r{Entry No.: 3};]2[C:3,0,0,i{Entry No.: 3};C:3,0,0,i{Entry No.: 3};]t[C:3,0,0,i{Entry No.: 3};]n[C:3,0,0,i{Entry No.: 3};]d[D:3,0,0,i{Entry No.: 3};C:3,0,0,i{Entry No.: 3};]');
    end;

    [Test]
    procedure HP_NONE()
    begin
        RowsProv('', '2tn3d', 'o[O:0,0,0,i{};R:1,1,10,r{};C:1,1,10,r{};]2[C:0,0,0,i{};]t[R:1,1,10,r{};C:1,1,10,r{};]n[C:0,0,0,i{};]3[R:1,1,10,r{};C:1,1,10,r{};C:0,0,0,i{};R:3,3,30,r{};C:3,3,30,r{};]d[R:3,3,30,r{};D:3,3,30,r{};R:3,3,30,r{};R:3,3,30,r{};C:3,3,30,r{};]');
    end;

    [Test]
    procedure HP_NOKEY()
    begin
        RowsProv('NOKEY', '2tn3d', 'o[O:0,0,0,i{Entry No.: 99};C:99,0,0,i{Entry No.: 99};]2[C:99,0,0,i{Entry No.: 99};]t[C:99,0,0,i{Entry No.: 99};]n[C:99,0,0,i{Entry No.: 99};]3[C:99,0,0,i{Entry No.: 99};C:99,0,0,i{Entry No.: 99};C:99,0,0,i{Entry No.: 99};]d[D:99,0,0,i{Entry No.: 99};C:99,0,0,i{Entry No.: 99};]');
    end;

    [Test]
    procedure HP_OTHKEY()
    begin
        RowsProv('OTHKEY', '2tn3d', 'o[O:0,0,0,i{Entry No.: 3};C:3,0,0,i{Entry No.: 3};]2[C:3,0,0,i{Entry No.: 3};]t[C:3,0,0,i{Entry No.: 3};]n[C:3,0,0,i{Entry No.: 3};]3[C:3,0,0,i{Entry No.: 3};C:3,0,0,i{Entry No.: 3};R:3,3,30,r{Entry No.: 3};C:3,3,30,r{Entry No.: 3};]d[R:3,3,30,r{Entry No.: 3};D:3,3,30,r{Entry No.: 3};R:3,3,30,r{Entry No.: 3};R:3,3,30,r{Entry No.: 3};C:3,3,30,r{Entry No.: 3};]');
    end;

    [Test]
    procedure V_NONE()
    begin
        View('', '2tn3d', 'o[O:0,0,0,i{};R:1,1,10,r{};C:1,1,10,r{};]2[C:0,0,0,i{};]t[R:1,1,10,r{};C:1,1,10,r{};]n[C:0,0,0,i{};]3[R:1,1,10,r{};C:1,1,10,r{};C:0,0,0,i{};R:3,3,30,r{};C:3,3,30,r{};]d[R:3,3,30,r{};D:3,3,30,r{};R:3,3,30,r{};R:3,3,30,r{};C:3,3,30,r{};]');
    end;

    [Test]
    procedure V_NOKEY()
    begin
        View('NOKEY', '2tn3d', 'o[O:0,0,0,i{Entry No.: 99};C:99,0,0,i{Entry No.: 99};]2[C:99,0,0,i{Entry No.: 99};]t[C:99,0,0,i{Entry No.: 99};]n[C:99,0,0,i{Entry No.: 99};]3[C:99,0,0,i{Entry No.: 99};C:99,0,0,i{Entry No.: 99};C:99,0,0,i{Entry No.: 99};]d[D:99,0,0,i{Entry No.: 99};C:99,0,0,i{Entry No.: 99};]');
    end;

    [Test]
    procedure V_OTHKEY()
    begin
        View('OTHKEY', '2tn3d', 'o[O:0,0,0,i{Entry No.: 3};C:3,0,0,i{Entry No.: 3};]2[C:3,0,0,i{Entry No.: 3};]t[C:3,0,0,i{Entry No.: 3};]n[C:3,0,0,i{Entry No.: 3};]3[C:3,0,0,i{Entry No.: 3};C:3,0,0,i{Entry No.: 3};R:3,3,30,r{Entry No.: 3};C:3,3,30,r{Entry No.: 3};]d[R:3,3,30,r{Entry No.: 3};D:3,3,30,r{Entry No.: 3};R:3,3,30,r{Entry No.: 3};R:3,3,30,r{Entry No.: 3};C:3,3,30,r{Entry No.: 3};]');
    end;

    local procedure Rows(Op: Text; Steps: Text; Expected: Text)
    var
        P: TestPage "XA HXO Host Rows";
    begin
        Log.Initialize(Op, 'std');
        P.OpenEdit();
        Walk(P, Steps);
        Check(Expected);
    end;

    local procedure View(Op: Text; Steps: Text; Expected: Text)
    var
        P: TestPage "XA HXO Host Rows";
    begin
        Log.Initialize(Op, 'std');
        P.OpenView();
        Walk(P, Steps);
        Check(Expected);
    end;

    local procedure Walk(var P: TestPage "XA HXO Host Rows"; Steps: Text)
    var
        I: Integer;
        S: Text;
    begin
        Log.Mark('o');
        for I := 1 to StrLen(Steps) do begin
            S := CopyStr(Steps, I, 1);
            case S of
                '2':
                    P.GoToKey(2);
                '3':
                    P.GoToKey(3);
                't':
                    P.First();
                'n':
                    P.Next();
                'd':
                    P.Info.Dump.Invoke();
            end;
            Log.Mark(S);
        end;
    end;

    local procedure RowsProv(Op: Text; Steps: Text; Expected: Text)
    var
        P: TestPage "XA HXO Host Rows Prov";
        I: Integer;
        S: Text;
    begin
        Log.Initialize(Op, 'std');
        P.OpenEdit();
        Log.Mark('o');
        for I := 1 to StrLen(Steps) do begin
            S := CopyStr(Steps, I, 1);
            case S of
                '2':
                    P.GoToKey(2);
                '3':
                    P.GoToKey(3);
                't':
                    P.First();
                'n':
                    P.Next();
                'd':
                    P.Info.Dump.Invoke();
            end;
            Log.Mark(S);
        end;
        Check(Expected);
    end;

    local procedure Check(Expected: Text)
    begin
        Observer.Observe('log', Log.Taken());
        Observer.Expect('log', Expected);
        Observer.Verify();
    end;
}
