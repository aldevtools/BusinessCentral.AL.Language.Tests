// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-system-fields
// Scope: in-scope
// Fixtures used: own objects in XRecNestedMatrixSidHeldObjects.al
// Probe (al-runner issue 6924, pull request 11114): 68 ways a record variable gets its row before Insert(true[, true]),
//   and a Modify() or Modify(true) in OnInsert of that insert. Each cell is SystemId (Keep = as the source left it,
//   New = a new Guid) x Modify (M = Modify(), MT = Modify(true)) x Insert (P = Insert(true), S = Insert(true, true)).
//   SID = the error that the SystemId cannot be changed, NE = the row NEW does not exist; both texts are compared whole.
//   One rule holds for all sources: SID when the variable holds the version of a stored row and its SystemId in OnInsert is
//   not the one of that row, else NE. Measured in a standalone app on BC 27.5, 28.5 and 29.0.
// BC versions: 27, 28, 29

codeunit 80607 "LT XN7H Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Setup: Codeunit "LT XN7H Setup";
        PickKey: Code[20];

    local procedure Observe(Source: Text; Want: Text)
    var
        NewId: Boolean;
        Triggers: Boolean;
        WithId: Boolean;
        Out: Text;
    begin
        foreach NewId in Both() do
            foreach Triggers in Both() do
                foreach WithId in Both() do
                    Out += StrSubstNo('%1_%2_%3=%4;', PadId(NewId), PadM(Triggers), PadS(WithId),
                        Cell(Source, NewId, Triggers, WithId));
        Assert.AreEqual(Want, Out, Source);
    end;

    local procedure Rule(): Text
    begin
        exit('Keep_M_P=SID;Keep_M_S=NE;Keep_MT_P=SID;Keep_MT_S=NE;New_M_P=SID;New_M_S=SID;New_MT_P=SID;New_MT_S=SID;');
    end;

    local procedure NoRow(): Text
    begin
        exit('Keep_M_P=NE;Keep_M_S=NE;Keep_MT_P=NE;Keep_MT_S=NE;New_M_P=NE;New_M_S=NE;New_MT_P=NE;New_MT_S=NE;');
    end;

    local procedure Both() Values: List of [Boolean]
    begin
        Values.Add(false);
        Values.Add(true);
    end;

    local procedure PadId(NewId: Boolean): Text
    begin
        if NewId then
            exit('New');
        exit('Keep');
    end;

    local procedure PadM(Triggers: Boolean): Text
    begin
        if Triggers then
            exit('MT');
        exit('M');
    end;

    local procedure PadS(WithId: Boolean): Text
    begin
        if WithId then
            exit('S');
        exit('P');
    end;

    local procedure Cell(Source: Text; NewId: Boolean; Triggers: Boolean; WithId: Boolean): Text
    var
        Row: Record "LT XN7H Row";
        Other: Record "LT XN7H Row";
        Rel: Record "LT XN7H Rel";
        Message: Text;
    begin
        Setup.Arm(NewId, Triggers, WithId);
        Other.DeleteAll();
        Rel.DeleteAll();
        Other.Init();
        Other.K := 'EX';
        Other.Val := 'ex';
        Other.Insert();
        Other.Init();
        Other.K := 'OUT';
        Other.Val := 'out';
        Other.Insert();
        Build(Source, Row);
        asserterror
        begin
            Fire(Source, Row);
            Error('returned');
        end;
        Message := GetLastErrorText();
        case Message of
            'You cannot change the value of the SystemId field.\\Table: LT XN7H Row\\Identification fields and values:\K=''NEW''':
                exit('SID');
            'The LT XN7H Row does not exist. Identification fields and values: K=''NEW''':
                exit('NE');
        end;
        exit(CopyStr(DelChr(Message, '=', ';='), 1, 160));
    end;

    local procedure Build(Source: Text; var Row: Record "LT XN7H Row")
    var
        Src: Record "LT XN7H Row";
        Tmp: Record "LT XN7H Row" temporary;
        Rel: Record "LT XN7H Rel";
        Ref: RecordRef;
        Ref2: RecordRef;
        P: Page "LT XN7H List";
        V: Variant;
    begin
        case Source of
            'Get', 'ByVal', 'SubVal', 'IfcVal', 'CuRun':
                Row.Get('OUT');
            'SysGet':
                begin
                    Src.Get('OUT');
                    Row.GetBySystemId(Src.SystemId);
                end;
            'FindSet':
                Row.FindSet();
            'Next':
                begin
                    Row.FindSet();
                    Row.Next();
                end;
            'NextMod':
                begin
                    Row.FindSet();
                    Src := Row;
                    Src.K := 'OUT';
                    if not Src.Insert() then
                        Src.Modify();
                    Row.Next();
                end;
            'FindSetUpd':
                Row.FindSet(true);
            'FindLast':
                Row.FindLast();
            'FindEq':
                begin
                    Row.K := 'OUT';
                    Row.Find('=');
                end;
            'NextBack':
                begin
                    Row.FindLast();
                    Row.Next(-1);
                end;
            'LoadF':
                begin
                    Row.SetLoadFields(Val);
                    Row.Get('OUT');
                end;
            'GetFail':
                begin
                    Row.Get('OUT');
                    if Row.Get('ZZZ') then;
                end;
            'FindFail':
                begin
                    Row.Get('OUT');
                    Row.SetRange(K, 'ZZZ');
                    if Row.FindFirst() then;
                    Row.Reset();
                end;
            'FailIns':
                begin
                    Row.Get('OUT');
                    Row.K := 'EX';
                    if Row.Insert() then;
                end;
            'FailInsNew':
                begin
                    Row.K := 'EX';
                    if Row.Insert() then;
                end;
            'Rolled':
                begin
                    Row.K := 'FIRST';
                    asserterror
                    begin
                        Row.Insert();
                        Error('x');
                    end;
                end;
            'Committed':
                begin
                    Row.Get('OUT');
                    Commit();
                end;
            'RenRel':
                begin
                    Rel.K := 'R1';
                    Rel.Link := 'OUT';
                    Rel.Insert();
                    Row.Get('OUT');
                    Row.Rename('REN');
                end;
            'TfOther':
                begin
                    Rel.K := 'R1';
                    Rel.Insert();
                    Row.Get('OUT');
                    Row.TransferFields(Rel);
                end;
            'TfOtherNew':
                begin
                    Rel.K := 'R1';
                    Rel.Insert();
                    Row.TransferFields(Rel);
                end;
            'SetTab':
                begin
                    Src.Get('OUT');
                    Ref.GetTable(Src);
                    Ref.SetTable(Row);
                end;
            'SetOver':
                begin
                    Row.Get('OUT');
                    Src.Get('EX');
                    Ref.GetTable(Src);
                    Ref.SetTable(Row);
                end;
            'SetNewOver':
                begin
                    Row.Get('OUT');
                    Ref.Open(Database::"LT XN7H Row");
                    Ref.SetTable(Row);
                end;
            'RefGetSet':
                begin
                    Ref.Open(Database::"LT XN7H Row");
                    Ref.FindLast();
                    Ref.SetTable(Row);
                end;
            'RefInsSet':
                begin
                    Ref.Open(Database::"LT XN7H Row");
                    Ref.Field(1).Value := 'FIRST';
                    Ref.Insert();
                    Ref.SetTable(Row);
                end;
            'RefModSet':
                begin
                    Ref.Open(Database::"LT XN7H Row");
                    Ref.FindLast();
                    Ref.Modify();
                    Ref.SetTable(Row);
                end;
            'RefRenSet':
                begin
                    Ref.Open(Database::"LT XN7H Row");
                    Ref.FindLast();
                    Ref.Rename('REN');
                    Ref.SetTable(Row);
                end;
            'RefDup':
                begin
                    Src.Get('OUT');
                    Ref.GetTable(Src);
                    Ref2 := Ref.Duplicate();
                    Ref2.SetTable(Row);
                end;
            'RefCopy':
                begin
                    Src.Get('OUT');
                    Ref.GetTable(Src);
                    Ref2.Open(Database::"LT XN7H Row");
                    Ref2.Copy(Ref);
                    Ref2.SetTable(Row);
                end;
            'VarRef':
                begin
                    Src.Get('OUT');
                    V := Src;
                    Ref.GetTable(V);
                    Ref.SetTable(Row);
                end;
            'VarAsg':
                begin
                    Src.Get('OUT');
                    V := Src;
                    Row := V;
                end;
            'VarArg':
                begin
                    Src.Get('OUT');
                    FromVariant(Src, Row);
                end;
            'RetVal':
                Row := Fetched();
            'TmpAsg':
                begin
                    Src.Get('OUT');
                    Tmp := Src;
                    Row := Tmp;
                end;
            'TmpIns':
                begin
                    Tmp.K := 'FIRST';
                    Tmp.Insert();
                    Row := Tmp;
                end;
            'TmpGet':
                begin
                    Src.Get('OUT');
                    Tmp := Src;
                    Tmp.Insert();
                    Tmp.Get('OUT');
                    Row := Tmp;
                end;
            'TmpCopy':
                begin
                    Tmp.K := 'FIRST';
                    Tmp.Insert();
                    Row.Copy(Tmp);
                end;
            'TmpOver':
                begin
                    Row.Get('OUT');
                    Tmp.K := 'FIRST';
                    Tmp.Insert();
                    Row := Tmp;
                end;
            'TmpRef':
                begin
                    Tmp.K := 'FIRST';
                    Tmp.Insert();
                    Ref.GetTable(Tmp);
                    Ref.SetTable(Row);
                end;
            'TmpRefOver':
                begin
                    Row.Get('OUT');
                    Tmp.K := 'FIRST';
                    Tmp.Insert();
                    Ref.GetTable(Tmp);
                    Ref.SetTable(Row);
                end;
            'PGetNew':
                begin
                    Src.Get('OUT');
                    P.SetRecord(Src);
                    P.GetRecord(Row);
                end;
            'PGetOver':
                begin
                    Row.Get('OUT');
                    Src.Get('EX');
                    P.SetRecord(Src);
                    P.GetRecord(Row);
                end;
            'PSelNew':
                begin
                    Src.Get('OUT');
                    P.SetRecord(Src);
                    P.SetSelectionFilter(Row);
                end;
            'PSelOver':
                begin
                    Row.Get('OUT');
                    Src.Get('EX');
                    P.SetRecord(Src);
                    P.SetSelectionFilter(Row);
                end;
            'LookNew':
                begin
                    Commit();
                    PickKey := 'OUT';
                    if Page.RunModal(Page::"LT XN7H List", Row) = Action::LookupOK then;
                end;
            'LookOver':
                begin
                    Row.Get('EX');
                    Commit();
                    PickKey := 'OUT';
                    if Page.RunModal(Page::"LT XN7H List", Row) = Action::LookupOK then;
                end;
            'PRunGet':
                begin
                    Row.Get('EX');
                    Commit();
                    PickKey := 'OUT';
                    P.LookupMode(true);
                    P.SetRecord(Row);
                    if P.RunModal() = Action::LookupOK then;
                    P.GetRecord(Row);
                end;
            'PRunSel':
                begin
                    Row.Get('EX');
                    Commit();
                    PickKey := 'OUT';
                    P.LookupMode(true);
                    P.SetRecord(Row);
                    if P.RunModal() = Action::LookupOK then;
                    P.SetSelectionFilter(Row);
                end;
            'XMod':
                begin
                    Src.Get('OUT');
                    Setup.SetHook('KEEPX');
                    Src.Modify(true);
                    Setup.GetKept(Row);
                end;
            'XRen':
                begin
                    Src.Get('OUT');
                    Setup.SetHook('KEEPX');
                    Src.Rename('REN');
                    Setup.GetKept(Row);
                end;
            'XDel':
                begin
                    Src.Get('OUT');
                    Setup.SetHook('KEEPX');
                    Src.Delete(true);
                    Setup.GetKept(Row);
                end;
        end;
    end;

    local procedure Fire(Source: Text; var Row: Record "LT XN7H Row")
    var
        Src: Record "LT XN7H Row";
        Rel: Record "LT XN7H Rel";
        Pub: Codeunit "LT XN7H Pub";
        Impl: Codeunit "LT XN7H Impl";
        IGo: Interface "LT XN7H IGo";
        Ref: RecordRef;
        List: TestPage "LT XN7H List";
        OutStr: OutStream;
        InStr: InStream;
    begin
        case Source of
            'ByVal':
                ByValue(Row);
            'SubVal':
                Pub.OnByValue(Row);
            'IfcVal':
                begin
                    IGo := Impl;
                    IGo.Go(Row);
                end;
            'CuRun':
                Codeunit.Run(Codeunit::"LT XN7H Run", Row);
            'RefTab':
                begin
                    Src.Get('OUT');
                    Ref.GetTable(Src);
                    Setup.GoRef(Ref);
                end;
            'RefNew':
                begin
                    Ref.Open(Database::"LT XN7H Row");
                    Setup.GoRef(Ref);
                end;
            'RefRead':
                begin
                    Ref.Open(Database::"LT XN7H Row");
                    Ref.FindLast();
                    Setup.GoRef(Ref);
                end;
            'RefIns':
                begin
                    Ref.Open(Database::"LT XN7H Row");
                    Ref.Field(1).Value := 'FIRST';
                    Ref.Insert();
                    Setup.GoRef(Ref);
                end;
            'RefMod':
                begin
                    Ref.Open(Database::"LT XN7H Row");
                    Ref.FindLast();
                    Ref.Modify();
                    Setup.GoRef(Ref);
                end;
            'RefRen':
                begin
                    Ref.Open(Database::"LT XN7H Row");
                    Ref.FindLast();
                    Ref.Rename('REN');
                    Setup.GoRef(Ref);
                end;
            'RepRow':
                Report.Run(Report::"LT XN7H Report", false);
            'XpExp':
                begin
                    Rel.Data.CreateOutStream(OutStr);
                    Xmlport.Export(Xmlport::"LT XN7H Export", OutStr);
                end;
            'XpImp':
                begin
                    Rel.Data.CreateOutStream(OutStr);
                    OutStr.WriteText('<?xml version="1.0"?><Root><RowEl><K>OUT</K><Val>imp</Val></RowEl></Root>');
                    Rel.Data.CreateInStream(InStr);
                    Xmlport.Import(Xmlport::"LT XN7H Import", InStr);
                end;
            'PageAct':
                begin
                    List.OpenEdit();
                    List.GoToKey('OUT');
                    List.GoAct.Invoke();
                end;
            'PageNew':
                begin
                    List.OpenEdit();
                    List.GoToKey('OUT');
                    List.New();
                    List.K.SetValue('NEW');
                    List.Val.SetValue('buf');
                    Setup.ArmNow();
                    List.First();
                end;
            'ModAll':
                begin
                    Src.SetRange(K, 'OUT');
                    Setup.SetHook('GO');
                    Src.ModifyAll(Val, 'all', true);
                end;
            'DelAll':
                begin
                    Src.SetRange(K, 'OUT');
                    Setup.SetHook('GO');
                    Src.DeleteAll(true);
                end;
            else
                Setup.Go(Row);
        end;
    end;

    local procedure ByValue(Row: Record "LT XN7H Row")
    begin
        Setup.Go(Row);
    end;

    local procedure FromVariant(V: Variant; var Row: Record "LT XN7H Row")
    begin
        Row := V;
    end;

    local procedure Fetched() Row: Record "LT XN7H Row"
    begin
        Row.Get('OUT');
    end;

    [ModalPageHandler]
    procedure Pick(var List: TestPage "LT XN7H List")
    begin
        List.GoToKey(PickKey);
        List.OK().Invoke();
    end;

    [Test]
    procedure SidHeld_Fresh()
    begin
        Observe('Fresh', NoRow());
    end;

    [Test]
    procedure SidHeld_Get()
    begin
        Observe('Get', Rule());
    end;

    [Test]
    procedure SidHeld_SysGet()
    begin
        Observe('SysGet', Rule());
    end;

    [Test]
    procedure SidHeld_FindSet()
    begin
        Observe('FindSet', Rule());
    end;

    [Test]
    procedure SidHeld_Next()
    begin
        Observe('Next', Rule());
    end;

    [Test]
    procedure SidHeld_NextMod()
    begin
        Observe('NextMod', Rule());
    end;

    [Test]
    procedure SidHeld_FindSetUpd()
    begin
        Observe('FindSetUpd', Rule());
    end;

    [Test]
    procedure SidHeld_FindLast()
    begin
        Observe('FindLast', Rule());
    end;

    [Test]
    procedure SidHeld_FindEq()
    begin
        Observe('FindEq', Rule());
    end;

    [Test]
    procedure SidHeld_NextBack()
    begin
        Observe('NextBack', Rule());
    end;

    [Test]
    procedure SidHeld_LoadF()
    begin
        Observe('LoadF', Rule());
    end;

    [Test]
    procedure SidHeld_GetFail()
    begin
        Observe('GetFail', Rule());
    end;

    [Test]
    procedure SidHeld_FindFail()
    begin
        Observe('FindFail', Rule());
    end;

    [Test]
    procedure SidHeld_FailIns()
    begin
        Observe('FailIns', Rule());
    end;

    [Test]
    procedure SidHeld_FailInsNew()
    begin
        Observe('FailInsNew', NoRow());
    end;

    [Test]
    procedure SidHeld_Rolled()
    begin
        Observe('Rolled', Rule());
    end;

    [Test]
    procedure SidHeld_Committed()
    begin
        Observe('Committed', Rule());
    end;

    [Test]
    procedure SidHeld_RenRel()
    begin
        Observe('RenRel', Rule());
    end;

    [Test]
    procedure SidHeld_TfOther()
    begin
        Observe('TfOther', Rule());
    end;

    [Test]
    procedure SidHeld_TfOtherNew()
    begin
        Observe('TfOtherNew', NoRow());
    end;

    [Test]
    procedure SidHeld_SetTab()
    begin
        Observe('SetTab', Rule());
    end;

    [Test]
    procedure SidHeld_SetOver()
    begin
        Observe('SetOver', Rule());
    end;

    [Test]
    procedure SidHeld_SetNewOver()
    begin
        Observe('SetNewOver', NoRow());
    end;

    [Test]
    procedure SidHeld_RefGetSet()
    begin
        Observe('RefGetSet', Rule());
    end;

    [Test]
    procedure SidHeld_RefInsSet()
    begin
        Observe('RefInsSet', Rule());
    end;

    [Test]
    procedure SidHeld_RefModSet()
    begin
        Observe('RefModSet', Rule());
    end;

    [Test]
    procedure SidHeld_RefRenSet()
    begin
        Observe('RefRenSet', Rule());
    end;

    [Test]
    procedure SidHeld_RefDup()
    begin
        Observe('RefDup', Rule());
    end;

    [Test]
    procedure SidHeld_RefCopy()
    begin
        Observe('RefCopy', Rule());
    end;

    [Test]
    procedure SidHeld_VarRef()
    begin
        Observe('VarRef', Rule());
    end;

    [Test]
    procedure SidHeld_VarAsg()
    begin
        Observe('VarAsg', Rule());
    end;

    [Test]
    procedure SidHeld_VarArg()
    begin
        Observe('VarArg', Rule());
    end;

    [Test]
    procedure SidHeld_RetVal()
    begin
        Observe('RetVal', Rule());
    end;

    [Test]
    procedure SidHeld_TmpAsg()
    begin
        Observe('TmpAsg', Rule());
    end;

    [Test]
    procedure SidHeld_TmpIns()
    begin
        Observe('TmpIns', NoRow());
    end;

    [Test]
    procedure SidHeld_TmpGet()
    begin
        Observe('TmpGet', Rule());
    end;

    [Test]
    procedure SidHeld_TmpCopy()
    begin
        Observe('TmpCopy', NoRow());
    end;

    [Test]
    procedure SidHeld_TmpOver()
    begin
        Observe('TmpOver', NoRow());
    end;

    [Test]
    procedure SidHeld_TmpRef()
    begin
        Observe('TmpRef', NoRow());
    end;

    [Test]
    procedure SidHeld_TmpRefOver()
    begin
        Observe('TmpRefOver', NoRow());
    end;

    [Test]
    procedure SidHeld_PGetNew()
    begin
        Observe('PGetNew', Rule());
    end;

    [Test]
    procedure SidHeld_PGetOver()
    begin
        Observe('PGetOver', Rule());
    end;

    [Test]
    procedure SidHeld_PSelNew()
    begin
        Observe('PSelNew', NoRow());
    end;

    [Test]
    procedure SidHeld_PSelOver()
    begin
        Observe('PSelOver', Rule());
    end;

    [Test]
    [HandlerFunctions('Pick')]
    procedure SidHeld_LookNew()
    begin
        Observe('LookNew', Rule());
    end;

    [Test]
    [HandlerFunctions('Pick')]
    procedure SidHeld_LookOver()
    begin
        Observe('LookOver', Rule());
    end;

    [Test]
    [HandlerFunctions('Pick')]
    procedure SidHeld_PRunGet()
    begin
        Observe('PRunGet', Rule());
    end;

    [Test]
    [HandlerFunctions('Pick')]
    procedure SidHeld_PRunSel()
    begin
        Observe('PRunSel', Rule());
    end;

    [Test]
    procedure SidHeld_XMod()
    begin
        Observe('XMod', Rule());
    end;

    [Test]
    procedure SidHeld_XRen()
    begin
        Observe('XRen', Rule());
    end;

    [Test]
    procedure SidHeld_XDel()
    begin
        Observe('XDel', Rule());
    end;

    [Test]
    procedure SidHeld_ByVal()
    begin
        Observe('ByVal', Rule());
    end;

    [Test]
    procedure SidHeld_SubVal()
    begin
        Observe('SubVal', Rule());
    end;

    [Test]
    procedure SidHeld_IfcVal()
    begin
        Observe('IfcVal', Rule());
    end;

    [Test]
    procedure SidHeld_CuRun()
    begin
        Observe('CuRun', Rule());
    end;

    [Test]
    procedure SidHeld_RefTab()
    begin
        Observe('RefTab', Rule());
    end;

    [Test]
    procedure SidHeld_RefNew()
    begin
        Observe('RefNew', NoRow());
    end;

    [Test]
    procedure SidHeld_RefRead()
    begin
        Observe('RefRead', Rule());
    end;

    [Test]
    procedure SidHeld_RefIns()
    begin
        Observe('RefIns', Rule());
    end;

    [Test]
    procedure SidHeld_RefMod()
    begin
        Observe('RefMod', Rule());
    end;

    [Test]
    procedure SidHeld_RefRen()
    begin
        Observe('RefRen', Rule());
    end;

    [Test]
    procedure SidHeld_RepRow()
    begin
        Observe('RepRow', Rule());
    end;

    [Test]
    procedure SidHeld_XpExp()
    begin
        Observe('XpExp', Rule());
    end;

    [Test]
    procedure SidHeld_XpImp()
    begin
        Observe('XpImp', NoRow());
    end;

    [Test]
    procedure SidHeld_PageAct()
    begin
        Observe('PageAct', Rule());
    end;

    [Test]
    procedure SidHeld_PageNew()
    begin
        Observe('PageNew', NoRow());
    end;

    [Test]
    procedure SidHeld_ModAll()
    begin
        Observe('ModAll', Rule());
    end;

    [Test]
    procedure SidHeld_DelAll()
    begin
        Observe('DelAll', Rule());
    end;
}
