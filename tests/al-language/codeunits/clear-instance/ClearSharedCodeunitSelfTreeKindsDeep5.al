// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-clearall-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); self-contained objects 88120 to 88122 (shared, in ClearSharedCodeunitSelfTreeKinds.al) and 88140 to 88151
// Probe: written against BC 29.0, 27.5 and 28.5 on Linux (al-runner issue 9483, follows the probe of corpus PR 1672),
//   observed first, then asserted.
// Facts: ClearAll and Clear of a test codeunit global S whose store instance holds itself and is held back by every
//   nested level, with every global kind at every level (follows the Integer-only probe ClearSharedCodeunitSelfHold*.al).
//   Shape: store -> L1 -> ... -> L5 (depth 5); every level holds the store back.
//   Every level (the store too) holds: Integer I, Record (rows inserted, a filter set, fields filled), temporary Record (two
//   rows, a filter), Boolean, Decimal, Text, Code, Date, DateTime, Guid, Option, Enum, Label, List, Dictionary, RecordRef
//   (open, a filter), Interface (a "CSK Leaf"), array[2] of Codeunit "CSK Leaf", and a Variant VSelf holding the store.
//   The store also holds Myself (itself) and a SingleInstance "Setup" with every kind. A SingleInstance session codeunit
//   holds the store (Sale.Init(Sale); GetSale(var S) runs S := Sale). State text per level: rec = filters/No./Txt/table
//   count, tmp = filters/count/count without filter, rr = Number/filters, arr = the two codeunits, vself/vsN = value read
//   through the Variant ('none' = the Variant holds no codeunit), store/lN = value read through the back link.
//   Cells as in the Integer-only probe: Sess_ClearAll, Sess_Handles_ClearAll (handles taken before), Sess_Never_ClearAll,
//   Only_ClearAll (no session holder), VarLocal / VarHolder / VarGlobal_Only_ClearAll (no session holder; the one other
//   holder is a Variant: a test local, the global of a plain codeunit kept in a test local, a test codeunit global),
//   Sess_Clear (Clear(S)), HolderClearAll (in the session codeunit), StoreClearAllSelf (in the store), PlainOwner / SIOwner (owner of S is a plain / SingleInstance codeunit), Sess_ClearAllAtEnd + Sess_NextTest.
//   Measured on BC 29.0, 27.5 and 28.5 (Linux), the same on all three:
//   - ClearAll resets every level in place, for every owner and place: scalars to their default, Label unchanged, Record:
//     filters gone, fields empty, the rows stay in the table; temporary Record: filter gone, its rows stay; List and
//     Dictionary empty; RecordRef closed (Number 0, GetFilters raises "The record is not open."); the Interface still holds
//     its codeunit, which is reset in place (reads 0); array codeunits reset in place.
//   - Every Variant global (VSelf at every level, the Variant of a plain holder that is itself a global of the owner) is
//     cleared: it no longer holds a codeunit. Codeunit globals are not replaced: Myself and every back link still point at
//     the store; writes through S and through the deepest back link show at every level and in the session codeunit.
//   - The SingleInstance Setup keeps every value.
//   - Handles taken before the ClearAll: a test local on the deepest level stays on it (reads the reset values, its writes
//     show in S); a local Interface and a local array element stay on the reset codeunit (writes cross); a local List keeps
//     its element and is no longer the level's List (the level got a new empty List; an Add does not cross); a local Variant
//     and a plain holder kept in a test local still hold the store (read 0, writes cross).
//   - The one other holder is a Variant (no session holder): a test local Variant and the global Variant of a plain
//     codeunit kept in a test local still hold the store after the ClearAll (read 0, writes cross); a test codeunit global
//     Variant is cleared by the same ClearAll (no longer holds a codeunit). In all three the tree is reset in place as in
//     Only_ClearAll, and S's back links still point at it.
//   - Never written: the same, the Interfaces read "Interface not initialized".
//   - Clear(S): S gets a fresh tree (no links, Interfaces not initialized, no rows in its temporary Records); the session
//     keeps the old tree with all values and links.
//   - Next test after ClearAll at the end: the session's tree reads reset and is still S's tree.
// BC versions: 27, 28, 29

