// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-editable-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); table 68004 (PartLockFixtures.al); own table 68005, pages 68062 and 68063, test
//   codeunit 68016
// local object: a part field whose table field says Editable = false, under five part controls, is what the tests measure.
// Probe (al-runner pull request 11844): Editable() and Enabled() of such a field, host opened by OpenEdit and OpenView.
// BC versions: 27, 28, 29

table 68005 "LT PLT Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Head; Code[10]) { Caption = 'Head'; }
        field(2; "Line No."; Integer) { Caption = 'Line No.'; }
        field(3; Fixed; Integer)
        {
            Caption = 'Fixed';
            Editable = false;
        }
        field(4; Loose; Integer) { Caption = 'Loose'; }
    }

    keys
    {
        key(PK; Head, "Line No.") { Clustered = true; }
    }
}

page 68062 "LT PLT Lines"
{
    PageType = ListPart;
    SourceTable = "LT PLT Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Fixed; Rec.Fixed) { ApplicationArea = All; }
                field(Loose; Rec.Loose) { ApplicationArea = All; }
            }
        }
    }
}

page 68063 "LT PLT Card"
{
    PageType = Card;
    SourceTable = "LT PLN Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            part(Plain; "LT PLT Lines")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
            }
            part(EdFlag; "LT PLT Lines")
            {
                ApplicationArea = All;
                Editable = Flag;
                SubPageLink = Head = field("No.");
            }
            part(EnFlag; "LT PLT Lines")
            {
                ApplicationArea = All;
                Enabled = Flag;
                SubPageLink = Head = field("No.");
            }
            part(EdOn; "LT PLT Lines")
            {
                ApplicationArea = All;
                Editable = true;
                SubPageLink = Head = field("No.");
            }
            part(EdOff; "LT PLT Lines")
            {
                ApplicationArea = All;
                Editable = false;
                SubPageLink = Head = field("No.");
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Flag := Rec.Open;
    end;

    var
        Flag: Boolean;
}

codeunit 68016 "LT PLT Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure TableEditable_Card_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('off', RunOpenEdit(false));
        Observer.Observe('on', RunOpenEdit(true));
        Observer.Expect('off', 'Plain NYY EdFlag NYN EnFlag NNY EdOn NYY EdOff NYN');
        Observer.Expect('on', 'Plain NYY EdFlag NYY EnFlag NYY EdOn NYY EdOff NYN');
        Observer.Verify();
    end;

    [Test]
    procedure TableEditable_Card_OpenView()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('off', RunOpenView(false));
        Observer.Observe('on', RunOpenView(true));
        Observer.Expect('off', 'Plain NYN EdFlag NYN EnFlag NNN EdOn NYN EdOff NYN');
        Observer.Expect('on', 'Plain NYN EdFlag NYN EnFlag NYN EdOn NYN EdOff NYN');
        Observer.Verify();
    end;

    local procedure RunOpenEdit(NewFlag: Boolean) Result: Text
    var
        Head: Record "LT PLN Head";
        Line: Record "LT PLT Row";
        Host: TestPage "LT PLT Card";
    begin
        Line.DeleteAll();
        Head.DeleteAll();
        Head."No." := 'H1';
        Head.Open := NewFlag;
        Head.Insert();
        Line.Head := 'H1';
        Line."Line No." := 1;
        Line.Insert();
        Host.OpenEdit();
        Host.GoToRecord(Head);
        Result := 'Plain ' + YN(Host.Plain.Fixed.Editable()) + YN(Host.Plain.Fixed.Enabled()) + YN(Host.Plain.Loose.Editable()) + ' EdFlag ' + YN(Host.EdFlag.Fixed.Editable()) + YN(Host.EdFlag.Fixed.Enabled()) + YN(Host.EdFlag.Loose.Editable()) + ' EnFlag ' + YN(Host.EnFlag.Fixed.Editable()) + YN(Host.EnFlag.Fixed.Enabled()) + YN(Host.EnFlag.Loose.Editable()) + ' EdOn ' + YN(Host.EdOn.Fixed.Editable()) + YN(Host.EdOn.Fixed.Enabled()) + YN(Host.EdOn.Loose.Editable()) + ' EdOff ' + YN(Host.EdOff.Fixed.Editable()) + YN(Host.EdOff.Fixed.Enabled()) + YN(Host.EdOff.Loose.Editable());
        Host.Close();
    end;

    local procedure RunOpenView(NewFlag: Boolean) Result: Text
    var
        Head: Record "LT PLN Head";
        Line: Record "LT PLT Row";
        Host: TestPage "LT PLT Card";
    begin
        Line.DeleteAll();
        Head.DeleteAll();
        Head."No." := 'H1';
        Head.Open := NewFlag;
        Head.Insert();
        Line.Head := 'H1';
        Line."Line No." := 1;
        Line.Insert();
        Host.OpenView();
        Host.GoToRecord(Head);
        Result := 'Plain ' + YN(Host.Plain.Fixed.Editable()) + YN(Host.Plain.Fixed.Enabled()) + YN(Host.Plain.Loose.Editable()) + ' EdFlag ' + YN(Host.EdFlag.Fixed.Editable()) + YN(Host.EdFlag.Fixed.Enabled()) + YN(Host.EdFlag.Loose.Editable()) + ' EnFlag ' + YN(Host.EnFlag.Fixed.Editable()) + YN(Host.EnFlag.Fixed.Enabled()) + YN(Host.EnFlag.Loose.Editable()) + ' EdOn ' + YN(Host.EdOn.Fixed.Editable()) + YN(Host.EdOn.Fixed.Enabled()) + YN(Host.EdOn.Loose.Editable()) + ' EdOff ' + YN(Host.EdOff.Fixed.Editable()) + YN(Host.EdOff.Fixed.Enabled()) + YN(Host.EdOff.Loose.Editable());
        Host.Close();
    end;

    local procedure YN(Value: Boolean): Text
    begin
        if Value then
            exit('Y');
        exit('N');
    end;
}
