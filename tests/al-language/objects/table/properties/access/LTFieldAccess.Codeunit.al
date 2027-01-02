// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-access-property
// Scope: in-scope (reads the platform virtual table Field). Fixtures: LTFieldAccessTables.al.
// Probe: written against a local BC 28.5 and 29.0.
//
// What the tests pin about the columns Access and IsAllowedInCustomizations of table Field:
//   - Access follows the field's own Access property: Public 0, Internal 1, Protected 2,
//     Local 3. A field without the property and a system field are Public, also in a table
//     with Access = Internal.
//   - IsAllowedInCustomizations is false only for AllowInCustomizations = Never.
codeunit 71565 "LT Field Access Tests"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";

    local procedure One(Label: Text; TableNo: Integer; FieldNo: Integer)
    var
        Fld: Record Field;
    begin
        Fld.Get(TableNo, FieldNo);
        Observer.Observe(Label,
            StrSubstNo('%1/%2/%3', Format(Fld.Access, 0, 9), Format(Fld.Access), Format(Fld.IsAllowedInCustomizations, 0, 9)));
    end;

    [Test]
    procedure Field_AccessOfEachDeclaredValue()
    begin
        One('no property', Database::"PkC Tab", 1);
        One('local', Database::"PkC Tab", 2);
        One('internal', Database::"PkC Tab", 3);
        One('protected', Database::"PkC Tab", 4);
        One('public', Database::"PkC Tab", 5);
        Observer.Expect('no property', '0/Public/true');
        Observer.Expect('local', '3/Local/true');
        Observer.Expect('internal', '1/Internal/true');
        Observer.Expect('protected', '2/Protected/true');
        Observer.Expect('public', '0/Public/true');
        Observer.Verify();
    end;

    [Test]
    procedure Field_AccessOfFlowFieldsObsoleteAndDisabledFields()
    begin
        One('flowfield', Database::"PkC Tab", 6);
        One('flowfilter', Database::"PkC Tab", 7);
        One('obsolete pending', Database::"PkC Tab", 8);
        One('obsolete removed', Database::"PkC Tab", 9);
        One('disabled', Database::"PkC Tab", 10);
        Observer.Expect('flowfield', '3/Local/true');
        Observer.Expect('flowfilter', '1/Internal/true');
        Observer.Expect('obsolete pending', '1/Internal/true');
        Observer.Expect('obsolete removed', '3/Local/true');
        Observer.Expect('disabled', '2/Protected/true');
        Observer.Verify();
    end;

    [Test]
    procedure Field_IsAllowedInCustomizationsIsFalseOnlyForNever()
    begin
        One('never', Database::"PkC Tab", 11);
        One('read only', Database::"PkC Tab", 12);
        One('read write', Database::"PkC Tab", 13);
        One('to be classified', Database::"PkC Tab", 14);
        One('local, read write', Database::"PkC Tab", 15);
        Observer.Expect('never', '0/Public/false');
        Observer.Expect('read only', '0/Public/true');
        Observer.Expect('read write', '0/Public/true');
        Observer.Expect('to be classified', '0/Public/true');
        Observer.Expect('local, read write', '3/Local/true');
        Observer.Verify();
    end;

    [Test]
    procedure Field_SystemFieldsArePublic()
    var
        No: Integer;
    begin
        for No := 2000000000 to 2000000004 do
            One(Format(No, 0, 9), Database::"PkC Tab", No);
        One('internal table', Database::"PkC Internal Tab", 2000000000);
        Observer.Expect('2000000000', '0/Public/true');
        Observer.Expect('2000000001', '0/Public/true');
        Observer.Expect('2000000002', '0/Public/true');
        Observer.Expect('2000000003', '0/Public/true');
        Observer.Expect('2000000004', '0/Public/true');
        Observer.Expect('internal table', '0/Public/true');
        Observer.Verify();
    end;

    [Test]
    procedure Field_AccessOfTableExtensionFields()
    begin
        One('no property', Database::"PkC Tab", 71412);
        One('local', Database::"PkC Tab", 71413);
        One('internal', Database::"PkC Tab", 71414);
        One('protected', Database::"PkC Tab", 71415);
        One('public', Database::"PkC Tab", 71416);
        Observer.Expect('no property', '0/Public/true');
        Observer.Expect('local', '3/Local/true');
        Observer.Expect('internal', '1/Internal/true');
        Observer.Expect('protected', '2/Protected/true');
        Observer.Expect('public', '0/Public/true');
        Observer.Verify();
    end;

    [Test]
    procedure Field_InternalTableDoesNotChangeTheAccessOfItsFields()
    var
        No: Integer;
    begin
        for No := 1 to 5 do
            One(Format(No), Database::"PkC Internal Tab", No);
        Observer.Expect('1', '0/Public/true');
        Observer.Expect('2', '0/Public/true');
        Observer.Expect('3', '0/Public/true');
        Observer.Expect('4', '1/Internal/true');
        Observer.Expect('5', '3/Local/true');
        Observer.Verify();
    end;

    [Test]
    procedure Field_BaseApplicationFieldsWithoutThePropertyArePublic()
    begin
        One('customer 1', Database::Customer, 1);
        One('customer 2', Database::Customer, 2);
        One('customer 59', Database::Customer, 59);
        One('customer system id', Database::Customer, 2000000000);
        One('item 1', Database::Item, 1);
        One('sales header 1', Database::"Sales Header", 1);
        Observer.Expect('customer 1', '0/Public/true');
        Observer.Expect('customer 2', '0/Public/true');
        Observer.Expect('customer 59', '0/Public/true');
        Observer.Expect('customer system id', '0/Public/true');
        Observer.Expect('item 1', '0/Public/true');
        Observer.Expect('sales header 1', '0/Public/true');
        Observer.Verify();
    end;

    local procedure Matching(Wanted: Option) Result: Text
    var
        Fld: Record Field;
    begin
        Fld.SetRange(TableNo, Database::"PkC Tab");
        Fld.SetFilter("No.", '<%1', 2000000000);
        Fld.SetRange(Access, Wanted);
        if Fld.FindSet() then
            repeat
                Result += Format(Fld."No.", 0, 9) + ' ';
            until Fld.Next() = 0;
    end;

    [Test]
    procedure Field_SetRangeOnAccess()
    var
        Fld: Record Field;
    begin
        Observer.Observe('public', Matching(Fld.Access::Public));
        Observer.Observe('internal', Matching(Fld.Access::Internal));
        Observer.Observe('protected', Matching(Fld.Access::Protected));
        Observer.Observe('local', Matching(Fld.Access::Local));
        Observer.Expect('public', '1 5 11 12 13 14 71412 71416 ');
        Observer.Expect('internal', '3 7 8 71414 ');
        Observer.Expect('protected', '4 10 71415 ');
        Observer.Expect('local', '2 6 9 15 71413 ');
        Observer.Verify();
    end;

    [Test]
    procedure Field_SetFilterOnAccessAndIsAllowedInCustomizations()
    var
        Fld: Record Field;
    begin
        Fld.SetRange(TableNo, Database::"PkC Tab");
        Fld.SetFilter(Access, '<>%1', Fld.Access::Public);
        Observer.Observe('not public', Format(Fld.Count()));
        Fld.SetFilter(Access, 'Local|Internal');
        Observer.Observe('local or internal', Format(Fld.Count()));
        Observer.Observe('getfilter', Fld.GetFilter(Access));
        Fld.SetFilter(Access, '3');
        Observer.Observe('filter 3', Format(Fld.Count()));
        Fld.SetRange(Access);
        Fld.SetRange(IsAllowedInCustomizations, false);
        Observer.Observe('not customizable', Format(Fld.Count()));
        Observer.Expect('not public', '12');
        Observer.Expect('local or internal', '9');
        Observer.Expect('getfilter', 'Local|Internal');
        Observer.Expect('filter 3', '5');
        Observer.Expect('not customizable', '1');
        Observer.Verify();
    end;

    [Test]
    procedure Field_ColumnsReadThroughFieldRef()
    var
        Ref: RecordRef;
        FRef: FieldRef;
        No: Integer;
    begin
        Ref.Open(Database::Field);
        for No := 63 to 64 do begin
            FRef := Ref.Field(No);
            Observer.Observe(StrSubstNo('meta %1', No), StrSubstNo('%1/%2/%3/%4/%5', FRef.Name(), FRef.Caption(), FRef.Type(), FRef.Class(), FRef.Length()));
        end;
        FRef := Ref.Field(63);
        Observer.Observe('members', FRef.OptionMembers());
        Observer.Observe('captions', FRef.OptionCaption());
        FRef := Ref.Field(1);
        FRef.SetRange(Database::"PkC Tab");
        FRef := Ref.Field(2);
        FRef.SetRange(2);
        Ref.FindFirst();
        Observer.Observe('value 63', Format(Ref.Field(63).Value()));
        Observer.Observe('value 63 9', Format(Ref.Field(63).Value(), 0, 9));
        Observer.Observe('value 64', Format(Ref.Field(64).Value()));
        Observer.Expect('meta 63', 'Access/Access/Option/Normal/4');
        Observer.Expect('meta 64', 'IsAllowedInCustomizations/IsAllowedInCustomizations/Boolean/Normal/4');
        Observer.Expect('members', 'Public,Internal,Protected,Local');
        Observer.Expect('captions', 'Public,Internal,Protected,Local');
        Observer.Expect('value 63', 'Local');
        Observer.Expect('value 63 9', '3');
        Observer.Expect('value 64', 'Yes');
        Observer.Verify();
    end;
}