// Level 0: the store. Holds itself (Myself, set by Init), itself again through a Variant (VSelf), every kind,
// the chain L1 -> ... -> L5 (each level holds the store back) and the SingleInstance Setup (every kind).
codeunit 88140 "CSK D5 Store"
{
    var
        Value: Integer;
        Myself: Codeunit "CSK D5 Store";
        VSelf: Variant;
        Line: Codeunit "CSK D5 L1";
        Setup: Codeunit "CSK D5 Setup";
        I: Integer;
        RowRec: Record "CSK Row";
        TmpRec: Record "CSK Row" temporary;
        B: Boolean;
        D: Decimal;
        T: Text;
        C: Code[20];
        Dt: Date;
        Dtm: DateTime;
        G: Guid;
        Opt: Option X,Y,Z;
        En: Enum "CSK Color";
        Lbl: Label 'LBL', Locked = true;
        LI: List of [Integer];
        DI: Dictionary of [Integer, Text];
        RR: RecordRef;
        Face: Interface "CSK Face";
        ArrCU: array[2] of Codeunit "CSK Leaf";

    procedure Init(ThisIn: Codeunit "CSK D5 Store")
    begin
        Myself := ThisIn;
        VSelf := ThisIn;
        Line.Init(ThisIn);
    end;

    procedure SetValue(NewValue: Integer)
    begin
        Value := NewValue;
    end;

    procedure GetValue(): Integer
    begin
        exit(Value);
    end;

    procedure Mark()
    var
        LeafF: Codeunit "CSK Leaf";
    begin
        Clear(RowRec);
        Clear(TmpRec);
        TmpRec.Reset();
        TmpRec.DeleteAll();
        Clear(LI);
        Clear(DI);
        Clear(RR);
        I := 10;
        RowRec.Init();
        RowRec."No." := 1;
        RowRec.Txt := 'R0';
        RowRec.Insert();
        RowRec.SetRange("No.", 1);
        TmpRec.Init();
        TmpRec."No." := 1;
        TmpRec.Insert();
        TmpRec.Init();
        TmpRec."No." := 2;
        TmpRec.Insert();
        TmpRec.SetRange("No.", 1);
        B := true;
        D := 0.5;
        T := 'T0';
        C := 'C0';
        Dt := DMY2Date(1, 2, 2020);
        Dtm := CreateDateTime(Dt, 120000T);
        G := '{0C2B6C5A-9F3E-4A51-8D7B-1E2F3A4B5C6D}';
        Opt := Opt::Z;
        En := En::B;
        LI.Add(0);
        DI.Add(0, 'x');
        RR.Open(Database::"CSK Row");
        RR.Field(1).SetRange(1);
        LeafF.Set(7);
        Face := LeafF;
        ArrCU[1].Set(1);
        ArrCU[2].Set(2);
        Line.Mark();
        Setup.Mark();
    end;

    procedure Kinds(Lvl: Integer; WithCount: Boolean): Text
    begin
        if Lvl = 0 then
            exit(OwnKinds(WithCount));
        exit(Line.Kinds(Lvl, WithCount));
    end;

    procedure SetupKinds(WithCount: Boolean): Text
    begin
        exit(Setup.Kinds(WithCount));
    end;

    procedure Links(): Text
    begin
        exit('v=' + Format(Value) + ' myself=' + Format(Myself.GetValue()) + ' vs0=' + VSelfText() + ' ' + Line.Links());
    end;

    procedure SetViaDeep(NewValue: Integer)
    begin
        Line.SetViaDeep(NewValue);
    end;

    procedure GetDeep(var Deep: Codeunit "CSK D5 L5")
    begin
        Line.GetDeep(Deep);
    end;

    procedure GetFace1(var F: Interface "CSK Face")
    begin
        Line.GetFace(F);
    end;

    procedure FaceText1(): Text
    begin
        exit(Line.FaceText());
    end;

    procedure GetArr1(var A: Codeunit "CSK Leaf")
    begin
        Line.GetArr(A);
    end;

    procedure ArrGet1(): Integer
    begin
        exit(Line.ArrGet());
    end;

    procedure GetList1(var L: List of [Integer])
    begin
        Line.GetList(L);
    end;

    procedure ListCount1(): Integer
    begin
        exit(Line.ListCount());
    end;

    procedure ClearAllSelf()
    begin
        ClearAll();
    end;

    local procedure OwnKinds(WithCount: Boolean): Text
    var
        Tmp2: Record "CSK Row" temporary;
        R: Text;
    begin
        R := 'v=' + Format(Value) + ' i=' + Format(I) + ' myself=' + Format(Myself.GetValue()) + ' vself=' + VSelfText();
        R += ' b=' + Format(B, 0, 9) + ' d=' + Format(D, 0, 9) + ' t=' + T + ' c=' + C + ' dt=' + Format(Dt, 0, 9);
        if Dtm = 0DT then
            R += ' dtm=0DT'
        else
            R += ' dtm=' + Format(DT2Date(Dtm), 0, 9) + 'T' + Format(DT2Time(Dtm), 0, 9);
        R += ' g0=' + Format(IsNullGuid(G), 0, 9) + ' opt=' + Format(Opt, 0, 9) + ' en=' + Format(En.AsInteger()) + ' lbl=' + Lbl;
        R += ' li=' + Format(LI.Count()) + ' di=' + Format(DI.Count());
        R += ' rec=' + RowRec.GetFilters() + '/' + Format(RowRec."No.") + '/' + RowRec.Txt;
        if WithCount then
            R += '/' + Format(RowRec.Count());
        R += ' tmp=' + TmpRec.GetFilters() + '/' + Format(TmpRec.Count());
        Tmp2.Copy(TmpRec, true);
        Tmp2.Reset();
        R += '/' + Format(Tmp2.Count());
        R += ' rr=' + Try(1) + '/' + Try(2) + ' face=' + Try(3) + ' arr=' + Format(ArrCU[1].Get()) + ',' + Format(ArrCU[2].Get());
        exit(R);
    end;

    local procedure Try(Which: Integer): Text
    var
        R: Text;
    begin
        if TryRead(Which, R) then
            exit(R);
        exit('ERR: ' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryRead(Which: Integer; var R: Text)
    begin
        case Which of
            1:
                R := Format(RR.Number());
            2:
                R := RR.GetFilters();
            3:
                R := Format(Face.Get());
        end;
    end;

    local procedure VSelfText(): Text
    var
        X: Codeunit "CSK D5 Store";
    begin
        if not VSelf.IsCodeunit() then
            exit('none');
        X := VSelf;
        exit(Format(X.GetValue()));
    end;
}

// Level 1: holds the store back, every kind and the next level.
codeunit 88141 "CSK D5 L1"
{
    var
        Store: Codeunit "CSK D5 Store";
        VSelf: Variant;
        Next: Codeunit "CSK D5 L2";
        I: Integer;
        RowRec: Record "CSK Row";
        TmpRec: Record "CSK Row" temporary;
        B: Boolean;
        D: Decimal;
        T: Text;
        C: Code[20];
        Dt: Date;
        Dtm: DateTime;
        G: Guid;
        Opt: Option X,Y,Z;
        En: Enum "CSK Color";
        Lbl: Label 'LBL', Locked = true;
        LI: List of [Integer];
        DI: Dictionary of [Integer, Text];
        RR: RecordRef;
        Face: Interface "CSK Face";
        ArrCU: array[2] of Codeunit "CSK Leaf";

    procedure Init(StoreIn: Codeunit "CSK D5 Store")
    begin
        Store := StoreIn;
        VSelf := StoreIn;
        Next.Init(StoreIn);
    end;

    procedure Mark()
    var
        LeafF: Codeunit "CSK Leaf";
    begin
        Clear(RowRec);
        Clear(TmpRec);
        TmpRec.Reset();
        TmpRec.DeleteAll();
        Clear(LI);
        Clear(DI);
        Clear(RR);
        I := 11;
        RowRec.Init();
        RowRec."No." := 11;
        RowRec.Txt := 'R1';
        RowRec.Insert();
        RowRec.SetRange("No.", 11);
        TmpRec.Init();
        TmpRec."No." := 1;
        TmpRec.Insert();
        TmpRec.Init();
        TmpRec."No." := 2;
        TmpRec.Insert();
        TmpRec.SetRange("No.", 1);
        B := true;
        D := 1.5;
        T := 'T1';
        C := 'C1';
        Dt := DMY2Date(2, 2, 2020);
        Dtm := CreateDateTime(Dt, 120000T);
        G := '{0C2B6C5A-9F3E-4A51-8D7B-1E2F3A4B5C6D}';
        Opt := Opt::Z;
        En := En::B;
        LI.Add(1);
        DI.Add(1, 'x');
        RR.Open(Database::"CSK Row");
        RR.Field(1).SetRange(11);
        LeafF.Set(107);
        Face := LeafF;
        ArrCU[1].Set(101);
        ArrCU[2].Set(102);
        Next.Mark();
    end;

    procedure Kinds(Lvl: Integer; WithCount: Boolean): Text
    begin
        if Lvl = 1 then
            exit(OwnKinds(WithCount));
        exit(Next.Kinds(Lvl, WithCount));
    end;

    procedure Links(): Text
    begin
        exit('l1=' + Format(Store.GetValue()) + ' vs1=' + VSelfText() + ' ' + Next.Links());
    end;

    procedure SetViaDeep(NewValue: Integer)
    begin
        Next.SetViaDeep(NewValue);
    end;

    procedure GetDeep(var Deep: Codeunit "CSK D5 L5")
    begin
        Next.GetDeep(Deep);
    end;

    procedure GetFace(var F: Interface "CSK Face")
    begin
        F := Face;
    end;

    procedure FaceText(): Text
    begin
        exit(Try(3));
    end;

    procedure GetArr(var A: Codeunit "CSK Leaf")
    begin
        A := ArrCU[1];
    end;

    procedure ArrGet(): Integer
    begin
        exit(ArrCU[1].Get());
    end;

    procedure GetList(var L: List of [Integer])
    begin
        L := LI;
    end;

    procedure ListCount(): Integer
    begin
        exit(LI.Count());
    end;

    local procedure OwnKinds(WithCount: Boolean): Text
    var
        Tmp2: Record "CSK Row" temporary;
        R: Text;
    begin
        R := 'i=' + Format(I) + ' store=' + Format(Store.GetValue()) + ' vself=' + VSelfText();
        R += ' b=' + Format(B, 0, 9) + ' d=' + Format(D, 0, 9) + ' t=' + T + ' c=' + C + ' dt=' + Format(Dt, 0, 9);
        if Dtm = 0DT then
            R += ' dtm=0DT'
        else
            R += ' dtm=' + Format(DT2Date(Dtm), 0, 9) + 'T' + Format(DT2Time(Dtm), 0, 9);
        R += ' g0=' + Format(IsNullGuid(G), 0, 9) + ' opt=' + Format(Opt, 0, 9) + ' en=' + Format(En.AsInteger()) + ' lbl=' + Lbl;
        R += ' li=' + Format(LI.Count()) + ' di=' + Format(DI.Count());
        R += ' rec=' + RowRec.GetFilters() + '/' + Format(RowRec."No.") + '/' + RowRec.Txt;
        if WithCount then
            R += '/' + Format(RowRec.Count());
        R += ' tmp=' + TmpRec.GetFilters() + '/' + Format(TmpRec.Count());
        Tmp2.Copy(TmpRec, true);
        Tmp2.Reset();
        R += '/' + Format(Tmp2.Count());
        R += ' rr=' + Try(1) + '/' + Try(2) + ' face=' + Try(3) + ' arr=' + Format(ArrCU[1].Get()) + ',' + Format(ArrCU[2].Get());
        exit(R);
    end;

    local procedure Try(Which: Integer): Text
    var
        R: Text;
    begin
        if TryRead(Which, R) then
            exit(R);
        exit('ERR: ' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryRead(Which: Integer; var R: Text)
    begin
        case Which of
            1:
                R := Format(RR.Number());
            2:
                R := RR.GetFilters();
            3:
                R := Format(Face.Get());
        end;
    end;

    local procedure VSelfText(): Text
    var
        X: Codeunit "CSK D5 Store";
    begin
        if not VSelf.IsCodeunit() then
            exit('none');
        X := VSelf;
        exit(Format(X.GetValue()));
    end;
}

// Level 2: holds the store back, every kind and the next level.
codeunit 88142 "CSK D5 L2"
{
    var
        Store: Codeunit "CSK D5 Store";
        VSelf: Variant;
        Next: Codeunit "CSK D5 L3";
        I: Integer;
        RowRec: Record "CSK Row";
        TmpRec: Record "CSK Row" temporary;
        B: Boolean;
        D: Decimal;
        T: Text;
        C: Code[20];
        Dt: Date;
        Dtm: DateTime;
        G: Guid;
        Opt: Option X,Y,Z;
        En: Enum "CSK Color";
        Lbl: Label 'LBL', Locked = true;
        LI: List of [Integer];
        DI: Dictionary of [Integer, Text];
        RR: RecordRef;
        Face: Interface "CSK Face";
        ArrCU: array[2] of Codeunit "CSK Leaf";

    procedure Init(StoreIn: Codeunit "CSK D5 Store")
    begin
        Store := StoreIn;
        VSelf := StoreIn;
        Next.Init(StoreIn);
    end;

    procedure Mark()
    var
        LeafF: Codeunit "CSK Leaf";
    begin
        Clear(RowRec);
        Clear(TmpRec);
        TmpRec.Reset();
        TmpRec.DeleteAll();
        Clear(LI);
        Clear(DI);
        Clear(RR);
        I := 12;
        RowRec.Init();
        RowRec."No." := 21;
        RowRec.Txt := 'R2';
        RowRec.Insert();
        RowRec.SetRange("No.", 21);
        TmpRec.Init();
        TmpRec."No." := 1;
        TmpRec.Insert();
        TmpRec.Init();
        TmpRec."No." := 2;
        TmpRec.Insert();
        TmpRec.SetRange("No.", 1);
        B := true;
        D := 2.5;
        T := 'T2';
        C := 'C2';
        Dt := DMY2Date(3, 2, 2020);
        Dtm := CreateDateTime(Dt, 120000T);
        G := '{0C2B6C5A-9F3E-4A51-8D7B-1E2F3A4B5C6D}';
        Opt := Opt::Z;
        En := En::B;
        LI.Add(2);
        DI.Add(2, 'x');
        RR.Open(Database::"CSK Row");
        RR.Field(1).SetRange(21);
        LeafF.Set(207);
        Face := LeafF;
        ArrCU[1].Set(201);
        ArrCU[2].Set(202);
        Next.Mark();
    end;

    procedure Kinds(Lvl: Integer; WithCount: Boolean): Text
    begin
        if Lvl = 2 then
            exit(OwnKinds(WithCount));
        exit(Next.Kinds(Lvl, WithCount));
    end;

    procedure Links(): Text
    begin
        exit('l2=' + Format(Store.GetValue()) + ' vs2=' + VSelfText() + ' ' + Next.Links());
    end;

    procedure SetViaDeep(NewValue: Integer)
    begin
        Next.SetViaDeep(NewValue);
    end;

    procedure GetDeep(var Deep: Codeunit "CSK D5 L5")
    begin
        Next.GetDeep(Deep);
    end;

    procedure GetFace(var F: Interface "CSK Face")
    begin
        F := Face;
    end;

    procedure FaceText(): Text
    begin
        exit(Try(3));
    end;

    procedure GetArr(var A: Codeunit "CSK Leaf")
    begin
        A := ArrCU[1];
    end;

    procedure ArrGet(): Integer
    begin
        exit(ArrCU[1].Get());
    end;

    procedure GetList(var L: List of [Integer])
    begin
        L := LI;
    end;

    procedure ListCount(): Integer
    begin
        exit(LI.Count());
    end;

    local procedure OwnKinds(WithCount: Boolean): Text
    var
        Tmp2: Record "CSK Row" temporary;
        R: Text;
    begin
        R := 'i=' + Format(I) + ' store=' + Format(Store.GetValue()) + ' vself=' + VSelfText();
        R += ' b=' + Format(B, 0, 9) + ' d=' + Format(D, 0, 9) + ' t=' + T + ' c=' + C + ' dt=' + Format(Dt, 0, 9);
        if Dtm = 0DT then
            R += ' dtm=0DT'
        else
            R += ' dtm=' + Format(DT2Date(Dtm), 0, 9) + 'T' + Format(DT2Time(Dtm), 0, 9);
        R += ' g0=' + Format(IsNullGuid(G), 0, 9) + ' opt=' + Format(Opt, 0, 9) + ' en=' + Format(En.AsInteger()) + ' lbl=' + Lbl;
        R += ' li=' + Format(LI.Count()) + ' di=' + Format(DI.Count());
        R += ' rec=' + RowRec.GetFilters() + '/' + Format(RowRec."No.") + '/' + RowRec.Txt;
        if WithCount then
            R += '/' + Format(RowRec.Count());
        R += ' tmp=' + TmpRec.GetFilters() + '/' + Format(TmpRec.Count());
        Tmp2.Copy(TmpRec, true);
        Tmp2.Reset();
        R += '/' + Format(Tmp2.Count());
        R += ' rr=' + Try(1) + '/' + Try(2) + ' face=' + Try(3) + ' arr=' + Format(ArrCU[1].Get()) + ',' + Format(ArrCU[2].Get());
        exit(R);
    end;

    local procedure Try(Which: Integer): Text
    var
        R: Text;
    begin
        if TryRead(Which, R) then
            exit(R);
        exit('ERR: ' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryRead(Which: Integer; var R: Text)
    begin
        case Which of
            1:
                R := Format(RR.Number());
            2:
                R := RR.GetFilters();
            3:
                R := Format(Face.Get());
        end;
    end;

    local procedure VSelfText(): Text
    var
        X: Codeunit "CSK D5 Store";
    begin
        if not VSelf.IsCodeunit() then
            exit('none');
        X := VSelf;
        exit(Format(X.GetValue()));
    end;
}

// Level 3: holds the store back, every kind and the next level.
codeunit 88143 "CSK D5 L3"
{
    var
        Store: Codeunit "CSK D5 Store";
        VSelf: Variant;
        Next: Codeunit "CSK D5 L4";
        I: Integer;
        RowRec: Record "CSK Row";
        TmpRec: Record "CSK Row" temporary;
        B: Boolean;
        D: Decimal;
        T: Text;
        C: Code[20];
        Dt: Date;
        Dtm: DateTime;
        G: Guid;
        Opt: Option X,Y,Z;
        En: Enum "CSK Color";
        Lbl: Label 'LBL', Locked = true;
        LI: List of [Integer];
        DI: Dictionary of [Integer, Text];
        RR: RecordRef;
        Face: Interface "CSK Face";
        ArrCU: array[2] of Codeunit "CSK Leaf";

    procedure Init(StoreIn: Codeunit "CSK D5 Store")
    begin
        Store := StoreIn;
        VSelf := StoreIn;
        Next.Init(StoreIn);
    end;

    procedure Mark()
    var
        LeafF: Codeunit "CSK Leaf";
    begin
        Clear(RowRec);
        Clear(TmpRec);
        TmpRec.Reset();
        TmpRec.DeleteAll();
        Clear(LI);
        Clear(DI);
        Clear(RR);
        I := 13;
        RowRec.Init();
        RowRec."No." := 31;
        RowRec.Txt := 'R3';
        RowRec.Insert();
        RowRec.SetRange("No.", 31);
        TmpRec.Init();
        TmpRec."No." := 1;
        TmpRec.Insert();
        TmpRec.Init();
        TmpRec."No." := 2;
        TmpRec.Insert();
        TmpRec.SetRange("No.", 1);
        B := true;
        D := 3.5;
        T := 'T3';
        C := 'C3';
        Dt := DMY2Date(4, 2, 2020);
        Dtm := CreateDateTime(Dt, 120000T);
        G := '{0C2B6C5A-9F3E-4A51-8D7B-1E2F3A4B5C6D}';
        Opt := Opt::Z;
        En := En::B;
        LI.Add(3);
        DI.Add(3, 'x');
        RR.Open(Database::"CSK Row");
        RR.Field(1).SetRange(31);
        LeafF.Set(307);
        Face := LeafF;
        ArrCU[1].Set(301);
        ArrCU[2].Set(302);
        Next.Mark();
    end;

    procedure Kinds(Lvl: Integer; WithCount: Boolean): Text
    begin
        if Lvl = 3 then
            exit(OwnKinds(WithCount));
        exit(Next.Kinds(Lvl, WithCount));
    end;

    procedure Links(): Text
    begin
        exit('l3=' + Format(Store.GetValue()) + ' vs3=' + VSelfText() + ' ' + Next.Links());
    end;

    procedure SetViaDeep(NewValue: Integer)
    begin
        Next.SetViaDeep(NewValue);
    end;

    procedure GetDeep(var Deep: Codeunit "CSK D5 L5")
    begin
        Next.GetDeep(Deep);
    end;

    procedure GetFace(var F: Interface "CSK Face")
    begin
        F := Face;
    end;

    procedure FaceText(): Text
    begin
        exit(Try(3));
    end;

    procedure GetArr(var A: Codeunit "CSK Leaf")
    begin
        A := ArrCU[1];
    end;

    procedure ArrGet(): Integer
    begin
        exit(ArrCU[1].Get());
    end;

    procedure GetList(var L: List of [Integer])
    begin
        L := LI;
    end;

    procedure ListCount(): Integer
    begin
        exit(LI.Count());
    end;

    local procedure OwnKinds(WithCount: Boolean): Text
    var
        Tmp2: Record "CSK Row" temporary;
        R: Text;
    begin
        R := 'i=' + Format(I) + ' store=' + Format(Store.GetValue()) + ' vself=' + VSelfText();
        R += ' b=' + Format(B, 0, 9) + ' d=' + Format(D, 0, 9) + ' t=' + T + ' c=' + C + ' dt=' + Format(Dt, 0, 9);
        if Dtm = 0DT then
            R += ' dtm=0DT'
        else
            R += ' dtm=' + Format(DT2Date(Dtm), 0, 9) + 'T' + Format(DT2Time(Dtm), 0, 9);
        R += ' g0=' + Format(IsNullGuid(G), 0, 9) + ' opt=' + Format(Opt, 0, 9) + ' en=' + Format(En.AsInteger()) + ' lbl=' + Lbl;
        R += ' li=' + Format(LI.Count()) + ' di=' + Format(DI.Count());
        R += ' rec=' + RowRec.GetFilters() + '/' + Format(RowRec."No.") + '/' + RowRec.Txt;
        if WithCount then
            R += '/' + Format(RowRec.Count());
        R += ' tmp=' + TmpRec.GetFilters() + '/' + Format(TmpRec.Count());
        Tmp2.Copy(TmpRec, true);
        Tmp2.Reset();
        R += '/' + Format(Tmp2.Count());
        R += ' rr=' + Try(1) + '/' + Try(2) + ' face=' + Try(3) + ' arr=' + Format(ArrCU[1].Get()) + ',' + Format(ArrCU[2].Get());
        exit(R);
    end;

    local procedure Try(Which: Integer): Text
    var
        R: Text;
    begin
        if TryRead(Which, R) then
            exit(R);
        exit('ERR: ' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryRead(Which: Integer; var R: Text)
    begin
        case Which of
            1:
                R := Format(RR.Number());
            2:
                R := RR.GetFilters();
            3:
                R := Format(Face.Get());
        end;
    end;

    local procedure VSelfText(): Text
    var
        X: Codeunit "CSK D5 Store";
    begin
        if not VSelf.IsCodeunit() then
            exit('none');
        X := VSelf;
        exit(Format(X.GetValue()));
    end;
}

// Level 4: holds the store back, every kind and the next level.
codeunit 88144 "CSK D5 L4"
{
    var
        Store: Codeunit "CSK D5 Store";
        VSelf: Variant;
        Next: Codeunit "CSK D5 L5";
        I: Integer;
        RowRec: Record "CSK Row";
        TmpRec: Record "CSK Row" temporary;
        B: Boolean;
        D: Decimal;
        T: Text;
        C: Code[20];
        Dt: Date;
        Dtm: DateTime;
        G: Guid;
        Opt: Option X,Y,Z;
        En: Enum "CSK Color";
        Lbl: Label 'LBL', Locked = true;
        LI: List of [Integer];
        DI: Dictionary of [Integer, Text];
        RR: RecordRef;
        Face: Interface "CSK Face";
        ArrCU: array[2] of Codeunit "CSK Leaf";

    procedure Init(StoreIn: Codeunit "CSK D5 Store")
    begin
        Store := StoreIn;
        VSelf := StoreIn;
        Next.Init(StoreIn);
    end;

    procedure Mark()
    var
        LeafF: Codeunit "CSK Leaf";
    begin
        Clear(RowRec);
        Clear(TmpRec);
        TmpRec.Reset();
        TmpRec.DeleteAll();
        Clear(LI);
        Clear(DI);
        Clear(RR);
        I := 14;
        RowRec.Init();
        RowRec."No." := 41;
        RowRec.Txt := 'R4';
        RowRec.Insert();
        RowRec.SetRange("No.", 41);
        TmpRec.Init();
        TmpRec."No." := 1;
        TmpRec.Insert();
        TmpRec.Init();
        TmpRec."No." := 2;
        TmpRec.Insert();
        TmpRec.SetRange("No.", 1);
        B := true;
        D := 4.5;
        T := 'T4';
        C := 'C4';
        Dt := DMY2Date(5, 2, 2020);
        Dtm := CreateDateTime(Dt, 120000T);
        G := '{0C2B6C5A-9F3E-4A51-8D7B-1E2F3A4B5C6D}';
        Opt := Opt::Z;
        En := En::B;
        LI.Add(4);
        DI.Add(4, 'x');
        RR.Open(Database::"CSK Row");
        RR.Field(1).SetRange(41);
        LeafF.Set(407);
        Face := LeafF;
        ArrCU[1].Set(401);
        ArrCU[2].Set(402);
        Next.Mark();
    end;

    procedure Kinds(Lvl: Integer; WithCount: Boolean): Text
    begin
        if Lvl = 4 then
            exit(OwnKinds(WithCount));
        exit(Next.Kinds(Lvl, WithCount));
    end;

    procedure Links(): Text
    begin
        exit('l4=' + Format(Store.GetValue()) + ' vs4=' + VSelfText() + ' ' + Next.Links());
    end;

    procedure SetViaDeep(NewValue: Integer)
    begin
        Next.SetViaDeep(NewValue);
    end;

    procedure GetDeep(var Deep: Codeunit "CSK D5 L5")
    begin
        Deep := Next;
    end;

    procedure GetFace(var F: Interface "CSK Face")
    begin
        F := Face;
    end;

    procedure FaceText(): Text
    begin
        exit(Try(3));
    end;

    procedure GetArr(var A: Codeunit "CSK Leaf")
    begin
        A := ArrCU[1];
    end;

    procedure ArrGet(): Integer
    begin
        exit(ArrCU[1].Get());
    end;

    procedure GetList(var L: List of [Integer])
    begin
        L := LI;
    end;

    procedure ListCount(): Integer
    begin
        exit(LI.Count());
    end;

    local procedure OwnKinds(WithCount: Boolean): Text
    var
        Tmp2: Record "CSK Row" temporary;
        R: Text;
    begin
        R := 'i=' + Format(I) + ' store=' + Format(Store.GetValue()) + ' vself=' + VSelfText();
        R += ' b=' + Format(B, 0, 9) + ' d=' + Format(D, 0, 9) + ' t=' + T + ' c=' + C + ' dt=' + Format(Dt, 0, 9);
        if Dtm = 0DT then
            R += ' dtm=0DT'
        else
            R += ' dtm=' + Format(DT2Date(Dtm), 0, 9) + 'T' + Format(DT2Time(Dtm), 0, 9);
        R += ' g0=' + Format(IsNullGuid(G), 0, 9) + ' opt=' + Format(Opt, 0, 9) + ' en=' + Format(En.AsInteger()) + ' lbl=' + Lbl;
        R += ' li=' + Format(LI.Count()) + ' di=' + Format(DI.Count());
        R += ' rec=' + RowRec.GetFilters() + '/' + Format(RowRec."No.") + '/' + RowRec.Txt;
        if WithCount then
            R += '/' + Format(RowRec.Count());
        R += ' tmp=' + TmpRec.GetFilters() + '/' + Format(TmpRec.Count());
        Tmp2.Copy(TmpRec, true);
        Tmp2.Reset();
        R += '/' + Format(Tmp2.Count());
        R += ' rr=' + Try(1) + '/' + Try(2) + ' face=' + Try(3) + ' arr=' + Format(ArrCU[1].Get()) + ',' + Format(ArrCU[2].Get());
        exit(R);
    end;

    local procedure Try(Which: Integer): Text
    var
        R: Text;
    begin
        if TryRead(Which, R) then
            exit(R);
        exit('ERR: ' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryRead(Which: Integer; var R: Text)
    begin
        case Which of
            1:
                R := Format(RR.Number());
            2:
                R := RR.GetFilters();
            3:
                R := Format(Face.Get());
        end;
    end;

    local procedure VSelfText(): Text
    var
        X: Codeunit "CSK D5 Store";
    begin
        if not VSelf.IsCodeunit() then
            exit('none');
        X := VSelf;
        exit(Format(X.GetValue()));
    end;
}

// Level 5: holds the store back and every kind (the end of the chain).
codeunit 88145 "CSK D5 L5"
{
    var
        Store: Codeunit "CSK D5 Store";
        VSelf: Variant;
        I: Integer;
        RowRec: Record "CSK Row";
        TmpRec: Record "CSK Row" temporary;
        B: Boolean;
        D: Decimal;
        T: Text;
        C: Code[20];
        Dt: Date;
        Dtm: DateTime;
        G: Guid;
        Opt: Option X,Y,Z;
        En: Enum "CSK Color";
        Lbl: Label 'LBL', Locked = true;
        LI: List of [Integer];
        DI: Dictionary of [Integer, Text];
        RR: RecordRef;
        Face: Interface "CSK Face";
        ArrCU: array[2] of Codeunit "CSK Leaf";

    procedure Init(StoreIn: Codeunit "CSK D5 Store")
    begin
        Store := StoreIn;
        VSelf := StoreIn;
    end;

    procedure Mark()
    var
        LeafF: Codeunit "CSK Leaf";
    begin
        Clear(RowRec);
        Clear(TmpRec);
        TmpRec.Reset();
        TmpRec.DeleteAll();
        Clear(LI);
        Clear(DI);
        Clear(RR);
        I := 15;
        RowRec.Init();
        RowRec."No." := 51;
        RowRec.Txt := 'R5';
        RowRec.Insert();
        RowRec.SetRange("No.", 51);
        TmpRec.Init();
        TmpRec."No." := 1;
        TmpRec.Insert();
        TmpRec.Init();
        TmpRec."No." := 2;
        TmpRec.Insert();
        TmpRec.SetRange("No.", 1);
        B := true;
        D := 5.5;
        T := 'T5';
        C := 'C5';
        Dt := DMY2Date(6, 2, 2020);
        Dtm := CreateDateTime(Dt, 120000T);
        G := '{0C2B6C5A-9F3E-4A51-8D7B-1E2F3A4B5C6D}';
        Opt := Opt::Z;
        En := En::B;
        LI.Add(5);
        DI.Add(5, 'x');
        RR.Open(Database::"CSK Row");
        RR.Field(1).SetRange(51);
        LeafF.Set(507);
        Face := LeafF;
        ArrCU[1].Set(501);
        ArrCU[2].Set(502);
    end;

    procedure Kinds(Lvl: Integer; WithCount: Boolean): Text
    begin
        exit(OwnKinds(WithCount));
    end;

    procedure Links(): Text
    begin
        exit('l5=' + Format(Store.GetValue()) + ' vs5=' + VSelfText());
    end;

    procedure SetViaDeep(NewValue: Integer)
    begin
        Store.SetValue(NewValue);
    end;

    procedure OwnState(): Text
    begin
        exit(OwnKinds(false));
    end;

    procedure SetI(NewI: Integer)
    begin
        I := NewI;
    end;

    procedure GetFace(var F: Interface "CSK Face")
    begin
        F := Face;
    end;

    procedure FaceText(): Text
    begin
        exit(Try(3));
    end;

    procedure GetArr(var A: Codeunit "CSK Leaf")
    begin
        A := ArrCU[1];
    end;

    procedure ArrGet(): Integer
    begin
        exit(ArrCU[1].Get());
    end;

    procedure GetList(var L: List of [Integer])
    begin
        L := LI;
    end;

    procedure ListCount(): Integer
    begin
        exit(LI.Count());
    end;

    local procedure OwnKinds(WithCount: Boolean): Text
    var
        Tmp2: Record "CSK Row" temporary;
        R: Text;
    begin
        R := 'i=' + Format(I) + ' store=' + Format(Store.GetValue()) + ' vself=' + VSelfText();
        R += ' b=' + Format(B, 0, 9) + ' d=' + Format(D, 0, 9) + ' t=' + T + ' c=' + C + ' dt=' + Format(Dt, 0, 9);
        if Dtm = 0DT then
            R += ' dtm=0DT'
        else
            R += ' dtm=' + Format(DT2Date(Dtm), 0, 9) + 'T' + Format(DT2Time(Dtm), 0, 9);
        R += ' g0=' + Format(IsNullGuid(G), 0, 9) + ' opt=' + Format(Opt, 0, 9) + ' en=' + Format(En.AsInteger()) + ' lbl=' + Lbl;
        R += ' li=' + Format(LI.Count()) + ' di=' + Format(DI.Count());
        R += ' rec=' + RowRec.GetFilters() + '/' + Format(RowRec."No.") + '/' + RowRec.Txt;
        if WithCount then
            R += '/' + Format(RowRec.Count());
        R += ' tmp=' + TmpRec.GetFilters() + '/' + Format(TmpRec.Count());
        Tmp2.Copy(TmpRec, true);
        Tmp2.Reset();
        R += '/' + Format(Tmp2.Count());
        R += ' rr=' + Try(1) + '/' + Try(2) + ' face=' + Try(3) + ' arr=' + Format(ArrCU[1].Get()) + ',' + Format(ArrCU[2].Get());
        exit(R);
    end;

    local procedure Try(Which: Integer): Text
    var
        R: Text;
    begin
        if TryRead(Which, R) then
            exit(R);
        exit('ERR: ' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryRead(Which: Integer; var R: Text)
    begin
        case Which of
            1:
                R := Format(RR.Number());
            2:
                R := RR.GetFilters();
            3:
                R := Format(Face.Get());
        end;
    end;

    local procedure VSelfText(): Text
    var
        X: Codeunit "CSK D5 Store";
    begin
        if not VSelf.IsCodeunit() then
            exit('none');
        X := VSelf;
        exit(Format(X.GetValue()));
    end;
}

// SingleInstance, held by the store: every kind, no link to the store.
codeunit 88146 "CSK D5 Setup"
{
    SingleInstance = true;

    var
        I: Integer;
        RowRec: Record "CSK Row";
        TmpRec: Record "CSK Row" temporary;
        B: Boolean;
        D: Decimal;
        T: Text;
        C: Code[20];
        Dt: Date;
        Dtm: DateTime;
        G: Guid;
        Opt: Option X,Y,Z;
        En: Enum "CSK Color";
        Lbl: Label 'LBL', Locked = true;
        LI: List of [Integer];
        DI: Dictionary of [Integer, Text];
        RR: RecordRef;
        Face: Interface "CSK Face";
        ArrCU: array[2] of Codeunit "CSK Leaf";

    procedure Mark()
    var
        LeafF: Codeunit "CSK Leaf";
    begin
        Clear(RowRec);
        Clear(TmpRec);
        TmpRec.Reset();
        TmpRec.DeleteAll();
        Clear(LI);
        Clear(DI);
        Clear(RR);
        I := 19;
        RowRec.Init();
        RowRec."No." := 91;
        RowRec.Txt := 'R9';
        RowRec.Insert();
        RowRec.SetRange("No.", 91);
        TmpRec.Init();
        TmpRec."No." := 1;
        TmpRec.Insert();
        TmpRec.Init();
        TmpRec."No." := 2;
        TmpRec.Insert();
        TmpRec.SetRange("No.", 1);
        B := true;
        D := 9.5;
        T := 'T9';
        C := 'C9';
        Dt := DMY2Date(10, 2, 2020);
        Dtm := CreateDateTime(Dt, 120000T);
        G := '{0C2B6C5A-9F3E-4A51-8D7B-1E2F3A4B5C6D}';
        Opt := Opt::Z;
        En := En::B;
        LI.Add(9);
        DI.Add(9, 'x');
        RR.Open(Database::"CSK Row");
        RR.Field(1).SetRange(91);
        LeafF.Set(907);
        Face := LeafF;
        ArrCU[1].Set(901);
        ArrCU[2].Set(902);
    end;

    procedure Kinds(WithCount: Boolean): Text
    begin
        exit(OwnKinds(WithCount));
    end;

    local procedure OwnKinds(WithCount: Boolean): Text
    var
        Tmp2: Record "CSK Row" temporary;
        R: Text;
    begin
        R := 'i=' + Format(I);
        R += ' b=' + Format(B, 0, 9) + ' d=' + Format(D, 0, 9) + ' t=' + T + ' c=' + C + ' dt=' + Format(Dt, 0, 9);
        if Dtm = 0DT then
            R += ' dtm=0DT'
        else
            R += ' dtm=' + Format(DT2Date(Dtm), 0, 9) + 'T' + Format(DT2Time(Dtm), 0, 9);
        R += ' g0=' + Format(IsNullGuid(G), 0, 9) + ' opt=' + Format(Opt, 0, 9) + ' en=' + Format(En.AsInteger()) + ' lbl=' + Lbl;
        R += ' li=' + Format(LI.Count()) + ' di=' + Format(DI.Count());
        R += ' rec=' + RowRec.GetFilters() + '/' + Format(RowRec."No.") + '/' + RowRec.Txt;
        if WithCount then
            R += '/' + Format(RowRec.Count());
        R += ' tmp=' + TmpRec.GetFilters() + '/' + Format(TmpRec.Count());
        Tmp2.Copy(TmpRec, true);
        Tmp2.Reset();
        R += '/' + Format(Tmp2.Count());
        R += ' rr=' + Try(1) + '/' + Try(2) + ' face=' + Try(3) + ' arr=' + Format(ArrCU[1].Get()) + ',' + Format(ArrCU[2].Get());
        exit(R);
    end;

    local procedure Try(Which: Integer): Text
    var
        R: Text;
    begin
        if TryRead(Which, R) then
            exit(R);
        exit('ERR: ' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryRead(Which: Integer; var R: Text)
    begin
        case Which of
            1:
                R := Format(RR.Number());
            2:
                R := RR.GetFilters();
            3:
                R := Format(Face.Get());
        end;
    end;
}

codeunit 88147 "CSK D5 Sess"
{
    SingleInstance = true;

    var
        Sale: Codeunit "CSK D5 Store";

    procedure Reset()
    begin
        Clear(Sale);
    end;

    procedure Start()
    begin
        Sale.Init(Sale);
    end;

    procedure GetSale(var S: Codeunit "CSK D5 Store")
    begin
        S := Sale;
    end;

    procedure Kinds(Lvl: Integer): Text
    begin
        exit(Sale.Kinds(Lvl, true));
    end;

    procedure SetupKinds(): Text
    begin
        exit(Sale.SetupKinds(true));
    end;

    procedure Links(): Text
    begin
        exit(Sale.Links());
    end;

    procedure ClearAllSess()
    begin
        ClearAll();
    end;
}

// A plain codeunit whose global Variant holds the store.
codeunit 88148 "CSK D5 VHolder"
{
    var
        V: Variant;

    procedure SetStore(X: Codeunit "CSK D5 Store")
    begin
        V := X;
    end;

    procedure StoreValue(): Text
    var
        X: Codeunit "CSK D5 Store";
    begin
        if not V.IsCodeunit() then
            exit('none');
        X := V;
        exit(Format(X.GetValue()));
    end;
}

// The owner of S is a plain codeunit (Subtype = Normal) that runs ClearAll.
codeunit 88149 "CSK D5 Owner"
{
    Subtype = Normal;

    var
        S: Codeunit "CSK D5 Store";
        Marker: Integer;

    procedure TakeFromSess()
    var
        Sess: Codeunit "CSK D5 Sess";
    begin
        Sess.GetSale(S);
    end;

    procedure MarkAll()
    begin
        S.SetValue(42);
        S.Mark();
        Marker := 1;
    end;

    procedure SetValue(NewValue: Integer)
    begin
        S.SetValue(NewValue);
    end;

    procedure State(): Text
    begin
        exit('marker=' + Format(Marker) + ' ' + S.Links());
    end;

    procedure ClearAllGlobals()
    begin
        ClearAll();
    end;
}

// The same as the plain owner, SingleInstance.
codeunit 88150 "CSK D5 SI Owner"
{
    SingleInstance = true;

    var
        S: Codeunit "CSK D5 Store";
        Marker: Integer;

    procedure Reset()
    begin
        Clear(S);
    end;

    procedure TakeFromSess()
    var
        Sess: Codeunit "CSK D5 Sess";
    begin
        Sess.GetSale(S);
    end;

    procedure MarkAll()
    begin
        S.SetValue(42);
        S.Mark();
        Marker := 1;
    end;

    procedure SetValue(NewValue: Integer)
    begin
        S.SetValue(NewValue);
    end;

    procedure State(): Text
    begin
        exit('marker=' + Format(Marker) + ' ' + S.Links());
    end;

    procedure ClearAllGlobals()
    begin
        ClearAll();
    end;
}

codeunit 88151 "CSK D5 Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        S: Codeunit "CSK D5 Store";
        VHG: Codeunit "CSK D5 VHolder";
        VG: Variant;
        Marker: Integer;

    local procedure Prepare()
    var
        Row: Record "CSK Row";
        Sess: Codeunit "CSK D5 Sess";
    begin
        Row.DeleteAll();
        Sess.Reset();
        Sess.Start();
        Clear(S);
        Sess.GetSale(S);
        S.SetValue(42);
        S.Mark();
        Marker := 1;
    end;

    local procedure Snap(var Observer: Codeunit "Probe Observer"; Prefix: Text; WithCount: Boolean)
    var
        Lvl: Integer;
    begin
        for Lvl := 0 to 5 do
            Observer.Observe(Prefix + ' L' + Format(Lvl), S.Kinds(Lvl, WithCount));
        Observer.Observe(Prefix + ' setup', S.SetupKinds(WithCount));
    end;

    local procedure SnapSess(var Observer: Codeunit "Probe Observer"; Prefix: Text)
    var
        Sess: Codeunit "CSK D5 Sess";
        Lvl: Integer;
    begin
        for Lvl := 0 to 5 do
            Observer.Observe(Prefix + ' L' + Format(Lvl), Sess.Kinds(Lvl));
        Observer.Observe(Prefix + ' setup', Sess.SetupKinds());
    end;

    local procedure LinksAfter(var Observer: Codeunit "Probe Observer")
    var
        Sess: Codeunit "CSK D5 Sess";
    begin
        Observer.Observe('sess links', Sess.Links());
        S.SetValue(7);
        Observer.Observe('S.SetValue(7) sess links', Sess.Links());
        S.SetViaDeep(8);
        Observer.Observe('S.SetViaDeep(8) s links', S.Links());
        Observer.Observe('S.SetViaDeep(8) sess links', Sess.Links());
    end;

    [Test]
    procedure Sess_ClearAll()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Prepare();
        Snap(Observer, 'pre s', true);
        ClearAll();
        Observer.Observe('marker', Format(Marker));
        Snap(Observer, 's', true);
        LinksAfter(Observer);
        Observer.Expect('pre s L0', 'v=42 i=10 myself=42 vself=42 b=true d=0.5 t=T0 c=C0 dt=2020-02-01 dtm=2020-02-01T12:00:00 g0=false opt=2 en=1 lbl=LBL li=1 di=1 rec=No.: 1/1/R0/1 tmp=No.: 1/1/2 rr=88120/No.: 1 face=7 arr=1,2');
        Observer.Expect('pre s L1', 'i=11 store=42 vself=42 b=true d=1.5 t=T1 c=C1 dt=2020-02-02 dtm=2020-02-02T12:00:00 g0=false opt=2 en=1 lbl=LBL li=1 di=1 rec=No.: 11/11/R1/1 tmp=No.: 1/1/2 rr=88120/No.: 11 face=107 arr=101,102');
        Observer.Expect('pre s L2', 'i=12 store=42 vself=42 b=true d=2.5 t=T2 c=C2 dt=2020-02-03 dtm=2020-02-03T12:00:00 g0=false opt=2 en=1 lbl=LBL li=1 di=1 rec=No.: 21/21/R2/1 tmp=No.: 1/1/2 rr=88120/No.: 21 face=207 arr=201,202');
        Observer.Expect('pre s L3', 'i=13 store=42 vself=42 b=true d=3.5 t=T3 c=C3 dt=2020-02-04 dtm=2020-02-04T12:00:00 g0=false opt=2 en=1 lbl=LBL li=1 di=1 rec=No.: 31/31/R3/1 tmp=No.: 1/1/2 rr=88120/No.: 31 face=307 arr=301,302');
        Observer.Expect('pre s L4', 'i=14 store=42 vself=42 b=true d=4.5 t=T4 c=C4 dt=2020-02-05 dtm=2020-02-05T12:00:00 g0=false opt=2 en=1 lbl=LBL li=1 di=1 rec=No.: 41/41/R4/1 tmp=No.: 1/1/2 rr=88120/No.: 41 face=407 arr=401,402');
        Observer.Expect('pre s L5', 'i=15 store=42 vself=42 b=true d=5.5 t=T5 c=C5 dt=2020-02-06 dtm=2020-02-06T12:00:00 g0=false opt=2 en=1 lbl=LBL li=1 di=1 rec=No.: 51/51/R5/1 tmp=No.: 1/1/2 rr=88120/No.: 51 face=507 arr=501,502');
        Observer.Expect('pre s setup', 'i=19 b=true d=9.5 t=T9 c=C9 dt=2020-02-10 dtm=2020-02-10T12:00:00 g0=false opt=2 en=1 lbl=LBL li=1 di=1 rec=No.: 91/91/R9/1 tmp=No.: 1/1/2 rr=88120/No.: 91 face=907 arr=901,902');
        Observer.Expect('marker', '0');
        Observer.Expect('s L0', 'v=0 i=0 myself=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//7 tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('s L1', 'i=0 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//7 tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('s L2', 'i=0 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//7 tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('s L3', 'i=0 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//7 tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('s L4', 'i=0 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//7 tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('s L5', 'i=0 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//7 tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('s setup', 'i=19 b=true d=9.5 t=T9 c=C9 dt=2020-02-10 dtm=2020-02-10T12:00:00 g0=false opt=2 en=1 lbl=LBL li=1 di=1 rec=No.: 91/91/R9/1 tmp=No.: 1/1/2 rr=88120/No.: 91 face=907 arr=901,902');
        Observer.Expect('sess links', 'v=0 myself=0 vs0=none l1=0 vs1=none l2=0 vs2=none l3=0 vs3=none l4=0 vs4=none l5=0 vs5=none');
        Observer.Expect('S.SetValue(7) sess links', 'v=7 myself=7 vs0=none l1=7 vs1=none l2=7 vs2=none l3=7 vs3=none l4=7 vs4=none l5=7 vs5=none');
        Observer.Expect('S.SetViaDeep(8) s links', 'v=8 myself=8 vs0=none l1=8 vs1=none l2=8 vs2=none l3=8 vs3=none l4=8 vs4=none l5=8 vs5=none');
        Observer.Expect('S.SetViaDeep(8) sess links', 'v=8 myself=8 vs0=none l1=8 vs1=none l2=8 vs2=none l3=8 vs3=none l4=8 vs4=none l5=8 vs5=none');
        Observer.Verify();
    end;

    // Handles taken before the ClearAll: a test local on the deepest level, on L1's Interface, array element and List, a Variant local holding the store, a plain codeunit holding the store in a global Variant (as a test local VHL and as a test global VHG).
    [Test]
    procedure Sess_Handles_ClearAll()
    var
        Observer: Codeunit "Probe Observer";
        Sess: Codeunit "CSK D5 Sess";
        Deep: Codeunit "CSK D5 L5";
        FaceH: Interface "CSK Face";
        ArrH: Codeunit "CSK Leaf";
        ListH: List of [Integer];
        VarL: Variant;
        VS: Codeunit "CSK D5 Store";
        VHL: Codeunit "CSK D5 VHolder";
    begin
        Prepare();
        S.GetDeep(Deep);
        S.GetFace1(FaceH);
        S.GetArr1(ArrH);
        S.GetList1(ListH);
        VarL := S;
        VHL.SetStore(S);
        VHG.SetStore(S);
        Observer.Observe('pre deep', Deep.OwnState());
        Observer.Observe('pre faceh', Format(FaceH.Get()));
        Observer.Observe('pre arrh', Format(ArrH.Get()));
        Observer.Observe('pre listh', Format(ListH.Count()));
        Observer.Observe('pre vhl', VHL.StoreValue());
        Observer.Observe('pre vhg', VHG.StoreValue());
        ClearAll();
        Observer.Observe('deep', Deep.OwnState());
        Deep.SetI(99);
        Observer.Observe('Deep.SetI(99) s deep', S.Kinds(5, false));
        Observer.Observe('faceh', Format(FaceH.Get()));
        Observer.Observe('s face1', S.FaceText1());
        FaceH.Set(55);
        Observer.Observe('FaceH.Set(55) s face1', S.FaceText1());
        Observer.Observe('arrh', Format(ArrH.Get()));
        ArrH.Set(66);
        Observer.Observe('ArrH.Set(66) s arr1', Format(S.ArrGet1()));
        Observer.Observe('listh', Format(ListH.Count()));
        ListH.Add(9);
        Observer.Observe('ListH.Add(9) s list1', Format(S.ListCount1()));
        Observer.Observe('varl iscodeunit', Format(VarL.IsCodeunit(), 0, 9));
        VS := VarL;
        Observer.Observe('varl', Format(VS.GetValue()));
        Observer.Observe('vhl', VHL.StoreValue());
        Observer.Observe('vhg', VHG.StoreValue());
        S.SetValue(5);
        Observer.Observe('S.SetValue(5) varl', Format(VS.GetValue()));
        Observer.Observe('S.SetValue(5) vhl', VHL.StoreValue());
        VS.SetValue(6);
        Observer.Observe('VS.SetValue(6) s links', S.Links());
        Observer.Observe('VS.SetValue(6) sess links', Sess.Links());
        Observer.Expect('pre deep', 'i=15 store=42 vself=42 b=true d=5.5 t=T5 c=C5 dt=2020-02-06 dtm=2020-02-06T12:00:00 g0=false opt=2 en=1 lbl=LBL li=1 di=1 rec=No.: 51/51/R5 tmp=No.: 1/1/2 rr=88120/No.: 51 face=507 arr=501,502');
        Observer.Expect('pre faceh', '107');
        Observer.Expect('pre arrh', '101');
        Observer.Expect('pre listh', '1');
        Observer.Expect('pre vhl', '42');
        Observer.Expect('pre vhg', '42');
        Observer.Expect('deep', 'i=0 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0/ tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('Deep.SetI(99) s deep', 'i=99 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0/ tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('faceh', '0');
        Observer.Expect('s face1', '0');
        Observer.Expect('FaceH.Set(55) s face1', '55');
        Observer.Expect('arrh', '0');
        Observer.Expect('ArrH.Set(66) s arr1', '66');
        Observer.Expect('listh', '1');
        Observer.Expect('ListH.Add(9) s list1', '0');
        Observer.Expect('varl iscodeunit', 'true');
        Observer.Expect('varl', '0');
        Observer.Expect('vhl', '0');
        Observer.Expect('vhg', 'none');
        Observer.Expect('S.SetValue(5) varl', '5');
        Observer.Expect('S.SetValue(5) vhl', '5');
        Observer.Expect('VS.SetValue(6) s links', 'v=6 myself=6 vs0=none l1=6 vs1=none l2=6 vs2=none l3=6 vs3=none l4=6 vs4=none l5=6 vs5=none');
        Observer.Expect('VS.SetValue(6) sess links', 'v=6 myself=6 vs0=none l1=6 vs1=none l2=6 vs2=none l3=6 vs3=none l4=6 vs4=none l5=6 vs5=none');
        Observer.Verify();
    end;

    // Never written: no Mark before the ClearAll (the Interfaces were never assigned).
    [Test]
    procedure Sess_Never_ClearAll()
    var
        Observer: Codeunit "Probe Observer";
        Sess: Codeunit "CSK D5 Sess";
        Row: Record "CSK Row";
    begin
        Row.DeleteAll();
        Sess.Reset();
        Sess.Start();
        Clear(S);
        Sess.GetSale(S);
        Marker := 1;
        ClearAll();
        Observer.Observe('marker', Format(Marker));
        Snap(Observer, 's', true);
        S.SetValue(7);
        Observer.Observe('S.SetValue(7) sess links', Sess.Links());
        Observer.Expect('marker', '0');
        Observer.Expect('s L0', 'v=0 i=0 myself=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//0 tmp=/0/0 rr=0/ERR: The record is not open. face=ERR: Interface not initialized arr=0,0');
        Observer.Expect('s L1', 'i=0 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//0 tmp=/0/0 rr=0/ERR: The record is not open. face=ERR: Interface not initialized arr=0,0');
        Observer.Expect('s L2', 'i=0 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//0 tmp=/0/0 rr=0/ERR: The record is not open. face=ERR: Interface not initialized arr=0,0');
        Observer.Expect('s L3', 'i=0 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//0 tmp=/0/0 rr=0/ERR: The record is not open. face=ERR: Interface not initialized arr=0,0');
        Observer.Expect('s L4', 'i=0 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//0 tmp=/0/0 rr=0/ERR: The record is not open. face=ERR: Interface not initialized arr=0,0');
        Observer.Expect('s L5', 'i=0 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//0 tmp=/0/0 rr=0/ERR: The record is not open. face=ERR: Interface not initialized arr=0,0');
        Observer.Expect('s setup', 'i=19 b=true d=9.5 t=T9 c=C9 dt=2020-02-10 dtm=2020-02-10T12:00:00 g0=false opt=2 en=1 lbl=LBL li=1 di=1 rec=No.: 91/91/R9/0 tmp=No.: 1/1/2 rr=88120/No.: 91 face=907 arr=901,902');
        Observer.Expect('S.SetValue(7) sess links', 'v=7 myself=7 vs0=none l1=7 vs1=none l2=7 vs2=none l3=7 vs3=none l4=7 vs4=none l5=7 vs5=none');
        Observer.Verify();
    end;

    // No session holder: only S holds the tree.
    [Test]
    procedure Only_ClearAll()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "CSK Row";
    begin
        Row.DeleteAll();
        Clear(S);
        S.Init(S);
        S.SetValue(42);
        S.Mark();
        Marker := 1;
        ClearAll();
        Observer.Observe('marker', Format(Marker));
        Snap(Observer, 's', true);
        S.SetViaDeep(8);
        Observer.Observe('S.SetViaDeep(8) s links', S.Links());
        Observer.Expect('marker', '0');
        Observer.Expect('s L0', 'v=0 i=0 myself=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//7 tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('s L1', 'i=0 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//7 tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('s L2', 'i=0 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//7 tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('s L3', 'i=0 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//7 tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('s L4', 'i=0 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//7 tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('s L5', 'i=0 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//7 tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('s setup', 'i=19 b=true d=9.5 t=T9 c=C9 dt=2020-02-10 dtm=2020-02-10T12:00:00 g0=false opt=2 en=1 lbl=LBL li=1 di=1 rec=No.: 91/91/R9/1 tmp=No.: 1/1/2 rr=88120/No.: 91 face=907 arr=901,902');
        Observer.Expect('S.SetViaDeep(8) s links', 'v=8 myself=8 vs0=none l1=8 vs1=none l2=8 vs2=none l3=8 vs3=none l4=8 vs4=none l5=8 vs5=none');
        Observer.Verify();
    end;

    // No session holder: the one other holder of the store is a test local Variant.
    [Test]
    procedure VarLocal_Only_ClearAll()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "CSK Row";
        VarL: Variant;
        VS: Codeunit "CSK D5 Store";
    begin
        Row.DeleteAll();
        Clear(S);
        S.Init(S);
        S.SetValue(42);
        S.Mark();
        Marker := 1;
        VarL := S;
        Observer.Observe('pre holder', Format(VarL.IsCodeunit(), 0, 9));
        ClearAll();
        Observer.Observe('marker', Format(Marker));
        Snap(Observer, 's', true);
        Observer.Observe('holder', Format(VarL.IsCodeunit(), 0, 9));
        VS := VarL;
        Observer.Observe('varl', Format(VS.GetValue()));
        S.SetValue(5);
        Observer.Observe('S.SetValue(5) varl', Format(VS.GetValue()));
        VS.SetValue(6);
        Observer.Observe('VS.SetValue(6) s links', S.Links());
        S.SetViaDeep(8);
        Observer.Observe('S.SetViaDeep(8) s links', S.Links());
        Observer.Expect('pre holder', 'true');
        Observer.Expect('marker', '0');
        Observer.Expect('s L0', 'v=0 i=0 myself=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//7 tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('s L1', 'i=0 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//7 tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('s L2', 'i=0 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//7 tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('s L3', 'i=0 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//7 tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('s L4', 'i=0 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//7 tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('s L5', 'i=0 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//7 tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('s setup', 'i=19 b=true d=9.5 t=T9 c=C9 dt=2020-02-10 dtm=2020-02-10T12:00:00 g0=false opt=2 en=1 lbl=LBL li=1 di=1 rec=No.: 91/91/R9/1 tmp=No.: 1/1/2 rr=88120/No.: 91 face=907 arr=901,902');
        Observer.Expect('holder', 'true');
        Observer.Expect('varl', '0');
        Observer.Expect('S.SetValue(5) varl', '5');
        Observer.Expect('VS.SetValue(6) s links', 'v=6 myself=6 vs0=none l1=6 vs1=none l2=6 vs2=none l3=6 vs3=none l4=6 vs4=none l5=6 vs5=none');
        Observer.Expect('S.SetViaDeep(8) s links', 'v=8 myself=8 vs0=none l1=8 vs1=none l2=8 vs2=none l3=8 vs3=none l4=8 vs4=none l5=8 vs5=none');
        Observer.Verify();
    end;

    // No session holder: the one other holder of the store is the global Variant of a plain codeunit that is a test local.
    [Test]
    procedure VarHolder_Only_ClearAll()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "CSK Row";
        VHL: Codeunit "CSK D5 VHolder";
    begin
        Row.DeleteAll();
        Clear(S);
        S.Init(S);
        S.SetValue(42);
        S.Mark();
        Marker := 1;
        VHL.SetStore(S);
        Observer.Observe('pre holder', VHL.StoreValue());
        ClearAll();
        Observer.Observe('marker', Format(Marker));
        Snap(Observer, 's', true);
        Observer.Observe('holder', VHL.StoreValue());
        S.SetValue(5);
        Observer.Observe('S.SetValue(5) holder', VHL.StoreValue());
        S.SetViaDeep(8);
        Observer.Observe('S.SetViaDeep(8) s links', S.Links());
        Observer.Expect('pre holder', '42');
        Observer.Expect('marker', '0');
        Observer.Expect('s L0', 'v=0 i=0 myself=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//7 tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('s L1', 'i=0 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//7 tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('s L2', 'i=0 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//7 tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('s L3', 'i=0 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//7 tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('s L4', 'i=0 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//7 tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('s L5', 'i=0 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//7 tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('s setup', 'i=19 b=true d=9.5 t=T9 c=C9 dt=2020-02-10 dtm=2020-02-10T12:00:00 g0=false opt=2 en=1 lbl=LBL li=1 di=1 rec=No.: 91/91/R9/1 tmp=No.: 1/1/2 rr=88120/No.: 91 face=907 arr=901,902');
        Observer.Expect('holder', '0');
        Observer.Expect('S.SetValue(5) holder', '5');
        Observer.Expect('S.SetViaDeep(8) s links', 'v=8 myself=8 vs0=none l1=8 vs1=none l2=8 vs2=none l3=8 vs3=none l4=8 vs4=none l5=8 vs5=none');
        Observer.Verify();
    end;

    // No session holder: the one other holder of the store is a test codeunit global Variant (the same ClearAll clears it).
    [Test]
    procedure VarGlobal_Only_ClearAll()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "CSK Row";
    begin
        Row.DeleteAll();
        Clear(S);
        S.Init(S);
        S.SetValue(42);
        S.Mark();
        Marker := 1;
        VG := S;
        Observer.Observe('pre holder', Format(VG.IsCodeunit(), 0, 9));
        ClearAll();
        Observer.Observe('marker', Format(Marker));
        Snap(Observer, 's', true);
        Observer.Observe('holder', Format(VG.IsCodeunit(), 0, 9));
        S.SetViaDeep(8);
        Observer.Observe('S.SetViaDeep(8) s links', S.Links());
        Observer.Expect('pre holder', 'true');
        Observer.Expect('marker', '0');
        Observer.Expect('s L0', 'v=0 i=0 myself=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//7 tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('s L1', 'i=0 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//7 tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('s L2', 'i=0 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//7 tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('s L3', 'i=0 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//7 tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('s L4', 'i=0 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//7 tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('s L5', 'i=0 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//7 tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('s setup', 'i=19 b=true d=9.5 t=T9 c=C9 dt=2020-02-10 dtm=2020-02-10T12:00:00 g0=false opt=2 en=1 lbl=LBL li=1 di=1 rec=No.: 91/91/R9/1 tmp=No.: 1/1/2 rr=88120/No.: 91 face=907 arr=901,902');
        Observer.Expect('holder', 'false');
        Observer.Expect('S.SetViaDeep(8) s links', 'v=8 myself=8 vs0=none l1=8 vs1=none l2=8 vs2=none l3=8 vs3=none l4=8 vs4=none l5=8 vs5=none');
        Observer.Verify();
    end;

    // Clear(S) in place of ClearAll.
    [Test]
    procedure Sess_Clear()
    var
        Observer: Codeunit "Probe Observer";
        Sess: Codeunit "CSK D5 Sess";
    begin
        Prepare();
        Clear(S);
        Observer.Observe('marker', Format(Marker));
        Snap(Observer, 's', true);
        SnapSess(Observer, 'sess');
        S.SetValue(7);
        Observer.Observe('S.SetValue(7) sess links', Sess.Links());
        Observer.Observe('S.SetValue(7) s links', S.Links());
        Observer.Expect('marker', '1');
        Observer.Expect('s L0', 'v=0 i=0 myself=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//7 tmp=/0/0 rr=0/ERR: The record is not open. face=ERR: Interface not initialized arr=0,0');
        Observer.Expect('s L1', 'i=0 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//7 tmp=/0/0 rr=0/ERR: The record is not open. face=ERR: Interface not initialized arr=0,0');
        Observer.Expect('s L2', 'i=0 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//7 tmp=/0/0 rr=0/ERR: The record is not open. face=ERR: Interface not initialized arr=0,0');
        Observer.Expect('s L3', 'i=0 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//7 tmp=/0/0 rr=0/ERR: The record is not open. face=ERR: Interface not initialized arr=0,0');
        Observer.Expect('s L4', 'i=0 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//7 tmp=/0/0 rr=0/ERR: The record is not open. face=ERR: Interface not initialized arr=0,0');
        Observer.Expect('s L5', 'i=0 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//7 tmp=/0/0 rr=0/ERR: The record is not open. face=ERR: Interface not initialized arr=0,0');
        Observer.Expect('s setup', 'i=19 b=true d=9.5 t=T9 c=C9 dt=2020-02-10 dtm=2020-02-10T12:00:00 g0=false opt=2 en=1 lbl=LBL li=1 di=1 rec=No.: 91/91/R9/1 tmp=No.: 1/1/2 rr=88120/No.: 91 face=907 arr=901,902');
        Observer.Expect('sess L0', 'v=42 i=10 myself=42 vself=42 b=true d=0.5 t=T0 c=C0 dt=2020-02-01 dtm=2020-02-01T12:00:00 g0=false opt=2 en=1 lbl=LBL li=1 di=1 rec=No.: 1/1/R0/1 tmp=No.: 1/1/2 rr=88120/No.: 1 face=7 arr=1,2');
        Observer.Expect('sess L1', 'i=11 store=42 vself=42 b=true d=1.5 t=T1 c=C1 dt=2020-02-02 dtm=2020-02-02T12:00:00 g0=false opt=2 en=1 lbl=LBL li=1 di=1 rec=No.: 11/11/R1/1 tmp=No.: 1/1/2 rr=88120/No.: 11 face=107 arr=101,102');
        Observer.Expect('sess L2', 'i=12 store=42 vself=42 b=true d=2.5 t=T2 c=C2 dt=2020-02-03 dtm=2020-02-03T12:00:00 g0=false opt=2 en=1 lbl=LBL li=1 di=1 rec=No.: 21/21/R2/1 tmp=No.: 1/1/2 rr=88120/No.: 21 face=207 arr=201,202');
        Observer.Expect('sess L3', 'i=13 store=42 vself=42 b=true d=3.5 t=T3 c=C3 dt=2020-02-04 dtm=2020-02-04T12:00:00 g0=false opt=2 en=1 lbl=LBL li=1 di=1 rec=No.: 31/31/R3/1 tmp=No.: 1/1/2 rr=88120/No.: 31 face=307 arr=301,302');
        Observer.Expect('sess L4', 'i=14 store=42 vself=42 b=true d=4.5 t=T4 c=C4 dt=2020-02-05 dtm=2020-02-05T12:00:00 g0=false opt=2 en=1 lbl=LBL li=1 di=1 rec=No.: 41/41/R4/1 tmp=No.: 1/1/2 rr=88120/No.: 41 face=407 arr=401,402');
        Observer.Expect('sess L5', 'i=15 store=42 vself=42 b=true d=5.5 t=T5 c=C5 dt=2020-02-06 dtm=2020-02-06T12:00:00 g0=false opt=2 en=1 lbl=LBL li=1 di=1 rec=No.: 51/51/R5/1 tmp=No.: 1/1/2 rr=88120/No.: 51 face=507 arr=501,502');
        Observer.Expect('sess setup', 'i=19 b=true d=9.5 t=T9 c=C9 dt=2020-02-10 dtm=2020-02-10T12:00:00 g0=false opt=2 en=1 lbl=LBL li=1 di=1 rec=No.: 91/91/R9/1 tmp=No.: 1/1/2 rr=88120/No.: 91 face=907 arr=901,902');
        Observer.Expect('S.SetValue(7) sess links', 'v=42 myself=42 vs0=42 l1=42 vs1=42 l2=42 vs2=42 l3=42 vs3=42 l4=42 vs4=42 l5=42 vs5=42');
        Observer.Expect('S.SetValue(7) s links', 'v=7 myself=0 vs0=none l1=0 vs1=none l2=0 vs2=none l3=0 vs3=none l4=0 vs4=none l5=0 vs5=none');
        Observer.Verify();
    end;

    // ClearAll runs inside the SingleInstance session codeunit that holds the store.
    [Test]
    procedure HolderClearAll()
    var
        Observer: Codeunit "Probe Observer";
        Sess: Codeunit "CSK D5 Sess";
    begin
        Prepare();
        Sess.ClearAllSess();
        Observer.Observe('marker', Format(Marker));
        Snap(Observer, 's', true);
        LinksAfter(Observer);
        Observer.Expect('marker', '1');
        Observer.Expect('s L0', 'v=0 i=0 myself=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//7 tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('s L1', 'i=0 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//7 tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('s L2', 'i=0 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//7 tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('s L3', 'i=0 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//7 tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('s L4', 'i=0 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//7 tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('s L5', 'i=0 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//7 tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('s setup', 'i=19 b=true d=9.5 t=T9 c=C9 dt=2020-02-10 dtm=2020-02-10T12:00:00 g0=false opt=2 en=1 lbl=LBL li=1 di=1 rec=No.: 91/91/R9/1 tmp=No.: 1/1/2 rr=88120/No.: 91 face=907 arr=901,902');
        Observer.Expect('sess links', 'v=0 myself=0 vs0=none l1=0 vs1=none l2=0 vs2=none l3=0 vs3=none l4=0 vs4=none l5=0 vs5=none');
        Observer.Expect('S.SetValue(7) sess links', 'v=7 myself=7 vs0=none l1=7 vs1=none l2=7 vs2=none l3=7 vs3=none l4=7 vs4=none l5=7 vs5=none');
        Observer.Expect('S.SetViaDeep(8) s links', 'v=8 myself=8 vs0=none l1=8 vs1=none l2=8 vs2=none l3=8 vs3=none l4=8 vs4=none l5=8 vs5=none');
        Observer.Expect('S.SetViaDeep(8) sess links', 'v=8 myself=8 vs0=none l1=8 vs1=none l2=8 vs2=none l3=8 vs3=none l4=8 vs4=none l5=8 vs5=none');
        Observer.Verify();
    end;

    // ClearAll runs inside the store itself.
    [Test]
    procedure StoreClearAllSelf()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Prepare();
        S.ClearAllSelf();
        Observer.Observe('marker', Format(Marker));
        Snap(Observer, 's', true);
        LinksAfter(Observer);
        Observer.Expect('marker', '1');
        Observer.Expect('s L0', 'v=0 i=0 myself=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//7 tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('s L1', 'i=0 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//7 tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('s L2', 'i=0 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//7 tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('s L3', 'i=0 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//7 tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('s L4', 'i=0 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//7 tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('s L5', 'i=0 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//7 tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('s setup', 'i=19 b=true d=9.5 t=T9 c=C9 dt=2020-02-10 dtm=2020-02-10T12:00:00 g0=false opt=2 en=1 lbl=LBL li=1 di=1 rec=No.: 91/91/R9/1 tmp=No.: 1/1/2 rr=88120/No.: 91 face=907 arr=901,902');
        Observer.Expect('sess links', 'v=0 myself=0 vs0=none l1=0 vs1=none l2=0 vs2=none l3=0 vs3=none l4=0 vs4=none l5=0 vs5=none');
        Observer.Expect('S.SetValue(7) sess links', 'v=7 myself=7 vs0=none l1=7 vs1=none l2=7 vs2=none l3=7 vs3=none l4=7 vs4=none l5=7 vs5=none');
        Observer.Expect('S.SetViaDeep(8) s links', 'v=8 myself=8 vs0=none l1=8 vs1=none l2=8 vs2=none l3=8 vs3=none l4=8 vs4=none l5=8 vs5=none');
        Observer.Expect('S.SetViaDeep(8) sess links', 'v=8 myself=8 vs0=none l1=8 vs1=none l2=8 vs2=none l3=8 vs3=none l4=8 vs4=none l5=8 vs5=none');
        Observer.Verify();
    end;

    // The owner of S is the plain owner codeunit; it takes S from the session codeunit and runs ClearAll.
    [Test]
    procedure PlainOwner_Sess_ClearAll()
    var
        Observer: Codeunit "Probe Observer";
        Sess: Codeunit "CSK D5 Sess";
        Row: Record "CSK Row";
        Owner: Codeunit "CSK D5 Owner";
    begin
        Row.DeleteAll();
        Sess.Reset();
        Sess.Start();
        Owner.TakeFromSess();
        Owner.MarkAll();
        Owner.ClearAllGlobals();
        Observer.Observe('owner', Owner.State());
        SnapSess(Observer, 'sess');
        Owner.SetValue(5);
        Observer.Observe('Owner.SetValue(5) sess links', Sess.Links());
        Observer.Expect('owner', 'marker=0 v=0 myself=0 vs0=none l1=0 vs1=none l2=0 vs2=none l3=0 vs3=none l4=0 vs4=none l5=0 vs5=none');
        Observer.Expect('sess L0', 'v=0 i=0 myself=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//7 tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('sess L1', 'i=0 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//7 tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('sess L2', 'i=0 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//7 tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('sess L3', 'i=0 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//7 tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('sess L4', 'i=0 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//7 tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('sess L5', 'i=0 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//7 tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('sess setup', 'i=19 b=true d=9.5 t=T9 c=C9 dt=2020-02-10 dtm=2020-02-10T12:00:00 g0=false opt=2 en=1 lbl=LBL li=1 di=1 rec=No.: 91/91/R9/1 tmp=No.: 1/1/2 rr=88120/No.: 91 face=907 arr=901,902');
        Observer.Expect('Owner.SetValue(5) sess links', 'v=5 myself=5 vs0=none l1=5 vs1=none l2=5 vs2=none l3=5 vs3=none l4=5 vs4=none l5=5 vs5=none');
        Observer.Verify();
    end;

    // The owner of S is the SingleInstance owner codeunit; it takes S from the session codeunit and runs ClearAll.
    [Test]
    procedure SIOwner_Sess_ClearAll()
    var
        Observer: Codeunit "Probe Observer";
        Sess: Codeunit "CSK D5 Sess";
        Row: Record "CSK Row";
        Owner: Codeunit "CSK D5 SI Owner";
    begin
        Row.DeleteAll();
        Sess.Reset();
        Sess.Start();
        Owner.Reset();
        Owner.TakeFromSess();
        Owner.MarkAll();
        Owner.ClearAllGlobals();
        Observer.Observe('owner', Owner.State());
        SnapSess(Observer, 'sess');
        Owner.SetValue(5);
        Observer.Observe('Owner.SetValue(5) sess links', Sess.Links());
        Observer.Expect('owner', 'marker=0 v=0 myself=0 vs0=none l1=0 vs1=none l2=0 vs2=none l3=0 vs3=none l4=0 vs4=none l5=0 vs5=none');
        Observer.Expect('sess L0', 'v=0 i=0 myself=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//7 tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('sess L1', 'i=0 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//7 tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('sess L2', 'i=0 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//7 tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('sess L3', 'i=0 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//7 tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('sess L4', 'i=0 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//7 tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('sess L5', 'i=0 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0//7 tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('sess setup', 'i=19 b=true d=9.5 t=T9 c=C9 dt=2020-02-10 dtm=2020-02-10T12:00:00 g0=false opt=2 en=1 lbl=LBL li=1 di=1 rec=No.: 91/91/R9/1 tmp=No.: 1/1/2 rr=88120/No.: 91 face=907 arr=901,902');
        Observer.Expect('Owner.SetValue(5) sess links', 'v=5 myself=5 vs0=none l1=5 vs1=none l2=5 vs2=none l3=5 vs3=none l4=5 vs4=none l5=5 vs5=none');
        Observer.Verify();
    end;

    // The test ends with ClearAll; the next test reads what is left.
    [Test]
    procedure Sess_ClearAllAtEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Prepare();
        Observer.Observe('pre marker', Format(Marker));
        ClearAll();
        Observer.Expect('pre marker', '1');
        Observer.Verify();
    end;

    // Reads the rows only through the variables (no table counts): the rows the previous test left depend on the test runner.
    [Test]
    procedure Sess_NextTest()
    var
        Observer: Codeunit "Probe Observer";
        Sess: Codeunit "CSK D5 Sess";
    begin
        Observer.Observe('marker', Format(Marker));
        Snap(Observer, 's', false);
        Observer.Observe('sess links', Sess.Links());
        S.SetValue(9);
        Observer.Observe('S.SetValue(9) sess links', Sess.Links());
        Observer.Expect('marker', '0');
        Observer.Expect('s L0', 'v=0 i=0 myself=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0/ tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('s L1', 'i=0 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0/ tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('s L2', 'i=0 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0/ tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('s L3', 'i=0 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0/ tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('s L4', 'i=0 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0/ tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('s L5', 'i=0 store=0 vself=none b=false d=0 t= c= dt= dtm=0DT g0=true opt=0 en=0 lbl=LBL li=0 di=0 rec=/0/ tmp=/2/2 rr=0/ERR: The record is not open. face=0 arr=0,0');
        Observer.Expect('s setup', 'i=19 b=true d=9.5 t=T9 c=C9 dt=2020-02-10 dtm=2020-02-10T12:00:00 g0=false opt=2 en=1 lbl=LBL li=1 di=1 rec=No.: 91/91/R9 tmp=No.: 1/1/2 rr=88120/No.: 91 face=907 arr=901,902');
        Observer.Expect('sess links', 'v=0 myself=0 vs0=none l1=0 vs1=none l2=0 vs2=none l3=0 vs3=none l4=0 vs4=none l5=0 vs5=none');
        Observer.Expect('S.SetValue(9) sess links', 'v=9 myself=9 vs0=none l1=9 vs1=none l2=9 vs2=none l3=9 vs3=none l4=9 vs4=none l5=9 vs5=none');
        Observer.Verify();
    end;

}
