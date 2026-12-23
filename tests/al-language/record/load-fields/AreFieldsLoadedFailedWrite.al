// BC Documentation: Record.AreFieldsLoaded method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-arefieldsloaded-method
// Scope: which failed and successful writes make AreFieldsLoaded answer Yes, per method (al-runner issue 10002).
// Fixtures used: own tables and codeunits in this file.
// Probe: written against observed behavior of BC 28.5.
// Facts: the record is marked when a value goes into it. A failed conversion, a failed Evaluate, a failed SetPosition and a
//   var parameter that is not assigned leave no mark. A failed Insert marks a database record, not a temporary one. A := from
//   a record that was never fetched leaves source and copy unmarked.
// Test names end in FC (fetched, then Clear), NF (never fetched), TFC and TNF (the same on a temporary record). Another
//   mode than FC is listed only where its answer differs.

table 97864 "AFF Item"
{
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Description; Text[50]) { }
        field(3; Tag; Code[20])
        {
            trigger OnValidate()
            var
                Ctl: Codeunit "AFF Ctl";
            begin
                Ctl.Add('val', Six(Rec), Six(xRec));
                if Ctl.Fails() then
                    Error('ERRVAL');
            end;
        }
        field(4; Amount; Decimal) { }
        field(6; Data; Blob) { }
        field(5; Cnt; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("AFF Item" where(Tag = field(Tag)));
        }
    }
    keys { key(PK; "No.") { Clustered = true; } }

    trigger OnInsert()
    var
        Ctl: Codeunit "AFF Ctl";
    begin
        Ctl.Add('ins', Six(Rec), Six(xRec));
        if Ctl.Fails() then
            Error('ERRINS');
    end;

    trigger OnModify()
    var
        Ctl: Codeunit "AFF Ctl";
    begin
        Ctl.Add('mod', Six(Rec), Six(xRec));
        if Ctl.Fails() then
            Error('ERRMOD');
    end;

    trigger OnDelete()
    var
        Ctl: Codeunit "AFF Ctl";
    begin
        Ctl.Add('del', Six(Rec), Six(xRec));
        if Ctl.Fails() then
            Error('ERRDEL');
    end;

    trigger OnRename()
    var
        Ctl: Codeunit "AFF Ctl";
    begin
        Ctl.Add('ren', Six(Rec), Six(xRec));
        if Ctl.Fails() then
            Error('ERRREN');
    end;

    procedure Six(var Item: Record "AFF Item"): Text
    begin
        exit(YN(Item.AreFieldsLoaded(Item."No.")) + YN(Item.AreFieldsLoaded(Item.Description)) +
            YN(Item.AreFieldsLoaded(Item.Tag)) + YN(Item.AreFieldsLoaded(Item.Amount)) +
            YN(Item.AreFieldsLoaded(Item.SystemId)) + YN(Item.AreFieldsLoaded(Item.Cnt)));
    end;

    procedure YN(B: Boolean): Text
    begin
        if B then
            exit('Y');
        exit('n');
    end;
}

