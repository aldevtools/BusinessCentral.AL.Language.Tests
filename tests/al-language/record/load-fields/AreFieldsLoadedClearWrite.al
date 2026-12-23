// BC Documentation: Record.AreFieldsLoaded method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-arefieldsloaded-method
// Scope: what AreFieldsLoaded answers after Clear() of a fetched record variable and a later write to it (al-runner issue 10002).
// Fixtures used: own table and two event subscribers in this file.
// Probe: written against observed behavior of BC 27.5, 28.5 and 29.0 (same answers on all three).
// Facts: Clear alone answers No for every field. Any write after it (an assignment, also of the default value, Validate,
//   TransferFields, Insert, Modify, an Init after an assignment) answers Yes for every field, system fields included.
//   The same after a partial Get, FindSet, the variable's own Insert, and on a temporary record. Init with no earlier write stays No.

table 97860 "AFC Item"
{
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Description; Text[50]) { }
        field(3; Tag; Code[20]) { }
        field(4; Amount; Decimal) { }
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
}
