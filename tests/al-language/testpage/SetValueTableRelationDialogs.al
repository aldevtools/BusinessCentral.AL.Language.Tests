// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-setvalue-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-tablerelation-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// local object: the control's TableRelation on a Text page variable of a dialog page is the property under test.
// Probe (al-runner issue 10445, follow-up of corpus pull requests 1646, 1665 and 1668): TestPage <control>.SetValue into a
//   Text[1024] page variable with a TableRelation, on a ConfirmationDialog, a StandardDialog, a NavigatePage and, for
//   comparison, a Card (Card_*), all without a source table, opened by RunModal with a handler that calls SetValue (Confirm_*,
//   Standard_*, Navigate_*, Card_*) and, per dialog type, with OpenEdit (Open*_Project). Per page type the cells are:
//   - Project: the relation to the table (an empty entry, the exact key, upper and lower case, a prefix of two keys and of
//     one, no row, a key that is digits only, and the entry of spaces only, padded entries and an entry longer than the key);
//   - KeyField: the relation to the key field by name; Filtered: one where(Field = const(x)) on a Boolean field, inside,
//     inside in lower case, a prefix inside, and an exact key outside the filter; NonKey: the relation to a field in no key;
//   - IntegerKey: a key with SQLDataType = Integer; CaptionML: a table with CaptionML = ENU.
//   Each cell records: set = "ok" or "E: <GetLastErrorText> | <GetLastErrorCode>"; value = the control's Value() afterwards;
//   validated = how often the control's OnValidate ran; readback = the page variable's value after the dialog.
//   Measured on a local BC 27.5, 28.5 and 29.0 (Linux, W1, en-US session) by the observation form of this file; the three
//   majors gave the same readings in every cell, so they hold on every version with no version guard.
// BC versions: 27, 28, 29 by CI
table 74370 "LT SVD Project"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; Name; Text[30]) { }
        field(3; Active; Boolean) { }
    }

    keys { key(PK; "Code") { Clustered = true; } }
}

table 74371 "LT SVD Num"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { SQLDataType = Integer; }
    }

    keys { key(PK; "Code") { Clustered = true; } }
}

table 74372 "LT SVD CapML"
{
    CaptionML = ENU = 'Book ML';
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
    }

    keys { key(PK; "Code") { Clustered = true; } }
}

page 74370 "LT SVD Confirm"
{
    PageType = ConfirmationDialog;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(ProjectCtl; ProjectFilter)
            {
                ApplicationArea = All;
                TableRelation = "LT SVD Project";
                trigger OnValidate()
                begin
                    Validated += 1;
                end;
            }
            field(KeyCtl; KeyText)
            {
                ApplicationArea = All;
                TableRelation = "LT SVD Project"."Code";
            }
            field(FiltCtl; FiltText)
            {
                ApplicationArea = All;
                TableRelation = "LT SVD Project" where(Active = const(true));
            }
            field(NameCtl; NameText)
            {
                ApplicationArea = All;
                TableRelation = "LT SVD Project".Name;
            }
            field(SqlCtl; SqlText)
            {
                ApplicationArea = All;
                TableRelation = "LT SVD Num";
            }
            field(CapCtl; CapText)
            {
                ApplicationArea = All;
                TableRelation = "LT SVD CapML";
            }
            field(ValidatedCtl; Validated) { ApplicationArea = All; Editable = false; }
        }
    }

    var
        ProjectFilter: Text[1024];
        KeyText: Text[1024];
        FiltText: Text[1024];
        NameText: Text[1024];
        SqlText: Text[1024];
        CapText: Text[1024];
        Validated: Integer;

    procedure ReadBack(): Text
    begin
        exit(ProjectFilter);
    end;
}

page 74371 "LT SVD Standard"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(ProjectCtl; ProjectFilter)
            {
                ApplicationArea = All;
                TableRelation = "LT SVD Project";
                trigger OnValidate()
                begin
                    Validated += 1;
                end;
            }
            field(KeyCtl; KeyText)
            {
                ApplicationArea = All;
                TableRelation = "LT SVD Project"."Code";
            }
            field(FiltCtl; FiltText)
            {
                ApplicationArea = All;
                TableRelation = "LT SVD Project" where(Active = const(true));
            }
            field(NameCtl; NameText)
            {
                ApplicationArea = All;
                TableRelation = "LT SVD Project".Name;
            }
            field(SqlCtl; SqlText)
            {
                ApplicationArea = All;
                TableRelation = "LT SVD Num";
            }
            field(CapCtl; CapText)
            {
                ApplicationArea = All;
                TableRelation = "LT SVD CapML";
            }
            field(ValidatedCtl; Validated) { ApplicationArea = All; Editable = false; }
        }
    }

    var
        ProjectFilter: Text[1024];
        KeyText: Text[1024];
        FiltText: Text[1024];
        NameText: Text[1024];
        SqlText: Text[1024];
        CapText: Text[1024];
        Validated: Integer;

    procedure ReadBack(): Text
    begin
        exit(ProjectFilter);
    end;
}

page 74372 "LT SVD Navigate"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(ProjectCtl; ProjectFilter)
            {
                ApplicationArea = All;
                TableRelation = "LT SVD Project";
                trigger OnValidate()
                begin
                    Validated += 1;
                end;
            }
            field(KeyCtl; KeyText)
            {
                ApplicationArea = All;
                TableRelation = "LT SVD Project"."Code";
            }
            field(FiltCtl; FiltText)
            {
                ApplicationArea = All;
                TableRelation = "LT SVD Project" where(Active = const(true));
            }
            field(NameCtl; NameText)
            {
                ApplicationArea = All;
                TableRelation = "LT SVD Project".Name;
            }
            field(SqlCtl; SqlText)
            {
                ApplicationArea = All;
                TableRelation = "LT SVD Num";
            }
            field(CapCtl; CapText)
            {
                ApplicationArea = All;
                TableRelation = "LT SVD CapML";
            }
            field(ValidatedCtl; Validated) { ApplicationArea = All; Editable = false; }
        }
    }

    var
        ProjectFilter: Text[1024];
        KeyText: Text[1024];
        FiltText: Text[1024];
        NameText: Text[1024];
        SqlText: Text[1024];
        CapText: Text[1024];
        Validated: Integer;

    procedure ReadBack(): Text
    begin
        exit(ProjectFilter);
    end;
}

page 74373 "LT SVD Card"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(ProjectCtl; ProjectFilter)
            {
                ApplicationArea = All;
                TableRelation = "LT SVD Project";
                trigger OnValidate()
                begin
                    Validated += 1;
                end;
            }
            field(KeyCtl; KeyText)
            {
                ApplicationArea = All;
                TableRelation = "LT SVD Project"."Code";
            }
            field(FiltCtl; FiltText)
            {
                ApplicationArea = All;
                TableRelation = "LT SVD Project" where(Active = const(true));
            }
            field(NameCtl; NameText)
            {
                ApplicationArea = All;
                TableRelation = "LT SVD Project".Name;
            }
            field(SqlCtl; SqlText)
            {
                ApplicationArea = All;
                TableRelation = "LT SVD Num";
            }
            field(CapCtl; CapText)
            {
                ApplicationArea = All;
                TableRelation = "LT SVD CapML";
            }
            field(ValidatedCtl; Validated) { ApplicationArea = All; Editable = false; }
        }
    }

    var
        ProjectFilter: Text[1024];
        KeyText: Text[1024];
        FiltText: Text[1024];
        NameText: Text[1024];
        SqlText: Text[1024];
        CapText: Text[1024];
        Validated: Integer;

    procedure ReadBack(): Text
    begin
        exit(ProjectFilter);
    end;
}

