// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); XRecViewPageKindObjects.al
// Probe (al-runner issue 11090): a filter or a key written on Rec or on xRec in the kinds of page code that "XPV Tests" does
//   not run, then read through both records there and in all later code: OnInit, OnFindRecord, OnNextRecord, page background
//   task completed and error triggers (page and page extension), page extension record triggers (OnAfterGetRecord,
//   OnAfterGetCurrRecord, OnNewRecord, OnInsertRecord, OnModifyRecord, OnQueryClosePage, OnClosePage), OnAfterLookup,
//   OnAfterAfterLookup, and OnValidate, OnLookup, OnAssistEdit, OnDrillDown of added and modified controls.
// Measured on BC 28.5: Rec and xRec have one view in every place. The written view stays until OnClosePage, except in OnInit:
//   what OnInit wrote is gone when OnOpenPage starts. A new row that the written filter hides is refused ("The view is
//   filtered, and the entry is outside the filter") when OnNewRecord or OnInsertRecord wrote the filter.
// Not measured: temporary records, page parts, views other than a filter and a key in these places.
// BC versions: 27, 28, 29 (measured on 28.5)

codeunit 73420 "XPV Kind Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "XPV Kind Log";
        Observer: Codeunit "Probe Observer";

    local procedure Setup()
    var
        R: Record "XPV Kind Row";
        I: Integer;
    begin
        Log.Reset();
        R.DeleteAll();
        for I := 1 to 3 do begin
            R.Init();
            R.Code := 'R' + Format(I);
            R.K := 'K';
            R.Insert();
        end;
    end;

    // The flow runs to the end, except where BC refuses a new row that the written filter hides; both are asserted.
    local procedure Cell(Write: Text; Flow: Text; Mode: Text; Expected: Text)
    var
        Seen: Text;
    begin
        Setup();
        Log.SetMode(Mode);
        asserterror begin
            RunFlow(Flow);
            Error('done');
        end;
        Seen := Log.Summary();
        if GetLastErrorText() <> 'done' then
            if StrPos(GetLastErrorText(), 'The view is filtered, and the entry is outside the filter') > 0 then
                Seen += ' ; entry outside the filter'
            else
                Seen += ' ; ' + GetLastErrorText();
        Observer.Observe(Write, Seen);
        Observer.Expect(Write, Expected);
    end;

    local procedure RunFlow(Flow: Text)
    begin
        case Flow of
            'cardA_Nav':
                CardANav();
            'cardB_Nav':
                CardBNav();
            'cardB_New':
                CardBNew();
            'cardB_XVal':
                CardBXVal();
            'cardB_XLook':
                CardBXLook();
            'cardB_XAssist':
                CardBXAssist();
            'cardB_XDrill':
                CardBXDrill();
            'cardB_Ref':
                CardBRef();
            'cardB_XRef':
                CardBXRef();
            'cardB_MLook':
                CardBMLook();
            'cardB_MAssist':
                CardBMAssist();
            'cardB_MDrill':
                CardBMDrill();
            'cardB_BgOk':
                CardBBgOk();
            'cardB_BgFail':
                CardBBgFail();
            'listA_Nav':
                ListANav();
            'listB_Nav':
                ListBNav();
            'listB_New':
                ListBNew();
            'listB_XVal':
                ListBXVal();
            'listB_XLook':
                ListBXLook();
            'listB_XAssist':
                ListBXAssist();
            'listB_XDrill':
                ListBXDrill();
            'listB_Ref':
                ListBRef();
            'listB_XRef':
                ListBXRef();
            'listB_MLook':
                ListBMLook();
            'listB_MAssist':
                ListBMAssist();
            'listB_MDrill':
                ListBMDrill();
            'listB_BgOk':
                ListBBgOk();
            'listB_BgFail':
                ListBBgFail();
            else
                Error('unknown flow %1', Flow);
        end;
    end;

    local procedure CardANav()
    var
        P: TestPage "XPV Kind Card A";
    begin
        P.OpenEdit();
        P.GoToKey('R1');
        P.Nm.SetValue('M');
        P.Next();
        P.Close();
    end;

    local procedure CardBNav()
    var
        P: TestPage "XPV Kind Card B";
    begin
        P.OpenEdit();
        P.GoToKey('R1');
        P.Nm.SetValue('M');
        P.Next();
        P.Close();
    end;

    local procedure CardBNew()
    var
        P: TestPage "XPV Kind Card B";
    begin
        P.OpenEdit();
        P.New();
        P.CodeF.SetValue('R9');
        P.KF.SetValue('K');
        P.Close();
    end;

    local procedure CardBXVal()
    var
        P: TestPage "XPV Kind Card B";
    begin
        P.OpenEdit();
        P.GoToKey('R1');
        P.XVAc.SetValue('M');
        P.Close();
    end;

    local procedure CardBXLook()
    var
        P: TestPage "XPV Kind Card B";
    begin
        P.OpenEdit();
        P.GoToKey('R1');
        P.XLUc.Lookup();
        P.Close();
    end;

    local procedure CardBXAssist()
    var
        P: TestPage "XPV Kind Card B";
    begin
        P.OpenEdit();
        P.GoToKey('R1');
        P.XAEc.AssistEdit();
        P.Close();
    end;

    local procedure CardBXDrill()
    var
        P: TestPage "XPV Kind Card B";
    begin
        P.OpenEdit();
        P.GoToKey('R1');
        P.XDDc.Drilldown();
        P.Close();
    end;

    local procedure CardBRef()
    var
        P: TestPage "XPV Kind Card B";
    begin
        P.OpenEdit();
        P.GoToKey('R1');
        P.RefF.Lookup();
        P.Close();
    end;

    local procedure CardBXRef()
    var
        P: TestPage "XPV Kind Card B";
    begin
        P.OpenEdit();
        P.GoToKey('R1');
        P.XRef.Lookup();
        P.Close();
    end;

    local procedure CardBMLook()
    var
        P: TestPage "XPV Kind Card B";
    begin
        P.OpenEdit();
        P.GoToKey('R1');
        P.ML.Lookup();
        P.Close();
    end;

    local procedure CardBMAssist()
    var
        P: TestPage "XPV Kind Card B";
    begin
        P.OpenEdit();
        P.GoToKey('R1');
        P.MA.AssistEdit();
        P.Close();
    end;

    local procedure CardBMDrill()
    var
        P: TestPage "XPV Kind Card B";
    begin
        P.OpenEdit();
        P.GoToKey('R1');
        P.MD.Drilldown();
        P.Close();
    end;

    local procedure CardBBgOk()
    var
        P: TestPage "XPV Kind Card B";
    begin
        P.OpenEdit();
        P.GoToKey('R1');
        P.BgOk.Invoke();
        P.Close();
    end;

    local procedure CardBBgFail()
    var
        P: TestPage "XPV Kind Card B";
    begin
        P.OpenEdit();
        P.GoToKey('R1');
        P.BgFail.Invoke();
        P.Close();
    end;

    local procedure ListANav()
    var
        P: TestPage "XPV Kind List A";
    begin
        P.OpenEdit();
        P.GoToKey('R1');
        P.Nm.SetValue('M');
        P.Next();
        P.Close();
    end;

    local procedure ListBNav()
    var
        P: TestPage "XPV Kind List B";
    begin
        P.OpenEdit();
        P.GoToKey('R1');
        P.Nm.SetValue('M');
        P.Next();
        P.Close();
    end;

    local procedure ListBNew()
    var
        P: TestPage "XPV Kind List B";
    begin
        P.OpenEdit();
        P.New();
        P.CodeF.SetValue('R9');
        P.KF.SetValue('K');
        P.Close();
    end;

    local procedure ListBXVal()
    var
        P: TestPage "XPV Kind List B";
    begin
        P.OpenEdit();
        P.GoToKey('R1');
        P.XVAc.SetValue('M');
        P.Close();
    end;

    local procedure ListBXLook()
    var
        P: TestPage "XPV Kind List B";
    begin
        P.OpenEdit();
        P.GoToKey('R1');
        P.XLUc.Lookup();
        P.Close();
    end;

    local procedure ListBXAssist()
    var
        P: TestPage "XPV Kind List B";
    begin
        P.OpenEdit();
        P.GoToKey('R1');
        P.XAEc.AssistEdit();
        P.Close();
    end;

    local procedure ListBXDrill()
    var
        P: TestPage "XPV Kind List B";
    begin
        P.OpenEdit();
        P.GoToKey('R1');
        P.XDDc.Drilldown();
        P.Close();
    end;

    local procedure ListBRef()
    var
        P: TestPage "XPV Kind List B";
    begin
        P.OpenEdit();
        P.GoToKey('R1');
        P.RefF.Lookup();
        P.Close();
    end;

    local procedure ListBXRef()
    var
        P: TestPage "XPV Kind List B";
    begin
        P.OpenEdit();
        P.GoToKey('R1');
        P.XRef.Lookup();
        P.Close();
    end;

    local procedure ListBMLook()
    var
        P: TestPage "XPV Kind List B";
    begin
        P.OpenEdit();
        P.GoToKey('R1');
        P.ML.Lookup();
        P.Close();
    end;

    local procedure ListBMAssist()
    var
        P: TestPage "XPV Kind List B";
    begin
        P.OpenEdit();
        P.GoToKey('R1');
        P.MA.AssistEdit();
        P.Close();
    end;

    local procedure ListBMDrill()
    var
        P: TestPage "XPV Kind List B";
    begin
        P.OpenEdit();
        P.GoToKey('R1');
        P.MD.Drilldown();
        P.Close();
    end;

    local procedure ListBBgOk()
    var
        P: TestPage "XPV Kind List B";
    begin
        P.OpenEdit();
        P.GoToKey('R1');
        P.BgOk.Invoke();
        P.Close();
    end;

    local procedure ListBBgFail()
    var
        P: TestPage "XPV Kind List B";
    begin
        P.OpenEdit();
        P.GoToKey('R1');
        P.BgFail.Invoke();
        P.Close();
    end;

    [ModalPageHandler]
    procedure Pick(var P: TestPage "XPV Kind Pick")
    begin
        P.GoToKey('R2');
        P.OK().Invoke();
    end;

    [Test]
    procedure CardA_none()
    begin
        Cell('Nav', 'cardA_Nav', 'cardA:-:r:none', 'one view, no write');
        Observer.Verify();
    end;

    [Test]
    procedure CardA_IN_r()
    begin
        Cell('setrange', 'cardA_Nav', 'cardA:IN:r:setrange', 'changed later at OO r=');
        Cell('setkey', 'cardA_Nav', 'cardA:IN:r:setkey', 'changed later at OO r=');
        Observer.Verify();
    end;

    [Test]
    procedure CardA_IN_x()
    begin
        Cell('setrange', 'cardA_Nav', 'cardA:IN:x:setrange', 'changed later at OO r=');
        Cell('setkey', 'cardA_Nav', 'cardA:IN:x:setkey', 'changed later at OO r=');
        Observer.Verify();
    end;

    [Test]
    procedure CardA_FR_r()
    begin
        Cell('setrange', 'cardA_Nav', 'cardA:FR:r:setrange', 'one view K: K');
        Cell('setkey', 'cardA_Nav', 'cardA:FR:r:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure CardA_FR_x()
    begin
        Cell('setrange', 'cardA_Nav', 'cardA:FR:x:setrange', 'one view K: K');
        Cell('setkey', 'cardA_Nav', 'cardA:FR:x:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure CardA_NX_r()
    begin
        Cell('setrange', 'cardA_Nav', 'cardA:NX:r:setrange', 'one view K: K');
        Cell('setkey', 'cardA_Nav', 'cardA:NX:r:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure CardA_NX_x()
    begin
        Cell('setrange', 'cardA_Nav', 'cardA:NX:x:setrange', 'one view K: K');
        Cell('setkey', 'cardA_Nav', 'cardA:NX:x:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Pick')]
    procedure CardB_none()
    begin
        Cell('Nav', 'cardB_Nav', 'cardB:-:r:none', 'one view, no write');
        Cell('New', 'cardB_New', 'cardB:-:r:none', 'one view, no write');
        Cell('XVal', 'cardB_XVal', 'cardB:-:r:none', 'one view, no write');
        Cell('XLook', 'cardB_XLook', 'cardB:-:r:none', 'one view, no write');
        Cell('XAssist', 'cardB_XAssist', 'cardB:-:r:none', 'one view, no write');
        Cell('XDrill', 'cardB_XDrill', 'cardB:-:r:none', 'one view, no write');
        Cell('Ref', 'cardB_Ref', 'cardB:-:r:none', 'one view, no write');
        Cell('XRef', 'cardB_XRef', 'cardB:-:r:none', 'one view, no write');
        Cell('MLook', 'cardB_MLook', 'cardB:-:r:none', 'one view, no write');
        Cell('MAssist', 'cardB_MAssist', 'cardB:-:r:none', 'one view, no write');
        Cell('MDrill', 'cardB_MDrill', 'cardB:-:r:none', 'one view, no write');
        Cell('BgOk', 'cardB_BgOk', 'cardB:-:r:none', 'one view, no write');
        Cell('BgFail', 'cardB_BgFail', 'cardB:-:r:none', 'one view, no write');
        Observer.Verify();
    end;

    [Test]
    procedure CardB_XGR_r()
    begin
        Cell('setrange', 'cardB_Nav', 'cardB:XGR:r:setrange', 'one view K: K');
        Cell('setkey', 'cardB_Nav', 'cardB:XGR:r:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure CardB_XGR_x()
    begin
        Cell('setrange', 'cardB_Nav', 'cardB:XGR:x:setrange', 'one view K: K');
        Cell('setkey', 'cardB_Nav', 'cardB:XGR:x:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure CardB_XCR_r()
    begin
        Cell('setrange', 'cardB_Nav', 'cardB:XCR:r:setrange', 'one view K: K');
        Cell('setkey', 'cardB_Nav', 'cardB:XCR:r:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure CardB_XCR_x()
    begin
        Cell('setrange', 'cardB_Nav', 'cardB:XCR:x:setrange', 'one view K: K');
        Cell('setkey', 'cardB_Nav', 'cardB:XCR:x:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure CardB_XMR_r()
    begin
        Cell('setrange', 'cardB_Nav', 'cardB:XMR:r:setrange', 'one view K: K');
        Cell('setkey', 'cardB_Nav', 'cardB:XMR:r:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure CardB_XMR_x()
    begin
        Cell('setrange', 'cardB_Nav', 'cardB:XMR:x:setrange', 'one view K: K');
        Cell('setkey', 'cardB_Nav', 'cardB:XMR:x:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure CardB_XQC_r()
    begin
        Cell('setrange', 'cardB_Nav', 'cardB:XQC:r:setrange', 'one view K: K');
        Cell('setkey', 'cardB_Nav', 'cardB:XQC:r:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure CardB_XQC_x()
    begin
        Cell('setrange', 'cardB_Nav', 'cardB:XQC:x:setrange', 'one view K: K');
        Cell('setkey', 'cardB_Nav', 'cardB:XQC:x:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure CardB_XCL_r()
    begin
        Cell('setrange', 'cardB_Nav', 'cardB:XCL:r:setrange', 'one view K: K');
        Cell('setkey', 'cardB_Nav', 'cardB:XCL:r:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure CardB_XCL_x()
    begin
        Cell('setrange', 'cardB_Nav', 'cardB:XCL:x:setrange', 'one view K: K');
        Cell('setkey', 'cardB_Nav', 'cardB:XCL:x:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure CardB_XBV_r()
    begin
        Cell('setrange', 'cardB_Nav', 'cardB:XBV:r:setrange', 'one view K: K');
        Cell('setkey', 'cardB_Nav', 'cardB:XBV:r:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure CardB_XBV_x()
    begin
        Cell('setrange', 'cardB_Nav', 'cardB:XBV:x:setrange', 'one view K: K');
        Cell('setkey', 'cardB_Nav', 'cardB:XBV:x:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure CardB_XAV_r()
    begin
        Cell('setrange', 'cardB_Nav', 'cardB:XAV:r:setrange', 'one view K: K');
        Cell('setkey', 'cardB_Nav', 'cardB:XAV:r:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure CardB_XAV_x()
    begin
        Cell('setrange', 'cardB_Nav', 'cardB:XAV:x:setrange', 'one view K: K');
        Cell('setkey', 'cardB_Nav', 'cardB:XAV:x:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure CardB_XNR_r()
    begin
        Cell('setrange', 'cardB_New', 'cardB:XNR:r:setrange', 'one view K: K ; entry outside the filter');
        Cell('setkey', 'cardB_New', 'cardB:XNR:r:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure CardB_XNR_x()
    begin
        Cell('setrange', 'cardB_New', 'cardB:XNR:x:setrange', 'one view K: K ; entry outside the filter');
        Cell('setkey', 'cardB_New', 'cardB:XNR:x:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure CardB_XIR_r()
    begin
        Cell('setrange', 'cardB_New', 'cardB:XIR:r:setrange', 'one view K: K ; entry outside the filter');
        Cell('setkey', 'cardB_New', 'cardB:XIR:r:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure CardB_XIR_x()
    begin
        Cell('setrange', 'cardB_New', 'cardB:XIR:x:setrange', 'one view K: K ; entry outside the filter');
        Cell('setkey', 'cardB_New', 'cardB:XIR:x:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure CardB_XVA_r()
    begin
        Cell('setrange', 'cardB_XVal', 'cardB:XVA:r:setrange', 'one view K: K');
        Cell('setkey', 'cardB_XVal', 'cardB:XVA:r:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure CardB_XVA_x()
    begin
        Cell('setrange', 'cardB_XVal', 'cardB:XVA:x:setrange', 'one view K: K');
        Cell('setkey', 'cardB_XVal', 'cardB:XVA:x:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure CardB_XLU_r()
    begin
        Cell('setrange', 'cardB_XLook', 'cardB:XLU:r:setrange', 'one view K: K');
        Cell('setkey', 'cardB_XLook', 'cardB:XLU:r:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure CardB_XLU_x()
    begin
        Cell('setrange', 'cardB_XLook', 'cardB:XLU:x:setrange', 'one view K: K');
        Cell('setkey', 'cardB_XLook', 'cardB:XLU:x:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure CardB_XAE_r()
    begin
        Cell('setrange', 'cardB_XAssist', 'cardB:XAE:r:setrange', 'one view K: K');
        Cell('setkey', 'cardB_XAssist', 'cardB:XAE:r:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure CardB_XAE_x()
    begin
        Cell('setrange', 'cardB_XAssist', 'cardB:XAE:x:setrange', 'one view K: K');
        Cell('setkey', 'cardB_XAssist', 'cardB:XAE:x:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure CardB_XDD_r()
    begin
        Cell('setrange', 'cardB_XDrill', 'cardB:XDD:r:setrange', 'one view K: K');
        Cell('setkey', 'cardB_XDrill', 'cardB:XDD:r:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure CardB_XDD_x()
    begin
        Cell('setrange', 'cardB_XDrill', 'cardB:XDD:x:setrange', 'one view K: K');
        Cell('setkey', 'cardB_XDrill', 'cardB:XDD:x:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Pick')]
    procedure CardB_AL_r()
    begin
        Cell('setrange', 'cardB_Ref', 'cardB:AL:r:setrange', 'one view K: K');
        Cell('setkey', 'cardB_Ref', 'cardB:AL:r:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Pick')]
    procedure CardB_AL_x()
    begin
        Cell('setrange', 'cardB_Ref', 'cardB:AL:x:setrange', 'one view K: K');
        Cell('setkey', 'cardB_Ref', 'cardB:AL:x:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Pick')]
    procedure CardB_XAL_r()
    begin
        Cell('setrange', 'cardB_XRef', 'cardB:XAL:r:setrange', 'one view K: K');
        Cell('setkey', 'cardB_XRef', 'cardB:XAL:r:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Pick')]
    procedure CardB_XAL_x()
    begin
        Cell('setrange', 'cardB_XRef', 'cardB:XAL:x:setrange', 'one view K: K');
        Cell('setkey', 'cardB_XRef', 'cardB:XAL:x:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Pick')]
    procedure CardB_XMAL_r()
    begin
        Cell('setrange', 'cardB_Ref', 'cardB:XMAL:r:setrange', 'one view K: K');
        Cell('setkey', 'cardB_Ref', 'cardB:XMAL:r:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Pick')]
    procedure CardB_XMAL_x()
    begin
        Cell('setrange', 'cardB_Ref', 'cardB:XMAL:x:setrange', 'one view K: K');
        Cell('setkey', 'cardB_Ref', 'cardB:XMAL:x:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure CardB_XML_r()
    begin
        Cell('setrange', 'cardB_MLook', 'cardB:XML:r:setrange', 'one view K: K');
        Cell('setkey', 'cardB_MLook', 'cardB:XML:r:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure CardB_XML_x()
    begin
        Cell('setrange', 'cardB_MLook', 'cardB:XML:x:setrange', 'one view K: K');
        Cell('setkey', 'cardB_MLook', 'cardB:XML:x:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure CardB_XMA_r()
    begin
        Cell('setrange', 'cardB_MAssist', 'cardB:XMA:r:setrange', 'one view K: K');
        Cell('setkey', 'cardB_MAssist', 'cardB:XMA:r:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure CardB_XMA_x()
    begin
        Cell('setrange', 'cardB_MAssist', 'cardB:XMA:x:setrange', 'one view K: K');
        Cell('setkey', 'cardB_MAssist', 'cardB:XMA:x:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure CardB_XMD_r()
    begin
        Cell('setrange', 'cardB_MDrill', 'cardB:XMD:r:setrange', 'one view K: K');
        Cell('setkey', 'cardB_MDrill', 'cardB:XMD:r:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure CardB_XMD_x()
    begin
        Cell('setrange', 'cardB_MDrill', 'cardB:XMD:x:setrange', 'one view K: K');
        Cell('setkey', 'cardB_MDrill', 'cardB:XMD:x:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure CardB_BC_r()
    begin
        Cell('setrange', 'cardB_BgOk', 'cardB:BC:r:setrange', 'one view K: K');
        Cell('setkey', 'cardB_BgOk', 'cardB:BC:r:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure CardB_BC_x()
    begin
        Cell('setrange', 'cardB_BgOk', 'cardB:BC:x:setrange', 'one view K: K');
        Cell('setkey', 'cardB_BgOk', 'cardB:BC:x:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure CardB_XBC_r()
    begin
        Cell('setrange', 'cardB_BgOk', 'cardB:XBC:r:setrange', 'one view K: K');
        Cell('setkey', 'cardB_BgOk', 'cardB:XBC:r:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure CardB_XBC_x()
    begin
        Cell('setrange', 'cardB_BgOk', 'cardB:XBC:x:setrange', 'one view K: K');
        Cell('setkey', 'cardB_BgOk', 'cardB:XBC:x:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure CardB_BE_r()
    begin
        Cell('setrange', 'cardB_BgFail', 'cardB:BE:r:setrange', 'one view K: K');
        Cell('setkey', 'cardB_BgFail', 'cardB:BE:r:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure CardB_BE_x()
    begin
        Cell('setrange', 'cardB_BgFail', 'cardB:BE:x:setrange', 'one view K: K');
        Cell('setkey', 'cardB_BgFail', 'cardB:BE:x:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure CardB_XBE_r()
    begin
        Cell('setrange', 'cardB_BgFail', 'cardB:XBE:r:setrange', 'one view K: K');
        Cell('setkey', 'cardB_BgFail', 'cardB:XBE:r:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure CardB_XBE_x()
    begin
        Cell('setrange', 'cardB_BgFail', 'cardB:XBE:x:setrange', 'one view K: K');
        Cell('setkey', 'cardB_BgFail', 'cardB:XBE:x:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure ListA_none()
    begin
        Cell('Nav', 'listA_Nav', 'listA:-:r:none', 'one view, no write');
        Observer.Verify();
    end;

    [Test]
    procedure ListA_IN_r()
    begin
        Cell('setrange', 'listA_Nav', 'listA:IN:r:setrange', 'changed later at OO r=');
        Cell('setkey', 'listA_Nav', 'listA:IN:r:setkey', 'changed later at OO r=');
        Observer.Verify();
    end;

    [Test]
    procedure ListA_IN_x()
    begin
        Cell('setrange', 'listA_Nav', 'listA:IN:x:setrange', 'changed later at OO r=');
        Cell('setkey', 'listA_Nav', 'listA:IN:x:setkey', 'changed later at OO r=');
        Observer.Verify();
    end;

    [Test]
    procedure ListA_FR_r()
    begin
        Cell('setrange', 'listA_Nav', 'listA:FR:r:setrange', 'one view K: K');
        Cell('setkey', 'listA_Nav', 'listA:FR:r:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure ListA_FR_x()
    begin
        Cell('setrange', 'listA_Nav', 'listA:FR:x:setrange', 'one view K: K');
        Cell('setkey', 'listA_Nav', 'listA:FR:x:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure ListA_NX_r()
    begin
        Cell('setrange', 'listA_Nav', 'listA:NX:r:setrange', 'one view K: K');
        Cell('setkey', 'listA_Nav', 'listA:NX:r:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure ListA_NX_x()
    begin
        Cell('setrange', 'listA_Nav', 'listA:NX:x:setrange', 'one view K: K');
        Cell('setkey', 'listA_Nav', 'listA:NX:x:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Pick')]
    procedure ListB_none()
    begin
        Cell('Nav', 'listB_Nav', 'listB:-:r:none', 'one view, no write');
        Cell('New', 'listB_New', 'listB:-:r:none', 'one view, no write');
        Cell('XVal', 'listB_XVal', 'listB:-:r:none', 'one view, no write');
        Cell('XLook', 'listB_XLook', 'listB:-:r:none', 'one view, no write');
        Cell('XAssist', 'listB_XAssist', 'listB:-:r:none', 'one view, no write');
        Cell('XDrill', 'listB_XDrill', 'listB:-:r:none', 'one view, no write');
        Cell('Ref', 'listB_Ref', 'listB:-:r:none', 'one view, no write');
        Cell('XRef', 'listB_XRef', 'listB:-:r:none', 'one view, no write');
        Cell('MLook', 'listB_MLook', 'listB:-:r:none', 'one view, no write');
        Cell('MAssist', 'listB_MAssist', 'listB:-:r:none', 'one view, no write');
        Cell('MDrill', 'listB_MDrill', 'listB:-:r:none', 'one view, no write');
        Cell('BgOk', 'listB_BgOk', 'listB:-:r:none', 'one view, no write');
        Cell('BgFail', 'listB_BgFail', 'listB:-:r:none', 'one view, no write');
        Observer.Verify();
    end;

    [Test]
    procedure ListB_XGR_r()
    begin
        Cell('setrange', 'listB_Nav', 'listB:XGR:r:setrange', 'one view K: K');
        Cell('setkey', 'listB_Nav', 'listB:XGR:r:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure ListB_XGR_x()
    begin
        Cell('setrange', 'listB_Nav', 'listB:XGR:x:setrange', 'one view K: K');
        Cell('setkey', 'listB_Nav', 'listB:XGR:x:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure ListB_XCR_r()
    begin
        Cell('setrange', 'listB_Nav', 'listB:XCR:r:setrange', 'one view K: K');
        Cell('setkey', 'listB_Nav', 'listB:XCR:r:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure ListB_XCR_x()
    begin
        Cell('setrange', 'listB_Nav', 'listB:XCR:x:setrange', 'one view K: K');
        Cell('setkey', 'listB_Nav', 'listB:XCR:x:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure ListB_XMR_r()
    begin
        Cell('setrange', 'listB_Nav', 'listB:XMR:r:setrange', 'one view K: K');
        Cell('setkey', 'listB_Nav', 'listB:XMR:r:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure ListB_XMR_x()
    begin
        Cell('setrange', 'listB_Nav', 'listB:XMR:x:setrange', 'one view K: K');
        Cell('setkey', 'listB_Nav', 'listB:XMR:x:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure ListB_XQC_r()
    begin
        Cell('setrange', 'listB_Nav', 'listB:XQC:r:setrange', 'one view K: K');
        Cell('setkey', 'listB_Nav', 'listB:XQC:r:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure ListB_XQC_x()
    begin
        Cell('setrange', 'listB_Nav', 'listB:XQC:x:setrange', 'one view K: K');
        Cell('setkey', 'listB_Nav', 'listB:XQC:x:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure ListB_XCL_r()
    begin
        Cell('setrange', 'listB_Nav', 'listB:XCL:r:setrange', 'one view K: K');
        Cell('setkey', 'listB_Nav', 'listB:XCL:r:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure ListB_XCL_x()
    begin
        Cell('setrange', 'listB_Nav', 'listB:XCL:x:setrange', 'one view K: K');
        Cell('setkey', 'listB_Nav', 'listB:XCL:x:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure ListB_XBV_r()
    begin
        Cell('setrange', 'listB_Nav', 'listB:XBV:r:setrange', 'one view K: K');
        Cell('setkey', 'listB_Nav', 'listB:XBV:r:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure ListB_XBV_x()
    begin
        Cell('setrange', 'listB_Nav', 'listB:XBV:x:setrange', 'one view K: K');
        Cell('setkey', 'listB_Nav', 'listB:XBV:x:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure ListB_XAV_r()
    begin
        Cell('setrange', 'listB_Nav', 'listB:XAV:r:setrange', 'one view K: K');
        Cell('setkey', 'listB_Nav', 'listB:XAV:r:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure ListB_XAV_x()
    begin
        Cell('setrange', 'listB_Nav', 'listB:XAV:x:setrange', 'one view K: K');
        Cell('setkey', 'listB_Nav', 'listB:XAV:x:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure ListB_XNR_r()
    begin
        Cell('setrange', 'listB_New', 'listB:XNR:r:setrange', 'one view K: K ; entry outside the filter');
        Cell('setkey', 'listB_New', 'listB:XNR:r:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure ListB_XNR_x()
    begin
        Cell('setrange', 'listB_New', 'listB:XNR:x:setrange', 'one view K: K ; entry outside the filter');
        Cell('setkey', 'listB_New', 'listB:XNR:x:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure ListB_XIR_r()
    begin
        Cell('setrange', 'listB_New', 'listB:XIR:r:setrange', 'one view K: K ; entry outside the filter');
        Cell('setkey', 'listB_New', 'listB:XIR:r:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure ListB_XIR_x()
    begin
        Cell('setrange', 'listB_New', 'listB:XIR:x:setrange', 'one view K: K ; entry outside the filter');
        Cell('setkey', 'listB_New', 'listB:XIR:x:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure ListB_XVA_r()
    begin
        Cell('setrange', 'listB_XVal', 'listB:XVA:r:setrange', 'one view K: K');
        Cell('setkey', 'listB_XVal', 'listB:XVA:r:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure ListB_XVA_x()
    begin
        Cell('setrange', 'listB_XVal', 'listB:XVA:x:setrange', 'one view K: K');
        Cell('setkey', 'listB_XVal', 'listB:XVA:x:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure ListB_XLU_r()
    begin
        Cell('setrange', 'listB_XLook', 'listB:XLU:r:setrange', 'one view K: K');
        Cell('setkey', 'listB_XLook', 'listB:XLU:r:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure ListB_XLU_x()
    begin
        Cell('setrange', 'listB_XLook', 'listB:XLU:x:setrange', 'one view K: K');
        Cell('setkey', 'listB_XLook', 'listB:XLU:x:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure ListB_XAE_r()
    begin
        Cell('setrange', 'listB_XAssist', 'listB:XAE:r:setrange', 'one view K: K');
        Cell('setkey', 'listB_XAssist', 'listB:XAE:r:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure ListB_XAE_x()
    begin
        Cell('setrange', 'listB_XAssist', 'listB:XAE:x:setrange', 'one view K: K');
        Cell('setkey', 'listB_XAssist', 'listB:XAE:x:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure ListB_XDD_r()
    begin
        Cell('setrange', 'listB_XDrill', 'listB:XDD:r:setrange', 'one view K: K');
        Cell('setkey', 'listB_XDrill', 'listB:XDD:r:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure ListB_XDD_x()
    begin
        Cell('setrange', 'listB_XDrill', 'listB:XDD:x:setrange', 'one view K: K');
        Cell('setkey', 'listB_XDrill', 'listB:XDD:x:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Pick')]
    procedure ListB_AL_r()
    begin
        Cell('setrange', 'listB_Ref', 'listB:AL:r:setrange', 'one view K: K');
        Cell('setkey', 'listB_Ref', 'listB:AL:r:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Pick')]
    procedure ListB_AL_x()
    begin
        Cell('setrange', 'listB_Ref', 'listB:AL:x:setrange', 'one view K: K');
        Cell('setkey', 'listB_Ref', 'listB:AL:x:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Pick')]
    procedure ListB_XAL_r()
    begin
        Cell('setrange', 'listB_XRef', 'listB:XAL:r:setrange', 'one view K: K');
        Cell('setkey', 'listB_XRef', 'listB:XAL:r:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Pick')]
    procedure ListB_XAL_x()
    begin
        Cell('setrange', 'listB_XRef', 'listB:XAL:x:setrange', 'one view K: K');
        Cell('setkey', 'listB_XRef', 'listB:XAL:x:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Pick')]
    procedure ListB_XMAL_r()
    begin
        Cell('setrange', 'listB_Ref', 'listB:XMAL:r:setrange', 'one view K: K');
        Cell('setkey', 'listB_Ref', 'listB:XMAL:r:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Pick')]
    procedure ListB_XMAL_x()
    begin
        Cell('setrange', 'listB_Ref', 'listB:XMAL:x:setrange', 'one view K: K');
        Cell('setkey', 'listB_Ref', 'listB:XMAL:x:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure ListB_XML_r()
    begin
        Cell('setrange', 'listB_MLook', 'listB:XML:r:setrange', 'one view K: K');
        Cell('setkey', 'listB_MLook', 'listB:XML:r:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure ListB_XML_x()
    begin
        Cell('setrange', 'listB_MLook', 'listB:XML:x:setrange', 'one view K: K');
        Cell('setkey', 'listB_MLook', 'listB:XML:x:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure ListB_XMA_r()
    begin
        Cell('setrange', 'listB_MAssist', 'listB:XMA:r:setrange', 'one view K: K');
        Cell('setkey', 'listB_MAssist', 'listB:XMA:r:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure ListB_XMA_x()
    begin
        Cell('setrange', 'listB_MAssist', 'listB:XMA:x:setrange', 'one view K: K');
        Cell('setkey', 'listB_MAssist', 'listB:XMA:x:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure ListB_XMD_r()
    begin
        Cell('setrange', 'listB_MDrill', 'listB:XMD:r:setrange', 'one view K: K');
        Cell('setkey', 'listB_MDrill', 'listB:XMD:r:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure ListB_XMD_x()
    begin
        Cell('setrange', 'listB_MDrill', 'listB:XMD:x:setrange', 'one view K: K');
        Cell('setkey', 'listB_MDrill', 'listB:XMD:x:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure ListB_BC_r()
    begin
        Cell('setrange', 'listB_BgOk', 'listB:BC:r:setrange', 'one view K: K');
        Cell('setkey', 'listB_BgOk', 'listB:BC:r:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure ListB_BC_x()
    begin
        Cell('setrange', 'listB_BgOk', 'listB:BC:x:setrange', 'one view K: K');
        Cell('setkey', 'listB_BgOk', 'listB:BC:x:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure ListB_XBC_r()
    begin
        Cell('setrange', 'listB_BgOk', 'listB:XBC:r:setrange', 'one view K: K');
        Cell('setkey', 'listB_BgOk', 'listB:XBC:r:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure ListB_XBC_x()
    begin
        Cell('setrange', 'listB_BgOk', 'listB:XBC:x:setrange', 'one view K: K');
        Cell('setkey', 'listB_BgOk', 'listB:XBC:x:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure ListB_BE_r()
    begin
        Cell('setrange', 'listB_BgFail', 'listB:BE:r:setrange', 'one view K: K');
        Cell('setkey', 'listB_BgFail', 'listB:BE:r:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure ListB_BE_x()
    begin
        Cell('setrange', 'listB_BgFail', 'listB:BE:x:setrange', 'one view K: K');
        Cell('setkey', 'listB_BgFail', 'listB:BE:x:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure ListB_XBE_r()
    begin
        Cell('setrange', 'listB_BgFail', 'listB:XBE:r:setrange', 'one view K: K');
        Cell('setkey', 'listB_BgFail', 'listB:XBE:r:setkey', 'one view #K');
        Observer.Verify();
    end;

    [Test]
    procedure ListB_XBE_x()
    begin
        Cell('setrange', 'listB_BgFail', 'listB:XBE:x:setrange', 'one view K: K');
        Cell('setkey', 'listB_BgFail', 'listB:XBE:x:setkey', 'one view #K');
        Observer.Verify();
    end;
}
