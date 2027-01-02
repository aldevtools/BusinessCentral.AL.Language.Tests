// BC Documentation: Page.RunModal method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal-method
// Scope: OK of a lookup page whose current row leaves the page's filtered or marked view while the page is open, by a page action
//   or a SetValue (al-runner issue 10011). The change by another record variable is in Y68LookupGetRecord.al (Q6).
// Fixtures used: own table and pages in this file.
// Probe: written against observed behavior of BC 27.5, 28.5 and 29.0.

table 97950 "LRL Pad"
{
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Closed; Boolean) { }
        field(3; Name; Text[30]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

codeunit 97356 "LRL Pad Log"
{
    SingleInstance = true;

    var
        Txt: Text;

    procedure Add(S: Text)
    begin
        Txt += S + ';';
    end;

    procedure Take() R: Text
    begin
        R := Txt;
        Txt := '';
    end;
}

page 97980 "LRL Pad List"
{
    PageType = List;
    SourceTable = "LRL Pad";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Closed; Rec.Closed) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(CloseRow)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "LRL Pad Log";
                begin
                    Rec.Closed := true;
                    Rec.Modify();
                end;
            }
            action(CloseRowUpdate)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "LRL Pad Log";
                begin
                    Rec.Closed := true;
                    Rec.Modify();
                    CurrPage.Update(false);
                end;
            }
            action(DeleteRow)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "LRL Pad Log";
                begin
                    Rec.Delete();
                end;
            }
            action(UnmarkRow)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "LRL Pad Log";
                begin
                    Rec.Mark(false);
                end;
            }
            action(Nothing)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "LRL Pad Log";
                begin
                    Log.Add('nothing');
                end;
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LRL Pad Log";
    begin
        Log.Add('qcp ' + Format(CloseAction) + ' no=' + Rec."No.");
        exit(true);
    end;
}

page 97981 "LRL Pad Card"
{
    PageType = Card;
    SourceTable = "LRL Pad";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Closed; Rec.Closed) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(CloseRow)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "LRL Pad Log";
                begin
                    Rec.Closed := true;
                    Rec.Modify();
                end;
            }
            action(CloseRowUpdate)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "LRL Pad Log";
                begin
                    Rec.Closed := true;
                    Rec.Modify();
                    CurrPage.Update(false);
                end;
            }
            action(DeleteRow)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "LRL Pad Log";
                begin
                    Rec.Delete();
                end;
            }
            action(UnmarkRow)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "LRL Pad Log";
                begin
                    Rec.Mark(false);
                end;
            }
            action(Nothing)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "LRL Pad Log";
                begin
                    Log.Add('nothing');
                end;
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LRL Pad Log";
    begin
        Log.Add('qcp ' + Format(CloseAction) + ' no=' + Rec."No.");
        exit(true);
    end;
}

