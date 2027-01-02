// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-clearall-method
// Scope: in-scope
// Fixtures used: the objects in ClearAllKindsObjects.al
// Probe: measured on BC 28.5 on Linux (al-runner issue 12493), observed first, then asserted.
// Shape: codeunit "CAK Kind Handler" has one global of each kind. An owner (codeunit or page) holds it in a codeunit
//   global "Def" and an Interface global "Cur" (or only "Cur"). The caller keeps a codeunit variable and an Interface
//   variable on the same instance, and reference values it took out. Then the owner runs ClearAll().
// Facts:
//   - ClearAll() resets the shared instance in place to the state of a fresh instance, for every measured kind.
//   - Exceptions: temporary record rows stay, and Interface globals stay assigned (the instance behind them is reset).
//   - Values the caller took out keep their content (List, Dictionary, JsonObject, TextBuilder). An inner codeunit
//     taken out is reset.
// Not measured: BC 27.5 and 29.0. Taken-out XmlDocument, HttpClient, RecordRef and array. Globals of the kinds Page,
//   Report, Query, XmlPort, TestPage, Notification, ErrorInfo, Dialog, File and DotNet. Record marks, current key and
//   FilterGroup.

codeunit 93943 "CAK Kind Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure ClearAll_SharedInstance_ResetsValueGlobals_TempRowsStay()
    var
        Fresh: Codeunit "CAK Kind Handler";
        H: Codeunit "CAK Plain";
        V: Codeunit "CAK Kind Handler";
        J: Codeunit "CAK Kind Inner";
    begin
        Assert.AreEqual('v= c=0 r= f= t=0 bo=No dc=0 dt= dtm= gd={00000000-0000-0000-0000-000000000000} opt=0 en=0 cd=',
            Fresh.ValueState(), 'C00 values of a fresh instance');
        J.SetValue('sh');
        H.Setup(J);
        H.GetDef(V);
        Assert.AreEqual('v=Y c=3 r=Y f=No.: Y t=1 bo=Yes dc=1.5 dt=2024-03-02 dtm=2024-03-02T12:00:00Z gd={11111111-2222-3333-4444-555555555555} opt=2 en=2 cd=ABC',
            V.ValueState(), 'C01 values before ClearAll');
        H.DoClearAll();
        Assert.AreEqual('v= c=0 r= f= t=1 bo=No dc=0 dt= dtm= gd={00000000-0000-0000-0000-000000000000} opt=0 en=0 cd=',
            V.ValueState(), 'C12 values after ClearAll');
    end;

    [Test]
    procedure ClearAll_SharedInstance_EmptiesListDictionaryArray()
    var
        Fresh: Codeunit "CAK Kind Handler";
        H: Codeunit "CAK Plain";
        V: Codeunit "CAK Kind Handler";
        J: Codeunit "CAK Kind Inner";
    begin
        Assert.AreEqual(' lst=0 dic=0 arr=0', Fresh.CollectionState(), 'C00 collections of a fresh instance');
        J.SetValue('sh');
        H.Setup(J);
        H.GetDef(V);
        Assert.AreEqual(' lst=2 dic=1 arr=9', V.CollectionState(), 'C01 collections before ClearAll');
        H.DoClearAll();
        Assert.AreEqual(' lst=0 dic=0 arr=0', V.CollectionState(), 'C12 collections after ClearAll');
    end;

    [Test]
    procedure ClearAll_SharedInstance_ResetsPlatformTypeGlobals()
    var
        Fresh: Codeunit "CAK Kind Handler";
        H: Codeunit "CAK Plain";
        V: Codeunit "CAK Kind Handler";
        J: Codeunit "CAK Kind Inner";
    begin
        Assert.AreEqual(' rr=0 fr=ERR Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized. vr=/No js={} xml=ERR The requested operation cannot be performed in this context. tb=0: blob=No ins=ERR Microsoft.Dynamics.Nav.Runtime.NavInStream variable not init http=P0DT0H1M40.0S,,No sec=Yes',
            Fresh.PlatformState(), 'C00 platform types of a fresh instance');
        J.SetValue('sh');
        H.Setup(J);
        H.GetDef(V);
        Assert.AreEqual(' rr=93875/No.: B fr=1:B vr=42/Yes js={"k":1} xml=<root /> tb=3:abc blob=Yes ins=5@1 http=P0DT0H0M5.0S,http://example.invalid/,Yes sec=No',
            V.PlatformState(), 'C01 platform types before ClearAll');
        H.DoClearAll();
        Assert.AreEqual(' rr=0 fr=ERR Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized. vr=/No js={} xml=ERR The requested operation cannot be performed in this context. tb=0: blob=No ins=ERR Microsoft.Dynamics.Nav.Runtime.NavInStream variable not init http=P0DT0H1M40.0S,,No sec=Yes',
            V.PlatformState(), 'C12 platform types after ClearAll');
    end;

    [Test]
    procedure ClearAll_SharedInstance_InterfaceGlobalsStayAssigned_Reset()
    var
        Fresh: Codeunit "CAK Kind Handler";
        H: Codeunit "CAK Plain";
        V: Codeunit "CAK Kind Handler";
        J: Codeunit "CAK Kind Inner";
    begin
        Assert.AreEqual(' inner=<> iown=ERR Interface not initialized ishared=ERR Interface not initialized lbl=lbl',
            Fresh.ObjectState(), 'C00 codeunit and interface globals of a fresh instance');
        J.SetValue('sh');
        H.Setup(J);
        H.GetDef(V);
        Assert.AreEqual(' inner=<in> iown=<own> ishared=<sh> lbl=lbl', V.ObjectState(), 'C01 codeunit and interface globals before ClearAll');
        H.DoClearAll();
        Assert.AreEqual(' inner=<> iown=<> ishared=<> lbl=lbl', V.ObjectState(), 'C12 codeunit and interface globals after ClearAll');
    end;

    [Test]
    procedure ClearAll_CodeunitOwner_CodeunitGlobal_ResetsForAllReaders()
    var
        H: Codeunit "CAK Plain";
        V: Codeunit "CAK Kind Handler";
        J: Codeunit "CAK Kind Inner";
        I: Interface "CAK IKind";
    begin
        J.SetValue('sh');
        H.Setup(J);
        H.GetDef(V);
        I := H.GetCur();
        H.DoClearAll();
        Assert.AreEqual(ResetState(), H.DefState(), 'C10 owner codeunit global');
        Assert.AreEqual(ResetState(), H.CurState(), 'C11 owner Interface global');
        Assert.AreEqual(ResetState(), V.State(), 'C12 caller codeunit variable');
        Assert.AreEqual(ResetState(), I.State(), 'C13 caller Interface variable');
    end;

    [Test]
    procedure ClearAll_PageOwner_CodeunitGlobal_ResetsForAllReaders()
    var
        H: Page "CAK Page";
        V: Codeunit "CAK Kind Handler";
        J: Codeunit "CAK Kind Inner";
        I: Interface "CAK IKind";
    begin
        J.SetValue('sh');
        H.Setup(J);
        H.GetDef(V);
        I := H.GetCur();
        H.DoClearAll();
        Assert.AreEqual(ResetState(), H.DefState(), 'C20 owner codeunit global');
        Assert.AreEqual(ResetState(), H.CurState(), 'C21 owner Interface global');
        Assert.AreEqual(ResetState(), V.State(), 'C22 caller codeunit variable');
        Assert.AreEqual(ResetState(), I.State(), 'C23 caller Interface variable');
    end;

    [Test]
    procedure ClearAll_CodeunitOwner_IfaceGlobalOnly_ResetsForAllReaders()
    var
        H: Codeunit "CAK PlainI";
        V: Codeunit "CAK Kind Handler";
        J: Codeunit "CAK Kind Inner";
        I: Interface "CAK IKind";
    begin
        J.SetValue('sh');
        V.SetAll();
        V.SetShared(J);
        I := V;
        H.Use(I);
        H.DoClearAll();
        Assert.AreEqual(ResetState(), H.CurState(), 'C31 owner Interface global');
        Assert.AreEqual(ResetState(), V.State(), 'C32 caller codeunit variable');
        Assert.AreEqual(ResetState(), I.State(), 'C33 caller Interface variable');
    end;

    [Test]
    procedure ClearAll_PageOwner_IfaceGlobalOnly_ResetsForAllReaders()
    var
        H: Page "CAK PageI";
        V: Codeunit "CAK Kind Handler";
        J: Codeunit "CAK Kind Inner";
        I: Interface "CAK IKind";
    begin
        J.SetValue('sh');
        V.SetAll();
        V.SetShared(J);
        I := V;
        H.Use(I);
        H.DoClearAll();
        Assert.AreEqual(ResetState(), H.CurState(), 'C41 owner Interface global');
        Assert.AreEqual(ResetState(), V.State(), 'C42 caller codeunit variable');
        Assert.AreEqual(ResetState(), I.State(), 'C43 caller Interface variable');
    end;

    // A fresh instance, except t=1 (the temporary row stays) and iown/ishared = <> (still assigned).
    local procedure ResetState(): Text
    begin
        exit('v= c=0 r= f= t=1 bo=No dc=0 dt= dtm= gd={00000000-0000-0000-0000-000000000000} opt=0 en=0 cd= lst=0 dic=0 arr=0 rr=0 fr=ERR Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized. vr=/No js={} xml=ERR The requested operation cannot be performed in this context. tb=0: blob=No ins=ERR Microsoft.Dynamics.Nav.Runtime.NavInStream variable not init http=P0DT0H1M40.0S,,No sec=Yes inner=<> iown=<> ishared=<> lbl=lbl');
    end;
}

