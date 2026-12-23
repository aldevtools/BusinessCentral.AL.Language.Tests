// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-close-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); CloseAfterMoveObjects.al
// BC versions: 27.5+ (observed by the corpus CI)
// Area: CurrPage.Close() in a list action that leaves another row in Rec (al-runner 11249): the triggers that run, the row Rec and xRec
// hold in the action after the call and in the close triggers, and what is stored. Controls: actions that keep the shown row.
// Not measured (kept fixed in every cell): a Code[10] single-field key and three rows; no OnFindRecord or OnNextRecord, page
// part, page extension, subscriber, tree, SetAscending or user filter; page types other than List and Worksheet; OpenNew.
// The dimensions are not fully crossed: OpenEdit, RunModal, lookup, FromRowB and the single-action cells run on some pages only.

codeunit 65270 "TPG CAM Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Initialize()
    var
        Row: Record "TPG CAM Row";
        Log: Codeunit "TPG CAM Log";
    begin
        Row.DeleteAll();
        Insert('A', 'a');
        Insert('B', 'b');
        Insert('C', 'c');
        Commit();
        Log.Take();
        Log.SetVeto(false);
    end;

    local procedure Insert(No: Code[10]; Name: Text[30])
    var
        Row: Record "TPG CAM Row";
    begin
        Row."No." := No;
        Row.Name := Name;
        Row.Insert();
    end;

    local procedure Stored() Result: Text
    var
        Row: Record "TPG CAM Row";
        Log: Codeunit "TPG CAM Log";
    begin
        if Row.FindSet() then
            repeat
                Result += Log.Row(Row) + ' ';
            until Row.Next() = 0;
    end;

    [Test]
    procedure Page_CloseInAction_NoRead_Walk_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM NoRead";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.WalkClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseNoRead(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '');
        Observer.Expect('action', 'E(A.a x=A.a f=);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_NoReadCl_Walk_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM NoReadCl";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.WalkClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseNoReadCl(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '');
        Observer.Expect('action', 'Q(A.a x=A.a a=OK);X(A.a x=A.a);E(A.a x=A.a f=);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_Agr_Walk_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM Agr";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.WalkClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseAgr(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);R(A.a);E(A.a x=A.a f=);R(A.a);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_AgrCl_Walk_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM AgrCl";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.WalkClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseAgrCl(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);R(A.a);Q(A.a x=A.a a=OK);X(A.a x=A.a);E(A.a x=A.a f=);R(A.a);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_Agcr_Walk_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM Agcr";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.WalkClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseAgcr(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'C(A.a x=.);');
        Observer.Expect('action', 'E(A.a x=A.a f=);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_AgcrCl_Walk_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM AgcrCl";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.WalkClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseAgcrCl(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'C(A.a x=.);');
        Observer.Expect('action', 'Q(A.a x=A.a a=OK);X(A.a x=A.a);E(A.a x=A.a f=);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_Both_Walk_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM Both";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.WalkClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseBoth(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);R(A.a);C(A.a x=.);');
        Observer.Expect('action', 'R(A.a);R(A.a);E(A.a x=A.a f=);R(A.a);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_BothCl_Walk_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM BothCl";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.WalkClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseBothCl(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);R(A.a);C(A.a x=.);');
        Observer.Expect('action', 'R(A.a);R(A.a);Q(A.a x=A.a a=OK);X(A.a x=A.a);E(A.a x=A.a f=);R(A.a);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_Edit_Walk_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM Edit";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.WalkClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseEdit(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);R(A.a);E(A.a x=A.a f=);R(A.a);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_EditCl_Walk_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM EditCl";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.WalkClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseEditCl(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);R(A.a);Q(A.a x=A.a a=OK);X(A.a x=A.a);E(A.a x=A.a f=);R(A.a);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_Sheet_Walk_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM Sheet";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.WalkClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseSheet(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);R(A.a);E(A.a x=A.a f=);R(A.a);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_SheetCl_Walk_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM SheetCl";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.WalkClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseSheetCl(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);R(A.a);Q(A.a x=A.a a=OK);X(A.a x=A.a);E(A.a x=A.a f=);R(A.a);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_AgrQ_Walk_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM AgrQ";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.WalkClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseAgrQ(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);R(A.a);Q(A.a x=A.a a=OK);E(A.a x=A.a f=);R(A.a);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_AgrX_Walk_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM AgrX";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.WalkClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseAgrX(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);R(A.a);X(A.a x=A.a);E(A.a x=A.a f=);R(A.a);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_Temp_Walk_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM Temp";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.WalkClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseTemp(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);R(A.a);E(A.a x=A.a f=);R(A.a);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_Filtered_Walk_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM Filtered";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.WalkClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseFiltered(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);R(A.a);E(A.a x=A.a f=Name: <>z);R(A.a);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_NoRead_Get_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM NoRead";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.GetClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseNoRead(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '');
        Observer.Expect('action', 'E(A.a x=A.a f=);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_NoReadCl_Get_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM NoReadCl";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.GetClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseNoReadCl(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '');
        Observer.Expect('action', 'Q(A.a x=A.a a=OK);X(A.a x=A.a);E(A.a x=A.a f=);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_Agr_Get_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM Agr";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.GetClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseAgr(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);R(A.a);E(A.a x=A.a f=);R(A.a);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_AgrCl_Get_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM AgrCl";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.GetClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseAgrCl(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);R(A.a);Q(A.a x=A.a a=OK);X(A.a x=A.a);E(A.a x=A.a f=);R(A.a);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_Agcr_Get_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM Agcr";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.GetClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseAgcr(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'C(A.a x=.);');
        Observer.Expect('action', 'E(A.a x=A.a f=);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_AgcrCl_Get_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM AgcrCl";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.GetClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseAgcrCl(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'C(A.a x=.);');
        Observer.Expect('action', 'Q(A.a x=A.a a=OK);X(A.a x=A.a);E(A.a x=A.a f=);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_Both_Get_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM Both";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.GetClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseBoth(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);R(A.a);C(A.a x=.);');
        Observer.Expect('action', 'R(A.a);R(A.a);E(A.a x=A.a f=);R(A.a);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_BothCl_Get_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM BothCl";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.GetClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseBothCl(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);R(A.a);C(A.a x=.);');
        Observer.Expect('action', 'R(A.a);R(A.a);Q(A.a x=A.a a=OK);X(A.a x=A.a);E(A.a x=A.a f=);R(A.a);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_Edit_Get_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM Edit";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.GetClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseEdit(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);R(A.a);E(A.a x=A.a f=);R(A.a);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_EditCl_Get_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM EditCl";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.GetClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseEditCl(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);R(A.a);Q(A.a x=A.a a=OK);X(A.a x=A.a);E(A.a x=A.a f=);R(A.a);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_Sheet_Get_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM Sheet";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.GetClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseSheet(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);R(A.a);E(A.a x=A.a f=);R(A.a);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_SheetCl_Get_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM SheetCl";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.GetClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseSheetCl(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);R(A.a);Q(A.a x=A.a a=OK);X(A.a x=A.a);E(A.a x=A.a f=);R(A.a);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_SheetCl_Walk_OpenEdit_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM SheetCl";
    begin
        Initialize();
        List.OpenEdit();
        Observer.Observe('open', Log.Take());
        List.WalkClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseSheetCl(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);R(A.a);Q(A.a x=A.a a=OK);X(A.a x=A.a);E(A.a x=A.a f=);R(A.a);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_Agr_Last_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM Agr";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.LastClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseAgr(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);R(A.a);E(A.a x=A.a f=);R(A.a);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_Agr_Filter_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM Agr";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.FilterClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseAgr(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);R(A.a);E(A.a x=A.a f=);R(A.a);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_Agr_Unstored_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM Agr";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.UnstoredClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseAgr(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);R(A.a);E(A.a x=A.a f=);R(A.a);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_Agr_Changed_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM Agr";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.ChangedClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseAgr(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);R(A.a);E(A.a x=A.a f=);R(A.a);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_Agr_Modify_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM Agr";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.ModifyClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseAgr(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);R(A.a);E(A.a x=A.a f=);R(A.a);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.modified ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_Agr_Delete_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM Agr";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.DeleteClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseAgr(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);E(A.a x=A.a f=);R(B.b);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_Agr_Update_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM Agr";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.UpdateClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseAgr(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);R(A.a);E(A.a x=A.a f=);R(A.a);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_Agr_SameChanged_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM Agr";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.SameChangedClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseAgr(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);E(A.a x=A.a f=);R(A.a);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamMessageHandler')]
    procedure Page_CloseInAction_Agr_Msg_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM Agr";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.MsgClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseAgr(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);M(3 rows);R(A.a);E(A.a x=A.a f=);R(A.a);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamOtherHandler')]
    procedure Page_CloseInAction_Agr_OtherPage_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM Agr";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.OtherPageClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseAgr(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);O;R(A.a);E(A.a x=A.a f=);R(A.a);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_Agr_Walk_FromRowB_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM Agr";
    begin
        Initialize();
        List.OpenView();
        List.GoToKey('B');
        Observer.Observe('open', Log.Take());
        List.WalkClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseAgr(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(B.b);R(B.b);R(B.b);E(B.b x=B.b f=);R(B.b);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_AgrCl_Last_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM AgrCl";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.LastClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseAgrCl(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);R(A.a);Q(A.a x=A.a a=OK);X(A.a x=A.a);E(A.a x=A.a f=);R(A.a);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_AgrCl_Filter_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM AgrCl";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.FilterClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseAgrCl(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);R(A.a);Q(A.a x=A.a a=OK);X(A.a x=A.a);E(A.a x=A.a f=);R(A.a);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_AgrCl_Unstored_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM AgrCl";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.UnstoredClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseAgrCl(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);R(A.a);Q(A.a x=A.a a=OK);X(A.a x=A.a);E(A.a x=A.a f=);R(A.a);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_AgrCl_Changed_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM AgrCl";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.ChangedClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseAgrCl(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);R(A.a);Q(A.a x=A.a a=OK);X(A.a x=A.a);E(A.a x=A.a f=);R(A.a);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_AgrCl_Modify_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM AgrCl";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.ModifyClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseAgrCl(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);R(A.a);Q(A.a x=A.a a=OK);X(A.a x=A.a);E(A.a x=A.a f=);R(A.a);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.modified ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_AgrCl_Delete_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM AgrCl";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.DeleteClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseAgrCl(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);Q(A.a x=A.a a=OK);X(A.a x=A.a);E(A.a x=A.a f=);R(B.b);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_AgrCl_Update_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM AgrCl";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.UpdateClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseAgrCl(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);R(A.a);Q(A.a x=A.a a=OK);X(A.a x=A.a);E(A.a x=A.a f=);R(A.a);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_AgrCl_SameChanged_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM AgrCl";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.SameChangedClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseAgrCl(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);Q(A.a x=A.a a=OK);X(A.a x=A.a);E(A.a x=A.a f=);R(A.a);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamMessageHandler')]
    procedure Page_CloseInAction_AgrCl_Msg_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM AgrCl";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.MsgClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseAgrCl(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);M(3 rows);R(A.a);Q(A.a x=A.a a=OK);X(A.a x=A.a);E(A.a x=A.a f=);R(A.a);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamOtherHandler')]
    procedure Page_CloseInAction_AgrCl_OtherPage_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM AgrCl";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.OtherPageClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseAgrCl(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);O;R(A.a);Q(A.a x=A.a a=OK);X(A.a x=A.a);E(A.a x=A.a f=);R(A.a);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_AgrCl_Walk_FromRowB_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM AgrCl";
    begin
        Initialize();
        List.OpenView();
        List.GoToKey('B');
        Observer.Observe('open', Log.Take());
        List.WalkClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseAgrCl(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(B.b);R(B.b);R(B.b);Q(B.b x=B.b a=OK);X(B.b x=B.b);E(B.b x=B.b f=);R(B.b);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_AgrCl_Veto_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM AgrCl";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.VetoClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('read-ok', Format(TryShownAgrCl(List, Observer)));
        Observer.ObserveError('read');
        Observer.Observe('read', Log.Take());
        Log.SetVeto(false);
        Observer.Observe('close-ok', Format(TryCloseAgrCl(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);R(A.a);Q(A.a x=A.a a=OK);E(A.a x=A.a f=);R(A.a);Q(A.a x=A.a a=OK);');
        Observer.Expect('shown', 'A.a');
        Observer.Expect('read-ok', 'Yes');
        Observer.Expect('read|text', '');
        Observer.Expect('read|code', 'PageCloseRequest');
        Observer.Expect('read', '');
        Observer.Expect('close-ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('close-log', 'Q(A.a x=A.a a=OK);X(A.a x=A.a);');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_NoReadCl_Veto_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM NoReadCl";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.VetoClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('read-ok', Format(TryShownNoReadCl(List, Observer)));
        Observer.ObserveError('read');
        Observer.Observe('read', Log.Take());
        Log.SetVeto(false);
        Observer.Observe('close-ok', Format(TryCloseNoReadCl(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '');
        Observer.Expect('action', 'Q(A.a x=A.a a=OK);E(A.a x=A.a f=);Q(A.a x=A.a a=OK);');
        Observer.Expect('shown', 'A.a');
        Observer.Expect('read-ok', 'Yes');
        Observer.Expect('read|text', '');
        Observer.Expect('read|code', 'PageCloseRequest');
        Observer.Expect('read', '');
        Observer.Expect('close-ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('close-log', 'Q(A.a x=A.a a=OK);X(A.a x=A.a);');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_AgcrCl_Veto_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM AgcrCl";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.VetoClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('read-ok', Format(TryShownAgcrCl(List, Observer)));
        Observer.ObserveError('read');
        Observer.Observe('read', Log.Take());
        Log.SetVeto(false);
        Observer.Observe('close-ok', Format(TryCloseAgcrCl(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'C(A.a x=.);');
        Observer.Expect('action', 'Q(A.a x=A.a a=OK);E(A.a x=A.a f=);Q(A.a x=A.a a=OK);');
        Observer.Expect('shown', 'A.a');
        Observer.Expect('read-ok', 'Yes');
        Observer.Expect('read|text', '');
        Observer.Expect('read|code', 'PageCloseRequest');
        Observer.Expect('read', '');
        Observer.Expect('close-ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('close-log', 'Q(A.a x=A.a a=OK);X(A.a x=A.a);');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_BothCl_Veto_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM BothCl";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.VetoClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('read-ok', Format(TryShownBothCl(List, Observer)));
        Observer.ObserveError('read');
        Observer.Observe('read', Log.Take());
        Log.SetVeto(false);
        Observer.Observe('close-ok', Format(TryCloseBothCl(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);R(A.a);C(A.a x=.);');
        Observer.Expect('action', 'R(A.a);R(A.a);Q(A.a x=A.a a=OK);E(A.a x=A.a f=);R(A.a);Q(A.a x=A.a a=OK);');
        Observer.Expect('shown', 'A.a');
        Observer.Expect('read-ok', 'Yes');
        Observer.Expect('read|text', '');
        Observer.Expect('read|code', 'PageCloseRequest');
        Observer.Expect('read', '');
        Observer.Expect('close-ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('close-log', 'Q(A.a x=A.a a=OK);X(A.a x=A.a);');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_NoReadCl_SameChanged_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM NoReadCl";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.SameChangedClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseNoReadCl(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '');
        Observer.Expect('action', 'Q(A.a x=A.a a=OK);X(A.a x=A.a);E(A.a x=A.a f=);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_AgcrCl_SameChanged_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM AgcrCl";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.SameChangedClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseAgcrCl(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'C(A.a x=.);');
        Observer.Expect('action', 'Q(A.a x=A.a a=OK);X(A.a x=A.a);E(A.a x=A.a f=);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_Edit_Walk_OpenEdit_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM Edit";
    begin
        Initialize();
        List.OpenEdit();
        Observer.Observe('open', Log.Take());
        List.WalkClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseEdit(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);R(A.a);E(A.a x=A.a f=);R(A.a);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_EditCl_Walk_OpenEdit_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM EditCl";
    begin
        Initialize();
        List.OpenEdit();
        Observer.Observe('open', Log.Take());
        List.WalkClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseEditCl(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);R(A.a);Q(A.a x=A.a a=OK);X(A.a x=A.a);E(A.a x=A.a f=);R(A.a);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamNoReadHandler')]
    procedure Page_CloseInAction_NoRead_Walk_RunModal_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        Row: Record "TPG CAM Row";
        Result: Action;
    begin
        Initialize();
        Result := Page.RunModal(Page::"TPG CAM NoRead", Row);
        Observer.Observe('result', Format(Result));
        Observer.Observe('row', Log.Row(Row));
        Observer.Observe('log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('row', 'A.a');
        Observer.Expect('log', 'H.in;E(A.a x=A.a f=);H.out;');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamAgrHandler')]
    procedure Page_CloseInAction_Agr_Walk_RunModal_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        Row: Record "TPG CAM Row";
        Result: Action;
    begin
        Initialize();
        Result := Page.RunModal(Page::"TPG CAM Agr", Row);
        Observer.Observe('result', Format(Result));
        Observer.Observe('row', Log.Row(Row));
        Observer.Observe('log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('row', 'A.a');
        Observer.Expect('log', 'R(A.a);R(B.b);R(C.c);R(A.a);H.in;R(A.a);R(A.a);E(A.a x=A.a f=);R(A.a);H.out;');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamAgrClHandler')]
    procedure Page_CloseInAction_AgrCl_Walk_RunModal_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        Row: Record "TPG CAM Row";
        Result: Action;
    begin
        Initialize();
        Result := Page.RunModal(Page::"TPG CAM AgrCl", Row);
        Observer.Observe('result', Format(Result));
        Observer.Observe('row', Log.Row(Row));
        Observer.Observe('log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('row', 'A.a');
        Observer.Expect('log', 'R(A.a);R(B.b);R(C.c);R(A.a);H.in;R(A.a);R(A.a);Q(A.a x=A.a a=LookupCancel);X(A.a x=A.a);E(A.a x=A.a f=);R(A.a);H.out;');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamEditHandler')]
    procedure Page_CloseInAction_Edit_Walk_RunModal_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        Row: Record "TPG CAM Row";
        Result: Action;
    begin
        Initialize();
        Result := Page.RunModal(Page::"TPG CAM Edit", Row);
        Observer.Observe('result', Format(Result));
        Observer.Observe('row', Log.Row(Row));
        Observer.Observe('log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('row', 'A.a');
        Observer.Expect('log', 'R(A.a);R(B.b);R(C.c);R(A.a);H.in;R(A.a);R(A.a);E(A.a x=A.a f=);R(A.a);H.out;');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamSheetHandler')]
    procedure Page_CloseInAction_Sheet_Walk_RunModal_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        Row: Record "TPG CAM Row";
        Result: Action;
    begin
        Initialize();
        Result := Page.RunModal(Page::"TPG CAM Sheet", Row);
        Observer.Observe('result', Format(Result));
        Observer.Observe('row', Log.Row(Row));
        Observer.Observe('log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('row', 'A.a');
        Observer.Expect('log', 'R(A.a);R(B.b);R(C.c);R(A.a);H.in;R(A.a);R(A.a);E(A.a x=A.a f=);R(A.a);H.out;');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamAgrHandler')]
    procedure Page_CloseInAction_Agr_Walk_Lookup_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: Page "TPG CAM Agr";
        Row: Record "TPG CAM Row";
        Result: Action;
    begin
        Initialize();
        List.LookupMode(true);
        Result := List.RunModal();
        List.GetRecord(Row);
        Observer.Observe('result', Format(Result));
        Observer.Observe('row', Log.Row(Row));
        Observer.Observe('log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('row', 'A.a');
        Observer.Expect('log', 'R(A.a);R(B.b);R(C.c);R(A.a);H.in;R(A.a);R(A.a);E(A.a x=A.a f=);R(A.a);H.out;');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamAgrClHandler')]
    procedure Page_CloseInAction_AgrCl_Walk_Lookup_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: Page "TPG CAM AgrCl";
        Row: Record "TPG CAM Row";
        Result: Action;
    begin
        Initialize();
        List.LookupMode(true);
        Result := List.RunModal();
        List.GetRecord(Row);
        Observer.Observe('result', Format(Result));
        Observer.Observe('row', Log.Row(Row));
        Observer.Observe('log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('row', 'A.a');
        Observer.Expect('log', 'R(A.a);R(B.b);R(C.c);R(A.a);H.in;R(A.a);R(A.a);Q(A.a x=A.a a=LookupCancel);X(A.a x=A.a);E(A.a x=A.a f=);R(A.a);H.out;');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_NoRead_SameChanged_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM NoRead";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.SameChangedClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseNoRead(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '');
        Observer.Expect('action', 'E(A.a x=A.a f=);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_Agcr_SameChanged_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM Agcr";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.SameChangedClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseAgcr(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'C(A.a x=.);');
        Observer.Expect('action', 'E(A.a x=A.a f=);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_Both_SameChanged_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM Both";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.SameChangedClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseBoth(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);R(A.a);C(A.a x=.);');
        Observer.Expect('action', 'R(A.a);E(A.a x=A.a f=);R(A.a);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_Edit_SameChanged_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM Edit";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.SameChangedClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseEdit(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);E(A.a x=A.a f=);R(A.a);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_EditCl_SameChanged_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM EditCl";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.SameChangedClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseEditCl(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);Q(A.a x=A.a a=OK);X(A.a x=A.a);E(A.a x=A.a f=);R(A.a);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_Sheet_SameChanged_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM Sheet";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.SameChangedClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseSheet(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);E(A.a x=A.a f=);R(A.a);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_Agr_FilterOnly_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM Agr";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.FilterOnlyClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseAgr(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);E(A.a x=A.a f=);R(A.a);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_Agr_Key_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM Agr";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.KeyClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseAgr(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);R(A.a);E(A.a x=A.a f=);K(No. Yes);R(A.a);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_Agr_Mark_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM Agr";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.MarkClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseAgr(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);R(A.a);E(A.a x=A.a f=Marked: Yes);MK(Yes No);MC(Yes);R(C.c);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_Filtered_Reset_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM Filtered";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.ResetClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseFiltered(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);R(A.a);E(A.a x=A.a f=Name: <>z);R(A.a);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_Filtered_Filter_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM Filtered";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.FilterClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseFiltered(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);R(A.a);E(A.a x=A.a f=Name: <>z);R(A.a);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_Filtered_FilterOnly_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM Filtered";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.FilterOnlyClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseFiltered(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);E(A.a x=A.a f=Name: <>z);R(A.a);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_Filtered_Key_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM Filtered";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.KeyClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseFiltered(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);R(A.a);E(A.a x=A.a f=Name: <>z);K(Name Yes);R(A.a);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_Filtered_Group_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM Filtered";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.GroupClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseFiltered(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);R(A.a);E(A.a x=A.a f=No.: <>B);G(2 No.: <>B);G2(No.: <>B);R(A.a);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_Agr_Group_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM Agr";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.GroupClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseAgr(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);R(A.a);E(A.a x=A.a f=No.: <>B);G(2 No.: <>B);G2(No.: <>B);R(A.a);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_Agr_CloseOnly_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM Agr";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.CloseOnlyClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseAgr(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);E(A.a x=A.a f=);R(A.a);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_AgrCl_CloseOnly_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM AgrCl";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.CloseOnlyClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseAgrCl(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);Q(A.a x=A.a a=OK);X(A.a x=A.a);E(A.a x=A.a f=);R(A.a);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_NoRead_CloseOnly_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM NoRead";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.CloseOnlyClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseNoRead(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '');
        Observer.Expect('action', 'E(A.a x=A.a f=);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_NoReadCl_CloseOnly_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM NoReadCl";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.CloseOnlyClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseNoReadCl(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '');
        Observer.Expect('action', 'Q(A.a x=A.a a=OK);X(A.a x=A.a);E(A.a x=A.a f=);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_Both_CloseOnly_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM Both";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.CloseOnlyClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseBoth(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);R(A.a);C(A.a x=.);');
        Observer.Expect('action', 'R(A.a);E(A.a x=A.a f=);R(A.a);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_Edit_CloseOnly_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM Edit";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.CloseOnlyClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseEdit(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);E(A.a x=A.a f=);R(A.a);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_Filtered_CloseOnly_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM Filtered";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.CloseOnlyClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseFiltered(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);E(A.a x=A.a f=Name: <>z);R(A.a);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_Agr_ModifyShown_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM Agr";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.ModifyShownClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseAgr(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);E(A.a x=A.a f=);R(A.mod);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.mod B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_Agr_ModifyShownMoved_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM Agr";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.ModifyShownMovedClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseAgr(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);R(A.mod);E(A.a x=A.a f=);R(A.mod);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.mod B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_AgrCl_ModifyShown_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM AgrCl";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.ModifyShownClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseAgrCl(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);Q(A.a x=A.a a=OK);X(A.a x=A.a);E(A.a x=A.a f=);R(A.mod);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.mod B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_AgrCl_ModifyShownMoved_ShownRowBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TPG CAM Log";
        List: TestPage "TPG CAM AgrCl";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.ModifyShownMovedClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseAgrCl(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);R(A.mod);Q(A.a x=A.a a=OK);X(A.a x=A.a);E(A.a x=A.a f=);R(A.mod);');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.mod B.b C.c ');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryCloseNoRead(var List: TestPage "TPG CAM NoRead")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryCloseNoReadCl(var List: TestPage "TPG CAM NoReadCl")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryCloseAgr(var List: TestPage "TPG CAM Agr")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryCloseAgrCl(var List: TestPage "TPG CAM AgrCl")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryCloseAgcr(var List: TestPage "TPG CAM Agcr")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryCloseAgcrCl(var List: TestPage "TPG CAM AgcrCl")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryCloseBoth(var List: TestPage "TPG CAM Both")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryCloseBothCl(var List: TestPage "TPG CAM BothCl")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryCloseEdit(var List: TestPage "TPG CAM Edit")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryCloseEditCl(var List: TestPage "TPG CAM EditCl")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryCloseSheet(var List: TestPage "TPG CAM Sheet")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryCloseSheetCl(var List: TestPage "TPG CAM SheetCl")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryCloseAgrQ(var List: TestPage "TPG CAM AgrQ")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryCloseAgrX(var List: TestPage "TPG CAM AgrX")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryCloseTemp(var List: TestPage "TPG CAM Temp")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryCloseFiltered(var List: TestPage "TPG CAM Filtered")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryShownAgrCl(var List: TestPage "TPG CAM AgrCl"; var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('shown', List.NoF.Value() + '.' + List.NameF.Value());
    end;

    [TryFunction]
    local procedure TryShownNoReadCl(var List: TestPage "TPG CAM NoReadCl"; var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('shown', List.NoF.Value() + '.' + List.NameF.Value());
    end;

    [TryFunction]
    local procedure TryShownAgcrCl(var List: TestPage "TPG CAM AgcrCl"; var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('shown', List.NoF.Value() + '.' + List.NameF.Value());
    end;

    [TryFunction]
    local procedure TryShownBothCl(var List: TestPage "TPG CAM BothCl"; var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('shown', List.NoF.Value() + '.' + List.NameF.Value());
    end;

    [ModalPageHandler]
    procedure CamNoReadHandler(var List: TestPage "TPG CAM NoRead")
    var
        Log: Codeunit "TPG CAM Log";
    begin
        Log.Add('H.in');
        List.WalkClose.Invoke();
        Log.Add('H.out');
    end;

    [ModalPageHandler]
    procedure CamAgrHandler(var List: TestPage "TPG CAM Agr")
    var
        Log: Codeunit "TPG CAM Log";
    begin
        Log.Add('H.in');
        List.WalkClose.Invoke();
        Log.Add('H.out');
    end;

    [ModalPageHandler]
    procedure CamAgrClHandler(var List: TestPage "TPG CAM AgrCl")
    var
        Log: Codeunit "TPG CAM Log";
    begin
        Log.Add('H.in');
        List.WalkClose.Invoke();
        Log.Add('H.out');
    end;

    [ModalPageHandler]
    procedure CamEditHandler(var List: TestPage "TPG CAM Edit")
    var
        Log: Codeunit "TPG CAM Log";
    begin
        Log.Add('H.in');
        List.WalkClose.Invoke();
        Log.Add('H.out');
    end;

    [ModalPageHandler]
    procedure CamSheetHandler(var List: TestPage "TPG CAM Sheet")
    var
        Log: Codeunit "TPG CAM Log";
    begin
        Log.Add('H.in');
        List.WalkClose.Invoke();
        Log.Add('H.out');
    end;

    [MessageHandler]
    procedure CamMessageHandler(Message: Text[1024])
    var
        Log: Codeunit "TPG CAM Log";
    begin
        Log.Add('M(' + Message + ')');
    end;

    [ModalPageHandler]
    procedure CamOtherHandler(var Other: TestPage "TPG CAM Other")
    var
        Log: Codeunit "TPG CAM Log";
    begin
        Log.Add('O');
        Other.OK().Invoke();
    end;
}
