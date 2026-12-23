// BC Documentation: Record.AreFieldsLoaded method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-arefieldsloaded-method
// Scope: what AreFieldsLoaded answers after Clear() of a fetched record variable and a later write to it (al-runner issue 10002).
// Fixtures used: own table and two event subscribers in this file.
// Probe: written against observed behavior of BC 27.5, 28.5 and 29.0 (same answers on all three).
// Facts: Clear alone answers No for every field. Any write after it (an assignment, also of the default value, Validate,
//   TransferFields, Insert, Modify, an Init after an assignment) answers Yes for every field, system fields included.
//   The same after a partial Get, FindSet, the variable's own Insert, and on a temporary record. Init with no earlier write stays No.
//   The Cell_ tests measure one source each (SixCnt adds a FlowField): FieldRef, SetPosition, CalcFields, CalcSums, copies,
//   and a variable that never fetched a row (NeverFetched_).

table 97860 "AFC Item"
{
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Description; Text[50]) { }
        field(3; Tag; Code[20]) { }
        field(4; Amount; Decimal) { }
        field(5; Cnt; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("AFC Item" where(Tag = field(Tag)));
        }
        field(6; Data; Blob) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

codeunit 97350 "AFC Item Log"
{
    SingleInstance = true;

    var
        Txt: Text;

    procedure Add(S: Text)
    begin
        Txt += S + ';';
    end;

    procedure Take() R: Text
    begin
        R := Txt;
        Txt := '';
    end;
}

codeunit 97351 "AFC Item Sub"
{
    [EventSubscriber(ObjectType::Table, Database::"AFC Item", 'OnAfterInsertEvent', '', false, false)]
    local procedure AfterInsert(var Rec: Record "AFC Item")
    var
        Log: Codeunit "AFC Item Log";
    begin
        Log.Add('ins no=' + Format(Rec.AreFieldsLoaded(Rec."No.")) + ' tag=' + Format(Rec.AreFieldsLoaded(Rec.Tag)));
    end;

    [EventSubscriber(ObjectType::Table, Database::"AFC Item", 'OnAfterModifyEvent', '', false, false)]
    local procedure AfterModify(var Rec: Record "AFC Item"; var xRec: Record "AFC Item")
    var
        Log: Codeunit "AFC Item Log";
    begin
        Log.Add('mod no=' + Format(Rec.AreFieldsLoaded(Rec."No.")) + ' tag=' + Format(Rec.AreFieldsLoaded(Rec.Tag)) + ' xtag=' + Format(xRec.AreFieldsLoaded(xRec.Tag)));
    end;
}

