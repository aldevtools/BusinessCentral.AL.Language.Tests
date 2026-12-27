// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-findset-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own codeunits 67100, 67104, 67109, 67110; table 60015 of FindSetForUpdateReadIsolationHandOn.al
// Facts: one transfer each of a Record, a RecordRef and a Variant holding either, after FindSet(true) (al-runner issue 10532,
//   pull request 11347). A RecordRef keeps UpdLock by value, as var, returned, in an array, by Duplicate, Copy, GetTable and
//   SetTable, and as an event or interface argument. A record passed by value or returned does not, also when a Variant holds
//   the RecordRef; a Variant and a var parameter keep it.
// Probe: values observed on a local BC 28.5 tier; 27.5 and 29.0 checked by the corpus CI.
// BC versions: 27, 28, 29
interface "LT FST Reader"
{
    procedure TRec(X: Record "LT FSH Row"): Text;
    procedure TRef(X: RecordRef): Text;
    procedure TAny(X: Variant): Text;
    procedure TRecVar(var X: Record "LT FSH Row"): Text;
    procedure TRefVar(var X: RecordRef): Text;
    procedure TAnyVar(var X: Variant): Text;
}

codeunit 67100 "LT FST Impl" implements "LT FST Reader"
{
    procedure TRec(X: Record "LT FSH Row"): Text
    begin
        exit(Format(X.ReadIsolation()));
    end;

    procedure TRef(X: RecordRef): Text
    begin
        exit(Format(X.ReadIsolation()));
    end;

    procedure TAny(X: Variant): Text
    var
        Ref2: RecordRef;
        Obs: Text;
    begin
        if X.IsRecordRef() then begin
            Ref2 := X;
            Obs := Format(Ref2.ReadIsolation());
        end else begin
            Ref2.GetTable(X);
            Obs := Format(Ref2.ReadIsolation());
        end;
        exit(Obs);
    end;

    procedure TRecVar(var X: Record "LT FSH Row"): Text
    begin
        exit(Format(X.ReadIsolation()));
    end;

    procedure TRefVar(var X: RecordRef): Text
    begin
        exit(Format(X.ReadIsolation()));
    end;

    procedure TAnyVar(var X: Variant): Text
    var
        Ref2: RecordRef;
        Obs: Text;
    begin
        if X.IsRecordRef() then begin
            Ref2 := X;
            Obs := Format(Ref2.ReadIsolation());
        end else begin
            Ref2.GetTable(X);
            Obs := Format(Ref2.ReadIsolation());
        end;
        exit(Obs);
    end;

}

codeunit 67104 "LT FST Pub"
{
    [IntegrationEvent(false, false)]
    procedure OnRec(X: Record "LT FSH Row"; var Obs: Text)
    begin
        
    end;

    [IntegrationEvent(false, false)]
    procedure OnRef(X: RecordRef; var Obs: Text)
    begin
        
    end;

    [IntegrationEvent(false, false)]
    procedure OnAny(X: Variant; var Obs: Text)
    begin
        
    end;

    [IntegrationEvent(false, false)]
    procedure OnRecVar(var X: Record "LT FSH Row"; var Obs: Text)
    begin
        
    end;

    [IntegrationEvent(false, false)]
    procedure OnRefVar(var X: RecordRef; var Obs: Text)
    begin
        
    end;

    [IntegrationEvent(false, false)]
    procedure OnAnyVar(var X: Variant; var Obs: Text)
    begin
        
    end;

}

