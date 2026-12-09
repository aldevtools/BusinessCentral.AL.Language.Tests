// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-first-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160), ALT Parent (60004), ALT Child (60005), ALT Universal (60000); pages 62510..62519, 62523..62530,
//   62533 to 62535, codeunits 62520, 62521, page extensions 62531, 62532 (FirstStayPartsPages.al)
// Probe: written with the Probe Observer against a local BC 29.1.57326.57497 service tier; every literal asserted below is what that
//   tier produced. Every cell passes on local corpus legs of BC 27.5, 28.5 and 29.0; cells 1-80 also in the pull request's CI.
// Abbreviations: AGCR is OnAfterGetCurrRecord, AGR is OnAfterGetRecord; FSP in object names is First Stay Parts.
//
// TestPage First on the row the page already stands on, on a host with parts (from an al-runner issue, #10369). Every host and
// part trigger writes the log: H. the host, S. the FactBox without a SourceTable (S.Sub its OnAfterGetCurrRecordEvent
// subscriber), L. the ListPart linked by SubPageLink, U. the ListPart without a link; the number is the row the trigger ran on.
// The hosts stand on ALT Parent rows 1..3; parent n has the children 10n+1 and 10n+2; ALT Universal has rows 1 and 2.
//   cells 1-5   OpenView, First, First again on a List, a Card, a Document, a ListPlus and a Worksheet host
//   cells 6-7   OpenEdit, First on the List and the Card host
//   cells 8-9   Last (moves), Last again (stays), First (moves) on the List and the Card host
//   cells 10-11 GoToKey on the current row, First; GoToKey on another row, First
//   cells 12-13 Filter.SetFilter to one row, First; the filter cleared, First
//   cells 14-15 an action with CurrPage.Update(false), First
//   cells 16-17 Next, Previous, First
//   cells 18-19 the linked part and the unlinked part moved to their next row, then the host's First
//   cells 20-21 a host with one row: First, Last, Next
//   cells 22-23 a host field changed (SetValue) in OpenEdit, then First, on the Card and the List host
//   cells 24-25 a List host whose only part is the sourceless FactBox; a Card host whose only part is the linked ListPart
//   cells 26-29 List and Card hosts with V. a SubPageView part, K. a part linked by Code, C. a const-linked part, O. a part with
//               its own SourceTableView, X. a part hidden by Visible, D. a sourced CardPart a page extension adds: First on the
//               current row (26, 27), Last twice (28), Next then First twice (29); First with the Code-linked part empty (30, 31)
//   cells 32-34 Last (moves), Last again (stays), First (moves) on the Worksheet, the Document and the ListPlus host
//   cell 35     a Worksheet host with one row: First, Last, Next
//   cells 36-38 Last, Last again, First on the Card, the Document and the ListPlus host opened with OpenEdit
//   cells 39-41 Last, Last again, First on the Card, the Document and the ListPlus host opened with OpenNew
//   cell 42     a Card host with one row opened with OpenEdit: First, Last, Next
//   cells 43-45 Last, Last again, First on the Worksheet host opened with OpenEdit, and on the Worksheet host with
//               InsertAllowed = false and with Editable = false
//   cell 46     the Worksheet host with InsertAllowed = false and one row: First, Last, Next
//   cell 47     a host field changed (SetValue) on the List host opened with OpenView, then First
//   cells 48-50 OpenEdit, First; a host field changed (SetValue), First again, on the Worksheet, the Document and the ListPlus host
//   cell 51     a field of the new line changed (SetValue) on the List host opened with OpenNew, then First twice
//   cells 52-54 the linked part and the unlinked part moved to their next row, then the host's First, on the Document, the
//               ListPlus and the Worksheet host
//   cells 55-56 the same on the List and the Card host opened with OpenEdit
//   cell 57     Last, the parts moved to their next row, then the host's Last again on the List host
//   cells 58-63 cells 2, 7, 9, 36, 19 and 22 on a host without a PageType: OpenView First, OpenEdit First, Last twice opened with
//               OpenView and with OpenEdit, the parts moved then First, a SetValue then First
//   cells 64-65 the linked part moved onto a new line with New, then the host's First, on the List and the Card host opened
//               with OpenEdit
//   cells 66-69 a host with one row: Last as the first call, Last again, First, on the Card host and the host without a
//               PageType, opened with OpenView and with OpenEdit
//   cell 70     cell 21 on the host without a PageType
//   cells 71-78 cells 66-67 on the Document, the ListPlus, the List and the Worksheet host
//   cells 79-80 cell 21 on the Document and the ListPlus host
//   cells 81-90 the linked and the unlinked part moved with First, Last, Previous, GoToKey or GoToRecord onto their second row
//               (First and Previous do not move them), then the host's First on its current row, on the List and the Card host
//   cells 91-110  cells 1-5, 58, 14-17 with two and with ten rows
//   cells 111-115 Next, First back to the first row, First on it again, on the List host with two, three and ten rows and on
//                 the Card host with two and ten rows
//   cells 116-129 cells 22, 63, 23, 47, 49, 50 and 48 with two and with ten rows
// Facts: a First or a Last that lands on the row the host already stands on runs no trigger of any part, and each part keeps
//   the row it stands on, also a row the test moved it to with Next, on every host type and with OpenView or OpenEdit (cells
//   18-19, 52-57), or with First, Last, Previous, GoToKey or GoToRecord on the List and the Card host (cells 81-90): the
//   FactBox without a SourceTable and its OnAfterGetCurrRecordEvent subscriber, a ListPart linked by its parent's primary key,
//   by a field outside it, by a const term only, with a SubPageView, with a SourceTableView of its own, hidden by a Visible
//   expression, showing no row (cells 28, 30-31), a ListPart without a link, and a sourced CardPart a page extension adds. A
//   List or Worksheet host runs no trigger either; a Card, Document or ListPlus host runs OnAfterGetRecord and
//   OnAfterGetCurrRecord once. On the List host a Last returns Yes and runs nothing, also as the first call on one row (cells
//   8, 20, 75); on the Card, Document and ListPlus host a second Last returns No and runs nothing, opened with OpenView or
//   OpenEdit (cells 9, 33-38), while on one of these hosts with one row a Last after First, or as the first call, returns Yes
//   and runs the host's triggers, and a Last after that Last returns No and runs nothing (cells 21, 42, 66-74, 79-80). On the
//   Worksheet host, and on the List host opened with OpenEdit, a Last that stays returns Yes and runs only host triggers,
//   OnAfterGetCurrRecord on the empty new line first (cells 32, 35, 43, 76-78); with InsertAllowed = false or Editable = false
//   it returns Yes and runs nothing, as on the List host (cells 44-46). On the Card, Document and ListPlus host opened with
//   OpenNew, Last returns No and stays on the new line, and First then runs the host's triggers on it; the new line is inserted
//   (cells 39-41). A host without a PageType gives in each of these the Card host's values (cells 58-63, 68-70). A part the
//   test moved onto a new line with New stays on it, and nothing is inserted (cells 64-65). Beside the stays: GoToKey onto the
//   current row of the List host runs nothing (cell 10); GoToKey onto another row of the Card host and Filter.SetFilter run
//   only the linked parts (cells 11-13); after a move a part linked by a const term only runs nothing (cells 28-29); First on a
//   List or Worksheet host whose field a SetValue changed leaves the stored row unchanged and runs nothing, opened with
//   OpenEdit or OpenView; on a Card, Document or ListPlus host it saves the row (cells 22-23, 47-50). On the List host opened
//   with OpenNew, a SetValue on the new line and First insert the line, which sorts first, and run nothing (cell 51). A First
//   that stays after earlier calls answers on two and ten rows as on three (cells 91-129).
// Not measured: a part moved with two different calls, or with First, Last, Previous, GoToKey or GoToRecord on the Document,
//   ListPlus, Worksheet or no-PageType host, opened with OpenEdit, or before the host's Last; a host opened with OpenNew other
//   than in cells 39-41 and 51; a SetValue on a key field or on a field a link reads before First; a host whose part waits for
//   a refresh; a part on a new line other than the linked ListPart after one New (cells 64-65); a part linked by a Provider; a
//   part hidden other than by Visible; a TestPage the test traps instead of opens.
// BC versions: 29.1 on a local service tier; 27.5, 28.5 and 29.0 on the corpus legs (every cell on each), and in CI (every cell).

