// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/variant/variant-data-type
// Scope: in-scope
// Fixtures used: LTVTMSrcObjects.al, LTVTMSrcRec.al, LTVTMSrcShare.al, LTVTMSrcImpl.al
// Probe: the expected texts are what a local BC 28.5 did with the same code; the other BC versions are checked by the corpus CI matrix.
// Facts (al-runner issue 12399): `V := <temporary record>` shares the record's table when the record is the object's own
//   Rec or xRec (table and table extension code, page, page part, codeunit OnRun), also through a var parameter bound to Rec.
//   Every other record gives V a table of its own without the rows: a declared variable (also one sharing through
//   Copy(.., true)), a by-value parameter, an array element, a record result, a report data item, an XmlPort table element,
//   a record filled from a Variant. A Variant result keeps its table. A by-value Variant argument that is a record
//   (not a record result) shares the source's table.
// Method names S<n>_<s>: source number, then state 0 (no rows), 1 (two rows in the source before the move), 2 (one row
//   written through V). The named methods after them: `<source>_<rows the source holds before the assignment>`.
// BC versions: 27 - 29

codeunit 96982 "LT VTM Src Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        GV: Variant;
        GTmp: Record "LT VTM Src Row" temporary;
        GA: Record "LT VTM Src Row" temporary;
        GB: Record "LT VTM Src Row" temporary;

    local procedure All(Source: Integer; State: Integer) T: Text
    var
        Taker: Integer;
    begin
        for Taker := 1 to 5 do
            T += ' [' + Format(Taker) + ': ' + One(Source, Taker, State) + ']';
    end;

    local procedure One(Source: Integer; Taker: Integer; State: Integer): Text
    var
        Run: Codeunit "LT VTM Src Run";
        Rec: Codeunit "LT VTM Src Rec";
    begin
        case Source of
            1:
                exit(Run.FromLocal(Taker, State));
            2:
                exit(Run.FromGlobal(Taker, State));
            3:
                exit(Run.FromByValueParameter(Taker, State));
            4:
                exit(Run.FromByValueParameterFilledByCaller(Taker, State));
            5:
                exit(Run.FromVarParameter(Taker, State));
            6:
                exit(Run.FromArrayElement(Taker, State));
            7:
                exit(Run.FromRecordResultOfGlobal(Taker, State));
            8:
                exit(Run.FromRecordResultOfLocal(Taker, State));
            9:
                exit(Run.FromVariantResultOfGlobal(Taker, State));
            10:
                exit(Run.FromVariantResultOfLocal(Taker, State));
            11:
                exit(Run.FromNamedReturnValue(Taker, State));
            12:
                exit(Run.FromTernary(Taker, State));
            13:
                exit(Run.FromTableMethod(Taker, State));
            14:
                exit(Run.FromTableTrigger(Taker, State));
            15:
                exit(Run.FromPageRec(Taker, State));
            16:
                exit(Run.FromProtectedVariableOfBasePage(Taker, State));
            17:
                exit(Rec.ViaExtensionMethod(Taker, State));
            18:
                exit(Rec.ViaRecPassedByVar(Taker, State));
            19:
                exit(Rec.ViaRecAsRecordResult(Taker, State));
            21:
                exit(Rec.ViaOnRun(Taker, State));
            22:
                exit(Rec.ViaPageProcedureRec(Taker, State));
        end;
    end;

    local procedure Check(Expected: Text; Source: Integer; State: Integer)
    begin
        Assert.AreEqual(Expected, All(Source, State), 'source ' + Format(Source) + ', state ' + Format(State));
    end;

    local procedure Held(Expected: Text; FromRecord: Boolean; How: Integer)
    var
        H: Codeunit "LT VTM Src Held";
    begin
        Assert.AreEqual(Expected, H.Use(FromRecord, How), 'held Variant');
    end;

    local procedure LocalHeld(Expected: Text; How: Integer)
    var
        Rec: Codeunit "LT VTM Src Rec";
    begin
        Assert.AreEqual(Expected, Rec.LocalHeldUse(How), 'local Variant result');
    end;

    // A record source that is not Rec, no rows.
    local procedure Own0(): Text
    begin
        exit(' [1: v=0 w=0 insW(w=1 v=0 s=0) insV(w=1 v=1 s=0) insS(w=1 v=1 s=1)] [2: v=0 in=0 in+=1 back(v=0 s=0) insV(v=1 s=0) insS(v=1 s=1)] [3: v=0 in=0 in+=1 back(v=0 s=0) insV(v=1 s=0) insS(v=1 s=1)] [4: v=0 in=0 in+=1 back(v=0 s=0) insV(v=1 s=0) insS(v=1 s=1)] [5: in=0 in+=1 s=1]');
    end;

    // The same, two rows in the source before the move.
    local procedure Own1(): Text
    begin
        exit(' [1: v=0 w=0 insW(w=1 v=0 s=2) insV(w=1 v=1 s=2) insS(w=1 v=1 s=3)] [2: v=0 in=0 in+=1 back(v=0 s=2) insV(v=1 s=2) insS(v=1 s=3)] [3: v=0 in=0 in+=1 back(v=0 s=2) insV(v=1 s=2) insS(v=1 s=3)] [4: v=0 in=0 in+=1 back(v=0 s=2) insV(v=1 s=2) insS(v=1 s=3)] [5: in=2 in+=3 s=3]');
    end;

    // The same, one row written through V before the taker.
    local procedure Own2(): Text
    begin
        exit(' [1: v=1 w=0 insW(w=1 v=1 s=0) insV(w=1 v=2 s=0) insS(w=1 v=2 s=1)] [2: v=1 in=0 in+=1 back(v=1 s=0) insV(v=2 s=0) insS(v=2 s=1)] [3: v=1 in=0 in+=1 back(v=1 s=0) insV(v=2 s=0) insS(v=2 s=1)] [4: v=1 in=0 in+=1 back(v=1 s=0) insV(v=2 s=0) insS(v=2 s=1)] [5: in=0 in+=1 s=1]');
    end;

    // A record that a procedure returns: the direct argument (5) does not share the table either.
    local procedure Returned0(): Text
    begin
        exit(' [1: v=0 w=0 insW(w=1 v=0 s=0) insV(w=1 v=1 s=0) insS(w=1 v=1 s=1)] [2: v=0 in=0 in+=1 back(v=0 s=0) insV(v=1 s=0) insS(v=1 s=1)] [3: v=0 in=0 in+=1 back(v=0 s=0) insV(v=1 s=0) insS(v=1 s=1)] [4: v=0 in=0 in+=1 back(v=0 s=0) insV(v=1 s=0) insS(v=1 s=1)] [5: in=0 in+=1 s=0]');
    end;

    local procedure Returned1(): Text
    begin
        exit(' [1: v=0 w=0 insW(w=1 v=0 s=2) insV(w=1 v=1 s=2) insS(w=1 v=1 s=3)] [2: v=0 in=0 in+=1 back(v=0 s=2) insV(v=1 s=2) insS(v=1 s=3)] [3: v=0 in=0 in+=1 back(v=0 s=2) insV(v=1 s=2) insS(v=1 s=3)] [4: v=0 in=0 in+=1 back(v=0 s=2) insV(v=1 s=2) insS(v=1 s=3)] [5: in=0 in+=1 s=2]');
    end;

    local procedure Returned2(): Text
    begin
        exit(' [1: v=1 w=0 insW(w=1 v=1 s=0) insV(w=1 v=2 s=0) insS(w=1 v=2 s=1)] [2: v=1 in=0 in+=1 back(v=1 s=0) insV(v=2 s=0) insS(v=2 s=1)] [3: v=1 in=0 in+=1 back(v=1 s=0) insV(v=2 s=0) insS(v=2 s=1)] [4: v=1 in=0 in+=1 back(v=1 s=0) insV(v=2 s=0) insS(v=2 s=1)] [5: in=0 in+=1 s=0]');
    end;

    // A record that a procedure returns from its own local, no source left to count.
    local procedure Gone(): Text
    begin
        exit(' [1: v=0 w=0 insW(w=1 v=0) insV(w=1 v=1)] [2: v=0 in=0 in+=1 back(v=0) insV(v=1)] [3: v=0 in=0 in+=1 back(v=0) insV(v=1)] [4: v=0 in=0 in+=1 back(v=0) insV(v=1)] [5: in=0 in+=1]');
    end;

    local procedure Gone2(): Text
    begin
        exit(' [1: v=1 w=0 insW(w=1 v=1) insV(w=1 v=2)] [2: v=1 in=0 in+=1 back(v=1) insV(v=2)] [3: v=1 in=0 in+=1 back(v=1) insV(v=2)] [4: v=1 in=0 in+=1 back(v=1) insV(v=2)] [5: in=0 in+=1]');
    end;

    // Rec, or a Variant result: the table is shared.
    local procedure Shared0(): Text
    begin
        exit(' [1: v=0 w=0 insW(w=1 v=1 s=1) insV(w=2 v=2 s=2) insS(w=3 v=3 s=3)] [2: v=0 in=0 in+=1 back(v=1 s=1) insV(v=2 s=2) insS(v=3 s=3)] [3: v=0 in=0 in+=1 back(v=0 s=0) insV(v=1 s=1) insS(v=2 s=2)] [4: v=0 in=0 in+=1 back(v=1 s=1) insV(v=2 s=2) insS(v=3 s=3)] [5: in=0 in+=1 s=1]');
    end;

    local procedure Shared1(): Text
    begin
        exit(' [1: v=2 w=2 insW(w=3 v=3 s=3) insV(w=4 v=4 s=4) insS(w=5 v=5 s=5)] [2: v=2 in=2 in+=3 back(v=3 s=3) insV(v=4 s=4) insS(v=5 s=5)] [3: v=2 in=0 in+=1 back(v=2 s=2) insV(v=3 s=3) insS(v=4 s=4)] [4: v=2 in=2 in+=3 back(v=3 s=3) insV(v=4 s=4) insS(v=5 s=5)] [5: in=2 in+=3 s=3]');
    end;

    local procedure Shared2(): Text
    begin
        exit(' [1: v=1 w=1 insW(w=2 v=2 s=2) insV(w=3 v=3 s=3) insS(w=4 v=4 s=4)] [2: v=1 in=1 in+=2 back(v=2 s=2) insV(v=3 s=3) insS(v=4 s=4)] [3: v=1 in=0 in+=1 back(v=1 s=1) insV(v=2 s=2) insS(v=3 s=3)] [4: v=1 in=1 in+=2 back(v=2 s=2) insV(v=3 s=3) insS(v=4 s=4)] [5: in=0 in+=1 s=1]');
    end;

    // A Variant result of a procedure's own local.
    local procedure Result0(): Text
    begin
        exit(' [1: v=0 w=0 insW(w=1 v=1) insV(w=2 v=2)] [2: v=0 in=0 in+=1 back(v=1) insV(v=2)] [3: v=0 in=0 in+=1 back(v=0) insV(v=1)] [4: v=0 in=0 in+=1 back(v=1) insV(v=2)] [5: in=0 in+=1]');
    end;

    local procedure Result1(): Text
    begin
        exit(' [1: v=2 w=2 insW(w=3 v=3) insV(w=4 v=4)] [2: v=2 in=2 in+=3 back(v=3) insV(v=4)] [3: v=2 in=0 in+=1 back(v=2) insV(v=3)] [4: v=2 in=2 in+=3 back(v=3) insV(v=4)] [5: in=2 in+=3]');
    end;

    local procedure Result2(): Text
    begin
        exit(' [1: v=1 w=1 insW(w=2 v=2) insV(w=3 v=3)] [2: v=1 in=1 in+=2 back(v=2) insV(v=3)] [3: v=1 in=0 in+=1 back(v=1) insV(v=2)] [4: v=1 in=1 in+=2 back(v=2) insV(v=3)] [5: in=0 in+=1]');
    end;

    [Test]
    procedure S01_0() begin Check(Own0(), 1, 0); end;
    [Test]
    procedure S01_1() begin Check(Own1(), 1, 1); end;
    [Test]
    procedure S01_2() begin Check(Own2(), 1, 2); end;
    [Test]
    procedure S02_0() begin Check(Own0(), 2, 0); end;
    [Test]
    procedure S02_1() begin Check(Own1(), 2, 1); end;
    [Test]
    procedure S02_2() begin Check(Own2(), 2, 2); end;
    [Test]
    procedure S03_0() begin Check(Own0(), 3, 0); end;
    [Test]
    procedure S03_1() begin Check(Own1(), 3, 1); end;
    [Test]
    procedure S03_2() begin Check(Own2(), 3, 2); end;
    [Test]
    procedure S04_0() begin Check(Own0(), 4, 0); end;
    [Test]
    procedure S04_1() begin Check(Own0(), 4, 1); end;
    [Test]
    procedure S04_2() begin Check(Own2(), 4, 2); end;
    [Test]
    procedure S05_0() begin Check(Own0(), 5, 0); end;
    [Test]
    procedure S05_1() begin Check(Own1(), 5, 1); end;
    [Test]
    procedure S05_2() begin Check(Own2(), 5, 2); end;
    [Test]
    procedure S06_0() begin Check(Own0(), 6, 0); end;
    [Test]
    procedure S06_1() begin Check(Own1(), 6, 1); end;
    [Test]
    procedure S06_2() begin Check(Own2(), 6, 2); end;
    [Test]
    procedure S07_0() begin Check(Returned0(), 7, 0); end;
    [Test]
    procedure S07_1() begin Check(Returned1(), 7, 1); end;
    [Test]
    procedure S07_2() begin Check(Returned2(), 7, 2); end;
    [Test]
    procedure S08_0() begin Check(Gone(), 8, 0); end;
    [Test]
    procedure S08_1() begin Check(Gone(), 8, 1); end;
    [Test]
    procedure S08_2() begin Check(Gone2(), 8, 2); end;
    [Test]
    procedure S09_0() begin Check(Shared0(), 9, 0); end;
    [Test]
    procedure S09_1() begin Check(Shared1(), 9, 1); end;
    [Test]
    procedure S09_2() begin Check(Shared2(), 9, 2); end;
    [Test]
    procedure S10_0() begin Check(Result0(), 10, 0); end;
    [Test]
    procedure S10_1() begin Check(Result1(), 10, 1); end;
    [Test]
    procedure S10_2() begin Check(Result2(), 10, 2); end;
    [Test]
    procedure S11_0() begin Check(Own0(), 11, 0); end;
    [Test]
    procedure S11_1() begin Check(Own1(), 11, 1); end;
    [Test]
    procedure S11_2() begin Check(Own2(), 11, 2); end;
    [Test]
    procedure S12_0() begin Check(Own0(), 12, 0); end;
    [Test]
    procedure S12_1() begin Check(Own1(), 12, 1); end;
    [Test]
    procedure S12_2() begin Check(Own2(), 12, 2); end;
    [Test]
    procedure S13_0() begin Check(Shared0(), 13, 0); end;
    [Test]
    procedure S13_1() begin Check(Shared1(), 13, 1); end;
    [Test]
    procedure S13_2() begin Check(Shared2(), 13, 2); end;
    [Test]
    procedure S14_0() begin Check(Shared0(), 14, 0); end;
    [Test]
    procedure S14_1() begin Check(Shared1(), 14, 1); end;
    [Test]
    procedure S14_2() begin Check(Shared2(), 14, 2); end;
    [Test]
    procedure S15_0() begin Check(Shared0(), 15, 0); end;
    [Test]
    procedure S15_1() begin Check(Shared1(), 15, 1); end;
    [Test]
    procedure S15_2() begin Check(Shared2(), 15, 2); end;
    [Test]
    procedure S16_0() begin Check(Own0(), 16, 0); end;
    [Test]
    procedure S16_1() begin Check(Own1(), 16, 1); end;
    [Test]
    procedure S16_2() begin Check(Own2(), 16, 2); end;
    [Test]
    procedure S17_0() begin Check(Shared0(), 17, 0); end;
    [Test]
    procedure S17_1() begin Check(Shared1(), 17, 1); end;
    [Test]
    procedure S17_2() begin Check(Shared2(), 17, 2); end;
    [Test]
    procedure S18_0() begin Check(Shared0(), 18, 0); end;
    [Test]
    procedure S18_1() begin Check(Shared1(), 18, 1); end;
    [Test]
    procedure S18_2() begin Check(Shared2(), 18, 2); end;
    [Test]
    procedure S19_0() begin Check(Returned0(), 19, 0); end;
    [Test]
    procedure S19_1() begin Check(Returned1(), 19, 1); end;
    [Test]
    procedure S19_2() begin Check(Returned2(), 19, 2); end;
    [Test]
    procedure S21_0() begin Check(Shared0(), 21, 0); end;
    [Test]
    procedure S21_1() begin Check(Shared1(), 21, 1); end;
    [Test]
    procedure S21_2() begin Check(Shared2(), 21, 2); end;
    [Test]
    procedure S22_0() begin Check(Shared0(), 22, 0); end;
    [Test]
    procedure S22_1() begin Check(Shared1(), 22, 1); end;
    [Test]
    procedure S22_2() begin Check(Shared2(), 22, 2); end;
    [Test]
    procedure HeldFromRecord1() begin Held('got=0 g=1', true, 1); end;
    [Test]
    procedure HeldFromRecord2() begin Held('in=0 in+=1 g=1', true, 2); end;
    [Test]
    procedure HeldFromRecord3() begin Held('got=1 g=1', true, 3); end;
    [Test]
    procedure HeldFromRecord4() begin Held('rec=0 g=1', true, 4); end;
    [Test]
    procedure HeldFromRecord5() begin Held('copy=0 g=1', true, 5); end;
    [Test]
    procedure HeldFromResult1() begin Held('got=1 g=1', false, 1); end;
    [Test]
    procedure HeldFromResult2() begin Held('in=1 in+=2 g=2', false, 2); end;
    [Test]
    procedure HeldFromResult3() begin Held('got=2 g=2', false, 3); end;
    [Test]
    procedure HeldFromResult4() begin Held('rec=0 g=1', false, 4); end;
    [Test]
    procedure HeldFromResult5() begin Held('copy=1 g=1', false, 5); end;
    [Test]
    procedure LocalHeld1() begin LocalHeld('got=0', 1); end;
    [Test]
    procedure LocalHeld2() begin LocalHeld('in=0 in+=1', 2); end;
    [Test]
    procedure LocalHeld3() begin LocalHeld('rec=0', 3); end;
    [Test]
    procedure LocalHeld4() begin LocalHeld('copy=0', 4); end;

    // What decides whether `V := X` shares the table of X: the last number is the rows X holds before the assignment.
    local procedure Cell(CellNo: Integer; State: Integer): Text
    var
        Row: Record "LT VTM Src Row" temporary;
        Share: Codeunit "LT VTM Src Share";
        Log: Codeunit "LT VTM Src Log";
        Host: TestPage "LT VTM Src Part Host";
        XRecView: TestPage "LT VTM Src XRec Page";
        Rep: Report "LT VTM Src Report";
        Xml: XmlPort "LT VTM Src XmlPort";
    begin
        Log.Start(0, State);
        case CellNo of
            1:
                exit(Share.CopyShareLocal(State));
            2:
                exit(Share.CopyShareGlobal(State));
            3:
                exit(Share.CopyShareSource(State));
            4:
                exit(Share.RecordRefHandle(State));
            5:
                exit(Share.EarlierVariant(State));
            6:
                exit(Share.PassedByVarBefore(State));
            7:
                exit(Row.RecByValueParameter(State));
            8:
                begin
                    Log.Start(1, State);
                    Codeunit.Run(Codeunit::"LT VTM Src Share Run", Row);
                end;
            9:
                begin
                    Log.Start(2, State);
                    Codeunit.Run(Codeunit::"LT VTM Src Share Run", Row);
                end;
            10:
                Row.Validate(XTrig, 1);
            11:
                begin
                    XRecView.OpenView();
                    XRecView.Close();
                end;
            12:
                begin
                    Rep.UseRequestPage(false);
                    Rep.Run();
                end;
            13:
                exit(Xml.FromElement(State));
            14:
                begin
                    Host.OpenView();
                    Host.Close();
                end;
            15:
                exit(Row.RecThroughVariantAndBack(State));
            16:
                exit(Share.RecordResultThroughVariantAndBack(State));
        end;
        exit(Log.Result());
    end;

    local procedure Pinned(Expected: Text; CellNo: Integer; State: Integer)
    begin
        Assert.AreEqual(Expected, Cell(CellNo, State), 'cell ' + Format(CellNo) + ', state ' + Format(State));
    end;

    [Test]
    procedure CopyShareLocal_0() begin Pinned('v0=0 x0=0 insX(v=0 x=1) insV(v=1 x=1) src=1', 1, 0); end;
    [Test]
    procedure CopyShareLocal_1() begin Pinned('v0=0 x0=1 insX(v=0 x=2) insV(v=1 x=2) src=2', 1, 1); end;
    [Test]
    procedure CopyShareGlobal_0() begin Pinned('v0=0 x0=0 insX(v=0 x=1) insV(v=1 x=1) src=1', 2, 0); end;
    [Test]
    procedure CopyShareGlobal_1() begin Pinned('v0=0 x0=1 insX(v=0 x=2) insV(v=1 x=2) src=2', 2, 1); end;
    [Test]
    procedure CopyShareSource_0() begin Pinned('v0=0 x0=0 insX(v=0 x=1) insV(v=1 x=1) other=1', 3, 0); end;
    [Test]
    procedure CopyShareSource_1() begin Pinned('v0=0 x0=1 insX(v=0 x=2) insV(v=1 x=2) other=2', 3, 1); end;
    [Test]
    procedure RecordRefHandle_0() begin Pinned('v0=0 x0=0 insX(v=0 x=1) insV(v=1 x=1) ref=1', 4, 0); end;
    [Test]
    procedure RecordRefHandle_1() begin Pinned('v0=0 x0=1 insX(v=0 x=2) insV(v=1 x=2) ref=2', 4, 1); end;
    [Test]
    procedure EarlierVariant_0() begin Pinned('v0=0 x0=0 insX(v=0 x=1) insV(v=1 x=1) earlier=0', 5, 0); end;
    [Test]
    procedure EarlierVariant_1() begin Pinned('v0=0 x0=1 insX(v=0 x=2) insV(v=1 x=2) earlier=0', 5, 1); end;
    [Test]
    procedure PassedByVarBefore_0() begin Pinned('v0=0 x0=0 insX(v=0 x=1) insV(v=1 x=1)', 6, 0); end;
    [Test]
    procedure PassedByVarBefore_1() begin Pinned('v0=0 x0=1 insX(v=0 x=2) insV(v=1 x=2)', 6, 1); end;
    [Test]
    procedure RecByValueParameter_0() begin Pinned('v0=0 x0=0 insX(v=0 x=1) insV(v=1 x=1) rec=0', 7, 0); end;
    [Test]
    procedure RecByValueParameter_1() begin Pinned('v0=0 x0=0 insX(v=0 x=1) insV(v=1 x=1) rec=1', 7, 1); end;
    [Test]
    procedure OnRunLocalSharingRec_0() begin Pinned('v0=0 x0=0 insX(v=0 x=1) insV(v=1 x=1) rec=1', 8, 0); end;
    [Test]
    procedure OnRunLocalSharingRec_1() begin Pinned('v0=0 x0=1 insX(v=0 x=2) insV(v=1 x=2) rec=2', 8, 1); end;
    [Test]
    procedure OnRunLocalFromRec_0() begin Pinned('v0=0 x0=0 insX(v=0 x=1) insV(v=1 x=1) rec=0', 9, 0); end;
    [Test]
    procedure OnRunLocalFromRec_1() begin Pinned('v0=0 x0=0 insX(v=0 x=1) insV(v=1 x=1) rec=1', 9, 1); end;
    [Test]
    procedure XRecOfOnValidate_0() begin Pinned('v0=0 x0=0 insX(v=1 x=1) insV(v=2 x=2) rec=2', 10, 0); end;
    [Test]
    procedure XRecOfOnValidate_1() begin Pinned('v0=1 x0=1 insX(v=2 x=2) insV(v=3 x=3) rec=3', 10, 1); end;
    [Test]
    procedure XRecOfPage_0() begin Pinned('v0=0 x0=0 insX(v=1 x=1) insV(v=2 x=2) rec=2', 11, 0); end;
    [Test]
    procedure XRecOfPage_1() begin Pinned('v0=1 x0=1 insX(v=2 x=2) insV(v=3 x=3) rec=3', 11, 1); end;
    [Test]
    procedure ReportDataItem_0() begin Pinned('v0=0 x0=0 insX(v=0 x=1) insV(v=1 x=1)', 12, 0); end;
    [Test]
    procedure ReportDataItem_1() begin Pinned('v0=0 x0=1 insX(v=0 x=2) insV(v=1 x=2)', 12, 1); end;
    [Test]
    procedure XmlPortElement_0() begin Pinned('v0=0 x0=0 insX(v=0 x=1) insV(v=1 x=1)', 13, 0); end;
    [Test]
    procedure XmlPortElement_1() begin Pinned('v0=0 x0=1 insX(v=0 x=2) insV(v=1 x=2)', 13, 1); end;
    [Test]
    procedure PagePartRec_0() begin Pinned('v0=0 x0=0 insX(v=1 x=1) insV(v=2 x=2)', 14, 0); end;
    [Test]
    procedure PagePartRec_1() begin Pinned('v0=1 x0=1 insX(v=2 x=2) insV(v=3 x=3)', 14, 1); end;
    [Test]
    procedure RecordFilledFromSharingVariant_0() begin Pinned('v0=0 x0=0 insX(v=0 x=1) insV(v=1 x=1) v=0 rec=0', 15, 0); end;
    [Test]
    procedure RecordFilledFromSharingVariant_1() begin Pinned('v0=0 x0=0 insX(v=0 x=1) insV(v=1 x=1) v=1 rec=1', 15, 1); end;
    [Test]
    procedure RecordFilledFromResultVariant_0() begin Pinned('v0=0 x0=0 insX(v=0 x=1) insV(v=1 x=1) v=0 src=0', 16, 0); end;
    [Test]
    procedure RecordFilledFromResultVariant_1() begin Pinned('v0=0 x0=0 insX(v=0 x=1) insV(v=1 x=1) v=0 src=1', 16, 1); end;

    // Record results and "assigned" Variants used directly, without `:=` to another Variant.
    // Vector "a,b,c": a = rows the holder sees when it takes the value; b = rows the source sees after an insert through
    // the holder; c = rows the holder sees after an insert through the source.

    local procedure N(var V: Variant): Integer
    var
        R: RecordRef;
    begin
        R.GetTable(V);
        exit(R.Count());
    end;

    local procedure Ins(var V: Variant; Id: Integer)
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.GetTable(V);
        F := R.Field(1);
        F.Value := Id;
        R.Insert();
    end;

    local procedure Put(var T: Record "LT VTM Src Row" temporary; Id: Integer)
    begin
        T.Id := Id;
        T.Insert();
    end;

    local procedure InParam(V: Variant; var Impl: Codeunit "LT VTM Src Impl"): Text
    var
        a: Integer;
        b: Integer;
    begin
        a := N(V);
        Ins(V, 2);
        b := Impl.Cnt();
        Impl.Put(3);
        exit(StrSubstNo('%1,%2,%3', a, b, N(V)));
    end;

    local procedure IfaceParam(Before: Boolean): Text
    var
        Impl: Codeunit "LT VTM Src Impl";
        I: Interface "LT VTM Src Source";
    begin
        if Before then
            Impl.Put(1);
        I := Impl;
        exit(InParam(I.Buffer(), Impl));
    end;

    local procedure FA(): Record "LT VTM Src Row" temporary
    begin
        exit(GA);
    end;

    local procedure FB(): Record "LT VTM Src Row" temporary
    begin
        exit(GB);
    end;

    local procedure InParamGA(V: Variant): Text
    var
        a: Integer;
        b: Integer;
    begin
        a := N(V);
        Ins(V, 2);
        b := GA.Count();
        Put(GA, 3);
        exit(StrSubstNo('%1,%2,%3', a, b, N(V)));
    end;

    // Ret is an "assigned" Variant; Fill decides whether a row goes in inside the function
    local procedure NamedVar(Fill: Boolean; UseExit: Boolean) Ret: Variant
    begin
        Ret := GTmp;
        if Fill then
            Ins(Ret, 5);
        if UseExit then
            exit(Ret);
    end;

    // rows seen through the RecordRef, rows in it after an insert through it, rows in the record variable
    local procedure NamedVarDirect(Fill: Boolean; UseExit: Boolean): Text
    var
        R: RecordRef;
        F: FieldRef;
        a: Integer;
    begin
        R.GetTable(NamedVar(Fill, UseExit));
        a := R.Count();
        F := R.Field(1);
        F.Value := 2;
        R.Insert();
        exit(StrSubstNo('GetTable=%1,%2 G=%3', a, R.Count(), GTmp.Count()));
    end;

    local procedure CountIn(V: Variant): Text
    var
        a: Integer;
    begin
        a := N(V);
        Ins(V, 2);
        exit(StrSubstNo('param=%1,%2', a, N(V)));
    end;

    local procedure NamedFromVariant() Ret: Variant
    begin
        GV := GTmp;
        Ret := GV;
        Ins(Ret, 5);
    end;

    local procedure Hit(var V: Variant; Id: Integer): Text
    var
        K: Record "LT VTM Src Row" temporary;
        R: RecordRef;
        F: FieldRef;
        g: Boolean;
        f1: Boolean;
    begin
        K.Id := Id;
        R.GetTable(V);
        g := R.Get(K.RecordId());
        F := R.Field(1);
        F.Value := Id;
        f1 := R.Find('=');
        exit(StrSubstNo('%1/%2', g, f1));
    end;

    local procedure HitT(var T: Record "LT VTM Src Row" temporary; Id: Integer): Text
    var
        g: Boolean;
    begin
        g := T.Get(Id);
        T.Id := Id;
        exit(StrSubstNo('%1/%2', g, T.Find('=')));
    end;

    local procedure GetFind(var V: Variant; var T: Record "LT VTM Src Row" temporary): Text
    var
        x: Text;
    begin
        Ins(V, 2);
        Put(T, 3);
        x := 'rec sees V row ' + HitT(T, 2);
        x += ' rec miss ' + HitT(T, 9);
        x += ' V sees rec row ' + Hit(V, 3);
        x += ' V miss ' + Hit(V, 9);
        exit(x);
    end;

    [Test]
    procedure ProcResult_Param_Filled()
    begin
        GA.DeleteAll();
        Put(GA, 1);
        Assert.AreEqual('0,1,1', InParamGA(FA()), 'procedure record result as a Variant argument');
    end;

    [Test]
    procedure CodeunitResult_Param_Filled()
    var
        Impl: Codeunit "LT VTM Src Impl";
    begin
        Impl.Put(1);
        Assert.AreEqual('0,1,1', InParam(Impl.Buffer(), Impl), 'codeunit record result as a Variant argument');
    end;

    [Test]
    procedure CodeunitCallee_ProcResult_Filled()
    var
        Impl: Codeunit "LT VTM Src Impl";
    begin
        GA.DeleteAll();
        Put(GA, 1);
        Assert.AreEqual('rows=0', Impl.Take(FA()), 'record result passed to another codeunit');
    end;

    [Test]
    procedure IfaceParam_Empty()
    begin
        Assert.AreEqual('0,0,1', IfaceParam(false), 'interface record result as a Variant argument, no rows');
    end;

    [Test]
    procedure IfaceParam_Filled()
    begin
        Assert.AreEqual('0,1,1', IfaceParam(true), 'interface record result as a Variant argument, one row');
    end;

    [Test]
    procedure TernaryResults_Param_Filled()
    var
        Pick: Boolean;
    begin
        GA.DeleteAll();
        Put(GA, 1);
        Pick := true;
        Assert.AreEqual('0,1,1', InParamGA(Pick ? FA() : FB()), 'ternary of record results as a Variant argument');
    end;

    [Test]
    procedure TernaryRecords_Param_Filled()
    var
        Pick: Boolean;
    begin
        GA.DeleteAll();
        Put(GA, 1);
        Pick := true;
        Assert.AreEqual('1,2,3', InParamGA(Pick ? GA : GB), 'ternary of record variables as a Variant argument');
    end;

    [Test]
    procedure NamedVar_GetTable_NoExit_Filled()
    begin
        Assert.AreEqual('GetTable=1,2 G=0', NamedVarDirect(true, false), 'Variant return value without exit');
    end;

    [Test]
    procedure NamedVar_GetTable_Exit_Filled()
    begin
        Assert.AreEqual('GetTable=1,2 G=0', NamedVarDirect(true, true), 'Variant return value with exit');
    end;

    [Test]
    procedure NamedVar_ByValueParam_NoExit_Filled()
    begin
        Assert.AreEqual('param=0,1', CountIn(NamedVar(true, false)), 'Variant return value as a by-value Variant argument');
    end;

    [Test]
    procedure NamedFromVariant_GetTable_Filled()
    var
        R: RecordRef;
    begin
        R.GetTable(NamedFromVariant());
        Assert.AreEqual('GetTable=1 G=0', StrSubstNo('GetTable=%1 G=%2', R.Count(), N(GV)), 'return value assigned from a Variant');
    end;

    [Test]
    procedure GetFind_OwnRec()
    var
        T: Record "LT VTM Src Row" temporary;
        V: Variant;
    begin
        T.MoveRec(V);
        Assert.AreEqual(
            'rec sees V row Yes/Yes rec miss No/No V sees rec row Yes/Yes V miss No/No', GetFind(V, T), 'V := Rec');
    end;

    [Test]
    procedure GetFind_Variable()
    var
        T: Record "LT VTM Src Row" temporary;
        V: Variant;
    begin
        V := T;
        Assert.AreEqual(
            'rec sees V row No/No rec miss No/No V sees rec row No/No V miss No/No', GetFind(V, T), 'V := record variable');
    end;
}