codeunit 97352 "AFC Loaded Clear Tests"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "AFC Item Log";

    local procedure Seed()
    var
        Item: Record "AFC Item";
    begin
        Item.DeleteAll();
        Item.Init();
        Item."No." := 'A';
        Item.Description := 'First';
        Item.Tag := 'T1';
        Item.Amount := 5;
        Item.Insert();
        Item."No." := 'C';
        Item.Insert();
        Log.Take();
    end;

    local procedure Six(var Item: Record "AFC Item"): Text
    begin
        exit('no=' + Format(Item.AreFieldsLoaded(Item."No.")) + ' desc=' + Format(Item.AreFieldsLoaded(Item.Description)) +
            ' tag=' + Format(Item.AreFieldsLoaded(Item.Tag)) + ' amt=' + Format(Item.AreFieldsLoaded(Item.Amount)) +
            ' sysid=' + Format(Item.AreFieldsLoaded(Item.SystemId)) + ' created=' + Format(Item.AreFieldsLoaded(Item.SystemCreatedAt)));
    end;

    local procedure Cleared(var Item: Record "AFC Item")
    begin
        Seed();
        Item.Get('A');
        Clear(Item);
    end;

    [Test]
    procedure Get_Clear_AssignKey()
    var
        Item: Record "AFC Item";
    begin
        Cleared(Item);
        Observer.Observe('cleared', Six(Item));
        Item."No." := 'B';
        Observer.Observe('assignKey', Six(Item));
        Observer.Observe('log', Log.Take());
        Observer.Expect('cleared', 'no=No desc=No tag=No amt=No sysid=No created=No');
        Observer.Expect('assignKey', 'no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes created=Yes');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Get_Clear_AssignNonKey()
    var
        Item: Record "AFC Item";
    begin
        Cleared(Item);
        Item.Description := 'x';
        Observer.Observe('assignNonKey', Six(Item));
        Observer.Observe('log', Log.Take());
        Observer.Expect('assignNonKey', 'no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes created=Yes');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Get_Clear_AssignDefault()
    var
        Item: Record "AFC Item";
    begin
        Cleared(Item);
        Item.Description := '';
        Observer.Observe('assignDefault', Six(Item));
        Observer.Observe('log', Log.Take());
        Observer.Expect('assignDefault', 'no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes created=Yes');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Get_Clear_Validate()
    var
        Item: Record "AFC Item";
    begin
        Cleared(Item);
        Item.Validate(Tag, 'Z');
        Observer.Observe('validate', Six(Item));
        Observer.Observe('log', Log.Take());
        Observer.Expect('validate', 'no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes created=Yes');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Get_Clear_TransferFields()
    var
        Item: Record "AFC Item";
        Src: Record "AFC Item";
    begin
        Cleared(Item);
        Src."No." := 'B';
        Item.TransferFields(Src);
        Observer.Observe('transferFields', Six(Item));
        Observer.Observe('log', Log.Take());
        Observer.Expect('transferFields', 'no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes created=Yes');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Get_Clear_AssignInit()
    var
        Item: Record "AFC Item";
    begin
        Cleared(Item);
        Item."No." := 'B';
        Item.Description := 'x';
        Item.Init();
        Observer.Observe('assignInit', Six(Item));
        Observer.Observe('log', Log.Take());
        Observer.Expect('assignInit', 'no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes created=Yes');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Get_Clear_InitAssign()
    var
        Item: Record "AFC Item";
    begin
        Cleared(Item);
        Item.Init();
        Observer.Observe('init', Six(Item));
        Item."No." := 'B';
        Observer.Observe('initAssign', Six(Item));
        Observer.Observe('log', Log.Take());
        Observer.Expect('init', 'no=No desc=No tag=No amt=No sysid=No created=No');
        Observer.Expect('initAssign', 'no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes created=Yes');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Get_Clear_Insert()
    var
        Item: Record "AFC Item";
    begin
        Cleared(Item);
        Item.Insert();
        Observer.Observe('insert', Six(Item));
        Observer.Observe('log', Log.Take());
        Observer.Expect('insert', 'no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes created=Yes');
        Observer.Expect('log', 'ins no=Yes tag=Yes;');
        Observer.Verify();
    end;

    [Test]
    procedure Get_Clear_Assign_Insert_Modify()
    var
        Item: Record "AFC Item";
    begin
        Cleared(Item);
        Item."No." := 'B';
        Item.Description := 'Second';
        Item.Insert();
        Observer.Observe('insert', Six(Item));
        Item.Description := 'Second Updated';
        Observer.Observe('assignAfterInsert', Six(Item));
        Item.Modify();
        Observer.Observe('modify', Six(Item));
        Observer.Observe('log', Log.Take());
        Observer.Expect('insert', 'no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes created=Yes');
        Observer.Expect('assignAfterInsert', 'no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes created=Yes');
        Observer.Expect('modify', 'no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes created=Yes');
        Observer.Expect('log', 'ins no=Yes tag=Yes;mod no=Yes tag=Yes xtag=Yes;');
        Observer.Verify();
    end;

    [Test]
    procedure Get_Clear_AssignExistingKey_Modify()
    var
        Item: Record "AFC Item";
    begin
        Cleared(Item);
        Item."No." := 'C';
        Item.Description := 'changed';
        Item.Modify();
        Observer.Observe('modify', Six(Item));
        Observer.Observe('log', Log.Take());
        Observer.Expect('modify', 'no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes created=Yes');
        Observer.Expect('log', 'mod no=Yes tag=Yes xtag=Yes;');
        Observer.Verify();
    end;

    [Test]
    procedure Get_Clear_Assign_RecordRefGetTable()
    var
        Item: Record "AFC Item";
        RecRef: RecordRef;
    begin
        Cleared(Item);
        Item."No." := 'B';
        RecRef.GetTable(Item);
        Observer.Observe('recref 1 2 3 4', Format(RecRef.AreFieldsLoaded(1)) + Format(RecRef.AreFieldsLoaded(2)) + Format(RecRef.AreFieldsLoaded(3)) + Format(RecRef.AreFieldsLoaded(4)));
        Observer.Observe('log', Log.Take());
        Observer.Expect('recref 1 2 3 4', 'YesYesYesYes');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Get_Clear_Assign_Copy()
    var
        Item: Record "AFC Item";
        Other: Record "AFC Item";
    begin
        Cleared(Item);
        Item."No." := 'B';
        Other := Item;
        Observer.Observe('assigned copy', Six(Other));
        Observer.Observe('log', Log.Take());
        Observer.Expect('assigned copy', 'no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes created=Yes');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure PartialGet_Clear_Assign()
    var
        Item: Record "AFC Item";
    begin
        Seed();
        Item.SetLoadFields(Description);
        Item.Get('A');
        Clear(Item);
        Observer.Observe('cleared', Six(Item));
        Item."No." := 'B';
        Observer.Observe('assignKey', Six(Item));
        Observer.Observe('log', Log.Take());
        Observer.Expect('cleared', 'no=No desc=No tag=No amt=No sysid=No created=No');
        Observer.Expect('assignKey', 'no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes created=Yes');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure PartialGet_Clear_Assign_Insert_Modify()
    var
        Item: Record "AFC Item";
    begin
        Seed();
        Item.SetLoadFields(Description);
        Item.Get('A');
        Clear(Item);
        Item."No." := 'B';
        Item.Insert();
        Observer.Observe('insert', Six(Item));
        Item.Modify();
        Observer.Observe('modify', Six(Item));
        Observer.Observe('log', Log.Take());
        Observer.Expect('insert', 'no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes created=Yes');
        Observer.Expect('modify', 'no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes created=Yes');
        Observer.Expect('log', 'ins no=Yes tag=Yes;mod no=Yes tag=Yes xtag=Yes;');
        Observer.Verify();
    end;

    [Test]
    procedure FindSet_Clear_Assign_Insert()
    var
        Item: Record "AFC Item";
    begin
        Seed();
        Item.FindSet();
        Item.Next();
        Clear(Item);
        Item."No." := 'B';
        Observer.Observe('assignKey', Six(Item));
        Item.Insert();
        Observer.Observe('insert', Six(Item));
        Observer.Observe('log', Log.Take());
        Observer.Expect('assignKey', 'no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes created=Yes');
        Observer.Expect('insert', 'no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes created=Yes');
        Observer.Expect('log', 'ins no=Yes tag=Yes;');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_Clear_Assign()
    var
        Item: Record "AFC Item";
    begin
        Seed();
        Item."No." := 'D';
        Item.Insert();
        Clear(Item);
        Observer.Observe('cleared', Six(Item));
        Item."No." := 'B';
        Observer.Observe('assignKey', Six(Item));
        Observer.Observe('log', Log.Take());
        Observer.Expect('cleared', 'no=No desc=No tag=No amt=No sysid=No created=No');
        Observer.Expect('assignKey', 'no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes created=Yes');
        Observer.Expect('log', 'ins no=Yes tag=Yes;');
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_Get_Clear_Assign()
    var
        Item: Record "AFC Item" temporary;
    begin
        Seed();
        Item."No." := 'A';
        Item.Insert();
        Item.Get('A');
        Clear(Item);
        Observer.Observe('cleared', Six(Item));
        Item."No." := 'B';
        Observer.Observe('assignKey', Six(Item));
        Item.Insert();
        Observer.Observe('insert', Six(Item));
        Observer.Observe('log', Log.Take());
        Observer.Expect('cleared', 'no=No desc=No tag=No amt=No sysid=No created=No');
        Observer.Expect('assignKey', 'no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes created=Yes');
        Observer.Expect('insert', 'no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes created=Yes');
        Observer.Expect('log', 'ins no=Yes tag=Yes;ins no=Yes tag=Yes;');
        Observer.Verify();
    end;

    local procedure SeedCells()
    var
        Item: Record "AFC Item";
    begin
        Item.DeleteAll();
        Item.Init();
        Item."No." := 'A';
        Item.Description := 'First';
        Item.Tag := 'T1';
        Item.Amount := 5;
        Item.Insert();
        Item."No." := 'C';
        Item.Insert();
        Item."No." := 'E';
        Item.Tag := '';
        Item.Insert();
        Log.Take();
    end;

    local procedure SixCnt(var Item: Record "AFC Item"): Text
    begin
        exit('no=' + Format(Item.AreFieldsLoaded(Item."No.")) + ' desc=' + Format(Item.AreFieldsLoaded(Item.Description)) +
            ' tag=' + Format(Item.AreFieldsLoaded(Item.Tag)) + ' amt=' + Format(Item.AreFieldsLoaded(Item.Amount)) +
            ' sysid=' + Format(Item.AreFieldsLoaded(Item.SystemId)) + ' cnt=' + Format(Item.AreFieldsLoaded(Item.Cnt)));
    end;

    local procedure RSix(var RR: RecordRef): Text
    begin
        exit('1=' + Format(RR.AreFieldsLoaded(1)) + ' 2=' + Format(RR.AreFieldsLoaded(2)) + ' 3=' + Format(RR.AreFieldsLoaded(3)) +
            ' 4=' + Format(RR.AreFieldsLoaded(4)) + ' 5=' + Format(RR.AreFieldsLoaded(5)));
    end;

    local procedure WriteDesc(var Item: Record "AFC Item"; V: Text)
    begin
        Item.Description := CopyStr(V, 1, 50);
    end;

    local procedure WriteRef(var RR: RecordRef; V: Text)
    var
        F: FieldRef;
    begin
        F := RR.Field(2);
        F.Value := V;
    end;

    [Test]
    procedure Cell_FieldRefValue()
    var
        Item: Record "AFC Item";
        RR: RecordRef;
        F: FieldRef;
        Before: Text;
    begin
        SeedCells();
        Item.Get('A');
        Clear(Item);
        RR.GetTable(Item);
        Before := RSix(RR);
        F := RR.Field(2);
        F.Value := 'x';
        Before := 'before[' + Before + '] rr[' + RSix(RR) + ']';
        RR.SetTable(Item);
        Observer.Observe('FieldRefValue', StrSubstNo('%1 settable[%2]', Before, SixCnt(Item)));
        Observer.Expect('FieldRefValue', 'before[1=No 2=No 3=No 4=No 5=No] rr[1=Yes 2=Yes 3=Yes 4=Yes 5=Yes] settable[no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes cnt=Yes]');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_FieldRefValue_Partial()
    var
        Item: Record "AFC Item";
        RR: RecordRef;
        F: FieldRef;
        Before: Text;
    begin
        SeedCells();
        Item.SetLoadFields(Description);
        Item.Get('A');
        Clear(Item);
        RR.GetTable(Item);
        Before := RSix(RR);
        F := RR.Field(2);
        F.Value := 'x';
        Before := 'before[' + Before + '] rr[' + RSix(RR) + ']';
        RR.SetTable(Item);
        Observer.Observe('FieldRefValue_Partial', StrSubstNo('%1 settable[%2]', Before, SixCnt(Item)));
        Observer.Expect('FieldRefValue_Partial', 'before[1=No 2=No 3=No 4=No 5=No] rr[1=Yes 2=Yes 3=Yes 4=Yes 5=Yes] settable[no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes cnt=Yes]');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_FieldRefValueDefault()
    var
        Item: Record "AFC Item";
        RR: RecordRef;
        F: FieldRef;
        Before: Text;
    begin
        SeedCells();
        Item.Get('A');
        Clear(Item);
        RR.GetTable(Item);
        Before := RSix(RR);
        F := RR.Field(2);
        F.Value := '';
        Before := 'before[' + Before + '] rr[' + RSix(RR) + ']';
        RR.SetTable(Item);
        Observer.Observe('FieldRefValueDefault', StrSubstNo('%1 settable[%2]', Before, SixCnt(Item)));
        Observer.Expect('FieldRefValueDefault', 'before[1=No 2=No 3=No 4=No 5=No] rr[1=Yes 2=Yes 3=Yes 4=Yes 5=Yes] settable[no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes cnt=Yes]');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_FieldRefValidate()
    var
        Item: Record "AFC Item";
        RR: RecordRef;
        F: FieldRef;
        Before: Text;
    begin
        SeedCells();
        Item.Get('A');
        Clear(Item);
        RR.GetTable(Item);
        Before := RSix(RR);
        F := RR.Field(3);
        F.Validate('Z');
        Before := 'before[' + Before + '] rr[' + RSix(RR) + ']';
        RR.SetTable(Item);
        Observer.Observe('FieldRefValidate', StrSubstNo('%1 settable[%2]', Before, SixCnt(Item)));
        Observer.Expect('FieldRefValidate', 'before[1=No 2=No 3=No 4=No 5=No] rr[1=Yes 2=Yes 3=Yes 4=Yes 5=Yes] settable[no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes cnt=Yes]');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_FieldRefValueKey()
    var
        Item: Record "AFC Item";
        RR: RecordRef;
        F: FieldRef;
        Before: Text;
    begin
        SeedCells();
        Item.Get('A');
        Clear(Item);
        RR.GetTable(Item);
        Before := RSix(RR);
        F := RR.Field(1);
        F.Value := 'B';
        Before := 'before[' + Before + '] rr[' + RSix(RR) + ']';
        RR.SetTable(Item);
        Observer.Observe('FieldRefValueKey', StrSubstNo('%1 settable[%2]', Before, SixCnt(Item)));
        Observer.Expect('FieldRefValueKey', 'before[1=No 2=No 3=No 4=No 5=No] rr[1=Yes 2=Yes 3=Yes 4=Yes 5=Yes] settable[no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes cnt=Yes]');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_GetTableOnly()
    var
        Item: Record "AFC Item";
        RR: RecordRef;
        Before: Text;
    begin
        SeedCells();
        Item.Get('A');
        Clear(Item);
        RR.GetTable(Item);
        Before := RSix(RR);
        
        Before := 'before[' + Before + '] rr[' + RSix(RR) + ']';
        RR.SetTable(Item);
        Observer.Observe('GetTableOnly', StrSubstNo('%1 settable[%2]', Before, SixCnt(Item)));
        Observer.Expect('GetTableOnly', 'before[1=No 2=No 3=No 4=No 5=No] rr[1=No 2=No 3=No 4=No 5=No] settable[no=No desc=No tag=No amt=No sysid=No cnt=No]');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_RecordRefVarParam()
    var
        Item: Record "AFC Item";
        RR: RecordRef;
        Before: Text;
    begin
        SeedCells();
        Item.Get('A');
        Clear(Item);
        RR.GetTable(Item);
        Before := RSix(RR);
        WriteRef(RR, 'x');
        Before := 'before[' + Before + '] rr[' + RSix(RR) + ']';
        RR.SetTable(Item);
        Observer.Observe('RecordRefVarParam', StrSubstNo('%1 settable[%2]', Before, SixCnt(Item)));
        Observer.Expect('RecordRefVarParam', 'before[1=No 2=No 3=No 4=No 5=No] rr[1=Yes 2=Yes 3=Yes 4=Yes 5=Yes] settable[no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes cnt=Yes]');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_RecordRefInitOnly()
    var
        Item: Record "AFC Item";
        RR: RecordRef;
        Before: Text;
    begin
        SeedCells();
        Item.Get('A');
        Clear(Item);
        RR.GetTable(Item);
        Before := RSix(RR);
        RR.Init();
        Before := 'before[' + Before + '] rr[' + RSix(RR) + ']';
        RR.SetTable(Item);
        Observer.Observe('RecordRefInitOnly', StrSubstNo('%1 settable[%2]', Before, SixCnt(Item)));
        Observer.Expect('RecordRefInitOnly', 'before[1=No 2=No 3=No 4=No 5=No] rr[1=No 2=No 3=No 4=No 5=No] settable[no=No desc=No tag=No amt=No sysid=No cnt=No]');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_RecValidate()
    var
        Item: Record "AFC Item";
    begin
        SeedCells();
        Item.Get('A');
        Clear(Item);
        Item.Validate(Tag, 'Z');
        Observer.Observe('RecValidate', StrSubstNo('%1', SixCnt(Item)));
        Observer.Expect('RecValidate', 'no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes cnt=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_VarParam()
    var
        Item: Record "AFC Item";
    begin
        SeedCells();
        Item.Get('A');
        Clear(Item);
        WriteDesc(Item, 'x');
        Observer.Observe('VarParam', StrSubstNo('%1', SixCnt(Item)));
        Observer.Expect('VarParam', 'no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes cnt=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_AssignOtherValues()
    var
        Item: Record "AFC Item";
        Other: Record "AFC Item";
    begin
        SeedCells();
        Item.Get('A');
        Clear(Item);
        Other."No." := 'B';
        Item := Other;
        Observer.Observe('AssignOtherValues', StrSubstNo('%1', SixCnt(Item)));
        Observer.Expect('AssignOtherValues', 'no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes cnt=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_AssignOtherFetched()
    var
        Item: Record "AFC Item";
        Other: Record "AFC Item";
    begin
        SeedCells();
        Item.Get('A');
        Clear(Item);
        Other.Get('C');
        Item := Other;
        Observer.Observe('AssignOtherFetched', StrSubstNo('%1', SixCnt(Item)));
        Observer.Expect('AssignOtherFetched', 'no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes cnt=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_AssignOtherPartial()
    var
        Item: Record "AFC Item";
        Other: Record "AFC Item";
    begin
        SeedCells();
        Item.Get('A');
        Clear(Item);
        Other.SetLoadFields(Tag);
        Other.Get('C');
        Item := Other;
        Observer.Observe('AssignOtherPartial', StrSubstNo('%1', SixCnt(Item)));
        Observer.Expect('AssignOtherPartial', 'no=Yes desc=No tag=Yes amt=No sysid=Yes cnt=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_TransferFieldsFetched()
    var
        Item: Record "AFC Item";
        Other: Record "AFC Item";
    begin
        SeedCells();
        Item.Get('A');
        Clear(Item);
        Other.Get('C');
        Item.TransferFields(Other);
        Observer.Observe('TransferFieldsFetched', StrSubstNo('%1', SixCnt(Item)));
        Observer.Expect('TransferFieldsFetched', 'no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes cnt=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_CalcFieldsOnly()
    var
        Item: Record "AFC Item";
    begin
        SeedCells();
        Item.Get('A');
        Clear(Item);
        Item.CalcFields(Cnt);
        Observer.Observe('CalcFieldsOnly', StrSubstNo('%1', SixCnt(Item)));
        Observer.Expect('CalcFieldsOnly', 'no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes cnt=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_AssignFlowField()
    var
        Item: Record "AFC Item";
    begin
        SeedCells();
        Item.Get('A');
        Clear(Item);
        Item.Cnt := 7;
        Observer.Observe('AssignFlowField', StrSubstNo('%1', SixCnt(Item)));
        Observer.Expect('AssignFlowField', 'no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes cnt=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_AssignOtherNeverFetched()
    var
        Item: Record "AFC Item";
        Other: Record "AFC Item";
    begin
        SeedCells();
        Item.Get('A');
        Clear(Item);
        Item := Other;
        Observer.Observe('AssignOtherNeverFetched', StrSubstNo('%1', SixCnt(Item)));
        Observer.Expect('AssignOtherNeverFetched', 'no=No desc=No tag=No amt=No sysid=No cnt=No');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_SetRangeOnly()
    var
        Item: Record "AFC Item";
    begin
        SeedCells();
        Item.Get('A');
        Clear(Item);
        Item.SetRange(Tag, 'T1');
        Observer.Observe('SetRangeOnly', StrSubstNo('%1', SixCnt(Item)));
        Observer.Expect('SetRangeOnly', 'no=No desc=No tag=No amt=No sysid=No cnt=No');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_RecValidateDefault()
    var
        Item: Record "AFC Item";
    begin
        SeedCells();
        Item.Get('A');
        Clear(Item);
        Item.Validate(Tag, '');
        Observer.Observe('RecValidateDefault', StrSubstNo('%1', SixCnt(Item)));
        Observer.Expect('RecValidateDefault', 'no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes cnt=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_FieldRefValidateDefault()
    var
        Item: Record "AFC Item";
        RR: RecordRef;
        F: FieldRef;
        Before: Text;
    begin
        SeedCells();
        Item.Get('A');
        Clear(Item);
        RR.GetTable(Item);
        Before := RSix(RR);
        F := RR.Field(3);
        F.Validate('');
        Before := 'before[' + Before + '] rr[' + RSix(RR) + ']';
        RR.SetTable(Item);
        Observer.Observe('FieldRefValidateDefault', StrSubstNo('%1 settable[%2]', Before, SixCnt(Item)));
        Observer.Expect('FieldRefValidateDefault', 'before[1=No 2=No 3=No 4=No 5=No] rr[1=Yes 2=Yes 3=Yes 4=Yes 5=Yes] settable[no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes cnt=Yes]');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_TransferFieldsFresh()
    var
        Item: Record "AFC Item";
        Other: Record "AFC Item";
    begin
        SeedCells();
        Item.Get('A');
        Clear(Item);
        Item.TransferFields(Other);
        Observer.Observe('TransferFieldsFresh', StrSubstNo('%1', SixCnt(Item)));
        Observer.Expect('TransferFieldsFresh', 'no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes cnt=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_InsertOnly()
    var
        Item: Record "AFC Item";
    begin
        SeedCells();
        Item.Get('A');
        Clear(Item);
        Item.Insert();
        Observer.Observe('InsertOnly', StrSubstNo('%1', SixCnt(Item)));
        Observer.Expect('InsertOnly', 'no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes cnt=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_RecordRefInitAssign()
    var
        Item: Record "AFC Item";
        RR: RecordRef;
        F: FieldRef;
        Before: Text;
    begin
        SeedCells();
        Item.Get('A');
        Clear(Item);
        RR.GetTable(Item);
        Before := RSix(RR);
        RR.Init();
        F := RR.Field(2);
        F.Value := '';
        Before := 'before[' + Before + '] rr[' + RSix(RR) + ']';
        RR.SetTable(Item);
        Observer.Observe('RecordRefInitAssign', StrSubstNo('%1 settable[%2]', Before, SixCnt(Item)));
        Observer.Expect('RecordRefInitAssign', 'before[1=No 2=No 3=No 4=No 5=No] rr[1=Yes 2=Yes 3=Yes 4=Yes 5=Yes] settable[no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes cnt=Yes]');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_CalcFieldsNonZero()
    var
        Item: Record "AFC Item";
    begin
        SeedCells();
        Item.Get('A');
        Clear(Item);
        Item.CalcFields(Cnt);
        Observer.Observe('CalcFieldsNonZero', StrSubstNo('%1 value=%2', SixCnt(Item), Item.Cnt));
        Observer.Expect('CalcFieldsNonZero', 'no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes cnt=Yes value=1');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_CalcFieldsNonZero_Partial()
    var
        Item: Record "AFC Item";
    begin
        SeedCells();
        Item.SetLoadFields(Description);
        Item.Get('A');
        Clear(Item);
        Item.CalcFields(Cnt);
        Observer.Observe('CalcFieldsNonZero_Partial', StrSubstNo('%1 value=%2', SixCnt(Item), Item.Cnt));
        Observer.Expect('CalcFieldsNonZero_Partial', 'no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes cnt=Yes value=1');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_CalcFieldsBlob()
    var
        Item: Record "AFC Item";
    begin
        SeedCells();
        Item.Get('A');
        Clear(Item);
        Item.CalcFields(Data);
        Observer.Observe('CalcFieldsBlob', StrSubstNo('%1', SixCnt(Item)));
        Observer.Expect('CalcFieldsBlob', 'no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes cnt=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_CalcSums()
    var
        Item: Record "AFC Item";
    begin
        SeedCells();
        Item.Get('A');
        Clear(Item);
        Item.CalcSums(Amount);
        Observer.Observe('CalcSums', StrSubstNo('%1 value=%2', SixCnt(Item), Item.Amount));
        Observer.Expect('CalcSums', 'no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes cnt=Yes value=15');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_SetAutoCalcFieldsOnly()
    var
        Item: Record "AFC Item";
    begin
        SeedCells();
        Item.Get('A');
        Clear(Item);
        Item.SetAutoCalcFields(Cnt);
        Observer.Observe('SetAutoCalcFieldsOnly', StrSubstNo('%1', SixCnt(Item)));
        Observer.Expect('SetAutoCalcFieldsOnly', 'no=No desc=No tag=No amt=No sysid=No cnt=No');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_RecordRefCalcField()
    var
        Item: Record "AFC Item";
        RR: RecordRef;
        F: FieldRef;
        Before: Text;
    begin
        SeedCells();
        Item.Get('A');
        Clear(Item);
        RR.GetTable(Item);
        Before := RSix(RR);
        F := RR.Field(5);
        F.CalcField();
        Before := 'before[' + Before + '] rr[' + RSix(RR) + ']';
        RR.SetTable(Item);
        Observer.Observe('RecordRefCalcField', StrSubstNo('%1 settable[%2]', Before, SixCnt(Item)));
        Observer.Expect('RecordRefCalcField', 'before[1=No 2=No 3=No 4=No 5=No] rr[1=Yes 2=Yes 3=Yes 4=Yes 5=Yes] settable[no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes cnt=Yes]');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_NeverFetched_FieldRefDefault()
    var
        Item: Record "AFC Item";
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.GetTable(Item);
        F := RR.Field(2);
        F.Value := '';
        Observer.Observe('NeverFetched_FieldRefDefault', StrSubstNo('%1', RSix(RR)));
        Observer.Expect('NeverFetched_FieldRefDefault', '1=Yes 2=Yes 3=Yes 4=Yes 5=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_NeverFetched_CalcFields()
    var
        Item: Record "AFC Item";
    begin
        Item.CalcFields(Cnt);
        Observer.Observe('NeverFetched_CalcFields', StrSubstNo('%1', SixCnt(Item)));
        Observer.Expect('NeverFetched_CalcFields', 'no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes cnt=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_SetPosition()
    var
        Item: Record "AFC Item";
    begin
        SeedCells();
        Item.Get('A');
        Clear(Item);
        Item.SetPosition('No.=CONST(B)');
        Observer.Observe('SetPosition', StrSubstNo('%1', SixCnt(Item)));
        Observer.Expect('SetPosition', 'no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes cnt=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_SetPosition_Partial()
    var
        Item: Record "AFC Item";
    begin
        SeedCells();
        Item.SetLoadFields(Description);
        Item.Get('A');
        Clear(Item);
        Item.SetPosition('No.=CONST(B)');
        Observer.Observe('SetPosition_Partial', StrSubstNo('%1', SixCnt(Item)));
        Observer.Expect('SetPosition_Partial', 'no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes cnt=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_SetPositionBlank()
    var
        Item: Record "AFC Item";
    begin
        SeedCells();
        Item.Get('A');
        Clear(Item);
        Item.SetPosition('No.=CONST()');
        Observer.Observe('SetPositionBlank', StrSubstNo('%1', SixCnt(Item)));
        Observer.Expect('SetPositionBlank', 'no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes cnt=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_FailedModify()
    var
        Item: Record "AFC Item";
    begin
        SeedCells();
        Item.Get('A');
        Clear(Item);
        if Item.Modify() then;
        Observer.Observe('FailedModify', StrSubstNo('%1', SixCnt(Item)));
        Observer.Expect('FailedModify', 'no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes cnt=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_FailedGet()
    var
        Item: Record "AFC Item";
    begin
        SeedCells();
        Item.Get('A');
        Clear(Item);
        if Item.Get('ZZZ') then;
        Observer.Observe('FailedGet', StrSubstNo('%1', SixCnt(Item)));
        Observer.Expect('FailedGet', 'no=No desc=No tag=No amt=No sysid=No cnt=No');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_DefaultAssignThenInit()
    var
        Item: Record "AFC Item";
    begin
        SeedCells();
        Item.Get('A');
        Clear(Item);
        Item.Description := '';
        Item.Init();
        Observer.Observe('DefaultAssignThenInit', StrSubstNo('%1', SixCnt(Item)));
        Observer.Expect('DefaultAssignThenInit', 'no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes cnt=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_CalcFieldsThenInit()
    var
        Item: Record "AFC Item";
    begin
        SeedCells();
        Item.Get('A');
        Clear(Item);
        Item.CalcFields(Cnt);
        Item.Init();
        Observer.Observe('CalcFieldsThenInit', StrSubstNo('%1', SixCnt(Item)));
        Observer.Expect('CalcFieldsThenInit', 'no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes cnt=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_NeverFetched_Nothing()
    var
        Item: Record "AFC Item";
    begin
        SeedCells();
        
        Observer.Observe('NeverFetched_Nothing', StrSubstNo('%1', SixCnt(Item)));
        Observer.Expect('NeverFetched_Nothing', 'no=No desc=No tag=No amt=No sysid=No cnt=No');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_NeverFetched_TransferFieldsFresh()
    var
        Item: Record "AFC Item";
        Other: Record "AFC Item";
    begin
        SeedCells();
        Item.TransferFields(Other);
        Observer.Observe('NeverFetched_TransferFieldsFresh', StrSubstNo('%1', SixCnt(Item)));
        Observer.Expect('NeverFetched_TransferFieldsFresh', 'no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes cnt=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_NeverFetched_CalcFieldsBlob()
    var
        Item: Record "AFC Item";
    begin
        SeedCells();
        Item.CalcFields(Data);
        Observer.Observe('NeverFetched_CalcFieldsBlob', StrSubstNo('%1', SixCnt(Item)));
        Observer.Expect('NeverFetched_CalcFieldsBlob', 'no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes cnt=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_NeverFetched_CalcSums()
    var
        Item: Record "AFC Item";
    begin
        SeedCells();
        Item.CalcSums(Amount);
        Observer.Observe('NeverFetched_CalcSums', StrSubstNo('%1', SixCnt(Item)));
        Observer.Expect('NeverFetched_CalcSums', 'no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes cnt=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_NeverFetched_SetPositionBlank()
    var
        Item: Record "AFC Item";
    begin
        SeedCells();
        Item.SetPosition('No.=CONST()');
        Observer.Observe('NeverFetched_SetPositionBlank', StrSubstNo('%1', SixCnt(Item)));
        Observer.Expect('NeverFetched_SetPositionBlank', 'no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes cnt=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_NeverFetched_FailedModify()
    var
        Item: Record "AFC Item";
    begin
        SeedCells();
        if Item.Modify() then;
        Observer.Observe('NeverFetched_FailedModify', StrSubstNo('%1', SixCnt(Item)));
        Observer.Expect('NeverFetched_FailedModify', 'no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes cnt=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_NeverFetched_FieldRefValidateDefault()
    var
        Item: Record "AFC Item";
        RR: RecordRef;
        F: FieldRef;
    begin
        SeedCells();
        RR.GetTable(Item);
        F := RR.Field(3);
        F.Validate('');
        RR.SetTable(Item);
        Observer.Observe('NeverFetched_FieldRefValidateDefault', StrSubstNo('%1', SixCnt(Item)));
        Observer.Expect('NeverFetched_FieldRefValidateDefault', 'no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes cnt=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_NeverFetched_FieldRefCalcField()
    var
        Item: Record "AFC Item";
        RR: RecordRef;
        F: FieldRef;
    begin
        SeedCells();
        RR.GetTable(Item);
        F := RR.Field(5);
        F.CalcField();
        RR.SetTable(Item);
        Observer.Observe('NeverFetched_FieldRefCalcField', StrSubstNo('%1', SixCnt(Item)));
        Observer.Expect('NeverFetched_FieldRefCalcField', 'no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes cnt=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_NeverFetched_FieldRefDefaultSetTable()
    var
        Item: Record "AFC Item";
        RR: RecordRef;
        F: FieldRef;
    begin
        SeedCells();
        RR.GetTable(Item);
        F := RR.Field(2);
        F.Value := '';
        RR.SetTable(Item);
        Observer.Observe('NeverFetched_FieldRefDefaultSetTable', StrSubstNo('%1', SixCnt(Item)));
        Observer.Expect('NeverFetched_FieldRefDefaultSetTable', 'no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes cnt=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_NeverFetched_FieldRefDefaultThenInit()
    var
        Item: Record "AFC Item";
        RR: RecordRef;
        F: FieldRef;
    begin
        SeedCells();
        RR.GetTable(Item);
        F := RR.Field(2);
        F.Value := '';
        RR.SetTable(Item);
        Item.Init();
        Observer.Observe('NeverFetched_FieldRefDefaultThenInit', StrSubstNo('%1', SixCnt(Item)));
        Observer.Expect('NeverFetched_FieldRefDefaultThenInit', 'no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes cnt=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_NeverFetched_CalcFieldsThenInit()
    var
        Item: Record "AFC Item";
    begin
        SeedCells();
        Item.CalcFields(Cnt);
        Item.Init();
        Observer.Observe('NeverFetched_CalcFieldsThenInit', StrSubstNo('%1', SixCnt(Item)));
        Observer.Expect('NeverFetched_CalcFieldsThenInit', 'no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes cnt=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_NeverFetched_CalcFieldsThenCopy()
    var
        Item: Record "AFC Item";
        Other: Record "AFC Item";
    begin
        SeedCells();
        Item.CalcFields(Cnt);
        Other := Item;
        Item := Other;
        Observer.Observe('NeverFetched_CalcFieldsThenCopy', StrSubstNo('%1', SixCnt(Item)));
        Observer.Expect('NeverFetched_CalcFieldsThenCopy', 'no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes cnt=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_NeverFetched_ClearAfterCalcFields()
    var
        Item: Record "AFC Item";
    begin
        SeedCells();
        Item.CalcFields(Cnt);
        Clear(Item);
        Observer.Observe('NeverFetched_ClearAfterCalcFields', StrSubstNo('%1', SixCnt(Item)));
        Observer.Expect('NeverFetched_ClearAfterCalcFields', 'no=No desc=No tag=No amt=No sysid=No cnt=No');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_NeverFetched_AssignThenInit()
    var
        Item: Record "AFC Item";
    begin
        SeedCells();
        Item.Description := 'x';
        Item.Init();
        Observer.Observe('NeverFetched_AssignThenInit', StrSubstNo('%1', SixCnt(Item)));
        Observer.Expect('NeverFetched_AssignThenInit', 'no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes cnt=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_NeverFetched_AssignDefaultThenInit()
    var
        Item: Record "AFC Item";
    begin
        SeedCells();
        Item.Description := '';
        Item.Init();
        Observer.Observe('NeverFetched_AssignDefaultThenInit', StrSubstNo('%1', SixCnt(Item)));
        Observer.Expect('NeverFetched_AssignDefaultThenInit', 'no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes cnt=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_NeverFetched_ValidateThenInit()
    var
        Item: Record "AFC Item";
    begin
        SeedCells();
        Item.Validate(Description, 'x');
        Item.Init();
        Observer.Observe('NeverFetched_ValidateThenInit', StrSubstNo('%1', SixCnt(Item)));
        Observer.Expect('NeverFetched_ValidateThenInit', 'no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes cnt=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_NeverFetched_AssignKeyThenInit()
    var
        Item: Record "AFC Item";
    begin
        SeedCells();
        Item."No." := 'B';
        Item.Init();
        Observer.Observe('NeverFetched_AssignKeyThenInit', StrSubstNo('%1', SixCnt(Item)));
        Observer.Expect('NeverFetched_AssignKeyThenInit', 'no=Yes desc=Yes tag=Yes amt=Yes sysid=Yes cnt=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_NeverFetched_InitThenNothing()
    var
        Item: Record "AFC Item";
    begin
        SeedCells();
        Item.Init();
        Observer.Observe('NeverFetched_InitThenNothing', StrSubstNo('%1', SixCnt(Item)));
        Observer.Expect('NeverFetched_InitThenNothing', 'no=No desc=No tag=No amt=No sysid=No cnt=No');
        Observer.Verify();
    end;
}