codeunit 97357 "LRL Pad Tests"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LRL Pad Log";
        Act: Text;
        Close: Text;
        Peek: Boolean;
        Missing: Boolean;

    local procedure Seed(Rows: Integer)
    var
        Pad: Record "LRL Pad";
        I: Integer;
    begin
        Pad.DeleteAll();
        for I := 1 to Rows do begin
            Pad.Init();
            Pad."No." := 'P' + Format(I);
            Pad.Name := 'n' + Format(I);
            Pad.Insert();
        end;
        Log.Take();
        Act := 'CloseRow';
        Close := 'OK';
        Peek := false;
        Missing := false;
        ClearLastError();
    end;

    local procedure View(var Pad: Record "LRL Pad"; FilterClosed: Boolean; Marked: Boolean)
    var
        Walk: Record "LRL Pad";
    begin
        if Marked then begin
            Walk.FindSet();
            repeat
                Pad.Get(Walk."No.");
                Pad.Mark(true);
            until Walk.Next() = 0;
        end;
        Pad.FindFirst();
        if FilterClosed then
            Pad.SetRange(Closed, false);
        if Marked then
            Pad.MarkedOnly(true);
    end;

    local procedure Report(var Pad: Record "LRL Pad"; A: Action)
    var
        Stored: Record "LRL Pad";
        S: Text;
    begin
        Observer.Observe('action', Format(A));
        Observer.Observe('rec', 'no=[' + Pad."No." + '] closed=' + Format(Pad.Closed) + ' filter=[' + Pad.GetFilter(Closed) + '] marked=' + Format(Pad.MarkedOnly()) + ' mark=' + Format(Pad.Mark()));
        Observer.Observe('empty count', Format(Pad.IsEmpty()) + ' ' + Format(Pad.Count()));
        if Stored.FindSet() then
            repeat
                S += Stored."No." + '=' + Format(Stored.Closed) + ' ';
            until Stored.Next() = 0;
        Observer.Observe('stored', S);
        Observer.Observe('log', Log.Take());
    end;

    local procedure OkError(var TP: TestPage "LRL Pad List")
    begin
        Commit();
        asserterror TP.OK().Invoke();
        Log.Add('err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure ListHandler(var TP: TestPage "LRL Pad List")
    begin
        case Act of
            'CloseRow':
                TP.CloseRow.Invoke();
            'CloseRowUpdate':
                TP.CloseRowUpdate.Invoke();
            'DeleteRow':
                TP.DeleteRow.Invoke();
            'UnmarkRow':
                TP.UnmarkRow.Invoke();
            'SetValue':
                TP.Closed.SetValue(true);
        end;
        if Peek then begin
            Log.Add('value no=' + TP."No.".Value());
            Log.Add('first=' + Format(TP.First()));
            Log.Add('value no=' + TP."No.".Value());
        end;
        if Missing then
            OkError(TP)
        else begin
            if Close = 'OK' then
                TP.OK().Invoke()
            else
                TP.Cancel().Invoke();
            Log.Add('invoked');
        end;
    end;

    [ModalPageHandler]
    procedure CardHandler(var TP: TestPage "LRL Pad Card")
    begin
        case Act of
            'CloseRow':
                TP.CloseRow.Invoke();
            'DeleteRow':
                TP.DeleteRow.Invoke();
        end;
        Commit();
        asserterror TP.OK().Invoke();
        Log.Add('err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
    end;

    [Test]
    [HandlerFunctions('ListHandler')]
    procedure Static_Filtered_CloseOnlyRow()
    var
        Pad: Record "LRL Pad";
    begin
        Seed(1);
        Missing := true;
        Act := 'CloseRow';
        Close := 'OK';
        Peek := false;
        View(Pad, true, false);
        Report(Pad, Page.RunModal(Page::"LRL Pad List", Pad));
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('rec', 'no=[] closed=No filter=[No] marked=No mark=No');
        Observer.Expect('empty count', 'Yes 0');
        Observer.Expect('stored', 'P1=Yes ');
        Observer.Expect('log', 'err=The built-in action = OK is not found on the page. code=TestActionNotFound;qcp LookupCancel no=;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListHandler')]
    procedure Static_FilteredMarked_CloseOnlyRow()
    var
        Pad: Record "LRL Pad";
    begin
        Seed(1);
        Missing := true;
        Act := 'CloseRow';
        Close := 'OK';
        Peek := false;
        View(Pad, true, true);
        Report(Pad, Page.RunModal(Page::"LRL Pad List", Pad));
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('rec', 'no=[] closed=No filter=[No] marked=Yes mark=No');
        Observer.Expect('empty count', 'Yes 0');
        Observer.Expect('stored', 'P1=Yes ');
        Observer.Expect('log', 'err=The built-in action = OK is not found on the page. code=TestActionNotFound;qcp LookupCancel no=;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListHandler')]
    procedure Static_Marked_UnmarkOnlyRow()
    var
        Pad: Record "LRL Pad";
    begin
        Seed(1);
        Missing := true;
        Act := 'UnmarkRow';
        Close := 'OK';
        Peek := false;
        View(Pad, false, true);
        Report(Pad, Page.RunModal(Page::"LRL Pad List", Pad));
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('rec', 'no=[] closed=No filter=[] marked=Yes mark=No');
        Observer.Expect('empty count', 'No 1');
        Observer.Expect('stored', 'P1=No ');
        Observer.Expect('log', 'err=The built-in action = OK is not found on the page. code=TestActionNotFound;qcp LookupCancel no=;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListHandler')]
    procedure Static_Filtered_CloseRowUpdate()
    var
        Pad: Record "LRL Pad";
    begin
        Seed(1);
        Missing := true;
        Act := 'CloseRowUpdate';
        Close := 'OK';
        Peek := false;
        View(Pad, true, false);
        Report(Pad, Page.RunModal(Page::"LRL Pad List", Pad));
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('rec', 'no=[] closed=No filter=[No] marked=No mark=No');
        Observer.Expect('empty count', 'Yes 0');
        Observer.Expect('stored', 'P1=Yes ');
        Observer.Expect('log', 'err=The built-in action = OK is not found on the page. code=TestActionNotFound;qcp LookupCancel no=;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListHandler')]
    procedure Static_Filtered_DeleteRow()
    var
        Pad: Record "LRL Pad";
    begin
        Seed(1);
        Missing := true;
        Act := 'DeleteRow';
        Close := 'OK';
        Peek := false;
        View(Pad, true, false);
        Report(Pad, Page.RunModal(Page::"LRL Pad List", Pad));
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('rec', 'no=[] closed=No filter=[No] marked=No mark=No');
        Observer.Expect('empty count', 'Yes 0');
        Observer.Expect('stored', '');
        Observer.Expect('log', 'err=The built-in action = OK is not found on the page. code=TestActionNotFound;qcp LookupCancel no=;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListHandler')]
    procedure Static_Plain_DeleteOnlyRow()
    var
        Pad: Record "LRL Pad";
    begin
        Seed(1);
        Missing := true;
        Act := 'DeleteRow';
        Close := 'OK';
        Peek := false;
        View(Pad, false, false);
        Report(Pad, Page.RunModal(Page::"LRL Pad List", Pad));
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('rec', 'no=[] closed=No filter=[] marked=No mark=No');
        Observer.Expect('empty count', 'Yes 0');
        Observer.Expect('stored', '');
        Observer.Expect('log', 'err=The built-in action = OK is not found on the page. code=TestActionNotFound;qcp LookupCancel no=;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListHandler')]
    procedure Static_Filtered_SetValueOut()
    var
        Pad: Record "LRL Pad";
    begin
        Seed(1);
        Act := 'SetValue';
        Close := 'OK';
        Peek := false;
        View(Pad, true, false);
        Report(Pad, Page.RunModal(Page::"LRL Pad List", Pad));
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('rec', 'no=[P1] closed=Yes filter=[No] marked=No mark=No');
        Observer.Expect('empty count', 'Yes 0');
        Observer.Expect('stored', 'P1=Yes ');
        Observer.Expect('log', 'qcp LookupOK no=P1;invoked;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListHandler')]
    procedure Static_Filtered_CloseOnlyRow_Cancel()
    var
        Pad: Record "LRL Pad";
    begin
        Seed(1);
        Act := 'CloseRow';
        Close := 'Cancel';
        Peek := false;
        View(Pad, true, false);
        Report(Pad, Page.RunModal(Page::"LRL Pad List", Pad));
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('rec', 'no=[] closed=No filter=[No] marked=No mark=No');
        Observer.Expect('empty count', 'Yes 0');
        Observer.Expect('stored', 'P1=Yes ');
        Observer.Expect('log', 'qcp LookupCancel no=;invoked;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListHandler')]
    procedure Static_Filtered_CloseFirstOfTwo()
    var
        Pad: Record "LRL Pad";
    begin
        Seed(2);
        Act := 'CloseRow';
        Close := 'OK';
        Peek := false;
        View(Pad, true, false);
        Report(Pad, Page.RunModal(Page::"LRL Pad List", Pad));
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('rec', 'no=[P2] closed=No filter=[No] marked=No mark=No');
        Observer.Expect('empty count', 'No 1');
        Observer.Expect('stored', 'P1=Yes P2=No ');
        Observer.Expect('log', 'qcp LookupOK no=P2;invoked;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListHandler')]
    procedure Static_Filtered_CloseFirstOfTwo_Peek()
    var
        Pad: Record "LRL Pad";
    begin
        Seed(2);
        Act := 'CloseRow';
        Close := 'OK';
        Peek := true;
        View(Pad, true, false);
        Report(Pad, Page.RunModal(Page::"LRL Pad List", Pad));
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('rec', 'no=[P2] closed=No filter=[No] marked=No mark=No');
        Observer.Expect('empty count', 'No 1');
        Observer.Expect('stored', 'P1=Yes P2=No ');
        Observer.Expect('log', 'value no=P2;first=Yes;value no=P2;qcp LookupOK no=P2;invoked;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListHandler')]
    procedure Static_Filtered_DeleteFirstOfTwo()
    var
        Pad: Record "LRL Pad";
    begin
        Seed(2);
        Act := 'DeleteRow';
        Close := 'OK';
        Peek := false;
        View(Pad, true, false);
        Report(Pad, Page.RunModal(Page::"LRL Pad List", Pad));
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('rec', 'no=[P2] closed=No filter=[No] marked=No mark=No');
        Observer.Expect('empty count', 'No 1');
        Observer.Expect('stored', 'P2=No ');
        Observer.Expect('log', 'qcp LookupOK no=P2;invoked;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure StaticCard_Filtered_CloseRow()
    var
        Pad: Record "LRL Pad";
    begin
        Seed(1);
        Missing := true;
        Act := 'CloseRow';
        Close := 'OK';
        Peek := false;
        View(Pad, true, false);
        Report(Pad, Page.RunModal(Page::"LRL Pad Card", Pad));
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('rec', 'no=[P1] closed=Yes filter=[No] marked=No mark=No');
        Observer.Expect('empty count', 'Yes 0');
        Observer.Expect('stored', 'P1=Yes ');
        Observer.Expect('log', 'qcp LookupCancel no=P1;err=The TestPage is not open. code=TestPageNotOpened;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure StaticCard_Filtered_DeleteRow()
    var
        Pad: Record "LRL Pad";
    begin
        Seed(1);
        Missing := true;
        Act := 'DeleteRow';
        Close := 'OK';
        Peek := false;
        View(Pad, true, false);
        Report(Pad, Page.RunModal(Page::"LRL Pad Card", Pad));
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('rec', 'no=[] closed=No filter=[No] marked=No mark=No');
        Observer.Expect('empty count', 'Yes 0');
        Observer.Expect('stored', '');
        Observer.Expect('log', 'qcp LookupCancel no=;err=The TestPage is not open. code=TestPageNotOpened;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListHandler')]
    procedure Var_Filtered_CloseOnlyRow()
    var
        Pad: Record "LRL Pad";
        Got: Record "LRL Pad";
        PadList: Page "LRL Pad List";
        A: Action;
    begin
        Seed(1);
        Missing := true;
        Act := 'CloseRow';
        View(Pad, true, false);
        PadList.SetTableView(Pad);
        PadList.SetRecord(Pad);
        PadList.LookupMode(true);
        A := PadList.RunModal();
        PadList.GetRecord(Got);
        Observer.Observe('getRecord', 'no=[' + Got."No." + '] closed=' + Format(Got.Closed));
        Report(Pad, A);
        Observer.Expect('getRecord', 'no=[] closed=No');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('rec', 'no=[P1] closed=No filter=[No] marked=No mark=No');
        Observer.Expect('empty count', 'Yes 0');
        Observer.Expect('stored', 'P1=Yes ');
        Observer.Expect('log', 'err=The built-in action = OK is not found on the page. code=TestActionNotFound;qcp LookupCancel no=;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListHandler')]
    procedure Var_FilteredMarked_CloseOnlyRow()
    var
        Pad: Record "LRL Pad";
        Got: Record "LRL Pad";
        PadList: Page "LRL Pad List";
        A: Action;
    begin
        Seed(1);
        Missing := true;
        Act := 'CloseRow';
        View(Pad, true, true);
        PadList.SetTableView(Pad);
        PadList.SetRecord(Pad);
        PadList.LookupMode(true);
        A := PadList.RunModal();
        PadList.GetRecord(Got);
        Observer.Observe('getRecord', 'no=[' + Got."No." + '] closed=' + Format(Got.Closed));
        Report(Pad, A);
        Observer.Expect('getRecord', 'no=[] closed=No');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('rec', 'no=[P1] closed=No filter=[No] marked=Yes mark=Yes');
        Observer.Expect('empty count', 'Yes 0');
        Observer.Expect('stored', 'P1=Yes ');
        Observer.Expect('log', 'err=The built-in action = OK is not found on the page. code=TestActionNotFound;qcp LookupCancel no=;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListHandler')]
    procedure Var_Filtered_DeleteRow()
    var
        Pad: Record "LRL Pad";
        Got: Record "LRL Pad";
        PadList: Page "LRL Pad List";
        A: Action;
    begin
        Seed(1);
        Missing := true;
        Act := 'DeleteRow';
        View(Pad, true, false);
        PadList.SetTableView(Pad);
        PadList.SetRecord(Pad);
        PadList.LookupMode(true);
        A := PadList.RunModal();
        PadList.GetRecord(Got);
        Observer.Observe('getRecord', 'no=[' + Got."No." + '] closed=' + Format(Got.Closed));
        Report(Pad, A);
        Observer.Expect('getRecord', 'no=[] closed=No');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('rec', 'no=[P1] closed=No filter=[No] marked=No mark=No');
        Observer.Expect('empty count', 'Yes 0');
        Observer.Expect('stored', '');
        Observer.Expect('log', 'err=The built-in action = OK is not found on the page. code=TestActionNotFound;qcp LookupCancel no=;');
        Observer.Verify();
    end;

    local procedure Initialize()
    begin
        Seed(1);
    end;

    // The row leaves the view through another record variable, not through the page (al-runner issue 10011, the reporter's own test).
    local procedure CloseByOtherVariableAndOk(var TP: TestPage "LRL Pad List")
    var
        Other: Record "LRL Pad";
    begin
        Other.Get('P1');
        Other.Closed := true;
        Other.Modify();
        TP.OK().Invoke();
        Log.Add('invoked');
    end;

    [ModalPageHandler]
    procedure OtherVariableHandler(var TP: TestPage "LRL Pad List")
    begin
        CloseByOtherVariableAndOk(TP);
    end;

    [Test]
    [HandlerFunctions('OtherVariableHandler')]
    procedure OtherVar_FilteredMarked_CloseOnlyRow()
    // CLAIM: another variable closes the only row of a filtered, marked-only lookup while it is open: OK is found, RunModal returns LookupOK and
    // the view is empty afterwards. With a page action instead, OK is not found (Static_FilteredMarked_CloseOnlyRow).
    var
        Pad: Record "LRL Pad";
    begin
        Initialize();
        View(Pad, true, true);
        Report(Pad, Page.RunModal(Page::"LRL Pad List", Pad));
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('rec', 'no=[P1] closed=No filter=[No] marked=Yes mark=Yes');
        Observer.Expect('empty count', 'Yes 0');
        Observer.Expect('stored', 'P1=Yes ');
        Observer.Expect('log', 'qcp LookupOK no=P1;invoked;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OtherVariableHandler')]
    procedure OtherVar_MarkedByKey_CloseOnlyRow()
    // CLAIM: as OtherVar_FilteredMarked_CloseOnlyRow when the row was marked after an assignment to the key field, without a Get.
    var
        Pad: Record "LRL Pad";
    begin
        Initialize();
        Pad."No." := 'P1';
        Pad.Mark(true);
        Pad.SetRange(Closed, false);
        Pad.MarkedOnly(true);
        Report(Pad, Page.RunModal(Page::"LRL Pad List", Pad));
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('rec', 'no=[P1] closed=No filter=[No] marked=Yes mark=Yes');
        Observer.Expect('empty count', 'Yes 0');
        Observer.Expect('stored', 'P1=Yes ');
        Observer.Expect('log', 'qcp LookupOK no=P1;invoked;');
        Observer.Verify();
    end;
}
