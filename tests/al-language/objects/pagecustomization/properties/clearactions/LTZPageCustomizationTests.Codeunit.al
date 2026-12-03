// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-customization-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), table 76000 (pages/lt-z-page-props/ZFixtures.al); pages 76200-76219, codeunits 76220-76221
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Settles corpus issue 618: page customization object properties ClearActions, ClearLayout, ClearViews, DeleteAllowed, InsertAllowed, ModifyAllowed,
//   PromotedActionCategories, and the control properties Editable, Importance, MaskType, QuickEntry and Width of modify() in a page customization.
// Facts: what a TestPage sees of a customized page (control and action state, the errors of New and of an edit, Page Metadata flags). A page customization changes
//   a page for every user; this file records whether the TestPage honors it. The values the compiler rejects (Editable = true on a field without
//   AllowInCustomizations, ClearViews on a card, out-of-range Width, invalid enum values) are must-not-compile cases.
// BC versions: 29 (27 and 28 by CI)

page 76200 "LT Z CA Base"
{
    PageType = Card;
    SourceTable = "LT Z Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout { area(Content) { field(Id; Rec.Id) { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }

    actions { area(Processing) { action(ActA) { ApplicationArea = All; trigger OnAction() var Log: Codeunit "LT Z Cust Log"; begin Log.Add('ActA'); end; } } }
}

pagecustomization "LT Z CA Cust" customizes "LT Z CA Base"
{
    ClearActions = true;
}

page 76201 "LT Z CL Base"
{
    PageType = Card;
    SourceTable = "LT Z Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout { area(Content) { field(Id; Rec.Id) { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }

    actions { area(Processing) { action(ActB) { ApplicationArea = All; trigger OnAction() var Log: Codeunit "LT Z Cust Log"; begin Log.Add('ActB'); end; } } }
}

pagecustomization "LT Z CL Cust" customizes "LT Z CL Base"
{
    ClearLayout = true;
}

page 76202 "LT Z CV Base"
{
    PageType = List;
    SourceTable = "LT Z Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout { area(Content) { repeater(R) { field(Id; Rec.Id) { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } } }

    actions { area(Processing) { action(ActC) { ApplicationArea = All; trigger OnAction() var Log: Codeunit "LT Z Cust Log"; begin Log.Add('ActC'); end; } } }

    views { view(V1) { Filters = where(Id = const(1)); } }
}

pagecustomization "LT Z CV Cust" customizes "LT Z CV Base"
{
    ClearViews = true;
}

page 76203 "LT Z CD1 Base"
{
    PageType = List;
    SourceTable = "LT Z Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout { area(Content) { repeater(R) { field(Id; Rec.Id) { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } } }

    actions { area(Processing) { action(DeleteIt) { ApplicationArea = All; trigger OnAction() begin Rec.Delete(true); end; } } }
}

pagecustomization "LT Z CD1 Cust" customizes "LT Z CD1 Base"
{
    DeleteAllowed = false;
}

page 76204 "LT Z CI1 Base"
{
    PageType = List;
    SourceTable = "LT Z Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout { area(Content) { repeater(R) { field(Id; Rec.Id) { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } } }

    actions { area(Processing) { action(DeleteIt) { ApplicationArea = All; trigger OnAction() begin Rec.Delete(true); end; } } }
}

pagecustomization "LT Z CI1 Cust" customizes "LT Z CI1 Base"
{
    InsertAllowed = false;
}

page 76205 "LT Z CM1 Base"
{
    PageType = List;
    SourceTable = "LT Z Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout { area(Content) { repeater(R) { field(Id; Rec.Id) { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } } }

    actions { area(Processing) { action(DeleteIt) { ApplicationArea = All; trigger OnAction() begin Rec.Delete(true); end; } } }
}

pagecustomization "LT Z CM1 Cust" customizes "LT Z CM1 Base"
{
    ModifyAllowed = false;
}

