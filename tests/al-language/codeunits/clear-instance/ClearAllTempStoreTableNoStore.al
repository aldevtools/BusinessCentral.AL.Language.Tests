// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-clearall-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); "CTO Entry", "CTO Line", "CTO Log", "CTO Fmt" of ClearAllTempStoreObjects.al;
//   self-contained objects 88039 to 88043 (leaf, store, owners and tests of this file)
// Probe: predicted from the facts of ClearAllTempStoreOwnerTests.al (al-runner issue 6924); the CI on BC 27.5, 28.5 and 29.0 decides.
// Shape: Microsoft's "Gen. Jnl.-Post Line" is a codeunit with a TableNo that holds two temporary records of one table
//   next to records that are not temporary, codeunits and scalars. "Sales-Post" and "Purch.-Post" (codeunits with a
//   TableNo) hold it in a global that nothing else holds, and run ClearAll while its temporary records hold rows.
//   The store here, "CTO TN Store": a TableNo, two temporary records of one table, a record that is not temporary (filter
//   and buffer values only, no row read or written), a codeunit of one Integer ("CTO Leaf"), an Integer, a Boolean, a
//   Decimal, a Code and a Label. Its OnRun fills it the way its Prepare procedure does. Owners hold the store and an
//   Integer: "CTO TN Reg Owner" (a TableNo) and "CTO Plain Reg Owner" (none). Nothing else holds the store instance.
//   State text: a[...] and b[...] per temporary record (rows, all, filt, marked, key, asc, buf as in
//   ClearAllTempStoreObjects.al), line (filters and buffer of the record that is not temporary), leaf, num, flag, amt,
//   cde, lbl, and cnt of the owner.
// Claims (predicted, the same as for the stores without a TableNo):
//   - ClearAll in the owner keeps the store instance and the rows of both temporary records; an insert after the
//     ClearAll adds to the kept rows. Each temporary record loses filters, marks, current key, descending order and
//     buffer values. The record that is not temporary loses its filter and buffer values. The leaf codeunit, the
//     Integer, the Boolean, the Decimal and the Code go back to their defaults; the Label keeps its text.
//   - The same for the TableNo owner and the plain owner; with ClearAll in a procedure, in OnRun of a static
//     Codeunit.Run, at the start of the second Run of one owner variable (the first Run filled the store), and in the
//     store itself; and whether the store was filled by its Prepare procedure or by its own OnRun.
// Not measured: a store another variable shares, a SingleInstance store, owner or nested codeunit, rows read or
//   written through the record that is not temporary, a bound store, a temporary record shared with a record outside.
// BC versions: 27, 28, 29

// local object: the single Integer global of this codeunit is what the store holds and the cell reads after ClearAll
codeunit 88039 "CTO Leaf"
{
    var
        N: Integer;

    procedure SetN(NewN: Integer)
    begin
        N := NewN;
    end;

    procedure GetN(): Integer
    begin
        exit(N);
    end;
}

// local object: the TableNo and the global kinds of this codeunit are the shape the cells measure
codeunit 88040 "CTO TN Store"
{
    TableNo = "CTO Entry";

    var
        TempA: Record "CTO Entry" temporary;
        TempB: Record "CTO Entry" temporary;
        Line: Record "CTO Line";
        Leaf: Codeunit "CTO Leaf";
        Num: Integer;
        Flag: Boolean;
        Amt: Decimal;
        Cde: Code[20];
        Lbl: Label 'kept';

    trigger OnRun()
    begin
        Prepare(Rec.Mode <> 2);
    end;

    procedure Prepare(Rows: Boolean)
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        TempA.Reset();
        TempA.DeleteAll();
        TempB.Reset();
        TempB.DeleteAll();
        if Rows then begin
            Fmt.FillEntry(TempA, 3);
            Fmt.FillEntry(TempB, 2);
        end;
        Fmt.DirtyEntry(TempA);
        Fmt.DirtyEntry(TempB);
        Line.SetRange(Qty, 5);
        Line."Code" := 'LN';
        Line.Txt := 'BUF';
        Leaf.SetN(4);
        Num := 5;
        Flag := true;
        Amt := 1.5;
        Cde := 'ABC';
    end;

    procedure AddAfter()
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        Fmt.AddEntry(TempA);
        Fmt.AddEntry(TempB);
    end;

    procedure State(): Text
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        exit('a[' + Fmt.EntryState(TempA) + '] b[' + Fmt.EntryState(TempB) + '] line=' + Line.GetFilters() + '/' +
            Line."Code" + '/' + Line.Txt + ' leaf=' + Format(Leaf.GetN()) + ' num=' + Format(Num) + ' flag=' + Format(Flag) +
            ' amt=' + Format(Amt, 0, 9) + ' cde=' + Cde + ' lbl=' + Lbl);
    end;

    procedure ResetSelf()
    begin
        ClearAll();
    end;
}

