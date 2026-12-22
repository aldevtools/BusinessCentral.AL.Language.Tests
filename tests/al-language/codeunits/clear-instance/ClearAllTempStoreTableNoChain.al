// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-clearall-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); "CTO Entry", "CTO Fmt" of ClearAllTempStoreObjects.al; "CTN Check" and
//   "CTN Check Two" of ClearAllTempStoreTableNoNested.al; self-contained objects 88049 to 88053 (chain codeunits, store,
//   owner and tests of this file)
// Probe (al-runner issue 6924, review of corpus PR 2018): the steps a TableNo register store takes to codeunits that have a
//   TableNo themselves, each measured on its own so that no depth or hop count is a shape of its own:
//   - a nested TableNo codeunit reached by a direct procedure call and by Codeunit.Run with a record;
//   - two nested TableNo codeunits in a row, both reached by Codeunit.Run with a record (ClearAllTempStoreTableNoNested.al
//     has them reached by procedure calls);
//   - a chain: a nested TableNo codeunit that holds and calls another TableNo codeunit, by direct calls and by Codeunit.Run
//     with a record at both steps;
//   and what ClearAll in the TableNo owner then does to the globals of each nested codeunit.
//   The store "CTN Chain Store" (a TableNo) holds a temporary "CTO Entry" record with one row, the chain head "CTN Chain
//   Outer", "CTN Check", "CTN Check Two" and an Integer. The owner "CTN Chain Owner" (a TableNo) holds the store and an
//   Integer. State text: rows (count of the temporary record), outer=M>N/T irec=the globals RecNo/RecTxt that OnRun of the
//   inner copies from its Rec, orec=the same globals of the outer, chk and chk2, num and cnt.
// Facts (the same on 27.5, 28.5 and 29.0):
//   - after Codeunit.Run(Rec) the nested codeunit's instance keeps what its OnRun copied from Rec into its globals;
//   - ClearAll in the owner keeps the rows of the temporary record; every nested codeunit of the chain and of the row goes
//     back to its defaults, the globals copied from Rec included; the Integers go back to 0.
// Not measured: the Rec of the store and of the nested codeunits after the owner's ClearAll (Rec is readable in OnRun
//   only), a nested codeunit that is SingleInstance or that another variable shares, a chain of three or more, temporary
//   rows inside the nested codeunits, a store another variable shares, a bound store.
// BC versions: 27, 28, 29

// local object: the inner codeunit of the chain, a TableNo codeunit with state of its own
codeunit 88049 "CTN Chain Inner"
{
    TableNo = "CTO Entry";

    var
        N: Integer;
        T: Text[20];
        RecNo: Integer;
        RecTxt: Text[30];

    trigger OnRun()
    begin
        N := 3;
        T := 'IN';
        // Rec is readable in OnRun only: keep what it holds for State()
        RecNo := Rec."Entry No.";
        RecTxt := Rec.Txt;
    end;

    procedure SetState(NewN: Integer; NewT: Text[20])
    begin
        N := NewN;
        T := NewT;
    end;

    procedure State(): Text
    begin
        exit(Format(N) + '/' + T + ' irec=' + Format(RecNo) + '/' + RecTxt);
    end;
}

// local object: the head of the chain, a TableNo codeunit that holds and calls the inner one
codeunit 88050 "CTN Chain Outer"
{
    TableNo = "CTO Entry";

    var
        Inner: Codeunit "CTN Chain Inner";
        M: Integer;
        RecNo: Integer;
        RecTxt: Text[30];

    trigger OnRun()
    begin
        Inner.Run(Rec);
        M := 2;
        // Rec is readable in OnRun only: keep what it holds for State()
        RecNo := Rec."Entry No.";
        RecTxt := Rec.Txt;
    end;

    procedure CallInner()
    begin
        Inner.SetState(2, 'DIR');
        M := 1;
    end;

    procedure State(): Text
    begin
        exit(Format(M) + '>' + Inner.State() + ' orec=' + Format(RecNo) + '/' + RecTxt);
    end;
}