codeunit 62522 "TP FSP First Stay Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "TP FSP Log";

    local procedure Initialize()
    var
        Parent: Record "ALT Parent";
        Child: Record "ALT Child";
        Free: Record "ALT Universal";
    begin
        Parent.DeleteAll();
        Child.DeleteAll();
        Free.DeleteAll();
        Log.Reset();
    end;

    local procedure Seed(ParentCount: Integer)
    var
        Parent: Record "ALT Parent";
        Child: Record "ALT Child";
        Free: Record "ALT Universal";
        I: Integer;
        J: Integer;
    begin
        for I := 1 to ParentCount do begin
            Parent.Init();
            Parent."Entry No." := I;
            Parent."Code" := 'P' + Format(I);
            Parent.Insert();
            for J := 1 to 2 do begin
                Child.Init();
                Child."Entry No." := 10 * I + J;
                Child."Parent Entry No." := I;
                Child."Code" := 'C' + Format(10 * I + J);
                Child.Insert();
            end;
        end;
        for I := 1 to 2 do begin
            Free.Init();
            Free."Entry No." := I;
            Free.Insert();
        end;
    end;

    [Test]
    procedure FSP_List_OpenViewFirst()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP List Host";
    begin
        // [Cell 1] List host: OpenView, First on the current row, First again
        Initialize();
        Seed(3);
        Host.OpenView();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('open row', Host.ParentNo.Value);
        Observer.Observe('open linked', Host.Linked.ChildNo.Value);
        Observer.Observe('open free', Host.Free.FreeNo.Value);
        Observer.Observe('read log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first row', Host.ParentNo.Value);
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Observer.Observe('first2 ok', Format(Host.First()));
        Observer.Observe('first2 log', Log.Take());
        Host.Close();
        Observer.Expect('open log', 'H.AGR1;H.AGR2;H.AGR3;H.AGR1;H.AGR1;H.AGCR1;S.AGCR;S.Sub;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;U.AGR1;U.AGR2;U.AGR1;U.AGR1;U.AGCR1;');
        Observer.Expect('open row', '1');
        Observer.Expect('open linked', '11');
        Observer.Expect('open free', '1');
        Observer.Expect('read log', '');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', '');
        Observer.Expect('first row', '1');
        Observer.Expect('first linked', '11');
        Observer.Expect('first2 ok', 'Yes');
        Observer.Expect('first2 log', '');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_Card_OpenViewFirst()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP Card Host";
    begin
        // [Cell 2] Card host: OpenView, First on the current row, First again
        Initialize();
        Seed(3);
        Host.OpenView();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('open row', Host.ParentNo.Value);
        Observer.Observe('open linked', Host.Linked.ChildNo.Value);
        Observer.Observe('open free', Host.Free.FreeNo.Value);
        Observer.Observe('read log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first row', Host.ParentNo.Value);
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Observer.Observe('first2 ok', Format(Host.First()));
        Observer.Observe('first2 log', Log.Take());
        Host.Close();
        Observer.Expect('open log', 'H.AGR1;H.AGCR1;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;U.AGR1;U.AGR2;U.AGR1;U.AGR1;U.AGCR1;S.AGCR;S.Sub;');
        Observer.Expect('open row', '1');
        Observer.Expect('open linked', '11');
        Observer.Expect('open free', '1');
        Observer.Expect('read log', '');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first row', '1');
        Observer.Expect('first linked', '11');
        Observer.Expect('first2 ok', 'Yes');
        Observer.Expect('first2 log', 'H.AGR1;H.AGCR1;');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_Doc_OpenViewFirst()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP Doc Host";
    begin
        // [Cell 3] Document host: OpenView, First on the current row, First again
        Initialize();
        Seed(3);
        Host.OpenView();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('open row', Host.ParentNo.Value);
        Observer.Observe('open linked', Host.Linked.ChildNo.Value);
        Observer.Observe('read log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Observer.Observe('first2 ok', Format(Host.First()));
        Observer.Observe('first2 log', Log.Take());
        Host.Close();
        Observer.Expect('open log', 'H.AGR1;H.AGCR1;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;U.AGR1;U.AGR2;U.AGR1;U.AGR1;U.AGCR1;S.AGCR;S.Sub;');
        Observer.Expect('open row', '1');
        Observer.Expect('open linked', '11');
        Observer.Expect('read log', '');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first linked', '11');
        Observer.Expect('first2 ok', 'Yes');
        Observer.Expect('first2 log', 'H.AGR1;H.AGCR1;');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_ListPlus_OpenViewFirst()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP ListPlus Host";
    begin
        // [Cell 4] ListPlus host: OpenView, First on the current row, First again
        Initialize();
        Seed(3);
        Host.OpenView();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('open row', Host.ParentNo.Value);
        Observer.Observe('open linked', Host.Linked.ChildNo.Value);
        Observer.Observe('read log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Observer.Observe('first2 ok', Format(Host.First()));
        Observer.Observe('first2 log', Log.Take());
        Host.Close();
        Observer.Expect('open log', 'H.AGR1;H.AGCR1;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;U.AGR1;U.AGR2;U.AGR1;U.AGR1;U.AGCR1;S.AGCR;S.Sub;');
        Observer.Expect('open row', '1');
        Observer.Expect('open linked', '11');
        Observer.Expect('read log', '');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first linked', '11');
        Observer.Expect('first2 ok', 'Yes');
        Observer.Expect('first2 log', 'H.AGR1;H.AGCR1;');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_Wks_OpenViewFirst()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP Wks Host";
    begin
        // [Cell 5] Worksheet host: OpenView, First on the current row, First again
        Initialize();
        Seed(3);
        Host.OpenView();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('open row', Host.ParentNo.Value);
        Observer.Observe('open linked', Host.Linked.ChildNo.Value);
        Observer.Observe('read log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Observer.Observe('first2 ok', Format(Host.First()));
        Observer.Observe('first2 log', Log.Take());
        Host.Close();
        Observer.Expect('open log', 'H.AGR1;H.AGR2;H.AGR3;H.AGR1;H.AGR1;H.AGCR1;S.AGCR;S.Sub;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;U.AGR1;U.AGR2;U.AGR1;U.AGR1;U.AGCR1;');
        Observer.Expect('open row', '1');
        Observer.Expect('open linked', '11');
        Observer.Expect('read log', '');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', '');
        Observer.Expect('first linked', '11');
        Observer.Expect('first2 ok', 'Yes');
        Observer.Expect('first2 log', '');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_List_OpenEditFirst()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP List Host";
    begin
        // [Cell 6] List host: OpenEdit, First on the current row
        Initialize();
        Seed(3);
        Host.OpenEdit();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Host.Close();
        Observer.Expect('open log', 'H.AGR1;H.AGR2;H.AGR3;H.AGR1;H.AGR1;H.AGCR1;S.AGCR;S.Sub;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;U.AGR1;U.AGR2;U.AGR1;U.AGR1;U.AGCR1;');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', '');
        Observer.Expect('first linked', '11');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_Card_OpenEditFirst()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP Card Host";
    begin
        // [Cell 7] Card host: OpenEdit, First on the current row
        Initialize();
        Seed(3);
        Host.OpenEdit();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Host.Close();
        Observer.Expect('open log', 'H.AGR1;H.AGCR1;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;U.AGR1;U.AGR2;U.AGR1;U.AGR1;U.AGCR1;S.AGCR;S.Sub;');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first linked', '11');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_List_LastStays()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP List Host";
    begin
        // [Cell 8] List host: Last moves to row 3, Last again stays, First moves back
        Initialize();
        Seed(3);
        Host.OpenView();
        Log.Take();
        Observer.Observe('last ok', Format(Host.Last()));
        Observer.Observe('last log', Log.Take());
        Observer.Observe('last row', Host.ParentNo.Value);
        Observer.Observe('last linked', Host.Linked.ChildNo.Value);
        Observer.Observe('last2 ok', Format(Host.Last()));
        Observer.Observe('last2 log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first row', Host.ParentNo.Value);
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Host.Close();
        Observer.Expect('last ok', 'Yes');
        Observer.Expect('last log', 'H.AGR3;H.AGR3;H.AGCR3;L.AGR31;L.AGR32;L.AGR31;L.AGR31;L.AGCR31;');
        Observer.Expect('last row', '3');
        Observer.Expect('last linked', '31');
        Observer.Expect('last2 ok', 'Yes');
        Observer.Expect('last2 log', '');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGR1;H.AGCR1;L.AGR12;L.AGR11;L.AGR12;L.AGR12;L.AGCR12;');
        Observer.Expect('first row', '1');
        Observer.Expect('first linked', '12');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_Card_LastStays()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP Card Host";
    begin
        // [Cell 9] Card host: Last moves to row 3, Last again stays, First moves back
        Initialize();
        Seed(3);
        Host.OpenView();
        Log.Take();
        Observer.Observe('last ok', Format(Host.Last()));
        Observer.Observe('last log', Log.Take());
        Observer.Observe('last row', Host.ParentNo.Value);
        Observer.Observe('last linked', Host.Linked.ChildNo.Value);
        Observer.Observe('last2 ok', Format(Host.Last()));
        Observer.Observe('last2 log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first row', Host.ParentNo.Value);
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Host.Close();
        Observer.Expect('last ok', 'Yes');
        Observer.Expect('last log', 'H.AGR3;H.AGCR3;L.AGR31;L.AGR32;L.AGR31;L.AGR31;L.AGCR31;');
        Observer.Expect('last row', '3');
        Observer.Expect('last linked', '31');
        Observer.Expect('last2 ok', 'No');
        Observer.Expect('last2 log', '');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;L.AGR12;L.AGR11;L.AGR12;L.AGR12;L.AGCR12;');
        Observer.Expect('first row', '1');
        Observer.Expect('first linked', '12');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_List_GoToKeyFirst()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP List Host";
    begin
        // [Cell 10] List host: GoToKey on the current row, First; GoToKey on row 2, First
        Initialize();
        Seed(3);
        Host.OpenView();
        Log.Take();
        Observer.Observe('gotokey1 ok', Format(Host.GoToKey(1)));
        Observer.Observe('gotokey1 log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('gotokey2 ok', Format(Host.GoToKey(2)));
        Observer.Observe('gotokey2 log', Log.Take());
        Observer.Observe('gotokey2 linked', Host.Linked.ChildNo.Value);
        Observer.Observe('first2 ok', Format(Host.First()));
        Observer.Observe('first2 log', Log.Take());
        Observer.Observe('first2 row', Host.ParentNo.Value);
        Observer.Observe('first2 linked', Host.Linked.ChildNo.Value);
        Host.Close();
        Observer.Expect('gotokey1 ok', 'Yes');
        Observer.Expect('gotokey1 log', '');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', '');
        Observer.Expect('gotokey2 ok', 'Yes');
        Observer.Expect('gotokey2 log', 'H.AGR2;H.AGR2;H.AGCR2;L.AGR21;L.AGR22;L.AGR21;L.AGR21;L.AGCR21;');
        Observer.Expect('gotokey2 linked', '21');
        Observer.Expect('first2 ok', 'Yes');
        Observer.Expect('first2 log', 'H.AGR1;H.AGR1;H.AGCR1;L.AGR12;L.AGR11;L.AGR12;L.AGR12;L.AGCR12;');
        Observer.Expect('first2 row', '1');
        Observer.Expect('first2 linked', '12');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_Card_GoToKeyFirst()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP Card Host";
    begin
        // [Cell 11] Card host: GoToKey on the current row, First; GoToKey on row 2, First
        Initialize();
        Seed(3);
        Host.OpenView();
        Log.Take();
        Observer.Observe('gotokey1 ok', Format(Host.GoToKey(1)));
        Observer.Observe('gotokey1 log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('gotokey2 ok', Format(Host.GoToKey(2)));
        Observer.Observe('gotokey2 log', Log.Take());
        Observer.Observe('gotokey2 linked', Host.Linked.ChildNo.Value);
        Observer.Observe('first2 ok', Format(Host.First()));
        Observer.Observe('first2 log', Log.Take());
        Observer.Observe('first2 row', Host.ParentNo.Value);
        Observer.Observe('first2 linked', Host.Linked.ChildNo.Value);
        Host.Close();
        Observer.Expect('gotokey1 ok', 'Yes');
        Observer.Expect('gotokey1 log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('gotokey2 ok', 'Yes');
        Observer.Expect('gotokey2 log', 'H.AGR1;H.AGCR1;H.AGR2;H.AGCR2;L.AGR21;L.AGR22;L.AGR21;L.AGR21;L.AGCR21;');
        Observer.Expect('gotokey2 linked', '21');
        Observer.Expect('first2 ok', 'Yes');
        Observer.Expect('first2 log', 'H.AGR1;H.AGCR1;L.AGR12;L.AGR11;L.AGR12;L.AGR12;L.AGCR12;');
        Observer.Expect('first2 row', '1');
        Observer.Expect('first2 linked', '12');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_List_FilterFirst()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP List Host";
    begin
        // [Cell 12] List host: Filter.SetFilter to row 2, First; the filter cleared, First
        Initialize();
        Seed(3);
        Host.OpenView();
        Log.Take();
        Host.Filter.SetFilter("Entry No.", '2');
        Observer.Observe('filter log', Log.Take());
        Observer.Observe('filter row', Host.ParentNo.Value);
        Observer.Observe('filter linked', Host.Linked.ChildNo.Value);
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Host.Filter.SetFilter("Entry No.", '');
        Observer.Observe('clear log', Log.Take());
        Observer.Observe('clear row', Host.ParentNo.Value);
        Observer.Observe('first2 ok', Format(Host.First()));
        Observer.Observe('first2 log', Log.Take());
        Observer.Observe('first2 row', Host.ParentNo.Value);
        Observer.Observe('first2 linked', Host.Linked.ChildNo.Value);
        Host.Close();
        Observer.Expect('filter log', 'H.AGR2;H.AGR2;H.AGCR2;L.AGR21;L.AGR22;L.AGR21;L.AGR21;L.AGCR21;');
        Observer.Expect('filter row', '2');
        Observer.Expect('filter linked', '21');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', '');
        Observer.Expect('first linked', '21');
        Observer.Expect('clear log', 'H.AGR1;H.AGR2;H.AGR3;H.AGR1;H.AGR1;H.AGCR1;L.AGR12;L.AGR11;L.AGR12;L.AGR12;L.AGCR12;');
        Observer.Expect('clear row', '1');
        Observer.Expect('first2 ok', 'Yes');
        Observer.Expect('first2 log', '');
        Observer.Expect('first2 row', '1');
        Observer.Expect('first2 linked', '12');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_Card_FilterFirst()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP Card Host";
    begin
        // [Cell 13] Card host: Filter.SetFilter to row 2, First; the filter cleared, First
        Initialize();
        Seed(3);
        Host.OpenView();
        Log.Take();
        Host.Filter.SetFilter("Entry No.", '2');
        Observer.Observe('filter log', Log.Take());
        Observer.Observe('filter row', Host.ParentNo.Value);
        Observer.Observe('filter linked', Host.Linked.ChildNo.Value);
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Host.Filter.SetFilter("Entry No.", '');
        Observer.Observe('clear log', Log.Take());
        Observer.Observe('clear row', Host.ParentNo.Value);
        Observer.Observe('first2 ok', Format(Host.First()));
        Observer.Observe('first2 log', Log.Take());
        Observer.Observe('first2 row', Host.ParentNo.Value);
        Observer.Observe('first2 linked', Host.Linked.ChildNo.Value);
        Host.Close();
        Observer.Expect('filter log', 'H.AGR2;H.AGCR2;L.AGR21;L.AGR22;L.AGR21;L.AGR21;L.AGCR21;');
        Observer.Expect('filter row', '2');
        Observer.Expect('filter linked', '21');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR2;H.AGCR2;');
        Observer.Expect('first linked', '21');
        Observer.Expect('clear log', 'H.AGR1;H.AGCR1;L.AGR12;L.AGR11;L.AGR12;L.AGR12;L.AGCR12;');
        Observer.Expect('clear row', '1');
        Observer.Expect('first2 ok', 'Yes');
        Observer.Expect('first2 log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first2 row', '1');
        Observer.Expect('first2 linked', '12');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_List_ActionFirst()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP List Host";
    begin
        // [Cell 14] List host: an action with CurrPage.Update(false), First
        Initialize();
        Seed(3);
        Host.OpenView();
        Log.Take();
        Host.Upd.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Host.Close();
        Observer.Expect('action log', 'H.AGR1;H.AGR1;H.AGR1;H.AGR2;H.AGR3;H.AGR1;H.AGR1;H.AGCR1;S.AGCR;S.Sub;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;U.AGR1;U.AGR2;U.AGR1;U.AGR1;U.AGCR1;');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', '');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_Card_ActionFirst()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP Card Host";
    begin
        // [Cell 15] Card host: an action with CurrPage.Update(false), First
        Initialize();
        Seed(3);
        Host.OpenView();
        Log.Take();
        Host.Upd.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Host.Close();
        Observer.Expect('action log', 'H.AGR1;H.AGR1;H.AGR1;H.AGCR1;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;U.AGR1;U.AGR2;U.AGR1;U.AGR1;U.AGCR1;S.AGCR;S.Sub;');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_List_NextPrevFirst()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP List Host";
    begin
        // [Cell 16] List host: Next, Previous, First on the row Previous came back to
        Initialize();
        Seed(3);
        Host.OpenView();
        Log.Take();
        Observer.Observe('next ok', Format(Host.Next()));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('prev ok', Format(Host.Previous()));
        Observer.Observe('prev log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Host.Close();
        Observer.Expect('next ok', 'Yes');
        Observer.Expect('next log', 'H.AGR2;H.AGR2;H.AGCR2;L.AGR21;L.AGR22;L.AGR21;L.AGR21;L.AGCR21;');
        Observer.Expect('prev ok', 'Yes');
        Observer.Expect('prev log', 'H.AGR1;H.AGR1;H.AGCR1;L.AGR12;L.AGR11;L.AGR12;L.AGR12;L.AGCR12;');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', '');
        Observer.Expect('first linked', '12');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_Card_NextPrevFirst()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP Card Host";
    begin
        // [Cell 17] Card host: Next, Previous, First on the row Previous came back to
        Initialize();
        Seed(3);
        Host.OpenView();
        Log.Take();
        Observer.Observe('next ok', Format(Host.Next()));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('prev ok', Format(Host.Previous()));
        Observer.Observe('prev log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Host.Close();
        Observer.Expect('next ok', 'Yes');
        Observer.Expect('next log', 'H.AGR2;H.AGCR2;L.AGR21;L.AGR22;L.AGR21;L.AGR21;L.AGCR21;');
        Observer.Expect('prev ok', 'Yes');
        Observer.Expect('prev log', 'H.AGR1;H.AGCR1;L.AGR12;L.AGR11;L.AGR12;L.AGR12;L.AGCR12;');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first linked', '12');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_List_PartNextFirst()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP List Host";
    begin
        // [Cell 18] List host: the linked and the unlinked part moved to their next row, then the host's First
        Initialize();
        Seed(3);
        Host.OpenView();
        Log.Take();
        Observer.Observe('linked next ok', Format(Host.Linked.Next()));
        Observer.Observe('free next ok', Format(Host.Free.Next()));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('next linked', Host.Linked.ChildNo.Value);
        Observer.Observe('next free', Host.Free.FreeNo.Value);
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Observer.Observe('first free', Host.Free.FreeNo.Value);
        Host.Close();
        Observer.Expect('linked next ok', 'Yes');
        Observer.Expect('free next ok', 'Yes');
        Observer.Expect('next log', 'L.AGR12;L.AGR12;L.AGCR12;U.AGR2;U.AGR2;U.AGCR2;');
        Observer.Expect('next linked', '12');
        Observer.Expect('next free', '2');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', '');
        Observer.Expect('first linked', '12');
        Observer.Expect('first free', '2');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_Card_PartNextFirst()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP Card Host";
    begin
        // [Cell 19] Card host: the linked and the unlinked part moved to their next row, then the host's First
        Initialize();
        Seed(3);
        Host.OpenView();
        Log.Take();
        Observer.Observe('linked next ok', Format(Host.Linked.Next()));
        Observer.Observe('free next ok', Format(Host.Free.Next()));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('next linked', Host.Linked.ChildNo.Value);
        Observer.Observe('next free', Host.Free.FreeNo.Value);
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Observer.Observe('first free', Host.Free.FreeNo.Value);
        Host.Close();
        Observer.Expect('linked next ok', 'Yes');
        Observer.Expect('free next ok', 'Yes');
        Observer.Expect('next log', 'L.AGR12;L.AGR12;L.AGCR12;U.AGR2;U.AGR2;U.AGCR2;');
        Observer.Expect('next linked', '12');
        Observer.Expect('next free', '2');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first linked', '12');
        Observer.Expect('first free', '2');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_List_SingleRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP List Host";
    begin
        // [Cell 20] List host with one row: First, Last, Next
        Initialize();
        Seed(1);
        Host.OpenView();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('last ok', Format(Host.Last()));
        Observer.Observe('last log', Log.Take());
        Observer.Observe('next ok', Format(Host.Next()));
        Observer.Observe('next log', Log.Take());
        Host.Close();
        Observer.Expect('open log', 'H.AGR1;H.AGR1;H.AGCR1;S.AGCR;S.Sub;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;U.AGR1;U.AGR2;U.AGR1;U.AGR1;U.AGCR1;');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', '');
        Observer.Expect('last ok', 'Yes');
        Observer.Expect('last log', '');
        Observer.Expect('next ok', 'No');
        Observer.Expect('next log', '');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_Card_SingleRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP Card Host";
    begin
        // [Cell 21] Card host with one row: First, Last, Next
        Initialize();
        Seed(1);
        Host.OpenView();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('last ok', Format(Host.Last()));
        Observer.Observe('last log', Log.Take());
        Observer.Observe('next ok', Format(Host.Next()));
        Observer.Observe('next log', Log.Take());
        Host.Close();
        Observer.Expect('open log', 'H.AGR1;H.AGCR1;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;U.AGR1;U.AGR2;U.AGR1;U.AGR1;U.AGCR1;S.AGCR;S.Sub;');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('last ok', 'Yes');
        Observer.Expect('last log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('next ok', 'No');
        Observer.Expect('next log', '');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_Card_DirtyFirst()
    var
        Observer: Codeunit "Probe Observer";
        Parent: Record "ALT Parent";
        Host: TestPage "TP FSP Card Host";
    begin
        // [Cell 22] Card host: OpenEdit, a host field changed by SetValue, First on the current row
        Initialize();
        Seed(3);
        Host.OpenEdit();
        Log.Take();
        Host.ParentCode.SetValue('NEW');
        Observer.Observe('setvalue log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first code', Host.ParentCode.Value);
        Parent.Get(1);
        Observer.Observe('stored code', Parent."Code");
        Host.Close();
        Observer.Expect('setvalue log', '');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first code', 'NEW');
        Observer.Expect('stored code', 'NEW');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_List_DirtyFirst()
    var
        Observer: Codeunit "Probe Observer";
        Parent: Record "ALT Parent";
        Host: TestPage "TP FSP List Host";
    begin
        // [Cell 23] List host: OpenEdit, a host field changed by SetValue, First on the current row
        Initialize();
        Seed(3);
        Host.OpenEdit();
        Log.Take();
        Host.ParentCode.SetValue('NEW');
        Observer.Observe('setvalue log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first code', Host.ParentCode.Value);
        Parent.Get(1);
        Observer.Observe('stored code', Parent."Code");
        Host.Close();
        Observer.Expect('setvalue log', '');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', '');
        Observer.Expect('first code', 'NEW');
        Observer.Expect('stored code', 'P1');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_ListInfo_First()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP List Info Host";
    begin
        // [Cell 24] List host without triggers whose only part is the sourceless FactBox: OpenView, First
        Initialize();
        Seed(2);
        Host.OpenView();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Host.Close();
        Observer.Expect('open log', 'S.AGCR;S.Sub;');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', '');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_CardLinked_First()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP Card Linked Host";
    begin
        // [Cell 25] Card host whose only part is the linked ListPart: OpenView, First
        Initialize();
        Seed(2);
        Host.OpenView();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Host.Close();
        Observer.Expect('open log', 'H.AGR1;H.AGCR1;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first linked', '11');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_ListWide_FirstStays()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP List Wide Host";
    begin
        // [Cell 26] List host with the SubPageView, Code-link, const-link, own-view, hidden and extension CardPart parts:
        // OpenView, read every visible part, First on the current row
        Initialize();
        Seed(3);
        SeedCodeChild();
        Host.OpenView();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('open row', Host.ParentNo.Value);
        Observer.Observe('open view', Host.ViewPart.VNo.Value);
        Observer.Observe('open code', Host.CodeLink.KNo.Value);
        Observer.Observe('open const', Host.ConstLink.CNo.Value);
        Observer.Observe('open own', Host.OwnView.ONo.Value);
        Observer.Observe('open src', Host.SrcCard.DNo.Value);
        Observer.Observe('read log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first row', Host.ParentNo.Value);
        Observer.Observe('first view', Host.ViewPart.VNo.Value);
        Observer.Observe('first code', Host.CodeLink.KNo.Value);
        Observer.Observe('first own', Host.OwnView.ONo.Value);
        Observer.Observe('first src', Host.SrcCard.DNo.Value);
        Host.Close();
        Observer.Expect('open log', 'H.AGR1;H.AGR2;H.AGR3;H.AGR1;H.AGR1;H.AGCR1;D.AGR11;D.AGCR11;V.AGR11;V.AGR12;V.AGR21;V.AGR22;V.AGR31;V.AGR32;V.AGR11;V.AGR11;V.AGCR11;K.AGR91;K.AGR91;K.AGCR91;C.AGR11;C.AGR12;C.AGR11;C.AGR11;C.AGCR11;O.AGR12;O.AGR11;O.AGR12;O.AGR12;O.AGCR12;X.AGR11;X.AGR12;X.AGR11;X.AGR11;X.AGCR11;');
        Observer.Expect('open row', '1');
        Observer.Expect('open view', '11');
        Observer.Expect('open code', '91');
        Observer.Expect('open const', '11');
        Observer.Expect('open own', '12');
        Observer.Expect('open src', '11');
        Observer.Expect('read log', '');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', '');
        Observer.Expect('first row', '1');
        Observer.Expect('first view', '11');
        Observer.Expect('first code', '91');
        Observer.Expect('first own', '12');
        Observer.Expect('first src', '11');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_CardWide_FirstStays()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP Card Wide Host";
    begin
        // [Cell 27] Card host with the parts of cell 26: OpenView, read every visible part, First on the current row
        Initialize();
        Seed(3);
        SeedCodeChild();
        Host.OpenView();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('open row', Host.ParentNo.Value);
        Observer.Observe('open view', Host.ViewPart.VNo.Value);
        Observer.Observe('open code', Host.CodeLink.KNo.Value);
        Observer.Observe('open const', Host.ConstLink.CNo.Value);
        Observer.Observe('open own', Host.OwnView.ONo.Value);
        Observer.Observe('open src', Host.SrcCard.DNo.Value);
        Observer.Observe('read log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first row', Host.ParentNo.Value);
        Observer.Observe('first view', Host.ViewPart.VNo.Value);
        Observer.Observe('first code', Host.CodeLink.KNo.Value);
        Observer.Observe('first own', Host.OwnView.ONo.Value);
        Observer.Observe('first src', Host.SrcCard.DNo.Value);
        Host.Close();
        Observer.Expect('open log', 'H.AGR1;H.AGCR1;V.AGR11;V.AGR12;V.AGR21;V.AGR22;V.AGR31;V.AGR32;V.AGR11;V.AGR11;V.AGCR11;K.AGR91;K.AGR91;K.AGCR91;C.AGR11;C.AGR12;C.AGR11;C.AGR11;C.AGCR11;O.AGR12;O.AGR11;O.AGR12;O.AGR12;O.AGCR12;X.AGR11;X.AGR12;X.AGR11;X.AGR11;X.AGCR11;D.AGR11;D.AGCR11;');
        Observer.Expect('open row', '1');
        Observer.Expect('open view', '11');
        Observer.Expect('open code', '91');
        Observer.Expect('open const', '11');
        Observer.Expect('open own', '12');
        Observer.Expect('open src', '11');
        Observer.Expect('read log', '');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first row', '1');
        Observer.Expect('first view', '11');
        Observer.Expect('first code', '91');
        Observer.Expect('first own', '12');
        Observer.Expect('first src', '11');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_ListWide_LastStays()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP List Wide Host";
    begin
        // [Cell 28] List host with the parts of cell 26: OpenView, Last, then Last on the current row
        Initialize();
        Seed(3);
        SeedCodeChild();
        Host.OpenView();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('last ok', Format(Host.Last()));
        Observer.Observe('last log', Log.Take());
        Observer.Observe('last row', Host.ParentNo.Value);
        Observer.Observe('last own', Host.OwnView.ONo.Value);
        Observer.Observe('last2 ok', Format(Host.Last()));
        Observer.Observe('last2 log', Log.Take());
        Observer.Observe('last2 row', Host.ParentNo.Value);
        Observer.Observe('last2 own', Host.OwnView.ONo.Value);
        Host.Close();
        Observer.Expect('open log', 'H.AGR1;H.AGR2;H.AGR3;H.AGR1;H.AGR1;H.AGCR1;D.AGR11;D.AGCR11;V.AGR11;V.AGR12;V.AGR21;V.AGR22;V.AGR31;V.AGR32;V.AGR11;V.AGR11;V.AGCR11;K.AGR91;K.AGR91;K.AGCR91;C.AGR11;C.AGR12;C.AGR11;C.AGR11;C.AGCR11;O.AGR12;O.AGR11;O.AGR12;O.AGR12;O.AGCR12;X.AGR11;X.AGR12;X.AGR11;X.AGR11;X.AGCR11;');
        Observer.Expect('last ok', 'Yes');
        Observer.Expect('last log', 'H.AGR3;H.AGR3;H.AGCR3;D.AGR31;D.AGCR31;K.AGCR0;O.AGR31;O.AGR32;O.AGR31;O.AGR31;O.AGCR31;X.AGR31;X.AGR32;X.AGR31;X.AGR31;X.AGCR31;');
        Observer.Expect('last row', '3');
        Observer.Expect('last own', '31');
        Observer.Expect('last2 ok', 'Yes');
        Observer.Expect('last2 log', '');
        Observer.Expect('last2 row', '3');
        Observer.Expect('last2 own', '31');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_CardWide_NextFirst()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP Card Wide Host";
    begin
        // [Cell 29] Card host with the parts of cell 26: OpenView, Next, First back to the first row, First on it again
        Initialize();
        Seed(3);
        SeedCodeChild();
        Host.OpenView();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('next ok', Format(Host.Next()));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first row', Host.ParentNo.Value);
        Observer.Observe('first own', Host.OwnView.ONo.Value);
        Observer.Observe('first2 ok', Format(Host.First()));
        Observer.Observe('first2 log', Log.Take());
        Observer.Observe('first2 own', Host.OwnView.ONo.Value);
        Host.Close();
        Observer.Expect('open log', 'H.AGR1;H.AGCR1;V.AGR11;V.AGR12;V.AGR21;V.AGR22;V.AGR31;V.AGR32;V.AGR11;V.AGR11;V.AGCR11;K.AGR91;K.AGR91;K.AGCR91;C.AGR11;C.AGR12;C.AGR11;C.AGR11;C.AGCR11;O.AGR12;O.AGR11;O.AGR12;O.AGR12;O.AGCR12;X.AGR11;X.AGR12;X.AGR11;X.AGR11;X.AGCR11;D.AGR11;D.AGCR11;');
        Observer.Expect('next ok', 'Yes');
        Observer.Expect('next log', 'H.AGR2;H.AGCR2;K.AGCR0;O.AGR21;O.AGR22;O.AGR21;O.AGR21;O.AGCR21;X.AGR21;X.AGR22;X.AGR21;X.AGR21;X.AGCR21;D.AGR21;D.AGCR21;');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;K.AGR91;K.AGR91;K.AGCR91;O.AGR12;O.AGR11;O.AGR12;O.AGR12;O.AGCR12;X.AGR12;X.AGR11;X.AGR12;X.AGR12;X.AGCR12;D.AGR11;D.AGCR11;');
        Observer.Expect('first row', '1');
        Observer.Expect('first own', '12');
        Observer.Expect('first2 ok', 'Yes');
        Observer.Expect('first2 log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first2 own', '12');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_ListWide_EmptyFirst()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP List Wide Host";
    begin
        // [Cell 30] List host with the parts of cell 26 whose Code-linked part shows no row: OpenView, First on the current row
        Initialize();
        Seed(3);
        Host.OpenView();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('open code', Host.CodeLink.KNo.Value);
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first code', Host.CodeLink.KNo.Value);
        Observer.Observe('first own', Host.OwnView.ONo.Value);
        Host.Close();
        Observer.Expect('open log', 'H.AGR1;H.AGR2;H.AGR3;H.AGR1;H.AGR1;H.AGCR1;D.AGR11;D.AGCR11;V.AGR11;V.AGR12;V.AGR21;V.AGR22;V.AGR31;V.AGR32;V.AGR11;V.AGR11;V.AGCR11;K.AGCR0;C.AGR11;C.AGR12;C.AGR11;C.AGR11;C.AGCR11;O.AGR12;O.AGR11;O.AGR12;O.AGR12;O.AGCR12;X.AGR11;X.AGR12;X.AGR11;X.AGR11;X.AGCR11;');
        Observer.Expect('open code', '');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', '');
        Observer.Expect('first code', '');
        Observer.Expect('first own', '12');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_CardWide_EmptyFirst()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP Card Wide Host";
    begin
        // [Cell 31] Card host with the parts of cell 26 whose Code-linked part shows no row: OpenView, First on the current row
        Initialize();
        Seed(3);
        Host.OpenView();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('open code', Host.CodeLink.KNo.Value);
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first code', Host.CodeLink.KNo.Value);
        Observer.Observe('first own', Host.OwnView.ONo.Value);
        Host.Close();
        Observer.Expect('open log', 'H.AGR1;H.AGCR1;V.AGR11;V.AGR12;V.AGR21;V.AGR22;V.AGR31;V.AGR32;V.AGR11;V.AGR11;V.AGCR11;K.AGCR0;C.AGR11;C.AGR12;C.AGR11;C.AGR11;C.AGCR11;O.AGR12;O.AGR11;O.AGR12;O.AGR12;O.AGCR12;X.AGR11;X.AGR12;X.AGR11;X.AGR11;X.AGCR11;D.AGR11;D.AGCR11;');
        Observer.Expect('open code', '');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first code', '');
        Observer.Expect('first own', '12');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_Wks_LastStays()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP Wks Host";
    begin
        // [Cell 32] Worksheet host: Last moves to row 3, Last again stays, First moves back
        Initialize();
        Seed(3);
        Host.OpenView();
        Log.Take();
        Observer.Observe('last ok', Format(Host.Last()));
        Observer.Observe('last log', Log.Take());
        Observer.Observe('last linked', Host.Linked.ChildNo.Value);
        Observer.Observe('last2 ok', Format(Host.Last()));
        Observer.Observe('last2 log', Log.Take());
        Observer.Observe('last2 row', Host.ParentNo.Value);
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first row', Host.ParentNo.Value);
        Host.Close();
        Observer.Expect('last ok', 'Yes');
        Observer.Expect('last log', 'H.AGCR0;H.AGR3;H.AGR3;H.AGCR3;L.AGR31;L.AGR32;L.AGR31;L.AGR31;L.AGCR31;');
        Observer.Expect('last linked', '31');
        Observer.Expect('last2 ok', 'Yes');
        Observer.Expect('last2 log', 'H.AGCR0;H.AGCR0;H.AGR3;H.AGR3;H.AGCR3;');
        Observer.Expect('last2 row', '3');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGR1;H.AGCR1;L.AGR12;L.AGR11;L.AGR12;L.AGR12;L.AGCR12;');
        Observer.Expect('first row', '1');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_Doc_LastStays()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP Doc Host";
    begin
        // [Cell 33] Document host: Last moves to row 3, Last again stays, First moves back
        Initialize();
        Seed(3);
        Host.OpenView();
        Log.Take();
        Observer.Observe('last ok', Format(Host.Last()));
        Observer.Observe('last log', Log.Take());
        Observer.Observe('last linked', Host.Linked.ChildNo.Value);
        Observer.Observe('last2 ok', Format(Host.Last()));
        Observer.Observe('last2 log', Log.Take());
        Observer.Observe('last2 row', Host.ParentNo.Value);
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first row', Host.ParentNo.Value);
        Host.Close();
        Observer.Expect('last ok', 'Yes');
        Observer.Expect('last log', 'H.AGR3;H.AGCR3;L.AGR31;L.AGR32;L.AGR31;L.AGR31;L.AGCR31;');
        Observer.Expect('last linked', '31');
        Observer.Expect('last2 ok', 'No');
        Observer.Expect('last2 log', '');
        Observer.Expect('last2 row', '3');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;L.AGR12;L.AGR11;L.AGR12;L.AGR12;L.AGCR12;');
        Observer.Expect('first row', '1');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_ListPlus_LastStays()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP ListPlus Host";
    begin
        // [Cell 34] ListPlus host: Last moves to row 3, Last again stays, First moves back
        Initialize();
        Seed(3);
        Host.OpenView();
        Log.Take();
        Observer.Observe('last ok', Format(Host.Last()));
        Observer.Observe('last log', Log.Take());
        Observer.Observe('last linked', Host.Linked.ChildNo.Value);
        Observer.Observe('last2 ok', Format(Host.Last()));
        Observer.Observe('last2 log', Log.Take());
        Observer.Observe('last2 row', Host.ParentNo.Value);
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first row', Host.ParentNo.Value);
        Host.Close();
        Observer.Expect('last ok', 'Yes');
        Observer.Expect('last log', 'H.AGR3;H.AGCR3;L.AGR31;L.AGR32;L.AGR31;L.AGR31;L.AGCR31;');
        Observer.Expect('last linked', '31');
        Observer.Expect('last2 ok', 'No');
        Observer.Expect('last2 log', '');
        Observer.Expect('last2 row', '3');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;L.AGR12;L.AGR11;L.AGR12;L.AGR12;L.AGCR12;');
        Observer.Expect('first row', '1');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_Wks_SingleRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP Wks Host";
    begin
        // [Cell 35] Worksheet host with one row: First, Last, Next
        Initialize();
        Seed(1);
        Host.OpenView();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('last ok', Format(Host.Last()));
        Observer.Observe('last log', Log.Take());
        Observer.Observe('next ok', Format(Host.Next()));
        Observer.Observe('next log', Log.Take());
        Host.Close();
        Observer.Expect('open log', 'H.AGR1;H.AGR1;H.AGCR1;S.AGCR;S.Sub;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;U.AGR1;U.AGR2;U.AGR1;U.AGR1;U.AGCR1;');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', '');
        Observer.Expect('last ok', 'Yes');
        Observer.Expect('last log', 'H.AGCR0;H.AGR1;H.AGR1;H.AGCR1;');
        Observer.Expect('next ok', 'Yes');
        Observer.Expect('next log', 'H.AGCR0;S.AGCR;S.Sub;L.AGCR0;U.AGR1;U.AGR2;U.AGR1;U.AGR1;U.AGCR1;');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_Card_EditLastStays()
    var
        Observer: Codeunit "Probe Observer";
        Parent: Record "ALT Parent";
        Host: TestPage "TP FSP Card Host";
    begin
        // [Cell 36] Card host opened with OpenEdit: Last moves to row 3, Last again stays, First moves back
        Initialize();
        Seed(3);
        Host.OpenEdit();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('open row', Host.ParentNo.Value);
        Observer.Observe('last ok', Format(Host.Last()));
        Observer.Observe('last log', Log.Take());
        Observer.Observe('last row', Host.ParentNo.Value);
        Observer.Observe('last linked', Host.Linked.ChildNo.Value);
        Observer.Observe('last2 ok', Format(Host.Last()));
        Observer.Observe('last2 log', Log.Take());
        Observer.Observe('last2 row', Host.ParentNo.Value);
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first row', Host.ParentNo.Value);
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Host.Close();
        Observer.Observe('rows', Format(Parent.Count()));
        Observer.Expect('open log', 'H.AGR1;H.AGCR1;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;U.AGR1;U.AGR2;U.AGR1;U.AGR1;U.AGCR1;S.AGCR;S.Sub;');
        Observer.Expect('open row', '1');
        Observer.Expect('last ok', 'Yes');
        Observer.Expect('last log', 'H.AGR3;H.AGCR3;L.AGR31;L.AGR32;L.AGR31;L.AGR31;L.AGCR31;');
        Observer.Expect('last row', '3');
        Observer.Expect('last linked', '31');
        Observer.Expect('last2 ok', 'No');
        Observer.Expect('last2 log', '');
        Observer.Expect('last2 row', '3');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;L.AGR12;L.AGR11;L.AGR12;L.AGR12;L.AGCR12;');
        Observer.Expect('first row', '1');
        Observer.Expect('first linked', '12');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_Doc_EditLastStays()
    var
        Observer: Codeunit "Probe Observer";
        Parent: Record "ALT Parent";
        Host: TestPage "TP FSP Doc Host";
    begin
        // [Cell 37] Document host opened with OpenEdit: Last moves to row 3, Last again stays, First moves back
        Initialize();
        Seed(3);
        Host.OpenEdit();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('open row', Host.ParentNo.Value);
        Observer.Observe('last ok', Format(Host.Last()));
        Observer.Observe('last log', Log.Take());
        Observer.Observe('last row', Host.ParentNo.Value);
        Observer.Observe('last linked', Host.Linked.ChildNo.Value);
        Observer.Observe('last2 ok', Format(Host.Last()));
        Observer.Observe('last2 log', Log.Take());
        Observer.Observe('last2 row', Host.ParentNo.Value);
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first row', Host.ParentNo.Value);
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Host.Close();
        Observer.Observe('rows', Format(Parent.Count()));
        Observer.Expect('open log', 'H.AGR1;H.AGCR1;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;U.AGR1;U.AGR2;U.AGR1;U.AGR1;U.AGCR1;S.AGCR;S.Sub;');
        Observer.Expect('open row', '1');
        Observer.Expect('last ok', 'Yes');
        Observer.Expect('last log', 'H.AGR3;H.AGCR3;L.AGR31;L.AGR32;L.AGR31;L.AGR31;L.AGCR31;');
        Observer.Expect('last row', '3');
        Observer.Expect('last linked', '31');
        Observer.Expect('last2 ok', 'No');
        Observer.Expect('last2 log', '');
        Observer.Expect('last2 row', '3');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;L.AGR12;L.AGR11;L.AGR12;L.AGR12;L.AGCR12;');
        Observer.Expect('first row', '1');
        Observer.Expect('first linked', '12');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_ListPlus_EditLastStays()
    var
        Observer: Codeunit "Probe Observer";
        Parent: Record "ALT Parent";
        Host: TestPage "TP FSP ListPlus Host";
    begin
        // [Cell 38] ListPlus host opened with OpenEdit: Last moves to row 3, Last again stays, First moves back
        Initialize();
        Seed(3);
        Host.OpenEdit();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('open row', Host.ParentNo.Value);
        Observer.Observe('last ok', Format(Host.Last()));
        Observer.Observe('last log', Log.Take());
        Observer.Observe('last row', Host.ParentNo.Value);
        Observer.Observe('last linked', Host.Linked.ChildNo.Value);
        Observer.Observe('last2 ok', Format(Host.Last()));
        Observer.Observe('last2 log', Log.Take());
        Observer.Observe('last2 row', Host.ParentNo.Value);
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first row', Host.ParentNo.Value);
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Host.Close();
        Observer.Observe('rows', Format(Parent.Count()));
        Observer.Expect('open log', 'H.AGR1;H.AGCR1;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;U.AGR1;U.AGR2;U.AGR1;U.AGR1;U.AGCR1;S.AGCR;S.Sub;');
        Observer.Expect('open row', '1');
        Observer.Expect('last ok', 'Yes');
        Observer.Expect('last log', 'H.AGR3;H.AGCR3;L.AGR31;L.AGR32;L.AGR31;L.AGR31;L.AGCR31;');
        Observer.Expect('last row', '3');
        Observer.Expect('last linked', '31');
        Observer.Expect('last2 ok', 'No');
        Observer.Expect('last2 log', '');
        Observer.Expect('last2 row', '3');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;L.AGR12;L.AGR11;L.AGR12;L.AGR12;L.AGCR12;');
        Observer.Expect('first row', '1');
        Observer.Expect('first linked', '12');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_Card_NewLastStays()
    var
        Observer: Codeunit "Probe Observer";
        Parent: Record "ALT Parent";
        Host: TestPage "TP FSP Card Host";
    begin
        // [Cell 39] Card host opened with OpenNew: Last, Last again, First
        Initialize();
        Seed(3);
        Host.OpenNew();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('open row', Host.ParentNo.Value);
        Observer.Observe('last ok', Format(Host.Last()));
        Observer.Observe('last log', Log.Take());
        Observer.Observe('last row', Host.ParentNo.Value);
        Observer.Observe('last linked', Host.Linked.ChildNo.Value);
        Observer.Observe('last2 ok', Format(Host.Last()));
        Observer.Observe('last2 log', Log.Take());
        Observer.Observe('last2 row', Host.ParentNo.Value);
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first row', Host.ParentNo.Value);
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Host.Close();
        Observer.Observe('rows', Format(Parent.Count()));
        Observer.Expect('open log', 'H.AGCR0;L.AGCR0;U.AGR1;U.AGR2;U.AGR1;U.AGR1;U.AGCR1;S.AGCR;S.Sub;');
        Observer.Expect('open row', '0');
        Observer.Expect('last ok', 'No');
        Observer.Expect('last log', '');
        Observer.Expect('last row', '0');
        Observer.Expect('last linked', '');
        Observer.Expect('last2 ok', 'No');
        Observer.Expect('last2 log', '');
        Observer.Expect('last2 row', '0');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR0;H.AGCR0;');
        Observer.Expect('first row', '0');
        Observer.Expect('first linked', '');
        Observer.Expect('rows', '4');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_Doc_NewLastStays()
    var
        Observer: Codeunit "Probe Observer";
        Parent: Record "ALT Parent";
        Host: TestPage "TP FSP Doc Host";
    begin
        // [Cell 40] Document host opened with OpenNew: Last, Last again, First
        Initialize();
        Seed(3);
        Host.OpenNew();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('open row', Host.ParentNo.Value);
        Observer.Observe('last ok', Format(Host.Last()));
        Observer.Observe('last log', Log.Take());
        Observer.Observe('last row', Host.ParentNo.Value);
        Observer.Observe('last linked', Host.Linked.ChildNo.Value);
        Observer.Observe('last2 ok', Format(Host.Last()));
        Observer.Observe('last2 log', Log.Take());
        Observer.Observe('last2 row', Host.ParentNo.Value);
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first row', Host.ParentNo.Value);
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Host.Close();
        Observer.Observe('rows', Format(Parent.Count()));
        Observer.Expect('open log', 'H.AGCR0;L.AGCR0;U.AGR1;U.AGR2;U.AGR1;U.AGR1;U.AGCR1;S.AGCR;S.Sub;');
        Observer.Expect('open row', '0');
        Observer.Expect('last ok', 'No');
        Observer.Expect('last log', '');
        Observer.Expect('last row', '0');
        Observer.Expect('last linked', '');
        Observer.Expect('last2 ok', 'No');
        Observer.Expect('last2 log', '');
        Observer.Expect('last2 row', '0');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR0;H.AGCR0;');
        Observer.Expect('first row', '0');
        Observer.Expect('first linked', '');
        Observer.Expect('rows', '4');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_ListPlus_NewLastStays()
    var
        Observer: Codeunit "Probe Observer";
        Parent: Record "ALT Parent";
        Host: TestPage "TP FSP ListPlus Host";
    begin
        // [Cell 41] ListPlus host opened with OpenNew: Last, Last again, First
        Initialize();
        Seed(3);
        Host.OpenNew();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('open row', Host.ParentNo.Value);
        Observer.Observe('last ok', Format(Host.Last()));
        Observer.Observe('last log', Log.Take());
        Observer.Observe('last row', Host.ParentNo.Value);
        Observer.Observe('last linked', Host.Linked.ChildNo.Value);
        Observer.Observe('last2 ok', Format(Host.Last()));
        Observer.Observe('last2 log', Log.Take());
        Observer.Observe('last2 row', Host.ParentNo.Value);
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first row', Host.ParentNo.Value);
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Host.Close();
        Observer.Observe('rows', Format(Parent.Count()));
        Observer.Expect('open log', 'H.AGCR0;L.AGCR0;U.AGR1;U.AGR2;U.AGR1;U.AGR1;U.AGCR1;S.AGCR;S.Sub;');
        Observer.Expect('open row', '0');
        Observer.Expect('last ok', 'No');
        Observer.Expect('last log', '');
        Observer.Expect('last row', '0');
        Observer.Expect('last linked', '');
        Observer.Expect('last2 ok', 'No');
        Observer.Expect('last2 log', '');
        Observer.Expect('last2 row', '0');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR0;H.AGCR0;');
        Observer.Expect('first row', '0');
        Observer.Expect('first linked', '');
        Observer.Expect('rows', '4');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_Card_EditSingleRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP Card Host";
    begin
        // [Cell 42] Card host with one row opened with OpenEdit: First, Last, Next
        Initialize();
        Seed(1);
        Host.OpenEdit();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('last ok', Format(Host.Last()));
        Observer.Observe('last log', Log.Take());
        Observer.Observe('last row', Host.ParentNo.Value);
        Observer.Observe('next ok', Format(Host.Next()));
        Observer.Observe('next log', Log.Take());
        Host.Close();
        Observer.Expect('open log', 'H.AGR1;H.AGCR1;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;U.AGR1;U.AGR2;U.AGR1;U.AGR1;U.AGCR1;S.AGCR;S.Sub;');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('last ok', 'Yes');
        Observer.Expect('last log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('last row', '1');
        Observer.Expect('next ok', 'No');
        Observer.Expect('next log', '');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_Wks_EditLastStays()
    var
        Observer: Codeunit "Probe Observer";
        Parent: Record "ALT Parent";
        Host: TestPage "TP FSP Wks Host";
    begin
        // [Cell 43] Worksheet host opened with OpenEdit: Last moves to row 3, Last again stays, First moves back
        Initialize();
        Seed(3);
        Host.OpenEdit();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('open row', Host.ParentNo.Value);
        Observer.Observe('last ok', Format(Host.Last()));
        Observer.Observe('last log', Log.Take());
        Observer.Observe('last row', Host.ParentNo.Value);
        Observer.Observe('last linked', Host.Linked.ChildNo.Value);
        Observer.Observe('last2 ok', Format(Host.Last()));
        Observer.Observe('last2 log', Log.Take());
        Observer.Observe('last2 row', Host.ParentNo.Value);
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first row', Host.ParentNo.Value);
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Host.Close();
        Observer.Observe('rows', Format(Parent.Count()));
        Observer.Expect('open log', 'H.AGR1;H.AGR2;H.AGR3;H.AGR1;H.AGR1;H.AGCR1;S.AGCR;S.Sub;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;U.AGR1;U.AGR2;U.AGR1;U.AGR1;U.AGCR1;');
        Observer.Expect('open row', '1');
        Observer.Expect('last ok', 'Yes');
        Observer.Expect('last log', 'H.AGCR0;H.AGR3;H.AGR3;H.AGCR3;L.AGR31;L.AGR32;L.AGR31;L.AGR31;L.AGCR31;');
        Observer.Expect('last row', '3');
        Observer.Expect('last linked', '31');
        Observer.Expect('last2 ok', 'Yes');
        Observer.Expect('last2 log', 'H.AGCR0;H.AGCR0;H.AGR3;H.AGR3;H.AGCR3;');
        Observer.Expect('last2 row', '3');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGR1;H.AGCR1;L.AGR12;L.AGR11;L.AGR12;L.AGR12;L.AGCR12;');
        Observer.Expect('first row', '1');
        Observer.Expect('first linked', '12');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_WksNoInsert_LastStays()
    var
        Observer: Codeunit "Probe Observer";
        Parent: Record "ALT Parent";
        Host: TestPage "TP FSP Wks NoInsert Host";
    begin
        // [Cell 44] Worksheet host with InsertAllowed = false: Last moves to row 3, Last again stays, First moves back
        Initialize();
        Seed(3);
        Host.OpenView();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('open row', Host.ParentNo.Value);
        Observer.Observe('last ok', Format(Host.Last()));
        Observer.Observe('last log', Log.Take());
        Observer.Observe('last row', Host.ParentNo.Value);
        Observer.Observe('last linked', Host.Linked.ChildNo.Value);
        Observer.Observe('last2 ok', Format(Host.Last()));
        Observer.Observe('last2 log', Log.Take());
        Observer.Observe('last2 row', Host.ParentNo.Value);
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first row', Host.ParentNo.Value);
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Host.Close();
        Observer.Observe('rows', Format(Parent.Count()));
        Observer.Expect('open log', 'H.AGR1;H.AGR2;H.AGR3;H.AGR1;H.AGR1;H.AGCR1;S.AGCR;S.Sub;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;U.AGR1;U.AGR2;U.AGR1;U.AGR1;U.AGCR1;');
        Observer.Expect('open row', '1');
        Observer.Expect('last ok', 'Yes');
        Observer.Expect('last log', 'H.AGR3;H.AGR3;H.AGCR3;L.AGR31;L.AGR32;L.AGR31;L.AGR31;L.AGCR31;');
        Observer.Expect('last row', '3');
        Observer.Expect('last linked', '31');
        Observer.Expect('last2 ok', 'Yes');
        Observer.Expect('last2 log', '');
        Observer.Expect('last2 row', '3');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGR1;H.AGCR1;L.AGR12;L.AGR11;L.AGR12;L.AGR12;L.AGCR12;');
        Observer.Expect('first row', '1');
        Observer.Expect('first linked', '12');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_WksReadOnly_LastStays()
    var
        Observer: Codeunit "Probe Observer";
        Parent: Record "ALT Parent";
        Host: TestPage "TP FSP Wks ReadOnly Host";
    begin
        // [Cell 45] Worksheet host with Editable = false: Last moves to row 3, Last again stays, First moves back
        Initialize();
        Seed(3);
        Host.OpenView();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('open row', Host.ParentNo.Value);
        Observer.Observe('last ok', Format(Host.Last()));
        Observer.Observe('last log', Log.Take());
        Observer.Observe('last row', Host.ParentNo.Value);
        Observer.Observe('last linked', Host.Linked.ChildNo.Value);
        Observer.Observe('last2 ok', Format(Host.Last()));
        Observer.Observe('last2 log', Log.Take());
        Observer.Observe('last2 row', Host.ParentNo.Value);
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first row', Host.ParentNo.Value);
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Host.Close();
        Observer.Observe('rows', Format(Parent.Count()));
        Observer.Expect('open log', 'H.AGR1;H.AGR2;H.AGR3;H.AGR1;H.AGR1;H.AGCR1;S.AGCR;S.Sub;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;U.AGR1;U.AGR2;U.AGR1;U.AGR1;U.AGCR1;');
        Observer.Expect('open row', '1');
        Observer.Expect('last ok', 'Yes');
        Observer.Expect('last log', 'H.AGR3;H.AGR3;H.AGCR3;L.AGR31;L.AGR32;L.AGR31;L.AGR31;L.AGCR31;');
        Observer.Expect('last row', '3');
        Observer.Expect('last linked', '31');
        Observer.Expect('last2 ok', 'Yes');
        Observer.Expect('last2 log', '');
        Observer.Expect('last2 row', '3');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGR1;H.AGCR1;L.AGR12;L.AGR11;L.AGR12;L.AGR12;L.AGCR12;');
        Observer.Expect('first row', '1');
        Observer.Expect('first linked', '12');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_WksNoInsert_SingleRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP Wks NoInsert Host";
    begin
        // [Cell 46] Worksheet host with InsertAllowed = false and one row: First, Last, Next
        Initialize();
        Seed(1);
        Host.OpenView();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('last ok', Format(Host.Last()));
        Observer.Observe('last log', Log.Take());
        Observer.Observe('last row', Host.ParentNo.Value);
        Observer.Observe('next ok', Format(Host.Next()));
        Observer.Observe('next log', Log.Take());
        Host.Close();
        Observer.Expect('open log', 'H.AGR1;H.AGR1;H.AGCR1;S.AGCR;S.Sub;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;U.AGR1;U.AGR2;U.AGR1;U.AGR1;U.AGCR1;');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', '');
        Observer.Expect('last ok', 'Yes');
        Observer.Expect('last log', '');
        Observer.Expect('last row', '1');
        Observer.Expect('next ok', 'No');
        Observer.Expect('next log', '');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_List_ViewDirtyFirst()
    var
        Observer: Codeunit "Probe Observer";
        Parent: Record "ALT Parent";
        Host: TestPage "TP FSP List Host";
    begin
        // [Cell 47] List host opened with OpenView: SetValue on a host field, First on the current row
        Initialize();
        Seed(3);
        Host.OpenView();
        Log.Take();
        Host.ParentCode.SetValue('NEW');
        Observer.Observe('setvalue log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first code', Host.ParentCode.Value);
        Parent.Get(1);
        Observer.Observe('stored code', Parent."Code");
        Host.Close();
        Observer.Expect('setvalue log', '');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', '');
        Observer.Expect('first code', 'NEW');
        Observer.Expect('stored code', 'P1');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_Wks_DirtyFirst()
    var
        Observer: Codeunit "Probe Observer";
        Parent: Record "ALT Parent";
        Host: TestPage "TP FSP Wks Host";
    begin
        // [Cell 48] Worksheet host opened with OpenEdit: First on the current row; a host field changed by SetValue, First again
        Initialize();
        Seed(3);
        Host.OpenEdit();
        Log.Take();
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Host.ParentCode.SetValue('NEW');
        Observer.Observe('setvalue log', Log.Take());
        Observer.Observe('first2 ok', Format(Host.First()));
        Observer.Observe('first2 log', Log.Take());
        Observer.Observe('first2 code', Host.ParentCode.Value);
        Parent.Get(1);
        Observer.Observe('stored code', Parent."Code");
        Host.Close();
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', '');
        Observer.Expect('setvalue log', '');
        Observer.Expect('first2 ok', 'Yes');
        Observer.Expect('first2 log', '');
        Observer.Expect('first2 code', 'NEW');
        Observer.Expect('stored code', 'P1');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_Doc_DirtyFirst()
    var
        Observer: Codeunit "Probe Observer";
        Parent: Record "ALT Parent";
        Host: TestPage "TP FSP Doc Host";
    begin
        // [Cell 49] Document host opened with OpenEdit: First on the current row; a host field changed by SetValue, First again
        Initialize();
        Seed(3);
        Host.OpenEdit();
        Log.Take();
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Host.ParentCode.SetValue('NEW');
        Observer.Observe('setvalue log', Log.Take());
        Observer.Observe('first2 ok', Format(Host.First()));
        Observer.Observe('first2 log', Log.Take());
        Observer.Observe('first2 code', Host.ParentCode.Value);
        Parent.Get(1);
        Observer.Observe('stored code', Parent."Code");
        Host.Close();
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('setvalue log', '');
        Observer.Expect('first2 ok', 'Yes');
        Observer.Expect('first2 log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first2 code', 'NEW');
        Observer.Expect('stored code', 'NEW');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_ListPlus_DirtyFirst()
    var
        Observer: Codeunit "Probe Observer";
        Parent: Record "ALT Parent";
        Host: TestPage "TP FSP ListPlus Host";
    begin
        // [Cell 50] ListPlus host opened with OpenEdit: First on the current row; a host field changed by SetValue, First again
        Initialize();
        Seed(3);
        Host.OpenEdit();
        Log.Take();
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Host.ParentCode.SetValue('NEW');
        Observer.Observe('setvalue log', Log.Take());
        Observer.Observe('first2 ok', Format(Host.First()));
        Observer.Observe('first2 log', Log.Take());
        Observer.Observe('first2 code', Host.ParentCode.Value);
        Parent.Get(1);
        Observer.Observe('stored code', Parent."Code");
        Host.Close();
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('setvalue log', '');
        Observer.Expect('first2 ok', 'Yes');
        Observer.Expect('first2 log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first2 code', 'NEW');
        Observer.Expect('stored code', 'NEW');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_List_NewDirtyFirst()
    var
        Observer: Codeunit "Probe Observer";
        Parent: Record "ALT Parent";
        Host: TestPage "TP FSP List Host";
    begin
        // [Cell 51] List host opened with OpenNew: SetValue on a host field of the new line, First
        Initialize();
        Seed(3);
        Host.OpenNew();
        Observer.Observe('open log', Log.Take());
        Host.ParentCode.SetValue('NEW');
        Observer.Observe('setvalue log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first row', Host.ParentNo.Value);
        Observer.Observe('first code', Host.ParentCode.Value);
        Observer.Observe('first2 ok', Format(Host.First()));
        Observer.Observe('first2 log', Log.Take());
        Host.Close();
        Observer.Observe('rows', Format(Parent.Count()));
        Parent.SetRange("Code", 'NEW');
        Observer.Observe('new rows', Format(Parent.Count()));
        Observer.Expect('open log', 'H.AGCR0;S.AGCR;S.Sub;L.AGCR0;U.AGR1;U.AGR2;U.AGR1;U.AGR1;U.AGCR1;');
        Observer.Expect('setvalue log', '');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', '');
        Observer.Expect('first row', '0');
        Observer.Expect('first code', 'NEW');
        Observer.Expect('first2 ok', 'Yes');
        Observer.Expect('first2 log', '');
        Observer.Expect('rows', '4');
        Observer.Expect('new rows', '1');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_Doc_PartNextFirst()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP Doc Host";
    begin
        // [Cell 52] Document host: the linked and the unlinked part moved to their next row, then the host's First
        Initialize();
        Seed(3);
        Host.OpenView();
        Log.Take();
        Observer.Observe('linked next ok', Format(Host.Linked.Next()));
        Observer.Observe('free next ok', Format(Host.Free.Next()));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('next linked', Host.Linked.ChildNo.Value);
        Observer.Observe('next free', Host.Free.FreeNo.Value);
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Observer.Observe('first free', Host.Free.FreeNo.Value);
        Host.Close();
        Observer.Expect('linked next ok', 'Yes');
        Observer.Expect('free next ok', 'Yes');
        Observer.Expect('next log', 'L.AGR12;L.AGR12;L.AGCR12;U.AGR2;U.AGR2;U.AGCR2;');
        Observer.Expect('next linked', '12');
        Observer.Expect('next free', '2');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first linked', '12');
        Observer.Expect('first free', '2');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_ListPlus_PartNextFirst()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP ListPlus Host";
    begin
        // [Cell 53] ListPlus host: the linked and the unlinked part moved to their next row, then the host's First
        Initialize();
        Seed(3);
        Host.OpenView();
        Log.Take();
        Observer.Observe('linked next ok', Format(Host.Linked.Next()));
        Observer.Observe('free next ok', Format(Host.Free.Next()));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('next linked', Host.Linked.ChildNo.Value);
        Observer.Observe('next free', Host.Free.FreeNo.Value);
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Observer.Observe('first free', Host.Free.FreeNo.Value);
        Host.Close();
        Observer.Expect('linked next ok', 'Yes');
        Observer.Expect('free next ok', 'Yes');
        Observer.Expect('next log', 'L.AGR12;L.AGR12;L.AGCR12;U.AGR2;U.AGR2;U.AGCR2;');
        Observer.Expect('next linked', '12');
        Observer.Expect('next free', '2');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first linked', '12');
        Observer.Expect('first free', '2');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_Wks_PartNextFirst()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP Wks Host";
    begin
        // [Cell 54] Worksheet host: the linked and the unlinked part moved to their next row, then the host's First
        Initialize();
        Seed(3);
        Host.OpenView();
        Log.Take();
        Observer.Observe('linked next ok', Format(Host.Linked.Next()));
        Observer.Observe('free next ok', Format(Host.Free.Next()));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('next linked', Host.Linked.ChildNo.Value);
        Observer.Observe('next free', Host.Free.FreeNo.Value);
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Observer.Observe('first free', Host.Free.FreeNo.Value);
        Host.Close();
        Observer.Expect('linked next ok', 'Yes');
        Observer.Expect('free next ok', 'Yes');
        Observer.Expect('next log', 'L.AGR12;L.AGR12;L.AGCR12;U.AGR2;U.AGR2;U.AGCR2;');
        Observer.Expect('next linked', '12');
        Observer.Expect('next free', '2');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', '');
        Observer.Expect('first linked', '12');
        Observer.Expect('first free', '2');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_List_EditPartNextFirst()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP List Host";
    begin
        // [Cell 55] List host opened with OpenEdit: the linked and the unlinked part moved to their next row, then the host's First
        Initialize();
        Seed(3);
        Host.OpenEdit();
        Log.Take();
        Observer.Observe('linked next ok', Format(Host.Linked.Next()));
        Observer.Observe('free next ok', Format(Host.Free.Next()));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('next linked', Host.Linked.ChildNo.Value);
        Observer.Observe('next free', Host.Free.FreeNo.Value);
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Observer.Observe('first free', Host.Free.FreeNo.Value);
        Host.Close();
        Observer.Expect('linked next ok', 'Yes');
        Observer.Expect('free next ok', 'Yes');
        Observer.Expect('next log', 'L.AGR12;L.AGR12;L.AGCR12;U.AGR2;U.AGR2;U.AGCR2;');
        Observer.Expect('next linked', '12');
        Observer.Expect('next free', '2');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', '');
        Observer.Expect('first linked', '12');
        Observer.Expect('first free', '2');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_Card_EditPartNextFirst()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP Card Host";
    begin
        // [Cell 56] Card host opened with OpenEdit: the linked and the unlinked part moved to their next row, then the host's First
        Initialize();
        Seed(3);
        Host.OpenEdit();
        Log.Take();
        Observer.Observe('linked next ok', Format(Host.Linked.Next()));
        Observer.Observe('free next ok', Format(Host.Free.Next()));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('next linked', Host.Linked.ChildNo.Value);
        Observer.Observe('next free', Host.Free.FreeNo.Value);
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Observer.Observe('first free', Host.Free.FreeNo.Value);
        Host.Close();
        Observer.Expect('linked next ok', 'Yes');
        Observer.Expect('free next ok', 'Yes');
        Observer.Expect('next log', 'L.AGR12;L.AGR12;L.AGCR12;U.AGR2;U.AGR2;U.AGCR2;');
        Observer.Expect('next linked', '12');
        Observer.Expect('next free', '2');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first linked', '12');
        Observer.Expect('first free', '2');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_List_PartNextLast()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP List Host";
    begin
        // [Cell 57] List host: Last moves to row 3, the linked and the unlinked part moved to their next row, then the host's Last again
        Initialize();
        Seed(3);
        Host.OpenView();
        Log.Take();
        Observer.Observe('last ok', Format(Host.Last()));
        Observer.Observe('last log', Log.Take());
        Observer.Observe('linked next ok', Format(Host.Linked.Next()));
        Observer.Observe('free next ok', Format(Host.Free.Next()));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('next linked', Host.Linked.ChildNo.Value);
        Observer.Observe('next free', Host.Free.FreeNo.Value);
        Observer.Observe('last ok', Format(Host.Last()));
        Observer.Observe('last log', Log.Take());
        Observer.Observe('last linked', Host.Linked.ChildNo.Value);
        Observer.Observe('last free', Host.Free.FreeNo.Value);
        Host.Close();
        Observer.Expect('last ok', 'Yes');
        Observer.Expect('last log', 'H.AGR3;H.AGR3;H.AGCR3;L.AGR31;L.AGR32;L.AGR31;L.AGR31;L.AGCR31;');
        Observer.Expect('linked next ok', 'Yes');
        Observer.Expect('free next ok', 'Yes');
        Observer.Expect('next log', 'L.AGR32;L.AGR32;L.AGCR32;U.AGR2;U.AGR2;U.AGCR2;');
        Observer.Expect('next linked', '32');
        Observer.Expect('next free', '2');
        Observer.Expect('last ok', 'Yes');
        Observer.Expect('last log', '');
        Observer.Expect('last linked', '32');
        Observer.Expect('last free', '2');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_NoType_OpenViewFirst()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP NoType Host";
    begin
        // [Cell 58] Host without a PageType: OpenView, First on the current row, First again
        Initialize();
        Seed(3);
        Host.OpenView();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('open row', Host.ParentNo.Value);
        Observer.Observe('open linked', Host.Linked.ChildNo.Value);
        Observer.Observe('open free', Host.Free.FreeNo.Value);
        Observer.Observe('read log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first row', Host.ParentNo.Value);
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Observer.Observe('first2 ok', Format(Host.First()));
        Observer.Observe('first2 log', Log.Take());
        Host.Close();
        Observer.Expect('open log', 'H.AGR1;H.AGCR1;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;U.AGR1;U.AGR2;U.AGR1;U.AGR1;U.AGCR1;S.AGCR;S.Sub;');
        Observer.Expect('open row', '1');
        Observer.Expect('open linked', '11');
        Observer.Expect('open free', '1');
        Observer.Expect('read log', '');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first row', '1');
        Observer.Expect('first linked', '11');
        Observer.Expect('first2 ok', 'Yes');
        Observer.Expect('first2 log', 'H.AGR1;H.AGCR1;');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_NoType_OpenEditFirst()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP NoType Host";
    begin
        // [Cell 59] Host without a PageType: OpenEdit, First on the current row
        Initialize();
        Seed(3);
        Host.OpenEdit();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Host.Close();
        Observer.Expect('open log', 'H.AGR1;H.AGCR1;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;U.AGR1;U.AGR2;U.AGR1;U.AGR1;U.AGCR1;S.AGCR;S.Sub;');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first linked', '11');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_NoType_LastStays()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP NoType Host";
    begin
        // [Cell 60] Host without a PageType: Last moves to row 3, Last again stays, First moves back
        Initialize();
        Seed(3);
        Host.OpenView();
        Log.Take();
        Observer.Observe('last ok', Format(Host.Last()));
        Observer.Observe('last log', Log.Take());
        Observer.Observe('last row', Host.ParentNo.Value);
        Observer.Observe('last linked', Host.Linked.ChildNo.Value);
        Observer.Observe('last2 ok', Format(Host.Last()));
        Observer.Observe('last2 log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first row', Host.ParentNo.Value);
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Host.Close();
        Observer.Expect('last ok', 'Yes');
        Observer.Expect('last log', 'H.AGR3;H.AGCR3;L.AGR31;L.AGR32;L.AGR31;L.AGR31;L.AGCR31;');
        Observer.Expect('last row', '3');
        Observer.Expect('last linked', '31');
        Observer.Expect('last2 ok', 'No');
        Observer.Expect('last2 log', '');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;L.AGR12;L.AGR11;L.AGR12;L.AGR12;L.AGCR12;');
        Observer.Expect('first row', '1');
        Observer.Expect('first linked', '12');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_NoType_EditLastStays()
    var
        Observer: Codeunit "Probe Observer";
        Parent: Record "ALT Parent";
        Host: TestPage "TP FSP NoType Host";
    begin
        // [Cell 61] Host without a PageType opened with OpenEdit: Last moves to row 3, Last again stays, First moves back
        Initialize();
        Seed(3);
        Host.OpenEdit();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('open row', Host.ParentNo.Value);
        Observer.Observe('last ok', Format(Host.Last()));
        Observer.Observe('last log', Log.Take());
        Observer.Observe('last row', Host.ParentNo.Value);
        Observer.Observe('last linked', Host.Linked.ChildNo.Value);
        Observer.Observe('last2 ok', Format(Host.Last()));
        Observer.Observe('last2 log', Log.Take());
        Observer.Observe('last2 row', Host.ParentNo.Value);
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first row', Host.ParentNo.Value);
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Host.Close();
        Observer.Observe('rows', Format(Parent.Count()));
        Observer.Expect('open log', 'H.AGR1;H.AGCR1;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;U.AGR1;U.AGR2;U.AGR1;U.AGR1;U.AGCR1;S.AGCR;S.Sub;');
        Observer.Expect('open row', '1');
        Observer.Expect('last ok', 'Yes');
        Observer.Expect('last log', 'H.AGR3;H.AGCR3;L.AGR31;L.AGR32;L.AGR31;L.AGR31;L.AGCR31;');
        Observer.Expect('last row', '3');
        Observer.Expect('last linked', '31');
        Observer.Expect('last2 ok', 'No');
        Observer.Expect('last2 log', '');
        Observer.Expect('last2 row', '3');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;L.AGR12;L.AGR11;L.AGR12;L.AGR12;L.AGCR12;');
        Observer.Expect('first row', '1');
        Observer.Expect('first linked', '12');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_NoType_PartNextFirst()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP NoType Host";
    begin
        // [Cell 62] Host without a PageType: the linked and the unlinked part moved to their next row, then the host's First
        Initialize();
        Seed(3);
        Host.OpenView();
        Log.Take();
        Observer.Observe('linked next ok', Format(Host.Linked.Next()));
        Observer.Observe('free next ok', Format(Host.Free.Next()));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('next linked', Host.Linked.ChildNo.Value);
        Observer.Observe('next free', Host.Free.FreeNo.Value);
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Observer.Observe('first free', Host.Free.FreeNo.Value);
        Host.Close();
        Observer.Expect('linked next ok', 'Yes');
        Observer.Expect('free next ok', 'Yes');
        Observer.Expect('next log', 'L.AGR12;L.AGR12;L.AGCR12;U.AGR2;U.AGR2;U.AGCR2;');
        Observer.Expect('next linked', '12');
        Observer.Expect('next free', '2');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first linked', '12');
        Observer.Expect('first free', '2');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_NoType_DirtyFirst()
    var
        Observer: Codeunit "Probe Observer";
        Parent: Record "ALT Parent";
        Host: TestPage "TP FSP NoType Host";
    begin
        // [Cell 63] Host without a PageType: OpenEdit, a host field changed by SetValue, First on the current row
        Initialize();
        Seed(3);
        Host.OpenEdit();
        Log.Take();
        Host.ParentCode.SetValue('NEW');
        Observer.Observe('setvalue log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first code', Host.ParentCode.Value);
        Parent.Get(1);
        Observer.Observe('stored code', Parent."Code");
        Host.Close();
        Observer.Expect('setvalue log', '');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first code', 'NEW');
        Observer.Expect('stored code', 'NEW');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_List_PartNewFirst()
    var
        Observer: Codeunit "Probe Observer";
        Child: Record "ALT Child";
        Host: TestPage "TP FSP List Host";
    begin
        // [Cell 64] List host opened with OpenEdit: the linked part moved onto a new line with New, then the host's First
        Initialize();
        Seed(3);
        Host.OpenEdit();
        Log.Take();
        Host.Linked.New();
        Observer.Observe('new log', Log.Take());
        Observer.Observe('new linked', Host.Linked.ChildNo.Value);
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Observer.Observe('first free', Host.Free.FreeNo.Value);
        Child.SetRange("Parent Entry No.", 1);
        Observer.Observe('stored children', Format(Child.Count()));
        Host.Close();
        Observer.Expect('new log', 'L.AGCR0;');
        Observer.Expect('new linked', '0');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', '');
        Observer.Expect('first linked', '0');
        Observer.Expect('first free', '1');
        Observer.Expect('stored children', '2');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_Card_PartNewFirst()
    var
        Observer: Codeunit "Probe Observer";
        Child: Record "ALT Child";
        Host: TestPage "TP FSP Card Host";
    begin
        // [Cell 65] Card host opened with OpenEdit: the linked part moved onto a new line with New, then the host's First
        Initialize();
        Seed(3);
        Host.OpenEdit();
        Log.Take();
        Host.Linked.New();
        Observer.Observe('new log', Log.Take());
        Observer.Observe('new linked', Host.Linked.ChildNo.Value);
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Observer.Observe('first free', Host.Free.FreeNo.Value);
        Child.SetRange("Parent Entry No.", 1);
        Observer.Observe('stored children', Format(Child.Count()));
        Host.Close();
        Observer.Expect('new log', 'L.AGCR0;');
        Observer.Expect('new linked', '0');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first linked', '0');
        Observer.Expect('first free', '1');
        Observer.Expect('stored children', '2');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_Card_SingleRowLast()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP Card Host";
    begin
        // [Cell 66] Card host with one row: Last on the current row as the first call, Last again, First
        Initialize();
        Seed(1);
        Host.OpenView();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('last ok', Format(Host.Last()));
        Observer.Observe('last log', Log.Take());
        Observer.Observe('last row', Host.ParentNo.Value);
        Observer.Observe('last linked', Host.Linked.ChildNo.Value);
        Observer.Observe('last2 ok', Format(Host.Last()));
        Observer.Observe('last2 log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Host.Close();
        Observer.Expect('open log', 'H.AGR1;H.AGCR1;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;U.AGR1;U.AGR2;U.AGR1;U.AGR1;U.AGCR1;S.AGCR;S.Sub;');
        Observer.Expect('last ok', 'Yes');
        Observer.Expect('last log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('last row', '1');
        Observer.Expect('last linked', '11');
        Observer.Expect('last2 ok', 'No');
        Observer.Expect('last2 log', '');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first linked', '11');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_Card_EditSingleRowLast()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP Card Host";
    begin
        // [Cell 67] Card host with one row opened with OpenEdit: Last on the current row as the first call, Last again, First
        Initialize();
        Seed(1);
        Host.OpenEdit();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('last ok', Format(Host.Last()));
        Observer.Observe('last log', Log.Take());
        Observer.Observe('last row', Host.ParentNo.Value);
        Observer.Observe('last linked', Host.Linked.ChildNo.Value);
        Observer.Observe('last2 ok', Format(Host.Last()));
        Observer.Observe('last2 log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Host.Close();
        Observer.Expect('open log', 'H.AGR1;H.AGCR1;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;U.AGR1;U.AGR2;U.AGR1;U.AGR1;U.AGCR1;S.AGCR;S.Sub;');
        Observer.Expect('last ok', 'Yes');
        Observer.Expect('last log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('last row', '1');
        Observer.Expect('last linked', '11');
        Observer.Expect('last2 ok', 'No');
        Observer.Expect('last2 log', '');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first linked', '11');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_NoType_SingleRowLast()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP NoType Host";
    begin
        // [Cell 68] Host without a PageType with one row: Last on the current row as the first call, Last again, First
        Initialize();
        Seed(1);
        Host.OpenView();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('last ok', Format(Host.Last()));
        Observer.Observe('last log', Log.Take());
        Observer.Observe('last row', Host.ParentNo.Value);
        Observer.Observe('last linked', Host.Linked.ChildNo.Value);
        Observer.Observe('last2 ok', Format(Host.Last()));
        Observer.Observe('last2 log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Host.Close();
        Observer.Expect('open log', 'H.AGR1;H.AGCR1;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;U.AGR1;U.AGR2;U.AGR1;U.AGR1;U.AGCR1;S.AGCR;S.Sub;');
        Observer.Expect('last ok', 'Yes');
        Observer.Expect('last log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('last row', '1');
        Observer.Expect('last linked', '11');
        Observer.Expect('last2 ok', 'No');
        Observer.Expect('last2 log', '');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first linked', '11');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_NoType_EditSingleRowLast()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP NoType Host";
    begin
        // [Cell 69] Host without a PageType with one row opened with OpenEdit: Last on the current row as the first call, Last again, First
        Initialize();
        Seed(1);
        Host.OpenEdit();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('last ok', Format(Host.Last()));
        Observer.Observe('last log', Log.Take());
        Observer.Observe('last row', Host.ParentNo.Value);
        Observer.Observe('last linked', Host.Linked.ChildNo.Value);
        Observer.Observe('last2 ok', Format(Host.Last()));
        Observer.Observe('last2 log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Host.Close();
        Observer.Expect('open log', 'H.AGR1;H.AGCR1;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;U.AGR1;U.AGR2;U.AGR1;U.AGR1;U.AGCR1;S.AGCR;S.Sub;');
        Observer.Expect('last ok', 'Yes');
        Observer.Expect('last log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('last row', '1');
        Observer.Expect('last linked', '11');
        Observer.Expect('last2 ok', 'No');
        Observer.Expect('last2 log', '');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first linked', '11');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_NoType_SingleRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP NoType Host";
    begin
        // [Cell 70] Host without a PageType with one row: First, Last, Next
        Initialize();
        Seed(1);
        Host.OpenView();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('last ok', Format(Host.Last()));
        Observer.Observe('last log', Log.Take());
        Observer.Observe('last linked', Host.Linked.ChildNo.Value);
        Observer.Observe('next ok', Format(Host.Next()));
        Observer.Observe('next log', Log.Take());
        Host.Close();
        Observer.Expect('open log', 'H.AGR1;H.AGCR1;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;U.AGR1;U.AGR2;U.AGR1;U.AGR1;U.AGCR1;S.AGCR;S.Sub;');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('last ok', 'Yes');
        Observer.Expect('last log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('last linked', '11');
        Observer.Expect('next ok', 'No');
        Observer.Expect('next log', '');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_Doc_SingleRowLast()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP Doc Host";
    begin
        // [Cell 71] Document host with one row: Last on the current row as the first call, Last again, First
        Initialize();
        Seed(1);
        Host.OpenView();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('last ok', Format(Host.Last()));
        Observer.Observe('last log', Log.Take());
        Observer.Observe('last row', Host.ParentNo.Value);
        Observer.Observe('last linked', Host.Linked.ChildNo.Value);
        Observer.Observe('last2 ok', Format(Host.Last()));
        Observer.Observe('last2 log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Host.Close();
        Observer.Expect('open log', 'H.AGR1;H.AGCR1;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;U.AGR1;U.AGR2;U.AGR1;U.AGR1;U.AGCR1;S.AGCR;S.Sub;');
        Observer.Expect('last ok', 'Yes');
        Observer.Expect('last log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('last row', '1');
        Observer.Expect('last linked', '11');
        Observer.Expect('last2 ok', 'No');
        Observer.Expect('last2 log', '');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first linked', '11');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_Doc_EditSingleRowLast()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP Doc Host";
    begin
        // [Cell 72] Document host with one row opened with OpenEdit: Last on the current row as the first call, Last again, First
        Initialize();
        Seed(1);
        Host.OpenEdit();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('last ok', Format(Host.Last()));
        Observer.Observe('last log', Log.Take());
        Observer.Observe('last row', Host.ParentNo.Value);
        Observer.Observe('last linked', Host.Linked.ChildNo.Value);
        Observer.Observe('last2 ok', Format(Host.Last()));
        Observer.Observe('last2 log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Host.Close();
        Observer.Expect('open log', 'H.AGR1;H.AGCR1;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;U.AGR1;U.AGR2;U.AGR1;U.AGR1;U.AGCR1;S.AGCR;S.Sub;');
        Observer.Expect('last ok', 'Yes');
        Observer.Expect('last log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('last row', '1');
        Observer.Expect('last linked', '11');
        Observer.Expect('last2 ok', 'No');
        Observer.Expect('last2 log', '');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first linked', '11');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_ListPlus_SingleRowLast()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP ListPlus Host";
    begin
        // [Cell 73] ListPlus host with one row: Last on the current row as the first call, Last again, First
        Initialize();
        Seed(1);
        Host.OpenView();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('last ok', Format(Host.Last()));
        Observer.Observe('last log', Log.Take());
        Observer.Observe('last row', Host.ParentNo.Value);
        Observer.Observe('last linked', Host.Linked.ChildNo.Value);
        Observer.Observe('last2 ok', Format(Host.Last()));
        Observer.Observe('last2 log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Host.Close();
        Observer.Expect('open log', 'H.AGR1;H.AGCR1;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;U.AGR1;U.AGR2;U.AGR1;U.AGR1;U.AGCR1;S.AGCR;S.Sub;');
        Observer.Expect('last ok', 'Yes');
        Observer.Expect('last log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('last row', '1');
        Observer.Expect('last linked', '11');
        Observer.Expect('last2 ok', 'No');
        Observer.Expect('last2 log', '');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first linked', '11');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_ListPlus_EditSingleRowLast()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP ListPlus Host";
    begin
        // [Cell 74] ListPlus host with one row opened with OpenEdit: Last on the current row as the first call, Last again, First
        Initialize();
        Seed(1);
        Host.OpenEdit();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('last ok', Format(Host.Last()));
        Observer.Observe('last log', Log.Take());
        Observer.Observe('last row', Host.ParentNo.Value);
        Observer.Observe('last linked', Host.Linked.ChildNo.Value);
        Observer.Observe('last2 ok', Format(Host.Last()));
        Observer.Observe('last2 log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Host.Close();
        Observer.Expect('open log', 'H.AGR1;H.AGCR1;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;U.AGR1;U.AGR2;U.AGR1;U.AGR1;U.AGCR1;S.AGCR;S.Sub;');
        Observer.Expect('last ok', 'Yes');
        Observer.Expect('last log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('last row', '1');
        Observer.Expect('last linked', '11');
        Observer.Expect('last2 ok', 'No');
        Observer.Expect('last2 log', '');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first linked', '11');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_List_SingleRowLast()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP List Host";
    begin
        // [Cell 75] List host with one row: Last on the current row as the first call, Last again, First
        Initialize();
        Seed(1);
        Host.OpenView();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('last ok', Format(Host.Last()));
        Observer.Observe('last log', Log.Take());
        Observer.Observe('last row', Host.ParentNo.Value);
        Observer.Observe('last linked', Host.Linked.ChildNo.Value);
        Observer.Observe('last2 ok', Format(Host.Last()));
        Observer.Observe('last2 log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Host.Close();
        Observer.Expect('open log', 'H.AGR1;H.AGR1;H.AGCR1;S.AGCR;S.Sub;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;U.AGR1;U.AGR2;U.AGR1;U.AGR1;U.AGCR1;');
        Observer.Expect('last ok', 'Yes');
        Observer.Expect('last log', '');
        Observer.Expect('last row', '1');
        Observer.Expect('last linked', '11');
        Observer.Expect('last2 ok', 'Yes');
        Observer.Expect('last2 log', '');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', '');
        Observer.Expect('first linked', '11');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_List_EditSingleRowLast()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP List Host";
    begin
        // [Cell 76] List host with one row opened with OpenEdit: Last on the current row as the first call, Last again, First
        Initialize();
        Seed(1);
        Host.OpenEdit();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('last ok', Format(Host.Last()));
        Observer.Observe('last log', Log.Take());
        Observer.Observe('last row', Host.ParentNo.Value);
        Observer.Observe('last linked', Host.Linked.ChildNo.Value);
        Observer.Observe('last2 ok', Format(Host.Last()));
        Observer.Observe('last2 log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Host.Close();
        Observer.Expect('open log', 'H.AGR1;H.AGR1;H.AGCR1;S.AGCR;S.Sub;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;U.AGR1;U.AGR2;U.AGR1;U.AGR1;U.AGCR1;');
        Observer.Expect('last ok', 'Yes');
        Observer.Expect('last log', 'H.AGCR0;H.AGR1;H.AGR1;H.AGCR1;');
        Observer.Expect('last row', '1');
        Observer.Expect('last linked', '11');
        Observer.Expect('last2 ok', 'Yes');
        Observer.Expect('last2 log', 'H.AGCR0;H.AGCR0;H.AGR1;H.AGR1;H.AGCR1;');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', '');
        Observer.Expect('first linked', '11');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_Wks_SingleRowLast()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP Wks Host";
    begin
        // [Cell 77] Worksheet host with one row: Last on the current row as the first call, Last again, First
        Initialize();
        Seed(1);
        Host.OpenView();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('last ok', Format(Host.Last()));
        Observer.Observe('last log', Log.Take());
        Observer.Observe('last row', Host.ParentNo.Value);
        Observer.Observe('last linked', Host.Linked.ChildNo.Value);
        Observer.Observe('last2 ok', Format(Host.Last()));
        Observer.Observe('last2 log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Host.Close();
        Observer.Expect('open log', 'H.AGR1;H.AGR1;H.AGCR1;S.AGCR;S.Sub;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;U.AGR1;U.AGR2;U.AGR1;U.AGR1;U.AGCR1;');
        Observer.Expect('last ok', 'Yes');
        Observer.Expect('last log', 'H.AGCR0;H.AGR1;H.AGR1;H.AGCR1;');
        Observer.Expect('last row', '1');
        Observer.Expect('last linked', '11');
        Observer.Expect('last2 ok', 'Yes');
        Observer.Expect('last2 log', 'H.AGCR0;H.AGCR0;H.AGR1;H.AGR1;H.AGCR1;');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', '');
        Observer.Expect('first linked', '11');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_Wks_EditSingleRowLast()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP Wks Host";
    begin
        // [Cell 78] Worksheet host with one row opened with OpenEdit: Last on the current row as the first call, Last again, First
        Initialize();
        Seed(1);
        Host.OpenEdit();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('last ok', Format(Host.Last()));
        Observer.Observe('last log', Log.Take());
        Observer.Observe('last row', Host.ParentNo.Value);
        Observer.Observe('last linked', Host.Linked.ChildNo.Value);
        Observer.Observe('last2 ok', Format(Host.Last()));
        Observer.Observe('last2 log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Host.Close();
        Observer.Expect('open log', 'H.AGR1;H.AGR1;H.AGCR1;S.AGCR;S.Sub;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;U.AGR1;U.AGR2;U.AGR1;U.AGR1;U.AGCR1;');
        Observer.Expect('last ok', 'Yes');
        Observer.Expect('last log', 'H.AGCR0;H.AGR1;H.AGR1;H.AGCR1;');
        Observer.Expect('last row', '1');
        Observer.Expect('last linked', '11');
        Observer.Expect('last2 ok', 'Yes');
        Observer.Expect('last2 log', 'H.AGCR0;H.AGCR0;H.AGR1;H.AGR1;H.AGCR1;');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', '');
        Observer.Expect('first linked', '11');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_Doc_SingleRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP Doc Host";
    begin
        // [Cell 79] Document host with one row: First, Last, Next
        Initialize();
        Seed(1);
        Host.OpenView();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('last ok', Format(Host.Last()));
        Observer.Observe('last log', Log.Take());
        Observer.Observe('last linked', Host.Linked.ChildNo.Value);
        Observer.Observe('next ok', Format(Host.Next()));
        Observer.Observe('next log', Log.Take());
        Host.Close();
        Observer.Expect('open log', 'H.AGR1;H.AGCR1;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;U.AGR1;U.AGR2;U.AGR1;U.AGR1;U.AGCR1;S.AGCR;S.Sub;');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('last ok', 'Yes');
        Observer.Expect('last log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('last linked', '11');
        Observer.Expect('next ok', 'No');
        Observer.Expect('next log', '');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_ListPlus_SingleRow()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP ListPlus Host";
    begin
        // [Cell 80] ListPlus host with one row: First, Last, Next
        Initialize();
        Seed(1);
        Host.OpenView();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('last ok', Format(Host.Last()));
        Observer.Observe('last log', Log.Take());
        Observer.Observe('last linked', Host.Linked.ChildNo.Value);
        Observer.Observe('next ok', Format(Host.Next()));
        Observer.Observe('next log', Log.Take());
        Host.Close();
        Observer.Expect('open log', 'H.AGR1;H.AGCR1;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;U.AGR1;U.AGR2;U.AGR1;U.AGR1;U.AGCR1;S.AGCR;S.Sub;');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('last ok', 'Yes');
        Observer.Expect('last log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('last linked', '11');
        Observer.Expect('next ok', 'No');
        Observer.Expect('next log', '');
        Observer.Verify();
    end;

    local procedure SeedCodeChild()
    var
        Child: Record "ALT Child";
    begin
        // A child of no seeded parent whose Code matches parent 1, so the Code-linked part has a row on parent 1.
        Child.Init();
        Child."Entry No." := 91;
        Child."Parent Entry No." := 9;
        Child."Code" := 'P1';
        Child.Insert();
    end;

    [Test]
    procedure FSP_List_PartFirstFirst()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP List Host";
    begin
        // [Cell 81] List host: the linked and the unlinked part moved with First, then the host's First
        Initialize();
        Seed(3);
        Host.OpenView();
        Log.Take();
        Observer.Observe('linked first ok', Format(Host.Linked.First()));
        Observer.Observe('free first ok', Format(Host.Free.First()));
        Observer.Observe('move log', Log.Take());
        Observer.Observe('move linked', Host.Linked.ChildNo.Value);
        Observer.Observe('move free', Host.Free.FreeNo.Value);
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first row', Host.ParentNo.Value);
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Observer.Observe('first free', Host.Free.FreeNo.Value);
        Host.Close();
        Observer.Expect('linked first ok', 'Yes');
        Observer.Expect('free first ok', 'Yes');
        Observer.Expect('move log', '');
        Observer.Expect('move linked', '11');
        Observer.Expect('move free', '1');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', '');
        Observer.Expect('first row', '1');
        Observer.Expect('first linked', '11');
        Observer.Expect('first free', '1');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_List_PartLastFirst()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP List Host";
    begin
        // [Cell 82] List host: the linked and the unlinked part moved with Last, then the host's First
        Initialize();
        Seed(3);
        Host.OpenView();
        Log.Take();
        Observer.Observe('linked last ok', Format(Host.Linked.Last()));
        Observer.Observe('free last ok', Format(Host.Free.Last()));
        Observer.Observe('move log', Log.Take());
        Observer.Observe('move linked', Host.Linked.ChildNo.Value);
        Observer.Observe('move free', Host.Free.FreeNo.Value);
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first row', Host.ParentNo.Value);
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Observer.Observe('first free', Host.Free.FreeNo.Value);
        Host.Close();
        Observer.Expect('linked last ok', 'Yes');
        Observer.Expect('free last ok', 'Yes');
        Observer.Expect('move log', 'L.AGR12;L.AGR12;L.AGCR12;U.AGR2;U.AGR2;U.AGCR2;');
        Observer.Expect('move linked', '12');
        Observer.Expect('move free', '2');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', '');
        Observer.Expect('first row', '1');
        Observer.Expect('first linked', '12');
        Observer.Expect('first free', '2');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_List_PartPrevFirst()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP List Host";
    begin
        // [Cell 83] List host: the linked and the unlinked part moved with Previous, then the host's First
        Initialize();
        Seed(3);
        Host.OpenView();
        Log.Take();
        Observer.Observe('linked previous ok', Format(Host.Linked.Previous()));
        Observer.Observe('free previous ok', Format(Host.Free.Previous()));
        Observer.Observe('move log', Log.Take());
        Observer.Observe('move linked', Host.Linked.ChildNo.Value);
        Observer.Observe('move free', Host.Free.FreeNo.Value);
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first row', Host.ParentNo.Value);
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Observer.Observe('first free', Host.Free.FreeNo.Value);
        Host.Close();
        Observer.Expect('linked previous ok', 'No');
        Observer.Expect('free previous ok', 'No');
        Observer.Expect('move log', '');
        Observer.Expect('move linked', '11');
        Observer.Expect('move free', '1');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', '');
        Observer.Expect('first row', '1');
        Observer.Expect('first linked', '11');
        Observer.Expect('first free', '1');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_List_PartGoToKeyFirst()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP List Host";
    begin
        // [Cell 84] List host: the linked and the unlinked part moved with GoToKey onto the second row, then the host's First
        Initialize();
        Seed(3);
        Host.OpenView();
        Log.Take();
        Observer.Observe('linked gotokey ok', Format(Host.Linked.GoToKey(12)));
        Observer.Observe('free gotokey ok', Format(Host.Free.GoToKey(2)));
        Observer.Observe('move log', Log.Take());
        Observer.Observe('move linked', Host.Linked.ChildNo.Value);
        Observer.Observe('move free', Host.Free.FreeNo.Value);
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first row', Host.ParentNo.Value);
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Observer.Observe('first free', Host.Free.FreeNo.Value);
        Host.Close();
        Observer.Expect('linked gotokey ok', 'Yes');
        Observer.Expect('free gotokey ok', 'Yes');
        Observer.Expect('move log', 'L.AGR12;L.AGR12;L.AGCR12;U.AGR2;U.AGR2;U.AGCR2;');
        Observer.Expect('move linked', '12');
        Observer.Expect('move free', '2');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', '');
        Observer.Expect('first row', '1');
        Observer.Expect('first linked', '12');
        Observer.Expect('first free', '2');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_List_PartGoToRecFirst()
    var
        Observer: Codeunit "Probe Observer";
        Child: Record "ALT Child";
        Free: Record "ALT Universal";
        Host: TestPage "TP FSP List Host";
    begin
        // [Cell 85] List host: the linked and the unlinked part moved with GoToRecord onto the second row, then the host's First
        Initialize();
        Seed(3);
        Child.Get(12);
        Free.Get(2);
        Host.OpenView();
        Log.Take();
        Observer.Observe('linked gotorecord ok', Format(Host.Linked.GoToRecord(Child)));
        Observer.Observe('free gotorecord ok', Format(Host.Free.GoToRecord(Free)));
        Observer.Observe('move log', Log.Take());
        Observer.Observe('move linked', Host.Linked.ChildNo.Value);
        Observer.Observe('move free', Host.Free.FreeNo.Value);
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first row', Host.ParentNo.Value);
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Observer.Observe('first free', Host.Free.FreeNo.Value);
        Host.Close();
        Observer.Expect('linked gotorecord ok', 'Yes');
        Observer.Expect('free gotorecord ok', 'Yes');
        Observer.Expect('move log', 'L.AGR12;L.AGR12;L.AGCR12;U.AGR2;U.AGR2;U.AGCR2;');
        Observer.Expect('move linked', '12');
        Observer.Expect('move free', '2');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', '');
        Observer.Expect('first row', '1');
        Observer.Expect('first linked', '12');
        Observer.Expect('first free', '2');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_Card_PartFirstFirst()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP Card Host";
    begin
        // [Cell 86] Card host: the linked and the unlinked part moved with First, then the host's First
        Initialize();
        Seed(3);
        Host.OpenView();
        Log.Take();
        Observer.Observe('linked first ok', Format(Host.Linked.First()));
        Observer.Observe('free first ok', Format(Host.Free.First()));
        Observer.Observe('move log', Log.Take());
        Observer.Observe('move linked', Host.Linked.ChildNo.Value);
        Observer.Observe('move free', Host.Free.FreeNo.Value);
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first row', Host.ParentNo.Value);
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Observer.Observe('first free', Host.Free.FreeNo.Value);
        Host.Close();
        Observer.Expect('linked first ok', 'Yes');
        Observer.Expect('free first ok', 'Yes');
        Observer.Expect('move log', '');
        Observer.Expect('move linked', '11');
        Observer.Expect('move free', '1');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first row', '1');
        Observer.Expect('first linked', '11');
        Observer.Expect('first free', '1');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_Card_PartLastFirst()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP Card Host";
    begin
        // [Cell 87] Card host: the linked and the unlinked part moved with Last, then the host's First
        Initialize();
        Seed(3);
        Host.OpenView();
        Log.Take();
        Observer.Observe('linked last ok', Format(Host.Linked.Last()));
        Observer.Observe('free last ok', Format(Host.Free.Last()));
        Observer.Observe('move log', Log.Take());
        Observer.Observe('move linked', Host.Linked.ChildNo.Value);
        Observer.Observe('move free', Host.Free.FreeNo.Value);
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first row', Host.ParentNo.Value);
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Observer.Observe('first free', Host.Free.FreeNo.Value);
        Host.Close();
        Observer.Expect('linked last ok', 'Yes');
        Observer.Expect('free last ok', 'Yes');
        Observer.Expect('move log', 'L.AGR12;L.AGR12;L.AGCR12;U.AGR2;U.AGR2;U.AGCR2;');
        Observer.Expect('move linked', '12');
        Observer.Expect('move free', '2');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first row', '1');
        Observer.Expect('first linked', '12');
        Observer.Expect('first free', '2');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_Card_PartPrevFirst()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP Card Host";
    begin
        // [Cell 88] Card host: the linked and the unlinked part moved with Previous, then the host's First
        Initialize();
        Seed(3);
        Host.OpenView();
        Log.Take();
        Observer.Observe('linked previous ok', Format(Host.Linked.Previous()));
        Observer.Observe('free previous ok', Format(Host.Free.Previous()));
        Observer.Observe('move log', Log.Take());
        Observer.Observe('move linked', Host.Linked.ChildNo.Value);
        Observer.Observe('move free', Host.Free.FreeNo.Value);
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first row', Host.ParentNo.Value);
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Observer.Observe('first free', Host.Free.FreeNo.Value);
        Host.Close();
        Observer.Expect('linked previous ok', 'No');
        Observer.Expect('free previous ok', 'No');
        Observer.Expect('move log', '');
        Observer.Expect('move linked', '11');
        Observer.Expect('move free', '1');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first row', '1');
        Observer.Expect('first linked', '11');
        Observer.Expect('first free', '1');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_Card_PartGoToKeyFirst()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP Card Host";
    begin
        // [Cell 89] Card host: the linked and the unlinked part moved with GoToKey onto the second row, then the host's First
        Initialize();
        Seed(3);
        Host.OpenView();
        Log.Take();
        Observer.Observe('linked gotokey ok', Format(Host.Linked.GoToKey(12)));
        Observer.Observe('free gotokey ok', Format(Host.Free.GoToKey(2)));
        Observer.Observe('move log', Log.Take());
        Observer.Observe('move linked', Host.Linked.ChildNo.Value);
        Observer.Observe('move free', Host.Free.FreeNo.Value);
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first row', Host.ParentNo.Value);
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Observer.Observe('first free', Host.Free.FreeNo.Value);
        Host.Close();
        Observer.Expect('linked gotokey ok', 'Yes');
        Observer.Expect('free gotokey ok', 'Yes');
        Observer.Expect('move log', 'L.AGR12;L.AGR12;L.AGCR12;U.AGR2;U.AGR2;U.AGCR2;');
        Observer.Expect('move linked', '12');
        Observer.Expect('move free', '2');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first row', '1');
        Observer.Expect('first linked', '12');
        Observer.Expect('first free', '2');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_Card_PartGoToRecFirst()
    var
        Observer: Codeunit "Probe Observer";
        Child: Record "ALT Child";
        Free: Record "ALT Universal";
        Host: TestPage "TP FSP Card Host";
    begin
        // [Cell 90] Card host: the linked and the unlinked part moved with GoToRecord onto the second row, then the host's First
        Initialize();
        Seed(3);
        Child.Get(12);
        Free.Get(2);
        Host.OpenView();
        Log.Take();
        Observer.Observe('linked gotorecord ok', Format(Host.Linked.GoToRecord(Child)));
        Observer.Observe('free gotorecord ok', Format(Host.Free.GoToRecord(Free)));
        Observer.Observe('move log', Log.Take());
        Observer.Observe('move linked', Host.Linked.ChildNo.Value);
        Observer.Observe('move free', Host.Free.FreeNo.Value);
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first row', Host.ParentNo.Value);
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Observer.Observe('first free', Host.Free.FreeNo.Value);
        Host.Close();
        Observer.Expect('linked gotorecord ok', 'Yes');
        Observer.Expect('free gotorecord ok', 'Yes');
        Observer.Expect('move log', 'L.AGR12;L.AGR12;L.AGCR12;U.AGR2;U.AGR2;U.AGCR2;');
        Observer.Expect('move linked', '12');
        Observer.Expect('move free', '2');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first row', '1');
        Observer.Expect('first linked', '12');
        Observer.Expect('first free', '2');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_List_OpenViewFirstTwoRows()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP List Host";
    begin
        // [Cell 91] List host with two rows: OpenView, First on the current row, First again
        Initialize();
        Seed(2);
        Host.OpenView();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first2 ok', Format(Host.First()));
        Observer.Observe('first2 log', Log.Take());
        Observer.Observe('first2 row', Host.ParentNo.Value);
        Observer.Observe('first2 linked', Host.Linked.ChildNo.Value);
        Host.Close();
        Observer.Expect('open log', 'H.AGR1;H.AGR2;H.AGR1;H.AGR1;H.AGCR1;S.AGCR;S.Sub;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;U.AGR1;U.AGR2;U.AGR1;U.AGR1;U.AGCR1;');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', '');
        Observer.Expect('first2 ok', 'Yes');
        Observer.Expect('first2 log', '');
        Observer.Expect('first2 row', '1');
        Observer.Expect('first2 linked', '11');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_Card_OpenViewFirstTwoRows()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP Card Host";
    begin
        // [Cell 92] Card host with two rows: OpenView, First on the current row, First again
        Initialize();
        Seed(2);
        Host.OpenView();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first2 ok', Format(Host.First()));
        Observer.Observe('first2 log', Log.Take());
        Observer.Observe('first2 row', Host.ParentNo.Value);
        Observer.Observe('first2 linked', Host.Linked.ChildNo.Value);
        Host.Close();
        Observer.Expect('open log', 'H.AGR1;H.AGCR1;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;U.AGR1;U.AGR2;U.AGR1;U.AGR1;U.AGCR1;S.AGCR;S.Sub;');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first2 ok', 'Yes');
        Observer.Expect('first2 log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first2 row', '1');
        Observer.Expect('first2 linked', '11');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_Doc_OpenViewFirstTwoRows()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP Doc Host";
    begin
        // [Cell 93] Document host with two rows: OpenView, First on the current row, First again
        Initialize();
        Seed(2);
        Host.OpenView();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first2 ok', Format(Host.First()));
        Observer.Observe('first2 log', Log.Take());
        Observer.Observe('first2 row', Host.ParentNo.Value);
        Observer.Observe('first2 linked', Host.Linked.ChildNo.Value);
        Host.Close();
        Observer.Expect('open log', 'H.AGR1;H.AGCR1;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;U.AGR1;U.AGR2;U.AGR1;U.AGR1;U.AGCR1;S.AGCR;S.Sub;');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first2 ok', 'Yes');
        Observer.Expect('first2 log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first2 row', '1');
        Observer.Expect('first2 linked', '11');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_ListPlus_OpenViewFirstTwoRows()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP ListPlus Host";
    begin
        // [Cell 94] ListPlus host with two rows: OpenView, First on the current row, First again
        Initialize();
        Seed(2);
        Host.OpenView();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first2 ok', Format(Host.First()));
        Observer.Observe('first2 log', Log.Take());
        Observer.Observe('first2 row', Host.ParentNo.Value);
        Observer.Observe('first2 linked', Host.Linked.ChildNo.Value);
        Host.Close();
        Observer.Expect('open log', 'H.AGR1;H.AGCR1;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;U.AGR1;U.AGR2;U.AGR1;U.AGR1;U.AGCR1;S.AGCR;S.Sub;');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first2 ok', 'Yes');
        Observer.Expect('first2 log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first2 row', '1');
        Observer.Expect('first2 linked', '11');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_Wks_OpenViewFirstTwoRows()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP Wks Host";
    begin
        // [Cell 95] Worksheet host with two rows: OpenView, First on the current row, First again
        Initialize();
        Seed(2);
        Host.OpenView();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first2 ok', Format(Host.First()));
        Observer.Observe('first2 log', Log.Take());
        Observer.Observe('first2 row', Host.ParentNo.Value);
        Observer.Observe('first2 linked', Host.Linked.ChildNo.Value);
        Host.Close();
        Observer.Expect('open log', 'H.AGR1;H.AGR2;H.AGR1;H.AGR1;H.AGCR1;S.AGCR;S.Sub;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;U.AGR1;U.AGR2;U.AGR1;U.AGR1;U.AGCR1;');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', '');
        Observer.Expect('first2 ok', 'Yes');
        Observer.Expect('first2 log', '');
        Observer.Expect('first2 row', '1');
        Observer.Expect('first2 linked', '11');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_NoType_OpenViewFirstTwoRows()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP NoType Host";
    begin
        // [Cell 96] Host without a PageType with two rows: OpenView, First on the current row, First again
        Initialize();
        Seed(2);
        Host.OpenView();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first2 ok', Format(Host.First()));
        Observer.Observe('first2 log', Log.Take());
        Observer.Observe('first2 row', Host.ParentNo.Value);
        Observer.Observe('first2 linked', Host.Linked.ChildNo.Value);
        Host.Close();
        Observer.Expect('open log', 'H.AGR1;H.AGCR1;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;U.AGR1;U.AGR2;U.AGR1;U.AGR1;U.AGCR1;S.AGCR;S.Sub;');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first2 ok', 'Yes');
        Observer.Expect('first2 log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first2 row', '1');
        Observer.Expect('first2 linked', '11');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_List_ActionFirstTwoRows()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP List Host";
    begin
        // [Cell 97] List host with two rows: an action with CurrPage.Update(false), First
        Initialize();
        Seed(2);
        Host.OpenView();
        Log.Take();
        Host.Upd.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first row', Host.ParentNo.Value);
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Host.Close();
        Observer.Expect('action log', 'H.AGR1;H.AGR1;H.AGR1;H.AGR2;H.AGR1;H.AGR1;H.AGCR1;S.AGCR;S.Sub;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;U.AGR1;U.AGR2;U.AGR1;U.AGR1;U.AGCR1;');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', '');
        Observer.Expect('first row', '1');
        Observer.Expect('first linked', '11');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_Card_ActionFirstTwoRows()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP Card Host";
    begin
        // [Cell 98] Card host with two rows: an action with CurrPage.Update(false), First
        Initialize();
        Seed(2);
        Host.OpenView();
        Log.Take();
        Host.Upd.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first row', Host.ParentNo.Value);
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Host.Close();
        Observer.Expect('action log', 'H.AGR1;H.AGR1;H.AGR1;H.AGCR1;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;U.AGR1;U.AGR2;U.AGR1;U.AGR1;U.AGCR1;S.AGCR;S.Sub;');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first row', '1');
        Observer.Expect('first linked', '11');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_List_NextPrevFirstTwoRows()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP List Host";
    begin
        // [Cell 99] List host with two rows: Next, Previous, First on the row Previous came back to
        Initialize();
        Seed(2);
        Host.OpenView();
        Log.Take();
        Observer.Observe('next ok', Format(Host.Next()));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('prev ok', Format(Host.Previous()));
        Observer.Observe('prev log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first row', Host.ParentNo.Value);
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Host.Close();
        Observer.Expect('next ok', 'Yes');
        Observer.Expect('next log', 'H.AGR2;H.AGR2;H.AGCR2;L.AGR21;L.AGR22;L.AGR21;L.AGR21;L.AGCR21;');
        Observer.Expect('prev ok', 'Yes');
        Observer.Expect('prev log', 'H.AGR1;H.AGR1;H.AGCR1;L.AGR12;L.AGR11;L.AGR12;L.AGR12;L.AGCR12;');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', '');
        Observer.Expect('first row', '1');
        Observer.Expect('first linked', '12');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_Card_NextPrevFirstTwoRows()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP Card Host";
    begin
        // [Cell 100] Card host with two rows: Next, Previous, First on the row Previous came back to
        Initialize();
        Seed(2);
        Host.OpenView();
        Log.Take();
        Observer.Observe('next ok', Format(Host.Next()));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('prev ok', Format(Host.Previous()));
        Observer.Observe('prev log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first row', Host.ParentNo.Value);
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Host.Close();
        Observer.Expect('next ok', 'Yes');
        Observer.Expect('next log', 'H.AGR2;H.AGCR2;L.AGR21;L.AGR22;L.AGR21;L.AGR21;L.AGCR21;');
        Observer.Expect('prev ok', 'Yes');
        Observer.Expect('prev log', 'H.AGR1;H.AGCR1;L.AGR12;L.AGR11;L.AGR12;L.AGR12;L.AGCR12;');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first row', '1');
        Observer.Expect('first linked', '12');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_List_OpenViewFirstTenRows()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP List Host";
    begin
        // [Cell 101] List host with ten rows: OpenView, First on the current row, First again
        Initialize();
        Seed(10);
        Host.OpenView();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first2 ok', Format(Host.First()));
        Observer.Observe('first2 log', Log.Take());
        Observer.Observe('first2 row', Host.ParentNo.Value);
        Observer.Observe('first2 linked', Host.Linked.ChildNo.Value);
        Host.Close();
        Observer.Expect('open log', 'H.AGR1;H.AGR2;H.AGR3;H.AGR4;H.AGR5;H.AGR6;H.AGR7;H.AGR8;H.AGR9;H.AGR10;H.AGR1;H.AGR1;H.AGCR1;S.AGCR;S.Sub;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;U.AGR1;U.AGR2;U.AGR1;U.AGR1;U.AGCR1;');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', '');
        Observer.Expect('first2 ok', 'Yes');
        Observer.Expect('first2 log', '');
        Observer.Expect('first2 row', '1');
        Observer.Expect('first2 linked', '11');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_Card_OpenViewFirstTenRows()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP Card Host";
    begin
        // [Cell 102] Card host with ten rows: OpenView, First on the current row, First again
        Initialize();
        Seed(10);
        Host.OpenView();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first2 ok', Format(Host.First()));
        Observer.Observe('first2 log', Log.Take());
        Observer.Observe('first2 row', Host.ParentNo.Value);
        Observer.Observe('first2 linked', Host.Linked.ChildNo.Value);
        Host.Close();
        Observer.Expect('open log', 'H.AGR1;H.AGCR1;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;U.AGR1;U.AGR2;U.AGR1;U.AGR1;U.AGCR1;S.AGCR;S.Sub;');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first2 ok', 'Yes');
        Observer.Expect('first2 log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first2 row', '1');
        Observer.Expect('first2 linked', '11');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_Doc_OpenViewFirstTenRows()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP Doc Host";
    begin
        // [Cell 103] Document host with ten rows: OpenView, First on the current row, First again
        Initialize();
        Seed(10);
        Host.OpenView();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first2 ok', Format(Host.First()));
        Observer.Observe('first2 log', Log.Take());
        Observer.Observe('first2 row', Host.ParentNo.Value);
        Observer.Observe('first2 linked', Host.Linked.ChildNo.Value);
        Host.Close();
        Observer.Expect('open log', 'H.AGR1;H.AGCR1;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;U.AGR1;U.AGR2;U.AGR1;U.AGR1;U.AGCR1;S.AGCR;S.Sub;');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first2 ok', 'Yes');
        Observer.Expect('first2 log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first2 row', '1');
        Observer.Expect('first2 linked', '11');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_ListPlus_OpenViewFirstTenRows()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP ListPlus Host";
    begin
        // [Cell 104] ListPlus host with ten rows: OpenView, First on the current row, First again
        Initialize();
        Seed(10);
        Host.OpenView();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first2 ok', Format(Host.First()));
        Observer.Observe('first2 log', Log.Take());
        Observer.Observe('first2 row', Host.ParentNo.Value);
        Observer.Observe('first2 linked', Host.Linked.ChildNo.Value);
        Host.Close();
        Observer.Expect('open log', 'H.AGR1;H.AGCR1;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;U.AGR1;U.AGR2;U.AGR1;U.AGR1;U.AGCR1;S.AGCR;S.Sub;');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first2 ok', 'Yes');
        Observer.Expect('first2 log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first2 row', '1');
        Observer.Expect('first2 linked', '11');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_Wks_OpenViewFirstTenRows()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP Wks Host";
    begin
        // [Cell 105] Worksheet host with ten rows: OpenView, First on the current row, First again
        Initialize();
        Seed(10);
        Host.OpenView();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first2 ok', Format(Host.First()));
        Observer.Observe('first2 log', Log.Take());
        Observer.Observe('first2 row', Host.ParentNo.Value);
        Observer.Observe('first2 linked', Host.Linked.ChildNo.Value);
        Host.Close();
        Observer.Expect('open log', 'H.AGR1;H.AGR2;H.AGR3;H.AGR4;H.AGR5;H.AGR6;H.AGR7;H.AGR8;H.AGR9;H.AGR10;H.AGR1;H.AGR1;H.AGCR1;S.AGCR;S.Sub;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;U.AGR1;U.AGR2;U.AGR1;U.AGR1;U.AGCR1;');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', '');
        Observer.Expect('first2 ok', 'Yes');
        Observer.Expect('first2 log', '');
        Observer.Expect('first2 row', '1');
        Observer.Expect('first2 linked', '11');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_NoType_OpenViewFirstTenRows()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP NoType Host";
    begin
        // [Cell 106] Host without a PageType with ten rows: OpenView, First on the current row, First again
        Initialize();
        Seed(10);
        Host.OpenView();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first2 ok', Format(Host.First()));
        Observer.Observe('first2 log', Log.Take());
        Observer.Observe('first2 row', Host.ParentNo.Value);
        Observer.Observe('first2 linked', Host.Linked.ChildNo.Value);
        Host.Close();
        Observer.Expect('open log', 'H.AGR1;H.AGCR1;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;U.AGR1;U.AGR2;U.AGR1;U.AGR1;U.AGCR1;S.AGCR;S.Sub;');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first2 ok', 'Yes');
        Observer.Expect('first2 log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first2 row', '1');
        Observer.Expect('first2 linked', '11');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_List_ActionFirstTenRows()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP List Host";
    begin
        // [Cell 107] List host with ten rows: an action with CurrPage.Update(false), First
        Initialize();
        Seed(10);
        Host.OpenView();
        Log.Take();
        Host.Upd.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first row', Host.ParentNo.Value);
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Host.Close();
        Observer.Expect('action log', 'H.AGR1;H.AGR1;H.AGR1;H.AGR2;H.AGR3;H.AGR4;H.AGR5;H.AGR6;H.AGR7;H.AGR8;H.AGR9;H.AGR10;H.AGR1;H.AGR1;H.AGCR1;S.AGCR;S.Sub;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;U.AGR1;U.AGR2;U.AGR1;U.AGR1;U.AGCR1;');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', '');
        Observer.Expect('first row', '1');
        Observer.Expect('first linked', '11');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_Card_ActionFirstTenRows()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP Card Host";
    begin
        // [Cell 108] Card host with ten rows: an action with CurrPage.Update(false), First
        Initialize();
        Seed(10);
        Host.OpenView();
        Log.Take();
        Host.Upd.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first row', Host.ParentNo.Value);
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Host.Close();
        Observer.Expect('action log', 'H.AGR1;H.AGR1;H.AGR1;H.AGCR1;L.AGR11;L.AGR12;L.AGR11;L.AGR11;L.AGCR11;U.AGR1;U.AGR2;U.AGR1;U.AGR1;U.AGCR1;S.AGCR;S.Sub;');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first row', '1');
        Observer.Expect('first linked', '11');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_List_NextPrevFirstTenRows()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP List Host";
    begin
        // [Cell 109] List host with ten rows: Next, Previous, First on the row Previous came back to
        Initialize();
        Seed(10);
        Host.OpenView();
        Log.Take();
        Observer.Observe('next ok', Format(Host.Next()));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('prev ok', Format(Host.Previous()));
        Observer.Observe('prev log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first row', Host.ParentNo.Value);
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Host.Close();
        Observer.Expect('next ok', 'Yes');
        Observer.Expect('next log', 'H.AGR2;H.AGR2;H.AGCR2;L.AGR21;L.AGR22;L.AGR21;L.AGR21;L.AGCR21;');
        Observer.Expect('prev ok', 'Yes');
        Observer.Expect('prev log', 'H.AGR1;H.AGR1;H.AGCR1;L.AGR12;L.AGR11;L.AGR12;L.AGR12;L.AGCR12;');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', '');
        Observer.Expect('first row', '1');
        Observer.Expect('first linked', '12');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_Card_NextPrevFirstTenRows()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP Card Host";
    begin
        // [Cell 110] Card host with ten rows: Next, Previous, First on the row Previous came back to
        Initialize();
        Seed(10);
        Host.OpenView();
        Log.Take();
        Observer.Observe('next ok', Format(Host.Next()));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('prev ok', Format(Host.Previous()));
        Observer.Observe('prev log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first row', Host.ParentNo.Value);
        Observer.Observe('first linked', Host.Linked.ChildNo.Value);
        Host.Close();
        Observer.Expect('next ok', 'Yes');
        Observer.Expect('next log', 'H.AGR2;H.AGCR2;L.AGR21;L.AGR22;L.AGR21;L.AGR21;L.AGCR21;');
        Observer.Expect('prev ok', 'Yes');
        Observer.Expect('prev log', 'H.AGR1;H.AGCR1;L.AGR12;L.AGR11;L.AGR12;L.AGR12;L.AGCR12;');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first row', '1');
        Observer.Expect('first linked', '12');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_List_NextFirstFirstTwoRows()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP List Host";
    begin
        // [Cell 111] List host with two rows: Next, First back to the first row, First on it again
        Initialize();
        Seed(2);
        Host.OpenView();
        Log.Take();
        Observer.Observe('next ok', Format(Host.Next()));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first2 ok', Format(Host.First()));
        Observer.Observe('first2 log', Log.Take());
        Observer.Observe('first2 row', Host.ParentNo.Value);
        Observer.Observe('first2 linked', Host.Linked.ChildNo.Value);
        Host.Close();
        Observer.Expect('next ok', 'Yes');
        Observer.Expect('next log', 'H.AGR2;H.AGR2;H.AGCR2;L.AGR21;L.AGR22;L.AGR21;L.AGR21;L.AGCR21;');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGR1;H.AGCR1;L.AGR12;L.AGR11;L.AGR12;L.AGR12;L.AGCR12;');
        Observer.Expect('first2 ok', 'Yes');
        Observer.Expect('first2 log', '');
        Observer.Expect('first2 row', '1');
        Observer.Expect('first2 linked', '12');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_List_NextFirstFirstThreeRows()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP List Host";
    begin
        // [Cell 112] List host with three rows: Next, First back to the first row, First on it again
        Initialize();
        Seed(3);
        Host.OpenView();
        Log.Take();
        Observer.Observe('next ok', Format(Host.Next()));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first2 ok', Format(Host.First()));
        Observer.Observe('first2 log', Log.Take());
        Observer.Observe('first2 row', Host.ParentNo.Value);
        Observer.Observe('first2 linked', Host.Linked.ChildNo.Value);
        Host.Close();
        Observer.Expect('next ok', 'Yes');
        Observer.Expect('next log', 'H.AGR2;H.AGR2;H.AGCR2;L.AGR21;L.AGR22;L.AGR21;L.AGR21;L.AGCR21;');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGR1;H.AGCR1;L.AGR12;L.AGR11;L.AGR12;L.AGR12;L.AGCR12;');
        Observer.Expect('first2 ok', 'Yes');
        Observer.Expect('first2 log', '');
        Observer.Expect('first2 row', '1');
        Observer.Expect('first2 linked', '12');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_List_NextFirstFirstTenRows()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP List Host";
    begin
        // [Cell 113] List host with ten rows: Next, First back to the first row, First on it again
        Initialize();
        Seed(10);
        Host.OpenView();
        Log.Take();
        Observer.Observe('next ok', Format(Host.Next()));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first2 ok', Format(Host.First()));
        Observer.Observe('first2 log', Log.Take());
        Observer.Observe('first2 row', Host.ParentNo.Value);
        Observer.Observe('first2 linked', Host.Linked.ChildNo.Value);
        Host.Close();
        Observer.Expect('next ok', 'Yes');
        Observer.Expect('next log', 'H.AGR2;H.AGR2;H.AGCR2;L.AGR21;L.AGR22;L.AGR21;L.AGR21;L.AGCR21;');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGR1;H.AGCR1;L.AGR12;L.AGR11;L.AGR12;L.AGR12;L.AGCR12;');
        Observer.Expect('first2 ok', 'Yes');
        Observer.Expect('first2 log', '');
        Observer.Expect('first2 row', '1');
        Observer.Expect('first2 linked', '12');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_Card_NextFirstFirstTwoRows()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP Card Host";
    begin
        // [Cell 114] Card host with two rows: Next, First back to the first row, First on it again
        Initialize();
        Seed(2);
        Host.OpenView();
        Log.Take();
        Observer.Observe('next ok', Format(Host.Next()));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first2 ok', Format(Host.First()));
        Observer.Observe('first2 log', Log.Take());
        Observer.Observe('first2 row', Host.ParentNo.Value);
        Observer.Observe('first2 linked', Host.Linked.ChildNo.Value);
        Host.Close();
        Observer.Expect('next ok', 'Yes');
        Observer.Expect('next log', 'H.AGR2;H.AGCR2;L.AGR21;L.AGR22;L.AGR21;L.AGR21;L.AGCR21;');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;L.AGR12;L.AGR11;L.AGR12;L.AGR12;L.AGCR12;');
        Observer.Expect('first2 ok', 'Yes');
        Observer.Expect('first2 log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first2 row', '1');
        Observer.Expect('first2 linked', '12');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_Card_NextFirstFirstTenRows()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TP FSP Card Host";
    begin
        // [Cell 115] Card host with ten rows: Next, First back to the first row, First on it again
        Initialize();
        Seed(10);
        Host.OpenView();
        Log.Take();
        Observer.Observe('next ok', Format(Host.Next()));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first2 ok', Format(Host.First()));
        Observer.Observe('first2 log', Log.Take());
        Observer.Observe('first2 row', Host.ParentNo.Value);
        Observer.Observe('first2 linked', Host.Linked.ChildNo.Value);
        Host.Close();
        Observer.Expect('next ok', 'Yes');
        Observer.Expect('next log', 'H.AGR2;H.AGCR2;L.AGR21;L.AGR22;L.AGR21;L.AGR21;L.AGCR21;');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;L.AGR12;L.AGR11;L.AGR12;L.AGR12;L.AGCR12;');
        Observer.Expect('first2 ok', 'Yes');
        Observer.Expect('first2 log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first2 row', '1');
        Observer.Expect('first2 linked', '12');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_Card_DirtyFirstTwoRows()
    var
        Observer: Codeunit "Probe Observer";
        Parent: Record "ALT Parent";
        Host: TestPage "TP FSP Card Host";
    begin
        // [Cell 116] Card host with two rows: OpenEdit, a host field changed by SetValue, First on the current row
        Initialize();
        Seed(2);
        Host.OpenEdit();
        Log.Take();
        Host.ParentCode.SetValue('NEW');
        Observer.Observe('setvalue log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first code', Host.ParentCode.Value);
        Parent.Get(1);
        Observer.Observe('stored code', Parent."Code");
        Host.Close();
        Observer.Expect('setvalue log', '');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first code', 'NEW');
        Observer.Expect('stored code', 'NEW');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_NoType_DirtyFirstTwoRows()
    var
        Observer: Codeunit "Probe Observer";
        Parent: Record "ALT Parent";
        Host: TestPage "TP FSP NoType Host";
    begin
        // [Cell 117] Host without a PageType with two rows: OpenEdit, a host field changed by SetValue, First on the current row
        Initialize();
        Seed(2);
        Host.OpenEdit();
        Log.Take();
        Host.ParentCode.SetValue('NEW');
        Observer.Observe('setvalue log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first code', Host.ParentCode.Value);
        Parent.Get(1);
        Observer.Observe('stored code', Parent."Code");
        Host.Close();
        Observer.Expect('setvalue log', '');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first code', 'NEW');
        Observer.Expect('stored code', 'NEW');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_List_DirtyFirstTwoRows()
    var
        Observer: Codeunit "Probe Observer";
        Parent: Record "ALT Parent";
        Host: TestPage "TP FSP List Host";
    begin
        // [Cell 118] List host with two rows: OpenEdit, a host field changed by SetValue, First on the current row
        Initialize();
        Seed(2);
        Host.OpenEdit();
        Log.Take();
        Host.ParentCode.SetValue('NEW');
        Observer.Observe('setvalue log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first code', Host.ParentCode.Value);
        Parent.Get(1);
        Observer.Observe('stored code', Parent."Code");
        Host.Close();
        Observer.Expect('setvalue log', '');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', '');
        Observer.Expect('first code', 'NEW');
        Observer.Expect('stored code', 'P1');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_List_ViewDirtyFirstTwoRows()
    var
        Observer: Codeunit "Probe Observer";
        Parent: Record "ALT Parent";
        Host: TestPage "TP FSP List Host";
    begin
        // [Cell 119] List host with two rows: OpenView, a host field changed by SetValue, First on the current row
        Initialize();
        Seed(2);
        Host.OpenView();
        Log.Take();
        Host.ParentCode.SetValue('NEW');
        Observer.Observe('setvalue log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first code', Host.ParentCode.Value);
        Parent.Get(1);
        Observer.Observe('stored code', Parent."Code");
        Host.Close();
        Observer.Expect('setvalue log', '');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', '');
        Observer.Expect('first code', 'NEW');
        Observer.Expect('stored code', 'P1');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_Doc_DirtyFirstTwoRows()
    var
        Observer: Codeunit "Probe Observer";
        Parent: Record "ALT Parent";
        Host: TestPage "TP FSP Doc Host";
    begin
        // [Cell 120] Document host with two rows: OpenEdit, First on the current row; a host field changed by SetValue, First again
        Initialize();
        Seed(2);
        Host.OpenEdit();
        Log.Take();
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Host.ParentCode.SetValue('NEW');
        Observer.Observe('setvalue log', Log.Take());
        Observer.Observe('first2 ok', Format(Host.First()));
        Observer.Observe('first2 log', Log.Take());
        Observer.Observe('first2 code', Host.ParentCode.Value);
        Parent.Get(1);
        Observer.Observe('stored code', Parent."Code");
        Host.Close();
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('setvalue log', '');
        Observer.Expect('first2 ok', 'Yes');
        Observer.Expect('first2 log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first2 code', 'NEW');
        Observer.Expect('stored code', 'NEW');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_ListPlus_DirtyFirstTwoRows()
    var
        Observer: Codeunit "Probe Observer";
        Parent: Record "ALT Parent";
        Host: TestPage "TP FSP ListPlus Host";
    begin
        // [Cell 121] ListPlus host with two rows: OpenEdit, First on the current row; a host field changed by SetValue, First again
        Initialize();
        Seed(2);
        Host.OpenEdit();
        Log.Take();
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Host.ParentCode.SetValue('NEW');
        Observer.Observe('setvalue log', Log.Take());
        Observer.Observe('first2 ok', Format(Host.First()));
        Observer.Observe('first2 log', Log.Take());
        Observer.Observe('first2 code', Host.ParentCode.Value);
        Parent.Get(1);
        Observer.Observe('stored code', Parent."Code");
        Host.Close();
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('setvalue log', '');
        Observer.Expect('first2 ok', 'Yes');
        Observer.Expect('first2 log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first2 code', 'NEW');
        Observer.Expect('stored code', 'NEW');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_Wks_DirtyFirstTwoRows()
    var
        Observer: Codeunit "Probe Observer";
        Parent: Record "ALT Parent";
        Host: TestPage "TP FSP Wks Host";
    begin
        // [Cell 122] Worksheet host with two rows: OpenEdit, First on the current row; a host field changed by SetValue, First again
        Initialize();
        Seed(2);
        Host.OpenEdit();
        Log.Take();
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Host.ParentCode.SetValue('NEW');
        Observer.Observe('setvalue log', Log.Take());
        Observer.Observe('first2 ok', Format(Host.First()));
        Observer.Observe('first2 log', Log.Take());
        Observer.Observe('first2 code', Host.ParentCode.Value);
        Parent.Get(1);
        Observer.Observe('stored code', Parent."Code");
        Host.Close();
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', '');
        Observer.Expect('setvalue log', '');
        Observer.Expect('first2 ok', 'Yes');
        Observer.Expect('first2 log', '');
        Observer.Expect('first2 code', 'NEW');
        Observer.Expect('stored code', 'P1');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_Card_DirtyFirstTenRows()
    var
        Observer: Codeunit "Probe Observer";
        Parent: Record "ALT Parent";
        Host: TestPage "TP FSP Card Host";
    begin
        // [Cell 123] Card host with ten rows: OpenEdit, a host field changed by SetValue, First on the current row
        Initialize();
        Seed(10);
        Host.OpenEdit();
        Log.Take();
        Host.ParentCode.SetValue('NEW');
        Observer.Observe('setvalue log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first code', Host.ParentCode.Value);
        Parent.Get(1);
        Observer.Observe('stored code', Parent."Code");
        Host.Close();
        Observer.Expect('setvalue log', '');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first code', 'NEW');
        Observer.Expect('stored code', 'NEW');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_NoType_DirtyFirstTenRows()
    var
        Observer: Codeunit "Probe Observer";
        Parent: Record "ALT Parent";
        Host: TestPage "TP FSP NoType Host";
    begin
        // [Cell 124] Host without a PageType with ten rows: OpenEdit, a host field changed by SetValue, First on the current row
        Initialize();
        Seed(10);
        Host.OpenEdit();
        Log.Take();
        Host.ParentCode.SetValue('NEW');
        Observer.Observe('setvalue log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first code', Host.ParentCode.Value);
        Parent.Get(1);
        Observer.Observe('stored code', Parent."Code");
        Host.Close();
        Observer.Expect('setvalue log', '');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first code', 'NEW');
        Observer.Expect('stored code', 'NEW');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_List_DirtyFirstTenRows()
    var
        Observer: Codeunit "Probe Observer";
        Parent: Record "ALT Parent";
        Host: TestPage "TP FSP List Host";
    begin
        // [Cell 125] List host with ten rows: OpenEdit, a host field changed by SetValue, First on the current row
        Initialize();
        Seed(10);
        Host.OpenEdit();
        Log.Take();
        Host.ParentCode.SetValue('NEW');
        Observer.Observe('setvalue log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first code', Host.ParentCode.Value);
        Parent.Get(1);
        Observer.Observe('stored code', Parent."Code");
        Host.Close();
        Observer.Expect('setvalue log', '');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', '');
        Observer.Expect('first code', 'NEW');
        Observer.Expect('stored code', 'P1');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_List_ViewDirtyFirstTenRows()
    var
        Observer: Codeunit "Probe Observer";
        Parent: Record "ALT Parent";
        Host: TestPage "TP FSP List Host";
    begin
        // [Cell 126] List host with ten rows: OpenView, a host field changed by SetValue, First on the current row
        Initialize();
        Seed(10);
        Host.OpenView();
        Log.Take();
        Host.ParentCode.SetValue('NEW');
        Observer.Observe('setvalue log', Log.Take());
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Observer.Observe('first code', Host.ParentCode.Value);
        Parent.Get(1);
        Observer.Observe('stored code', Parent."Code");
        Host.Close();
        Observer.Expect('setvalue log', '');
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', '');
        Observer.Expect('first code', 'NEW');
        Observer.Expect('stored code', 'P1');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_Doc_DirtyFirstTenRows()
    var
        Observer: Codeunit "Probe Observer";
        Parent: Record "ALT Parent";
        Host: TestPage "TP FSP Doc Host";
    begin
        // [Cell 127] Document host with ten rows: OpenEdit, First on the current row; a host field changed by SetValue, First again
        Initialize();
        Seed(10);
        Host.OpenEdit();
        Log.Take();
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Host.ParentCode.SetValue('NEW');
        Observer.Observe('setvalue log', Log.Take());
        Observer.Observe('first2 ok', Format(Host.First()));
        Observer.Observe('first2 log', Log.Take());
        Observer.Observe('first2 code', Host.ParentCode.Value);
        Parent.Get(1);
        Observer.Observe('stored code', Parent."Code");
        Host.Close();
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('setvalue log', '');
        Observer.Expect('first2 ok', 'Yes');
        Observer.Expect('first2 log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first2 code', 'NEW');
        Observer.Expect('stored code', 'NEW');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_ListPlus_DirtyFirstTenRows()
    var
        Observer: Codeunit "Probe Observer";
        Parent: Record "ALT Parent";
        Host: TestPage "TP FSP ListPlus Host";
    begin
        // [Cell 128] ListPlus host with ten rows: OpenEdit, First on the current row; a host field changed by SetValue, First again
        Initialize();
        Seed(10);
        Host.OpenEdit();
        Log.Take();
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Host.ParentCode.SetValue('NEW');
        Observer.Observe('setvalue log', Log.Take());
        Observer.Observe('first2 ok', Format(Host.First()));
        Observer.Observe('first2 log', Log.Take());
        Observer.Observe('first2 code', Host.ParentCode.Value);
        Parent.Get(1);
        Observer.Observe('stored code', Parent."Code");
        Host.Close();
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('setvalue log', '');
        Observer.Expect('first2 ok', 'Yes');
        Observer.Expect('first2 log', 'H.AGR1;H.AGCR1;');
        Observer.Expect('first2 code', 'NEW');
        Observer.Expect('stored code', 'NEW');
        Observer.Verify();
    end;

    [Test]
    procedure FSP_Wks_DirtyFirstTenRows()
    var
        Observer: Codeunit "Probe Observer";
        Parent: Record "ALT Parent";
        Host: TestPage "TP FSP Wks Host";
    begin
        // [Cell 129] Worksheet host with ten rows: OpenEdit, First on the current row; a host field changed by SetValue, First again
        Initialize();
        Seed(10);
        Host.OpenEdit();
        Log.Take();
        Observer.Observe('first ok', Format(Host.First()));
        Observer.Observe('first log', Log.Take());
        Host.ParentCode.SetValue('NEW');
        Observer.Observe('setvalue log', Log.Take());
        Observer.Observe('first2 ok', Format(Host.First()));
        Observer.Observe('first2 log', Log.Take());
        Observer.Observe('first2 code', Host.ParentCode.Value);
        Parent.Get(1);
        Observer.Observe('stored code', Parent."Code");
        Host.Close();
        Observer.Expect('first ok', 'Yes');
        Observer.Expect('first log', '');
        Observer.Expect('setvalue log', '');
        Observer.Expect('first2 ok', 'Yes');
        Observer.Expect('first2 log', '');
        Observer.Expect('first2 code', 'NEW');
        Observer.Expect('stored code', 'P1');
        Observer.Verify();
    end;
}