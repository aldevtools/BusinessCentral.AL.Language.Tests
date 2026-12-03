// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testpage-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); Base Application table "Sales Comment Line" and page
//                "Sales Comment Sheet" (both ship in Base Application, which this app depends on);
//                the tableextension, pageextension and test codeunit below (ids 67480, 67481, 67482).
//
// Probe (AL Runner issue aldevtools/BusinessCentral.AL.Runner#8906): a TestPage on a MICROSOFT page that a
// pageextension of this app extends, in the shapes the reporter used:
//   - Visible() of a pageextension control whose Visible property is an extension variable: never assigned,
//     and assigned true in the extension's OnOpenPage; opened with OpenEdit, OpenView and trapped.
//   - read and write of a pageextension control bound to the base field (Rec.Comment) and of one bound to a
//     Boolean field a tableextension adds to "Sales Comment Line"; Close, then Get reads the stored row.
//   - a page opened by AL through a Page variable (SetTableView + Run) and trapped by the TestPage: write the
//     page's own Comment control and the tableextension Boolean control, Close, Get.
//   - GetField with an id no control declares on that trapped page: the error text.
// The page is Microsoft's on purpose: the reporter's failures were specific to a page that ships in a
// dependency (it is compiled before this app); TestPageExtensionControlTrapped_Page.al and
// TestPageExtensionControlBinding_Page.al cover the same controls on a page of this app.
// Rows: every test deletes the "Sales Comment Line" rows whose "No." starts with PXSC- and writes only those.
// The facts are the Expect lines of each test; written against BC 27.5, measured by corpus CI on 27.5, 28.5, 29.0.

codeunit 56417 "PXSC Tests Close"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Initialize(var Comment: Record "Sales Comment Line"; No: Code[20])
    var
        Existing: Record "Sales Comment Line";
    begin
        Existing.SetFilter("No.", 'PXSC-*');
        Existing.DeleteAll();
        Comment.Init();
        Comment."Document Type" := Comment."Document Type"::Order;
        Comment."No." := No;
        Comment."Document Line No." := 0;
        Comment."Line No." := 10000;
        Comment.Comment := 'Allocation comment';
        Comment."PXSC Flag" := false;
        Comment.Insert(false);
    end;

    local procedure Stored(var Comment: Record "Sales Comment Line")
    begin
        Comment.Get(Comment."Document Type", Comment."No.", Comment."Document Line No.", Comment."Line No.");
    end;

    [Test]
    procedure Trapped_BaseCommentControl_EditPersistsAfterClose()
    var
        Observer: Codeunit "Probe Observer";
        Comment: Record "Sales Comment Line";
        PageInstance: Page "Sales Comment Sheet";
        Sheet: TestPage "Sales Comment Sheet";
    begin
        Initialize(Comment, 'PXSC-TRAP-BASE');
        Comment.SetRange("Document Type", Comment."Document Type");
        Comment.SetRange("No.", Comment."No.");
        PageInstance.SetTableView(Comment);
        Sheet.Trap();
        PageInstance.Run();
        Sheet.GoToRecord(Comment);
        Sheet.Comment.SetValue('Changed through trap');
        Observer.Observe('base control after set', Sheet.Comment.Value());
        Observer.Observe('ext copy after set', Sheet.PXSCCopy.Value());
        Sheet.Close();
        Stored(Comment);
        Observer.Observe('stored comment', Comment.Comment);
        Observer.Expect('base control after set', 'Changed through trap');
        Observer.Expect('ext copy after set', 'Changed through trap');
        Observer.Expect('stored comment', 'Changed through trap');
        Observer.Verify();
    end;

    [Test]
    procedure Trapped_ExtControlOnTableExtBoolean_EditPersistsAfterClose()
    var
        Observer: Codeunit "Probe Observer";
        Comment: Record "Sales Comment Line";
        PageInstance: Page "Sales Comment Sheet";
        Sheet: TestPage "Sales Comment Sheet";
    begin
        Initialize(Comment, 'PXSC-TRAP-FLAG');
        Comment.SetRange("Document Type", Comment."Document Type");
        Comment.SetRange("No.", Comment."No.");
        PageInstance.SetTableView(Comment);
        Sheet.Trap();
        PageInstance.Run();
        Sheet.GoToRecord(Comment);
        Sheet.PXSCFlag.SetValue(true);
        Observer.Observe('flag after set', Format(Sheet.PXSCFlag.AsBoolean()));
        Sheet.Close();
        Stored(Comment);
        Observer.Observe('stored flag', Format(Comment."PXSC Flag"));
        Observer.Expect('flag after set', 'Yes');
        Observer.Expect('stored flag', 'Yes');
        Observer.Verify();
    end;
}