codeunit 74370 "LT SVD Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Typed: Text;
        Seen: Text;
        Ctl: Integer;

    local procedure Seed()
    var
        Project: Record "LT SVD Project";
        Num: Record "LT SVD Num";
        Cap: Record "LT SVD CapML";
    begin
        Project.DeleteAll();
        Num.DeleteAll();
        Cap.DeleteAll();
        AddProject('PRJ-001', 'Shared', true);
        AddProject('PRJ-002', 'Shared', true);
        AddProject('1234', 'Num', true);
        AddProject('ABC', 'Other', true);
        AddProject('XYA', 'Hidden', false);
        AddProject('XYZ', 'Hidden', false);
        Num."Code" := '5';
        Num.Insert();
        Num."Code" := '12';
        Num.Insert();
        Num."Code" := '123';
        Num.Insert();
        Cap."Code" := 'ML1';
        Cap.Insert();
    end;

    local procedure AddProject(C: Code[20]; N: Text[30]; A: Boolean)
    var
        Project: Record "LT SVD Project";
    begin
        Project."Code" := C;
        Project.Name := N;
        Project.Active := A;
        Project.Insert();
    end;

    local procedure Outcome(Ok: Boolean): Text
    begin
        if Ok then
            exit('ok');
        exit('E: ' + GetLastErrorText() + ' | ' + GetLastErrorCode());
    end;


    [TryFunction]
    local procedure TryConfirm(var TP: TestPage "LT SVD Confirm")
    begin
        case Ctl of
            0:
                TP.ProjectCtl.SetValue(Typed);
            1:
                TP.KeyCtl.SetValue(Typed);
            2:
                TP.FiltCtl.SetValue(Typed);
            3:
                TP.NameCtl.SetValue(Typed);
            4:
                TP.SqlCtl.SetValue(Typed);
            5:
                TP.CapCtl.SetValue(Typed);
        end;
    end;

    local procedure ReadConfirm(var TP: TestPage "LT SVD Confirm"): Text
    begin
        case Ctl of
            0:
                exit(TP.ProjectCtl.Value());
            1:
                exit(TP.KeyCtl.Value());
            2:
                exit(TP.FiltCtl.Value());
            3:
                exit(TP.NameCtl.Value());
            4:
                exit(TP.SqlCtl.Value());
            5:
                exit(TP.CapCtl.Value());
        end;
    end;

    [ModalPageHandler]
    procedure HConfirm(var TP: TestPage "LT SVD Confirm")
    begin
        ClearLastError();
        Seen := 'set=' + Outcome(TryConfirm(TP)) + ' value=[' + ReadConfirm(TP) + '] validated=' + TP.ValidatedCtl.Value();
        TP.Yes().Invoke();
    end;

    local procedure RunConfirm(Control: Integer; Entry: Text): Text
    var
        Dlg: Page "LT SVD Confirm";
    begin
        Seed();
        Ctl := Control;
        Typed := Entry;
        Seen := '';
        Dlg.RunModal();
        exit(Seen + ' readback=[' + Dlg.ReadBack() + ']');
    end;

    local procedure OpenConfirm(Entry: Text): Text
    var
        TP: TestPage "LT SVD Confirm";
    begin
        Seed();
        Ctl := 0;
        Typed := Entry;
        TP.OpenEdit();
        ClearLastError();
        Seen := 'set=' + Outcome(TryConfirm(TP)) + ' value=[' + ReadConfirm(TP) + '] validated=' + TP.ValidatedCtl.Value();
        TP.Close();
        exit(Seen);
    end;


    [Test]
    [HandlerFunctions('HConfirm')]
    procedure Confirm_Project()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('Empty', RunConfirm(0, ''));
        Observer.Observe('Exact', RunConfirm(0, 'PRJ-001'));
        Observer.Observe('OtherCase', RunConfirm(0, 'prj-001'));
        Observer.Observe('PrefixTwo', RunConfirm(0, 'PRJ'));
        Observer.Observe('PrefixOne', RunConfirm(0, 'PRJ-00'));
        Observer.Observe('NoRow', RunConfirm(0, 'ZZZ'));
        Observer.Observe('NumExact', RunConfirm(0, '1234'));
        Observer.Observe('NumPrefix', RunConfirm(0, '12'));
        Observer.Observe('NumNoRow', RunConfirm(0, '99'));
        Observer.Expect('Empty', 'set=ok value=[] validated=1 readback=[]');
        Observer.Expect('Exact', 'set=ok value=[PRJ-001] validated=1 readback=[PRJ-001]');
        Observer.Expect('OtherCase', 'set=ok value=[PRJ-001] validated=1 readback=[PRJ-001]');
        Observer.Expect('PrefixTwo', 'set=ok value=[PRJ-001] validated=1 readback=[PRJ-001]');
        Observer.Expect('PrefixOne', 'set=ok value=[PRJ-001] validated=1 readback=[PRJ-001]');
        Observer.Expect('NoRow', 'set=E: Validation error for Field: ProjectCtl,  Message = ''The LT SVD Project does not exist. Identification fields and values: Code=''ZZZ'''' | TestValidation value=[] validated=0 readback=[]');
        Observer.Expect('NumExact', 'set=ok value=[1234] validated=1 readback=[1234]');
        Observer.Expect('NumPrefix', 'set=ok value=[1234] validated=1 readback=[1234]');
        Observer.Expect('NumNoRow', 'set=E: Validation error for Field: ProjectCtl,  Message = ''The LT SVD Project does not exist. Identification fields and values: Code=''99'''' | TestValidation value=[] validated=0 readback=[]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HConfirm')]
    procedure Confirm_Project2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('Padded', RunConfirm(0, 'PRJ-001 '));
        Observer.Observe('TooLong', RunConfirm(0, 'PRJ-001XXXXXXXXXXXXXXXXXXXXX'));
        Observer.Observe('Blank', RunConfirm(0, '  '));
        Observer.Observe('SpaceOne', RunConfirm(0, ' '));
        Observer.Observe('PadLead', RunConfirm(0, ' PRJ-001'));
        Observer.Observe('PadTrail2', RunConfirm(0, 'PRJ-001  '));
        Observer.Observe('PadLeadPrefix', RunConfirm(0, ' PRJ'));
        Observer.Observe('PadTrailPrefix', RunConfirm(0, 'PRJ '));
        Observer.Observe('PadNoRow', RunConfirm(0, ' ZZZ'));
        Observer.Expect('Padded', 'set=ok value=[PRJ-001] validated=1 readback=[PRJ-001]');
        Observer.Expect('TooLong', 'set=E: Validation error for Field: ProjectCtl,  Message = ''The length of the string is 28, but it must be less than or equal to 20 characters. Value: PRJ-001XXXXXXXXXXXXXXXXXXXXX'' | TestValidation value=[] validated=0 readback=[]');
        Observer.Expect('Blank', 'set=E: Validation error for Field: ProjectCtl,  Message = ''The LT SVD Project does not exist. Identification fields and values: Code='''''' | TestValidation value=[] validated=0 readback=[]');
        Observer.Expect('SpaceOne', 'set=E: Validation error for Field: ProjectCtl,  Message = ''The LT SVD Project does not exist. Identification fields and values: Code='''''' | TestValidation value=[] validated=0 readback=[]');
        Observer.Expect('PadLead', 'set=ok value=[PRJ-001] validated=1 readback=[PRJ-001]');
        Observer.Expect('PadTrail2', 'set=ok value=[PRJ-001] validated=1 readback=[PRJ-001]');
        Observer.Expect('PadLeadPrefix', 'set=E: Validation error for Field: ProjectCtl,  Message = ''The LT SVD Project does not exist. Identification fields and values: Code=''PRJ'''' | TestValidation value=[] validated=0 readback=[]');
        Observer.Expect('PadTrailPrefix', 'set=E: Validation error for Field: ProjectCtl,  Message = ''The LT SVD Project does not exist. Identification fields and values: Code=''PRJ'''' | TestValidation value=[] validated=0 readback=[]');
        Observer.Expect('PadNoRow', 'set=E: Validation error for Field: ProjectCtl,  Message = ''The LT SVD Project does not exist. Identification fields and values: Code=''ZZZ'''' | TestValidation value=[] validated=0 readback=[]');
        Observer.Verify();
    end;


    [Test]
    [HandlerFunctions('HConfirm')]
    procedure Confirm_KeyField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('Empty', RunConfirm(1, ''));
        Observer.Observe('Exact', RunConfirm(1, 'PRJ-001'));
        Observer.Observe('Lower', RunConfirm(1, 'prj-002'));
        Observer.Observe('Prefix', RunConfirm(1, 'PRJ'));
        Observer.Observe('NoRow', RunConfirm(1, 'ZZZ'));
        Observer.Expect('Empty', 'set=ok value=[] validated=0 readback=[]');
        Observer.Expect('Exact', 'set=ok value=[PRJ-001] validated=0 readback=[]');
        Observer.Expect('Lower', 'set=ok value=[PRJ-002] validated=0 readback=[]');
        Observer.Expect('Prefix', 'set=ok value=[PRJ-001] validated=0 readback=[]');
        Observer.Expect('NoRow', 'set=E: Validation error for Field: KeyCtl,  Message = ''The LT SVD Project does not exist. Identification fields and values: Code=''ZZZ'''' | TestValidation value=[] validated=0 readback=[]');
        Observer.Verify();
    end;


    [Test]
    [HandlerFunctions('HConfirm')]
    procedure Confirm_Filtered()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('Inside', RunConfirm(2, 'PRJ-001'));
        Observer.Observe('InsideLower', RunConfirm(2, 'prj-001'));
        Observer.Observe('PrefixInside', RunConfirm(2, 'PRJ-00'));
        Observer.Observe('OutsideExact', RunConfirm(2, 'XYZ'));
        Observer.Observe('OutsideLower', RunConfirm(2, 'xyz'));
        Observer.Observe('OutsidePrefix', RunConfirm(2, 'XY'));
        Observer.Observe('NoRow', RunConfirm(2, 'ZZZ'));
        Observer.Observe('Empty', RunConfirm(2, ''));
        Observer.Expect('Inside', 'set=ok value=[PRJ-001] validated=0 readback=[]');
        Observer.Expect('InsideLower', 'set=ok value=[PRJ-001] validated=0 readback=[]');
        Observer.Expect('PrefixInside', 'set=ok value=[PRJ-001] validated=0 readback=[]');
        Observer.Expect('OutsideExact', 'set=ok value=[XYZ] validated=0 readback=[]');
        Observer.Expect('OutsideLower', 'set=ok value=[xyz] validated=0 readback=[]');
        Observer.Expect('OutsidePrefix', 'set=E: Validation error for Field: FiltCtl,  Message = ''The LT SVD Project does not exist. Identification fields and values: Code=''XY'''' | TestValidation value=[] validated=0 readback=[]');
        Observer.Expect('NoRow', 'set=E: Validation error for Field: FiltCtl,  Message = ''The LT SVD Project does not exist. Identification fields and values: Code=''ZZZ'''' | TestValidation value=[] validated=0 readback=[]');
        Observer.Expect('Empty', 'set=ok value=[] validated=0 readback=[]');
        Observer.Verify();
    end;


    [Test]
    [HandlerFunctions('HConfirm')]
    procedure Confirm_NonKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('Empty', RunConfirm(3, ''));
        Observer.Observe('Exact', RunConfirm(3, 'Shared'));
        Observer.Observe('NoRow', RunConfirm(3, 'ZZZ'));
        Observer.Expect('Empty', 'set=E: Validation error for Field: NameCtl,  Message = ''The following field must be included into the table''s primary key: Field: Name Table: LT SVD Project'' | TestValidation value=[] validated=0 readback=[]');
        Observer.Expect('Exact', 'set=E: Validation error for Field: NameCtl,  Message = ''The following field must be included into the table''s primary key: Field: Name Table: LT SVD Project'' | TestValidation value=[] validated=0 readback=[]');
        Observer.Expect('NoRow', 'set=E: Validation error for Field: NameCtl,  Message = ''The following field must be included into the table''s primary key: Field: Name Table: LT SVD Project'' | TestValidation value=[] validated=0 readback=[]');
        Observer.Verify();
    end;


    [Test]
    [HandlerFunctions('HConfirm')]
    procedure Confirm_IntegerKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('Empty', RunConfirm(4, ''));
        Observer.Observe('Exact', RunConfirm(4, '5'));
        Observer.Observe('Prefix', RunConfirm(4, '1'));
        Observer.Observe('NoRow', RunConfirm(4, '9'));
        Observer.Observe('LeadZero', RunConfirm(4, '05'));
        Observer.Observe('Letters', RunConfirm(4, 'a'));
        Observer.Expect('Empty', 'set=ok value=[] validated=0 readback=[]');
        Observer.Expect('Exact', 'set=ok value=[5] validated=0 readback=[]');
        Observer.Expect('Prefix', 'set=ok value=[12] validated=0 readback=[]');
        Observer.Expect('NoRow', 'set=E: Validation error for Field: SqlCtl,  Message = ''The LT SVD Num does not exist. Identification fields and values: Code=''9'''' | TestValidation value=[] validated=0 readback=[]');
        Observer.Expect('LeadZero', 'set=E: Validation error for Field: SqlCtl,  Message = ''The LT SVD Num does not exist. Identification fields and values: Code=''05'''' | TestValidation value=[] validated=0 readback=[]');
        Observer.Expect('Letters', 'set=E: Validation error for Field: SqlCtl,  Message = ''The LT SVD Num does not exist. Identification fields and values: Code=''A'''' | TestValidation value=[] validated=0 readback=[]');
        Observer.Verify();
    end;


    [Test]
    [HandlerFunctions('HConfirm')]
    procedure Confirm_CaptionML()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('Empty', RunConfirm(5, ''));
        Observer.Observe('Exact', RunConfirm(5, 'ML1'));
        Observer.Observe('Lower', RunConfirm(5, 'ml1'));
        Observer.Observe('Prefix', RunConfirm(5, 'ML'));
        Observer.Observe('NoRow', RunConfirm(5, 'ZZZ'));
        Observer.Expect('Empty', 'set=ok value=[] validated=0 readback=[]');
        Observer.Expect('Exact', 'set=ok value=[ML1] validated=0 readback=[]');
        Observer.Expect('Lower', 'set=ok value=[ML1] validated=0 readback=[]');
        Observer.Expect('Prefix', 'set=ok value=[ML1] validated=0 readback=[]');
        Observer.Expect('NoRow', 'set=E: Validation error for Field: CapCtl,  Message = ''The Book ML does not exist. Identification fields and values: Code=''ZZZ'''' | TestValidation value=[] validated=0 readback=[]');
        Observer.Verify();
    end;


    [Test]
    procedure OpenConfirm_Project()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('Empty', OpenConfirm(''));
        Observer.Observe('Exact', OpenConfirm('PRJ-001'));
        Observer.Observe('PrefixTwo', OpenConfirm('PRJ'));
        Observer.Observe('NoRow', OpenConfirm('ZZZ'));
        Observer.Observe('Blank', OpenConfirm('  '));
        Observer.Expect('Empty', 'set=ok value=[] validated=1');
        Observer.Expect('Exact', 'set=ok value=[PRJ-001] validated=1');
        Observer.Expect('PrefixTwo', 'set=ok value=[PRJ-001] validated=1');
        Observer.Expect('NoRow', 'set=E: Validation error for Field: ProjectCtl,  Message = ''The LT SVD Project does not exist. Identification fields and values: Code=''ZZZ'''' | TestValidation value=[] validated=0');
        Observer.Expect('Blank', 'set=E: Validation error for Field: ProjectCtl,  Message = ''The LT SVD Project does not exist. Identification fields and values: Code='''''' | TestValidation value=[] validated=0');
        Observer.Verify();
    end;


    [TryFunction]
    local procedure TryStandard(var TP: TestPage "LT SVD Standard")
    begin
        case Ctl of
            0:
                TP.ProjectCtl.SetValue(Typed);
            1:
                TP.KeyCtl.SetValue(Typed);
            2:
                TP.FiltCtl.SetValue(Typed);
            3:
                TP.NameCtl.SetValue(Typed);
            4:
                TP.SqlCtl.SetValue(Typed);
            5:
                TP.CapCtl.SetValue(Typed);
        end;
    end;

    local procedure ReadStandard(var TP: TestPage "LT SVD Standard"): Text
    begin
        case Ctl of
            0:
                exit(TP.ProjectCtl.Value());
            1:
                exit(TP.KeyCtl.Value());
            2:
                exit(TP.FiltCtl.Value());
            3:
                exit(TP.NameCtl.Value());
            4:
                exit(TP.SqlCtl.Value());
            5:
                exit(TP.CapCtl.Value());
        end;
    end;

    [ModalPageHandler]
    procedure HStandard(var TP: TestPage "LT SVD Standard")
    begin
        ClearLastError();
        Seen := 'set=' + Outcome(TryStandard(TP)) + ' value=[' + ReadStandard(TP) + '] validated=' + TP.ValidatedCtl.Value();
        TP.OK().Invoke();
    end;

    local procedure RunStandard(Control: Integer; Entry: Text): Text
    var
        Dlg: Page "LT SVD Standard";
    begin
        Seed();
        Ctl := Control;
        Typed := Entry;
        Seen := '';
        Dlg.RunModal();
        exit(Seen + ' readback=[' + Dlg.ReadBack() + ']');
    end;

    local procedure OpenStandard(Entry: Text): Text
    var
        TP: TestPage "LT SVD Standard";
    begin
        Seed();
        Ctl := 0;
        Typed := Entry;
        TP.OpenEdit();
        ClearLastError();
        Seen := 'set=' + Outcome(TryStandard(TP)) + ' value=[' + ReadStandard(TP) + '] validated=' + TP.ValidatedCtl.Value();
        TP.Close();
        exit(Seen);
    end;


    [Test]
    [HandlerFunctions('HStandard')]
    procedure Standard_Project()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('Empty', RunStandard(0, ''));
        Observer.Observe('Exact', RunStandard(0, 'PRJ-001'));
        Observer.Observe('OtherCase', RunStandard(0, 'prj-001'));
        Observer.Observe('PrefixTwo', RunStandard(0, 'PRJ'));
        Observer.Observe('PrefixOne', RunStandard(0, 'PRJ-00'));
        Observer.Observe('NoRow', RunStandard(0, 'ZZZ'));
        Observer.Observe('NumExact', RunStandard(0, '1234'));
        Observer.Observe('NumPrefix', RunStandard(0, '12'));
        Observer.Observe('NumNoRow', RunStandard(0, '99'));
        Observer.Expect('Empty', 'set=ok value=[] validated=1 readback=[]');
        Observer.Expect('Exact', 'set=ok value=[PRJ-001] validated=1 readback=[PRJ-001]');
        Observer.Expect('OtherCase', 'set=ok value=[PRJ-001] validated=1 readback=[PRJ-001]');
        Observer.Expect('PrefixTwo', 'set=ok value=[PRJ-001] validated=1 readback=[PRJ-001]');
        Observer.Expect('PrefixOne', 'set=ok value=[PRJ-001] validated=1 readback=[PRJ-001]');
        Observer.Expect('NoRow', 'set=E: Validation error for Field: ProjectCtl,  Message = ''The LT SVD Project does not exist. Identification fields and values: Code=''ZZZ'''' | TestValidation value=[] validated=0 readback=[]');
        Observer.Expect('NumExact', 'set=ok value=[1234] validated=1 readback=[1234]');
        Observer.Expect('NumPrefix', 'set=ok value=[1234] validated=1 readback=[1234]');
        Observer.Expect('NumNoRow', 'set=E: Validation error for Field: ProjectCtl,  Message = ''The LT SVD Project does not exist. Identification fields and values: Code=''99'''' | TestValidation value=[] validated=0 readback=[]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HStandard')]
    procedure Standard_Project2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('Padded', RunStandard(0, 'PRJ-001 '));
        Observer.Observe('TooLong', RunStandard(0, 'PRJ-001XXXXXXXXXXXXXXXXXXXXX'));
        Observer.Observe('Blank', RunStandard(0, '  '));
        Observer.Observe('SpaceOne', RunStandard(0, ' '));
        Observer.Observe('PadLead', RunStandard(0, ' PRJ-001'));
        Observer.Observe('PadTrail2', RunStandard(0, 'PRJ-001  '));
        Observer.Observe('PadLeadPrefix', RunStandard(0, ' PRJ'));
        Observer.Observe('PadTrailPrefix', RunStandard(0, 'PRJ '));
        Observer.Observe('PadNoRow', RunStandard(0, ' ZZZ'));
        Observer.Expect('Padded', 'set=ok value=[PRJ-001] validated=1 readback=[PRJ-001]');
        Observer.Expect('TooLong', 'set=E: Validation error for Field: ProjectCtl,  Message = ''The length of the string is 28, but it must be less than or equal to 20 characters. Value: PRJ-001XXXXXXXXXXXXXXXXXXXXX'' | TestValidation value=[] validated=0 readback=[]');
        Observer.Expect('Blank', 'set=E: Validation error for Field: ProjectCtl,  Message = ''The LT SVD Project does not exist. Identification fields and values: Code='''''' | TestValidation value=[] validated=0 readback=[]');
        Observer.Expect('SpaceOne', 'set=E: Validation error for Field: ProjectCtl,  Message = ''The LT SVD Project does not exist. Identification fields and values: Code='''''' | TestValidation value=[] validated=0 readback=[]');
        Observer.Expect('PadLead', 'set=ok value=[PRJ-001] validated=1 readback=[PRJ-001]');
        Observer.Expect('PadTrail2', 'set=ok value=[PRJ-001] validated=1 readback=[PRJ-001]');
        Observer.Expect('PadLeadPrefix', 'set=E: Validation error for Field: ProjectCtl,  Message = ''The LT SVD Project does not exist. Identification fields and values: Code=''PRJ'''' | TestValidation value=[] validated=0 readback=[]');
        Observer.Expect('PadTrailPrefix', 'set=E: Validation error for Field: ProjectCtl,  Message = ''The LT SVD Project does not exist. Identification fields and values: Code=''PRJ'''' | TestValidation value=[] validated=0 readback=[]');
        Observer.Expect('PadNoRow', 'set=E: Validation error for Field: ProjectCtl,  Message = ''The LT SVD Project does not exist. Identification fields and values: Code=''ZZZ'''' | TestValidation value=[] validated=0 readback=[]');
        Observer.Verify();
    end;


    [Test]
    [HandlerFunctions('HStandard')]
    procedure Standard_KeyField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('Empty', RunStandard(1, ''));
        Observer.Observe('Exact', RunStandard(1, 'PRJ-001'));
        Observer.Observe('Lower', RunStandard(1, 'prj-002'));
        Observer.Observe('Prefix', RunStandard(1, 'PRJ'));
        Observer.Observe('NoRow', RunStandard(1, 'ZZZ'));
        Observer.Expect('Empty', 'set=ok value=[] validated=0 readback=[]');
        Observer.Expect('Exact', 'set=ok value=[PRJ-001] validated=0 readback=[]');
        Observer.Expect('Lower', 'set=ok value=[PRJ-002] validated=0 readback=[]');
        Observer.Expect('Prefix', 'set=ok value=[PRJ-001] validated=0 readback=[]');
        Observer.Expect('NoRow', 'set=E: Validation error for Field: KeyCtl,  Message = ''The LT SVD Project does not exist. Identification fields and values: Code=''ZZZ'''' | TestValidation value=[] validated=0 readback=[]');
        Observer.Verify();
    end;


    [Test]
    [HandlerFunctions('HStandard')]
    procedure Standard_Filtered()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('Inside', RunStandard(2, 'PRJ-001'));
        Observer.Observe('InsideLower', RunStandard(2, 'prj-001'));
        Observer.Observe('PrefixInside', RunStandard(2, 'PRJ-00'));
        Observer.Observe('OutsideExact', RunStandard(2, 'XYZ'));
        Observer.Observe('OutsideLower', RunStandard(2, 'xyz'));
        Observer.Observe('OutsidePrefix', RunStandard(2, 'XY'));
        Observer.Observe('NoRow', RunStandard(2, 'ZZZ'));
        Observer.Observe('Empty', RunStandard(2, ''));
        Observer.Expect('Inside', 'set=ok value=[PRJ-001] validated=0 readback=[]');
        Observer.Expect('InsideLower', 'set=ok value=[PRJ-001] validated=0 readback=[]');
        Observer.Expect('PrefixInside', 'set=ok value=[PRJ-001] validated=0 readback=[]');
        Observer.Expect('OutsideExact', 'set=ok value=[XYZ] validated=0 readback=[]');
        Observer.Expect('OutsideLower', 'set=ok value=[xyz] validated=0 readback=[]');
        Observer.Expect('OutsidePrefix', 'set=E: Validation error for Field: FiltCtl,  Message = ''The LT SVD Project does not exist. Identification fields and values: Code=''XY'''' | TestValidation value=[] validated=0 readback=[]');
        Observer.Expect('NoRow', 'set=E: Validation error for Field: FiltCtl,  Message = ''The LT SVD Project does not exist. Identification fields and values: Code=''ZZZ'''' | TestValidation value=[] validated=0 readback=[]');
        Observer.Expect('Empty', 'set=ok value=[] validated=0 readback=[]');
        Observer.Verify();
    end;


    [Test]
    [HandlerFunctions('HStandard')]
    procedure Standard_NonKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('Empty', RunStandard(3, ''));
        Observer.Observe('Exact', RunStandard(3, 'Shared'));
        Observer.Observe('NoRow', RunStandard(3, 'ZZZ'));
        Observer.Expect('Empty', 'set=E: Validation error for Field: NameCtl,  Message = ''The following field must be included into the table''s primary key: Field: Name Table: LT SVD Project'' | TestValidation value=[] validated=0 readback=[]');
        Observer.Expect('Exact', 'set=E: Validation error for Field: NameCtl,  Message = ''The following field must be included into the table''s primary key: Field: Name Table: LT SVD Project'' | TestValidation value=[] validated=0 readback=[]');
        Observer.Expect('NoRow', 'set=E: Validation error for Field: NameCtl,  Message = ''The following field must be included into the table''s primary key: Field: Name Table: LT SVD Project'' | TestValidation value=[] validated=0 readback=[]');
        Observer.Verify();
    end;


    [Test]
    [HandlerFunctions('HStandard')]
    procedure Standard_IntegerKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('Empty', RunStandard(4, ''));
        Observer.Observe('Exact', RunStandard(4, '5'));
        Observer.Observe('Prefix', RunStandard(4, '1'));
        Observer.Observe('NoRow', RunStandard(4, '9'));
        Observer.Observe('LeadZero', RunStandard(4, '05'));
        Observer.Observe('Letters', RunStandard(4, 'a'));
        Observer.Expect('Empty', 'set=ok value=[] validated=0 readback=[]');
        Observer.Expect('Exact', 'set=ok value=[5] validated=0 readback=[]');
        Observer.Expect('Prefix', 'set=ok value=[12] validated=0 readback=[]');
        Observer.Expect('NoRow', 'set=E: Validation error for Field: SqlCtl,  Message = ''The LT SVD Num does not exist. Identification fields and values: Code=''9'''' | TestValidation value=[] validated=0 readback=[]');
        Observer.Expect('LeadZero', 'set=E: Validation error for Field: SqlCtl,  Message = ''The LT SVD Num does not exist. Identification fields and values: Code=''05'''' | TestValidation value=[] validated=0 readback=[]');
        Observer.Expect('Letters', 'set=E: Validation error for Field: SqlCtl,  Message = ''The LT SVD Num does not exist. Identification fields and values: Code=''A'''' | TestValidation value=[] validated=0 readback=[]');
        Observer.Verify();
    end;


    [Test]
    [HandlerFunctions('HStandard')]
    procedure Standard_CaptionML()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('Empty', RunStandard(5, ''));
        Observer.Observe('Exact', RunStandard(5, 'ML1'));
        Observer.Observe('Lower', RunStandard(5, 'ml1'));
        Observer.Observe('Prefix', RunStandard(5, 'ML'));
        Observer.Observe('NoRow', RunStandard(5, 'ZZZ'));
        Observer.Expect('Empty', 'set=ok value=[] validated=0 readback=[]');
        Observer.Expect('Exact', 'set=ok value=[ML1] validated=0 readback=[]');
        Observer.Expect('Lower', 'set=ok value=[ML1] validated=0 readback=[]');
        Observer.Expect('Prefix', 'set=ok value=[ML1] validated=0 readback=[]');
        Observer.Expect('NoRow', 'set=E: Validation error for Field: CapCtl,  Message = ''The Book ML does not exist. Identification fields and values: Code=''ZZZ'''' | TestValidation value=[] validated=0 readback=[]');
        Observer.Verify();
    end;


    [Test]
    procedure OpenStandard_Project()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('Empty', OpenStandard(''));
        Observer.Observe('Exact', OpenStandard('PRJ-001'));
        Observer.Observe('PrefixTwo', OpenStandard('PRJ'));
        Observer.Observe('NoRow', OpenStandard('ZZZ'));
        Observer.Observe('Blank', OpenStandard('  '));
        Observer.Expect('Empty', 'set=ok value=[] validated=1');
        Observer.Expect('Exact', 'set=ok value=[PRJ-001] validated=1');
        Observer.Expect('PrefixTwo', 'set=ok value=[PRJ-001] validated=1');
        Observer.Expect('NoRow', 'set=E: Validation error for Field: ProjectCtl,  Message = ''The LT SVD Project does not exist. Identification fields and values: Code=''ZZZ'''' | TestValidation value=[] validated=0');
        Observer.Expect('Blank', 'set=E: Validation error for Field: ProjectCtl,  Message = ''The LT SVD Project does not exist. Identification fields and values: Code='''''' | TestValidation value=[] validated=0');
        Observer.Verify();
    end;


    [TryFunction]
    local procedure TryNavigate(var TP: TestPage "LT SVD Navigate")
    begin
        case Ctl of
            0:
                TP.ProjectCtl.SetValue(Typed);
            1:
                TP.KeyCtl.SetValue(Typed);
            2:
                TP.FiltCtl.SetValue(Typed);
            3:
                TP.NameCtl.SetValue(Typed);
            4:
                TP.SqlCtl.SetValue(Typed);
            5:
                TP.CapCtl.SetValue(Typed);
        end;
    end;

    local procedure ReadNavigate(var TP: TestPage "LT SVD Navigate"): Text
    begin
        case Ctl of
            0:
                exit(TP.ProjectCtl.Value());
            1:
                exit(TP.KeyCtl.Value());
            2:
                exit(TP.FiltCtl.Value());
            3:
                exit(TP.NameCtl.Value());
            4:
                exit(TP.SqlCtl.Value());
            5:
                exit(TP.CapCtl.Value());
        end;
    end;

    [ModalPageHandler]
    procedure HNavigate(var TP: TestPage "LT SVD Navigate")
    begin
        ClearLastError();
        Seen := 'set=' + Outcome(TryNavigate(TP)) + ' value=[' + ReadNavigate(TP) + '] validated=' + TP.ValidatedCtl.Value();
        
    end;

    local procedure RunNavigate(Control: Integer; Entry: Text): Text
    var
        Dlg: Page "LT SVD Navigate";
    begin
        Seed();
        Ctl := Control;
        Typed := Entry;
        Seen := '';
        Dlg.RunModal();
        exit(Seen + ' readback=[' + Dlg.ReadBack() + ']');
    end;

    local procedure OpenNavigate(Entry: Text): Text
    var
        TP: TestPage "LT SVD Navigate";
    begin
        Seed();
        Ctl := 0;
        Typed := Entry;
        TP.OpenEdit();
        ClearLastError();
        Seen := 'set=' + Outcome(TryNavigate(TP)) + ' value=[' + ReadNavigate(TP) + '] validated=' + TP.ValidatedCtl.Value();
        TP.Close();
        exit(Seen);
    end;


    [Test]
    [HandlerFunctions('HNavigate')]
    procedure Navigate_Project()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('Empty', RunNavigate(0, ''));
        Observer.Observe('Exact', RunNavigate(0, 'PRJ-001'));
        Observer.Observe('OtherCase', RunNavigate(0, 'prj-001'));
        Observer.Observe('PrefixTwo', RunNavigate(0, 'PRJ'));
        Observer.Observe('PrefixOne', RunNavigate(0, 'PRJ-00'));
        Observer.Observe('NoRow', RunNavigate(0, 'ZZZ'));
        Observer.Observe('NumExact', RunNavigate(0, '1234'));
        Observer.Observe('NumPrefix', RunNavigate(0, '12'));
        Observer.Observe('NumNoRow', RunNavigate(0, '99'));
        Observer.Expect('Empty', 'set=ok value=[] validated=1 readback=[]');
        Observer.Expect('Exact', 'set=ok value=[PRJ-001] validated=1 readback=[PRJ-001]');
        Observer.Expect('OtherCase', 'set=ok value=[PRJ-001] validated=1 readback=[PRJ-001]');
        Observer.Expect('PrefixTwo', 'set=ok value=[PRJ-001] validated=1 readback=[PRJ-001]');
        Observer.Expect('PrefixOne', 'set=ok value=[PRJ-001] validated=1 readback=[PRJ-001]');
        Observer.Expect('NoRow', 'set=E: Validation error for Field: ProjectCtl,  Message = ''The LT SVD Project does not exist. Identification fields and values: Code=''ZZZ'''' | TestValidation value=[] validated=0 readback=[]');
        Observer.Expect('NumExact', 'set=ok value=[1234] validated=1 readback=[1234]');
        Observer.Expect('NumPrefix', 'set=ok value=[1234] validated=1 readback=[1234]');
        Observer.Expect('NumNoRow', 'set=E: Validation error for Field: ProjectCtl,  Message = ''The LT SVD Project does not exist. Identification fields and values: Code=''99'''' | TestValidation value=[] validated=0 readback=[]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HNavigate')]
    procedure Navigate_Project2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('Padded', RunNavigate(0, 'PRJ-001 '));
        Observer.Observe('TooLong', RunNavigate(0, 'PRJ-001XXXXXXXXXXXXXXXXXXXXX'));
        Observer.Observe('Blank', RunNavigate(0, '  '));
        Observer.Observe('SpaceOne', RunNavigate(0, ' '));
        Observer.Observe('PadLead', RunNavigate(0, ' PRJ-001'));
        Observer.Observe('PadTrail2', RunNavigate(0, 'PRJ-001  '));
        Observer.Observe('PadLeadPrefix', RunNavigate(0, ' PRJ'));
        Observer.Observe('PadTrailPrefix', RunNavigate(0, 'PRJ '));
        Observer.Observe('PadNoRow', RunNavigate(0, ' ZZZ'));
        Observer.Expect('Padded', 'set=ok value=[PRJ-001] validated=1 readback=[PRJ-001]');
        Observer.Expect('TooLong', 'set=E: Validation error for Field: ProjectCtl,  Message = ''The length of the string is 28, but it must be less than or equal to 20 characters. Value: PRJ-001XXXXXXXXXXXXXXXXXXXXX'' | TestValidation value=[] validated=0 readback=[]');
        Observer.Expect('Blank', 'set=E: Validation error for Field: ProjectCtl,  Message = ''The LT SVD Project does not exist. Identification fields and values: Code='''''' | TestValidation value=[] validated=0 readback=[]');
        Observer.Expect('SpaceOne', 'set=E: Validation error for Field: ProjectCtl,  Message = ''The LT SVD Project does not exist. Identification fields and values: Code='''''' | TestValidation value=[] validated=0 readback=[]');
        Observer.Expect('PadLead', 'set=ok value=[PRJ-001] validated=1 readback=[PRJ-001]');
        Observer.Expect('PadTrail2', 'set=ok value=[PRJ-001] validated=1 readback=[PRJ-001]');
        Observer.Expect('PadLeadPrefix', 'set=E: Validation error for Field: ProjectCtl,  Message = ''The LT SVD Project does not exist. Identification fields and values: Code=''PRJ'''' | TestValidation value=[] validated=0 readback=[]');
        Observer.Expect('PadTrailPrefix', 'set=E: Validation error for Field: ProjectCtl,  Message = ''The LT SVD Project does not exist. Identification fields and values: Code=''PRJ'''' | TestValidation value=[] validated=0 readback=[]');
        Observer.Expect('PadNoRow', 'set=E: Validation error for Field: ProjectCtl,  Message = ''The LT SVD Project does not exist. Identification fields and values: Code=''ZZZ'''' | TestValidation value=[] validated=0 readback=[]');
        Observer.Verify();
    end;


    [Test]
    [HandlerFunctions('HNavigate')]
    procedure Navigate_KeyField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('Empty', RunNavigate(1, ''));
        Observer.Observe('Exact', RunNavigate(1, 'PRJ-001'));
        Observer.Observe('Lower', RunNavigate(1, 'prj-002'));
        Observer.Observe('Prefix', RunNavigate(1, 'PRJ'));
        Observer.Observe('NoRow', RunNavigate(1, 'ZZZ'));
        Observer.Expect('Empty', 'set=ok value=[] validated=0 readback=[]');
        Observer.Expect('Exact', 'set=ok value=[PRJ-001] validated=0 readback=[]');
        Observer.Expect('Lower', 'set=ok value=[PRJ-002] validated=0 readback=[]');
        Observer.Expect('Prefix', 'set=ok value=[PRJ-001] validated=0 readback=[]');
        Observer.Expect('NoRow', 'set=E: Validation error for Field: KeyCtl,  Message = ''The LT SVD Project does not exist. Identification fields and values: Code=''ZZZ'''' | TestValidation value=[] validated=0 readback=[]');
        Observer.Verify();
    end;


    [Test]
    [HandlerFunctions('HNavigate')]
    procedure Navigate_Filtered()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('Inside', RunNavigate(2, 'PRJ-001'));
        Observer.Observe('InsideLower', RunNavigate(2, 'prj-001'));
        Observer.Observe('PrefixInside', RunNavigate(2, 'PRJ-00'));
        Observer.Observe('OutsideExact', RunNavigate(2, 'XYZ'));
        Observer.Observe('OutsideLower', RunNavigate(2, 'xyz'));
        Observer.Observe('OutsidePrefix', RunNavigate(2, 'XY'));
        Observer.Observe('NoRow', RunNavigate(2, 'ZZZ'));
        Observer.Observe('Empty', RunNavigate(2, ''));
        Observer.Expect('Inside', 'set=ok value=[PRJ-001] validated=0 readback=[]');
        Observer.Expect('InsideLower', 'set=ok value=[PRJ-001] validated=0 readback=[]');
        Observer.Expect('PrefixInside', 'set=ok value=[PRJ-001] validated=0 readback=[]');
        Observer.Expect('OutsideExact', 'set=ok value=[XYZ] validated=0 readback=[]');
        Observer.Expect('OutsideLower', 'set=ok value=[xyz] validated=0 readback=[]');
        Observer.Expect('OutsidePrefix', 'set=E: Validation error for Field: FiltCtl,  Message = ''The LT SVD Project does not exist. Identification fields and values: Code=''XY'''' | TestValidation value=[] validated=0 readback=[]');
        Observer.Expect('NoRow', 'set=E: Validation error for Field: FiltCtl,  Message = ''The LT SVD Project does not exist. Identification fields and values: Code=''ZZZ'''' | TestValidation value=[] validated=0 readback=[]');
        Observer.Expect('Empty', 'set=ok value=[] validated=0 readback=[]');
        Observer.Verify();
    end;


    [Test]
    [HandlerFunctions('HNavigate')]
    procedure Navigate_NonKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('Empty', RunNavigate(3, ''));
        Observer.Observe('Exact', RunNavigate(3, 'Shared'));
        Observer.Observe('NoRow', RunNavigate(3, 'ZZZ'));
        Observer.Expect('Empty', 'set=E: Validation error for Field: NameCtl,  Message = ''The following field must be included into the table''s primary key: Field: Name Table: LT SVD Project'' | TestValidation value=[] validated=0 readback=[]');
        Observer.Expect('Exact', 'set=E: Validation error for Field: NameCtl,  Message = ''The following field must be included into the table''s primary key: Field: Name Table: LT SVD Project'' | TestValidation value=[] validated=0 readback=[]');
        Observer.Expect('NoRow', 'set=E: Validation error for Field: NameCtl,  Message = ''The following field must be included into the table''s primary key: Field: Name Table: LT SVD Project'' | TestValidation value=[] validated=0 readback=[]');
        Observer.Verify();
    end;


    [Test]
    [HandlerFunctions('HNavigate')]
    procedure Navigate_IntegerKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('Empty', RunNavigate(4, ''));
        Observer.Observe('Exact', RunNavigate(4, '5'));
        Observer.Observe('Prefix', RunNavigate(4, '1'));
        Observer.Observe('NoRow', RunNavigate(4, '9'));
        Observer.Observe('LeadZero', RunNavigate(4, '05'));
        Observer.Observe('Letters', RunNavigate(4, 'a'));
        Observer.Expect('Empty', 'set=ok value=[] validated=0 readback=[]');
        Observer.Expect('Exact', 'set=ok value=[5] validated=0 readback=[]');
        Observer.Expect('Prefix', 'set=ok value=[12] validated=0 readback=[]');
        Observer.Expect('NoRow', 'set=E: Validation error for Field: SqlCtl,  Message = ''The LT SVD Num does not exist. Identification fields and values: Code=''9'''' | TestValidation value=[] validated=0 readback=[]');
        Observer.Expect('LeadZero', 'set=E: Validation error for Field: SqlCtl,  Message = ''The LT SVD Num does not exist. Identification fields and values: Code=''05'''' | TestValidation value=[] validated=0 readback=[]');
        Observer.Expect('Letters', 'set=E: Validation error for Field: SqlCtl,  Message = ''The LT SVD Num does not exist. Identification fields and values: Code=''A'''' | TestValidation value=[] validated=0 readback=[]');
        Observer.Verify();
    end;


    [Test]
    [HandlerFunctions('HNavigate')]
    procedure Navigate_CaptionML()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('Empty', RunNavigate(5, ''));
        Observer.Observe('Exact', RunNavigate(5, 'ML1'));
        Observer.Observe('Lower', RunNavigate(5, 'ml1'));
        Observer.Observe('Prefix', RunNavigate(5, 'ML'));
        Observer.Observe('NoRow', RunNavigate(5, 'ZZZ'));
        Observer.Expect('Empty', 'set=ok value=[] validated=0 readback=[]');
        Observer.Expect('Exact', 'set=ok value=[ML1] validated=0 readback=[]');
        Observer.Expect('Lower', 'set=ok value=[ML1] validated=0 readback=[]');
        Observer.Expect('Prefix', 'set=ok value=[ML1] validated=0 readback=[]');
        Observer.Expect('NoRow', 'set=E: Validation error for Field: CapCtl,  Message = ''The Book ML does not exist. Identification fields and values: Code=''ZZZ'''' | TestValidation value=[] validated=0 readback=[]');
        Observer.Verify();
    end;


    [Test]
    procedure OpenNavigate_Project()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('Empty', OpenNavigate(''));
        Observer.Observe('Exact', OpenNavigate('PRJ-001'));
        Observer.Observe('PrefixTwo', OpenNavigate('PRJ'));
        Observer.Observe('NoRow', OpenNavigate('ZZZ'));
        Observer.Observe('Blank', OpenNavigate('  '));
        Observer.Expect('Empty', 'set=ok value=[] validated=1');
        Observer.Expect('Exact', 'set=ok value=[PRJ-001] validated=1');
        Observer.Expect('PrefixTwo', 'set=ok value=[PRJ-001] validated=1');
        Observer.Expect('NoRow', 'set=E: Validation error for Field: ProjectCtl,  Message = ''The LT SVD Project does not exist. Identification fields and values: Code=''ZZZ'''' | TestValidation value=[] validated=0');
        Observer.Expect('Blank', 'set=E: Validation error for Field: ProjectCtl,  Message = ''The LT SVD Project does not exist. Identification fields and values: Code='''''' | TestValidation value=[] validated=0');
        Observer.Verify();
    end;


    [TryFunction]
    local procedure TryCard(var TP: TestPage "LT SVD Card")
    begin
        case Ctl of
            0:
                TP.ProjectCtl.SetValue(Typed);
            1:
                TP.KeyCtl.SetValue(Typed);
            2:
                TP.FiltCtl.SetValue(Typed);
            3:
                TP.NameCtl.SetValue(Typed);
            4:
                TP.SqlCtl.SetValue(Typed);
            5:
                TP.CapCtl.SetValue(Typed);
        end;
    end;

    local procedure ReadCard(var TP: TestPage "LT SVD Card"): Text
    begin
        case Ctl of
            0:
                exit(TP.ProjectCtl.Value());
            1:
                exit(TP.KeyCtl.Value());
            2:
                exit(TP.FiltCtl.Value());
            3:
                exit(TP.NameCtl.Value());
            4:
                exit(TP.SqlCtl.Value());
            5:
                exit(TP.CapCtl.Value());
        end;
    end;

    [ModalPageHandler]
    procedure HCard(var TP: TestPage "LT SVD Card")
    begin
        ClearLastError();
        Seen := 'set=' + Outcome(TryCard(TP)) + ' value=[' + ReadCard(TP) + '] validated=' + TP.ValidatedCtl.Value();
        TP.OK().Invoke();
    end;

    local procedure RunCard(Control: Integer; Entry: Text): Text
    var
        Dlg: Page "LT SVD Card";
    begin
        Seed();
        Ctl := Control;
        Typed := Entry;
        Seen := '';
        Dlg.RunModal();
        exit(Seen + ' readback=[' + Dlg.ReadBack() + ']');
    end;

    local procedure OpenCard(Entry: Text): Text
    var
        TP: TestPage "LT SVD Card";
    begin
        Seed();
        Ctl := 0;
        Typed := Entry;
        TP.OpenEdit();
        ClearLastError();
        Seen := 'set=' + Outcome(TryCard(TP)) + ' value=[' + ReadCard(TP) + '] validated=' + TP.ValidatedCtl.Value();
        TP.Close();
        exit(Seen);
    end;


    [Test]
    [HandlerFunctions('HCard')]
    procedure Card_Project()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('Empty', RunCard(0, ''));
        Observer.Observe('Exact', RunCard(0, 'PRJ-001'));
        Observer.Observe('OtherCase', RunCard(0, 'prj-001'));
        Observer.Observe('PrefixTwo', RunCard(0, 'PRJ'));
        Observer.Observe('PrefixOne', RunCard(0, 'PRJ-00'));
        Observer.Observe('NoRow', RunCard(0, 'ZZZ'));
        Observer.Observe('NumExact', RunCard(0, '1234'));
        Observer.Observe('NumPrefix', RunCard(0, '12'));
        Observer.Observe('NumNoRow', RunCard(0, '99'));
        Observer.Expect('Empty', 'set=ok value=[] validated=1 readback=[]');
        Observer.Expect('Exact', 'set=ok value=[PRJ-001] validated=1 readback=[PRJ-001]');
        Observer.Expect('OtherCase', 'set=ok value=[PRJ-001] validated=1 readback=[PRJ-001]');
        Observer.Expect('PrefixTwo', 'set=ok value=[PRJ-001] validated=1 readback=[PRJ-001]');
        Observer.Expect('PrefixOne', 'set=ok value=[PRJ-001] validated=1 readback=[PRJ-001]');
        Observer.Expect('NoRow', 'set=E: Validation error for Field: ProjectCtl,  Message = ''The LT SVD Project does not exist. Identification fields and values: Code=''ZZZ'''' | TestValidation value=[] validated=0 readback=[]');
        Observer.Expect('NumExact', 'set=ok value=[1234] validated=1 readback=[1234]');
        Observer.Expect('NumPrefix', 'set=ok value=[1234] validated=1 readback=[1234]');
        Observer.Expect('NumNoRow', 'set=E: Validation error for Field: ProjectCtl,  Message = ''The LT SVD Project does not exist. Identification fields and values: Code=''99'''' | TestValidation value=[] validated=0 readback=[]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCard')]
    procedure Card_Project2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('Padded', RunCard(0, 'PRJ-001 '));
        Observer.Observe('TooLong', RunCard(0, 'PRJ-001XXXXXXXXXXXXXXXXXXXXX'));
        Observer.Observe('Blank', RunCard(0, '  '));
        Observer.Observe('SpaceOne', RunCard(0, ' '));
        Observer.Observe('PadLead', RunCard(0, ' PRJ-001'));
        Observer.Observe('PadTrail2', RunCard(0, 'PRJ-001  '));
        Observer.Observe('PadLeadPrefix', RunCard(0, ' PRJ'));
        Observer.Observe('PadTrailPrefix', RunCard(0, 'PRJ '));
        Observer.Observe('PadNoRow', RunCard(0, ' ZZZ'));
        Observer.Expect('Padded', 'set=ok value=[PRJ-001] validated=1 readback=[PRJ-001]');
        Observer.Expect('TooLong', 'set=E: Validation error for Field: ProjectCtl,  Message = ''The length of the string is 28, but it must be less than or equal to 20 characters. Value: PRJ-001XXXXXXXXXXXXXXXXXXXXX'' | TestValidation value=[] validated=0 readback=[]');
        Observer.Expect('Blank', 'set=E: Validation error for Field: ProjectCtl,  Message = ''The LT SVD Project does not exist. Identification fields and values: Code='''''' | TestValidation value=[] validated=0 readback=[]');
        Observer.Expect('SpaceOne', 'set=E: Validation error for Field: ProjectCtl,  Message = ''The LT SVD Project does not exist. Identification fields and values: Code='''''' | TestValidation value=[] validated=0 readback=[]');
        Observer.Expect('PadLead', 'set=ok value=[PRJ-001] validated=1 readback=[PRJ-001]');
        Observer.Expect('PadTrail2', 'set=ok value=[PRJ-001] validated=1 readback=[PRJ-001]');
        Observer.Expect('PadLeadPrefix', 'set=E: Validation error for Field: ProjectCtl,  Message = ''The LT SVD Project does not exist. Identification fields and values: Code=''PRJ'''' | TestValidation value=[] validated=0 readback=[]');
        Observer.Expect('PadTrailPrefix', 'set=E: Validation error for Field: ProjectCtl,  Message = ''The LT SVD Project does not exist. Identification fields and values: Code=''PRJ'''' | TestValidation value=[] validated=0 readback=[]');
        Observer.Expect('PadNoRow', 'set=E: Validation error for Field: ProjectCtl,  Message = ''The LT SVD Project does not exist. Identification fields and values: Code=''ZZZ'''' | TestValidation value=[] validated=0 readback=[]');
        Observer.Verify();
    end;


    [Test]
    [HandlerFunctions('HCard')]
    procedure Card_KeyField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('Empty', RunCard(1, ''));
        Observer.Observe('Exact', RunCard(1, 'PRJ-001'));
        Observer.Observe('Lower', RunCard(1, 'prj-002'));
        Observer.Observe('Prefix', RunCard(1, 'PRJ'));
        Observer.Observe('NoRow', RunCard(1, 'ZZZ'));
        Observer.Expect('Empty', 'set=ok value=[] validated=0 readback=[]');
        Observer.Expect('Exact', 'set=ok value=[PRJ-001] validated=0 readback=[]');
        Observer.Expect('Lower', 'set=ok value=[PRJ-002] validated=0 readback=[]');
        Observer.Expect('Prefix', 'set=ok value=[PRJ-001] validated=0 readback=[]');
        Observer.Expect('NoRow', 'set=E: Validation error for Field: KeyCtl,  Message = ''The LT SVD Project does not exist. Identification fields and values: Code=''ZZZ'''' | TestValidation value=[] validated=0 readback=[]');
        Observer.Verify();
    end;


    [Test]
    [HandlerFunctions('HCard')]
    procedure Card_Filtered()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('Inside', RunCard(2, 'PRJ-001'));
        Observer.Observe('InsideLower', RunCard(2, 'prj-001'));
        Observer.Observe('PrefixInside', RunCard(2, 'PRJ-00'));
        Observer.Observe('OutsideExact', RunCard(2, 'XYZ'));
        Observer.Observe('OutsideLower', RunCard(2, 'xyz'));
        Observer.Observe('OutsidePrefix', RunCard(2, 'XY'));
        Observer.Observe('NoRow', RunCard(2, 'ZZZ'));
        Observer.Observe('Empty', RunCard(2, ''));
        Observer.Expect('Inside', 'set=ok value=[PRJ-001] validated=0 readback=[]');
        Observer.Expect('InsideLower', 'set=ok value=[PRJ-001] validated=0 readback=[]');
        Observer.Expect('PrefixInside', 'set=ok value=[PRJ-001] validated=0 readback=[]');
        Observer.Expect('OutsideExact', 'set=ok value=[XYZ] validated=0 readback=[]');
        Observer.Expect('OutsideLower', 'set=ok value=[xyz] validated=0 readback=[]');
        Observer.Expect('OutsidePrefix', 'set=E: Validation error for Field: FiltCtl,  Message = ''The LT SVD Project does not exist. Identification fields and values: Code=''XY'''' | TestValidation value=[] validated=0 readback=[]');
        Observer.Expect('NoRow', 'set=E: Validation error for Field: FiltCtl,  Message = ''The LT SVD Project does not exist. Identification fields and values: Code=''ZZZ'''' | TestValidation value=[] validated=0 readback=[]');
        Observer.Expect('Empty', 'set=ok value=[] validated=0 readback=[]');
        Observer.Verify();
    end;


    [Test]
    [HandlerFunctions('HCard')]
    procedure Card_NonKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('Empty', RunCard(3, ''));
        Observer.Observe('Exact', RunCard(3, 'Shared'));
        Observer.Observe('NoRow', RunCard(3, 'ZZZ'));
        Observer.Expect('Empty', 'set=E: Validation error for Field: NameCtl,  Message = ''The following field must be included into the table''s primary key: Field: Name Table: LT SVD Project'' | TestValidation value=[] validated=0 readback=[]');
        Observer.Expect('Exact', 'set=E: Validation error for Field: NameCtl,  Message = ''The following field must be included into the table''s primary key: Field: Name Table: LT SVD Project'' | TestValidation value=[] validated=0 readback=[]');
        Observer.Expect('NoRow', 'set=E: Validation error for Field: NameCtl,  Message = ''The following field must be included into the table''s primary key: Field: Name Table: LT SVD Project'' | TestValidation value=[] validated=0 readback=[]');
        Observer.Verify();
    end;


    [Test]
    [HandlerFunctions('HCard')]
    procedure Card_IntegerKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('Empty', RunCard(4, ''));
        Observer.Observe('Exact', RunCard(4, '5'));
        Observer.Observe('Prefix', RunCard(4, '1'));
        Observer.Observe('NoRow', RunCard(4, '9'));
        Observer.Observe('LeadZero', RunCard(4, '05'));
        Observer.Observe('Letters', RunCard(4, 'a'));
        Observer.Expect('Empty', 'set=ok value=[] validated=0 readback=[]');
        Observer.Expect('Exact', 'set=ok value=[5] validated=0 readback=[]');
        Observer.Expect('Prefix', 'set=ok value=[12] validated=0 readback=[]');
        Observer.Expect('NoRow', 'set=E: Validation error for Field: SqlCtl,  Message = ''The LT SVD Num does not exist. Identification fields and values: Code=''9'''' | TestValidation value=[] validated=0 readback=[]');
        Observer.Expect('LeadZero', 'set=E: Validation error for Field: SqlCtl,  Message = ''The LT SVD Num does not exist. Identification fields and values: Code=''05'''' | TestValidation value=[] validated=0 readback=[]');
        Observer.Expect('Letters', 'set=E: Validation error for Field: SqlCtl,  Message = ''The LT SVD Num does not exist. Identification fields and values: Code=''A'''' | TestValidation value=[] validated=0 readback=[]');
        Observer.Verify();
    end;


    [Test]
    [HandlerFunctions('HCard')]
    procedure Card_CaptionML()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('Empty', RunCard(5, ''));
        Observer.Observe('Exact', RunCard(5, 'ML1'));
        Observer.Observe('Lower', RunCard(5, 'ml1'));
        Observer.Observe('Prefix', RunCard(5, 'ML'));
        Observer.Observe('NoRow', RunCard(5, 'ZZZ'));
        Observer.Expect('Empty', 'set=ok value=[] validated=0 readback=[]');
        Observer.Expect('Exact', 'set=ok value=[ML1] validated=0 readback=[]');
        Observer.Expect('Lower', 'set=ok value=[ML1] validated=0 readback=[]');
        Observer.Expect('Prefix', 'set=ok value=[ML1] validated=0 readback=[]');
        Observer.Expect('NoRow', 'set=E: Validation error for Field: CapCtl,  Message = ''The Book ML does not exist. Identification fields and values: Code=''ZZZ'''' | TestValidation value=[] validated=0 readback=[]');
        Observer.Verify();
    end;


    [Test]
    procedure OpenCard_Project()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('Empty', OpenCard(''));
        Observer.Observe('Exact', OpenCard('PRJ-001'));
        Observer.Observe('PrefixTwo', OpenCard('PRJ'));
        Observer.Observe('NoRow', OpenCard('ZZZ'));
        Observer.Observe('Blank', OpenCard('  '));
        Observer.Expect('Empty', 'set=ok value=[] validated=1');
        Observer.Expect('Exact', 'set=ok value=[PRJ-001] validated=1');
        Observer.Expect('PrefixTwo', 'set=ok value=[PRJ-001] validated=1');
        Observer.Expect('NoRow', 'set=E: Validation error for Field: ProjectCtl,  Message = ''The LT SVD Project does not exist. Identification fields and values: Code=''ZZZ'''' | TestValidation value=[] validated=0');
        Observer.Expect('Blank', 'set=E: Validation error for Field: ProjectCtl,  Message = ''The LT SVD Project does not exist. Identification fields and values: Code='''''' | TestValidation value=[] validated=0');
        Observer.Verify();
    end;

}
