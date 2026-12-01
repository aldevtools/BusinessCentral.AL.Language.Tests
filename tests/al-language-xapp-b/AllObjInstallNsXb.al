// Probe of the AllObj and AllObjWithCaption columns during the install of another app (al-runner issue 9807): a table of B in a namespace. The install
// code of A, B and D reads its rows through fixture A's hub 94693 (Columns, tests/al-language-xapp-a/AllObjInstallXa.al), and the test
// "LT AllObj Install Columns" (tests/al-language/install-upgrade/install-triggers/AllObjInstallColumns.al) compares them with the test session.
// B has no dependency path to D.
// local object: the test asserts the "AL Namespace" and the other columns AllObj shows for this table during an install.
namespace ALLanguage.Probe.AllObjInstallB;

table 61387 "INS AllObj Inst XB Ns Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
    }

    keys { key(PK; "No.") { Clustered = true; } }
}