// local object: the TableNo of this owner and its two globals are the shape the cells measure
codeunit 88041 "CTO TN Reg Owner"
{
    TableNo = "CTO Entry";

    var
        Store: Codeunit "CTO TN Store";
        Cnt: Integer;

    // Mode 1 and 2: fill (rows or none), log, ClearAll, log. Mode 3: log, ClearAll, log, then fill through the store's
    // own OnRun, so a second Run of the same owner variable meets the rows of the first.
    trigger OnRun()
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        case Rec.Mode of
            1, 2:
                begin
                    Prepare(Rec.Mode = 1);
                    Fmt.Log('before ' + State());
                    ClearAll();
                    Fmt.Log('after ' + State());
                end;
            3:
                begin
                    Fmt.Log('before ' + State());
                    ClearAll();
                    Fmt.Log('after ' + State());
                    Store.Run(Rec);
                    Cnt := 7;
                    Fmt.Log('filled ' + State());
                end;
        end;
    end;

    procedure Prepare(Rows: Boolean)
    begin
        Store.Prepare(Rows);
        Cnt := 7;
    end;

    procedure PrepareByRun(Rows: Boolean)
    var
        Entry: Record "CTO Entry";
    begin
        if Rows then
            Entry.Mode := 1
        else
            Entry.Mode := 2;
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
}

// local object: this owner without a TableNo and its two globals are the shape the cells measure
codeunit 88042 "CTO Plain Reg Owner"
{
    var
        Store: Codeunit "CTO TN Store";
        Cnt: Integer;

    procedure Prepare(Rows: Boolean)
    begin
        Store.Prepare(Rows);
        Cnt := 7;
    end;

    procedure PrepareByRun(Rows: Boolean)
    var
        Entry: Record "CTO Entry";
    begin
        if Rows then
            Entry.Mode := 1
        else
            Entry.Mode := 2;
        Store.Run(Entry);
        Cnt := 7;
    end;

    procedure ResetState()
    begin
        ClearAll();
    end;

    procedure AddAfter()
    begin
        Store.AddAfter();
    end;

    procedure State(): Text
    begin
        exit(Store.State() + ' cnt=' + Format(Cnt));
    end;
}

