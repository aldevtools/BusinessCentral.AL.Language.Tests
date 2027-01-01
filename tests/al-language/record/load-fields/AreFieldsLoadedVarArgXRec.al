// BC Documentation: Record.AreFieldsLoaded method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-arefieldsloaded-method
// Scope: what AreFieldsLoaded answers after a record field is handed to a var parameter, what xRec answers in triggers
//   and events after an earlier write, and after a Rename that fails (al-runner issue 10002).
// Fixtures used: own tables, codeunits and interface in this file.
// Probe: written against observed behavior of BC 28.5.
// Facts: a var parameter is the field. A write to it marks the record (every field answers Yes); a callee that does not
//   write it leaves no mark. xRec carries the mark of an earlier write, not the one of the running statement.
// Test names end in FC (fetched, then Clear), NF (never fetched), TFC and TNF (the same on a temporary record). Another
//   mode than FC is listed only where its answer differs.

table 97861 "AFA Item"
{
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Description; Text[50]) { }
        field(3; Tag; Code[20])
        {
            trigger OnValidate()
            var
                Ctl: Codeunit "AFA Ctl";
            begin
                Ctl.Add('val', Six(Rec), Six(xRec));
                if Ctl.Fails() then
                    Error('ERRVAL');
            end;
        }
        field(4; Amount; Decimal) { }
        field(6; Data; Blob) { }
        field(7; Int; Integer) { }
        field(8; Bool; Boolean) { }
        field(9; Dat; Date) { }
        field(10; Gid; Guid) { }
        field(11; Opt; Option) { OptionMembers = Zero,One; }
        field(5; Cnt; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("AFA Item" where(Tag = field(Tag)));
        }
    }
    keys { key(PK; "No.") { Clustered = true; } }

    trigger OnInsert()
    var
        Ctl: Codeunit "AFA Ctl";
    begin
        Ctl.Add('ins', Six(Rec), Six(xRec));
        if Ctl.Fails() then
            Error('ERRINS');
    end;

    trigger OnModify()
    var
        Ctl: Codeunit "AFA Ctl";
    begin
        Ctl.Add('mod', Six(Rec), Six(xRec));
        if Ctl.Fails() then
            Error('ERRMOD');
    end;

    trigger OnDelete()
    var
        Ctl: Codeunit "AFA Ctl";
    begin
        Ctl.Add('del', Six(Rec), Six(xRec));
        if Ctl.Fails() then
            Error('ERRDEL');
    end;

    trigger OnRename()
    var
        Ctl: Codeunit "AFA Ctl";
    begin
        Ctl.Add('ren', Six(Rec), Six(xRec));
        if Ctl.Fails() then
            Error('ERRREN');
    end;

    procedure Six(var Item: Record "AFA Item"): Text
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

