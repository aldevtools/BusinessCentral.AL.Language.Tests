// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), table 76000, card 76001 (pages/lt-z-page-props/ZFixtures.al); pages 76300-76329, page extensions 76330-76359, codeunits 76360-76362
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Settles corpus issue 619: properties of a control that a page extension sets in modify(): AssistEdit, BlankZero, CaptionClass, ClosingDates, HideValue,
//   LookupPageId, OptionCaptionML, QuickEntry, ShowCaption, ShowMandatory, Style, Width.
// Facts: what a TestPage reads from the modified control, the trigger that AssistEdit and Lookup fire, the option captions per language.
//   MaskType in modify() compiles but BC refuses to publish the app ("Modifications to property MaskType are not supported"): not pinnable in this app.
//   Properties that a page extension cannot modify (DecimalPlaces, DrillDown, Lookup, ShowFilter, UpdatePropagation) and invalid values are must-not-compile cases.
// BC versions: 29 (27 and 28 by CI)

page 76300 "LT Z Mod Base"
{
    PageType = Card;
    SourceTable = "LT Z Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(Plain; Rec.Name) { ApplicationArea = All; }
            field(Zero; Rec.Amount) { ApplicationArea = All; }
            field(ZeroPlain; Rec.Amount) { ApplicationArea = All; }
            field(ZeroOff; Rec.Amount) { ApplicationArea = All; BlankZero = true; }
            field(Cap; Rec.Name) { ApplicationArea = All; Caption = 'Base caption'; }
            field(CapRes; Rec.Name) { ApplicationArea = All; Caption = 'Base caption 2'; }
            field(Dt; Rec.Dt) { ApplicationArea = All; }
            field(DtPlain; Rec.Dt) { ApplicationArea = All; }
            field(Hid; Rec.Name) { ApplicationArea = All; }
            field(Mask; Rec.Name) { ApplicationArea = All; }
            field(Qe; Rec.Name) { ApplicationArea = All; }
            field(Sc; Rec.Name) { ApplicationArea = All; Caption = 'Show caption'; }
            field(Mand; Rec.Name) { ApplicationArea = All; }
            field(Sty1; Rec.Name) { ApplicationArea = All; }
            field(Wid; Rec.Name) { ApplicationArea = All; }
            field(Edm; Rec.Name) { ApplicationArea = All; }
            field(Opt; Rec.Opt) { ApplicationArea = All; }
            field(OptPlain; Rec.Opt) { ApplicationArea = All; }
        }
    }
}

page 76301 "LT Z Lookup Target"
{
    PageType = List;
    SourceTable = "LT Z Row";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }
}

pageextension 76330 "LT Z Mod Ext" extends "LT Z Mod Base"
{
    layout
    {
        modify(Name)
        {
            AssistEdit = true;

            trigger OnAssistEdit()
            var
                Log: Codeunit "LT Z Mod Log";
            begin
                Log.Add('assist');
            end;
        }
        modify(Zero) { BlankZero = true; }
        modify(ZeroOff) { BlankZero = false; }
        modify(Cap) { CaptionClass = '3,Class caption'; }
        modify(CapRes) { CaptionClass = 'LTZ,resolve me'; }
        modify(Dt) { ClosingDates = true; }
        modify(Hid) { HideValue = HideNow; }
        modify(Qe) { QuickEntry = false; }
        modify(Edm) { ODataEDMType = 'LTZ.TYPE'; }
        modify(Sc) { ShowCaption = false; }
        modify(Mand) { ShowMandatory = true; }
        modify(Sty1) { Style = Attention; StyleExpr = true; }
        modify(Wid) { Width = 10; }
        modify(Opt) { OptionCaptionML = ENU = 'One,Two,Three', DEU = 'Eins,Zwei,Drei'; }
    }

    var
        HideNow: Boolean;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT Z Mod Log";
    begin
        HideNow := Log.GetHide();
    end;
}

// Writer BP (corpus issue 664, microsoft/AL issue 5261): CaptionClass set in modify() to the result of a procedure call of the page
// extension, once with area 3 (plain text) and once with the area LTZ that "LT Z Caption Resolver" resolves.
pageextension 82551 "LT BP Z Cap Ext" extends "LT Z Mod Base"
{
    layout
    {
        modify(Mask) { CaptionClass = BpCaptionClass(Rec.FieldNo(Name)); }
        modify(DtPlain) { CaptionClass = BpResolvedClass(); }
    }

    local procedure BpCaptionClass(FieldNumber: Integer): Text
    begin
        exit('3,From procedure ' + Format(FieldNumber));
    end;

    local procedure BpResolvedClass(): Text
    begin
        exit('LTZ,' + 'from procedure');
    end;
}
codeunit 76362 "LT Z Mod Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        HideNow: Boolean;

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

    procedure SetHide(NewValue: Boolean)
    begin
        HideNow := NewValue;
    end;

    procedure GetHide(): Boolean
    begin
        exit(HideNow);
    end;
}

codeunit 76361 "LT Z Caption Resolver"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Caption Class", 'OnResolveCaptionClass', '', true, true)]
    local procedure OnResolve(CaptionArea: Text; CaptionExpr: Text; Language: Integer; var Caption: Text; var Resolved: Boolean)
    begin
        if CaptionArea <> 'LTZ' then
            exit;
        Caption := 'resolved:' + CaptionExpr;
        Resolved := true;
    end;
}

page 76302 "LT Z Lk Base"
{
    PageType = Card;
    SourceTable = "LT Z Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(Plain; Rec.Name) { ApplicationArea = All; }
        }
    }
}

pageextension 76331 "LT Z Lk Ext" extends "LT Z Lk Base"
{
    layout
    {
        modify(Name) { LookupPageId = "LT Z Lookup Target"; }
    }
}

codeunit 76360 "LT Z Modify Controls Tests"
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
        R.Amount := 0;
        R.Opt := R.Opt::B;
        R.Insert();
    end;

    [Test]
    procedure ZCaptionClass_LiteralAndResolved()
    var
        P: TestPage "LT Z Mod Base";
    begin
        Seed();
        P.OpenEdit();
        Observer.Observe('literal', P.Cap.Caption());
        Observer.Observe('resolved', P.CapRes.Caption());
        Observer.Observe('plain caption', P.Plain.Caption());
        P.Close();
        Observer.Expect('literal', 'Class caption');
        Observer.Expect('resolved', 'resolved:resolve me');
        Observer.Expect('plain caption', 'Name');
        Observer.Verify();
    end;

    // Writer BP (corpus issue 664): CaptionClass in modify() whose value is a procedure call of the page extension.
    [Test]
    procedure ZBP_CaptionClass_ProcedureCallInModify()
    var
        P: TestPage "LT Z Mod Base";
    begin
        Seed();
        P.OpenEdit();
        Observer.Observe('area 3', P.Mask.Caption());
        Observer.Observe('resolved', P.DtPlain.Caption());
        P.Close();
        Observer.Expect('area 3', 'From procedure 2');
        Observer.Expect('resolved', 'resolved:from procedure');
        Observer.Verify();
    end;
}