// local object: the TableNo, the temporary record with a row and the nested TableNo codeunits are the shape the cells measure
codeunit 88051 "CTN Chain Store"
{
    TableNo = "CTO Entry";

    var
        TempA: Record "CTO Entry" temporary;
        Outer: Codeunit "CTN Chain Outer";
        Check: Codeunit "CTN Check";
        CheckTwo: Codeunit "CTN Check Two";
        Num: Integer;

    // How: 1 the chain by direct calls, 2 the chain by Codeunit.Run with a record at both steps, 3 two nested codeunits in a
    // row, each by Codeunit.Run with a record.
    procedure Prepare(How: Integer)
    var
        Fmt: Codeunit "CTO Fmt";
        Entry: Record "CTO Entry";
    begin
        TempA.Reset();
        TempA.DeleteAll();
        Fmt.FillEntry(TempA, 1);
        Entry.Init();
        Entry."Entry No." := 5;
        Entry.Txt := 'E5';
        case How of
            1:
                Outer.CallInner();
            2:
                Outer.Run(Entry);
            3:
                begin
                    Check.Run(Entry);
                    CheckTwo.Run(Entry);
                end;
        end;
        Num := 5;
    end;

    procedure State(): Text
    begin
        exit('rows=' + Format(TempA.Count()) + ' outer=' + Outer.State() + ' chk=' + Check.State() + ' chk2=' +
            CheckTwo.State() + ' num=' + Format(Num));
    end;
}

// local object: the TableNo of this owner and its two globals are the shape the cells measure
codeunit 88052 "CTN Chain Owner"
{
    TableNo = "CTO Entry";

    var
        Store: Codeunit "CTN Chain Store";
        Cnt: Integer;

    // Rec.Mode is the How of the store; fill, log, ClearAll, log.
    trigger OnRun()
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        Prepare(Rec.Mode);
        Fmt.Log('before ' + State());
        ClearAll();
        Fmt.Log('after ' + State());
    end;

    procedure Prepare(How: Integer)
    begin
        Store.Prepare(How);
        Cnt := 7;
    end;

    procedure ResetState()
    begin
        ClearAll();
    end;

    procedure State(): Text
    begin
        exit(Store.State() + ' cnt=' + Format(Cnt));
    end;
}

codeunit 88053 "CTN ClearAll Chain Tests"
{
    Subtype = Test;

    // The chain by direct procedure calls: the store calls the outer, the outer calls the inner.
    [Test]
    procedure Chain_DirectCalls()
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "CTN Chain Owner";
    begin
        Setup();
        Owner.Prepare(1);
        Observer.Observe('before', Owner.State());
        Owner.ResetState();
        Observer.Observe('after', Owner.State());
        Observer.Expect('before', 'rows=1 outer=1>2/DIR irec=0/ orec=0/ chk=0/ chk2=0/ num=5 cnt=7');
        Observer.Expect('after', Cleared());
        Observer.Verify();
    end;

    // The chain by Codeunit.Run with a record at both steps: each instance keeps in its globals what OnRun copied from Rec.
    [Test]
    procedure Chain_CodeunitRunWithRecord()
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "CTN Chain Owner";
    begin
        Setup();
        Owner.Prepare(2);
        Observer.Observe('before', Owner.State());
        Owner.ResetState();
        Observer.Observe('after', Owner.State());
        Observer.Expect('before', 'rows=1 outer=2>3/IN irec=5/E5 orec=5/E5 chk=0/ chk2=0/ num=5 cnt=7');
        Observer.Expect('after', Cleared());
        Observer.Verify();
    end;

    // Two nested TableNo codeunits in a row, each reached by Codeunit.Run with a record.
    [Test]
    procedure TwoInARow_CodeunitRunWithRecord()
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "CTN Chain Owner";
    begin
        Setup();
        Owner.Prepare(3);
        Observer.Observe('before', Owner.State());
        Owner.ResetState();
        Observer.Observe('after', Owner.State());
        Observer.Expect('before', 'rows=1 outer=0>0/ irec=0/ orec=0/ chk=6/RUN chk2=9/RUN2 num=5 cnt=7');
        Observer.Expect('after', Cleared());
        Observer.Verify();
    end;

    // The chain by Codeunit.Run with a record, with the ClearAll in OnRun of a static Codeunit.Run of the owner.
    [Test]
    procedure Chain_RunWithRecord_InOwnerRun()
    var
        Observer: Codeunit "Probe Observer";
        Fmt: Codeunit "CTO Fmt";
        Entry: Record "CTO Entry";
    begin
        Setup();
        Entry.Mode := 2;
        Codeunit.Run(Codeunit::"CTN Chain Owner", Entry);
        Observer.Observe('run', Fmt.Take());
        Observer.Expect('run', 'before rows=1 outer=2>3/IN irec=5/E5 orec=5/E5 chk=0/ chk2=0/ num=5 cnt=7|after ' + Cleared());
        Observer.Verify();
    end;

    local procedure Cleared(): Text
    begin
        exit('rows=1 outer=0>0/ irec=0/ orec=0/ chk=0/ chk2=0/ num=0 cnt=0');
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
