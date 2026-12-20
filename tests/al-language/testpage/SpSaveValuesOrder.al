// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-savevalues-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); LT RZ Line / LT RZ Log Mgt (RzFixtures.al, writer RZ)
// Probe: what a SaveValues list page keeps between the tests of one codeunit and between codeunits. Pages 64178 to 64182: two header fields,
//   SaveValues = true with no OnValidate (SV1), with CurrPage.SaveRecord (SV2), with CurrPage.Update(false) (SV3), with both (SV4); no SaveValues (SV0).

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

page 64179 "LT SP SV2"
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
                    trigger OnValidate()
                    begin
                        CurrPage.SaveRecord();
                    end;
                }
                field(FieldB; FieldB)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        CurrPage.SaveRecord();
                    end;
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

page 64180 "LT SP SV3"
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
                    trigger OnValidate()
                    begin
                        CurrPage.Update(false);
                    end;
                }
                field(FieldB; FieldB)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        CurrPage.Update(false);
                    end;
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

page 64181 "LT SP SV4"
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
                    trigger OnValidate()
                    begin
                        CurrPage.SaveRecord();
                        CurrPage.Update(false);
                    end;
                }
                field(FieldB; FieldB)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        CurrPage.SaveRecord();
                        CurrPage.Update(false);
                    end;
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

page 64182 "LT SP SV0"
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

codeunit 64183 "LT SP SaveValues Order 1"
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
        Log.SeedLines();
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
        Log.SeedLines();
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

    local procedure Read2(ViewMode: Boolean): Text
    var
        Lst: TestPage "LT SP SV2";
        Result: Text;
    begin
        Log.SeedLines();
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
        Result := Lst.FieldA.Value() + '/' + Lst.FieldB.Value();
        Lst.Close();
        exit(Result);
    end;

    local procedure Set2(ViewMode: Boolean; FieldNo: Integer; Value: Code[20])
    var
        Lst: TestPage "LT SP SV2";
    begin
        Log.SeedLines();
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

    local procedure Read3(ViewMode: Boolean): Text
    var
        Lst: TestPage "LT SP SV3";
        Result: Text;
    begin
        Log.SeedLines();
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
        Result := Lst.FieldA.Value() + '/' + Lst.FieldB.Value();
        Lst.Close();
        exit(Result);
    end;

    local procedure Set3(ViewMode: Boolean; FieldNo: Integer; Value: Code[20])
    var
        Lst: TestPage "LT SP SV3";
    begin
        Log.SeedLines();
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

    local procedure Read4(ViewMode: Boolean): Text
    var
        Lst: TestPage "LT SP SV4";
        Result: Text;
    begin
        Log.SeedLines();
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
        Result := Lst.FieldA.Value() + '/' + Lst.FieldB.Value();
        Lst.Close();
        exit(Result);
    end;

    local procedure Set4(ViewMode: Boolean; FieldNo: Integer; Value: Code[20])
    var
        Lst: TestPage "LT SP SV4";
    begin
        Log.SeedLines();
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

    local procedure Read0(ViewMode: Boolean): Text
    var
        Lst: TestPage "LT SP SV0";
        Result: Text;
    begin
        Log.SeedLines();
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
        Result := Lst.FieldA.Value() + '/' + Lst.FieldB.Value();
        Lst.Close();
        exit(Result);
    end;

    local procedure Set0(ViewMode: Boolean; FieldNo: Integer; Value: Code[20])
    var
        Lst: TestPage "LT SP SV0";
    begin
        Log.SeedLines();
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

    local procedure Cell(ViewMode: Boolean; FieldNo: Integer; Value: Code[20])
    begin
        Observer.Discard();
        Observer.Observe('open1', Read1(ViewMode));
        Observer.Observe('open2', Read2(ViewMode));
        Observer.Observe('open3', Read3(ViewMode));
        Observer.Observe('open4', Read4(ViewMode));
        Observer.Observe('open0', Read0(ViewMode));
        if FieldNo <> 0 then begin
            Set1(ViewMode, FieldNo, Value);
            Set2(ViewMode, FieldNo, Value);
            Set3(ViewMode, FieldNo, Value);
            Set4(ViewMode, FieldNo, Value);
            Set0(ViewMode, FieldNo, Value);
            Observer.Observe('after1', Read1(ViewMode));
            Observer.Observe('after2', Read2(ViewMode));
            Observer.Observe('after3', Read3(ViewMode));
            Observer.Observe('after4', Read4(ViewMode));
            Observer.Observe('after0', Read0(ViewMode));
        end;
        Observer.Finish();
    end;

    [Test]
    procedure SV_01_Edit_SetAT1A()
    begin
        Cell(false, 1, 'T1A');
    end;

    [Test]
    procedure SV_02_Edit_SetBT2B()
    begin
        Cell(false, 2, 'T2B');
    end;

    [Test]
    procedure SV_03_Edit_Read()
    begin
        Cell(false, 0, '');
    end;

    [Test]
    procedure SV_04_View_Read()
    begin
        Cell(true, 0, '');
    end;

    [Test]
    procedure SV_05_Edit_SetAT5A()
    begin
        Cell(false, 1, 'T5A');
    end;

    [Test]
    procedure SV_06_View_SetBT6B()
    begin
        Cell(true, 2, 'T6B');
    end;

    [Test]
    procedure SV_07_Edit_Read()
    begin
        Cell(false, 0, '');
    end;
}

