// Observe-only probes (writer A). Rows: Events (DeleteAll events, validate events, CurrFieldNo, rename RunTrigger,
// failing writes with subscribers, shared xRec, static subscriber instance, order, BindSubscription), table extension
// triggers, record errors, SystemId before OnInsert, Rename to same key, Find('=>').
table 69803 "PA Ev Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Val; Integer)
        {
            trigger OnValidate()
            var
                L: Codeunit "PA Ev Log";
            begin
                L.Add('trigger OnValidate Val: rec=' + Format(Rec.Val) + ' xrec=' + Format(xRec.Val) + ' CurrFieldNo=' + Format(CurrFieldNo));
            end;
        }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Name) { }
    }

    trigger OnInsert()
    var
        L: Codeunit "PA Ev Log";
    begin
        L.Add('trigger OnInsert: sysid_null=' + Format(IsNullGuid(Rec.SystemId)) + ' xrec_sysid_null=' + Format(IsNullGuid(xRec.SystemId)));
    end;

    trigger OnModify()
    var
        L: Codeunit "PA Ev Log";
    begin
        L.Add('trigger OnModify: xrec.Name=' + xRec.Name);
    end;

    trigger OnDelete()
    var
        L: Codeunit "PA Ev Log";
    begin
        L.Add('trigger OnDelete id=' + Format(Rec.Id));
    end;

    trigger OnRename()
    var
        L: Codeunit "PA Ev Log";
    begin
        L.Add('trigger OnRename: old=' + Format(xRec.Id) + ' new=' + Format(Rec.Id));
    end;
}

tableextension 69800 "PA Ev Row Ext A" extends "PA Ev Row"
{
    trigger OnInsert()
    var
        L: Codeunit "PA Ev Log";
    begin
        L.Add('extA OnInsert');
    end;

    trigger OnModify()
    var
        L: Codeunit "PA Ev Log";
    begin
        L.Add('extA OnModify: xrec.Name=' + xRec.Name);
    end;

    trigger OnDelete()
    var
        L: Codeunit "PA Ev Log";
    begin
        L.Add('extA OnDelete');
    end;

    trigger OnRename()
    var
        L: Codeunit "PA Ev Log";
    begin
        L.Add('extA OnRename');
    end;
}

tableextension 69801 "PA Ev Row Ext B" extends "PA Ev Row"
{
    trigger OnInsert()
    var
        L: Codeunit "PA Ev Log";
    begin
        L.Add('extB OnInsert');
    end;
}

codeunit 69805 "PA Ev Log"
{
    SingleInstance = true;
    var
        Lines: List of [Text];

    procedure Add(T: Text)
    begin
        Lines.Add(T);
    end;

    procedure Reset()
    begin
        Clear(Lines);
    end;

    procedure Count(): Integer
    begin
        exit(Lines.Count());
    end;

    procedure Text(): Text
    var
        L: Text;
        R: Text;
    begin
        foreach L in Lines do
            R += L + ' ; ';
        exit(R);
    end;
}

