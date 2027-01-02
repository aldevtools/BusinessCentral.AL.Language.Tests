// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-clearall-method
// Scope: in-scope
// Fixtures used: own objects in this file (names start with CAB)
// Area: ClearAll on an object whose codeunit and Interface globals hold a SingleInstance codeunit, a bound instance or a
//   link back to themselves.
// Probe: from al-runner issue 12493.
// What BC did (measured on 28.5): ClearAll keeps each of these globals assigned to the same instance and resets that
//   instance in place. Scalar globals go to their default, the rows of its temporary record global stay, the event binding
//   stays, and it goes on through the instance's own codeunit globals, arrays and interfaces, self links and cycles
//   included. A SingleInstance codeunit behind an Interface global is not reset and the global stays assigned.
// BC versions: 27, 28, 29
// Values are N/temporary row count of an instance; raise is the number of bound subscribers one event raise reaches.
// Not measured: 27.5 and 29.0. A bound instance with a Text or Code global beside a temporary table. UnbindSubscription
//   after ClearAll.

table 93990 "CAB Row"
{
    DataClassification = SystemMetadata;

    fields { field(1; N; Integer) { } }
    keys { key(PK; N) { } }
}

interface "CAB IState"
{
    procedure St(): Text;
    procedure Write(V: Integer);
}

codeunit 93972 "CAB Single" implements "CAB IState"
{
    SingleInstance = true;

    var
        N: Integer;
        T: Record "CAB Row" temporary;

    procedure St(): Text
    begin
        exit(StrSubstNo('%1/%2', N, T.Count()));
    end;

    procedure Write(V: Integer)
    begin
        N := V;
        T.N := V;
        if T.Insert() then;
    end;

    procedure Reset0()
    begin
        N := 0;
        T.DeleteAll();
    end;
}

codeunit 93973 "CAB Iface Owner"
{
    var
        I: Interface "CAB IState";
        A: array[2] of Interface "CAB IState";

    procedure Assign(Elem: Boolean)
    var
        S: Codeunit "CAB Single";
    begin
        if Elem then
            A[2] := S
        else
            I := S;
    end;

    procedure WriteThrough(Elem: Boolean; V: Integer)
    begin
        if Elem then
            A[2].Write(V)
        else
            I.Write(V);
    end;

    procedure DoClear()
    begin
        ClearAll();
    end;

    procedure ReadThrough(Elem: Boolean): Text
    var
        R: Text;
    begin
        if not TryRead(Elem, R) then
            R := 'error: ' + GetLastErrorText();
        exit(R);
    end;

    [TryFunction]
    local procedure TryRead(Elem: Boolean; var R: Text)
    begin
        if Elem then
            R := A[2].St()
        else
            R := I.St();
    end;
}

codeunit 93974 "CAB Publisher"
{
    procedure Raise(): Integer
    var
        C: Integer;
    begin
        OnRaise(C);
        exit(C);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnRaise(var C: Integer)
    begin
    end;
}

codeunit 93975 "CAB Bound"
{
    EventSubscriberInstance = Manual;

    var
        N: Integer;
        T: Record "CAB Row" temporary;

    procedure Set(V: Integer)
    begin
        N := V;
        T.N := V;
        if T.Insert() then;
    end;

    procedure St(): Text
    begin
        exit(StrSubstNo('%1/%2', N, T.Count()));
    end;

    procedure Bind()
    begin
        BindSubscription(this);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"CAB Publisher", OnRaise, '', false, false)]
    local procedure HandleRaise(var C: Integer)
    begin
        C += 1;
    end;
}

interface "CAB IBound"
{
    procedure Set(V: Integer);
    procedure St(): Text;
}

codeunit 93976 "CAB Bound Iface" implements "CAB IBound"
{
    EventSubscriberInstance = Manual;

    var
        N: Integer;

    procedure Set(V: Integer)
    begin
        N := V;
    end;

    procedure St(): Text
    begin
        exit(Format(N));
    end;

    procedure Bind()
    begin
        BindSubscription(this);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"CAB Publisher", OnRaise, '', false, false)]
    local procedure HandleRaise(var C: Integer)
    begin
        C += 1;
    end;
}