codeunit 64184 "LT SP SaveValues Order 2"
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
        Log.SeedLines();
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
        Log.SeedLines();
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

    local procedure Read2(ViewMode: Boolean): Text
    var
        Lst: TestPage "LT SP SV2";
        Result: Text;
    begin
        Log.SeedLines();
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
        Result := Lst.FieldA.Value() + '/' + Lst.FieldB.Value();
        Lst.Close();
        exit(Result);
    end;

    local procedure Set2(ViewMode: Boolean; FieldNo: Integer; Value: Code[20])
    var
        Lst: TestPage "LT SP SV2";
    begin
        Log.SeedLines();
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

    local procedure Read3(ViewMode: Boolean): Text
    var
        Lst: TestPage "LT SP SV3";
        Result: Text;
    begin
        Log.SeedLines();
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
        Result := Lst.FieldA.Value() + '/' + Lst.FieldB.Value();
        Lst.Close();
        exit(Result);
    end;

    local procedure Set3(ViewMode: Boolean; FieldNo: Integer; Value: Code[20])
    var
        Lst: TestPage "LT SP SV3";
    begin
        Log.SeedLines();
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

    local procedure Read4(ViewMode: Boolean): Text
    var
        Lst: TestPage "LT SP SV4";
        Result: Text;
    begin
        Log.SeedLines();
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
        Result := Lst.FieldA.Value() + '/' + Lst.FieldB.Value();
        Lst.Close();
        exit(Result);
    end;

    local procedure Set4(ViewMode: Boolean; FieldNo: Integer; Value: Code[20])
    var
        Lst: TestPage "LT SP SV4";
    begin
        Log.SeedLines();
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

    local procedure Read0(ViewMode: Boolean): Text
    var
        Lst: TestPage "LT SP SV0";
        Result: Text;
    begin
        Log.SeedLines();
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
        Result := Lst.FieldA.Value() + '/' + Lst.FieldB.Value();
        Lst.Close();
        exit(Result);
    end;

    local procedure Set0(ViewMode: Boolean; FieldNo: Integer; Value: Code[20])
    var
        Lst: TestPage "LT SP SV0";
    begin
        Log.SeedLines();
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

    local procedure Cell(ViewMode: Boolean; FieldNo: Integer; Value: Code[20])
    begin
        Observer.Discard();
        Observer.Observe('open1', Read1(ViewMode));
        Observer.Observe('open2', Read2(ViewMode));
        Observer.Observe('open3', Read3(ViewMode));
        Observer.Observe('open4', Read4(ViewMode));
        Observer.Observe('open0', Read0(ViewMode));
        if FieldNo <> 0 then begin
            Set1(ViewMode, FieldNo, Value);
            Set2(ViewMode, FieldNo, Value);
            Set3(ViewMode, FieldNo, Value);
            Set4(ViewMode, FieldNo, Value);
            Set0(ViewMode, FieldNo, Value);
            Observer.Observe('after1', Read1(ViewMode));
            Observer.Observe('after2', Read2(ViewMode));
            Observer.Observe('after3', Read3(ViewMode));
            Observer.Observe('after4', Read4(ViewMode));
            Observer.Observe('after0', Read0(ViewMode));
        end;
        Observer.Finish();
    end;

    [Test]
    procedure SV_01_Edit_Read()
    begin
        Cell(false, 0, '');
    end;

    [Test]
    procedure SV_02_Edit_SetBU2B()
    begin
        Cell(false, 2, 'U2B');
    end;

    [Test]
    procedure SV_03_Edit_Read()
    begin
        Cell(false, 0, '');
    end;
}
