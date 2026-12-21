// @expect AL0185 | Table 'LT MV XA Probe Row' is missing
// @depends AL Language XApp C,Base Application,System Application
// The stub is in fixture B; this app depends on fixture C, which depends on B without propagating it: the table is missing (AL0185), not moved.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
codeunit 57740 "MNC CU 5585"
{
    procedure P()
    var
        R: Record "LT MV XA Probe Row";
    begin
        R.Init();
    end;
}