codeunit 93977 "CAB Holder"
{
    var
        S: Codeunit "CAB Bound";
        A: array[2] of Codeunit "CAB Bound";
        I: Interface "CAB IBound";

    procedure Take(var V: Codeunit "CAB Bound")
    begin
        S := V;
    end;

    procedure MakeOwn(Kind: Integer)
    var
        B: Codeunit "CAB Bound Iface";
    begin
        case Kind of
            0:
                begin
                    S.Bind();
                    S.Set(7);
                end;
            1:
                begin
                    A[2].Bind();
                    A[2].Set(7);
                end;
            2:
                begin
                    B.Bind();
                    B.Set(7);
                    I := B;
                end;
        end;
    end;

    procedure St(Kind: Integer): Text
    var
        R: Text;
    begin
        if not TryRead(Kind, R) then
            R := 'error';
        exit(R);
    end;

    [TryFunction]
    local procedure TryRead(Kind: Integer; var R: Text)
    begin
        case Kind of
            0:
                R := S.St();
            1:
                R := A[2].St();
            2:
                R := I.St();
        end;
    end;

    procedure Write(Kind: Integer; V: Integer)
    begin
        case Kind of
            0:
                S.Set(V);
            1:
                A[2].Set(V);
            2:
                I.Set(V);
        end;
    end;
}

codeunit 93978 "CAB Holder Holder"
{
    var
        H: Codeunit "CAB Holder";

    procedure Take(var V: Codeunit "CAB Holder")
    begin
        H := V;
    end;

    procedure St(): Text
    begin
        exit(H.St(0));
    end;

    procedure Write(V: Integer)
    begin
        H.Write(0, V);
    end;
}

codeunit 93979 "CAB Owner"
{
    var
        S: Codeunit "CAB Bound";
        H: Codeunit "CAB Holder";
        H2: Codeunit "CAB Holder Holder";
        A: array[2] of Codeunit "CAB Bound";

    procedure Take(var V: Codeunit "CAB Bound")
    begin
        S := V;
    end;

    procedure TakeElem(var V: Codeunit "CAB Bound")
    begin
        A[2] := V;
    end;

    procedure TakeH2(var V: Codeunit "CAB Holder Holder")
    begin
        H2 := V;
    end;

    procedure Holder(var V: Codeunit "CAB Holder")
    begin
        V := H;
    end;

    procedure DoClear()
    begin
        ClearAll();
    end;

    procedure St(): Text
    begin
        exit(S.St());
    end;

    procedure StElem(): Text
    begin
        exit(A[2].St());
    end;

    procedure StH(Kind: Integer): Text
    begin
        exit(H.St(Kind));
    end;

    procedure StH2(): Text
    begin
        exit(H2.St());
    end;

    procedure Write(V: Integer)
    begin
        S.Set(V);
    end;

    procedure WriteElem(V: Integer)
    begin
        A[2].Set(V);
    end;

    procedure WriteH(Kind: Integer; V: Integer)
    begin
        H.Write(Kind, V);
    end;

    procedure WriteH2(V: Integer)
    begin
        H2.Write(V);
    end;
}

table 93991 "CAB Owner Table"
{
    DataClassification = SystemMetadata;

    fields { field(1; N; Integer) { } }
    keys { key(PK; N) { } }

    var
        S: Codeunit "CAB Bound";
        H: Codeunit "CAB Holder";

    procedure Take(var V: Codeunit "CAB Bound")
    begin
        S := V;
    end;

    procedure TakeH(var V: Codeunit "CAB Holder")
    begin
        H := V;
    end;

    procedure DoClear()
    begin
        ClearAll();
    end;

    procedure St(): Text
    begin
        exit(S.St() + ' h=' + H.St(0));
    end;
}

table 93992 "CAB Extended Table"
{
    DataClassification = SystemMetadata;

    fields { field(1; N; Integer) { } }
    keys { key(PK; N) { } }

    procedure DoClear()
    begin
        ClearAll();
    end;
}

