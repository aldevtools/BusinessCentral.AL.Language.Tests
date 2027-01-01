// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures used: LTORXObjects.al
// Probe: the expected texts are what a local BC 28.5 did; the other BC versions are checked by the corpus CI matrix.
// Facts: which rows a page reads, in which order, after a header filter and CurrPage.Update(false), after the next
//   action and at the platform close. The cells sit on both sides of the limits: rows above and after the shown row,
//   the row the page stood on before, whether the page had read the last row, InsertAllowed, OnAfterGetCurrRecord.
//   Also: a filter that drops the row, and an OnValidate that inserts a row before it removes the filter.
// Method names: `Above<n>After<m>` = rows above and after the shown row in the filtered view. `Stood<n>` = n rows
//   above the row the page stood on in the view before. `FirstRow` = that view started with the row.
// Each text: the value after open and after each step, then the trace. `O` open, `|G` GoToKey, `|F` filter (`V`/`v`
//   before and after the Update in OnValidate), `|A` action, `=` the end of a step, `|X` the end of the test's
//   calls; reads after `X` come from the close. `R` = OnAfterGetRecord, `C` = OnAfterGetCurrRecord.

codeunit 79840 "LT ORX Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT ORX Log";
        Todo: List of [Text];
        Out: Text;
        Without9999: Boolean;

    local procedure Arrange(Count: Integer; Pos: Integer; Initial: Text; Steps: Text)
    begin
        Log.Start(Count, not Without9999, Pos, Initial);
        Without9999 := false;
        Todo := Steps.Split(';');
        Out := '';
    end;

    local procedure Check(Expected: Text)
    begin
        Assert.AreEqual(Expected, Out + ' ' + Log.Get(), 'values and reads');
    end;

    // the List that is not modal
    local procedure ListCell(Count: Integer; Pos: Integer; Initial: Text; Steps: Text; Expected: Text)
    var
        P: TestPage "LT ORX List";
        S: Text;
        No: Integer;
    begin
        Arrange(Count, Pos, Initial, Steps);
        P.OpenEdit();
        Out := P.NoCtl.Value();
        foreach S in Todo do begin
            Log.Add('|' + CopyStr(S, 1, 1));
            case CopyStr(S, 1, 1) of
                'G':
                    begin
                        Evaluate(No, CopyStr(S, 2));
                        P.GoToKey(No);
                    end;
                'F':
                    begin
                        Log.SetExpr(CopyStr(S, 2));
                        P.SelCtl.SetValue(1);
                    end;
                'A':
                    P.Look.Invoke();
            end;
            Log.Add('=');
            Out += '>' + P.NoCtl.Value();
        end;
        Log.Add('|X');
        P.Close();
        Check(Expected);
    end;

    // modal pages; every test adds row 9999 to the Count rows
    local procedure ModalList(Count: Integer; Pos: Integer; Steps: Text; Expected: Text)
    begin
        Arrange(Count, Pos, '', Steps);
        Page.RunModal(Page::"LT ORX List");
        Check(Expected);
    end;

    local procedure ModalListNoIns(Count: Integer; Pos: Integer; Steps: Text; Expected: Text)
    begin
        Arrange(Count, Pos, '', Steps);
        Page.RunModal(Page::"LT ORX ListNoIns");
        Check(Expected);
    end;

    local procedure SheetNoIns(Count: Integer; Pos: Integer; Initial: Text; Steps: Text; Expected: Text)
    begin
        Arrange(Count, Pos, Initial, Steps);
        Page.RunModal(Page::"LT ORX SheetNoIns");
        Check(Expected);
    end;

    local procedure Sheet(Count: Integer; Pos: Integer; Steps: Text; Expected: Text)
    begin
        Arrange(Count, Pos, '', Steps);
        Page.RunModal(Page::"LT ORX Sheet");
        Check(Expected);
    end;

    local procedure SheetCurr(Count: Integer; Pos: Integer; Steps: Text; Expected: Text)
    begin
        Arrange(Count, Pos, '', Steps);
        Page.RunModal(Page::"LT ORX SheetCurr");
        Check(Expected);
    end;

    [ModalPageHandler]
    procedure ListHandler(var P: TestPage "LT ORX List")
    var
        S: Text;
    begin
        Out := P.NoCtl.Value();
        foreach S in Todo do begin
            Log.Add('|' + CopyStr(S, 1, 1));
            if CopyStr(S, 1, 1) = 'F' then begin
                Log.SetExpr(CopyStr(S, 2));
                P.SelCtl.SetValue(1);
            end else
                P.Look.Invoke();
            Log.Add('=');
            Out += '>' + P.NoCtl.Value();
        end;
        Log.Add('|X');
    end;

    [ModalPageHandler]
    procedure ListNoInsHandler(var P: TestPage "LT ORX ListNoIns")
    var
        S: Text;
    begin
        Out := P.NoCtl.Value();
        foreach S in Todo do begin
            Log.Add('|' + CopyStr(S, 1, 1));
            if CopyStr(S, 1, 1) = 'F' then begin
                Log.SetExpr(CopyStr(S, 2));
                P.SelCtl.SetValue(1);
            end else
                P.Look.Invoke();
            Log.Add('=');
            Out += '>' + P.NoCtl.Value();
        end;
        Log.Add('|X');
    end;

    [ModalPageHandler]
    procedure SheetNoInsHandler(var P: TestPage "LT ORX SheetNoIns")
    var
        S: Text;
    begin
        Out := P.NoCtl.Value();
        foreach S in Todo do begin
            Log.Add('|' + CopyStr(S, 1, 1));
            if CopyStr(S, 1, 1) = 'F' then begin
                Log.SetExpr(CopyStr(S, 2));
                P.SelCtl.SetValue(1);
            end else
                P.Look.Invoke();
            Log.Add('=');
            Out += '>' + P.NoCtl.Value();
        end;
        Log.Add('|X');
    end;

    [ModalPageHandler]
    procedure SheetHandler(var P: TestPage "LT ORX Sheet")
    var
        S: Text;
    begin
        Out := P.NoCtl.Value();
        foreach S in Todo do begin
            Log.Add('|' + CopyStr(S, 1, 1));
            if CopyStr(S, 1, 1) = 'F' then begin
                Log.SetExpr(CopyStr(S, 2));
                P.SelCtl.SetValue(1);
            end else
                P.Look.Invoke();
            Log.Add('=');
            Out += '>' + P.NoCtl.Value();
        end;
        Log.Add('|X');
    end;

    [ModalPageHandler]
    procedure SheetCurrHandler(var P: TestPage "LT ORX SheetCurr")
    var
        S: Text;
    begin
        Out := P.NoCtl.Value();
        foreach S in Todo do begin
            Log.Add('|' + CopyStr(S, 1, 1));
            if CopyStr(S, 1, 1) = 'F' then begin
                Log.SetExpr(CopyStr(S, 2));
                P.SelCtl.SetValue(1);
            end else
                P.Look.Invoke();
            Log.Add('=');
            Out += '>' + P.NoCtl.Value();
        end;
        Log.Add('|X');
    end;

    [Test]
    procedure FirstRow_Above19After0()
    begin
        ListCell(20, 20, '20..', 'F<>9999;A;A', '20>20>20>20 O;R20;R9999;R20;|F;V20;v20;R20-1;=;|A;R20;R20;A20[<>9999];R20;R20-1;=;|A;R20;R20;A20[<>9999];R20;R20-1;=;|X;R20;');
    end;

    [Test]
    procedure FirstRow_Above20After0()
    begin
        ListCell(21, 21, '21..', 'F<>9999;A;A', '21>21>21>21 O;R21;R9999;R21;|F;V21;v21;R21-1;=;|A;R21;R21;A21[<>9999];R21;R21-1;=;|A;R21;R21;A21[<>9999];R21;R21-1;=;|X;R21;');
    end;

    [Test]
    procedure FirstRow_Above41After0()
    begin
        ListCell(42, 42, '42..', 'F<>9999;A;A', '42>42>42>42 O;R42;R9999;R42;|F;V42;v42;R42-22;R42;R22-2;=;|A;R42;R42;A42[<>9999];R42;R42-22;R42;R22-2;R42;R2-1;=;|A;R42;R42;A42[<>9999];R42;R42-22;R42;R22-2;R42;R2-1;=;|X;R42;');
    end;

    [Test]
    procedure FirstRow_Above41After1()
    begin
        ListCell(43, 42, '42..', 'F<>9999;A;A', '42>42>42>42 O;R42-43;R9999;R42;|F;V42;v42;R42-43;R42-22;R42;R22-2;=;|A;R42;R42;A42[<>9999];R42;R42-43;R42-22;R42;R22-2;R42;R2-1;=;|A;R42;R42;A42[<>9999];R42;R42-43;R42-22;R42;R22-2;R42;R2-1;=;|X;R42;');
    end;

    [Test]
    procedure FirstRow_Above41After3()
    begin
        ListCell(45, 42, '42..', 'F<>9999;A;A', '42>42>42>42 O;R42-45;R9999;R42;|F;V42;v42;R42-45;R42-22;R42;R22-2;=;|A;R42;R42;A42[<>9999];R42;R42-45;R42-22;R42;R22-2;R42;R2-1;=;|A;R42;R42;A42[<>9999];R42;R42-45;R42-22;R42;R22-2;R42;R2-1;=;|X;R42;');
    end;

    [Test]
    procedure FirstRow_Above41After4()
    begin
        ListCell(46, 42, '42..', 'F<>9999;A;A', '42>42>42>42 O;R42-46;R9999;R42;|F;V42;v42;R42-46;R42-22;=;|A;R42;R42;A42[<>9999];R42;R42-46;R42-22;R42;R22-1;=;|A;R42;R42;A42[<>9999];R42;R42-46;R42-22;R42;R22-1;=;|X;R42;');
    end;

    [Test]
    procedure FirstRow_Above61After4()
    begin
        ListCell(66, 62, '62..', 'F<>9999;A;A', '62>62>62>62 O;R62-66;R9999;R62;|F;V62;v62;R62-66;R62-42;=;|A;R62;R62;A62[<>9999];R62;R62-66;R62-42;R62;R42-2;=;|A;R62;R62;A62[<>9999];R62;R62-66;R62-42;R62;R42-2;=;|X;R62;');
    end;

    [Test]
    [HandlerFunctions('SheetNoInsHandler')]
    procedure FirstRowNoInsert_Above61After3()
    begin
        SheetNoIns(65, 62, '62..', 'F<>9999;A;A', '62>62>62>62 O;R62-65;R9999;R62;|F;V62;v62;R62-65;R62-42;=;|A;R62;R62;A62[<>9999];R62;R62-65;R62-42;=;|A;R62;R62;A62[<>9999];R62;R62-65;R62-42;=;|X;R62;');
    end;

    [Test]
    procedure FirstRowLastNotRead_Above41After0()
    var
        P: TestPage "LT ORX List";
    begin
        // 72 rows and no 9999; the filter ends the view at the row the page stands on
        Log.Start(72, false, 42, '42..');
        P.OpenEdit();
        Out := P.NoCtl.Value();
        Log.Add('|F');
        Log.SetExpr('..42');
        P.SelCtl.SetValue(1);
        Log.Add('=');
        Out += '>' + P.NoCtl.Value();
        Log.Add('|A');
        P.Look.Invoke();
        Log.Add('=');
        Out += '>' + P.NoCtl.Value();
        Log.Add('|A');
        P.Look.Invoke();
        Log.Add('=');
        Out += '>' + P.NoCtl.Value();
        Log.Add('|X');
        P.Close();
        Check('42>42>42>42 O;R42-61;R42;|F;V42;v42;R42-22;=;|A;R42;R42;A42[..42];R42;R42-22;R42;R22-2;R42;R2-1;=;|A;R42;R42;A42[..42];R42;R42-22;R42;R22-2;R42;R2-1;=;|X;R42;');
    end;

    [Test]
    procedure Stood16_Above41After0()
    begin
        ListCell(42, 42, '26..', 'F<>9999;A;A', '42>42>42>42 O;R42;R9999;R42-26;|F;R42;V42;v42;R42-22;R42;R22-2;=;|A;R42;R42;A42[<>9999];R42;R42-22;R42;R22-2;=;|A;R42;R42;A42[<>9999];R42;R42-22;R42;R22-2;=;|X;R42;');
    end;

    [Test]
    procedure Stood17_Above41After0()
    begin
        ListCell(42, 42, '25..', 'F<>9999;A;A', '42>42>42>42 O;R42;R9999;R42-25;|F;R42;V42;v42;R42-22;R42;R22-2;R42;R2-1;=;|A;R42;R42;A42[<>9999];R42;R42-22;R42;R22-2;R42;R2-1;=;|A;R42;R42;A42[<>9999];R42;R42-22;R42;R22-2;R42;R2-1;=;|X;R42;');
    end;

    [Test]
    procedure Stood17_Above41After1()
    begin
        ListCell(43, 42, '25..', 'F<>9999;A;A', '42>42>42>42 O;R42-43;R9999;R42-25;|F;R42;V42;v42;R42-43;R42-22;R42;R22-2;=;|A;R42;R42;A42[<>9999];R42;R42-43;R42-22;R42;R22-2;=;|A;R42;R42;A42[<>9999];R42;R42-43;R42-22;R42;R22-2;=;|X;R42;');
    end;

    [Test]
    procedure Stood18_Above41After1()
    begin
        ListCell(43, 42, '24..', 'F<>9999;A;A', '42>42>42>42 O;R42-43;R9999;R42-24;|F;R42;V42;v42;R42-43;R42-22;R42;R22-2;R42;R2-1;=;|A;R42;R42;A42[<>9999];R42;R42-43;R42-22;R42;R22-2;R42;R2-1;=;|A;R42;R42;A42[<>9999];R42;R42-43;R42-22;R42;R22-2;R42;R2-1;=;|X;R42;');
    end;

    [Test]
    procedure Stood18_Above41After3()
    begin
        ListCell(45, 42, '24..', 'F<>9999;A;A', '42>42>42>42 O;R42-45;R9999;R42-24;|F;R42;V42;v42;R42-45;R42-22;R42;R22-2;=;|A;R42;R42;A42[<>9999];R42;R42-45;R42-22;R42;R22-2;=;|A;R42;R42;A42[<>9999];R42;R42-45;R42-22;R42;R22-2;=;|X;R42;');
    end;

    [Test]
    procedure GoTo60_LastNotRead()
    begin
        ListCell(100, 0, '', 'G60;F<>9999;A', '1>60>60>60 O;R1-20;R1;|G;R19-40;R39-60;R59-80;=;|F;R60;V60;v60;R60-79;R60-40;=;|A;R60;R60;A60[<>9999];R60;R60-79;R60-40;=;|X;R60;');
    end;

    [Test]
    procedure GoTo95Then40_LastNotRead()
    begin
        ListCell(100, 0, '', 'G95;G40;F<>9999;A', '1>95>40>40>40 O;R1-20;R1;|G;R19-40;R39-60;R59-80;R79-100;=;|G;=;|F;R40;V40;v40;R40-59;R40-20;=;|A;R40;R40;A40[<>9999];R40;R40-59;R40-20;=;|X;R40;');
    end;

    [Test]
    procedure GoTo30Then60Then90_LastNotRead()
    begin
        ListCell(100, 0, '', 'G30;G60;G90;F<>9999;A', '1>30>60>90>90>90 O;R1-20;R1;|G;R19-40;=;|G;R39-60;R59-80;=;|G;R79-100;=;|F;R90;V90;v90;R90-100;R90-70;=;|A;R90;R90;A90[<>9999];R90;R90-100;R90-70;R90;R70-30;=;|X;R90;');
    end;

    [Test]
    procedure GoTo100_LastRead()
    begin
        ListCell(100, 0, '', 'G100;F<>9999;A', '1>100>100>100 O;R1-20;R1;|G;R19-40;R39-60;R59-80;R79-100;R99-100;R9999;=;|F;R100;V100;v100;R100-80;R100;R80-60;R100;R60-40;=;|A;R100;R100;A100[<>9999];R100;R100-80;R100;R80-60;R100;R60-40;=;|X;R100;');
    end;

    [Test]
    procedure GoTo100Then60_LastRead()
    begin
        ListCell(100, 0, '', 'G100;G60;F<>9999;A', '1>100>60>60>60 O;R1-20;R1;|G;R19-40;R39-60;R59-80;R79-100;R99-100;R9999;=;|G;=;|F;R60;V60;v60;R60-79;R60-40;R60;R40-1;=;|A;R60;R60;A60[<>9999];R60;R60-79;R60-40;R60;R40-1;=;|X;R60;');
    end;

    [Test]
    procedure GoTo100Then5_LastReadLoadsDown()
    begin
        ListCell(100, 0, '', 'G100;G5;F<>9999;A', '1>100>5>5>5 O;R1-20;R1;|G;R19-40;R39-60;R59-80;R79-100;R99-100;R9999;=;|G;=;|F;R5;V5;v5;R5-24;R5-1;R5;R24-44;=;|A;R5;R5;A5[<>9999];R5;R5-24;R5-1;R5;R24-44;=;|X;R5;');
    end;

    [Test]
    procedure Down_Above5After19()
    begin
        ListCell(25, 6, '..6', 'F<>9999;A;A', '6>6>6>6 O;R6-1;|F;R6;V6;v6;R6-25;R6-1;=;|A;R6;R6;A6[<>9999];R6;R6-25;R6-1;=;|A;R6;R6;A6[<>9999];R6;R6-25;R6-1;=;|X;R6;');
    end;

    [Test]
    procedure Down_Above5After20()
    begin
        ListCell(26, 6, '..6', 'F<>9999;A;A', '6>6>6>6 O;R6-1;|F;R6;V6;v6;R6-25;R6-1;R6;R25-26;=;|A;R6;R6;A6[<>9999];R6;R6-25;R6-1;R6;R25-26;=;|A;R6;R6;A6[<>9999];R6;R6-25;R6-1;R6;R25-26;=;|X;R6;');
    end;

    [Test]
    procedure Down_Above6After20()
    begin
        ListCell(27, 7, '..7', 'F<>9999;A;A', '7>7>7>7 O;R7-1;|F;R7;V7;v7;R7-26;R7-1;=;|A;R7;R7;A7[<>9999];R7;R7-26;R7-1;=;|A;R7;R7;A7[<>9999];R7;R7-26;R7-1;=;|X;R7;');
    end;

    [Test]
    procedure Down_Above10After20()
    begin
        ListCell(31, 11, '..11', 'F<>9999;A;A', '11>11>11>11 O;R11-1;|F;R11;V11;v11;R11-30;R11-1;=;|A;R11;R11;A11[<>9999];R11;R11-30;R11-1;=;|A;R11;R11;A11[<>9999];R11;R11-30;R11-1;=;|X;R11;');
    end;

    [Test]
    procedure Down_Above5After40Stood3()
    begin
        ListCell(46, 6, '..9', 'F<>9999;A;A', '6>6>6>6 O;R6-9;R6-1;|F;R6;V6;v6;R6-25;R6-1;R6;R25-45;=;|A;R6;R6;A6[<>9999];R6;R6-25;R6-1;R6;R25-45;=;|A;R6;R6;A6[<>9999];R6;R6-25;R6-1;R6;R25-45;=;|X;R6;');
    end;

    [Test]
    [HandlerFunctions('ListHandler')]
    procedure Close_ModalList2()
    begin
        ModalList(2, 2, 'F<>9999', '2>2 O;R2;R9999;R2-1;|F;R2;V2;v2;R2-1;=;|X;R2;');
    end;

    [Test]
    [HandlerFunctions('ListNoInsHandler')]
    procedure Close_NoInsertList2()
    begin
        ModalListNoIns(2, 2, 'F<>9999', '2>2 O;R2;R9999;R2-1;|F;R2;V2;v2;R2-1;=;|X;R2;');
    end;

    [Test]
    [HandlerFunctions('SheetHandler')]
    procedure Close_Worksheet2()
    begin
        Sheet(2, 2, 'F<>9999', '2>2 O;R2;R9999;R2-1;|F;R2;V2;v2;R2-1;=;|X;R2;');
    end;

    [Test]
    [HandlerFunctions('SheetHandler')]
    procedure Close_Worksheet2ShownFirst_NoRead()
    begin
        Sheet(2, 1, 'F<>9999', '1>1 O;R1-2;R9999;R1;|F;V1;v1;R1-2;R1;=;|X;');
    end;

    [Test]
    [HandlerFunctions('SheetHandler')]
    procedure Close_Worksheet2AfterAction()
    begin
        Sheet(2, 2, 'F<>9999;A', '2>2>2 O;R2;R9999;R2-1;|F;R2;V2;v2;R2-1;=;|A;R2;R2;A2[<>9999];R2;R2-1;=;|X;R2;');
    end;

    [Test]
    [HandlerFunctions('ListHandler')]
    procedure Close_ModalList14()
    begin
        ModalList(14, 8, 'F<>9999', '8>8 O;R8-14;R9999;R8-1;|F;R8;V8;v8;R8-14;R8-1;=;|X;R8;');
    end;

    [Test]
    [HandlerFunctions('ListNoInsHandler')]
    procedure Close_NoInsertList14()
    begin
        ModalListNoIns(14, 14, 'F<>9999', '14>14 O;R14;R9999;R14-1;|F;R14;V14;v14;R14-1;=;|X;R14;');
    end;

    [Test]
    [HandlerFunctions('SheetNoInsHandler')]
    procedure Close_NoInsertWorksheet14()
    begin
        SheetNoIns(14, 8, '', 'F<>9999', '8>8 O;R8-14;R9999;R8-1;|F;R8;V8;v8;R8-14;R8-1;=;|X;R8;');
    end;

    [Test]
    [HandlerFunctions('SheetHandler')]
    procedure Close_Worksheet60()
    begin
        Sheet(60, 60, 'F<>9999', '60>60 O;R60;R9999;R60-40;|F;R60;V60;v60;R60-40;R60;R40-20;R60;R20-1;=;|X;R60;');
    end;

    [Test]
    [HandlerFunctions('ListHandler')]
    procedure Close_ModalList60()
    begin
        ModalList(60, 31, 'F<>9999', '31>31 O;R31-50;R31-11;|F;R31;V31;v31;R31-50;R31-11;=;|X;R31;');
    end;

    [Test]
    [HandlerFunctions('SheetCurrHandler')]
    procedure CurrRecord_Above1After6()
    begin
        SheetCurr(8, 2, 'F<>9999', '2>2 O;R2-8;R9999;R2-1;R2;R2;C2;|F;V2;v2;R2-8;R2-1;R2;R2;C2;=;|X;');
    end;

    [Test]
    [HandlerFunctions('SheetNoInsHandler')]
    procedure NoCurrRecord_Above1After6()
    begin
        SheetNoIns(8, 2, '', 'F<>9999', '2>2 O;R2-8;R9999;R2-1;|F;R2;V2;v2;R2-8;R2-1;=;|X;R2;');
    end;

    [Test]
    [HandlerFunctions('SheetCurrHandler')]
    procedure CurrRecord_OneRowLoadAfterAction()
    begin
        SheetCurr(41, 41, 'F<>9999;A', '41>41>41 O;R41;R9999;R41-21;R41;R41;C41;|F;V41;v41;R41-21;R41;R21-1;R41;R1;R41;C41;=;|A;R41;A41[<>9999];R41;R41-21;R41;R21-1;R41;R1;R41;C41;=;|X;');
    end;

    [Test]
    [HandlerFunctions('SheetCurrHandler')]
    procedure CurrRecord_OneRowViewAfterAction()
    begin
        SheetCurr(1, 1, 'F<>9999;A', '1>1>1 O;R1;R9999;R1;R1;C1;|F;V1;v1;R1;R1;C1;=;|A;R1;A1[<>9999];R1;R1;R1;C1;=;|X;');
    end;

    // GoToKey to a row with 59 or 39 rows above it (the last one: 4), and the filter drops that row.
    [Test]
    procedure GoTo60_RowDropped_LastNotRead()
    begin
        ListCell(100, 0, '', 'G60;F<>9999&<>60;A', '1>60>61>61 O;R1-20;R1;|G;R19-40;R39-60;R59-80;=;|F;R60;V60;v60;R61-80;R61;R59-40;=;|A;R61;R61;A61[<>9999&<>60];R61;R61-80;R61;R59-40;=;|X;R61;');
    end;

    [Test]
    procedure GoTo95Then40_RowDropped_LastNotRead()
    begin
        ListCell(100, 0, '', 'G95;G40;F<>9999&<>40;A', '1>95>40>41>41 O;R1-20;R1;|G;R19-40;R39-60;R59-80;R79-100;=;|G;=;|F;R40;V40;v40;R41-60;R41;R39-20;=;|A;R41;R41;A41[<>9999&<>40];R41;R41-60;R41;R39-20;=;|X;R41;');
    end;

    [Test]
    procedure GoTo100Then60_RowDropped_LastRead()
    begin
        ListCell(100, 0, '', 'G100;G60;F<>9999&<>60;A', '1>100>60>61>61 O;R1-20;R1;|G;R19-40;R39-60;R59-80;R79-100;R99-100;R9999;=;|G;=;|F;R60;V60;v60;R61-80;R61;R59-40;R61;R40-1;=;|A;R61;R61;A61[<>9999&<>60];R61;R61-80;R61;R59-40;R61;R40-1;=;|X;R61;');
    end;

    [Test]
    procedure GoTo100Then5_RowDropped_LastReadLoadsDown()
    begin
        ListCell(100, 0, '', 'G100;G5;F<>9999&<>5;A', '1>100>5>6>6 O;R1-20;R1;|G;R19-40;R39-60;R59-80;R79-100;R99-100;R9999;=;|G;=;|F;R5;V5;v5;R6-25;R6;R4-1;R6;R25-45;=;|A;R6;R6;A6[<>9999&<>5];R6;R6-25;R6;R4-1;R6;R25-45;=;|X;R6;');
    end;

    [Test]
    [HandlerFunctions('SheetNoInsHandler')]
    procedure Close_NoInsertWorksheet2()
    begin
        SheetNoIns(2, 2, '', 'F<>9999', '2>2 O;R2;R9999;R2-1;|F;R2;V2;v2;R2-1;=;|X;R2;');
    end;

    [Test]
    [HandlerFunctions('SheetNoInsHandler')]
    procedure Close_NoInsertWorksheet2ShownFirst_NoRead()
    begin
        SheetNoIns(2, 1, '', 'F<>9999', '1>1 O;R1-2;R9999;R1;|F;V1;v1;R1-2;R1;=;|X;');
    end;

    // Rows 1..Count without row 9999; GoToKey, then the filter drops the row or keeps the view at its bound.
    [Test]
    procedure RowDropped_GoTo45()
    begin
        Without9999 := true;
        ListCell(60, 0, '', 'G45;F<>45;A', '1>45>46>46 O;R1-20;R1;|G;R19-40;R39-60;=;|F;R45;V45;v45;R46-60;R46;R44-25;=;|A;R46;R46;A46[<>45];R46;R46-60;R46;R44-25;R46;R25-1;=;|X;R46;');
    end;

    [Test]
    procedure OpenedFiltered_RowDropped_ShortRest()
    begin
        Without9999 := true;
        ListCell(60, 0, '..40', 'G35;F..34;A', '1>35>34>34 O;R1-20;R1;|G;R19-40;=;|F;R35;V35;v35;R34-14;=;|A;R34;R34;A34[..34];R34;R34-14;R34;R14-1;=;|X;R34;');
    end;

    [Test]
    procedure OpenedFiltered_AtTheBound()
    begin
        Without9999 := true;
        ListCell(80, 0, '..60', 'G30;F..29;A', '1>30>29>29 O;R1-20;R1;|G;R19-40;=;|F;R30;V30;v30;R29-9;=;|A;R29;R29;A29[..29];R29;R29-9;R29;R9-1;=;|X;R29;');
    end;

    [Test]
    procedure OpenedFilteredNewRecord_AtTheBound()
    var
        P: TestPage "LT ORX ListNew";
    begin
        Without9999 := true;
        Arrange(80, 0, '..60', '');
        P.OpenEdit();
        Out := P.NoCtl.Value();
        Log.Add('|G');
        P.GoToKey(30);
        Log.Add('=');
        Out += '>' + P.NoCtl.Value();
        Log.Add('|F');
        Log.SetExpr('..29');
        P.SelCtl.SetValue(1);
        Log.Add('=');
        Out += '>' + P.NoCtl.Value();
        Log.Add('|A');
        P.Look.Invoke();
        Log.Add('=');
        Out += '>' + P.NoCtl.Value();
        Log.Add('|X');
        P.Close();
        Check('1>30>29>29 O;R1-20;R1;|G;R19-40;=;|F;R30;V30;v30;R29-9;=;|A;R29;R29;A29[..29];R29;R29-9;R29;R9-1;=;|X;R29;');
    end;

    // Opened on ViewCount rows; the filter's OnValidate inserts row InsertNo (0 = none) and removes the filter, and 60
    // more rows follow. The down load after the shown row's loads tells that the page had read the end of its view.
    local procedure ListInsertCell(ViewCount: Integer; InsertNo: Integer; Expected: Text)
    var
        P: TestPage "LT ORX ListInsert";
    begin
        Log.StartSplit(ViewCount, InsertNo, 1);
        P.OpenEdit();
        Out := P.NoCtl.Value();
        Log.Add('|F');
        P.SelCtl.SetValue(1);
        Log.Add('=');
        Out += '>' + P.NoCtl.Value();
        Log.Add('|A');
        P.Look.Invoke();
        Log.Add('=');
        Out += '>' + P.NoCtl.Value();
        Log.Add('|X');
        P.Close();
        Check(Expected);
    end;

    [Test]
    procedure Opened20_FilterRemoved_NoInsert()
    begin
        ListInsertCell(20, 0, '11>11>11 O;R11-30;R11;|F;V11;v11;R11-30;R11;R30;R101-120;=;|A;R11;R11;A11;R11;R11-30;R11;R30;R101-120;=;|X;R11;');
    end;

    [Test]
    procedure Opened20_FilterRemoved_InsertAfterView()
    begin
        ListInsertCell(20, 50, '11>11>11 O;R11-30;R11;|F;V11;v11;R11-30;R11;R30;R50;R101-119;=;|A;R11;R11;A11;R11;R11-30;R11;R30;R50;R101-119;=;|X;R11;');
    end;

    [Test]
    procedure Opened20_FilterRemoved_InsertAtTableEnd()
    begin
        ListInsertCell(20, 999, '11>11>11 O;R11-30;R11;|F;V11;v11;R11-30;R11;R30;R101-120;=;|A;R11;R11;A11;R11;R11-30;R11;R30;R101-120;=;|X;R11;');
    end;

    [Test]
    procedure Opened20_FilterRemoved_InsertBeforeFirst()
    begin
        ListInsertCell(20, 5, '11>11>11 O;R11-30;R11;|F;V11;v11;R11-30;R11;R5;R11;R30;R101-120;=;|A;R11;R11;A11;R11;R11-30;R11;R5;R11;R30;R101-120;=;|X;R11;');
    end;

    [Test]
    procedure Opened21_FilterRemoved_NoInsert_NoDownLoad()
    begin
        ListInsertCell(21, 0, '11>11>11 O;R11-30;R11;|F;V11;v11;R11-30;R11;=;|A;R11;A11;R11;R11-30;R11;=;|X;');
    end;
}
