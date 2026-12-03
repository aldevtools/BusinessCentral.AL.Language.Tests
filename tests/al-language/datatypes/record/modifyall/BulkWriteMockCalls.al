// Scope: fixture
// Fixture of the bulk-write probe in tests/al-language-testlibraries/permissions/bulk-writes/ (al-runner issue 8068). That app has
//   no compile dependency on Permissions Mock, so this codeunit makes the Permissions Mock (131006) calls for it. Every procedure
//   passes its call on unchanged.
// local object: the testlibraries app cannot declare a Permissions Mock variable.

codeunit 77744 "PRM BW Mock Calls"
{
    var
        Mock: Codeunit "Permissions Mock";

    procedure IsStarted(): Boolean
    begin
        exit(Mock.IsStarted());
    end;

    procedure Start()
    begin
        Mock.Start();
    end;

    procedure Stop()
    begin
        Mock.Stop();
    end;

    procedure ClearAssignments()
    begin
        Mock.ClearAssignments();
    end;

    procedure Set(RoleId: Code[20])
    begin
        Mock.Set(RoleId);
    end;

    procedure Assign(RoleId: Code[20])
    begin
        Mock.Assign(RoleId);
    end;
}
