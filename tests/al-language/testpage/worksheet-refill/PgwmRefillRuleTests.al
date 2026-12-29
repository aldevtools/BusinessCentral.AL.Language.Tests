// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures used: Assert; own objects in PgwmSupport.al and PgwmPages.al (95545 - 95556)
// local object: the pages' triggers and properties are what the tests check
// BC versions: 27.5, 28.5, 29.0
// Probe: measured on BC 28.5; every literal is what the service tier produced.
//
// Facts: a Worksheet (Insert/Modify/DeleteAllowed false) over rows that a header field's OnValidate deletes and inserts
// again, then reads with FindFirst. The page opens without a row.
// Rule the tests show: after the OnValidate the client loads the page again from Rec's view (filters, key, direction,
// marks) and Rec's row, like a filled page, 20 rows at a time. CurrPage.Update (none, false, true), CurrPage.SaveRecord,
// the fill's number and IndentationColumn without ShowAsTree change nothing. An action reads Rec's row, runs, and the
// same reload follows. Exceptions: a fill without CurrPage.Update over a stored table that changes the values of a row
// the page shows is refused ("Page cannot be saved."); ShowAsTree walks the visible nodes only; a page variable set in
// OnAfterGetRecord keeps the value of the first read of a row.
//
// Test name: <page>_<cell>. Flat = no IndentationColumn, Ind = IndentationColumn, Tree = ShowAsTree; None = no row
// trigger, Agr = OnAfterGetRecord, Both = and OnAfterGetCurrRecord; Temp* = temporary source table.
// Cells: A = action after a fill (A2 after two, A4 with Update(true), DA without Update). B = action that changes the
// view (g SetRange, k SetCurrentKey, d Ascending, m MarkedOnly; Bm2 after two fills). C = the fill itself marks (M),
// saves (S) or narrows (N); 2 = Update(true). D5 = second fill without Update (chg = changed values). E = row count
// (L = read from Last, U = without Update). F = First or another field before the first fill. G = filter, key,
// GoToKey, Last after a fill. T3 / T4 = third / fourth fill (n = no Update, c = changed values, m = third without
// Update). M0 / M1 = action that modifies the row (without / with Update); MS = and a fill after it.
// Text: {..} = notes of one step: O OnOpenPage, T / E start / end of the fill, R<line> OnAfterGetRecord, C<line>
// OnAfterGetCurrRecord, M G K D Y<line> action notes, Z the other field. A step is <op>[1 moved, 0 not]=<line>|<Qty>
// (temporary pages: |<Tag>): S header field set, R g k d m y actions, a b filter and key, c GoToKey, F N P L moves.
// W / V = Next / Previous until false: listed only where a step has notes or leaves the line order; n<steps>=<last row>.
codeunit 95547 "PGWM Refill Rule Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cfg: Codeunit "PGWM Cfg";
        FlatNone: TestPage "PGWM Flat None";
        FlatAgr: TestPage "PGWM Flat Agr";
        FlatBoth: TestPage "PGWM Flat Both";
        IndNone: TestPage "PGWM Ind None";
        IndAgr: TestPage "PGWM Ind Agr";
        TreeNone: TestPage "PGWM Tree None";
        TreeAgr: TestPage "PGWM Tree Agr";
        TempTree: TestPage "PGWM Temp Tree";
        TempVar: TestPage "PGWM Temp Var";
        Out: Text;
        WalkLine: Integer;
        WalkSteps: Integer;
        WalkLast: Text;

    local procedure Cell(PageNo: Integer; Modes: Text; Rows: Integer; Second: Integer; Upd: Integer; Ops: Text; Expected: Text)
    begin
        Run(PageNo, Modes, Rows, Second, Upd, Ops);
        Assert.AreEqual(Expected, Out, Ops);
    end;

    local procedure Refused(PageNo: Integer; Modes: Text; Rows: Integer; Second: Integer; Upd: Integer; Ops: Text)
    begin
        asserterror Run(PageNo, Modes, Rows, Second, Upd, Ops);
        Assert.ExpectedError('Page cannot be saved.');
    end;

    local procedure Run(PageNo: Integer; Modes: Text; Rows: Integer; Second: Integer; Upd: Integer; Ops: Text)
    var
        I: Integer;
    begin
        Cfg.Setup(Modes, Rows, Second, Upd);
        // A refused fill leaves its page open.
        Clear(FlatNone);
        Clear(FlatAgr);
        Clear(FlatBoth);
        Clear(IndNone);
        Clear(IndAgr);
        Clear(TreeNone);
        Clear(TreeAgr);
        Clear(TempTree);
        Clear(TempVar);
        case PageNo of
            1:
                FlatNone.OpenEdit();
            2:
                FlatAgr.OpenEdit();
            3:
                FlatBoth.OpenEdit();
            4:
                IndNone.OpenEdit();
            5:
                IndAgr.OpenEdit();
            6:
                TreeNone.OpenEdit();
            7:
                TreeAgr.OpenEdit();
            8:
                TempTree.OpenEdit();
            9:
                TempVar.OpenEdit();
        end;
        Out := 'open' + Cfg.Take();
        for I := 1 to StrLen(Ops) do
            case PageNo of
                1:
                    StepFlatNone(CopyStr(Ops, I, 1));
                2:
                    StepFlatAgr(CopyStr(Ops, I, 1));
                3:
                    StepFlatBoth(CopyStr(Ops, I, 1));
                4:
                    StepIndNone(CopyStr(Ops, I, 1));
                5:
                    StepIndAgr(CopyStr(Ops, I, 1));
                6:
                    StepTreeNone(CopyStr(Ops, I, 1));
                7:
                    StepTreeAgr(CopyStr(Ops, I, 1));
                8:
                    StepTempTree(CopyStr(Ops, I, 1));
                9:
                    StepTempVar(CopyStr(Ops, I, 1));
            end;
        case PageNo of
            1:
                FlatNone.Close();
            2:
                FlatAgr.Close();
            3:
                FlatBoth.Close();
            4:
                IndNone.Close();
            5:
                IndAgr.Close();
            6:
                TreeNone.Close();
            7:
                TreeAgr.Close();
            8:
                TempTree.Close();
            9:
                TempVar.Close();
        end;
        Out += ' close' + Cfg.Take();
    end;

    local procedure Note(Op: Text; Moved: Boolean; RowText: Text)
    begin
        Out += ' ' + Op;
        if Op in ['F', 'N', 'P', 'L', 'c'] then
            Out += Format(Moved, 0, 2);
        Out += '=' + RowText + Cfg.Take();
    end;

    local procedure StartWalk(LineText: Text)
    begin
        WalkLine := 0;
        if Evaluate(WalkLine, LineText) then;
        WalkSteps := 0;
    end;

    // Returns false when the walk has ended; the end writes the step count and the last row.
    local procedure WalkRow(Op: Text; Moved: Boolean; LineText: Text; RowText: Text): Boolean
    var
        Log: Text;
        LineNo: Integer;
        Direction: Integer;
    begin
        Direction := 1;
        if Op = 'V' then
            Direction := -1;
        Log := Cfg.Take();
        LineNo := 0;
        if Evaluate(LineNo, LineText) then;
        if (Log <> '{}') or (LineNo <> WalkLine + Direction) then
            Out += ' ' + Op + Format(Moved, 0, 2) + '=' + RowText + Log;
        WalkLine := LineNo;
        WalkLast := RowText;
        WalkSteps += 1;
        if Moved and (WalkSteps <= 70) then
            exit(true);
        Out += ' n' + Format(WalkSteps) + '=' + WalkLast;
        exit(false);
    end;

    local procedure StepFlatNone(Op: Text)
    var
        Moved: Boolean;
    begin
        case Op of
            'u':
                Cfg.SetUpdate(0);
            'S':
                FlatNone.Zone.SetValue('X' + Format(StrLen(Out)));
            'F':
                Moved := FlatNone.First();
            'R':
                FlatNone.AR.Invoke();
            'g':
                FlatNone.AG.Invoke();
            'k':
                FlatNone.AK.Invoke();
            'm':
                FlatNone.AM.Invoke();
            'y':
                FlatNone.AY.Invoke();
            'a':
                FlatNone.Filter.SetFilter("Line No.", '102..104');
            'W':
                begin
                    StartWalk(FlatNone.LineNo.Value());
                    repeat
                        Moved := FlatNone.Next();
                    until not WalkRow(Op, Moved, FlatNone.LineNo.Value(), FlatNone.LineNo.Value() + '|' + FlatNone.Qty.Value());
                    exit;
                end;
        end;
        Note(Op, Moved, FlatNone.LineNo.Value() + '|' + FlatNone.Qty.Value());
    end;

    local procedure StepFlatAgr(Op: Text)
    var
        PgwmRow: Record "PGWM Row";
        Moved: Boolean;
    begin
        case Op of
            'u':
                Cfg.SetUpdate(0);
            'S':
                FlatAgr.Zone.SetValue('X' + Format(StrLen(Out)));
            'Z':
                FlatAgr.Other.SetValue('Y' + Format(StrLen(Out)));
            'F':
                Moved := FlatAgr.First();
            'N':
                Moved := FlatAgr.Next();
            'P':
                Moved := FlatAgr.Previous();
            'L':
                Moved := FlatAgr.Last();
            'c':
                Moved := FlatAgr.GoToKey('U', 103);
            'R':
                FlatAgr.AR.Invoke();
            'g':
                FlatAgr.AG.Invoke();
            'k':
                FlatAgr.AK.Invoke();
            'd':
                FlatAgr.AD.Invoke();
            'm':
                FlatAgr.AM.Invoke();
            'y':
                FlatAgr.AY.Invoke();
            'a':
                FlatAgr.Filter.SetFilter("Line No.", '102..104');
            'b':
                FlatAgr.Filter.SetCurrentKey(PgwmRow.Sort);
            'W', 'V':
                begin
                    StartWalk(FlatAgr.LineNo.Value());
                    repeat
                        if Op = 'W' then
                            Moved := FlatAgr.Next()
                        else
                            Moved := FlatAgr.Previous();
                    until not WalkRow(Op, Moved, FlatAgr.LineNo.Value(), FlatAgr.LineNo.Value() + '|' + FlatAgr.Qty.Value());
                    exit;
                end;
        end;
        Note(Op, Moved, FlatAgr.LineNo.Value() + '|' + FlatAgr.Qty.Value());
    end;

    local procedure StepFlatBoth(Op: Text)
    var
        Moved: Boolean;
    begin
        case Op of
            'S':
                FlatBoth.Zone.SetValue('X' + Format(StrLen(Out)));
            'F':
                Moved := FlatBoth.First();
            'R':
                FlatBoth.AR.Invoke();
            'g':
                FlatBoth.AG.Invoke();
            'W':
                begin
                    StartWalk(FlatBoth.LineNo.Value());
                    repeat
                        Moved := FlatBoth.Next();
                    until not WalkRow(Op, Moved, FlatBoth.LineNo.Value(), FlatBoth.LineNo.Value() + '|' + FlatBoth.Qty.Value());
                    exit;
                end;
        end;
        Note(Op, Moved, FlatBoth.LineNo.Value() + '|' + FlatBoth.Qty.Value());
    end;

    local procedure StepIndNone(Op: Text)
    var
        Moved: Boolean;
    begin
        case Op of
            'S':
                IndNone.Zone.SetValue('X' + Format(StrLen(Out)));
            'F':
                Moved := IndNone.First();
            'R':
                IndNone.AR.Invoke();
            'g':
                IndNone.AG.Invoke();
            'm':
                IndNone.AM.Invoke();
            'W':
                begin
                    StartWalk(IndNone.LineNo.Value());
                    repeat
                        Moved := IndNone.Next();
                    until not WalkRow(Op, Moved, IndNone.LineNo.Value(), IndNone.LineNo.Value() + '|' + IndNone.Qty.Value());
                    exit;
                end;
        end;
        Note(Op, Moved, IndNone.LineNo.Value() + '|' + IndNone.Qty.Value());
    end;

    local procedure StepIndAgr(Op: Text)
    var
        Moved: Boolean;
    begin
        case Op of
            'u':
                Cfg.SetUpdate(0);
            'S':
                IndAgr.Zone.SetValue('X' + Format(StrLen(Out)));
            'F':
                Moved := IndAgr.First();
            'R':
                IndAgr.AR.Invoke();
            'g':
                IndAgr.AG.Invoke();
            'm':
                IndAgr.AM.Invoke();
            'W':
                begin
                    StartWalk(IndAgr.LineNo.Value());
                    repeat
                        Moved := IndAgr.Next();
                    until not WalkRow(Op, Moved, IndAgr.LineNo.Value(), IndAgr.LineNo.Value() + '|' + IndAgr.Qty.Value());
                    exit;
                end;
        end;
        Note(Op, Moved, IndAgr.LineNo.Value() + '|' + IndAgr.Qty.Value());
    end;

    local procedure StepTreeNone(Op: Text)
    var
        Moved: Boolean;
    begin
        case Op of
            'S':
                TreeNone.Zone.SetValue('X' + Format(StrLen(Out)));
            'F':
                Moved := TreeNone.First();
            'N':
                Moved := TreeNone.Next();
            'P':
                Moved := TreeNone.Previous();
            'c':
                Moved := TreeNone.GoToKey('U', 103);
            'R':
                TreeNone.AR.Invoke();
            'm':
                TreeNone.AM.Invoke();
            'W':
                begin
                    StartWalk(TreeNone.LineNo.Value());
                    repeat
                        Moved := TreeNone.Next();
                    until not WalkRow(Op, Moved, TreeNone.LineNo.Value(), TreeNone.LineNo.Value() + '|' + TreeNone.Qty.Value());
                    exit;
                end;
        end;
        Note(Op, Moved, TreeNone.LineNo.Value() + '|' + TreeNone.Qty.Value());
    end;

    local procedure StepTreeAgr(Op: Text)
    var
        Moved: Boolean;
    begin
        case Op of
            'u':
                Cfg.SetUpdate(0);
            'S':
                TreeAgr.Zone.SetValue('X' + Format(StrLen(Out)));
            'F':
                Moved := TreeAgr.First();
            'N':
                Moved := TreeAgr.Next();
            'P':
                Moved := TreeAgr.Previous();
            'c':
                Moved := TreeAgr.GoToKey('U', 103);
            'R':
                TreeAgr.AR.Invoke();
            'g':
                TreeAgr.AG.Invoke();
            'd':
                TreeAgr.AD.Invoke();
            'W':
                begin
                    StartWalk(TreeAgr.LineNo.Value());
                    repeat
                        Moved := TreeAgr.Next();
                    until not WalkRow(Op, Moved, TreeAgr.LineNo.Value(), TreeAgr.LineNo.Value() + '|' + TreeAgr.Qty.Value());
                    exit;
                end;
        end;
        Note(Op, Moved, TreeAgr.LineNo.Value() + '|' + TreeAgr.Qty.Value());
    end;

    local procedure StepTempTree(Op: Text)
    var
        Moved: Boolean;
    begin
        case Op of
            'S':
                TempTree.Zone.SetValue('X' + Format(StrLen(Out)));
            'F':
                Moved := TempTree.First();
            'W':
                begin
                    StartWalk(TempTree.LineNo.Value());
                    repeat
                        Moved := TempTree.Next();
                    until not WalkRow(Op, Moved, TempTree.LineNo.Value(), TempTree.LineNo.Value() + '|' + TempTree.Qty.Value() + '|' + TempTree.Tag.Value());
                    exit;
                end;
        end;
        Note(Op, Moved, TempTree.LineNo.Value() + '|' + TempTree.Qty.Value() + '|' + TempTree.Tag.Value());
    end;

    local procedure StepTempVar(Op: Text)
    var
        Moved: Boolean;
    begin
        case Op of
            'S':
                TempVar.Zone.SetValue('X' + Format(StrLen(Out)));
            'F':
                Moved := TempVar.First();
            'W':
                begin
                    StartWalk(TempVar.LineNo.Value());
                    repeat
                        Moved := TempVar.Next();
                    until not WalkRow(Op, Moved, TempVar.LineNo.Value(), TempVar.LineNo.Value() + '|' + TempVar.Qty.Value() + '|' + TempVar.Tag.Value());
                    exit;
                end;
        end;
        Note(Op, Moved, TempVar.LineNo.Value() + '|' + TempVar.Qty.Value() + '|' + TempVar.Tag.Value());
    end;

    // Expected texts that more than one cell shows.
    local procedure ActionAgr(): Text
    begin
        exit('open{O;} S=101|1{T;E;R101;R102;R103;R101;} R=101|1{R101;M101;R101;R101;R102;R103;R101;} F1=101|1{} W0=103|3{} n3=103|3 close{R103;}');
    end;

    local procedure ActionNone(): Text
    begin
        exit('open{O;} S=101|1{T;E;} R=101|1{M101;} F1=101|1{} W0=103|3{} n3=103|3 close{}');
    end;

    local procedure RangeAgr(): Text
    begin
        exit('open{O;} S=101|1{T;E;R101;R102;R103;R101;} g=102|2{R101;G101;R102;R102;R103;R102;} F1=102|2{} W0=103|3{} n2=103|3 close{R103;}');
    end;

    local procedure RangeNone(): Text
    begin
        exit('open{O;} S=101|1{T;E;} g=102|2{G101;} F1=102|2{} W0=103|3{} n2=103|3 close{}');
    end;

    local procedure DescendingAgr(): Text
    begin
        exit('open{O;} S=101|1{T;E;R101;R102;R103;R101;} d=101|1{R101;D101;R101;R101;R102;R103;} F1=103|3{} W1=102|2{} W1=101|1{} W0=101|1{} n3=101|1 close{R101;}');
    end;

    local procedure MarkedAgr(): Text
    begin
        exit('open{O;} S=101|1{T;E;R101;R102;R103;R101;} m=102|2{R101;Y101;R102;R102;R103;R102;} F1=102|2{} W0=103|3{} n2=103|3 close{R103;}');
    end;

    local procedure MarkedNone2(): Text
    begin
        exit('open{O;} S=101|1{T;E;} S=101|1{T;E;} m=102|2{Y101;} F1=102|2{} W0=103|3{} n2=103|3 close{}');
    end;

    local procedure FillMarks(): Text
    begin
        exit('open{O;} S=102|2{T;E;R102;R103;R102;} F1=102|2{} W0=103|3{} n2=103|3 close{R103;}');
    end;

    local procedure TwoFillsAgr(): Text
    begin
        exit('open{O;} S=101|1{T;E;R101;R102;R103;R101;} S=101|1{T;E;R101;R102;R103;R104;R105;R101;} F1=101|1{} W0=105|5{} n5=105|5 close{R105;}');
    end;

    local procedure TwoFillsNone(): Text
    begin
        exit('open{O;} S=101|1{T;E;} S=101|1{T;E;} F1=101|1{} W0=105|5{} n5=105|5 close{}');
    end;

    local procedure Rows20Agr(): Text
    begin
        exit('open{O;} S=101|1{T;E;R101;R102;R103;R104;R105;R106;R107;R108;R109;R110;R111;R112;R113;R114;R115;R116;R117;R118;R119;R120;R101;} F1=101|1{} W0=120|20{} n20=120|20 close{R120;}');
    end;

    local procedure Rows21Agr(): Text
    begin
        exit('open{O;} S=101|1{T;E;R101;R102;R103;R104;R105;R106;R107;R108;R109;R110;R111;R112;R113;R114;R115;R116;R117;R118;R119;R120;R101;} F1=101|1{} W1=120|20{R119;R120;R121;} W0=121|21{} n21=121|21 close{}');
    end;

    local procedure Rows60Agr(): Text
    begin
        exit('open{O;} S=101|1{T;E;R101;R102;R103;R104;R105;R106;R107;R108;R109;R110;R111;R112;R113;R114;R115;R116;R117;R118;R119;R120;R101;} F1=101|1{} W1=120|20{R119;R120;R121;R122;R123;R124;R125;R126;R127;R128;R129;R130;R131;R132;R133;R134;R135;R136;R137;R138;R139;R140;} W1=140|40{R139;R140;R141;R142;R143;R144;R145;R146;R147;R148;R149;R150;R151;R152;R153;R154;R155;R156;R157;R158;R159;R160;} W1=160|60{R159;R160;} W0=160|60{} n60=160|60 close{R160;}');
    end;

    local procedure Rows20None(): Text
    begin
        exit('open{O;} S=101|1{T;E;} F1=101|1{} W0=120|20{} n20=120|20 close{}');
    end;

    local procedure Rows21None(): Text
    begin
        exit('open{O;} S=101|1{T;E;} F1=101|1{} W0=121|21{} n21=121|21 close{}');
    end;

    local procedure FirstBeforeFillAgr(): Text
    begin
        exit('open{O;} F0=|{} S=101|1{T;E;R101;R102;R103;R101;} F1=101|1{} W0=103|3{} n3=103|3 close{R103;}');
    end;

    local procedure ThirdNone(): Text
    begin
        exit('open{O;} S=101|1{T;E;} S=101|1{T;E;} S=101|1{T;E;} F1=101|1{} W0=102|2{} n2=102|2 close{}');
    end;

    local procedure FourthNone(): Text
    begin
        exit('open{O;} S=101|1{T;E;} S=101|1{T;E;} S=101|1{T;E;} S=101|1{T;E;} F1=101|1{} W0=104|4{} n4=104|4 close{}');
    end;

    local procedure ThirdAgr(): Text
    begin
        exit('open{O;} S=101|1{T;E;R101;R102;R103;R101;} S=101|1{T;E;R101;R102;R103;R104;R105;R101;} S=101|1{T;E;R101;R102;R101;} F1=101|1{} W0=102|2{} n2=102|2 close{R102;}');
    end;

    local procedure FourthAgr(): Text
    begin
        exit('open{O;} S=101|1{T;E;R101;R102;R103;R101;} S=101|1{T;E;R101;R102;R103;R104;R105;R101;} S=101|1{T;E;R101;R102;R101;} S=101|1{T;E;R101;R102;R103;R104;R101;} F1=101|1{} W0=104|4{} n4=104|4 close{R104;}');
    end;

    local procedure ModifyNone(): Text
    begin
        exit('open{O;} S=101|1{T;E;} y=101|51{Y101;} F1=101|51{} W0=103|3{} n3=103|3 close{}');
    end;

    local procedure ModifyAgr(): Text
    begin
        exit('open{O;} S=101|1{T;E;R101;R102;R103;R101;} y=101|51{R101;Y101;R101;R101;R102;R103;R101;} F1=101|51{} W0=103|3{} n3=103|3 close{R103;}');
    end;

    local procedure VarOneFill(): Text
    begin
        exit('open{} S=101|1|101#1{T;E;R101;R102;R103;R101;} F1=101|1|101#1{} W0=103|3|103#3{} n3=103|3|103#3 close{R103;}');
    end;

    local procedure TempTreeOneFill(): Text
    begin
        exit('open{} S=101|1|{T;E;} F1=101|1|{} W0=101|1|{} n1=101|1| close{}');
    end;

    // Flat page, OnAfterGetRecord.
    [Test]
    procedure FlatAgr_A1() begin Cell(2, '', 3, 5, 1, 'SRFW', ActionAgr()); end;

    [Test]
    procedure FlatAgr_A2() begin Cell(2, '', 3, 5, 1, 'SSRFW', 'open{O;} S=101|1{T;E;R101;R102;R103;R101;} S=101|1{T;E;R101;R102;R103;R104;R105;R101;} R=101|1{R101;M101;R101;R101;R102;R103;R104;R105;R101;} F1=101|1{} W0=105|5{} n5=105|5 close{R105;}'); end;

    [Test]
    procedure FlatAgr_A4() begin Cell(2, '', 3, 5, 2, 'SRFW', ActionAgr()); end;

    [Test]
    procedure FlatAgr_DA() begin Cell(2, '', 3, 5, 0, 'SRFW', ActionAgr()); end;

    [Test]
    procedure FlatAgr_Bg() begin Cell(2, '', 3, 5, 1, 'SgFW', RangeAgr()); end;

    [Test]
    procedure FlatAgr_Bk() begin Cell(2, '', 3, 5, 1, 'SkFW', 'open{O;} S=101|1{T;E;R101;R102;R103;R101;} k=101|1{R101;K101;R101;R101;R101;R102;R103;} F1=103|3{} W1=102|2{} W1=101|1{} W0=101|1{} n3=101|1 close{R101;}'); end;

    [Test]
    procedure FlatAgr_Bd() begin Cell(2, '', 3, 5, 1, 'SdFW', DescendingAgr()); end;

    [Test]
    procedure FlatAgr_Bm() begin Cell(2, '', 3, 5, 1, 'SmFW', MarkedAgr()); end;

    [Test]
    procedure FlatAgr_CM1() begin Cell(2, 'M', 4, 4, 1, 'SFW', FillMarks()); end;

    [Test]
    procedure FlatAgr_CM2() begin Cell(2, 'M', 4, 4, 2, 'SFW', FillMarks()); end;

    [Test]
    procedure FlatAgr_CS1() begin Cell(2, 'S', 3, 3, 1, 'SFW', 'open{O;} S=101|1{T;E;R101;R102;R103;R101;} F1=101|1{} W0=103|3{} n3=103|3 close{R103;}'); end;

    [Test]
    procedure FlatAgr_CN1() begin Cell(2, 'N', 4, 4, 1, 'SFW', 'open{O;} S=102|2{T;E;R102;R103;R104;R102;} F1=102|2{} W0=104|4{} n3=104|4 close{R104;}'); end;

    [Test]
    procedure FlatAgr_D5() begin Cell(2, '', 3, 5, 0, 'SSFW', TwoFillsAgr()); end;

    [Test]
    procedure FlatAgr_D5chg() begin Refused(2, 'q', 3, 5, 0, 'SSFW'); end;

    [Test]
    procedure FlatAgr_E19() begin Cell(2, '', 19, 19, 1, 'SFW', 'open{O;} S=101|1{T;E;R101;R102;R103;R104;R105;R106;R107;R108;R109;R110;R111;R112;R113;R114;R115;R116;R117;R118;R119;R101;} F1=101|1{} W0=119|19{} n19=119|19 close{R119;}'); end;

    [Test]
    procedure FlatAgr_E20() begin Cell(2, '', 20, 20, 1, 'SFW', Rows20Agr()); end;

    [Test]
    procedure FlatAgr_E21() begin Cell(2, '', 21, 21, 1, 'SFW', Rows21Agr()); end;

    [Test]
    procedure FlatAgr_E60() begin Cell(2, '', 60, 60, 1, 'SFW', Rows60Agr()); end;

    [Test]
    procedure FlatAgr_E21L() begin Cell(2, '', 21, 21, 1, 'SLV', 'open{O;} S=101|1{T;E;R101;R102;R103;R104;R105;R106;R107;R108;R109;R110;R111;R112;R113;R114;R115;R116;R117;R118;R119;R120;R101;} L1=121|21{R120;R121;} V0=101|1{} n21=101|1 close{R101;}'); end;

    [Test]
    procedure FlatAgr_E60L() begin Cell(2, '', 60, 60, 1, 'SLV', 'open{O;} S=101|1{T;E;R101;R102;R103;R104;R105;R106;R107;R108;R109;R110;R111;R112;R113;R114;R115;R116;R117;R118;R119;R120;R101;} L1=160|60{R120;R121;R122;R123;R124;R125;R126;R127;R128;R129;R130;R131;R132;R133;R134;R135;R136;R137;R138;R139;R140;R141;R142;R143;R144;R145;R146;R147;R148;R149;R150;R151;R152;R153;R154;R155;R156;R157;R158;R159;R160;} V0=101|1{} n60=101|1 close{R101;}'); end;

    [Test]
    procedure FlatAgr_E21U() begin Cell(2, '', 21, 21, 0, 'SFW', Rows21Agr()); end;

    [Test]
    procedure FlatAgr_F1() begin Cell(2, '', 3, 3, 1, 'FSFW', FirstBeforeFillAgr()); end;

    [Test]
    procedure FlatAgr_F2() begin Cell(2, '', 3, 3, 1, 'ZSFW', 'open{O;} Z=|{Z;} S=101|1{T;E;R101;R102;R103;R101;} F1=101|1{} W0=103|3{} n3=103|3 close{R103;}'); end;

    [Test]
    procedure FlatAgr_F3() begin Cell(2, '', 3, 3, 0, 'FSFW', FirstBeforeFillAgr()); end;

    [Test]
    procedure FlatAgr_Ga() begin Cell(2, '', 5, 5, 1, 'SaFW', 'open{O;} S=101|1{T;E;R101;R102;R103;R104;R105;R101;} a=102|2{R102;R103;R104;} F1=102|2{} W0=104|4{} n3=104|4 close{}'); end;

    [Test]
    procedure FlatAgr_Gb() begin Cell(2, '', 5, 5, 1, 'SbFW', 'open{O;} S=101|1{T;E;R101;R102;R103;R104;R105;R101;} b=105|5{R105;R104;R103;R102;R101;} F1=105|5{} W1=104|4{} W1=103|3{} W1=102|2{} W1=101|1{} W0=101|1{} n5=101|1 close{}'); end;

    [Test]
    procedure FlatAgr_Gc() begin Cell(2, '', 5, 5, 1, 'ScNP', 'open{O;} S=101|1{T;E;R101;R102;R103;R104;R105;R101;} c1=103|3{} N1=104|4{} P1=103|3{} close{R103;}'); end;

    [Test]
    procedure FlatAgr_GL() begin Cell(2, '', 5, 5, 1, 'SLP', 'open{O;} S=101|1{T;E;R101;R102;R103;R104;R105;R101;} L1=105|5{} P1=104|4{} close{R104;}'); end;

    // Third and fourth fill (3, 5, 2, 4 rows) and an action that modifies the row.
    [Test]
    procedure FlatAgr_T3() begin Cell(2, '', -1, -1, 1, 'SSSFW', ThirdAgr()); end;

    [Test]
    procedure FlatAgr_T3n() begin Cell(2, '', -1, -1, 0, 'SSSFW', ThirdAgr()); end;

    [Test]
    procedure FlatAgr_T4() begin Cell(2, '', -1, -1, 1, 'SSSSFW', FourthAgr()); end;

    [Test]
    procedure FlatAgr_T4n() begin Cell(2, '', -1, -1, 0, 'SSSSFW', FourthAgr()); end;

    [Test]
    procedure FlatAgr_T3c() begin Cell(2, 'q', -1, -1, 1, 'SSSFW', 'open{O;} S=101|11{T;E;R101;R102;R103;R101;} S=101|21{T;E;R101;R102;R103;R104;R105;R101;} S=101|31{T;E;R101;R102;R101;} F1=101|31{} W0=102|32{} n2=102|32 close{R102;}'); end;

    [Test]
    procedure FlatAgr_T3m() begin Refused(2, 'q', -1, -1, 1, 'SSuSFW'); end;

    [Test]
    procedure FlatAgr_M0() begin Cell(2, '', -1, -1, 0, 'SyFW', ModifyAgr()); end;

    [Test]
    procedure FlatAgr_M1() begin Cell(2, '', -1, -1, 1, 'SyFW', ModifyAgr()); end;

    [Test]
    procedure FlatAgr_MS0() begin Refused(2, '', -1, -1, 0, 'SySFW'); end;

    [Test]
    procedure FlatAgr_MS1() begin Cell(2, '', -1, -1, 1, 'SySFW', 'open{O;} S=101|1{T;E;R101;R102;R103;R101;} y=101|51{R101;Y101;R101;R101;R102;R103;R101;} S=101|1{T;E;R101;R102;R103;R104;R105;R101;} F1=101|1{} W0=105|5{} n5=105|5 close{R105;}'); end;

    // Flat page, no row trigger.
    [Test]
    procedure FlatNone_A1() begin Cell(1, '', 3, 5, 1, 'SRFW', ActionNone()); end;

    [Test]
    procedure FlatNone_A2() begin Cell(1, '', 3, 5, 1, 'SSRFW', 'open{O;} S=101|1{T;E;} S=101|1{T;E;} R=101|1{M101;} F1=101|1{} W0=105|5{} n5=105|5 close{}'); end;

    [Test]
    procedure FlatNone_A4() begin Cell(1, '', 3, 5, 2, 'SRFW', ActionNone()); end;

    [Test]
    procedure FlatNone_DA() begin Cell(1, '', 3, 5, 0, 'SRFW', ActionNone()); end;

    [Test]
    procedure FlatNone_Bg() begin Cell(1, '', 3, 5, 1, 'SgFW', RangeNone()); end;

    [Test]
    procedure FlatNone_Bk() begin Cell(1, '', 3, 5, 1, 'SkFW', 'open{O;} S=101|1{T;E;} k=101|1{K101;} F1=103|3{} W1=102|2{} W1=101|1{} W0=101|1{} n3=101|1 close{}'); end;

    [Test]
    procedure FlatNone_Bm() begin Cell(1, '', 3, 5, 1, 'SmFW', 'open{O;} S=101|1{T;E;} m=102|2{Y101;} F1=102|2{} W0=103|3{} n2=103|3 close{}'); end;

    [Test]
    procedure FlatNone_Bm2() begin Cell(1, '', 3, 5, 1, 'SSmFW', MarkedNone2()); end;

    [Test]
    procedure FlatNone_D5() begin Cell(1, '', 3, 5, 0, 'SSFW', TwoFillsNone()); end;

    [Test]
    procedure FlatNone_D5chg() begin Refused(1, 'q', 3, 5, 0, 'SSFW'); end;

    [Test]
    procedure FlatNone_E20() begin Cell(1, '', 20, 20, 1, 'SFW', Rows20None()); end;

    [Test]
    procedure FlatNone_E21() begin Cell(1, '', 21, 21, 1, 'SFW', Rows21None()); end;

    [Test]
    procedure FlatNone_F3() begin Cell(1, '', 3, 3, 0, 'FSFW', 'open{O;} F0=|{} S=101|1{T;E;} F1=101|1{} W0=103|3{} n3=103|3 close{}'); end;

    [Test]
    procedure FlatNone_Ga() begin Cell(1, '', 5, 5, 1, 'SaFW', 'open{O;} S=101|1{T;E;} a=102|2{} F1=102|2{} W0=104|4{} n3=104|4 close{}'); end;

    [Test]
    procedure FlatNone_T3() begin Cell(1, '', -1, -1, 1, 'SSSFW', ThirdNone()); end;

    [Test]
    procedure FlatNone_T3n() begin Cell(1, '', -1, -1, 0, 'SSSFW', ThirdNone()); end;

    [Test]
    procedure FlatNone_T4() begin Cell(1, '', -1, -1, 1, 'SSSSFW', FourthNone()); end;

    [Test]
    procedure FlatNone_T4n() begin Cell(1, '', -1, -1, 0, 'SSSSFW', FourthNone()); end;

    [Test]
    procedure FlatNone_T3c() begin Cell(1, 'q', -1, -1, 1, 'SSSFW', 'open{O;} S=101|11{T;E;} S=101|21{T;E;} S=101|31{T;E;} F1=101|31{} W0=102|32{} n2=102|32 close{}'); end;

    [Test]
    procedure FlatNone_T3m() begin Refused(1, 'q', -1, -1, 1, 'SSuSFW'); end;

    [Test]
    procedure FlatNone_M0() begin Cell(1, '', -1, -1, 0, 'SyFW', ModifyNone()); end;

    [Test]
    procedure FlatNone_M1() begin Cell(1, '', -1, -1, 1, 'SyFW', ModifyNone()); end;

    [Test]
    procedure FlatNone_MS0() begin Refused(1, '', -1, -1, 0, 'SySFW'); end;

    [Test]
    procedure FlatNone_MS1() begin Cell(1, '', -1, -1, 1, 'SySFW', 'open{O;} S=101|1{T;E;} y=101|51{Y101;} S=101|1{T;E;} F1=101|1{} W0=105|5{} n5=105|5 close{}'); end;

    // Flat page, both row triggers.
    [Test]
    procedure FlatBoth_A1() begin Cell(3, '', 3, 5, 1, 'SRFW', 'open{O;C0;} S=101|1{T;E;R101;R102;R103;R101;R101;C101;} R=101|1{R101;M101;R101;R101;R102;R103;R101;R101;C101;} F1=101|1{} W1=102|2{R102;R102;C102;} W1=103|3{R103;R103;C103;} W0=103|3{} n3=103|3 close{}'); end;

    [Test]
    procedure FlatBoth_CN1() begin Cell(3, 'N', 4, 4, 1, 'SFW', 'open{O;C0;} S=102|2{T;E;R102;R103;R104;R102;R102;C102;} F1=102|2{} W1=103|3{R103;R103;C103;} W1=104|4{R104;R104;C104;} W0=104|4{} n3=104|4 close{}'); end;

    [Test]
    procedure FlatBoth_CM1() begin Cell(3, 'M', 4, 4, 1, 'SFW', 'open{O;C0;} S=102|2{T;E;R102;R103;R102;R102;C102;} F1=102|2{} W1=103|3{R103;R103;C103;} W0=103|3{} n2=103|3 close{}'); end;

    [Test]
    procedure FlatBoth_D5() begin Cell(3, '', 3, 5, 0, 'SSFW', 'open{O;C0;} S=101|1{T;E;R101;R102;R103;R101;R101;C101;} S=101|1{T;E;R101;R102;R103;R104;R105;R101;R101;C101;} F1=101|1{} W1=102|2{R102;R102;C102;} W1=103|3{R103;R103;C103;} W1=104|4{R104;R104;C104;} W1=105|5{R105;R105;C105;} W0=105|5{} n5=105|5 close{}'); end;

    [Test]
    procedure FlatBoth_Bg() begin Cell(3, '', 3, 5, 1, 'SgFW', 'open{O;C0;} S=101|1{T;E;R101;R102;R103;R101;R101;C101;} g=102|2{R101;G101;R102;R102;R103;R102;R102;C102;} F1=102|2{} W1=103|3{R103;R103;C103;} W0=103|3{} n2=103|3 close{}'); end;

    // IndentationColumn without ShowAsTree.
    [Test]
    procedure IndAgr_A1() begin Cell(5, '', 3, 5, 1, 'SRFW', ActionAgr()); end;

    [Test]
    procedure IndAgr_A4() begin Cell(5, '', 3, 5, 2, 'SRFW', ActionAgr()); end;

    [Test]
    procedure IndAgr_DA() begin Cell(5, '', 3, 5, 0, 'SRFW', ActionAgr()); end;

    [Test]
    procedure IndAgr_Bm() begin Cell(5, '', 3, 5, 1, 'SmFW', MarkedAgr()); end;

    [Test]
    procedure IndAgr_Bg() begin Cell(5, '', 3, 5, 1, 'SgFW', RangeAgr()); end;

    [Test]
    procedure IndAgr_CM1() begin Cell(5, 'M', 4, 4, 1, 'SFW', FillMarks()); end;

    [Test]
    procedure IndAgr_D5() begin Cell(5, '', 3, 5, 0, 'SSFW', TwoFillsAgr()); end;

    [Test]
    procedure IndAgr_D5chg() begin Refused(5, 'q', 3, 5, 0, 'SSFW'); end;

    [Test]
    procedure IndAgr_E20() begin Cell(5, '', 20, 20, 1, 'SFW', Rows20Agr()); end;

    [Test]
    procedure IndAgr_E21() begin Cell(5, '', 21, 21, 1, 'SFW', Rows21Agr()); end;

    [Test]
    procedure IndAgr_E60() begin Cell(5, '', 60, 60, 1, 'SFW', Rows60Agr()); end;

    [Test]
    procedure IndAgr_F1() begin Cell(5, '', 3, 3, 1, 'FSFW', FirstBeforeFillAgr()); end;

    [Test]
    procedure IndNone_A1() begin Cell(4, '', 3, 5, 1, 'SRFW', ActionNone()); end;

    [Test]
    procedure IndNone_Bm2() begin Cell(4, '', 3, 5, 1, 'SSmFW', MarkedNone2()); end;

    [Test]
    procedure IndNone_Bg() begin Cell(4, '', 3, 5, 1, 'SgFW', RangeNone()); end;

    [Test]
    procedure IndNone_D5() begin Cell(4, '', 3, 5, 0, 'SSFW', TwoFillsNone()); end;

    [Test]
    procedure IndNone_E20() begin Cell(4, '', 20, 20, 1, 'SFW', Rows20None()); end;

    [Test]
    procedure IndNone_E21() begin Cell(4, '', 21, 21, 1, 'SFW', Rows21None()); end;

    // ShowAsTree.
    [Test]
    procedure TreeAgr_A1() begin Cell(7, '', 3, 5, 1, 'SRFW', 'open{O;} S=101|1{T;E;R101;R102;R103;R101;} R=101|1{R101;M101;R101;R101;R102;R103;R101;} F1=101|1{} W0=101|1{} n1=101|1 close{}'); end;

    [Test]
    procedure TreeAgr_DA() begin Cell(7, '', 3, 5, 0, 'SRFW', 'open{O;} S=101|1{T;E;R101;R102;R103;R101;} R=101|1{R101;M101;R101;R101;R102;R103;R101;} F1=101|1{} W0=101|1{} n1=101|1 close{}'); end;

    [Test]
    procedure TreeAgr_Bg() begin Cell(7, '', 3, 5, 1, 'SgFW', 'open{O;} S=101|1{T;E;R101;R102;R103;R101;} g=102|2{R101;G101;R102;R102;R103;R102;} F1=102|2{} W0=102|2{} n1=102|2 close{}'); end;

    [Test]
    procedure TreeAgr_Bd() begin Cell(7, '', 3, 5, 1, 'SdFW', DescendingAgr()); end;

    [Test]
    procedure TreeAgr_CM1() begin Cell(7, 'M', 4, 4, 1, 'SFW', 'open{O;} S=102|2{T;E;R102;R103;R102;} F1=102|2{} W0=102|2{} n1=102|2 close{}'); end;

    [Test]
    procedure TreeAgr_D5() begin Cell(7, '', 3, 5, 0, 'SSFW', 'open{O;} S=101|1{T;E;R101;R102;R103;R101;} S=101|1{T;E;R101;R102;R103;R104;R105;R101;} F1=101|1{} W1=104|4{} W0=104|4{} n2=104|4 close{R104;}'); end;

    [Test]
    procedure TreeAgr_D5chg() begin Refused(7, 'q', 3, 5, 0, 'SSFW'); end;

    [Test]
    procedure TreeAgr_E20() begin Cell(7, '', 20, 20, 1, 'SFW', 'open{O;} S=101|1{T;E;R101;R102;R103;R104;R105;R106;R107;R108;R109;R110;R111;R112;R113;R114;R115;R116;R117;R118;R119;R120;R101;} F1=101|1{} W1=104|4{} W1=107|7{} W1=110|10{} W1=113|13{} W1=116|16{} W1=119|19{} W0=119|19{} n7=119|19 close{R119;}'); end;

    [Test]
    procedure TreeAgr_E21() begin Cell(7, '', 21, 21, 1, 'SFW', 'open{O;} S=101|1{T;E;R101;R102;R103;R104;R105;R106;R107;R108;R109;R110;R111;R112;R113;R114;R115;R116;R117;R118;R119;R120;R101;R120;R121;} F1=101|1{} W1=104|4{} W1=107|7{} W1=110|10{} W1=113|13{} W1=116|16{} W1=119|19{} W0=119|19{} n7=119|19 close{R119;}'); end;

    [Test]
    procedure TreeAgr_E60() begin Cell(7, '', 60, 60, 1, 'SFW', 'open{O;} S=101|1{T;E;R101;R102;R103;R104;R105;R106;R107;R108;R109;R110;R111;R112;R113;R114;R115;R116;R117;R118;R119;R120;R101;R120;R121;R122;R123;R124;R125;R126;R127;R128;R129;R130;R131;R132;R133;R134;R135;R136;R137;R138;R139;R140;R141;R142;R143;R144;R145;R146;R147;R148;R149;R150;R151;R152;R153;R154;R155;R156;R157;R158;R159;R160;} F1=101|1{} W1=104|4{} W1=107|7{} W1=110|10{} W1=113|13{} W1=116|16{} W1=119|19{} W1=122|22{} W1=125|25{} W1=128|28{} W1=131|31{} W1=134|34{} W1=137|37{} W1=140|40{} W1=143|43{} W1=146|46{} W1=149|49{} W1=152|52{} W1=155|55{} W1=158|58{} W0=158|58{} n20=158|58 close{R158;}'); end;

    [Test]
    procedure TreeAgr_Gc() begin Cell(7, '', 5, 5, 1, 'ScNP', 'open{O;} S=101|1{T;E;R101;R102;R103;R104;R105;R101;} c0=101|1{} N1=104|4{} P1=101|1{} close{}'); end;

    [Test]
    procedure TreeAgr_F3() begin Cell(7, '', 3, 3, 0, 'FSFW', 'open{O;} F0=|{} S=101|1{T;E;R101;R102;R103;R101;} F1=101|1{} W0=101|1{} n1=101|1 close{}'); end;

    [Test]
    procedure TreeNone_A1() begin Cell(6, '', 3, 5, 1, 'SRFW', 'open{O;} S=101|1{T;E;} R=101|1{M101;} F1=101|1{} W0=101|1{} n1=101|1 close{}'); end;

    [Test]
    procedure TreeNone_Bm() begin Cell(6, '', 3, 5, 1, 'SmFW', 'open{O;} S=101|1{T;E;} m=102|2{Y101;} F1=102|2{} W0=102|2{} n1=102|2 close{}'); end;

    [Test]
    procedure TreeNone_D5() begin Cell(6, '', 3, 5, 0, 'SSFW', 'open{O;} S=101|1{T;E;} S=101|1{T;E;} F1=101|1{} W1=104|4{} W0=104|4{} n2=104|4 close{}'); end;

    [Test]
    procedure TreeNone_E21() begin Cell(6, '', 21, 21, 1, 'SFW', 'open{O;} S=101|1{T;E;} F1=101|1{} W1=104|4{} W1=107|7{} W1=110|10{} W1=113|13{} W1=116|16{} W1=119|19{} W0=119|19{} n7=119|19 close{}'); end;

    [Test]
    procedure TreeNone_E60() begin Cell(6, '', 60, 60, 1, 'SFW', 'open{O;} S=101|1{T;E;} F1=101|1{} W1=104|4{} W1=107|7{} W1=110|10{} W1=113|13{} W1=116|16{} W1=119|19{} W1=122|22{} W1=125|25{} W1=128|28{} W1=131|31{} W1=134|34{} W1=137|37{} W1=140|40{} W1=143|43{} W1=146|46{} W1=149|49{} W1=152|52{} W1=155|55{} W1=158|58{} W0=158|58{} n20=158|58 close{}'); end;

    [Test]
    procedure TreeNone_Gc() begin Cell(6, '', 5, 5, 1, 'ScNP', 'open{O;} S=101|1{T;E;} c0=101|1{} N1=104|4{} P1=101|1{} close{}'); end;

    // Temporary source table.
    [Test]
    procedure TempTree_H0() begin Cell(8, '', 3, 3, 0, 'SFW', TempTreeOneFill()); end;

    [Test]
    procedure TempTree_H1() begin Cell(8, '', 3, 3, 1, 'SFW', TempTreeOneFill()); end;

    [Test]
    procedure TempTree_J1() begin Cell(8, '', 3, 5, 1, 'SSFW', 'open{} S=101|1|{T;E;} S=101|1|{T;E;} F1=101|1|{} W1=104|4|{} W0=104|4|{} n2=104|4| close{}'); end;

    [Test]
    procedure TempVar_H0() begin Cell(9, '', 3, 3, 0, 'SFW', VarOneFill()); end;

    [Test]
    procedure TempVar_H1() begin Cell(9, '', 3, 3, 1, 'SFW', VarOneFill()); end;

    [Test]
    procedure TempVar_H2() begin Cell(9, '', 3, 3, 2, 'SFW', VarOneFill()); end;

    [Test]
    procedure TempVar_J1() begin Cell(9, '', 3, 5, 1, 'SSFW', 'open{} S=101|1|101#1{T;E;R101;R102;R103;R101;} S=101|1|101#5{T;E;R101;R102;R103;R104;R105;R101;} F1=101|1|101#5{} W0=105|5|105#9{} n5=105|5|105#9 close{R105;}'); end;

    [Test]
    procedure TempVar_K1() begin Cell(9, '', 3, 3, 1, 'FSFW', 'open{} F0=||{} S=101|1|101#1{T;E;R101;R102;R103;R101;} F1=101|1|101#1{} W0=103|3|103#3{} n3=103|3|103#3 close{R103;}'); end;
}
