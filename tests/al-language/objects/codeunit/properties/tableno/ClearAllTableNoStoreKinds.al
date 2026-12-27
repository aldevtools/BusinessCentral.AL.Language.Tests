// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-clearall-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); self-contained objects 89200 to 89225
// Probe: al-runner issue 6924 (a partner suite: "Sales-Post" and "Purch.-Post" hold "Gen. Jnl.-Post Line"); observed first, then asserted,
//   measured on BC 27.5, 28.5 and 29.0 (the same on all three). Extends ClearAllTempStoreTableNoStore.al (an UNSHARED TableNo store with
//   Integer, Boolean, Decimal, Code, Label, temporary records and a plain nested codeunit) to every other global kind. The first six (Integer, Boolean,
//   Decimal, Code, Label, plain nested codeunit with temporary rows) are also pinned by ClearAllTempStoreTableNoStore.al; they stay here because
//   the Scalar store holds them together with every other kind.
// Shape: ClearAll in an owner codeunit whose global holds a store that nothing else shares. Every store is a codeunit with a TableNo
//   ("CGK ... Store") with a temporary record "TempA" (two rows, one filter, a value in the buffer; "Scalar" has TempB too). Owners hold
//   one store and an Integer: "CGK <Kind> TableNo Owner" and "CGK <Kind> Plain Owner". Stores:
//   - Scalar: a record that read a row (Get), a record that inserted a row, a plain nested codeunit with a Integer and temporary rows, Date,
//     Time, DateTime, Guid, Option, Enum, BigInteger, Duration, Char, Text, Text[10], Code, Decimal, Integer, Boolean, List of [Integer],
//     List of [Text], a Label with MaxLength.
//   - Lists: List of [Integer, Text, Code[20], Decimal, Date, Guid, Boolean, BigInteger, Enum, DateTime, Time, Duration, Char].
//   - Arrays: array[3] of Integer, Text, Code[20], Decimal, Date, Boolean, Enum, Guid, DateTime, Option, BigInteger; array[2] of Text[10];
//     array[2, 3] of Integer.
//   - Dialog: a Dialog global, opened (Filled) or not opened (Empty); Extra tries Update, Close, Open, Update, Close.
//   - Si: a nested SingleInstance codeunit (an Integer, a Text, temporary rows); "other" reads it through a second variable.
//   - Man: a nested codeunit with EventSubscriberInstance = Manual (a counter of the events it received, an Integer, a Text,
//     temporary rows). Filled: bound by the store (BindSubscription(Sub)); Empty: not bound. Man_AliasBoundByTest: not bound by the
//     store, bound by the test through a variable that aliases the store's global. Extra pings the event, then tries Unbind and Bind.
//   Man_OwnerAlias_*: the nested manual subscriber bound by the OWNER (the codeunit that calls ClearAll on the store) through an alias it
//     holds (a codeunit variable assigned from the store's global), the store itself not binding it (StoreUnbound) or binding it too
//     (StoreBound: the owner's bind raises EventBinding "already been bound").
//   Cells: <Kind>_<TableNo|Plain>Owner_<Procedure|FilledByStoreRun>_<Filled|Empty> (ClearAll in an owner procedure; the store filled by its
//   procedure or by Run of the store), <Kind>_TableNoOwner_OnRun (ClearAll in the owner's OnRun), <Kind>_TableNoOwner_ClearAllInStore,
//   <Kind>_Extra_NoClear_* and _AfterClearAll_* (Dialog, Si, Man).
// Facts (the same on 27.5, 28.5 and 29.0, for the TableNo and the plain owner, in a procedure or OnRun, filled by procedure or Run):
//   - ClearAll in the owner resets the store in place. Every temporary record keeps its rows and loses filter and buffer values (an insert
//     after the ClearAll adds to the kept rows); the Label keeps its text (MaxLength changes nothing).
//   - Scalar: every scalar goes to its default (Date, Time and DateTime empty, null Guid, Option A, Enum None, BigInteger 0, Duration 0,
//     Char \u0000, Text and Code empty, Boolean No). Lists are empty (an Add after ClearAll gives 1); arrays reset element by element
//     (two dimensions too); the records that read and inserted a row lose filters and buffer, the database rows stay; the plain nested
//     codeunit goes to its defaults and keeps its temporary rows.
//   - Dialog: after ClearAll a Dialog that was open is closed ("The operation failed because the dialog box is not open." on Update and
//     Close, like one that was never opened); Open works again.
//   - Si: the SingleInstance nested codeunit keeps every value and its temporary rows (and buffer); a second variable reads the same.
//   - Man: the nested manual subscriber stays bound after ClearAll (the event reaches it) and is reset: its Integer and Text go to their
//     defaults, its counter restarts, its temporary rows stay; one bound through an alias of the store's global stays bound too; Unbind
//     and Bind work afterwards. An unbound one stays unbound. Unbind of an unbound one raises no error.
//   - ClearAll in the store itself resets the store the same way; the owner's Integer keeps its value.
//   - Man bound by the owner through its own alias (TableNo or plain owner, ClearAll in a procedure or in OnRun): the same as bound by the
//     store: it stays bound (ping after ClearAll reaches it, its counter restarts), its Integer and Text reset, its temporary rows
//     stay; the owner's alias reads the reset values; Unbind through the alias or through the store works, then Bind again.
//   - Dialog and Man, what is asserted: the Dialog state (Update, Close, Open after ClearAll) and the ping of the manual subscriber are asserted
//     for the TableNo owner, ClearAll in a procedure, store filled by its procedure (Dialog_Extra_*, Man_Extra_*, and the two
//     Dialog_TableNoOwner_Procedure_* and Man_TableNoOwner_Procedure_* cells). The other shapes (plain owner, OnRun, store filled by Run,
//     ClearAll in the store) call the same Extra() in each cell, but its value is not asserted (Observer.Ignore): not measured yet.
//     Their other values (counts, texts, temporary rows, hits) are asserted.
// BC versions: 27, 28, 29

table 89200 "CGK Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Txt; Text[30]) { }
        field(3; Mode; Integer) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

enum 89201 "CGK Kind"
{
    value(0; None) { }
    value(1; Alpha) { }
    value(2; Beta) { }
}

// nested SingleInstance codeunit: a value, a text and a temporary record with rows
codeunit 89202 "CGK Leaf SI"
{
    SingleInstance = true;

    var
        N: Integer;
        Txt: Text;
        Tmp: Record "CGK Row" temporary;

    procedure SetAll(NewN: Integer; NewTxt: Text; Rows: Integer)
    var
        Fmt: Codeunit "CGK Fmt";
    begin
        N := NewN;
        Txt := NewTxt;
        Fmt.FillRows(Tmp, Rows);
    end;

    procedure Wipe()
    begin
        N := 0;
        Txt := '';
        Tmp.Reset();
        Tmp.DeleteAll();
        Tmp.Init();
        Tmp."Entry No." := 0;
    end;

    procedure State(): Text
    var
        Fmt: Codeunit "CGK Fmt";
    begin
        exit('n=' + Format(N) + ' txt=' + Txt + ' tmp[' + Fmt.RowState(Tmp) + ']');
    end;
}

// nested codeunit with EventSubscriberInstance = Manual: a counter, a value, a text and a temporary record with rows
codeunit 89203 "CGK Leaf Man"
{
    EventSubscriberInstance = Manual;

    var
        N: Integer;
        Hits: Integer;
        Txt: Text;
        Tmp: Record "CGK Row" temporary;

    procedure SetAll(NewN: Integer; NewTxt: Text; Rows: Integer)
    var
        Fmt: Codeunit "CGK Fmt";
    begin
        N := NewN;
        Txt := NewTxt;
        Fmt.FillRows(Tmp, Rows);
    end;

    procedure State(): Text
    var
        Fmt: Codeunit "CGK Fmt";
    begin
        exit('n=' + Format(N) + ' hits=' + Format(Hits) + ' txt=' + Txt + ' tmp[' + Fmt.RowState(Tmp) + ']');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"CGK Events", 'OnPing', '', false, false)]
    local procedure HandlePing(var Reached: Integer)
    begin
        Reached += 1;
        Hits += 1;
    end;
}

codeunit 89204 "CGK Events"
{
    [IntegrationEvent(false, false)]
    procedure OnPing(var Reached: Integer)
    begin
    end;

    procedure Ping(): Integer
    var
        Reached: Integer;
    begin
        OnPing(Reached);
        exit(Reached);
    end;
}

// plain nested codeunit: a value and a temporary record with rows
codeunit 89205 "CGK Leaf Plain"
{
    var
        N: Integer;
        Tmp: Record "CGK Row" temporary;

    procedure SetAll(NewN: Integer; Rows: Integer)
    var
        Fmt: Codeunit "CGK Fmt";
    begin
        N := NewN;
        Fmt.FillRows(Tmp, Rows);
    end;

    procedure State(): Text
    var
        Fmt: Codeunit "CGK Fmt";
    begin
        exit('n=' + Format(N) + ' tmp[' + Fmt.RowState(Tmp) + ']');
    end;
}

codeunit 89225 "CGK Fmt"
{
    procedure FillRows(var T: Record "CGK Row" temporary; N: Integer)
    var
        I: Integer;
    begin
        T.Reset();
        T.DeleteAll();
        for I := 1 to N do begin
            T.Init();
            T."Entry No." := I;
            T.Txt := 'R' + Format(I);
            T.Insert();
        end;
    end;

    // leaves a filter and a value in the buffer
    procedure Dirty(var T: Record "CGK Row" temporary)
    begin
        T.Reset();
        T.SetRange("Entry No.", 1);
        T."Entry No." := 77;
        T.Txt := 'BUF';
    end;

    procedure AddRow(var T: Record "CGK Row" temporary)
    begin
        T.Init();
        T."Entry No." := 10;
        T.Txt := 'NEW';
        T.Insert();
    end;

    procedure RowState(var T: Record "CGK Row" temporary): Text
    var
        C: Record "CGK Row" temporary;
        Rows: Integer;
        Filt: Text;
        Buf: Text;
    begin
        Filt := T.GetFilters();
        Buf := Format(T."Entry No.") + '/' + T.Txt;
        Rows := T.Count();
        C.Copy(T, true);
        C.Reset();
        exit('rows=' + Format(Rows) + ' all=' + Format(C.Count()) + ' filt=' + Filt + ' buf=' + Buf);
    end;
}

// store: TableNo, the globals of kind Scalar; Mode 1 fills them, Mode 2 leaves them empty
codeunit 89206 "CGK Scalar Store"
{
    TableNo = "CGK Row";

    var
        TempA: Record "CGK Row" temporary;
        TempB: Record "CGK Row" temporary;
        Rd: Record "CGK Row";
        Ins: Record "CGK Row";
        Leaf: Codeunit "CGK Leaf Plain";
        DateV: Date;
        TimeV: Time;
        DtV: DateTime;
        GuidV: Guid;
        OptV: Option A,B,C;
        EnumV: Enum "CGK Kind";
        BigV: BigInteger;
        DurV: Duration;
        CharV: Char;
        TxtV: Text;
        TxtB: Text[10];
        CodeV: Code[20];
        DecV: Decimal;
        IntV: Integer;
        BoolV: Boolean;
        ListInt: List of [Integer];
        ListTxt: List of [Text];
        Lbl: Label 'kept', MaxLength = 10;

    procedure Prepare(Mode: Integer)
    var
        Fmt: Codeunit "CGK Fmt";
    begin
        TempA.Reset();
        TempA.DeleteAll();
        TempB.Reset();
        TempB.DeleteAll();
        if Mode = 1 then begin
            Fmt.FillRows(TempA, 3);
            Fmt.FillRows(TempB, 2);
            Rd.Get(1);
            Ins.Init();
            Ins."Entry No." := 50;
            Ins.Txt := 'INS';
            Ins.Insert();
            Leaf.SetAll(4, 2);
            DateV := DMY2Date(1, 2, 2024);
            TimeV := 123456T;
            DtV := CreateDateTime(DMY2Date(1, 2, 2024), 123456T);
            GuidV := '{11111111-2222-3333-4444-555555555555}';
            OptV := OptV::C;
            EnumV := EnumV::Beta;
            BigV := 5000000000L;
            DurV := 90000;
            CharV := 65;
            TxtV := 'MARK';
            TxtB := 'ABCDE';
            CodeV := 'CODE';
            DecV := 1.5;
            IntV := 7;
            BoolV := true;
            ListInt.Add(1);
            ListInt.Add(2);
            ListTxt.Add('a');
            ListTxt.Add('b');
        end;
        Fmt.Dirty(TempA);
        Fmt.Dirty(TempB);
        Rd.SetRange("Entry No.", 1);
        Ins.SetRange("Entry No.", 50);
    end;

    procedure AddAfter()
    var
        Fmt: Codeunit "CGK Fmt";
    begin
        Fmt.AddRow(TempA);
        Fmt.AddRow(TempB);
        ListInt.Add(9);
        ListTxt.Add('z');
    end;

    procedure State(): Text
    var
        Fmt: Codeunit "CGK Fmt";
        Db: Record "CGK Row";
    begin
        exit('a[' + Fmt.RowState(TempA) + '] b[' + Fmt.RowState(TempB) + '] rd=' + Format(Rd."Entry No.") + '/' + Rd.Txt + '/' + Rd.GetFilters() +
            ' ins=' + Format(Ins."Entry No.") + '/' + Ins.Txt + '/' + Ins.GetFilters() + ' dbrows=' + Format(Db.Count()) +
            ' leaf[' + Leaf.State() + '] date=' + Format(DateV, 0, 9) + ' time=' + Format(TimeV, 0, 9) + ' dt=' + Format(DtV, 0, 9) +
            ' guid=' + Format(GuidV, 0, 9) + ' opt=' + Format(OptV) + ' enum=' + Format(EnumV) + ' big=' + Format(BigV) +
            ' dur=' + Format(DurV, 0, 9) + ' char=' + Format(CharV, 0, 9) + ' txt=' + TxtV + ' txtb=' + TxtB + ' code=' + CodeV +
            ' dec=' + Format(DecV, 0, 9) + ' int=' + Format(IntV) + ' bool=' + Format(BoolV) + ' li=' + Format(ListInt.Count()) +
            ' lt=' + Format(ListTxt.Count()) + ' lbl=' + Lbl + ' lblmax=' + Format(StrLen(Lbl)));
    end;

    procedure Extra(): Text
    begin
        exit('');
    end;

    procedure StateShort(): Text
    var
        Fmt: Codeunit "CGK Fmt";
    begin
        exit('a[' + Fmt.RowState(TempA) + '] b[' + Fmt.RowState(TempB) + '] li=' + Format(ListInt.Count()) + ' lt=' + Format(ListTxt.Count()));
    end;

    trigger OnRun()
    begin
        Prepare(Rec.Mode);
    end;

    procedure StateAdd(): Text
    begin
        exit(StateShort());
    end;

    procedure ResetSelf()
    begin
        ClearAll();
    end;
}

