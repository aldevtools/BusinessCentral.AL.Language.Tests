// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-properties
// Scope: in-scope
// Fixtures used: shared table 72313, pages 72357 and 72361, pageextension 72358, log 72362, codeunit 72363
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)

codeunit 56415 "LT P123 RunPage Te RunPageMode"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Seed()
    var
        R: Record "LT P123 PRow";
    begin
        R.DeleteAll();
        R.Init(); R.Id := 1; R.Name := 'One'; R.Amount := 5; R.Insert();
        R.Init(); R.Id := 2; R.Name := 'Two'; R.Amount := 15; R.Insert();
        R.Init(); R.Id := 3; R.Name := 'Three'; R.Amount := 25; R.Insert();
    end;

    local procedure LogRows(var T: TestPage "LT P123 Run Target")
    var
        Log: Codeunit "LT P123 Run Log";
    begin
        if T.First() then
            repeat
                Log.Add(T.Name.Value());
            until not T.Next();
        Log.Add('editable=' + Format(T.Name.Editable()));
    end;

    [PageHandler]
    procedure ModeHandler(var T: TestPage "LT P123 Run Target")
    begin
        LogRows(T);
    end;

    [Test]
    [HandlerFunctions('ModeHandler')]
    procedure P123_RunPageMode()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT P123 Run Log";
        P: TestPage "LT P123 Run Base";
    begin
        Seed();
        Log.Take();
        P.OpenEdit();
        P.ByMode.Invoke();
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'One;Two;Three;editable=No;');
        Observer.Verify();
    end;
}
