// @expect AL0797 | Table 'LT MV XA Probe Row' is moved. Reason: Moved to AL Language XApp A. Tag: 1.0.
// @depends AL Language XApp B,Base Application,System Application
// Fixture B declares a Moved stub whose MovedTo app (fixture A) is not a dependency of this app: AL0797 at the stub.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
codeunit 57680 "MNC CU 5583"
{
    procedure P()
    var
        R: Record "LT MV XA Probe Row";
    begin
        R.Init();
    end;
}
