// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-getrecord-method
// Scope: in-scope (Cloud). TestPage in a ModalPageHandler.
// Fixtures used: SetRecordGetRecordObjects.al, Library Assert.
// Area: what GetRecord on a Card page variable gives after SetRecord, SetTableView, and a second RunModal.
// The handler leaves by: step 'ok' the OK action; 'cancel' the Cancel action; 'walk' notes every row, then Cancel;
// otherwise it first moves the row out of the group by code, then Cancel.
// Measured on BC 27.5, 28.5 and 29.0. Five tests have another value on the 28 series (BC28PLUS and not BC29PLUS).
// local object: the page shapes are what the tests check
// BC versions: 27.5, 28.5, 29.0

codeunit 94703 "SGR Card Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Data: Codeunit "SGR Data";
        Step: Text;
        Which: Code[10];
        Seen: Text;

    local procedure Check(Expected: Text; Actual: Text)
    begin
        Assert.AreEqual(Expected, Actual, 'BC value');
    end;

    local procedure Start(var R: Record "SGR Row"; Codes: Text)
    begin
        Step := '';
        Seen := '';
        Which := 'A';
        Data.Rows(R, Codes);
    end;

    local procedure Go(var Pg: Page "SGR Card"; How: Text): Text
    var
        A: Action;
    begin
        Step := How;
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Step := '';
        exit(Format(A));
    end;

    local procedure Got(var Pg: Page "SGR Card"): Text
    var
        Other: Record "SGR Row";
    begin
        Pg.GetRecord(Other);
        exit(Data.Show(Other));
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure Set_Record()
    var
        R: Record "SGR Row";
        Pg: Page "SGR Card";
    begin
        // [SCENARIO] SetRecord, the handler moves the row out of the filter and cancels: GetRecord gives the stored row.
        Start(R, 'A');
        Pg.SetRecord(R);
        Go(Pg, '');
        Check('A/storedA/X/3', Got(Pg));
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure Set_Record_LeftRow_Result()
    var
        R: Record "SGR Row";
        Pg: Page "SGR Card";
    begin
        // [SCENARIO] SetRecord, the handler moves the row out of the filter and cancels: RunModal returns LookupCancel.
        Start(R, 'A');
        Pg.SetRecord(R);
        Check('LookupCancel', Go(Pg, ''));
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure Set_Record_Cancel()
    var
        R: Record "SGR Row";
        Pg: Page "SGR Card";
        A: Text;
    begin
        // [SCENARIO] SetRecord, the handler cancels without a change: GetRecord gives the row.
        Start(R, 'A');
        Pg.SetRecord(R);
        A := Go(Pg, 'cancel');
        Check('LookupCancel;A/storedA/C/3', A + ';' + Got(Pg));
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure Set_View()
    var
        R: Record "SGR Row";
        Pg: Page "SGR Card";
    begin
        // [SCENARIO] SetTableView, the row leaves the view while the page is open: GetRecord gives an empty record.
        Start(R, 'A');
        Pg.SetTableView(R);
        Go(Pg, '');
#if BC28PLUS and not BC29PLUS
        Check('//C/7', Got(Pg));
#else
        Check('///7', Got(Pg));
#endif
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure Set_RecordThenView()
    var
        R: Record "SGR Row";
        Pg: Page "SGR Card";
    begin
        // [SCENARIO] SetRecord then SetTableView, the row leaves the view: GetRecord still gives the stored row.
        Start(R, 'A');
        Pg.SetRecord(R);
        Pg.SetTableView(R);
        Go(Pg, '');
        Check('A/storedA/X/3', Got(Pg));
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure Set_ViewThenRecord()
    var
        R: Record "SGR Row";
        Pg: Page "SGR Card";
    begin
        // [SCENARIO] SetTableView then SetRecord, the row leaves the view: GetRecord still gives the stored row.
        Start(R, 'A');
        Pg.SetTableView(R);
        Pg.SetRecord(R);
        Go(Pg, '');
        Check('A/storedA/X/3', Got(Pg));
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure Set_Nothing()
    var
        R: Record "SGR Row";
        Pg: Page "SGR Card";
    begin
        // [SCENARIO] No SetRecord and no SetTableView, the handler changes the row: GetRecord gives the stored row.
        Start(R, 'A');
        Go(Pg, '');
        Check('A/storedA/X/3', Got(Pg));
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure RecordThenView_LeftRow_Result()
    var
        R: Record "SGR Row";
        Pg: Page "SGR Card";
    begin
        // [SCENARIO] SetRecord then SetTableView, the row leaves the view: RunModal returns LookupCancel.
        Start(R, 'A');
        Pg.SetRecord(R);
        Pg.SetTableView(R);
        Check('LookupCancel', Go(Pg, ''));
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure Between_SetRecord()
    var
        R: Record "SGR Row";
        Pg: Page "SGR Card";
    begin
        // [SCENARIO] SetRecord after the page closed, the row left the view: GetRecord gives the record just set.
        Start(R, 'A');
        Pg.SetTableView(R);
        Go(Pg, '');
        R.Name := 'later';
        Pg.SetRecord(R);
        Check('A/later/C/3', Got(Pg));
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure Between_SetView()
    var
        R: Record "SGR Row";
        Pg: Page "SGR Card";
    begin
        // [SCENARIO] SetTableView after the page closed, the row left the view: GetRecord stays empty.
        Start(R, 'A');
        Pg.SetTableView(R);
        Go(Pg, '');
        Pg.SetTableView(R);
