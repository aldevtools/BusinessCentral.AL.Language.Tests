// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-namespaces-overview
// Scope: in-scope
// Fixtures used: codeunit 69160 "Probe Observer"; table "LT TW Twin" declared in four apps, each in its own namespace: TW.Alpha (table 86101,
//   AL Language Twin Alpha), TW.Beta (86102, Beta), TW.Gamma (86103, Gamma) and TW.Delta (86104, Delta, Access = Internal, internalsVisibleTo the
//   test app); table extensions 86111 (of the Alpha twin) and 86112 (of the Gamma twin) in AL Language Twin Ext. Every twin raises OnPing and
//   OnBiz ([BusinessEvent]) from a procedure OnInt ([InternalEvent]) from a procedure and
//   OnInserted from its OnInsert trigger; the table extensions raise OnExtPing, OnExtBiz ([BusinessEvent]), OnExtInt ([InternalEvent]) and
//   OnExtInserted. Every fixture app has internalsVisibleTo the test app.
// Probe: written for aldevtools/BusinessCentral.AL.Runner#9893 (PR 10639, subscribers of a table name that several namespaces declare).
// This file is in a `using` of the Delta namespace (the fourth twin, Access = Internal, visible through internalsVisibleTo).
// Each test binds this codeunit, raises the events of one twin (named by its qualified name) and records the log the subscribers wrote:
//   'plain ...' is a subscriber that names the table by its plain name, 'q <Namespace> ...' one that names a twin by its qualified name.
//   System events (OnAfterInsertEvent) and the events raised from the OnInsert trigger of the twin and of its table extension are covered.
// Measured on a local BC 27.5, 28.5 and 29.0 as a standalone app set (the values are the same on all three); the pull request CI run confirms them.
//   The internal event and table extension business/internal event tests were measured on a local BC 28.5 only.
namespace TW.Tests.UsingDelta;
using TW.Delta;