// store: TableNo, the globals of kind Lists; Mode 1 fills them, Mode 2 leaves them empty
codeunit 89207 "CGK Lists Store"
{
    TableNo = "CGK Row";

    var
        TempA: Record "CGK Row" temporary;
        LInt: List of [Integer];
        LTxt: List of [Text];
        LCode: List of [Code[20]];
        LDec: List of [Decimal];
        LDate: List of [Date];
        LGuid: List of [Guid];
        LBool: List of [Boolean];
        LBig: List of [BigInteger];
        LEnum: List of [Enum "CGK Kind"];
        LDt: List of [DateTime];
        LTime: List of [Time];
        LDur: List of [Duration];
        LChar: List of [Char];

    procedure Prepare(Mode: Integer)
    var
        Fmt: Codeunit "CGK Fmt";
    begin
        TempA.Reset();
        TempA.DeleteAll();
        if Mode = 1 then begin
            Fmt.FillRows(TempA, 2);
            LInt.Add(1);
            LInt.Add(2);
            LTxt.Add('a');
            LTxt.Add('b');
            LCode.Add('C1');
            LCode.Add('C2');
            LDec.Add(1.5);
            LDec.Add(2.5);
            LDate.Add(DMY2Date(1, 2, 2024));
            LDate.Add(DMY2Date(2, 2, 2024));
            LGuid.Add('{11111111-2222-3333-4444-555555555555}');
            LGuid.Add('{11111111-2222-3333-4444-555555555556}');
            LBool.Add(true);
            LBool.Add(false);
            LBig.Add(5000000000L);
            LBig.Add(6000000000L);
            LEnum.Add(Enum::"CGK Kind"::Beta);
            LEnum.Add(Enum::"CGK Kind"::Alpha);
            LDt.Add(CreateDateTime(DMY2Date(1, 2, 2024), 123456T));
            LDt.Add(CreateDateTime(DMY2Date(2, 2, 2024), 123456T));
            LTime.Add(123456T);
            LTime.Add(133456T);
            LDur.Add(90000);
            LDur.Add(100000);
            LChar.Add(65);
            LChar.Add(66);
        end;
        Fmt.Dirty(TempA);
    end;

    procedure AddAfter()
    var
        Fmt: Codeunit "CGK Fmt";
    begin
        Fmt.AddRow(TempA);
        LInt.Add(9);
        LTxt.Add('z');
        LCode.Add('Z');
        LDec.Add(9);
        LDate.Add(DMY2Date(9, 9, 2024));
        LGuid.Add('{99999999-2222-3333-4444-555555555555}');
        LBool.Add(true);
        LBig.Add(9);
        LEnum.Add(Enum::"CGK Kind"::Alpha);
        LDt.Add(CreateDateTime(DMY2Date(9, 9, 2024), 090909T));
        LTime.Add(090909T);
        LDur.Add(9000);
        LChar.Add(66);
    end;

    local procedure One(Name: Text; Count: Integer; First: Text): Text
    begin
        if Count = 0 then
            exit(Name + '=0');
        exit(Name + '=' + Format(Count) + '/' + First);
    end;

    procedure State(): Text
    var
        Fmt: Codeunit "CGK Fmt";
        S: Text;
    begin
        S := 'a[' + Fmt.RowState(TempA) + ']';
        if LInt.Count() > 0 then S += ' int=' + Format(LInt.Count()) + '/' + Format(LInt.Get(1)) else S += ' int=0';
        if LTxt.Count() > 0 then S += ' txt=' + Format(LTxt.Count()) + '/' + LTxt.Get(1) else S += ' txt=0';
        if LCode.Count() > 0 then S += ' code=' + Format(LCode.Count()) + '/' + LCode.Get(1) else S += ' code=0';
        if LDec.Count() > 0 then S += ' dec=' + Format(LDec.Count()) + '/' + Format(LDec.Get(1), 0, 9) else S += ' dec=0';
        if LDate.Count() > 0 then S += ' date=' + Format(LDate.Count()) + '/' + Format(LDate.Get(1), 0, 9) else S += ' date=0';
        if LGuid.Count() > 0 then S += ' guid=' + Format(LGuid.Count()) + '/' + Format(LGuid.Get(1), 0, 9) else S += ' guid=0';
        if LBool.Count() > 0 then S += ' bool=' + Format(LBool.Count()) + '/' + Format(LBool.Get(1)) else S += ' bool=0';
        if LBig.Count() > 0 then S += ' big=' + Format(LBig.Count()) + '/' + Format(LBig.Get(1)) else S += ' big=0';
        if LEnum.Count() > 0 then S += ' enum=' + Format(LEnum.Count()) + '/' + Format(LEnum.Get(1)) else S += ' enum=0';
        if LDt.Count() > 0 then S += ' dt=' + Format(LDt.Count()) + '/' + Format(LDt.Get(1), 0, 9) else S += ' dt=0';
        if LTime.Count() > 0 then S += ' time=' + Format(LTime.Count()) + '/' + Format(LTime.Get(1), 0, 9) else S += ' time=0';
        if LDur.Count() > 0 then S += ' dur=' + Format(LDur.Count()) + '/' + Format(LDur.Get(1), 0, 9) else S += ' dur=0';
        if LChar.Count() > 0 then S += ' char=' + Format(LChar.Count()) + '/' + Format(LChar.Get(1), 0, 9) else S += ' char=0';
        exit(S);
    end;

    procedure Extra(): Text
    begin
        exit('');
    end;

    procedure StateShort(): Text
    var
        Fmt: Codeunit "CGK Fmt";
    begin
        exit('a[' + Fmt.RowState(TempA) + '] int=' + Format(LInt.Count()) + ' txt=' + Format(LTxt.Count()) + ' code=' + Format(LCode.Count()) + ' dec=' + Format(LDec.Count()) + ' date=' + Format(LDate.Count()) + ' guid=' + Format(LGuid.Count()) + ' bool=' + Format(LBool.Count()) + ' big=' + Format(LBig.Count()) + ' enum=' + Format(LEnum.Count()) + ' dt=' + Format(LDt.Count()) + ' time=' + Format(LTime.Count()) + ' dur=' + Format(LDur.Count()) + ' char=' + Format(LChar.Count()));
    end;

    trigger OnRun()
    begin
        Prepare(Rec.Mode);
    end;

    procedure StateAdd(): Text
    begin
        exit(StateShort());
    end;

    procedure ResetSelf()
    begin
        ClearAll();
    end;
}

// store: TableNo, the globals of kind Arrays; Mode 1 fills them, Mode 2 leaves them empty
codeunit 89208 "CGK Arrays Store"
{
    TableNo = "CGK Row";

    var
        TempA: Record "CGK Row" temporary;
        AInt: array[3] of Integer;
        ATxt: array[3] of Text;
        ATxtB: array[2] of Text[10];
        ACode: array[3] of Code[20];
        ADec: array[3] of Decimal;
        ADate: array[3] of Date;
        ABool: array[3] of Boolean;
        AEnum: array[3] of Enum "CGK Kind";
        AGuid: array[3] of Guid;
        ADt: array[3] of DateTime;
        AOpt: array[3] of Option A,B,C;
        ABig: array[3] of BigInteger;
        A2: array[2, 3] of Integer;

    procedure Prepare(Mode: Integer)
    var
        Fmt: Codeunit "CGK Fmt";
        I: Integer;
        J: Integer;
    begin
        TempA.Reset();
        TempA.DeleteAll();
        if Mode = 1 then begin
            Fmt.FillRows(TempA, 2);
            for I := 1 to 3 do begin
                AInt[I] := I * 10;
                ATxt[I] := 'T' + Format(I);
                ACode[I] := 'C' + Format(I);
                ADec[I] := I + 0.5;
                ADate[I] := DMY2Date(I, 2, 2024);
                ABool[I] := I <> 2;
                AEnum[I] := "CGK Kind".FromInteger(I mod 3);
                AGuid[I] := '{11111111-2222-3333-4444-55555555555' + Format(I) + '}';
                ADt[I] := CreateDateTime(DMY2Date(I, 2, 2024), 123456T);
                AOpt[I] := I mod 3;
                ABig[I] := 5000000000L + I;
                for J := 1 to 2 do
                    A2[J, I] := J * 100 + I;
            end;
            ATxtB[1] := 'AB';
            ATxtB[2] := 'CD';
        end;
        Fmt.Dirty(TempA);
    end;

    procedure AddAfter()
    var
        Fmt: Codeunit "CGK Fmt";
    begin
        Fmt.AddRow(TempA);
        AInt[2] := 99;
        ATxt[2] := 'z';
        A2[2, 2] := 99;
    end;

    procedure State(): Text
    var
        Fmt: Codeunit "CGK Fmt";
        I: Integer;
        J: Integer;
        S: Text;
    begin
        S := 'a[' + Fmt.RowState(TempA) + '] int=';
        for I := 1 to 3 do
            S += Format(AInt[I]) + ',';
        S += ' txt=';
        for I := 1 to 3 do
            S += ATxt[I] + ',';
        S += ' txtb=' + ATxtB[1] + ',' + ATxtB[2];
        S += ' code=';
        for I := 1 to 3 do
            S += ACode[I] + ',';
        S += ' dec=';
        for I := 1 to 3 do
            S += Format(ADec[I], 0, 9) + ',';
        S += ' date=';
        for I := 1 to 3 do
            S += Format(ADate[I], 0, 9) + ',';
        S += ' bool=';
        for I := 1 to 3 do
            S += Format(ABool[I]) + ',';
        S += ' enum=';
        for I := 1 to 3 do
            S += Format(AEnum[I]) + ',';
        S += ' guid=';
        for I := 1 to 3 do
            S += Format(AGuid[I], 0, 9) + ',';
        S += ' dt=';
        for I := 1 to 3 do
            S += Format(ADt[I], 0, 9) + ',';
        S += ' opt=';
        for I := 1 to 3 do
            S += Format(AOpt[I]) + ',';
        S += ' big=';
        for I := 1 to 3 do
            S += Format(ABig[I]) + ',';
        S += ' a2=';
        for I := 1 to 2 do
            for J := 1 to 3 do
                S += Format(A2[I, J]) + ',';
        exit(S);
    end;

    procedure Extra(): Text
    begin
        exit('');
    end;

    procedure StateShort(): Text
    var
        Fmt: Codeunit "CGK Fmt";
    begin
        exit('a[' + Fmt.RowState(TempA) + '] int2=' + Format(AInt[2]) + ' txt2=' + ATxt[2] + ' a22=' + Format(A2[2, 2]) + ' int1=' + Format(AInt[1]));
    end;

    trigger OnRun()
    begin
        Prepare(Rec.Mode);
    end;

    procedure StateAdd(): Text
    begin
        exit(StateShort());
    end;

    procedure ResetSelf()
    begin
        ClearAll();
    end;
}

// store: TableNo, the globals of kind Dialog; Mode 1 fills them, Mode 2 leaves them empty
codeunit 89209 "CGK Dialog Store"
{
    TableNo = "CGK Row";

    var
        TempA: Record "CGK Row" temporary;
        Dlg: Dialog;
        Num: Integer;

    procedure Prepare(Mode: Integer)
    var
        Fmt: Codeunit "CGK Fmt";
    begin
        TempA.Reset();
        TempA.DeleteAll();
        Fmt.FillRows(TempA, 2);
        Fmt.Dirty(TempA);
        Num := 3;
        if Mode = 1 then
            Dlg.Open('Working #1######');
    end;

    procedure AddAfter()
    var
        Fmt: Codeunit "CGK Fmt";
    begin
        Fmt.AddRow(TempA);
    end;

    procedure State(): Text
    var
        Fmt: Codeunit "CGK Fmt";
    begin
        exit('a[' + Fmt.RowState(TempA) + '] num=' + Format(Num));
    end;

    [TryFunction]
    local procedure TryUpdate()
    begin
        Dlg.Update(1, 5);
    end;

    [TryFunction]
    local procedure TryClose()
    begin
        Dlg.Close();
    end;

    [TryFunction]
    local procedure TryOpen()
    begin
        Dlg.Open('Again #1######');
    end;

    local procedure Result(Name: Text; Ok: Boolean): Text
    begin
        if Ok then
            exit(Name + '=ok;');
        exit(Name + '=err[' + GetLastErrorCode() + '|' + GetLastErrorText() + '];');
    end;

    procedure Extra(): Text
    var
        S: Text;
    begin
        ClearLastError();
        S := Result('update', TryUpdate());
        ClearLastError();
        S += Result('close', TryClose());
        ClearLastError();
        S += Result('open', TryOpen());
        ClearLastError();
        S += Result('update2', TryUpdate());
        ClearLastError();
        S += Result('close2', TryClose());
        exit(S);
    end;

    procedure StateShort(): Text
    begin
        exit(State());
    end;

    trigger OnRun()
    begin
        Prepare(Rec.Mode);
    end;

    procedure StateAdd(): Text
    begin
        exit(StateShort());
    end;

    procedure ResetSelf()
    begin
        ClearAll();
    end;
}

// store: TableNo, the globals of kind Si; Mode 1 fills them, Mode 2 leaves them empty
codeunit 89210 "CGK Si Store"
{
    TableNo = "CGK Row";

    var
        TempA: Record "CGK Row" temporary;
        Si: Codeunit "CGK Leaf SI";
        Num: Integer;

    procedure Prepare(Mode: Integer)
    var
        Fmt: Codeunit "CGK Fmt";
    begin
        TempA.Reset();
        TempA.DeleteAll();
        Fmt.FillRows(TempA, 2);
        Fmt.Dirty(TempA);
        Num := 3;
        if Mode = 1 then
            Si.SetAll(5, 'S', 2);
    end;

    procedure AddAfter()
    var
        Fmt: Codeunit "CGK Fmt";
    begin
        Fmt.AddRow(TempA);
    end;

    procedure State(): Text
    var
        Fmt: Codeunit "CGK Fmt";
    begin
        exit('a[' + Fmt.RowState(TempA) + '] num=' + Format(Num) + ' si[' + Si.State() + ']');
    end;

    procedure Extra(): Text
    var
        Other: Codeunit "CGK Leaf SI";
    begin
        exit('other[' + Other.State() + ']');
    end;

    procedure StateShort(): Text
    begin
        exit(State());
    end;

    trigger OnRun()
    begin
        Prepare(Rec.Mode);
    end;

    procedure StateAdd(): Text
    begin
        exit(StateShort());
    end;

    procedure ResetSelf()
    begin
        ClearAll();
    end;
}

// store: TableNo, the globals of kind Man; Mode 1 fills them, Mode 2 leaves them empty
codeunit 89211 "CGK Man Store"
{
    TableNo = "CGK Row";

    var
        TempA: Record "CGK Row" temporary;
        Sub: Codeunit "CGK Leaf Man";
        Events: Codeunit "CGK Events";
        Num: Integer;

    // Mode 1: nested manual subscriber bound by the store. Mode 2 and 3: not bound (3 is bound afterwards by the test through GetSub).
    procedure Prepare(Mode: Integer)
    var
        Fmt: Codeunit "CGK Fmt";
    begin
        TempA.Reset();
        TempA.DeleteAll();
        Fmt.FillRows(TempA, 2);
        Fmt.Dirty(TempA);
        Num := 3;
        Sub.SetAll(5, 'M', 2);
        if Mode = 1 then
            BindSubscription(Sub);
    end;

    procedure GetSub(var C: Codeunit "CGK Leaf Man")
    begin
        C := Sub;
    end;

    procedure Ping(): Integer
    begin
        exit(Events.Ping());
    end;

    procedure AddAfter()
    var
        Fmt: Codeunit "CGK Fmt";
    begin
        Fmt.AddRow(TempA);
    end;

    procedure State(): Text
    var
        Fmt: Codeunit "CGK Fmt";
    begin
        exit('a[' + Fmt.RowState(TempA) + '] num=' + Format(Num) + ' sub[' + Sub.State() + ']');
    end;

    [TryFunction]
    local procedure TryUnbind()
    begin
        UnbindSubscription(Sub);
    end;

    [TryFunction]
    local procedure TryBind()
    begin
        BindSubscription(Sub);
    end;

    local procedure Result(Name: Text; Ok: Boolean): Text
    begin
        if Ok then
            exit(Name + '=ok;');
        exit(Name + '=err[' + GetLastErrorCode() + '|' + GetLastErrorText() + '];');
    end;

    procedure Extra(): Text
    var
        S: Text;
    begin
        S := 'ping=' + Format(Events.Ping()) + ';';
        S += 'state[' + Sub.State() + '];';
        ClearLastError();
        S += Result('unbind', TryUnbind());
        S += 'ping2=' + Format(Events.Ping()) + ';';
        ClearLastError();
        S += Result('bind', TryBind());
        S += 'ping3=' + Format(Events.Ping()) + ';';
        exit(S);
    end;

    procedure StateShort(): Text
    begin
        exit(State());
    end;

    trigger OnRun()
    begin
        Prepare(Rec.Mode);
    end;

    procedure StateAdd(): Text
    begin
        exit(StateShort());
    end;

    procedure ResetSelf()
    begin
        ClearAll();
    end;
}