codeunit 69806 "PA Ev Subs"
{
    var
        L: Codeunit "PA Ev Log";

    [EventSubscriber(ObjectType::Table, Database::"PA Ev Row", 'OnBeforeInsertEvent', '', false, false)]
    local procedure BeforeInsert(var Rec: Record "PA Ev Row"; RunTrigger: Boolean)
    begin
        L.Add('sub BeforeInsert runtrigger=' + Format(RunTrigger) + ' sysid_null=' + Format(IsNullGuid(Rec.SystemId)));
    end;

    [EventSubscriber(ObjectType::Table, Database::"PA Ev Row", 'OnAfterInsertEvent', '', false, false)]
    local procedure AfterInsert(var Rec: Record "PA Ev Row"; RunTrigger: Boolean)
    begin
        L.Add('sub AfterInsert runtrigger=' + Format(RunTrigger) + ' sysid_null=' + Format(IsNullGuid(Rec.SystemId)));
    end;

    [EventSubscriber(ObjectType::Table, Database::"PA Ev Row", 'OnBeforeModifyEvent', '', false, false)]
    local procedure BeforeModify(var Rec: Record "PA Ev Row"; var xRec: Record "PA Ev Row"; RunTrigger: Boolean)
    begin
        L.Add('sub BeforeModify runtrigger=' + Format(RunTrigger) + ' xrec.Name=' + xRec.Name);
        if xRec.Name = 'mutate' then
            xRec.Name := 'SUB';
    end;

    [EventSubscriber(ObjectType::Table, Database::"PA Ev Row", 'OnAfterModifyEvent', '', false, false)]
    local procedure AfterModify(var Rec: Record "PA Ev Row"; var xRec: Record "PA Ev Row"; RunTrigger: Boolean)
    begin
        L.Add('sub AfterModify runtrigger=' + Format(RunTrigger) + ' xrec.Name=' + xRec.Name);
    end;

    [EventSubscriber(ObjectType::Table, Database::"PA Ev Row", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure BeforeDelete(var Rec: Record "PA Ev Row"; RunTrigger: Boolean)
    begin
        L.Add('sub BeforeDelete runtrigger=' + Format(RunTrigger) + ' id=' + Format(Rec.Id));
    end;

    [EventSubscriber(ObjectType::Table, Database::"PA Ev Row", 'OnAfterDeleteEvent', '', false, false)]
    local procedure AfterDelete(var Rec: Record "PA Ev Row"; RunTrigger: Boolean)
    begin
        L.Add('sub AfterDelete runtrigger=' + Format(RunTrigger) + ' id=' + Format(Rec.Id));
    end;

    [EventSubscriber(ObjectType::Table, Database::"PA Ev Row", 'OnBeforeRenameEvent', '', false, false)]
    local procedure BeforeRename(var Rec: Record "PA Ev Row"; var xRec: Record "PA Ev Row"; RunTrigger: Boolean)
    begin
        L.Add('sub BeforeRename runtrigger=' + Format(RunTrigger) + ' old=' + Format(xRec.Id) + ' new=' + Format(Rec.Id));
    end;

    [EventSubscriber(ObjectType::Table, Database::"PA Ev Row", 'OnAfterRenameEvent', '', false, false)]
    local procedure AfterRename(var Rec: Record "PA Ev Row"; var xRec: Record "PA Ev Row"; RunTrigger: Boolean)
    begin
        L.Add('sub AfterRename runtrigger=' + Format(RunTrigger) + ' old=' + Format(xRec.Id) + ' new=' + Format(Rec.Id));
    end;

    [EventSubscriber(ObjectType::Table, Database::"PA Ev Row", 'OnBeforeValidateEvent', 'Val', false, false)]
    local procedure BeforeValidateVal(var Rec: Record "PA Ev Row"; var xRec: Record "PA Ev Row"; CurrFieldNo: Integer)
    begin
        L.Add('sub BeforeValidate Val: rec=' + Format(Rec.Val) + ' xrec=' + Format(xRec.Val) + ' CurrFieldNo=' + Format(CurrFieldNo));
    end;

    [EventSubscriber(ObjectType::Table, Database::"PA Ev Row", 'OnAfterValidateEvent', 'Val', false, false)]
    local procedure AfterValidateVal(var Rec: Record "PA Ev Row"; var xRec: Record "PA Ev Row"; CurrFieldNo: Integer)
    begin
        L.Add('sub AfterValidate Val: rec=' + Format(Rec.Val) + ' xrec=' + Format(xRec.Val) + ' CurrFieldNo=' + Format(CurrFieldNo));
    end;

    // three subscribers of one event in non-alphabetical order of names
    [EventSubscriber(ObjectType::Table, Database::"PA Ev Row", 'OnBeforeInsertEvent', '', false, false)]
    local procedure Zeta_Order(var Rec: Record "PA Ev Row")
    begin
        L.Add('order Zeta (codeunit 69806, declared 1st of 3)');
    end;

    [EventSubscriber(ObjectType::Table, Database::"PA Ev Row", 'OnBeforeInsertEvent', '', false, false)]
    local procedure Alpha_Order(var Rec: Record "PA Ev Row")
    begin
        L.Add('order Alpha (codeunit 69806, declared 2nd of 3)');
    end;

    [EventSubscriber(ObjectType::Table, Database::"PA Ev Row", 'OnBeforeInsertEvent', '', false, false)]
    local procedure Mid_Order(var Rec: Record "PA Ev Row")
    begin
        L.Add('order Mid (codeunit 69806, declared 3rd of 3)');
    end;
}

codeunit 69807 "PA Ev Subs Other Id"
{
    // id 69807 is above 69806; its name sorts first
    [EventSubscriber(ObjectType::Table, Database::"PA Ev Row", 'OnBeforeInsertEvent', '', false, false)]
    local procedure Order(var Rec: Record "PA Ev Row")
    var
        L: Codeunit "PA Ev Log";
    begin
        L.Add('order codeunit 69807');
    end;
}

codeunit 69808 "PA Ev Static Stateful"
{
    // static automatic subscriber, not SingleInstance, with a global
    var
        Counter: Integer;

    [EventSubscriber(ObjectType::Table, Database::"PA Ev Row", 'OnAfterInsertEvent', '', false, false)]
    local procedure Count(var Rec: Record "PA Ev Row")
    var
        L: Codeunit "PA Ev Log";
    begin
        Counter += 1;
        L.Add('stateful static subscriber counter=' + Format(Counter));
    end;
}

codeunit 69809 "PA Ev Manual"
{
    EventSubscriberInstance = Manual;
    var
        Counter: Integer;

    [EventSubscriber(ObjectType::Table, Database::"PA Ev Row", 'OnAfterInsertEvent', '', false, false)]
    local procedure Count(var Rec: Record "PA Ev Row")
    var
        L: Codeunit "PA Ev Log";
    begin
        Counter += 1;
        L.Add('manual subscriber counter=' + Format(Counter));
    end;
}

codeunit 69811 "PA Event Contracts"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Start(var L: Codeunit "PA Ev Log")
    var
        R: Record "PA Ev Row";
    begin
        R.DeleteAll();
        L.Reset();
    end;

    local procedure Seed(Id: Integer; Name: Text[30])
    var
        R: Record "PA Ev Row";
    begin
        R.Id := Id;
        R.Name := Name;
        R.Insert(false);
    end;

    [TryFunction]
    local procedure TryRename(var R: Record "PA Ev Row"; NewId: Integer)
    begin
        R.Rename(NewId);
    end;

    [Test]
    procedure XRec_SharedBetweenSubscribersTriggerAndExtension()
    var
        O: Codeunit "Probe Observer";
        L: Codeunit "PA Ev Log";
        R: Record "PA Ev Row";
    begin
        Start(L);
        Seed(1, 'mutate');
        R.Get(1);
        L.Reset();
        R.Name := 'new';
        R.Modify(true);
        O.Observe('modify', L.Text());
        O.Expect('modify', 'sub BeforeModify runtrigger=Yes xrec.Name=new ; trigger OnModify: xrec.Name=new ; extA OnModify: xrec.Name=new ; sub AfterModify runtrigger=Yes xrec.Name=new ; ');
        O.Verify();
    end;

    [Test]
    procedure ExtensionTriggers_TwoExtensionsSameTrigger_Order()
    var
        O: Codeunit "Probe Observer";
        L: Codeunit "PA Ev Log";
        R: Record "PA Ev Row";
    begin
        Start(L);
        L.Reset();
        R.Id := 1;
        R.Insert(true);
        O.Observe('insert_true', L.Text());
        L.Reset();
        R.Id := 2;
        R.Insert(false);
        O.Observe('insert_false', L.Text());
        O.Expect('insert_true', 'order Alpha (codeunit 69806, declared 2nd of 3) ; sub BeforeInsert runtrigger=Yes sysid_null=No ; order Mid (codeunit 69806, declared 3rd of 3) ; order Zeta (codeunit 69806, declared 1st of 3) ; order codeunit 69807 ; trigger OnInsert: sysid_null=No xrec_sysid_null=Yes ; extA OnInsert ; extB OnInsert ; sub AfterInsert runtrigger=Yes sysid_null=No ; stateful static subscriber counter=1 ; ');
        O.Expect('insert_false', 'order Alpha (codeunit 69806, declared 2nd of 3) ; sub BeforeInsert runtrigger=No sysid_null=No ; order Mid (codeunit 69806, declared 3rd of 3) ; order Zeta (codeunit 69806, declared 1st of 3) ; order codeunit 69807 ; sub AfterInsert runtrigger=No sysid_null=No ; stateful static subscriber counter=1 ; ');
        O.Verify();
    end;

    [Test]
    procedure Subscriber_Order_AcrossCodeunits()
    var
        O: Codeunit "Probe Observer";
        L: Codeunit "PA Ev Log";
        R: Record "PA Ev Row";
    begin
        Start(L);
        L.Reset();
        R.Id := 1;
        R.Insert(false);
        O.Observe('before_insert_order', L.Text());
        O.Expect('before_insert_order', 'order Alpha (codeunit 69806, declared 2nd of 3) ; sub BeforeInsert runtrigger=No sysid_null=No ; order Mid (codeunit 69806, declared 3rd of 3) ; order Zeta (codeunit 69806, declared 1st of 3) ; order codeunit 69807 ; sub AfterInsert runtrigger=No sysid_null=No ; stateful static subscriber counter=1 ; ');
        O.Verify();
    end;

    // ---- BSK (al-runner issue 6924): BindSubscription on two instances of one codeunit, after UnbindSubscription, after Clear, on a copy of the
    // variable, on two variables of a SingleInstance manual codeunit, and on a codeunit with EventSubscriberInstance = StaticAutomatic written out.
    // Objects in BindSubscriptionKinds.Objects.al. Every result is ok or the error text and code. ----

    [TryFunction]
    local procedure BskTryBind(var C: Codeunit "LT BSK Manual")
    begin
        BindSubscription(C);
    end;

    [TryFunction]
    local procedure BskTryBindStatic(var C: Codeunit "LT BSK Static Explicit")
    begin
        BindSubscription(C);
    end;

    local procedure BskResult(Ok: Boolean): Text
    var
        R: Text;
    begin
        if Ok then
            R := 'ok'
        else
            R := GetLastErrorText() + '|' + GetLastErrorCode();
        ClearLastError();
        exit(R);
    end;

    [Test]
    procedure BSK_Bind_TwoInstancesOfOneCodeunit()
    var
        O: Codeunit "Probe Observer";
        Pub: Codeunit "LT BSK Pub";
        A: Codeunit "LT BSK Manual";
        B: Codeunit "LT BSK Manual";
    begin
        A.SetTag('1');
        B.SetTag('2');
        O.Observe('bind first', BskResult(BskTryBind(A)));
        O.Observe('bind second instance', BskResult(BskTryBind(B)));
        O.Observe('hits', Pub.Ping());
        O.Observe('unbind first', Format(UnbindSubscription(A)));
        O.Observe('hits after unbind first', Pub.Ping());
        O.Observe('unbind second', Format(UnbindSubscription(B)));
        O.Observe('hits after both', Pub.Ping());
        O.Expect('bind first', 'ok');
        O.Expect('bind second instance', 'ok');
        O.Expect('hits', 'AM1M2');
        O.Expect('unbind first', 'Yes');
        O.Expect('hits after unbind first', 'AM2');
        O.Expect('unbind second', 'Yes');
        O.Expect('hits after both', 'A');
        O.Verify();
    end;

    [Test]
    procedure BSK_Bind_AfterUnbind_SameInstance()
    var
        O: Codeunit "Probe Observer";
        Pub: Codeunit "LT BSK Pub";
        A: Codeunit "LT BSK Manual";
    begin
        A.SetTag('1');
        O.Observe('bind', BskResult(BskTryBind(A)));
        O.Observe('unbind', Format(UnbindSubscription(A)));
        O.Observe('hits unbound', Pub.Ping());
        O.Observe('bind again', BskResult(BskTryBind(A)));
        O.Observe('hits rebound', Pub.Ping());
        O.Observe('bind third time', BskResult(BskTryBind(A)));
        O.Observe('unbind again', Format(UnbindSubscription(A)));
        O.Observe('hits end', Pub.Ping());
        O.Expect('bind', 'ok');
        O.Expect('unbind', 'Yes');
        O.Expect('hits unbound', 'A');
        O.Expect('bind again', 'ok');
        O.Expect('hits rebound', 'AM1');
        O.Expect('bind third time', 'The binding of codeunit 95393 was unsuccessful. The codeunit has already been bound.|EventBinding');
        O.Expect('unbind again', 'Yes');
        O.Expect('hits end', 'A');
        O.Verify();
    end;

    [Test]
    procedure BSK_Bind_StaticAutomaticExplicit()
    var
        O: Codeunit "Probe Observer";
        Pub: Codeunit "LT BSK Pub";
        S: Codeunit "LT BSK Static Explicit";
    begin
        O.Observe('hits unbound', Pub.Ping());
        O.Observe('bind', BskResult(BskTryBindStatic(S)));
        O.Observe('return value form', Format(BindSubscription(S)));
        O.Observe('unbind', Format(UnbindSubscription(S)));
        O.Observe('hits end', Pub.Ping());
        O.Expect('hits unbound', 'A');
        O.Expect('bind', 'The binding of codeunit 95392 was unsuccessful. The codeunit does not use manual binding|EventBinding');
        O.Expect('return value form', 'No');
        O.Expect('unbind', 'No');
        O.Expect('hits end', 'A');
        O.Verify();
    end;
}