codeunit 67109 "LT FST Sub"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT FST Pub", 'OnRec', '', false, false)]
    local procedure SubOnRec(X: Record "LT FSH Row"; var Obs: Text)
    begin
        Obs := Format(X.ReadIsolation());
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT FST Pub", 'OnRef', '', false, false)]
    local procedure SubOnRef(X: RecordRef; var Obs: Text)
    begin
        Obs := Format(X.ReadIsolation());
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT FST Pub", 'OnAny', '', false, false)]
    local procedure SubOnAny(X: Variant; var Obs: Text)
    var
        Ref2: RecordRef;
    begin
        if X.IsRecordRef() then begin
            Ref2 := X;
            Obs := Format(Ref2.ReadIsolation());
        end else begin
            Ref2.GetTable(X);
            Obs := Format(Ref2.ReadIsolation());
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT FST Pub", 'OnRecVar', '', false, false)]
    local procedure SubOnRecVar(var X: Record "LT FSH Row"; var Obs: Text)
    begin
        Obs := Format(X.ReadIsolation());
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT FST Pub", 'OnRefVar', '', false, false)]
    local procedure SubOnRefVar(var X: RecordRef; var Obs: Text)
    begin
        Obs := Format(X.ReadIsolation());
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT FST Pub", 'OnAnyVar', '', false, false)]
    local procedure SubOnAnyVar(var X: Variant; var Obs: Text)
    var
        Ref2: RecordRef;
    begin
        if X.IsRecordRef() then begin
            Ref2 := X;
            Obs := Format(Ref2.ReadIsolation());
        end else begin
            Ref2.GetTable(X);
            Obs := Format(Ref2.ReadIsolation());
        end;
    end;

}

