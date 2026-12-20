// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-savevalues-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); LT RZ Line / LT RZ Log Mgt (RzFixtures.al, writer RZ)
// Probe: what a SaveValues list page keeps between the tests of one codeunit and between codeunits. Pages 64178 (SaveValues = true) and 64179 (no SaveValues), two header fields.

page 64178 "LT SP SV1"
{
    PageType = List;
    SourceTable = "LT RZ Line";
    ApplicationArea = All;
    UsageCategory = None;
    SaveValues = true;

    layout
    {
        area(Content)
        {
            group(Filters)
            {
                field(FieldA; FieldA)
                {
                    ApplicationArea = All;
                }
                field(FieldB; FieldB)
                {
                    ApplicationArea = All;
                }
            }
            repeater(Lines)
            {
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    var
        FieldA: Code[20];
        FieldB: Code[20];
}

page 64179 "LT SP SV0"
{
    PageType = List;
    SourceTable = "LT RZ Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Filters)
            {
                field(FieldA; FieldA)
                {
                    ApplicationArea = All;
                }
                field(FieldB; FieldB)
                {
                    ApplicationArea = All;
                }
            }
            repeater(Lines)
            {
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    var
        FieldA: Code[20];
        FieldB: Code[20];
}

codeunit 64178 "LT SP SaveValues Order 1"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT RZ Log Mgt";

    local procedure Read1(ViewMode: Boolean): Text
    var
        Lst: TestPage "LT SP SV1";
        Result: Text;
    begin
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
        Result := Lst.FieldA.Value() + '/' + Lst.FieldB.Value();
        Lst.Close();
        exit(Result);
    end;

    local procedure Read0(ViewMode: Boolean): Text
    var
        Lst: TestPage "LT SP SV0";
        Result: Text;
    begin
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
        Result := Lst.FieldA.Value() + '/' + Lst.FieldB.Value();
        Lst.Close();
        exit(Result);
    end;

    local procedure Set1(ViewMode: Boolean; FieldNo: Integer; Value: Code[20])
    var
        Lst: TestPage "LT SP SV1";
    begin
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
        if FieldNo = 1 then
            Lst.FieldA.SetValue(Value)
        else
            Lst.FieldB.SetValue(Value);
        Lst.Close();
    end;

    local procedure Set0(ViewMode: Boolean; FieldNo: Integer; Value: Code[20])
    var
        Lst: TestPage "LT SP SV0";
    begin
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
        if FieldNo = 1 then
            Lst.FieldA.SetValue(Value)
        else
            Lst.FieldB.SetValue(Value);
        Lst.Close();
    end;

    local procedure Cell(Slot: Integer; ViewMode: Boolean; FieldNo: Integer; Value: Code[20])
    begin
        Observer.Discard();
        Observer.Observe('open1', Read1(ViewMode));
        Observer.Observe('open0', Read0(ViewMode));
        if FieldNo <> 0 then begin
            Set1(ViewMode, FieldNo, Value);
            Set0(ViewMode, FieldNo, Value);
            Observer.Observe('after1', Read1(ViewMode));
            Observer.Observe('after0', Read0(ViewMode));
        end;
        Observer.Finish();
    end;

    [Test]
    procedure SV_01_Edit_SetAT1A()
    begin
        Cell(1, false, 1, 'T1A');
    end;

    [Test]
    procedure SV_02_Edit_SetBT2B()
    begin
        Cell(2, false, 2, 'T2B');
    end;

    [Test]
    procedure SV_03_Edit_Read()
    begin
        Cell(3, false, 0, '');
    end;

    [Test]
    procedure SV_04_View_Read()
    begin
        Cell(4, true, 0, '');
    end;

    [Test]
    procedure SV_05_Edit_SetAT5A()
    begin
        Cell(5, false, 1, 'T5A');
    end;

    [Test]
    procedure SV_06_View_SetBT6B()
    begin
        Cell(6, true, 2, 'T6B');
    end;

    [Test]
    procedure SV_07_Edit_Read()
    begin
        Cell(7, false, 0, '');
    end;
}

codeunit 64179 "LT SP SaveValues Order 2"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT RZ Log Mgt";

    local procedure Read1(ViewMode: Boolean): Text
    var
        Lst: TestPage "LT SP SV1";
        Result: Text;
    begin
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
        Result := Lst.FieldA.Value() + '/' + Lst.FieldB.Value();
        Lst.Close();
        exit(Result);
    end;

    local procedure Read0(ViewMode: Boolean): Text
    var
        Lst: TestPage "LT SP SV0";
        Result: Text;
    begin
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
        Result := Lst.FieldA.Value() + '/' + Lst.FieldB.Value();
        Lst.Close();
        exit(Result);
    end;

    local procedure Set1(ViewMode: Boolean; FieldNo: Integer; Value: Code[20])
    var
        Lst: TestPage "LT SP SV1";
    begin
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
        if FieldNo = 1 then
            Lst.FieldA.SetValue(Value)
        else
            Lst.FieldB.SetValue(Value);
        Lst.Close();
    end;

    local procedure Set0(ViewMode: Boolean; FieldNo: Integer; Value: Code[20])
    var
        Lst: TestPage "LT SP SV0";
    begin
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
        if FieldNo = 1 then
            Lst.FieldA.SetValue(Value)
        else
            Lst.FieldB.SetValue(Value);
        Lst.Close();
    end;

    local procedure Cell(Slot: Integer; ViewMode: Boolean; FieldNo: Integer; Value: Code[20])
    begin
        Observer.Discard();
        Observer.Observe('open1', Read1(ViewMode));
        Observer.Observe('open0', Read0(ViewMode));
        if FieldNo <> 0 then begin
            Set1(ViewMode, FieldNo, Value);
            Set0(ViewMode, FieldNo, Value);
            Observer.Observe('after1', Read1(ViewMode));
            Observer.Observe('after0', Read0(ViewMode));
        end;
        Observer.Finish();
    end;

    [Test]
    procedure SV_01_Edit_Read()
    begin
        Cell(1, false, 0, '');
    end;

    [Test]
    procedure SV_02_Edit_SetBU2B()
    begin
        Cell(2, false, 2, 'U2B');
    end;

    [Test]
    procedure SV_03_Edit_Read()
    begin
        Cell(3, false, 0, '');
    end;
}
