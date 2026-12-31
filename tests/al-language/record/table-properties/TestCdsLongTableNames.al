// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-tabletype-property
// Scope: in-scope
// Fixtures used: shared Assert (60021); CDS tables 70340-70346 and 70348, Normal table 70347, permissionset 70300
//                (_fixtures/tables/ALTCdsLongNames.al)
// BC versions: 27.5+
//
// Pins what a test reads as the name of a TableType = CDS table whose name is longer than 30 characters:
// - AllObj and AllObjWithCaption "Object Name", Field.TableName and Key.TableName hold the first 30 characters.
// - "Table Metadata".Name (declared length 30), AllObjWithCaption "Object Caption", "Expanded Permission"."Object Name"
//   (declared length 249) and RecordRef.Name, Caption and Format(RecordId) hold the full text.
// - Without a registered table connection RecordRef.Open fails as for a CRM table, and the virtual tables report the type CRM.
//
// Not measured: "Table Information" (scope OnPrem; a local run with target OnPrem showed no row for a CDS table and the
// full 30-character name for the Normal table); non-ASCII names; a CDS table in another app than the reader; record
// variables of these tables beyond what the RecordRef tests show.

codeunit 70560 "Test Cds Long Table Names"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        TooLongErr: Label 'The length of the string is %1, but it must be less than or equal to 30 characters. Value: %2', Locked = true;
        NoConnectionErr: Label 'Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.', Locked = true;
        LongCaptionTxt: Label 'Caption of fifty characters for the CDS probe tabl', Locked = true;

    [Test]
    procedure AllObjObjectNameIsCutTo30()
    var
        AllObj: Record AllObj;
        Id: Integer;
    begin
        for Id := 70340 to 70347 do begin
            AllObj.Get(AllObj."Object Type"::Table, Id);
            Assert.AreEqual(CopyStr(FullName(Id), 1, 30), AllObj."Object Name", 'Table ' + Format(Id));
            AllObj.Get(AllObj."Object Type"::TableData, Id);
            Assert.AreEqual(CopyStr(FullName(Id), 1, 30), AllObj."Object Name", 'TableData ' + Format(Id));
        end;
    end;

    [Test]
    procedure AllObjWithCaptionNameIsCutCaptionIsNot()
    var
        AllObj: Record AllObjWithCaption;
        Id: Integer;
    begin
        for Id := 70340 to 70346 do begin
            AllObj.Get(AllObj."Object Type"::Table, Id);
            Assert.AreEqual(CopyStr(FullName(Id), 1, 30), AllObj."Object Name", 'name ' + Format(Id));
            Assert.AreEqual(FullCaption(Id), AllObj."Object Caption", 'caption ' + Format(Id));
            Assert.AreEqual('CRM', AllObj."Object Subtype", 'subtype ' + Format(Id));
            AllObj.Get(AllObj."Object Type"::TableData, Id);
            Assert.AreEqual(CopyStr(FullName(Id), 1, 30), AllObj."Object Name", 'TableData name ' + Format(Id));
            Assert.AreEqual(FullCaption(Id), AllObj."Object Caption", 'TableData caption ' + Format(Id));
        end;
    end;

    [Test]
    procedure AllObjObjectNameFilterTakesOnlyTheCutName()
    var
        AllObj: Record AllObj;
        AllObjWithCaption: Record AllObjWithCaption;
        Id: Integer;
    begin
        AllObj.SetRange("Object Name", FullName(70340));
        Assert.AreEqual(2, AllObj.Count(), '30 characters');
        for Id := 70341 to 70346 do begin
            AllObj.Reset();
            AllObj.SetRange("Object Name", CopyStr(FullName(Id), 1, 30));
            Assert.AreEqual(2, AllObj.Count(), 'cut ' + Format(Id));
            AllObj.SetFilter("Object Name", '%1', FullName(Id));
            Assert.AreEqual(0, AllObj.Count(), 'SetFilter full ' + Format(Id));
            asserterror AllObj.SetRange("Object Name", FullName(Id));
            Assert.ExpectedError(StrSubstNo(TooLongErr, StrLen(FullName(Id)), FullName(Id)));
            AllObjWithCaption.SetRange("Object Name", CopyStr(FullName(Id), 1, 30));
            Assert.AreEqual(2, AllObjWithCaption.Count(), 'AllObjWithCaption cut ' + Format(Id));
            AllObjWithCaption.SetFilter("Object Name", '%1', FullName(Id));
            Assert.AreEqual(0, AllObjWithCaption.Count(), 'AllObjWithCaption full ' + Format(Id));
        end;
    end;

    [Test]
    procedure TableMetadataNameAndCaptionAreNotCut()
    var
        Meta: Record "Table Metadata";
        Ref: RecordRef;
        Id: Integer;
    begin
        Ref.Open(Database::"Table Metadata");
        Assert.AreEqual(30, Ref.Field(Meta.FieldNo(Name)).Length, 'declared length of Name');
        for Id := 70340 to 70346 do begin
            Meta.Get(Id);
            Assert.AreEqual(FullName(Id), Meta.Name, 'name ' + Format(Id));
            Assert.AreEqual(FullCaption(Id), Meta.Caption, 'caption ' + Format(Id));
            Assert.AreEqual('CRM', Format(Meta.TableType), 'type ' + Format(Id));
        end;
    end;

    // Name is declared Text[30], so a direct assignment to a Text[30] variable is not checked: the variable takes the full text.
    [Test]
    procedure TableMetadataNameAssignedDirectlyToText30KeepsTheFullText()
    var
        Meta: Record "Table Metadata";
        Short: Text[30];
        Id: Integer;
    begin
        for Id := 70340 to 70346 do begin
            Meta.Get(Id);
            Short := Meta.Name;
            Assert.AreEqual(StrLen(FullName(Id)), StrLen(Short), 'length ' + Format(Id));
            Assert.AreEqual(FullName(Id), Format(Short), 'value ' + Format(Id));
        end;
    end;

    // The same value through an unbounded Text is checked, and so is the longer "Object Caption".
    [Test]
    procedure LongNameThroughATextDoesNotFitText30()
    var
        Meta: Record "Table Metadata";
        AllObj: Record AllObjWithCaption;
        Short: Text[30];
        Long: Text;
        Id: Integer;
    begin
        for Id := 70341 to 70346 do begin
            Meta.Get(Id);
            Long := Meta.Name;
            asserterror Short := CopyStr(Long, 1, MaxStrLen(Short) + 200);
            Assert.ExpectedError(StrSubstNo(TooLongErr, StrLen(FullName(Id)), FullName(Id)));
            AllObj.Get(AllObj."Object Type"::Table, Id);
            asserterror Short := AllObj."Object Caption";
            Assert.ExpectedError(StrSubstNo(TooLongErr, StrLen(FullCaption(Id)), FullCaption(Id)));
        end;
    end;

    [Test]
    procedure TableMetadataNameFilters()
    var
        Meta: Record "Table Metadata";
        Id: Integer;
    begin
        Meta.SetRange(Name, FullName(70340));
        Assert.AreEqual(1, Meta.Count(), '30 characters');
        for Id := 70341 to 70346 do begin
            Meta.Reset();
            Meta.SetFilter(Name, '%1', FullName(Id));
            Assert.AreEqual(1, Meta.Count(), 'SetFilter full ' + Format(Id));
            Meta.SetRange(Name, CopyStr(FullName(Id), 1, 30));
            Assert.AreEqual(0, Meta.Count(), 'cut ' + Format(Id));
            asserterror Meta.SetRange(Name, FullName(Id));
            Assert.ExpectedError(StrSubstNo(TooLongErr, StrLen(FullName(Id)), FullName(Id)));
        end;
    end;

    [Test]
    procedure FieldAndKeyTableNameAreCutTo30()
    var
        Fld: Record Field;
        KeyRec: Record "Key";
        Id: Integer;
    begin
        for Id := 70340 to 70346 do begin
            Fld.Get(Id, 1);
            Assert.AreEqual(CopyStr(FullName(Id), 1, 30), Fld.TableName, 'Field ' + Format(Id));
            KeyRec.SetRange(TableNo, Id);
            KeyRec.FindFirst();
            Assert.AreEqual(CopyStr(FullName(Id), 1, 30), KeyRec.TableName, 'Key ' + Format(Id));
        end;
    end;

    [Test]
    procedure FieldTableNameFilterTakesOnlyTheCutName()
    var
        Fld: Record Field;
        Id: Integer;
    begin
        for Id := 70341 to 70346 do begin
            Fld.Reset();
            Fld.SetRange(TableName, CopyStr(FullName(Id), 1, 30));
            Assert.AreEqual(3, Fld.Count(), 'cut ' + Format(Id));
            Fld.SetFilter(TableName, '%1', FullName(Id));
            Assert.AreEqual(0, Fld.Count(), 'SetFilter full ' + Format(Id));
            asserterror Fld.SetRange(TableName, FullName(Id));
            Assert.ExpectedError(StrSubstNo(TooLongErr, StrLen(FullName(Id)), FullName(Id)));
        end;
    end;

    [Test]
    procedure ExpandedPermissionObjectNameIsNotCut()
    var
        Perm: Record "Expanded Permission";
        Ref: RecordRef;
        Id: Integer;
    begin
        Ref.Open(Database::"Expanded Permission");
        Assert.AreEqual(249, Ref.Field(Perm.FieldNo("Object Name")).Length, 'declared length');
        foreach Id in ListOf(70342, 70346) do begin
            Perm.SetRange("Role ID", 'ALT CDS LONG NAMES');
            Perm.SetRange("Object Type", Perm."Object Type"::"Table Data");
            Perm.SetRange("Object ID", Id);
            Perm.FindFirst();
            Perm.CalcFields("Object Name");
            Assert.AreEqual(FullName(Id), Perm."Object Name", Format(Id));
        end;
    end;

    [Test]
    procedure RecordRefOpenWithoutConnectionFails()
    var
        Id: Integer;
    begin
        for Id := 70340 to 70346 do begin
            ClearLastError();
            asserterror OpenRef(Id);
            Assert.AreEqual(NoConnectionErr, GetLastErrorText(), 'text ' + Format(Id));
            Assert.AreEqual('Argument', GetLastErrorCode(), 'code ' + Format(Id));
        end;
    end;

    [Test]
    procedure RecordRefNameCaptionAndRecordIdAreNotCut()
    var
        Ref: RecordRef;
        Short: Text[30];
        Id: Integer;
    begin
        RegisterTableConnection(TableConnectionType::CRM, 'ALTCDSLONG', '@@test@@');
        SetDefaultTableConnection(TableConnectionType::CRM, 'ALTCDSLONG');
        for Id := 70340 to 70346 do begin
            Ref.Open(Id);
            Assert.AreEqual(FullName(Id), Ref.Name, 'name ' + Format(Id));
            Assert.AreEqual(FullCaption(Id), Ref.Caption, 'caption ' + Format(Id));
            Assert.AreEqual(FullName(Id) + ': {00000000-0000-0000-0000-000000000000}', Format(Ref.RecordId), 'RecordId ' + Format(Id));
            Assert.AreEqual(FullName(Id) + ': {00000000-0000-0000-0000-000000000000}', Format(Ref.RecordId, 0, 9), 'RecordId 9 ' + Format(Id));
            if Id = 70340 then
                Short := Ref.Name
            else begin
                asserterror Short := Ref.Name;
                Assert.ExpectedError(StrSubstNo(TooLongErr, StrLen(FullName(Id)), FullName(Id)));
            end;
            Ref.Close();
        end;
        UnregisterTableConnection(TableConnectionType::CRM, 'ALTCDSLONG');
    end;

    [Test]
    procedure DatabaseConstantIsTheTableId()
    begin
        Assert.AreEqual(70342, Database::"P36 ABCDEFGHIJ KLMNOPQRS TUVWXYZ abc", '36 characters');
        Assert.AreEqual(70346, Database::"P118 ABCDEFGHIJ KLMNOPQRS TUVWXYZ abcdefghij klmnopqrs tuvwxyz 0123456789 ABCDEFGHIJ KLMNOPQRS TUVWXYZ abcdefghij klmn", '118 characters');
    end;

    [Test]
    procedure ShortNamedCdsTableIsOfTypeCrm()
    var
        Meta: Record "Table Metadata";
        AllObj: Record AllObjWithCaption;
    begin
        Meta.Get(70348);
        Assert.AreEqual(70348, Meta.ID, 'ID');
        Assert.AreEqual('Short VTL Cds', Meta.Name, 'name');
        Assert.AreEqual('Short VTL Cds', Meta.Caption, 'caption');
        Assert.AreEqual('CRM', Format(Meta.TableType), 'type');
        AllObj.Get(AllObj."Object Type"::Table, 70348);
        Assert.AreEqual('Short VTL Cds', AllObj."Object Name", 'AllObjWithCaption name');
        Assert.AreEqual('Short VTL Cds', AllObj."Object Caption", 'AllObjWithCaption caption');
        Assert.AreEqual('CRM', AllObj."Object Subtype", 'subtype');
    end;

    [Test]
    procedure TableTypeFilterTakesACdsTableAsCrmNotNormal()
    var
        Meta: Record "Table Metadata";
        Id: Integer;
    begin
        // 70340-70346 and 70348 are CDS, 70347 is Normal.
        Meta.SetRange(ID, 70340, 70348);
        Assert.AreEqual(9, Meta.Count(), 'all');
        Meta.SetRange(TableType, Meta.TableType::Normal);
        Assert.AreEqual(1, Meta.Count(), 'Normal');
        Meta.SetRange(TableType, Meta.TableType::CRM);
        Assert.AreEqual(8, Meta.Count(), 'CRM');
        Meta.SetFilter(TableType, '<>%1', Meta.TableType::CRM);
        Assert.AreEqual(1, Meta.Count(), 'not CRM');

        for Id := 70340 to 70348 do
            if Id <> 70347 then begin
                Meta.Reset();
                Meta.SetRange(ID, Id);
                Meta.SetRange(TableType, Meta.TableType::Normal);
                Assert.AreEqual(0, Meta.Count(), 'Normal ' + Format(Id));
                Meta.SetRange(TableType, Meta.TableType::CRM);
                Assert.AreEqual(1, Meta.Count(), 'CRM ' + Format(Id));
            end;
    end;

    local procedure OpenRef(Id: Integer)
    var
        Ref: RecordRef;
    begin
        Ref.Open(Id);
    end;

    local procedure ListOf(First: Integer; Second: Integer) Result: List of [Integer]
    begin
        Result.Add(First);
        Result.Add(Second);
    end;

    local procedure FullCaption(Id: Integer): Text
    begin
        if Id = 70343 then
            exit(LongCaptionTxt);
        exit(FullName(Id));
    end;

    local procedure FullName(Id: Integer): Text
    begin
        case Id of
            70340:
                exit('P30 ABCDEFGHIJ KLMNOPQRS TUVWX');
            70341:
                exit('P31 ABCDEFGHIJ KLMNOPQRS TUVWXY');
            70342:
                exit('P36 ABCDEFGHIJ KLMNOPQRS TUVWXYZ abc');
            70343:
                exit('C36 ABCDEFGHIJ KLMNOPQRS TUVWXYZ abc');
            70344:
                exit('P100 ABCDEFGHIJ KLMNOPQRS TUVWXYZ abcdefghij klmnopqrs tuvwxyz 0123456789 ABCDEFGHIJ KLMNOPQRS TUVWX');
            70345:
                exit('P101 ABCDEFGHIJ KLMNOPQRS TUVWXYZ abcdefghij klmnopqrs tuvwxyz 0123456789 ABCDEFGHIJ KLMNOPQRS TUVWXY');
            70346:
                exit('P118 ABCDEFGHIJ KLMNOPQRS TUVWXYZ abcdefghij klmnopqrs tuvwxyz 0123456789 ABCDEFGHIJ KLMNOPQRS TUVWXYZ abcdefghij klmn');
            70347:
                exit('N30 ABCDEFGHIJ KLMNOPQRS TUVWX');
        end;
    end;
}
