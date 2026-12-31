// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-clearall-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); the "CARH..." objects of ClearAllHeldReportArrayObjects.al
// Probe: al-runner pull request 11990, measured on BC 28.5 first, then asserted. BC versions: 27, 28, 29
// Facts: an array of report variables in a codeunit that two variables hold is new in both holders after ClearAll():
//   array[1] and array[2], the codeunit nested in another one or an element of an array of codeunits.
//   Clear(array[1] of codeunit) keeps the element instance.
// Not measured: a report array of more than two elements.

codeunit 67142 "CARHNested Held Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        R1: Codeunit "CARHRoot1";
        R2: Codeunit "CARHRoot2";
        O1: Codeunit "CARHNest1";
        O2: Codeunit "CARHNest2";

    local procedure One(Held: Text; RootRows: Boolean; NestRows: Boolean; WithClear: Boolean): Text
    var
        L: Codeunit "CARHNest1";
        Log: Text;
    begin
        Clear(R1);
        Clear(O1);
        R1.Prime(RootRows, NestRows);
        if Held = 'global' then
            R1.Give(O1);
        if Held = 'local' then
            R1.Give(L);
        Log := 'before ' + R1.State();
        if WithClear then
            Clear(R1)
        else
            ClearAll();
        Log += ';root ' + R1.State();
        if Held = 'global' then
            Log += ';other ' + O1.State();
        if Held = 'local' then
            Log += ';other ' + L.State();
        exit(Log);
    end;

    local procedure Two(Held: Text; RootRows: Boolean; NestRows: Boolean; WithClear: Boolean): Text
    var
        L: Codeunit "CARHNest2";
        Log: Text;
    begin
        Clear(R2);
        Clear(O2);
        R2.Prime(RootRows, NestRows);
        if Held = 'global' then
            R2.Give(O2);
        if Held = 'local' then
            R2.Give(L);
        Log := 'before ' + R2.State();
        if WithClear then
            Clear(R2)
        else
            ClearAll();
        Log += ';root ' + R2.State();
        if Held = 'global' then
            Log += ';other ' + O2.State();
        if Held = 'local' then
            Log += ';other ' + L.State();
        exit(Log);
    end;

    local procedure Check(Actual: Text; Expected: Text)
    var
        O: Codeunit "Probe Observer";
    begin
        O.Observe('log', Actual);
        O.Expect('log', Expected);
        O.Verify();
    end;

    [Test]
    procedure A1_None_Rows()
    begin
        Check(One('', true, false, false),
            'before root.rows=1 n=3 rows=0 r1=5/0;root root.rows=1 n=0 rows=0 r1=0/0');
    end;

    [Test]
    procedure A1_Global_Rows()
    begin
        Check(One('global', true, false, false),
            'before root.rows=1 n=3 rows=0 r1=5/0;root root.rows=1 n=0 rows=0 r1=0/0;other n=0 rows=0 r1=0/0');
    end;

    [Test]
    procedure A1_Global_NoRows()
    begin
        Check(One('global', false, false, false),
            'before root.rows=0 n=3 rows=0 r1=5/0;root root.rows=0 n=0 rows=0 r1=0/0;other n=0 rows=0 r1=0/0');
    end;

    [Test]
    procedure A1_Global_NestRows()
    begin
        Check(One('global', true, true, false),
            'before root.rows=1 n=3 rows=1 r1=5/1;root root.rows=1 n=0 rows=1 r1=0/0;other n=0 rows=1 r1=0/0');
    end;

    [Test]
    procedure A1_Local_Rows()
    begin
        Check(One('local', true, false, false),
            'before root.rows=1 n=3 rows=0 r1=5/0;root root.rows=1 n=0 rows=0 r1=0/0;other n=0 rows=0 r1=0/0');
    end;

    [Test]
    procedure A2_None_Rows()
    begin
        Check(Two('', true, false, false),
            'before root.rows=1 n=3 rows=0 r1=5/0 r2=6/0;root root.rows=1 n=0 rows=0 r1=0/0 r2=0/0');
    end;

    [Test]
    procedure A2_Global_Rows()
    begin
        Check(Two('global', true, false, false),
            'before root.rows=1 n=3 rows=0 r1=5/0 r2=6/0;root root.rows=1 n=0 rows=0 r1=0/0 r2=0/0;other n=0 rows=0 r1=0/0 r2=0/0');
    end;

    [Test]
    procedure A2_Global_NoRows()
    begin
        Check(Two('global', false, false, false),
            'before root.rows=0 n=3 rows=0 r1=5/0 r2=6/0;root root.rows=0 n=0 rows=0 r1=0/0 r2=0/0;other n=0 rows=0 r1=0/0 r2=0/0');
    end;

    [Test]
    procedure A2_Global_NestRows()
    begin
        Check(Two('global', true, true, false),
            'before root.rows=1 n=3 rows=1 r1=5/1 r2=6/1;root root.rows=1 n=0 rows=1 r1=0/0 r2=0/0;other n=0 rows=1 r1=0/0 r2=0/0');
    end;

    [Test]
    procedure A2_Local_Rows()
    begin
        Check(Two('local', true, false, false),
            'before root.rows=1 n=3 rows=0 r1=5/0 r2=6/0;root root.rows=1 n=0 rows=0 r1=0/0 r2=0/0;other n=0 rows=0 r1=0/0 r2=0/0');
    end;

    [Test]
    procedure A2_Global_ClearRoot_Rows()
    begin
        Check(Two('global', true, false, true),
            'before root.rows=1 n=3 rows=0 r1=5/0 r2=6/0;root root.rows=0 n=0 rows=0 r1=0/0 r2=0/0;other n=3 rows=0 r1=5/0 r2=6/0');
    end;
}