tableextension 93990 "CAB Table Ext" extends "CAB Extended Table"
{
    var
        S: Codeunit "CAB Bound";
        H: Codeunit "CAB Holder";

    procedure Take(var V: Codeunit "CAB Bound")
    begin
        S := V;
    end;

    procedure TakeH(var V: Codeunit "CAB Holder")
    begin
        H := V;
    end;

    procedure St(): Text
    begin
        exit(S.St() + ' h=' + H.St(0));
    end;
}

report 93972 "CAB Owner Report"
{
    ProcessingOnly = true;

    var
        S: Codeunit "CAB Bound";
        H: Codeunit "CAB Holder";

    procedure Take(var V: Codeunit "CAB Bound")
    begin
        S := V;
    end;

    procedure TakeH(var V: Codeunit "CAB Holder")
    begin
        H := V;
    end;

    procedure DoClear()
    begin
        ClearAll();
    end;

    procedure St(): Text
    begin
        exit(S.St() + ' h=' + H.St(0));
    end;
}

page 93974 "CAB Owner Page"
{
    var
        S: Codeunit "CAB Bound";
        H: Codeunit "CAB Holder";

    procedure Take(var V: Codeunit "CAB Bound")
    begin
        S := V;
    end;

    procedure TakeH(var V: Codeunit "CAB Holder")
    begin
        H := V;
    end;

    procedure DoClear()
    begin
        ClearAll();
    end;

    procedure St(): Text
    begin
        exit(S.St() + ' h=' + H.St(0));
    end;
}

interface "CAB ILink"
{
    procedure St(): Text;
}

codeunit 93987 "CAB Self" implements "CAB ILink"
{
    var
        Me: Codeunit "CAB Self";
        I: Interface "CAB ILink";
        Other: Codeunit "CAB Self";
        N: Integer;
        T: Record "CAB Row" temporary;

    procedure Set(V: Integer)
    begin
        N := V;
        T.N := V;
        if T.Insert() then;
    end;

    procedure LinkMe(var V: Codeunit "CAB Self")
    begin
        Me := V;
    end;

    procedure LinkI(V: Interface "CAB ILink")
    begin
        I := V;
    end;

    procedure LinkOther(var V: Codeunit "CAB Self")
    begin
        Other := V;
    end;

    procedure St(): Text
    begin
        exit(StrSubstNo('%1/%2', N, T.Count()));
    end;

    procedure MeSt(): Text
    begin
        exit(Me.St());
    end;

    procedure ISt(): Text
    var
        R: Text;
    begin
        if not TryI(R) then
            R := 'unassigned';
        exit(R);
    end;

    [TryFunction]
    local procedure TryI(var R: Text)
    begin
        R := I.St();
    end;

    procedure OtherSt(): Text
    begin
        exit(Other.St());
    end;
}

codeunit 93988 "CAB Self Owner"
{
    var
        A: Codeunit "CAB Self";

    procedure Run(Kind: Integer): Text
    var
        R: Text;
    begin
        Setup(Kind);
        A.Set(7);
        R := 'before=' + A.St();
        ClearAll();
        R += ' a=' + A.St();
        case Kind of
            1:
                R += ' me=' + A.MeSt();
            2:
                R += ' i=' + A.ISt();
            3:
                R += ' other=' + A.OtherSt();
        end;
        A.Set(9);
        case Kind of
            1:
                R += ' w9 me=' + A.MeSt();
            2:
                R += ' w9 i=' + A.ISt();
            3:
                R += ' w9 other=' + A.OtherSt();
        end;
        exit(R);
    end;

    local procedure Setup(Kind: Integer)
    var
        B: Codeunit "CAB Self";
    begin
        case Kind of
            1:
                A.LinkMe(A);
            2:
                A.LinkI(A);
            3:
                begin
                    A.LinkOther(B);
                    B.LinkOther(A);
                    B.Set(3);
                end;
        end;
    end;
}

