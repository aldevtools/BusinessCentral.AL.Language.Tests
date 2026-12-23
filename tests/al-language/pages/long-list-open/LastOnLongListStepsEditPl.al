// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-last-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-gotokey-method
// Scope: in-scope (Cloud). TestPage.
// local object: the step after TestPage.Last() on page "LAL Edit Pl" and the row count of the list decide the answer, the current row and the calls
// Fixtures used: Probe Observer (codeunit 69160); own objects of the LAL after-last matrix file (table 53687, log codeunit 53641, list pages);
//   log codeunit 53670 of this group of files
// Probe (al-runtime-rs issue 6924). Each test opens the page (OpenEdit, 20 and 41 rows), calls Last() and then the steps in its name:
//   None (no further step), Last, Prev, Next, First, E (Editable()), GkFirst, GkMid and GkLast (GoToKey to row 1, row N div 2, row N), GrMid
//   (GoToRecord to row N div 2), FindFirstMiss, FindNextMiss and FindPrevMiss (FindFirstField, FindNextField and FindPreviousField of Id with the
//   text of N div 2; a text matches no row of the Integer field, so these measure a search without a match).
//   The observation 'cell' is, per call: the call, its answer, the current row (@) and the log of the calls the page made
//   (R OnAfterGetRecord, C OnAfterGetCurrRecord, F column function, P and Q part triggers, F(..) and N(..) find triggers), with the entry count in front.
//   A block that repeats with every row number one higher is written once as {block}xTIMES. The log of the first Last() is kept only in the None tests.
// The table of what these cells pin is at the top of LastOnLongListStepsPlain.al.
// Cells asserted elsewhere and not repeated here: see LastOnLongListStepsAfterLast.al and LastOnLongListAfterLastMatrix.al in this folder.
// Not measured: more than 61 rows, a search that finds a row, a page without OnAfterGetCurrRecord or without row triggers, a second key, sorting,
//   filters, OnNewRecord, steps after a table write, an editable list with a part, routes other than OpenView and OpenEdit.
// Result: measured on BC 28.5; 27.5 and 29.0 are measured by the CI run of these files.
// CLAIM: After Last() on a list, a further step reads only what the step itself needs: a second Last() and Next() read no row of a read-only list, Previous() and First() read their destination row, GoToKey, GoToRecord and a search without a match walk row by row.
// BC versions: 27, 28, 29