#if BC28PLUS and not BC29PLUS
        Check('//C/7', Got(Pg));
#else
        Check('///7', Got(Pg));
#endif
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure Between_SetRecordAndView()
    var
        R: Record "SGR Row";
        Pg: Page "SGR Card";
    begin
        // [SCENARIO] SetRecord then SetTableView after the page closed: GetRecord gives the record set.
        Start(R, 'A');
        Pg.SetTableView(R);
        Go(Pg, '');
        R.Name := 'later';
        Pg.SetRecord(R);
        Pg.SetTableView(R);
        Check('A/later/C/3', Got(Pg));
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure Between_SetRecordTwice()
    var
        R: Record "SGR Row";
        Pg: Page "SGR Card";
    begin
        // [SCENARIO] Two SetRecord calls after the page closed: GetRecord gives the second record.
        Start(R, 'A');
        Pg.SetTableView(R);
        Go(Pg, '');
        R.Name := 'later';
        Pg.SetRecord(R);
        R.Name := 'last';
        Pg.SetRecord(R);
        Check('A/last/C/3', Got(Pg));
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure Between_SetRecordAfterRowStayed()
    var
        R: Record "SGR Row";
        Pg: Page "SGR Card";
    begin
        // [SCENARIO] SetRecord after a cancelled page whose row stayed in the view: GetRecord gives the record set.
        Start(R, 'A');
        Pg.SetTableView(R);
        Go(Pg, 'cancel');
        R.Name := 'later';
        Pg.SetRecord(R);
        Check('A/later/C/3', Got(Pg));
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure Second_AfterOk_View()
    var
        R: Record "SGR Row";
        Pg: Page "SGR Card";
    begin
        // [SCENARIO] OK, then a second run in which the row leaves the view: GetRecord gives the stored row.
        Start(R, 'A');
        Pg.SetTableView(R);
        Go(Pg, 'ok');
        Go(Pg, '');
        Check('A/storedA/X/3', Got(Pg));
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure Second_AfterOk_ViewSetAgain()
    var
        R: Record "SGR Row";
        Pg: Page "SGR Card";
    begin
        // [SCENARIO] OK, SetTableView again, the row leaves the view in the second run: GetRecord gives the stored row.
        Start(R, 'A');
        Pg.SetTableView(R);
        Go(Pg, 'ok');
        Pg.SetTableView(R);
        Go(Pg, '');
        Check('A/storedA/X/3', Got(Pg));
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure Second_AfterOk_RecordSetAgain()
    var
        R: Record "SGR Row";
        Pg: Page "SGR Card";
    begin
        // [SCENARIO] OK, SetRecord, the row leaves the view in the second run: GetRecord gives the stored row.
        Start(R, 'A');
        Pg.SetTableView(R);
        Go(Pg, 'ok');
        Pg.SetRecord(R);
        Go(Pg, '');
        Check('A/storedA/X/3', Got(Pg));
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure Second_AfterOk_NoView()
    var
        R: Record "SGR Row";
        Pg: Page "SGR Card";
    begin
        // [SCENARIO] No view, OK, then a second run that changes the row: GetRecord gives the stored row.
        Start(R, 'A');
        Go(Pg, 'ok');
        Go(Pg, '');
        Check('A/storedA/X/3', Got(Pg));
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure Second_AfterOk_ViewNotRunAgain()
    var
        R: Record "SGR Row";
        Pg: Page "SGR Card";
    begin
        // [SCENARIO] One run closed by OK: GetRecord gives the row.
        Start(R, 'A');
        Pg.SetTableView(R);
        Go(Pg, 'ok');
        Check('A/storedA/C/3', Got(Pg));
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure Second_AfterOk_ViewWithoutFilter()
    var
        R: Record "SGR Row";
        Pg: Page "SGR Card";
    begin
        // [SCENARIO] A view without a filter, OK, then a cancelled second run: GetRecord gives the row.
        Start(R, 'A');
        R.Reset();
        Pg.SetTableView(R);
        Go(Pg, 'ok');
        Go(Pg, 'cancel');
        Check('A/storedA/C/3', Got(Pg));
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure Second_AfterOk_TwoRowsOneInView()
    var
        R: Record "SGR Row";
        Pg: Page "SGR Card";
    begin
        // [SCENARIO] Row B is outside the view: after OK, the second run shows only row A.
        Start(R, 'AB');
        Data.LeaveView('B');
        Pg.SetTableView(R);
        Go(Pg, 'ok');
        Go(Pg, 'walk');
        Check('A', Seen);
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure Second_AfterCancel_View()
    var
        R: Record "SGR Row";
        Pg: Page "SGR Card";
    begin
        // [SCENARIO] Cancel, then a second run in which the row leaves the view: GetRecord gives the stored row.
        Start(R, 'A');
        Pg.SetTableView(R);
        Go(Pg, 'cancel');
        Go(Pg, '');
        Check('A/storedA/X/3', Got(Pg));
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure Second_AfterCancel_NoView()
    var
        R: Record "SGR Row";
        Pg: Page "SGR Card";
    begin
        // [SCENARIO] No view, cancel, then a second run that changes the row: GetRecord gives the stored row.
        Start(R, 'A');
        Go(Pg, 'cancel');
        Go(Pg, '');
        Check('A/storedA/X/3', Got(Pg));
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure Second_AfterLeft_View()
    var
        R: Record "SGR Row";
        Pg: Page "SGR Card";
    begin
        // [SCENARIO] The row leaves the view in two runs, restored in between: GetRecord gives an empty record.
        Start(R, 'A');
        Pg.SetTableView(R);
        Go(Pg, '');
        Data.Rows(R, 'A');
        Go(Pg, '');
