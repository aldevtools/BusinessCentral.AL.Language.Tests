// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects in XRecCallShapesLayoutObjects.al (96932-96937), with the log
//   "XCS Layout Log" (96937)
// Probe (al-runner issue 6924, round 4 review of runner PR 10280): the xRec filter and filter group reads of
//   XRecCallShapesTests.al on a table without any table extension ("XCS Plain") and on a table whose five extensions declare no
//   trigger ("XCS Quiet").
//   Plain_Fg_TabM_*: Modify(true) of OLD with the shapes of RunFg in XRecCallShapesTests.al: filters set in OnModify (1 SetRange
//     'a', FilterGroup(2), SetRange 'b', read in group 2, then after FilterGroup(0); 2 FilterGroup(0) before the read; 3 group 0
//     only), or set on the variable before Modify(true) (4 the same as 1; 5 FilterGroup(0) before Modify; 6 SetRange 'b' only).
//     Reads: xRec's and Rec's GetFilters, FilterGroup() and GetFilter(V), the variable after Modify (C=), and ProcX called on Rec.
//   {Plain,Quiet}_Flt_{TabI,TabD}_*: Insert(true) of NEW (V 'buf') or Delete(true) of OLD (V 'buf' in the buffer); in OnInsert or
//     OnDelete Rec.SetRange(V, 'a'), xRec.GetFilters (F1), SetCurrentKey(V) or FilterGroup(2), Rec.SetRange(V, 'b'), xRec.GetFilters
//     (F2), for FilterGroup(2) also Rec's filters and both filter groups, then FilterGroup(0) and the same again; then xRec's fields
//     and ProcX called on Rec (its xRec's fields and filters).
//   {Plain,Quiet}_Xw_*: in OnInsert, OnModify ("XCS Plain" only) or OnDelete, xRec.SetRange(V, 'x'), then Rec.SetRange(V, 'b'), then
//     xRec.MarkedOnly(true); reads of xRec's and Rec's filters and MarkedOnly() after each, and the caller's after the call.
// Facts (the same as on "XCS Row" with its declaring extension, XRecCallShapesTests.al):
//   - On a table without extensions and on a table whose extensions declare no trigger, xRec's filters and filter group are
//     Rec's at the moment of the read, in OnInsert, OnModify and OnDelete. In group 2 both read 'V: b' and FilterGroup() 2; after
//     Rec.FilterGroup(0) both read 'V: a' and 0. After SetCurrentKey and SetRange 'b' xRec reads 'V: b'. On Modify(true) this holds
//     also when the variable's filters were set before the call (in group 2, or left in group 0), and the group-0 controls read
//     'V: b', 0, 'b'.
//   - xRec's fields are the record at the call ('NEW/buf' on Insert, 'OLD/buf' on Modify and Delete). ProcX called on Rec sees the
//     same fields, and Rec's filters at the call of ProcX.
//   - Xw: xRec and Rec share one view both ways. After xRec.SetRange(V, 'x') both read 'V: x'; after Rec.SetRange(V, 'b') both
//     read 'V: b'; after xRec.MarkedOnly(true) both read MarkedOnly() Yes, and the caller's variable after the call reads
//     'Marked: Yes, V: b' and MarkedOnly() Yes. The same on both tables, in OnInsert, OnModify and OnDelete.
// BC versions: 27, 28, 29
codeunit 96932 "XCS Layout Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "XCS Layout Log";

    // Clean tables, each with the row OLD (V 'sto') inserted by another variable; the log is off.
    local procedure Start()
    var
        P: Record "XCS Plain";
        Q: Record "XCS Quiet";
    begin
        Log.Reset('', '', 0);
        P.DeleteAll(false);
        P.Init();
        P.K := 'OLD';
        P.V := 'sto';
        P.Insert(false);
        Q.DeleteAll(false);
        Q.Init();
        Q.K := 'OLD';
        Q.V := 'sto';
        Q.Insert(false);
    end;

    // Insert(true) of NEW (Pos 'T.I') or Delete(true) of OLD (Pos 'T.D') on "XCS Plain" in mode 'flt' with act Act.
    local procedure RunFltPlain(Pos: Text; Act: Integer; var Observer: Codeunit "Probe Observer")
    var
        Row: Record "XCS Plain";
    begin
        Start();
        Log.Reset('flt', Pos, Act);
        if Pos = 'T.I' then begin
            Row.Init();
            Row.K := 'NEW';
            Row.V := 'buf';
            Row.Insert(true);
        end else begin
            Row.Get('OLD');
            Row.V := 'buf';
            Row.Delete(true);
        end;
        Observer.Observe('log', Log.Dump());
        Log.Reset('', '', 0);
    end;

    // The same on "XCS Quiet".
    local procedure RunFltQuiet(Pos: Text; Act: Integer; var Observer: Codeunit "Probe Observer")
    var
        Row: Record "XCS Quiet";
    begin
        Start();
        Log.Reset('flt', Pos, Act);
        if Pos = 'T.I' then begin
            Row.Init();
            Row.K := 'NEW';
            Row.V := 'buf';
            Row.Insert(true);
        end else begin
            Row.Get('OLD');
            Row.V := 'buf';
            Row.Delete(true);
        end;
        Observer.Observe('log', Log.Dump());
        Log.Reset('', '', 0);
    end;

    // Modify(true) of OLD (V 'buf' in the buffer) on "XCS Plain" in mode 'fg' with shape Shape (RunFg of XRecCallShapesTests.al).
    local procedure RunFgPlain(Shape: Integer; var Observer: Codeunit "Probe Observer")
    var
        Row: Record "XCS Plain";
    begin
        Start();
        Row.Get('OLD');
        Row.V := 'buf';
        if Shape in [4, 5] then begin
            Row.SetRange(V, 'a');
            Row.FilterGroup(2);
            Row.SetRange(V, 'b');
            if Shape = 5 then
                Row.FilterGroup(0);
        end;
        if Shape = 6 then
            Row.SetRange(V, 'b');
        Log.Reset('fg', 'T.M', Shape);
        Row.Modify(true);
        Log.Add('C=' + Row.GetFilters() + ' CG=' + Format(Row.FilterGroup()));
        Observer.Observe('log', Log.Dump());
        Log.Reset('', '', 0);
    end;

    // Insert(true) of NEW (Pos 'T.I'), Modify(true) (Pos 'T.M', "XCS Plain" only) or Delete(true) of OLD (Pos 'T.D') in mode 'xw' on
    // "XCS Plain" (Quiet false) or "XCS Quiet"; then the caller's filters and MarkedOnly() (C=).
    local procedure RunXw(Quiet: Boolean; Pos: Text; var Observer: Codeunit "Probe Observer")
    var
        P: Record "XCS Plain";
        Q: Record "XCS Quiet";
    begin
        Start();
        Log.Reset('xw', Pos, 0);
        if Quiet then begin
            if Pos = 'T.I' then begin
                Q.Init();
                Q.K := 'NEW';
                Q.V := 'buf';
                Q.Insert(true);
            end else begin
                Q.Get('OLD');
                Q.V := 'buf';
                Q.Delete(true);
            end;
            Log.Add('C=' + Q.GetFilters() + ' CM=' + Format(Q.MarkedOnly()));
        end else begin
            case Pos of
                'T.I':
                    begin
                        P.Init();
                        P.K := 'NEW';
                        P.V := 'buf';
                        P.Insert(true);
                    end;
                'T.M':
                    begin
                        P.Get('OLD');
                        P.V := 'buf';
                        P.Modify(true);
                    end;
                'T.D':
                    begin
                        P.Get('OLD');
                        P.V := 'buf';
                        P.Delete(true);
                    end;
            end;
            Log.Add('C=' + P.GetFilters() + ' CM=' + Format(P.MarkedOnly()));
        end;
        Observer.Observe('log', Log.Dump());
        Log.Reset('', '', 0);
    end;

    [Test]
    procedure Plain_Fg_TabM_Shape1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFgPlain(1, Observer);
        Observer.Expect('log', 'X=V: b XG=2 XV=b R=V: b RG=2 RV=b ; X0=V: a XG=0 XV=a R=V: a RG=0 RV=a ; P=OLD/buf V: a ; C=V: a CG=0');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_Fg_TabM_Shape2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFgPlain(2, Observer);
        Observer.Expect('log', 'X=V: a XG=0 XV=a R=V: a RG=0 RV=a ; P=OLD/buf V: a ; C=V: a CG=0');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_Fg_TabM_Shape3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFgPlain(3, Observer);
        Observer.Expect('log', 'X=V: b XG=0 XV=b R=V: b RG=0 RV=b ; P=OLD/buf V: b ; C=V: b CG=0');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_Fg_TabM_Shape4()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFgPlain(4, Observer);
        Observer.Expect('log', 'X=V: b XG=2 XV=b R=V: b RG=2 RV=b ; X0=V: a XG=0 XV=a R=V: a RG=0 RV=a ; P=OLD/buf V: a ; C=V: a CG=0');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_Fg_TabM_Shape5()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFgPlain(5, Observer);
        Observer.Expect('log', 'X=V: a XG=0 XV=a R=V: a RG=0 RV=a ; P=OLD/buf V: a ; C=V: a CG=0');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_Fg_TabM_Shape6()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFgPlain(6, Observer);
        Observer.Expect('log', 'X=V: b XG=0 XV=b R=V: b RG=0 RV=b ; P=OLD/buf V: b ; C=V: b CG=0');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_Flt_TabI_SetCurrentKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFltPlain('T.I', 1, Observer);
        Observer.Expect('log', 'F1=V: a ; F2=V: b ; X=NEW/buf ; P=NEW/buf V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_Flt_TabI_FilterGroup2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFltPlain('T.I', 7, Observer);
        Observer.Expect('log', 'F1=V: a ; F2=V: b ; R2=V: b ; G2 x=2 r=2 ; F0=V: a ; R0=V: a ; G0 x=0 r=0 ; X=NEW/buf ; P=NEW/buf V: a');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_Flt_TabD_SetCurrentKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFltPlain('T.D', 1, Observer);
        Observer.Expect('log', 'F1=V: a ; F2=V: b ; X=OLD/buf ; P=OLD/buf V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_Flt_TabD_FilterGroup2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFltPlain('T.D', 7, Observer);
        Observer.Expect('log', 'F1=V: a ; F2=V: b ; R2=V: b ; G2 x=2 r=2 ; F0=V: a ; R0=V: a ; G0 x=0 r=0 ; X=OLD/buf ; P=OLD/buf V: a');
        Observer.Verify();
    end;

    [Test]
    procedure Quiet_Flt_TabI_SetCurrentKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFltQuiet('T.I', 1, Observer);
        Observer.Expect('log', 'F1=V: a ; F2=V: b ; X=NEW/buf ; P=NEW/buf V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Quiet_Flt_TabI_FilterGroup2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFltQuiet('T.I', 7, Observer);
        Observer.Expect('log', 'F1=V: a ; F2=V: b ; R2=V: b ; G2 x=2 r=2 ; F0=V: a ; R0=V: a ; G0 x=0 r=0 ; X=NEW/buf ; P=NEW/buf V: a');
        Observer.Verify();
    end;

    [Test]
    procedure Quiet_Flt_TabD_SetCurrentKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFltQuiet('T.D', 1, Observer);
        Observer.Expect('log', 'F1=V: a ; F2=V: b ; X=OLD/buf ; P=OLD/buf V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Quiet_Flt_TabD_FilterGroup2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFltQuiet('T.D', 7, Observer);
        Observer.Expect('log', 'F1=V: a ; F2=V: b ; R2=V: b ; G2 x=2 r=2 ; F0=V: a ; R0=V: a ; G0 x=0 r=0 ; X=OLD/buf ; P=OLD/buf V: a');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_Xw_TabI()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunXw(false, 'T.I', Observer);
        Observer.Expect('log', 'W x=V: x r=V: x ; B x=V: b r=V: b ; M x=Yes r=Yes ; C=Marked: Yes, V: b CM=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_Xw_TabM()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunXw(false, 'T.M', Observer);
        Observer.Expect('log', 'W x=V: x r=V: x ; B x=V: b r=V: b ; M x=Yes r=Yes ; C=Marked: Yes, V: b CM=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_Xw_TabD()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunXw(false, 'T.D', Observer);
        Observer.Expect('log', 'W x=V: x r=V: x ; B x=V: b r=V: b ; M x=Yes r=Yes ; C=Marked: Yes, V: b CM=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Quiet_Xw_TabI()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunXw(true, 'T.I', Observer);
        Observer.Expect('log', 'W x=V: x r=V: x ; B x=V: b r=V: b ; M x=Yes r=Yes ; C=Marked: Yes, V: b CM=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Quiet_Xw_TabD()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunXw(true, 'T.D', Observer);
        Observer.Expect('log', 'W x=V: x r=V: x ; B x=V: b r=V: b ; M x=Yes r=Yes ; C=Marked: Yes, V: b CM=Yes');
        Observer.Verify();
    end;
}
