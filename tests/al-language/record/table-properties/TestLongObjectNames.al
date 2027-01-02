// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/diagnostics/diagnostic-al659
// Scope: in-scope
// Fixtures used: shared Assert (60021); objects of _fixtures/tables/ALTLongObjectNames.al
// BC versions: 27.5+
//
// Pins what AllObj and AllObjWithCaption hold for an enum, enumextension or permissionsetextension whose name is longer than 30
// characters. "Object Name" is the first 30 characters on every version. "Object Caption" is also the first 30 characters on
// BC 27 and BC 28, and the full name from BC 29 on. It is never the Caption that the enum declares.
// Two enums with the same first 30 characters are two rows with the same "Object Name"; from BC 29 on their captions differ.
// A controladdin has no row. An interface has no row on BC 27 and BC 28. From BC 29 on it has one row of type Interface in both
// tables, with the name cut and the caption full, as for an enum. The object id of that row is a number that the platform gives.
// CDS tables, the other kind with a long name, are in TestCdsLongTableNames.al: there "Object Caption" is not cut on any version.
//
// An enum, enumextension or permissionsetextension of another app than the reader is held the same way.
//
// Not measured here: a Caption on a short enum name; non-ASCII names; how the platform makes the object id of an interface row.

codeunit 70561 "Test Long Object Names"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        TooLongErr: Label 'The length of the string is %1, but it must be less than or equal to 30 characters. Value: %2', Locked = true;

    [Test]
    procedure AllObjNameAndCaptionAreCutTo30()
    var
        AllObj: Record AllObj;
    begin
        VerifyRow(AllObj."Object Type"::Enum, 70348, 'VTL30 ABCDEFGHIJ KLMNOPQRSTUVW', '');
        VerifyRow(AllObj."Object Type"::Enum, 70349, 'VTL31 ABCDEFGHIJ KLMNOPQRSTUVWX', '');
        VerifyRow(AllObj."Object Type"::Enum, 70352, 'VTLC ABCDEFGHIJ KLMNOPQRSTUVWXYZ abc', '');
        VerifyRow(AllObj."Object Type"::Enum, 70353, Name99(), '');
        VerifyRow(AllObj."Object Type"::EnumExtension, 70348, 'VTLX ABCDEFGHIJ KLMNOPQRSTUVWXYZ abc', '70354');
        VerifyRow(AllObj."Object Type"::PermissionSetExtension, 70349, 'VTLP ABCDEFGHIJ KLMNOPQRSTUVWXYZ abc', '70348');
    end;

    [Test]
    procedure NameFilterTakesOnlyTheCutName()
    begin
        VerifyFilters('VTL31 ABCDEFGHIJ KLMNOPQRSTUVWX');
        VerifyFilters('VTLC ABCDEFGHIJ KLMNOPQRSTUVWXYZ abc');
        VerifyFilters(Name99());
        VerifyFilters('VTLX ABCDEFGHIJ KLMNOPQRSTUVWXYZ abc');
        VerifyFilters('VTLP ABCDEFGHIJ KLMNOPQRSTUVWXYZ abc');
    end;

    [Test]
    procedure NameFilterOfExactly30CharactersTakesTheName()
    var
        AllObj: Record AllObj;
    begin
        AllObj.SetRange("Object Name", 'VTL30 ABCDEFGHIJ KLMNOPQRSTUVW');
        Assert.AreEqual(1, AllObj.Count(), 'SetRange');
        AllObj.SetFilter("Object Name", '%1', 'VTL30 ABCDEFGHIJ KLMNOPQRSTUVW');
        Assert.AreEqual(1, AllObj.Count(), 'SetFilter');
    end;

    [Test]
    procedure TwoEnumsWithTheSameFirst30CharactersAreTwoEqualNames()
    var
        AllObj: Record AllObj;
        One: Record AllObjWithCaption;
        Two: Record AllObjWithCaption;
        Cut: Text;
    begin
        Cut := CopyStr('VTLS Shared Prefix ABCDEFGHIJ K One', 1, 30);
        One.Get(One."Object Type"::Enum, 70350);
        Two.Get(Two."Object Type"::Enum, 70351);
        Assert.AreEqual(Cut, One."Object Name", 'first name');
        Assert.AreEqual(Cut, Two."Object Name", 'second name');