codeunit 93944 "CAK Taken Out Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure TakenOutValues_BeforeClearAll_ShowTheGlobals()
    var
        H: Codeunit "CAK Plain";
        V: Codeunit "CAK Kind Handler";
        J: Codeunit "CAK Kind Inner";
        L: List of [Integer];
        D: Dictionary of [Integer, Text];
        Js: JsonObject;
        Tb: TextBuilder;
        Inn: Codeunit "CAK Kind Inner";
    begin
        J.SetValue('sh');
        H.Setup(J);
        H.GetDef(V);
        V.GetRefs(L, D, Js, Tb, Inn);
        Assert.AreEqual('lst=2 dic=1 js={"k":1} tb=abc inner=<in> shared=<sh>', Refs(L, D, Js, Tb, Inn, J), 'C02 before ClearAll');
    end;

    [Test]
    procedure ClearAll_CodeunitOwner_TakenOutValuesKeep_InnerCodeunitResets()
    var
        H: Codeunit "CAK Plain";
        V: Codeunit "CAK Kind Handler";
        J: Codeunit "CAK Kind Inner";
        L: List of [Integer];
        D: Dictionary of [Integer, Text];
        Js: JsonObject;
        Tb: TextBuilder;
        Inn: Codeunit "CAK Kind Inner";
    begin
        J.SetValue('sh');
        H.Setup(J);
        H.GetDef(V);
        V.GetRefs(L, D, Js, Tb, Inn);
        H.DoClearAll();
        Assert.AreEqual('lst=2 dic=1 js={"k":1} tb=abc inner=<> shared=<>', Refs(L, D, Js, Tb, Inn, J), 'C14 codeunit global');
    end;

    [Test]
    procedure ClearAll_PageOwner_TakenOutValuesKeep_InnerCodeunitResets()
    var
        H: Page "CAK Page";
        V: Codeunit "CAK Kind Handler";
        J: Codeunit "CAK Kind Inner";
        L: List of [Integer];
        D: Dictionary of [Integer, Text];
        Js: JsonObject;
        Tb: TextBuilder;
        Inn: Codeunit "CAK Kind Inner";
    begin
        J.SetValue('sh');
        H.Setup(J);
        H.GetDef(V);
        V.GetRefs(L, D, Js, Tb, Inn);
        H.DoClearAll();
        Assert.AreEqual('lst=2 dic=1 js={"k":1} tb=abc inner=<> shared=<>', Refs(L, D, Js, Tb, Inn, J), 'C24 page, codeunit global');
    end;

    [Test]
    procedure ClearAll_CodeunitOwnerIface_TakenOutValuesKeep_InnerResets()
    var
        H: Codeunit "CAK PlainI";
        V: Codeunit "CAK Kind Handler";
        J: Codeunit "CAK Kind Inner";
        I: Interface "CAK IKind";
        L: List of [Integer];
        D: Dictionary of [Integer, Text];
        Js: JsonObject;
        Tb: TextBuilder;
        Inn: Codeunit "CAK Kind Inner";
    begin
        J.SetValue('sh');
        V.SetAll();
        V.SetShared(J);
        V.GetRefs(L, D, Js, Tb, Inn);
        I := V;
        H.Use(I);
        H.DoClearAll();
        Assert.AreEqual('lst=2 dic=1 js={"k":1} tb=abc inner=<> shared=<>', Refs(L, D, Js, Tb, Inn, J), 'C34 Interface global');
    end;

    [Test]
    procedure ClearAll_PageOwnerIface_TakenOutValuesKeep_InnerResets()
    var
        H: Page "CAK PageI";
        V: Codeunit "CAK Kind Handler";
        J: Codeunit "CAK Kind Inner";
        I: Interface "CAK IKind";
        L: List of [Integer];
        D: Dictionary of [Integer, Text];
        Js: JsonObject;
        Tb: TextBuilder;
        Inn: Codeunit "CAK Kind Inner";
    begin
        J.SetValue('sh');
        V.SetAll();
        V.SetShared(J);
        V.GetRefs(L, D, Js, Tb, Inn);
        I := V;
        H.Use(I);
        H.DoClearAll();
        Assert.AreEqual('lst=2 dic=1 js={"k":1} tb=abc inner=<> shared=<>', Refs(L, D, Js, Tb, Inn, J), 'C44 page, Interface global');
    end;

    local procedure Refs(L: List of [Integer]; D: Dictionary of [Integer, Text]; Js: JsonObject; Tb: TextBuilder; var Inn: Codeunit "CAK Kind Inner"; var J: Codeunit "CAK Kind Inner"): Text
    var
        S: Text;
    begin
        Js.WriteTo(S);
        exit(StrSubstNo('lst=%1 dic=%2 js=%3 tb=%4 inner=%5 shared=%6', L.Count(), D.Count(), S, Tb.ToText(), Inn.State(), J.State()));
    end;
}
