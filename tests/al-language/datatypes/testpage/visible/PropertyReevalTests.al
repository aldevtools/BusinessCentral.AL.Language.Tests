// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpagefieldtestpagefield-visible-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); objects in PropertyReevalObjects.al
// Probe: AL Runner issue 10291. What TestPage reads for a control's Visible, Editable and Enabled, and an action's Visible and Enabled,
//   at open, after an action that changes the source of the expression, after a second action, and after TestPage.Next.
//   Facts on BC 27.5, 28.5 and 29.0 (all three agree):
//   - A field control's Visible in a REPEATER (List page) follows a global: false to true and true to false, after the action.
//   - A field control's Visible in a GROUP (Card page) keeps the value it had at open, in both directions (compare codeunit 60266).
//   - Editable and Enabled of a field, and Visible and Enabled of an action, follow a global and a field of Rec on both page types.
//   - A field control's Visible bound to a field of Rec reads false at open, after the action and after Next, also when the row
//     matches at open, on List and Card.
//   - An action's Visible or Enabled bound to a procedure call reads false throughout (compare QqBoundProps.al).
//   - CurrPage.Update(false), CurrPage.Update(true) and no Update give the same reads; a page extension control reads as a base
//     page control does. A control with both Visible and Editable on one expression reads each as the separate controls do.
//   - After Next the global-bound reads keep the action's value; the Rec-bound reads follow the new row.
// BC versions: 27, 28, 29
codeunit 77788 "LT PRV Reeval Tests"
{
    Subtype = Test;

    local procedure Setup(InitBeta: Integer; Row1Beta: Integer; Row2Beta: Integer)
    var
        Row: Record "LT PRV Row";
        Init: Record "LT PRV Init";
    begin
        Row.DeleteAll();
        Init.DeleteAll();
        if InitBeta = 1 then begin
            Init."No." := 1;
            Init.Mode := Init.Mode::Beta;
            Init.Insert();
        end;
        Row."No." := 1;
        if Row1Beta = 1 then
            Row.Mode := Row.Mode::Beta;
        Row.Insert();
        Row.Init();
        Row."No." := 2;
        if Row2Beta = 1 then
            Row.Mode := Row.Mode::Beta;
        Row.Insert();
    end;

    local procedure B(Value: Boolean): Text
    begin
        exit(Format(Value, 0, 9));
    end;

    [Test]
    procedure Reeval_ListBase_UpdateFalse()
    var
        TP: TestPage "LT PRV List";
        Observer: Codeunit "Probe Observer";
    begin
        Setup(0, 0, 0);
        TP.OpenEdit();
        Observer.Observe('open global', 'field Visible=' + B(TP.BGFV.Visible()) + ', field Editable=' + B(TP.BGFE.Editable()) + ', field Enabled=' + B(TP.BGFN.Enabled()) + ', action Visible=' + B(TP.BGAV.Visible()) + ', action Enabled=' + B(TP.BGAN.Enabled()));
        Observer.Observe('open Rec field', 'field Visible=' + B(TP.BRFV.Visible()) + ', field Editable=' + B(TP.BRFE.Editable()) + ', field Enabled=' + B(TP.BRFN.Enabled()) + ', action Visible=' + B(TP.BRAV.Visible()) + ', action Enabled=' + B(TP.BRAN.Enabled()));
        Observer.Observe('open procedure', 'action Visible=' + B(TP.BPAV.Visible()) + ', action Enabled=' + B(TP.BPAN.Enabled()));
        TP.BSetUF.Invoke();
        Observer.Observe('a1 global', 'field Visible=' + B(TP.BGFV.Visible()) + ', field Editable=' + B(TP.BGFE.Editable()) + ', field Enabled=' + B(TP.BGFN.Enabled()) + ', action Visible=' + B(TP.BGAV.Visible()) + ', action Enabled=' + B(TP.BGAN.Enabled()));
        Observer.Observe('a1 Rec field', 'field Visible=' + B(TP.BRFV.Visible()) + ', field Editable=' + B(TP.BRFE.Editable()) + ', field Enabled=' + B(TP.BRFN.Enabled()) + ', action Visible=' + B(TP.BRAV.Visible()) + ', action Enabled=' + B(TP.BRAN.Enabled()));
        Observer.Observe('a1 procedure', 'action Visible=' + B(TP.BPAV.Visible()) + ', action Enabled=' + B(TP.BPAN.Enabled()));
        TP.Next();
        Observer.Observe('next global', 'field Visible=' + B(TP.BGFV.Visible()) + ', field Editable=' + B(TP.BGFE.Editable()) + ', field Enabled=' + B(TP.BGFN.Enabled()) + ', action Visible=' + B(TP.BGAV.Visible()) + ', action Enabled=' + B(TP.BGAN.Enabled()));
        Observer.Observe('next Rec field', 'field Visible=' + B(TP.BRFV.Visible()) + ', field Editable=' + B(TP.BRFE.Editable()) + ', field Enabled=' + B(TP.BRFN.Enabled()) + ', action Visible=' + B(TP.BRAV.Visible()) + ', action Enabled=' + B(TP.BRAN.Enabled()));
        Observer.Observe('next procedure', 'action Visible=' + B(TP.BPAV.Visible()) + ', action Enabled=' + B(TP.BPAN.Enabled()));
        Observer.Expect('open global', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('open Rec field', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('open procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('a1 global', 'field Visible=true, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('a1 Rec field', 'field Visible=false, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('a1 procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('next global', 'field Visible=true, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('next Rec field', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('next procedure', 'action Visible=false, action Enabled=false');
        Observer.Verify();
    end;

    [Test]
    procedure Reeval_ListBase_UpdateTrue()
    var
        TP: TestPage "LT PRV List";
        Observer: Codeunit "Probe Observer";
    begin
        Setup(0, 0, 0);
        TP.OpenEdit();
        Observer.Observe('open global', 'field Visible=' + B(TP.BGFV.Visible()) + ', field Editable=' + B(TP.BGFE.Editable()) + ', field Enabled=' + B(TP.BGFN.Enabled()) + ', action Visible=' + B(TP.BGAV.Visible()) + ', action Enabled=' + B(TP.BGAN.Enabled()));
        Observer.Observe('open Rec field', 'field Visible=' + B(TP.BRFV.Visible()) + ', field Editable=' + B(TP.BRFE.Editable()) + ', field Enabled=' + B(TP.BRFN.Enabled()) + ', action Visible=' + B(TP.BRAV.Visible()) + ', action Enabled=' + B(TP.BRAN.Enabled()));
        Observer.Observe('open procedure', 'action Visible=' + B(TP.BPAV.Visible()) + ', action Enabled=' + B(TP.BPAN.Enabled()));
        TP.BSetUT.Invoke();
        Observer.Observe('a1 global', 'field Visible=' + B(TP.BGFV.Visible()) + ', field Editable=' + B(TP.BGFE.Editable()) + ', field Enabled=' + B(TP.BGFN.Enabled()) + ', action Visible=' + B(TP.BGAV.Visible()) + ', action Enabled=' + B(TP.BGAN.Enabled()));
        Observer.Observe('a1 Rec field', 'field Visible=' + B(TP.BRFV.Visible()) + ', field Editable=' + B(TP.BRFE.Editable()) + ', field Enabled=' + B(TP.BRFN.Enabled()) + ', action Visible=' + B(TP.BRAV.Visible()) + ', action Enabled=' + B(TP.BRAN.Enabled()));
        Observer.Observe('a1 procedure', 'action Visible=' + B(TP.BPAV.Visible()) + ', action Enabled=' + B(TP.BPAN.Enabled()));
        TP.Next();
        Observer.Observe('next global', 'field Visible=' + B(TP.BGFV.Visible()) + ', field Editable=' + B(TP.BGFE.Editable()) + ', field Enabled=' + B(TP.BGFN.Enabled()) + ', action Visible=' + B(TP.BGAV.Visible()) + ', action Enabled=' + B(TP.BGAN.Enabled()));
        Observer.Observe('next Rec field', 'field Visible=' + B(TP.BRFV.Visible()) + ', field Editable=' + B(TP.BRFE.Editable()) + ', field Enabled=' + B(TP.BRFN.Enabled()) + ', action Visible=' + B(TP.BRAV.Visible()) + ', action Enabled=' + B(TP.BRAN.Enabled()));
        Observer.Observe('next procedure', 'action Visible=' + B(TP.BPAV.Visible()) + ', action Enabled=' + B(TP.BPAN.Enabled()));
        Observer.Expect('open global', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('open Rec field', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('open procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('a1 global', 'field Visible=true, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('a1 Rec field', 'field Visible=false, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('a1 procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('next global', 'field Visible=true, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('next Rec field', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('next procedure', 'action Visible=false, action Enabled=false');
        Observer.Verify();
    end;

    [Test]
    procedure Reeval_ListBase_NoUpdate()
    var
        TP: TestPage "LT PRV List";
        Observer: Codeunit "Probe Observer";
    begin
        Setup(0, 0, 0);
        TP.OpenEdit();
        Observer.Observe('open global', 'field Visible=' + B(TP.BGFV.Visible()) + ', field Editable=' + B(TP.BGFE.Editable()) + ', field Enabled=' + B(TP.BGFN.Enabled()) + ', action Visible=' + B(TP.BGAV.Visible()) + ', action Enabled=' + B(TP.BGAN.Enabled()));
        Observer.Observe('open Rec field', 'field Visible=' + B(TP.BRFV.Visible()) + ', field Editable=' + B(TP.BRFE.Editable()) + ', field Enabled=' + B(TP.BRFN.Enabled()) + ', action Visible=' + B(TP.BRAV.Visible()) + ', action Enabled=' + B(TP.BRAN.Enabled()));
        Observer.Observe('open procedure', 'action Visible=' + B(TP.BPAV.Visible()) + ', action Enabled=' + B(TP.BPAN.Enabled()));
        TP.BSetNU.Invoke();
        Observer.Observe('a1 global', 'field Visible=' + B(TP.BGFV.Visible()) + ', field Editable=' + B(TP.BGFE.Editable()) + ', field Enabled=' + B(TP.BGFN.Enabled()) + ', action Visible=' + B(TP.BGAV.Visible()) + ', action Enabled=' + B(TP.BGAN.Enabled()));
        Observer.Observe('a1 Rec field', 'field Visible=' + B(TP.BRFV.Visible()) + ', field Editable=' + B(TP.BRFE.Editable()) + ', field Enabled=' + B(TP.BRFN.Enabled()) + ', action Visible=' + B(TP.BRAV.Visible()) + ', action Enabled=' + B(TP.BRAN.Enabled()));
        Observer.Observe('a1 procedure', 'action Visible=' + B(TP.BPAV.Visible()) + ', action Enabled=' + B(TP.BPAN.Enabled()));
        TP.Next();
        Observer.Observe('next global', 'field Visible=' + B(TP.BGFV.Visible()) + ', field Editable=' + B(TP.BGFE.Editable()) + ', field Enabled=' + B(TP.BGFN.Enabled()) + ', action Visible=' + B(TP.BGAV.Visible()) + ', action Enabled=' + B(TP.BGAN.Enabled()));
        Observer.Observe('next Rec field', 'field Visible=' + B(TP.BRFV.Visible()) + ', field Editable=' + B(TP.BRFE.Editable()) + ', field Enabled=' + B(TP.BRFN.Enabled()) + ', action Visible=' + B(TP.BRAV.Visible()) + ', action Enabled=' + B(TP.BRAN.Enabled()));
        Observer.Observe('next procedure', 'action Visible=' + B(TP.BPAV.Visible()) + ', action Enabled=' + B(TP.BPAN.Enabled()));
        Observer.Expect('open global', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('open Rec field', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('open procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('a1 global', 'field Visible=true, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('a1 Rec field', 'field Visible=false, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('a1 procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('next global', 'field Visible=true, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('next Rec field', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('next procedure', 'action Visible=false, action Enabled=false');
        Observer.Verify();
    end;

    [Test]
    procedure Reeval_ListBase_UpdateFalseTwice()
    var
        TP: TestPage "LT PRV List";
        Observer: Codeunit "Probe Observer";
    begin
        Setup(0, 0, 0);
        TP.OpenEdit();
        Observer.Observe('open global', 'field Visible=' + B(TP.BGFV.Visible()) + ', field Editable=' + B(TP.BGFE.Editable()) + ', field Enabled=' + B(TP.BGFN.Enabled()) + ', action Visible=' + B(TP.BGAV.Visible()) + ', action Enabled=' + B(TP.BGAN.Enabled()));
        Observer.Observe('open Rec field', 'field Visible=' + B(TP.BRFV.Visible()) + ', field Editable=' + B(TP.BRFE.Editable()) + ', field Enabled=' + B(TP.BRFN.Enabled()) + ', action Visible=' + B(TP.BRAV.Visible()) + ', action Enabled=' + B(TP.BRAN.Enabled()));
        Observer.Observe('open procedure', 'action Visible=' + B(TP.BPAV.Visible()) + ', action Enabled=' + B(TP.BPAN.Enabled()));
        TP.BSetUF.Invoke();
        Observer.Observe('a1 global', 'field Visible=' + B(TP.BGFV.Visible()) + ', field Editable=' + B(TP.BGFE.Editable()) + ', field Enabled=' + B(TP.BGFN.Enabled()) + ', action Visible=' + B(TP.BGAV.Visible()) + ', action Enabled=' + B(TP.BGAN.Enabled()));
        Observer.Observe('a1 Rec field', 'field Visible=' + B(TP.BRFV.Visible()) + ', field Editable=' + B(TP.BRFE.Editable()) + ', field Enabled=' + B(TP.BRFN.Enabled()) + ', action Visible=' + B(TP.BRAV.Visible()) + ', action Enabled=' + B(TP.BRAN.Enabled()));
        Observer.Observe('a1 procedure', 'action Visible=' + B(TP.BPAV.Visible()) + ', action Enabled=' + B(TP.BPAN.Enabled()));
        TP.BSetUF.Invoke();
        Observer.Observe('a2 global', 'field Visible=' + B(TP.BGFV.Visible()) + ', field Editable=' + B(TP.BGFE.Editable()) + ', field Enabled=' + B(TP.BGFN.Enabled()) + ', action Visible=' + B(TP.BGAV.Visible()) + ', action Enabled=' + B(TP.BGAN.Enabled()));
        Observer.Observe('a2 Rec field', 'field Visible=' + B(TP.BRFV.Visible()) + ', field Editable=' + B(TP.BRFE.Editable()) + ', field Enabled=' + B(TP.BRFN.Enabled()) + ', action Visible=' + B(TP.BRAV.Visible()) + ', action Enabled=' + B(TP.BRAN.Enabled()));
        Observer.Observe('a2 procedure', 'action Visible=' + B(TP.BPAV.Visible()) + ', action Enabled=' + B(TP.BPAN.Enabled()));
        TP.Next();
        Observer.Observe('next global', 'field Visible=' + B(TP.BGFV.Visible()) + ', field Editable=' + B(TP.BGFE.Editable()) + ', field Enabled=' + B(TP.BGFN.Enabled()) + ', action Visible=' + B(TP.BGAV.Visible()) + ', action Enabled=' + B(TP.BGAN.Enabled()));
        Observer.Observe('next Rec field', 'field Visible=' + B(TP.BRFV.Visible()) + ', field Editable=' + B(TP.BRFE.Editable()) + ', field Enabled=' + B(TP.BRFN.Enabled()) + ', action Visible=' + B(TP.BRAV.Visible()) + ', action Enabled=' + B(TP.BRAN.Enabled()));
        Observer.Observe('next procedure', 'action Visible=' + B(TP.BPAV.Visible()) + ', action Enabled=' + B(TP.BPAN.Enabled()));
        Observer.Expect('open global', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('open Rec field', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('open procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('a1 global', 'field Visible=true, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('a1 Rec field', 'field Visible=false, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('a1 procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('a2 global', 'field Visible=true, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('a2 Rec field', 'field Visible=false, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('a2 procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('next global', 'field Visible=true, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('next Rec field', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('next procedure', 'action Visible=false, action Enabled=false');
        Observer.Verify();
    end;

    [Test]
    procedure Reeval_ListBase_BetaThenAlpha()
    var
        TP: TestPage "LT PRV List";
        Observer: Codeunit "Probe Observer";
    begin
        Setup(0, 0, 0);
        TP.OpenEdit();
        Observer.Observe('open global', 'field Visible=' + B(TP.BGFV.Visible()) + ', field Editable=' + B(TP.BGFE.Editable()) + ', field Enabled=' + B(TP.BGFN.Enabled()) + ', action Visible=' + B(TP.BGAV.Visible()) + ', action Enabled=' + B(TP.BGAN.Enabled()));
        Observer.Observe('open Rec field', 'field Visible=' + B(TP.BRFV.Visible()) + ', field Editable=' + B(TP.BRFE.Editable()) + ', field Enabled=' + B(TP.BRFN.Enabled()) + ', action Visible=' + B(TP.BRAV.Visible()) + ', action Enabled=' + B(TP.BRAN.Enabled()));
        Observer.Observe('open procedure', 'action Visible=' + B(TP.BPAV.Visible()) + ', action Enabled=' + B(TP.BPAN.Enabled()));
        TP.BSetUF.Invoke();
        Observer.Observe('a1 global', 'field Visible=' + B(TP.BGFV.Visible()) + ', field Editable=' + B(TP.BGFE.Editable()) + ', field Enabled=' + B(TP.BGFN.Enabled()) + ', action Visible=' + B(TP.BGAV.Visible()) + ', action Enabled=' + B(TP.BGAN.Enabled()));
        Observer.Observe('a1 Rec field', 'field Visible=' + B(TP.BRFV.Visible()) + ', field Editable=' + B(TP.BRFE.Editable()) + ', field Enabled=' + B(TP.BRFN.Enabled()) + ', action Visible=' + B(TP.BRAV.Visible()) + ', action Enabled=' + B(TP.BRAN.Enabled()));
        Observer.Observe('a1 procedure', 'action Visible=' + B(TP.BPAV.Visible()) + ', action Enabled=' + B(TP.BPAN.Enabled()));
        TP.BSetAlphaUF.Invoke();
        Observer.Observe('a2 global', 'field Visible=' + B(TP.BGFV.Visible()) + ', field Editable=' + B(TP.BGFE.Editable()) + ', field Enabled=' + B(TP.BGFN.Enabled()) + ', action Visible=' + B(TP.BGAV.Visible()) + ', action Enabled=' + B(TP.BGAN.Enabled()));
        Observer.Observe('a2 Rec field', 'field Visible=' + B(TP.BRFV.Visible()) + ', field Editable=' + B(TP.BRFE.Editable()) + ', field Enabled=' + B(TP.BRFN.Enabled()) + ', action Visible=' + B(TP.BRAV.Visible()) + ', action Enabled=' + B(TP.BRAN.Enabled()));
        Observer.Observe('a2 procedure', 'action Visible=' + B(TP.BPAV.Visible()) + ', action Enabled=' + B(TP.BPAN.Enabled()));
        TP.Next();
        Observer.Observe('next global', 'field Visible=' + B(TP.BGFV.Visible()) + ', field Editable=' + B(TP.BGFE.Editable()) + ', field Enabled=' + B(TP.BGFN.Enabled()) + ', action Visible=' + B(TP.BGAV.Visible()) + ', action Enabled=' + B(TP.BGAN.Enabled()));
        Observer.Observe('next Rec field', 'field Visible=' + B(TP.BRFV.Visible()) + ', field Editable=' + B(TP.BRFE.Editable()) + ', field Enabled=' + B(TP.BRFN.Enabled()) + ', action Visible=' + B(TP.BRAV.Visible()) + ', action Enabled=' + B(TP.BRAN.Enabled()));
        Observer.Observe('next procedure', 'action Visible=' + B(TP.BPAV.Visible()) + ', action Enabled=' + B(TP.BPAN.Enabled()));
        Observer.Expect('open global', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('open Rec field', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('open procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('a1 global', 'field Visible=true, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('a1 Rec field', 'field Visible=false, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('a1 procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('a2 global', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('a2 Rec field', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('a2 procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('next global', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('next Rec field', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('next procedure', 'action Visible=false, action Enabled=false');
        Observer.Verify();
    end;

    [Test]
    procedure Reeval_ListBase_TrueAtOpenThenAlpha()
    var
        TP: TestPage "LT PRV List";
        Observer: Codeunit "Probe Observer";
    begin
        Setup(1, 1, 1);
        TP.OpenEdit();
        Observer.Observe('open global', 'field Visible=' + B(TP.BGFV.Visible()) + ', field Editable=' + B(TP.BGFE.Editable()) + ', field Enabled=' + B(TP.BGFN.Enabled()) + ', action Visible=' + B(TP.BGAV.Visible()) + ', action Enabled=' + B(TP.BGAN.Enabled()));
        Observer.Observe('open Rec field', 'field Visible=' + B(TP.BRFV.Visible()) + ', field Editable=' + B(TP.BRFE.Editable()) + ', field Enabled=' + B(TP.BRFN.Enabled()) + ', action Visible=' + B(TP.BRAV.Visible()) + ', action Enabled=' + B(TP.BRAN.Enabled()));
        Observer.Observe('open procedure', 'action Visible=' + B(TP.BPAV.Visible()) + ', action Enabled=' + B(TP.BPAN.Enabled()));
        TP.BSetAlphaUF.Invoke();
        Observer.Observe('a1 global', 'field Visible=' + B(TP.BGFV.Visible()) + ', field Editable=' + B(TP.BGFE.Editable()) + ', field Enabled=' + B(TP.BGFN.Enabled()) + ', action Visible=' + B(TP.BGAV.Visible()) + ', action Enabled=' + B(TP.BGAN.Enabled()));
        Observer.Observe('a1 Rec field', 'field Visible=' + B(TP.BRFV.Visible()) + ', field Editable=' + B(TP.BRFE.Editable()) + ', field Enabled=' + B(TP.BRFN.Enabled()) + ', action Visible=' + B(TP.BRAV.Visible()) + ', action Enabled=' + B(TP.BRAN.Enabled()));
        Observer.Observe('a1 procedure', 'action Visible=' + B(TP.BPAV.Visible()) + ', action Enabled=' + B(TP.BPAN.Enabled()));
        TP.Next();
        Observer.Observe('next global', 'field Visible=' + B(TP.BGFV.Visible()) + ', field Editable=' + B(TP.BGFE.Editable()) + ', field Enabled=' + B(TP.BGFN.Enabled()) + ', action Visible=' + B(TP.BGAV.Visible()) + ', action Enabled=' + B(TP.BGAN.Enabled()));
        Observer.Observe('next Rec field', 'field Visible=' + B(TP.BRFV.Visible()) + ', field Editable=' + B(TP.BRFE.Editable()) + ', field Enabled=' + B(TP.BRFN.Enabled()) + ', action Visible=' + B(TP.BRAV.Visible()) + ', action Enabled=' + B(TP.BRAN.Enabled()));
        Observer.Observe('next procedure', 'action Visible=' + B(TP.BPAV.Visible()) + ', action Enabled=' + B(TP.BPAN.Enabled()));
        Observer.Expect('open global', 'field Visible=true, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('open Rec field', 'field Visible=false, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('open procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('a1 global', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('a1 Rec field', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('a1 procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('next global', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('next Rec field', 'field Visible=false, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('next procedure', 'action Visible=false, action Enabled=false');
        Observer.Verify();
    end;

    [Test]
    procedure Reeval_ListBase_RowMoveOnly()
    var
        TP: TestPage "LT PRV List";
        Observer: Codeunit "Probe Observer";
    begin
        Setup(0, 0, 1);
        TP.OpenEdit();
        Observer.Observe('open global', 'field Visible=' + B(TP.BGFV.Visible()) + ', field Editable=' + B(TP.BGFE.Editable()) + ', field Enabled=' + B(TP.BGFN.Enabled()) + ', action Visible=' + B(TP.BGAV.Visible()) + ', action Enabled=' + B(TP.BGAN.Enabled()));
        Observer.Observe('open Rec field', 'field Visible=' + B(TP.BRFV.Visible()) + ', field Editable=' + B(TP.BRFE.Editable()) + ', field Enabled=' + B(TP.BRFN.Enabled()) + ', action Visible=' + B(TP.BRAV.Visible()) + ', action Enabled=' + B(TP.BRAN.Enabled()));
        Observer.Observe('open procedure', 'action Visible=' + B(TP.BPAV.Visible()) + ', action Enabled=' + B(TP.BPAN.Enabled()));
        TP.Next();
        Observer.Observe('next global', 'field Visible=' + B(TP.BGFV.Visible()) + ', field Editable=' + B(TP.BGFE.Editable()) + ', field Enabled=' + B(TP.BGFN.Enabled()) + ', action Visible=' + B(TP.BGAV.Visible()) + ', action Enabled=' + B(TP.BGAN.Enabled()));
        Observer.Observe('next Rec field', 'field Visible=' + B(TP.BRFV.Visible()) + ', field Editable=' + B(TP.BRFE.Editable()) + ', field Enabled=' + B(TP.BRFN.Enabled()) + ', action Visible=' + B(TP.BRAV.Visible()) + ', action Enabled=' + B(TP.BRAN.Enabled()));
        Observer.Observe('next procedure', 'action Visible=' + B(TP.BPAV.Visible()) + ', action Enabled=' + B(TP.BPAN.Enabled()));
        Observer.Expect('open global', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('open Rec field', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('open procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('next global', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('next Rec field', 'field Visible=false, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('next procedure', 'action Visible=false, action Enabled=false');
        Observer.Verify();
    end;

    [Test]
    procedure Reeval_ListExt_UpdateFalse()
    var
        TP: TestPage "LT PRV List";
        Observer: Codeunit "Probe Observer";
    begin
        Setup(0, 0, 0);
        TP.OpenEdit();
        Observer.Observe('open global', 'field Visible=' + B(TP.XGFV.Visible()) + ', field Editable=' + B(TP.XGFE.Editable()) + ', field Enabled=' + B(TP.XGFN.Enabled()) + ', action Visible=' + B(TP.XGAV.Visible()) + ', action Enabled=' + B(TP.XGAN.Enabled()));
        Observer.Observe('open Rec field', 'field Visible=' + B(TP.XRFV.Visible()) + ', field Editable=' + B(TP.XRFE.Editable()) + ', field Enabled=' + B(TP.XRFN.Enabled()) + ', action Visible=' + B(TP.XRAV.Visible()) + ', action Enabled=' + B(TP.XRAN.Enabled()));
        Observer.Observe('open procedure', 'action Visible=' + B(TP.XPAV.Visible()) + ', action Enabled=' + B(TP.XPAN.Enabled()));
        Observer.Observe('open Visible+Editable control', 'Visible=' + B(TP.XGVE.Visible()) + ', Editable=' + B(TP.XGVE.Editable()));
        TP.XSetUF.Invoke();
        Observer.Observe('a1 global', 'field Visible=' + B(TP.XGFV.Visible()) + ', field Editable=' + B(TP.XGFE.Editable()) + ', field Enabled=' + B(TP.XGFN.Enabled()) + ', action Visible=' + B(TP.XGAV.Visible()) + ', action Enabled=' + B(TP.XGAN.Enabled()));
        Observer.Observe('a1 Rec field', 'field Visible=' + B(TP.XRFV.Visible()) + ', field Editable=' + B(TP.XRFE.Editable()) + ', field Enabled=' + B(TP.XRFN.Enabled()) + ', action Visible=' + B(TP.XRAV.Visible()) + ', action Enabled=' + B(TP.XRAN.Enabled()));
        Observer.Observe('a1 procedure', 'action Visible=' + B(TP.XPAV.Visible()) + ', action Enabled=' + B(TP.XPAN.Enabled()));
        Observer.Observe('a1 Visible+Editable control', 'Visible=' + B(TP.XGVE.Visible()) + ', Editable=' + B(TP.XGVE.Editable()));
        TP.Next();
        Observer.Observe('next global', 'field Visible=' + B(TP.XGFV.Visible()) + ', field Editable=' + B(TP.XGFE.Editable()) + ', field Enabled=' + B(TP.XGFN.Enabled()) + ', action Visible=' + B(TP.XGAV.Visible()) + ', action Enabled=' + B(TP.XGAN.Enabled()));
        Observer.Observe('next Rec field', 'field Visible=' + B(TP.XRFV.Visible()) + ', field Editable=' + B(TP.XRFE.Editable()) + ', field Enabled=' + B(TP.XRFN.Enabled()) + ', action Visible=' + B(TP.XRAV.Visible()) + ', action Enabled=' + B(TP.XRAN.Enabled()));
        Observer.Observe('next procedure', 'action Visible=' + B(TP.XPAV.Visible()) + ', action Enabled=' + B(TP.XPAN.Enabled()));
        Observer.Observe('next Visible+Editable control', 'Visible=' + B(TP.XGVE.Visible()) + ', Editable=' + B(TP.XGVE.Editable()));
        Observer.Expect('open global', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('open Rec field', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('open procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('open Visible+Editable control', 'Visible=false, Editable=false');
        Observer.Expect('a1 global', 'field Visible=true, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('a1 Rec field', 'field Visible=false, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('a1 procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('a1 Visible+Editable control', 'Visible=true, Editable=true');
        Observer.Expect('next global', 'field Visible=true, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('next Rec field', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('next procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('next Visible+Editable control', 'Visible=true, Editable=true');
        Observer.Verify();
    end;

    [Test]
    procedure Reeval_ListExt_UpdateTrue()
    var
        TP: TestPage "LT PRV List";
        Observer: Codeunit "Probe Observer";
    begin
        Setup(0, 0, 0);
        TP.OpenEdit();
        Observer.Observe('open global', 'field Visible=' + B(TP.XGFV.Visible()) + ', field Editable=' + B(TP.XGFE.Editable()) + ', field Enabled=' + B(TP.XGFN.Enabled()) + ', action Visible=' + B(TP.XGAV.Visible()) + ', action Enabled=' + B(TP.XGAN.Enabled()));
        Observer.Observe('open Rec field', 'field Visible=' + B(TP.XRFV.Visible()) + ', field Editable=' + B(TP.XRFE.Editable()) + ', field Enabled=' + B(TP.XRFN.Enabled()) + ', action Visible=' + B(TP.XRAV.Visible()) + ', action Enabled=' + B(TP.XRAN.Enabled()));
        Observer.Observe('open procedure', 'action Visible=' + B(TP.XPAV.Visible()) + ', action Enabled=' + B(TP.XPAN.Enabled()));
        Observer.Observe('open Visible+Editable control', 'Visible=' + B(TP.XGVE.Visible()) + ', Editable=' + B(TP.XGVE.Editable()));
        TP.XSetUT.Invoke();
        Observer.Observe('a1 global', 'field Visible=' + B(TP.XGFV.Visible()) + ', field Editable=' + B(TP.XGFE.Editable()) + ', field Enabled=' + B(TP.XGFN.Enabled()) + ', action Visible=' + B(TP.XGAV.Visible()) + ', action Enabled=' + B(TP.XGAN.Enabled()));
        Observer.Observe('a1 Rec field', 'field Visible=' + B(TP.XRFV.Visible()) + ', field Editable=' + B(TP.XRFE.Editable()) + ', field Enabled=' + B(TP.XRFN.Enabled()) + ', action Visible=' + B(TP.XRAV.Visible()) + ', action Enabled=' + B(TP.XRAN.Enabled()));
        Observer.Observe('a1 procedure', 'action Visible=' + B(TP.XPAV.Visible()) + ', action Enabled=' + B(TP.XPAN.Enabled()));
        Observer.Observe('a1 Visible+Editable control', 'Visible=' + B(TP.XGVE.Visible()) + ', Editable=' + B(TP.XGVE.Editable()));
        TP.Next();
        Observer.Observe('next global', 'field Visible=' + B(TP.XGFV.Visible()) + ', field Editable=' + B(TP.XGFE.Editable()) + ', field Enabled=' + B(TP.XGFN.Enabled()) + ', action Visible=' + B(TP.XGAV.Visible()) + ', action Enabled=' + B(TP.XGAN.Enabled()));
        Observer.Observe('next Rec field', 'field Visible=' + B(TP.XRFV.Visible()) + ', field Editable=' + B(TP.XRFE.Editable()) + ', field Enabled=' + B(TP.XRFN.Enabled()) + ', action Visible=' + B(TP.XRAV.Visible()) + ', action Enabled=' + B(TP.XRAN.Enabled()));
        Observer.Observe('next procedure', 'action Visible=' + B(TP.XPAV.Visible()) + ', action Enabled=' + B(TP.XPAN.Enabled()));
        Observer.Observe('next Visible+Editable control', 'Visible=' + B(TP.XGVE.Visible()) + ', Editable=' + B(TP.XGVE.Editable()));
        Observer.Expect('open global', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('open Rec field', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('open procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('open Visible+Editable control', 'Visible=false, Editable=false');
        Observer.Expect('a1 global', 'field Visible=true, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('a1 Rec field', 'field Visible=false, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('a1 procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('a1 Visible+Editable control', 'Visible=true, Editable=true');
        Observer.Expect('next global', 'field Visible=true, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('next Rec field', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('next procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('next Visible+Editable control', 'Visible=true, Editable=true');
        Observer.Verify();
    end;

    [Test]
    procedure Reeval_ListExt_NoUpdate()
    var
        TP: TestPage "LT PRV List";
        Observer: Codeunit "Probe Observer";
    begin
        Setup(0, 0, 0);
        TP.OpenEdit();
        Observer.Observe('open global', 'field Visible=' + B(TP.XGFV.Visible()) + ', field Editable=' + B(TP.XGFE.Editable()) + ', field Enabled=' + B(TP.XGFN.Enabled()) + ', action Visible=' + B(TP.XGAV.Visible()) + ', action Enabled=' + B(TP.XGAN.Enabled()));
        Observer.Observe('open Rec field', 'field Visible=' + B(TP.XRFV.Visible()) + ', field Editable=' + B(TP.XRFE.Editable()) + ', field Enabled=' + B(TP.XRFN.Enabled()) + ', action Visible=' + B(TP.XRAV.Visible()) + ', action Enabled=' + B(TP.XRAN.Enabled()));
        Observer.Observe('open procedure', 'action Visible=' + B(TP.XPAV.Visible()) + ', action Enabled=' + B(TP.XPAN.Enabled()));
        Observer.Observe('open Visible+Editable control', 'Visible=' + B(TP.XGVE.Visible()) + ', Editable=' + B(TP.XGVE.Editable()));
        TP.XSetNU.Invoke();
        Observer.Observe('a1 global', 'field Visible=' + B(TP.XGFV.Visible()) + ', field Editable=' + B(TP.XGFE.Editable()) + ', field Enabled=' + B(TP.XGFN.Enabled()) + ', action Visible=' + B(TP.XGAV.Visible()) + ', action Enabled=' + B(TP.XGAN.Enabled()));
        Observer.Observe('a1 Rec field', 'field Visible=' + B(TP.XRFV.Visible()) + ', field Editable=' + B(TP.XRFE.Editable()) + ', field Enabled=' + B(TP.XRFN.Enabled()) + ', action Visible=' + B(TP.XRAV.Visible()) + ', action Enabled=' + B(TP.XRAN.Enabled()));
        Observer.Observe('a1 procedure', 'action Visible=' + B(TP.XPAV.Visible()) + ', action Enabled=' + B(TP.XPAN.Enabled()));
        Observer.Observe('a1 Visible+Editable control', 'Visible=' + B(TP.XGVE.Visible()) + ', Editable=' + B(TP.XGVE.Editable()));
        TP.Next();
        Observer.Observe('next global', 'field Visible=' + B(TP.XGFV.Visible()) + ', field Editable=' + B(TP.XGFE.Editable()) + ', field Enabled=' + B(TP.XGFN.Enabled()) + ', action Visible=' + B(TP.XGAV.Visible()) + ', action Enabled=' + B(TP.XGAN.Enabled()));
        Observer.Observe('next Rec field', 'field Visible=' + B(TP.XRFV.Visible()) + ', field Editable=' + B(TP.XRFE.Editable()) + ', field Enabled=' + B(TP.XRFN.Enabled()) + ', action Visible=' + B(TP.XRAV.Visible()) + ', action Enabled=' + B(TP.XRAN.Enabled()));
        Observer.Observe('next procedure', 'action Visible=' + B(TP.XPAV.Visible()) + ', action Enabled=' + B(TP.XPAN.Enabled()));
        Observer.Observe('next Visible+Editable control', 'Visible=' + B(TP.XGVE.Visible()) + ', Editable=' + B(TP.XGVE.Editable()));
        Observer.Expect('open global', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('open Rec field', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('open procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('open Visible+Editable control', 'Visible=false, Editable=false');
        Observer.Expect('a1 global', 'field Visible=true, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('a1 Rec field', 'field Visible=false, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('a1 procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('a1 Visible+Editable control', 'Visible=true, Editable=true');
        Observer.Expect('next global', 'field Visible=true, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('next Rec field', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('next procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('next Visible+Editable control', 'Visible=true, Editable=true');
        Observer.Verify();
    end;

    [Test]
    procedure Reeval_ListExt_UpdateFalseTwice()
    var
        TP: TestPage "LT PRV List";
        Observer: Codeunit "Probe Observer";
    begin
        Setup(0, 0, 0);
        TP.OpenEdit();
        Observer.Observe('open global', 'field Visible=' + B(TP.XGFV.Visible()) + ', field Editable=' + B(TP.XGFE.Editable()) + ', field Enabled=' + B(TP.XGFN.Enabled()) + ', action Visible=' + B(TP.XGAV.Visible()) + ', action Enabled=' + B(TP.XGAN.Enabled()));
        Observer.Observe('open Rec field', 'field Visible=' + B(TP.XRFV.Visible()) + ', field Editable=' + B(TP.XRFE.Editable()) + ', field Enabled=' + B(TP.XRFN.Enabled()) + ', action Visible=' + B(TP.XRAV.Visible()) + ', action Enabled=' + B(TP.XRAN.Enabled()));
        Observer.Observe('open procedure', 'action Visible=' + B(TP.XPAV.Visible()) + ', action Enabled=' + B(TP.XPAN.Enabled()));
        Observer.Observe('open Visible+Editable control', 'Visible=' + B(TP.XGVE.Visible()) + ', Editable=' + B(TP.XGVE.Editable()));
        TP.XSetUF.Invoke();
        Observer.Observe('a1 global', 'field Visible=' + B(TP.XGFV.Visible()) + ', field Editable=' + B(TP.XGFE.Editable()) + ', field Enabled=' + B(TP.XGFN.Enabled()) + ', action Visible=' + B(TP.XGAV.Visible()) + ', action Enabled=' + B(TP.XGAN.Enabled()));
        Observer.Observe('a1 Rec field', 'field Visible=' + B(TP.XRFV.Visible()) + ', field Editable=' + B(TP.XRFE.Editable()) + ', field Enabled=' + B(TP.XRFN.Enabled()) + ', action Visible=' + B(TP.XRAV.Visible()) + ', action Enabled=' + B(TP.XRAN.Enabled()));
        Observer.Observe('a1 procedure', 'action Visible=' + B(TP.XPAV.Visible()) + ', action Enabled=' + B(TP.XPAN.Enabled()));
        Observer.Observe('a1 Visible+Editable control', 'Visible=' + B(TP.XGVE.Visible()) + ', Editable=' + B(TP.XGVE.Editable()));
        TP.XSetUF.Invoke();
        Observer.Observe('a2 global', 'field Visible=' + B(TP.XGFV.Visible()) + ', field Editable=' + B(TP.XGFE.Editable()) + ', field Enabled=' + B(TP.XGFN.Enabled()) + ', action Visible=' + B(TP.XGAV.Visible()) + ', action Enabled=' + B(TP.XGAN.Enabled()));
        Observer.Observe('a2 Rec field', 'field Visible=' + B(TP.XRFV.Visible()) + ', field Editable=' + B(TP.XRFE.Editable()) + ', field Enabled=' + B(TP.XRFN.Enabled()) + ', action Visible=' + B(TP.XRAV.Visible()) + ', action Enabled=' + B(TP.XRAN.Enabled()));
        Observer.Observe('a2 procedure', 'action Visible=' + B(TP.XPAV.Visible()) + ', action Enabled=' + B(TP.XPAN.Enabled()));
        Observer.Observe('a2 Visible+Editable control', 'Visible=' + B(TP.XGVE.Visible()) + ', Editable=' + B(TP.XGVE.Editable()));
        TP.Next();
        Observer.Observe('next global', 'field Visible=' + B(TP.XGFV.Visible()) + ', field Editable=' + B(TP.XGFE.Editable()) + ', field Enabled=' + B(TP.XGFN.Enabled()) + ', action Visible=' + B(TP.XGAV.Visible()) + ', action Enabled=' + B(TP.XGAN.Enabled()));
        Observer.Observe('next Rec field', 'field Visible=' + B(TP.XRFV.Visible()) + ', field Editable=' + B(TP.XRFE.Editable()) + ', field Enabled=' + B(TP.XRFN.Enabled()) + ', action Visible=' + B(TP.XRAV.Visible()) + ', action Enabled=' + B(TP.XRAN.Enabled()));
        Observer.Observe('next procedure', 'action Visible=' + B(TP.XPAV.Visible()) + ', action Enabled=' + B(TP.XPAN.Enabled()));
        Observer.Observe('next Visible+Editable control', 'Visible=' + B(TP.XGVE.Visible()) + ', Editable=' + B(TP.XGVE.Editable()));
        Observer.Expect('open global', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('open Rec field', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('open procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('open Visible+Editable control', 'Visible=false, Editable=false');
        Observer.Expect('a1 global', 'field Visible=true, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('a1 Rec field', 'field Visible=false, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('a1 procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('a1 Visible+Editable control', 'Visible=true, Editable=true');
        Observer.Expect('a2 global', 'field Visible=true, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('a2 Rec field', 'field Visible=false, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('a2 procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('a2 Visible+Editable control', 'Visible=true, Editable=true');
        Observer.Expect('next global', 'field Visible=true, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('next Rec field', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('next procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('next Visible+Editable control', 'Visible=true, Editable=true');
        Observer.Verify();
    end;

    [Test]
    procedure Reeval_ListExt_BetaThenAlpha()
    var
        TP: TestPage "LT PRV List";
        Observer: Codeunit "Probe Observer";
    begin
        Setup(0, 0, 0);
        TP.OpenEdit();
        Observer.Observe('open global', 'field Visible=' + B(TP.XGFV.Visible()) + ', field Editable=' + B(TP.XGFE.Editable()) + ', field Enabled=' + B(TP.XGFN.Enabled()) + ', action Visible=' + B(TP.XGAV.Visible()) + ', action Enabled=' + B(TP.XGAN.Enabled()));
        Observer.Observe('open Rec field', 'field Visible=' + B(TP.XRFV.Visible()) + ', field Editable=' + B(TP.XRFE.Editable()) + ', field Enabled=' + B(TP.XRFN.Enabled()) + ', action Visible=' + B(TP.XRAV.Visible()) + ', action Enabled=' + B(TP.XRAN.Enabled()));
        Observer.Observe('open procedure', 'action Visible=' + B(TP.XPAV.Visible()) + ', action Enabled=' + B(TP.XPAN.Enabled()));
        Observer.Observe('open Visible+Editable control', 'Visible=' + B(TP.XGVE.Visible()) + ', Editable=' + B(TP.XGVE.Editable()));
        TP.XSetUF.Invoke();
        Observer.Observe('a1 global', 'field Visible=' + B(TP.XGFV.Visible()) + ', field Editable=' + B(TP.XGFE.Editable()) + ', field Enabled=' + B(TP.XGFN.Enabled()) + ', action Visible=' + B(TP.XGAV.Visible()) + ', action Enabled=' + B(TP.XGAN.Enabled()));
        Observer.Observe('a1 Rec field', 'field Visible=' + B(TP.XRFV.Visible()) + ', field Editable=' + B(TP.XRFE.Editable()) + ', field Enabled=' + B(TP.XRFN.Enabled()) + ', action Visible=' + B(TP.XRAV.Visible()) + ', action Enabled=' + B(TP.XRAN.Enabled()));
        Observer.Observe('a1 procedure', 'action Visible=' + B(TP.XPAV.Visible()) + ', action Enabled=' + B(TP.XPAN.Enabled()));
        Observer.Observe('a1 Visible+Editable control', 'Visible=' + B(TP.XGVE.Visible()) + ', Editable=' + B(TP.XGVE.Editable()));
        TP.XSetAlphaUF.Invoke();
        Observer.Observe('a2 global', 'field Visible=' + B(TP.XGFV.Visible()) + ', field Editable=' + B(TP.XGFE.Editable()) + ', field Enabled=' + B(TP.XGFN.Enabled()) + ', action Visible=' + B(TP.XGAV.Visible()) + ', action Enabled=' + B(TP.XGAN.Enabled()));
        Observer.Observe('a2 Rec field', 'field Visible=' + B(TP.XRFV.Visible()) + ', field Editable=' + B(TP.XRFE.Editable()) + ', field Enabled=' + B(TP.XRFN.Enabled()) + ', action Visible=' + B(TP.XRAV.Visible()) + ', action Enabled=' + B(TP.XRAN.Enabled()));
        Observer.Observe('a2 procedure', 'action Visible=' + B(TP.XPAV.Visible()) + ', action Enabled=' + B(TP.XPAN.Enabled()));
        Observer.Observe('a2 Visible+Editable control', 'Visible=' + B(TP.XGVE.Visible()) + ', Editable=' + B(TP.XGVE.Editable()));
        TP.Next();
        Observer.Observe('next global', 'field Visible=' + B(TP.XGFV.Visible()) + ', field Editable=' + B(TP.XGFE.Editable()) + ', field Enabled=' + B(TP.XGFN.Enabled()) + ', action Visible=' + B(TP.XGAV.Visible()) + ', action Enabled=' + B(TP.XGAN.Enabled()));
        Observer.Observe('next Rec field', 'field Visible=' + B(TP.XRFV.Visible()) + ', field Editable=' + B(TP.XRFE.Editable()) + ', field Enabled=' + B(TP.XRFN.Enabled()) + ', action Visible=' + B(TP.XRAV.Visible()) + ', action Enabled=' + B(TP.XRAN.Enabled()));
        Observer.Observe('next procedure', 'action Visible=' + B(TP.XPAV.Visible()) + ', action Enabled=' + B(TP.XPAN.Enabled()));
        Observer.Observe('next Visible+Editable control', 'Visible=' + B(TP.XGVE.Visible()) + ', Editable=' + B(TP.XGVE.Editable()));
        Observer.Expect('open global', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('open Rec field', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('open procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('open Visible+Editable control', 'Visible=false, Editable=false');
        Observer.Expect('a1 global', 'field Visible=true, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('a1 Rec field', 'field Visible=false, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('a1 procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('a1 Visible+Editable control', 'Visible=true, Editable=true');
        Observer.Expect('a2 global', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('a2 Rec field', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('a2 procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('a2 Visible+Editable control', 'Visible=false, Editable=false');
        Observer.Expect('next global', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('next Rec field', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('next procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('next Visible+Editable control', 'Visible=false, Editable=false');
        Observer.Verify();
    end;

    [Test]
    procedure Reeval_ListExt_TrueAtOpenThenAlpha()
    var
        TP: TestPage "LT PRV List";
        Observer: Codeunit "Probe Observer";
    begin
        Setup(1, 1, 1);
        TP.OpenEdit();
        Observer.Observe('open global', 'field Visible=' + B(TP.XGFV.Visible()) + ', field Editable=' + B(TP.XGFE.Editable()) + ', field Enabled=' + B(TP.XGFN.Enabled()) + ', action Visible=' + B(TP.XGAV.Visible()) + ', action Enabled=' + B(TP.XGAN.Enabled()));
        Observer.Observe('open Rec field', 'field Visible=' + B(TP.XRFV.Visible()) + ', field Editable=' + B(TP.XRFE.Editable()) + ', field Enabled=' + B(TP.XRFN.Enabled()) + ', action Visible=' + B(TP.XRAV.Visible()) + ', action Enabled=' + B(TP.XRAN.Enabled()));
        Observer.Observe('open procedure', 'action Visible=' + B(TP.XPAV.Visible()) + ', action Enabled=' + B(TP.XPAN.Enabled()));
        Observer.Observe('open Visible+Editable control', 'Visible=' + B(TP.XGVE.Visible()) + ', Editable=' + B(TP.XGVE.Editable()));
        TP.XSetAlphaUF.Invoke();
        Observer.Observe('a1 global', 'field Visible=' + B(TP.XGFV.Visible()) + ', field Editable=' + B(TP.XGFE.Editable()) + ', field Enabled=' + B(TP.XGFN.Enabled()) + ', action Visible=' + B(TP.XGAV.Visible()) + ', action Enabled=' + B(TP.XGAN.Enabled()));
        Observer.Observe('a1 Rec field', 'field Visible=' + B(TP.XRFV.Visible()) + ', field Editable=' + B(TP.XRFE.Editable()) + ', field Enabled=' + B(TP.XRFN.Enabled()) + ', action Visible=' + B(TP.XRAV.Visible()) + ', action Enabled=' + B(TP.XRAN.Enabled()));
        Observer.Observe('a1 procedure', 'action Visible=' + B(TP.XPAV.Visible()) + ', action Enabled=' + B(TP.XPAN.Enabled()));
        Observer.Observe('a1 Visible+Editable control', 'Visible=' + B(TP.XGVE.Visible()) + ', Editable=' + B(TP.XGVE.Editable()));
        TP.Next();
        Observer.Observe('next global', 'field Visible=' + B(TP.XGFV.Visible()) + ', field Editable=' + B(TP.XGFE.Editable()) + ', field Enabled=' + B(TP.XGFN.Enabled()) + ', action Visible=' + B(TP.XGAV.Visible()) + ', action Enabled=' + B(TP.XGAN.Enabled()));
        Observer.Observe('next Rec field', 'field Visible=' + B(TP.XRFV.Visible()) + ', field Editable=' + B(TP.XRFE.Editable()) + ', field Enabled=' + B(TP.XRFN.Enabled()) + ', action Visible=' + B(TP.XRAV.Visible()) + ', action Enabled=' + B(TP.XRAN.Enabled()));
        Observer.Observe('next procedure', 'action Visible=' + B(TP.XPAV.Visible()) + ', action Enabled=' + B(TP.XPAN.Enabled()));
        Observer.Observe('next Visible+Editable control', 'Visible=' + B(TP.XGVE.Visible()) + ', Editable=' + B(TP.XGVE.Editable()));
        Observer.Expect('open global', 'field Visible=true, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('open Rec field', 'field Visible=false, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('open procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('open Visible+Editable control', 'Visible=true, Editable=true');
        Observer.Expect('a1 global', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('a1 Rec field', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('a1 procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('a1 Visible+Editable control', 'Visible=false, Editable=false');
        Observer.Expect('next global', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('next Rec field', 'field Visible=false, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('next procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('next Visible+Editable control', 'Visible=false, Editable=false');
        Observer.Verify();
    end;

    [Test]
    procedure Reeval_ListExt_RowMoveOnly()
    var
        TP: TestPage "LT PRV List";
        Observer: Codeunit "Probe Observer";
    begin
        Setup(0, 0, 1);
        TP.OpenEdit();
        Observer.Observe('open global', 'field Visible=' + B(TP.XGFV.Visible()) + ', field Editable=' + B(TP.XGFE.Editable()) + ', field Enabled=' + B(TP.XGFN.Enabled()) + ', action Visible=' + B(TP.XGAV.Visible()) + ', action Enabled=' + B(TP.XGAN.Enabled()));
        Observer.Observe('open Rec field', 'field Visible=' + B(TP.XRFV.Visible()) + ', field Editable=' + B(TP.XRFE.Editable()) + ', field Enabled=' + B(TP.XRFN.Enabled()) + ', action Visible=' + B(TP.XRAV.Visible()) + ', action Enabled=' + B(TP.XRAN.Enabled()));
        Observer.Observe('open procedure', 'action Visible=' + B(TP.XPAV.Visible()) + ', action Enabled=' + B(TP.XPAN.Enabled()));
        Observer.Observe('open Visible+Editable control', 'Visible=' + B(TP.XGVE.Visible()) + ', Editable=' + B(TP.XGVE.Editable()));
        TP.Next();
        Observer.Observe('next global', 'field Visible=' + B(TP.XGFV.Visible()) + ', field Editable=' + B(TP.XGFE.Editable()) + ', field Enabled=' + B(TP.XGFN.Enabled()) + ', action Visible=' + B(TP.XGAV.Visible()) + ', action Enabled=' + B(TP.XGAN.Enabled()));
        Observer.Observe('next Rec field', 'field Visible=' + B(TP.XRFV.Visible()) + ', field Editable=' + B(TP.XRFE.Editable()) + ', field Enabled=' + B(TP.XRFN.Enabled()) + ', action Visible=' + B(TP.XRAV.Visible()) + ', action Enabled=' + B(TP.XRAN.Enabled()));
        Observer.Observe('next procedure', 'action Visible=' + B(TP.XPAV.Visible()) + ', action Enabled=' + B(TP.XPAN.Enabled()));
        Observer.Observe('next Visible+Editable control', 'Visible=' + B(TP.XGVE.Visible()) + ', Editable=' + B(TP.XGVE.Editable()));
        Observer.Expect('open global', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('open Rec field', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('open procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('open Visible+Editable control', 'Visible=false, Editable=false');
        Observer.Expect('next global', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('next Rec field', 'field Visible=false, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('next procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('next Visible+Editable control', 'Visible=false, Editable=false');
        Observer.Verify();
    end;

    [Test]
    procedure Reeval_CardBase_UpdateFalse()
    var
        TP: TestPage "LT PRV Card";
        Observer: Codeunit "Probe Observer";
    begin
        Setup(0, 0, 0);
        TP.OpenEdit();
        Observer.Observe('open global', 'field Visible=' + B(TP.BGFV.Visible()) + ', field Editable=' + B(TP.BGFE.Editable()) + ', field Enabled=' + B(TP.BGFN.Enabled()) + ', action Visible=' + B(TP.BGAV.Visible()) + ', action Enabled=' + B(TP.BGAN.Enabled()));
        Observer.Observe('open Rec field', 'field Visible=' + B(TP.BRFV.Visible()) + ', field Editable=' + B(TP.BRFE.Editable()) + ', field Enabled=' + B(TP.BRFN.Enabled()) + ', action Visible=' + B(TP.BRAV.Visible()) + ', action Enabled=' + B(TP.BRAN.Enabled()));
        Observer.Observe('open procedure', 'action Visible=' + B(TP.BPAV.Visible()) + ', action Enabled=' + B(TP.BPAN.Enabled()));
        TP.BSetUF.Invoke();
        Observer.Observe('a1 global', 'field Visible=' + B(TP.BGFV.Visible()) + ', field Editable=' + B(TP.BGFE.Editable()) + ', field Enabled=' + B(TP.BGFN.Enabled()) + ', action Visible=' + B(TP.BGAV.Visible()) + ', action Enabled=' + B(TP.BGAN.Enabled()));
        Observer.Observe('a1 Rec field', 'field Visible=' + B(TP.BRFV.Visible()) + ', field Editable=' + B(TP.BRFE.Editable()) + ', field Enabled=' + B(TP.BRFN.Enabled()) + ', action Visible=' + B(TP.BRAV.Visible()) + ', action Enabled=' + B(TP.BRAN.Enabled()));
        Observer.Observe('a1 procedure', 'action Visible=' + B(TP.BPAV.Visible()) + ', action Enabled=' + B(TP.BPAN.Enabled()));
        TP.Next();
        Observer.Observe('next global', 'field Visible=' + B(TP.BGFV.Visible()) + ', field Editable=' + B(TP.BGFE.Editable()) + ', field Enabled=' + B(TP.BGFN.Enabled()) + ', action Visible=' + B(TP.BGAV.Visible()) + ', action Enabled=' + B(TP.BGAN.Enabled()));
        Observer.Observe('next Rec field', 'field Visible=' + B(TP.BRFV.Visible()) + ', field Editable=' + B(TP.BRFE.Editable()) + ', field Enabled=' + B(TP.BRFN.Enabled()) + ', action Visible=' + B(TP.BRAV.Visible()) + ', action Enabled=' + B(TP.BRAN.Enabled()));
        Observer.Observe('next procedure', 'action Visible=' + B(TP.BPAV.Visible()) + ', action Enabled=' + B(TP.BPAN.Enabled()));
        Observer.Expect('open global', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('open Rec field', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('open procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('a1 global', 'field Visible=false, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('a1 Rec field', 'field Visible=false, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('a1 procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('next global', 'field Visible=false, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('next Rec field', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('next procedure', 'action Visible=false, action Enabled=false');
        Observer.Verify();
    end;

    [Test]
    procedure Reeval_CardBase_UpdateTrue()
    var
        TP: TestPage "LT PRV Card";
        Observer: Codeunit "Probe Observer";
    begin
        Setup(0, 0, 0);
        TP.OpenEdit();
        Observer.Observe('open global', 'field Visible=' + B(TP.BGFV.Visible()) + ', field Editable=' + B(TP.BGFE.Editable()) + ', field Enabled=' + B(TP.BGFN.Enabled()) + ', action Visible=' + B(TP.BGAV.Visible()) + ', action Enabled=' + B(TP.BGAN.Enabled()));
        Observer.Observe('open Rec field', 'field Visible=' + B(TP.BRFV.Visible()) + ', field Editable=' + B(TP.BRFE.Editable()) + ', field Enabled=' + B(TP.BRFN.Enabled()) + ', action Visible=' + B(TP.BRAV.Visible()) + ', action Enabled=' + B(TP.BRAN.Enabled()));
        Observer.Observe('open procedure', 'action Visible=' + B(TP.BPAV.Visible()) + ', action Enabled=' + B(TP.BPAN.Enabled()));
        TP.BSetUT.Invoke();
        Observer.Observe('a1 global', 'field Visible=' + B(TP.BGFV.Visible()) + ', field Editable=' + B(TP.BGFE.Editable()) + ', field Enabled=' + B(TP.BGFN.Enabled()) + ', action Visible=' + B(TP.BGAV.Visible()) + ', action Enabled=' + B(TP.BGAN.Enabled()));
        Observer.Observe('a1 Rec field', 'field Visible=' + B(TP.BRFV.Visible()) + ', field Editable=' + B(TP.BRFE.Editable()) + ', field Enabled=' + B(TP.BRFN.Enabled()) + ', action Visible=' + B(TP.BRAV.Visible()) + ', action Enabled=' + B(TP.BRAN.Enabled()));
        Observer.Observe('a1 procedure', 'action Visible=' + B(TP.BPAV.Visible()) + ', action Enabled=' + B(TP.BPAN.Enabled()));
        TP.Next();
        Observer.Observe('next global', 'field Visible=' + B(TP.BGFV.Visible()) + ', field Editable=' + B(TP.BGFE.Editable()) + ', field Enabled=' + B(TP.BGFN.Enabled()) + ', action Visible=' + B(TP.BGAV.Visible()) + ', action Enabled=' + B(TP.BGAN.Enabled()));
        Observer.Observe('next Rec field', 'field Visible=' + B(TP.BRFV.Visible()) + ', field Editable=' + B(TP.BRFE.Editable()) + ', field Enabled=' + B(TP.BRFN.Enabled()) + ', action Visible=' + B(TP.BRAV.Visible()) + ', action Enabled=' + B(TP.BRAN.Enabled()));
        Observer.Observe('next procedure', 'action Visible=' + B(TP.BPAV.Visible()) + ', action Enabled=' + B(TP.BPAN.Enabled()));
        Observer.Expect('open global', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('open Rec field', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('open procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('a1 global', 'field Visible=false, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('a1 Rec field', 'field Visible=false, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('a1 procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('next global', 'field Visible=false, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('next Rec field', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('next procedure', 'action Visible=false, action Enabled=false');
        Observer.Verify();
    end;

    [Test]
    procedure Reeval_CardBase_NoUpdate()
    var
        TP: TestPage "LT PRV Card";
        Observer: Codeunit "Probe Observer";
    begin
        Setup(0, 0, 0);
        TP.OpenEdit();
        Observer.Observe('open global', 'field Visible=' + B(TP.BGFV.Visible()) + ', field Editable=' + B(TP.BGFE.Editable()) + ', field Enabled=' + B(TP.BGFN.Enabled()) + ', action Visible=' + B(TP.BGAV.Visible()) + ', action Enabled=' + B(TP.BGAN.Enabled()));
        Observer.Observe('open Rec field', 'field Visible=' + B(TP.BRFV.Visible()) + ', field Editable=' + B(TP.BRFE.Editable()) + ', field Enabled=' + B(TP.BRFN.Enabled()) + ', action Visible=' + B(TP.BRAV.Visible()) + ', action Enabled=' + B(TP.BRAN.Enabled()));
        Observer.Observe('open procedure', 'action Visible=' + B(TP.BPAV.Visible()) + ', action Enabled=' + B(TP.BPAN.Enabled()));
        TP.BSetNU.Invoke();
        Observer.Observe('a1 global', 'field Visible=' + B(TP.BGFV.Visible()) + ', field Editable=' + B(TP.BGFE.Editable()) + ', field Enabled=' + B(TP.BGFN.Enabled()) + ', action Visible=' + B(TP.BGAV.Visible()) + ', action Enabled=' + B(TP.BGAN.Enabled()));
        Observer.Observe('a1 Rec field', 'field Visible=' + B(TP.BRFV.Visible()) + ', field Editable=' + B(TP.BRFE.Editable()) + ', field Enabled=' + B(TP.BRFN.Enabled()) + ', action Visible=' + B(TP.BRAV.Visible()) + ', action Enabled=' + B(TP.BRAN.Enabled()));
        Observer.Observe('a1 procedure', 'action Visible=' + B(TP.BPAV.Visible()) + ', action Enabled=' + B(TP.BPAN.Enabled()));
        TP.Next();
        Observer.Observe('next global', 'field Visible=' + B(TP.BGFV.Visible()) + ', field Editable=' + B(TP.BGFE.Editable()) + ', field Enabled=' + B(TP.BGFN.Enabled()) + ', action Visible=' + B(TP.BGAV.Visible()) + ', action Enabled=' + B(TP.BGAN.Enabled()));
        Observer.Observe('next Rec field', 'field Visible=' + B(TP.BRFV.Visible()) + ', field Editable=' + B(TP.BRFE.Editable()) + ', field Enabled=' + B(TP.BRFN.Enabled()) + ', action Visible=' + B(TP.BRAV.Visible()) + ', action Enabled=' + B(TP.BRAN.Enabled()));
        Observer.Observe('next procedure', 'action Visible=' + B(TP.BPAV.Visible()) + ', action Enabled=' + B(TP.BPAN.Enabled()));
        Observer.Expect('open global', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('open Rec field', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('open procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('a1 global', 'field Visible=false, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('a1 Rec field', 'field Visible=false, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('a1 procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('next global', 'field Visible=false, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('next Rec field', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('next procedure', 'action Visible=false, action Enabled=false');
        Observer.Verify();
    end;

    [Test]
    procedure Reeval_CardBase_UpdateFalseTwice()
    var
        TP: TestPage "LT PRV Card";
        Observer: Codeunit "Probe Observer";
    begin
        Setup(0, 0, 0);
        TP.OpenEdit();
        Observer.Observe('open global', 'field Visible=' + B(TP.BGFV.Visible()) + ', field Editable=' + B(TP.BGFE.Editable()) + ', field Enabled=' + B(TP.BGFN.Enabled()) + ', action Visible=' + B(TP.BGAV.Visible()) + ', action Enabled=' + B(TP.BGAN.Enabled()));
        Observer.Observe('open Rec field', 'field Visible=' + B(TP.BRFV.Visible()) + ', field Editable=' + B(TP.BRFE.Editable()) + ', field Enabled=' + B(TP.BRFN.Enabled()) + ', action Visible=' + B(TP.BRAV.Visible()) + ', action Enabled=' + B(TP.BRAN.Enabled()));
        Observer.Observe('open procedure', 'action Visible=' + B(TP.BPAV.Visible()) + ', action Enabled=' + B(TP.BPAN.Enabled()));
        TP.BSetUF.Invoke();
        Observer.Observe('a1 global', 'field Visible=' + B(TP.BGFV.Visible()) + ', field Editable=' + B(TP.BGFE.Editable()) + ', field Enabled=' + B(TP.BGFN.Enabled()) + ', action Visible=' + B(TP.BGAV.Visible()) + ', action Enabled=' + B(TP.BGAN.Enabled()));
        Observer.Observe('a1 Rec field', 'field Visible=' + B(TP.BRFV.Visible()) + ', field Editable=' + B(TP.BRFE.Editable()) + ', field Enabled=' + B(TP.BRFN.Enabled()) + ', action Visible=' + B(TP.BRAV.Visible()) + ', action Enabled=' + B(TP.BRAN.Enabled()));
        Observer.Observe('a1 procedure', 'action Visible=' + B(TP.BPAV.Visible()) + ', action Enabled=' + B(TP.BPAN.Enabled()));
        TP.BSetUF.Invoke();
        Observer.Observe('a2 global', 'field Visible=' + B(TP.BGFV.Visible()) + ', field Editable=' + B(TP.BGFE.Editable()) + ', field Enabled=' + B(TP.BGFN.Enabled()) + ', action Visible=' + B(TP.BGAV.Visible()) + ', action Enabled=' + B(TP.BGAN.Enabled()));
        Observer.Observe('a2 Rec field', 'field Visible=' + B(TP.BRFV.Visible()) + ', field Editable=' + B(TP.BRFE.Editable()) + ', field Enabled=' + B(TP.BRFN.Enabled()) + ', action Visible=' + B(TP.BRAV.Visible()) + ', action Enabled=' + B(TP.BRAN.Enabled()));
        Observer.Observe('a2 procedure', 'action Visible=' + B(TP.BPAV.Visible()) + ', action Enabled=' + B(TP.BPAN.Enabled()));
        TP.Next();
        Observer.Observe('next global', 'field Visible=' + B(TP.BGFV.Visible()) + ', field Editable=' + B(TP.BGFE.Editable()) + ', field Enabled=' + B(TP.BGFN.Enabled()) + ', action Visible=' + B(TP.BGAV.Visible()) + ', action Enabled=' + B(TP.BGAN.Enabled()));
        Observer.Observe('next Rec field', 'field Visible=' + B(TP.BRFV.Visible()) + ', field Editable=' + B(TP.BRFE.Editable()) + ', field Enabled=' + B(TP.BRFN.Enabled()) + ', action Visible=' + B(TP.BRAV.Visible()) + ', action Enabled=' + B(TP.BRAN.Enabled()));
        Observer.Observe('next procedure', 'action Visible=' + B(TP.BPAV.Visible()) + ', action Enabled=' + B(TP.BPAN.Enabled()));
        Observer.Expect('open global', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('open Rec field', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('open procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('a1 global', 'field Visible=false, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('a1 Rec field', 'field Visible=false, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('a1 procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('a2 global', 'field Visible=false, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('a2 Rec field', 'field Visible=false, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('a2 procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('next global', 'field Visible=false, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('next Rec field', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('next procedure', 'action Visible=false, action Enabled=false');
        Observer.Verify();
    end;

    [Test]
    procedure Reeval_CardBase_BetaThenAlpha()
    var
        TP: TestPage "LT PRV Card";
        Observer: Codeunit "Probe Observer";
    begin
        Setup(0, 0, 0);
        TP.OpenEdit();
        Observer.Observe('open global', 'field Visible=' + B(TP.BGFV.Visible()) + ', field Editable=' + B(TP.BGFE.Editable()) + ', field Enabled=' + B(TP.BGFN.Enabled()) + ', action Visible=' + B(TP.BGAV.Visible()) + ', action Enabled=' + B(TP.BGAN.Enabled()));
        Observer.Observe('open Rec field', 'field Visible=' + B(TP.BRFV.Visible()) + ', field Editable=' + B(TP.BRFE.Editable()) + ', field Enabled=' + B(TP.BRFN.Enabled()) + ', action Visible=' + B(TP.BRAV.Visible()) + ', action Enabled=' + B(TP.BRAN.Enabled()));
        Observer.Observe('open procedure', 'action Visible=' + B(TP.BPAV.Visible()) + ', action Enabled=' + B(TP.BPAN.Enabled()));
        TP.BSetUF.Invoke();
        Observer.Observe('a1 global', 'field Visible=' + B(TP.BGFV.Visible()) + ', field Editable=' + B(TP.BGFE.Editable()) + ', field Enabled=' + B(TP.BGFN.Enabled()) + ', action Visible=' + B(TP.BGAV.Visible()) + ', action Enabled=' + B(TP.BGAN.Enabled()));
        Observer.Observe('a1 Rec field', 'field Visible=' + B(TP.BRFV.Visible()) + ', field Editable=' + B(TP.BRFE.Editable()) + ', field Enabled=' + B(TP.BRFN.Enabled()) + ', action Visible=' + B(TP.BRAV.Visible()) + ', action Enabled=' + B(TP.BRAN.Enabled()));
        Observer.Observe('a1 procedure', 'action Visible=' + B(TP.BPAV.Visible()) + ', action Enabled=' + B(TP.BPAN.Enabled()));
        TP.BSetAlphaUF.Invoke();
        Observer.Observe('a2 global', 'field Visible=' + B(TP.BGFV.Visible()) + ', field Editable=' + B(TP.BGFE.Editable()) + ', field Enabled=' + B(TP.BGFN.Enabled()) + ', action Visible=' + B(TP.BGAV.Visible()) + ', action Enabled=' + B(TP.BGAN.Enabled()));
        Observer.Observe('a2 Rec field', 'field Visible=' + B(TP.BRFV.Visible()) + ', field Editable=' + B(TP.BRFE.Editable()) + ', field Enabled=' + B(TP.BRFN.Enabled()) + ', action Visible=' + B(TP.BRAV.Visible()) + ', action Enabled=' + B(TP.BRAN.Enabled()));
        Observer.Observe('a2 procedure', 'action Visible=' + B(TP.BPAV.Visible()) + ', action Enabled=' + B(TP.BPAN.Enabled()));
        TP.Next();
        Observer.Observe('next global', 'field Visible=' + B(TP.BGFV.Visible()) + ', field Editable=' + B(TP.BGFE.Editable()) + ', field Enabled=' + B(TP.BGFN.Enabled()) + ', action Visible=' + B(TP.BGAV.Visible()) + ', action Enabled=' + B(TP.BGAN.Enabled()));
        Observer.Observe('next Rec field', 'field Visible=' + B(TP.BRFV.Visible()) + ', field Editable=' + B(TP.BRFE.Editable()) + ', field Enabled=' + B(TP.BRFN.Enabled()) + ', action Visible=' + B(TP.BRAV.Visible()) + ', action Enabled=' + B(TP.BRAN.Enabled()));
        Observer.Observe('next procedure', 'action Visible=' + B(TP.BPAV.Visible()) + ', action Enabled=' + B(TP.BPAN.Enabled()));
        Observer.Expect('open global', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('open Rec field', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('open procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('a1 global', 'field Visible=false, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('a1 Rec field', 'field Visible=false, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('a1 procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('a2 global', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('a2 Rec field', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('a2 procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('next global', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('next Rec field', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('next procedure', 'action Visible=false, action Enabled=false');
        Observer.Verify();
    end;

    [Test]
    procedure Reeval_CardBase_TrueAtOpenThenAlpha()
    var
        TP: TestPage "LT PRV Card";
        Observer: Codeunit "Probe Observer";
    begin
        Setup(1, 1, 1);
        TP.OpenEdit();
        Observer.Observe('open global', 'field Visible=' + B(TP.BGFV.Visible()) + ', field Editable=' + B(TP.BGFE.Editable()) + ', field Enabled=' + B(TP.BGFN.Enabled()) + ', action Visible=' + B(TP.BGAV.Visible()) + ', action Enabled=' + B(TP.BGAN.Enabled()));
        Observer.Observe('open Rec field', 'field Visible=' + B(TP.BRFV.Visible()) + ', field Editable=' + B(TP.BRFE.Editable()) + ', field Enabled=' + B(TP.BRFN.Enabled()) + ', action Visible=' + B(TP.BRAV.Visible()) + ', action Enabled=' + B(TP.BRAN.Enabled()));
        Observer.Observe('open procedure', 'action Visible=' + B(TP.BPAV.Visible()) + ', action Enabled=' + B(TP.BPAN.Enabled()));
        TP.BSetAlphaUF.Invoke();
        Observer.Observe('a1 global', 'field Visible=' + B(TP.BGFV.Visible()) + ', field Editable=' + B(TP.BGFE.Editable()) + ', field Enabled=' + B(TP.BGFN.Enabled()) + ', action Visible=' + B(TP.BGAV.Visible()) + ', action Enabled=' + B(TP.BGAN.Enabled()));
        Observer.Observe('a1 Rec field', 'field Visible=' + B(TP.BRFV.Visible()) + ', field Editable=' + B(TP.BRFE.Editable()) + ', field Enabled=' + B(TP.BRFN.Enabled()) + ', action Visible=' + B(TP.BRAV.Visible()) + ', action Enabled=' + B(TP.BRAN.Enabled()));
        Observer.Observe('a1 procedure', 'action Visible=' + B(TP.BPAV.Visible()) + ', action Enabled=' + B(TP.BPAN.Enabled()));
        TP.Next();
        Observer.Observe('next global', 'field Visible=' + B(TP.BGFV.Visible()) + ', field Editable=' + B(TP.BGFE.Editable()) + ', field Enabled=' + B(TP.BGFN.Enabled()) + ', action Visible=' + B(TP.BGAV.Visible()) + ', action Enabled=' + B(TP.BGAN.Enabled()));
        Observer.Observe('next Rec field', 'field Visible=' + B(TP.BRFV.Visible()) + ', field Editable=' + B(TP.BRFE.Editable()) + ', field Enabled=' + B(TP.BRFN.Enabled()) + ', action Visible=' + B(TP.BRAV.Visible()) + ', action Enabled=' + B(TP.BRAN.Enabled()));
        Observer.Observe('next procedure', 'action Visible=' + B(TP.BPAV.Visible()) + ', action Enabled=' + B(TP.BPAN.Enabled()));
        Observer.Expect('open global', 'field Visible=true, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('open Rec field', 'field Visible=false, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('open procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('a1 global', 'field Visible=true, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('a1 Rec field', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('a1 procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('next global', 'field Visible=true, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('next Rec field', 'field Visible=false, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('next procedure', 'action Visible=false, action Enabled=false');
        Observer.Verify();
    end;

    [Test]
    procedure Reeval_CardBase_RowMoveOnly()
    var
        TP: TestPage "LT PRV Card";
        Observer: Codeunit "Probe Observer";
    begin
        Setup(0, 0, 1);
        TP.OpenEdit();
        Observer.Observe('open global', 'field Visible=' + B(TP.BGFV.Visible()) + ', field Editable=' + B(TP.BGFE.Editable()) + ', field Enabled=' + B(TP.BGFN.Enabled()) + ', action Visible=' + B(TP.BGAV.Visible()) + ', action Enabled=' + B(TP.BGAN.Enabled()));
        Observer.Observe('open Rec field', 'field Visible=' + B(TP.BRFV.Visible()) + ', field Editable=' + B(TP.BRFE.Editable()) + ', field Enabled=' + B(TP.BRFN.Enabled()) + ', action Visible=' + B(TP.BRAV.Visible()) + ', action Enabled=' + B(TP.BRAN.Enabled()));
        Observer.Observe('open procedure', 'action Visible=' + B(TP.BPAV.Visible()) + ', action Enabled=' + B(TP.BPAN.Enabled()));
        TP.Next();
        Observer.Observe('next global', 'field Visible=' + B(TP.BGFV.Visible()) + ', field Editable=' + B(TP.BGFE.Editable()) + ', field Enabled=' + B(TP.BGFN.Enabled()) + ', action Visible=' + B(TP.BGAV.Visible()) + ', action Enabled=' + B(TP.BGAN.Enabled()));
        Observer.Observe('next Rec field', 'field Visible=' + B(TP.BRFV.Visible()) + ', field Editable=' + B(TP.BRFE.Editable()) + ', field Enabled=' + B(TP.BRFN.Enabled()) + ', action Visible=' + B(TP.BRAV.Visible()) + ', action Enabled=' + B(TP.BRAN.Enabled()));
        Observer.Observe('next procedure', 'action Visible=' + B(TP.BPAV.Visible()) + ', action Enabled=' + B(TP.BPAN.Enabled()));
        Observer.Expect('open global', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('open Rec field', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('open procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('next global', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('next Rec field', 'field Visible=false, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('next procedure', 'action Visible=false, action Enabled=false');
        Observer.Verify();
    end;

    [Test]
    procedure Reeval_CardExt_UpdateFalse()
    var
        TP: TestPage "LT PRV Card";
        Observer: Codeunit "Probe Observer";
    begin
        Setup(0, 0, 0);
        TP.OpenEdit();
        Observer.Observe('open global', 'field Visible=' + B(TP.XGFV.Visible()) + ', field Editable=' + B(TP.XGFE.Editable()) + ', field Enabled=' + B(TP.XGFN.Enabled()) + ', action Visible=' + B(TP.XGAV.Visible()) + ', action Enabled=' + B(TP.XGAN.Enabled()));
        Observer.Observe('open Rec field', 'field Visible=' + B(TP.XRFV.Visible()) + ', field Editable=' + B(TP.XRFE.Editable()) + ', field Enabled=' + B(TP.XRFN.Enabled()) + ', action Visible=' + B(TP.XRAV.Visible()) + ', action Enabled=' + B(TP.XRAN.Enabled()));
        Observer.Observe('open procedure', 'action Visible=' + B(TP.XPAV.Visible()) + ', action Enabled=' + B(TP.XPAN.Enabled()));
        Observer.Observe('open Visible+Editable control', 'Visible=' + B(TP.XGVE.Visible()) + ', Editable=' + B(TP.XGVE.Editable()));
        TP.XSetUF.Invoke();
        Observer.Observe('a1 global', 'field Visible=' + B(TP.XGFV.Visible()) + ', field Editable=' + B(TP.XGFE.Editable()) + ', field Enabled=' + B(TP.XGFN.Enabled()) + ', action Visible=' + B(TP.XGAV.Visible()) + ', action Enabled=' + B(TP.XGAN.Enabled()));
        Observer.Observe('a1 Rec field', 'field Visible=' + B(TP.XRFV.Visible()) + ', field Editable=' + B(TP.XRFE.Editable()) + ', field Enabled=' + B(TP.XRFN.Enabled()) + ', action Visible=' + B(TP.XRAV.Visible()) + ', action Enabled=' + B(TP.XRAN.Enabled()));
        Observer.Observe('a1 procedure', 'action Visible=' + B(TP.XPAV.Visible()) + ', action Enabled=' + B(TP.XPAN.Enabled()));
        Observer.Observe('a1 Visible+Editable control', 'Visible=' + B(TP.XGVE.Visible()) + ', Editable=' + B(TP.XGVE.Editable()));
        TP.Next();
        Observer.Observe('next global', 'field Visible=' + B(TP.XGFV.Visible()) + ', field Editable=' + B(TP.XGFE.Editable()) + ', field Enabled=' + B(TP.XGFN.Enabled()) + ', action Visible=' + B(TP.XGAV.Visible()) + ', action Enabled=' + B(TP.XGAN.Enabled()));
        Observer.Observe('next Rec field', 'field Visible=' + B(TP.XRFV.Visible()) + ', field Editable=' + B(TP.XRFE.Editable()) + ', field Enabled=' + B(TP.XRFN.Enabled()) + ', action Visible=' + B(TP.XRAV.Visible()) + ', action Enabled=' + B(TP.XRAN.Enabled()));
        Observer.Observe('next procedure', 'action Visible=' + B(TP.XPAV.Visible()) + ', action Enabled=' + B(TP.XPAN.Enabled()));
        Observer.Observe('next Visible+Editable control', 'Visible=' + B(TP.XGVE.Visible()) + ', Editable=' + B(TP.XGVE.Editable()));
        Observer.Expect('open global', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('open Rec field', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('open procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('open Visible+Editable control', 'Visible=false, Editable=false');
        Observer.Expect('a1 global', 'field Visible=false, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('a1 Rec field', 'field Visible=false, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('a1 procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('a1 Visible+Editable control', 'Visible=false, Editable=true');
        Observer.Expect('next global', 'field Visible=false, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('next Rec field', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('next procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('next Visible+Editable control', 'Visible=false, Editable=true');
        Observer.Verify();
    end;

    [Test]
    procedure Reeval_CardExt_UpdateTrue()
    var
        TP: TestPage "LT PRV Card";
        Observer: Codeunit "Probe Observer";
    begin
        Setup(0, 0, 0);
        TP.OpenEdit();
        Observer.Observe('open global', 'field Visible=' + B(TP.XGFV.Visible()) + ', field Editable=' + B(TP.XGFE.Editable()) + ', field Enabled=' + B(TP.XGFN.Enabled()) + ', action Visible=' + B(TP.XGAV.Visible()) + ', action Enabled=' + B(TP.XGAN.Enabled()));
        Observer.Observe('open Rec field', 'field Visible=' + B(TP.XRFV.Visible()) + ', field Editable=' + B(TP.XRFE.Editable()) + ', field Enabled=' + B(TP.XRFN.Enabled()) + ', action Visible=' + B(TP.XRAV.Visible()) + ', action Enabled=' + B(TP.XRAN.Enabled()));
        Observer.Observe('open procedure', 'action Visible=' + B(TP.XPAV.Visible()) + ', action Enabled=' + B(TP.XPAN.Enabled()));
        Observer.Observe('open Visible+Editable control', 'Visible=' + B(TP.XGVE.Visible()) + ', Editable=' + B(TP.XGVE.Editable()));
        TP.XSetUT.Invoke();
        Observer.Observe('a1 global', 'field Visible=' + B(TP.XGFV.Visible()) + ', field Editable=' + B(TP.XGFE.Editable()) + ', field Enabled=' + B(TP.XGFN.Enabled()) + ', action Visible=' + B(TP.XGAV.Visible()) + ', action Enabled=' + B(TP.XGAN.Enabled()));
        Observer.Observe('a1 Rec field', 'field Visible=' + B(TP.XRFV.Visible()) + ', field Editable=' + B(TP.XRFE.Editable()) + ', field Enabled=' + B(TP.XRFN.Enabled()) + ', action Visible=' + B(TP.XRAV.Visible()) + ', action Enabled=' + B(TP.XRAN.Enabled()));
        Observer.Observe('a1 procedure', 'action Visible=' + B(TP.XPAV.Visible()) + ', action Enabled=' + B(TP.XPAN.Enabled()));
        Observer.Observe('a1 Visible+Editable control', 'Visible=' + B(TP.XGVE.Visible()) + ', Editable=' + B(TP.XGVE.Editable()));
        TP.Next();
        Observer.Observe('next global', 'field Visible=' + B(TP.XGFV.Visible()) + ', field Editable=' + B(TP.XGFE.Editable()) + ', field Enabled=' + B(TP.XGFN.Enabled()) + ', action Visible=' + B(TP.XGAV.Visible()) + ', action Enabled=' + B(TP.XGAN.Enabled()));
        Observer.Observe('next Rec field', 'field Visible=' + B(TP.XRFV.Visible()) + ', field Editable=' + B(TP.XRFE.Editable()) + ', field Enabled=' + B(TP.XRFN.Enabled()) + ', action Visible=' + B(TP.XRAV.Visible()) + ', action Enabled=' + B(TP.XRAN.Enabled()));
        Observer.Observe('next procedure', 'action Visible=' + B(TP.XPAV.Visible()) + ', action Enabled=' + B(TP.XPAN.Enabled()));
        Observer.Observe('next Visible+Editable control', 'Visible=' + B(TP.XGVE.Visible()) + ', Editable=' + B(TP.XGVE.Editable()));
        Observer.Expect('open global', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('open Rec field', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('open procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('open Visible+Editable control', 'Visible=false, Editable=false');
        Observer.Expect('a1 global', 'field Visible=false, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('a1 Rec field', 'field Visible=false, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('a1 procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('a1 Visible+Editable control', 'Visible=false, Editable=true');
        Observer.Expect('next global', 'field Visible=false, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('next Rec field', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('next procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('next Visible+Editable control', 'Visible=false, Editable=true');
        Observer.Verify();
    end;

    [Test]
    procedure Reeval_CardExt_NoUpdate()
    var
        TP: TestPage "LT PRV Card";
        Observer: Codeunit "Probe Observer";
    begin
        Setup(0, 0, 0);
        TP.OpenEdit();
        Observer.Observe('open global', 'field Visible=' + B(TP.XGFV.Visible()) + ', field Editable=' + B(TP.XGFE.Editable()) + ', field Enabled=' + B(TP.XGFN.Enabled()) + ', action Visible=' + B(TP.XGAV.Visible()) + ', action Enabled=' + B(TP.XGAN.Enabled()));
        Observer.Observe('open Rec field', 'field Visible=' + B(TP.XRFV.Visible()) + ', field Editable=' + B(TP.XRFE.Editable()) + ', field Enabled=' + B(TP.XRFN.Enabled()) + ', action Visible=' + B(TP.XRAV.Visible()) + ', action Enabled=' + B(TP.XRAN.Enabled()));
        Observer.Observe('open procedure', 'action Visible=' + B(TP.XPAV.Visible()) + ', action Enabled=' + B(TP.XPAN.Enabled()));
        Observer.Observe('open Visible+Editable control', 'Visible=' + B(TP.XGVE.Visible()) + ', Editable=' + B(TP.XGVE.Editable()));
        TP.XSetNU.Invoke();
        Observer.Observe('a1 global', 'field Visible=' + B(TP.XGFV.Visible()) + ', field Editable=' + B(TP.XGFE.Editable()) + ', field Enabled=' + B(TP.XGFN.Enabled()) + ', action Visible=' + B(TP.XGAV.Visible()) + ', action Enabled=' + B(TP.XGAN.Enabled()));
        Observer.Observe('a1 Rec field', 'field Visible=' + B(TP.XRFV.Visible()) + ', field Editable=' + B(TP.XRFE.Editable()) + ', field Enabled=' + B(TP.XRFN.Enabled()) + ', action Visible=' + B(TP.XRAV.Visible()) + ', action Enabled=' + B(TP.XRAN.Enabled()));
        Observer.Observe('a1 procedure', 'action Visible=' + B(TP.XPAV.Visible()) + ', action Enabled=' + B(TP.XPAN.Enabled()));
        Observer.Observe('a1 Visible+Editable control', 'Visible=' + B(TP.XGVE.Visible()) + ', Editable=' + B(TP.XGVE.Editable()));
        TP.Next();
        Observer.Observe('next global', 'field Visible=' + B(TP.XGFV.Visible()) + ', field Editable=' + B(TP.XGFE.Editable()) + ', field Enabled=' + B(TP.XGFN.Enabled()) + ', action Visible=' + B(TP.XGAV.Visible()) + ', action Enabled=' + B(TP.XGAN.Enabled()));
        Observer.Observe('next Rec field', 'field Visible=' + B(TP.XRFV.Visible()) + ', field Editable=' + B(TP.XRFE.Editable()) + ', field Enabled=' + B(TP.XRFN.Enabled()) + ', action Visible=' + B(TP.XRAV.Visible()) + ', action Enabled=' + B(TP.XRAN.Enabled()));
        Observer.Observe('next procedure', 'action Visible=' + B(TP.XPAV.Visible()) + ', action Enabled=' + B(TP.XPAN.Enabled()));
        Observer.Observe('next Visible+Editable control', 'Visible=' + B(TP.XGVE.Visible()) + ', Editable=' + B(TP.XGVE.Editable()));
        Observer.Expect('open global', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('open Rec field', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('open procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('open Visible+Editable control', 'Visible=false, Editable=false');
        Observer.Expect('a1 global', 'field Visible=false, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('a1 Rec field', 'field Visible=false, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('a1 procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('a1 Visible+Editable control', 'Visible=false, Editable=true');
        Observer.Expect('next global', 'field Visible=false, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('next Rec field', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('next procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('next Visible+Editable control', 'Visible=false, Editable=true');
        Observer.Verify();
    end;

    [Test]
    procedure Reeval_CardExt_UpdateFalseTwice()
    var
        TP: TestPage "LT PRV Card";
        Observer: Codeunit "Probe Observer";
    begin
        Setup(0, 0, 0);
        TP.OpenEdit();
        Observer.Observe('open global', 'field Visible=' + B(TP.XGFV.Visible()) + ', field Editable=' + B(TP.XGFE.Editable()) + ', field Enabled=' + B(TP.XGFN.Enabled()) + ', action Visible=' + B(TP.XGAV.Visible()) + ', action Enabled=' + B(TP.XGAN.Enabled()));
        Observer.Observe('open Rec field', 'field Visible=' + B(TP.XRFV.Visible()) + ', field Editable=' + B(TP.XRFE.Editable()) + ', field Enabled=' + B(TP.XRFN.Enabled()) + ', action Visible=' + B(TP.XRAV.Visible()) + ', action Enabled=' + B(TP.XRAN.Enabled()));
        Observer.Observe('open procedure', 'action Visible=' + B(TP.XPAV.Visible()) + ', action Enabled=' + B(TP.XPAN.Enabled()));
        Observer.Observe('open Visible+Editable control', 'Visible=' + B(TP.XGVE.Visible()) + ', Editable=' + B(TP.XGVE.Editable()));
        TP.XSetUF.Invoke();
        Observer.Observe('a1 global', 'field Visible=' + B(TP.XGFV.Visible()) + ', field Editable=' + B(TP.XGFE.Editable()) + ', field Enabled=' + B(TP.XGFN.Enabled()) + ', action Visible=' + B(TP.XGAV.Visible()) + ', action Enabled=' + B(TP.XGAN.Enabled()));
        Observer.Observe('a1 Rec field', 'field Visible=' + B(TP.XRFV.Visible()) + ', field Editable=' + B(TP.XRFE.Editable()) + ', field Enabled=' + B(TP.XRFN.Enabled()) + ', action Visible=' + B(TP.XRAV.Visible()) + ', action Enabled=' + B(TP.XRAN.Enabled()));
        Observer.Observe('a1 procedure', 'action Visible=' + B(TP.XPAV.Visible()) + ', action Enabled=' + B(TP.XPAN.Enabled()));
        Observer.Observe('a1 Visible+Editable control', 'Visible=' + B(TP.XGVE.Visible()) + ', Editable=' + B(TP.XGVE.Editable()));
        TP.XSetUF.Invoke();
        Observer.Observe('a2 global', 'field Visible=' + B(TP.XGFV.Visible()) + ', field Editable=' + B(TP.XGFE.Editable()) + ', field Enabled=' + B(TP.XGFN.Enabled()) + ', action Visible=' + B(TP.XGAV.Visible()) + ', action Enabled=' + B(TP.XGAN.Enabled()));
        Observer.Observe('a2 Rec field', 'field Visible=' + B(TP.XRFV.Visible()) + ', field Editable=' + B(TP.XRFE.Editable()) + ', field Enabled=' + B(TP.XRFN.Enabled()) + ', action Visible=' + B(TP.XRAV.Visible()) + ', action Enabled=' + B(TP.XRAN.Enabled()));
        Observer.Observe('a2 procedure', 'action Visible=' + B(TP.XPAV.Visible()) + ', action Enabled=' + B(TP.XPAN.Enabled()));
        Observer.Observe('a2 Visible+Editable control', 'Visible=' + B(TP.XGVE.Visible()) + ', Editable=' + B(TP.XGVE.Editable()));
        TP.Next();
        Observer.Observe('next global', 'field Visible=' + B(TP.XGFV.Visible()) + ', field Editable=' + B(TP.XGFE.Editable()) + ', field Enabled=' + B(TP.XGFN.Enabled()) + ', action Visible=' + B(TP.XGAV.Visible()) + ', action Enabled=' + B(TP.XGAN.Enabled()));
        Observer.Observe('next Rec field', 'field Visible=' + B(TP.XRFV.Visible()) + ', field Editable=' + B(TP.XRFE.Editable()) + ', field Enabled=' + B(TP.XRFN.Enabled()) + ', action Visible=' + B(TP.XRAV.Visible()) + ', action Enabled=' + B(TP.XRAN.Enabled()));
        Observer.Observe('next procedure', 'action Visible=' + B(TP.XPAV.Visible()) + ', action Enabled=' + B(TP.XPAN.Enabled()));
        Observer.Observe('next Visible+Editable control', 'Visible=' + B(TP.XGVE.Visible()) + ', Editable=' + B(TP.XGVE.Editable()));
        Observer.Expect('open global', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('open Rec field', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('open procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('open Visible+Editable control', 'Visible=false, Editable=false');
        Observer.Expect('a1 global', 'field Visible=false, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('a1 Rec field', 'field Visible=false, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('a1 procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('a1 Visible+Editable control', 'Visible=false, Editable=true');
        Observer.Expect('a2 global', 'field Visible=false, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('a2 Rec field', 'field Visible=false, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('a2 procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('a2 Visible+Editable control', 'Visible=false, Editable=true');
        Observer.Expect('next global', 'field Visible=false, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('next Rec field', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('next procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('next Visible+Editable control', 'Visible=false, Editable=true');
        Observer.Verify();
    end;

    [Test]
    procedure Reeval_CardExt_BetaThenAlpha()
    var
        TP: TestPage "LT PRV Card";
        Observer: Codeunit "Probe Observer";
    begin
        Setup(0, 0, 0);
        TP.OpenEdit();
        Observer.Observe('open global', 'field Visible=' + B(TP.XGFV.Visible()) + ', field Editable=' + B(TP.XGFE.Editable()) + ', field Enabled=' + B(TP.XGFN.Enabled()) + ', action Visible=' + B(TP.XGAV.Visible()) + ', action Enabled=' + B(TP.XGAN.Enabled()));
        Observer.Observe('open Rec field', 'field Visible=' + B(TP.XRFV.Visible()) + ', field Editable=' + B(TP.XRFE.Editable()) + ', field Enabled=' + B(TP.XRFN.Enabled()) + ', action Visible=' + B(TP.XRAV.Visible()) + ', action Enabled=' + B(TP.XRAN.Enabled()));
        Observer.Observe('open procedure', 'action Visible=' + B(TP.XPAV.Visible()) + ', action Enabled=' + B(TP.XPAN.Enabled()));
        Observer.Observe('open Visible+Editable control', 'Visible=' + B(TP.XGVE.Visible()) + ', Editable=' + B(TP.XGVE.Editable()));
        TP.XSetUF.Invoke();
        Observer.Observe('a1 global', 'field Visible=' + B(TP.XGFV.Visible()) + ', field Editable=' + B(TP.XGFE.Editable()) + ', field Enabled=' + B(TP.XGFN.Enabled()) + ', action Visible=' + B(TP.XGAV.Visible()) + ', action Enabled=' + B(TP.XGAN.Enabled()));
        Observer.Observe('a1 Rec field', 'field Visible=' + B(TP.XRFV.Visible()) + ', field Editable=' + B(TP.XRFE.Editable()) + ', field Enabled=' + B(TP.XRFN.Enabled()) + ', action Visible=' + B(TP.XRAV.Visible()) + ', action Enabled=' + B(TP.XRAN.Enabled()));
        Observer.Observe('a1 procedure', 'action Visible=' + B(TP.XPAV.Visible()) + ', action Enabled=' + B(TP.XPAN.Enabled()));
        Observer.Observe('a1 Visible+Editable control', 'Visible=' + B(TP.XGVE.Visible()) + ', Editable=' + B(TP.XGVE.Editable()));
        TP.XSetAlphaUF.Invoke();
        Observer.Observe('a2 global', 'field Visible=' + B(TP.XGFV.Visible()) + ', field Editable=' + B(TP.XGFE.Editable()) + ', field Enabled=' + B(TP.XGFN.Enabled()) + ', action Visible=' + B(TP.XGAV.Visible()) + ', action Enabled=' + B(TP.XGAN.Enabled()));
        Observer.Observe('a2 Rec field', 'field Visible=' + B(TP.XRFV.Visible()) + ', field Editable=' + B(TP.XRFE.Editable()) + ', field Enabled=' + B(TP.XRFN.Enabled()) + ', action Visible=' + B(TP.XRAV.Visible()) + ', action Enabled=' + B(TP.XRAN.Enabled()));
        Observer.Observe('a2 procedure', 'action Visible=' + B(TP.XPAV.Visible()) + ', action Enabled=' + B(TP.XPAN.Enabled()));
        Observer.Observe('a2 Visible+Editable control', 'Visible=' + B(TP.XGVE.Visible()) + ', Editable=' + B(TP.XGVE.Editable()));
        TP.Next();
        Observer.Observe('next global', 'field Visible=' + B(TP.XGFV.Visible()) + ', field Editable=' + B(TP.XGFE.Editable()) + ', field Enabled=' + B(TP.XGFN.Enabled()) + ', action Visible=' + B(TP.XGAV.Visible()) + ', action Enabled=' + B(TP.XGAN.Enabled()));
        Observer.Observe('next Rec field', 'field Visible=' + B(TP.XRFV.Visible()) + ', field Editable=' + B(TP.XRFE.Editable()) + ', field Enabled=' + B(TP.XRFN.Enabled()) + ', action Visible=' + B(TP.XRAV.Visible()) + ', action Enabled=' + B(TP.XRAN.Enabled()));
        Observer.Observe('next procedure', 'action Visible=' + B(TP.XPAV.Visible()) + ', action Enabled=' + B(TP.XPAN.Enabled()));
        Observer.Observe('next Visible+Editable control', 'Visible=' + B(TP.XGVE.Visible()) + ', Editable=' + B(TP.XGVE.Editable()));
        Observer.Expect('open global', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('open Rec field', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('open procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('open Visible+Editable control', 'Visible=false, Editable=false');
        Observer.Expect('a1 global', 'field Visible=false, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('a1 Rec field', 'field Visible=false, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('a1 procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('a1 Visible+Editable control', 'Visible=false, Editable=true');
        Observer.Expect('a2 global', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('a2 Rec field', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('a2 procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('a2 Visible+Editable control', 'Visible=false, Editable=false');
        Observer.Expect('next global', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('next Rec field', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('next procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('next Visible+Editable control', 'Visible=false, Editable=false');
        Observer.Verify();
    end;

    [Test]
    procedure Reeval_CardExt_TrueAtOpenThenAlpha()
    var
        TP: TestPage "LT PRV Card";
        Observer: Codeunit "Probe Observer";
    begin
        Setup(1, 1, 1);
        TP.OpenEdit();
        Observer.Observe('open global', 'field Visible=' + B(TP.XGFV.Visible()) + ', field Editable=' + B(TP.XGFE.Editable()) + ', field Enabled=' + B(TP.XGFN.Enabled()) + ', action Visible=' + B(TP.XGAV.Visible()) + ', action Enabled=' + B(TP.XGAN.Enabled()));
        Observer.Observe('open Rec field', 'field Visible=' + B(TP.XRFV.Visible()) + ', field Editable=' + B(TP.XRFE.Editable()) + ', field Enabled=' + B(TP.XRFN.Enabled()) + ', action Visible=' + B(TP.XRAV.Visible()) + ', action Enabled=' + B(TP.XRAN.Enabled()));
        Observer.Observe('open procedure', 'action Visible=' + B(TP.XPAV.Visible()) + ', action Enabled=' + B(TP.XPAN.Enabled()));
        Observer.Observe('open Visible+Editable control', 'Visible=' + B(TP.XGVE.Visible()) + ', Editable=' + B(TP.XGVE.Editable()));
        TP.XSetAlphaUF.Invoke();
        Observer.Observe('a1 global', 'field Visible=' + B(TP.XGFV.Visible()) + ', field Editable=' + B(TP.XGFE.Editable()) + ', field Enabled=' + B(TP.XGFN.Enabled()) + ', action Visible=' + B(TP.XGAV.Visible()) + ', action Enabled=' + B(TP.XGAN.Enabled()));
        Observer.Observe('a1 Rec field', 'field Visible=' + B(TP.XRFV.Visible()) + ', field Editable=' + B(TP.XRFE.Editable()) + ', field Enabled=' + B(TP.XRFN.Enabled()) + ', action Visible=' + B(TP.XRAV.Visible()) + ', action Enabled=' + B(TP.XRAN.Enabled()));
        Observer.Observe('a1 procedure', 'action Visible=' + B(TP.XPAV.Visible()) + ', action Enabled=' + B(TP.XPAN.Enabled()));
        Observer.Observe('a1 Visible+Editable control', 'Visible=' + B(TP.XGVE.Visible()) + ', Editable=' + B(TP.XGVE.Editable()));
        TP.Next();
        Observer.Observe('next global', 'field Visible=' + B(TP.XGFV.Visible()) + ', field Editable=' + B(TP.XGFE.Editable()) + ', field Enabled=' + B(TP.XGFN.Enabled()) + ', action Visible=' + B(TP.XGAV.Visible()) + ', action Enabled=' + B(TP.XGAN.Enabled()));
        Observer.Observe('next Rec field', 'field Visible=' + B(TP.XRFV.Visible()) + ', field Editable=' + B(TP.XRFE.Editable()) + ', field Enabled=' + B(TP.XRFN.Enabled()) + ', action Visible=' + B(TP.XRAV.Visible()) + ', action Enabled=' + B(TP.XRAN.Enabled()));
        Observer.Observe('next procedure', 'action Visible=' + B(TP.XPAV.Visible()) + ', action Enabled=' + B(TP.XPAN.Enabled()));
        Observer.Observe('next Visible+Editable control', 'Visible=' + B(TP.XGVE.Visible()) + ', Editable=' + B(TP.XGVE.Editable()));
        Observer.Expect('open global', 'field Visible=true, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('open Rec field', 'field Visible=false, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('open procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('open Visible+Editable control', 'Visible=true, Editable=true');
        Observer.Expect('a1 global', 'field Visible=true, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('a1 Rec field', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('a1 procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('a1 Visible+Editable control', 'Visible=true, Editable=false');
        Observer.Expect('next global', 'field Visible=true, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('next Rec field', 'field Visible=false, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('next procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('next Visible+Editable control', 'Visible=true, Editable=false');
        Observer.Verify();
    end;

    [Test]
    procedure Reeval_CardExt_RowMoveOnly()
    var
        TP: TestPage "LT PRV Card";
        Observer: Codeunit "Probe Observer";
    begin
        Setup(0, 0, 1);
        TP.OpenEdit();
        Observer.Observe('open global', 'field Visible=' + B(TP.XGFV.Visible()) + ', field Editable=' + B(TP.XGFE.Editable()) + ', field Enabled=' + B(TP.XGFN.Enabled()) + ', action Visible=' + B(TP.XGAV.Visible()) + ', action Enabled=' + B(TP.XGAN.Enabled()));
        Observer.Observe('open Rec field', 'field Visible=' + B(TP.XRFV.Visible()) + ', field Editable=' + B(TP.XRFE.Editable()) + ', field Enabled=' + B(TP.XRFN.Enabled()) + ', action Visible=' + B(TP.XRAV.Visible()) + ', action Enabled=' + B(TP.XRAN.Enabled()));
        Observer.Observe('open procedure', 'action Visible=' + B(TP.XPAV.Visible()) + ', action Enabled=' + B(TP.XPAN.Enabled()));
        Observer.Observe('open Visible+Editable control', 'Visible=' + B(TP.XGVE.Visible()) + ', Editable=' + B(TP.XGVE.Editable()));
        TP.Next();
        Observer.Observe('next global', 'field Visible=' + B(TP.XGFV.Visible()) + ', field Editable=' + B(TP.XGFE.Editable()) + ', field Enabled=' + B(TP.XGFN.Enabled()) + ', action Visible=' + B(TP.XGAV.Visible()) + ', action Enabled=' + B(TP.XGAN.Enabled()));
        Observer.Observe('next Rec field', 'field Visible=' + B(TP.XRFV.Visible()) + ', field Editable=' + B(TP.XRFE.Editable()) + ', field Enabled=' + B(TP.XRFN.Enabled()) + ', action Visible=' + B(TP.XRAV.Visible()) + ', action Enabled=' + B(TP.XRAN.Enabled()));
        Observer.Observe('next procedure', 'action Visible=' + B(TP.XPAV.Visible()) + ', action Enabled=' + B(TP.XPAN.Enabled()));
        Observer.Observe('next Visible+Editable control', 'Visible=' + B(TP.XGVE.Visible()) + ', Editable=' + B(TP.XGVE.Editable()));
        Observer.Expect('open global', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('open Rec field', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('open procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('open Visible+Editable control', 'Visible=false, Editable=false');
        Observer.Expect('next global', 'field Visible=false, field Editable=false, field Enabled=false, action Visible=false, action Enabled=false');
        Observer.Expect('next Rec field', 'field Visible=false, field Editable=true, field Enabled=true, action Visible=true, action Enabled=true');
        Observer.Expect('next procedure', 'action Visible=false, action Enabled=false');
        Observer.Expect('next Visible+Editable control', 'Visible=false, Editable=false');
        Observer.Verify();
    end;
}
