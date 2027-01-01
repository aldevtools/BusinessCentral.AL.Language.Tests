// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures used: LTORWObjects.al
// Probe: the expected texts are what a local BC 28.5 did with the same code; the other BC versions are checked by the corpus CI matrix.
// Facts: a header control sets a filter and calls CurrPage.Update(false); the page had no filter before and no value of
//   it is changed. The row the page stands on stays in the view, or leaves it to rows after it, to rows before it, to
//   rows on both sides, or to none. Modal Worksheet (temporary table, InsertAllowed = false) and List (database table).
// Method names: `<page>_<filter>_<where the rows of the view are><rows>`. W = modal Worksheet, B = the same with an
//   empty Blob field, C = with a filled one, L = List. d = Document No., t = date, dt and td = both, in that order.
//   M1, M2, M3 = OnOpenPage assigns CurrPage.Editable true, a function result, false. P = Editable(true) on the variable.
// Each text: `o=` open, `s<n>=` the header value n, `a=` the action; each part is `<triggers>|<Line No.>/<Document No.>`.
//   `V2x3` = start of OnValidate with Rec on line 2 and xRec on line 3, `v` = its end, `see=` the rows a copy of Rec
//   finds in the action, `sel=` the rows CurrPage.SetSelectionFilter gives.
// Not measured: matching rows that are not next to each other in the key, CurrPage.Update() with a save,
//   OnNewRecord and OnAfterGetCurrRecord on these pages.
// BC versions: 27 - 29

