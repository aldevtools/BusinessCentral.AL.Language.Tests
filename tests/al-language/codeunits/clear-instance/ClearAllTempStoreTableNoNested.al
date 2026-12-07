// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-clearall-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); "CTO Entry", "CTO Line", "CTO Log", "CTO Fmt" of ClearAllTempStoreObjects.al;
//   self-contained objects 88044 to 88048 (nested codeunits, store, owner and tests of this file)
// Probe: predicted from the facts of ClearAllTempStoreOwnerTests.al and the cells of ClearAllTempStoreTableNoStore.al
//   (al-runner issue 6924); the CI on BC 27.5, 28.5 and 29.0 decides.
// Shape: Microsoft's "Gen. Jnl.-Post Line" is a codeunit with a TableNo that holds temporary records of one table with
//   rows AND codeunits that have a TableNo themselves ("Gen. Jnl.-Check Line" among them). "Sales-Post" and "Purch.-Post"
//   (codeunits with a TableNo) hold it in a global nothing else holds, and run ClearAll while the temporary records hold
//   one and one, or one and three rows, and the nested codeunits hold state of their own.
//   The store here, "CTN Store": a TableNo, two temporary records of one table, a record that is not temporary (filter
//   and buffer values only), two codeunits with a TableNo of their own ("CTN Check", "CTN Check Two", each an Integer and
//   a Text), an Integer and a Boolean. The owner "CTN TN Owner" (a TableNo) holds the store and an Integer.
//   State text: a[...] and b[...] per temporary record (as in ClearAllTempStoreObjects.al), line (filters and buffer of
//   the record that is not temporary), chk and chk2 (Integer/Text of each nested codeunit), num, flag, and cnt of the
//   owner.
// Claims (predicted, the same as for the store without nested TableNo codeunits):
//   - ClearAll in the owner keeps the rows of both temporary records; each loses filters, marks, current key, descending
//     order and buffer values. The record that is not temporary loses its filter and buffer values. Both nested
//     codeunits with a TableNo go back to their defaults, whether their state was written by a procedure or by their
//     own OnRun. The Integer and the Boolean go back to their defaults.
//   - The same with one and one, and one and three rows; in a procedure, in OnRun of a static Codeunit.Run, and at the
//     start of the second Run of one owner variable (the first Run filled the store).
// Not measured: a nested codeunit that is SingleInstance or that another variable shares, temporary rows inside the
//   nested codeunits, a store another variable shares, a bound store.
// BC versions: 27, 28, 29

// local object: a codeunit with a TableNo nested in the store, the kind of "Gen. Jnl.-Check Line"
codeunit 88044 "CTN Check"
{
    TableNo = "CTO Entry";

    var
        N: Integer;
        T: Text[20];

    trigger OnRun()
    begin
        N := 6;
        T := 'RUN';
    end;

    procedure SetState(NewN: Integer; NewT: Text[20])
    begin
        N := NewN;
        T := NewT;
    end;

    procedure State(): Text
    begin
        exit(Format(N) + '/' + T);
    end;
}

// local object: a second codeunit with a TableNo nested in the store
codeunit 88045 "CTN Check Two"
{
    TableNo = "CTO Entry";

    var
        N: Integer;
        T: Text[20];

    trigger OnRun()
    begin
        N := 9;
        T := 'RUN2';
    end;

    procedure SetState(NewN: Integer; NewT: Text[20])
    begin
        N := NewN;
        T := NewT;
    end;

    procedure State(): Text
    begin
        exit(Format(N) + '/' + T);
    end;
}

