// Probe of what "CodeUnit Metadata" (2000000137) and "Feature Key" (2000000211) show during the install of app B (al-runner issue 6924):
// the install code of B runs the probe of fixture A's hub 96292, per database and per company (see tests/al-language-xapp-a/CmFkInstallXa.al).
// This codeunit is also the codeunit of B that the probe looks up in CodeUnit Metadata. Install code must never fail: the hub reads in
// TryFunctions and writes only `if Insert() then;` into a DataPerCompany = false table.
// local object: the test asserts whether CodeUnit Metadata shows this codeunit of B during the install of another app.

codeunit 96298 "LT CMFK XB Install"
{
    Subtype = Install;

    trigger OnInstallAppPerDatabase()
    var
        Hub: Codeunit "LT CMFK Hub";
    begin
        Hub.Probe('B', 'db');
    end;

    trigger OnInstallAppPerCompany()
    var
        Hub: Codeunit "LT CMFK Hub";
    begin
        Hub.Probe('B', 'co');
    end;
}