table 97862 "AFA Wide"
{
    fields
    {
        field(1; "No."; Code[40]) { }
        field(2; Description; Text[100]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 97863 "AFA Other Type"
{
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Description; Integer) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

codeunit 97933 "AFA Ctl"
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

codeunit 97934 "AFA Sub"
{
    [EventSubscriber(ObjectType::Table, Database::"AFA Item", 'OnBeforeModifyEvent', '', false, false)]
    local procedure BeforeModify(var Rec: Record "AFA Item"; var xRec: Record "AFA Item")
    var
        Ctl: Codeunit "AFA Ctl";
    begin
        Ctl.Add('bmod', Rec.Six(Rec), Rec.Six(xRec));
    end;

    [EventSubscriber(ObjectType::Table, Database::"AFA Item", 'OnAfterModifyEvent', '', false, false)]
    local procedure AfterModify(var Rec: Record "AFA Item"; var xRec: Record "AFA Item")
    var
        Ctl: Codeunit "AFA Ctl";
    begin
        Ctl.Add('amod', Rec.Six(Rec), Rec.Six(xRec));
    end;

    [EventSubscriber(ObjectType::Table, Database::"AFA Item", 'OnBeforeInsertEvent', '', false, false)]
    local procedure BeforeInsert(var Rec: Record "AFA Item")
    var
        Ctl: Codeunit "AFA Ctl";
    begin
        Ctl.Add('bins', Rec.Six(Rec), '');
    end;

    [EventSubscriber(ObjectType::Table, Database::"AFA Item", 'OnBeforeValidateEvent', 'Tag', false, false)]
    local procedure BeforeValidate(var Rec: Record "AFA Item"; var xRec: Record "AFA Item")
    var
        Ctl: Codeunit "AFA Ctl";
    begin
        Ctl.Add('bval', Rec.Six(Rec), Rec.Six(xRec));
    end;

    [EventSubscriber(ObjectType::Table, Database::"AFA Item", 'OnAfterValidateEvent', 'Tag', false, false)]
    local procedure AfterValidate(var Rec: Record "AFA Item"; var xRec: Record "AFA Item")
    var
        Ctl: Codeunit "AFA Ctl";
    begin
        Ctl.Add('aval', Rec.Six(Rec), Rec.Six(xRec));
    end;
}

interface "AFA IFace"
{
    procedure Put(var V: Text[50]; New: Text[50]);
}

codeunit 97935 "AFA Impl" implements "AFA IFace"
{
    procedure Put(var V: Text[50]; New: Text[50])
    begin
        V := New;
    end;

    procedure Leave(var V: Text[50])
    begin
    end;
}

codeunit 97936 "AFA Pub"
{
    [IntegrationEvent(false, false)]
    procedure OnNobody(var V: Text[50])
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnReader(var V: Text[50])
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnWriter(var V: Text[50])
    begin
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"AFA Pub", 'OnReader', '', false, false)]
    local procedure Reader(var V: Text[50])
    begin
        if V = 'never' then
            Error('never');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"AFA Pub", 'OnWriter', '', false, false)]
    local procedure Writer(var V: Text[50])
    begin
        V := '';
    end;
}

