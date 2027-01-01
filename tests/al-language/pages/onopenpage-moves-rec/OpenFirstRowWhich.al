// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onfindrecord-page-trigger
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects tables 68770 - 68778, codeunit 68771 (log), pages 68772 - 68774 and 68776 - 68786, test
//   codeunit 68775
//   (writer OFR)
// local object: the pages' own OnOpenPage, OnFindRecord, OnNextRecord and OnAfterGetRecord are under test; the log must be a SingleInstance codeunit of its own
// Probe: al-runner issue 10481: the Which the first OnFindRecord of an open gets when OnOpenPage left Rec on the first row of the view.
// Facts: a List page over a temporary table (no host, no extension). Its OnOpenPage inserts R1, R2, R3 (Insert leaves Rec on R3) and then,
//   by the mode of the log codeunit: FirstRow calls Rec.FindFirst() (Rec on R1), SecondRow calls Rec.Get('R2'), NoFind does nothing (Rec
//   stays on R3), GetFirst calls Rec.Get('R1') (Rec on R1 without a find), Filtered calls Rec.SetRange("No.", 'R2', 'R3') and
//   Rec.FindFirst() (Rec on R2, the first row of the view). OnFindRecord logs F:<Which>=<found> and returns Rec.Find(Which); OnNextRecord logs N:<steps>=<moved> and returns
//   Rec.Next(Steps); OnAfterGetRecord logs R:<No.>. Opened with OpenView, OpenEdit, Page.Run behind TestPage.Trap and Page.RunModal under a
//   ModalPageHandler. The control in a host: the same page as a ListPart in a plain Card over a temporary table (one row H), left on R1.
//   Over a normal table: page 68776 is the same List without SourceTableTemporary; the test inserts R1, R2, R3 and its OnOpenPage calls
//   Rec.FindFirst().
//   Every cell opens and closes the page once first: the reads of an open that is not the first one of the page in the session start with
//   a find (datatypes/testpage/data-type/AiListOrderTests.al, OpenOnRow_SetPositionInOnOpenPage_LastRow_OpenLog). The two NoWarmOpen cells do not:
//   each opens a copy of the List (68777 with FindFirst, 68778 with Get('R2')) that no other test opens, so its open is the first one of
//   that page in the session whatever the order of the tests.
//   Other sources of Rec on the first row (al-runner PR 10506, review round 1): OnOpenPage inserts R1 only and finds nothing (OneRow),
//   inserts R1 only and calls Rec.FindFirst() (OneRowFirst), or inserts R3, R2, R1 in that order and finds nothing, so Insert leaves Rec
//   on R1 (Reverse); on the List with OpenView.
//   Other hosts of the ListPart (FindFirst), each a plain Card over a temporary table with the part, opened with OpenView: 68779 inserts
//   no host row; 68780 inserts H and has an empty OnAfterGetRecord; 68781 inserts H and its OnAfterGetRecord calls the part's
//   MoveToSecond (logs P:R2=<found> of Rec.Get('R2')); 68782 inserts H and its OnAfterGetRecord calls the part's UpdateNoSave (logs
//   P:Update, then CurrPage.Update(false)). The log shows the reads before and after the part procedure.
//   More sources (al-runner PR 10506, review round 2), on the List after R1, R2, R3 are inserted: Rec.Find('-') (FindMinus),
//   Rec.FindSet() (FindSetFirst), Rec.FindLast() and Rec.Next(-1) twice (LastBack), Rec.GetBySystemId of R1's SystemId kept at its
//   Insert (BySystemId); R3, R2, R1 inserted and Rec.Find('=') (ReverseFindEq); and Rec.Copy(Buffer, true) after Buffer.FindFirst(),
//   where Buffer is a temporary record holding R1, R2, R3 and Rec is not read (CopyShared). Over the normal table, page 68783 moves
//   Rec in OnInit by Rec.FindFirst() (logs I:<No.>); its OnOpenPage logs O and, in mode FirstRow only, calls Rec.FindFirst() again.
//   Other host controls: 68784 inserts H and has a field whose source expression asks the part's UpdateNoSave; 68785 inserts H and
//   has a second part, 68786 "LT OFR Part B" (unlinked, temporary, one row its OnOpenPage inserts, no log).
//   A cell observes 'open' (the log of the open) and 'current' (the row the page shows after the open).
//   Review of al-runner PR 10673, round 2: the reopen cells of 68782 and 68784 with a step inside the first open: the part's Next, a
//   filter on the part (No. R2..R3), a read of the host's HostNo, on 68784 a read of PartUpdate, or the first open in log mode OneRow
//   with FirstRow set before the reopen; each also observes 'first' (the log of the first open). And on 68784 after the plain reopen:
//   PartUpdate read once and twice, each read observing its value, the log of the read and the row the part shows.
//   Calls after the open (corpus PR 2151, al-runner issue 10682): on host 68779 with no row, the part's or the host's filter, key or
//   sort, each followed by the part's First, and First alone; see the comment above OfrHostNoRow_OpenView_ThenSetFilterRange.
// Result (27.5, 28.5, 29.0 alike): the first OnFindRecord of the open gets '=>' on every route and in the part, also with Rec left on
//   the first row: F:=>=Yes, then the rows from R1 down and back up to R1, which the page shows. The same when Rec reached R1 by
//   Get('R1') instead of a find, and over the normal table. With Rec left on R2 the reads start at R2, and with Rec on R3 (no find) at R3;
//   in the view filtered to R2..R3, Rec on its first row R2 reads R2, R3 and back up to R2. Each page then shows the row Rec was left on.
//   The first open of a page in the session (the NoWarmOpen cells) reads the same as a later one: '=>' with Rec on R1 and on R2.
//   The other sources of Rec on the first row get '=>' too: one row with no find or with FindFirst (F:=>=Yes;R:R1;N:1=0;N:-1=0;), and
//   R3, R2, R1 inserted in that order with no find (the FindFirst log). So do the other hosts of the part, each showing R1: with no
//   host row and with an empty OnAfterGetRecord the part reads as in the plain host. When the host's OnAfterGetRecord moves the part's
//   Rec to R2, it runs before the part's first find (P:R2=Yes), one OnAfterGetRecord of the part with R1 follows, then the reads start
//   with '=>' at R1 as in the plain host. When it asks the part's CurrPage.Update(false) (P:Update, before any read of the part), the
//   part reads the whole view twice, each time from '=>' at R1.
//   The sources of review round 2 get '=>' as well, each with the FindFirst log and R1 shown: Find('-'), FindSet(), FindLast() and
//   Next(-1) twice, GetBySystemId, Find('=') after the reverse insert, and Rec.Copy(Buffer, true) with no read on Rec. Over the normal
//   table, Rec moved to R1 in OnInit gives I:R1;O; and then the same log, whether OnOpenPage leaves Rec or finds again. A host field
//   whose source expression asks the part's CurrPage.Update(false) reads as the host's OnAfterGetRecord does (P:Update, then the whole
//   view twice from '=>'); a second unlinked part leaves the first part's log as in the plain host.
//   The cells of the review of al-runner PR 10673, round 2: every open of 68782 and 68784 after the ones before it in this codeunit
//   reads the part twice from '=>' at R1 with P:Update first ('first' and 'open'), also the variable's first open; the part shows R1.
//   A part Next, a part filter, a read of HostNo or of PartUpdate in the first open, or the first open in mode OneRow does not change
//   the reopen. In mode OneRow the first open reads its one row twice: P:Update;F:=>=Yes;R:R1;N:1=0;N:-1=0;F:=>=Yes;R:R1;N:1=0;N:-1=0;.
//   The part filter No. R2..R3 reads the part again from '-': F:-=Yes;R:R2;N:1=1;R:R3;N:1=0; (no Next(-1) after it). PartUpdate
//   reads U in the first open and after the reopen, once and twice: no read runs AskPartUpdate again (each read's log is empty), and
//   the part stays on R1.
//   Review of al-runner PR 10673, round 3: the reopen cells of 68782 and 68784 with more steps on the part in the first open: a
//   filter No. Z (no row left), a filter on Name (bravo), two Next, a filter No. R2..R3 then Next, Next then that filter, and the
//   filters No. R1..R2 and Name bravo; each Next observes its answer. On 68782, the first open with AssertEquals on HostNo and on
//   the part's NoCtl, with forty reads (HostNo and NoCtl twenty times), or with an Insert by the test into table 68771 (a table of
//   its own with no code) between two reads. On 68784 after the reopen: AssertEquals on PartUpdate as the first call, AssertEquals
//   on the part's NoCtl and then PartUpdate read, forty reads and then PartUpdate read, and that Insert between two reads and then
//   PartUpdate read; each observes the log of the step, and then opens the page once more ('again').
//   The cells of round 3 (27.5, 28.5, 29.0 alike): every reopen ('open') and every 'again' reads the part twice from '=>' at R1 with
//   P:Update first, whatever the first open made: a filter that leaves no row, a filter on Name, two Next (each Yes), a filter then
//   Next (Yes), Next (Yes) then a filter, two filters, AssertEquals on HostNo and NoCtl, forty reads, or the test's Insert between
//   two reads. In the first open each part filter reads the part again from '-', with no Next(-1) after it: F:-=No; for No. Z,
//   F:-=Yes;R:R2;N:1=0; for Name bravo, F:-=Yes;R:R2;N:1=1;R:R3;N:1=0; for No. R2..R3 (before or after the Next), and
//   F:-=Yes;R:R1;N:1=1;R:R2;N:1=0;F:-=Yes;R:R2;N:1=0; for No. R1..R2 and then Name bravo. After the reopen PartUpdate gives U to
//   AssertEquals as the first call, and to a read after AssertEquals on NoCtl, after forty reads and after the Insert: no read runs
//   AskPartUpdate again (each read's log is empty), and the part stays on R1.
//   Review of al-runner PR 10673, round 4: on 68782, the first open of the reopen cell with Visible, Editable, Enabled or Caption
//   of HostNo, a failed AssertEquals on it (asserterror, observing the error), or a Modify, a Delete or two Inserts of the test
//   into table 68771 after a read. On 68784 after the reopen: a read of PartUpdate after Visible, Enabled or Caption of HostNo and
//   PartUpdate, Editable of HostNo, a failed AssertEquals on PartUpdate, a part filter (No. R2..R3), a part Next, or those writes
//   of the test; each observes the log of the step and of the read, and then opens the page once more.
//   The cells of round 4 (27.5, 28.5, 29.0 alike): every reopen ('open') and every 'again' reads the part twice from '=>' at R1
//   with P:Update first, also after Visible (Yes), Editable (No), Enabled (Yes) or Caption (No.) of HostNo in the first open, a
//   failed AssertEquals on it (AssertEquals for Field: HostNo Expected = 'X', Actual = 'H'), and the test's Modify, Delete or two
//   Inserts into 68771. After the reopen PartUpdate reads U after Visible (Yes|Yes), Enabled (Yes|Yes) or Caption (No.|Part Update)
//   of HostNo and PartUpdate, Editable of HostNo (No), a failed AssertEquals on PartUpdate (Actual = 'U'), the part filter No.
//   R2..R3 (F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;, the part then on R2), a part Next (Yes, R2) and those writes: no read runs
//   AskPartUpdate again (each read's log is empty), and the open after the step, the read and Close reads the part twice.
//   The calls after the open on host 68779 (the open reads as in the plain host, R1 shown): the part's Filter.SetFilter("No.",
//   'R2..R3') reads again from F:-=Yes at R2 (R:R2;N:1=1;R:R3;N:1=0;) and shows R2; SetFilter("No.", 'R2') gives F:-=Yes;R:R2;N:1=0;
//   and R2; SetCurrentKey("No.") reads the whole view again from F:-=Yes at R1 and shows R1; Ascending(false) reads it from R3 down
//   (F:-=Yes;R:R3;N:1=1;R:R2;N:1=1;R:R1;N:1=0;) and shows R3. The host's Filter.SetFilter("No.", 'H') reads nothing in the part,
//   which stays on R1. Every call returns without an error, and the part's First after it, or alone, returns Yes, reads nothing and
//   leaves the row shown.
//   Review of al-runner PR 10673, round 5: on 68784 after the reopen, a read of PartUpdate after the part's Last, Previous,
//   Next then Previous, three Next (the third answers No), a SetValue of HostNo, the Edit action, Visible and Editable of the
//   part control; after the test's ModifyAll, DeleteAll, a RecordRef Modify (table 68772, no code), an Insert(true) into 68773
//   (OnInsert), an Insert into the page's table 68770, into 68774 (AutoIncrement key) and into 68775 (a FlowField), each after
//   a read; and after an Insert, a Modify, a Delete or a ModifyAll made after the OpenView, before any other call. Each
//   observes the log of the step and of the read, and then opens the page once more.
//   The cells of round 5 (27.5, 28.5, 29.0 alike): PartUpdate reads U with an empty log after every step: the part's Last (Yes,
//   R3), Previous at R1 (No, the step reads nothing), Next then Previous (Yes, Yes, R1), three Next (Yes, Yes, No, R3), SetValue
//   'H' on HostNo (the step reads nothing), Visible (Yes) and Editable (No) of the part, and after the ModifyAll, the DeleteAll,
//   the RecordRef Modify, the Insert(true) into 68773 and the Inserts into 68770, 68774 and 68775, and after the writes made
//   before any other call. The Edit action (HostNo editable: Yes) runs AskPartUpdate again and reads the part twice in the step
//   (P:Update;F:==Yes;R:R1;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;). Every 'again' reads the part twice.
//   Review of al-runner PR 10673, round 6: on 68784 after the reopen, a read of PartUpdate after the part's Last then
//   Previous, two Next then Previous, a SetValue of HostNo to 'K' and to a value longer than the field (observing whether it
//   failed), and after the test's writes round 5 does not make: DeleteAll and a RecordRef Modify of 68771; Insert, Modify and
//   Delete of 68772; Modify, Delete, ModifyAll, DeleteAll and a RecordRef Modify of 68770 and 68774, the same but ModifyAll of
//   68775; ModifyAll and DeleteAll of 68772 on no row, two rows, ten rows, and on one row of two through a filter. Each
//   observes the log of the step and of the read, and then opens the page once more.
//   The cells of round 6 (27.5, 28.5, 29.0 alike): PartUpdate reads U with an empty log after every step, and every 'again'
//   reads the part twice. The part's Previous after Last and after two Next answers Yes and leaves the part on R2, the step
//   reading nothing. SetValue of HostNo to 'K' and to 'ABCDEFGHIJK' succeeds with no error, and HostNo still reads H. No write
//   of the test changes the read or the reopen, on any of the tables and row counts above.
//   Self-review of al-runner PR 10673 (from corpus PR 2157): on 68784 after the reopen, a read of PartUpdate after each write
//   kind with RunTrigger true into 68772 (Insert, Modify, Delete, ModifyAll, DeleteAll); an Insert into 68776, whose Name is
//   NotBlank; a RecordRef Insert, Delete and DeleteAll of 68772; an Insert(true) into 68777, whose OnInsert inserts the stored
//   row T of 68770; ModifyAll and DeleteAll of 68772 on three and fifty rows; a SetValue of HostNo to '' and to 'ABCDEFGHIJ'
//   (its full length), each observing whether it failed and its error; three rounds of Visible of HostNo, the part's Next and
//   Caption of PartUpdate; and an Insert into 68778, a table of 68772's fields under another name and id. Each observes the
//   log of the step and of the read, and then opens the page once more.
//   Not measured by these cells: another host or part, another open route than OpenView, more than one read of PartUpdate after
//   the step, another order of the three rounds' calls, tables with other key or field types, and a failed SetValue (none of the
//   SetValue cells of this file fails).
//   The cells of the self-review (27.5, 28.5, 29.0 alike): every 'first', 'open' and 'again' reads the part twice from '=>' at
//   R1 with P:Update first, each step's log is empty, and PartUpdate then reads U with an empty log. That holds after each write
//   with RunTrigger true into 68772, the Insert into 68776, the RecordRef Insert, Delete and DeleteAll of 68772, the Insert(true)
//   into 68777 (whose OnInsert leaves the stored row T: Yes), ModifyAll and DeleteAll of 68772 on three and fifty rows, and the
//   Insert into 68778; the part stays on R1. SetValue of HostNo to '' and to 'ABCDEFGHIJ' succeeds with no error text or code,
//   HostNo still reads H, and the part stays on R1. In the three rounds, Visible of HostNo is Yes, Caption of PartUpdate is Part
//   Update, and the part's Next answers Yes, Yes, No, the part then on R3.
//   Review round 7 of al-runner PR 10673 (from corpus PR 2191's first round): on 68784 after the reopen, a read of
//   PartUpdate after a ModifyAll of Name and a DeleteAll of 68770 and 68774, and a DeleteAll of 68771 and 68775, on no row,
//   one, two and ten rows, one of two through a filter and one of two marked; a ModifyAll and a DeleteAll of 68772 on one
//   marked row of two; and a ModifyAll of 68772's key field on two rows that fails (asserterror, observing its error), alone
//   and after an Insert into 68771. Each observes the rows left (but the two that fail), the log of the step and of the
//   read, and then opens the page once more.
//   Not measured by these cells: a bulk write that fails otherwise (a trigger's error, a DeleteAll), a failed bulk write
//   caught without a rollback, more than ten rows on these tables, a filter on another field, and the other write kinds on
//   a filtered or marked record.
//   The cells of round 7 (27.5, 28.5, 29.0 alike): after each ModifyAll and DeleteAll above, on every table, row count,
//   filter and mark, the step's log is empty, PartUpdate reads U with an empty log, the part stays on R1 and 'again' reads
//   the part twice; the rows left are those the selection did not take (ModifyAll keeps every row, DeleteAll leaves none, or
//   the one row the filter or mark left out). The ModifyAll of 68772's key field fails with 'The MODIFYALL function cannot
//   be used on the No. field in the LT OFR Other Wide table because it is part of the primary key.' (DB:Ok), with or without
//   the Insert before it, and the read and the reopen are the same. Under the codeunit isolation the asserterror takes the
//   database back to the codeunit's start, so the rows left there depend on the tests before it and are not observed.
// BC versions: 27, 28, 29