// local object: the TableNo, the temporary records and the nested TableNo codeunits of this store are the shape the
// cells measure
codeunit 88046 "CTN Store"
{
    TableNo = "CTO Entry";

    var
        TempA: Record "CTO Entry" temporary;
        TempB: Record "CTO Entry" temporary;
        Line: Record "CTO Line";
        Check: Codeunit "CTN Check";
        CheckTwo: Codeunit "CTN Check Two";
        Num: Integer;
        Flag: Boolean;

    trigger OnRun()
    begin
        Prepare(1, 1, false);
    end;

    // RowsA and RowsB rows in the two temporary records; the first nested codeunit written by a procedure, or by its
    // own OnRun when ViaRun.
    procedure Prepare(RowsA: Integer; RowsB: Integer; ViaRun: Boolean)
    var
        Fmt: Codeunit "CTO Fmt";
        Entry: Record "CTO Entry";
    begin
        TempA.Reset();
        TempA.DeleteAll();
        TempB.Reset();
        TempB.DeleteAll();
        if RowsA > 0 then
            Fmt.FillEntry(TempA, RowsA);
        if RowsB > 0 then
            Fmt.FillEntry(TempB, RowsB);
        Fmt.DirtyEntry(TempA);
        Fmt.DirtyEntry(TempB);
        Line.SetRange(Qty, 5);
        Line."Code" := 'LN';
        Line.Txt := 'BUF';
        if ViaRun then
            Check.Run(Entry)
        else
            Check.SetState(4, 'CHK');
        Num := 5;
        Flag := true;
    end;

    procedure WriteSecond()
    begin
        CheckTwo.SetState(8, 'TWO');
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
            Line."Code" + '/' + Line.Txt + ' chk=' + Check.State() + ' chk2=' + CheckTwo.State() + ' num=' + Format(Num) +
            ' flag=' + Format(Flag));
    end;
}

