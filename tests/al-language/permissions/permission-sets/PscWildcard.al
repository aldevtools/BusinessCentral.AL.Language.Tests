// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-permissions-on-database-objects
// Scope: in-scope
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers; every literal asserted below is what all three produced.
// Fixtures used: PscObjects.al, PscSets.al.
// BC facts: an exclusion takes permission by permission, also out of "tabledata * =" grants. Excluding a direct
// permission removes it, direct or indirect. Excluding an indirect permission removes an indirect one and turns a
// direct one into indirect.

codeunit 72661 "PSC Wild"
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

    [Test] procedure Set_WR() begin Check(false, 'PSC W R', '', 'T1,T2', 'T1=D--- T2=D---'); end;
    [Test] procedure Set_W1() begin Check(false, 'PSC W1', '', 'T1,T2', 'T1=---- T2=DDDD'); end;
    [Test] procedure Exact_W1() begin Check(true, 'PSC W1', '', 'T1,T2', 'T1=---- T2=DDDD'); end;
    [Test] procedure Set_W2() begin Check(false, 'PSC W2', '', 'T1,T2', 'T1=D--- T2=DDDD'); end;
    [Test] procedure Set_W3() begin Check(false, 'PSC W3', '', 'T1,T2', 'T1=---- T2=D---'); end;
    [Test] procedure Set_W4() begin Check(false, 'PSC W4', '', 'T1,T2', 'T1=D--- T2=D---'); end;
    [Test] procedure Set_W5() begin Check(false, 'PSC W5', '', 'T1,T2', 'T1=-DDD T2=-DDD'); end;
    [Test] procedure Set_W6() begin Check(false, 'PSC W6', '', 'T1,T2,T6', 'T1=-DDD T2=-DDD T6=----'); end;
    [Test] procedure Set_W7() begin Check(false, 'PSC W7', '', 'T1,T2,T6', 'T1=---- T2=---- T6=----'); end;
    [Test] procedure Set_W10() begin Check(false, 'PSC W10', '', 'T1,T2', 'T1=D--- T2=D---'); end;
    [Test] procedure Set_W1_GrantsBack() begin Check(false, 'PSC W1', 'PSC M1 R', 'T1,T2', 'T1=D--- T2=DDDD'); end;
    [Test] procedure Set_GrantsBack_W1() begin Check(false, 'PSC M1 R', 'PSC W1', 'T1,T2', 'T1=D--- T2=DDDD'); end;

    // excluding an indirect read from "* = R" turns it into an indirect one on that table
    [Test] procedure Set_W8() begin Check(false, 'PSC W8', '', 'T1,T2', 'T1=i--- T2=D---'); end;
    [Test] procedure Exact_W8() begin Check(true, 'PSC W8', '', 'T1,T2', 'T1=---- T2=D---'); end;

    [Test] procedure Set_Ind()begin Check(false, 'PSC IND', '', 'T1,T2,T3', 'T1=iiii T2=iiii T3=----'); end;
    [Test] procedure Set_Dir() begin Check(false, 'PSC DIR', '', 'T1,T2,T3', 'T1=DDDD T2=DDDD T3=----'); end;
    [Test] procedure Set_I1_IndMinusDirect() begin Check(false, 'PSC I1', '', 'T1,T2', 'T1=---- T2=iiii'); end;
    [Test] procedure Set_I2_DirectMinusInd() begin Check(false, 'PSC I2', '', 'T1,T2', 'T1=iiii T2=DDDD'); end;
    [Test] procedure Set_I3_IndMinusInd() begin Check(false, 'PSC I3', '', 'T1,T2', 'T1=---- T2=iiii'); end;
    [Test] procedure Set_I5_WildMinusInd() begin Check(false, 'PSC I5', '', 'T1,T2', 'T1=iiii T2=DDDD'); end;
    [Test] procedure Set_I6_DirectMinusWildInd() begin Check(false, 'PSC I6', '', 'T1,T2', 'T1=iiii T2=iiii'); end;
    [Test] procedure Set_I7_WildIndMinusDirect() begin Check(false, 'PSC I7', '', 'T1,T2', 'T1=---- T2=iiii'); end;
    [Test] procedure Set_I8_WildIndMinusInd() begin Check(false, 'PSC I8', '', 'T1,T2', 'T1=---- T2=iiii'); end;
    [Test] procedure Set_I2_Ind() begin Check(false, 'PSC I2', 'PSC IND', 'T1,T2', 'T1=iiii T2=DDDD'); end;
}