codeunit 86123 "LT TW UsingDelta"
{
    Subtype = Test;
    TestPermissions = Disabled;
    EventSubscriberInstance = Manual;

    var
        Log: Text;

    [EventSubscriber(ObjectType::Table, Database::"LT TW Twin", 'OnPing', '', false, false)]
    local procedure PlainPing(var Log: Text)
    begin
        Log += 'plain ping;';
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TW Twin", 'OnBiz', '', false, false)]
    local procedure PlainBiz(var Log: Text)
    begin
        Log += 'plain biz;';
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TW Twin", 'OnInserted', '', false, false)]
    local procedure PlainInserted(Code: Code[10])
    begin
        Log += 'plain inserted ' + Code + ';';
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TW Twin", 'OnAfterInsertEvent', '', false, false)]
    local procedure PlainAfterInsert(var Rec: Record "LT TW Twin")
    begin
        Log += 'plain after insert ' + Rec.Code + ';';
    end;

    [EventSubscriber(ObjectType::Table, Database::TW.Alpha."LT TW Twin", 'OnPing', '', false, false)]
    local procedure QAlphaPing(var Log: Text)
    begin
        Log += 'q Alpha ping;';
    end;

    [EventSubscriber(ObjectType::Table, Database::TW.Alpha."LT TW Twin", 'OnBiz', '', false, false)]
    local procedure QAlphaBiz(var Log: Text)
    begin
        Log += 'q Alpha biz;';
    end;

    [EventSubscriber(ObjectType::Table, Database::TW.Alpha."LT TW Twin", 'OnInserted', '', false, false)]
    local procedure QAlphaInserted(Code: Code[10])
    begin
        Log += 'q Alpha inserted ' + Code + ';';
    end;

    [EventSubscriber(ObjectType::Table, Database::TW.Alpha."LT TW Twin", 'OnAfterInsertEvent', '', false, false)]
    local procedure QAlphaAfterInsert(var Rec: Record TW.Alpha."LT TW Twin")
    begin
        Log += 'q Alpha after insert ' + Rec.Code + ';';
    end;

    [EventSubscriber(ObjectType::Table, Database::TW.Alpha."LT TW Twin", 'OnExtPing', '', false, false)]
    local procedure QAlphaExtPing(var Log: Text)
    begin
        Log += 'q Alpha ext ping;';
    end;

    [EventSubscriber(ObjectType::Table, Database::TW.Alpha."LT TW Twin", 'OnExtInserted', '', false, false)]
    local procedure QAlphaExtInserted(Code: Code[10])
    begin
        Log += 'q Alpha ext inserted ' + Code + ';';
    end;

    [EventSubscriber(ObjectType::Table, Database::TW.Beta."LT TW Twin", 'OnPing', '', false, false)]
    local procedure QBetaPing(var Log: Text)
    begin
        Log += 'q Beta ping;';
    end;

    [EventSubscriber(ObjectType::Table, Database::TW.Beta."LT TW Twin", 'OnBiz', '', false, false)]
    local procedure QBetaBiz(var Log: Text)
    begin
        Log += 'q Beta biz;';
    end;

    [EventSubscriber(ObjectType::Table, Database::TW.Beta."LT TW Twin", 'OnInserted', '', false, false)]
    local procedure QBetaInserted(Code: Code[10])
    begin
        Log += 'q Beta inserted ' + Code + ';';
    end;

    [EventSubscriber(ObjectType::Table, Database::TW.Beta."LT TW Twin", 'OnAfterInsertEvent', '', false, false)]
    local procedure QBetaAfterInsert(var Rec: Record TW.Beta."LT TW Twin")
    begin
        Log += 'q Beta after insert ' + Rec.Code + ';';
    end;

    [EventSubscriber(ObjectType::Table, Database::TW.Gamma."LT TW Twin", 'OnPing', '', false, false)]
    local procedure QGammaPing(var Log: Text)
    begin
        Log += 'q Gamma ping;';
    end;

    [EventSubscriber(ObjectType::Table, Database::TW.Gamma."LT TW Twin", 'OnBiz', '', false, false)]
    local procedure QGammaBiz(var Log: Text)
    begin
        Log += 'q Gamma biz;';
    end;

    [EventSubscriber(ObjectType::Table, Database::TW.Gamma."LT TW Twin", 'OnInserted', '', false, false)]
    local procedure QGammaInserted(Code: Code[10])
    begin
        Log += 'q Gamma inserted ' + Code + ';';
    end;

    [EventSubscriber(ObjectType::Table, Database::TW.Gamma."LT TW Twin", 'OnAfterInsertEvent', '', false, false)]
    local procedure QGammaAfterInsert(var Rec: Record TW.Gamma."LT TW Twin")
    begin
        Log += 'q Gamma after insert ' + Rec.Code + ';';
    end;

    [EventSubscriber(ObjectType::Table, Database::TW.Gamma."LT TW Twin", 'OnExtPing', '', false, false)]
    local procedure QGammaExtPing(var Log: Text)
    begin
        Log += 'q Gamma ext ping;';
    end;

    [EventSubscriber(ObjectType::Table, Database::TW.Gamma."LT TW Twin", 'OnExtInserted', '', false, false)]
    local procedure QGammaExtInserted(Code: Code[10])
    begin
        Log += 'q Gamma ext inserted ' + Code + ';';
    end;

    [EventSubscriber(ObjectType::Table, Database::TW.Delta."LT TW Twin", 'OnPing', '', false, false)]
    local procedure QDeltaPing(var Log: Text)
    begin
        Log += 'q Delta ping;';
    end;

    [EventSubscriber(ObjectType::Table, Database::TW.Delta."LT TW Twin", 'OnBiz', '', false, false)]
    local procedure QDeltaBiz(var Log: Text)
    begin
        Log += 'q Delta biz;';
    end;

    [EventSubscriber(ObjectType::Table, Database::TW.Delta."LT TW Twin", 'OnInserted', '', false, false)]
    local procedure QDeltaInserted(Code: Code[10])
    begin
        Log += 'q Delta inserted ' + Code + ';';
    end;

    [EventSubscriber(ObjectType::Table, Database::TW.Delta."LT TW Twin", 'OnAfterInsertEvent', '', false, false)]
    local procedure QDeltaAfterInsert(var Rec: Record TW.Delta."LT TW Twin")
    begin
        Log += 'q Delta after insert ' + Rec.Code + ';';
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TW Twin", 'OnInt', '', false, false)]
    local procedure PlainInt(var Log: Text)
    begin
        Log += 'plain int;';
    end;

    [EventSubscriber(ObjectType::Table, Database::TW.Alpha."LT TW Twin", 'OnInt', '', false, false)]
    local procedure QAlphaInt(var Log: Text)
    begin
        Log += 'q Alpha int;';
    end;

    [EventSubscriber(ObjectType::Table, Database::TW.Alpha."LT TW Twin", 'OnExtBiz', '', false, false)]
    local procedure QAlphaExtBiz(var Log: Text)
    begin
        Log += 'q Alpha ext biz;';
    end;

    [EventSubscriber(ObjectType::Table, Database::TW.Alpha."LT TW Twin", 'OnExtInt', '', false, false)]
    local procedure QAlphaExtInt(var Log: Text)
    begin
        Log += 'q Alpha ext int;';
    end;

    [EventSubscriber(ObjectType::Table, Database::TW.Beta."LT TW Twin", 'OnInt', '', false, false)]
    local procedure QBetaInt(var Log: Text)
    begin
        Log += 'q Beta int;';
    end;

    [EventSubscriber(ObjectType::Table, Database::TW.Gamma."LT TW Twin", 'OnInt', '', false, false)]
    local procedure QGammaInt(var Log: Text)
    begin
        Log += 'q Gamma int;';
    end;

    [EventSubscriber(ObjectType::Table, Database::TW.Gamma."LT TW Twin", 'OnExtBiz', '', false, false)]
    local procedure QGammaExtBiz(var Log: Text)
    begin
        Log += 'q Gamma ext biz;';
    end;

    [EventSubscriber(ObjectType::Table, Database::TW.Gamma."LT TW Twin", 'OnExtInt', '', false, false)]
    local procedure QGammaExtInt(var Log: Text)
    begin
        Log += 'q Gamma ext int;';
    end;

    [EventSubscriber(ObjectType::Table, Database::TW.Delta."LT TW Twin", 'OnInt', '', false, false)]
    local procedure QDeltaInt(var Log: Text)
    begin
        Log += 'q Delta int;';
    end;

    [Test]
    procedure Ping_Alpha()
    var
        Observer: Codeunit "Probe Observer";
        T: Record TW.Alpha."LT TW Twin";
    begin
        Log := '';
        BindSubscription(this);
        T.Ping(Log);
        UnbindSubscription(this);
        Observer.Observe('ping', Log);
        Observer.Expect('ping', 'q Alpha ping;');
        Observer.Verify();
    end;

    [Test]
    procedure Biz_Alpha()
    var
        Observer: Codeunit "Probe Observer";
        T: Record TW.Alpha."LT TW Twin";
    begin
        Log := '';
        BindSubscription(this);
        T.PingBiz(Log);
        UnbindSubscription(this);
        Observer.Observe('business event', Log);
        Observer.Expect('business event', 'q Alpha biz;');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_Alpha()
    var
        Observer: Codeunit "Probe Observer";
        T: Record TW.Alpha."LT TW Twin";
    begin
        T.DeleteAll();
        Log := '';
        BindSubscription(this);
        T.Code := 'K1';
        T.Insert(true);
        UnbindSubscription(this);
        Observer.Observe('insert', Log);
        T.DeleteAll();
        Observer.Expect('insert', 'q Alpha inserted K1;q Alpha ext inserted K1;q Alpha after insert K1;');
        Observer.Verify();
    end;

    [Test]
    procedure ExtPing_Alpha()
    var
        Observer: Codeunit "Probe Observer";
        T: Record TW.Alpha."LT TW Twin";
    begin
        Log := '';
        BindSubscription(this);
        T.PingExt(Log);
        UnbindSubscription(this);
        Observer.Observe('table extension ping', Log);
        Observer.Expect('table extension ping', 'q Alpha ext ping;');
        Observer.Verify();
    end;

    [Test]
    procedure Ping_Beta()
    var
        Observer: Codeunit "Probe Observer";
        T: Record TW.Beta."LT TW Twin";
    begin
        Log := '';
        BindSubscription(this);
        T.Ping(Log);
        UnbindSubscription(this);
        Observer.Observe('ping', Log);
        Observer.Expect('ping', 'q Beta ping;');
        Observer.Verify();
    end;

    [Test]
    procedure Biz_Beta()
    var
        Observer: Codeunit "Probe Observer";
        T: Record TW.Beta."LT TW Twin";
    begin
        Log := '';
        BindSubscription(this);
        T.PingBiz(Log);
        UnbindSubscription(this);
        Observer.Observe('business event', Log);
        Observer.Expect('business event', 'q Beta biz;');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_Beta()
    var
        Observer: Codeunit "Probe Observer";
        T: Record TW.Beta."LT TW Twin";
    begin
        T.DeleteAll();
        Log := '';
        BindSubscription(this);
        T.Code := 'K1';
        T.Insert(true);
        UnbindSubscription(this);
        Observer.Observe('insert', Log);
        T.DeleteAll();
        Observer.Expect('insert', 'q Beta inserted K1;q Beta after insert K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Ping_Gamma()
    var
        Observer: Codeunit "Probe Observer";
        T: Record TW.Gamma."LT TW Twin";
    begin
        Log := '';
        BindSubscription(this);
        T.Ping(Log);
        UnbindSubscription(this);
        Observer.Observe('ping', Log);
        Observer.Expect('ping', 'q Gamma ping;');
        Observer.Verify();
    end;

    [Test]
    procedure Biz_Gamma()
    var
        Observer: Codeunit "Probe Observer";
        T: Record TW.Gamma."LT TW Twin";
    begin
        Log := '';
        BindSubscription(this);
        T.PingBiz(Log);
        UnbindSubscription(this);
        Observer.Observe('business event', Log);
        Observer.Expect('business event', 'q Gamma biz;');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_Gamma()
    var
        Observer: Codeunit "Probe Observer";
        T: Record TW.Gamma."LT TW Twin";
    begin
        T.DeleteAll();
        Log := '';
        BindSubscription(this);
        T.Code := 'K1';
        T.Insert(true);
        UnbindSubscription(this);
        Observer.Observe('insert', Log);
        T.DeleteAll();
        Observer.Expect('insert', 'q Gamma inserted K1;q Gamma ext inserted K1;q Gamma after insert K1;');
        Observer.Verify();
    end;

    [Test]
    procedure ExtPing_Gamma()
    var
        Observer: Codeunit "Probe Observer";
        T: Record TW.Gamma."LT TW Twin";
    begin
        Log := '';
        BindSubscription(this);
        T.PingExt(Log);
        UnbindSubscription(this);
        Observer.Observe('table extension ping', Log);
        Observer.Expect('table extension ping', 'q Gamma ext ping;');
        Observer.Verify();
    end;

    [Test]
    procedure Ping_Delta()
    var
        Observer: Codeunit "Probe Observer";
        T: Record TW.Delta."LT TW Twin";
    begin
        Log := '';
        BindSubscription(this);
        T.Ping(Log);
        UnbindSubscription(this);
        Observer.Observe('ping', Log);
        Observer.Expect('ping', 'plain ping;q Delta ping;');
        Observer.Verify();
    end;

    [Test]
    procedure Biz_Delta()
    var
        Observer: Codeunit "Probe Observer";
        T: Record TW.Delta."LT TW Twin";
    begin
        Log := '';
        BindSubscription(this);
        T.PingBiz(Log);
        UnbindSubscription(this);
        Observer.Observe('business event', Log);
        Observer.Expect('business event', 'plain biz;q Delta biz;');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_Delta()
    var
        Observer: Codeunit "Probe Observer";
        T: Record TW.Delta."LT TW Twin";
    begin
        T.DeleteAll();
        Log := '';
        BindSubscription(this);
        T.Code := 'K1';
        T.Insert(true);
        UnbindSubscription(this);
        Observer.Observe('insert', Log);
        T.DeleteAll();
        Observer.Expect('insert', 'plain inserted K1;q Delta inserted K1;plain after insert K1;q Delta after insert K1;');
        Observer.Verify();
    end;

    [Test]
    procedure Int_Alpha()
    var
        Observer: Codeunit "Probe Observer";
        T: Record TW.Alpha."LT TW Twin";
    begin
        Log := '';
        BindSubscription(this);
        T.PingInt(Log);
        UnbindSubscription(this);
        Observer.Observe('internal event', Log);
        Observer.Expect('internal event', 'q Alpha int;');
        Observer.Verify();
    end;

    [Test]
    procedure ExtBiz_Alpha()
    var
        Observer: Codeunit "Probe Observer";
        T: Record TW.Alpha."LT TW Twin";
    begin
        Log := '';
        BindSubscription(this);
        T.PingExtBiz(Log);
        UnbindSubscription(this);
        Observer.Observe('table extension business event', Log);
        Observer.Expect('table extension business event', 'q Alpha ext biz;');
        Observer.Verify();
    end;

    [Test]
    procedure ExtInt_Alpha()
    var
        Observer: Codeunit "Probe Observer";
        T: Record TW.Alpha."LT TW Twin";
    begin
        Log := '';
        BindSubscription(this);
        T.PingExtInt(Log);
        UnbindSubscription(this);
        Observer.Observe('table extension internal event', Log);
        Observer.Expect('table extension internal event', 'q Alpha ext int;');
        Observer.Verify();
    end;

    [Test]
    procedure Int_Beta()
    var
        Observer: Codeunit "Probe Observer";
        T: Record TW.Beta."LT TW Twin";
    begin
        Log := '';
        BindSubscription(this);
        T.PingInt(Log);
        UnbindSubscription(this);
        Observer.Observe('internal event', Log);
        Observer.Expect('internal event', 'q Beta int;');
        Observer.Verify();
    end;

    [Test]
    procedure Int_Gamma()
    var
        Observer: Codeunit "Probe Observer";
        T: Record TW.Gamma."LT TW Twin";
    begin
        Log := '';
        BindSubscription(this);
        T.PingInt(Log);
        UnbindSubscription(this);
        Observer.Observe('internal event', Log);
        Observer.Expect('internal event', 'q Gamma int;');
        Observer.Verify();
    end;

    [Test]
    procedure ExtBiz_Gamma()
    var
        Observer: Codeunit "Probe Observer";
        T: Record TW.Gamma."LT TW Twin";
    begin
        Log := '';
        BindSubscription(this);
        T.PingExtBiz(Log);
        UnbindSubscription(this);
        Observer.Observe('table extension business event', Log);
        Observer.Expect('table extension business event', 'q Gamma ext biz;');
        Observer.Verify();
    end;

    [Test]
    procedure ExtInt_Gamma()
    var
        Observer: Codeunit "Probe Observer";
        T: Record TW.Gamma."LT TW Twin";
    begin
        Log := '';
        BindSubscription(this);
        T.PingExtInt(Log);
        UnbindSubscription(this);
        Observer.Observe('table extension internal event', Log);
        Observer.Expect('table extension internal event', 'q Gamma ext int;');
        Observer.Verify();
    end;

    [Test]
    procedure Int_Delta()
    var
        Observer: Codeunit "Probe Observer";
        T: Record TW.Delta."LT TW Twin";
    begin
        Log := '';
        BindSubscription(this);
        T.PingInt(Log);
        UnbindSubscription(this);
        Observer.Observe('internal event', Log);
        Observer.Expect('internal event', 'plain int;q Delta int;');
        Observer.Verify();
    end;
}