#if BC29PLUS
        Assert.AreEqual('VTLS Shared Prefix ABCDEFGHIJ K One', One."Object Caption", 'first caption');
        Assert.AreEqual('VTLS Shared Prefix ABCDEFGHIJ K Two', Two."Object Caption", 'second caption');
#else
        Assert.AreEqual(Cut, One."Object Caption", 'first caption');
        Assert.AreEqual(Cut, Two."Object Caption", 'second caption');
#endif

        AllObj.SetRange("Object Name", Cut);
        Assert.AreEqual(2, AllObj.Count(), 'cut name');
        AllObj.SetFilter("Object Name", '%1', 'VTLS Shared Prefix ABCDEFGHIJ K One');
        Assert.AreEqual(0, AllObj.Count(), 'full name');
        AllObj.SetFilter("Object Name", 'VTLS Shared Prefix*');
        Assert.AreEqual(2, AllObj.Count(), 'wildcard');
    end;

    [Test]
    procedure ControlAddInAndInterfaceHaveNoRow()
    var
        AllObj: Record AllObj;
        AllObjWithCaption: Record AllObjWithCaption;
    begin
        AllObj.SetFilter("Object Name", 'VTLA ABCDEFGHIJ*');
        Assert.AreEqual(0, AllObj.Count(), 'controladdin AllObj');
        AllObjWithCaption.SetFilter("Object Name", 'VTLA ABCDEFGHIJ*');
        Assert.AreEqual(0, AllObjWithCaption.Count(), 'controladdin AllObjWithCaption');

        AllObj.SetFilter("Object Name", 'VTLI ABCDEFGHIJ*');
        AllObjWithCaption.SetFilter("Object Name", 'VTLI ABCDEFGHIJ*');
#if BC29PLUS
        Assert.AreEqual(1, AllObj.Count(), 'interface AllObj');
        Assert.AreEqual(1, AllObjWithCaption.Count(), 'interface AllObjWithCaption');
        AllObj.FindFirst();
        Assert.AreEqual(28, AllObj."Object Type", 'interface type number');
        Assert.AreEqual('Interface', Format(AllObj."Object Type"), 'interface type text');
        VerifyRow(AllObj."Object Type"::Interface, AllObj."Object ID", 'VTLI ABCDEFGHIJ KLMNOPQRSTUVWXYZ abc', '');
        VerifyFilters('VTLI ABCDEFGHIJ KLMNOPQRSTUVWXYZ abc');
#else
        Assert.AreEqual(0, AllObj.Count(), 'interface AllObj');
        Assert.AreEqual(0, AllObjWithCaption.Count(), 'interface AllObjWithCaption');
#endif
    end;

    [Test]
    procedure ObjectsOfAnotherAppAreHeldTheSameWay()
    var
        AllObj: Record AllObj;
    begin
        // Base Application, System Application, then AL Language Coverage Tests Support.
        VerifyOtherApp(AllObj."Object Type"::Enum, 1022, 'Job Planning Line Invoice Document Type');
        VerifyOtherApp(AllObj."Object Type"::Enum, 1993, 'Checklist Completion Requirements');
        VerifyOtherApp(AllObj."Object Type"::Enum, 60950, 'LNOA Enum ABCDEFGHIJ KLMNOPQRSTUVWXYZ');
        VerifyOtherApp(AllObj."Object Type"::EnumExtension, 60951, 'LNOA Ext ABCDEFGHIJ KLMNOPQRSTUVWXYZ');
        VerifyOtherApp(AllObj."Object Type"::PermissionSetExtension, 60952, 'LNOA SetExt ABCDEFGHIJ KLMNOPQRSTUVWXYZ');
    end;

    local procedure VerifyOtherApp(ObjectType: Integer; Id: Integer; FullName: Text)
    var
        AllObj: Record AllObj;
        WithCaption: Record AllObjWithCaption;
        Expected: Text;
    begin
#if BC29PLUS
        Expected := FullName;
