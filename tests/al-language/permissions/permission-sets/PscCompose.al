// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-permissions-on-database-objects
// Scope: in-scope
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers; every literal asserted below is what all three produced.
// Fixtures used: PscObjects.al, PscSets.al.
// BC facts: a set grants its own permissions plus those of its included sets (each composed the same way), minus those
// of its excluded sets (also composed the same way). This takes away own grants too. Assigned sets are added up, so
// one set's exclusions never reach another assigned set. A second include path that does not exclude keeps the grant.
// An extension of a set adds to it before the exclusions apply.
// D--- on "User Setup", "Approval Entry" or "No. Series" for a set that grants nothing there: see Exact_NoGrant.

codeunit 72660 "PSC Compose"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit "Library Assert";
        Levels: Codeunit "PSC Levels";

    local procedure Check(Exact: Boolean; First: Code[20]; Second: Code[20]; Tables: Text; Expected: Text)
    begin
        Assert.AreEqual(Expected, Levels.Measure(Exact, First, Second, Tables), First + ' + ' + Second);
    end;

    // an included set that includes and excludes, two levels, and two assigned sets
    [Test] procedure Set_A() begin Check(false, 'PSC A', '', 'T1,T2,T3,T4,NS', 'T1=DDDD T2=D--- T3=DDDD T4=---- NS=D---'); end;
    [Test] procedure Exact_A() begin Check(true, 'PSC A', '', 'T1,T2,T3,T4,NS', 'T1=DDDD T2=D--- T3=DDDD T4=---- NS=D---'); end;
    [Test] procedure Set_B() begin Check(false, 'PSC B', '', 'T1,T2,T3,T4,T6,NS', 'T1=DDD- T2=D--- T3=DDDD T4=---- T6=DDD- NS=D---'); end;
    [Test] procedure Exact_B() begin Check(true, 'PSC B', '', 'T1,T2,T3,T4,T6,NS', 'T1=DDD- T2=D--- T3=DDDD T4=---- T6=DDD- NS=D---'); end;
    [Test] procedure Set_Narrow_Grantex() begin Check(false, 'PSC NARROW', 'PSC GRANTEX', 'T1,T2,T3,T4,NS', 'T1=DDDD T2=DDDD T3=-DDD T4=---- NS=D---'); end;
    [Test] procedure Set_Grantex_Narrow() begin Check(false, 'PSC GRANTEX', 'PSC NARROW', 'T1,T2,T3,T4,NS', 'T1=DDDD T2=DDDD T3=-DDD T4=---- NS=D---'); end;
    [Test] procedure Exact_Narrow_Grantex() begin Check(true, 'PSC NARROW', 'PSC GRANTEX', 'T1,T2,T3,T4,NS', 'T1=DDDD T2=DDDD T3=-DDD T4=---- NS=D---'); end;
    [Test] procedure Set_A_Grantex() begin Check(false, 'PSC A', 'PSC GRANTEX', 'T1,T2,T3,T4,NS', 'T1=DDDD T2=DDDD T3=DDDD T4=---- NS=D---'); end;
    [Test] procedure Set_Narrow() begin Check(false, 'PSC NARROW', '', 'T1,T2,T3,T4,NS', 'T1=DDDD T2=D--- T3=---- T4=---- NS=D---'); end;

    // exclusions from Microsoft sets, and a second set that grants the same back
    [Test] procedure Exact_BusFull() begin Check(true, 'PSC BUSW', '', 'US,AE,NS', 'US=DDDD AE=D--- NS=DDDD'); end;
    [Test] procedure Set_BusFull() begin Check(false, 'PSC BUSW', '', 'US,AE,NS', 'US=DDDD AE=Diii NS=DDDD'); end;
    [Test] procedure Exact_Hard() begin Check(true, 'PSC HARD', '', 'US,AE,NS', 'US=D--- AE=D--- NS=DDDD'); end;
    [Test] procedure Set_Hard() begin Check(false, 'PSC HARD', '', 'US,AE,NS', 'US=D--- AE=D--- NS=DDDD'); end;
    [Test] procedure Exact_Hard_EngI() begin Check(true, 'PSC HARD', 'PSC ENGI', 'US,AE,NS', 'US=D--- AE=D--- NS=DDDD'); end;
    [Test] procedure Set_Hard_EngI() begin Check(false, 'PSC HARD', 'PSC ENGI', 'US,AE,NS', 'US=Diii AE=Diii NS=DDDD'); end;
    [Test] procedure Exact_Hard_EngD() begin Check(true, 'PSC HARD', 'PSC ENGD', 'US,AE,NS', 'US=DDDD AE=DDDD NS=DDDD'); end;
    [Test] procedure Set_EngD_Hard() begin Check(false, 'PSC ENGD', 'PSC HARD', 'US,AE,NS', 'US=DDDD AE=DDDD NS=DDDD'); end;
    [Test] procedure Set_Sibling_Grants_Back() begin Check(false, 'PSC SIBUS', '', 'US,AE,NS', 'US=DDDD AE=DDDD NS=DDDD'); end;
    [Test] procedure Exact_Basic() begin Check(true, 'PSC BASICW', '', 'US,AE,NS', 'US=D--- AE=D--- NS=D---'); end;
    [Test] procedure Set_Basic() begin Check(false, 'PSC BASICW', '', 'US,AE,NS', 'US=D--- AE=Diii NS=D---'); end;
    [Test] procedure Exact_BasicX() begin Check(true, 'PSC BASICX', '', 'US,AE,NS', 'US=D--- AE=D--- NS=----'); end;
    [Test] procedure Set_BasicX() begin Check(false, 'PSC BASICX', '', 'US,AE,NS', 'US=D--- AE=D--- NS=i---'); end;
    [Test] procedure Set_BasicX_EngD() begin Check(false, 'PSC BASICX', 'PSC ENGD', 'US,AE,NS', 'US=DDDD AE=DDDD NS=i---'); end;
    [Test] procedure Exact_MsExcluded() begin Check(true, 'PSC MSEX', '', 'US,NS,T1', 'US=DDDD NS=-DDD T1=DDDD'); end;
    // control: a set that grants nothing on the three Microsoft tables
    [Test] procedure Exact_NoGrant() begin Check(true, 'PSC DIR', '', 'US,AE,NS', 'US=D--- AE=D--- NS=----'); end;
    [Test] procedure Set_NoGrant() begin Check(false, 'PSC DIR', '', 'US,AE,NS', 'US=D--- AE=D--- NS=i---'); end;

    // excluded sets that include or exclude sets
    [Test] procedure Exact_Excl_TwoLevels() begin Check(true, 'PSC X2', '', 'T1,T2,T3,T4,T5', 'T1=---- T2=---- T3=DDDD T4=DDDD T5=DDDD'); end;
    [Test] procedure Exact_Excl_ThreeLevels() begin Check(true, 'PSC X3', '', 'T1,T2,T3,T4,T5', 'T1=---- T2=---- T3=---- T4=DDDD T5=DDDD'); end;
    [Test] procedure Exact_Excl_SetThatExcludes() begin Check(true, 'PSC X EXSELF', '', 'T1,T2,T3,T4,T5', 'T1=DDDD T2=---- T3=DDDD T4=DDDD T5=DDDD'); end;
    [Test] procedure Exact_Excl_ExcludesThree() begin Check(true, 'PSC X L3', '', 'T1,T2,T3,T4,T5', 'T1=---- T2=DDDD T3=---- T4=DDDD T5=DDDD'); end;
    [Test] procedure Exact_Excl_IncludesExcluding() begin Check(true, 'PSC X INCX', '', 'T1,T2,T3,T4,T5', 'T1=DDDD T2=---- T3=DDDD T4=---- T5=DDDD'); end;

    // own grants excluded, one set included through two ways
    [Test] procedure Exact_OwnExcluded() begin Check(true, 'PSC SELF', '', 'T1,T2', 'T1=---- T2=DDDD'); end;
    [Test] procedure Exact_OwnExcluded_Included() begin Check(true, 'PSC SELFINC', '', 'T1,T2', 'T1=---- T2=DDDD'); end;
    [Test] procedure Exact_OwnExcluded_Sibling() begin Check(true, 'PSC SELFSIB', '', 'T1,T2', 'T1=DDDD T2=DDDD'); end;
    [Test] procedure Exact_OwnAndIncludeExcluded() begin Check(true, 'PSC SELF2', '', 'T1,T2', 'T1=---- T2=DDDD'); end;
    [Test] procedure Exact_Diamond_Left() begin Check(true, 'PSC D L', '', 'T1,T2', 'T1=---- T2=DDDD'); end;
    [Test] procedure Exact_Diamond_Top() begin Check(true, 'PSC D TOP', '', 'T1,T2', 'T1=DDDD T2=DDDD'); end;
    [Test] procedure Exact_Diamond_TopExcludes() begin Check(true, 'PSC D TOPX', '', 'T1,T2', 'T1=---- T2=DDDD'); end;

    // permission set extensions
    [Test] procedure Exact_Ext_Target() begin Check(true, 'PSC ETGT', '', 'T1,T2,T3,T4,T5', 'T1=---- T2=DDDD T3=---- T4=DDDD T5=----'); end;
    [Test] procedure Exact_Ext_Wrap() begin Check(true, 'PSC EWRAP', '', 'T1,T2,T3,T4,T5', 'T1=---- T2=DDDD T3=---- T4=DDDD T5=----'); end;
    [Test] procedure Exact_Ext_WrapSibling() begin Check(true, 'PSC EWRAPSIB', '', 'T1,T2,T3,T4,T5', 'T1=DDDD T2=DDDD T3=---- T4=DDDD T5=----'); end;
    [Test] procedure Exact_Ext_OfExcluded() begin Check(true, 'PSC EHOLD', '', 'T1,T2,T3', 'T1=---- T2=---- T3=DDDD'); end;
}