table 97865 "AFF Wide"
{
    fields
    {
        field(1; "No."; Code[40]) { }
        field(2; Description; Text[100]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 97866 "AFF Other Type"
{
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Description; Integer) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

codeunit 97938 "AFF Ctl"
{
    SingleInstance = true;

    var
        Log: Text;
        On: Boolean;
        Fail: Boolean;

    procedure Start(NewFail: Boolean)
    begin
        Log := '';
        On := true;
        Fail := NewFail;
    end;

    procedure Stop(): Text
    begin
        On := false;
        exit(Log);
    end;

    procedure Fails(): Boolean
    begin
        exit(On and Fail);
    end;

    procedure Add(What: Text; R: Text; X: Text)
    begin
        if On then
            Log += What + ':' + R + '/' + X + ';';
    end;
}

codeunit 97939 "AFF Sub"
{
    [EventSubscriber(ObjectType::Table, Database::"AFF Item", 'OnBeforeModifyEvent', '', false, false)]
    local procedure BeforeModify(var Rec: Record "AFF Item"; var xRec: Record "AFF Item")
    var
        Ctl: Codeunit "AFF Ctl";
    begin
        Ctl.Add('bmod', Rec.Six(Rec), Rec.Six(xRec));
    end;

    [EventSubscriber(ObjectType::Table, Database::"AFF Item", 'OnAfterModifyEvent', '', false, false)]
    local procedure AfterModify(var Rec: Record "AFF Item"; var xRec: Record "AFF Item")
    var
        Ctl: Codeunit "AFF Ctl";
    begin
        Ctl.Add('amod', Rec.Six(Rec), Rec.Six(xRec));
    end;

    [EventSubscriber(ObjectType::Table, Database::"AFF Item", 'OnBeforeInsertEvent', '', false, false)]
    local procedure BeforeInsert(var Rec: Record "AFF Item")
    var
        Ctl: Codeunit "AFF Ctl";
    begin
        Ctl.Add('bins', Rec.Six(Rec), '');
    end;

    [EventSubscriber(ObjectType::Table, Database::"AFF Item", 'OnBeforeValidateEvent', 'Tag', false, false)]
    local procedure BeforeValidate(var Rec: Record "AFF Item"; var xRec: Record "AFF Item")
    var
        Ctl: Codeunit "AFF Ctl";
    begin
        Ctl.Add('bval', Rec.Six(Rec), Rec.Six(xRec));
    end;

    [EventSubscriber(ObjectType::Table, Database::"AFF Item", 'OnAfterValidateEvent', 'Tag', false, false)]
    local procedure AfterValidate(var Rec: Record "AFF Item"; var xRec: Record "AFF Item")
    var
        Ctl: Codeunit "AFF Ctl";
    begin
        Ctl.Add('aval', Rec.Six(Rec), Rec.Six(xRec));
    end;
}

codeunit 97940 "AFF Loaded Failed Write Tests"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";


    local procedure Seed(var Item: Record "AFF Item")
    begin
        Item.DeleteAll();
        Item.Init();
        Item."No." := '';
        Item.Insert();
        Item."No." := 'A';
        Item.Description := 'First';
        Item.Tag := 'T1';
        Item.Amount := 5;
        Item.Insert();
        Item."No." := 'C';
        Item.Insert();
    end;

    local procedure SeedNoBlank(var Item: Record "AFF Item")
    begin
        Seed(Item);
        Item.Get('');
        Item.Delete();
    end;

    local procedure RSix(var RR: RecordRef): Text
    var
        Item: Record "AFF Item";
    begin
        exit(Item.YN(RR.AreFieldsLoaded(1)) + Item.YN(RR.AreFieldsLoaded(2)) + Item.YN(RR.AreFieldsLoaded(3)) +
            Item.YN(RR.AreFieldsLoaded(4)) + Item.YN(RR.AreFieldsLoaded(RR.SystemIdNo())) + Item.YN(RR.AreFieldsLoaded(5)));
    end;

    local procedure DoNothing(var V: Text[50])
    begin
    end;

    local procedure ReadOnly(var V: Text[50]): Integer
    begin
        exit(StrLen(V));
    end;

    local procedure AssignSame(var V: Text[50])
    begin
        V := V;
    end;

    local procedure RecNoAssign(var Item: Record "AFF Item")
    begin
    end;

    [TryFunction]
    local procedure TryValidate(var Item: Record "AFF Item"; V: Code[20])
    begin
        Item.Validate(Tag, V);
    end;

    [Test]
    procedure Nothing_FC()
    var
        Item: Record "AFF Item";
        Other: Record "AFF Item";
        Fresh: Record "AFF Item";
        Ctl: Codeunit "AFF Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Observer.Observe('Nothing_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5}', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err));
        Observer.Expect('Nothing_FC', 'OBS n before=nnnnnn rec=nnnnnn log= {}');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_FC()
    var
        Item: Record "AFF Item";
        Other: Record "AFF Item";
        Fresh: Record "AFF Item";
        Ctl: Codeunit "AFF Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Item.Description := 'x';
        Observer.Observe('Assign_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5}', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err));
        Observer.Expect('Assign_FC', 'OBS n before=nnnnnn rec=YYYYYY log= {}');
        Observer.Verify();
    end;

    [Test]
    procedure AssignDefault_FC()
    var
        Item: Record "AFF Item";
        Other: Record "AFF Item";
        Fresh: Record "AFF Item";
        Ctl: Codeunit "AFF Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Item.Description := '';
        Observer.Observe('AssignDefault_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5}', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err));
        Observer.Expect('AssignDefault_FC', 'OBS n before=nnnnnn rec=YYYYYY log= {}');
        Observer.Verify();
    end;

    [Test]
    procedure InsertFails_FC()
    var
        Item: Record "AFF Item";
        Other: Record "AFF Item";
        Fresh: Record "AFF Item";
        Ctl: Codeunit "AFF Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Ctl.Start(false);
        Ok := Item.Insert();
        Observer.Observe('InsertFails_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5}', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err));
        Observer.Expect('InsertFails_FC', 'OBS n before=nnnnnn rec=YYYYYY log=bins:YYYYYY/; {}');
        Observer.Verify();
    end;

    [Test]
    procedure InsertFails_TFC()
    var
        Item: Record "AFF Item" temporary;
        Fresh: Record "AFF Item";
        Ctl: Codeunit "AFF Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Seed(Item);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Ctl.Start(false);
        Ok := Item.Insert();
        Observer.Observe('InsertFails_TFC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5}', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err));
        Observer.Expect('InsertFails_TFC', 'OBS n before=nnnnnn rec=nnnnnn log=bins:nnnnnn/; {}');
        Observer.Verify();
    end;

    [Test]
    procedure InsertFailsAssert_FC()
    var
        Item: Record "AFF Item";
        Other: Record "AFF Item";
        Fresh: Record "AFF Item";
        Ctl: Codeunit "AFF Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Ctl.Start(false);
        asserterror Item.Insert();
        Err := GetLastErrorText();
        Observer.Observe('InsertFailsAssert_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5}', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err));
        Observer.Expect('InsertFailsAssert_FC', 'OBS n before=nnnnnn rec=YYYYYY log=bins:YYYYYY/; {The record in table AFF Item already exists. Identification fields and values: No.=''''}');
        Observer.Verify();
    end;

    [Test]
    procedure InsertFailsAssert_TFC()
    var
        Item: Record "AFF Item" temporary;
        Fresh: Record "AFF Item";
        Ctl: Codeunit "AFF Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Seed(Item);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Ctl.Start(false);
        asserterror Item.Insert();
        Err := GetLastErrorText();
        Observer.Observe('InsertFailsAssert_TFC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5}', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err));
        Observer.Expect('InsertFailsAssert_TFC', 'OBS n before=nnnnnn rec=nnnnnn log=bins:nnnnnn/; {The record in table AFF Item already exists. Identification fields and values: No.=''''}');
        Observer.Verify();
    end;

    [Test]
    procedure InsertTrigErr_FC()
    var
        Item: Record "AFF Item";
        Other: Record "AFF Item";
        Fresh: Record "AFF Item";
        Ctl: Codeunit "AFF Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        SeedNoBlank(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Ctl.Start(true);
        asserterror Item.Insert(true);
        Err := GetLastErrorText();
        Observer.Observe('InsertTrigErr_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5}', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err));
        Observer.Expect('InsertTrigErr_FC', 'OBS n before=nnnnnn rec=YYYYYY log=bins:YYYYYY/;ins:YYYYYY/nnnnnn; {ERRINS}');
        Observer.Verify();
    end;

    [Test]
    procedure InsertTrigErr_TFC()
    var
        Item: Record "AFF Item" temporary;
        Fresh: Record "AFF Item";
        Ctl: Codeunit "AFF Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        SeedNoBlank(Item);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Ctl.Start(true);
        asserterror Item.Insert(true);
        Err := GetLastErrorText();
        Observer.Observe('InsertTrigErr_TFC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5}', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err));
        Observer.Expect('InsertTrigErr_TFC', 'OBS n before=nnnnnn rec=nnnnnn log=bins:nnnnnn/;ins:nnnnnn/nnnnnn; {ERRINS}');
        Observer.Verify();
    end;

    [Test]
    procedure InsertTrigErr_TNF()
    var
        Item: Record "AFF Item" temporary;
        Other: Record "AFF Item";
        Fresh: Record "AFF Item";
        Ctl: Codeunit "AFF Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        SeedNoBlank(Other);
        Before := Fresh.Six(Item);
        Ctl.Start(true);
        asserterror Item.Insert(true);
        Err := GetLastErrorText();
        Observer.Observe('InsertTrigErr_TNF', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5}', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err));
        Observer.Expect('InsertTrigErr_TNF', 'OBS n before=nnnnnn rec=nnnnnn log=bins:nnnnnn/;ins:nnnnnn/nnnnnn; {ERRINS}');
        Observer.Verify();
    end;

    [Test]
    procedure InsertTrigOk_FC()
    var
        Item: Record "AFF Item";
        Other: Record "AFF Item";
        Fresh: Record "AFF Item";
        Ctl: Codeunit "AFF Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        SeedNoBlank(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Ctl.Start(false);
        Ok := Item.Insert(true);
        Observer.Observe('InsertTrigOk_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5}', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err));
        Observer.Expect('InsertTrigOk_FC', 'OBS Y before=nnnnnn rec=YYYYYY log=bins:YYYYYY/;ins:YYYYYY/nnnnnn; {}');
        Observer.Verify();
    end;

    [Test]
    procedure InsertTrigOk_TFC()
    var
        Item: Record "AFF Item" temporary;
        Fresh: Record "AFF Item";
        Ctl: Codeunit "AFF Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        SeedNoBlank(Item);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Ctl.Start(false);
        Ok := Item.Insert(true);
        Observer.Observe('InsertTrigOk_TFC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5}', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err));
        Observer.Expect('InsertTrigOk_TFC', 'OBS Y before=nnnnnn rec=YYYYYY log=bins:nnnnnn/;ins:nnnnnn/nnnnnn; {}');
        Observer.Verify();
    end;

    [Test]
    procedure InsertTrigOk_TNF()
    var
        Item: Record "AFF Item" temporary;
        Other: Record "AFF Item";
        Fresh: Record "AFF Item";
        Ctl: Codeunit "AFF Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        SeedNoBlank(Other);
        Before := Fresh.Six(Item);
        Ctl.Start(false);
        Ok := Item.Insert(true);
        Observer.Observe('InsertTrigOk_TNF', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5}', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err));
        Observer.Expect('InsertTrigOk_TNF', 'OBS Y before=nnnnnn rec=YYYYYY log=bins:nnnnnn/;ins:nnnnnn/nnnnnn; {}');
        Observer.Verify();
    end;

    [Test]
    procedure RefInsertFails_FC()
    var
        Item: Record "AFF Item";
        Other: Record "AFF Item";
        Fresh: Record "AFF Item";
        Ctl: Codeunit "AFF Ctl";
        RR: RecordRef;
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        RR.GetTable(Item);
        Before := RSix(RR);
        Ctl.Start(false);
        Ok := RR.Insert();
        Observer.Observe('RefInsertFails_FC', StrSubstNo('OBS %1 before=%2 rr=%3 log=%4 {%5}', Fresh.YN(Ok), Before, RSix(RR), Ctl.Stop(), Err));
        Observer.Expect('RefInsertFails_FC', 'OBS n before=nnnnnn rr=YYYYYY log=bins:YYYYYY/; {}');
        Observer.Verify();
    end;

    [Test]
    procedure RefInsertFails_TFC()
    var
        Item: Record "AFF Item" temporary;
        Fresh: Record "AFF Item";
        Ctl: Codeunit "AFF Ctl";
        RR: RecordRef;
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Seed(Item);
        Item.Get('A');
        Clear(Item);
        RR.GetTable(Item);
        Before := RSix(RR);
        Ctl.Start(false);
        Ok := RR.Insert();
        Observer.Observe('RefInsertFails_TFC', StrSubstNo('OBS %1 before=%2 rr=%3 log=%4 {%5}', Fresh.YN(Ok), Before, RSix(RR), Ctl.Stop(), Err));
        Observer.Expect('RefInsertFails_TFC', 'OBS n before=nnnnnn rr=nnnnnn log=bins:nnnnnn/; {}');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyFails_FC()
    var
        Item: Record "AFF Item";
        Other: Record "AFF Item";
        Fresh: Record "AFF Item";
        Ctl: Codeunit "AFF Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        SeedNoBlank(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Ctl.Start(false);
        Ok := Item.Modify();
        Observer.Observe('ModifyFails_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5}', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err));
        Observer.Expect('ModifyFails_FC', 'OBS n before=nnnnnn rec=YYYYYY log=bmod:nnnnnn/nnnnnn; {}');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyTrigErr_FC()
    var
        Item: Record "AFF Item";
        Other: Record "AFF Item";
        Fresh: Record "AFF Item";
        Ctl: Codeunit "AFF Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Ctl.Start(true);
        asserterror Item.Modify(true);
        Err := GetLastErrorText();
        Observer.Observe('ModifyTrigErr_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5}', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err));
        Observer.Expect('ModifyTrigErr_FC', 'OBS n before=nnnnnn rec=nnnnnn log=bmod:nnnnnn/nnnnnn;mod:nnnnnn/nnnnnn; {ERRMOD}');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyTrigOk_FC()
    var
        Item: Record "AFF Item";
        Other: Record "AFF Item";
        Fresh: Record "AFF Item";
        Ctl: Codeunit "AFF Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Ctl.Start(false);
        Ok := Item.Modify(true);
        Observer.Observe('ModifyTrigOk_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5}', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err));
        Observer.Expect('ModifyTrigOk_FC', 'OBS Y before=nnnnnn rec=YYYYYY log=bmod:nnnnnn/nnnnnn;mod:nnnnnn/nnnnnn;amod:YYYYYY/nnnnnn; {}');
        Observer.Verify();
    end;

    [Test]
    procedure RefModifyFails_FC()
    var
        Item: Record "AFF Item";
        Other: Record "AFF Item";
        Fresh: Record "AFF Item";
        Ctl: Codeunit "AFF Ctl";
        RR: RecordRef;
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        SeedNoBlank(Other);
        Item.Get('A');
        Clear(Item);
        RR.GetTable(Item);
        Before := RSix(RR);
        Ctl.Start(false);
        Ok := RR.Modify();
        Observer.Observe('RefModifyFails_FC', StrSubstNo('OBS %1 before=%2 rr=%3 log=%4 {%5}', Fresh.YN(Ok), Before, RSix(RR), Ctl.Stop(), Err));
        Observer.Expect('RefModifyFails_FC', 'OBS n before=nnnnnn rr=YYYYYY log=bmod:nnnnnn/nnnnnn; {}');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteFails_FC()
    var
        Item: Record "AFF Item";
        Other: Record "AFF Item";
        Fresh: Record "AFF Item";
        Ctl: Codeunit "AFF Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        SeedNoBlank(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Ctl.Start(false);
        Ok := Item.Delete();
        Observer.Observe('DeleteFails_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5}', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err));
        Observer.Expect('DeleteFails_FC', 'OBS n before=nnnnnn rec=nnnnnn log= {}');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteTrigOk_FC()
    var
        Item: Record "AFF Item";
        Other: Record "AFF Item";
        Fresh: Record "AFF Item";
        Ctl: Codeunit "AFF Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Ctl.Start(false);
        Ok := Item.Delete(true);
        Observer.Observe('DeleteTrigOk_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5}', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err));
        Observer.Expect('DeleteTrigOk_FC', 'OBS Y before=nnnnnn rec=nnnnnn log=del:nnnnnn/nnnnnn; {}');
        Observer.Verify();
    end;

    [Test]
    procedure RenameNoRow_FC()
    var
        Item: Record "AFF Item";
        Other: Record "AFF Item";
        Fresh: Record "AFF Item";
        Ctl: Codeunit "AFF Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        SeedNoBlank(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Ctl.Start(false);
        Ok := Item.Rename('Z');
        Observer.Observe('RenameNoRow_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5}', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err));
        Observer.Expect('RenameNoRow_FC', 'OBS n before=nnnnnn rec=nnnnnn log=ren:YYYYYY/nnnnnn; {}');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTrigOk_FC()
    var
        Item: Record "AFF Item";
        Other: Record "AFF Item";
        Fresh: Record "AFF Item";
        Ctl: Codeunit "AFF Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Ctl.Start(false);
        Ok := Item.Rename('Z');
        Observer.Observe('RenameTrigOk_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5}', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err));
        Observer.Expect('RenameTrigOk_FC', 'OBS Y before=nnnnnn rec=YYYYYY log=ren:YYYYYY/nnnnnn; {}');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyAll_FC()
    var
        Item: Record "AFF Item";
        Other: Record "AFF Item";
        Fresh: Record "AFF Item";
        Ctl: Codeunit "AFF Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Item.ModifyAll(Amount, 7);
        Observer.Observe('ModifyAll_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5}', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err));
        Observer.Expect('ModifyAll_FC', 'OBS n before=nnnnnn rec=nnnnnn log=ren:YYYYYY/nnnnnn; {}');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAll_FC()
    var
        Item: Record "AFF Item";
        Other: Record "AFF Item";
        Fresh: Record "AFF Item";
        Ctl: Codeunit "AFF Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Item.DeleteAll();
        Observer.Observe('DeleteAll_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5}', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err));
        Observer.Expect('DeleteAll_FC', 'OBS n before=nnnnnn rec=nnnnnn log=ren:YYYYYY/nnnnnn; {}');
        Observer.Verify();
    end;

    [Test]
    procedure ValidateErr_FC()
    var
        Item: Record "AFF Item";
        Other: Record "AFF Item";
        Fresh: Record "AFF Item";
        Ctl: Codeunit "AFF Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Ctl.Start(true);
        asserterror Item.Validate(Tag, 'X');
        Err := GetLastErrorText();
        Observer.Observe('ValidateErr_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5}', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err));
        Observer.Expect('ValidateErr_FC', 'OBS n before=nnnnnn rec=YYYYYY log=bval:YYYYYY/nnnnnn;val:YYYYYY/nnnnnn; {ERRVAL}');
        Observer.Verify();
    end;

    [Test]
    procedure ValidateErrDefault_FC()
    var
        Item: Record "AFF Item";
        Other: Record "AFF Item";
        Fresh: Record "AFF Item";
        Ctl: Codeunit "AFF Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Ctl.Start(true);
        asserterror Item.Validate(Tag, '');
        Err := GetLastErrorText();
        Observer.Observe('ValidateErrDefault_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5}', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err));
        Observer.Expect('ValidateErrDefault_FC', 'OBS n before=nnnnnn rec=YYYYYY log=bval:YYYYYY/nnnnnn;val:YYYYYY/nnnnnn; {ERRVAL}');
        Observer.Verify();
    end;

    [Test]
    procedure ValidateTooLong_FC()
    var
        Item: Record "AFF Item";
        Other: Record "AFF Item";
        Fresh: Record "AFF Item";
        Ctl: Codeunit "AFF Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Ctl.Start(false);
        asserterror Item.Validate(Tag, 'ABCDEFGHIJKLMNOPQRSTUVWXYZ');
        Err := GetLastErrorText();
        Observer.Observe('ValidateTooLong_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5}', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err));
        Observer.Expect('ValidateTooLong_FC', 'OBS n before=nnnnnn rec=nnnnnn log= {The length of the string is 26, but it must be less than or equal to 20 characters. Value: ABCDEFGHIJKLMNOPQRSTUVWXYZ}');
        Observer.Verify();
    end;

    [Test]
    procedure ValidateOk_FC()
    var
        Item: Record "AFF Item";
        Other: Record "AFF Item";
        Fresh: Record "AFF Item";
        Ctl: Codeunit "AFF Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Ctl.Start(false);
        Item.Validate(Tag, 'X');
        Observer.Observe('ValidateOk_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5}', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err));
        Observer.Expect('ValidateOk_FC', 'OBS n before=nnnnnn rec=YYYYYY log=bval:YYYYYY/nnnnnn;val:YYYYYY/nnnnnn;aval:YYYYYY/nnnnnn; {}');
        Observer.Verify();
    end;

    [Test]
    procedure ValidateOkDefault_FC()
    var
        Item: Record "AFF Item";
        Other: Record "AFF Item";
        Fresh: Record "AFF Item";
        Ctl: Codeunit "AFF Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Ctl.Start(false);
        Item.Validate(Tag, '');
        Observer.Observe('ValidateOkDefault_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5}', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err));
        Observer.Expect('ValidateOkDefault_FC', 'OBS n before=nnnnnn rec=YYYYYY log=bval:YYYYYY/nnnnnn;val:YYYYYY/nnnnnn;aval:YYYYYY/nnnnnn; {}');
        Observer.Verify();
    end;

    [Test]
    procedure ValidateNoValue_FC()
    var
        Item: Record "AFF Item";
        Other: Record "AFF Item";
        Fresh: Record "AFF Item";
        Ctl: Codeunit "AFF Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Ctl.Start(false);
        Item.Validate(Tag);
        Observer.Observe('ValidateNoValue_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5}', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err));
        Observer.Expect('ValidateNoValue_FC', 'OBS n before=nnnnnn rec=YYYYYY log=bval:YYYYYY/nnnnnn;val:YYYYYY/nnnnnn;aval:YYYYYY/nnnnnn; {}');
        Observer.Verify();
    end;

    [Test]
    procedure ValidateTry_FC()
    var
        Item: Record "AFF Item";
        Other: Record "AFF Item";
        Fresh: Record "AFF Item";
        Ctl: Codeunit "AFF Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Ctl.Start(true);
        Ok := TryValidate(Item, '');
        Observer.Observe('ValidateTry_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5}', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err));
        Observer.Expect('ValidateTry_FC', 'OBS n before=nnnnnn rec=YYYYYY log=bval:YYYYYY/nnnnnn;val:YYYYYY/nnnnnn; {}');
        Observer.Verify();
    end;

    [Test]
    procedure RefValidateErr_FC()
    var
        Item: Record "AFF Item";
        Other: Record "AFF Item";
        Fresh: Record "AFF Item";
        Ctl: Codeunit "AFF Ctl";
        RR: RecordRef;
        F: FieldRef;
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        RR.GetTable(Item);
        Before := RSix(RR);
        F := RR.Field(3);
        Ctl.Start(true);
        asserterror F.Validate('X');
        Err := GetLastErrorText();
        Observer.Observe('RefValidateErr_FC', StrSubstNo('OBS %1 before=%2 rr=%3 log=%4 {%5}', Fresh.YN(Ok), Before, RSix(RR), Ctl.Stop(), Err));
        Observer.Expect('RefValidateErr_FC', 'OBS n before=nnnnnn rr=YYYYYY log=bval:YYYYYY/nnnnnn;val:YYYYYY/nnnnnn; {ERRVAL}');
        Observer.Verify();
    end;

    [Test]
    procedure RefValidateErrDefault_FC()
    var
        Item: Record "AFF Item";
        Other: Record "AFF Item";
        Fresh: Record "AFF Item";
        Ctl: Codeunit "AFF Ctl";
        RR: RecordRef;
        F: FieldRef;
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        RR.GetTable(Item);
        Before := RSix(RR);
        F := RR.Field(3);
        Ctl.Start(true);
        asserterror F.Validate('');
        Err := GetLastErrorText();
        Observer.Observe('RefValidateErrDefault_FC', StrSubstNo('OBS %1 before=%2 rr=%3 log=%4 {%5}', Fresh.YN(Ok), Before, RSix(RR), Ctl.Stop(), Err));
        Observer.Expect('RefValidateErrDefault_FC', 'OBS n before=nnnnnn rr=YYYYYY log=bval:YYYYYY/nnnnnn;val:YYYYYY/nnnnnn; {ERRVAL}');
        Observer.Verify();
    end;

    [Test]
    procedure RefValidateTooLong_FC()
    var
        Item: Record "AFF Item";
        Other: Record "AFF Item";
        Fresh: Record "AFF Item";
        Ctl: Codeunit "AFF Ctl";
        RR: RecordRef;
        F: FieldRef;
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        RR.GetTable(Item);
        Before := RSix(RR);
        F := RR.Field(3);
        Ctl.Start(false);
        asserterror F.Validate('ABCDEFGHIJKLMNOPQRSTUVWXYZ');
        Err := GetLastErrorText();
        Observer.Observe('RefValidateTooLong_FC', StrSubstNo('OBS %1 before=%2 rr=%3 log=%4 {%5}', Fresh.YN(Ok), Before, RSix(RR), Ctl.Stop(), Err));
        Observer.Expect('RefValidateTooLong_FC', 'OBS n before=nnnnnn rr=nnnnnn log= {The length of the string is 26, but it must be less than or equal to 20 characters. Value: ABCDEFGHIJKLMNOPQRSTUVWXYZ}');
        Observer.Verify();
    end;

    [Test]
    procedure RefValidateOkDefault_FC()
    var
        Item: Record "AFF Item";
        Other: Record "AFF Item";
        Fresh: Record "AFF Item";
        Ctl: Codeunit "AFF Ctl";
        RR: RecordRef;
        F: FieldRef;
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        RR.GetTable(Item);
        Before := RSix(RR);
        F := RR.Field(3);
        Ctl.Start(false);
        F.Validate('');
        Observer.Observe('RefValidateOkDefault_FC', StrSubstNo('OBS %1 before=%2 rr=%3 log=%4 {%5}', Fresh.YN(Ok), Before, RSix(RR), Ctl.Stop(), Err));
        Observer.Expect('RefValidateOkDefault_FC', 'OBS n before=nnnnnn rr=YYYYYY log=bval:YYYYYY/nnnnnn;val:YYYYYY/nnnnnn;aval:YYYYYY/nnnnnn; {}');
        Observer.Verify();
    end;

    [Test]
    procedure RefValueTooLong_FC()
    var
        Item: Record "AFF Item";
        Other: Record "AFF Item";
        Fresh: Record "AFF Item";
        Ctl: Codeunit "AFF Ctl";
        RR: RecordRef;
        F: FieldRef;
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        RR.GetTable(Item);
        Before := RSix(RR);
        F := RR.Field(3);
        Ctl.Start(false);
        asserterror F.Value := 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
        Err := GetLastErrorText();
        Observer.Observe('RefValueTooLong_FC', StrSubstNo('OBS %1 before=%2 rr=%3 log=%4 {%5}', Fresh.YN(Ok), Before, RSix(RR), Ctl.Stop(), Err));
        Observer.Expect('RefValueTooLong_FC', 'OBS n before=nnnnnn rr=nnnnnn log= {The length of the string is 26, but it must be less than or equal to 20 characters. Value: ABCDEFGHIJKLMNOPQRSTUVWXYZ}');
        Observer.Verify();
    end;

    [Test]
    procedure RefCalcSum_FC()
    var
        Item: Record "AFF Item";
        Other: Record "AFF Item";
        Fresh: Record "AFF Item";
        Ctl: Codeunit "AFF Ctl";
        RR: RecordRef;
        F: FieldRef;
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        RR.GetTable(Item);
        Before := RSix(RR);
        F := RR.Field(4);
        F.CalcSum();
        Err := Format(F.Value);
        Observer.Observe('RefCalcSum_FC', StrSubstNo('OBS %1 before=%2 rr=%3 log=%4 {%5}', Fresh.YN(Ok), Before, RSix(RR), Ctl.Stop(), Err));
        Observer.Expect('RefCalcSum_FC', 'OBS n before=nnnnnn rr=YYYYYY log= {10}');
        Observer.Verify();
    end;

    [Test]
    procedure RefCalcSum_TNF()
    var
        Item: Record "AFF Item" temporary;
        Other: Record "AFF Item";
        Fresh: Record "AFF Item";
        Ctl: Codeunit "AFF Ctl";
        RR: RecordRef;
        F: FieldRef;
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Seed(Other);
        RR.GetTable(Item);
        Before := RSix(RR);
        F := RR.Field(4);
        F.CalcSum();
        Err := Format(F.Value);
        Observer.Observe('RefCalcSum_TNF', StrSubstNo('OBS %1 before=%2 rr=%3 log=%4 {%5}', Fresh.YN(Ok), Before, RSix(RR), Ctl.Stop(), Err));
        Observer.Expect('RefCalcSum_TNF', 'OBS n before=nnnnnn rr=YYYYYY log= {0}');
        Observer.Verify();
    end;

    [Test]
    procedure RefCalcField_FC()
    var
        Item: Record "AFF Item";
        Other: Record "AFF Item";
        Fresh: Record "AFF Item";
        Ctl: Codeunit "AFF Ctl";
        RR: RecordRef;
        F: FieldRef;
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        RR.GetTable(Item);
        Before := RSix(RR);
        F := RR.Field(5);
        F.CalcField();
        Err := Format(F.Value);
        Observer.Observe('RefCalcField_FC', StrSubstNo('OBS %1 before=%2 rr=%3 log=%4 {%5}', Fresh.YN(Ok), Before, RSix(RR), Ctl.Stop(), Err));
        Observer.Expect('RefCalcField_FC', 'OBS n before=nnnnnn rr=YYYYYY log= {1}');
        Observer.Verify();
    end;

    [Test]
    procedure RefCalcSumFails_FC()
    var
        Item: Record "AFF Item";
        Other: Record "AFF Item";
        Fresh: Record "AFF Item";
        Ctl: Codeunit "AFF Ctl";
        RR: RecordRef;
        F: FieldRef;
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        RR.GetTable(Item);
        Before := RSix(RR);
        F := RR.Field(3);
        Ctl.Start(false);
        asserterror F.CalcSum();
        Err := GetLastErrorText();
        Observer.Observe('RefCalcSumFails_FC', StrSubstNo('OBS %1 before=%2 rr=%3 log=%4 {%5}', Fresh.YN(Ok), Before, RSix(RR), Ctl.Stop(), Err));
        Observer.Expect('RefCalcSumFails_FC', 'OBS n before=nnnnnn rr=nnnnnn log= {Cannot calculate a sum of the values in the Tag field in the AFF Item table because one or more values are not normal numeric fields.}');
        Observer.Verify();
    end;

    [Test]
    procedure TransferTooLongSecond_FC()
    var
        Item: Record "AFF Item";
        Other: Record "AFF Item";
        Fresh: Record "AFF Item";
        Wide: Record "AFF Wide";
        Ctl: Codeunit "AFF Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Wide."No." := 'Q';
        Wide.Description := PadStr('', 80, 'x');
        Ctl.Start(false);
        asserterror Item.TransferFields(Wide);
        Err := GetLastErrorText();
        Observer.Observe('TransferTooLongSecond_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5}', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err));
        Observer.Expect('TransferTooLongSecond_FC', 'OBS n before=nnnnnn rec=YYYYYY log= {The contents of the Description field cannot be copied to the Description field because the size of the Description field is too small.\\Type: Text50 <-- Text100\Field: Description <-- Description\Table: AFF Item <-- AFF Wide}');
        Observer.Verify();
    end;

    [Test]
    procedure TransferTooLongSecondBlankKey_FC()
    var
        Item: Record "AFF Item";
        Other: Record "AFF Item";
        Fresh: Record "AFF Item";
        Wide: Record "AFF Wide";
        Ctl: Codeunit "AFF Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Wide.Description := PadStr('', 80, 'x');
        Ctl.Start(false);
        asserterror Item.TransferFields(Wide);
        Err := GetLastErrorText();
        Observer.Observe('TransferTooLongSecondBlankKey_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5}', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err));
        Observer.Expect('TransferTooLongSecondBlankKey_FC', 'OBS n before=nnnnnn rec=YYYYYY log= {The contents of the Description field cannot be copied to the Description field because the size of the Description field is too small.\\Type: Text50 <-- Text100\Field: Description <-- Description\Table: AFF Item <-- AFF Wide}');
        Observer.Verify();
    end;

    [Test]
    procedure SetPositionJunk_FC()
    var
        Item: Record "AFF Item";
        Other: Record "AFF Item";
        Fresh: Record "AFF Item";
        Ctl: Codeunit "AFF Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Ctl.Start(false);
        asserterror begin Item.SetPosition('junk'); Error('REACHED'); end;
        Err := GetLastErrorText();
        Observer.Observe('SetPositionJunk_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5}', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err));
        Observer.Expect('SetPositionJunk_FC', 'OBS n before=nnnnnn rec=nnnnnn log= {Invalid expression of type: position.\junk}');
        Observer.Verify();
    end;

    [Test]
    procedure SetPositionBadField_FC()
    var
        Item: Record "AFF Item";
        Other: Record "AFF Item";
        Fresh: Record "AFF Item";
        Ctl: Codeunit "AFF Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Ctl.Start(false);
        asserterror begin Item.SetPosition('Nope=CONST(1)'); Error('REACHED'); end;
        Err := GetLastErrorText();
        Observer.Observe('SetPositionBadField_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5}', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err));
        Observer.Expect('SetPositionBadField_FC', 'OBS n before=nnnnnn rec=nnnnnn log= {''Nope=CONST(1)'' is not a valid position specification for the AFF Item table. The position must contain all the primary key fields, in order, and only primary key fields.}');
        Observer.Verify();
    end;

    [Test]
    procedure SetPositionTooLong_FC()
    var
        Item: Record "AFF Item";
        Other: Record "AFF Item";
        Fresh: Record "AFF Item";
        Ctl: Codeunit "AFF Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Ctl.Start(false);
        asserterror begin Item.SetPosition('No.=CONST(ABCDEFGHIJKLMNOPQRSTUVWXYZ)'); Error('REACHED'); end;
        Err := GetLastErrorText();
        Observer.Observe('SetPositionTooLong_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5}', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err));
        Observer.Expect('SetPositionTooLong_FC', 'OBS n before=nnnnnn rec=nnnnnn log= {The length of the string is 26, but it must be less than or equal to 20 characters. Value: ABCDEFGHIJKLMNOPQRSTUVWXYZ}');
        Observer.Verify();
    end;

    [Test]
    procedure SetPositionDefault_FC()
    var
        Item: Record "AFF Item";
        Other: Record "AFF Item";
        Fresh: Record "AFF Item";
        Ctl: Codeunit "AFF Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Item.SetPosition(Item.GetPosition());
        Observer.Observe('SetPositionDefault_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5}', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err));
        Observer.Expect('SetPositionDefault_FC', 'OBS n before=nnnnnn rec=YYYYYY log= {}');
        Observer.Verify();
    end;

    [Test]
    procedure VarNoAssign_FC()
    var
        Item: Record "AFF Item";
        Other: Record "AFF Item";
        Fresh: Record "AFF Item";
        Ctl: Codeunit "AFF Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        DoNothing(Item.Description);
        Observer.Observe('VarNoAssign_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5}', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err));
        Observer.Expect('VarNoAssign_FC', 'OBS n before=nnnnnn rec=nnnnnn log= {}');
        Observer.Verify();
    end;

    [Test]
    procedure VarReadOnly_FC()
    var
        Item: Record "AFF Item";
        Other: Record "AFF Item";
        Fresh: Record "AFF Item";
        Ctl: Codeunit "AFF Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Ok := ReadOnly(Item.Description) = 0;
        Observer.Observe('VarReadOnly_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5}', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err));
        Observer.Expect('VarReadOnly_FC', 'OBS Y before=nnnnnn rec=nnnnnn log= {}');
        Observer.Verify();
    end;

    [Test]
    procedure VarAssignSame_FC()
    var
        Item: Record "AFF Item";
        Other: Record "AFF Item";
        Fresh: Record "AFF Item";
        Ctl: Codeunit "AFF Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        AssignSame(Item.Description);
        Observer.Observe('VarAssignSame_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5}', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err));
        Observer.Expect('VarAssignSame_FC', 'OBS n before=nnnnnn rec=YYYYYY log= {}');
        Observer.Verify();
    end;

    [Test]
    procedure VarRecNoAssign_FC()
    var
        Item: Record "AFF Item";
        Other: Record "AFF Item";
        Fresh: Record "AFF Item";
        Ctl: Codeunit "AFF Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        RecNoAssign(Item);
        Observer.Observe('VarRecNoAssign_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5}', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err));
        Observer.Expect('VarRecNoAssign_FC', 'OBS n before=nnnnnn rec=nnnnnn log= {}');
        Observer.Verify();
    end;

    [Test]
    procedure EvaluateFails_FC()
    var
        Item: Record "AFF Item";
        Other: Record "AFF Item";
        Fresh: Record "AFF Item";
        Ctl: Codeunit "AFF Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Ok := Evaluate(Item.Amount, 'abc');
        Observer.Observe('EvaluateFails_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5}', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err));
        Observer.Expect('EvaluateFails_FC', 'OBS n before=nnnnnn rec=nnnnnn log= {}');
        Observer.Verify();
    end;

    [Test]
    procedure EvaluateFailsAssert_FC()
    var
        Item: Record "AFF Item";
        Other: Record "AFF Item";
        Fresh: Record "AFF Item";
        Ctl: Codeunit "AFF Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Ctl.Start(false);
        asserterror Evaluate(Item.Amount, 'abc');
        Err := GetLastErrorText();
        Observer.Observe('EvaluateFailsAssert_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5}', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err));
        Observer.Expect('EvaluateFailsAssert_FC', 'OBS n before=nnnnnn rec=nnnnnn log= {The value "abc" can''t be evaluated into type Decimal.}');
        Observer.Verify();
    end;

    [Test]
    procedure EvaluateTooLong_FC()
    var
        Item: Record "AFF Item";
        Other: Record "AFF Item";
        Fresh: Record "AFF Item";
        Ctl: Codeunit "AFF Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Ok := Evaluate(Item.Tag, 'ABCDEFGHIJKLMNOPQRSTUVWXYZ');
        Observer.Observe('EvaluateTooLong_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5}', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err));
        Observer.Expect('EvaluateTooLong_FC', 'OBS n before=nnnnnn rec=nnnnnn log= {}');
        Observer.Verify();
    end;

    [Test]
    procedure EvaluateOkDefault_FC()
    var
        Item: Record "AFF Item";
        Other: Record "AFF Item";
        Fresh: Record "AFF Item";
        Ctl: Codeunit "AFF Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Ok := Evaluate(Item.Amount, '0');
        Observer.Observe('EvaluateOkDefault_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5}', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err));
        Observer.Expect('EvaluateOkDefault_FC', 'OBS Y before=nnnnnn rec=YYYYYY log= {}');
        Observer.Verify();
    end;

    [Test]
    procedure ClearField_FC()
    var
        Item: Record "AFF Item";
        Other: Record "AFF Item";
        Fresh: Record "AFF Item";
        Ctl: Codeunit "AFF Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Clear(Item.Description);
        Observer.Observe('ClearField_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5}', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err));
        Observer.Expect('ClearField_FC', 'OBS n before=nnnnnn rec=YYYYYY log= {}');
        Observer.Verify();
    end;

    [Test]
    procedure AddZero_FC()
    var
        Item: Record "AFF Item";
        Other: Record "AFF Item";
        Fresh: Record "AFF Item";
        Ctl: Codeunit "AFF Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Item.Amount += 0;
        Observer.Observe('AddZero_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5}', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err));
        Observer.Expect('AddZero_FC', 'OBS n before=nnnnnn rec=YYYYYY log= {}');
        Observer.Verify();
    end;

    [Test]
    procedure AssignTooLong_FC()
    var
        Item: Record "AFF Item";
        Other: Record "AFF Item";
        Fresh: Record "AFF Item";
        Ctl: Codeunit "AFF Ctl";
        T: Text;
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        T := PadStr('', 80, 'x');
        Ctl.Start(false);
        asserterror Item.Description := T;
        Err := GetLastErrorText();
        Observer.Observe('AssignTooLong_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5}', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err));
        Observer.Expect('AssignTooLong_FC', 'OBS n before=nnnnnn rec=nnnnnn log= {The length of the string is 80, but it must be less than or equal to 50 characters. Value: xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx}');
        Observer.Verify();
    end;

    [Test]
    procedure BlobOutStream_FC()
    var
        Item: Record "AFF Item";
        Other: Record "AFF Item";
        Fresh: Record "AFF Item";
        Ctl: Codeunit "AFF Ctl";
        OutS: OutStream;
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Item.Data.CreateOutStream(OutS);
        Observer.Observe('BlobOutStream_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5}', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err));
        Observer.Expect('BlobOutStream_FC', 'OBS n before=nnnnnn rec=YYYYYY log= {}');
        Observer.Verify();
    end;

    [Test]
    procedure BlobWrite_FC()
    var
        Item: Record "AFF Item";
        Other: Record "AFF Item";
        Fresh: Record "AFF Item";
        Ctl: Codeunit "AFF Ctl";
        OutS: OutStream;
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Item.Data.CreateOutStream(OutS);
        OutS.WriteText('x');
        Observer.Observe('BlobWrite_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5}', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err));
        Observer.Expect('BlobWrite_FC', 'OBS n before=nnnnnn rec=YYYYYY log= {}');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFields_FC()
    var
        Item: Record "AFF Item";
        Other: Record "AFF Item";
        Fresh: Record "AFF Item";
        Ctl: Codeunit "AFF Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Item.CalcFields(Cnt);
        Observer.Observe('CalcFields_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5}', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err));
        Observer.Expect('CalcFields_FC', 'OBS n before=nnnnnn rec=YYYYYY log= {}');
        Observer.Verify();
    end;

    [Test]
    procedure CalcSums_FC()
    var
        Item: Record "AFF Item";
        Other: Record "AFF Item";
        Fresh: Record "AFF Item";
        Ctl: Codeunit "AFF Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Item.CalcSums(Amount);
        Observer.Observe('CalcSums_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5}', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err));
        Observer.Expect('CalcSums_FC', 'OBS n before=nnnnnn rec=YYYYYY log= {}');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOfNoAssign_FC()
    var
        Item: Record "AFF Item";
        Other: Record "AFF Item";
        Fresh: Record "AFF Item";
        Ctl: Codeunit "AFF Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        DoNothing(Item.Description);
        Fresh := Item;
        Err := Item.Six(Fresh);
        Observer.Observe('CopyOfNoAssign_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5}', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err));
        Observer.Expect('CopyOfNoAssign_FC', 'OBS n before=nnnnnn rec=nnnnnn log= {nnnnnn}');
        Observer.Verify();
    end;
}