#else
        Expected := CopyStr(FullName, 1, 30);
#endif
        AllObj.Get(ObjectType, Id);
        Assert.AreEqual(CopyStr(FullName, 1, 30), AllObj."Object Name", 'AllObj name ' + FullName);
        WithCaption.Get(ObjectType, Id);
        Assert.AreEqual(CopyStr(FullName, 1, 30), WithCaption."Object Name", 'name ' + FullName);
        Assert.AreEqual(Expected, WithCaption."Object Caption", 'caption ' + FullName);

        WithCaption.SetRange("Object Type", ObjectType);
        WithCaption.SetRange("Object Caption", Expected);
        Assert.AreEqual(1, WithCaption.Count(), 'caption filter ' + FullName);
    end;

    local procedure VerifyRow(ObjectType: Integer; Id: Integer; FullName: Text; Subtype: Text)
    var
        AllObj: Record AllObj;
        WithCaption: Record AllObjWithCaption;
    begin
        AllObj.Get(ObjectType, Id);
        Assert.AreEqual(CopyStr(FullName, 1, 30), AllObj."Object Name", 'AllObj name ' + FullName);
        WithCaption.Get(ObjectType, Id);
        Assert.AreEqual(CopyStr(FullName, 1, 30), WithCaption."Object Name", 'name ' + FullName);
#if BC29PLUS
        Assert.AreEqual(FullName, WithCaption."Object Caption", 'caption ' + FullName);
#else
        Assert.AreEqual(CopyStr(FullName, 1, 30), WithCaption."Object Caption", 'caption ' + FullName);
#endif
        Assert.AreEqual(Subtype, WithCaption."Object Subtype", 'subtype ' + FullName);
    end;

    local procedure VerifyFilters(FullName: Text)
    var
        AllObj: Record AllObj;
        WithCaption: Record AllObjWithCaption;
        Cut: Text;
    begin
        Cut := CopyStr(FullName, 1, 30);
        AllObj.SetRange("Object Name", Cut);
        Assert.AreEqual(1, AllObj.Count(), 'AllObj cut ' + FullName);
        AllObj.SetFilter("Object Name", '%1', FullName);
        Assert.AreEqual(0, AllObj.Count(), 'AllObj full ' + FullName);
        AllObj.SetFilter("Object Name", CopyStr(FullName, 1, 20) + '*');
        Assert.AreEqual(1, AllObj.Count(), 'AllObj head wildcard ' + FullName);
        AllObj.SetFilter("Object Name", CopyStr(FullName, 1, 20) + '*' + CopyStr(FullName, StrLen(FullName)));
        Assert.AreEqual(0, AllObj.Count(), 'AllObj wildcard past 30 ' + FullName);
        asserterror AllObj.SetRange("Object Name", FullName);
        Assert.ExpectedError(StrSubstNo(TooLongErr, StrLen(FullName), FullName));

        WithCaption.SetRange("Object Name", Cut);
        Assert.AreEqual(1, WithCaption.Count(), 'name cut ' + FullName);
        WithCaption.SetFilter("Object Name", '%1', FullName);
        Assert.AreEqual(0, WithCaption.Count(), 'name full ' + FullName);
        WithCaption.Reset();
#if BC29PLUS
        WithCaption.SetRange("Object Caption", Cut);
        Assert.AreEqual(0, WithCaption.Count(), 'caption cut ' + FullName);
        WithCaption.SetRange("Object Caption", FullName);
        Assert.AreEqual(1, WithCaption.Count(), 'caption full ' + FullName);
#else
        WithCaption.SetRange("Object Caption", Cut);
        Assert.AreEqual(1, WithCaption.Count(), 'caption cut ' + FullName);
        WithCaption.SetRange("Object Caption", FullName);
        Assert.AreEqual(0, WithCaption.Count(), 'caption full ' + FullName);
#endif
    end;

    local procedure Name99(): Text
    begin
        exit('VTL99 ABCDEFGHIJ KLMNOPQRS TUVWXYZ abcdefghij klmnopqrs tuvwxyz 0123456789 ABCDEFGHIJ KLMNOPQRS TU');
    end;
}
