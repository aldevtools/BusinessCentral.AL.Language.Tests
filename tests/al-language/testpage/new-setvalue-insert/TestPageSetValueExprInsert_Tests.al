// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testfield-setvalue-method
// Scope: in-scope
// Probe: measured as a standalone app on a local BC 28.5 service tier; every expected string below is what that tier produced.
// Facts: after TestPage.New, when the new row is inserted around SetValue on a control bound to a page variable (DecH and DecN
// in the header, DecR in the repeater), on Worksheet, List, ListPart and Document, by OpenEdit and in a ModalPageHandler.
// Steps: n = Name, k = "No.", f = Name again, H/h = DecH 5/7, R/r = DecR 5/7, N = non-editable DecN, z = no action.
// Not measured: BC 27.5 and 29.0 (the corpus CI checks them); the page variable is Decimal only; which property of the Item
// Tracking Lines shape suppresses OnModifyRecord; two different controls on ListPart, List, Document or a temporary source;
// a second control while nothing is typed on a modal page; OpenNew, OpenView and Trap.
// BC versions: 28 (27 and 29 by CI)

codeunit 88014 "TPG SetValueExprInsert Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "SVI Log";
        Steps: Text;

    [Test]
    procedure Sheet_NameTyped_HeaderControl_InsertsBeforeOnValidate()
    begin
        Sheet('nH', 'agr(1); agr(1); agcr(1); new; OnNewRecord; agcr(0); <n>; OnInsertRecord; OnInsert(0); val(H=5) stored=Yes count=2 rec=0/typed xrec=0/typed; <H>; OnModifyRecord; OnModify(0); rows:; 0/typed; 1/one; ');
    end;

    [Test]
    procedure Sheet_NameTyped_RepeaterControl_InsertsAtClose()
    begin
        Sheet('nR', 'agr(1); agr(1); agcr(1); new; OnNewRecord; agcr(0); <n>; val(R=5) stored=No count=1 rec=0/typed xrec=0/typed; <R>; OnInsertRecord; OnInsert(0); rows:; 0/typed; 1/one; ');
    end;

    [Test]
    procedure Sheet_KeyTyped_HeaderControl_InsertsBeforeOnValidate()
    begin
        Sheet('kH', 'agr(1); agr(1); agcr(1); new; OnNewRecord; agcr(0); <k>; OnInsertRecord; OnInsert(2); val(H=5) stored=Yes count=2 rec=2/ xrec=2/; <H>; OnModifyRecord; OnModify(2); rows:; 1/one; 2/; ');
    end;

    [Test]
    procedure Sheet_KeyTyped_RepeaterControl_InsertsAtClose()
    begin
        Sheet('kR', 'agr(1); agr(1); agcr(1); new; OnNewRecord; agcr(0); <k>; val(R=5) stored=No count=1 rec=2/ xrec=2/; <R>; OnInsertRecord; OnInsert(2); rows:; 1/one; 2/; ');
    end;

    [Test]
    procedure Sheet_KeyThenNameTyped_HeaderControl_InsertsBeforeOnValidate()
    begin
        Sheet('knH', 'agr(1); agr(1); agcr(1); new; OnNewRecord; agcr(0); <k>; <n>; OnInsertRecord; OnInsert(2); val(H=5) stored=Yes count=2 rec=2/typed xrec=2/typed; <H>; OnModifyRecord; OnModify(2); rows:; 1/one; 2/typed; ');
    end;

    [Test]
    procedure Sheet_NothingTyped_HeaderControl_InsertsNothing()
    begin
        Sheet('H', 'agr(1); agr(1); agcr(1); new; OnNewRecord; agcr(0); val(H=5) stored=No count=1 rec=0/ xrec=0/; <H>; rows:; 1/one; ');
    end;

    [Test]
    procedure Sheet_NothingTyped_RepeaterControl_InsertsNothing()
    begin
        Sheet('R', 'agr(1); agr(1); agcr(1); new; OnNewRecord; agcr(0); val(R=5) stored=No count=1 rec=0/ xrec=0/; <R>; rows:; 1/one; ');
    end;

    [Test]
    procedure Sheet_NameTyped_NonEditableControl_RunsAndInserts()
    begin
        Sheet('nN', 'agr(1); agr(1); agcr(1); new; OnNewRecord; agcr(0); <n>; OnInsertRecord; OnInsert(0); val(N=5) stored=Yes count=2 rec=0/typed xrec=0/typed; <N>; OnModifyRecord; OnModify(0); rows:; 0/typed; 1/one; ');
    end;

    [Test]
    procedure Sheet_HeaderControlTwice_InsertsOnce()
    begin
        Sheet('nHh', 'agr(1); agr(1); agcr(1); new; OnNewRecord; agcr(0); <n>; OnInsertRecord; OnInsert(0); val(H=5) stored=Yes count=2 rec=0/typed xrec=0/typed; <H>; val(H=7) stored=Yes count=2 rec=0/typed xrec=0/typed; <h>; OnModifyRecord; OnModify(0); rows:; 0/typed; 1/one; ');
    end;

    [Test]
    procedure Sheet_RepeaterControlTwice_InsertsAtClose()
    begin
        Sheet('nRr', 'agr(1); agr(1); agcr(1); new; OnNewRecord; agcr(0); <n>; val(R=5) stored=No count=1 rec=0/typed xrec=0/typed; <R>; val(R=7) stored=No count=1 rec=0/typed xrec=0/typed; <r>; OnInsertRecord; OnInsert(0); rows:; 0/typed; 1/one; ');
    end;

    [Test]
    procedure Sheet_RowFieldAfterHeaderControl_IsSaved()
    begin
        Sheet('nHf', 'agr(1); agr(1); agcr(1); new; OnNewRecord; agcr(0); <n>; OnInsertRecord; OnInsert(0); val(H=5) stored=Yes count=2 rec=0/typed xrec=0/typed; <H>; <f>; OnModifyRecord; OnModify(0); rows:; 0/after; 1/one; ');
    end;

    [Test]
    procedure Sheet_RowFieldAfterRepeaterControl_IsPartOfTheInsert()
    begin
        Sheet('nRf', 'agr(1); agr(1); agcr(1); new; OnNewRecord; agcr(0); <n>; val(R=5) stored=No count=1 rec=0/typed xrec=0/typed; <R>; <f>; OnInsertRecord; OnInsert(0); rows:; 0/after; 1/one; ');
    end;

    [Test]
    procedure Sheet_HeaderThenRepeaterControl_ModifiesBetween()
    begin
        Sheet('nHR', 'agr(1); agr(1); agcr(1); new; OnNewRecord; agcr(0); <n>; OnInsertRecord; OnInsert(0); val(H=5) stored=Yes count=2 rec=0/typed xrec=0/typed; <H>; OnModifyRecord; OnModify(0); val(R=5) stored=Yes count=2 rec=0/typed xrec=0/typed; <R>; rows:; 0/typed; 1/one; ');
    end;

    [Test]
    procedure Sheet_RepeaterThenHeaderControl_HeaderInserts()
    begin
        Sheet('nRH', 'agr(1); agr(1); agcr(1); new; OnNewRecord; agcr(0); <n>; val(R=5) stored=No count=1 rec=0/typed xrec=0/typed; <R>; OnInsertRecord; OnInsert(0); val(H=5) stored=Yes count=2 rec=0/typed xrec=0/typed; <H>; OnModifyRecord; OnModify(0); rows:; 0/typed; 1/one; ');
    end;

    [Test]
    procedure Sheet_NothingTyped_HeaderThenRepeaterControl_InsertsNothing()
    begin
        Sheet('HR', 'agr(1); agr(1); agcr(1); new; OnNewRecord; agcr(0); val(H=5) stored=No count=1 rec=0/ xrec=0/; <H>; val(R=5) stored=No count=1 rec=0/ xrec=0/; <R>; rows:; 1/one; ');
    end;

    [Test]
    procedure Sheet_NothingTyped_RepeaterThenHeaderControl_InsertsNothing()
    begin
        Sheet('RH', 'agr(1); agr(1); agcr(1); new; OnNewRecord; agcr(0); val(R=5) stored=No count=1 rec=0/ xrec=0/; <R>; val(H=5) stored=No count=1 rec=0/ xrec=0/; <H>; rows:; 1/one; ');
    end;

    [Test]
    procedure InstantSheet_NameTyped_RepeaterControl_InsertsBeforeOnValidate()
    begin
        Instant('nR', 'agr(1); agr(1); agcr(1); new; OnNewRecord; agcr(0); <n>; OnInsertRecord; OnInsert(0); val(R=5) stored=Yes count=2 rec=0/typed xrec=0/typed; <R>; OnModifyRecord; OnModify(0); rows:; 0/typed; 1/one; ');
    end;

    [Test]
    procedure InstantSheet_KeyTyped_RepeaterControl_InsertsBeforeOnValidate()
    begin
        Instant('kR', 'agr(1); agr(1); agcr(1); new; OnNewRecord; agcr(0); <k>; OnInsertRecord; OnInsert(2); val(R=5) stored=Yes count=2 rec=2/ xrec=2/; <R>; OnModifyRecord; OnModify(2); rows:; 1/one; 2/; ');
    end;

    [Test]
    procedure InstantSheet_KeyThenNameTyped_HeaderControl_RowAlreadyInserted()
    begin
        Instant('knH', 'agr(1); agr(1); agcr(1); new; OnNewRecord; agcr(0); <k>; OnInsertRecord; OnInsert(2); <n>; OnModifyRecord; OnModify(2); val(H=5) stored=Yes count=2 rec=2/typed xrec=2/typed; <H>; rows:; 1/one; 2/typed; ');
    end;

    [Test]
    procedure InstantSheet_HeaderThenRepeaterControl_ModifiesBetween()
    begin
        Instant('nHR', 'agr(1); agr(1); agcr(1); new; OnNewRecord; agcr(0); <n>; OnInsertRecord; OnInsert(0); val(H=5) stored=Yes count=2 rec=0/typed xrec=0/typed; <H>; OnModifyRecord; OnModify(0); val(R=5) stored=Yes count=2 rec=0/typed xrec=0/typed; <R>; rows:; 0/typed; 1/one; ');
    end;

    [Test]
    procedure InstantSheet_NothingTyped_SecondOtherControl_Inserts()
    begin
        Instant('HR', 'agr(1); agr(1); agcr(1); new; OnNewRecord; agcr(0); val(H=5) stored=No count=1 rec=0/ xrec=0/; <H>; OnInsertRecord; OnInsert(0); val(R=5) stored=Yes count=2 rec=0/ xrec=0/; <R>; OnModifyRecord; OnModify(0); rows:; 0/; 1/one; ');
    end;

    [Test]
    procedure InstantSheet_NothingTyped_SameControlTwice_InsertsNothing()
    begin
        Instant('Hh', 'agr(1); agr(1); agcr(1); new; OnNewRecord; agcr(0); val(H=5) stored=No count=1 rec=0/ xrec=0/; <H>; val(H=7) stored=No count=1 rec=0/ xrec=0/; <h>; rows:; 1/one; ');
    end;

    [Test]
    procedure PlainList_NameTyped_HeaderControl_InsertsBeforeOnValidate()
    begin
        PlainList('nH', 'new; OnNewRecord; <n>; OnInsertRecord; OnInsert(0); val(H=5) stored=Yes count=2 rec=0/typed xrec=0/typed; <H>; OnModifyRecord; OnModify(0); rows:; 0/typed; 1/one; ');
    end;

    [Test]
    procedure PlainList_NameTyped_RepeaterControl_InsertsBeforeOnValidate()
    begin
        PlainList('nR', 'new; OnNewRecord; <n>; OnInsertRecord; OnInsert(0); val(R=5) stored=Yes count=2 rec=0/typed xrec=0/typed; <R>; OnModifyRecord; OnModify(0); rows:; 0/typed; 1/one; ');
    end;

    [Test]
    procedure TempSheet_NameTyped_HeaderControl_InsertsBeforeOnValidate()
    begin
        TempSheet('nH', 'agr(1); agr(1); agcr(1); new; OnNewRecord; agcr(0); <n>; OnInsertRecord; OnInsert(0); val(H=5) stored=Yes count=2 rec=0/typed xrec=0/typed; <H>; OnModifyRecord; OnModify(0); qrows:; 0/typed; 1/one; rows:; 1/one; ');
    end;

    [Test]
    procedure TempSheet_NameTyped_RepeaterControl_InsertsAtClose()
    begin
        TempSheet('nR', 'agr(1); agr(1); agcr(1); new; OnNewRecord; agcr(0); <n>; val(R=5) stored=No count=1 rec=0/typed xrec=0/typed; <R>; OnInsertRecord; OnInsert(0); qrows:; 0/typed; 1/one; rows:; 1/one; ');
    end;

    [Test]
    procedure Tracking_NameTyped_HeaderControl_InsertsWithoutModifyAtClose()
    begin
        Tracking('nH', 'agr(1); agr(1); agcr(1); new; OnNewRecord; agcr(0); <n>; OnInsertRecord; val(H=5) stored=Yes count=2 rec=0/typed xrec=0/typed; <H>; qrows:; 0/typed; 1/one; rows:; 1/one; ');
    end;

    [Test]
    procedure Tracking_NameTyped_RepeaterControl_InsertsAtClose()
    begin
        Tracking('nR', 'agr(1); agr(1); agcr(1); new; OnNewRecord; agcr(0); <n>; val(R=5) stored=No count=1 rec=0/typed xrec=0/typed; <R>; OnInsertRecord; qrows:; 0/typed; 1/one; rows:; 1/one; ');
    end;

    [Test]
    procedure Tracking_RowFieldAfterHeaderControl_IsNotSaved()
    begin
        Tracking('nHf', 'agr(1); agr(1); agcr(1); new; OnNewRecord; agcr(0); <n>; OnInsertRecord; val(H=5) stored=Yes count=2 rec=0/typed xrec=0/typed; <H>; <f>; OnModifyRecord; qrows:; 0/typed; 1/one; rows:; 1/one; ');
    end;

    [Test]
    [HandlerFunctions('TrackingModalHandler')]
    procedure ModalTracking_NameTyped_HeaderControl_InsertsBeforeOnValidate()
    begin
        Modal(Page::"SVI Sheet Tracking", 'nH', 'agr(1); agr(1); agcr(1); new; OnNewRecord; agcr(0); ctl[0||0.00|0.00|0.00]; <n>; ctl[0|typed|0.00|0.00|0.00]; OnInsertRecord; val(H=5) stored=Yes count=2 rec=0/typed xrec=0/typed; <H>; ctl[0|typed|5.00|0.00|0.00]; qrows:; 0/typed; 1/one; ok; ret(LookupOK); rows:; 1/one; ');
    end;

    [Test]
    [HandlerFunctions('TrackingModalHandler')]
    procedure ModalTracking_NothingTyped_HeaderControl_InsertsNothing()
    begin
        Modal(Page::"SVI Sheet Tracking", 'zH', 'agr(1); agr(1); agcr(1); new; OnNewRecord; agcr(0); ctl[0||0.00|0.00|0.00]; <z>; ctl[0||0.00|0.00|0.00]; val(H=5) stored=No count=1 rec=0/ xrec=0/; <H>; ctl[0||5.00|0.00|0.00]; qrows:; 1/one; ok; ret(LookupOK); rows:; 1/one; ');
    end;

    [Test]
    [HandlerFunctions('TrackingModalHandler')]
    procedure ModalTracking_HeaderAndRepeaterControls_InsertOnce()
    begin
        Modal(Page::"SVI Sheet Tracking", 'nHRhf', 'agr(1); agr(1); agcr(1); new; OnNewRecord; agcr(0); ctl[0||0.00|0.00|0.00]; <n>; ctl[0|typed|0.00|0.00|0.00]; OnInsertRecord; val(H=5) stored=Yes count=2 rec=0/typed xrec=0/typed; <H>; ctl[0|typed|5.00|0.00|0.00]; val(R=5) stored=Yes count=2 rec=0/typed xrec=0/typed; <R>; ctl[0|typed|5.00|0.00|5.00]; val(H=7) stored=Yes count=2 rec=0/typed xrec=0/typed; <h>; ctl[0|typed|7.00|0.00|5.00]; <f>; ctl[0|after|7.00|0.00|5.00]; OnModifyRecord; qrows:; 0/typed; 1/one; ok; ret(LookupOK); rows:; 1/one; ');
    end;

    [Test]
    [HandlerFunctions('SheetModalHandler')]
    procedure ModalSheet_NameTyped_HeaderControl_InsertsBeforeOnValidate()
    begin
        Modal(Page::"SVI Sheet", 'nH', 'agr(1); agr(1); agcr(1); new; OnNewRecord; agcr(0); ctl[0||0.00|0.00|0.00]; <n>; ctl[0|typed|0.00|0.00|0.00]; OnInsertRecord; OnInsert(0); val(H=5) stored=Yes count=2 rec=0/typed xrec=0/typed; <H>; ctl[0|typed|5.00|0.00|0.00]; OnModifyRecord; OnModify(0); ok; ret(LookupOK); rows:; 0/typed; 1/one; ');
    end;

    [Test]
    [HandlerFunctions('SheetModalHandler')]
    procedure ModalSheet_NameTyped_RepeaterControl_InsertsAtOK()
    begin
        Modal(Page::"SVI Sheet", 'nR', 'agr(1); agr(1); agcr(1); new; OnNewRecord; agcr(0); ctl[0||0.00|0.00|0.00]; <n>; ctl[0|typed|0.00|0.00|0.00]; val(R=5) stored=No count=1 rec=0/typed xrec=0/typed; <R>; ctl[0|typed|0.00|0.00|5.00]; OnInsertRecord; OnInsert(0); ok; ret(LookupOK); rows:; 0/typed; 1/one; ');
    end;

    [Test]
    [HandlerFunctions('SheetModalHandler')]
    procedure ModalSheet_NothingTyped_HeaderControl_InsertsNothing()
    begin
        Modal(Page::"SVI Sheet", 'zH', 'agr(1); agr(1); agcr(1); new; OnNewRecord; agcr(0); ctl[0||0.00|0.00|0.00]; <z>; ctl[0||0.00|0.00|0.00]; val(H=5) stored=No count=1 rec=0/ xrec=0/; <H>; ctl[0||5.00|0.00|0.00]; ok; ret(LookupOK); rows:; 1/one; ');
    end;

    [Test]
    procedure Part_NameTyped_RepeaterControl_InsertsAtClose()
    begin
        Part('nR', 'agr(1); agr(1); agcr(1); new; OnNewRecord; agcr(0); <n>; val(R=5) stored=No count=1 rec=0/typed xrec=0/typed; <R>; OnInsertRecord; OnInsert(0); rows:; 0/typed; 1/one; ');
    end;

    [Test]
    procedure Part_NameTyped_HeaderControl_InsertsBeforeOnValidate()
    begin
        Part('nH', 'agr(1); agr(1); agcr(1); new; OnNewRecord; agcr(0); <n>; OnInsertRecord; OnInsert(0); val(H=5) stored=Yes count=2 rec=0/typed xrec=0/typed; <H>; OnModifyRecord; OnModify(0); rows:; 0/typed; 1/one; ');
    end;

    [Test]
    procedure InstantPart_NameTyped_RepeaterControl_InsertsBeforeOnValidate()
    var
        Host: TestPage "SVI Host Instant";
    begin
        Init('');
        Host.OpenEdit();
        Log.Add('new');
        Host.Lines.New();
        Host.Lines.Name.SetValue('typed');
        Log.Add('<n>');
        Host.Lines.DecR.SetValue(5);
        Log.Add('<R>');
        Host.Close();
        Check('agr(1); agr(1); agcr(1); new; OnNewRecord; agcr(0); <n>; OnInsertRecord; OnInsert(0); val(R=5) stored=Yes count=2 rec=0/typed xrec=0/typed; <R>; OnModifyRecord; OnModify(0); rows:; 0/typed; 1/one; ');
    end;

    [Test]
    procedure Document_NameTyped_Control_InsertsBeforeOnValidate()
    begin
        Doc('nH', 'agr(1); agcr(1); new; OnNewRecord; agcr(0); <n>; OnInsertRecord; OnInsert(0); val(H=5) stored=Yes count=2 rec=0/typed xrec=0/typed; <H>; OnModifyRecord; OnModify(0); rows:; 0/typed; 1/one; ');
    end;

    [Test]
    procedure Document_NothingTyped_Control_InsertsNothing()
    begin
        Doc('H', 'agr(1); agcr(1); new; OnNewRecord; agcr(0); val(H=5) stored=No count=1 rec=0/ xrec=0/; <H>; rows:; 1/one; ');
    end;

    [Test]
    procedure InstantDocument_NothingTyped_Control_InsertsBeforeOnValidate()
    var
        Document: TestPage "SVI Document Instant";
    begin
        Init('');
        Document.OpenEdit();
        Log.Add('new');
        Document.New();
        Document.DecH.SetValue(5);
        Log.Add('<H>');
        Document.Close();
        Check('agr(1); agcr(1); new; OnNewRecord; agcr(0); OnInsertRecord; OnInsert(0); val(H=5) stored=Yes count=2 rec=0/ xrec=0/; <H>; OnModifyRecord; OnModify(0); rows:; 0/; 1/one; ');
    end;

    local procedure Init(NewSteps: Text)
    var
        Line: Record "SVI Line";
    begin
        Line.DeleteAll();
        Line."No." := 1;
        Line.Name := 'one';
        Line.Insert();
        Commit();
        Log.Reset();
        Steps := NewSteps;
    end;

    local procedure Check(Expected: Text)
    begin
        Log.RowsN();
        Assert.AreEqual(Expected, Log.Get(), 'trigger log');
    end;

    local procedure Sheet(NewSteps: Text; Expected: Text)
    var
        TestSheet: TestPage "SVI Sheet";
    begin
        Init(NewSteps);
        TestSheet.OpenEdit();
        SheetSteps(TestSheet, false);
        TestSheet.Close();
        Check(Expected);
    end;

    local procedure Tracking(NewSteps: Text; Expected: Text)
    var
        TestSheet: TestPage "SVI Sheet Tracking";
    begin
        Init(NewSteps);
        TestSheet.OpenEdit();
        TrackingSteps(TestSheet, false);
        TestSheet.Close();
        Check(Expected);
    end;

    local procedure Modal(PageId: Integer; NewSteps: Text; Expected: Text)
    var
        Result: Action;
    begin
        Init(NewSteps);
        Result := Page.RunModal(PageId);
        Log.Add(StrSubstNo('ret(%1)', Result));
        Check(Expected);
    end;

    [ModalPageHandler]
    procedure SheetModalHandler(var TestSheet: TestPage "SVI Sheet")
    begin
        SheetSteps(TestSheet, true);
        TestSheet.OK().Invoke();
        Log.Add('ok');
    end;

    [ModalPageHandler]
    procedure TrackingModalHandler(var TestSheet: TestPage "SVI Sheet Tracking")
    begin
        TrackingSteps(TestSheet, true);
        TestSheet.OK().Invoke();
        Log.Add('ok');
    end;

    local procedure SheetSteps(var TestSheet: TestPage "SVI Sheet"; ReadControls: Boolean)
    var
        Step: Text;
        I: Integer;
    begin
        Log.Add('new');
        TestSheet.New();
        if ReadControls then
            Log.Add(StrSubstNo('ctl[%1|%2|%3|%4|%5]', TestSheet."No.".Value, TestSheet.Name.Value, TestSheet.DecH.Value, TestSheet.DecN.Value, TestSheet.DecR.Value));
        for I := 1 to StrLen(Steps) do begin
            Step := CopyStr(Steps, I, 1);
            case Step of
                'n':
                    TestSheet.Name.SetValue('typed');
                'k':
                    TestSheet."No.".SetValue(2);
                'f':
                    TestSheet.Name.SetValue('after');
                'H':
                    TestSheet.DecH.SetValue(5);
                'h':
                    TestSheet.DecH.SetValue(7);
                'R':
                    TestSheet.DecR.SetValue(5);
                'r':
                    TestSheet.DecR.SetValue(7);
                'N':
                    TestSheet.DecN.SetValue(5);
            end;
            Log.Add('<' + Step + '>');
            if ReadControls then
                Log.Add(StrSubstNo('ctl[%1|%2|%3|%4|%5]', TestSheet."No.".Value, TestSheet.Name.Value, TestSheet.DecH.Value, TestSheet.DecN.Value, TestSheet.DecR.Value));
        end;
    end;

    local procedure TrackingSteps(var TestSheet: TestPage "SVI Sheet Tracking"; ReadControls: Boolean)
    var
        Step: Text;
        I: Integer;
    begin
        Log.Add('new');
        TestSheet.New();
        if ReadControls then
            Log.Add(StrSubstNo('ctl[%1|%2|%3|%4|%5]', TestSheet."No.".Value, TestSheet.Name.Value, TestSheet.DecH.Value, TestSheet.DecN.Value, TestSheet.DecR.Value));
        for I := 1 to StrLen(Steps) do begin
            Step := CopyStr(Steps, I, 1);
            case Step of
                'n':
                    TestSheet.Name.SetValue('typed');
                'f':
                    TestSheet.Name.SetValue('after');
                'H':
                    TestSheet.DecH.SetValue(5);
                'h':
                    TestSheet.DecH.SetValue(7);
                'R':
                    TestSheet.DecR.SetValue(5);
            end;
            Log.Add('<' + Step + '>');
            if ReadControls then
                Log.Add(StrSubstNo('ctl[%1|%2|%3|%4|%5]', TestSheet."No.".Value, TestSheet.Name.Value, TestSheet.DecH.Value, TestSheet.DecN.Value, TestSheet.DecR.Value));
        end;
    end;

    local procedure Instant(NewSteps: Text; Expected: Text)
    var
        TestSheet: TestPage "SVI Sheet Instant";
        Step: Text;
        I: Integer;
    begin
        Init(NewSteps);
        TestSheet.OpenEdit();
        Log.Add('new');
        TestSheet.New();
        for I := 1 to StrLen(Steps) do begin
            Step := CopyStr(Steps, I, 1);
            case Step of
                'n':
                    TestSheet.Name.SetValue('typed');
                'k':
                    TestSheet."No.".SetValue(2);
                'H':
                    TestSheet.DecH.SetValue(5);
                'h':
                    TestSheet.DecH.SetValue(7);
                'R':
                    TestSheet.DecR.SetValue(5);
            end;
            Log.Add('<' + Step + '>');
        end;
        TestSheet.Close();
        Check(Expected);
    end;

    local procedure TempSheet(NewSteps: Text; Expected: Text)
    var
        TestSheet: TestPage "SVI Sheet Temp";
    begin
        Init(NewSteps);
        TestSheet.OpenEdit();
        Log.Add('new');
        TestSheet.New();
        TestSheet.Name.SetValue('typed');
        Log.Add('<n>');
        if Steps = 'nH' then begin
            TestSheet.DecH.SetValue(5);
            Log.Add('<H>');
        end else begin
            TestSheet.DecR.SetValue(5);
            Log.Add('<R>');
        end;
        TestSheet.Close();
        Check(Expected);
    end;

    local procedure PlainList(NewSteps: Text; Expected: Text)
    var
        TestList: TestPage "SVI Plain List";
    begin
        Init(NewSteps);
        TestList.OpenEdit();
        Log.Add('new');
        TestList.New();
        TestList.Name.SetValue('typed');
        Log.Add('<n>');
        if Steps = 'nH' then begin
            TestList.DecH.SetValue(5);
            Log.Add('<H>');
        end else begin
            TestList.DecR.SetValue(5);
            Log.Add('<R>');
        end;
        TestList.Close();
        Check(Expected);
    end;

    local procedure Part(NewSteps: Text; Expected: Text)
    var
        Host: TestPage "SVI Host";
    begin
        Init(NewSteps);
        Host.OpenEdit();
        Log.Add('new');
        Host.Lines.New();
        Host.Lines.Name.SetValue('typed');
        Log.Add('<n>');
        if Steps = 'nH' then begin
            Host.Lines.DecH.SetValue(5);
            Log.Add('<H>');
        end else begin
            Host.Lines.DecR.SetValue(5);
            Log.Add('<R>');
        end;
        Host.Close();
        Check(Expected);
    end;

    local procedure Doc(NewSteps: Text; Expected: Text)
    var
        Document: TestPage "SVI Document";
    begin
        Init(NewSteps);
        Document.OpenEdit();
        Log.Add('new');
        Document.New();
        if Steps = 'nH' then begin
            Document.Name.SetValue('typed');
            Log.Add('<n>');
        end;
        Document.DecH.SetValue(5);
        Log.Add('<H>');
        Document.Close();
        Check(Expected);
    end;
}