#if BC28PLUS and not BC29PLUS
        Check('//C/7', Got(Pg));
#else
        Check('///7', Got(Pg));
#endif
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure Second_AfterLeft_RowStays()
    var
        R: Record "SGR Row";
        Pg: Page "SGR Card";
    begin
        // [SCENARIO] The row left the view in the first run and stays in the second: GetRecord gives the row.
        Start(R, 'A');
        Pg.SetTableView(R);
        Go(Pg, '');
        Data.Rows(R, 'A');
        Go(Pg, 'cancel');
        Check('A/storedA/C/3', Got(Pg));
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure Neighbor_FirstOfTwoLeft()
    var
        R: Record "SGR Row";
        Pg: Page "SGR Card";
    begin
        // [SCENARIO] Rows A and B, row A leaves the view: GetRecord gives B, on the 28 series A as it was.
        Start(R, 'AB');
        Pg.SetRecord(R);
        Pg.SetTableView(R);
        Go(Pg, '');
#if BC28PLUS and not BC29PLUS
        Check('A/storedA/C/3', Got(Pg));
#else
        Check('B/storedB/C/3', Got(Pg));
#endif
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure Neighbor_SecondOfThreeLeft()
    var
        R: Record "SGR Row";
        Pg: Page "SGR Card";
    begin
        // [SCENARIO] Rows A, B and C, row B leaves the view: GetRecord gives C, on the 28 series B as it was.
        Start(R, 'ABC');
        Which := 'B';
        R.Get('B');
        Pg.SetRecord(R);
        Pg.SetTableView(R);
        Go(Pg, '');
#if BC28PLUS and not BC29PLUS
        Check('B/storedB/C/3', Got(Pg));
#else
        Check('C/storedC/C/3', Got(Pg));
#endif
    end;

    [ModalPageHandler]
    procedure HandleCard(var P: TestPage "SGR Card")
    begin
        case Step of
            'ok':
                P.OK().Invoke();
            'cancel':
                P.Cancel().Invoke();
            'walk':
                begin
                    Seen := P."Code".Value();
                    while P.Next() do
                        Seen += P."Code".Value();
                    P.Cancel().Invoke();
                end;
            else begin
                Data.LeaveView(Which);
                P.Cancel().Invoke();
            end;
        end;
    end;
}