table 68770 "LT OFR Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Name; Text[30]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

// A table of its own with no code, for the test's Insert between two reads.
table 68771 "LT OFR Other"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

// Review of al-runner PR 10673, round 5: tables of the test's writes. 68772 has no code; 68773 sets Name in OnInsert;
// 68774 has an AutoIncrement key; 68775 has a FlowField that counts 68771.
table 68772 "LT OFR Other Wide"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Name; Text[30]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 68773 "LT OFR Other Trigger"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Name; Text[30]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnInsert()
    begin
        Name := 'T';
    end;
}

table 68774 "LT OFR Other AutoInc"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { AutoIncrement = true; }
        field(2; Name; Text[30]) { }
    }
    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

table 68775 "LT OFR Other Flow"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Others; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT OFR Other");
        }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

// A table whose Name is NotBlank, for the test's Insert.
table 68776 "LT OFR Other Props"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Name; Text[30]) { NotBlank = true; }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

// A table whose OnInsert writes a row of the page's table (stored), for the test's Insert(true).
table 68777 "LT OFR Other Row Trigger"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Name; Text[30]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnInsert()
    var
        Row: Record "LT OFR Row";
    begin
        Row.Init();
        Row."No." := 'T';
        Row.Insert();
    end;
}

// The shape of 68772 under another name and id, for the test's Insert.
table 68778 "LT OFR Other Wide Two"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Name; Text[30]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

codeunit 68771 "LT OFR Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        FirstRowId: Guid;
        Mode: Option FirstRow,SecondRow,NoFind,GetFirst,Filtered,OneRow,OneRowFirst,Reverse,FindMinus,FindSetFirst,LastBack,BySystemId,ReverseFindEq,CopyShared;

    procedure SetMode(NewMode: Option FirstRow,SecondRow,NoFind,GetFirst,Filtered,OneRow,OneRowFirst,Reverse,FindMinus,FindSetFirst,LastBack,BySystemId,ReverseFindEq,CopyShared)
    begin
        Mode := NewMode;
    end;

    procedure Clear()
    begin
        Entries := '';
    end;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Dump(): Text
    begin
        exit(Entries);
    end;

    procedure FindsInOpen(): Boolean
    begin
        exit(Mode = Mode::FirstRow);
    end;

    procedure Fill(var Row: Record "LT OFR Row")
    var
        Buffer: Record "LT OFR Row" temporary;
    begin
        if Mode = Mode::CopyShared then begin
            Insert(Buffer, 'R1', 'alpha');
            Insert(Buffer, 'R2', 'bravo');
            Insert(Buffer, 'R3', 'charlie');
            Buffer.FindFirst();
            Row.Copy(Buffer, true);
            exit;
        end;
        case Mode of
            Mode::OneRow, Mode::OneRowFirst:
                Insert(Row, 'R1', 'alpha');
            Mode::Reverse, Mode::ReverseFindEq:
                begin
                    Insert(Row, 'R3', 'charlie');
                    Insert(Row, 'R2', 'bravo');
                    Insert(Row, 'R1', 'alpha');
                end;
            else begin
                Insert(Row, 'R1', 'alpha');
                Insert(Row, 'R2', 'bravo');
                Insert(Row, 'R3', 'charlie');
            end;
        end;
        Position(Row);
    end;

    procedure Position(var Row: Record "LT OFR Row")
    begin
        case Mode of
            Mode::FirstRow, Mode::OneRowFirst:
                Row.FindFirst();
            Mode::SecondRow:
                Row.Get('R2');
            Mode::GetFirst:
                Row.Get('R1');
            Mode::Filtered:
                begin
                    Row.SetRange("No.", 'R2', 'R3');
                    Row.FindFirst();
                end;
            Mode::FindMinus:
                Row.Find('-');
            Mode::FindSetFirst:
                Row.FindSet();
            Mode::LastBack:
                begin
                    Row.FindLast();
                    Row.Next(-1);
                    Row.Next(-1);
                end;
            Mode::BySystemId:
                Row.GetBySystemId(FirstRowId);
            Mode::ReverseFindEq:
                Row.Find('=');
        end;
    end;

    procedure InsertRows(var Row: Record "LT OFR Row")
    begin
        Insert(Row, 'R1', 'alpha');
        Insert(Row, 'R2', 'bravo');
        Insert(Row, 'R3', 'charlie');
    end;

    local procedure Insert(var Row: Record "LT OFR Row"; No: Code[10]; RowName: Text[30])
    begin
        Row.Init();
        Row."No." := No;
        Row.Name := RowName;
        Row.Insert();
        if No = 'R1' then
            FirstRowId := Row.SystemId;
    end;

    procedure Find(var Row: Record "LT OFR Row"; Which: Text) Found: Boolean
    begin
        Found := Row.Find(Which);
        Add('F:' + Which + '=' + Format(Found));
    end;

    procedure Next(var Row: Record "LT OFR Row"; Steps: Integer) Moved: Integer
    begin
        Moved := Row.Next(Steps);
        Add('N:' + Format(Steps) + '=' + Format(Moved));
    end;
}

page 68772 "LT OFR List"
{
    PageType = List;
    SourceTable = "LT OFR Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT OFR Log";
    begin
        Log.Fill(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFR Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFR Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFR Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;
}

page 68773 "LT OFR Part"
{
    PageType = ListPart;
    SourceTable = "LT OFR Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT OFR Log";
    begin
        Log.Fill(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFR Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFR Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFR Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;

    procedure MoveToSecond()
    var
        Log: Codeunit "LT OFR Log";
    begin
        Log.Add('P:R2=' + Format(Rec.Get('R2')));
    end;

    procedure UpdateNoSave()
    var
        Log: Codeunit "LT OFR Log";
    begin
        Log.Add('P:Update');
        CurrPage.Update(false);
    end;
}

page 68774 "LT OFR Host"
{
    PageType = Card;
    SourceTable = "LT OFR Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFR Part") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

// The List over the normal table: the test inserts the rows; OnOpenPage positions Rec.
page 68776 "LT OFR Real List"
{
    PageType = List;
    SourceTable = "LT OFR Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT OFR Log";
    begin
        Log.Position(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFR Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFR Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFR Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;
}

// A copy of "LT OFR List" that only the NoWarmOpen cell of its mode opens.
page 68777 "LT OFR Cold List"
{
    PageType = List;
    SourceTable = "LT OFR Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT OFR Log";
    begin
        Log.Fill(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFR Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFR Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFR Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;
}

// A copy of "LT OFR List" that only the NoWarmOpen cell of its mode opens.
page 68778 "LT OFR Cold List 2"
{
    PageType = List;
    SourceTable = "LT OFR Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT OFR Log";
    begin
        Log.Fill(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFR Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFR Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFR Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;
}

// The host of the part with no row of its own.
page 68779 "LT OFR Host No Row"
{
    PageType = Card;
    SourceTable = "LT OFR Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFR Part") { ApplicationArea = All; }
        }
    }
}

// The host with one row and an empty OnAfterGetRecord.
page 68780 "LT OFR Host Empty AGR"
{
    PageType = Card;
    SourceTable = "LT OFR Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFR Part") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;

    trigger OnAfterGetRecord()
    begin
    end;
}

// The host whose OnAfterGetRecord moves the part's Rec to R2.
page 68781 "LT OFR Host Move"
{
    PageType = Card;
    SourceTable = "LT OFR Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFR Part") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.MoveToSecond();
    end;
}