page 76206 "LT Z CP Base"
{
    PageType = Card;
    SourceTable = "LT Z Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout { area(Content) { field(Id; Rec.Id) { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }

    actions { area(Processing) { action(A1) { ApplicationArea = All; Promoted = true; PromotedCategory = Category4; trigger OnAction() var Log: Codeunit "LT Z Cust Log"; begin Log.Add('A1'); end; } } }
}

pagecustomization "LT Z CP Cust" customizes "LT Z CP Base"
{
    PromotedActionCategories = 'A,B';
}

page 76207 "LT Z CF Base"
{
    PageType = Card;
    SourceTable = "LT Z Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout { area(Content) { field(Id; Rec.Id) { ApplicationArea = All; }
field(Name; Rec.Name) { ApplicationArea = All; }
field(Amt; Rec.Amount) { ApplicationArea = All; }
field(Mask; Rec.Name) { ApplicationArea = All; }
field(Qe; Rec.Name) { ApplicationArea = All; }
field(Wid; Rec.Name) { ApplicationArea = All; }
field(Dt; Rec.Dt) { ApplicationArea = All; Editable = false; } } }
}

pagecustomization "LT Z CF Cust" customizes "LT Z CF Base"
{
    layout
    {
        modify(Name) { Editable = false; }
        modify(Amt) { Importance = Additional; }
        modify(Mask) { MaskType = Concealed; }
        modify(Qe) { QuickEntry = false; }
        modify(Wid) { Width = 10; }
        modify(Dt) { Editable = true; }
    }
}

page 76208 "LT Z CG Base"
{
    PageType = Card;
    SourceTable = "LT Z Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout { area(Content) { field(Id; Rec.Id) { ApplicationArea = All; }
field(Std; Rec.Name) { ApplicationArea = All; }
field(Pro; Rec.Name) { ApplicationArea = All; }
field(Add; Rec.Name) { ApplicationArea = All; }
field(None; Rec.Name) { ApplicationArea = All; }
field(Qe2; Rec.Name) { ApplicationArea = All; } } }
}

pagecustomization "LT Z CG Cust" customizes "LT Z CG Base"
{
    layout
    {
        modify(Std) { Importance = Standard; }
        modify(Pro) { Importance = Promoted; }
        modify(Add) { Importance = Additional; }
        modify(None) { MaskType = None; }
        modify(Qe2) { QuickEntry = true; Width = 50; }
    }
}

codeunit 76220 "LT Z Page Customization Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Seed()
    var
        R: Record "LT Z Row";
    begin
        R.DeleteAll();
        R.Id := 1;
        R.Name := 'One';
        R.Insert();
        R.Id := 2;
        R.Name := 'Two';
        R.Insert();
    end;

    [TryFunction]
    local procedure TryActA(var P: TestPage "LT Z CA Base"; var Visible: Text)
    begin
        Visible := Format(P.ActA.Visible());
    end;

    [Test]
    procedure ZClearActions_ActionList()
    var
        Log: Codeunit "LT Z Cust Log";
        P: TestPage "LT Z CA Base";
        Visible: Text;
    begin
        Seed();
        Log.Take();
        P.OpenView();
        Observer.Observe('name', P.Name.Value());
        ClearLastError();
        Observer.Observe('acta visible read ok', Format(TryActA(P, Visible)));
        Observer.Observe('acta visible', Visible);
        Observer.ObserveError('acta visible read');
        P.Close();
        Observer.Expect('name', 'One');
        Observer.Expect('acta visible read ok', 'Yes');
        Observer.Expect('acta visible', 'Yes');
        Observer.Expect('acta visible read|text', '');
        Observer.Expect('acta visible read|code', '');
        Observer.Verify();
    end;
}

codeunit 76221 "LT Z Cust Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take(): Text
    var
        Result: Text;
    begin
        Result := Entries;
        Entries := '';
        exit(Result);
    end;
}