codeunit 88043 "CTO ClearAll TableNo Store Tests"
{
    Subtype = Test;

    [Test]
    procedure TableNoOwner_TableNoStore_Procedure()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CTO TN Reg Owner";
        E: Codeunit "CTO TN Reg Owner";
    begin
        Setup();
        R.Prepare(true);
        Observer.Observe('rows before', R.State());
        R.ResetState();
        Observer.Observe('rows after', R.State());
        R.AddAfter();
        Observer.Observe('rows after insert', R.State());
        E.Prepare(false);
        Observer.Observe('empty before', E.State());
        E.ResetState();
        Observer.Observe('empty after', E.State());
        E.AddAfter();
        Observer.Observe('empty after insert', E.State());
        Observer.Expect('rows before', RowsBefore());
        Observer.Expect('rows after', RowsAfter());
        Observer.Expect('rows after insert', RowsAfterInsert());
        Observer.Expect('empty before', EmptyBefore());
        Observer.Expect('empty after', EmptyAfter());
        Observer.Expect('empty after insert', EmptyAfterInsert());
        Observer.Verify();
    end;

    [Test]
    procedure TableNoOwner_TableNoStore_FilledByStoreRun_Procedure()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CTO TN Reg Owner";
        E: Codeunit "CTO TN Reg Owner";
    begin
        Setup();
        R.PrepareByRun(true);
        Observer.Observe('rows before', R.State());
        R.ResetState();
        Observer.Observe('rows after', R.State());
        R.AddAfter();
        Observer.Observe('rows after insert', R.State());
        E.PrepareByRun(false);
        Observer.Observe('empty before', E.State());
        E.ResetState();
        Observer.Observe('empty after', E.State());
        Observer.Expect('rows before', RowsBefore());
        Observer.Expect('rows after', RowsAfter());
        Observer.Expect('rows after insert', RowsAfterInsert());
        Observer.Expect('empty before', EmptyBefore());
        Observer.Expect('empty after', EmptyAfter());
        Observer.Verify();
    end;

    [Test]
    procedure TableNoOwner_TableNoStore_StaticRun()
    var
        Observer: Codeunit "Probe Observer";
        Fmt: Codeunit "CTO Fmt";
        Entry: Record "CTO Entry";
    begin
        Setup();
        Entry.Mode := 1;
        Codeunit.Run(Codeunit::"CTO TN Reg Owner", Entry);
        Observer.Observe('rows', Fmt.Take());
        Entry.Mode := 2;
        Codeunit.Run(Codeunit::"CTO TN Reg Owner", Entry);
        Observer.Observe('empty', Fmt.Take());
        Observer.Expect('rows', 'before ' + RowsBefore() + '|after ' + RowsAfter());
        Observer.Expect('empty', 'before ' + EmptyBefore() + '|after ' + EmptyAfter());
        Observer.Verify();
    end;

    // The shape of a posting codeunit variable that posts twice: the second Run starts with ClearAll while the store
    // still holds the rows the first Run left.
    [Test]
    procedure TableNoOwner_TableNoStore_VarRunTwice_SecondRunClearsFilledStore()
    var
        Observer: Codeunit "Probe Observer";
        Fmt: Codeunit "CTO Fmt";
        Entry: Record "CTO Entry";
        Owner: Codeunit "CTO TN Reg Owner";
    begin
        Setup();
        Entry.Mode := 3;
        Owner.Run(Entry);
        Observer.Observe('first run', Fmt.Take());
        Owner.Run(Entry);
        Observer.Observe('second run', Fmt.Take());
        Owner.AddAfter();
        Observer.Observe('after insert', Owner.State());
        Observer.Expect('first run', 'before ' + Fresh() + '|after ' + Fresh() + '|filled ' + RowsBefore());
        Observer.Expect('second run', 'before ' + RowsBefore() + '|after ' + RowsAfter() + '|filled ' + RowsBefore());
        Observer.Expect('after insert', 'a[rows=3 all=4 filt=Mode: 0 marked=1 key=Txt asc=No buf=10/NEW] b[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=10/NEW] line=Qty: 5/LN/BUF leaf=4 num=5 flag=Yes amt=1.5 cde=ABC lbl=kept cnt=7');
        Observer.Verify();
    end;

    [Test]
    procedure PlainOwner_TableNoStore_Procedure()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CTO Plain Reg Owner";
        E: Codeunit "CTO Plain Reg Owner";
    begin
        Setup();
        R.Prepare(true);
        Observer.Observe('rows before', R.State());
        R.ResetState();
        Observer.Observe('rows after', R.State());
        R.AddAfter();
        Observer.Observe('rows after insert', R.State());
        E.Prepare(false);
        Observer.Observe('empty before', E.State());
        E.ResetState();
        Observer.Observe('empty after', E.State());
        E.AddAfter();
        Observer.Observe('empty after insert', E.State());
        Observer.Expect('rows before', RowsBefore());
        Observer.Expect('rows after', RowsAfter());
        Observer.Expect('rows after insert', RowsAfterInsert());
        Observer.Expect('empty before', EmptyBefore());
        Observer.Expect('empty after', EmptyAfter());
        Observer.Expect('empty after insert', EmptyAfterInsert());
        Observer.Verify();
    end;

    [Test]
    procedure PlainOwner_TableNoStore_FilledByStoreRun_Procedure()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CTO Plain Reg Owner";
    begin
        Setup();
        R.PrepareByRun(true);
        Observer.Observe('rows before', R.State());
        R.ResetState();
        Observer.Observe('rows after', R.State());
        R.AddAfter();
        Observer.Observe('rows after insert', R.State());
        Observer.Expect('rows before', RowsBefore());
        Observer.Expect('rows after', RowsAfter());
        Observer.Expect('rows after insert', RowsAfterInsert());
        Observer.Verify();
    end;

    // ClearAll in the store itself clears the store's globals; the owner's Integer keeps its value.
    [Test]
    procedure TableNoOwner_TableNoStore_ClearAllInStore()
    var
        Observer: Codeunit "Probe Observer";
        R: Codeunit "CTO TN Reg Owner";
    begin
        Setup();
        R.Prepare(true);
        Observer.Observe('rows before', R.State());
        R.ResetStore();
        Observer.Observe('rows after', R.State());
        Observer.Expect('rows before', RowsBefore());
        Observer.Expect('rows after', 'a[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] b[rows=2 all=2 filt= marked=0 key=Entry No. asc=Yes buf=0/] line=// leaf=0 num=0 flag=No amt=0 cde= lbl=kept cnt=7');
        Observer.Verify();
    end;

    local procedure Fresh(): Text
    begin
        exit('a[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/] b[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/] line=// leaf=0 num=0 flag=No amt=0 cde= lbl=kept cnt=0');
    end;

    local procedure RowsBefore(): Text
    begin
        exit('a[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] b[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF] line=Qty: 5/LN/BUF leaf=4 num=5 flag=Yes amt=1.5 cde=ABC lbl=kept cnt=7');
    end;

    local procedure RowsAfter(): Text
    begin
        exit('a[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] b[rows=2 all=2 filt= marked=0 key=Entry No. asc=Yes buf=0/] line=// leaf=0 num=0 flag=No amt=0 cde= lbl=kept cnt=0');
    end;

    local procedure RowsAfterInsert(): Text
    begin
        exit('a[rows=4 all=4 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] b[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] line=// leaf=0 num=0 flag=No amt=0 cde= lbl=kept cnt=0');
    end;

    local procedure EmptyBefore(): Text
    begin
        exit('a[rows=0 all=0 filt=Mode: 0 marked=0 key=Txt asc=No buf=77/BUF] b[rows=0 all=0 filt=Mode: 0 marked=0 key=Txt asc=No buf=77/BUF] line=Qty: 5/LN/BUF leaf=4 num=5 flag=Yes amt=1.5 cde=ABC lbl=kept cnt=7');
    end;

    local procedure EmptyAfter(): Text
    begin
        exit('a[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/] b[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/] line=// leaf=0 num=0 flag=No amt=0 cde= lbl=kept cnt=0');
    end;

    local procedure EmptyAfterInsert(): Text
    begin
        exit('a[rows=1 all=1 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] b[rows=1 all=1 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] line=// leaf=0 num=0 flag=No amt=0 cde= lbl=kept cnt=0');
    end;

    local procedure Setup()
    var
        Log: Record "CTO Log";
        Entry: Record "CTO Entry";
    begin
        Log.DeleteAll();
        Entry.DeleteAll();
    end;
}