codeunit 97937 "AFA Loaded VarArg Tests"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";


    var
        GItem: Record "AFA Item";

    local procedure Maybe(var V: Text[50]; Go: Boolean)
    begin
        if Go then
            V := '';
    end;

    local procedure HandOn(var V: Text[50]; Go: Boolean)
    begin
        Maybe(V, Go);
    end;

    local procedure FailAfter(var V: Text[50]; New: Text[50])
    begin
        V := New;
        Error('AFTERWRITE');
    end;

    [TryFunction]
    local procedure TryFailAfter(var V: Text[50]; New: Text[50])
    begin
        V := New;
        Error('AFTERWRITE');
    end;

    [TryFunction]
    local procedure TryFailBefore(var V: Text[50])
    begin
        if StrLen(V) < 100 then
            Error('BEFOREWRITE');
        V := '';
    end;

    local procedure TooLong(var V: Text[50])
    var
        T: Text;
    begin
        T := PadStr('', 80, 'x');
        V := T;
    end;

    local procedure ClearIt(var V: Text[50])
    begin
        Clear(V);
    end;

    local procedure AddNothing(var V: Text[50])
    begin
        V += '';
    end;

    local procedure EvalInt(var V: Integer; T: Text): Boolean
    begin
        exit(Evaluate(V, T));
    end;

    local procedure Each(var V: Text[50]; Items: List of [Text[50]])
    begin
        foreach V in Items do;
    end;

    local procedure Loop(var V: Integer; Last: Integer)
    begin
        for V := 0 to Last do;
    end;

    local procedure LoopDown(var V: Integer; Last: Integer)
    begin
        for V := 0 downto Last do;
    end;

    local procedure ListGet(var V: Text[50]; Items: List of [Text[50]]): Boolean
    begin
        exit(Items.Get(1, V));
    end;

    local procedure Look(var V: Text[50]; New: Text[50]; var Item: Record "AFA Item"): Text
    begin
        V := New;
        exit(Item.Six(Item) + '[' + Item.Description + ']');
    end;

    local procedure LookBack(var V: Text[50]; New: Text[50]; var Item: Record "AFA Item"): Text
    begin
        Item.Description := New;
        exit('[' + V + ']');
    end;

    local procedure PutCode(var V: Code[20]; Go: Boolean)
    begin
        if Go then
            V := '';
    end;

    local procedure PutDecimal(var V: Decimal; Go: Boolean)
    begin
        if Go then
            V := 0;
    end;

    local procedure PutInteger(var V: Integer; Go: Boolean)
    begin
        if Go then
            V := 0;
    end;

    local procedure PutBoolean(var V: Boolean; Go: Boolean)
    begin
        if Go then
            V := false;
    end;

    local procedure PutDate(var V: Date; Go: Boolean)
    begin
        if Go then
            V := 0D;
    end;

    local procedure PutGuid(var V: Guid; Go: Boolean)
    var
        G: Guid;
    begin
        if Go then
            V := G;
    end;

    local procedure PutOption(var V: Option Zero,One; Go: Boolean)
    begin
        if Go then
            V := V::Zero;
    end;

    local procedure PutTwo(var V: Text[50]; var W: Code[20])
    begin
        W := '';
    end;

    local procedure Seed(var Item: Record "AFA Item")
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

    local procedure SeedNoBlank(var Item: Record "AFA Item")
    begin
        Seed(Item);
        Item.Get('');
        Item.Delete();
    end;

    local procedure RSix(var RR: RecordRef): Text
    var
        Item: Record "AFA Item";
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

    local procedure RecNoAssign(var Item: Record "AFA Item")
    begin
    end;

    [TryFunction]
    local procedure TryValidate(var Item: Record "AFA Item"; V: Code[20])
    begin
        Item.Validate(Tag, V);
    end;

    [Test]
    procedure Nothing_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Observer.Observe('Nothing_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('Nothing_FC', 'OBS n before=nnnnnn rec=nnnnnn log= {} []');
        Observer.Verify();
    end;

    [Test]
    procedure VarNoAssign_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        DoNothing(Item.Description);
        Observer.Observe('VarNoAssign_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('VarNoAssign_FC', 'OBS n before=nnnnnn rec=nnnnnn log= {} []');
        Observer.Verify();
    end;

    [Test]
    procedure VarAssignSame_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        AssignSame(Item.Description);
        Observer.Observe('VarAssignSame_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('VarAssignSame_FC', 'OBS n before=nnnnnn rec=YYYYYY log= {} []');
        Observer.Verify();
    end;

    [Test]
    procedure MaybeNot_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Maybe(Item.Description, false);
        Observer.Observe('MaybeNot_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('MaybeNot_FC', 'OBS n before=nnnnnn rec=nnnnnn log= {} []');
        Observer.Verify();
    end;

    [Test]
    procedure MaybeDo_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Maybe(Item.Description, true);
        Observer.Observe('MaybeDo_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('MaybeDo_FC', 'OBS n before=nnnnnn rec=YYYYYY log= {} []');
        Observer.Verify();
    end;

    [Test]
    procedure HandOnNot_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        HandOn(Item.Description, false);
        Observer.Observe('HandOnNot_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('HandOnNot_FC', 'OBS n before=nnnnnn rec=nnnnnn log= {} []');
        Observer.Verify();
    end;

    [Test]
    procedure HandOnDo_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        HandOn(Item.Description, true);
        Observer.Observe('HandOnDo_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('HandOnDo_FC', 'OBS n before=nnnnnn rec=YYYYYY log= {} []');
        Observer.Verify();
    end;

    [Test]
    procedure PubNobody_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        Pub: Codeunit "AFA Pub";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Pub.OnNobody(Item.Description);
        Observer.Observe('PubNobody_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('PubNobody_FC', 'OBS n before=nnnnnn rec=nnnnnn log= {} []');
        Observer.Verify();
    end;

    [Test]
    procedure PubReader_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        Pub: Codeunit "AFA Pub";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Pub.OnReader(Item.Description);
        Observer.Observe('PubReader_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('PubReader_FC', 'OBS n before=nnnnnn rec=nnnnnn log= {} []');
        Observer.Verify();
    end;

    [Test]
    procedure PubWriter_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        Pub: Codeunit "AFA Pub";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Pub.OnWriter(Item.Description);
        Observer.Observe('PubWriter_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('PubWriter_FC', 'OBS n before=nnnnnn rec=YYYYYY log= {} []');
        Observer.Verify();
    end;

    [Test]
    procedure OtherCodeunitNot_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        Impl: Codeunit "AFA Impl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Impl.Leave(Item.Description);
        Observer.Observe('OtherCodeunitNot_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('OtherCodeunitNot_FC', 'OBS n before=nnnnnn rec=nnnnnn log= {} []');
        Observer.Verify();
    end;

    [Test]
    procedure OtherCodeunitDo_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        Impl: Codeunit "AFA Impl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Impl.Put(Item.Description, '');
        Observer.Observe('OtherCodeunitDo_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('OtherCodeunitDo_FC', 'OBS n before=nnnnnn rec=YYYYYY log= {} []');
        Observer.Verify();
    end;

    [Test]
    procedure InterfaceDo_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        Impl: Codeunit "AFA Impl";
        IFc: Interface "AFA IFace";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        IFc := Impl;
        IFc.Put(Item.Description, '');
        Observer.Observe('InterfaceDo_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('InterfaceDo_FC', 'OBS n before=nnnnnn rec=YYYYYY log= {} []');
        Observer.Verify();
    end;

    [Test]
    procedure FailAfterDefault_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Ctl.Start(false);
        asserterror FailAfter(Item.Description, '');
        Err := GetLastErrorText();
        Observer.Observe('FailAfterDefault_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('FailAfterDefault_FC', 'OBS n before=nnnnnn rec=YYYYYY log= {AFTERWRITE} []');
        Observer.Verify();
    end;

    [Test]
    procedure FailAfterValue_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Ctl.Start(false);
        asserterror FailAfter(Item.Description, 'x');
        Err := GetLastErrorText();
        Observer.Observe('FailAfterValue_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('FailAfterValue_FC', 'OBS n before=nnnnnn rec=YYYYYY log= {AFTERWRITE} [x]');
        Observer.Verify();
    end;

    [Test]
    procedure TryFailAfterDefault_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Ok := TryFailAfter(Item.Description, '');
        Observer.Observe('TryFailAfterDefault_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('TryFailAfterDefault_FC', 'OBS n before=nnnnnn rec=YYYYYY log= {} []');
        Observer.Verify();
    end;

    [Test]
    procedure TryFailAfterValue_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Ok := TryFailAfter(Item.Description, 'x');
        Observer.Observe('TryFailAfterValue_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('TryFailAfterValue_FC', 'OBS n before=nnnnnn rec=YYYYYY log= {} [x]');
        Observer.Verify();
    end;

    [Test]
    procedure TryFailBefore_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Ok := TryFailBefore(Item.Description);
        Observer.Observe('TryFailBefore_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('TryFailBefore_FC', 'OBS n before=nnnnnn rec=nnnnnn log= {} []');
        Observer.Verify();
    end;

    [Test]
    procedure CalleeTooLong_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Ctl.Start(false);
        asserterror TooLong(Item.Description);
        Err := GetLastErrorText();
        Observer.Observe('CalleeTooLong_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('CalleeTooLong_FC', 'OBS n before=nnnnnn rec=nnnnnn log= {The length of the string is 80, but it must be less than or equal to 50 characters. Value: xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx} []');
        Observer.Verify();
    end;

    [Test]
    procedure CalleeClear_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        ClearIt(Item.Description);
        Observer.Observe('CalleeClear_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('CalleeClear_FC', 'OBS n before=nnnnnn rec=YYYYYY log= {} []');
        Observer.Verify();
    end;

    [Test]
    procedure CalleeAddNothing_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        AddNothing(Item.Description);
        Observer.Observe('CalleeAddNothing_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('CalleeAddNothing_FC', 'OBS n before=nnnnnn rec=YYYYYY log= {} []');
        Observer.Verify();
    end;

    [Test]
    procedure CalleeEvalOk_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Ok := EvalInt(Item.Int, '0');
        Observer.Observe('CalleeEvalOk_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('CalleeEvalOk_FC', 'OBS Y before=nnnnnn rec=YYYYYY log= {} []');
        Observer.Verify();
    end;

    [Test]
    procedure CalleeEvalFails_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Ok := EvalInt(Item.Int, 'abc');
        Observer.Observe('CalleeEvalFails_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('CalleeEvalFails_FC', 'OBS n before=nnnnnn rec=nnnnnn log= {} []');
        Observer.Verify();
    end;

    [Test]
    procedure CalleeEachEmpty_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        L: List of [Text[50]];
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Each(Item.Description, L);
        Observer.Observe('CalleeEachEmpty_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('CalleeEachEmpty_FC', 'OBS n before=nnnnnn rec=nnnnnn log= {} []');
        Observer.Verify();
    end;

    [Test]
    procedure CalleeEachOne_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        L: List of [Text[50]];
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        L.Add('');
        Each(Item.Description, L);
        Observer.Observe('CalleeEachOne_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('CalleeEachOne_FC', 'OBS n before=nnnnnn rec=YYYYYY log= {} []');
        Observer.Verify();
    end;

    [Test]
    procedure CalleeForNone_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Loop(Item.Int, -1);
        Observer.Observe('CalleeForNone_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('CalleeForNone_FC', 'OBS n before=nnnnnn rec=YYYYYY log= {} []');
        Observer.Verify();
    end;

    [Test]
    procedure CalleeForOne_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Loop(Item.Int, 0);
        Observer.Observe('CalleeForOne_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('CalleeForOne_FC', 'OBS n before=nnnnnn rec=YYYYYY log= {} []');
        Observer.Verify();
    end;

    [Test]
    procedure CalleeForDownNone_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        LoopDown(Item.Int, 1);
        Observer.Observe('CalleeForDownNone_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('CalleeForDownNone_FC', 'OBS n before=nnnnnn rec=YYYYYY log= {} []');
        Observer.Verify();
    end;

    [Test]
    procedure CalleeListGetFails_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        L: List of [Text[50]];
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Ok := ListGet(Item.Description, L);
        Observer.Observe('CalleeListGetFails_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('CalleeListGetFails_FC', 'OBS n before=nnnnnn rec=nnnnnn log= {} []');
        Observer.Verify();
    end;

    [Test]
    procedure CalleeListGetOk_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        L: List of [Text[50]];
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        L.Add('');
        Ok := ListGet(Item.Description, L);
        Observer.Observe('CalleeListGetOk_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('CalleeListGetOk_FC', 'OBS Y before=nnnnnn rec=YYYYYY log= {} []');
        Observer.Verify();
    end;

    [Test]
    procedure ListGetFails_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        L: List of [Text[50]];
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Ok := L.Get(1, Item.Description);
        Observer.Observe('ListGetFails_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('ListGetFails_FC', 'OBS n before=nnnnnn rec=nnnnnn log= {} []');
        Observer.Verify();
    end;

    [Test]
    procedure ListGetOk_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        L: List of [Text[50]];
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        L.Add('');
        Ok := L.Get(1, Item.Description);
        Observer.Observe('ListGetOk_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('ListGetOk_FC', 'OBS Y before=nnnnnn rec=YYYYYY log= {} []');
        Observer.Verify();
    end;

    [Test]
    procedure DictGetFails_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        D: Dictionary of [Integer, Text[50]];
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Ok := D.Get(1, Item.Description);
        Observer.Observe('DictGetFails_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('DictGetFails_FC', 'OBS n before=nnnnnn rec=nnnnnn log= {} []');
        Observer.Verify();
    end;

    [Test]
    procedure DictGetOk_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        D: Dictionary of [Integer, Text[50]];
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        D.Add(1, '');
        Ok := D.Get(1, Item.Description);
        Observer.Observe('DictGetOk_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('DictGetOk_FC', 'OBS Y before=nnnnnn rec=YYYYYY log= {} []');
        Observer.Verify();
    end;

    [Test]
    procedure ReadTextEos_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        InS: InStream;
        N: Integer;
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Other.Data.CreateInStream(InS);
        N := InS.ReadText(Item.Description);
        Observer.Observe('ReadTextEos_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('ReadTextEos_FC', 'OBS n before=nnnnnn rec=YYYYYY log= {} []');
        Observer.Verify();
    end;

    [Test]
    procedure LookInsideDefault_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Err := Look(Item.Description, '', Item);
        Observer.Observe('LookInsideDefault_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('LookInsideDefault_FC', 'OBS n before=nnnnnn rec=YYYYYY log= {YYYYYY[]} []');
        Observer.Verify();
    end;

    [Test]
    procedure TypeCodeNot_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        PutCode(Item.Tag, false);
        Observer.Observe('TypeCodeNot_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('TypeCodeNot_FC', 'OBS n before=nnnnnn rec=nnnnnn log= {} []');
        Observer.Verify();
    end;

    [Test]
    procedure TypeCodeDo_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        PutCode(Item.Tag, true);
        Observer.Observe('TypeCodeDo_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('TypeCodeDo_FC', 'OBS n before=nnnnnn rec=YYYYYY log= {} []');
        Observer.Verify();
    end;

    [Test]
    procedure TypeDecimalNot_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        PutDecimal(Item.Amount, false);
        Observer.Observe('TypeDecimalNot_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('TypeDecimalNot_FC', 'OBS n before=nnnnnn rec=nnnnnn log= {} []');
        Observer.Verify();
    end;

    [Test]
    procedure TypeDecimalDo_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        PutDecimal(Item.Amount, true);
        Observer.Observe('TypeDecimalDo_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('TypeDecimalDo_FC', 'OBS n before=nnnnnn rec=YYYYYY log= {} []');
        Observer.Verify();
    end;

    [Test]
    procedure TypeIntegerNot_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        PutInteger(Item.Int, false);
        Observer.Observe('TypeIntegerNot_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('TypeIntegerNot_FC', 'OBS n before=nnnnnn rec=nnnnnn log= {} []');
        Observer.Verify();
    end;

    [Test]
    procedure TypeIntegerDo_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        PutInteger(Item.Int, true);
        Observer.Observe('TypeIntegerDo_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('TypeIntegerDo_FC', 'OBS n before=nnnnnn rec=YYYYYY log= {} []');
        Observer.Verify();
    end;

    [Test]
    procedure TypeBooleanNot_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        PutBoolean(Item.Bool, false);
        Observer.Observe('TypeBooleanNot_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('TypeBooleanNot_FC', 'OBS n before=nnnnnn rec=nnnnnn log= {} []');
        Observer.Verify();
    end;

    [Test]
    procedure TypeBooleanDo_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        PutBoolean(Item.Bool, true);
        Observer.Observe('TypeBooleanDo_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('TypeBooleanDo_FC', 'OBS n before=nnnnnn rec=YYYYYY log= {} []');
        Observer.Verify();
    end;

    [Test]
    procedure TypeDateNot_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        PutDate(Item.Dat, false);
        Observer.Observe('TypeDateNot_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('TypeDateNot_FC', 'OBS n before=nnnnnn rec=nnnnnn log= {} []');
        Observer.Verify();
    end;

    [Test]
    procedure TypeDateDo_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        PutDate(Item.Dat, true);
        Observer.Observe('TypeDateDo_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('TypeDateDo_FC', 'OBS n before=nnnnnn rec=YYYYYY log= {} []');
        Observer.Verify();
    end;

    [Test]
    procedure TypeGuidNot_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        PutGuid(Item.Gid, false);
        Observer.Observe('TypeGuidNot_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('TypeGuidNot_FC', 'OBS n before=nnnnnn rec=nnnnnn log= {} []');
        Observer.Verify();
    end;

    [Test]
    procedure TypeGuidDo_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        PutGuid(Item.Gid, true);
        Observer.Observe('TypeGuidDo_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('TypeGuidDo_FC', 'OBS n before=nnnnnn rec=YYYYYY log= {} []');
        Observer.Verify();
    end;

    [Test]
    procedure TypeOptionNot_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        PutOption(Item.Opt, false);
        Observer.Observe('TypeOptionNot_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('TypeOptionNot_FC', 'OBS n before=nnnnnn rec=nnnnnn log= {} []');
        Observer.Verify();
    end;

    [Test]
    procedure TypeOptionDo_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        PutOption(Item.Opt, true);
        Observer.Observe('TypeOptionDo_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('TypeOptionDo_FC', 'OBS n before=nnnnnn rec=YYYYYY log= {} []');
        Observer.Verify();
    end;

    [Test]
    procedure SecondOnly_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        PutTwo(Item.Description, Item.Tag);
        Observer.Observe('SecondOnly_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('SecondOnly_FC', 'OBS n before=nnnnnn rec=YYYYYY log= {} []');
        Observer.Verify();
    end;

    [Test]
    procedure GlobalNot_NF()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Before := Fresh.Six(Item);
        Clear(GItem);
        DoNothing(GItem.Description);
        Err := GItem.Six(GItem);
        Observer.Observe('GlobalNot_NF', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('GlobalNot_NF', 'OBS n before=nnnnnn rec=nnnnnn log= {nnnnnn} []');
        Observer.Verify();
    end;

    [Test]
    procedure GlobalDo_NF()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Before := Fresh.Six(Item);
        Clear(GItem);
        Maybe(GItem.Description, true);
        Err := GItem.Six(GItem);
        Observer.Observe('GlobalDo_NF', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('GlobalDo_NF', 'OBS n before=nnnnnn rec=nnnnnn log= {YYYYYY} []');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayNot_NF()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        Arr: array[2] of Record "AFA Item";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Before := Fresh.Six(Item);
        DoNothing(Arr[1].Description);
        Err := Fresh.Six(Arr[1]) + Fresh.Six(Arr[2]);
        Observer.Observe('ArrayNot_NF', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('ArrayNot_NF', 'OBS n before=nnnnnn rec=nnnnnn log= {nnnnnnnnnnnn} []');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayDo_NF()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        Arr: array[2] of Record "AFA Item";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Before := Fresh.Six(Item);
        Maybe(Arr[1].Description, true);
        Err := Fresh.Six(Arr[1]) + Fresh.Six(Arr[2]);
        Observer.Observe('ArrayDo_NF', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('ArrayDo_NF', 'OBS n before=nnnnnn rec=nnnnnn log= {YYYYYYnnnnnn} []');
        Observer.Verify();
    end;

    [Test]
    procedure PreInsert_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        SeedNoBlank(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Item.Description := '';
        Ctl.Start(false);
        Ok := Item.Insert(true);
        Observer.Observe('PreInsert_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('PreInsert_FC', 'OBS Y before=nnnnnn rec=YYYYYY log=bins:YYYYYY/;ins:YYYYYY/YYYYYY; {} []');
        Observer.Verify();
    end;

    [Test]
    procedure PreModify_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Item.Description := '';
        Ctl.Start(false);
        Ok := Item.Modify(true);
        Observer.Observe('PreModify_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('PreModify_FC', 'OBS Y before=nnnnnn rec=YYYYYY log=bmod:YYYYYY/YYYYYY;mod:YYYYYY/YYYYYY;amod:YYYYYY/YYYYYY; {} []');
        Observer.Verify();
    end;

    [Test]
    procedure PreValidate_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Item.Description := '';
        Ctl.Start(false);
        Item.Validate(Tag, 'X');
        Observer.Observe('PreValidate_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('PreValidate_FC', 'OBS n before=nnnnnn rec=YYYYYY log=bval:YYYYYY/YYYYYY;val:YYYYYY/YYYYYY;aval:YYYYYY/YYYYYY; {} []');
        Observer.Verify();
    end;

    [Test]
    procedure PreValidateDefault_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Item.Description := '';
        Ctl.Start(false);
        Item.Validate(Tag, '');
        Observer.Observe('PreValidateDefault_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('PreValidateDefault_FC', 'OBS n before=nnnnnn rec=YYYYYY log=bval:YYYYYY/YYYYYY;val:YYYYYY/YYYYYY;aval:YYYYYY/YYYYYY; {} []');
        Observer.Verify();
    end;

    [Test]
    procedure PreRename_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Item.Description := '';
        Ctl.Start(false);
        Ok := Item.Rename('Z');
        Observer.Observe('PreRename_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('PreRename_FC', 'OBS Y before=nnnnnn rec=YYYYYY log=ren:YYYYYY/YYYYYY; {} []');
        Observer.Verify();
    end;

    [Test]
    procedure PreDelete_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Item.Description := '';
        Ctl.Start(false);
        Ok := Item.Delete(true);
        Observer.Observe('PreDelete_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('PreDelete_FC', 'OBS Y before=nnnnnn rec=YYYYYY log=del:YYYYYY/YYYYYY; {} []');
        Observer.Verify();
    end;

    [Test]
    procedure PreRefValidate_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        RR: RecordRef;
        F: FieldRef;
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        RR.GetTable(Item);
        Before := RSix(RR);
        RR.Field(2).Value := '';
        F := RR.Field(3);
        Ctl.Start(false);
        F.Validate('');
        Observer.Observe('PreRefValidate_FC', StrSubstNo('OBS %1 before=%2 rr=%3 log=%4 {%5}', Fresh.YN(Ok), Before, RSix(RR), Ctl.Stop(), Err));
        Observer.Expect('PreRefValidate_FC', 'OBS n before=nnnnnn rr=YYYYYY log=bval:YYYYYY/YYYYYY;val:YYYYYY/YYYYYY;aval:YYYYYY/YYYYYY; {}');
        Observer.Verify();
    end;

    [Test]
    procedure PreRefModify_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        RR: RecordRef;
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        RR.GetTable(Item);
        Before := RSix(RR);
        RR.Field(2).Value := '';
        Ctl.Start(false);
        Ok := RR.Modify(true);
        Observer.Observe('PreRefModify_FC', StrSubstNo('OBS %1 before=%2 rr=%3 log=%4 {%5}', Fresh.YN(Ok), Before, RSix(RR), Ctl.Stop(), Err));
        Observer.Expect('PreRefModify_FC', 'OBS Y before=nnnnnn rr=YYYYYY log=bmod:YYYYYY/YYYYYY;mod:YYYYYY/YYYYYY;amod:YYYYYY/YYYYYY; {}');
        Observer.Verify();
    end;

    [Test]
    procedure RenameExists_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Ctl.Start(false);
        asserterror Item.Rename('C');
        Err := GetLastErrorText();
        Observer.Observe('RenameExists_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('RenameExists_FC', 'OBS n before=nnnnnn rec=nnnnnn log=ren:YYYYYY/nnnnnn; {The record in table AFA Item already exists. Identification fields and values: No.=''C''} []');
        Observer.Verify();
    end;

    [Test]
    procedure RenameExistsPre_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Item.Description := '';
        Ctl.Start(false);
        asserterror Item.Rename('C');
        Err := GetLastErrorText();
        Observer.Observe('RenameExistsPre_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('RenameExistsPre_FC', 'OBS n before=nnnnnn rec=YYYYYY log=ren:YYYYYY/YYYYYY; {The record in table AFA Item already exists. Identification fields and values: No.=''C''} []');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTrigErr_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Ctl.Start(true);
        asserterror Item.Rename('Z');
        Err := GetLastErrorText();
        Observer.Observe('RenameTrigErr_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('RenameTrigErr_FC', 'OBS n before=nnnnnn rec=YYYYYY log=ren:YYYYYY/nnnnnn; {ERRREN} []');
        Observer.Verify();
    end;

    [Test]
    procedure RenameNoRow_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        SeedNoBlank(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Ctl.Start(false);
        asserterror Item.Rename('Z');
        Err := GetLastErrorText();
        Observer.Observe('RenameNoRow_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('RenameNoRow_FC', 'OBS n before=nnnnnn rec=nnnnnn log=ren:YYYYYY/nnnnnn; {The AFA Item does not exist. Identification fields and values: No.=''''} []');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTrigOk_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Ctl.Start(false);
        Ok := Item.Rename('Z');
        Observer.Observe('RenameTrigOk_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('RenameTrigOk_FC', 'OBS Y before=nnnnnn rec=YYYYYY log=ren:YYYYYY/nnnnnn; {} []');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyTrigOk_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Ctl.Start(false);
        Ok := Item.Modify(true);
        Observer.Observe('ModifyTrigOk_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('ModifyTrigOk_FC', 'OBS Y before=nnnnnn rec=YYYYYY log=bmod:nnnnnn/nnnnnn;mod:nnnnnn/nnnnnn;amod:YYYYYY/nnnnnn; {} []');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyTrigOff_FC()
    var
        Item: Record "AFA Item";
        Other: Record "AFA Item";
        Fresh: Record "AFA Item";
        Ctl: Codeunit "AFA Ctl";
        Ok: Boolean;
        Before: Text;
        Err: Text;
    begin
        Ctl.Start(false);
        if Ctl.Stop() = '' then;
        Seed(Other);
        Item.Get('A');
        Clear(Item);
        Before := Fresh.Six(Item);
        Ok := Item.Modify();
        Observer.Observe('ModifyTrigOff_FC', StrSubstNo('OBS %1 before=%2 rec=%3 log=%4 {%5} [%6]', Fresh.YN(Ok), Before, Fresh.Six(Item), Ctl.Stop(), Err, Item.Description));
        Observer.Expect('ModifyTrigOff_FC', 'OBS Y before=nnnnnn rec=YYYYYY log= {} []');
        Observer.Verify();
    end;
}