codeunit 53666 "LAL Steps EditPl"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LAL Log";
        Observer: Codeunit "Probe Observer";
        Shape: Codeunit "LAL Log Shape";
        Rows: Integer;

    [Test]
    procedure EditPl_20Rows_Edit_None()
    var
        P: TestPage "LAL Edit Pl";
    begin
        Initialize(20);
        P.OpenEdit();
        Log.Take();
        Observer.Observe('cell', Ops_EditPl(P, 'L'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 4:C0;R20;R20;C20');
        Observer.Verify();
    end;

    [Test]
    procedure EditPl_20Rows_Edit_Last()
    var
        P: TestPage "LAL Edit Pl";
    begin
        Initialize(20);
        P.OpenEdit();
        Log.Take();
        Observer.Observe('cell', Ops_EditPl(P, 'L,L'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | L Yes @20 5:C0;C0;R20;R20;C20');
        Observer.Verify();
    end;

    [Test]
    procedure EditPl_20Rows_Edit_Prev()
    var
        P: TestPage "LAL Edit Pl";
    begin
        Initialize(20);
        P.OpenEdit();
        Log.Take();
        Observer.Observe('cell', Ops_EditPl(P, 'L,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | P Yes @19 3:R19;R19;C19');
        Observer.Verify();
    end;

    [Test]
    procedure EditPl_20Rows_Edit_Next()
    var
        P: TestPage "LAL Edit Pl";
    begin
        Initialize(20);
        P.OpenEdit();
        Log.Take();
        Observer.Observe('cell', Ops_EditPl(P, 'L,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | N Yes @0 1:C0');
        Observer.Verify();
    end;

    [Test]
    procedure EditPl_20Rows_Edit_First()
    var
        P: TestPage "LAL Edit Pl";
    begin
        Initialize(20);
        P.OpenEdit();
        Log.Take();
        Observer.Observe('cell', Ops_EditPl(P, 'L,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | F Yes @1 3:R1;R1;C1');
        Observer.Verify();
    end;

    [Test]
    procedure EditPl_20Rows_Edit_GkFirst()
    var
        P: TestPage "LAL Edit Pl";
    begin
        Initialize(20);
        P.OpenEdit();
        Log.Take();
        Observer.Observe('cell', Ops_EditPl(P, 'L,Gk1'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | Gk1 Yes @1 3:R1;R1;C1');
        Observer.Verify();
    end;

    [Test]
    procedure EditPl_20Rows_Edit_GkMid()
    var
        P: TestPage "LAL Edit Pl";
    begin
        Initialize(20);
        P.OpenEdit();
        Log.Take();
        Observer.Observe('cell', Ops_EditPl(P, 'L,GkM'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | GkM Yes @10 30:{R1;R1;C1}x10');
        Observer.Verify();
    end;

    [Test]
    procedure EditPl_20Rows_Edit_GkLast()
    var
        P: TestPage "LAL Edit Pl";
    begin
        Initialize(20);
        P.OpenEdit();
        Log.Take();
        Observer.Observe('cell', Ops_EditPl(P, 'L,GkN'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | GkN Yes @20 60:{R1;R1;C1}x20');
        Observer.Verify();
    end;

    [Test]
    procedure EditPl_20Rows_Edit_GrMid()
    var
        P: TestPage "LAL Edit Pl";
    begin
        Initialize(20);
        P.OpenEdit();
        Log.Take();
        Observer.Observe('cell', Ops_EditPl(P, 'L,GrM'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | GrM Yes @10 30:{R1;R1;C1}x10');
        Observer.Verify();
    end;

    [Test]
    procedure EditPl_20Rows_Edit_FindFirstMiss()
    var
        P: TestPage "LAL Edit Pl";
    begin
        Initialize(20);
        P.OpenEdit();
        Log.Take();
        Observer.Observe('cell', Ops_EditPl(P, 'L,Ff'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | Ff No @20 64:{R1;R1;C1}x20;C0;R20;R20;C20');
        Observer.Verify();
    end;

    [Test]
    procedure EditPl_20Rows_Edit_FindNextMiss()
    var
        P: TestPage "LAL Edit Pl";
    begin
        Initialize(20);
        P.OpenEdit();
        Log.Take();
        Observer.Observe('cell', Ops_EditPl(P, 'L,Fn'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | Fn No @20 4:C0;R20;R20;C20');
        Observer.Verify();
    end;

    [Test]
    procedure EditPl_20Rows_Edit_FindPrevMiss()
    var
        P: TestPage "LAL Edit Pl";
    begin
        Initialize(20);
        P.OpenEdit();
        Log.Take();
        Observer.Observe('cell', Ops_EditPl(P, 'L,Fp'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | Fp No @20 60:R19;R19;C19;R18;R18;C18;R17;R17;C17;R16;R16;C16;R15;R15;C15;R14;R14;C14;R13;R13;C13;R12;R12;C12;R11;R11;C11;R10;R10;C10;R9;R9;C9;R8;R8;C8;R7;R7;C7;R6;R6;C6;R5;R5;C5;R4;R4;C4;R3;R3;C3;R2;R2;C2;R1;R1;C1;R20;R20;C20');
        Observer.Verify();
    end;

    [Test]
    procedure EditPl_20Rows_Edit_E_Prev()
    var
        P: TestPage "LAL Edit Pl";
    begin
        Initialize(20);
        P.OpenEdit();
        Log.Take();
        Observer.Observe('cell', Ops_EditPl(P, 'L,E,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | E Yes @20 0: | P Yes @19 3:R19;R19;C19');
        Observer.Verify();
    end;

    [Test]
    procedure EditPl_20Rows_Edit_E_Next()
    var
        P: TestPage "LAL Edit Pl";
    begin
        Initialize(20);
        P.OpenEdit();
        Log.Take();
        Observer.Observe('cell', Ops_EditPl(P, 'L,E,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | E Yes @20 0: | N Yes @0 1:C0');
        Observer.Verify();
    end;

    [Test]
    procedure EditPl_20Rows_Edit_E_First()
    var
        P: TestPage "LAL Edit Pl";
    begin
        Initialize(20);
        P.OpenEdit();
        Log.Take();
        Observer.Observe('cell', Ops_EditPl(P, 'L,E,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | E Yes @20 0: | F Yes @1 3:R1;R1;C1');
        Observer.Verify();
    end;

    [Test]
    procedure EditPl_20Rows_Edit_GkMid_Prev()
    var
        P: TestPage "LAL Edit Pl";
    begin
        Initialize(20);
        P.OpenEdit();
        Log.Take();
        Observer.Observe('cell', Ops_EditPl(P, 'L,GkM,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | GkM Yes @10 30:{R1;R1;C1}x10 | P Yes @9 3:R9;R9;C9');
        Observer.Verify();
    end;

    [Test]
    procedure EditPl_20Rows_Edit_GkMid_Next()
    var
        P: TestPage "LAL Edit Pl";
    begin
        Initialize(20);
        P.OpenEdit();
        Log.Take();
        Observer.Observe('cell', Ops_EditPl(P, 'L,GkM,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | GkM Yes @10 30:{R1;R1;C1}x10 | N Yes @11 3:R11;R11;C11');
        Observer.Verify();
    end;

    [Test]
    procedure EditPl_20Rows_Edit_GkMid_First()
    var
        P: TestPage "LAL Edit Pl";
    begin
        Initialize(20);
        P.OpenEdit();
        Log.Take();
        Observer.Observe('cell', Ops_EditPl(P, 'L,GkM,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | GkM Yes @10 30:{R1;R1;C1}x10 | F Yes @1 3:R1;R1;C1');
        Observer.Verify();
    end;

    [Test]
    procedure EditPl_20Rows_Edit_GrMid_Prev()
    var
        P: TestPage "LAL Edit Pl";
    begin
        Initialize(20);
        P.OpenEdit();
        Log.Take();
        Observer.Observe('cell', Ops_EditPl(P, 'L,GrM,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | GrM Yes @10 30:{R1;R1;C1}x10 | P Yes @9 3:R9;R9;C9');
        Observer.Verify();
    end;

    [Test]
    procedure EditPl_20Rows_Edit_GrMid_Next()
    var
        P: TestPage "LAL Edit Pl";
    begin
        Initialize(20);
        P.OpenEdit();
        Log.Take();
        Observer.Observe('cell', Ops_EditPl(P, 'L,GrM,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | GrM Yes @10 30:{R1;R1;C1}x10 | N Yes @11 3:R11;R11;C11');
        Observer.Verify();
    end;

    [Test]
    procedure EditPl_20Rows_Edit_GrMid_First()
    var
        P: TestPage "LAL Edit Pl";
    begin
        Initialize(20);
        P.OpenEdit();
        Log.Take();
        Observer.Observe('cell', Ops_EditPl(P, 'L,GrM,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | GrM Yes @10 30:{R1;R1;C1}x10 | F Yes @1 3:R1;R1;C1');
        Observer.Verify();
    end;

    [Test]
    procedure EditPl_20Rows_Edit_Last_Prev()
    var
        P: TestPage "LAL Edit Pl";
    begin
        Initialize(20);
        P.OpenEdit();
        Log.Take();
        Observer.Observe('cell', Ops_EditPl(P, 'L,L,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @20 | L Yes @20 5:C0;C0;R20;R20;C20 | P Yes @19 3:R19;R19;C19');
        Observer.Verify();
    end;

    [Test]
    procedure EditPl_41Rows_Edit_Prev()
    var
        P: TestPage "LAL Edit Pl";
    begin
        Initialize(41);
        P.OpenEdit();
        Log.Take();
        Observer.Observe('cell', Ops_EditPl(P, 'L,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | P Yes @40 3:R40;R40;C40');
        Observer.Verify();
    end;

    [Test]
    procedure EditPl_41Rows_Edit_Next()
    var
        P: TestPage "LAL Edit Pl";
    begin
        Initialize(41);
        P.OpenEdit();
        Log.Take();
        Observer.Observe('cell', Ops_EditPl(P, 'L,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | N Yes @0 1:C0');
        Observer.Verify();
    end;

    [Test]
    procedure EditPl_41Rows_Edit_First()
    var
        P: TestPage "LAL Edit Pl";
    begin
        Initialize(41);
        P.OpenEdit();
        Log.Take();
        Observer.Observe('cell', Ops_EditPl(P, 'L,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | F Yes @1 3:R1;R1;C1');
        Observer.Verify();
    end;

    [Test]
    procedure EditPl_41Rows_Edit_GkFirst()
    var
        P: TestPage "LAL Edit Pl";
    begin
        Initialize(41);
        P.OpenEdit();
        Log.Take();
        Observer.Observe('cell', Ops_EditPl(P, 'L,Gk1'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | Gk1 Yes @1 3:R1;R1;C1');
        Observer.Verify();
    end;

    [Test]
    procedure EditPl_41Rows_Edit_GkMid()
    var
        P: TestPage "LAL Edit Pl";
    begin
        Initialize(41);
        P.OpenEdit();
        Log.Take();
        Observer.Observe('cell', Ops_EditPl(P, 'L,GkM'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | GkM Yes @20 60:{R1;R1;C1}x20');
        Observer.Verify();
    end;

    [Test]
    procedure EditPl_41Rows_Edit_GkLast()
    var
        P: TestPage "LAL Edit Pl";
    begin
        Initialize(41);
        P.OpenEdit();
        Log.Take();
        Observer.Observe('cell', Ops_EditPl(P, 'L,GkN'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | GkN Yes @41 123:{R1;R1;C1}x41');
        Observer.Verify();
    end;

    [Test]
    procedure EditPl_41Rows_Edit_GrMid()
    var
        P: TestPage "LAL Edit Pl";
    begin
        Initialize(41);
        P.OpenEdit();
        Log.Take();
        Observer.Observe('cell', Ops_EditPl(P, 'L,GrM'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | GrM Yes @20 60:{R1;R1;C1}x20');
        Observer.Verify();
    end;

    [Test]
    procedure EditPl_41Rows_Edit_FindFirstMiss()
    var
        P: TestPage "LAL Edit Pl";
    begin
        Initialize(41);
        P.OpenEdit();
        Log.Take();
        Observer.Observe('cell', Ops_EditPl(P, 'L,Ff'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | Ff No @41 127:{R1;R1;C1}x41;C0;R41;R41;C41');
        Observer.Verify();
    end;

    [Test]
    procedure EditPl_41Rows_Edit_FindNextMiss()
    var
        P: TestPage "LAL Edit Pl";
    begin
        Initialize(41);
        P.OpenEdit();
        Log.Take();
        Observer.Observe('cell', Ops_EditPl(P, 'L,Fn'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | Fn No @41 4:C0;R41;R41;C41');
        Observer.Verify();
    end;

    [Test]
    procedure EditPl_41Rows_Edit_FindPrevMiss()
    var
        P: TestPage "LAL Edit Pl";
    begin
        Initialize(41);
        P.OpenEdit();
        Log.Take();
        Observer.Observe('cell', Ops_EditPl(P, 'L,Fp'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | Fp No @41 123:R40;R40;C40;R39;R39;C39;R38;R38;C38;R37;R37;C37;R36;R36;C36;R35;R35;C35;R34;R34;C34;R33;R33;C33;R32;R32;C32;R31;R31;C31;R30;R30;C30;R29;R29;C29;R28;R28;C28;R27;R27;C27;R26;R26;C26;R25;R25;C25;R24;R24;C24;R23;R23;C23;R22;R22;C22;R21;R21;C21;R20;R20;C20;R19;R19;C19;R18;R18;C18;R17;R17;C17;R16;R16;C16;R15;R15;C15;R14;R14;C14;R13;R13;C13;R12;R12;C12;R11;R11;C11;R10;R10;C10;R9;R9;C9;R8;R8;C8;R7;R7;C7;R6;R6;C6;R5;R5;C5;R4;R4;C4;R3;R3;C3;R2;R2;C2;R1;R1;C1;R41;R41;C41');
        Observer.Verify();
    end;

    [Test]
    procedure EditPl_41Rows_Edit_E_Prev()
    var
        P: TestPage "LAL Edit Pl";
    begin
        Initialize(41);
        P.OpenEdit();
        Log.Take();
        Observer.Observe('cell', Ops_EditPl(P, 'L,E,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | E Yes @41 0: | P Yes @40 3:R40;R40;C40');
        Observer.Verify();
    end;

    [Test]
    procedure EditPl_41Rows_Edit_E_Next()
    var
        P: TestPage "LAL Edit Pl";
    begin
        Initialize(41);
        P.OpenEdit();
        Log.Take();
        Observer.Observe('cell', Ops_EditPl(P, 'L,E,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | E Yes @41 0: | N Yes @0 1:C0');
        Observer.Verify();
    end;

    [Test]
    procedure EditPl_41Rows_Edit_E_First()
    var
        P: TestPage "LAL Edit Pl";
    begin
        Initialize(41);
        P.OpenEdit();
        Log.Take();
        Observer.Observe('cell', Ops_EditPl(P, 'L,E,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | E Yes @41 0: | F Yes @1 3:R1;R1;C1');
        Observer.Verify();
    end;

    [Test]
    procedure EditPl_41Rows_Edit_GkMid_Prev()
    var
        P: TestPage "LAL Edit Pl";
    begin
        Initialize(41);
        P.OpenEdit();
        Log.Take();
        Observer.Observe('cell', Ops_EditPl(P, 'L,GkM,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | GkM Yes @20 60:{R1;R1;C1}x20 | P Yes @19 3:R19;R19;C19');
        Observer.Verify();
    end;

    [Test]
    procedure EditPl_41Rows_Edit_GkMid_Next()
    var
        P: TestPage "LAL Edit Pl";
    begin
        Initialize(41);
        P.OpenEdit();
        Log.Take();
        Observer.Observe('cell', Ops_EditPl(P, 'L,GkM,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | GkM Yes @20 60:{R1;R1;C1}x20 | N Yes @21 3:R21;R21;C21');
        Observer.Verify();
    end;

    [Test]
    procedure EditPl_41Rows_Edit_GkMid_First()
    var
        P: TestPage "LAL Edit Pl";
    begin
        Initialize(41);
        P.OpenEdit();
        Log.Take();
        Observer.Observe('cell', Ops_EditPl(P, 'L,GkM,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | GkM Yes @20 60:{R1;R1;C1}x20 | F Yes @1 3:R1;R1;C1');
        Observer.Verify();
    end;

    [Test]
    procedure EditPl_41Rows_Edit_GrMid_Prev()
    var
        P: TestPage "LAL Edit Pl";
    begin
        Initialize(41);
        P.OpenEdit();
        Log.Take();
        Observer.Observe('cell', Ops_EditPl(P, 'L,GrM,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | GrM Yes @20 60:{R1;R1;C1}x20 | P Yes @19 3:R19;R19;C19');
        Observer.Verify();
    end;

    [Test]
    procedure EditPl_41Rows_Edit_GrMid_Next()
    var
        P: TestPage "LAL Edit Pl";
    begin
        Initialize(41);
        P.OpenEdit();
        Log.Take();
        Observer.Observe('cell', Ops_EditPl(P, 'L,GrM,N'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | GrM Yes @20 60:{R1;R1;C1}x20 | N Yes @21 3:R21;R21;C21');
        Observer.Verify();
    end;

    [Test]
    procedure EditPl_41Rows_Edit_GrMid_First()
    var
        P: TestPage "LAL Edit Pl";
    begin
        Initialize(41);
        P.OpenEdit();
        Log.Take();
        Observer.Observe('cell', Ops_EditPl(P, 'L,GrM,F'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | GrM Yes @20 60:{R1;R1;C1}x20 | F Yes @1 3:R1;R1;C1');
        Observer.Verify();
    end;

    [Test]
    procedure EditPl_41Rows_Edit_Last_Prev()
    var
        P: TestPage "LAL Edit Pl";
    begin
        Initialize(41);
        P.OpenEdit();
        Log.Take();
        Observer.Observe('cell', Ops_EditPl(P, 'L,L,P'));
        P.Close();
        Observer.Expect('cell', 'L Yes @41 | L Yes @41 5:C0;C0;R41;R41;C41 | P Yes @40 3:R40;R40;C40');
        Observer.Verify();
    end;

    local procedure Initialize(Count: Integer)
    var
        Row: Record "LAL Row";
        i: Integer;
    begin
        Observer.Discard();
        Row.DeleteAll();
        Log.Take();
        Rows := Count;
        for i := 1 to Count do begin
            Row.Init();
            Row.Id := i;
            Row.Name := 'N' + Format(i);
            Row.Insert();
        end;
    end;

    local procedure Ops_EditPl(var P: TestPage "LAL Edit Pl"; Chain: Text) Cell: Text
    var
        Row: Record "LAL Row";
        Op: Text;
        Answer: Text;
        Entries: Text;
        Index: Integer;
        Middle: Integer;
    begin
        Middle := Rows div 2;
        foreach Op in Chain.Split(',') do begin
            Index += 1;
            case Op of
                'L': Answer := Format(P.Last());
                'P': Answer := Format(P.Previous());
                'N': Answer := Format(P.Next());
                'F': Answer := Format(P.First());
                'E': Answer := Format(P.Editable());
                'Gk1': Answer := Format(P.GoToKey(1));
                'GkM': Answer := Format(P.GoToKey(Middle));
                'GkN': Answer := Format(P.GoToKey(Rows));
                'GrM':
                    begin
                        Row.Get(Middle);
                        Answer := Format(P.GoToRecord(Row));
                    end;
                'Ff': Answer := Format(P.FindFirstField(P.Id, Format(Middle)));
                'Fn': Answer := Format(P.FindNextField(P.Id, Format(Middle)));
                'Fp': Answer := Format(P.FindPreviousField(P.Id, Format(Middle)));
            end;
            Entries := Log.Take();
            if Index > 1 then
                Cell += ' | ';
            Cell += Op + ' ' + Answer + ' @' + P.Id.Value();
            // The log of the first Last() is asserted in the cell with no further step only.
            if (Index > 1) or (Chain = 'L') then
                Cell += ' ' + Shape.Shrink(Entries);
        end;
    end;
}
