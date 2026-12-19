// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpagefieldtestpagefield-visible-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); objects in PropertyReevalObjects.al
// Probe: AL Runner issue 10291. A Worksheet page has a group and a repeater on one page, so it tells "group or repeater" apart from
//   "Card or List" for a field control's Visible bound to a page global.
//   Facts on BC 27.5, 28.5 and 29.0: the group control keeps its open value; the repeater control follows the global, both
//   directions. A repeater control bound to a field of Rec reads false throughout.
//   A group control on a Worksheet bound to a field of Rec: on BC 27.5 and 28.5 TestPage.OpenEdit fails with
//   "The identifier 'Mode' could not be found."; on BC 29.0 the page opens and the control reads true at open and after Next,
//   whatever the row holds.
// BC versions: 27, 28, 29 (the group Rec-field cell differs between 28 and 29)
codeunit 77789 "LT PRV Sheet Tests"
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
    procedure Reeval_Sheet_UpdateFalse()
    var
        TP: TestPage "LT PRV Sheet";
        Observer: Codeunit "Probe Observer";
    begin
        Setup(0, 0, 0);
        TP.OpenEdit();
        Observer.Observe('open', 'group global Visible=' + B(TP.HGFV.Visible()) + ', repeater global Visible=' + B(TP.WGFV.Visible()) + ', repeater Rec field Visible=' + B(TP.WRFV.Visible()));
        TP.SSetUF.Invoke();
        Observer.Observe('a1', 'group global Visible=' + B(TP.HGFV.Visible()) + ', repeater global Visible=' + B(TP.WGFV.Visible()) + ', repeater Rec field Visible=' + B(TP.WRFV.Visible()));
        TP.Next();
        Observer.Observe('next', 'group global Visible=' + B(TP.HGFV.Visible()) + ', repeater global Visible=' + B(TP.WGFV.Visible()) + ', repeater Rec field Visible=' + B(TP.WRFV.Visible()));
        Observer.Expect('open', 'group global Visible=false, repeater global Visible=false, repeater Rec field Visible=false');
        Observer.Expect('a1', 'group global Visible=false, repeater global Visible=true, repeater Rec field Visible=false');
        Observer.Expect('next', 'group global Visible=false, repeater global Visible=true, repeater Rec field Visible=false');
        Observer.Verify();
    end;

    [Test]
    procedure Reeval_Sheet_TrueAtOpenThenAlpha()
    var
        TP: TestPage "LT PRV Sheet";
        Observer: Codeunit "Probe Observer";
    begin
        Setup(1, 1, 1);
        TP.OpenEdit();
        Observer.Observe('open', 'group global Visible=' + B(TP.HGFV.Visible()) + ', repeater global Visible=' + B(TP.WGFV.Visible()) + ', repeater Rec field Visible=' + B(TP.WRFV.Visible()));
        TP.SSetAlphaUF.Invoke();
        Observer.Observe('a1', 'group global Visible=' + B(TP.HGFV.Visible()) + ', repeater global Visible=' + B(TP.WGFV.Visible()) + ', repeater Rec field Visible=' + B(TP.WRFV.Visible()));
        TP.Next();
        Observer.Observe('next', 'group global Visible=' + B(TP.HGFV.Visible()) + ', repeater global Visible=' + B(TP.WGFV.Visible()) + ', repeater Rec field Visible=' + B(TP.WRFV.Visible()));
        Observer.Expect('open', 'group global Visible=true, repeater global Visible=true, repeater Rec field Visible=false');
        Observer.Expect('a1', 'group global Visible=true, repeater global Visible=false, repeater Rec field Visible=false');
        Observer.Expect('next', 'group global Visible=true, repeater global Visible=false, repeater Rec field Visible=false');
        Observer.Verify();
    end;

    [Test]
    procedure Reeval_Sheet_RowMoveOnly()
    var
        TP: TestPage "LT PRV Sheet";
        Observer: Codeunit "Probe Observer";
    begin
        Setup(0, 0, 1);
        TP.OpenEdit();
        Observer.Observe('open', 'group global Visible=' + B(TP.HGFV.Visible()) + ', repeater global Visible=' + B(TP.WGFV.Visible()) + ', repeater Rec field Visible=' + B(TP.WRFV.Visible()));
        TP.Next();
        Observer.Observe('next', 'group global Visible=' + B(TP.HGFV.Visible()) + ', repeater global Visible=' + B(TP.WGFV.Visible()) + ', repeater Rec field Visible=' + B(TP.WRFV.Visible()));
        Observer.Expect('open', 'group global Visible=false, repeater global Visible=false, repeater Rec field Visible=false');
        Observer.Expect('next', 'group global Visible=false, repeater global Visible=false, repeater Rec field Visible=false');
        Observer.Verify();
    end;

    [Test]
    procedure Reeval_SheetHeadRec_AlphaRows()
    var
        TP: TestPage "LT PRV Sheet Head";
        Observer: Codeunit "Probe Observer";
    begin
        Setup(0, 0, 0);
#if BC29PLUS
        TP.OpenEdit();
        Observer.Observe('open', 'group Rec field Visible=' + B(TP.HRFV.Visible()));
        TP.Next();
        Observer.Observe('next', 'group Rec field Visible=' + B(TP.HRFV.Visible()));
        Observer.Expect('open', 'group Rec field Visible=true');
        Observer.Expect('next', 'group Rec field Visible=true');
        Observer.Verify();
#else
        asserterror TP.OpenEdit();
        Observer.Observe('open error', GetLastErrorText());
        Observer.Expect('open error', 'The identifier ''Mode'' could not be found.');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure Reeval_SheetHeadRec_BetaRows()
    var
        TP: TestPage "LT PRV Sheet Head";
        Observer: Codeunit "Probe Observer";
    begin
        Setup(1, 1, 1);
#if BC29PLUS
        TP.OpenEdit();
        Observer.Observe('open', 'group Rec field Visible=' + B(TP.HRFV.Visible()));
        TP.Next();
        Observer.Observe('next', 'group Rec field Visible=' + B(TP.HRFV.Visible()));
        Observer.Expect('open', 'group Rec field Visible=true');
        Observer.Expect('next', 'group Rec field Visible=true');
        Observer.Verify();
#else
        asserterror TP.OpenEdit();
        Observer.Observe('open error', GetLastErrorText());
        Observer.Expect('open error', 'The identifier ''Mode'' could not be found.');
        Observer.Verify();
#endif
    end;
}
