// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-clearall-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); self-contained objects 89288 to 89310
// Probe: al-runner issue 6924 (a partner suite: "Gen. Jnl.-Post Line" is held by "Sales-Post"; inside it "Error Message Management" is held by
//   "Gen. Jnl.-Check Line" and by DimensionManagement, and "Last Error Context Element" is a SingleInstance codeunit); observed first,
//   then asserted. Extends ClearAllTableNoStoreKinds.al (ClearAll in the owner of an UNSHARED TableNo store) to two shapes it left out.
// Shape 1, diamond: the store ("CGD Diamond Store", TableNo, a temporary record, an Integer) holds a plain codeunit "CGD X" that is held
//   by TWO variables. "CGD X" has an Integer, a temporary record with rows and a SingleInstance codeunit ("CGD Leaf SI": an Integer, a
//   Text, temporary rows). The two holders are plain codeunits "CGD M1" / "CGD M2" that each have a global "CGD X", and the store's own
//   global "CGD X" (D). Modes of the store: 1 = A (M1) and B (M2) each fill their own X (declared twice, nothing shared); 2 = B adopts the
//   X of A (assignment of a codeunit variable, one instance, two holders); 3 = D and the X of A, each their own; 4 = A adopts D (one instance
//   held by the store directly and by M1).
// Shape 2, SingleInstance leaf with more globals: "CGD LECE" is SingleInstance and holds a plain codeunit "CGD ECE" with
//   EventSubscriberInstance = Manual that has the globals of the Microsoft codeunits "Last Error Context Element" (SingleInstance, one
//   global "Error Context Element") and "Error Context Element" (Manual; a RecordID, an Integer, a Text[250], an Integer). Store
//   "CGD Lece Direct Store" holds "CGD LECE" directly; "CGD Lece Deep Store" holds a plain "CGD EMM" (an Integer, temporary rows) that
//   holds "CGD LECE". Modes: 1 = Set(values), 2 = filled by Copy of a codeunit the test built, 3 = never filled.
// Owners: "CGD <Diamond|Lece Direct|Lece Deep> <TableNo|Plain> Owner" hold one store and an Integer.
// Cells: <Shape>_<Mode>_<TableNo|Plain>Owner_<Procedure|OnRun|FilledByStoreRun>, _ClearAllInStore, Extra_NoClear / Extra_AfterClearAll
//   (write through one holder, read through the others).
// Facts (the same on 27.5, 28.5 and 29.0; TableNo owner or plain owner, ClearAll in a procedure or in OnRun, store filled by procedure or by
//   Run of the store; ClearAll in the store itself resets the store the same way and the owner's Integer keeps 7):
//   Diamond: every holder of "CGD X" is reset the same way: its Integer goes to 0, its temporary rows stay (a filter and a buffer value
//   are gone), the SingleInstance codeunit inside it keeps all values and rows. This holds for the store's own global (D), for M1 and M2,
//   unshared or shared. A holder that was never filled (an empty "CGD X") stays empty with 0 rows. An insert into the kept rows through
//   one holder adds to the rows (unshared: only that holder; shared: the other holder sees it).
//   Sharing survives ClearAll: where B adopted A's instance (mode 2) or A adopted D (mode 4), a write through one holder reads back through
//   the other, before and after the ClearAll, exactly as without ClearAll (Extra_NoClear = Extra_AfterClearAll in the pairs that share); the
//   declared-twice holders (modes 1 and 3) stay separate instances (a write through M1 does not reach M2 or D).
//   Lece: the SingleInstance codeunit keeps everything it holds, including the nested Manual codeunit (its RecordID, Integers and
//   Text[250]): ClearAll in the owner changes nothing in it, held directly by the store or through a plain codeunit between (there the
//   plain codeunit's Integer goes to 0 and its temporary rows stay). Filled by Set or by Copy of a codeunit the test built, or never
//   filled (all defaults): the same. A second variable of the SingleInstance codeunit reads the same state, and a Set afterwards is read
//   through the store's holder.
// BC versions: 27, 28, 29

table 89288 "CGD Row"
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