codeunit 67143 "CARHStore Array Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        S11: array[1] of Codeunit "CARHNest1";
        S12: array[1] of Codeunit "CARHNest2";
        S22: array[2] of Codeunit "CARHNest2";
        O1: Codeunit "CARHNest1";
        O2: Codeunit "CARHNest2";

    local procedure One(Held: Boolean; WithRows: Boolean): Text
    var
        Log: Text;
    begin
        Clear(S11);
        Clear(O1);
        S11[1].Prime(WithRows);
        if Held then
            O1 := S11[1];
        ClearAll();
        Log := 'elem1 ' + S11[1].State();
        if Held then
            Log += ';other ' + O1.State();
        exit(Log);
    end;

    local procedure Two(Held: Boolean; WithRows: Boolean; WithClear: Boolean): Text
    var
        Log: Text;
    begin
        Clear(S12);
        Clear(O2);
        S12[1].Prime(WithRows);
        if Held then
            O2 := S12[1];
        if WithClear then
            Clear(S12)
        else
            ClearAll();
        Log := 'elem1 ' + S12[1].State();
        if Held then
            Log += ';other ' + O2.State();
        exit(Log);
    end;

    local procedure Pair(Held: Boolean; WithRows: Boolean): Text
    var
        Log: Text;
    begin
        Clear(S22);
        Clear(O2);
        S22[1].Prime(WithRows);
        S22[2].Prime(WithRows);
        if Held then
            O2 := S22[1];
        ClearAll();
        Log := 'elem1 ' + S22[1].State() + ';elem2 ' + S22[2].State();
        if Held then
            Log += ';other ' + O2.State();
        exit(Log);
    end;

    local procedure Check(Actual: Text; Expected: Text)
    var
        O: Codeunit "Probe Observer";
    begin
        O.Observe('log', Actual);
        O.Expect('log', Expected);
        O.Verify();
    end;

    [Test]
    procedure Arr1_Rps1_Held_Rows()
    begin
        Check(One(true, true), 'elem1 n=0 rows=1 r1=0/0;other n=0 rows=1 r1=0/0');
    end;

    [Test]
    procedure Arr1_Rps1_Held_NoRows()
    begin
        Check(One(true, false), 'elem1 n=0 rows=0 r1=0/0;other n=0 rows=0 r1=0/0');
    end;

    [Test]
    procedure Arr1_Rps1_None_Rows()
    begin
        Check(One(false, true), 'elem1 n=0 rows=1 r1=0/0');
    end;

    [Test]
    procedure Arr1_Rps2_Held_Rows()
    begin
        Check(Two(true, true, false), 'elem1 n=0 rows=1 r1=0/0 r2=0/0;other n=0 rows=1 r1=0/0 r2=0/0');
    end;

    [Test]
    procedure Arr1_Rps2_Held_NoRows()
    begin
        Check(Two(true, false, false), 'elem1 n=0 rows=0 r1=0/0 r2=0/0;other n=0 rows=0 r1=0/0 r2=0/0');
    end;

    [Test]
    procedure Arr1_Rps2_None_Rows()
    begin
        Check(Two(false, true, false), 'elem1 n=0 rows=1 r1=0/0 r2=0/0');
    end;

    [Test]
    procedure Arr1_Rps2_Held_ClearArray_Rows()
    begin
        Check(Two(true, true, true), 'elem1 n=0 rows=1 r1=0/0 r2=0/0;other n=0 rows=1 r1=0/0 r2=0/0');
    end;

    [Test]
    procedure Arr2_Rps2_Held_Rows()
    begin
        Check(Pair(true, true),
            'elem1 n=0 rows=1 r1=0/0 r2=0/0;elem2 n=0 rows=1 r1=0/0 r2=0/0;other n=0 rows=1 r1=0/0 r2=0/0');
    end;

    [Test]
    procedure Arr2_Rps2_None_Rows()
    begin
        Check(Pair(false, true), 'elem1 n=0 rows=1 r1=0/0 r2=0/0;elem2 n=0 rows=1 r1=0/0 r2=0/0');
    end;
}
