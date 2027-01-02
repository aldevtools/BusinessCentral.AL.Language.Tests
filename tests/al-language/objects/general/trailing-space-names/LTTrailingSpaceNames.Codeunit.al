// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-programming-in-al
// Scope: in-scope. Fixtures: LTTrailingSpaceObjects.al.
// Probe: written against a local BC 28.5 and 29.0.
//
// What the tests pin about object names that end with a space:
//   - AllObj, AllObjWithCaption and the metadata tables keep the trailing spaces (also two),
//     the leading space and the double inner space, and filters on the name find the object.
//   - A permission set is listed in AllObj with its name in upper case, trailing space kept.
//   - "Role ID" drops the trailing space. The "Name" of a set without a caption keeps it.
//   - Format of a RecordId puts such a table name in quotes.
codeunit 71564 "LT Trailing Space Names"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Q(Value: Text): Text
    begin
        exit('<' + Value + '>' + Format(StrLen(Value)));
    end;

    local procedure Obj(Label: Text; Type: Option; Id: Integer)
    var
        AllObj: Record AllObj;
    begin
        AllObj.Get(Type, Id);
        Observer.Observe(Label, Q(AllObj."Object Name"));
    end;

    local procedure Cap(Label: Text; Type: Option; Id: Integer)
    var
        AllCap: Record AllObjWithCaption;
    begin
        AllCap.Get(Type, Id);
        Observer.Observe(Label, Q(AllCap."Object Name") + ' ' + Q(AllCap."Object Caption"));
    end;

    [Test]
    procedure AllObj_KeepsTheTrailingSpaceOfEachObjectType()
    var
        AllObj: Record AllObj;
    begin
        Obj('table', AllObj."Object Type"::Table, Database::"PkB Tab ");
        Obj('page', AllObj."Object Type"::Page, Page::"PkB Page ");
        Obj('codeunit', AllObj."Object Type"::Codeunit, Codeunit::"PkB Cu ");
        Obj('report', AllObj."Object Type"::Report, Report::"PkB Rep ");
        Obj('query', AllObj."Object Type"::Query, Query::"PkB Query ");
        Obj('xmlport', AllObj."Object Type"::XMLport, XmlPort::"PkB Xml ");
        Obj('enum', AllObj."Object Type"::Enum, 71558);
        Observer.Expect('table', '<PkB Tab >8');
        Observer.Expect('page', '<PkB Page >9');
        Observer.Expect('codeunit', '<PkB Cu >7');
        Observer.Expect('report', '<PkB Rep >8');
        Observer.Expect('query', '<PkB Query >10');
        Observer.Expect('xmlport', '<PkB Xml >8');
        Observer.Expect('enum', '<PkB Enum >9');
        Observer.Verify();
    end;

    [Test]
    procedure AllObjWithCaption_NameAndCaptionKeepTheTrailingSpace()
    var
        AllObj: Record AllObj;
    begin
        Cap('table', AllObj."Object Type"::Table, Database::"PkB Tab ");
        Cap('page', AllObj."Object Type"::Page, Page::"PkB Page ");
        Cap('codeunit', AllObj."Object Type"::Codeunit, Codeunit::"PkB Cu ");
        Cap('report', AllObj."Object Type"::Report, Report::"PkB Rep ");
        Cap('query', AllObj."Object Type"::Query, Query::"PkB Query ");
        Cap('xmlport', AllObj."Object Type"::XMLport, XmlPort::"PkB Xml ");
        Cap('enum', AllObj."Object Type"::Enum, 71558);
        Observer.Expect('table', '<PkB Tab >8 <PkB Tab >8');
        Observer.Expect('page', '<PkB Page >9 <PkB Page >9');
        Observer.Expect('codeunit', '<PkB Cu >7 <PkB Cu >7');
        Observer.Expect('report', '<PkB Rep >8 <PkB Rep >8');
        Observer.Expect('query', '<PkB Query >10 <PkB Query >10');
        Observer.Expect('xmlport', '<PkB Xml >8 <PkB Xml >8');
        Observer.Expect('enum', '<PkB Enum >9 <PkB Enum >9');
        Observer.Verify();
    end;

    [Test]
    procedure AllObj_KeepsTwoTrailingLeadingAndInnerSpaces()
    var
        AllObj: Record AllObj;
    begin
        Obj('two trailing', AllObj."Object Type"::Codeunit, Codeunit::"PkB Two  ");
        Obj('leading', AllObj."Object Type"::Codeunit, Codeunit::" PkB Lead");
        Obj('inner', AllObj."Object Type"::Codeunit, Codeunit::"PkB  Inner");
        Cap('two trailing cap', AllObj."Object Type"::Codeunit, Codeunit::"PkB Two  ");
        Cap('leading cap', AllObj."Object Type"::Codeunit, Codeunit::" PkB Lead");
        Cap('inner cap', AllObj."Object Type"::Codeunit, Codeunit::"PkB  Inner");
        Observer.Expect('two trailing', '<PkB Two  >9');
        Observer.Expect('leading', '< PkB Lead>9');
        Observer.Expect('inner', '<PkB  Inner>10');
        Observer.Expect('two trailing cap', '<PkB Two  >9 <PkB Two  >9');
        Observer.Expect('leading cap', '< PkB Lead>9 < PkB Lead>9');
        Observer.Expect('inner cap', '<PkB  Inner>10 <PkB  Inner>10');
        Observer.Verify();
    end;

    [Test]
    procedure AllObj_PermissionSetNameIsUpperCaseWithTheTrailingSpace()
    var
        AllObj: Record AllObj;
    begin
        Obj('name', AllObj."Object Type"::PermissionSet, 71558);
        Cap('name and caption', AllObj."Object Type"::PermissionSet, 71558);
        Observer.Expect('name', '<PKB SET >8');
        Observer.Expect('name and caption', '<PKB SET >8 <PKB SET >8');
        Observer.Verify();
    end;

    [Test]
    procedure AllObj_NameRangeAndFilterFindTheName()
    var
        AllObj: Record AllObj;
    begin
        AllObj.SetRange("Object Type", AllObj."Object Type"::Codeunit);
        AllObj.SetFilter("Object ID", '%1|%2|%3|%4', Codeunit::"PkB Cu ", Codeunit::"PkB Two  ", Codeunit::" PkB Lead", Codeunit::"PkB  Inner");
        AllObj.SetRange("Object Name", 'PkB Cu ');
        Observer.Observe('range with space', Format(AllObj.Count()));
        AllObj.SetRange("Object Name", 'PkB Cu');
        Observer.Observe('range without space', Format(AllObj.Count()));
        AllObj.SetFilter("Object Name", 'PkB Cu ');
        Observer.Observe('filter with space', Format(AllObj.Count()));
        AllObj.SetFilter("Object Name", 'PkB Cu');
        Observer.Observe('filter without space', Format(AllObj.Count()));
        Observer.Expect('range with space', '1');
        Observer.Expect('range without space', '1');
        Observer.Expect('filter with space', '1');
        Observer.Expect('filter without space', '1');
        Observer.Verify();
    end;

    local procedure Expanded(Role: Text)
    var
        Perm: Record "Expanded Permission";
        Result: Text;
        App: ModuleInfo;
    begin
        NavApp.GetCurrentModuleInfo(App);
        Perm.SetRange("App ID", App.Id());
        Perm.SetRange("Role ID", CopyStr(Role, 1, 20));
        if Perm.FindSet() then
            repeat
                Result += StrSubstNo('[%1;%2;r=%3;x=%4;%5]', Perm."Object Type", Perm."Object ID", Perm."Read Permission", Perm."Execute Permission", Q(Perm."Role ID"));
            until Perm.Next() = 0;
        Observer.Observe(Role, Result);
    end;

    local procedure ExpectedRows(RoleShown: Text): Text
    begin
        exit(
            '[Table Data;71558;r=Yes;x= ;' + RoleShown + ']' +
            '[Table;71558;r= ;x=Yes;' + RoleShown + ']' +
            '[Report;71558;r= ;x=Yes;' + RoleShown + ']' +
            '[Codeunit;71558;r= ;x=Yes;' + RoleShown + ']' +
            '[Codeunit;71559;r= ;x=Yes;' + RoleShown + ']' +
            '[Codeunit;71560;r= ;x=Yes;' + RoleShown + ']' +
            '[Codeunit;71561;r= ;x=Yes;' + RoleShown + ']' +
            '[XMLport;71558;r= ;x=Yes;' + RoleShown + ']' +
            '[Page;71558;r= ;x=Yes;' + RoleShown + ']' +
            '[Query;71558;r= ;x=Yes;' + RoleShown + ']');
    end;

    [Test]
    procedure ExpandedPermission_RowsOfTheSetUnderTheRoleIdWithoutTheSpace()
    begin
        Expanded('PKB SET');
        Expanded('PKB SET ');
        Observer.Expect('PKB SET', ExpectedRows('<PKB SET>7'));
        Observer.Expect('PKB SET ', ExpectedRows('<PKB SET>7'));
        Observer.Verify();
    end;

    [Test]
    procedure ExpandedPermission_IncludingSetGetsTheRows()
    begin
        Expanded('PKB INCL');
        Observer.Expect('PKB INCL', ExpectedRows('<PKB INCL>8'));
        Observer.Verify();
    end;

    [Test]
    procedure MetadataPermission_DeclaredRowsOfTheSet()
    var
        Perm: Record "Metadata Permission";
        Result: Text;
        App: ModuleInfo;
    begin
        NavApp.GetCurrentModuleInfo(App);
        Perm.SetRange("App ID", App.Id());
        Perm.SetRange("Role ID", 'PKB SET');
        if Perm.FindSet() then
            repeat
                Result += StrSubstNo('[%1;%2;r=%3;x=%4;%5]', Perm."Object Type", Perm."Object ID", Perm."Read Permission", Perm."Execute Permission", Q(Perm."Role ID"));
            until Perm.Next() = 0;
        Observer.Observe('set', Result);
        Perm.SetRange("Role ID", 'PKB INCL');
        Observer.Observe('including set', Format(Perm.Count()));
        Observer.Expect('set', ExpectedRows('<PKB SET>7'));
        Observer.Expect('including set', '0');
        Observer.Verify();
    end;

    [Test]
    procedure MetadataPermissionSet_RoleIdDropsTheSpaceNameKeepsIt()
    var
        Sets: Record "Metadata Permission Set";
        App: ModuleInfo;
    begin
        NavApp.GetCurrentModuleInfo(App);
        Sets.SetRange("App ID", App.Id());
        Sets.SetFilter("Role ID", 'PKB*');
        if Sets.FindSet() then
            repeat
                Observer.Observe('set', Q(Sets."Role ID") + ' ' + Q(Sets.Name));
            until Sets.Next() = 0;
        Observer.Expect('set', '<PKB INCL>8 <PKB INCL>8');
        Observer.Expect('set', '<PKB SET>7 <PKB SET >8');
        Observer.Verify();
    end;

    [Test]
    procedure ObjectsWithTrailingSpaceRunAndSubscribe()
    var
        Tab: Record "PkB Tab ";
        State: Codeunit "PkB State";
        Cu: Codeunit "PkB Cu ";
    begin
        State.Reset();
        Codeunit.Run(Codeunit::"PkB Cu ");
        Observer.Observe('run', Format(State.Has('ran'), 0, 9));
        Cu.Fire();
        Observer.Observe('codeunit subscriber', Format(State.Has('fired'), 0, 9));
        Tab."No." := 'A';
        Tab.Insert();
        Observer.Observe('table subscriber', Format(State.Has('inserted'), 0, 9));
        Observer.Expect('run', 'true');
        Observer.Expect('codeunit subscriber', 'true');
        Observer.Expect('table subscriber', 'true');
        Observer.Verify();
    end;

    [Test]
    procedure NamesReadFromCodeKeepTheTrailingSpace()
    var
        Tab: Record "PkB Tab ";
        Ref: RecordRef;
        Kind: Enum "PkB Enum ";
    begin
        Observer.Observe('tablename', Q(Tab.TableName()));
        Observer.Observe('tablecaption', Q(Tab.TableCaption()));
        Ref.Open(Database::"PkB Tab ");
        Observer.Observe('ref name', Q(Ref.Name()));
        Observer.Observe('ref caption', Q(Ref.Caption()));
        Kind := Kind::"B ";
        Observer.Observe('enum format', Q(Format(Kind)));
        Observer.Observe('enum names', Q(Kind.Names().Get(2)));
        Observer.Expect('tablename', '<PkB Tab >8');
        Observer.Expect('tablecaption', '<PkB Tab >8');
        Observer.Expect('ref name', '<PkB Tab >8');
        Observer.Expect('ref caption', '<PkB Tab >8');
        Observer.Expect('enum format', '<B >2');
        Observer.Expect('enum names', '<B >2');
        Observer.Verify();
    end;

    [Test]
    procedure FormatOfARecordIdQuotesTheTableName()
    var
        Tab: Record "PkB Tab ";
    begin
        Tab.DeleteAll();
        Tab."No." := 'A';
        Tab.Insert();
        Observer.Observe('record id', Q(Format(Tab.RecordId())));
        Observer.Expect('record id', '<"PkB Tab ": A>13');
        Observer.Verify();
    end;

    [Test]
    procedure MetadataTablesKeepTheTrailingSpace()
    var
        TableMeta: Record "Table Metadata";
        PageMeta: Record "Page Metadata";
        CuMeta: Record "CodeUnit Metadata";
    begin
        TableMeta.Get(Database::"PkB Tab ");
        Observer.Observe('table', Q(TableMeta.Name) + ' ' + Q(TableMeta.Caption));
        PageMeta.Get(Page::"PkB Page ");
        Observer.Observe('page', Q(PageMeta.Name) + ' ' + Q(PageMeta.Caption));
        CuMeta.Get(Codeunit::"PkB Cu ");
        Observer.Observe('codeunit', Q(CuMeta.Name));
        Observer.Expect('table', '<PkB Tab >8 <PkB Tab >8');
        Observer.Expect('page', '<PkB Page >9 <PkB Page >9');
        Observer.Expect('codeunit', '<PkB Cu >7');
        Observer.Verify();
    end;
}