codeunit 89289 "CGD Fmt"
{
    procedure FillRows(var T: Record "CGD Row" temporary; N: Integer)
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
    procedure Dirty(var T: Record "CGD Row" temporary)
    begin
        T.Reset();
        T.SetRange("Entry No.", 1);
        T."Entry No." := 77;
        T.Txt := 'BUF';
    end;

    procedure AddRow(var T: Record "CGD Row" temporary)
    begin
        T.Init();
        T."Entry No." := 10;
        T.Txt := 'NEW';
        T.Insert();
    end;

    procedure RowState(var T: Record "CGD Row" temporary): Text
    var
        C: Record "CGD Row" temporary;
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

// SingleInstance leaf inside "CGD X": a value, a text and a temporary record with rows
codeunit 89290 "CGD Leaf SI"
{
    SingleInstance = true;

    var
        N: Integer;
        Txt: Text;
        Tmp: Record "CGD Row" temporary;

    procedure SetAll(NewN: Integer; NewTxt: Text; Rows: Integer)
    var
        Fmt: Codeunit "CGD Fmt";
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
        Fmt: Codeunit "CGD Fmt";
    begin
        exit('n=' + Format(N) + ' txt=' + Txt + ' tmp[' + Fmt.RowState(Tmp) + ']');
    end;
}

// the plain codeunit that two variables hold: an Integer, a temporary record with rows, a SingleInstance codeunit
codeunit 89291 "CGD X"
{
    var
        N: Integer;
        Tmp: Record "CGD Row" temporary;
        Si: Codeunit "CGD Leaf SI";

    procedure Fill(NewN: Integer; Rows: Integer; SiN: Integer)
    var
        Fmt: Codeunit "CGD Fmt";
    begin
        N := NewN;
        Fmt.FillRows(Tmp, Rows);
        Si.SetAll(SiN, 'S', 2);
    end;

    procedure Write(NewN: Integer)
    begin
        N := NewN;
    end;

    procedure ReadN(): Integer
    begin
        exit(N);
    end;

    procedure AddRow()
    var
        Fmt: Codeunit "CGD Fmt";
    begin
        Fmt.AddRow(Tmp);
    end;

    procedure State(): Text
    var
        Fmt: Codeunit "CGD Fmt";
    begin
        exit('n=' + Format(N) + ' tmp[' + Fmt.RowState(Tmp) + '] si[' + Si.State() + ']');
    end;
}

// holder 1 of "CGD X"
codeunit 89292 "CGD M1"
{
    var
        X: Codeunit "CGD X";

    procedure Fill(NewN: Integer; Rows: Integer; SiN: Integer)
    begin
        X.Fill(NewN, Rows, SiN);
    end;

    // one instance, two holders: this holder uses the instance of another holder
    procedure Adopt(var Other: Codeunit "CGD X")
    begin
        X := Other;
    end;

    procedure GetX(var Other: Codeunit "CGD X")
    begin
        Other := X;
    end;

    procedure Write(NewN: Integer)
    begin
        X.Write(NewN);
    end;

    procedure ReadN(): Integer
    begin
        exit(X.ReadN());
    end;

    procedure AddRow()
    begin
        X.AddRow();
    end;

    procedure State(): Text
    begin
        exit(X.State());
    end;
}

// holder 2 of "CGD X"
codeunit 89293 "CGD M2"
{
    var
        X: Codeunit "CGD X";

    procedure Fill(NewN: Integer; Rows: Integer; SiN: Integer)
    begin
        X.Fill(NewN, Rows, SiN);
    end;

    // one instance, two holders: this holder uses the instance of another holder
    procedure Adopt(var Other: Codeunit "CGD X")
    begin
        X := Other;
    end;

    procedure GetX(var Other: Codeunit "CGD X")
    begin
        Other := X;
    end;

    procedure Write(NewN: Integer)
    begin
        X.Write(NewN);
    end;

    procedure ReadN(): Integer
    begin
        exit(X.ReadN());
    end;

    procedure AddRow()
    begin
        X.AddRow();
    end;

    procedure State(): Text
    begin
        exit(X.State());
    end;
}

// store: TableNo, a temporary record, an Integer, "CGD X" directly (D) and two holders A and B. Mode: see the file header.
codeunit 89294 "CGD Diamond Store"
{
    TableNo = "CGD Row";

    var
        TempA: Record "CGD Row" temporary;
        D: Codeunit "CGD X";
        A: Codeunit "CGD M1";
        B: Codeunit "CGD M2";
        Num: Integer;

    procedure Prepare(Mode: Integer)
    var
        Fmt: Codeunit "CGD Fmt";
        Shared: Codeunit "CGD X";
    begin
        TempA.Reset();
        TempA.DeleteAll();
        Fmt.FillRows(TempA, 2);
        Fmt.Dirty(TempA);
        Num := 3;
        case Mode of
            1:
                begin
                    A.Fill(11, 2, 21);
                    B.Fill(12, 3, 22);
                end;
            2:
                begin
                    A.Fill(11, 2, 21);
                    A.GetX(Shared);
                    B.Adopt(Shared);
                end;
            3:
                begin
                    D.Fill(13, 2, 23);
                    A.Fill(11, 3, 21);
                end;
            4:
                begin
                    D.Fill(13, 2, 23);
                    A.Adopt(D);
                end;
        end;
    end;

    procedure AddAfter()
    var
        Fmt: Codeunit "CGD Fmt";
    begin
        Fmt.AddRow(TempA);
        A.AddRow();
    end;

    procedure State(): Text
    var
        Fmt: Codeunit "CGD Fmt";
    begin
        exit('a[' + Fmt.RowState(TempA) + '] num=' + Format(Num) + ' d[' + D.State() + '] m1[' + A.State() + '] m2[' + B.State() + ']');
    end;

    // writes through each holder and reads through every holder
    procedure Extra(): Text
    var
        S: Text;
    begin
        A.Write(91);
        S := 'viaM1[m1=' + Format(A.ReadN()) + ' m2=' + Format(B.ReadN()) + ' d=' + Format(D.ReadN()) + '];';
        B.Write(92);
        S += 'viaM2[m1=' + Format(A.ReadN()) + ' m2=' + Format(B.ReadN()) + ' d=' + Format(D.ReadN()) + '];';
        D.Write(93);
        S += 'viaD[m1=' + Format(A.ReadN()) + ' m2=' + Format(B.ReadN()) + ' d=' + Format(D.ReadN()) + ']';
        exit(S);
    end;

    trigger OnRun()
    begin
        Prepare(Rec.Mode);
    end;

    procedure ResetSelf()
    begin
        ClearAll();
    end;
}

codeunit 89295 "CGD Diamond TableNo Owner"
{
    TableNo = "CGD Row";

    trigger OnRun()
    begin
        ClearAll();
    end;

    var
        Store: Codeunit "CGD Diamond Store";
        Cnt: Integer;

    procedure Prepare(Mode: Integer)
    begin
        Store.Prepare(Mode);
        Cnt := 7;
    end;

    procedure PrepareByRun(Mode: Integer)
    var
        Entry: Record "CGD Row";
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
}


codeunit 89296 "CGD Diamond Plain Owner"
{
    var
        Store: Codeunit "CGD Diamond Store";
        Cnt: Integer;

    procedure Prepare(Mode: Integer)
    begin
        Store.Prepare(Mode);
        Cnt := 7;
    end;

    procedure PrepareByRun(Mode: Integer)
    var
        Entry: Record "CGD Row";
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
}


// the Microsoft codeunit "Error Context Element": EventSubscriberInstance = Manual; a RecordID, an Integer, a Text[250], an Integer
codeunit 89297 "CGD ECE"
{
    EventSubscriberInstance = Manual;

    trigger OnRun()
    begin
    end;

    var
        ContextRecordID: RecordID;
        ContextFieldNo: Integer;
        Description: Text[250];
        ElementID: Integer;

    procedure Set(ID: Integer; ContextRecID: RecordID; ContextFldNo: Integer; AdditionalInfo: Text[250])
    begin
        ContextRecordID := ContextRecID;
        ContextFieldNo := ContextFldNo;
        Description := AdditionalInfo;
        ElementID := ID;
    end;

    procedure GetData(var ID: Integer; var ContextRecID: RecordID; var ContextFldNo: Integer; var AdditionalInfo: Text[250])
    begin
        ContextRecID := ContextRecordID;
        ContextFldNo := ContextFieldNo;
        AdditionalInfo := Description;
        ID := ElementID;
    end;

    procedure Copy(Source: Codeunit "CGD ECE")
    var
        ID: Integer;
        RecID: RecordID;
        FldNo: Integer;
        Info: Text[250];
    begin
        Source.GetData(ID, RecID, FldNo, Info);
        Set(ID, RecID, FldNo, Info);
    end;

    procedure State(): Text
    begin
        exit('id=' + Format(ElementID) + ' rec=' + Format(ContextRecordID) + ' fld=' + Format(ContextFieldNo) + ' info=' + Description);
    end;
}

// the Microsoft codeunit "Last Error Context Element": SingleInstance, one global codeunit
codeunit 89298 "CGD LECE"
{
    SingleInstance = true;

    var
        Element: Codeunit "CGD ECE";

    procedure Set(ID: Integer; ContextRecID: RecordID; ContextFldNo: Integer; AdditionalInfo: Text[250])
    begin
        Element.Set(ID, ContextRecID, ContextFldNo, AdditionalInfo);
    end;

    procedure SetCopy(var Source: Codeunit "CGD ECE")
    begin
        Element.Copy(Source);
    end;

    procedure Wipe()
    var
        Empty: RecordID;
    begin
        Element.Set(0, Empty, 0, '');
    end;

    procedure State(): Text
    begin
        exit(Element.State());
    end;
}

// plain codeunit between the store and "CGD LECE" ("Error Message Management"): an Integer and temporary rows
codeunit 89299 "CGD EMM"
{
    var
        N: Integer;
        Tmp: Record "CGD Row" temporary;
        Last: Codeunit "CGD LECE";

    procedure Fill(NewN: Integer; Rows: Integer)
    var
        Fmt: Codeunit "CGD Fmt";
    begin
        N := NewN;
        Fmt.FillRows(Tmp, Rows);
    end;

    procedure SetElement(ID: Integer; ContextRecID: RecordID; ContextFldNo: Integer; AdditionalInfo: Text[250])
    begin
        Last.Set(ID, ContextRecID, ContextFldNo, AdditionalInfo);
    end;

    procedure SetElementCopy(var Source: Codeunit "CGD ECE")
    begin
        Last.SetCopy(Source);
    end;

    procedure State(): Text
    var
        Fmt: Codeunit "CGD Fmt";
    begin
        exit('n=' + Format(N) + ' tmp[' + Fmt.RowState(Tmp) + '] last[' + Last.State() + ']');
    end;
}

// store: TableNo, a temporary record, an Integer and "CGD LECE" directly. Mode 1: Set(values); 2: Set by Copy of a codeunit; 3: never filled
codeunit 89300 "CGD Lece Direct Store"
{
    TableNo = "CGD Row";

    var
        TempA: Record "CGD Row" temporary;
        L: Codeunit "CGD LECE";
        Num: Integer;

    procedure Prepare(Mode: Integer)
    var
        Fmt: Codeunit "CGD Fmt";
        Row: Record "CGD Row";
        E: Codeunit "CGD ECE";
        Rid: RecordID;
    begin
        TempA.Reset();
        TempA.DeleteAll();
        Fmt.FillRows(TempA, 2);
        Fmt.Dirty(TempA);
        Num := 3;
        Row.Get(1);
        Rid := Row.RecordId();
        
        case Mode of
            1:
                L.Set(7, Rid, 3, 'ctx');
            2:
                begin
                    E.Set(8, Rid, 4, 'copied');
                    L.SetCopy(E);
                end;
        end;
    end;

    procedure AddAfter()
    var
        Fmt: Codeunit "CGD Fmt";
    begin
        Fmt.AddRow(TempA);
    end;

    procedure State(): Text
    var
        Fmt: Codeunit "CGD Fmt";
    begin
        exit('a[' + Fmt.RowState(TempA) + '] num=' + Format(Num) + ' lece[' + L.State() + ']');
    end;

    // a second variable of the SingleInstance codeunit reads it; then it is set again and read through the store
    procedure Extra(): Text
    var
        Other: Codeunit "CGD LECE";
        Row: Record "CGD Row";
        S: Text;
    begin
        Row.Get(1);
        S := 'other[' + Other.State() + '];';
        Other.Set(9, Row.RecordId(), 5, 'again');
        S += 'afterSet other[' + Other.State() + '] store[' + L.State() + ']';
        exit(S);
    end;

    trigger OnRun()
    begin
        Prepare(Rec.Mode);
    end;

    procedure ResetSelf()
    begin
        ClearAll();
    end;
}


// store: TableNo, a temporary record, an Integer and "CGD EMM" (which holds "CGD LECE"). Mode 1: Set(values); 2: Set by Copy of a codeunit; 3: never filled
codeunit 89301 "CGD Lece Deep Store"
{
    TableNo = "CGD Row";

    var
        TempA: Record "CGD Row" temporary;
        M: Codeunit "CGD EMM";
        Num: Integer;

    procedure Prepare(Mode: Integer)
    var
        Fmt: Codeunit "CGD Fmt";
        Row: Record "CGD Row";
        E: Codeunit "CGD ECE";
        Rid: RecordID;
    begin
        TempA.Reset();
        TempA.DeleteAll();
        Fmt.FillRows(TempA, 2);
        Fmt.Dirty(TempA);
        Num := 3;
        Row.Get(1);
        Rid := Row.RecordId();
        M.Fill(5, 2);
        case Mode of
            1:
                M.SetElement(7, Rid, 3, 'ctx');
            2:
                begin
                    E.Set(8, Rid, 4, 'copied');
                    M.SetElementCopy(E);
                end;
        end;
    end;

    procedure AddAfter()
    var
        Fmt: Codeunit "CGD Fmt";
    begin
        Fmt.AddRow(TempA);
    end;

    procedure State(): Text
    var
        Fmt: Codeunit "CGD Fmt";
    begin
        exit('a[' + Fmt.RowState(TempA) + '] num=' + Format(Num) + ' emm[' + M.State() + ']');
    end;

    // a second variable of the SingleInstance codeunit reads it; then it is set again and read through the store
    procedure Extra(): Text
    var
        Other: Codeunit "CGD LECE";
        Row: Record "CGD Row";
        S: Text;
    begin
        Row.Get(1);
        S := 'other[' + Other.State() + '];';
        Other.Set(9, Row.RecordId(), 5, 'again');
        S += 'afterSet other[' + Other.State() + '] store[' + M.State() + ']';
        exit(S);
    end;

    trigger OnRun()
    begin
        Prepare(Rec.Mode);
    end;

    procedure ResetSelf()
    begin
        ClearAll();
    end;
}


codeunit 89302 "CGD Lece Direct TableNo Owner"
{
    TableNo = "CGD Row";

    trigger OnRun()
    begin
        ClearAll();
    end;

    var
        Store: Codeunit "CGD Lece Direct Store";
        Cnt: Integer;

    procedure Prepare(Mode: Integer)
    begin
        Store.Prepare(Mode);
        Cnt := 7;
    end;

    procedure PrepareByRun(Mode: Integer)
    var
        Entry: Record "CGD Row";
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
}


codeunit 89303 "CGD Lece Direct Plain Owner"
{
    var
        Store: Codeunit "CGD Lece Direct Store";
        Cnt: Integer;

    procedure Prepare(Mode: Integer)
    begin
        Store.Prepare(Mode);
        Cnt := 7;
    end;

    procedure PrepareByRun(Mode: Integer)
    var
        Entry: Record "CGD Row";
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
}


codeunit 89304 "CGD Lece Deep TableNo Owner"
{
    TableNo = "CGD Row";

    trigger OnRun()
    begin
        ClearAll();
    end;

    var
        Store: Codeunit "CGD Lece Deep Store";
        Cnt: Integer;

    procedure Prepare(Mode: Integer)
    begin
        Store.Prepare(Mode);
        Cnt := 7;
    end;

    procedure PrepareByRun(Mode: Integer)
    var
        Entry: Record "CGD Row";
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
}


codeunit 89305 "CGD Lece Deep Plain Owner"
{
    var
        Store: Codeunit "CGD Lece Deep Store";
        Cnt: Integer;

    procedure Prepare(Mode: Integer)
    begin
        Store.Prepare(Mode);
        Cnt := 7;
    end;

    procedure PrepareByRun(Mode: Integer)
    var
        Entry: Record "CGD Row";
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
}


codeunit 89306 "CGD ClearAll Diamond Tests"
{
    Subtype = Test;

    local procedure Setup()
    var
        Row: Record "CGD Row";
        Si: Codeunit "CGD Leaf SI";
        Last: Codeunit "CGD LECE";
    begin
        Row.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row.Txt := 'persist';
        Row.Insert();
        Si.Wipe();
        Last.Wipe();
    end;


    [Test]
    procedure Diamond_M1_TableNoOwner_Procedure()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Diamond TableNo Owner";
    begin
        Setup();
        R.Prepare(1);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        R.AddAfter();
        Observer.Observe('after insert', R.State());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 d[n=0 tmp[rows=0 all=0 filt= buf=0/] si[n=22 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m1[n=11 tmp[rows=2 all=2 filt= buf=2/R2] si[n=22 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m2[n=12 tmp[rows=3 all=3 filt= buf=3/R3] si[n=22 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 d[n=0 tmp[rows=0 all=0 filt= buf=0/] si[n=22 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m1[n=0 tmp[rows=2 all=2 filt= buf=0/] si[n=22 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m2[n=0 tmp[rows=3 all=3 filt= buf=0/] si[n=22 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] cnt=0');
        Observer.Expect('after insert', 'a[rows=3 all=3 filt= buf=10/NEW] num=0 d[n=0 tmp[rows=0 all=0 filt= buf=0/] si[n=22 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m1[n=0 tmp[rows=3 all=3 filt= buf=10/NEW] si[n=22 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m2[n=0 tmp[rows=3 all=3 filt= buf=0/] si[n=22 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] cnt=0');
        Observer.Verify();
    end;


    [Test]
    procedure Diamond_M1_PlainOwner_Procedure()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Diamond Plain Owner";
    begin
        Setup();
        R.Prepare(1);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        R.AddAfter();
        Observer.Observe('after insert', R.State());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 d[n=0 tmp[rows=0 all=0 filt= buf=0/] si[n=22 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m1[n=11 tmp[rows=2 all=2 filt= buf=2/R2] si[n=22 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m2[n=12 tmp[rows=3 all=3 filt= buf=3/R3] si[n=22 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 d[n=0 tmp[rows=0 all=0 filt= buf=0/] si[n=22 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m1[n=0 tmp[rows=2 all=2 filt= buf=0/] si[n=22 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m2[n=0 tmp[rows=3 all=3 filt= buf=0/] si[n=22 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] cnt=0');
        Observer.Expect('after insert', 'a[rows=3 all=3 filt= buf=10/NEW] num=0 d[n=0 tmp[rows=0 all=0 filt= buf=0/] si[n=22 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m1[n=0 tmp[rows=3 all=3 filt= buf=10/NEW] si[n=22 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m2[n=0 tmp[rows=3 all=3 filt= buf=0/] si[n=22 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] cnt=0');
        Observer.Verify();
    end;


    [Test]
    procedure Diamond_M1_TableNoOwner_OnRun()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Diamond TableNo Owner";
        Entry: Record "CGD Row";
    begin
        Setup();
        R.Prepare(1);
        Observer.Observe('before', R.State());
        R.Run(Entry);
        Observer.Observe('after', R.State());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 d[n=0 tmp[rows=0 all=0 filt= buf=0/] si[n=22 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m1[n=11 tmp[rows=2 all=2 filt= buf=2/R2] si[n=22 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m2[n=12 tmp[rows=3 all=3 filt= buf=3/R3] si[n=22 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 d[n=0 tmp[rows=0 all=0 filt= buf=0/] si[n=22 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m1[n=0 tmp[rows=2 all=2 filt= buf=0/] si[n=22 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m2[n=0 tmp[rows=3 all=3 filt= buf=0/] si[n=22 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] cnt=0');
        Observer.Verify();
    end;


    [Test]
    procedure Diamond_M1_TableNoOwner_FilledByStoreRun()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Diamond TableNo Owner";
    begin
        Setup();
        R.PrepareByRun(1);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        R.AddAfter();
        Observer.Observe('after insert', R.State());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 d[n=0 tmp[rows=0 all=0 filt= buf=0/] si[n=22 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m1[n=11 tmp[rows=2 all=2 filt= buf=2/R2] si[n=22 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m2[n=12 tmp[rows=3 all=3 filt= buf=3/R3] si[n=22 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 d[n=0 tmp[rows=0 all=0 filt= buf=0/] si[n=22 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m1[n=0 tmp[rows=2 all=2 filt= buf=0/] si[n=22 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m2[n=0 tmp[rows=3 all=3 filt= buf=0/] si[n=22 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] cnt=0');
        Observer.Expect('after insert', 'a[rows=3 all=3 filt= buf=10/NEW] num=0 d[n=0 tmp[rows=0 all=0 filt= buf=0/] si[n=22 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m1[n=0 tmp[rows=3 all=3 filt= buf=10/NEW] si[n=22 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m2[n=0 tmp[rows=3 all=3 filt= buf=0/] si[n=22 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] cnt=0');
        Observer.Verify();
    end;


    [Test]
    procedure Diamond_M1_TableNoOwner_ClearAllInStore()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Diamond TableNo Owner";
    begin
        Setup();
        R.Prepare(1);
        Observer.Observe('before', R.State());
        R.ResetStore();
        Observer.Observe('after', R.State());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 d[n=0 tmp[rows=0 all=0 filt= buf=0/] si[n=22 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m1[n=11 tmp[rows=2 all=2 filt= buf=2/R2] si[n=22 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m2[n=12 tmp[rows=3 all=3 filt= buf=3/R3] si[n=22 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 d[n=0 tmp[rows=0 all=0 filt= buf=0/] si[n=22 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m1[n=0 tmp[rows=2 all=2 filt= buf=0/] si[n=22 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m2[n=0 tmp[rows=3 all=3 filt= buf=0/] si[n=22 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] cnt=7');
        Observer.Verify();
    end;


    [Test]
    procedure Diamond_M1_Extra_NoClear()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Diamond TableNo Owner";
    begin
        Setup();
        R.Prepare(1);
        Observer.Observe('before', R.State());
        Observer.Observe('extra', R.Extra());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 d[n=0 tmp[rows=0 all=0 filt= buf=0/] si[n=22 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m1[n=11 tmp[rows=2 all=2 filt= buf=2/R2] si[n=22 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m2[n=12 tmp[rows=3 all=3 filt= buf=3/R3] si[n=22 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] cnt=7');
        Observer.Expect('extra', 'viaM1[m1=91 m2=12 d=0];viaM2[m1=91 m2=92 d=0];viaD[m1=91 m2=92 d=93]');
        Observer.Verify();
    end;


    [Test]
    procedure Diamond_M1_Extra_AfterClearAll()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Diamond TableNo Owner";
    begin
        Setup();
        R.Prepare(1);
        R.ResetState();
        Observer.Observe('after', R.State());
        Observer.Observe('extra', R.Extra());
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 d[n=0 tmp[rows=0 all=0 filt= buf=0/] si[n=22 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m1[n=0 tmp[rows=2 all=2 filt= buf=0/] si[n=22 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m2[n=0 tmp[rows=3 all=3 filt= buf=0/] si[n=22 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] cnt=0');
        Observer.Expect('extra', 'viaM1[m1=91 m2=0 d=0];viaM2[m1=91 m2=92 d=0];viaD[m1=91 m2=92 d=93]');
        Observer.Verify();
    end;


    [Test]
    procedure Diamond_M2_TableNoOwner_Procedure()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Diamond TableNo Owner";
    begin
        Setup();
        R.Prepare(2);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        R.AddAfter();
        Observer.Observe('after insert', R.State());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 d[n=0 tmp[rows=0 all=0 filt= buf=0/] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m1[n=11 tmp[rows=2 all=2 filt= buf=2/R2] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m2[n=11 tmp[rows=2 all=2 filt= buf=2/R2] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 d[n=0 tmp[rows=0 all=0 filt= buf=0/] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m1[n=0 tmp[rows=2 all=2 filt= buf=0/] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m2[n=0 tmp[rows=2 all=2 filt= buf=0/] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] cnt=0');
        Observer.Expect('after insert', 'a[rows=3 all=3 filt= buf=10/NEW] num=0 d[n=0 tmp[rows=0 all=0 filt= buf=0/] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m1[n=0 tmp[rows=3 all=3 filt= buf=10/NEW] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m2[n=0 tmp[rows=3 all=3 filt= buf=10/NEW] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] cnt=0');
        Observer.Verify();
    end;


    [Test]
    procedure Diamond_M2_PlainOwner_Procedure()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Diamond Plain Owner";
    begin
        Setup();
        R.Prepare(2);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        R.AddAfter();
        Observer.Observe('after insert', R.State());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 d[n=0 tmp[rows=0 all=0 filt= buf=0/] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m1[n=11 tmp[rows=2 all=2 filt= buf=2/R2] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m2[n=11 tmp[rows=2 all=2 filt= buf=2/R2] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 d[n=0 tmp[rows=0 all=0 filt= buf=0/] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m1[n=0 tmp[rows=2 all=2 filt= buf=0/] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m2[n=0 tmp[rows=2 all=2 filt= buf=0/] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] cnt=0');
        Observer.Expect('after insert', 'a[rows=3 all=3 filt= buf=10/NEW] num=0 d[n=0 tmp[rows=0 all=0 filt= buf=0/] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m1[n=0 tmp[rows=3 all=3 filt= buf=10/NEW] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m2[n=0 tmp[rows=3 all=3 filt= buf=10/NEW] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] cnt=0');
        Observer.Verify();
    end;


    [Test]
    procedure Diamond_M2_TableNoOwner_OnRun()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Diamond TableNo Owner";
        Entry: Record "CGD Row";
    begin
        Setup();
        R.Prepare(2);
        Observer.Observe('before', R.State());
        R.Run(Entry);
        Observer.Observe('after', R.State());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 d[n=0 tmp[rows=0 all=0 filt= buf=0/] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m1[n=11 tmp[rows=2 all=2 filt= buf=2/R2] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m2[n=11 tmp[rows=2 all=2 filt= buf=2/R2] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 d[n=0 tmp[rows=0 all=0 filt= buf=0/] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m1[n=0 tmp[rows=2 all=2 filt= buf=0/] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m2[n=0 tmp[rows=2 all=2 filt= buf=0/] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] cnt=0');
        Observer.Verify();
    end;


    [Test]
    procedure Diamond_M2_TableNoOwner_FilledByStoreRun()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Diamond TableNo Owner";
    begin
        Setup();
        R.PrepareByRun(2);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        R.AddAfter();
        Observer.Observe('after insert', R.State());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 d[n=0 tmp[rows=0 all=0 filt= buf=0/] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m1[n=11 tmp[rows=2 all=2 filt= buf=2/R2] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m2[n=11 tmp[rows=2 all=2 filt= buf=2/R2] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 d[n=0 tmp[rows=0 all=0 filt= buf=0/] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m1[n=0 tmp[rows=2 all=2 filt= buf=0/] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m2[n=0 tmp[rows=2 all=2 filt= buf=0/] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] cnt=0');
        Observer.Expect('after insert', 'a[rows=3 all=3 filt= buf=10/NEW] num=0 d[n=0 tmp[rows=0 all=0 filt= buf=0/] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m1[n=0 tmp[rows=3 all=3 filt= buf=10/NEW] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m2[n=0 tmp[rows=3 all=3 filt= buf=10/NEW] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] cnt=0');
        Observer.Verify();
    end;


    [Test]
    procedure Diamond_M2_TableNoOwner_ClearAllInStore()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Diamond TableNo Owner";
    begin
        Setup();
        R.Prepare(2);
        Observer.Observe('before', R.State());
        R.ResetStore();
        Observer.Observe('after', R.State());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 d[n=0 tmp[rows=0 all=0 filt= buf=0/] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m1[n=11 tmp[rows=2 all=2 filt= buf=2/R2] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m2[n=11 tmp[rows=2 all=2 filt= buf=2/R2] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 d[n=0 tmp[rows=0 all=0 filt= buf=0/] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m1[n=0 tmp[rows=2 all=2 filt= buf=0/] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m2[n=0 tmp[rows=2 all=2 filt= buf=0/] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] cnt=7');
        Observer.Verify();
    end;


    [Test]
    procedure Diamond_M2_Extra_NoClear()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Diamond TableNo Owner";
    begin
        Setup();
        R.Prepare(2);
        Observer.Observe('before', R.State());
        Observer.Observe('extra', R.Extra());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 d[n=0 tmp[rows=0 all=0 filt= buf=0/] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m1[n=11 tmp[rows=2 all=2 filt= buf=2/R2] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m2[n=11 tmp[rows=2 all=2 filt= buf=2/R2] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] cnt=7');
        Observer.Expect('extra', 'viaM1[m1=91 m2=91 d=0];viaM2[m1=92 m2=92 d=0];viaD[m1=92 m2=92 d=93]');
        Observer.Verify();
    end;


    [Test]
    procedure Diamond_M2_Extra_AfterClearAll()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Diamond TableNo Owner";
    begin
        Setup();
        R.Prepare(2);
        R.ResetState();
        Observer.Observe('after', R.State());
        Observer.Observe('extra', R.Extra());
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 d[n=0 tmp[rows=0 all=0 filt= buf=0/] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m1[n=0 tmp[rows=2 all=2 filt= buf=0/] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m2[n=0 tmp[rows=2 all=2 filt= buf=0/] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] cnt=0');
        Observer.Expect('extra', 'viaM1[m1=91 m2=91 d=0];viaM2[m1=92 m2=92 d=0];viaD[m1=92 m2=92 d=93]');
        Observer.Verify();
    end;


    [Test]
    procedure Diamond_M3_TableNoOwner_Procedure()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Diamond TableNo Owner";
    begin
        Setup();
        R.Prepare(3);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        R.AddAfter();
        Observer.Observe('after insert', R.State());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 d[n=13 tmp[rows=2 all=2 filt= buf=2/R2] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m1[n=11 tmp[rows=3 all=3 filt= buf=3/R3] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m2[n=0 tmp[rows=0 all=0 filt= buf=0/] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 d[n=0 tmp[rows=2 all=2 filt= buf=0/] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m1[n=0 tmp[rows=3 all=3 filt= buf=0/] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m2[n=0 tmp[rows=0 all=0 filt= buf=0/] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] cnt=0');
        Observer.Expect('after insert', 'a[rows=3 all=3 filt= buf=10/NEW] num=0 d[n=0 tmp[rows=2 all=2 filt= buf=0/] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m1[n=0 tmp[rows=4 all=4 filt= buf=10/NEW] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m2[n=0 tmp[rows=0 all=0 filt= buf=0/] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] cnt=0');
        Observer.Verify();
    end;


    [Test]
    procedure Diamond_M3_PlainOwner_Procedure()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Diamond Plain Owner";
    begin
        Setup();
        R.Prepare(3);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        R.AddAfter();
        Observer.Observe('after insert', R.State());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 d[n=13 tmp[rows=2 all=2 filt= buf=2/R2] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m1[n=11 tmp[rows=3 all=3 filt= buf=3/R3] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m2[n=0 tmp[rows=0 all=0 filt= buf=0/] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 d[n=0 tmp[rows=2 all=2 filt= buf=0/] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m1[n=0 tmp[rows=3 all=3 filt= buf=0/] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m2[n=0 tmp[rows=0 all=0 filt= buf=0/] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] cnt=0');
        Observer.Expect('after insert', 'a[rows=3 all=3 filt= buf=10/NEW] num=0 d[n=0 tmp[rows=2 all=2 filt= buf=0/] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m1[n=0 tmp[rows=4 all=4 filt= buf=10/NEW] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m2[n=0 tmp[rows=0 all=0 filt= buf=0/] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] cnt=0');
        Observer.Verify();
    end;


    [Test]
    procedure Diamond_M3_TableNoOwner_OnRun()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Diamond TableNo Owner";
        Entry: Record "CGD Row";
    begin
        Setup();
        R.Prepare(3);
        Observer.Observe('before', R.State());
        R.Run(Entry);
        Observer.Observe('after', R.State());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 d[n=13 tmp[rows=2 all=2 filt= buf=2/R2] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m1[n=11 tmp[rows=3 all=3 filt= buf=3/R3] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m2[n=0 tmp[rows=0 all=0 filt= buf=0/] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 d[n=0 tmp[rows=2 all=2 filt= buf=0/] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m1[n=0 tmp[rows=3 all=3 filt= buf=0/] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m2[n=0 tmp[rows=0 all=0 filt= buf=0/] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] cnt=0');
        Observer.Verify();
    end;


    [Test]
    procedure Diamond_M3_TableNoOwner_FilledByStoreRun()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Diamond TableNo Owner";
    begin
        Setup();
        R.PrepareByRun(3);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        R.AddAfter();
        Observer.Observe('after insert', R.State());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 d[n=13 tmp[rows=2 all=2 filt= buf=2/R2] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m1[n=11 tmp[rows=3 all=3 filt= buf=3/R3] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m2[n=0 tmp[rows=0 all=0 filt= buf=0/] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 d[n=0 tmp[rows=2 all=2 filt= buf=0/] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m1[n=0 tmp[rows=3 all=3 filt= buf=0/] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m2[n=0 tmp[rows=0 all=0 filt= buf=0/] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] cnt=0');
        Observer.Expect('after insert', 'a[rows=3 all=3 filt= buf=10/NEW] num=0 d[n=0 tmp[rows=2 all=2 filt= buf=0/] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m1[n=0 tmp[rows=4 all=4 filt= buf=10/NEW] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m2[n=0 tmp[rows=0 all=0 filt= buf=0/] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] cnt=0');
        Observer.Verify();
    end;


    [Test]
    procedure Diamond_M3_TableNoOwner_ClearAllInStore()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Diamond TableNo Owner";
    begin
        Setup();
        R.Prepare(3);
        Observer.Observe('before', R.State());
        R.ResetStore();
        Observer.Observe('after', R.State());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 d[n=13 tmp[rows=2 all=2 filt= buf=2/R2] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m1[n=11 tmp[rows=3 all=3 filt= buf=3/R3] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m2[n=0 tmp[rows=0 all=0 filt= buf=0/] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 d[n=0 tmp[rows=2 all=2 filt= buf=0/] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m1[n=0 tmp[rows=3 all=3 filt= buf=0/] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m2[n=0 tmp[rows=0 all=0 filt= buf=0/] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] cnt=7');
        Observer.Verify();
    end;


    [Test]
    procedure Diamond_M3_Extra_NoClear()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Diamond TableNo Owner";
    begin
        Setup();
        R.Prepare(3);
        Observer.Observe('before', R.State());
        Observer.Observe('extra', R.Extra());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 d[n=13 tmp[rows=2 all=2 filt= buf=2/R2] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m1[n=11 tmp[rows=3 all=3 filt= buf=3/R3] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m2[n=0 tmp[rows=0 all=0 filt= buf=0/] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] cnt=7');
        Observer.Expect('extra', 'viaM1[m1=91 m2=0 d=13];viaM2[m1=91 m2=92 d=13];viaD[m1=91 m2=92 d=93]');
        Observer.Verify();
    end;


    [Test]
    procedure Diamond_M3_Extra_AfterClearAll()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Diamond TableNo Owner";
    begin
        Setup();
        R.Prepare(3);
        R.ResetState();
        Observer.Observe('after', R.State());
        Observer.Observe('extra', R.Extra());
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 d[n=0 tmp[rows=2 all=2 filt= buf=0/] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m1[n=0 tmp[rows=3 all=3 filt= buf=0/] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m2[n=0 tmp[rows=0 all=0 filt= buf=0/] si[n=21 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] cnt=0');
        Observer.Expect('extra', 'viaM1[m1=91 m2=0 d=0];viaM2[m1=91 m2=92 d=0];viaD[m1=91 m2=92 d=93]');
        Observer.Verify();
    end;


    [Test]
    procedure Diamond_M4_TableNoOwner_Procedure()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Diamond TableNo Owner";
    begin
        Setup();
        R.Prepare(4);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        R.AddAfter();
        Observer.Observe('after insert', R.State());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 d[n=13 tmp[rows=2 all=2 filt= buf=2/R2] si[n=23 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m1[n=13 tmp[rows=2 all=2 filt= buf=2/R2] si[n=23 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m2[n=0 tmp[rows=0 all=0 filt= buf=0/] si[n=23 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 d[n=0 tmp[rows=2 all=2 filt= buf=0/] si[n=23 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m1[n=0 tmp[rows=2 all=2 filt= buf=0/] si[n=23 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m2[n=0 tmp[rows=0 all=0 filt= buf=0/] si[n=23 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] cnt=0');
        Observer.Expect('after insert', 'a[rows=3 all=3 filt= buf=10/NEW] num=0 d[n=0 tmp[rows=3 all=3 filt= buf=10/NEW] si[n=23 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m1[n=0 tmp[rows=3 all=3 filt= buf=10/NEW] si[n=23 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m2[n=0 tmp[rows=0 all=0 filt= buf=0/] si[n=23 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] cnt=0');
        Observer.Verify();
    end;


    [Test]
    procedure Diamond_M4_PlainOwner_Procedure()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Diamond Plain Owner";
    begin
        Setup();
        R.Prepare(4);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        R.AddAfter();
        Observer.Observe('after insert', R.State());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 d[n=13 tmp[rows=2 all=2 filt= buf=2/R2] si[n=23 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m1[n=13 tmp[rows=2 all=2 filt= buf=2/R2] si[n=23 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m2[n=0 tmp[rows=0 all=0 filt= buf=0/] si[n=23 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 d[n=0 tmp[rows=2 all=2 filt= buf=0/] si[n=23 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m1[n=0 tmp[rows=2 all=2 filt= buf=0/] si[n=23 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m2[n=0 tmp[rows=0 all=0 filt= buf=0/] si[n=23 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] cnt=0');
        Observer.Expect('after insert', 'a[rows=3 all=3 filt= buf=10/NEW] num=0 d[n=0 tmp[rows=3 all=3 filt= buf=10/NEW] si[n=23 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m1[n=0 tmp[rows=3 all=3 filt= buf=10/NEW] si[n=23 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m2[n=0 tmp[rows=0 all=0 filt= buf=0/] si[n=23 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] cnt=0');
        Observer.Verify();
    end;


    [Test]
    procedure Diamond_M4_TableNoOwner_OnRun()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Diamond TableNo Owner";
        Entry: Record "CGD Row";
    begin
        Setup();
        R.Prepare(4);
        Observer.Observe('before', R.State());
        R.Run(Entry);
        Observer.Observe('after', R.State());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 d[n=13 tmp[rows=2 all=2 filt= buf=2/R2] si[n=23 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m1[n=13 tmp[rows=2 all=2 filt= buf=2/R2] si[n=23 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m2[n=0 tmp[rows=0 all=0 filt= buf=0/] si[n=23 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 d[n=0 tmp[rows=2 all=2 filt= buf=0/] si[n=23 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m1[n=0 tmp[rows=2 all=2 filt= buf=0/] si[n=23 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m2[n=0 tmp[rows=0 all=0 filt= buf=0/] si[n=23 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] cnt=0');
        Observer.Verify();
    end;


    [Test]
    procedure Diamond_M4_TableNoOwner_FilledByStoreRun()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Diamond TableNo Owner";
    begin
        Setup();
        R.PrepareByRun(4);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        R.AddAfter();
        Observer.Observe('after insert', R.State());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 d[n=13 tmp[rows=2 all=2 filt= buf=2/R2] si[n=23 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m1[n=13 tmp[rows=2 all=2 filt= buf=2/R2] si[n=23 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m2[n=0 tmp[rows=0 all=0 filt= buf=0/] si[n=23 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 d[n=0 tmp[rows=2 all=2 filt= buf=0/] si[n=23 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m1[n=0 tmp[rows=2 all=2 filt= buf=0/] si[n=23 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m2[n=0 tmp[rows=0 all=0 filt= buf=0/] si[n=23 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] cnt=0');
        Observer.Expect('after insert', 'a[rows=3 all=3 filt= buf=10/NEW] num=0 d[n=0 tmp[rows=3 all=3 filt= buf=10/NEW] si[n=23 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m1[n=0 tmp[rows=3 all=3 filt= buf=10/NEW] si[n=23 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m2[n=0 tmp[rows=0 all=0 filt= buf=0/] si[n=23 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] cnt=0');
        Observer.Verify();
    end;


    [Test]
    procedure Diamond_M4_TableNoOwner_ClearAllInStore()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Diamond TableNo Owner";
    begin
        Setup();
        R.Prepare(4);
        Observer.Observe('before', R.State());
        R.ResetStore();
        Observer.Observe('after', R.State());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 d[n=13 tmp[rows=2 all=2 filt= buf=2/R2] si[n=23 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m1[n=13 tmp[rows=2 all=2 filt= buf=2/R2] si[n=23 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m2[n=0 tmp[rows=0 all=0 filt= buf=0/] si[n=23 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 d[n=0 tmp[rows=2 all=2 filt= buf=0/] si[n=23 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m1[n=0 tmp[rows=2 all=2 filt= buf=0/] si[n=23 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m2[n=0 tmp[rows=0 all=0 filt= buf=0/] si[n=23 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] cnt=7');
        Observer.Verify();
    end;


    [Test]
    procedure Diamond_M4_Extra_NoClear()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Diamond TableNo Owner";
    begin
        Setup();
        R.Prepare(4);
        Observer.Observe('before', R.State());
        Observer.Observe('extra', R.Extra());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 d[n=13 tmp[rows=2 all=2 filt= buf=2/R2] si[n=23 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m1[n=13 tmp[rows=2 all=2 filt= buf=2/R2] si[n=23 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m2[n=0 tmp[rows=0 all=0 filt= buf=0/] si[n=23 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] cnt=7');
        Observer.Expect('extra', 'viaM1[m1=91 m2=0 d=91];viaM2[m1=91 m2=92 d=91];viaD[m1=93 m2=92 d=93]');
        Observer.Verify();
    end;


    [Test]
    procedure Diamond_M4_Extra_AfterClearAll()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Diamond TableNo Owner";
    begin
        Setup();
        R.Prepare(4);
        R.ResetState();
        Observer.Observe('after', R.State());
        Observer.Observe('extra', R.Extra());
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 d[n=0 tmp[rows=2 all=2 filt= buf=0/] si[n=23 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m1[n=0 tmp[rows=2 all=2 filt= buf=0/] si[n=23 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] m2[n=0 tmp[rows=0 all=0 filt= buf=0/] si[n=23 txt=S tmp[rows=2 all=2 filt= buf=2/R2]]] cnt=0');
        Observer.Expect('extra', 'viaM1[m1=91 m2=0 d=91];viaM2[m1=91 m2=92 d=91];viaD[m1=93 m2=92 d=93]');
        Observer.Verify();
    end;


    [Test]
    procedure LeceDirect_M1_TableNoOwner_Procedure()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Lece Direct TableNo Owner";
    begin
        Setup();
        R.Prepare(1);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 lece[id=7 rec=CGD Row: 1 fld=3 info=ctx] cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 lece[id=7 rec=CGD Row: 1 fld=3 info=ctx] cnt=0');
        Observer.Verify();
    end;


    [Test]
    procedure LeceDirect_M1_PlainOwner_Procedure()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Lece Direct Plain Owner";
    begin
        Setup();
        R.Prepare(1);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 lece[id=7 rec=CGD Row: 1 fld=3 info=ctx] cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 lece[id=7 rec=CGD Row: 1 fld=3 info=ctx] cnt=0');
        Observer.Verify();
    end;


    [Test]
    procedure LeceDirect_M1_TableNoOwner_OnRun()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Lece Direct TableNo Owner";
        Entry: Record "CGD Row";
    begin
        Setup();
        R.Prepare(1);
        Observer.Observe('before', R.State());
        R.Run(Entry);
        Observer.Observe('after', R.State());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 lece[id=7 rec=CGD Row: 1 fld=3 info=ctx] cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 lece[id=7 rec=CGD Row: 1 fld=3 info=ctx] cnt=0');
        Observer.Verify();
    end;


    [Test]
    procedure LeceDirect_M1_TableNoOwner_ClearAllInStore()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Lece Direct TableNo Owner";
    begin
        Setup();
        R.Prepare(1);
        Observer.Observe('before', R.State());
        R.ResetStore();
        Observer.Observe('after', R.State());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 lece[id=7 rec=CGD Row: 1 fld=3 info=ctx] cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 lece[id=7 rec=CGD Row: 1 fld=3 info=ctx] cnt=7');
        Observer.Verify();
    end;


    [Test]
    procedure LeceDirect_M1_Extra_NoClear()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Lece Direct TableNo Owner";
    begin
        Setup();
        R.Prepare(1);
        Observer.Observe('before', R.State());
        Observer.Observe('extra', R.Extra());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 lece[id=7 rec=CGD Row: 1 fld=3 info=ctx] cnt=7');
        Observer.Expect('extra', 'other[id=7 rec=CGD Row: 1 fld=3 info=ctx];afterSet other[id=9 rec=CGD Row: 1 fld=5 info=again] store[id=9 rec=CGD Row: 1 fld=5 info=again]');
        Observer.Verify();
    end;


    [Test]
    procedure LeceDirect_M1_Extra_AfterClearAll()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Lece Direct TableNo Owner";
    begin
        Setup();
        R.Prepare(1);
        R.ResetState();
        Observer.Observe('after', R.State());
        Observer.Observe('extra', R.Extra());
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 lece[id=7 rec=CGD Row: 1 fld=3 info=ctx] cnt=0');
        Observer.Expect('extra', 'other[id=7 rec=CGD Row: 1 fld=3 info=ctx];afterSet other[id=9 rec=CGD Row: 1 fld=5 info=again] store[id=9 rec=CGD Row: 1 fld=5 info=again]');
        Observer.Verify();
    end;


    [Test]
    procedure LeceDirect_M2_TableNoOwner_Procedure()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Lece Direct TableNo Owner";
    begin
        Setup();
        R.Prepare(2);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 lece[id=8 rec=CGD Row: 1 fld=4 info=copied] cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 lece[id=8 rec=CGD Row: 1 fld=4 info=copied] cnt=0');
        Observer.Verify();
    end;


    [Test]
    procedure LeceDirect_M2_PlainOwner_Procedure()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Lece Direct Plain Owner";
    begin
        Setup();
        R.Prepare(2);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 lece[id=8 rec=CGD Row: 1 fld=4 info=copied] cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 lece[id=8 rec=CGD Row: 1 fld=4 info=copied] cnt=0');
        Observer.Verify();
    end;


    [Test]
    procedure LeceDirect_M2_TableNoOwner_OnRun()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Lece Direct TableNo Owner";
        Entry: Record "CGD Row";
    begin
        Setup();
        R.Prepare(2);
        Observer.Observe('before', R.State());
        R.Run(Entry);
        Observer.Observe('after', R.State());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 lece[id=8 rec=CGD Row: 1 fld=4 info=copied] cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 lece[id=8 rec=CGD Row: 1 fld=4 info=copied] cnt=0');
        Observer.Verify();
    end;


    [Test]
    procedure LeceDirect_M2_TableNoOwner_ClearAllInStore()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Lece Direct TableNo Owner";
    begin
        Setup();
        R.Prepare(2);
        Observer.Observe('before', R.State());
        R.ResetStore();
        Observer.Observe('after', R.State());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 lece[id=8 rec=CGD Row: 1 fld=4 info=copied] cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 lece[id=8 rec=CGD Row: 1 fld=4 info=copied] cnt=7');
        Observer.Verify();
    end;


    [Test]
    procedure LeceDirect_M2_Extra_NoClear()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Lece Direct TableNo Owner";
    begin
        Setup();
        R.Prepare(2);
        Observer.Observe('before', R.State());
        Observer.Observe('extra', R.Extra());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 lece[id=8 rec=CGD Row: 1 fld=4 info=copied] cnt=7');
        Observer.Expect('extra', 'other[id=8 rec=CGD Row: 1 fld=4 info=copied];afterSet other[id=9 rec=CGD Row: 1 fld=5 info=again] store[id=9 rec=CGD Row: 1 fld=5 info=again]');
        Observer.Verify();
    end;


    [Test]
    procedure LeceDirect_M2_Extra_AfterClearAll()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Lece Direct TableNo Owner";
    begin
        Setup();
        R.Prepare(2);
        R.ResetState();
        Observer.Observe('after', R.State());
        Observer.Observe('extra', R.Extra());
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 lece[id=8 rec=CGD Row: 1 fld=4 info=copied] cnt=0');
        Observer.Expect('extra', 'other[id=8 rec=CGD Row: 1 fld=4 info=copied];afterSet other[id=9 rec=CGD Row: 1 fld=5 info=again] store[id=9 rec=CGD Row: 1 fld=5 info=again]');
        Observer.Verify();
    end;


    [Test]
    procedure LeceDirect_M3_TableNoOwner_Procedure()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Lece Direct TableNo Owner";
    begin
        Setup();
        R.Prepare(3);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 lece[id=0 rec= fld=0 info=] cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 lece[id=0 rec= fld=0 info=] cnt=0');
        Observer.Verify();
    end;


    [Test]
    procedure LeceDirect_M3_PlainOwner_Procedure()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Lece Direct Plain Owner";
    begin
        Setup();
        R.Prepare(3);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 lece[id=0 rec= fld=0 info=] cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 lece[id=0 rec= fld=0 info=] cnt=0');
        Observer.Verify();
    end;


    [Test]
    procedure LeceDirect_M3_TableNoOwner_OnRun()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Lece Direct TableNo Owner";
        Entry: Record "CGD Row";
    begin
        Setup();
        R.Prepare(3);
        Observer.Observe('before', R.State());
        R.Run(Entry);
        Observer.Observe('after', R.State());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 lece[id=0 rec= fld=0 info=] cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 lece[id=0 rec= fld=0 info=] cnt=0');
        Observer.Verify();
    end;


    [Test]
    procedure LeceDirect_M3_TableNoOwner_ClearAllInStore()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Lece Direct TableNo Owner";
    begin
        Setup();
        R.Prepare(3);
        Observer.Observe('before', R.State());
        R.ResetStore();
        Observer.Observe('after', R.State());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 lece[id=0 rec= fld=0 info=] cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 lece[id=0 rec= fld=0 info=] cnt=7');
        Observer.Verify();
    end;


    [Test]
    procedure LeceDirect_M3_Extra_NoClear()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Lece Direct TableNo Owner";
    begin
        Setup();
        R.Prepare(3);
        Observer.Observe('before', R.State());
        Observer.Observe('extra', R.Extra());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 lece[id=0 rec= fld=0 info=] cnt=7');
        Observer.Expect('extra', 'other[id=0 rec= fld=0 info=];afterSet other[id=9 rec=CGD Row: 1 fld=5 info=again] store[id=9 rec=CGD Row: 1 fld=5 info=again]');
        Observer.Verify();
    end;


    [Test]
    procedure LeceDirect_M3_Extra_AfterClearAll()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Lece Direct TableNo Owner";
    begin
        Setup();
        R.Prepare(3);
        R.ResetState();
        Observer.Observe('after', R.State());
        Observer.Observe('extra', R.Extra());
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 lece[id=0 rec= fld=0 info=] cnt=0');
        Observer.Expect('extra', 'other[id=0 rec= fld=0 info=];afterSet other[id=9 rec=CGD Row: 1 fld=5 info=again] store[id=9 rec=CGD Row: 1 fld=5 info=again]');
        Observer.Verify();
    end;


    [Test]
    procedure LeceDeep_M1_TableNoOwner_Procedure()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Lece Deep TableNo Owner";
    begin
        Setup();
        R.Prepare(1);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 emm[n=5 tmp[rows=2 all=2 filt= buf=2/R2] last[id=7 rec=CGD Row: 1 fld=3 info=ctx]] cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 emm[n=0 tmp[rows=2 all=2 filt= buf=0/] last[id=7 rec=CGD Row: 1 fld=3 info=ctx]] cnt=0');
        Observer.Verify();
    end;


    [Test]
    procedure LeceDeep_M1_PlainOwner_Procedure()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Lece Deep Plain Owner";
    begin
        Setup();
        R.Prepare(1);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 emm[n=5 tmp[rows=2 all=2 filt= buf=2/R2] last[id=7 rec=CGD Row: 1 fld=3 info=ctx]] cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 emm[n=0 tmp[rows=2 all=2 filt= buf=0/] last[id=7 rec=CGD Row: 1 fld=3 info=ctx]] cnt=0');
        Observer.Verify();
    end;


    [Test]
    procedure LeceDeep_M1_TableNoOwner_OnRun()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Lece Deep TableNo Owner";
        Entry: Record "CGD Row";
    begin
        Setup();
        R.Prepare(1);
        Observer.Observe('before', R.State());
        R.Run(Entry);
        Observer.Observe('after', R.State());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 emm[n=5 tmp[rows=2 all=2 filt= buf=2/R2] last[id=7 rec=CGD Row: 1 fld=3 info=ctx]] cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 emm[n=0 tmp[rows=2 all=2 filt= buf=0/] last[id=7 rec=CGD Row: 1 fld=3 info=ctx]] cnt=0');
        Observer.Verify();
    end;


    [Test]
    procedure LeceDeep_M1_TableNoOwner_ClearAllInStore()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Lece Deep TableNo Owner";
    begin
        Setup();
        R.Prepare(1);
        Observer.Observe('before', R.State());
        R.ResetStore();
        Observer.Observe('after', R.State());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 emm[n=5 tmp[rows=2 all=2 filt= buf=2/R2] last[id=7 rec=CGD Row: 1 fld=3 info=ctx]] cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 emm[n=0 tmp[rows=2 all=2 filt= buf=0/] last[id=7 rec=CGD Row: 1 fld=3 info=ctx]] cnt=7');
        Observer.Verify();
    end;


    [Test]
    procedure LeceDeep_M1_Extra_NoClear()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Lece Deep TableNo Owner";
    begin
        Setup();
        R.Prepare(1);
        Observer.Observe('before', R.State());
        Observer.Observe('extra', R.Extra());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 emm[n=5 tmp[rows=2 all=2 filt= buf=2/R2] last[id=7 rec=CGD Row: 1 fld=3 info=ctx]] cnt=7');
        Observer.Expect('extra', 'other[id=7 rec=CGD Row: 1 fld=3 info=ctx];afterSet other[id=9 rec=CGD Row: 1 fld=5 info=again] store[n=5 tmp[rows=2 all=2 filt= buf=2/R2] last[id=9 rec=CGD Row: 1 fld=5 info=again]]');
        Observer.Verify();
    end;


    [Test]
    procedure LeceDeep_M1_Extra_AfterClearAll()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Lece Deep TableNo Owner";
    begin
        Setup();
        R.Prepare(1);
        R.ResetState();
        Observer.Observe('after', R.State());
        Observer.Observe('extra', R.Extra());
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 emm[n=0 tmp[rows=2 all=2 filt= buf=0/] last[id=7 rec=CGD Row: 1 fld=3 info=ctx]] cnt=0');
        Observer.Expect('extra', 'other[id=7 rec=CGD Row: 1 fld=3 info=ctx];afterSet other[id=9 rec=CGD Row: 1 fld=5 info=again] store[n=0 tmp[rows=2 all=2 filt= buf=0/] last[id=9 rec=CGD Row: 1 fld=5 info=again]]');
        Observer.Verify();
    end;


    [Test]
    procedure LeceDeep_M2_TableNoOwner_Procedure()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Lece Deep TableNo Owner";
    begin
        Setup();
        R.Prepare(2);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 emm[n=5 tmp[rows=2 all=2 filt= buf=2/R2] last[id=8 rec=CGD Row: 1 fld=4 info=copied]] cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 emm[n=0 tmp[rows=2 all=2 filt= buf=0/] last[id=8 rec=CGD Row: 1 fld=4 info=copied]] cnt=0');
        Observer.Verify();
    end;


    [Test]
    procedure LeceDeep_M2_PlainOwner_Procedure()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Lece Deep Plain Owner";
    begin
        Setup();
        R.Prepare(2);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 emm[n=5 tmp[rows=2 all=2 filt= buf=2/R2] last[id=8 rec=CGD Row: 1 fld=4 info=copied]] cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 emm[n=0 tmp[rows=2 all=2 filt= buf=0/] last[id=8 rec=CGD Row: 1 fld=4 info=copied]] cnt=0');
        Observer.Verify();
    end;


    [Test]
    procedure LeceDeep_M2_TableNoOwner_OnRun()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Lece Deep TableNo Owner";
        Entry: Record "CGD Row";
    begin
        Setup();
        R.Prepare(2);
        Observer.Observe('before', R.State());
        R.Run(Entry);
        Observer.Observe('after', R.State());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 emm[n=5 tmp[rows=2 all=2 filt= buf=2/R2] last[id=8 rec=CGD Row: 1 fld=4 info=copied]] cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 emm[n=0 tmp[rows=2 all=2 filt= buf=0/] last[id=8 rec=CGD Row: 1 fld=4 info=copied]] cnt=0');
        Observer.Verify();
    end;


    [Test]
    procedure LeceDeep_M2_TableNoOwner_ClearAllInStore()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Lece Deep TableNo Owner";
    begin
        Setup();
        R.Prepare(2);
        Observer.Observe('before', R.State());
        R.ResetStore();
        Observer.Observe('after', R.State());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 emm[n=5 tmp[rows=2 all=2 filt= buf=2/R2] last[id=8 rec=CGD Row: 1 fld=4 info=copied]] cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 emm[n=0 tmp[rows=2 all=2 filt= buf=0/] last[id=8 rec=CGD Row: 1 fld=4 info=copied]] cnt=7');
        Observer.Verify();
    end;


    [Test]
    procedure LeceDeep_M2_Extra_NoClear()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Lece Deep TableNo Owner";
    begin
        Setup();
        R.Prepare(2);
        Observer.Observe('before', R.State());
        Observer.Observe('extra', R.Extra());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 emm[n=5 tmp[rows=2 all=2 filt= buf=2/R2] last[id=8 rec=CGD Row: 1 fld=4 info=copied]] cnt=7');
        Observer.Expect('extra', 'other[id=8 rec=CGD Row: 1 fld=4 info=copied];afterSet other[id=9 rec=CGD Row: 1 fld=5 info=again] store[n=5 tmp[rows=2 all=2 filt= buf=2/R2] last[id=9 rec=CGD Row: 1 fld=5 info=again]]');
        Observer.Verify();
    end;


    [Test]
    procedure LeceDeep_M2_Extra_AfterClearAll()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Lece Deep TableNo Owner";
    begin
        Setup();
        R.Prepare(2);
        R.ResetState();
        Observer.Observe('after', R.State());
        Observer.Observe('extra', R.Extra());
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 emm[n=0 tmp[rows=2 all=2 filt= buf=0/] last[id=8 rec=CGD Row: 1 fld=4 info=copied]] cnt=0');
        Observer.Expect('extra', 'other[id=8 rec=CGD Row: 1 fld=4 info=copied];afterSet other[id=9 rec=CGD Row: 1 fld=5 info=again] store[n=0 tmp[rows=2 all=2 filt= buf=0/] last[id=9 rec=CGD Row: 1 fld=5 info=again]]');
        Observer.Verify();
    end;


    [Test]
    procedure LeceDeep_M3_TableNoOwner_Procedure()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Lece Deep TableNo Owner";
    begin
        Setup();
        R.Prepare(3);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 emm[n=5 tmp[rows=2 all=2 filt= buf=2/R2] last[id=0 rec= fld=0 info=]] cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 emm[n=0 tmp[rows=2 all=2 filt= buf=0/] last[id=0 rec= fld=0 info=]] cnt=0');
        Observer.Verify();
    end;


    [Test]
    procedure LeceDeep_M3_PlainOwner_Procedure()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Lece Deep Plain Owner";
    begin
        Setup();
        R.Prepare(3);
        Observer.Observe('before', R.State());
        R.ResetState();
        Observer.Observe('after', R.State());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 emm[n=5 tmp[rows=2 all=2 filt= buf=2/R2] last[id=0 rec= fld=0 info=]] cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 emm[n=0 tmp[rows=2 all=2 filt= buf=0/] last[id=0 rec= fld=0 info=]] cnt=0');
        Observer.Verify();
    end;


    [Test]
    procedure LeceDeep_M3_TableNoOwner_OnRun()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Lece Deep TableNo Owner";
        Entry: Record "CGD Row";
    begin
        Setup();
        R.Prepare(3);
        Observer.Observe('before', R.State());
        R.Run(Entry);
        Observer.Observe('after', R.State());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 emm[n=5 tmp[rows=2 all=2 filt= buf=2/R2] last[id=0 rec= fld=0 info=]] cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 emm[n=0 tmp[rows=2 all=2 filt= buf=0/] last[id=0 rec= fld=0 info=]] cnt=0');
        Observer.Verify();
    end;


    [Test]
    procedure LeceDeep_M3_TableNoOwner_ClearAllInStore()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Lece Deep TableNo Owner";
    begin
        Setup();
        R.Prepare(3);
        Observer.Observe('before', R.State());
        R.ResetStore();
        Observer.Observe('after', R.State());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 emm[n=5 tmp[rows=2 all=2 filt= buf=2/R2] last[id=0 rec= fld=0 info=]] cnt=7');
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 emm[n=0 tmp[rows=2 all=2 filt= buf=0/] last[id=0 rec= fld=0 info=]] cnt=7');
        Observer.Verify();
    end;


    [Test]
    procedure LeceDeep_M3_Extra_NoClear()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Lece Deep TableNo Owner";
    begin
        Setup();
        R.Prepare(3);
        Observer.Observe('before', R.State());
        Observer.Observe('extra', R.Extra());
        Observer.Expect('before', 'a[rows=1 all=2 filt=Entry No.: 1 buf=77/BUF] num=3 emm[n=5 tmp[rows=2 all=2 filt= buf=2/R2] last[id=0 rec= fld=0 info=]] cnt=7');
        Observer.Expect('extra', 'other[id=0 rec= fld=0 info=];afterSet other[id=9 rec=CGD Row: 1 fld=5 info=again] store[n=5 tmp[rows=2 all=2 filt= buf=2/R2] last[id=9 rec=CGD Row: 1 fld=5 info=again]]');
        Observer.Verify();
    end;


    [Test]
    procedure LeceDeep_M3_Extra_AfterClearAll()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CGD Lece Deep TableNo Owner";
    begin
        Setup();
        R.Prepare(3);
        R.ResetState();
        Observer.Observe('after', R.State());
        Observer.Observe('extra', R.Extra());
        Observer.Expect('after', 'a[rows=2 all=2 filt= buf=0/] num=0 emm[n=0 tmp[rows=2 all=2 filt= buf=0/] last[id=0 rec= fld=0 info=]] cnt=0');
        Observer.Expect('extra', 'other[id=0 rec= fld=0 info=];afterSet other[id=9 rec=CGD Row: 1 fld=5 info=again] store[n=0 tmp[rows=2 all=2 filt= buf=0/] last[id=9 rec=CGD Row: 1 fld=5 info=again]]');
        Observer.Verify();
    end;

}
