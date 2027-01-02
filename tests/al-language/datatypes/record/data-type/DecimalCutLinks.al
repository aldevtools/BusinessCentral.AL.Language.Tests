// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-runpagelink-property
// Scope: in-scope
// Fixtures used: own objects 86951-86959
// local object: the links need target tables with rows that differ from the link value only after the 18th, 19th and 20th decimal, the
//   value in no key and as the whole primary key; ids were free on master and on the open pull requests.
// Facts: which rows a page shows under RunPageLink and SubPageLink, with field() and const() values of 18, 19, 20 and 28 decimals.
//   The field() value of 28 decimals is assigned in OnAfterGetRecord of the host page: a column cannot hold it.
// Rows (Id: value): 1: 0.000000000000000012; 2: 0.000000000000000013; 3: 0.0000000000000000126; 4: 0.00000000000000001267;
//   5: 0.00000000000000001268.
// A list opened by RunPageLink also reads its empty new line, so the Id 0 ends each of those results.
// Probe: measured on local BC 28.5 (standalone app).
// BC versions: 27+

table 86951 "DKVL Host"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; V; Decimal) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 86952 "DKVL Target"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; V; Decimal) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 86953 "DKVL Key Target"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; V; Decimal) { }
        field(2; Id; Integer) { }
    }
    keys { key(PK; V) { Clustered = true; } }
}

page 86954 "DKVL Target List"
{
    PageType = List;
    SourceTable = "DKVL Target";

    layout
    {
        area(Content)
        {
            repeater(R) { field(Id; Rec.Id) { ApplicationArea = All; } }
        }
    }
}

page 86955 "DKVL Key List"
{
    PageType = List;
    SourceTable = "DKVL Key Target";

    layout
    {
        area(Content)
        {
            repeater(R) { field(Id; Rec.Id) { ApplicationArea = All; } }
        }
    }
}

page 86956 "DKVL Target Part"
{
    PageType = ListPart;
    SourceTable = "DKVL Target";

    layout
    {
        area(Content)
        {
            repeater(R) { field(Id; Rec.Id) { ApplicationArea = All; } }
        }
    }
}

page 86957 "DKVL Key Part"
{
    PageType = ListPart;
    SourceTable = "DKVL Key Target";

    layout
    {
        area(Content)
        {
            repeater(R) { field(Id; Rec.Id) { ApplicationArea = All; } }
        }
    }
}

page 86958 "DKVL Host Card"
{
    PageType = Card;
    SourceTable = "DKVL Host";

    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
            part(NkField; "DKVL Target Part") { ApplicationArea = All; SubPageLink = V = field(V); }
            part(Nk18; "DKVL Target Part") { ApplicationArea = All; SubPageLink = V = const(0.000000000000000012); }
            part(Nk19; "DKVL Target Part") { ApplicationArea = All; SubPageLink = V = const(0.0000000000000000126); }
            part(Nk20; "DKVL Target Part") { ApplicationArea = All; SubPageLink = V = const(0.00000000000000001267); }
            part(Nk28; "DKVL Target Part") { ApplicationArea = All; SubPageLink = V = const(0.0000000000000000126799999999); }
            part(PkField; "DKVL Key Part") { ApplicationArea = All; SubPageLink = V = field(V); }
            part(Pk18; "DKVL Key Part") { ApplicationArea = All; SubPageLink = V = const(0.000000000000000012); }
            part(Pk19; "DKVL Key Part") { ApplicationArea = All; SubPageLink = V = const(0.0000000000000000126); }
            part(Pk20; "DKVL Key Part") { ApplicationArea = All; SubPageLink = V = const(0.00000000000000001267); }
            part(Pk28; "DKVL Key Part") { ApplicationArea = All; SubPageLink = V = const(0.0000000000000000126799999999); }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RunNkField) { ApplicationArea = All; RunObject = page "DKVL Target List"; RunPageLink = V = field(V); }
            action(RunNk18) { ApplicationArea = All; RunObject = page "DKVL Target List"; RunPageLink = V = const(0.000000000000000012); }
            action(RunNk19) { ApplicationArea = All; RunObject = page "DKVL Target List"; RunPageLink = V = const(0.0000000000000000126); }
            action(RunNk20) { ApplicationArea = All; RunObject = page "DKVL Target List"; RunPageLink = V = const(0.00000000000000001267); }
            action(RunNk28) { ApplicationArea = All; RunObject = page "DKVL Target List"; RunPageLink = V = const(0.0000000000000000126799999999); }
            action(RunPkField) { ApplicationArea = All; RunObject = page "DKVL Key List"; RunPageLink = V = field(V); }
            action(RunPk18) { ApplicationArea = All; RunObject = page "DKVL Key List"; RunPageLink = V = const(0.000000000000000012); }
            action(RunPk19) { ApplicationArea = All; RunObject = page "DKVL Key List"; RunPageLink = V = const(0.0000000000000000126); }
            action(RunPk20) { ApplicationArea = All; RunObject = page "DKVL Key List"; RunPageLink = V = const(0.00000000000000001267); }
            action(RunPk28) { ApplicationArea = All; RunObject = page "DKVL Key List"; RunPageLink = V = const(0.0000000000000000126799999999); }
        }
    }

    trigger OnAfterGetRecord()
    begin
        if Rec.Id = 4 then
            Rec.V := 0.0000000000000000126799999999;
    end;
}