// One test codeunit: "CAB Single" is SingleInstance.
codeunit 93989 "CAB ClearAll Bound Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure ClearAll_IfaceGlobalSingleInstance_Untouched_StaysAssigned()
    begin
        Assert.AreEqual('local=0/0 global=0/0 w8 global=8/1', IfaceCell(false, 0), 'untouched');
    end;

    [Test]
    procedure ClearAll_IfaceGlobalSingleInstance_Written_KeepsState()
    begin
        Assert.AreEqual('local=7/1 global=7/1 w8 global=8/2', IfaceCell(false, 1), 'written by another variable');
        Assert.AreEqual('local=7/1 global=7/1 w8 global=8/2', IfaceCell(false, 2), 'written through the global');
    end;

    [Test]
    procedure ClearAll_IfaceElementSingleInstance_Untouched_StaysAssigned()
    begin
        Assert.AreEqual('local=0/0 global=0/0 w8 global=8/1', IfaceCell(true, 0), 'untouched');
    end;

    [Test]
    procedure ClearAll_IfaceElementSingleInstance_Written_KeepsState()
    begin
        Assert.AreEqual('local=7/1 global=7/1 w8 global=8/2', IfaceCell(true, 1), 'written by another variable');
        Assert.AreEqual('local=7/1 global=7/1 w8 global=8/2', IfaceCell(true, 2), 'written through the element');
    end;

    [Test]
    procedure ClearAll_BoundGlobalShared_ResetsKeepsRowsAndBinding()
    var
        O: Codeunit "CAB Owner";
        S: Codeunit "CAB Bound";
        P: Codeunit "CAB Publisher";
        R: Text;
    begin
        S.Bind();
        O.Take(S);
        S.Set(7);
        O.DoClear();
        R := StrSubstNo('local=%1 raise=%2 global=%3', S.St(), P.Raise(), O.St());
        S.Set(8);
        R += ' w8 global=' + O.St();
        O.Write(9);
        R += ' w9 local=' + S.St();
        Assert.AreEqual('local=0/1 raise=1 global=0/1 w8 global=8/2 w9 local=9/3', R, 'bound global shared');
    end;

    [Test]
    procedure ClearAll_HolderOfBound_Unshared_LocalHolds()
    var
        O: Codeunit "CAB Owner";
        S: Codeunit "CAB Bound";
        H: Codeunit "CAB Holder";
        P: Codeunit "CAB Publisher";
        R: Text;
    begin
        S.Bind();
        O.Holder(H);
        H.Take(S);
        Clear(H);
        S.Set(7);
        O.DoClear();
        R := StrSubstNo('local=%1 raise=%2 owner=%3', S.St(), P.Raise(), O.StH(0));
        S.Set(8);
        R += ' w8 owner=' + O.StH(0);
        Assert.AreEqual('local=0/1 raise=1 owner=0/1 w8 owner=8/2', R, 'holder not shared, local holds the bound instance');
    end;

    [Test]
    procedure ClearAll_BoundNothingElseHolds_KeepsBinding()
    var
        O: Codeunit "CAB Owner";
        H: Codeunit "CAB Holder";
        P: Codeunit "CAB Publisher";
        R: Text;
    begin
        O.Holder(H);
        H.MakeOwn(0);
        Clear(H);
        R := StrSubstNo('raisebefore=%1', P.Raise());
        O.DoClear();
        R += StrSubstNo(' raise=%1 owner=%2', P.Raise(), O.StH(0));
        Assert.AreEqual('raisebefore=1 raise=1 owner=0/1', R, 'nothing else holds the bound instance');
    end;

    [Test]
    procedure ClearAll_BoundGrandchild_RootUnshared()
    var
        O: Codeunit "CAB Owner";
        H2: Codeunit "CAB Holder Holder";
        H: Codeunit "CAB Holder";
        S: Codeunit "CAB Bound";
        P: Codeunit "CAB Publisher";
        R: Text;
    begin
        S.Bind();
        H.Take(S);
        H2.Take(H);
        O.TakeH2(H2);
        S.Set(7);
        Clear(H);
        Clear(H2);
        O.DoClear();
        R := StrSubstNo('local=%1 raise=%2 owner=%3', S.St(), P.Raise(), O.StH2());
        O.WriteH2(8);
        R += ' w8 local=' + S.St() + ' owner=' + O.StH2();
        Assert.AreEqual('local=0/1 raise=1 owner=0/1 w8 local=8/2 owner=8/2', R, 'two holders deep');
    end;

    [Test]
    procedure ClearAll_BoundArrayElement_Shared()
    begin
        Assert.AreEqual('raise=1 elem=0/1 local=0/1 w8 elem=8/2 local=8/2', OwnerElem(true), 'element shared');
    end;

    [Test]
    procedure ClearAll_BoundArrayElement_Unshared()
    begin
        Assert.AreEqual('raise=1 elem=0/1 w8 elem=8/2 local=0/0', OwnerElem(false), 'element not shared');
    end;

    [Test]
    procedure ClearAll_HolderArray_Unshared_Bound()
    begin
        Assert.AreEqual('raise=1 owner=0/1 w8 owner=8/2 raise2=1', HolderKind(1), 'holder of an array element');
    end;

    [Test]
    procedure ClearAll_HolderInterface_Unshared_Bound()
    begin
        Assert.AreEqual('raise=1 owner=0 w8 owner=8 raise2=1', HolderKind(2), 'holder of an Interface');
    end;

    [Test]
    procedure ClearAll_HolderScalar_Unshared_Bound()
    begin
        Assert.AreEqual('raise=1 owner=0/1 w8 owner=8/2 raise2=1', HolderKind(0), 'holder of a codeunit variable');
    end;

    [Test]
    procedure ClearAll_Table_BoundAndHolder()
    var
        O: Record "CAB Owner Table";
        H: Codeunit "CAB Holder";
        S: Codeunit "CAB Bound";
        S2: Codeunit "CAB Bound";
        P: Codeunit "CAB Publisher";
        R: Text;
    begin
        S.Bind();
        O.Take(S);
        S.Set(7);
        S2.Bind();
        H.Take(S2);
        O.TakeH(H);
        S2.Set(5);
        O.DoClear();
        R := StrSubstNo('raise=%1 local=%2 owner=%3 local2=%4', P.Raise(), S.St(), O.St(), S2.St());
        S.Set(8);
        H.Write(0, 6);
        R += ' w8 owner=' + O.St();
        Assert.AreEqual('raise=2 local=0/1 owner=0/1 h=0/1 local2=0/1 w8 owner=8/2 h=6/2', R, 'table');
    end;

    [Test]
    procedure ClearAll_TableExt_BoundAndHolder()
    var
        O: Record "CAB Extended Table";
        H: Codeunit "CAB Holder";
        S: Codeunit "CAB Bound";
        S2: Codeunit "CAB Bound";
        P: Codeunit "CAB Publisher";
        R: Text;
    begin
        S.Bind();
        O.Take(S);
        S.Set(7);
        S2.Bind();
        H.Take(S2);
        O.TakeH(H);
        S2.Set(5);
        O.DoClear();
        R := StrSubstNo('raise=%1 local=%2 owner=%3 local2=%4', P.Raise(), S.St(), O.St(), S2.St());
        S.Set(8);
        H.Write(0, 6);
        R += ' w8 owner=' + O.St();
        Assert.AreEqual('raise=2 local=0/1 owner=0/1 h=0/1 local2=0/1 w8 owner=8/2 h=6/2', R, 'table extension');
    end;

    [Test]
    procedure ClearAll_Report_BoundAndHolder()
    var
        O: Report "CAB Owner Report";
        H: Codeunit "CAB Holder";
        S: Codeunit "CAB Bound";
        S2: Codeunit "CAB Bound";
        P: Codeunit "CAB Publisher";
        R: Text;
    begin
        S.Bind();
        O.Take(S);
        S.Set(7);
        S2.Bind();
        H.Take(S2);
        O.TakeH(H);
        S2.Set(5);
        O.DoClear();
        R := StrSubstNo('raise=%1 local=%2 owner=%3 local2=%4', P.Raise(), S.St(), O.St(), S2.St());
        S.Set(8);
        H.Write(0, 6);
        R += ' w8 owner=' + O.St();
        Assert.AreEqual('raise=2 local=0/1 owner=0/1 h=0/1 local2=0/1 w8 owner=8/2 h=6/2', R, 'report');
    end;

    [Test]
    procedure ClearAll_Page_BoundAndHolder()
    var
        O: Page "CAB Owner Page";
        H: Codeunit "CAB Holder";
        S: Codeunit "CAB Bound";
        S2: Codeunit "CAB Bound";
        P: Codeunit "CAB Publisher";
        R: Text;
    begin
        S.Bind();
        O.Take(S);
        S.Set(7);
        S2.Bind();
        H.Take(S2);
        O.TakeH(H);
        S2.Set(5);
        O.DoClear();
        R := StrSubstNo('raise=%1 local=%2 owner=%3 local2=%4', P.Raise(), S.St(), O.St(), S2.St());
        S.Set(8);
        H.Write(0, 6);
        R += ' w8 owner=' + O.St();
        Assert.AreEqual('raise=2 local=0/1 owner=0/1 h=0/1 local2=0/1 w8 owner=8/2 h=6/2', R, 'page');
    end;

    [Test]
    procedure ClearAll_SelfGlobal_KeepsLink()
    var
        O: Codeunit "CAB Self Owner";
    begin
        Assert.AreEqual('before=7/1 a=0/1 me=0/1 w9 me=9/2', O.Run(1), 'codeunit global holds itself');
    end;

    [Test]
    procedure ClearAll_SelfInterface_KeepsLink()
    var
        O: Codeunit "CAB Self Owner";
    begin
        Assert.AreEqual('before=7/1 a=0/1 i=0/1 w9 i=9/2', O.Run(2), 'Interface global holds itself');
    end;

    [Test]
    procedure ClearAll_TwoInstanceCycle_KeepsLinks()
    var
        O: Codeunit "CAB Self Owner";
    begin
        Assert.AreEqual('before=7/1 a=0/1 other=0/1 w9 other=0/1', O.Run(3), 'two instances hold each other');
    end;

    local procedure IfaceCell(Elem: Boolean; Kind: Integer): Text
    var
        O: Codeunit "CAB Iface Owner";
        S: Codeunit "CAB Single";
        R: Text;
    begin
        S.Reset0();
        O.Assign(Elem);
        if Kind = 1 then
            S.Write(7);
        if Kind = 2 then
            O.WriteThrough(Elem, 7);
        O.DoClear();
        R := 'local=' + S.St() + ' global=' + O.ReadThrough(Elem);
        S.Write(8);
        R += ' w8 global=' + O.ReadThrough(Elem);
        exit(R);
    end;

    local procedure OwnerElem(Shared: Boolean): Text
    var
        O: Codeunit "CAB Owner";
        S: Codeunit "CAB Bound";
        P: Codeunit "CAB Publisher";
        R: Text;
    begin
        S.Bind();
        O.TakeElem(S);
        S.Set(7);
        if not Shared then
            Clear(S);
        O.DoClear();
        R := StrSubstNo('raise=%1 elem=%2', P.Raise(), O.StElem());
        if Shared then
            R += ' local=' + S.St();
        O.WriteElem(8);
        R += ' w8 elem=' + O.StElem() + ' local=' + S.St();
        exit(R);
    end;

    // The owner's holder is shared with no other variable after Clear(H).
    local procedure HolderKind(Kind: Integer): Text
    var
        O: Codeunit "CAB Owner";
        H: Codeunit "CAB Holder";
        P: Codeunit "CAB Publisher";
        R: Text;
    begin
        O.Holder(H);
        H.MakeOwn(Kind);
        Clear(H);
        O.DoClear();
        R := StrSubstNo('raise=%1 owner=%2', P.Raise(), O.StH(Kind));
        O.WriteH(Kind, 8);
        R += ' w8 owner=' + O.StH(Kind);
        R += StrSubstNo(' raise2=%1', P.Raise());
        exit(R);
    end;
}
