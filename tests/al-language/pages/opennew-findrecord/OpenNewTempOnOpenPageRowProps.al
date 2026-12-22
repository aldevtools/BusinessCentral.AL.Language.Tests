// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-opennew-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-sourcetabletemporary-property
// Scope: in-scope (Cloud). TestPage.
// Fixtures used: Probe Observer (codeunit 69160); own tables 64870 to 64874, log codeunit 64875, pages 64876 to 64886 and; SH Trace (codeunit 53001)
//   64890 to 64895, page extension 64887, table extension 64888, subscriber codeunit 64889, test codeunit 64899
// Probe: written against a local BC on Linux (27.5, 28.5, 29.0, legs as in CI); every literal asserted below is what those
//   tiers produced. The corpus CI matrix checks the versions again.
// Area: TestPage.OpenNew() on a NavigatePage over a temporary source whose OnOpenPage inserts the one row
//   (`Rec.Init(); Rec.Insert();`), the shape of OpenNewTempOnOpenPageRow.al, with what Microsoft's SMTP Account Wizard adds
//   (al-runner issue 7811): the page properties Caption, Permissions, `Extensible = false`, `Editable = true`,
//   ApplicationArea and UsageCategory (all six, and each alone), a table with field OnValidate triggers, an InitValue and an
//   OnDelete trigger, a control OnValidate trigger with a group Visible set in OnOpenPage. Neighbors: the table with
//   OnInsert and OnModify too, `Editable = false`, OnOpenPage setting a field before the insert, a Card of the same
//   shape, an event subscriber of the table, a table extension, a page extension; OpenEdit and OpenView of the page.
// Observed: Editable(), the values shown after the open (Name, User Name, Port with InitValue 25), whether SetValue of Name
//   raises an error, the trigger log of SetValue (V table OnValidate of Name, U of User Name, CV control OnValidate, S
//   subscriber, E extension trigger), the values shown after it, the trigger log of Close (I insert, M modify, D delete),
//   whether Close raises, and the rows of the database table at the end.
// Result (BC 29.0 local; the CI matrix checks 27 and 28): every NavigatePage cell shows the row OnOpenPage inserted
//   (Port 25 from InitValue, Name blank, or 'Preset' when OnOpenPage set it), with no trigger at the open; SetValue runs the
//   table OnValidate (then the control OnValidate, a subscriber's OnAfterValidateEvent, a table extension's OnAfterValidate)
//   and Close modifies the row (OnModify `M:Draft`, OnAfterModifyEvent `SM:Draft`, never an insert); no OnDelete runs and the
//   database table stays empty. None of the six page properties, alone or together, changes this. `Editable = false`
//   still shows Editable() = No but SetValue succeeds; OpenEdit and OpenView behave like OpenNew (Editable() = Yes). A
//   subscriber of OnAfterInsertEvent runs at OnOpenPage's Insert() (`SI: `). The Card of the same shape keeps the new row
//   of OpenNew: Close fails with "already exists" (TestWrapped).
// local object: the page properties, page types and table triggers are what the test checks
// BC versions: 27, 28, 29

table 64870 "PGOP Plain"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Guid) { DataClassification = SystemMetadata; }
        field(2; Name; Text[30])
        {
            DataClassification = SystemMetadata;
        }
        field(3; "User Name"; Text[30])
        {
            DataClassification = SystemMetadata;
        }
        field(4; Port; Integer)
        {
            DataClassification = SystemMetadata;
            InitValue = 25;
        }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

table 64871 "PGOP Account"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Guid) { DataClassification = SystemMetadata; }
        field(2; Name; Text[30])
        {
            DataClassification = SystemMetadata;

            trigger OnValidate()
            begin
                Log.Add('V:' + Name);
                if "User Name" = '' then
                    "User Name" := Name;
            end;
        }
        field(3; "User Name"; Text[30])
        {
            DataClassification = SystemMetadata;

            trigger OnValidate()
            begin
                Log.Add('U:' + "User Name");
            end;
        }
        field(4; Port; Integer)
        {
            DataClassification = SystemMetadata;
            InitValue = 25;
        }
    }

    keys { key(PK; Id) { Clustered = true; } }

    trigger OnDelete()
    begin
        Log.Add('D:' + Name);
    end;

    var
        Log: Codeunit "SH Trace";
}

table 64872 "PGOP Account Full"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Guid) { DataClassification = SystemMetadata; }
        field(2; Name; Text[30])
        {
            DataClassification = SystemMetadata;

            trigger OnValidate()
            begin
                Log.Add('V:' + Name);
                if "User Name" = '' then
                    "User Name" := Name;
            end;
        }
        field(3; "User Name"; Text[30])
        {
            DataClassification = SystemMetadata;

            trigger OnValidate()
            begin
                Log.Add('U:' + "User Name");
            end;
        }
        field(4; Port; Integer)
        {
            DataClassification = SystemMetadata;
            InitValue = 25;
        }
    }

    keys { key(PK; Id) { Clustered = true; } }

    trigger OnInsert()
    begin
        Log.Add('I:' + Name);
    end;

    trigger OnModify()
    begin
        Log.Add('M:' + Name);
    end;

    trigger OnDelete()
    begin
        Log.Add('D:' + Name);
    end;

    var
        Log: Codeunit "SH Trace";
}

table 64873 "PGOP Account Sub"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Guid) { DataClassification = SystemMetadata; }
        field(2; Name; Text[30])
        {
            DataClassification = SystemMetadata;

            trigger OnValidate()
            begin
                Log.Add('V:' + Name);
                if "User Name" = '' then
                    "User Name" := Name;
            end;
        }
        field(3; "User Name"; Text[30])
        {
            DataClassification = SystemMetadata;

            trigger OnValidate()
            begin
                Log.Add('U:' + "User Name");
            end;
        }
        field(4; Port; Integer)
        {
            DataClassification = SystemMetadata;
            InitValue = 25;
        }
    }

    keys { key(PK; Id) { Clustered = true; } }

    trigger OnDelete()
    begin
        Log.Add('D:' + Name);
    end;

    var
        Log: Codeunit "SH Trace";
}