codeunit 86959 "DKVL Link Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    // Host rows 1 to 4 give the field() value of 18, 19, 20 and 28 decimals.
    local procedure Seed()
    var
        Host: Record "DKVL Host";
        Target: Record "DKVL Target";
        KeyTarget: Record "DKVL Key Target";
        I: Integer;
        Value: Decimal;
    begin
        Host.DeleteAll();
        Target.DeleteAll();
        KeyTarget.DeleteAll();
        for I := 1 to 5 do begin
            case I of
                1:
                    Value := 0.000000000000000012;
                2:
                    Value := 0.000000000000000013;
                3:
                    Value := 0.0000000000000000126;
                4:
                    Value := 0.00000000000000001267;
                5:
                    Value := 0.00000000000000001268;
            end;
            Target.Id := I;
            Target.V := Value;
            Target.Insert();
            KeyTarget.Id := I;
            KeyTarget.V := Value;
            KeyTarget.Insert();
        end;
        for I := 1 to 4 do begin
            Host.Id := I;
            case I of
                1:
                    Host.V := 0.000000000000000012;
                2:
                    Host.V := 0.0000000000000000126;
                else
                    Host.V := 0.00000000000000001267;
            end;
            Host.Insert();
        end;
        Commit();
    end;

    local procedure OpenHost(var Card: TestPage "DKVL Host Card"; HostId: Integer)
    var
        Host: Record "DKVL Host";
    begin
        Host.Get(HostId);
        Card.OpenView();
        Card.GoToRecord(Host);
    end;

    local procedure Rows(var List: TestPage "DKVL Target List") S: Text
    begin
        if List.First() then
            repeat
                S += List.Id.Value();
            until not List.Next();
        if S = '' then
            S := '-';
    end;

    local procedure KeyRows(var List: TestPage "DKVL Key List") S: Text
    begin
        if List.First() then
            repeat
                S += List.Id.Value();
            until not List.Next();
        if S = '' then
            S := '-';
    end;

    local procedure Check(Name: Text; Actual: Text; Expected: Text)
    begin
        Observer.Observe(Name, Actual);
        Observer.Expect(Name, Expected);
    end;

    local procedure PartRows(PartName: Text; HostId: Integer) S: Text
    var
        Card: TestPage "DKVL Host Card";
    begin
        OpenHost(Card, HostId);
        case PartName of
            'NkField':
                if Card.NkField.First() then
                    repeat
                        S += Card.NkField.Id.Value();
                    until not Card.NkField.Next();
            'Nk18':
                if Card.Nk18.First() then
                    repeat
                        S += Card.Nk18.Id.Value();
                    until not Card.Nk18.Next();
            'Nk19':
                if Card.Nk19.First() then
                    repeat
                        S += Card.Nk19.Id.Value();
                    until not Card.Nk19.Next();
            'Nk20':
                if Card.Nk20.First() then
                    repeat
                        S += Card.Nk20.Id.Value();
                    until not Card.Nk20.Next();
            'Nk28':
                if Card.Nk28.First() then
                    repeat
                        S += Card.Nk28.Id.Value();
                    until not Card.Nk28.Next();
            'PkField':
                if Card.PkField.First() then
                    repeat
                        S += Card.PkField.Id.Value();
                    until not Card.PkField.Next();
            'Pk18':
                if Card.Pk18.First() then
                    repeat
                        S += Card.Pk18.Id.Value();
                    until not Card.Pk18.Next();
            'Pk19':
                if Card.Pk19.First() then
                    repeat
                        S += Card.Pk19.Id.Value();
                    until not Card.Pk19.Next();
            'Pk20':
                if Card.Pk20.First() then
                    repeat
                        S += Card.Pk20.Id.Value();
                    until not Card.Pk20.Next();
            'Pk28':
                if Card.Pk28.First() then
                    repeat
                        S += Card.Pk28.Id.Value();
                    until not Card.Pk28.Next();
        end;
        Card.Close();
        if S = '' then
            S := '-';
    end;

    local procedure RunRows(ActionName: Text; HostId: Integer) S: Text
    var
        Card: TestPage "DKVL Host Card";
        List: TestPage "DKVL Target List";
        KeyList: TestPage "DKVL Key List";
    begin
        OpenHost(Card, HostId);
        if CopyStr(ActionName, 1, 5) = 'RunNk' then
            List.Trap()
        else
            KeyList.Trap();
        case ActionName of
            'RunNkField':
                Card.RunNkField.Invoke();
            'RunNk18':
                Card.RunNk18.Invoke();
            'RunNk19':
                Card.RunNk19.Invoke();
            'RunNk20':
                Card.RunNk20.Invoke();
            'RunNk28':
                Card.RunNk28.Invoke();
            'RunPkField':
                Card.RunPkField.Invoke();
            'RunPk18':
                Card.RunPk18.Invoke();
            'RunPk19':
                Card.RunPk19.Invoke();
            'RunPk20':
                Card.RunPk20.Invoke();
            'RunPk28':
                Card.RunPk28.Invoke();
        end;
        if CopyStr(ActionName, 1, 5) = 'RunNk' then begin
            S := Rows(List);
            List.Close();
        end else begin
            S := KeyRows(KeyList);
            KeyList.Close();
        end;
        Card.Close();
    end;

    [Test]
    procedure RunPageLink_Field_NoKey()
    begin
        Seed();
        Check('18', RunRows('RunNkField', 1), '10');
        Check('19', RunRows('RunNkField', 2), '20');
        Check('20', RunRows('RunNkField', 3), '20');
        Check('28', RunRows('RunNkField', 4), '20');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageLink_Field_WholePrimaryKey()
    begin
        Seed();
        Check('18', RunRows('RunPkField', 1), '10');
        Check('19', RunRows('RunPkField', 2), '20');
        Check('20', RunRows('RunPkField', 3), '20');
        Check('28', RunRows('RunPkField', 4), '20');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageLink_Const_NoKey()
    begin
        Seed();
        Check('18', RunRows('RunNk18', 1), '10');
        Check('19', RunRows('RunNk19', 1), '20');
        Check('20', RunRows('RunNk20', 1), '20');
        Check('28', RunRows('RunNk28', 1), '20');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageLink_Const_WholePrimaryKey()
    begin
        Seed();
        Check('18', RunRows('RunPk18', 1), '10');
        Check('19', RunRows('RunPk19', 1), '20');
        Check('20', RunRows('RunPk20', 1), '20');
        Check('28', RunRows('RunPk28', 1), '20');
        Observer.Verify();
    end;

    [Test]
    procedure SubPageLink_Field_NoKey()
    begin
        Seed();
        Check('18', PartRows('NkField', 1), '1');
        Check('19', PartRows('NkField', 2), '3');
        Check('20', PartRows('NkField', 3), '4');
        Check('28', PartRows('NkField', 4), '4');
        Observer.Verify();
    end;

    [Test]
    procedure SubPageLink_Field_WholePrimaryKey()
    begin
        Seed();
        Check('18', PartRows('PkField', 1), '1');
        Check('19', PartRows('PkField', 2), '3');
        Check('20', PartRows('PkField', 3), '4');
        Check('28', PartRows('PkField', 4), '-');
        Observer.Verify();
    end;

    [Test]
    procedure SubPageLink_Const_NoKey()
    begin
        Seed();
        Check('18', PartRows('Nk18', 1), '1');
        Check('19', PartRows('Nk19', 1), '3');
        Check('20', PartRows('Nk20', 1), '4');
        Check('28', PartRows('Nk28', 1), '4');
        Observer.Verify();
    end;

    [Test]
    procedure SubPageLink_Const_WholePrimaryKey()
    begin
        Seed();
        Check('18', PartRows('Pk18', 1), '1');
        Check('19', PartRows('Pk19', 1), '3');
        Check('20', PartRows('Pk20', 1), '4');
        Check('28', PartRows('Pk28', 1), '-');
        Observer.Verify();
    end;
}
