// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); XRecViewOnInitObjects.al
// Probe (al-runner issue 11090, review round 6 of al-runner PR 11105): table code that a page's OnInit starts writes the
//   view (a filter, a key, MarkedOnly) through its xRec or through its Rec: a procedure called on the page's Rec, the
//   OnInsert trigger of Rec.Insert(true), the OnValidate trigger of Rec.Validate, and a procedure called on a local
//   variable. The views of the page's Rec and xRec are read at the end of OnInit and in OnOpenPage. The same for the
//   OnInit of a request page with a source table, run at a procedure's first use of the report variable and at the run.
// Measured on BC 28.5: Rec and xRec have one view at the end of OnInit in every cell, also when table code wrote it
//   through its own xRec. On the card, a filter and a key written in OnInit are gone when OnOpenPage starts; MarkedOnly
//   stays. On the request page, the filter written in OnInit is still on both records in OnOpenPage, at a first use and
//   at the run. A procedure called on a local variable writes that variable's view through xRec; the page's records
//   keep theirs.
// Not measured: temporary records, a list page, a page part, the OnInit that a page extension or a report extension adds.
// BC versions: 27, 28, 29 (measured on 28.5)

codeunit 73425 "XPV Init Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "XPV Init Log";
        Observer: Codeunit "Probe Observer";

    local procedure Card(Mode: Text)
    var
        R: Record "XPV Init Row";
        P: TestPage "XPV Init Card";
    begin
        R.DeleteAll();
        R.Code := 'R1';
        R.K := 'K';
        R.Insert();
        Log.Reset(Mode);
        P.OpenEdit();
        P.Close();
        Observer.Observe('views', Log.Dump());
    end;

    local procedure Request(Mode: Text; FirstUse: Boolean)
    var
        Rep: Report "XPV Init Rep";
    begin
        Log.Reset(Mode);
        if FirstUse then
            Rep.Touch();
        Rep.RunModal();
        Observer.Observe('views', Log.Dump());
    end;

    [RequestPageHandler]
    procedure Cancel(var RP: TestRequestPage "XPV Init Rep")
    begin
        RP.Cancel().Invoke();
    end;

    [Test]
    procedure OnInit_ProcXRec_SetRange()
    begin
        Card('x:setrange');
        Observer.Expect('views', 'init r=[K: K#Code#No] x=[K: K#Code#No] open r=[#Code#No] x=[#Code#No]');
        Observer.Verify();
    end;

    [Test]
    procedure OnInit_ProcXRec_SetKey()
    begin
        Card('x:setkey');
        Observer.Expect('views', 'init r=[#K#No] x=[#K#No] open r=[#Code#No] x=[#Code#No]');
        Observer.Verify();
    end;

    [Test]
    procedure OnInit_ProcXRec_MarkedOnly()
    begin
        Card('x:marked');
        Observer.Expect('views', 'init r=[Marked: Yes#Code#Yes] x=[Marked: Yes#Code#Yes] open r=[Marked: Yes#Code#Yes] x=[Marked: Yes#Code#Yes]');
        Observer.Verify();
    end;

    [Test]
    procedure OnInit_ProcRec_SetRange()
    begin
        Card('r:setrange');
        Observer.Expect('views', 'init r=[K: K#Code#No] x=[K: K#Code#No] open r=[#Code#No] x=[#Code#No]');
        Observer.Verify();
    end;

    [Test]
    procedure OnInit_ProcRec_SetKey()
    begin
        Card('r:setkey');
        Observer.Expect('views', 'init r=[#K#No] x=[#K#No] open r=[#Code#No] x=[#Code#No]');
        Observer.Verify();
    end;

    [Test]
    procedure OnInit_ProcRec_MarkedOnly()
    begin
        Card('r:marked');
        Observer.Expect('views', 'init r=[Marked: Yes#Code#Yes] x=[Marked: Yes#Code#Yes] open r=[Marked: Yes#Code#Yes] x=[Marked: Yes#Code#Yes]');
        Observer.Verify();
    end;

    [Test]
    procedure OnInit_InsertTrigger_XRecSetRange()
    begin
        Card('insert:setrange');
        Observer.Expect('views', 'init r=[K: K#Code#No] x=[K: K#Code#No] open r=[#Code#No] x=[#Code#No]');
        Observer.Verify();
    end;

    [Test]
    procedure OnInit_ValidateTrigger_XRecSetRange()
    begin
        Card('validate:setrange');
        Observer.Expect('views', 'init r=[K: K#Code#No] x=[K: K#Code#No] open r=[#Code#No] x=[#Code#No]');
        Observer.Verify();
    end;

    [Test]
    procedure OnInit_VariableProcXRec_SetRange()
    begin
        Card('varx:setrange');
        Observer.Expect('views', 'var=[K: K#Code#No] init r=[#Code#No] x=[#Code#No] open r=[#Code#No] x=[#Code#No]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Cancel')]
    procedure RequestOnInit_FirstUse_RecSetRange()
    begin
        Request('rpr:setrange', true);
        Observer.Expect('views', 'init r=[K: K#Code#No] x=[K: K#Code#No] open r=[K: K#Code#No] x=[K: K#Code#No]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Cancel')]
    procedure RequestOnInit_FirstUse_XRecSetRange()
    begin
        Request('rpx:setrange', true);
        Observer.Expect('views', 'init r=[K: K#Code#No] x=[K: K#Code#No] open r=[K: K#Code#No] x=[K: K#Code#No]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Cancel')]
    procedure RequestOnInit_FirstUse_ProcXRecSetRange()
    begin
        Request('rpprocx:setrange', true);
        Observer.Expect('views', 'init r=[K: K#Code#No] x=[K: K#Code#No] open r=[K: K#Code#No] x=[K: K#Code#No]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Cancel')]
    procedure RequestOnInit_AtRun_RecSetRange()
    begin
        Request('rpr:setrange', false);
        Observer.Expect('views', 'init r=[K: K#Code#No] x=[K: K#Code#No] open r=[K: K#Code#No] x=[K: K#Code#No]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Cancel')]
    procedure RequestOnInit_AtRun_XRecSetRange()
    begin
        Request('rpx:setrange', false);
        Observer.Expect('views', 'init r=[K: K#Code#No] x=[K: K#Code#No] open r=[K: K#Code#No] x=[K: K#Code#No]');
        Observer.Verify();
    end;
}