table 64874 "PGOP Account Ext"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Guid) { DataClassification = SystemMetadata; }
        field(2; Name; Text[30])
        {
            DataClassification = SystemMetadata;

            trigger OnValidate()
            begin
                Log.Add('V:' + Name);
                if "User Name" = '' then
                    "User Name" := Name;
            end;
        }
        field(3; "User Name"; Text[30])
        {
            DataClassification = SystemMetadata;

            trigger OnValidate()
            begin
                Log.Add('U:' + "User Name");
            end;
        }
        field(4; Port; Integer)
        {
            DataClassification = SystemMetadata;
            InitValue = 25;
        }
    }

    keys { key(PK; Id) { Clustered = true; } }

    trigger OnDelete()
    begin
        Log.Add('D:' + Name);
    end;

    var
        Log: Codeunit "SH Trace";
}

page 64876 "PGOP Nav Props"
{
    PageType = NavigatePage;
    SourceTable = "PGOP Plain";
    SourceTableTemporary = true;
    Caption = 'Set up PGOP Account';
    Permissions = tabledata "PGOP Plain" = rimd;
    Extensible = false;
    Editable = true;
    ApplicationArea = All;
    UsageCategory = Administration;

    layout
    {
        area(Content)
        {
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(UserName; Rec."User Name") { ApplicationArea = All; }
            field(Port; Rec.Port) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Insert();
    end;
}

page 64877 "PGOP Nav Trig"
{
    PageType = NavigatePage;
    SourceTable = "PGOP Account";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(UserName; Rec."User Name") { ApplicationArea = All; }
            field(Port; Rec.Port) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Insert();
    end;
}

page 64878 "PGOP Nav Wizard"
{
    PageType = NavigatePage;
    SourceTable = "PGOP Account";
    SourceTableTemporary = true;
    Caption = 'Set up PGOP Account';
    Permissions = tabledata "PGOP Account" = rimd;
    Extensible = false;
    Editable = true;
    ApplicationArea = All;
    UsageCategory = Administration;

    layout
    {
        area(Content)
        {
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(UserName; Rec."User Name") { ApplicationArea = All; }
            field(Port; Rec.Port) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Insert();
    end;
}

page 64879 "PGOP Nav Wizard Ctl"
{
    PageType = NavigatePage;
    SourceTable = "PGOP Account";
    SourceTableTemporary = true;
    Caption = 'Set up PGOP Account';
    Permissions = tabledata "PGOP Account" = rimd;
    Extensible = false;
    Editable = true;
    ApplicationArea = All;
    UsageCategory = Administration;

    layout
    {
        area(Content)
        {
            group(Step1)
            {
                Visible = Step1Visible;
                ShowCaption = false;
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('CV:' + Rec.Name);
                        Rec.Port := 587;
                    end;
                }
            }
            field(UserName; Rec."User Name") { ApplicationArea = All; }
            field(Port; Rec.Port) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Insert();
        Step1Visible := true;
    end;

    var
        Log: Codeunit "SH Trace";
        Step1Visible: Boolean;
}

page 64880 "PGOP Nav Full"
{
    PageType = NavigatePage;
    SourceTable = "PGOP Account Full";
    SourceTableTemporary = true;
    Caption = 'Set up PGOP Account';
    Permissions = tabledata "PGOP Account Full" = rimd;
    Extensible = false;
    Editable = true;
    ApplicationArea = All;
    UsageCategory = Administration;

    layout
    {
        area(Content)
        {
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(UserName; Rec."User Name") { ApplicationArea = All; }
            field(Port; Rec.Port) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Insert();
    end;
}

page 64881 "PGOP Nav ReadOnly"
{
    PageType = NavigatePage;
    SourceTable = "PGOP Account";
    SourceTableTemporary = true;
    Caption = 'Set up PGOP Account';
    Permissions = tabledata "PGOP Account" = rimd;
    Extensible = false;
    Editable = false;
    ApplicationArea = All;
    UsageCategory = Administration;

    layout
    {
        area(Content)
        {
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(UserName; Rec."User Name") { ApplicationArea = All; }
            field(Port; Rec.Port) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Insert();
    end;
}

page 64882 "PGOP Nav Preset"
{
    PageType = NavigatePage;
    SourceTable = "PGOP Account";
    SourceTableTemporary = true;
    Caption = 'Set up PGOP Account';
    Permissions = tabledata "PGOP Account" = rimd;
    Extensible = false;
    Editable = true;
    ApplicationArea = All;
    UsageCategory = Administration;

    layout
    {
        area(Content)
        {
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(UserName; Rec."User Name") { ApplicationArea = All; }
            field(Port; Rec.Port) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Name := 'Preset';
        Rec.Insert();
    end;
}

page 64883 "PGOP Card Wizard"
{
    PageType = Card;
    SourceTable = "PGOP Account";
    SourceTableTemporary = true;
    Caption = 'Set up PGOP Account';
    Permissions = tabledata "PGOP Account" = rimd;
    Extensible = false;
    Editable = true;
    ApplicationArea = All;
    UsageCategory = Administration;

    layout
    {
        area(Content)
        {
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(UserName; Rec."User Name") { ApplicationArea = All; }
            field(Port; Rec.Port) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Insert();
    end;
}

page 64884 "PGOP Nav Sub"
{
    PageType = NavigatePage;
    SourceTable = "PGOP Account Sub";
    SourceTableTemporary = true;
    Caption = 'Set up PGOP Account';
    Permissions = tabledata "PGOP Account Sub" = rimd;
    Extensible = false;
    Editable = true;
    ApplicationArea = All;
    UsageCategory = Administration;

    layout
    {
        area(Content)
        {
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(UserName; Rec."User Name") { ApplicationArea = All; }
            field(Port; Rec.Port) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Insert();
    end;
}

page 64885 "PGOP Nav Ext"
{
    PageType = NavigatePage;
    SourceTable = "PGOP Account Ext";
    SourceTableTemporary = true;
    Caption = 'Set up PGOP Account';
    Permissions = tabledata "PGOP Account Ext" = rimd;
    Extensible = false;
    Editable = true;
    ApplicationArea = All;
    UsageCategory = Administration;

    layout
    {
        area(Content)
        {
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(UserName; Rec."User Name") { ApplicationArea = All; }
            field(Port; Rec.Port) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Insert();
    end;
}

page 64886 "PGOP Nav PageExt"
{
    PageType = NavigatePage;
    SourceTable = "PGOP Account";
    SourceTableTemporary = true;
    Caption = 'Set up PGOP Account';
    Permissions = tabledata "PGOP Account" = rimd;
    Editable = true;
    ApplicationArea = All;
    UsageCategory = Administration;

    layout
    {
        area(Content)
        {
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(UserName; Rec."User Name") { ApplicationArea = All; }
            field(Port; Rec.Port) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Insert();
    end;
}

page 64890 "PGOP Nav Only Caption"
{
    PageType = NavigatePage;
    SourceTable = "PGOP Plain";
    SourceTableTemporary = true;
    Caption = 'Set up PGOP Account';

    layout
    {
        area(Content)
        {
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(UserName; Rec."User Name") { ApplicationArea = All; }
            field(Port; Rec.Port) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Insert();
    end;
}

page 64891 "PGOP Nav Only Permissions"
{
    PageType = NavigatePage;
    SourceTable = "PGOP Plain";
    SourceTableTemporary = true;
    Permissions = tabledata "PGOP Plain" = rimd;

    layout
    {
        area(Content)
        {
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(UserName; Rec."User Name") { ApplicationArea = All; }
            field(Port; Rec.Port) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Insert();
    end;
}

page 64892 "PGOP Nav Only Extensible"
{
    PageType = NavigatePage;
    SourceTable = "PGOP Plain";
    SourceTableTemporary = true;
    Extensible = false;

    layout
    {
        area(Content)
        {
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(UserName; Rec."User Name") { ApplicationArea = All; }
            field(Port; Rec.Port) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Insert();
    end;
}

page 64893 "PGOP Nav Only Editable"
{
    PageType = NavigatePage;
    SourceTable = "PGOP Plain";
    SourceTableTemporary = true;
    Editable = true;

    layout
    {
        area(Content)
        {
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(UserName; Rec."User Name") { ApplicationArea = All; }
            field(Port; Rec.Port) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Insert();
    end;
}

page 64894 "PGOP Nav Only AppArea"
{
    PageType = NavigatePage;
    SourceTable = "PGOP Plain";
    SourceTableTemporary = true;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(UserName; Rec."User Name") { ApplicationArea = All; }
            field(Port; Rec.Port) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Insert();
    end;
}

page 64895 "PGOP Nav Only UsageCat"
{
    PageType = NavigatePage;
    SourceTable = "PGOP Plain";
    SourceTableTemporary = true;
    UsageCategory = Administration;

    layout
    {
        area(Content)
        {
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(UserName; Rec."User Name") { ApplicationArea = All; }
            field(Port; Rec.Port) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Insert();
    end;
}

pageextension 64887 "PGOP Nav PageExt Ext" extends "PGOP Nav PageExt"
{
    layout
    {
        addlast(Content)
        {
            field(PgExtPort; Rec.Port) { ApplicationArea = All; Caption = 'Ext Port'; }
        }
    }
}

tableextension 64888 "PGOP Account Ext Ext" extends "PGOP Account Ext"
{
    fields
    {
        modify(Name)
        {
            trigger OnAfterValidate()
            begin
                Log.Add('E:' + Rec.Name);
            end;
        }
    }

    var
        Log: Codeunit "SH Trace";
}

codeunit 64889 "PGOP Account Sub Events"
{
    [EventSubscriber(ObjectType::Table, Database::"PGOP Account Sub", 'OnAfterValidateEvent', 'Name', false, false)]
    local procedure OnAfterValidateName(var Rec: Record "PGOP Account Sub")
    begin
        Log.Add('S:' + Rec.Name);
    end;

    [EventSubscriber(ObjectType::Table, Database::"PGOP Account Sub", 'OnAfterModifyEvent', '', false, false)]
    local procedure OnAfterModify(var Rec: Record "PGOP Account Sub")
    begin
        Log.Add('SM:' + Rec.Name);
    end;

    [EventSubscriber(ObjectType::Table, Database::"PGOP Account Sub", 'OnAfterInsertEvent', '', false, false)]
    local procedure OnAfterInsert(var Rec: Record "PGOP Account Sub")
    begin
        Log.Add('SI:' + Rec.Name);
    end;

    var
        Log: Codeunit "SH Trace";
}

codeunit 64899 "PGOP OpenNew Props Test"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";

    local procedure Initialize()
    var
        Plain: Record "PGOP Plain";
        Account: Record "PGOP Account";
        Full: Record "PGOP Account Full";
        Sub: Record "PGOP Account Sub";
        Ext: Record "PGOP Account Ext";
    begin
        Plain.DeleteAll();
        Account.DeleteAll();
        Full.DeleteAll();
        Sub.DeleteAll();
        Ext.DeleteAll();
        Log.Take();
    end;

    local procedure StoredRows(): Text
    var
        Plain: Record "PGOP Plain";
        Account: Record "PGOP Account";
        Full: Record "PGOP Account Full";
        Sub: Record "PGOP Account Sub";
        Ext: Record "PGOP Account Ext";
    begin
        exit(StrSubstNo('%1 %2 %3 %4 %5', Plain.Count(), Account.Count(), Full.Count(), Sub.Count(), Ext.Count()));
    end;

    [TryFunction]
    local procedure TrySetNavProps(var P: TestPage "PGOP Nav Props")
    begin
        P.Name.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseNavProps(var P: TestPage "PGOP Nav Props")
    begin
        P.Close();
    end;

    [Test]
    procedure NavProps_OpenNew_SetValue_Close()
    var
        P: TestPage "PGOP Nav Props";
    begin
        Log.Reset();
        Log.SetSeparator(' ', false);
        Initialize();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('log of the open', Log.Take());
        Observer.Observe('Name shown after open', P.Name.Value());
        Observer.Observe('User Name shown after open', P.UserName.Value());
        Observer.Observe('Port shown after open', P.Port.Value());
        if TrySetNavProps(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('log of SetValue', Log.Take());
        Observer.Observe('Name shown after SetValue', P.Name.Value());
        Observer.Observe('User Name shown after SetValue', P.UserName.Value());
        Observer.Observe('Port shown after SetValue', P.Port.Value());
        if TryCloseNavProps(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Observe('log of Close', Log.Take());
        Observer.Observe('stored rows plain account full sub ext', StoredRows());
        Observer.Expect('editable', 'Yes');
        Observer.Expect('log of the open', '');
        Observer.Expect('Name shown after open', '');
        Observer.Expect('User Name shown after open', '');
        Observer.Expect('Port shown after open', '25');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('log of SetValue', '');
        Observer.Expect('Name shown after SetValue', 'Draft');
        Observer.Expect('User Name shown after SetValue', '');
        Observer.Expect('Port shown after SetValue', '25');
        Observer.Expect('Close', 'ok');
        Observer.Expect('log of Close', '');
        Observer.Expect('stored rows plain account full sub ext', '0 0 0 0 0');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetNavTrig(var P: TestPage "PGOP Nav Trig")
    begin
        P.Name.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseNavTrig(var P: TestPage "PGOP Nav Trig")
    begin
        P.Close();
    end;

    [Test]
    procedure NavTrig_OpenNew_SetValue_Close()
    var
        P: TestPage "PGOP Nav Trig";
    begin
        Log.Reset();
        Log.SetSeparator(' ', false);
        Initialize();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('log of the open', Log.Take());
        Observer.Observe('Name shown after open', P.Name.Value());
        Observer.Observe('User Name shown after open', P.UserName.Value());
        Observer.Observe('Port shown after open', P.Port.Value());
        if TrySetNavTrig(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('log of SetValue', Log.Take());
        Observer.Observe('Name shown after SetValue', P.Name.Value());
        Observer.Observe('User Name shown after SetValue', P.UserName.Value());
        Observer.Observe('Port shown after SetValue', P.Port.Value());
        if TryCloseNavTrig(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Observe('log of Close', Log.Take());
        Observer.Observe('stored rows plain account full sub ext', StoredRows());
        Observer.Expect('editable', 'Yes');
        Observer.Expect('log of the open', '');
        Observer.Expect('Name shown after open', '');
        Observer.Expect('User Name shown after open', '');
        Observer.Expect('Port shown after open', '25');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('log of SetValue', 'V:Draft ');
        Observer.Expect('Name shown after SetValue', 'Draft');
        Observer.Expect('User Name shown after SetValue', 'Draft');
        Observer.Expect('Port shown after SetValue', '25');
        Observer.Expect('Close', 'ok');
        Observer.Expect('log of Close', '');
        Observer.Expect('stored rows plain account full sub ext', '0 0 0 0 0');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetNavWizard(var P: TestPage "PGOP Nav Wizard")
    begin
        P.Name.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseNavWizard(var P: TestPage "PGOP Nav Wizard")
    begin
        P.Close();
    end;

    [Test]
    procedure NavWizard_OpenNew_SetValue_Close()
    var
        P: TestPage "PGOP Nav Wizard";
    begin
        Log.Reset();
        Log.SetSeparator(' ', false);
        Initialize();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('log of the open', Log.Take());
        Observer.Observe('Name shown after open', P.Name.Value());
        Observer.Observe('User Name shown after open', P.UserName.Value());
        Observer.Observe('Port shown after open', P.Port.Value());
        if TrySetNavWizard(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('log of SetValue', Log.Take());
        Observer.Observe('Name shown after SetValue', P.Name.Value());
        Observer.Observe('User Name shown after SetValue', P.UserName.Value());
        Observer.Observe('Port shown after SetValue', P.Port.Value());
        if TryCloseNavWizard(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Observe('log of Close', Log.Take());
        Observer.Observe('stored rows plain account full sub ext', StoredRows());
        Observer.Expect('editable', 'Yes');
        Observer.Expect('log of the open', '');
        Observer.Expect('Name shown after open', '');
        Observer.Expect('User Name shown after open', '');
        Observer.Expect('Port shown after open', '25');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('log of SetValue', 'V:Draft ');
        Observer.Expect('Name shown after SetValue', 'Draft');
        Observer.Expect('User Name shown after SetValue', 'Draft');
        Observer.Expect('Port shown after SetValue', '25');
        Observer.Expect('Close', 'ok');
        Observer.Expect('log of Close', '');
        Observer.Expect('stored rows plain account full sub ext', '0 0 0 0 0');
        Observer.Verify();
    end;

    [Test]
    procedure NavWizard_OpenEdit_SetValue_Close()
    var
        P: TestPage "PGOP Nav Wizard";
    begin
        Log.Reset();
        Log.SetSeparator(' ', false);
        Initialize();
        P.OpenEdit();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('log of the open', Log.Take());
        Observer.Observe('Name shown after open', P.Name.Value());
        Observer.Observe('User Name shown after open', P.UserName.Value());
        Observer.Observe('Port shown after open', P.Port.Value());
        if TrySetNavWizard(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('log of SetValue', Log.Take());
        Observer.Observe('Name shown after SetValue', P.Name.Value());
        Observer.Observe('User Name shown after SetValue', P.UserName.Value());
        Observer.Observe('Port shown after SetValue', P.Port.Value());
        if TryCloseNavWizard(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Observe('log of Close', Log.Take());
        Observer.Observe('stored rows plain account full sub ext', StoredRows());
        Observer.Expect('editable', 'Yes');
        Observer.Expect('log of the open', '');
        Observer.Expect('Name shown after open', '');
        Observer.Expect('User Name shown after open', '');
        Observer.Expect('Port shown after open', '25');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('log of SetValue', 'V:Draft ');
        Observer.Expect('Name shown after SetValue', 'Draft');
        Observer.Expect('User Name shown after SetValue', 'Draft');
        Observer.Expect('Port shown after SetValue', '25');
        Observer.Expect('Close', 'ok');
        Observer.Expect('log of Close', '');
        Observer.Expect('stored rows plain account full sub ext', '0 0 0 0 0');
        Observer.Verify();
    end;

    [Test]
    procedure NavWizard_OpenView_SetValue_Close()
    var
        P: TestPage "PGOP Nav Wizard";
    begin
        Log.Reset();
        Log.SetSeparator(' ', false);
        Initialize();
        P.OpenView();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('log of the open', Log.Take());
        Observer.Observe('Name shown after open', P.Name.Value());
        Observer.Observe('User Name shown after open', P.UserName.Value());
        Observer.Observe('Port shown after open', P.Port.Value());
        if TrySetNavWizard(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('log of SetValue', Log.Take());
        Observer.Observe('Name shown after SetValue', P.Name.Value());
        Observer.Observe('User Name shown after SetValue', P.UserName.Value());
        Observer.Observe('Port shown after SetValue', P.Port.Value());
        if TryCloseNavWizard(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Observe('log of Close', Log.Take());
        Observer.Observe('stored rows plain account full sub ext', StoredRows());
        Observer.Expect('editable', 'Yes');
        Observer.Expect('log of the open', '');
        Observer.Expect('Name shown after open', '');
        Observer.Expect('User Name shown after open', '');
        Observer.Expect('Port shown after open', '25');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('log of SetValue', 'V:Draft ');
        Observer.Expect('Name shown after SetValue', 'Draft');
        Observer.Expect('User Name shown after SetValue', 'Draft');
        Observer.Expect('Port shown after SetValue', '25');
        Observer.Expect('Close', 'ok');
        Observer.Expect('log of Close', '');
        Observer.Expect('stored rows plain account full sub ext', '0 0 0 0 0');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetNavWizardCtl(var P: TestPage "PGOP Nav Wizard Ctl")
    begin
        P.Name.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseNavWizardCtl(var P: TestPage "PGOP Nav Wizard Ctl")
    begin
        P.Close();
    end;

    [Test]
    procedure NavWizardCtl_OpenNew_SetValue_Close()
    var
        P: TestPage "PGOP Nav Wizard Ctl";
    begin
        Log.Reset();
        Log.SetSeparator(' ', false);
        Initialize();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('log of the open', Log.Take());
        Observer.Observe('Name shown after open', P.Name.Value());
        Observer.Observe('User Name shown after open', P.UserName.Value());
        Observer.Observe('Port shown after open', P.Port.Value());
        if TrySetNavWizardCtl(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('log of SetValue', Log.Take());
        Observer.Observe('Name shown after SetValue', P.Name.Value());
        Observer.Observe('User Name shown after SetValue', P.UserName.Value());
        Observer.Observe('Port shown after SetValue', P.Port.Value());
        if TryCloseNavWizardCtl(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Observe('log of Close', Log.Take());
        Observer.Observe('stored rows plain account full sub ext', StoredRows());
        Observer.Expect('editable', 'Yes');
        Observer.Expect('log of the open', '');
        Observer.Expect('Name shown after open', '');
        Observer.Expect('User Name shown after open', '');
        Observer.Expect('Port shown after open', '25');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('log of SetValue', 'V:Draft CV:Draft ');
        Observer.Expect('Name shown after SetValue', 'Draft');
        Observer.Expect('User Name shown after SetValue', 'Draft');
        Observer.Expect('Port shown after SetValue', '587');
        Observer.Expect('Close', 'ok');
        Observer.Expect('log of Close', '');
        Observer.Expect('stored rows plain account full sub ext', '0 0 0 0 0');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetNavFull(var P: TestPage "PGOP Nav Full")
    begin
        P.Name.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseNavFull(var P: TestPage "PGOP Nav Full")
    begin
        P.Close();
    end;

    [Test]
    procedure NavFull_OpenNew_SetValue_Close()
    var
        P: TestPage "PGOP Nav Full";
    begin
        Log.Reset();
        Log.SetSeparator(' ', false);
        Initialize();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('log of the open', Log.Take());
        Observer.Observe('Name shown after open', P.Name.Value());
        Observer.Observe('User Name shown after open', P.UserName.Value());
        Observer.Observe('Port shown after open', P.Port.Value());
        if TrySetNavFull(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('log of SetValue', Log.Take());
        Observer.Observe('Name shown after SetValue', P.Name.Value());
        Observer.Observe('User Name shown after SetValue', P.UserName.Value());
        Observer.Observe('Port shown after SetValue', P.Port.Value());
        if TryCloseNavFull(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Observe('log of Close', Log.Take());
        Observer.Observe('stored rows plain account full sub ext', StoredRows());
        Observer.Expect('editable', 'Yes');
        Observer.Expect('log of the open', '');
        Observer.Expect('Name shown after open', '');
        Observer.Expect('User Name shown after open', '');
        Observer.Expect('Port shown after open', '25');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('log of SetValue', 'V:Draft ');
        Observer.Expect('Name shown after SetValue', 'Draft');
        Observer.Expect('User Name shown after SetValue', 'Draft');
        Observer.Expect('Port shown after SetValue', '25');
        Observer.Expect('Close', 'ok');
        Observer.Expect('log of Close', 'M:Draft ');
        Observer.Expect('stored rows plain account full sub ext', '0 0 0 0 0');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetNavReadOnly(var P: TestPage "PGOP Nav ReadOnly")
    begin
        P.Name.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseNavReadOnly(var P: TestPage "PGOP Nav ReadOnly")
    begin
        P.Close();
    end;

    [Test]
    procedure NavReadOnly_OpenNew_SetValue_Close()
    var
        P: TestPage "PGOP Nav ReadOnly";
    begin
        Log.Reset();
        Log.SetSeparator(' ', false);
        Initialize();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('log of the open', Log.Take());
        Observer.Observe('Name shown after open', P.Name.Value());
        Observer.Observe('User Name shown after open', P.UserName.Value());
        Observer.Observe('Port shown after open', P.Port.Value());
        if TrySetNavReadOnly(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('log of SetValue', Log.Take());
        Observer.Observe('Name shown after SetValue', P.Name.Value());
        Observer.Observe('User Name shown after SetValue', P.UserName.Value());
        Observer.Observe('Port shown after SetValue', P.Port.Value());
        if TryCloseNavReadOnly(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Observe('log of Close', Log.Take());
        Observer.Observe('stored rows plain account full sub ext', StoredRows());
        Observer.Expect('editable', 'No');
        Observer.Expect('log of the open', '');
        Observer.Expect('Name shown after open', '');
        Observer.Expect('User Name shown after open', '');
        Observer.Expect('Port shown after open', '25');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('log of SetValue', 'V:Draft ');
        Observer.Expect('Name shown after SetValue', 'Draft');
        Observer.Expect('User Name shown after SetValue', 'Draft');
        Observer.Expect('Port shown after SetValue', '25');
        Observer.Expect('Close', 'ok');
        Observer.Expect('log of Close', '');
        Observer.Expect('stored rows plain account full sub ext', '0 0 0 0 0');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetNavPreset(var P: TestPage "PGOP Nav Preset")
    begin
        P.Name.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseNavPreset(var P: TestPage "PGOP Nav Preset")
    begin
        P.Close();
    end;

    [Test]
    procedure NavPreset_OpenNew_SetValue_Close()
    var
        P: TestPage "PGOP Nav Preset";
    begin
        Log.Reset();
        Log.SetSeparator(' ', false);
        Initialize();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('log of the open', Log.Take());
        Observer.Observe('Name shown after open', P.Name.Value());
        Observer.Observe('User Name shown after open', P.UserName.Value());
        Observer.Observe('Port shown after open', P.Port.Value());
        if TrySetNavPreset(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('log of SetValue', Log.Take());
        Observer.Observe('Name shown after SetValue', P.Name.Value());
        Observer.Observe('User Name shown after SetValue', P.UserName.Value());
        Observer.Observe('Port shown after SetValue', P.Port.Value());
        if TryCloseNavPreset(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Observe('log of Close', Log.Take());
        Observer.Observe('stored rows plain account full sub ext', StoredRows());
        Observer.Expect('editable', 'Yes');
        Observer.Expect('log of the open', '');
        Observer.Expect('Name shown after open', 'Preset');
        Observer.Expect('User Name shown after open', '');
        Observer.Expect('Port shown after open', '25');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('log of SetValue', 'V:Draft ');
        Observer.Expect('Name shown after SetValue', 'Draft');
        Observer.Expect('User Name shown after SetValue', 'Draft');
        Observer.Expect('Port shown after SetValue', '25');
        Observer.Expect('Close', 'ok');
        Observer.Expect('log of Close', '');
        Observer.Expect('stored rows plain account full sub ext', '0 0 0 0 0');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetCardWizard(var P: TestPage "PGOP Card Wizard")
    begin
        P.Name.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseCardWizard(var P: TestPage "PGOP Card Wizard")
    begin
        P.Close();
    end;

    [Test]
    procedure CardWizard_OpenNew_SetValue_Close()
    var
        P: TestPage "PGOP Card Wizard";
    begin
        Log.Reset();
        Log.SetSeparator(' ', false);
        Initialize();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('log of the open', Log.Take());
        Observer.Observe('Name shown after open', P.Name.Value());
        Observer.Observe('User Name shown after open', P.UserName.Value());
        Observer.Observe('Port shown after open', P.Port.Value());
        if TrySetCardWizard(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('log of SetValue', Log.Take());
        Observer.Observe('Name shown after SetValue', P.Name.Value());
        Observer.Observe('User Name shown after SetValue', P.UserName.Value());
        Observer.Observe('Port shown after SetValue', P.Port.Value());
        if TryCloseCardWizard(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Observe('log of Close', Log.Take());
        Observer.Observe('stored rows plain account full sub ext', StoredRows());
        Observer.Expect('editable', 'Yes');
        Observer.Expect('log of the open', '');
        Observer.Expect('Name shown after open', '');
        Observer.Expect('User Name shown after open', '');
        Observer.Expect('Port shown after open', '25');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('log of SetValue', 'V:Draft ');
        Observer.Expect('Name shown after SetValue', 'Draft');
        Observer.Expect('User Name shown after SetValue', 'Draft');
        Observer.Expect('Port shown after SetValue', '25');
        Observer.Expect('Close error|text', 'The record in table PGOP Account already exists. Identification fields and values: Id=''{00000000-0000-0000-0000-000000000000}''');
        Observer.Expect('Close error|code', 'TestWrapped');
        Observer.Expect('log of Close', '');
        Observer.Expect('stored rows plain account full sub ext', '0 0 0 0 0');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetNavSub(var P: TestPage "PGOP Nav Sub")
    begin
        P.Name.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseNavSub(var P: TestPage "PGOP Nav Sub")
    begin
        P.Close();
    end;

    [Test]
    procedure NavSub_OpenNew_SetValue_Close()
    var
        P: TestPage "PGOP Nav Sub";
    begin
        Log.Reset();
        Log.SetSeparator(' ', false);
        Initialize();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('log of the open', Log.Take());
        Observer.Observe('Name shown after open', P.Name.Value());
        Observer.Observe('User Name shown after open', P.UserName.Value());
        Observer.Observe('Port shown after open', P.Port.Value());
        if TrySetNavSub(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('log of SetValue', Log.Take());
        Observer.Observe('Name shown after SetValue', P.Name.Value());
        Observer.Observe('User Name shown after SetValue', P.UserName.Value());
        Observer.Observe('Port shown after SetValue', P.Port.Value());
        if TryCloseNavSub(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Observe('log of Close', Log.Take());
        Observer.Observe('stored rows plain account full sub ext', StoredRows());
        Observer.Expect('editable', 'Yes');
        Observer.Expect('log of the open', 'SI: ');
        Observer.Expect('Name shown after open', '');
        Observer.Expect('User Name shown after open', '');
        Observer.Expect('Port shown after open', '25');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('log of SetValue', 'V:Draft S:Draft ');
        Observer.Expect('Name shown after SetValue', 'Draft');
        Observer.Expect('User Name shown after SetValue', 'Draft');
        Observer.Expect('Port shown after SetValue', '25');
        Observer.Expect('Close', 'ok');
        Observer.Expect('log of Close', 'SM:Draft ');
        Observer.Expect('stored rows plain account full sub ext', '0 0 0 0 0');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetNavExt(var P: TestPage "PGOP Nav Ext")
    begin
        P.Name.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseNavExt(var P: TestPage "PGOP Nav Ext")
    begin
        P.Close();
    end;

    [Test]
    procedure NavExt_OpenNew_SetValue_Close()
    var
        P: TestPage "PGOP Nav Ext";
    begin
        Log.Reset();
        Log.SetSeparator(' ', false);
        Initialize();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('log of the open', Log.Take());
        Observer.Observe('Name shown after open', P.Name.Value());
        Observer.Observe('User Name shown after open', P.UserName.Value());
        Observer.Observe('Port shown after open', P.Port.Value());
        if TrySetNavExt(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('log of SetValue', Log.Take());
        Observer.Observe('Name shown after SetValue', P.Name.Value());
        Observer.Observe('User Name shown after SetValue', P.UserName.Value());
        Observer.Observe('Port shown after SetValue', P.Port.Value());
        if TryCloseNavExt(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Observe('log of Close', Log.Take());
        Observer.Observe('stored rows plain account full sub ext', StoredRows());
        Observer.Expect('editable', 'Yes');
        Observer.Expect('log of the open', '');
        Observer.Expect('Name shown after open', '');
        Observer.Expect('User Name shown after open', '');
        Observer.Expect('Port shown after open', '25');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('log of SetValue', 'V:Draft E:Draft ');
        Observer.Expect('Name shown after SetValue', 'Draft');
        Observer.Expect('User Name shown after SetValue', 'Draft');
        Observer.Expect('Port shown after SetValue', '25');
        Observer.Expect('Close', 'ok');
        Observer.Expect('log of Close', '');
        Observer.Expect('stored rows plain account full sub ext', '0 0 0 0 0');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetNavPageExt(var P: TestPage "PGOP Nav PageExt")
    begin
        P.Name.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseNavPageExt(var P: TestPage "PGOP Nav PageExt")
    begin
        P.Close();
    end;

    [Test]
    procedure NavPageExt_OpenNew_SetValue_Close()
    var
        P: TestPage "PGOP Nav PageExt";
    begin
        Log.Reset();
        Log.SetSeparator(' ', false);
        Initialize();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('log of the open', Log.Take());
        Observer.Observe('Name shown after open', P.Name.Value());
        Observer.Observe('User Name shown after open', P.UserName.Value());
        Observer.Observe('Port shown after open', P.Port.Value());
        if TrySetNavPageExt(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('log of SetValue', Log.Take());
        Observer.Observe('Name shown after SetValue', P.Name.Value());
        Observer.Observe('User Name shown after SetValue', P.UserName.Value());
        Observer.Observe('Port shown after SetValue', P.Port.Value());
        if TryCloseNavPageExt(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Observe('log of Close', Log.Take());
        Observer.Observe('stored rows plain account full sub ext', StoredRows());
        Observer.Expect('editable', 'Yes');
        Observer.Expect('log of the open', '');
        Observer.Expect('Name shown after open', '');
        Observer.Expect('User Name shown after open', '');
        Observer.Expect('Port shown after open', '25');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('log of SetValue', 'V:Draft ');
        Observer.Expect('Name shown after SetValue', 'Draft');
        Observer.Expect('User Name shown after SetValue', 'Draft');
        Observer.Expect('Port shown after SetValue', '25');
        Observer.Expect('Close', 'ok');
        Observer.Expect('log of Close', '');
        Observer.Expect('stored rows plain account full sub ext', '0 0 0 0 0');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetNavOnlyCaption(var P: TestPage "PGOP Nav Only Caption")
    begin
        P.Name.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseNavOnlyCaption(var P: TestPage "PGOP Nav Only Caption")
    begin
        P.Close();
    end;

    [Test]
    procedure NavOnlyCaption_OpenNew_SetValue_Close()
    var
        P: TestPage "PGOP Nav Only Caption";
    begin
        Log.Reset();
        Log.SetSeparator(' ', false);
        Initialize();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('log of the open', Log.Take());
        Observer.Observe('Name shown after open', P.Name.Value());
        Observer.Observe('User Name shown after open', P.UserName.Value());
        Observer.Observe('Port shown after open', P.Port.Value());
        if TrySetNavOnlyCaption(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('log of SetValue', Log.Take());
        Observer.Observe('Name shown after SetValue', P.Name.Value());
        Observer.Observe('User Name shown after SetValue', P.UserName.Value());
        Observer.Observe('Port shown after SetValue', P.Port.Value());
        if TryCloseNavOnlyCaption(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Observe('log of Close', Log.Take());
        Observer.Observe('stored rows plain account full sub ext', StoredRows());
        Observer.Expect('editable', 'Yes');
        Observer.Expect('log of the open', '');
        Observer.Expect('Name shown after open', '');
        Observer.Expect('User Name shown after open', '');
        Observer.Expect('Port shown after open', '25');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('log of SetValue', '');
        Observer.Expect('Name shown after SetValue', 'Draft');
        Observer.Expect('User Name shown after SetValue', '');
        Observer.Expect('Port shown after SetValue', '25');
        Observer.Expect('Close', 'ok');
        Observer.Expect('log of Close', '');
        Observer.Expect('stored rows plain account full sub ext', '0 0 0 0 0');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetNavOnlyPermissions(var P: TestPage "PGOP Nav Only Permissions")
    begin
        P.Name.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseNavOnlyPermissions(var P: TestPage "PGOP Nav Only Permissions")
    begin
        P.Close();
    end;

    [Test]
    procedure NavOnlyPermissions_OpenNew_SetValue_Close()
    var
        P: TestPage "PGOP Nav Only Permissions";
    begin
        Log.Reset();
        Log.SetSeparator(' ', false);
        Initialize();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('log of the open', Log.Take());
        Observer.Observe('Name shown after open', P.Name.Value());
        Observer.Observe('User Name shown after open', P.UserName.Value());
        Observer.Observe('Port shown after open', P.Port.Value());
        if TrySetNavOnlyPermissions(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('log of SetValue', Log.Take());
        Observer.Observe('Name shown after SetValue', P.Name.Value());
        Observer.Observe('User Name shown after SetValue', P.UserName.Value());
        Observer.Observe('Port shown after SetValue', P.Port.Value());
        if TryCloseNavOnlyPermissions(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Observe('log of Close', Log.Take());
        Observer.Observe('stored rows plain account full sub ext', StoredRows());
        Observer.Expect('editable', 'Yes');
        Observer.Expect('log of the open', '');
        Observer.Expect('Name shown after open', '');
        Observer.Expect('User Name shown after open', '');
        Observer.Expect('Port shown after open', '25');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('log of SetValue', '');
        Observer.Expect('Name shown after SetValue', 'Draft');
        Observer.Expect('User Name shown after SetValue', '');
        Observer.Expect('Port shown after SetValue', '25');
        Observer.Expect('Close', 'ok');
        Observer.Expect('log of Close', '');
        Observer.Expect('stored rows plain account full sub ext', '0 0 0 0 0');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetNavOnlyExtensible(var P: TestPage "PGOP Nav Only Extensible")
    begin
        P.Name.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseNavOnlyExtensible(var P: TestPage "PGOP Nav Only Extensible")
    begin
        P.Close();
    end;

    [Test]
    procedure NavOnlyExtensible_OpenNew_SetValue_Close()
    var
        P: TestPage "PGOP Nav Only Extensible";
    begin
        Log.Reset();
        Log.SetSeparator(' ', false);
        Initialize();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('log of the open', Log.Take());
        Observer.Observe('Name shown after open', P.Name.Value());
        Observer.Observe('User Name shown after open', P.UserName.Value());
        Observer.Observe('Port shown after open', P.Port.Value());
        if TrySetNavOnlyExtensible(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('log of SetValue', Log.Take());
        Observer.Observe('Name shown after SetValue', P.Name.Value());
        Observer.Observe('User Name shown after SetValue', P.UserName.Value());
        Observer.Observe('Port shown after SetValue', P.Port.Value());
        if TryCloseNavOnlyExtensible(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Observe('log of Close', Log.Take());
        Observer.Observe('stored rows plain account full sub ext', StoredRows());
        Observer.Expect('editable', 'Yes');
        Observer.Expect('log of the open', '');
        Observer.Expect('Name shown after open', '');
        Observer.Expect('User Name shown after open', '');
        Observer.Expect('Port shown after open', '25');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('log of SetValue', '');
        Observer.Expect('Name shown after SetValue', 'Draft');
        Observer.Expect('User Name shown after SetValue', '');
        Observer.Expect('Port shown after SetValue', '25');
        Observer.Expect('Close', 'ok');
        Observer.Expect('log of Close', '');
        Observer.Expect('stored rows plain account full sub ext', '0 0 0 0 0');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetNavOnlyEditable(var P: TestPage "PGOP Nav Only Editable")
    begin
        P.Name.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseNavOnlyEditable(var P: TestPage "PGOP Nav Only Editable")
    begin
        P.Close();
    end;

    [Test]
    procedure NavOnlyEditable_OpenNew_SetValue_Close()
    var
        P: TestPage "PGOP Nav Only Editable";
    begin
        Log.Reset();
        Log.SetSeparator(' ', false);
        Initialize();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('log of the open', Log.Take());
        Observer.Observe('Name shown after open', P.Name.Value());
        Observer.Observe('User Name shown after open', P.UserName.Value());
        Observer.Observe('Port shown after open', P.Port.Value());
        if TrySetNavOnlyEditable(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('log of SetValue', Log.Take());
        Observer.Observe('Name shown after SetValue', P.Name.Value());
        Observer.Observe('User Name shown after SetValue', P.UserName.Value());
        Observer.Observe('Port shown after SetValue', P.Port.Value());
        if TryCloseNavOnlyEditable(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Observe('log of Close', Log.Take());
        Observer.Observe('stored rows plain account full sub ext', StoredRows());
        Observer.Expect('editable', 'Yes');
        Observer.Expect('log of the open', '');
        Observer.Expect('Name shown after open', '');
        Observer.Expect('User Name shown after open', '');
        Observer.Expect('Port shown after open', '25');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('log of SetValue', '');
        Observer.Expect('Name shown after SetValue', 'Draft');
        Observer.Expect('User Name shown after SetValue', '');
        Observer.Expect('Port shown after SetValue', '25');
        Observer.Expect('Close', 'ok');
        Observer.Expect('log of Close', '');
        Observer.Expect('stored rows plain account full sub ext', '0 0 0 0 0');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetNavOnlyAppArea(var P: TestPage "PGOP Nav Only AppArea")
    begin
        P.Name.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseNavOnlyAppArea(var P: TestPage "PGOP Nav Only AppArea")
    begin
        P.Close();
    end;

    [Test]
    procedure NavOnlyAppArea_OpenNew_SetValue_Close()
    var
        P: TestPage "PGOP Nav Only AppArea";
    begin
        Log.Reset();
        Log.SetSeparator(' ', false);
        Initialize();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('log of the open', Log.Take());
        Observer.Observe('Name shown after open', P.Name.Value());
        Observer.Observe('User Name shown after open', P.UserName.Value());
        Observer.Observe('Port shown after open', P.Port.Value());
        if TrySetNavOnlyAppArea(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('log of SetValue', Log.Take());
        Observer.Observe('Name shown after SetValue', P.Name.Value());
        Observer.Observe('User Name shown after SetValue', P.UserName.Value());
        Observer.Observe('Port shown after SetValue', P.Port.Value());
        if TryCloseNavOnlyAppArea(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Observe('log of Close', Log.Take());
        Observer.Observe('stored rows plain account full sub ext', StoredRows());
        Observer.Expect('editable', 'Yes');
        Observer.Expect('log of the open', '');
        Observer.Expect('Name shown after open', '');
        Observer.Expect('User Name shown after open', '');
        Observer.Expect('Port shown after open', '25');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('log of SetValue', '');
        Observer.Expect('Name shown after SetValue', 'Draft');
        Observer.Expect('User Name shown after SetValue', '');
        Observer.Expect('Port shown after SetValue', '25');
        Observer.Expect('Close', 'ok');
        Observer.Expect('log of Close', '');
        Observer.Expect('stored rows plain account full sub ext', '0 0 0 0 0');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetNavOnlyUsageCat(var P: TestPage "PGOP Nav Only UsageCat")
    begin
        P.Name.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseNavOnlyUsageCat(var P: TestPage "PGOP Nav Only UsageCat")
    begin
        P.Close();
    end;

    [Test]
    procedure NavOnlyUsageCat_OpenNew_SetValue_Close()
    var
        P: TestPage "PGOP Nav Only UsageCat";
    begin
        Log.Reset();
        Log.SetSeparator(' ', false);
        Initialize();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('log of the open', Log.Take());
        Observer.Observe('Name shown after open', P.Name.Value());
        Observer.Observe('User Name shown after open', P.UserName.Value());
        Observer.Observe('Port shown after open', P.Port.Value());
        if TrySetNavOnlyUsageCat(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('log of SetValue', Log.Take());
        Observer.Observe('Name shown after SetValue', P.Name.Value());
        Observer.Observe('User Name shown after SetValue', P.UserName.Value());
        Observer.Observe('Port shown after SetValue', P.Port.Value());
        if TryCloseNavOnlyUsageCat(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Observe('log of Close', Log.Take());
        Observer.Observe('stored rows plain account full sub ext', StoredRows());
        Observer.Expect('editable', 'Yes');
        Observer.Expect('log of the open', '');
        Observer.Expect('Name shown after open', '');
        Observer.Expect('User Name shown after open', '');
        Observer.Expect('Port shown after open', '25');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('log of SetValue', '');
        Observer.Expect('Name shown after SetValue', 'Draft');
        Observer.Expect('User Name shown after SetValue', '');
        Observer.Expect('Port shown after SetValue', '25');
        Observer.Expect('Close', 'ok');
        Observer.Expect('log of Close', '');
        Observer.Expect('stored rows plain account full sub ext', '0 0 0 0 0');
        Observer.Verify();
    end;
}