// local object: the TableNo of this owner and its two globals are the shape the cells measure
codeunit 88047 "CTN TN Owner"
{
    TableNo = "CTO Entry";

    var
        Store: Codeunit "CTN Store";
        Cnt: Integer;

    // Mode 1: fill (one and one rows), log, ClearAll, log. Mode 3: log, ClearAll, log, then fill through the store's own
    // OnRun, so a second Run of the same owner variable meets the rows of the first.
    trigger OnRun()
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        case Rec.Mode of
            1:
                begin
                    Prepare(1, 1, false);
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

    procedure Prepare(RowsA: Integer; RowsB: Integer; ViaRun: Boolean)
    begin
        Store.Prepare(RowsA, RowsB, ViaRun);
        Cnt := 7;
    end;

    procedure WriteSecond()
    begin
        Store.WriteSecond();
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

codeunit 88048 "CTN ClearAll Nested Tests"
{
    Subtype = Test;

    // One and one rows, the first nested codeunit written by a procedure; then an insert after the ClearAll.
    [Test]
    procedure NestedTableNo_Procedure_Rows1And1()
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "CTN TN Owner";
    begin
        Setup();
        Owner.Prepare(1, 1, false);
        Observer.Observe('before', Owner.State());
        Owner.ResetState();
        Observer.Observe('after', Owner.State());
        Owner.AddAfter();
        Observer.Observe('after insert', Owner.State());
        Observer.Expect('before', Before11('4/CHK', '0/'));
        Observer.Expect('after', After11());
        Observer.Expect('after insert', 'a[rows=2 all=2 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] b[rows=2 all=2 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] line=// chk=0/ chk2=0/ num=0 flag=No cnt=0');
        Observer.Verify();
    end;

    // One and three rows: the second temporary record holds rows its filter and mark see.
    [Test]
    procedure NestedTableNo_Procedure_Rows1And3()
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "CTN TN Owner";
    begin
        Setup();
        Owner.Prepare(1, 3, false);
        Observer.Observe('before', Owner.State());
        Owner.ResetState();
        Observer.Observe('after', Owner.State());
        Observer.Expect('before', 'a[rows=0 all=1 filt=Mode: 0 marked=0 key=Txt asc=No buf=77/BUF] b[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] line=Qty: 5/LN/BUF chk=4/CHK chk2=0/ num=5 flag=Yes cnt=7');
        Observer.Expect('after', 'a[rows=1 all=1 filt= marked=0 key=Entry No. asc=Yes buf=0/] b[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] line=// chk=0/ chk2=0/ num=0 flag=No cnt=0');
        Observer.Verify();
    end;

    // The first nested codeunit's state written by its own OnRun (Codeunit.Run on the nested variable).
    [Test]
    procedure NestedTableNo_FilledByNestedRun()
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "CTN TN Owner";
    begin
        Setup();
        Owner.Prepare(1, 1, true);
        Observer.Observe('before', Owner.State());
        Owner.ResetState();
        Observer.Observe('after', Owner.State());
        Observer.Expect('before', Before11('6/RUN', '0/'));
        Observer.Expect('after', After11());
        Observer.Verify();
    end;

    // Both nested codeunits with a TableNo hold state of their own.
    [Test]
    procedure NestedTableNo_BothNestedWritten()
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "CTN TN Owner";
    begin
        Setup();
        Owner.Prepare(1, 1, false);
        Owner.WriteSecond();
        Observer.Observe('before', Owner.State());
        Owner.ResetState();
        Observer.Observe('after', Owner.State());
        Observer.Expect('before', Before11('4/CHK', '8/TWO'));
        Observer.Expect('after', After11());
        Observer.Verify();
    end;

    // ClearAll in OnRun of a static Codeunit.Run of the owner.
    [Test]
    procedure NestedTableNo_StaticRun()
    var
        Observer: Codeunit "Probe Observer";
        Fmt: Codeunit "CTO Fmt";
        Entry: Record "CTO Entry";
    begin
        Setup();
        Entry.Mode := 1;
        Codeunit.Run(Codeunit::"CTN TN Owner", Entry);
        Observer.Observe('run', Fmt.Take());
        Observer.Expect('run', 'before ' + Before11('4/CHK', '0/') + '|after ' + After11());
        Observer.Verify();
    end;

    // The shape of a posting codeunit variable that posts twice: the second Run starts with ClearAll while the store
    // and its nested codeunit still hold what the first Run left.
    [Test]
    procedure NestedTableNo_VarRunTwice()
    var
        Observer: Codeunit "Probe Observer";
        Fmt: Codeunit "CTO Fmt";
        Entry: Record "CTO Entry";
        Owner: Codeunit "CTN TN Owner";
    begin
        Setup();
        Entry.Mode := 3;
        Owner.Run(Entry);
        Observer.Observe('first run', Fmt.Take());
        Owner.Run(Entry);
        Observer.Observe('second run', Fmt.Take());
        Observer.Expect('first run', 'before ' + Fresh() + '|after ' + Fresh() + '|filled ' + Before11('4/CHK', '0/'));
        Observer.Expect('second run', 'before ' + Before11('4/CHK', '0/') + '|after ' + After11() + '|filled ' + Before11('4/CHK', '0/'));
        Observer.Verify();
    end;

    local procedure Before11(Chk: Text; ChkTwo: Text): Text
    begin
        exit('a[rows=0 all=1 filt=Mode: 0 marked=0 key=Txt asc=No buf=77/BUF] b[rows=0 all=1 filt=Mode: 0 marked=0 key=Txt asc=No buf=77/BUF] line=Qty: 5/LN/BUF chk=' + Chk + ' chk2=' + ChkTwo + ' num=5 flag=Yes cnt=7');
    end;

    local procedure After11(): Text
    begin
        exit('a[rows=1 all=1 filt= marked=0 key=Entry No. asc=Yes buf=0/] b[rows=1 all=1 filt= marked=0 key=Entry No. asc=Yes buf=0/] line=// chk=0/ chk2=0/ num=0 flag=No cnt=0');
    end;

    local procedure Fresh(): Text
    begin
        exit('a[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/] b[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/] line=// chk=0/ chk2=0/ num=0 flag=No cnt=0');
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