codeunit 89212 "CGK Scalar TableNo Owner"
{
    TableNo = "CGK Row";

    trigger OnRun()
    begin
        ClearAll();
    end;

    var
        Store: Codeunit "CGK Scalar Store";
        Cnt: Integer;

    procedure Prepare(Mode: Integer)
    begin
        Store.Prepare(Mode);
        Cnt := 7;
    end;

    procedure PrepareByRun(Mode: Integer)
    var
        Entry: Record "CGK Row";
    begin
        Entry.Mode := Mode;
        Store.Run(Entry);
        Cnt := 7;
    end;

    procedure ResetState()
    begin
        ClearAll();
    end;

    procedure ResetStore()
    begin
        Store.ResetSelf();
    end;

    procedure AddAfter()
    begin
        Store.AddAfter();
    end;

    procedure State(): Text
    begin
        exit(Store.State() + ' cnt=' + Format(Cnt));
    end;

    procedure Extra(): Text
    begin
        exit(Store.Extra());
    end;

    procedure StateAdd(): Text
    begin
        exit(Store.StateAdd() + ' cnt=' + Format(Cnt));
    end;
}

codeunit 89218 "CGK Scalar Plain Owner"
{

    var
        Store: Codeunit "CGK Scalar Store";
        Cnt: Integer;

    procedure Prepare(Mode: Integer)
    begin
        Store.Prepare(Mode);
        Cnt := 7;
    end;

    procedure PrepareByRun(Mode: Integer)
    var
        Entry: Record "CGK Row";
    begin
        Entry.Mode := Mode;
        Store.Run(Entry);
        Cnt := 7;
    end;

    procedure ResetState()
    begin
        ClearAll();
    end;

    procedure ResetStore()
    begin
        Store.ResetSelf();
    end;

    procedure AddAfter()
    begin
        Store.AddAfter();
    end;

    procedure State(): Text
    begin
        exit(Store.State() + ' cnt=' + Format(Cnt));
    end;

    procedure Extra(): Text
    begin
        exit(Store.Extra());
    end;

    procedure StateAdd(): Text
    begin
        exit(Store.StateAdd() + ' cnt=' + Format(Cnt));
    end;
}

codeunit 89213 "CGK Lists TableNo Owner"
{
    TableNo = "CGK Row";

    trigger OnRun()
    begin
        ClearAll();
    end;

    var
        Store: Codeunit "CGK Lists Store";
        Cnt: Integer;

    procedure Prepare(Mode: Integer)
    begin
        Store.Prepare(Mode);
        Cnt := 7;
    end;

    procedure PrepareByRun(Mode: Integer)
    var
        Entry: Record "CGK Row";
    begin
        Entry.Mode := Mode;
        Store.Run(Entry);
        Cnt := 7;
    end;

    procedure ResetState()
    begin
        ClearAll();
    end;

    procedure ResetStore()
    begin
        Store.ResetSelf();
    end;

    procedure AddAfter()
    begin
        Store.AddAfter();
    end;

    procedure State(): Text
    begin
        exit(Store.State() + ' cnt=' + Format(Cnt));
    end;

    procedure Extra(): Text
    begin
        exit(Store.Extra());
    end;

    procedure StateAdd(): Text
    begin
        exit(Store.StateAdd() + ' cnt=' + Format(Cnt));
    end;
}

codeunit 89219 "CGK Lists Plain Owner"
{

    var
        Store: Codeunit "CGK Lists Store";
        Cnt: Integer;

    procedure Prepare(Mode: Integer)
    begin
        Store.Prepare(Mode);
        Cnt := 7;
    end;

    procedure PrepareByRun(Mode: Integer)
    var
        Entry: Record "CGK Row";
    begin
        Entry.Mode := Mode;
        Store.Run(Entry);
        Cnt := 7;
    end;

    procedure ResetState()
    begin
        ClearAll();
    end;

    procedure ResetStore()
    begin
        Store.ResetSelf();
    end;

    procedure AddAfter()
    begin
        Store.AddAfter();
    end;

    procedure State(): Text
    begin
        exit(Store.State() + ' cnt=' + Format(Cnt));
    end;

    procedure Extra(): Text
    begin
        exit(Store.Extra());
    end;

    procedure StateAdd(): Text
    begin
        exit(Store.StateAdd() + ' cnt=' + Format(Cnt));
    end;
}

codeunit 89214 "CGK Arrays TableNo Owner"
{
    TableNo = "CGK Row";

    trigger OnRun()
    begin
        ClearAll();
    end;

    var
        Store: Codeunit "CGK Arrays Store";
        Cnt: Integer;

    procedure Prepare(Mode: Integer)
    begin
        Store.Prepare(Mode);
        Cnt := 7;
    end;

    procedure PrepareByRun(Mode: Integer)
    var
        Entry: Record "CGK Row";
    begin
        Entry.Mode := Mode;
        Store.Run(Entry);
        Cnt := 7;
    end;

    procedure ResetState()
    begin
        ClearAll();
    end;

    procedure ResetStore()
    begin
        Store.ResetSelf();
    end;

    procedure AddAfter()
    begin
        Store.AddAfter();
    end;

    procedure State(): Text
    begin
        exit(Store.State() + ' cnt=' + Format(Cnt));
    end;

    procedure Extra(): Text
    begin
        exit(Store.Extra());
    end;

    procedure StateAdd(): Text
    begin
        exit(Store.StateAdd() + ' cnt=' + Format(Cnt));
    end;
}

codeunit 89220 "CGK Arrays Plain Owner"
{

    var
        Store: Codeunit "CGK Arrays Store";
        Cnt: Integer;

    procedure Prepare(Mode: Integer)
    begin
        Store.Prepare(Mode);
        Cnt := 7;
    end;

    procedure PrepareByRun(Mode: Integer)
    var
        Entry: Record "CGK Row";
    begin
        Entry.Mode := Mode;
        Store.Run(Entry);
        Cnt := 7;
    end;

    procedure ResetState()
    begin
        ClearAll();
    end;

    procedure ResetStore()
    begin
        Store.ResetSelf();
    end;

    procedure AddAfter()
    begin
        Store.AddAfter();
    end;

    procedure State(): Text
    begin
        exit(Store.State() + ' cnt=' + Format(Cnt));
    end;

    procedure Extra(): Text
    begin
        exit(Store.Extra());
    end;

    procedure StateAdd(): Text
    begin
        exit(Store.StateAdd() + ' cnt=' + Format(Cnt));
    end;
}

codeunit 89215 "CGK Dialog TableNo Owner"
{
    TableNo = "CGK Row";

    trigger OnRun()
    begin
        ClearAll();
    end;

    var
        Store: Codeunit "CGK Dialog Store";
        Cnt: Integer;

    procedure Prepare(Mode: Integer)
    begin
        Store.Prepare(Mode);
        Cnt := 7;
    end;

    procedure PrepareByRun(Mode: Integer)
    var
        Entry: Record "CGK Row";
    begin
        Entry.Mode := Mode;
        Store.Run(Entry);
        Cnt := 7;
    end;

    procedure ResetState()
    begin
        ClearAll();
    end;

    procedure ResetStore()
    begin
        Store.ResetSelf();
    end;

    procedure AddAfter()
    begin
        Store.AddAfter();
    end;

    procedure State(): Text
    begin
        exit(Store.State() + ' cnt=' + Format(Cnt));
    end;

    procedure Extra(): Text
    begin
        exit(Store.Extra());
    end;

    procedure StateAdd(): Text
    begin
        exit(Store.StateAdd() + ' cnt=' + Format(Cnt));
    end;
}

codeunit 89221 "CGK Dialog Plain Owner"
{

    var
        Store: Codeunit "CGK Dialog Store";
        Cnt: Integer;

    procedure Prepare(Mode: Integer)
    begin
        Store.Prepare(Mode);
        Cnt := 7;
    end;

    procedure PrepareByRun(Mode: Integer)
    var
        Entry: Record "CGK Row";
    begin
        Entry.Mode := Mode;
        Store.Run(Entry);
        Cnt := 7;
    end;

    procedure ResetState()
    begin
        ClearAll();
    end;

    procedure ResetStore()
    begin
        Store.ResetSelf();
    end;

    procedure AddAfter()
    begin
        Store.AddAfter();
    end;

    procedure State(): Text
    begin
        exit(Store.State() + ' cnt=' + Format(Cnt));
    end;

    procedure Extra(): Text
    begin
        exit(Store.Extra());
    end;

    procedure StateAdd(): Text
    begin
        exit(Store.StateAdd() + ' cnt=' + Format(Cnt));
    end;
}

codeunit 89216 "CGK Si TableNo Owner"
{
    TableNo = "CGK Row";

    trigger OnRun()
    begin
        ClearAll();
    end;

    var
        Store: Codeunit "CGK Si Store";
        Cnt: Integer;

    procedure Prepare(Mode: Integer)
    begin
        Store.Prepare(Mode);
        Cnt := 7;
    end;

    procedure PrepareByRun(Mode: Integer)
    var
        Entry: Record "CGK Row";
    begin
        Entry.Mode := Mode;
        Store.Run(Entry);
        Cnt := 7;
    end;

    procedure ResetState()
    begin
        ClearAll();
    end;

    procedure ResetStore()
    begin
        Store.ResetSelf();
    end;

    procedure AddAfter()
    begin
        Store.AddAfter();
    end;

    procedure State(): Text
    begin
        exit(Store.State() + ' cnt=' + Format(Cnt));
    end;

    procedure Extra(): Text
    begin
        exit(Store.Extra());
    end;

    procedure StateAdd(): Text
    begin
        exit(Store.StateAdd() + ' cnt=' + Format(Cnt));
    end;
}

codeunit 89222 "CGK Si Plain Owner"
{

    var
        Store: Codeunit "CGK Si Store";
        Cnt: Integer;

    procedure Prepare(Mode: Integer)
    begin
        Store.Prepare(Mode);
        Cnt := 7;
    end;

    procedure PrepareByRun(Mode: Integer)
    var
        Entry: Record "CGK Row";
    begin
        Entry.Mode := Mode;
        Store.Run(Entry);
        Cnt := 7;
    end;

    procedure ResetState()
    begin
        ClearAll();
    end;

    procedure ResetStore()
    begin
        Store.ResetSelf();
    end;

    procedure AddAfter()
    begin
        Store.AddAfter();
    end;

    procedure State(): Text
    begin
        exit(Store.State() + ' cnt=' + Format(Cnt));
    end;

    procedure Extra(): Text
    begin
        exit(Store.Extra());
    end;

    procedure StateAdd(): Text
    begin
        exit(Store.StateAdd() + ' cnt=' + Format(Cnt));
    end;
}

codeunit 89217 "CGK Man TableNo Owner"
{
    TableNo = "CGK Row";

    trigger OnRun()
    begin
        ClearAll();
    end;

    var
        Store: Codeunit "CGK Man Store";
        Cnt: Integer;

    procedure GetSub(var C: Codeunit "CGK Leaf Man")
    begin
        Store.GetSub(C);
    end;

    procedure Ping(): Integer
    begin
        exit(Store.Ping());
    end;

    procedure Prepare(Mode: Integer)
    begin
        Store.Prepare(Mode);
        Cnt := 7;
    end;

    procedure PrepareByRun(Mode: Integer)
    var
        Entry: Record "CGK Row";
    begin
        Entry.Mode := Mode;
        Store.Run(Entry);
        Cnt := 7;
    end;

    procedure ResetState()
    begin
        ClearAll();
    end;

    procedure ResetStore()
    begin
        Store.ResetSelf();
    end;

    procedure AddAfter()
    begin
        Store.AddAfter();
    end;

    procedure State(): Text
    begin
        exit(Store.State() + ' cnt=' + Format(Cnt));
    end;

    procedure Extra(): Text
    begin
        exit(Store.Extra());
    end;

    procedure StateAdd(): Text
    begin
        exit(Store.StateAdd() + ' cnt=' + Format(Cnt));
    end;

    var
        Alias: Codeunit "CGK Leaf Man";

    [TryFunction]
    local procedure TryBindAlias()
    begin
        BindSubscription(Alias);
    end;

    [TryFunction]
    local procedure TryUnbindAlias()
    begin
        UnbindSubscription(Alias);
    end;

    local procedure AliasResult(Name: Text; Ok: Boolean): Text
    begin
        if Ok then
            exit(Name + '=ok;');
        exit(Name + '=err[' + GetLastErrorCode() + '|' + GetLastErrorText() + '];');
    end;

    // the owner binds the store's nested manual subscriber through an alias it holds itself
    procedure PrepareBoundByOwner(Mode: Integer): Text
    begin
        Store.Prepare(Mode);
        Cnt := 7;
        Store.GetSub(Alias);
        ClearLastError();
        exit(AliasResult('bind', TryBindAlias()));
    end;

    procedure AliasState(): Text
    begin
        exit(Alias.State());
    end;

    procedure ExtraViaAlias(): Text
    var
        S: Text;
    begin
        S := 'ping=' + Format(Store.Ping()) + ';';
        S += 'state[' + Alias.State() + '];';
        ClearLastError();
        S += AliasResult('unbind', TryUnbindAlias());
        S += 'ping2=' + Format(Store.Ping()) + ';';
        ClearLastError();
        S += AliasResult('bind', TryBindAlias());
        S += 'ping3=' + Format(Store.Ping()) + ';';
        exit(S);
    end;
}