codeunit 79678 "LT ORW Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT ORW Log";
        HResult: Text;
        HFilter: Integer;
        HRead: Boolean;
        DKept3Txt: Label 'o=O;R2-3;R2;R1;|2/D2 s1=R2;V2x2;v2x2;R2;|2/D2 a=R2;A2x2;see=2,;sel=2,;R2;R2;|2/D2', Locked = true;
        DNext3Txt: Label 'o=O;R1-3;R1;|1/D1 s1=V1x1;v1x1;R2;|2/D2 a=R2;A2x2;see=2,;sel=2,;R2;R2;|2/D2', Locked = true;
        DPrev3Txt: Label 'o=O;R3;R2;R1;|3/D3 s1=R3;V3x3;v3x3;R2;|2/D2 a=R2;A2x2;see=2,;sel=2,;R2;R2;|2/D2', Locked = true;
        DEmpty3Txt: Label 'o=O;R2-3;R2;R1;|2/D2 s3=R2;V2x2;v2x2;|/ a=A0x0;see=;sel=;|/', Locked = true;
        TKept3Txt: Label 'o=O;R2-3;R2;R1;|2/D2 s2=R2;V2x2;v2x2;R2;|2/D2 a=R2;A2x2;see=2,;sel=2,;R2;R2;|2/D2', Locked = true;
        TNext3Txt: Label 'o=O;R1-3;R1;|1/D1 s2=V1x1;v1x1;R2;|2/D2 a=R2;A2x2;see=2,;sel=2,;R2;R2;|2/D2', Locked = true;
        TPrev3Txt: Label 'o=O;R3;R2;R1;|3/D3 s2=R3;V3x3;v3x3;R2;|2/D2 a=R2;A2x2;see=2,;sel=2,;R2;R2;|2/D2', Locked = true;
        TEmpty3Txt: Label 'o=O;R2-3;R2;R1;|2/D2 s4=R2;V2x2;v2x2;|/ a=A0x0;see=;sel=;|/', Locked = true;
        DKept21Txt: Label 'o=O;R11-21;R11;R10;R9;R8;R7;R6;R5;R4;R3;R2;R1;|11/D2 s1=R11;V11x11;v11x11;R11-14;R11;R10;R9;R8;|11/D2 a=R11;R11;A11x11;see=8,9,10,11,12,13,14,;sel=11,;R11;R11-14;R11;R10;R9;R8;|11/D2', Locked = true;
        DNext21Txt: Label 'o=O;R4-21;R4;R3;R2;R1;|4/D1 s1=R4;V4x4;v4x4;R8-14;R8;|8/D2 a=R8;A8x8;see=8,9,10,11,12,13,14,;sel=8,;R8;R8-14;R8;|8/D2', Locked = true;
        DPrev21Txt: Label 'o=O;R18-21;R18;R17;R16;R15;R14;R13;R12;R11;R10;R9;R8;R7;R6;R5;R4;R3;R2;R1;|18/D3 s1=R18;V18x18;v18x18;R14;R13;R12;R11;R10;R9;R8;|14/D2 a=R14;R14;A14x14;see=8,9,10,11,12,13,14,;sel=14,;R14;R14;R13;R12;R11;R10;R9;R8;|14/D2', Locked = true;
        DEmpty21Txt: Label 'o=O;R11-21;R11;R10;R9;R8;R7;R6;R5;R4;R3;R2;R1;|11/D2 s3=R11;V11x11;v11x11;|/ a=A0x0;see=;sel=;|/', Locked = true;
        TKept21Txt: Label 'o=O;R11-21;R11;R10;R9;R8;R7;R6;R5;R4;R3;R2;R1;|11/D2 s2=R11;V11x11;v11x11;R11-14;R11;R10;R9;R8;|11/D2 a=R11;R11;A11x11;see=8,9,10,11,12,13,14,;sel=11,;R11;R11-14;R11;R10;R9;R8;|11/D2', Locked = true;
        TNext21Txt: Label 'o=O;R4-21;R4;R3;R2;R1;|4/D1 s2=R4;V4x4;v4x4;R8-14;R8;|8/D2 a=R8;A8x8;see=8,9,10,11,12,13,14,;sel=8,;R8;R8-14;R8;|8/D2', Locked = true;
        TPrev21Txt: Label 'o=O;R18-21;R18;R17;R16;R15;R14;R13;R12;R11;R10;R9;R8;R7;R6;R5;R4;R3;R2;R1;|18/D3 s2=R18;V18x18;v18x18;R14;R13;R12;R11;R10;R9;R8;|14/D2 a=R14;R14;A14x14;see=8,9,10,11,12,13,14,;sel=14,;R14;R14;R13;R12;R11;R10;R9;R8;|14/D2', Locked = true;
        TEmpty21Txt: Label 'o=O;R11-21;R11;R10;R9;R8;R7;R6;R5;R4;R3;R2;R1;|11/D2 s4=R11;V11x11;v11x11;|/ a=A0x0;see=;sel=;|/', Locked = true;
        BothSides3Txt: Label 'o=O;R2-3;R2;R1;|2/D2 s2=R2;V2x2;v2x2;R3;R1;|3/D3 a=R3;R3;A3x3;see=1,3,;sel=3,;R3;R3;R1;|3/D3', Locked = true;
        BothSides21Txt: Label 'o=O;R11-21;R11;R10;R9;R8;R7;R6;R5;R4;R3;R2;R1;|11/D2 s2=R11;V11x11;v11x11;R15-21;R15;R7;R6;R5;R4;R3;R2;R1;|15/D3 a=R15;R15;A15x15;see=1,2,3,4,5,6,7,15,16,17,18,19,20,21,;sel=15,;R15;R15-21;R15;R7;R6;R5;R4;R3;R2;R1;|15/D3', Locked = true;
        DtKept5Txt: Label 'o=O;R3-5;R3;R2;R1;|3/D2 s1=R3;V3x3;v3x3;R3-4;R3;R2;|3/D2 s2=R3;V3x3;v3x3;R3-4;R3;|3/D2 a=R3;A3x3;see=3,4,;sel=3,;R3;R3-4;R3;|3/D2', Locked = true;
        DtNext5Txt: Label 'o=O;R3-5;R3;R2;R1;|3/D2 s1=R3;V3x3;v3x3;R3-4;R3;R2;|3/D2 s2=R3;V3x3;v3x3;R4;|4/D2 a=R4;A4x4;see=4,;sel=4,;R4;R4;|4/D2', Locked = true;
        DtPrev5Txt: Label 'o=O;R3-5;R3;R2;R1;|3/D2 s1=R3;V3x3;v3x3;R3-4;R3;R2;|3/D2 s2=R3;V3x3;v3x3;R2;|2/D2 a=R2;A2x2;see=2,;sel=2,;R2;R2;|2/D2', Locked = true;
        DtEmpty5Txt: Label 'o=O;R3-5;R3;R2;R1;|3/D2 s1=R3;V3x3;v3x3;R3-4;R3;R2;|3/D2 s4=R3;V3x3;v3x3;|/ a=A0x0;see=;sel=;|/', Locked = true;
        DtKept21Txt: Label 'o=O;R11-21;R11;R10;R9;R8;R7;R6;R5;R4;R3;R2;R1;|11/D2 s1=R11;V11x11;v11x11;R11-14;R11;R10;R9;R8;|11/D2 s2=R11;V11x11;v11x11;R11-14;R11;|11/D2 a=R11;A11x11;see=11,12,13,14,;sel=11,;R11;R11-14;R11;|11/D2', Locked = true;
        DtNext21Txt: Label 'o=O;R11-21;R11;R10;R9;R8;R7;R6;R5;R4;R3;R2;R1;|11/D2 s1=R11;V11x11;v11x11;R11-14;R11;R10;R9;R8;|11/D2 s2=R11;V11x11;v11x11;R14;|14/D2 a=R14;A14x14;see=14,;sel=14,;R14;R14;|14/D2', Locked = true;
        DtPrev21Txt: Label 'o=O;R11-21;R11;R10;R9;R8;R7;R6;R5;R4;R3;R2;R1;|11/D2 s1=R11;V11x11;v11x11;R11-14;R11;R10;R9;R8;|11/D2 s2=R11;V11x11;v11x11;R8;|8/D2 a=R8;A8x8;see=8,;sel=8,;R8;R8;|8/D2', Locked = true;
        DtEmpty21Txt: Label 'o=O;R11-21;R11;R10;R9;R8;R7;R6;R5;R4;R3;R2;R1;|11/D2 s1=R11;V11x11;v11x11;R11-14;R11;R10;R9;R8;|11/D2 s4=R11;V11x11;v11x11;|/ a=A0x0;see=;sel=;|/', Locked = true;
        TdKept21Txt: Label 'o=O;R11-21;R11;R10;R9;R8;R7;R6;R5;R4;R3;R2;R1;|11/D2 s2=R11;V11x11;v11x11;R11-21;R11;R7;R6;R5;R4;R3;R2;R1;|11/D2 s1=R11;V11x11;v11x11;R11-14;R11;|11/D2 a=R11;A11x11;see=11,12,13,14,;sel=11,;R11;R11-14;R11;|11/D2', Locked = true;
        TdNext21Txt: Label 'o=O;R4-21;R4;R3;R2;R1;|4/D1 s2=R4;V4x4;v4x4;R4-7;R11-21;R4;R3;R2;R1;|4/D1 s1=R4;V4x4;v4x4;R11-14;R11;|11/D2 a=R11;A11x11;see=11,12,13,14,;sel=11,;R11;R11-14;R11;|11/D2', Locked = true;
        NoReadTxt: Label 'o=O;R1-3;R1; s1=V1x1;v1x1;R2;|2/D2 a=R2;A2x2;see=2,;sel=2,;R2;R2;|2/D2', Locked = true;
        LDKept3Txt: Label 'o=O;R1-3;R1;|2/D2 s1=R2;V2x2;v2x2;R2;|2/D2 a=R2;A2x2;see=2,;sel=2,;R2;R2;|2/D2', Locked = true;
        LDPrev3Txt: Label 'o=O;R1-3;R1;|3/D3 s1=R3;V3x3;v3x3;R2;|2/D2 a=R2;A2x2;see=2,;sel=2,;R2;R2;|2/D2', Locked = true;
        LDEmpty3Txt: Label 'o=O;R1-3;R1;|2/D2 s3=R2;V2x2;v2x2;|0/D9 a=A0x0;see=;sel=;|0/D9', Locked = true;
        LTKept3Txt: Label 'o=O;R1-3;R1;|2/D2 s2=R2;V2x2;v2x2;R2;|2/D2 a=R2;A2x2;see=2,;sel=2,;R2;R2;|2/D2', Locked = true;
        LTPrev3Txt: Label 'o=O;R1-3;R1;|3/D3 s2=R3;V3x3;v3x3;R2;|2/D2 a=R2;A2x2;see=2,;sel=2,;R2;R2;|2/D2', Locked = true;
        LTEmpty3Txt: Label 'o=O;R1-3;R1;|2/D2 s4=R2;V2x2;v2x2;|0/ a=A0x0;see=;sel=;|0/', Locked = true;
        LDKept21Txt: Label 'o=O;R1-20;R1;|11/D2 s1=R11;V11x11;v11x11;R11-14;R11;R10;R9;R8;|11/D2 a=R11;R11;A11x11;see=8,9,10,11,12,13,14,;sel=11,;R11;R11-14;R11;R10;R9;R8;|11/D2', Locked = true;
        LDNext21Txt: Label 'o=O;R1-20;R1;|4/D1 s1=R4;V4x4;v4x4;R8-14;R8;|8/D2 a=R8;A8x8;see=8,9,10,11,12,13,14,;sel=8,;R8;R8-14;R8;|8/D2', Locked = true;
        LDPrev21Txt: Label 'o=O;R1-20;R1;|18/D3 s1=R18;V18x18;v18x18;R14;R13;R12;R11;R10;R9;R8;|14/D2 a=R14;R14;A14x14;see=8,9,10,11,12,13,14,;sel=14,;R14;R14;R13;R12;R11;R10;R9;R8;|14/D2', Locked = true;
        LDEmpty21Txt: Label 'o=O;R1-20;R1;|11/D2 s3=R11;V11x11;v11x11;|0/D9 a=A0x0;see=;sel=;|0/D9', Locked = true;
        LTKept21Txt: Label 'o=O;R1-20;R1;|11/D2 s2=R11;V11x11;v11x11;R11-14;R11;R10;R9;R8;|11/D2 a=R11;R11;A11x11;see=8,9,10,11,12,13,14,;sel=11,;R11;R11-14;R11;R10;R9;R8;|11/D2', Locked = true;
        LTNext21Txt: Label 'o=O;R1-20;R1;|4/D1 s2=R4;V4x4;v4x4;R8-14;R8;|8/D2 a=R8;A8x8;see=8,9,10,11,12,13,14,;sel=8,;R8;R8-14;R8;|8/D2', Locked = true;
        LTPrev21Txt: Label 'o=O;R1-20;R1;|18/D3 s2=R18;V18x18;v18x18;R14;R13;R12;R11;R10;R9;R8;|14/D2 a=R14;R14;A14x14;see=8,9,10,11,12,13,14,;sel=14,;R14;R14;R13;R12;R11;R10;R9;R8;|14/D2', Locked = true;
        LTEmpty21Txt: Label 'o=O;R1-20;R1;|11/D2 s4=R11;V11x11;v11x11;|0/ a=A0x0;see=;sel=;|0/', Locked = true;
        LBothSides3Txt: Label 'o=O;R1-3;R1;|2/D2 s2=R2;V2x2;v2x2;R3;R1;|3/D3 a=R3;R3;A3x3;see=1,3,;sel=3,;R3;R3;R1;|3/D3', Locked = true;
        LBothSides21Txt: Label 'o=O;R1-20;R1;|11/D2 s2=R11;V11x11;v11x11;R15-21;R15;R7;R6;R5;R4;R3;R2;R1;|15/D3 a=R15;R15;A15x15;see=1,2,3,4,5,6,7,15,16,17,18,19,20,21,;sel=15,;R15;R15-21;R15;R7;R6;R5;R4;R3;R2;R1;|15/D3', Locked = true;

    // Pg: 1 Worksheet, 2 with an empty Blob, 3 with a filled Blob, 4 List.
    // Outc: the opened row is 1 in the view, 2 before it, 3 after it, 4 the view gets empty.
    // Flt: 1 Document No., 2 date, 12, 14, 21 = two values in that order. Dates: see DateOf.
    local procedure Run(Pg: Integer; Rows: Integer; Outc: Integer; Flt: Integer; Dates: Integer; Mode: Integer; Preset: Boolean; Read: Boolean; Expected: Text)
    var
        Low: Integer;
        Mid: Integer;
        Open: Integer;
    begin
        Low := Rows div 3;
        Mid := Rows div 3;
        if Rows = 5 then
            Mid := 3;
        case Outc of
            2:
                Open := (Low + 1) div 2;
            3:
                Open := Low + Mid + (Rows - Low - Mid + 1) div 2;
            else
                Open := Low + (Mid + 1) div 2;
        end;
        if (Outc = 4) and (Flt < 10) then
            Flt += 2;
        Log.SetMode(Mode);
        Log.Take();
        HFilter := Flt;
        HRead := Read;
        HResult := '';
        case Pg of
            1:
                RunSheet(Rows, Low, Mid, Open, Dates, Preset);
            2, 3:
                RunSheetB(Rows, Low, Mid, Open, Dates, Preset, Pg = 3);
            4:
                RunList(Rows, Low, Mid, Open, Dates);
        end;
        Log.SetMode(0);
        Assert.AreEqual(Expected, HResult, 'triggers and values of the open page, the filter and the action');
    end;

    // the key order: a third of the rows is D1, the next part D2, the rest D3 (5 rows: 1, 3, 1)
    local procedure DocOf(I: Integer; Low: Integer; Mid: Integer): Code[20]
    begin
        if I <= Low then
            exit('D1');
        if I <= Low + Mid then
            exit('D2');
        exit('D3');
    end;

    // the date filter keeps: Dates 1: the D2 rows. 2: the D1 and D3 rows. 3, 4, 5: the D1 and D3 rows and, in D2, the
    // middle row and those after it (3), the last row (4), the first row (5).
    local procedure DateOf(I: Integer; Low: Integer; Mid: Integer; Dates: Integer): Date
    var
        InD2: Boolean;
        Kept: Boolean;
    begin
        InD2 := DocOf(I, Low, Mid) = 'D2';
        case Dates of
            1:
                Kept := InD2;
            2:
                Kept := not InD2;
            3:
                Kept := (not InD2) or (I >= Low + (Mid + 1) div 2);
            4:
                Kept := (not InD2) or (I = Low + Mid);
            5:
                Kept := (not InD2) or (I = Low + 1);
        end;
        if Kept then
            exit(DMY2Date(1, 1, 2026));
        exit(DMY2Date(1, 2, 2026));
    end;

    local procedure RunSheet(Rows: Integer; Low: Integer; Mid: Integer; Open: Integer; Dates: Integer; Preset: Boolean)
    var
        TempLine: Record "LT ORW Line" temporary;
        Sheet: Page "LT ORW Sheet";
        I: Integer;
    begin
        for I := 1 to Rows do begin
            TempLine.Init();
            TempLine."Doc Type" := 1;
            TempLine."Document No." := DocOf(I, Low, Mid);
            TempLine."Line No." := I;
            TempLine."Rcpt Date" := DateOf(I, Low, Mid, Dates);
            TempLine.Insert();
        end;
        TempLine.Get(1, DocOf(Open, Low, Mid), Open);
        Sheet.Share(TempLine);
        if Preset then
            Sheet.Editable(true);
        Sheet.RunModal();
    end;

    local procedure RunSheetB(Rows: Integer; Low: Integer; Mid: Integer; Open: Integer; Dates: Integer; Preset: Boolean; Content: Boolean)
    var
        TempLine: Record "LT ORW LineB" temporary;
        Sheet: Page "LT ORW SheetB";
        Stream: OutStream;
        I: Integer;
    begin
        for I := 1 to Rows do begin
            TempLine.Init();
            TempLine."Doc Type" := 1;
            TempLine."Document No." := DocOf(I, Low, Mid);
            TempLine."Line No." := I;
            TempLine."Rcpt Date" := DateOf(I, Low, Mid, Dates);
            Clear(TempLine.Data);
            if Content then begin
                TempLine.Data.CreateOutStream(Stream);
                Stream.WriteText('row ' + Format(I));
            end;
            TempLine.Insert();
        end;
        TempLine.Get(1, DocOf(Open, Low, Mid), Open);
        Sheet.Share(TempLine);
        if Preset then
            Sheet.Editable(true);
        Sheet.RunModal();
    end;

    local procedure RunList(Rows: Integer; Low: Integer; Mid: Integer; Open: Integer; Dates: Integer)
    var
        Line: Record "LT ORW Line";
        ListPage: TestPage "LT ORW List";
        I: Integer;
    begin
        Line.DeleteAll();
        for I := 1 to Rows do begin
            Line.Init();
            Line."Doc Type" := 1;
            Line."Document No." := DocOf(I, Low, Mid);
            Line."Line No." := I;
            Line."Rcpt Date" := DateOf(I, Low, Mid, Dates);
            Line.Insert();
        end;
        ListPage.OpenEdit();
        if Open > 1 then
            ListPage.GoToKey(1, DocOf(Open, Low, Mid), Open);
        HResult := 'o=' + Log.Take();
        if HRead then
            HResult += '|' + ListPage.LineCtl.Value() + '/' + ListPage.DocCtl.Value() + Log.Take();
        foreach I in Steps() do begin
            ListPage.SelCtl.SetValue(I);
            HResult += ' s' + Format(I) + '=' + Log.Take() + '|' + ListPage.LineCtl.Value() + '/' + ListPage.DocCtl.Value() + Log.Take();
        end;
        ListPage.Look.Invoke();
        HResult += ' a=' + Log.Take() + '|' + ListPage.LineCtl.Value() + '/' + ListPage.DocCtl.Value() + Log.Take();
        ListPage.Close();
    end;

    local procedure Steps() Result: List of [Integer]
    begin
        case HFilter of
            12:
                begin
                    Result.Add(1);
                    Result.Add(2);
                end;
            14:
                begin
                    Result.Add(1);
                    Result.Add(4);
                end;
            21:
                begin
                    Result.Add(2);
                    Result.Add(1);
                end;
            else
                Result.Add(HFilter);
        end;
    end;

    [ModalPageHandler]
    procedure SheetHandler(var Sheet: TestPage "LT ORW Sheet")
    var
        I: Integer;
    begin
        HResult := 'o=' + Log.Take();
        if HRead then
            HResult += '|' + Sheet.LineCtl.Value() + '/' + Sheet.DocCtl.Value() + Log.Take();
        foreach I in Steps() do begin
            Sheet.SelCtl.SetValue(I);
            HResult += ' s' + Format(I) + '=' + Log.Take() + '|' + Sheet.LineCtl.Value() + '/' + Sheet.DocCtl.Value() + Log.Take();
        end;
        Sheet.Look.Invoke();
        HResult += ' a=' + Log.Take() + '|' + Sheet.LineCtl.Value() + '/' + Sheet.DocCtl.Value() + Log.Take();
    end;

    [ModalPageHandler]
    procedure SheetBHandler(var Sheet: TestPage "LT ORW SheetB")
    var
        I: Integer;
    begin
        HResult := 'o=' + Log.Take();
        if HRead then
            HResult += '|' + Sheet.LineCtl.Value() + '/' + Sheet.DocCtl.Value() + Log.Take();
        foreach I in Steps() do begin
            Sheet.SelCtl.SetValue(I);
            HResult += ' s' + Format(I) + '=' + Log.Take() + '|' + Sheet.LineCtl.Value() + '/' + Sheet.DocCtl.Value() + Log.Take();
        end;
        Sheet.Look.Invoke();
        HResult += ' a=' + Log.Take() + '|' + Sheet.LineCtl.Value() + '/' + Sheet.DocCtl.Value() + Log.Take();
    end;

    [Test]
    [HandlerFunctions('SheetHandler')]
    procedure W_d_kept_3() begin Run(1, 3, 1, 1, 1, 0, false, true, DKept3Txt); end;

    [Test]
    [HandlerFunctions('SheetHandler')]
    procedure W_d_next_3() begin Run(1, 3, 2, 1, 1, 0, false, true, DNext3Txt); end;

    [Test]
    [HandlerFunctions('SheetHandler')]
    procedure W_d_prev_3() begin Run(1, 3, 3, 1, 1, 0, false, true, DPrev3Txt); end;

    [Test]
    [HandlerFunctions('SheetHandler')]
    procedure W_d_empty_3() begin Run(1, 3, 4, 1, 1, 0, false, true, DEmpty3Txt); end;

    [Test]
    [HandlerFunctions('SheetHandler')]
    procedure W_t_kept_3() begin Run(1, 3, 1, 2, 1, 0, false, true, TKept3Txt); end;

    [Test]
    [HandlerFunctions('SheetHandler')]
    procedure W_t_next_3() begin Run(1, 3, 2, 2, 1, 0, false, true, TNext3Txt); end;

    [Test]
    [HandlerFunctions('SheetHandler')]
    procedure W_t_prev_3() begin Run(1, 3, 3, 2, 1, 0, false, true, TPrev3Txt); end;

    [Test]
    [HandlerFunctions('SheetHandler')]
    procedure W_t_empty_3() begin Run(1, 3, 4, 2, 1, 0, false, true, TEmpty3Txt); end;

    [Test]
    [HandlerFunctions('SheetHandler')]
    procedure W_d_kept_21() begin Run(1, 21, 1, 1, 1, 0, false, true, DKept21Txt); end;

    [Test]
    [HandlerFunctions('SheetHandler')]
    procedure W_d_next_21() begin Run(1, 21, 2, 1, 1, 0, false, true, DNext21Txt); end;

    [Test]
    [HandlerFunctions('SheetHandler')]
    procedure W_d_prev_21() begin Run(1, 21, 3, 1, 1, 0, false, true, DPrev21Txt); end;

    [Test]
    [HandlerFunctions('SheetHandler')]
    procedure W_d_empty_21() begin Run(1, 21, 4, 1, 1, 0, false, true, DEmpty21Txt); end;

    [Test]
    [HandlerFunctions('SheetHandler')]
    procedure W_t_kept_21() begin Run(1, 21, 1, 2, 1, 0, false, true, TKept21Txt); end;

    [Test]
    [HandlerFunctions('SheetHandler')]
    procedure W_t_next_21() begin Run(1, 21, 2, 2, 1, 0, false, true, TNext21Txt); end;

    [Test]
    [HandlerFunctions('SheetHandler')]
    procedure W_t_prev_21() begin Run(1, 21, 3, 2, 1, 0, false, true, TPrev21Txt); end;

    [Test]
    [HandlerFunctions('SheetHandler')]
    procedure W_t_empty_21() begin Run(1, 21, 4, 2, 1, 0, false, true, TEmpty21Txt); end;

    [Test]
    [HandlerFunctions('SheetHandler')]
    procedure W_t_both_sides_3() begin Run(1, 3, 1, 2, 2, 0, false, true, BothSides3Txt); end;

    [Test]
    [HandlerFunctions('SheetHandler')]
    procedure W_t_both_sides_21() begin Run(1, 21, 1, 2, 2, 0, false, true, BothSides21Txt); end;

    [Test]
    [HandlerFunctions('SheetHandler')]
    procedure W_dt_kept_5() begin Run(1, 5, 1, 12, 3, 0, false, true, DtKept5Txt); end;

    [Test]
    [HandlerFunctions('SheetHandler')]
    procedure W_dt_next_5() begin Run(1, 5, 1, 12, 4, 0, false, true, DtNext5Txt); end;

    [Test]
    [HandlerFunctions('SheetHandler')]
    procedure W_dt_prev_5() begin Run(1, 5, 1, 12, 5, 0, false, true, DtPrev5Txt); end;

    [Test]
    [HandlerFunctions('SheetHandler')]
    procedure W_dt_empty_5() begin Run(1, 5, 1, 14, 3, 0, false, true, DtEmpty5Txt); end;

    [Test]
    [HandlerFunctions('SheetHandler')]
    procedure W_dt_kept_21() begin Run(1, 21, 1, 12, 3, 0, false, true, DtKept21Txt); end;

    [Test]
    [HandlerFunctions('SheetHandler')]
    procedure W_dt_next_21() begin Run(1, 21, 1, 12, 4, 0, false, true, DtNext21Txt); end;

    [Test]
    [HandlerFunctions('SheetHandler')]
    procedure W_dt_prev_21() begin Run(1, 21, 1, 12, 5, 0, false, true, DtPrev21Txt); end;

    [Test]
    [HandlerFunctions('SheetHandler')]
    procedure W_dt_empty_21() begin Run(1, 21, 1, 14, 3, 0, false, true, DtEmpty21Txt); end;

    [Test]
    [HandlerFunctions('SheetHandler')]
    procedure W_td_kept_21() begin Run(1, 21, 1, 21, 3, 0, false, true, TdKept21Txt); end;

    [Test]
    [HandlerFunctions('SheetHandler')]
    procedure W_td_next_21() begin Run(1, 21, 2, 21, 3, 0, false, true, TdNext21Txt); end;

    [Test]
    [HandlerFunctions('SheetHandler')]
    procedure W_d_next_3_NoRead() begin Run(1, 3, 2, 1, 1, 0, false, false, NoReadTxt); end;

    [Test]
    [HandlerFunctions('SheetHandler')]
    procedure W_d_next_3_M1() begin Run(1, 3, 2, 1, 1, 1, false, true, DNext3Txt); end;

    [Test]
    [HandlerFunctions('SheetHandler')]
    procedure W_d_next_3_M2() begin Run(1, 3, 2, 1, 1, 2, false, true, DNext3Txt); end;

    [Test]
    [HandlerFunctions('SheetHandler')]
    procedure W_d_next_3_M3() begin Run(1, 3, 2, 1, 1, 3, false, true, DNext3Txt); end;

    [Test]
    [HandlerFunctions('SheetHandler')]
    procedure W_d_next_3_M0P() begin Run(1, 3, 2, 1, 1, 0, true, true, DNext3Txt); end;

    [Test]
    [HandlerFunctions('SheetHandler')]
    procedure W_d_next_3_M1P() begin Run(1, 3, 2, 1, 1, 1, true, true, DNext3Txt); end;

    [Test]
    [HandlerFunctions('SheetHandler')]
    procedure W_d_next_3_M2P() begin Run(1, 3, 2, 1, 1, 2, true, true, DNext3Txt); end;

    [Test]
    [HandlerFunctions('SheetHandler')]
    procedure W_d_next_3_M3P() begin Run(1, 3, 2, 1, 1, 3, true, true, DNext3Txt); end;

    [Test]
    [HandlerFunctions('SheetHandler')]
    procedure W_d_kept_3_M1P() begin Run(1, 3, 1, 1, 1, 1, true, true, DKept3Txt); end;

    [Test]
    [HandlerFunctions('SheetHandler')]
    procedure W_d_prev_3_M1P() begin Run(1, 3, 3, 1, 1, 1, true, true, DPrev3Txt); end;

    [Test]
    [HandlerFunctions('SheetHandler')]
    procedure W_d_empty_3_M1P() begin Run(1, 3, 4, 1, 1, 1, true, true, DEmpty3Txt); end;

    [Test]
    [HandlerFunctions('SheetHandler')]
    procedure W_t_next_21_M1P() begin Run(1, 21, 2, 2, 1, 1, true, true, TNext21Txt); end;

    [Test]
    [HandlerFunctions('SheetBHandler')]
    procedure B_d_kept_3() begin Run(2, 3, 1, 1, 1, 0, false, true, DKept3Txt); end;

    [Test]
    [HandlerFunctions('SheetBHandler')]
    procedure B_d_next_3() begin Run(2, 3, 2, 1, 1, 0, false, true, DNext3Txt); end;

    [Test]
    [HandlerFunctions('SheetBHandler')]
    procedure B_d_prev_3() begin Run(2, 3, 3, 1, 1, 0, false, true, DPrev3Txt); end;

    [Test]
    [HandlerFunctions('SheetBHandler')]
    procedure B_d_empty_3() begin Run(2, 3, 4, 1, 1, 0, false, true, DEmpty3Txt); end;

    [Test]
    [HandlerFunctions('SheetBHandler')]
    procedure B_t_next_21() begin Run(2, 21, 2, 2, 1, 0, false, true, TNext21Txt); end;

    [Test]
    [HandlerFunctions('SheetBHandler')]
    procedure C_d_kept_3() begin Run(3, 3, 1, 1, 1, 0, false, true, DKept3Txt); end;

    [Test]
    [HandlerFunctions('SheetBHandler')]
    procedure C_d_next_3() begin Run(3, 3, 2, 1, 1, 0, false, true, DNext3Txt); end;

    [Test]
    [HandlerFunctions('SheetBHandler')]
    procedure C_d_prev_3() begin Run(3, 3, 3, 1, 1, 0, false, true, DPrev3Txt); end;

    [Test]
    [HandlerFunctions('SheetBHandler')]
    procedure C_d_empty_3() begin Run(3, 3, 4, 1, 1, 0, false, true, DEmpty3Txt); end;

    [Test]
    [HandlerFunctions('SheetBHandler')]
    procedure C_t_next_21() begin Run(3, 21, 2, 2, 1, 0, false, true, TNext21Txt); end;

    [Test]
    procedure L_d_kept_3() begin Run(4, 3, 1, 1, 1, 0, false, true, LDKept3Txt); end;

    [Test]
    procedure L_d_next_3() begin Run(4, 3, 2, 1, 1, 0, false, true, DNext3Txt); end;

    [Test]
    procedure L_d_prev_3() begin Run(4, 3, 3, 1, 1, 0, false, true, LDPrev3Txt); end;

    [Test]
    procedure L_d_empty_3() begin Run(4, 3, 4, 1, 1, 0, false, true, LDEmpty3Txt); end;

    [Test]
    procedure L_t_kept_3() begin Run(4, 3, 1, 2, 1, 0, false, true, LTKept3Txt); end;

    [Test]
    procedure L_t_next_3() begin Run(4, 3, 2, 2, 1, 0, false, true, TNext3Txt); end;

    [Test]
    procedure L_t_prev_3() begin Run(4, 3, 3, 2, 1, 0, false, true, LTPrev3Txt); end;

    [Test]
    procedure L_t_empty_3() begin Run(4, 3, 4, 2, 1, 0, false, true, LTEmpty3Txt); end;

    [Test]
    procedure L_d_kept_21() begin Run(4, 21, 1, 1, 1, 0, false, true, LDKept21Txt); end;

    [Test]
    procedure L_d_next_21() begin Run(4, 21, 2, 1, 1, 0, false, true, LDNext21Txt); end;

    [Test]
    procedure L_d_prev_21() begin Run(4, 21, 3, 1, 1, 0, false, true, LDPrev21Txt); end;

    [Test]
    procedure L_d_empty_21() begin Run(4, 21, 4, 1, 1, 0, false, true, LDEmpty21Txt); end;

    [Test]
    procedure L_t_kept_21() begin Run(4, 21, 1, 2, 1, 0, false, true, LTKept21Txt); end;

    [Test]
    procedure L_t_next_21() begin Run(4, 21, 2, 2, 1, 0, false, true, LTNext21Txt); end;

    [Test]
    procedure L_t_prev_21() begin Run(4, 21, 3, 2, 1, 0, false, true, LTPrev21Txt); end;

    [Test]
    procedure L_t_empty_21() begin Run(4, 21, 4, 2, 1, 0, false, true, LTEmpty21Txt); end;

    [Test]
    procedure L_t_both_sides_3() begin Run(4, 3, 1, 2, 2, 0, false, true, LBothSides3Txt); end;

    [Test]
    procedure L_t_both_sides_21() begin Run(4, 21, 1, 2, 2, 0, false, true, LBothSides21Txt); end;

    [Test]
    procedure L_d_kept_3_M1() begin Run(4, 3, 1, 1, 1, 1, false, true, LDKept3Txt); end;

    [Test]
    procedure L_d_next_3_M1() begin Run(4, 3, 2, 1, 1, 1, false, true, DNext3Txt); end;

    [Test]
    procedure L_d_prev_3_M1() begin Run(4, 3, 3, 1, 1, 1, false, true, LDPrev3Txt); end;

    [Test]
    procedure L_d_empty_3_M1() begin Run(4, 3, 4, 1, 1, 1, false, true, LDEmpty3Txt); end;

    [Test]
    procedure L_t_next_3_M1() begin Run(4, 3, 2, 2, 1, 1, false, true, TNext3Txt); end;

    [Test]
    procedure L_d_next_21_M1() begin Run(4, 21, 2, 1, 1, 1, false, true, LDNext21Txt); end;

    [Test]
    procedure L_d_kept_3_M2() begin Run(4, 3, 1, 1, 1, 2, false, true, LDKept3Txt); end;

    [Test]
    procedure L_d_next_3_M2() begin Run(4, 3, 2, 1, 1, 2, false, true, DNext3Txt); end;

    [Test]
    procedure L_d_kept_3_M3() begin Run(4, 3, 1, 1, 1, 3, false, true, LDKept3Txt); end;

    [Test]
    procedure L_d_next_3_M3() begin Run(4, 3, 2, 1, 1, 3, false, true, DNext3Txt); end;
}