// The host whose OnAfterGetRecord asks the part's CurrPage.Update(false).
page 68782 "LT OFR Host Update"
{
    PageType = Card;
    SourceTable = "LT OFR Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFR Part") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.UpdateNoSave();
    end;
}

// The List over the normal table that moves Rec in OnInit; its OnOpenPage finds again in mode FirstRow only.
page 68783 "LT OFR Real Init List"
{
    PageType = List;
    SourceTable = "LT OFR Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    var
        Log: Codeunit "LT OFR Log";
    begin
        Rec.FindFirst();
        Log.Add('I:' + Rec."No.");
    end;

    trigger OnOpenPage()
    var
        Log: Codeunit "LT OFR Log";
    begin
        Log.Add('O');
        if Log.FindsInOpen() then
            Rec.FindFirst();
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT OFR Log";
    begin
        exit(Log.Find(Rec, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT OFR Log";
    begin
        exit(Log.Next(Rec, Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT OFR Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;
}

// The host with a field whose source expression asks the part's CurrPage.Update(false).
page 68784 "LT OFR Host Field Update"
{
    PageType = Card;
    SourceTable = "LT OFR Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            field(PartUpdate; AskPartUpdate()) { ApplicationArea = All; Caption = 'Part Update'; }
            part(Lines; "LT OFR Part") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;

    local procedure AskPartUpdate(): Text
    begin
        CurrPage.Lines.Page.UpdateNoSave();
        exit('U');
    end;
}

// The host with a second, unlinked part.
page 68785 "LT OFR Host Two Parts"
{
    PageType = Card;
    SourceTable = "LT OFR Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OFR Part") { ApplicationArea = All; }
            part(LinesB; "LT OFR Part B") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Insert();
    end;
}

// The second part of 68785: unlinked, temporary, one row of its own, no log.
page 68786 "LT OFR Part B"
{
    PageType = ListPart;
    SourceTable = "LT OFR Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'B1';
        Rec.Insert();
    end;
}

codeunit 68775 "LT OFR Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT OFR Log";
        Mode: Option FirstRow,SecondRow,NoFind,GetFirst,Filtered,OneRow,OneRowFirst,Reverse,FindMinus,FindSetFirst,LastBack,BySystemId,ReverseFindEq,CopyShared;

    // The rows of the temporary pages are their own (each fills them in OnOpenPage); the normal table's are deleted. The log is a
    // SingleInstance codeunit.
    local procedure Initialize()
    var
        Row: Record "LT OFR Row";
        Other: Record "LT OFR Other";
        Wide: Record "LT OFR Other Wide";
        TriggerTable: Record "LT OFR Other Trigger";
        Auto: Record "LT OFR Other AutoInc";
        Flow: Record "LT OFR Other Flow";
        Props: Record "LT OFR Other Props";
        RowTrigger: Record "LT OFR Other Row Trigger";
        WideTwo: Record "LT OFR Other Wide Two";
    begin
        Row.DeleteAll();
        Other.DeleteAll();
        Wide.DeleteAll();
        TriggerTable.DeleteAll();
        Auto.DeleteAll();
        Flow.DeleteAll();
        Props.DeleteAll();
        RowTrigger.DeleteAll();
        WideTwo.DeleteAll();
        Log.Clear();
        Log.SetMode(Mode::FirstRow);
        Clear(Observer);
    end;

    local procedure WarmList()
    var
        P: TestPage "LT OFR List";
    begin
        P.OpenView();
        P.Close();
        Log.Clear();
    end;

    local procedure OpenViewObserved(NewMode: Option FirstRow,SecondRow,NoFind,GetFirst,Filtered,OneRow,OneRowFirst,Reverse,FindMinus,FindSetFirst,LastBack,BySystemId,ReverseFindEq,CopyShared)
    var
        P: TestPage "LT OFR List";
    begin
        Log.SetMode(NewMode);
        WarmList();
        P.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', P.NoCtl.Value());
        P.Close();
    end;

    // The first open of the page in the session, with no warm open before it; the first tests of the codeunit.
    [Test]
    procedure List_OpenView_FirstRow_NoWarmOpen()
    var
        P: TestPage "LT OFR Cold List";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        P.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', P.NoCtl.Value());
        P.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_SecondRow_NoWarmOpen()
    var
        P: TestPage "LT OFR Cold List 2";
    begin
        Initialize();
        Log.SetMode(Mode::SecondRow);
        P.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', P.NoCtl.Value());
        P.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R2;N:1=1;R:R3;N:1=0;R:R2;N:-1=-1;R:R1;N:-1=0;');
        Observer.Expect('current', 'R2');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_FirstRow()
    begin
        Initialize();
        OpenViewObserved(Mode::FirstRow);
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_SecondRow()
    begin
        Initialize();
        OpenViewObserved(Mode::SecondRow);
        Observer.Expect('open', 'F:=>=Yes;R:R2;N:1=1;R:R3;N:1=0;R:R2;N:-1=-1;R:R1;N:-1=0;');
        Observer.Expect('current', 'R2');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_NoFind()
    begin
        Initialize();
        OpenViewObserved(Mode::NoFind);
        Observer.Expect('open', 'F:=>=Yes;R:R3;N:1=0;N:-1=-1;R:R2;N:-1=-1;R:R1;N:-1=0;');
        Observer.Expect('current', 'R3');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenEdit_FirstRow()
    var
        P: TestPage "LT OFR List";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        WarmList();
        P.OpenEdit();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', P.NoCtl.Value());
        P.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_Run_FirstRow()
    var
        P: TestPage "LT OFR List";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        WarmList();
        P.Trap();
        Page.Run(Page::"LT OFR List");
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', P.NoCtl.Value());
        P.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OfrListModal')]
    procedure List_RunModal_FirstRow()
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        WarmList();
        Page.RunModal(Page::"LT OFR List");
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure OfrListModal(var P: TestPage "LT OFR List")
    begin
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', P.NoCtl.Value());
    end;

    [Test]
    procedure Host_OpenView_PartFirstRow()
    var
        H: TestPage "LT OFR Host";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_GetFirstRow()
    begin
        Initialize();
        OpenViewObserved(Mode::GetFirst);
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_FilteredFirstRow()
    begin
        Initialize();
        OpenViewObserved(Mode::Filtered);
        Observer.Expect('open', 'F:=>=Yes;R:R2;N:1=1;R:R3;N:1=0;R:R2;N:-1=0;');
        Observer.Expect('current', 'R2');
        Observer.Verify();
    end;

    [Test]
    procedure RealList_OpenView_FirstRow()
    var
        Row: Record "LT OFR Row";
        P: TestPage "LT OFR Real List";
    begin
        Initialize();
        Log.InsertRows(Row);
        Log.SetMode(Mode::FirstRow);
        P.OpenView();
        P.Close();
        Log.Clear();
        P.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', P.NoCtl.Value());
        P.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_OneRow()
    begin
        Initialize();
        OpenViewObserved(Mode::OneRow);
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=0;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_OneRowFirstRow()
    begin
        Initialize();
        OpenViewObserved(Mode::OneRowFirst);
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=0;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_ReverseInsertFirstRow()
    begin
        Initialize();
        OpenViewObserved(Mode::Reverse);
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure HostNoRow_OpenView_PartFirstRow()
    var
        H: TestPage "LT OFR Host No Row";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure HostEmptyAfterGetRecord_OpenView_PartFirstRow()
    var
        H: TestPage "LT OFR Host Empty AGR";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure HostMovesPartToSecond_OpenView_PartFirstRow()
    var
        H: TestPage "LT OFR Host Move";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('open', 'P:R2=Yes;R:R1;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure HostUpdatesPart_OpenView_PartFirstRow()
    var
        H: TestPage "LT OFR Host Update";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_FindMinusFirstRow()
    begin
        Initialize();
        OpenViewObserved(Mode::FindMinus);
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_FindSetFirstRow()
    begin
        Initialize();
        OpenViewObserved(Mode::FindSetFirst);
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_FindLastBackToFirstRow()
    begin
        Initialize();
        OpenViewObserved(Mode::LastBack);
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_GetBySystemIdFirstRow()
    begin
        Initialize();
        OpenViewObserved(Mode::BySystemId);
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_ReverseInsertFindEqFirstRow()
    begin
        Initialize();
        OpenViewObserved(Mode::ReverseFindEq);
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_CopySharedBufferFirstRow()
    begin
        Initialize();
        OpenViewObserved(Mode::CopyShared);
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure RealListInit_OpenView_FirstRow_OnOpenPageKeepsRec()
    var
        Row: Record "LT OFR Row";
        P: TestPage "LT OFR Real Init List";
    begin
        Initialize();
        Log.InsertRows(Row);
        Log.SetMode(Mode::NoFind);
        P.OpenView();
        P.Close();
        Log.Clear();
        P.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', P.NoCtl.Value());
        P.Close();
        Observer.Expect('open', 'I:R1;O;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure RealListInit_OpenView_FirstRow_OnOpenPageFindsFirst()
    var
        Row: Record "LT OFR Row";
        P: TestPage "LT OFR Real Init List";
    begin
        Initialize();
        Log.InsertRows(Row);
        Log.SetMode(Mode::FirstRow);
        P.OpenView();
        P.Close();
        Log.Clear();
        P.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', P.NoCtl.Value());
        P.Close();
        Observer.Expect('open', 'I:R1;O;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_OpenView_PartFirstRow()
    var
        H: TestPage "LT OFR Host Field Update";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    // Review of al-runner PR 10673, round 2: the first open of the reopen cells above with a step inside it, or in another log mode.
    [Test]
    procedure HostUpdatesPart_FirstOpenPartNext_Reopen()
    var
        H: TestPage "LT OFR Host Update";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        H.Lines.Next();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure HostUpdatesPart_FirstOpenPartFilter_Reopen()
    var
        H: TestPage "LT OFR Host Update";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        H.Lines.Filter.SetFilter("No.", 'R2..R3');
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure HostUpdatesPart_FirstOpenHostRead_Reopen()
    var
        H: TestPage "LT OFR Host Update";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first host', H.HostNo.Value());
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('first host', 'H');
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure HostUpdatesPart_FirstOpenOneRow_Reopen()
    var
        H: TestPage "LT OFR Host Update";
    begin
        Initialize();
        Log.SetMode(Mode::OneRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=0;N:-1=0;F:=>=Yes;R:R1;N:1=0;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_FirstOpenPartNext_Reopen()
    var
        H: TestPage "LT OFR Host Field Update";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        H.Lines.Next();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_FirstOpenPartFilter_Reopen()
    var
        H: TestPage "LT OFR Host Field Update";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        H.Lines.Filter.SetFilter("No.", 'R2..R3');
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_FirstOpenHostRead_Reopen()
    var
        H: TestPage "LT OFR Host Field Update";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first host', H.HostNo.Value());
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('first host', 'H');
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_FirstOpenOneRow_Reopen()
    var
        H: TestPage "LT OFR Host Field Update";
    begin
        Initialize();
        Log.SetMode(Mode::OneRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=0;N:-1=0;F:=>=Yes;R:R1;N:1=0;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_FirstOpenFieldRead_Reopen()
    var
        H: TestPage "LT OFR Host Field Update";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first value', H.PartUpdate.Value());
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('first value', 'U');
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    // Review of al-runner PR 10673, round 2: the field host's own field read once and twice after the reopen of the cell above.
    [Test]
    procedure HostFieldUpdatesPart_Reopen_FieldReadOnce()
    var
        H: TestPage "LT OFR Host Field Update";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_FieldReadTwice()
    var
        H: TestPage "LT OFR Host Field Update";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        Log.Clear();
        Observer.Observe('value 2', H.PartUpdate.Value());
        Observer.Observe('read 2', Log.Dump());
        Observer.Observe('current 2', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('value 2', 'U');
        Observer.Expect('read 2', '');
        Observer.Expect('current 2', 'R1');
        Observer.Verify();
    end;

    // Review of al-runner PR 10673, round 3: the first open of the reopen cells with more steps on the part: a filter that leaves
    // no row, a filter on Name, two Next, a filter then Next, Next then a filter, and two filters.
    [Test]
    procedure HostUpdatesPart_FirstOpenPartFilterNoRow_Reopen()
    var
        H: TestPage "LT OFR Host Update";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        H.Lines.Filter.SetFilter("No.", 'Z');
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:-=No;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure HostUpdatesPart_FirstOpenPartFilterName_Reopen()
    var
        H: TestPage "LT OFR Host Update";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        H.Lines.Filter.SetFilter(Name, 'bravo');
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:-=Yes;R:R2;N:1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure HostUpdatesPart_FirstOpenPartTwoNext_Reopen()
    var
        H: TestPage "LT OFR Host Update";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('next 1', Format(H.Lines.Next()));
        Observer.Observe('next 2', Format(H.Lines.Next()));
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('next 1', 'Yes');
        Observer.Expect('next 2', 'Yes');
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure HostUpdatesPart_FirstOpenPartFilterNext_Reopen()
    var
        H: TestPage "LT OFR Host Update";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        H.Lines.Filter.SetFilter("No.", 'R2..R3');
        Observer.Observe('next 1', Format(H.Lines.Next()));
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('next 1', 'Yes');
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure HostUpdatesPart_FirstOpenPartNextFilter_Reopen()
    var
        H: TestPage "LT OFR Host Update";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('next 1', Format(H.Lines.Next()));
        H.Lines.Filter.SetFilter("No.", 'R2..R3');
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('next 1', 'Yes');
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure HostUpdatesPart_FirstOpenPartTwoFilters_Reopen()
    var
        H: TestPage "LT OFR Host Update";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        H.Lines.Filter.SetFilter("No.", 'R1..R2');
        H.Lines.Filter.SetFilter(Name, 'bravo');
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:-=Yes;R:R1;N:1=1;R:R2;N:1=0;F:-=Yes;R:R2;N:1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_FirstOpenPartFilterNoRow_Reopen()
    var
        H: TestPage "LT OFR Host Field Update";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        H.Lines.Filter.SetFilter("No.", 'Z');
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:-=No;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_FirstOpenPartFilterName_Reopen()
    var
        H: TestPage "LT OFR Host Field Update";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        H.Lines.Filter.SetFilter(Name, 'bravo');
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:-=Yes;R:R2;N:1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_FirstOpenPartTwoNext_Reopen()
    var
        H: TestPage "LT OFR Host Field Update";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('next 1', Format(H.Lines.Next()));
        Observer.Observe('next 2', Format(H.Lines.Next()));
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('next 1', 'Yes');
        Observer.Expect('next 2', 'Yes');
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_FirstOpenPartFilterNext_Reopen()
    var
        H: TestPage "LT OFR Host Field Update";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        H.Lines.Filter.SetFilter("No.", 'R2..R3');
        Observer.Observe('next 1', Format(H.Lines.Next()));
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('next 1', 'Yes');
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_FirstOpenPartNextFilter_Reopen()
    var
        H: TestPage "LT OFR Host Field Update";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('next 1', Format(H.Lines.Next()));
        H.Lines.Filter.SetFilter("No.", 'R2..R3');
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('next 1', 'Yes');
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_FirstOpenPartTwoFilters_Reopen()
    var
        H: TestPage "LT OFR Host Field Update";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        H.Lines.Filter.SetFilter("No.", 'R1..R2');
        H.Lines.Filter.SetFilter(Name, 'bravo');
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:-=Yes;R:R1;N:1=1;R:R2;N:1=0;F:-=Yes;R:R2;N:1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    // Review of al-runner PR 10673, round 3: the first open of the update host's reopen cell with other reads: AssertEquals on the
    // host's and the part's field, forty reads, and an Insert by the test into another table between two reads.
    [Test]
    procedure HostUpdatesPart_FirstOpenAssertEquals_Reopen()
    var
        H: TestPage "LT OFR Host Update";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        H.HostNo.AssertEquals('H');
        H.Lines.NoCtl.AssertEquals('R1');
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure HostUpdatesPart_FirstOpenFortyReads_Reopen()
    var
        H: TestPage "LT OFR Host Update";
        I: Integer;
        Reads: Text;
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        for I := 1 to 20 do
            Reads += H.HostNo.Value() + H.Lines.NoCtl.Value();
        Observer.Observe('reads', Format(StrLen(Reads)));
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('reads', '60');
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure HostUpdatesPart_FirstOpenTestInsert_Reopen()
    var
        H: TestPage "LT OFR Host Update";
        Other: Record "LT OFR Other";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        Other.DeleteAll();
        H.OpenView();
        Observer.Observe('first host', H.HostNo.Value());
        Other.Init();
        Other."No." := 'X';
        Other.Insert();
        Observer.Observe('first current', H.Lines.NoCtl.Value());
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('first host', 'H');
        Observer.Expect('first current', 'R1');
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    // Review of al-runner PR 10673, round 3: after the reopen of the field host, AssertEquals on its field, AssertEquals on the
    // part's field and then a read of the field, forty reads and then a read of the field, and an Insert by the test into another
    // table between two reads; each cell then opens the page once more ('again').
    [Test]
    procedure HostFieldUpdatesPart_Reopen_FieldAssertEquals()
    var
        H: TestPage "LT OFR Host Field Update";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        H.PartUpdate.AssertEquals('U');
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_PartAssertEquals_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        H.Lines.NoCtl.AssertEquals('R1');
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_FortyReads_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        I: Integer;
        Reads: Text;
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        for I := 1 to 20 do
            Reads += H.HostNo.Value() + H.Lines.NoCtl.Value();
        Observer.Observe('reads', Format(StrLen(Reads)));
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('reads', '60');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_TestInsert_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Other: Record "LT OFR Other";
    begin
        Initialize();
        Other.DeleteAll();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        Log.Clear();
        Other.Init();
        Other."No." := 'X';
        Other.Insert();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;
    // Review of al-runner PR 10673, round 4: the first open of the update host's reopen cell with property reads of HostNo
    // (Visible, Editable, Enabled, Caption), a failed AssertEquals on it, and a Modify, a Delete or two Inserts of the test into
    // table 68771 after a read.
    [Test]
    procedure HostUpdatesPart_FirstOpenVisible_Reopen()
    var
        H: TestPage "LT OFR Host Update";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('visible', Format(H.HostNo.Visible()));
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('visible', 'Yes');
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure HostUpdatesPart_FirstOpenEditable_Reopen()
    var
        H: TestPage "LT OFR Host Update";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('editable', Format(H.HostNo.Editable()));
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('editable', 'No');
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure HostUpdatesPart_FirstOpenEnabled_Reopen()
    var
        H: TestPage "LT OFR Host Update";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('enabled', Format(H.HostNo.Enabled()));
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('enabled', 'Yes');
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure HostUpdatesPart_FirstOpenCaption_Reopen()
    var
        H: TestPage "LT OFR Host Update";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('caption', H.HostNo.Caption());
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('caption', 'No.');
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure HostUpdatesPart_FirstOpenFailedAssertEquals_Reopen()
    var
        H: TestPage "LT OFR Host Update";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        asserterror H.HostNo.AssertEquals('X');
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('error', 'AssertEquals for Field: HostNo Expected = ''X'', Actual = ''H''');
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure HostUpdatesPart_FirstOpenTestModify_Reopen()
    var
        H: TestPage "LT OFR Host Update";
        Other: Record "LT OFR Other";
    begin
        Initialize();
        Other.DeleteAll();
        Other.Init();
        Other."No." := 'X';
        Other.Insert();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('host', H.HostNo.Value());
        Other.Get('X');
        Other.Modify();
        Observer.Observe('part', H.Lines.NoCtl.Value());
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('host', 'H');
        Observer.Expect('part', 'R1');
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure HostUpdatesPart_FirstOpenTestDelete_Reopen()
    var
        H: TestPage "LT OFR Host Update";
        Other: Record "LT OFR Other";
    begin
        Initialize();
        Other.DeleteAll();
        Other.Init();
        Other."No." := 'X';
        Other.Insert();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('host', H.HostNo.Value());
        Other.Get('X');
        Other.Delete();
        Observer.Observe('part', H.Lines.NoCtl.Value());
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('host', 'H');
        Observer.Expect('part', 'R1');
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure HostUpdatesPart_FirstOpenTwoInserts_Reopen()
    var
        H: TestPage "LT OFR Host Update";
        Other: Record "LT OFR Other";
    begin
        Initialize();
        Other.DeleteAll();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('host', H.HostNo.Value());
        Other.Init();
        Other."No." := 'X';
        Other.Insert();
        Other."No." := 'Y';
        Other.Insert();
        Observer.Observe('part', H.Lines.NoCtl.Value());
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('host', 'H');
        Observer.Expect('part', 'R1');
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    // Review of al-runner PR 10673, round 4: after the reopen of the field host, a read of PartUpdate after property reads of
    // HostNo and PartUpdate (Visible, Enabled, Caption; Editable of HostNo), a failed AssertEquals on PartUpdate, a part filter,
    // a part Next, and a Modify, a Delete or two Inserts of the test after a read; each observes the log of the step ('step')
    // and of the read, and then opens the page once more ('again').
    [Test]
    procedure HostFieldUpdatesPart_Reopen_Visible_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observe2('visible', H.HostNo.Visible(), H.PartUpdate.Visible());
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('visible', 'Yes|Yes');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_Editable_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('editable', Format(H.HostNo.Editable()));
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('editable', 'No');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_Enabled_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observe2('enabled', H.HostNo.Enabled(), H.PartUpdate.Enabled());
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('enabled', 'Yes|Yes');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_Caption_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('caption', H.HostNo.Caption() + '|' + H.PartUpdate.Caption());
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('caption', 'No.|Part Update');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_FailedAssertEquals_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        asserterror H.PartUpdate.AssertEquals('X');
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('error', 'AssertEquals for Field: PartUpdate Expected = ''X'', Actual = ''U''');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_PartFilter_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        H.Lines.Filter.SetFilter("No.", 'R2..R3');
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('step', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R2');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_PartNext_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('next', Format(H.Lines.Next()));
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('next', 'Yes');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R2');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_TestModify_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Other: Record "LT OFR Other";
    begin
        Initialize();
        Other.DeleteAll();
        Other.Init();
        Other."No." := 'X';
        Other.Insert();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Other.Get('X');
        Other.Modify();
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_TestDelete_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Other: Record "LT OFR Other";
    begin
        Initialize();
        Other.DeleteAll();
        Other.Init();
        Other."No." := 'X';
        Other.Insert();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Other.Get('X');
        Other.Delete();
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_TwoInserts_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Other: Record "LT OFR Other";
    begin
        Initialize();
        Other.DeleteAll();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Other.Init();
        Other."No." := 'X';
        Other.Insert();
        Other."No." := 'Y';
        Other.Insert();
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    local procedure Observe2(Name: Text; HostValue: Boolean; FieldValue: Boolean)
    begin
        Observer.Observe(Name, Format(HostValue) + '|' + Format(FieldValue));
    end;
    // Review of al-runner PR 10673, round 5: after the reopen of the field host, a read of PartUpdate after the part's Last,
    // Previous, Next then Previous, three Next (the third answers No), a SetValue of HostNo, the Edit action, Visible and
    // Editable of the part; after a ModifyAll, a DeleteAll, a RecordRef Modify, an Insert into a table with an OnInsert
    // trigger (Insert(true)), into the page's table, into a table with an AutoIncrement key and into one with a FlowField, each
    // after a read; and after an Insert, a Modify, a Delete or a ModifyAll made after the OpenView and before any other call.
    // Each observes the log of the step and of the read, and then opens the page once more ('again').
    [Test]
    procedure HostFieldUpdatesPart_Reopen_PartLast_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('last', Format(H.Lines.Last()));
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('last', 'Yes');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R3');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_PartPrevious_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('previous', Format(H.Lines.Previous()));
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('previous', 'No');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_PartNextPrevious_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('next', Format(H.Lines.Next()));
        Observer.Observe('previous', Format(H.Lines.Previous()));
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('next', 'Yes');
        Observer.Expect('previous', 'Yes');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_PartNextNo_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('next 1', Format(H.Lines.Next()));
        Observer.Observe('next 2', Format(H.Lines.Next()));
        Observer.Observe('next 3', Format(H.Lines.Next()));
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('next 1', 'Yes');
        Observer.Expect('next 2', 'Yes');
        Observer.Expect('next 3', 'No');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R3');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_HostSetValue_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        H.HostNo.SetValue('H');
        Observer.Observe('host', H.HostNo.Value());
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_EditAction_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        H.Edit().Invoke();
        Observer.Observe('editable', Format(H.HostNo.Editable()));
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('step', 'P:Update;F:==Yes;R:R1;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_PartVisible_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('visible', Format(H.Lines.Visible()));
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('visible', 'Yes');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_PartEditable_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('editable', Format(H.Lines.Editable()));
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('editable', 'No');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_TestModifyAll_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Wide: Record "LT OFR Other Wide";
    begin
        Initialize();
        Wide.DeleteAll();
        Wide.Init();
        Wide."No." := 'X';
        Wide.Insert();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Wide.ModifyAll(Name, 'Z');
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_TestDeleteAll_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Wide: Record "LT OFR Other Wide";
    begin
        Initialize();
        Wide.DeleteAll();
        Wide.Init();
        Wide."No." := 'X';
        Wide.Insert();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Wide.DeleteAll();
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_RecRefModify_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Wide: Record "LT OFR Other Wide";
        RecRef: RecordRef;
    begin
        Initialize();
        Wide.DeleteAll();
        Wide.Init();
        Wide."No." := 'X';
        Wide.Insert();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        RecRef.Open(Database::"LT OFR Other Wide");
        RecRef.FindFirst();
        RecRef.Field(2).Value := 'Z';
        RecRef.Modify();
        RecRef.Close();
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_TriggerTableInsert_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Trig: Record "LT OFR Other Trigger";
    begin
        Initialize();
        Trig.DeleteAll();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Trig.Init();
        Trig."No." := 'X';
        Trig.Insert(true);
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_PageTableInsert_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Row: Record "LT OFR Row";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Row.Init();
        Row."No." := 'X';
        Row.Insert();
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_AutoIncInsert_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Auto: Record "LT OFR Other AutoInc";
    begin
        Initialize();
        Auto.DeleteAll();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Auto.Init();
        Auto.Insert();
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_FlowFieldInsert_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Flow: Record "LT OFR Other Flow";
    begin
        Initialize();
        Flow.DeleteAll();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Flow.Init();
        Flow."No." := 'X';
        Flow.Insert();
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_FirstInsert_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Other: Record "LT OFR Other";
    begin
        Initialize();
        Other.DeleteAll();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Other.Init();
        Other."No." := 'X';
        Other.Insert();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_FirstModify_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Other: Record "LT OFR Other";
    begin
        Initialize();
        Other.DeleteAll();
        Other.Init();
        Other."No." := 'X';
        Other.Insert();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Other.Get('X');
        Other.Modify();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_FirstDelete_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Other: Record "LT OFR Other";
    begin
        Initialize();
        Other.DeleteAll();
        Other.Init();
        Other."No." := 'X';
        Other.Insert();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Other.Get('X');
        Other.Delete();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_FirstModifyAll_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Wide: Record "LT OFR Other Wide";
    begin
        Initialize();
        Wide.DeleteAll();
        Wide.Init();
        Wide."No." := 'X';
        Wide.Insert();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Wide.ModifyAll(Name, 'Z');
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    // Review of al-runner PR 10673, round 6: after the reopen of the field host, a read of PartUpdate after the part's Last
    // then Previous and two Next then Previous; after a SetValue of HostNo to another value ('K') and to one longer than the
    // field (each through TrySetHostNo, which observes whether it failed and its error); and after the test's writes the
    // cells of round 5 do not make: DeleteAll and a RecordRef Modify of 68771; Insert, Modify and Delete of 68772; Modify,
    // Delete, ModifyAll, DeleteAll and a RecordRef Modify of the page's table 68770 and of 68774, the same but ModifyAll of
    // 68775; ModifyAll and DeleteAll of 68772 on no row, two rows, ten rows and on one row of two through a filter. Each
    // write follows a read and observes the log of the step and of the read, and then opens the page once more ('again').
    [Test]
    procedure HostFieldUpdatesPart_Reopen_PartLastPrevious_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('last', Format(H.Lines.Last()));
        Observer.Observe('previous', Format(H.Lines.Previous()));
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('last', 'Yes');
        Observer.Expect('previous', 'Yes');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R2');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_PartTwoNextPrevious_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('next 1', Format(H.Lines.Next()));
        Observer.Observe('next 2', Format(H.Lines.Next()));
        Observer.Observe('previous', Format(H.Lines.Previous()));
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('next 1', 'Yes');
        Observer.Expect('next 2', 'Yes');
        Observer.Expect('previous', 'Yes');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R2');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_HostSetValueOther_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('set', Format(TrySetHostNo(H, 'K')));
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('host', H.HostNo.Value());
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('set', 'Yes');
        Observer.Expect('error', '');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_HostSetValueTooLong_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('set', Format(TrySetHostNo(H, 'ABCDEFGHIJK')));
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('host', H.HostNo.Value());
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('set', 'Yes');
        Observer.Expect('error', '');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_OtherDeleteAll_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Other: Record "LT OFR Other";
    begin
        Initialize();
        Other.DeleteAll();
        Other.Init();
        Other."No." := 'X';
        Other.Insert();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Other.DeleteAll();
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_OtherRecRefModify_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Other: Record "LT OFR Other";
        RecRef: RecordRef;
    begin
        Initialize();
        Other.DeleteAll();
        Other.Init();
        Other."No." := 'X';
        Other.Insert();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        RecRef.Open(Database::"LT OFR Other");
        RecRef.FindFirst();
        RecRef.Modify();
        RecRef.Close();
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_WideInsert_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Wide: Record "LT OFR Other Wide";
    begin
        Initialize();
        Wide.DeleteAll();
        Wide.Init();
        Wide."No." := 'X';
        Wide.Insert();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Wide.Init();
        Wide."No." := 'Y';
        Wide.Insert();
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_WideModify_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Wide: Record "LT OFR Other Wide";
    begin
        Initialize();
        Wide.DeleteAll();
        Wide.Init();
        Wide."No." := 'X';
        Wide.Insert();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Wide.Get('X');
        Wide.Name := 'Z';
        Wide.Modify();
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_WideDelete_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Wide: Record "LT OFR Other Wide";
    begin
        Initialize();
        Wide.DeleteAll();
        Wide.Init();
        Wide."No." := 'X';
        Wide.Insert();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Wide.Get('X');
        Wide.Delete();
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_PageTableModify_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Row: Record "LT OFR Row";
    begin
        Initialize();
        Row.DeleteAll();
        Row.Init();
        Row."No." := 'X';
        Row.Insert();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Row.Get('X');
        Row.Name := 'Z';
        Row.Modify();
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_PageTableDelete_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Row: Record "LT OFR Row";
    begin
        Initialize();
        Row.DeleteAll();
        Row.Init();
        Row."No." := 'X';
        Row.Insert();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Row.Get('X');
        Row.Delete();
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_PageTableModifyAll_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Row: Record "LT OFR Row";
    begin
        Initialize();
        Row.DeleteAll();
        Row.Init();
        Row."No." := 'X';
        Row.Insert();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Row.ModifyAll(Name, 'Z');
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_PageTableDeleteAll_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Row: Record "LT OFR Row";
    begin
        Initialize();
        Row.DeleteAll();
        Row.Init();
        Row."No." := 'X';
        Row.Insert();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Row.DeleteAll();
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_PageTableRecRefModify_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Row: Record "LT OFR Row";
        RecRef: RecordRef;
    begin
        Initialize();
        Row.DeleteAll();
        Row.Init();
        Row."No." := 'X';
        Row.Insert();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        RecRef.Open(Database::"LT OFR Row");
        RecRef.FindFirst();
        RecRef.Field(2).Value := 'Z';
        RecRef.Modify();
        RecRef.Close();
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_AutoIncModify_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Auto: Record "LT OFR Other AutoInc";
    begin
        Initialize();
        Auto.DeleteAll();
        Auto.Init();
        Auto.Name := 'A';
        Auto.Insert();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Auto.FindFirst();
        Auto.Name := 'Z';
        Auto.Modify();
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_AutoIncDelete_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Auto: Record "LT OFR Other AutoInc";
    begin
        Initialize();
        Auto.DeleteAll();
        Auto.Init();
        Auto.Name := 'A';
        Auto.Insert();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Auto.FindFirst();
        Auto.Delete();
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_AutoIncModifyAll_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Auto: Record "LT OFR Other AutoInc";
    begin
        Initialize();
        Auto.DeleteAll();
        Auto.Init();
        Auto.Name := 'A';
        Auto.Insert();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Auto.ModifyAll(Name, 'Z');
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_AutoIncDeleteAll_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Auto: Record "LT OFR Other AutoInc";
    begin
        Initialize();
        Auto.DeleteAll();
        Auto.Init();
        Auto.Name := 'A';
        Auto.Insert();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Auto.DeleteAll();
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_AutoIncRecRefModify_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Auto: Record "LT OFR Other AutoInc";
        RecRef: RecordRef;
    begin
        Initialize();
        Auto.DeleteAll();
        Auto.Init();
        Auto.Name := 'A';
        Auto.Insert();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        RecRef.Open(Database::"LT OFR Other AutoInc");
        RecRef.FindFirst();
        RecRef.Field(2).Value := 'Z';
        RecRef.Modify();
        RecRef.Close();
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_FlowFieldModify_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Flow: Record "LT OFR Other Flow";
    begin
        Initialize();
        Flow.DeleteAll();
        Flow.Init();
        Flow."No." := 'X';
        Flow.Insert();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Flow.Get('X');
        Flow.Modify();
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_FlowFieldDelete_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Flow: Record "LT OFR Other Flow";
    begin
        Initialize();
        Flow.DeleteAll();
        Flow.Init();
        Flow."No." := 'X';
        Flow.Insert();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Flow.Get('X');
        Flow.Delete();
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_FlowFieldDeleteAll_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Flow: Record "LT OFR Other Flow";
    begin
        Initialize();
        Flow.DeleteAll();
        Flow.Init();
        Flow."No." := 'X';
        Flow.Insert();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Flow.DeleteAll();
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_FlowFieldRecRefModify_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Flow: Record "LT OFR Other Flow";
        RecRef: RecordRef;
    begin
        Initialize();
        Flow.DeleteAll();
        Flow.Init();
        Flow."No." := 'X';
        Flow.Insert();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        RecRef.Open(Database::"LT OFR Other Flow");
        RecRef.FindFirst();
        RecRef.Modify();
        RecRef.Close();
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_WideModifyAllNoRow_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Wide: Record "LT OFR Other Wide";
    begin
        Initialize();
        Wide.DeleteAll();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Wide.ModifyAll(Name, 'Z');
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_WideModifyAllTwoRows_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Wide: Record "LT OFR Other Wide";
    begin
        Initialize();
        Wide.DeleteAll();
        Wide.Init();
        Wide."No." := 'X';
        Wide.Insert();
        Wide.Init();
        Wide."No." := 'Y';
        Wide.Insert();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Wide.ModifyAll(Name, 'Z');
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_WideModifyAllTenRows_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Wide: Record "LT OFR Other Wide";
        i: Integer;
    begin
        Initialize();
        Wide.DeleteAll();
        for i := 0 to 9 do begin
            Wide.Init();
            Wide."No." := 'X' + Format(i);
            Wide.Insert();
        end;
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Wide.ModifyAll(Name, 'Z');
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_WideModifyAllFiltered_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Wide: Record "LT OFR Other Wide";
    begin
        Initialize();
        Wide.DeleteAll();
        Wide.Init();
        Wide."No." := 'X';
        Wide.Insert();
        Wide.Init();
        Wide."No." := 'Y';
        Wide.Insert();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Wide.SetRange("No.", 'X');
        Wide.ModifyAll(Name, 'Z');
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_WideDeleteAllNoRow_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Wide: Record "LT OFR Other Wide";
    begin
        Initialize();
        Wide.DeleteAll();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Wide.DeleteAll();
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_WideDeleteAllTwoRows_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Wide: Record "LT OFR Other Wide";
    begin
        Initialize();
        Wide.DeleteAll();
        Wide.Init();
        Wide."No." := 'X';
        Wide.Insert();
        Wide.Init();
        Wide."No." := 'Y';
        Wide.Insert();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Wide.DeleteAll();
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_WideDeleteAllTenRows_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Wide: Record "LT OFR Other Wide";
        i: Integer;
    begin
        Initialize();
        Wide.DeleteAll();
        for i := 0 to 9 do begin
            Wide.Init();
            Wide."No." := 'X' + Format(i);
            Wide.Insert();
        end;
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Wide.DeleteAll();
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_WideDeleteAllFiltered_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Wide: Record "LT OFR Other Wide";
    begin
        Initialize();
        Wide.DeleteAll();
        Wide.Init();
        Wide."No." := 'X';
        Wide.Insert();
        Wide.Init();
        Wide."No." := 'Y';
        Wide.Insert();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Wide.SetRange("No.", 'X');
        Wide.DeleteAll();
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetHostNo(var H: TestPage "LT OFR Host Field Update"; Value: Text)
    begin
        H.HostNo.SetValue(Value);
    end;

    [Test]
    procedure HostTwoParts_OpenView_PartFirstRow()
    var
        H: TestPage "LT OFR Host Two Parts";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('current', H.Lines.NoCtl.Value());
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOfrCurrent(var H: TestPage "LT OFR Host No Row"; var Value: Text)
    begin
        Value := H.Lines.NoCtl.Value();
    end;

    local procedure ObserveOfrCurrent(Name: Text; var H: TestPage "LT OFR Host No Row")
    var
        Value: Text;
    begin
        ClearLastError();
        if TryOfrCurrent(H, Value) then
            Observer.Observe(Name, Value)
        else
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TryOfrFirst(var H: TestPage "LT OFR Host No Row"; var Found: Boolean)
    begin
        Found := H.Lines.First();
    end;

    // The part's First, its log and the row it shows after it.
    local procedure ObserveOfrFirst(Prefix: Text; var H: TestPage "LT OFR Host No Row")
    var
        Found: Boolean;
    begin
        ClearLastError();
        if TryOfrFirst(H, Found) then
            Observer.Observe(Prefix, Format(Found))
        else
            Observer.ObserveError(Prefix);
        Observer.Observe(Prefix + '_log', TakeLog());
        ObserveOfrCurrent(Prefix + '_current', H);
    end;

    local procedure TakeLog() Taken: Text
    begin
        Taken := Log.Dump();
        Log.Clear();
    end;

    [TryFunction]
    local procedure TryOfrSetFilterRange(var H: TestPage "LT OFR Host No Row")
    begin
        H.Lines.Filter.SetFilter("No.", 'R2..R3');
    end;

    [TryFunction]
    local procedure TryOfrSetFilterOne(var H: TestPage "LT OFR Host No Row")
    begin
        H.Lines.Filter.SetFilter("No.", 'R2');
    end;

    [TryFunction]
    local procedure TryOfrSetCurrentKey(var H: TestPage "LT OFR Host No Row")
    begin
        H.Lines.Filter.SetCurrentKey("No.");
    end;

    [TryFunction]
    local procedure TryOfrDescending(var H: TestPage "LT OFR Host No Row")
    begin
        H.Lines.Filter.Ascending(false);
    end;

    [TryFunction]
    local procedure TryOfrHostFilter(var H: TestPage "LT OFR Host No Row")
    begin
        H.Filter.SetFilter("No.", 'H');
    end;

    // Added by corpus PR 2151 (al-runner issue 10682, PR 10724): the cell HostNoRow_OpenView_PartFirstRow (host 68779 with no row,
    // part 68773, mode FirstRow), then as the first call after the second open: the part's Filter.SetFilter("No.", 'R2..R3'),
    // Filter.SetFilter("No.", 'R2'), Filter.SetCurrentKey("No."), Filter.Ascending(false), or the host's Filter.SetFilter("No.", 'H'),
    // each followed by the part's First; and the part's First alone. Each read of the part and each call runs in a TryFunction (an
    // error is observed with ObserveError). Observed: 'open', 'current', 'call' (ok or its error), 'call_log', 'after', and 'first',
    // 'first_log', 'first_current' for the First. The log is this file's SingleInstance codeunit, so the cells live in this codeunit.

    [Test]
    procedure OfrHostNoRow_OpenView_ThenSetFilterRange()
    var
        H: TestPage "LT OFR Host No Row";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', TakeLog());
        ObserveOfrCurrent('current', H);
        ClearLastError();
        if TryOfrSetFilterRange(H) then
            Observer.Observe('call', 'ok')
        else
            Observer.ObserveError('call');
        Observer.Observe('call_log', TakeLog());
        ObserveOfrCurrent('after', H);
        ObserveOfrFirst('first', H);
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('after', 'R2');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_current', 'R2');
        Observer.Verify();
    end;

    [Test]
    procedure OfrHostNoRow_OpenView_ThenSetFilterOne()
    var
        H: TestPage "LT OFR Host No Row";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', TakeLog());
        ObserveOfrCurrent('current', H);
        ClearLastError();
        if TryOfrSetFilterOne(H) then
            Observer.Observe('call', 'ok')
        else
            Observer.ObserveError('call');
        Observer.Observe('call_log', TakeLog());
        ObserveOfrCurrent('after', H);
        ObserveOfrFirst('first', H);
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R2;N:1=0;');
        Observer.Expect('after', 'R2');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_current', 'R2');
        Observer.Verify();
    end;

    [Test]
    procedure OfrHostNoRow_OpenView_ThenSetCurrentKey()
    var
        H: TestPage "LT OFR Host No Row";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', TakeLog());
        ObserveOfrCurrent('current', H);
        ClearLastError();
        if TryOfrSetCurrentKey(H) then
            Observer.Observe('call', 'ok')
        else
            Observer.ObserveError('call');
        Observer.Observe('call_log', TakeLog());
        ObserveOfrCurrent('after', H);
        ObserveOfrFirst('first', H);
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;');
        Observer.Expect('after', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure OfrHostNoRow_OpenView_ThenDescending()
    var
        H: TestPage "LT OFR Host No Row";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', TakeLog());
        ObserveOfrCurrent('current', H);
        ClearLastError();
        if TryOfrDescending(H) then
            Observer.Observe('call', 'ok')
        else
            Observer.ObserveError('call');
        Observer.Observe('call_log', TakeLog());
        ObserveOfrCurrent('after', H);
        ObserveOfrFirst('first', H);
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', 'F:-=Yes;R:R3;N:1=1;R:R2;N:1=1;R:R1;N:1=0;');
        Observer.Expect('after', 'R3');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_current', 'R3');
        Observer.Verify();
    end;

    [Test]
    procedure OfrHostNoRow_OpenView_ThenHostFilter()
    var
        H: TestPage "LT OFR Host No Row";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', TakeLog());
        ObserveOfrCurrent('current', H);
        ClearLastError();
        if TryOfrHostFilter(H) then
            Observer.Observe('call', 'ok')
        else
            Observer.ObserveError('call');
        Observer.Observe('call_log', TakeLog());
        ObserveOfrCurrent('after', H);
        ObserveOfrFirst('first', H);
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('call', 'ok');
        Observer.Expect('call_log', '');
        Observer.Expect('after', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_current', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure OfrHostNoRow_OpenView_ThenFirst()
    var
        H: TestPage "LT OFR Host No Row";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', TakeLog());
        ObserveOfrCurrent('current', H);
        ObserveOfrFirst('first', H);
        H.Close();
        Observer.Expect('open', 'F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('current', 'R1');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first_log', '');
        Observer.Expect('first_current', 'R1');
        Observer.Verify();
    end;

    // Self-review of al-runner PR 10673 (from corpus PR 2157): on the field host after the reopen, a read of PartUpdate
    // after each write kind with RunTrigger true into 68772 (no code); an Insert into 68776, whose Name is NotBlank; a
    // RecordRef Insert, Delete and DeleteAll of 68772; an Insert(true) into 68777, whose OnInsert inserts a row of the page's
    // table 68770 (stored; the host and part show temporary rows); a ModifyAll and a DeleteAll of 68772 on three and fifty
    // rows; a SetValue of HostNo to '' and to 'ABCDEFGHIJ' (the field's length), through TrySetHostNo; three rounds of
    // Visible of HostNo, the part's Next and Caption of PartUpdate; and an Insert into 68778, a table of 68772's shape under
    // another name. Each observes the log of the step and of the read, and then opens the page once more ('again').

    [Test]
    procedure HostFieldUpdatesPart_Reopen_WideInsertRunTrigger_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Wide: Record "LT OFR Other Wide";
    begin
        Initialize();
        Wide.DeleteAll();
        Wide.Init();
        Wide."No." := 'X';
        Wide.Insert();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Wide.Init();
        Wide."No." := 'Y';
        Wide.Insert(true);
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_WideModifyRunTrigger_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Wide: Record "LT OFR Other Wide";
    begin
        Initialize();
        Wide.DeleteAll();
        Wide.Init();
        Wide."No." := 'X';
        Wide.Insert();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Wide.Get('X');
        Wide.Name := 'Z';
        Wide.Modify(true);
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_WideDeleteRunTrigger_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Wide: Record "LT OFR Other Wide";
    begin
        Initialize();
        Wide.DeleteAll();
        Wide.Init();
        Wide."No." := 'X';
        Wide.Insert();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Wide.Get('X');
        Wide.Delete(true);
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_WideModifyAllRunTrigger_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Wide: Record "LT OFR Other Wide";
    begin
        Initialize();
        Wide.DeleteAll();
        Wide.Init();
        Wide."No." := 'X';
        Wide.Insert();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Wide.ModifyAll(Name, 'Z', true);
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_WideDeleteAllRunTrigger_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Wide: Record "LT OFR Other Wide";
    begin
        Initialize();
        Wide.DeleteAll();
        Wide.Init();
        Wide."No." := 'X';
        Wide.Insert();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Wide.DeleteAll(true);
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_PropsInsert_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Props: Record "LT OFR Other Props";
    begin
        Initialize();
        Props.DeleteAll();
        Props.Init();
        Props."No." := 'X';
        Props.Name := 'N';
        Props.Insert();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Props.Init();
        Props."No." := 'Y';
        Props.Name := 'N';
        Props.Insert();
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_RecRefInsert_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Wide: Record "LT OFR Other Wide";
        RecRef: RecordRef;
    begin
        Initialize();
        Wide.DeleteAll();
        Wide.Init();
        Wide."No." := 'X';
        Wide.Insert();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        RecRef.Open(Database::"LT OFR Other Wide");
        RecRef.Init();
        RecRef.Field(1).Value := 'Y';
        RecRef.Insert();
        RecRef.Close();
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_RecRefDelete_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Wide: Record "LT OFR Other Wide";
        RecRef: RecordRef;
    begin
        Initialize();
        Wide.DeleteAll();
        Wide.Init();
        Wide."No." := 'X';
        Wide.Insert();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        RecRef.Open(Database::"LT OFR Other Wide");
        RecRef.FindFirst();
        RecRef.Delete();
        RecRef.Close();
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_RecRefDeleteAll_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Wide: Record "LT OFR Other Wide";
        RecRef: RecordRef;
    begin
        Initialize();
        Wide.DeleteAll();
        Wide.Init();
        Wide."No." := 'X';
        Wide.Insert();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        RecRef.Open(Database::"LT OFR Other Wide");
        RecRef.DeleteAll();
        RecRef.Close();
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_TriggerRowInsert_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        TRow: Record "LT OFR Other Row Trigger";
        Row: Record "LT OFR Row";
    begin
        Initialize();
        TRow.DeleteAll();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        TRow.Init();
        TRow."No." := 'Y';
        TRow.Insert(true);
        Observer.Observe('stored', Format(Row.Get('T')));
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('stored', 'Yes');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_WideModifyAllThreeRows_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Wide: Record "LT OFR Other Wide";
        i: Integer;
    begin
        Initialize();
        Wide.DeleteAll();
        for i := 0 to 2 do begin
            Wide.Init();
            Wide."No." := 'X' + Format(i);
            Wide.Insert();
        end;
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Wide.ModifyAll(Name, 'Z');
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_WideModifyAllFiftyRows_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Wide: Record "LT OFR Other Wide";
        i: Integer;
    begin
        Initialize();
        Wide.DeleteAll();
        for i := 0 to 49 do begin
            Wide.Init();
            Wide."No." := 'X' + Format(i);
            Wide.Insert();
        end;
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Wide.ModifyAll(Name, 'Z');
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_WideDeleteAllThreeRows_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Wide: Record "LT OFR Other Wide";
        i: Integer;
    begin
        Initialize();
        Wide.DeleteAll();
        for i := 0 to 2 do begin
            Wide.Init();
            Wide."No." := 'X' + Format(i);
            Wide.Insert();
        end;
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Wide.DeleteAll();
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_WideDeleteAllFiftyRows_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Wide: Record "LT OFR Other Wide";
        i: Integer;
    begin
        Initialize();
        Wide.DeleteAll();
        for i := 0 to 49 do begin
            Wide.Init();
            Wide."No." := 'X' + Format(i);
            Wide.Insert();
        end;
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Wide.DeleteAll();
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_HostSetValueEmpty_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('set', Format(TrySetHostNo(H, '')));
        Observer.ObserveError('set');
        Observer.Observe('host', H.HostNo.Value());
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('set', 'Yes');
        Observer.Expect('set|text', '');
        Observer.Expect('set|code', '');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_HostSetValueMaxLength_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('set', Format(TrySetHostNo(H, 'ABCDEFGHIJ')));
        Observer.ObserveError('set');
        Observer.Observe('host', H.HostNo.Value());
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('set', 'Yes');
        Observer.Expect('set|text', '');
        Observer.Expect('set|code', '');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_ThreeRounds_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        i: Integer;
    begin
        Initialize();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        for i := 1 to 3 do begin
            Observer.Observe('visible ' + Format(i), Format(H.HostNo.Visible()));
            Observer.Observe('next ' + Format(i), Format(H.Lines.Next()));
            Observer.Observe('caption ' + Format(i), H.PartUpdate.Caption());
        end;
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('visible 1', 'Yes');
        Observer.Expect('next 1', 'Yes');
        Observer.Expect('caption 1', 'Part Update');
        Observer.Expect('visible 2', 'Yes');
        Observer.Expect('next 2', 'Yes');
        Observer.Expect('caption 2', 'Part Update');
        Observer.Expect('visible 3', 'Yes');
        Observer.Expect('next 3', 'No');
        Observer.Expect('caption 3', 'Part Update');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R3');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_WideTwoInsert_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        WideTwo: Record "LT OFR Other Wide Two";
    begin
        Initialize();
        WideTwo.DeleteAll();
        WideTwo.Init();
        WideTwo."No." := 'X';
        WideTwo.Insert();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        WideTwo.Init();
        WideTwo."No." := 'Y';
        WideTwo.Insert();
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    // Review round 7 of al-runner PR 10673 (HIGH 2 and HIGH 3), on the field host after the reopen: a read of PartUpdate
    // after a ModifyAll of Name and a DeleteAll of the page's table 68770 and of the AutoIncrement table 68774, and a
    // DeleteAll of 68771 and of the FlowField table 68775, each on no row, one row, two rows and ten rows, on one row of two
    // through a filter, and on one row of two marked (MarkedOnly); a ModifyAll and a DeleteAll of 68772 on one marked row of
    // two; and a ModifyAll of 68772's primary key field on two rows, which fails (asserterror), alone and after an Insert
    // into 68771 in the same gap. Each observes the rows left ('rows'), the log of the step and of the read, and then opens
    // the page once more ('again').

    [Test]
    procedure HostFieldUpdatesPart_Reopen_PageTableModifyAllNoRow_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Row: Record "LT OFR Row";
        i: Integer;
    begin
        Initialize();
        Row.DeleteAll();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Row.ModifyAll(Name, 'Z');
        Observer.Observe('step', Log.Dump());
        Row.Reset();
        Observer.Observe('rows', Format(Row.Count()));
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('rows', '0');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_PageTableModifyAllOneRow_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Row: Record "LT OFR Row";
        i: Integer;
    begin
        Initialize();
        Row.DeleteAll();
        for i := 0 to 0 do begin
            Row.Init();
            Row."No." := 'X' + Format(i);
            Row.Insert();
        end;
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Row.ModifyAll(Name, 'Z');
        Observer.Observe('step', Log.Dump());
        Row.Reset();
        Observer.Observe('rows', Format(Row.Count()));
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('rows', '1');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_PageTableModifyAllTwoRows_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Row: Record "LT OFR Row";
        i: Integer;
    begin
        Initialize();
        Row.DeleteAll();
        for i := 0 to 1 do begin
            Row.Init();
            Row."No." := 'X' + Format(i);
            Row.Insert();
        end;
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Row.ModifyAll(Name, 'Z');
        Observer.Observe('step', Log.Dump());
        Row.Reset();
        Observer.Observe('rows', Format(Row.Count()));
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('rows', '2');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_PageTableModifyAllTenRows_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Row: Record "LT OFR Row";
        i: Integer;
    begin
        Initialize();
        Row.DeleteAll();
        for i := 0 to 9 do begin
            Row.Init();
            Row."No." := 'X' + Format(i);
            Row.Insert();
        end;
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Row.ModifyAll(Name, 'Z');
        Observer.Observe('step', Log.Dump());
        Row.Reset();
        Observer.Observe('rows', Format(Row.Count()));
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('rows', '10');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_PageTableModifyAllFiltered_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Row: Record "LT OFR Row";
        i: Integer;
    begin
        Initialize();
        Row.DeleteAll();
        for i := 0 to 1 do begin
            Row.Init();
            Row."No." := 'X' + Format(i);
            Row.Insert();
        end;
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Row.SetRange("No.", 'X0');
        Row.ModifyAll(Name, 'Z');
        Observer.Observe('step', Log.Dump());
        Row.Reset();
        Observer.Observe('rows', Format(Row.Count()));
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('rows', '2');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_PageTableModifyAllMarked_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Row: Record "LT OFR Row";
        i: Integer;
    begin
        Initialize();
        Row.DeleteAll();
        for i := 0 to 1 do begin
            Row.Init();
            Row."No." := 'X' + Format(i);
            Row.Insert();
        end;
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Row.SetRange("No.", 'X0');
        Row.FindFirst();
        Row.Mark(true);
        Row.SetRange("No.");
        Row.MarkedOnly(true);
        Row.ModifyAll(Name, 'Z');
        Observer.Observe('step', Log.Dump());
        Row.Reset();
        Observer.Observe('rows', Format(Row.Count()));
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('rows', '2');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_PageTableDeleteAllNoRow_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Row: Record "LT OFR Row";
        i: Integer;
    begin
        Initialize();
        Row.DeleteAll();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Row.DeleteAll();
        Observer.Observe('step', Log.Dump());
        Row.Reset();
        Observer.Observe('rows', Format(Row.Count()));
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('rows', '0');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_PageTableDeleteAllOneRow_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Row: Record "LT OFR Row";
        i: Integer;
    begin
        Initialize();
        Row.DeleteAll();
        for i := 0 to 0 do begin
            Row.Init();
            Row."No." := 'X' + Format(i);
            Row.Insert();
        end;
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Row.DeleteAll();
        Observer.Observe('step', Log.Dump());
        Row.Reset();
        Observer.Observe('rows', Format(Row.Count()));
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('rows', '0');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_PageTableDeleteAllTwoRows_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Row: Record "LT OFR Row";
        i: Integer;
    begin
        Initialize();
        Row.DeleteAll();
        for i := 0 to 1 do begin
            Row.Init();
            Row."No." := 'X' + Format(i);
            Row.Insert();
        end;
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Row.DeleteAll();
        Observer.Observe('step', Log.Dump());
        Row.Reset();
        Observer.Observe('rows', Format(Row.Count()));
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('rows', '0');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_PageTableDeleteAllTenRows_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Row: Record "LT OFR Row";
        i: Integer;
    begin
        Initialize();
        Row.DeleteAll();
        for i := 0 to 9 do begin
            Row.Init();
            Row."No." := 'X' + Format(i);
            Row.Insert();
        end;
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Row.DeleteAll();
        Observer.Observe('step', Log.Dump());
        Row.Reset();
        Observer.Observe('rows', Format(Row.Count()));
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('rows', '0');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_PageTableDeleteAllFiltered_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Row: Record "LT OFR Row";
        i: Integer;
    begin
        Initialize();
        Row.DeleteAll();
        for i := 0 to 1 do begin
            Row.Init();
            Row."No." := 'X' + Format(i);
            Row.Insert();
        end;
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Row.SetRange("No.", 'X0');
        Row.DeleteAll();
        Observer.Observe('step', Log.Dump());
        Row.Reset();
        Observer.Observe('rows', Format(Row.Count()));
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('rows', '1');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_PageTableDeleteAllMarked_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Row: Record "LT OFR Row";
        i: Integer;
    begin
        Initialize();
        Row.DeleteAll();
        for i := 0 to 1 do begin
            Row.Init();
            Row."No." := 'X' + Format(i);
            Row.Insert();
        end;
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Row.SetRange("No.", 'X0');
        Row.FindFirst();
        Row.Mark(true);
        Row.SetRange("No.");
        Row.MarkedOnly(true);
        Row.DeleteAll();
        Observer.Observe('step', Log.Dump());
        Row.Reset();
        Observer.Observe('rows', Format(Row.Count()));
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('rows', '1');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_AutoIncModifyAllNoRow_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Auto: Record "LT OFR Other AutoInc";
        i: Integer;
    begin
        Initialize();
        Auto.DeleteAll();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Auto.ModifyAll(Name, 'Z');
        Observer.Observe('step', Log.Dump());
        Auto.Reset();
        Observer.Observe('rows', Format(Auto.Count()));
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('rows', '0');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_AutoIncModifyAllOneRow_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Auto: Record "LT OFR Other AutoInc";
        i: Integer;
    begin
        Initialize();
        Auto.DeleteAll();
        for i := 0 to 0 do begin
            Auto.Init();
            // Init keeps the key: 0 lets AutoIncrement give each row its own Entry No.
            Auto."Entry No." := 0;
            Auto.Name := 'X' + Format(i);
            Auto.Insert();
        end;
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Auto.ModifyAll(Name, 'Z');
        Observer.Observe('step', Log.Dump());
        Auto.Reset();
        Observer.Observe('rows', Format(Auto.Count()));
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('rows', '1');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_AutoIncModifyAllTwoRows_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Auto: Record "LT OFR Other AutoInc";
        i: Integer;
    begin
        Initialize();
        Auto.DeleteAll();
        for i := 0 to 1 do begin
            Auto.Init();
            // Init keeps the key: 0 lets AutoIncrement give each row its own Entry No.
            Auto."Entry No." := 0;
            Auto.Name := 'X' + Format(i);
            Auto.Insert();
        end;
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Auto.ModifyAll(Name, 'Z');
        Observer.Observe('step', Log.Dump());
        Auto.Reset();
        Observer.Observe('rows', Format(Auto.Count()));
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('rows', '2');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_AutoIncModifyAllTenRows_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Auto: Record "LT OFR Other AutoInc";
        i: Integer;
    begin
        Initialize();
        Auto.DeleteAll();
        for i := 0 to 9 do begin
            Auto.Init();
            // Init keeps the key: 0 lets AutoIncrement give each row its own Entry No.
            Auto."Entry No." := 0;
            Auto.Name := 'X' + Format(i);
            Auto.Insert();
        end;
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Auto.ModifyAll(Name, 'Z');
        Observer.Observe('step', Log.Dump());
        Auto.Reset();
        Observer.Observe('rows', Format(Auto.Count()));
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('rows', '10');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_AutoIncModifyAllFiltered_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Auto: Record "LT OFR Other AutoInc";
        i: Integer;
    begin
        Initialize();
        Auto.DeleteAll();
        for i := 0 to 1 do begin
            Auto.Init();
            // Init keeps the key: 0 lets AutoIncrement give each row its own Entry No.
            Auto."Entry No." := 0;
            Auto.Name := 'X' + Format(i);
            Auto.Insert();
        end;
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Auto.SetRange(Name, 'X0');
        Auto.ModifyAll(Name, 'Z');
        Observer.Observe('step', Log.Dump());
        Auto.Reset();
        Observer.Observe('rows', Format(Auto.Count()));
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('rows', '2');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_AutoIncModifyAllMarked_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Auto: Record "LT OFR Other AutoInc";
        i: Integer;
    begin
        Initialize();
        Auto.DeleteAll();
        for i := 0 to 1 do begin
            Auto.Init();
            // Init keeps the key: 0 lets AutoIncrement give each row its own Entry No.
            Auto."Entry No." := 0;
            Auto.Name := 'X' + Format(i);
            Auto.Insert();
        end;
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Auto.SetRange(Name, 'X0');
        Auto.FindFirst();
        Auto.Mark(true);
        Auto.SetRange(Name);
        Auto.MarkedOnly(true);
        Auto.ModifyAll(Name, 'Z');
        Observer.Observe('step', Log.Dump());
        Auto.Reset();
        Observer.Observe('rows', Format(Auto.Count()));
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('rows', '2');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_AutoIncDeleteAllNoRow_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Auto: Record "LT OFR Other AutoInc";
        i: Integer;
    begin
        Initialize();
        Auto.DeleteAll();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Auto.DeleteAll();
        Observer.Observe('step', Log.Dump());
        Auto.Reset();
        Observer.Observe('rows', Format(Auto.Count()));
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('rows', '0');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_AutoIncDeleteAllOneRow_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Auto: Record "LT OFR Other AutoInc";
        i: Integer;
    begin
        Initialize();
        Auto.DeleteAll();
        for i := 0 to 0 do begin
            Auto.Init();
            // Init keeps the key: 0 lets AutoIncrement give each row its own Entry No.
            Auto."Entry No." := 0;
            Auto.Name := 'X' + Format(i);
            Auto.Insert();
        end;
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Auto.DeleteAll();
        Observer.Observe('step', Log.Dump());
        Auto.Reset();
        Observer.Observe('rows', Format(Auto.Count()));
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('rows', '0');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_AutoIncDeleteAllTwoRows_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Auto: Record "LT OFR Other AutoInc";
        i: Integer;
    begin
        Initialize();
        Auto.DeleteAll();
        for i := 0 to 1 do begin
            Auto.Init();
            // Init keeps the key: 0 lets AutoIncrement give each row its own Entry No.
            Auto."Entry No." := 0;
            Auto.Name := 'X' + Format(i);
            Auto.Insert();
        end;
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Auto.DeleteAll();
        Observer.Observe('step', Log.Dump());
        Auto.Reset();
        Observer.Observe('rows', Format(Auto.Count()));
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('rows', '0');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_AutoIncDeleteAllTenRows_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Auto: Record "LT OFR Other AutoInc";
        i: Integer;
    begin
        Initialize();
        Auto.DeleteAll();
        for i := 0 to 9 do begin
            Auto.Init();
            // Init keeps the key: 0 lets AutoIncrement give each row its own Entry No.
            Auto."Entry No." := 0;
            Auto.Name := 'X' + Format(i);
            Auto.Insert();
        end;
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Auto.DeleteAll();
        Observer.Observe('step', Log.Dump());
        Auto.Reset();
        Observer.Observe('rows', Format(Auto.Count()));
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('rows', '0');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_AutoIncDeleteAllFiltered_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Auto: Record "LT OFR Other AutoInc";
        i: Integer;
    begin
        Initialize();
        Auto.DeleteAll();
        for i := 0 to 1 do begin
            Auto.Init();
            // Init keeps the key: 0 lets AutoIncrement give each row its own Entry No.
            Auto."Entry No." := 0;
            Auto.Name := 'X' + Format(i);
            Auto.Insert();
        end;
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Auto.SetRange(Name, 'X0');
        Auto.DeleteAll();
        Observer.Observe('step', Log.Dump());
        Auto.Reset();
        Observer.Observe('rows', Format(Auto.Count()));
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('rows', '1');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_AutoIncDeleteAllMarked_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Auto: Record "LT OFR Other AutoInc";
        i: Integer;
    begin
        Initialize();
        Auto.DeleteAll();
        for i := 0 to 1 do begin
            Auto.Init();
            // Init keeps the key: 0 lets AutoIncrement give each row its own Entry No.
            Auto."Entry No." := 0;
            Auto.Name := 'X' + Format(i);
            Auto.Insert();
        end;
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Auto.SetRange(Name, 'X0');
        Auto.FindFirst();
        Auto.Mark(true);
        Auto.SetRange(Name);
        Auto.MarkedOnly(true);
        Auto.DeleteAll();
        Observer.Observe('step', Log.Dump());
        Auto.Reset();
        Observer.Observe('rows', Format(Auto.Count()));
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('rows', '1');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_OtherDeleteAllNoRow_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Other: Record "LT OFR Other";
        i: Integer;
    begin
        Initialize();
        Other.DeleteAll();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Other.DeleteAll();
        Observer.Observe('step', Log.Dump());
        Other.Reset();
        Observer.Observe('rows', Format(Other.Count()));
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('rows', '0');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_OtherDeleteAllOneRow_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Other: Record "LT OFR Other";
        i: Integer;
    begin
        Initialize();
        Other.DeleteAll();
        for i := 0 to 0 do begin
            Other.Init();
            Other."No." := 'X' + Format(i);
            Other.Insert();
        end;
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Other.DeleteAll();
        Observer.Observe('step', Log.Dump());
        Other.Reset();
        Observer.Observe('rows', Format(Other.Count()));
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('rows', '0');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_OtherDeleteAllTwoRows_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Other: Record "LT OFR Other";
        i: Integer;
    begin
        Initialize();
        Other.DeleteAll();
        for i := 0 to 1 do begin
            Other.Init();
            Other."No." := 'X' + Format(i);
            Other.Insert();
        end;
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Other.DeleteAll();
        Observer.Observe('step', Log.Dump());
        Other.Reset();
        Observer.Observe('rows', Format(Other.Count()));
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('rows', '0');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_OtherDeleteAllTenRows_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Other: Record "LT OFR Other";
        i: Integer;
    begin
        Initialize();
        Other.DeleteAll();
        for i := 0 to 9 do begin
            Other.Init();
            Other."No." := 'X' + Format(i);
            Other.Insert();
        end;
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Other.DeleteAll();
        Observer.Observe('step', Log.Dump());
        Other.Reset();
        Observer.Observe('rows', Format(Other.Count()));
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('rows', '0');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_OtherDeleteAllFiltered_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Other: Record "LT OFR Other";
        i: Integer;
    begin
        Initialize();
        Other.DeleteAll();
        for i := 0 to 1 do begin
            Other.Init();
            Other."No." := 'X' + Format(i);
            Other.Insert();
        end;
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Other.SetRange("No.", 'X0');
        Other.DeleteAll();
        Observer.Observe('step', Log.Dump());
        Other.Reset();
        Observer.Observe('rows', Format(Other.Count()));
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('rows', '1');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_OtherDeleteAllMarked_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Other: Record "LT OFR Other";
        i: Integer;
    begin
        Initialize();
        Other.DeleteAll();
        for i := 0 to 1 do begin
            Other.Init();
            Other."No." := 'X' + Format(i);
            Other.Insert();
        end;
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Other.SetRange("No.", 'X0');
        Other.FindFirst();
        Other.Mark(true);
        Other.SetRange("No.");
        Other.MarkedOnly(true);
        Other.DeleteAll();
        Observer.Observe('step', Log.Dump());
        Other.Reset();
        Observer.Observe('rows', Format(Other.Count()));
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('rows', '1');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_FlowFieldDeleteAllNoRow_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Flow: Record "LT OFR Other Flow";
        i: Integer;
    begin
        Initialize();
        Flow.DeleteAll();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Flow.DeleteAll();
        Observer.Observe('step', Log.Dump());
        Flow.Reset();
        Observer.Observe('rows', Format(Flow.Count()));
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('rows', '0');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_FlowFieldDeleteAllOneRow_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Flow: Record "LT OFR Other Flow";
        i: Integer;
    begin
        Initialize();
        Flow.DeleteAll();
        for i := 0 to 0 do begin
            Flow.Init();
            Flow."No." := 'X' + Format(i);
            Flow.Insert();
        end;
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Flow.DeleteAll();
        Observer.Observe('step', Log.Dump());
        Flow.Reset();
        Observer.Observe('rows', Format(Flow.Count()));
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('rows', '0');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_FlowFieldDeleteAllTwoRows_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Flow: Record "LT OFR Other Flow";
        i: Integer;
    begin
        Initialize();
        Flow.DeleteAll();
        for i := 0 to 1 do begin
            Flow.Init();
            Flow."No." := 'X' + Format(i);
            Flow.Insert();
        end;
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Flow.DeleteAll();
        Observer.Observe('step', Log.Dump());
        Flow.Reset();
        Observer.Observe('rows', Format(Flow.Count()));
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('rows', '0');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_FlowFieldDeleteAllTenRows_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Flow: Record "LT OFR Other Flow";
        i: Integer;
    begin
        Initialize();
        Flow.DeleteAll();
        for i := 0 to 9 do begin
            Flow.Init();
            Flow."No." := 'X' + Format(i);
            Flow.Insert();
        end;
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Flow.DeleteAll();
        Observer.Observe('step', Log.Dump());
        Flow.Reset();
        Observer.Observe('rows', Format(Flow.Count()));
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('rows', '0');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_FlowFieldDeleteAllFiltered_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Flow: Record "LT OFR Other Flow";
        i: Integer;
    begin
        Initialize();
        Flow.DeleteAll();
        for i := 0 to 1 do begin
            Flow.Init();
            Flow."No." := 'X' + Format(i);
            Flow.Insert();
        end;
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Flow.SetRange("No.", 'X0');
        Flow.DeleteAll();
        Observer.Observe('step', Log.Dump());
        Flow.Reset();
        Observer.Observe('rows', Format(Flow.Count()));
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('rows', '1');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_FlowFieldDeleteAllMarked_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Flow: Record "LT OFR Other Flow";
        i: Integer;
    begin
        Initialize();
        Flow.DeleteAll();
        for i := 0 to 1 do begin
            Flow.Init();
            Flow."No." := 'X' + Format(i);
            Flow.Insert();
        end;
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Flow.SetRange("No.", 'X0');
        Flow.FindFirst();
        Flow.Mark(true);
        Flow.SetRange("No.");
        Flow.MarkedOnly(true);
        Flow.DeleteAll();
        Observer.Observe('step', Log.Dump());
        Flow.Reset();
        Observer.Observe('rows', Format(Flow.Count()));
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('rows', '1');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_WideModifyAllMarked_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Wide: Record "LT OFR Other Wide";
        i: Integer;
    begin
        Initialize();
        Wide.DeleteAll();
        for i := 0 to 1 do begin
            Wide.Init();
            Wide."No." := 'X' + Format(i);
            Wide.Insert();
        end;
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Wide.SetRange("No.", 'X0');
        Wide.FindFirst();
        Wide.Mark(true);
        Wide.SetRange("No.");
        Wide.MarkedOnly(true);
        Wide.ModifyAll(Name, 'Z');
        Observer.Observe('step', Log.Dump());
        Wide.Reset();
        Observer.Observe('rows', Format(Wide.Count()));
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('rows', '2');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_WideDeleteAllMarked_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Wide: Record "LT OFR Other Wide";
        i: Integer;
    begin
        Initialize();
        Wide.DeleteAll();
        for i := 0 to 1 do begin
            Wide.Init();
            Wide."No." := 'X' + Format(i);
            Wide.Insert();
        end;
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Wide.SetRange("No.", 'X0');
        Wide.FindFirst();
        Wide.Mark(true);
        Wide.SetRange("No.");
        Wide.MarkedOnly(true);
        Wide.DeleteAll();
        Observer.Observe('step', Log.Dump());
        Wide.Reset();
        Observer.Observe('rows', Format(Wide.Count()));
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('step', '');
        Observer.Expect('rows', '1');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_WideModifyAllKeyFails_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Wide: Record "LT OFR Other Wide";
        i: Integer;
    begin
        Initialize();
        Wide.DeleteAll();
        for i := 0 to 1 do begin
            Wide.Init();
            Wide."No." := 'X' + Format(i);
            Wide.Insert();
        end;
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        // The rows left after the asserterror are not observed: under the codeunit isolation it takes the database back to
        // the codeunit's start, so they depend on the tests before this one.
        asserterror Wide.ModifyAll("No.", 'Z');
        Observer.ObserveError('modifyall');
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('modifyall|text', 'The MODIFYALL function cannot be used on the No. field in the LT OFR Other Wide table because it is part of the primary key.');
        Observer.Expect('modifyall|code', 'DB:Ok');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;

    [Test]
    procedure HostFieldUpdatesPart_Reopen_OtherInsertWideModifyAllKeyFails_FieldRead()
    var
        H: TestPage "LT OFR Host Field Update";
        Wide: Record "LT OFR Other Wide";
        Other: Record "LT OFR Other";
        i: Integer;
    begin
        Initialize();
        Wide.DeleteAll();
        for i := 0 to 1 do begin
            Wide.Init();
            Wide."No." := 'X' + Format(i);
            Wide.Insert();
        end;
        Other.DeleteAll();
        Log.SetMode(Mode::FirstRow);
        H.OpenView();
        Observer.Observe('first', Log.Dump());
        H.Close();
        Log.SetMode(Mode::FirstRow);
        Log.Clear();
        H.OpenView();
        Observer.Observe('open', Log.Dump());
        Log.Clear();
        Observer.Observe('host', H.HostNo.Value());
        Other.Init();
        Other."No." := 'Y';
        Other.Insert();
        // The rows left after the asserterror are not observed: under the codeunit isolation it takes the database back to
        // the codeunit's start, so they depend on the tests before this one.
        asserterror Wide.ModifyAll("No.", 'Z');
        Observer.ObserveError('modifyall');
        Observer.Observe('step', Log.Dump());
        Log.Clear();
        Observer.Observe('value 1', H.PartUpdate.Value());
        Observer.Observe('read 1', Log.Dump());
        Observer.Observe('current 1', H.Lines.NoCtl.Value());
        H.Close();
        Log.Clear();
        H.OpenView();
        Observer.Observe('again', Log.Dump());
        H.Close();
        Observer.Expect('first', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('open', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Expect('host', 'H');
        Observer.Expect('modifyall|text', 'The MODIFYALL function cannot be used on the No. field in the LT OFR Other Wide table because it is part of the primary key.');
        Observer.Expect('modifyall|code', 'DB:Ok');
        Observer.Expect('step', '');
        Observer.Expect('value 1', 'U');
        Observer.Expect('read 1', '');
        Observer.Expect('current 1', 'R1');
        Observer.Expect('again', 'P:Update;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;F:=>=Yes;R:R1;N:1=1;R:R2;N:1=1;R:R3;N:1=0;R:R1;N:-1=0;');
        Observer.Verify();
    end;
}