codeunit 89223 "CGK Man Plain Owner"
{

    var
        Store: Codeunit "CGK Man Store";
        Cnt: Integer;

    procedure GetSub(var C: Codeunit "CGK Leaf Man")
    begin
        Store.GetSub(C);
    end;

    procedure Ping(): Integer
    begin
        exit(Store.Ping());
    end;

    procedure Prepare(Mode: Integer)
    begin
        Store.Prepare(Mode);
        Cnt := 7;
    end;

    procedure PrepareByRun(Mode: Integer)
    var
        Entry: Record "CGK Row";
    begin
        Entry.Mode := Mode;
        Store.Run(Entry);
        Cnt := 7;
    end;

    procedure ResetState()
    begin
        ClearAll();
    end;

    procedure ResetStore()
    begin
        Store.ResetSelf();
    end;

    procedure AddAfter()
    begin
        Store.AddAfter();
    end;

    procedure State(): Text
    begin
        exit(Store.State() + ' cnt=' + Format(Cnt));
    end;

    procedure Extra(): Text
    begin
        exit(Store.Extra());
    end;

    procedure StateAdd(): Text
    begin
        exit(Store.StateAdd() + ' cnt=' + Format(Cnt));
    end;

    var
        Alias: Codeunit "CGK Leaf Man";

    [TryFunction]
    local procedure TryBindAlias()
    begin
        BindSubscription(Alias);
    end;

    [TryFunction]
    local procedure TryUnbindAlias()
    begin
        UnbindSubscription(Alias);
    end;

    local procedure AliasResult(Name: Text; Ok: Boolean): Text
    begin
        if Ok then
            exit(Name + '=ok;');
        exit(Name + '=err[' + GetLastErrorCode() + '|' + GetLastErrorText() + '];');
    end;

    // the owner binds the store's nested manual subscriber through an alias it holds itself
    procedure PrepareBoundByOwner(Mode: Integer): Text
    begin
        Store.Prepare(Mode);
        Cnt := 7;
        Store.GetSub(Alias);
        ClearLastError();
        exit(AliasResult('bind', TryBindAlias()));
    end;

    procedure AliasState(): Text
    begin
        exit(Alias.State());
    end;

    procedure ExtraViaAlias(): Text
    var
        S: Text;
    begin
        S := 'ping=' + Format(Store.Ping()) + ';';
        S += 'state[' + Alias.State() + '];';
        ClearLastError();
        S += AliasResult('unbind', TryUnbindAlias());
        S += 'ping2=' + Format(Store.Ping()) + ';';
        ClearLastError();
        S += AliasResult('bind', TryBindAlias());
        S += 'ping3=' + Format(Store.Ping()) + ';';
        exit(S);
    end;
}

