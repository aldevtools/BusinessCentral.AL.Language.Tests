// Manual event bindings that an app makes at login (al-runner issue 10624). Objects of XApp A; the tests are
// tests/al-language/events/eventsubscriber/LbLoginBindingTests.al, and the holders of another app are in XApp B.
// singleinstance-shared-on-purpose: both test codeunits read what the login bound; what the second one sees is the probe.
//
// The login subscriber below runs for every test codeunit of the run. It does nothing for other tests: it only binds manual
// subscribers and fills lists, it writes nothing to the database, and every bound subscriber listens to an event of
// "LT LB XA Pub" or filters to this file's own table or caption area.

codeunit 99193 "LT LB XA Pub"
{
    procedure Ask(Cell: Text): Text
    var
        T: Text;
    begin
        case Cell of
            'G':
                OnG(T);
            'Two':
                OnTwo(T);
            'Rev':
                OnRev(T);
            'SI':
                OnSI(T);
            'Arr':
                OnArr(T);
            'Deep':
                OnDeep(T);
            'Int':
                OnInt(T);
            'Unbind':
                OnUnbind(T);
            'Plain':
                OnPlain(T);
            'Third':
                OnThird(T);
            'Own':
                OnOwn(T);
            'Other':
                OnOther(T);
            'OtherG':
                OnOtherG(T);
            'MainByDep':
                OnMainByDep(T);
            'MainByMain':
                OnMainByMain(T);
            else
                Error('unknown cell %1', Cell);
        end;
        exit(T);
    end;

    procedure RaiseBindInMain()
    begin
        OnBindInMain();
    end;

    [IntegrationEvent(false, false)]
    local procedure OnG(var Trace: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnTwo(var Trace: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnRev(var Trace: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnSI(var Trace: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnArr(var Trace: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnDeep(var Trace: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnInt(var Trace: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnUnbind(var Trace: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnPlain(var Trace: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnThird(var Trace: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnOwn(var Trace: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnOther(var Trace: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnOtherG(var Trace: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnMainByDep(var Trace: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnMainByMain(var Trace: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnBindInMain()
    begin
    end;
}

codeunit 99194 "LT LB XA Sub G"
{
    EventSubscriberInstance = Manual;

    var
        Tag: Text;
        Calls: Integer;

    procedure SetTag(NewTag: Text)
    begin
        Tag := NewTag;
    end;

    procedure State(): Text
    begin
        exit(Tag + ' c' + Format(Calls));
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT LB XA Pub", 'OnG', '', false, false)]
    local procedure H(var Trace: Text)
    begin
        Calls += 1;
        Trace += '(' + State() + ')';
    end;
}

codeunit 99162 "LT LB XA Sub Two"
{
    EventSubscriberInstance = Manual;

    var
        Tag: Text;
        Calls: Integer;

    procedure SetTag(NewTag: Text)
    begin
        Tag := NewTag;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT LB XA Pub", 'OnTwo', '', false, false)]
    local procedure H(var Trace: Text)
    begin
        Calls += 1;
        Trace += '(' + Tag + ' c' + Format(Calls) + ')';
    end;
}

codeunit 99163 "LT LB XA Sub Rev"
{
    EventSubscriberInstance = Manual;

    var
        Tag: Text;
        Calls: Integer;

    procedure SetTag(NewTag: Text)
    begin
        Tag := NewTag;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT LB XA Pub", 'OnRev', '', false, false)]
    local procedure H(var Trace: Text)
    begin
        Calls += 1;
        Trace += '(' + Tag + ' c' + Format(Calls) + ')';
    end;
}

codeunit 99164 "LT LB XA Sub SI"
{
    EventSubscriberInstance = Manual;
    SingleInstance = true;

    var
        Tag: Text;
        Calls: Integer;

    procedure SetTag(NewTag: Text)
    begin
        Tag := NewTag;
    end;

    procedure State(): Text
    begin
        exit(Tag + ' c' + Format(Calls));
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT LB XA Pub", 'OnSI', '', false, false)]
    local procedure H(var Trace: Text)
    begin
        Calls += 1;
        Trace += '(' + State() + ')';
    end;
}

codeunit 99165 "LT LB XA Sub Arr"
{
    EventSubscriberInstance = Manual;

    var
        Tag: Text;
        Calls: Integer;

    procedure SetTag(NewTag: Text)
    begin
        Tag := NewTag;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT LB XA Pub", 'OnArr', '', false, false)]
    local procedure H(var Trace: Text)
    begin
        Calls += 1;
        Trace += '(' + Tag + ' c' + Format(Calls) + ')';
    end;
}

codeunit 99195 "LT LB XA Sub Deep"
{
    EventSubscriberInstance = Manual;

    var
        Tag: Text;
        Calls: Integer;

    procedure SetTag(NewTag: Text)
    begin
        Tag := NewTag;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT LB XA Pub", 'OnDeep', '', false, false)]
    local procedure H(var Trace: Text)
    begin
        Calls += 1;
        Trace += '(' + Tag + ' c' + Format(Calls) + ')';
    end;
}

codeunit 99167 "LT LB XA Sub Int"
{
    EventSubscriberInstance = Manual;

    var
        Calls: Integer;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT LB XA Pub", 'OnInt', '', false, false)]
    local procedure H(var Trace: Text)
    begin
        Calls += 1;
        Trace += '(c' + Format(Calls) + ')';
    end;
}

codeunit 99168 "LT LB XA Sub Unbind"
{
    EventSubscriberInstance = Manual;

    var
        Calls: Integer;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT LB XA Pub", 'OnUnbind', '', false, false)]
    local procedure H(var Trace: Text)
    begin
        Calls += 1;
        Trace += '(c' + Format(Calls) + ')';
    end;
}

codeunit 99169 "LT LB XA Sub Plain"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT LB XA Pub", 'OnPlain', '', false, false)]
    local procedure H(var Trace: Text)
    begin
        Trace += '(plain)';
    end;
}

codeunit 99170 "LT LB XA Sub Third"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT LB XA Pub", 'OnThird', '', false, false)]
    local procedure H(var Trace: Text)
    begin
        Trace += '(third)';
    end;
}

// held by XApp B
codeunit 99171 "LT LB XA Sub Other"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT LB XA Pub", 'OnOther', '', false, false)]
    local procedure H(var Trace: Text)
    begin
        Trace += '(plain)';
    end;
}

// held by XApp B
codeunit 99172 "LT LB XA Sub OtherG"
{
    EventSubscriberInstance = Manual;

    var
        Calls: Integer;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT LB XA Pub", 'OnOtherG', '', false, false)]
    local procedure H(var Trace: Text)
    begin
        Calls += 1;
        Trace += '(c' + Format(Calls) + ')';
    end;
}

// held by the app under test, bound when this app's login subscriber asks for it
codeunit 99173 "LT LB XA Sub Main"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT LB XA Pub", 'OnMainByDep', '', false, false)]
    local procedure H(var Trace: Text)
    begin
        Trace += '(main)';
    end;
}

// held by the app under test, bound by its own login subscriber
codeunit 99196 "LT LB XA Sub Main2"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT LB XA Pub", 'OnMainByMain', '', false, false)]
    local procedure H(var Trace: Text)
    begin
        Trace += '(main2)';
    end;
}

codeunit 99175 "LT LB XA Hold G"
{
    SingleInstance = true;

    var
        Sub: Codeunit "LT LB XA Sub G";
        Bound: Boolean;

    procedure BindAtLogin()
    begin
        Sub.SetTag('login');
        Bound := BindSubscription(Sub);
    end;

    procedure SetTag(NewTag: Text)
    begin
        Sub.SetTag(NewTag);
    end;

    procedure State(): Text
    begin
        exit(Sub.State() + ' b=' + Format(Bound));
    end;
}

// two instances of one subscriber; the Rev pair is bound against the declaration order
codeunit 99176 "LT LB XA Hold Two"
{
    SingleInstance = true;

    var
        First: Codeunit "LT LB XA Sub Two";
        Second: Codeunit "LT LB XA Sub Two";
        RevFirst: Codeunit "LT LB XA Sub Rev";
        RevSecond: Codeunit "LT LB XA Sub Rev";

    procedure BindAtLogin()
    var
        Done: Boolean;
    begin
        First.SetTag('first');
        Second.SetTag('second');
        Done := BindSubscription(First);
        Done := BindSubscription(Second);
        RevFirst.SetTag('first');
        RevSecond.SetTag('second');
        Done := BindSubscription(RevSecond);
        Done := BindSubscription(RevFirst);
    end;

    procedure SetTag(NewTag: Text)
    begin
        First.SetTag(NewTag);
    end;
}

codeunit 99177 "LT LB XA Hold Arr"
{
    SingleInstance = true;

    var
        Subs: array[2] of Codeunit "LT LB XA Sub Arr";

    procedure BindAtLogin()
    var
        Done: Boolean;
    begin
        Subs[1].SetTag('arr1');
        Subs[2].SetTag('arr2');
        Done := BindSubscription(Subs[1]);
        Done := BindSubscription(Subs[2]);
    end;

    procedure SetTag(NewTag: Text)
    begin
        Subs[1].SetTag(NewTag);
    end;
}

codeunit 99178 "LT LB XA Inner"
{
    var
        Sub: Codeunit "LT LB XA Sub Deep";

    procedure BindAtLogin()
    var
        Done: Boolean;
    begin
        Sub.SetTag('deep');
        Done := BindSubscription(Sub);
    end;

    procedure SetTag(NewTag: Text)
    begin
        Sub.SetTag(NewTag);
    end;
}

codeunit 99179 "LT LB XA Hold Deep"
{
    SingleInstance = true;

    var
        Inner: Codeunit "LT LB XA Inner";

    procedure BindAtLogin()
    begin
        Inner.BindAtLogin();
    end;

    procedure SetTag(NewTag: Text)
    begin
        Inner.SetTag(NewTag);
    end;
}

codeunit 99180 "LT LB XA Hold Int"
{
    SingleInstance = true;

    var
        Sub: Codeunit "LT LB XA Sub Int";
        Bound: Boolean;
        Extra: Integer;

    procedure BindAtLogin()
    begin
        Extra := 42;
        Bound := BindSubscription(Sub);
    end;

    procedure Bump()
    begin
        Extra += 1;
    end;

    procedure State(): Text
    begin
        exit(Format(Bound) + ' ' + Format(Extra));
    end;
}

codeunit 99181 "LT LB XA Hold Unbind"
{
    SingleInstance = true;

    var
        Sub: Codeunit "LT LB XA Sub Unbind";

    procedure BindAtLogin()
    var
        Done: Boolean;
    begin
        Done := BindSubscription(Sub);
    end;

    procedure Unbind(): Boolean
    begin
        exit(UnbindSubscription(Sub));
    end;

    procedure BindAgain(): Boolean
    begin
        exit(BindSubscription(Sub));
    end;
}

// one codeunit and one Boolean
codeunit 99197 "LT LB XA Hold Plain"
{
    SingleInstance = true;

    var
        Sub: Codeunit "LT LB XA Sub Plain";
        Bound: Boolean;

    procedure BindAtLogin()
    begin
        Bound := BindSubscription(Sub);
    end;
}

// one codeunit, one Boolean and a third global
codeunit 99183 "LT LB XA Hold Third"
{
    SingleInstance = true;

    var
        Sub: Codeunit "LT LB XA Sub Third";
        Bound: Boolean;
        Extra: Integer;

    procedure BindAtLogin()
    begin
        Extra := 7;
        Bound := BindSubscription(Sub);
    end;
}

// keeps a List that a holder gave it, of this app or of XApp B
codeunit 99184 "LT LB XA Keeper"
{
    SingleInstance = true;

    var
        Own: List of [Text];
        Other: List of [Text];

    procedure KeepOwn(P: List of [Text])
    begin
        Own := P;
    end;

    procedure KeepOther(P: List of [Text])
    begin
        Other := P;
    end;

    procedure AddOwn(T: Text)
    begin
        Own.Add(T);
    end;

    procedure AddOther(T: Text)
    begin
        Other.Add(T);
    end;

    procedure JoinOwn(): Text
    begin
        exit(Join(Own));
    end;

    procedure JoinOther(): Text
    begin
        exit(Join(Other));
    end;

    local procedure Join(L: List of [Text]): Text
    var
        S: Text;
        R: Text;
    begin
        foreach S in L do
            R += S + ';';
        exit(R);
    end;
}

codeunit 99185 "LT LB XA Hold List"
{
    SingleInstance = true;

    var
        L: List of [Text];

    procedure FillAtLogin()
    var
        Keeper: Codeunit "LT LB XA Keeper";
    begin
        L.Add('login');
        Keeper.KeepOwn(L);
    end;

    procedure Add(T: Text)
    begin
        L.Add(T);
    end;

    procedure Join(): Text
    var
        S: Text;
        R: Text;
    begin
        foreach S in L do
            R += S + ';';
        exit(R);
    end;
}

codeunit 99186 "LT LB XA Log"
{
    SingleInstance = true;

    var
        T: Text;

    procedure Add(S: Text)
    begin
        T += S;
    end;

    procedure Take() R: Text
    begin
        R := T;
        T := '';
    end;
}

table 99198 "LT LB XA Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Val; Text[30])
        {
            CaptionClass = 'LTLBAREA,val';
        }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

page 99198 "LT LB XA Row Card"
{
    PageType = Card;
    SourceTable = "LT LB XA Row";

    layout
    {
        area(Content)
        {
            field(Val; Rec.Val) { ApplicationArea = All; }
        }
    }
}

codeunit 99187 "LT LB XA Static Caption"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Caption Class", 'OnResolveCaptionClass', '', false, false)]
    local procedure H(CaptionArea: Text; CaptionExpr: Text; Language: Integer; var Caption: Text; var Resolved: Boolean)
    var
        Log: Codeunit "LT LB XA Log";
    begin
        if CaptionArea <> 'LTLBAREA' then
            exit;
        Log.Add('(static)');
        Caption += 'S';
        Resolved := true;
    end;
}

codeunit 99188 "LT LB XA Sub Area"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Caption Class", 'OnResolveCaptionClass', '', false, false)]
    local procedure H(CaptionArea: Text; CaptionExpr: Text; Language: Integer; var Caption: Text; var Resolved: Boolean)
    var
        Log: Codeunit "LT LB XA Log";
    begin
        if CaptionArea <> 'LTLBAREA' then
            exit;
        Log.Add('(bound)');
        Caption += 'B';
        Resolved := true;
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT LB XA Row", 'OnBeforeInsertEvent', '', false, false)]
    local procedure Ins(var Rec: Record "LT LB XA Row")
    var
        Log: Codeunit "LT LB XA Log";
    begin
        Log.Add('(bound insert)');
    end;
}

codeunit 99189 "LT LB XA Hold Area"
{
    SingleInstance = true;

    var
        Sub: Codeunit "LT LB XA Sub Area";
        Bound: Boolean;

    procedure BindAtLogin()
    begin
        Bound := BindSubscription(Sub);
    end;
}

codeunit 99190 "LT LB XA Sub Setup"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::GlobalTriggerManagement, 'OnAfterGetDatabaseTableTriggerSetup', '', false, false)]
    local procedure Ask(TableId: Integer; var OnDatabaseInsert: Boolean)
    var
        Log: Codeunit "LT LB XA Log";
    begin
        if TableId <> Database::"LT LB XA Row" then
            exit;
        Log.Add('(setup asked)');
        OnDatabaseInsert := true;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::GlobalTriggerManagement, 'OnAfterOnDatabaseInsert', '', false, false)]
    local procedure Ins(RecRef: RecordRef)
    var
        Log: Codeunit "LT LB XA Log";
    begin
        if RecRef.Number() = Database::"LT LB XA Row" then
            Log.Add('(database insert)');
    end;
}

codeunit 99191 "LT LB XA Hold Setup"
{
    SingleInstance = true;

    var
        Sub: Codeunit "LT LB XA Sub Setup";
        Bound: Boolean;

    procedure BindAtLogin()
    begin
        Bound := BindSubscription(Sub);
    end;
}

codeunit 99192 "LT LB XA Login"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure OnAfterLogin()
    var
        Pub: Codeunit "LT LB XA Pub";
        G: Codeunit "LT LB XA Hold G";
        Two: Codeunit "LT LB XA Hold Two";
        SI: Codeunit "LT LB XA Sub SI";
        Arr: Codeunit "LT LB XA Hold Arr";
        Deep: Codeunit "LT LB XA Hold Deep";
        HInt: Codeunit "LT LB XA Hold Int";
        Unb: Codeunit "LT LB XA Hold Unbind";
        Plain: Codeunit "LT LB XA Hold Plain";
        Third: Codeunit "LT LB XA Hold Third";
        HList: Codeunit "LT LB XA Hold List";
        CapArea: Codeunit "LT LB XA Hold Area";
        Setup: Codeunit "LT LB XA Hold Setup";
        Done: Boolean;
    begin
        G.BindAtLogin();
        Two.BindAtLogin();
        SI.SetTag('si');
        Done := BindSubscription(SI);
        Arr.BindAtLogin();
        Deep.BindAtLogin();
        HInt.BindAtLogin();
        Unb.BindAtLogin();
        Plain.BindAtLogin();
        Third.BindAtLogin();
        HList.FillAtLogin();
        CapArea.BindAtLogin();
        Setup.BindAtLogin();
        Pub.RaiseBindInMain();
    end;
}