codeunit 67110 "LT FST Transfer Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure R_AssignRec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT FSH Row";
        X: Record "LT FSH Row";
        Obs: Text;
    begin
        Seed();
        R.FindSet(true);
        X := R;
        Obs := Format(X.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'Default');
        Observer.Verify();
    end;

    [Test]
    procedure VRR_AssignRec()
    var
        Observer: Codeunit "Probe Observer";
        X: Record "LT FSH Row";
        RecRef: RecordRef;
        V: Variant;
        Obs: Text;
    begin
        Seed();
        RecRef.Open(Database::"LT FSH Row");
        RecRef.FindSet(true);
        V := RecRef;
        X := V;
        Obs := Format(X.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'Default');
        Observer.Verify();
    end;

    [Test]
    procedure VRR_AssignRef()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        Ref2: RecordRef;
        V: Variant;
        Obs: Text;
    begin
        Seed();
        RecRef.Open(Database::"LT FSH Row");
        RecRef.FindSet(true);
        V := RecRef;
        Ref2 := V;
        Obs := Format(Ref2.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure VRR_AssignVar()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        Ref2: RecordRef;
        V: Variant;
        V2: Variant;
        Obs: Text;
    begin
        Seed();
        RecRef.Open(Database::"LT FSH Row");
        RecRef.FindSet(true);
        V := RecRef;
        V2 := V;
        if V2.IsRecordRef() then begin
            Ref2 := V2;
            Obs := Format(Ref2.ReadIsolation());
        end else begin
            Ref2.GetTable(V2);
            Obs := Format(Ref2.ReadIsolation());
        end;
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure VR_ValRec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT FSH Row";
        V: Variant;
        Obs: Text;
    begin
        Seed();
        R.FindSet(true);
        V := R;
        Obs := ByRec(V);
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'Default');
        Observer.Verify();
    end;

    [Test]
    procedure VRR_ValRec()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        V: Variant;
        Obs: Text;
    begin
        Seed();
        RecRef.Open(Database::"LT FSH Row");
        RecRef.FindSet(true);
        V := RecRef;
        Obs := ByRec(V);
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'Default');
        Observer.Verify();
    end;

    [Test]
    procedure RR_ValRef()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        Obs: Text;
    begin
        Seed();
        RecRef.Open(Database::"LT FSH Row");
        RecRef.FindSet(true);
        Obs := ByRef(RecRef);
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure VRR_ValRef()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        V: Variant;
        Obs: Text;
    begin
        Seed();
        RecRef.Open(Database::"LT FSH Row");
        RecRef.FindSet(true);
        V := RecRef;
        Obs := ByRef(V);
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure RR_ValVar()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        Obs: Text;
    begin
        Seed();
        RecRef.Open(Database::"LT FSH Row");
        RecRef.FindSet(true);
        Obs := ByAny(RecRef);
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure VRR_ValVar()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        V: Variant;
        Obs: Text;
    begin
        Seed();
        RecRef.Open(Database::"LT FSH Row");
        RecRef.FindSet(true);
        V := RecRef;
        Obs := ByAny(V);
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure RR_VarRef()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        Obs: Text;
    begin
        Seed();
        RecRef.Open(Database::"LT FSH Row");
        RecRef.FindSet(true);
        Obs := VRef(RecRef);
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure VRR_VarVar()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        V: Variant;
        Obs: Text;
    begin
        Seed();
        RecRef.Open(Database::"LT FSH Row");
        RecRef.FindSet(true);
        V := RecRef;
        Obs := VAny(V);
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure VR_RetRec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT FSH Row";
        V: Variant;
        Obs: Text;
    begin
        Seed();
        R.FindSet(true);
        V := R;
        Obs := Format(RetRecOfAny(V).ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'Default');
        Observer.Verify();
    end;

    [Test]
    procedure VRR_RetRec()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        V: Variant;
        Obs: Text;
    begin
        Seed();
        RecRef.Open(Database::"LT FSH Row");
        RecRef.FindSet(true);
        V := RecRef;
        Obs := Format(RetRecOfAny(V).ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'Default');
        Observer.Verify();
    end;

    [Test]
    procedure RR_RetRef()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        Obs: Text;
    begin
        Seed();
        RecRef.Open(Database::"LT FSH Row");
        RecRef.FindSet(true);
        Obs := Format(RetRefOfRef(RecRef).ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure VRR_RetRef()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        V: Variant;
        Obs: Text;
    begin
        Seed();
        RecRef.Open(Database::"LT FSH Row");
        RecRef.FindSet(true);
        V := RecRef;
        Obs := Format(RetRefOfAny(V).ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure RR_RetVar()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        Ref2: RecordRef;
        V2: Variant;
        Obs: Text;
    begin
        Seed();
        RecRef.Open(Database::"LT FSH Row");
        RecRef.FindSet(true);
        V2 := RetAnyOfRef(RecRef);
        if V2.IsRecordRef() then begin
            Ref2 := V2;
            Obs := Format(Ref2.ReadIsolation());
        end else begin
            Ref2.GetTable(V2);
            Obs := Format(Ref2.ReadIsolation());
        end;
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure VR_RetVar()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT FSH Row";
        Ref2: RecordRef;
        V: Variant;
        V2: Variant;
        Obs: Text;
    begin
        Seed();
        R.FindSet(true);
        V := R;
        V2 := RetAnyOfAny(V);
        if V2.IsRecordRef() then begin
            Ref2 := V2;
            Obs := Format(Ref2.ReadIsolation());
        end else begin
            Ref2.GetTable(V2);
            Obs := Format(Ref2.ReadIsolation());
        end;
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure VRR_RetVar()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        Ref2: RecordRef;
        V: Variant;
        V2: Variant;
        Obs: Text;
    begin
        Seed();
        RecRef.Open(Database::"LT FSH Row");
        RecRef.FindSet(true);
        V := RecRef;
        V2 := RetAnyOfAny(V);
        if V2.IsRecordRef() then begin
            Ref2 := V2;
            Obs := Format(Ref2.ReadIsolation());
        end else begin
            Ref2.GetTable(V2);
            Obs := Format(Ref2.ReadIsolation());
        end;
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure Local_RetRef()
    var
        Observer: Codeunit "Probe Observer";
        Ref2: RecordRef;
        Obs: Text;
    begin
        Seed();
        Ref2 := FoundRef();
        Obs := Format(Ref2.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure Local_RetRefDirect()
    var
        Observer: Codeunit "Probe Observer";
        Obs: Text;
    begin
        Seed();
        Obs := Format(FoundRef().ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure Local_RetVarRef()
    var
        Observer: Codeunit "Probe Observer";
        Ref2: RecordRef;
        V2: Variant;
        Obs: Text;
    begin
        Seed();
        V2 := FoundVarRef();
        if V2.IsRecordRef() then begin
            Ref2 := V2;
            Obs := Format(Ref2.ReadIsolation());
        end else begin
            Ref2.GetTable(V2);
            Obs := Format(Ref2.ReadIsolation());
        end;
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure R_ElemRec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT FSH Row";
        Arr: array[2] of Record "LT FSH Row";
        Obs: Text;
    begin
        Seed();
        R.FindSet(true);
        Arr[1] := R;
        Obs := Format(Arr[1].ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'Default');
        Observer.Verify();
    end;

    [Test]
    procedure VR_ElemRec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT FSH Row";
        V: Variant;
        Arr: array[2] of Record "LT FSH Row";
        Obs: Text;
    begin
        Seed();
        R.FindSet(true);
        V := R;
        Arr[1] := V;
        Obs := Format(Arr[1].ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'Default');
        Observer.Verify();
    end;

    [Test]
    procedure VRR_ElemRec()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        V: Variant;
        Arr: array[2] of Record "LT FSH Row";
        Obs: Text;
    begin
        Seed();
        RecRef.Open(Database::"LT FSH Row");
        RecRef.FindSet(true);
        V := RecRef;
        Arr[1] := V;
        Obs := Format(Arr[1].ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'Default');
        Observer.Verify();
    end;

    [Test]
    procedure RR_ElemRef()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        RefArr: array[2] of RecordRef;
        Obs: Text;
    begin
        Seed();
        RecRef.Open(Database::"LT FSH Row");
        RecRef.FindSet(true);
        RefArr[1] := RecRef;
        Obs := Format(RefArr[1].ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure VRR_ElemRef()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        V: Variant;
        RefArr: array[2] of RecordRef;
        Obs: Text;
    begin
        Seed();
        RecRef.Open(Database::"LT FSH Row");
        RecRef.FindSet(true);
        V := RecRef;
        RefArr[1] := V;
        Obs := Format(RefArr[1].ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure RR_ElemVar()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        Ref2: RecordRef;
        VArr: array[2] of Variant;
        Obs: Text;
    begin
        Seed();
        RecRef.Open(Database::"LT FSH Row");
        RecRef.FindSet(true);
        VArr[1] := RecRef;
        if VArr[1].IsRecordRef() then begin
            Ref2 := VArr[1];
            Obs := Format(Ref2.ReadIsolation());
        end else begin
            Ref2.GetTable(VArr[1]);
            Obs := Format(Ref2.ReadIsolation());
        end;
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure VR_ElemVar()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT FSH Row";
        Ref2: RecordRef;
        V: Variant;
        VArr: array[2] of Variant;
        Obs: Text;
    begin
        Seed();
        R.FindSet(true);
        V := R;
        VArr[1] := V;
        if VArr[1].IsRecordRef() then begin
            Ref2 := VArr[1];
            Obs := Format(Ref2.ReadIsolation());
        end else begin
            Ref2.GetTable(VArr[1]);
            Obs := Format(Ref2.ReadIsolation());
        end;
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure VRR_ElemVar()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        Ref2: RecordRef;
        V: Variant;
        VArr: array[2] of Variant;
        Obs: Text;
    begin
        Seed();
        RecRef.Open(Database::"LT FSH Row");
        RecRef.FindSet(true);
        V := RecRef;
        VArr[1] := V;
        if VArr[1].IsRecordRef() then begin
            Ref2 := VArr[1];
            Obs := Format(Ref2.ReadIsolation());
        end else begin
            Ref2.GetTable(VArr[1]);
            Obs := Format(Ref2.ReadIsolation());
        end;
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure R_ElemRecByVal()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT FSH Row";
        Arr: array[2] of Record "LT FSH Row";
        Obs: Text;
    begin
        Seed();
        R.FindSet(true);
        Arr[1] := R;
        Obs := FirstRec(Arr);
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'Default');
        Observer.Verify();
    end;

    [Test]
    procedure RR_ElemRefByVal()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        RefArr: array[2] of RecordRef;
        Obs: Text;
    begin
        Seed();
        RecRef.Open(Database::"LT FSH Row");
        RecRef.FindSet(true);
        RefArr[1] := RecRef;
        Obs := FirstRef(RefArr);
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure RR_ElemVarByVal()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        VArr: array[2] of Variant;
        Obs: Text;
    begin
        Seed();
        RecRef.Open(Database::"LT FSH Row");
        RecRef.FindSet(true);
        VArr[1] := RecRef;
        Obs := FirstAny(VArr);
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure VR_ElemVarByVal()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT FSH Row";
        V: Variant;
        VArr: array[2] of Variant;
        Obs: Text;
    begin
        Seed();
        R.FindSet(true);
        V := R;
        VArr[1] := V;
        Obs := FirstAny(VArr);
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure VRR_ElemVarByVal()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        V: Variant;
        VArr: array[2] of Variant;
        Obs: Text;
    begin
        Seed();
        RecRef.Open(Database::"LT FSH Row");
        RecRef.FindSet(true);
        V := RecRef;
        VArr[1] := V;
        Obs := FirstAny(VArr);
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure VRR_GetTable()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        Ref2: RecordRef;
        V: Variant;
        Obs: Text;
    begin
        Seed();
        RecRef.Open(Database::"LT FSH Row");
        RecRef.FindSet(true);
        V := RecRef;
        Ref2.GetTable(V);
        Obs := Format(Ref2.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure VR_CopyRec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT FSH Row";
        X: Record "LT FSH Row";
        V: Variant;
        Obs: Text;
    begin
        Seed();
        R.FindSet(true);
        V := R;
        X.Copy(V);
        Obs := Format(X.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure RR_CopyRef()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        Ref2: RecordRef;
        Obs: Text;
    begin
        Seed();
        RecRef.Open(Database::"LT FSH Row");
        RecRef.FindSet(true);
        Ref2.Open(Database::"LT FSH Row");
        Ref2.Copy(RecRef);
        Obs := Format(Ref2.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure VR_EvRec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT FSH Row";
        V: Variant;
        Pub: Codeunit "LT FST Pub";
        Obs: Text;
    begin
        Seed();
        R.FindSet(true);
        V := R;
        Pub.OnRec(V, Obs);
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'Default');
        Observer.Verify();
    end;

    [Test]
    procedure VRR_EvRec()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        V: Variant;
        Pub: Codeunit "LT FST Pub";
        Obs: Text;
    begin
        Seed();
        RecRef.Open(Database::"LT FSH Row");
        RecRef.FindSet(true);
        V := RecRef;
        Pub.OnRec(V, Obs);
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'Default');
        Observer.Verify();
    end;

    [Test]
    procedure RR_EvRef()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        Pub: Codeunit "LT FST Pub";
        Obs: Text;
    begin
        Seed();
        RecRef.Open(Database::"LT FSH Row");
        RecRef.FindSet(true);
        Pub.OnRef(RecRef, Obs);
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure VRR_EvRef()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        V: Variant;
        Pub: Codeunit "LT FST Pub";
        Obs: Text;
    begin
        Seed();
        RecRef.Open(Database::"LT FSH Row");
        RecRef.FindSet(true);
        V := RecRef;
        Pub.OnRef(V, Obs);
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure RR_EvAny()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        Pub: Codeunit "LT FST Pub";
        Obs: Text;
    begin
        Seed();
        RecRef.Open(Database::"LT FSH Row");
        RecRef.FindSet(true);
        Pub.OnAny(RecRef, Obs);
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure VRR_EvAny()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        V: Variant;
        Pub: Codeunit "LT FST Pub";
        Obs: Text;
    begin
        Seed();
        RecRef.Open(Database::"LT FSH Row");
        RecRef.FindSet(true);
        V := RecRef;
        Pub.OnAny(V, Obs);
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure RR_EvRefVar()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        Pub: Codeunit "LT FST Pub";
        Obs: Text;
    begin
        Seed();
        RecRef.Open(Database::"LT FSH Row");
        RecRef.FindSet(true);
        Pub.OnRefVar(RecRef, Obs);
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure VR_EvAnyVar()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT FSH Row";
        V: Variant;
        Pub: Codeunit "LT FST Pub";
        Obs: Text;
    begin
        Seed();
        R.FindSet(true);
        V := R;
        Pub.OnAnyVar(V, Obs);
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure VRR_EvAnyVar()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        V: Variant;
        Pub: Codeunit "LT FST Pub";
        Obs: Text;
    begin
        Seed();
        RecRef.Open(Database::"LT FSH Row");
        RecRef.FindSet(true);
        V := RecRef;
        Pub.OnAnyVar(V, Obs);
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure R_IfRec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT FSH Row";
        Reader: Interface "LT FST Reader";
        Impl: Codeunit "LT FST Impl";
        Obs: Text;
    begin
        Seed();
        R.FindSet(true);
        Reader := Impl;
        Obs := Reader.TRec(R);
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'Default');
        Observer.Verify();
    end;

    [Test]
    procedure VR_IfRec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT FSH Row";
        V: Variant;
        Reader: Interface "LT FST Reader";
        Impl: Codeunit "LT FST Impl";
        Obs: Text;
    begin
        Seed();
        R.FindSet(true);
        V := R;
        Reader := Impl;
        Obs := Reader.TRec(V);
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'Default');
        Observer.Verify();
    end;

    [Test]
    procedure VRR_IfRec()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        V: Variant;
        Reader: Interface "LT FST Reader";
        Impl: Codeunit "LT FST Impl";
        Obs: Text;
    begin
        Seed();
        RecRef.Open(Database::"LT FSH Row");
        RecRef.FindSet(true);
        V := RecRef;
        Reader := Impl;
        Obs := Reader.TRec(V);
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'Default');
        Observer.Verify();
    end;

    [Test]
    procedure RR_IfRef()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        Reader: Interface "LT FST Reader";
        Impl: Codeunit "LT FST Impl";
        Obs: Text;
    begin
        Seed();
        RecRef.Open(Database::"LT FSH Row");
        RecRef.FindSet(true);
        Reader := Impl;
        Obs := Reader.TRef(RecRef);
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure VRR_IfRef()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        V: Variant;
        Reader: Interface "LT FST Reader";
        Impl: Codeunit "LT FST Impl";
        Obs: Text;
    begin
        Seed();
        RecRef.Open(Database::"LT FSH Row");
        RecRef.FindSet(true);
        V := RecRef;
        Reader := Impl;
        Obs := Reader.TRef(V);
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure R_IfAny()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT FSH Row";
        Reader: Interface "LT FST Reader";
        Impl: Codeunit "LT FST Impl";
        Obs: Text;
    begin
        Seed();
        R.FindSet(true);
        Reader := Impl;
        Obs := Reader.TAny(R);
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure RR_IfAny()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        Reader: Interface "LT FST Reader";
        Impl: Codeunit "LT FST Impl";
        Obs: Text;
    begin
        Seed();
        RecRef.Open(Database::"LT FSH Row");
        RecRef.FindSet(true);
        Reader := Impl;
        Obs := Reader.TAny(RecRef);
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure VR_IfAny()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT FSH Row";
        V: Variant;
        Reader: Interface "LT FST Reader";
        Impl: Codeunit "LT FST Impl";
        Obs: Text;
    begin
        Seed();
        R.FindSet(true);
        V := R;
        Reader := Impl;
        Obs := Reader.TAny(V);
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure VRR_IfAny()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        V: Variant;
        Reader: Interface "LT FST Reader";
        Impl: Codeunit "LT FST Impl";
        Obs: Text;
    begin
        Seed();
        RecRef.Open(Database::"LT FSH Row");
        RecRef.FindSet(true);
        V := RecRef;
        Reader := Impl;
        Obs := Reader.TAny(V);
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure R_IfRecVar()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT FSH Row";
        Reader: Interface "LT FST Reader";
        Impl: Codeunit "LT FST Impl";
        Obs: Text;
    begin
        Seed();
        R.FindSet(true);
        Reader := Impl;
        Obs := Reader.TRecVar(R);
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure RR_IfRefVar()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        Reader: Interface "LT FST Reader";
        Impl: Codeunit "LT FST Impl";
        Obs: Text;
    begin
        Seed();
        RecRef.Open(Database::"LT FSH Row");
        RecRef.FindSet(true);
        Reader := Impl;
        Obs := Reader.TRefVar(RecRef);
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure VR_IfAnyVar()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT FSH Row";
        V: Variant;
        Reader: Interface "LT FST Reader";
        Impl: Codeunit "LT FST Impl";
        Obs: Text;
    begin
        Seed();
        R.FindSet(true);
        V := R;
        Reader := Impl;
        Obs := Reader.TAnyVar(V);
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure VRR_IfAnyVar()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        V: Variant;
        Reader: Interface "LT FST Reader";
        Impl: Codeunit "LT FST Impl";
        Obs: Text;
    begin
        Seed();
        RecRef.Open(Database::"LT FSH Row");
        RecRef.FindSet(true);
        V := RecRef;
        Reader := Impl;
        Obs := Reader.TAnyVar(V);
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    local procedure Seed()
    var
        R: Record "LT FSH Row";
        i: Integer;
    begin
        R.DeleteAll();
        for i := 1 to 3 do begin
            R.Id := i;
            R.Insert();
        end;
    end;

    local procedure ByRec(X: Record "LT FSH Row"): Text
    begin
        exit(Format(X.ReadIsolation()));
    end;

    local procedure ByRef(X: RecordRef): Text
    begin
        exit(Format(X.ReadIsolation()));
    end;

    local procedure ByAny(X: Variant): Text
    var
        Ref2: RecordRef;
        Obs: Text;
    begin
        if X.IsRecordRef() then begin
            Ref2 := X;
            Obs := Format(Ref2.ReadIsolation());
        end else begin
            Ref2.GetTable(X);
            Obs := Format(Ref2.ReadIsolation());
        end;
        exit(Obs);
    end;

    local procedure VRec(var X: Record "LT FSH Row"): Text
    begin
        exit(Format(X.ReadIsolation()));
    end;

    local procedure VRef(var X: RecordRef): Text
    begin
        exit(Format(X.ReadIsolation()));
    end;

    local procedure VAny(var X: Variant): Text
    var
        Ref2: RecordRef;
        Obs: Text;
    begin
        if X.IsRecordRef() then begin
            Ref2 := X;
            Obs := Format(Ref2.ReadIsolation());
        end else begin
            Ref2.GetTable(X);
            Obs := Format(Ref2.ReadIsolation());
        end;
        exit(Obs);
    end;

    local procedure RetRecOfRec(var X: Record "LT FSH Row"): Record "LT FSH Row"
    begin
        exit(X);
    end;

    local procedure RetAnyOfRec(var X: Record "LT FSH Row"): Variant
    begin
        exit(X);
    end;

    local procedure RetRefOfRef(var X: RecordRef): RecordRef
    begin
        exit(X);
    end;

    local procedure RetAnyOfRef(var X: RecordRef): Variant
    begin
        exit(X);
    end;

    local procedure RetRecOfAny(var X: Variant): Record "LT FSH Row"
    begin
        exit(X);
    end;

    local procedure RetRefOfAny(var X: Variant): RecordRef
    begin
        exit(X);
    end;

    local procedure RetAnyOfAny(var X: Variant): Variant
    begin
        exit(X);
    end;

    local procedure FoundRef(): RecordRef
    var
        X: RecordRef;
    begin
        X.Open(Database::"LT FSH Row");
        X.FindSet(true);
        exit(X);
    end;

    local procedure FoundVarRef(): Variant
    var
        X: RecordRef;
    begin
        X.Open(Database::"LT FSH Row");
        X.FindSet(true);
        exit(X);
    end;

    local procedure FirstRec(A: array[2] of Record "LT FSH Row"): Text
    begin
        exit(Format(A[1].ReadIsolation()));
    end;

    local procedure FirstRef(A: array[2] of RecordRef): Text
    begin
        exit(Format(A[1].ReadIsolation()));
    end;

    local procedure FirstAny(A: array[2] of Variant): Text
    var
        Ref2: RecordRef;
        Obs: Text;
    begin
        if A[1].IsRecordRef() then begin
            Ref2 := A[1];
            Obs := Format(Ref2.ReadIsolation());
        end else begin
            Ref2.GetTable(A[1]);
            Obs := Format(Ref2.ReadIsolation());
        end;
        exit(Obs);
    end;
}