codeunit 89224 "CGK ClearAll Kinds Tests"
{
    Subtype = Test;

    local procedure Setup()
    var
        Row: Record "CGK Row";
        Si: Codeunit "CGK Leaf SI";
    begin
        Row.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row.Txt := 'persist';
        Row.Insert();
        Si.Wipe();
    end;

    [Test]
    procedure Scalar_TableNoOwner_Procedure_Filled()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Scalar TableNo Owner";
    begin
        Setup();
        R.Prepare(1);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        R.AddAfter();
        Observer.Observe('after insert', R.StateAdd());
        Observer.Expect('before', 'a[rows=1 all=3 filt=Entry No.: 1 buf=77/BUF] b[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] rd=1/persist/Entry No.: 1 ins=50/INS/Entry No.: 50 dbrows=2 leaf[n=4 tmp[rows=2 all=2 filt= buf=2/R2]] date=2024-02-01 time=12:34:56 dt=2024-02-01T12:34:56Z guid={11111111-2222-3333-4444-555555555555} opt=C enum=Beta big=5000000000 dur=P0DT0H1M30.0S char=A txt=MARK txtb=ABCDE code=CODE dec=1.5 int=7 bool=Yes li=2 lt=2 lbl=kept lblmax=4 cnt=7');
        Observer.Expect('after', 'a[rows=3 all=3 filt= buf=0/] b[rows=2 all=2 filt= buf=0/] rd=0// ins=0// dbrows=2 leaf[n=0 tmp[rows=2 all=2 filt= buf=0/]] date= time= dt= guid={00000000-0000-0000-0000-000000000000} opt=A enum=None big=0 dur=P0DT0H0M0.0S char=\u0000 txt= txtb= code= dec=0 int=0 bool=No li=0 lt=0 lbl=kept lblmax=4 cnt=0');
        Observer.Expect('after insert', 'a[rows=4 all=4 filt= buf=10/NEW] b[rows=3 all=3 filt= buf=10/NEW] li=1 lt=1 cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Scalar_TableNoOwner_Procedure_Empty()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Scalar TableNo Owner";
    begin
        Setup();
        R.Prepare(2);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        R.AddAfter();
        Observer.Observe('after insert', R.StateAdd());
        Observer.Expect('before', 'a[rows=0 all=0 filt=Entry No.: 1 buf=77/BUF] b[rows=0 all=0 filt=Entry No.: 1 buf=77/BUF] rd=0//Entry No.: 1 ins=0//Entry No.: 50 dbrows=1 leaf[n=0 tmp[rows=0 all=0 filt= buf=0/]] date= time= dt= guid={00000000-0000-0000-0000-000000000000} opt=A enum=None big=0 dur=P0DT0H0M0.0S char=\u0000 txt= txtb= code= dec=0 int=0 bool=No li=0 lt=0 lbl=kept lblmax=4 cnt=7');
        Observer.Expect('after', 'a[rows=0 all=0 filt= buf=0/] b[rows=0 all=0 filt= buf=0/] rd=0// ins=0// dbrows=1 leaf[n=0 tmp[rows=0 all=0 filt= buf=0/]] date= time= dt= guid={00000000-0000-0000-0000-000000000000} opt=A enum=None big=0 dur=P0DT0H0M0.0S char=\u0000 txt= txtb= code= dec=0 int=0 bool=No li=0 lt=0 lbl=kept lblmax=4 cnt=0');
        Observer.Expect('after insert', 'a[rows=1 all=1 filt= buf=10/NEW] b[rows=1 all=1 filt= buf=10/NEW] li=1 lt=1 cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Scalar_TableNoOwner_FilledByStoreRun_Filled()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Scalar TableNo Owner";
    begin
        Setup();
        R.PrepareByRun(1);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        R.AddAfter();
        Observer.Observe('after insert', R.StateAdd());
        Observer.Expect('before', 'a[rows=1 all=3 filt=Entry No.: 1 buf=77/BUF] b[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] rd=1/persist/Entry No.: 1 ins=50/INS/Entry No.: 50 dbrows=2 leaf[n=4 tmp[rows=2 all=2 filt= buf=2/R2]] date=2024-02-01 time=12:34:56 dt=2024-02-01T12:34:56Z guid={11111111-2222-3333-4444-555555555555} opt=C enum=Beta big=5000000000 dur=P0DT0H1M30.0S char=A txt=MARK txtb=ABCDE code=CODE dec=1.5 int=7 bool=Yes li=2 lt=2 lbl=kept lblmax=4 cnt=7');
        Observer.Expect('after', 'a[rows=3 all=3 filt= buf=0/] b[rows=2 all=2 filt= buf=0/] rd=0// ins=0// dbrows=2 leaf[n=0 tmp[rows=2 all=2 filt= buf=0/]] date= time= dt= guid={00000000-0000-0000-0000-000000000000} opt=A enum=None big=0 dur=P0DT0H0M0.0S char=\u0000 txt= txtb= code= dec=0 int=0 bool=No li=0 lt=0 lbl=kept lblmax=4 cnt=0');
        Observer.Expect('after insert', 'a[rows=4 all=4 filt= buf=10/NEW] b[rows=3 all=3 filt= buf=10/NEW] li=1 lt=1 cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Scalar_TableNoOwner_FilledByStoreRun_Empty()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Scalar TableNo Owner";
    begin
        Setup();
        R.PrepareByRun(2);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        R.AddAfter();
        Observer.Observe('after insert', R.StateAdd());
        Observer.Expect('before', 'a[rows=0 all=0 filt=Entry No.: 1 buf=77/BUF] b[rows=0 all=0 filt=Entry No.: 1 buf=77/BUF] rd=0//Entry No.: 1 ins=0//Entry No.: 50 dbrows=1 leaf[n=0 tmp[rows=0 all=0 filt= buf=0/]] date= time= dt= guid={00000000-0000-0000-0000-000000000000} opt=A enum=None big=0 dur=P0DT0H0M0.0S char=\u0000 txt= txtb= code= dec=0 int=0 bool=No li=0 lt=0 lbl=kept lblmax=4 cnt=7');
        Observer.Expect('after', 'a[rows=0 all=0 filt= buf=0/] b[rows=0 all=0 filt= buf=0/] rd=0// ins=0// dbrows=1 leaf[n=0 tmp[rows=0 all=0 filt= buf=0/]] date= time= dt= guid={00000000-0000-0000-0000-000000000000} opt=A enum=None big=0 dur=P0DT0H0M0.0S char=\u0000 txt= txtb= code= dec=0 int=0 bool=No li=0 lt=0 lbl=kept lblmax=4 cnt=0');
        Observer.Expect('after insert', 'a[rows=1 all=1 filt= buf=10/NEW] b[rows=1 all=1 filt= buf=10/NEW] li=1 lt=1 cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Scalar_PlainOwner_Procedure_Filled()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Scalar Plain Owner";
    begin
        Setup();
        R.Prepare(1);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        R.AddAfter();
        Observer.Observe('after insert', R.StateAdd());
        Observer.Expect('before', 'a[rows=1 all=3 filt=Entry No.: 1 buf=77/BUF] b[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] rd=1/persist/Entry No.: 1 ins=50/INS/Entry No.: 50 dbrows=2 leaf[n=4 tmp[rows=2 all=2 filt= buf=2/R2]] date=2024-02-01 time=12:34:56 dt=2024-02-01T12:34:56Z guid={11111111-2222-3333-4444-555555555555} opt=C enum=Beta big=5000000000 dur=P0DT0H1M30.0S char=A txt=MARK txtb=ABCDE code=CODE dec=1.5 int=7 bool=Yes li=2 lt=2 lbl=kept lblmax=4 cnt=7');
        Observer.Expect('after', 'a[rows=3 all=3 filt= buf=0/] b[rows=2 all=2 filt= buf=0/] rd=0// ins=0// dbrows=2 leaf[n=0 tmp[rows=2 all=2 filt= buf=0/]] date= time= dt= guid={00000000-0000-0000-0000-000000000000} opt=A enum=None big=0 dur=P0DT0H0M0.0S char=\u0000 txt= txtb= code= dec=0 int=0 bool=No li=0 lt=0 lbl=kept lblmax=4 cnt=0');
        Observer.Expect('after insert', 'a[rows=4 all=4 filt= buf=10/NEW] b[rows=3 all=3 filt= buf=10/NEW] li=1 lt=1 cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Scalar_PlainOwner_Procedure_Empty()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Scalar Plain Owner";
    begin
        Setup();
        R.Prepare(2);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        R.AddAfter();
        Observer.Observe('after insert', R.StateAdd());
        Observer.Expect('before', 'a[rows=0 all=0 filt=Entry No.: 1 buf=77/BUF] b[rows=0 all=0 filt=Entry No.: 1 buf=77/BUF] rd=0//Entry No.: 1 ins=0//Entry No.: 50 dbrows=1 leaf[n=0 tmp[rows=0 all=0 filt= buf=0/]] date= time= dt= guid={00000000-0000-0000-0000-000000000000} opt=A enum=None big=0 dur=P0DT0H0M0.0S char=\u0000 txt= txtb= code= dec=0 int=0 bool=No li=0 lt=0 lbl=kept lblmax=4 cnt=7');
        Observer.Expect('after', 'a[rows=0 all=0 filt= buf=0/] b[rows=0 all=0 filt= buf=0/] rd=0// ins=0// dbrows=1 leaf[n=0 tmp[rows=0 all=0 filt= buf=0/]] date= time= dt= guid={00000000-0000-0000-0000-000000000000} opt=A enum=None big=0 dur=P0DT0H0M0.0S char=\u0000 txt= txtb= code= dec=0 int=0 bool=No li=0 lt=0 lbl=kept lblmax=4 cnt=0');
        Observer.Expect('after insert', 'a[rows=1 all=1 filt= buf=10/NEW] b[rows=1 all=1 filt= buf=10/NEW] li=1 lt=1 cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Scalar_PlainOwner_FilledByStoreRun_Filled()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Scalar Plain Owner";
    begin
        Setup();
        R.PrepareByRun(1);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        R.AddAfter();
        Observer.Observe('after insert', R.StateAdd());
        Observer.Expect('before', 'a[rows=1 all=3 filt=Entry No.: 1 buf=77/BUF] b[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] rd=1/persist/Entry No.: 1 ins=50/INS/Entry No.: 50 dbrows=2 leaf[n=4 tmp[rows=2 all=2 filt= buf=2/R2]] date=2024-02-01 time=12:34:56 dt=2024-02-01T12:34:56Z guid={11111111-2222-3333-4444-555555555555} opt=C enum=Beta big=5000000000 dur=P0DT0H1M30.0S char=A txt=MARK txtb=ABCDE code=CODE dec=1.5 int=7 bool=Yes li=2 lt=2 lbl=kept lblmax=4 cnt=7');
        Observer.Expect('after', 'a[rows=3 all=3 filt= buf=0/] b[rows=2 all=2 filt= buf=0/] rd=0// ins=0// dbrows=2 leaf[n=0 tmp[rows=2 all=2 filt= buf=0/]] date= time= dt= guid={00000000-0000-0000-0000-000000000000} opt=A enum=None big=0 dur=P0DT0H0M0.0S char=\u0000 txt= txtb= code= dec=0 int=0 bool=No li=0 lt=0 lbl=kept lblmax=4 cnt=0');
        Observer.Expect('after insert', 'a[rows=4 all=4 filt= buf=10/NEW] b[rows=3 all=3 filt= buf=10/NEW] li=1 lt=1 cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Scalar_PlainOwner_FilledByStoreRun_Empty()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Scalar Plain Owner";
    begin
        Setup();
        R.PrepareByRun(2);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        R.AddAfter();
        Observer.Observe('after insert', R.StateAdd());
        Observer.Expect('before', 'a[rows=0 all=0 filt=Entry No.: 1 buf=77/BUF] b[rows=0 all=0 filt=Entry No.: 1 buf=77/BUF] rd=0//Entry No.: 1 ins=0//Entry No.: 50 dbrows=1 leaf[n=0 tmp[rows=0 all=0 filt= buf=0/]] date= time= dt= guid={00000000-0000-0000-0000-000000000000} opt=A enum=None big=0 dur=P0DT0H0M0.0S char=\u0000 txt= txtb= code= dec=0 int=0 bool=No li=0 lt=0 lbl=kept lblmax=4 cnt=7');
        Observer.Expect('after', 'a[rows=0 all=0 filt= buf=0/] b[rows=0 all=0 filt= buf=0/] rd=0// ins=0// dbrows=1 leaf[n=0 tmp[rows=0 all=0 filt= buf=0/]] date= time= dt= guid={00000000-0000-0000-0000-000000000000} opt=A enum=None big=0 dur=P0DT0H0M0.0S char=\u0000 txt= txtb= code= dec=0 int=0 bool=No li=0 lt=0 lbl=kept lblmax=4 cnt=0');
        Observer.Expect('after insert', 'a[rows=1 all=1 filt= buf=10/NEW] b[rows=1 all=1 filt= buf=10/NEW] li=1 lt=1 cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Scalar_TableNoOwner_OnRun()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Scalar TableNo Owner";
        Entry: Record "CGK Row";
    begin
        Setup();
        R.Prepare(1);
        Observer.Observe('before', R.State());
        R.Run(Entry);
        Observer.Observe('after', R.State());
        Observer.Expect('before', 'a[rows=1 all=3 filt=Entry No.: 1 buf=77/BUF] b[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] rd=1/persist/Entry No.: 1 ins=50/INS/Entry No.: 50 dbrows=2 leaf[n=4 tmp[rows=2 all=2 filt= buf=2/R2]] date=2024-02-01 time=12:34:56 dt=2024-02-01T12:34:56Z guid={11111111-2222-3333-4444-555555555555} opt=C enum=Beta big=5000000000 dur=P0DT0H1M30.0S char=A txt=MARK txtb=ABCDE code=CODE dec=1.5 int=7 bool=Yes li=2 lt=2 lbl=kept lblmax=4 cnt=7');
        Observer.Expect('after', 'a[rows=3 all=3 filt= buf=0/] b[rows=2 all=2 filt= buf=0/] rd=0// ins=0// dbrows=2 leaf[n=0 tmp[rows=2 all=2 filt= buf=0/]] date= time= dt= guid={00000000-0000-0000-0000-000000000000} opt=A enum=None big=0 dur=P0DT0H0M0.0S char=\u0000 txt= txtb= code= dec=0 int=0 bool=No li=0 lt=0 lbl=kept lblmax=4 cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Scalar_TableNoOwner_ClearAllInStore()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Scalar TableNo Owner";
    begin
        Setup();
        R.Prepare(1);
        Observer.Observe('before', R.State());
        R.ResetStore();
        Observer.Observe('after', R.State());
        Observer.Expect('before', 'a[rows=1 all=3 filt=Entry No.: 1 buf=77/BUF] b[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] rd=1/persist/Entry No.: 1 ins=50/INS/Entry No.: 50 dbrows=2 leaf[n=4 tmp[rows=2 all=2 filt= buf=2/R2]] date=2024-02-01 time=12:34:56 dt=2024-02-01T12:34:56Z guid={11111111-2222-3333-4444-555555555555} opt=C enum=Beta big=5000000000 dur=P0DT0H1M30.0S char=A txt=MARK txtb=ABCDE code=CODE dec=1.5 int=7 bool=Yes li=2 lt=2 lbl=kept lblmax=4 cnt=7');
        Observer.Expect('after', 'a[rows=3 all=3 filt= buf=0/] b[rows=2 all=2 filt= buf=0/] rd=0// ins=0// dbrows=2 leaf[n=0 tmp[rows=2 all=2 filt= buf=0/]] date= time= dt= guid={00000000-0000-0000-0000-000000000000} opt=A enum=None big=0 dur=P0DT0H0M0.0S char=\u0000 txt= txtb= code= dec=0 int=0 bool=No li=0 lt=0 lbl=kept lblmax=4 cnt=7');
        Observer.Verify();
    end;

    [Test]
    procedure Lists_TableNoOwner_Procedure_Filled()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Lists TableNo Owner";
    begin
        Setup();
        R.Prepare(1);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        R.AddAfter();
        Observer.Observe('after insert', R.StateAdd());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] int=2/1 txt=2/a code=2/C1 dec=2/1.5 date=2/2024-02-01 guid=2/{11111111-2222-3333-4444-555555555555} bool=2/Yes big=2/5000000000 enum=2/Beta dt=2/2024-02-01T12:34:56Z time=2/12:34:56 dur=2/P0DT0H1M30.0S char=2/A cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] int=0 txt=0 code=0 dec=0 date=0 guid=0 bool=0 big=0 enum=0 dt=0 time=0 dur=0 char=0 cnt=0');
        Observer.Expect('after insert', 'a[rows=3 all=3 filt= buf=10/NEW] int=1 txt=1 code=1 dec=1 date=1 guid=1 bool=1 big=1 enum=1 dt=1 time=1 dur=1 char=1 cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lists_TableNoOwner_Procedure_Empty()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Lists TableNo Owner";
    begin
        Setup();
        R.Prepare(2);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        R.AddAfter();
        Observer.Observe('after insert', R.StateAdd());
        Observer.Expect('before', 'a[rows=0 all=0 filt=Entry No.: 1 buf=77/BUF] int=0 txt=0 code=0 dec=0 date=0 guid=0 bool=0 big=0 enum=0 dt=0 time=0 dur=0 char=0 cnt=7');
        Observer.Expect('after', 'a[rows=0 all=0 filt= buf=0/] int=0 txt=0 code=0 dec=0 date=0 guid=0 bool=0 big=0 enum=0 dt=0 time=0 dur=0 char=0 cnt=0');
        Observer.Expect('after insert', 'a[rows=1 all=1 filt= buf=10/NEW] int=1 txt=1 code=1 dec=1 date=1 guid=1 bool=1 big=1 enum=1 dt=1 time=1 dur=1 char=1 cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lists_TableNoOwner_FilledByStoreRun_Filled()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Lists TableNo Owner";
    begin
        Setup();
        R.PrepareByRun(1);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        R.AddAfter();
        Observer.Observe('after insert', R.StateAdd());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] int=2/1 txt=2/a code=2/C1 dec=2/1.5 date=2/2024-02-01 guid=2/{11111111-2222-3333-4444-555555555555} bool=2/Yes big=2/5000000000 enum=2/Beta dt=2/2024-02-01T12:34:56Z time=2/12:34:56 dur=2/P0DT0H1M30.0S char=2/A cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] int=0 txt=0 code=0 dec=0 date=0 guid=0 bool=0 big=0 enum=0 dt=0 time=0 dur=0 char=0 cnt=0');
        Observer.Expect('after insert', 'a[rows=3 all=3 filt= buf=10/NEW] int=1 txt=1 code=1 dec=1 date=1 guid=1 bool=1 big=1 enum=1 dt=1 time=1 dur=1 char=1 cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lists_TableNoOwner_FilledByStoreRun_Empty()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Lists TableNo Owner";
    begin
        Setup();
        R.PrepareByRun(2);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        R.AddAfter();
        Observer.Observe('after insert', R.StateAdd());
        Observer.Expect('before', 'a[rows=0 all=0 filt=Entry No.: 1 buf=77/BUF] int=0 txt=0 code=0 dec=0 date=0 guid=0 bool=0 big=0 enum=0 dt=0 time=0 dur=0 char=0 cnt=7');
        Observer.Expect('after', 'a[rows=0 all=0 filt= buf=0/] int=0 txt=0 code=0 dec=0 date=0 guid=0 bool=0 big=0 enum=0 dt=0 time=0 dur=0 char=0 cnt=0');
        Observer.Expect('after insert', 'a[rows=1 all=1 filt= buf=10/NEW] int=1 txt=1 code=1 dec=1 date=1 guid=1 bool=1 big=1 enum=1 dt=1 time=1 dur=1 char=1 cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lists_PlainOwner_Procedure_Filled()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Lists Plain Owner";
    begin
        Setup();
        R.Prepare(1);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        R.AddAfter();
        Observer.Observe('after insert', R.StateAdd());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] int=2/1 txt=2/a code=2/C1 dec=2/1.5 date=2/2024-02-01 guid=2/{11111111-2222-3333-4444-555555555555} bool=2/Yes big=2/5000000000 enum=2/Beta dt=2/2024-02-01T12:34:56Z time=2/12:34:56 dur=2/P0DT0H1M30.0S char=2/A cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] int=0 txt=0 code=0 dec=0 date=0 guid=0 bool=0 big=0 enum=0 dt=0 time=0 dur=0 char=0 cnt=0');
        Observer.Expect('after insert', 'a[rows=3 all=3 filt= buf=10/NEW] int=1 txt=1 code=1 dec=1 date=1 guid=1 bool=1 big=1 enum=1 dt=1 time=1 dur=1 char=1 cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lists_PlainOwner_Procedure_Empty()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Lists Plain Owner";
    begin
        Setup();
        R.Prepare(2);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        R.AddAfter();
        Observer.Observe('after insert', R.StateAdd());
        Observer.Expect('before', 'a[rows=0 all=0 filt=Entry No.: 1 buf=77/BUF] int=0 txt=0 code=0 dec=0 date=0 guid=0 bool=0 big=0 enum=0 dt=0 time=0 dur=0 char=0 cnt=7');
        Observer.Expect('after', 'a[rows=0 all=0 filt= buf=0/] int=0 txt=0 code=0 dec=0 date=0 guid=0 bool=0 big=0 enum=0 dt=0 time=0 dur=0 char=0 cnt=0');
        Observer.Expect('after insert', 'a[rows=1 all=1 filt= buf=10/NEW] int=1 txt=1 code=1 dec=1 date=1 guid=1 bool=1 big=1 enum=1 dt=1 time=1 dur=1 char=1 cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lists_PlainOwner_FilledByStoreRun_Filled()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Lists Plain Owner";
    begin
        Setup();
        R.PrepareByRun(1);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        R.AddAfter();
        Observer.Observe('after insert', R.StateAdd());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] int=2/1 txt=2/a code=2/C1 dec=2/1.5 date=2/2024-02-01 guid=2/{11111111-2222-3333-4444-555555555555} bool=2/Yes big=2/5000000000 enum=2/Beta dt=2/2024-02-01T12:34:56Z time=2/12:34:56 dur=2/P0DT0H1M30.0S char=2/A cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] int=0 txt=0 code=0 dec=0 date=0 guid=0 bool=0 big=0 enum=0 dt=0 time=0 dur=0 char=0 cnt=0');
        Observer.Expect('after insert', 'a[rows=3 all=3 filt= buf=10/NEW] int=1 txt=1 code=1 dec=1 date=1 guid=1 bool=1 big=1 enum=1 dt=1 time=1 dur=1 char=1 cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lists_PlainOwner_FilledByStoreRun_Empty()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Lists Plain Owner";
    begin
        Setup();
        R.PrepareByRun(2);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        R.AddAfter();
        Observer.Observe('after insert', R.StateAdd());
        Observer.Expect('before', 'a[rows=0 all=0 filt=Entry No.: 1 buf=77/BUF] int=0 txt=0 code=0 dec=0 date=0 guid=0 bool=0 big=0 enum=0 dt=0 time=0 dur=0 char=0 cnt=7');
        Observer.Expect('after', 'a[rows=0 all=0 filt= buf=0/] int=0 txt=0 code=0 dec=0 date=0 guid=0 bool=0 big=0 enum=0 dt=0 time=0 dur=0 char=0 cnt=0');
        Observer.Expect('after insert', 'a[rows=1 all=1 filt= buf=10/NEW] int=1 txt=1 code=1 dec=1 date=1 guid=1 bool=1 big=1 enum=1 dt=1 time=1 dur=1 char=1 cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lists_TableNoOwner_OnRun()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Lists TableNo Owner";
        Entry: Record "CGK Row";
    begin
        Setup();
        R.Prepare(1);
        Observer.Observe('before', R.State());
        R.Run(Entry);
        Observer.Observe('after', R.State());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] int=2/1 txt=2/a code=2/C1 dec=2/1.5 date=2/2024-02-01 guid=2/{11111111-2222-3333-4444-555555555555} bool=2/Yes big=2/5000000000 enum=2/Beta dt=2/2024-02-01T12:34:56Z time=2/12:34:56 dur=2/P0DT0H1M30.0S char=2/A cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] int=0 txt=0 code=0 dec=0 date=0 guid=0 bool=0 big=0 enum=0 dt=0 time=0 dur=0 char=0 cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Lists_TableNoOwner_ClearAllInStore()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Lists TableNo Owner";
    begin
        Setup();
        R.Prepare(1);
        Observer.Observe('before', R.State());
        R.ResetStore();
        Observer.Observe('after', R.State());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] int=2/1 txt=2/a code=2/C1 dec=2/1.5 date=2/2024-02-01 guid=2/{11111111-2222-3333-4444-555555555555} bool=2/Yes big=2/5000000000 enum=2/Beta dt=2/2024-02-01T12:34:56Z time=2/12:34:56 dur=2/P0DT0H1M30.0S char=2/A cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] int=0 txt=0 code=0 dec=0 date=0 guid=0 bool=0 big=0 enum=0 dt=0 time=0 dur=0 char=0 cnt=7');
        Observer.Verify();
    end;

    [Test]
    procedure Arrays_TableNoOwner_Procedure_Filled()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Arrays TableNo Owner";
    begin
        Setup();
        R.Prepare(1);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        R.AddAfter();
        Observer.Observe('after insert', R.StateAdd());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] int=10,20,30, txt=T1,T2,T3, txtb=AB,CD code=C1,C2,C3, dec=1.5,2.5,3.5, date=2024-02-01,2024-02-02,2024-02-03, bool=Yes,No,Yes, enum=Alpha,Beta,None, guid={11111111-2222-3333-4444-555555555551},{11111111-2222-3333-4444-555555555552},{11111111-2222-3333-4444-555555555553}, dt=2024-02-01T12:34:56Z,2024-02-02T12:34:56Z,2024-02-03T12:34:56Z, opt=B,C,A, big=5000000001,5000000002,5000000003, a2=101,102,103,201,202,203, cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] int=0,0,0, txt=,,, txtb=, code=,,, dec=0,0,0, date=,,, bool=No,No,No, enum=None,None,None, guid={00000000-0000-0000-0000-000000000000},{00000000-0000-0000-0000-000000000000},{00000000-0000-0000-0000-000000000000}, dt=,,, opt=A,A,A, big=0,0,0, a2=0,0,0,0,0,0, cnt=0');
        Observer.Expect('after insert', 'a[rows=3 all=3 filt= buf=10/NEW] int2=99 txt2=z a22=99 int1=0 cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Arrays_TableNoOwner_Procedure_Empty()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Arrays TableNo Owner";
    begin
        Setup();
        R.Prepare(2);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        R.AddAfter();
        Observer.Observe('after insert', R.StateAdd());
        Observer.Expect('before', 'a[rows=0 all=0 filt=Entry No.: 1 buf=77/BUF] int=0,0,0, txt=,,, txtb=, code=,,, dec=0,0,0, date=,,, bool=No,No,No, enum=None,None,None, guid={00000000-0000-0000-0000-000000000000},{00000000-0000-0000-0000-000000000000},{00000000-0000-0000-0000-000000000000}, dt=,,, opt=A,A,A, big=0,0,0, a2=0,0,0,0,0,0, cnt=7');
        Observer.Expect('after', 'a[rows=0 all=0 filt= buf=0/] int=0,0,0, txt=,,, txtb=, code=,,, dec=0,0,0, date=,,, bool=No,No,No, enum=None,None,None, guid={00000000-0000-0000-0000-000000000000},{00000000-0000-0000-0000-000000000000},{00000000-0000-0000-0000-000000000000}, dt=,,, opt=A,A,A, big=0,0,0, a2=0,0,0,0,0,0, cnt=0');
        Observer.Expect('after insert', 'a[rows=1 all=1 filt= buf=10/NEW] int2=99 txt2=z a22=99 int1=0 cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Arrays_TableNoOwner_FilledByStoreRun_Filled()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Arrays TableNo Owner";
    begin
        Setup();
        R.PrepareByRun(1);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        R.AddAfter();
        Observer.Observe('after insert', R.StateAdd());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] int=10,20,30, txt=T1,T2,T3, txtb=AB,CD code=C1,C2,C3, dec=1.5,2.5,3.5, date=2024-02-01,2024-02-02,2024-02-03, bool=Yes,No,Yes, enum=Alpha,Beta,None, guid={11111111-2222-3333-4444-555555555551},{11111111-2222-3333-4444-555555555552},{11111111-2222-3333-4444-555555555553}, dt=2024-02-01T12:34:56Z,2024-02-02T12:34:56Z,2024-02-03T12:34:56Z, opt=B,C,A, big=5000000001,5000000002,5000000003, a2=101,102,103,201,202,203, cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] int=0,0,0, txt=,,, txtb=, code=,,, dec=0,0,0, date=,,, bool=No,No,No, enum=None,None,None, guid={00000000-0000-0000-0000-000000000000},{00000000-0000-0000-0000-000000000000},{00000000-0000-0000-0000-000000000000}, dt=,,, opt=A,A,A, big=0,0,0, a2=0,0,0,0,0,0, cnt=0');
        Observer.Expect('after insert', 'a[rows=3 all=3 filt= buf=10/NEW] int2=99 txt2=z a22=99 int1=0 cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Arrays_TableNoOwner_FilledByStoreRun_Empty()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Arrays TableNo Owner";
    begin
        Setup();
        R.PrepareByRun(2);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        R.AddAfter();
        Observer.Observe('after insert', R.StateAdd());
        Observer.Expect('before', 'a[rows=0 all=0 filt=Entry No.: 1 buf=77/BUF] int=0,0,0, txt=,,, txtb=, code=,,, dec=0,0,0, date=,,, bool=No,No,No, enum=None,None,None, guid={00000000-0000-0000-0000-000000000000},{00000000-0000-0000-0000-000000000000},{00000000-0000-0000-0000-000000000000}, dt=,,, opt=A,A,A, big=0,0,0, a2=0,0,0,0,0,0, cnt=7');
        Observer.Expect('after', 'a[rows=0 all=0 filt= buf=0/] int=0,0,0, txt=,,, txtb=, code=,,, dec=0,0,0, date=,,, bool=No,No,No, enum=None,None,None, guid={00000000-0000-0000-0000-000000000000},{00000000-0000-0000-0000-000000000000},{00000000-0000-0000-0000-000000000000}, dt=,,, opt=A,A,A, big=0,0,0, a2=0,0,0,0,0,0, cnt=0');
        Observer.Expect('after insert', 'a[rows=1 all=1 filt= buf=10/NEW] int2=99 txt2=z a22=99 int1=0 cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Arrays_PlainOwner_Procedure_Filled()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Arrays Plain Owner";
    begin
        Setup();
        R.Prepare(1);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        R.AddAfter();
        Observer.Observe('after insert', R.StateAdd());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] int=10,20,30, txt=T1,T2,T3, txtb=AB,CD code=C1,C2,C3, dec=1.5,2.5,3.5, date=2024-02-01,2024-02-02,2024-02-03, bool=Yes,No,Yes, enum=Alpha,Beta,None, guid={11111111-2222-3333-4444-555555555551},{11111111-2222-3333-4444-555555555552},{11111111-2222-3333-4444-555555555553}, dt=2024-02-01T12:34:56Z,2024-02-02T12:34:56Z,2024-02-03T12:34:56Z, opt=B,C,A, big=5000000001,5000000002,5000000003, a2=101,102,103,201,202,203, cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] int=0,0,0, txt=,,, txtb=, code=,,, dec=0,0,0, date=,,, bool=No,No,No, enum=None,None,None, guid={00000000-0000-0000-0000-000000000000},{00000000-0000-0000-0000-000000000000},{00000000-0000-0000-0000-000000000000}, dt=,,, opt=A,A,A, big=0,0,0, a2=0,0,0,0,0,0, cnt=0');
        Observer.Expect('after insert', 'a[rows=3 all=3 filt= buf=10/NEW] int2=99 txt2=z a22=99 int1=0 cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Arrays_PlainOwner_Procedure_Empty()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Arrays Plain Owner";
    begin
        Setup();
        R.Prepare(2);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        R.AddAfter();
        Observer.Observe('after insert', R.StateAdd());
        Observer.Expect('before', 'a[rows=0 all=0 filt=Entry No.: 1 buf=77/BUF] int=0,0,0, txt=,,, txtb=, code=,,, dec=0,0,0, date=,,, bool=No,No,No, enum=None,None,None, guid={00000000-0000-0000-0000-000000000000},{00000000-0000-0000-0000-000000000000},{00000000-0000-0000-0000-000000000000}, dt=,,, opt=A,A,A, big=0,0,0, a2=0,0,0,0,0,0, cnt=7');
        Observer.Expect('after', 'a[rows=0 all=0 filt= buf=0/] int=0,0,0, txt=,,, txtb=, code=,,, dec=0,0,0, date=,,, bool=No,No,No, enum=None,None,None, guid={00000000-0000-0000-0000-000000000000},{00000000-0000-0000-0000-000000000000},{00000000-0000-0000-0000-000000000000}, dt=,,, opt=A,A,A, big=0,0,0, a2=0,0,0,0,0,0, cnt=0');
        Observer.Expect('after insert', 'a[rows=1 all=1 filt= buf=10/NEW] int2=99 txt2=z a22=99 int1=0 cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Arrays_PlainOwner_FilledByStoreRun_Filled()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Arrays Plain Owner";
    begin
        Setup();
        R.PrepareByRun(1);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        R.AddAfter();
        Observer.Observe('after insert', R.StateAdd());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] int=10,20,30, txt=T1,T2,T3, txtb=AB,CD code=C1,C2,C3, dec=1.5,2.5,3.5, date=2024-02-01,2024-02-02,2024-02-03, bool=Yes,No,Yes, enum=Alpha,Beta,None, guid={11111111-2222-3333-4444-555555555551},{11111111-2222-3333-4444-555555555552},{11111111-2222-3333-4444-555555555553}, dt=2024-02-01T12:34:56Z,2024-02-02T12:34:56Z,2024-02-03T12:34:56Z, opt=B,C,A, big=5000000001,5000000002,5000000003, a2=101,102,103,201,202,203, cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] int=0,0,0, txt=,,, txtb=, code=,,, dec=0,0,0, date=,,, bool=No,No,No, enum=None,None,None, guid={00000000-0000-0000-0000-000000000000},{00000000-0000-0000-0000-000000000000},{00000000-0000-0000-0000-000000000000}, dt=,,, opt=A,A,A, big=0,0,0, a2=0,0,0,0,0,0, cnt=0');
        Observer.Expect('after insert', 'a[rows=3 all=3 filt= buf=10/NEW] int2=99 txt2=z a22=99 int1=0 cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Arrays_PlainOwner_FilledByStoreRun_Empty()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Arrays Plain Owner";
    begin
        Setup();
        R.PrepareByRun(2);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        R.AddAfter();
        Observer.Observe('after insert', R.StateAdd());
        Observer.Expect('before', 'a[rows=0 all=0 filt=Entry No.: 1 buf=77/BUF] int=0,0,0, txt=,,, txtb=, code=,,, dec=0,0,0, date=,,, bool=No,No,No, enum=None,None,None, guid={00000000-0000-0000-0000-000000000000},{00000000-0000-0000-0000-000000000000},{00000000-0000-0000-0000-000000000000}, dt=,,, opt=A,A,A, big=0,0,0, a2=0,0,0,0,0,0, cnt=7');
        Observer.Expect('after', 'a[rows=0 all=0 filt= buf=0/] int=0,0,0, txt=,,, txtb=, code=,,, dec=0,0,0, date=,,, bool=No,No,No, enum=None,None,None, guid={00000000-0000-0000-0000-000000000000},{00000000-0000-0000-0000-000000000000},{00000000-0000-0000-0000-000000000000}, dt=,,, opt=A,A,A, big=0,0,0, a2=0,0,0,0,0,0, cnt=0');
        Observer.Expect('after insert', 'a[rows=1 all=1 filt= buf=10/NEW] int2=99 txt2=z a22=99 int1=0 cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Arrays_TableNoOwner_OnRun()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Arrays TableNo Owner";
        Entry: Record "CGK Row";
    begin
        Setup();
        R.Prepare(1);
        Observer.Observe('before', R.State());
        R.Run(Entry);
        Observer.Observe('after', R.State());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] int=10,20,30, txt=T1,T2,T3, txtb=AB,CD code=C1,C2,C3, dec=1.5,2.5,3.5, date=2024-02-01,2024-02-02,2024-02-03, bool=Yes,No,Yes, enum=Alpha,Beta,None, guid={11111111-2222-3333-4444-555555555551},{11111111-2222-3333-4444-555555555552},{11111111-2222-3333-4444-555555555553}, dt=2024-02-01T12:34:56Z,2024-02-02T12:34:56Z,2024-02-03T12:34:56Z, opt=B,C,A, big=5000000001,5000000002,5000000003, a2=101,102,103,201,202,203, cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] int=0,0,0, txt=,,, txtb=, code=,,, dec=0,0,0, date=,,, bool=No,No,No, enum=None,None,None, guid={00000000-0000-0000-0000-000000000000},{00000000-0000-0000-0000-000000000000},{00000000-0000-0000-0000-000000000000}, dt=,,, opt=A,A,A, big=0,0,0, a2=0,0,0,0,0,0, cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Arrays_TableNoOwner_ClearAllInStore()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Arrays TableNo Owner";
    begin
        Setup();
        R.Prepare(1);
        Observer.Observe('before', R.State());
        R.ResetStore();
        Observer.Observe('after', R.State());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] int=10,20,30, txt=T1,T2,T3, txtb=AB,CD code=C1,C2,C3, dec=1.5,2.5,3.5, date=2024-02-01,2024-02-02,2024-02-03, bool=Yes,No,Yes, enum=Alpha,Beta,None, guid={11111111-2222-3333-4444-555555555551},{11111111-2222-3333-4444-555555555552},{11111111-2222-3333-4444-555555555553}, dt=2024-02-01T12:34:56Z,2024-02-02T12:34:56Z,2024-02-03T12:34:56Z, opt=B,C,A, big=5000000001,5000000002,5000000003, a2=101,102,103,201,202,203, cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] int=0,0,0, txt=,,, txtb=, code=,,, dec=0,0,0, date=,,, bool=No,No,No, enum=None,None,None, guid={00000000-0000-0000-0000-000000000000},{00000000-0000-0000-0000-000000000000},{00000000-0000-0000-0000-000000000000}, dt=,,, opt=A,A,A, big=0,0,0, a2=0,0,0,0,0,0, cnt=7');
        Observer.Verify();
    end;

    [Test]
    procedure Dialog_TableNoOwner_Procedure_Filled()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Dialog TableNo Owner";
    begin
        Setup();
        R.Prepare(1);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        R.AddAfter();
        Observer.Observe('after insert', R.StateAdd());
        Observer.Observe('extra', R.Extra());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 cnt=0');
        Observer.Expect('after insert', 'a[rows=3 all=3 filt= buf=10/NEW] num=0 cnt=0');
        Observer.Expect('extra', 'update=err[Dialog|The operation failed because the dialog box is not open.];close=err[Dialog|The operation failed because the dialog box is not open.];open=ok;update2=ok;close2=ok;');
        Observer.Verify();
    end;

    [Test]
    procedure Dialog_TableNoOwner_Procedure_Empty()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Dialog TableNo Owner";
    begin
        Setup();
        R.Prepare(2);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        R.AddAfter();
        Observer.Observe('after insert', R.StateAdd());
        Observer.Observe('extra', R.Extra());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 cnt=0');
        Observer.Expect('after insert', 'a[rows=3 all=3 filt= buf=10/NEW] num=0 cnt=0');
        Observer.Expect('extra', 'update=err[Dialog|The operation failed because the dialog box is not open.];close=err[Dialog|The operation failed because the dialog box is not open.];open=ok;update2=ok;close2=ok;');
        Observer.Verify();
    end;

    [Test]
    procedure Dialog_TableNoOwner_FilledByStoreRun_Filled()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Dialog TableNo Owner";
    begin
        Setup();
        R.PrepareByRun(1);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        R.AddAfter();
        Observer.Observe('after insert', R.StateAdd());
        Observer.Observe('extra', R.Extra());
        Observer.Ignore('extra');
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 cnt=0');
        Observer.Expect('after insert', 'a[rows=3 all=3 filt= buf=10/NEW] num=0 cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Dialog_TableNoOwner_FilledByStoreRun_Empty()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Dialog TableNo Owner";
    begin
        Setup();
        R.PrepareByRun(2);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        R.AddAfter();
        Observer.Observe('after insert', R.StateAdd());
        Observer.Observe('extra', R.Extra());
        Observer.Ignore('extra');
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 cnt=0');
        Observer.Expect('after insert', 'a[rows=3 all=3 filt= buf=10/NEW] num=0 cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Dialog_PlainOwner_Procedure_Filled()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Dialog Plain Owner";
    begin
        Setup();
        R.Prepare(1);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        R.AddAfter();
        Observer.Observe('after insert', R.StateAdd());
        Observer.Observe('extra', R.Extra());
        Observer.Ignore('extra');
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 cnt=0');
        Observer.Expect('after insert', 'a[rows=3 all=3 filt= buf=10/NEW] num=0 cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Dialog_PlainOwner_Procedure_Empty()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Dialog Plain Owner";
    begin
        Setup();
        R.Prepare(2);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        R.AddAfter();
        Observer.Observe('after insert', R.StateAdd());
        Observer.Observe('extra', R.Extra());
        Observer.Ignore('extra');
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 cnt=0');
        Observer.Expect('after insert', 'a[rows=3 all=3 filt= buf=10/NEW] num=0 cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Dialog_PlainOwner_FilledByStoreRun_Filled()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Dialog Plain Owner";
    begin
        Setup();
        R.PrepareByRun(1);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        R.AddAfter();
        Observer.Observe('after insert', R.StateAdd());
        Observer.Observe('extra', R.Extra());
        Observer.Ignore('extra');
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 cnt=0');
        Observer.Expect('after insert', 'a[rows=3 all=3 filt= buf=10/NEW] num=0 cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Dialog_PlainOwner_FilledByStoreRun_Empty()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Dialog Plain Owner";
    begin
        Setup();
        R.PrepareByRun(2);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        R.AddAfter();
        Observer.Observe('after insert', R.StateAdd());
        Observer.Observe('extra', R.Extra());
        Observer.Ignore('extra');
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 cnt=0');
        Observer.Expect('after insert', 'a[rows=3 all=3 filt= buf=10/NEW] num=0 cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Dialog_TableNoOwner_OnRun()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Dialog TableNo Owner";
        Entry: Record "CGK Row";
    begin
        Setup();
        R.Prepare(1);
        Observer.Observe('before', R.State());
        R.Run(Entry);
        Observer.Observe('after', R.State());
        Observer.Observe('extra', R.Extra());
        Observer.Ignore('extra');
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Dialog_TableNoOwner_ClearAllInStore()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Dialog TableNo Owner";
    begin
        Setup();
        R.Prepare(1);
        Observer.Observe('before', R.State());
        R.ResetStore();
        Observer.Observe('after', R.State());
        Observer.Observe('extra', R.Extra());
        Observer.Ignore('extra');
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 cnt=7');
        Observer.Verify();
    end;

    [Test]
    procedure Dialog_Extra_NoClear_Filled()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Dialog TableNo Owner";
    begin
        Setup();
        R.Prepare(1);
        Observer.Observe('extra', R.Extra());
        Observer.Expect('extra', 'update=ok;close=ok;open=ok;update2=ok;close2=ok;');
        Observer.Verify();
    end;

    [Test]
    procedure Dialog_Extra_AfterClearAll_Filled()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Dialog TableNo Owner";
    begin
        Setup();
        R.Prepare(1);
        R.ResetState();
        Observer.Observe('extra', R.Extra());
        Observer.Expect('extra', 'update=err[Dialog|The operation failed because the dialog box is not open.];close=err[Dialog|The operation failed because the dialog box is not open.];open=ok;update2=ok;close2=ok;');
        Observer.Verify();
    end;

    [Test]
    procedure Dialog_Extra_NoClear_Empty()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Dialog TableNo Owner";
    begin
        Setup();
        R.Prepare(2);
        Observer.Observe('extra', R.Extra());
        Observer.Expect('extra', 'update=err[Dialog|The operation failed because the dialog box is not open.];close=err[Dialog|The operation failed because the dialog box is not open.];open=ok;update2=ok;close2=ok;');
        Observer.Verify();
    end;

    [Test]
    procedure Dialog_Extra_AfterClearAll_Empty()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Dialog TableNo Owner";
    begin
        Setup();
        R.Prepare(2);
        R.ResetState();
        Observer.Observe('extra', R.Extra());
        Observer.Expect('extra', 'update=err[Dialog|The operation failed because the dialog box is not open.];close=err[Dialog|The operation failed because the dialog box is not open.];open=ok;update2=ok;close2=ok;');
        Observer.Verify();
    end;

    [Test]
    procedure Si_TableNoOwner_Procedure_Filled()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Si TableNo Owner";
        Alias: Codeunit "CGK Leaf SI";
    begin
        Setup();
        R.Prepare(1);
        Observer.Observe('before', R.State());
        Observer.Observe('alias before', Alias.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        Observer.Observe('alias after', Alias.State());
        R.AddAfter();
        Observer.Observe('after insert', R.StateAdd());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 si[n=5 txt=S tmp[rows=2 all=2 filt= buf=2/R2]] cnt=7');
        Observer.Expect('alias before', 'n=5 txt=S tmp[rows=2 all=2 filt= buf=2/R2]');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 si[n=5 txt=S tmp[rows=2 all=2 filt= buf=2/R2]] cnt=0');
        Observer.Expect('alias after', 'n=5 txt=S tmp[rows=2 all=2 filt= buf=2/R2]');
        Observer.Expect('after insert', 'a[rows=3 all=3 filt= buf=10/NEW] num=0 si[n=5 txt=S tmp[rows=2 all=2 filt= buf=2/R2]] cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Si_TableNoOwner_Procedure_Empty()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Si TableNo Owner";
        Alias: Codeunit "CGK Leaf SI";
    begin
        Setup();
        R.Prepare(2);
        Observer.Observe('before', R.State());
        Observer.Observe('alias before', Alias.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        Observer.Observe('alias after', Alias.State());
        R.AddAfter();
        Observer.Observe('after insert', R.StateAdd());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 si[n=0 txt= tmp[rows=0 all=0 filt= buf=0/]] cnt=7');
        Observer.Expect('alias before', 'n=0 txt= tmp[rows=0 all=0 filt= buf=0/]');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 si[n=0 txt= tmp[rows=0 all=0 filt= buf=0/]] cnt=0');
        Observer.Expect('alias after', 'n=0 txt= tmp[rows=0 all=0 filt= buf=0/]');
        Observer.Expect('after insert', 'a[rows=3 all=3 filt= buf=10/NEW] num=0 si[n=0 txt= tmp[rows=0 all=0 filt= buf=0/]] cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Si_TableNoOwner_FilledByStoreRun_Filled()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Si TableNo Owner";
        Alias: Codeunit "CGK Leaf SI";
    begin
        Setup();
        R.PrepareByRun(1);
        Observer.Observe('before', R.State());
        Observer.Observe('alias before', Alias.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        Observer.Observe('alias after', Alias.State());
        R.AddAfter();
        Observer.Observe('after insert', R.StateAdd());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 si[n=5 txt=S tmp[rows=2 all=2 filt= buf=2/R2]] cnt=7');
        Observer.Expect('alias before', 'n=5 txt=S tmp[rows=2 all=2 filt= buf=2/R2]');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 si[n=5 txt=S tmp[rows=2 all=2 filt= buf=2/R2]] cnt=0');
        Observer.Expect('alias after', 'n=5 txt=S tmp[rows=2 all=2 filt= buf=2/R2]');
        Observer.Expect('after insert', 'a[rows=3 all=3 filt= buf=10/NEW] num=0 si[n=5 txt=S tmp[rows=2 all=2 filt= buf=2/R2]] cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Si_TableNoOwner_FilledByStoreRun_Empty()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Si TableNo Owner";
        Alias: Codeunit "CGK Leaf SI";
    begin
        Setup();
        R.PrepareByRun(2);
        Observer.Observe('before', R.State());
        Observer.Observe('alias before', Alias.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        Observer.Observe('alias after', Alias.State());
        R.AddAfter();
        Observer.Observe('after insert', R.StateAdd());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 si[n=0 txt= tmp[rows=0 all=0 filt= buf=0/]] cnt=7');
        Observer.Expect('alias before', 'n=0 txt= tmp[rows=0 all=0 filt= buf=0/]');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 si[n=0 txt= tmp[rows=0 all=0 filt= buf=0/]] cnt=0');
        Observer.Expect('alias after', 'n=0 txt= tmp[rows=0 all=0 filt= buf=0/]');
        Observer.Expect('after insert', 'a[rows=3 all=3 filt= buf=10/NEW] num=0 si[n=0 txt= tmp[rows=0 all=0 filt= buf=0/]] cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Si_PlainOwner_Procedure_Filled()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Si Plain Owner";
        Alias: Codeunit "CGK Leaf SI";
    begin
        Setup();
        R.Prepare(1);
        Observer.Observe('before', R.State());
        Observer.Observe('alias before', Alias.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        Observer.Observe('alias after', Alias.State());
        R.AddAfter();
        Observer.Observe('after insert', R.StateAdd());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 si[n=5 txt=S tmp[rows=2 all=2 filt= buf=2/R2]] cnt=7');
        Observer.Expect('alias before', 'n=5 txt=S tmp[rows=2 all=2 filt= buf=2/R2]');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 si[n=5 txt=S tmp[rows=2 all=2 filt= buf=2/R2]] cnt=0');
        Observer.Expect('alias after', 'n=5 txt=S tmp[rows=2 all=2 filt= buf=2/R2]');
        Observer.Expect('after insert', 'a[rows=3 all=3 filt= buf=10/NEW] num=0 si[n=5 txt=S tmp[rows=2 all=2 filt= buf=2/R2]] cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Si_PlainOwner_Procedure_Empty()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Si Plain Owner";
        Alias: Codeunit "CGK Leaf SI";
    begin
        Setup();
        R.Prepare(2);
        Observer.Observe('before', R.State());
        Observer.Observe('alias before', Alias.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        Observer.Observe('alias after', Alias.State());
        R.AddAfter();
        Observer.Observe('after insert', R.StateAdd());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 si[n=0 txt= tmp[rows=0 all=0 filt= buf=0/]] cnt=7');
        Observer.Expect('alias before', 'n=0 txt= tmp[rows=0 all=0 filt= buf=0/]');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 si[n=0 txt= tmp[rows=0 all=0 filt= buf=0/]] cnt=0');
        Observer.Expect('alias after', 'n=0 txt= tmp[rows=0 all=0 filt= buf=0/]');
        Observer.Expect('after insert', 'a[rows=3 all=3 filt= buf=10/NEW] num=0 si[n=0 txt= tmp[rows=0 all=0 filt= buf=0/]] cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Si_PlainOwner_FilledByStoreRun_Filled()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Si Plain Owner";
        Alias: Codeunit "CGK Leaf SI";
    begin
        Setup();
        R.PrepareByRun(1);
        Observer.Observe('before', R.State());
        Observer.Observe('alias before', Alias.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        Observer.Observe('alias after', Alias.State());
        R.AddAfter();
        Observer.Observe('after insert', R.StateAdd());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 si[n=5 txt=S tmp[rows=2 all=2 filt= buf=2/R2]] cnt=7');
        Observer.Expect('alias before', 'n=5 txt=S tmp[rows=2 all=2 filt= buf=2/R2]');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 si[n=5 txt=S tmp[rows=2 all=2 filt= buf=2/R2]] cnt=0');
        Observer.Expect('alias after', 'n=5 txt=S tmp[rows=2 all=2 filt= buf=2/R2]');
        Observer.Expect('after insert', 'a[rows=3 all=3 filt= buf=10/NEW] num=0 si[n=5 txt=S tmp[rows=2 all=2 filt= buf=2/R2]] cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Si_PlainOwner_FilledByStoreRun_Empty()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Si Plain Owner";
        Alias: Codeunit "CGK Leaf SI";
    begin
        Setup();
        R.PrepareByRun(2);
        Observer.Observe('before', R.State());
        Observer.Observe('alias before', Alias.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        Observer.Observe('alias after', Alias.State());
        R.AddAfter();
        Observer.Observe('after insert', R.StateAdd());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 si[n=0 txt= tmp[rows=0 all=0 filt= buf=0/]] cnt=7');
        Observer.Expect('alias before', 'n=0 txt= tmp[rows=0 all=0 filt= buf=0/]');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 si[n=0 txt= tmp[rows=0 all=0 filt= buf=0/]] cnt=0');
        Observer.Expect('alias after', 'n=0 txt= tmp[rows=0 all=0 filt= buf=0/]');
        Observer.Expect('after insert', 'a[rows=3 all=3 filt= buf=10/NEW] num=0 si[n=0 txt= tmp[rows=0 all=0 filt= buf=0/]] cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Si_TableNoOwner_OnRun()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Si TableNo Owner";
        Entry: Record "CGK Row";
    begin
        Setup();
        R.Prepare(1);
        Observer.Observe('before', R.State());
        R.Run(Entry);
        Observer.Observe('after', R.State());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 si[n=5 txt=S tmp[rows=2 all=2 filt= buf=2/R2]] cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 si[n=5 txt=S tmp[rows=2 all=2 filt= buf=2/R2]] cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Si_TableNoOwner_ClearAllInStore()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Si TableNo Owner";
    begin
        Setup();
        R.Prepare(1);
        Observer.Observe('before', R.State());
        R.ResetStore();
        Observer.Observe('after', R.State());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 si[n=5 txt=S tmp[rows=2 all=2 filt= buf=2/R2]] cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 si[n=5 txt=S tmp[rows=2 all=2 filt= buf=2/R2]] cnt=7');
        Observer.Verify();
    end;

    [Test]
    procedure Si_Extra_NoClear_Filled()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Si TableNo Owner";
    begin
        Setup();
        R.Prepare(1);
        Observer.Observe('extra', R.Extra());
        Observer.Expect('extra', 'other[n=5 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]');
        Observer.Verify();
    end;

    [Test]
    procedure Si_Extra_AfterClearAll_Filled()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Si TableNo Owner";
    begin
        Setup();
        R.Prepare(1);
        R.ResetState();
        Observer.Observe('extra', R.Extra());
        Observer.Expect('extra', 'other[n=5 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]');
        Observer.Verify();
    end;

    [Test]
    procedure Si_Extra_NoClear_Empty()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Si TableNo Owner";
    begin
        Setup();
        R.Prepare(2);
        Observer.Observe('extra', R.Extra());
        Observer.Expect('extra', 'other[n=0 txt= tmp[rows=0 all=0 filt= buf=0/]]');
        Observer.Verify();
    end;

    [Test]
    procedure Si_Extra_AfterClearAll_Empty()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Si TableNo Owner";
    begin
        Setup();
        R.Prepare(2);
        R.ResetState();
        Observer.Observe('extra', R.Extra());
        Observer.Expect('extra', 'other[n=0 txt= tmp[rows=0 all=0 filt= buf=0/]]');
        Observer.Verify();
    end;

    [Test]
    procedure Man_TableNoOwner_Procedure_Filled()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Man TableNo Owner";
    begin
        Setup();
        R.Prepare(1);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        R.AddAfter();
        Observer.Observe('after insert', R.StateAdd());
        Observer.Observe('extra', R.Extra());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 sub[n=5 hits=0 txt=M tmp[rows=2 all=2 filt= buf=2/R2]] cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 sub[n=0 hits=0 txt= tmp[rows=2 all=2 filt= buf=0/]] cnt=0');
        Observer.Expect('after insert', 'a[rows=3 all=3 filt= buf=10/NEW] num=0 sub[n=0 hits=0 txt= tmp[rows=2 all=2 filt= buf=0/]] cnt=0');
        Observer.Expect('extra', 'ping=1;state[n=0 hits=1 txt= tmp[rows=2 all=2 filt= buf=0/]];unbind=ok;ping2=0;bind=ok;ping3=1;');
        Observer.Verify();
    end;

    [Test]
    procedure Man_TableNoOwner_Procedure_Empty()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Man TableNo Owner";
    begin
        Setup();
        R.Prepare(2);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        R.AddAfter();
        Observer.Observe('after insert', R.StateAdd());
        Observer.Observe('extra', R.Extra());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 sub[n=5 hits=0 txt=M tmp[rows=2 all=2 filt= buf=2/R2]] cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 sub[n=0 hits=0 txt= tmp[rows=2 all=2 filt= buf=0/]] cnt=0');
        Observer.Expect('after insert', 'a[rows=3 all=3 filt= buf=10/NEW] num=0 sub[n=0 hits=0 txt= tmp[rows=2 all=2 filt= buf=0/]] cnt=0');
        Observer.Expect('extra', 'ping=0;state[n=0 hits=0 txt= tmp[rows=2 all=2 filt= buf=0/]];unbind=ok;ping2=0;bind=ok;ping3=1;');
        Observer.Verify();
    end;

    [Test]
    procedure Man_TableNoOwner_FilledByStoreRun_Filled()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Man TableNo Owner";
    begin
        Setup();
        R.PrepareByRun(1);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        R.AddAfter();
        Observer.Observe('after insert', R.StateAdd());
        Observer.Observe('extra', R.Extra());
        Observer.Ignore('extra');
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 sub[n=5 hits=0 txt=M tmp[rows=2 all=2 filt= buf=2/R2]] cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 sub[n=0 hits=0 txt= tmp[rows=2 all=2 filt= buf=0/]] cnt=0');
        Observer.Expect('after insert', 'a[rows=3 all=3 filt= buf=10/NEW] num=0 sub[n=0 hits=0 txt= tmp[rows=2 all=2 filt= buf=0/]] cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Man_TableNoOwner_FilledByStoreRun_Empty()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Man TableNo Owner";
    begin
        Setup();
        R.PrepareByRun(2);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        R.AddAfter();
        Observer.Observe('after insert', R.StateAdd());
        Observer.Observe('extra', R.Extra());
        Observer.Ignore('extra');
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 sub[n=5 hits=0 txt=M tmp[rows=2 all=2 filt= buf=2/R2]] cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 sub[n=0 hits=0 txt= tmp[rows=2 all=2 filt= buf=0/]] cnt=0');
        Observer.Expect('after insert', 'a[rows=3 all=3 filt= buf=10/NEW] num=0 sub[n=0 hits=0 txt= tmp[rows=2 all=2 filt= buf=0/]] cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Man_PlainOwner_Procedure_Filled()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Man Plain Owner";
    begin
        Setup();
        R.Prepare(1);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        R.AddAfter();
        Observer.Observe('after insert', R.StateAdd());
        Observer.Observe('extra', R.Extra());
        Observer.Ignore('extra');
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 sub[n=5 hits=0 txt=M tmp[rows=2 all=2 filt= buf=2/R2]] cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 sub[n=0 hits=0 txt= tmp[rows=2 all=2 filt= buf=0/]] cnt=0');
        Observer.Expect('after insert', 'a[rows=3 all=3 filt= buf=10/NEW] num=0 sub[n=0 hits=0 txt= tmp[rows=2 all=2 filt= buf=0/]] cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Man_PlainOwner_Procedure_Empty()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Man Plain Owner";
    begin
        Setup();
        R.Prepare(2);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        R.AddAfter();
        Observer.Observe('after insert', R.StateAdd());
        Observer.Observe('extra', R.Extra());
        Observer.Ignore('extra');
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 sub[n=5 hits=0 txt=M tmp[rows=2 all=2 filt= buf=2/R2]] cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 sub[n=0 hits=0 txt= tmp[rows=2 all=2 filt= buf=0/]] cnt=0');
        Observer.Expect('after insert', 'a[rows=3 all=3 filt= buf=10/NEW] num=0 sub[n=0 hits=0 txt= tmp[rows=2 all=2 filt= buf=0/]] cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Man_PlainOwner_FilledByStoreRun_Filled()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Man Plain Owner";
    begin
        Setup();
        R.PrepareByRun(1);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        R.AddAfter();
        Observer.Observe('after insert', R.StateAdd());
        Observer.Observe('extra', R.Extra());
        Observer.Ignore('extra');
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 sub[n=5 hits=0 txt=M tmp[rows=2 all=2 filt= buf=2/R2]] cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 sub[n=0 hits=0 txt= tmp[rows=2 all=2 filt= buf=0/]] cnt=0');
        Observer.Expect('after insert', 'a[rows=3 all=3 filt= buf=10/NEW] num=0 sub[n=0 hits=0 txt= tmp[rows=2 all=2 filt= buf=0/]] cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Man_PlainOwner_FilledByStoreRun_Empty()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Man Plain Owner";
    begin
        Setup();
        R.PrepareByRun(2);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        R.AddAfter();
        Observer.Observe('after insert', R.StateAdd());
        Observer.Observe('extra', R.Extra());
        Observer.Ignore('extra');
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 sub[n=5 hits=0 txt=M tmp[rows=2 all=2 filt= buf=2/R2]] cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 sub[n=0 hits=0 txt= tmp[rows=2 all=2 filt= buf=0/]] cnt=0');
        Observer.Expect('after insert', 'a[rows=3 all=3 filt= buf=10/NEW] num=0 sub[n=0 hits=0 txt= tmp[rows=2 all=2 filt= buf=0/]] cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Man_TableNoOwner_OnRun()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Man TableNo Owner";
        Entry: Record "CGK Row";
    begin
        Setup();
        R.Prepare(1);
        Observer.Observe('before', R.State());
        R.Run(Entry);
        Observer.Observe('after', R.State());
        Observer.Observe('extra', R.Extra());
        Observer.Ignore('extra');
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 sub[n=5 hits=0 txt=M tmp[rows=2 all=2 filt= buf=2/R2]] cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 sub[n=0 hits=0 txt= tmp[rows=2 all=2 filt= buf=0/]] cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Man_TableNoOwner_ClearAllInStore()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Man TableNo Owner";
    begin
        Setup();
        R.Prepare(1);
        Observer.Observe('before', R.State());
        R.ResetStore();
        Observer.Observe('after', R.State());
        Observer.Observe('extra', R.Extra());
        Observer.Ignore('extra');
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 sub[n=5 hits=0 txt=M tmp[rows=2 all=2 filt= buf=2/R2]] cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 sub[n=0 hits=0 txt= tmp[rows=2 all=2 filt= buf=0/]] cnt=7');
        Observer.Verify();
    end;

    [Test]
    procedure Man_Extra_NoClear_Filled()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Man TableNo Owner";
    begin
        Setup();
        R.Prepare(1);
        Observer.Observe('extra', R.Extra());
        Observer.Expect('extra', 'ping=1;state[n=5 hits=1 txt=M tmp[rows=2 all=2 filt= buf=2/R2]];unbind=ok;ping2=0;bind=ok;ping3=1;');
        Observer.Verify();
    end;

    [Test]
    procedure Man_Extra_AfterClearAll_Filled()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Man TableNo Owner";
    begin
        Setup();
        R.Prepare(1);
        R.ResetState();
        Observer.Observe('extra', R.Extra());
        Observer.Expect('extra', 'ping=1;state[n=0 hits=1 txt= tmp[rows=2 all=2 filt= buf=0/]];unbind=ok;ping2=0;bind=ok;ping3=1;');
        Observer.Verify();
    end;

    [Test]
    procedure Man_Extra_NoClear_Empty()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Man TableNo Owner";
    begin
        Setup();
        R.Prepare(2);
        Observer.Observe('extra', R.Extra());
        Observer.Expect('extra', 'ping=0;state[n=5 hits=0 txt=M tmp[rows=2 all=2 filt= buf=2/R2]];unbind=ok;ping2=0;bind=ok;ping3=1;');
        Observer.Verify();
    end;

    [Test]
    procedure Man_Extra_AfterClearAll_Empty()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Man TableNo Owner";
    begin
        Setup();
        R.Prepare(2);
        R.ResetState();
        Observer.Observe('extra', R.Extra());
        Observer.Expect('extra', 'ping=0;state[n=0 hits=0 txt= tmp[rows=2 all=2 filt= buf=0/]];unbind=ok;ping2=0;bind=ok;ping3=1;');
        Observer.Verify();
    end;

    [Test]
    procedure Man_AliasBoundByTest_ClearAll()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Man TableNo Owner";
        C: Codeunit "CGK Leaf Man";
    begin
        Setup();
        R.Prepare(3);
        R.GetSub(C);
        BindSubscription(C);
        Observer.Observe('ping before', Format(R.Ping()));
        Observer.Observe('alias before', C.State());
        R.ResetState();
        Observer.Observe('ping after', Format(R.Ping()));
        Observer.Observe('alias after', C.State());
        Observer.Observe('state after', R.State());
        Observer.Observe('extra after', R.Extra());
        Observer.Expect('ping before', '1');
        Observer.Expect('alias before', 'n=5 hits=1 txt=M tmp[rows=2 all=2 filt= buf=2/R2]');
        Observer.Expect('ping after', '1');
        Observer.Expect('alias after', 'n=0 hits=1 txt= tmp[rows=2 all=2 filt= buf=0/]');
        Observer.Expect('state after', 'a[rows=2 all=2 filt= buf=0/] num=0 sub[n=0 hits=1 txt= tmp[rows=2 all=2 filt= buf=0/]] cnt=0');
        Observer.Expect('extra after', 'ping=1;state[n=0 hits=2 txt= tmp[rows=2 all=2 filt= buf=0/]];unbind=ok;ping2=0;bind=ok;ping3=1;');
        Observer.Verify();
    end;

    [Test]
    procedure Man_OwnerAlias_TableNoOwner_Procedure_StoreUnbound()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Man TableNo Owner";
        Entry: Record "CGK Row";
    begin
        Setup();
        Observer.Observe('bind', R.PrepareBoundByOwner(2));
        Observer.Observe('ping before', Format(R.Ping()));
        Observer.Observe('alias before', R.AliasState());
        Observer.Observe('state before', R.State());
        R.ResetState();
        Observer.Observe('ping after', Format(R.Ping()));
        Observer.Observe('alias after', R.AliasState());
        Observer.Observe('state after', R.State());
        Observer.Expect('bind', 'bind=ok;');
        Observer.Expect('ping before', '1');
        Observer.Expect('alias before', 'n=5 hits=1 txt=M tmp[rows=2 all=2 filt= buf=2/R2]');
        Observer.Expect('state before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 sub[n=5 hits=1 txt=M tmp[rows=2 all=2 filt= buf=2/R2]] cnt=7');
        Observer.Expect('ping after', '1');
        Observer.Expect('alias after', 'n=0 hits=1 txt= tmp[rows=2 all=2 filt= buf=0/]');
        Observer.Expect('state after', 'a[rows=2 all=2 filt= buf=0/] num=0 sub[n=0 hits=1 txt= tmp[rows=2 all=2 filt= buf=0/]] cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Man_OwnerAlias_TableNoOwner_Procedure_StoreBound()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Man TableNo Owner";
        Entry: Record "CGK Row";
    begin
        Setup();
        Observer.Observe('bind', R.PrepareBoundByOwner(1));
        Observer.Observe('ping before', Format(R.Ping()));
        Observer.Observe('alias before', R.AliasState());
        Observer.Observe('state before', R.State());
        R.ResetState();
        Observer.Observe('ping after', Format(R.Ping()));
        Observer.Observe('alias after', R.AliasState());
        Observer.Observe('state after', R.State());
        Observer.Expect('bind', 'bind=err[EventBinding|The binding of codeunit 89203 was unsuccessful. The codeunit has already been bound.];');
        Observer.Expect('ping before', '1');
        Observer.Expect('alias before', 'n=5 hits=1 txt=M tmp[rows=2 all=2 filt= buf=2/R2]');
        Observer.Expect('state before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 sub[n=5 hits=1 txt=M tmp[rows=2 all=2 filt= buf=2/R2]] cnt=7');
        Observer.Expect('ping after', '1');
        Observer.Expect('alias after', 'n=0 hits=1 txt= tmp[rows=2 all=2 filt= buf=0/]');
        Observer.Expect('state after', 'a[rows=2 all=2 filt= buf=0/] num=0 sub[n=0 hits=1 txt= tmp[rows=2 all=2 filt= buf=0/]] cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Man_OwnerAlias_TableNoOwner_NoClear_ExtraViaAlias()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Man TableNo Owner";
    begin
        Setup();
        R.PrepareBoundByOwner(2);
        Observer.Observe('extra', R.ExtraViaAlias());
        Observer.Expect('extra', 'ping=1;state[n=5 hits=1 txt=M tmp[rows=2 all=2 filt= buf=2/R2]];unbind=ok;ping2=0;bind=ok;ping3=1;');
        Observer.Verify();
    end;

    [Test]
    procedure Man_OwnerAlias_TableNoOwner_AfterClearAll_ExtraViaAlias()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Man TableNo Owner";
    begin
        Setup();
        R.PrepareBoundByOwner(2);
        R.ResetState();
        Observer.Observe('extra', R.ExtraViaAlias());
        Observer.Expect('extra', 'ping=1;state[n=0 hits=1 txt= tmp[rows=2 all=2 filt= buf=0/]];unbind=ok;ping2=0;bind=ok;ping3=1;');
        Observer.Verify();
    end;

    [Test]
    procedure Man_OwnerAlias_TableNoOwner_AfterClearAll_ExtraViaStore()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Man TableNo Owner";
    begin
        Setup();
        R.PrepareBoundByOwner(2);
        R.ResetState();
        Observer.Observe('extra', R.Extra());
        Observer.Expect('extra', 'ping=1;state[n=0 hits=1 txt= tmp[rows=2 all=2 filt= buf=0/]];unbind=ok;ping2=0;bind=ok;ping3=1;');
        Observer.Verify();
    end;

    [Test]
    procedure Man_OwnerAlias_PlainOwner_Procedure_StoreUnbound()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Man Plain Owner";
        Entry: Record "CGK Row";
    begin
        Setup();
        Observer.Observe('bind', R.PrepareBoundByOwner(2));
        Observer.Observe('ping before', Format(R.Ping()));
        Observer.Observe('alias before', R.AliasState());
        Observer.Observe('state before', R.State());
        R.ResetState();
        Observer.Observe('ping after', Format(R.Ping()));
        Observer.Observe('alias after', R.AliasState());
        Observer.Observe('state after', R.State());
        Observer.Expect('bind', 'bind=ok;');
        Observer.Expect('ping before', '1');
        Observer.Expect('alias before', 'n=5 hits=1 txt=M tmp[rows=2 all=2 filt= buf=2/R2]');
        Observer.Expect('state before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 sub[n=5 hits=1 txt=M tmp[rows=2 all=2 filt= buf=2/R2]] cnt=7');
        Observer.Expect('ping after', '1');
        Observer.Expect('alias after', 'n=0 hits=1 txt= tmp[rows=2 all=2 filt= buf=0/]');
        Observer.Expect('state after', 'a[rows=2 all=2 filt= buf=0/] num=0 sub[n=0 hits=1 txt= tmp[rows=2 all=2 filt= buf=0/]] cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Man_OwnerAlias_PlainOwner_Procedure_StoreBound()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Man Plain Owner";
        Entry: Record "CGK Row";
    begin
        Setup();
        Observer.Observe('bind', R.PrepareBoundByOwner(1));
        Observer.Observe('ping before', Format(R.Ping()));
        Observer.Observe('alias before', R.AliasState());
        Observer.Observe('state before', R.State());
        R.ResetState();
        Observer.Observe('ping after', Format(R.Ping()));
        Observer.Observe('alias after', R.AliasState());
        Observer.Observe('state after', R.State());
        Observer.Expect('bind', 'bind=err[EventBinding|The binding of codeunit 89203 was unsuccessful. The codeunit has already been bound.];');
        Observer.Expect('ping before', '1');
        Observer.Expect('alias before', 'n=5 hits=1 txt=M tmp[rows=2 all=2 filt= buf=2/R2]');
        Observer.Expect('state before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 sub[n=5 hits=1 txt=M tmp[rows=2 all=2 filt= buf=2/R2]] cnt=7');
        Observer.Expect('ping after', '1');
        Observer.Expect('alias after', 'n=0 hits=1 txt= tmp[rows=2 all=2 filt= buf=0/]');
        Observer.Expect('state after', 'a[rows=2 all=2 filt= buf=0/] num=0 sub[n=0 hits=1 txt= tmp[rows=2 all=2 filt= buf=0/]] cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Man_OwnerAlias_PlainOwner_NoClear_ExtraViaAlias()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Man Plain Owner";
    begin
        Setup();
        R.PrepareBoundByOwner(2);
        Observer.Observe('extra', R.ExtraViaAlias());
        Observer.Expect('extra', 'ping=1;state[n=5 hits=1 txt=M tmp[rows=2 all=2 filt= buf=2/R2]];unbind=ok;ping2=0;bind=ok;ping3=1;');
        Observer.Verify();
    end;

    [Test]
    procedure Man_OwnerAlias_PlainOwner_AfterClearAll_ExtraViaAlias()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Man Plain Owner";
    begin
        Setup();
        R.PrepareBoundByOwner(2);
        R.ResetState();
        Observer.Observe('extra', R.ExtraViaAlias());
        Observer.Expect('extra', 'ping=1;state[n=0 hits=1 txt= tmp[rows=2 all=2 filt= buf=0/]];unbind=ok;ping2=0;bind=ok;ping3=1;');
        Observer.Verify();
    end;

    [Test]
    procedure Man_OwnerAlias_PlainOwner_AfterClearAll_ExtraViaStore()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Man Plain Owner";
    begin
        Setup();
        R.PrepareBoundByOwner(2);
        R.ResetState();
        Observer.Observe('extra', R.Extra());
        Observer.Expect('extra', 'ping=1;state[n=0 hits=1 txt= tmp[rows=2 all=2 filt= buf=0/]];unbind=ok;ping2=0;bind=ok;ping3=1;');
        Observer.Verify();
    end;

    [Test]
    procedure Man_OwnerAlias_TableNoOwner_OnRun_StoreUnbound()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGK Man TableNo Owner";
        Entry: Record "CGK Row";
    begin
        Setup();
        Observer.Observe('bind', R.PrepareBoundByOwner(2));
        Observer.Observe('ping before', Format(R.Ping()));
        Observer.Observe('alias before', R.AliasState());
        Observer.Observe('state before', R.State());
        R.Run(Entry);
        Observer.Observe('ping after', Format(R.Ping()));
        Observer.Observe('alias after', R.AliasState());
        Observer.Observe('state after', R.State());
        Observer.Expect('bind', 'bind=ok;');
        Observer.Expect('ping before', '1');
        Observer.Expect('alias before', 'n=5 hits=1 txt=M tmp[rows=2 all=2 filt= buf=2/R2]');
        Observer.Expect('state before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 sub[n=5 hits=1 txt=M tmp[rows=2 all=2 filt= buf=2/R2]] cnt=7');
        Observer.Expect('ping after', '1');
        Observer.Expect('alias after', 'n=0 hits=1 txt= tmp[rows=2 all=2 filt= buf=0/]');
        Observer.Expect('state after', 'a[rows=2 all=2 filt= buf=0/] num=0 sub[n=0 hits=1 txt= tmp[rows=2 all=2 filt= buf=0/]] cnt=0');
        Observer.Verify();
    end;
}
