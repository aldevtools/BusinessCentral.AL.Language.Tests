// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-first-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160), ALT Parent (60004), ALT Child (60005), ALT Universal (60000); the pages and codeunits of
//   FirstStayPartsPages.al (62510..62535)
// Probe: written with the Probe Observer against a local BC 29.1.57326.57497 service tier; every literal asserted below is what that
//   tier produced.
// Abbreviations: AGCR is OnAfterGetCurrRecord, AGR is OnAfterGetRecord; FSP in object names is First Stay Parts.
//
// More cells of FirstStayParts.al (#10369, review round 1), with its hosts, parts and log:
//   cells 81-90   the linked and the unlinked part moved with First, Last, Previous, GoToKey or GoToRecord onto their second row
//                 (First and Previous do not move them), then the host's First on its current row, on the List and the Card host
//   cells 91-110  cells 1-5, 58, 14-17 with two and with ten rows
//   cells 111-115 Next, First back to the first row, First on it again, on the List host with two, three and ten rows and on the
//                 Card host with two and ten rows
//   cells 116-129 cells 22, 63, 23, 47, 49, 50 and 48 with two and with ten rows
// Facts: a part keeps the row the test moved it to with First, Last, Previous, GoToKey or GoToRecord when the host's First
//   stays on its row, and runs nothing; the host runs what it runs in FirstStayParts.al. A First that stays after earlier calls
//   answers on two and ten rows as on three: a List or Worksheet host runs nothing, a Card, Document, ListPlus host or a host
//   without a PageType runs OnAfterGetRecord and OnAfterGetCurrRecord; after a SetValue a Card, Document, ListPlus host and a
//   host without a PageType save the row, a List and a Worksheet host do not.
// Not measured: part moves on the Document, ListPlus and Worksheet host, with OpenEdit, or two different moves; a host the test
//   opened other than with OpenView or OpenEdit.
// BC versions: 29.1 on a local service tier; 27.5, 28.5 and 29.0 on local corpus legs (every cell on each).

codeunit 62536 "TP FSP First Stay More"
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
