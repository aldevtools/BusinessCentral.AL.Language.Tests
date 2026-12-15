// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-extension-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); cross-app fixtures tests/al-language-tx-* (T holds the tables K0 to K8 and the log, S1 and S2 extend them,
//   ZX (app id below S1, depends on S2) extends K0 and some of K2 to K8, MS (publisher Microsoft, app id between S1 and S2) extends K6)
// Probe: measured on a local BC 27.5, 28.5 and 29.0 service tier (al-runner pull request 10793).
// Facts: what makes an app a root of the order of the table extension triggers of a table, partial declarations of Modify and Rename, Validate with a
//   before-only or after-only app, an app with publisher Microsoft, and two table extensions per app with object ids that interleave over the apps.
//   Every test runs insert, modify, validate, rename and delete on one row of its table and records the trigger log of each statement.
// BC versions: 27, 28, 29

codeunit 65109 "LT TX Matrix Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Root_ZxExtendsOtherTableOnly_K1()
    var
        Log: Codeunit "LT TX Mx Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX K1";
    begin
        Row.DeleteAll();
        Row.Init(); Row."No." := 1; Row.Name := 'a'; Log.Take();
        Row.Insert(true); Observer.Observe('insert', Log.Take());
        Row.Name := 'b'; Row.Modify(true); Observer.Observe('modify', Log.Take());
        Row.Validate(Name, 'c'); Observer.Observe('validate', Log.Take());
        Row.Rename(2); Observer.Observe('rename', Log.Take());
        Row.Delete(true); Observer.Observe('delete', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure Root_ZxExtendsTableWithFieldOnly_K2()
    var
        Log: Codeunit "LT TX Mx Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX K2";
    begin
        Row.DeleteAll();
        Row.Init(); Row."No." := 1; Row.Name := 'a'; Log.Take();
        Row.Insert(true); Observer.Observe('insert', Log.Take());
        Row.Name := 'b'; Row.Modify(true); Observer.Observe('modify', Log.Take());
        Row.Validate(Name, 'c'); Observer.Observe('validate', Log.Take());
        Row.Rename(2); Observer.Observe('rename', Log.Take());
        Row.Delete(true); Observer.Observe('delete', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure Root_ZxDeclaresInsertAndAfterValidate_K3()
    var
        Log: Codeunit "LT TX Mx Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX K3";
    begin
        Row.DeleteAll();
        Row.Init(); Row."No." := 1; Row.Name := 'a'; Log.Take();
        Row.Insert(true); Observer.Observe('insert', Log.Take());
        Row.Name := 'b'; Row.Modify(true); Observer.Observe('modify', Log.Take());
        Row.Validate(Name, 'c'); Observer.Observe('validate', Log.Take());
        Row.Rename(2); Observer.Observe('rename', Log.Take());
        Row.Delete(true); Observer.Observe('delete', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure Partial_ModifyTriggersSplitOverApps_K4()
    var
        Log: Codeunit "LT TX Mx Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX K4";
    begin
        Row.DeleteAll();
        Row.Init(); Row."No." := 1; Row.Name := 'a'; Log.Take();
        Row.Insert(true); Observer.Observe('insert', Log.Take());
        Row.Name := 'b'; Row.Modify(true); Observer.Observe('modify', Log.Take());
        Row.Validate(Name, 'c'); Observer.Observe('validate', Log.Take());
        Row.Rename(2); Observer.Observe('rename', Log.Take());
        Row.Delete(true); Observer.Observe('delete', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure Partial_RenameTriggersSplitOverApps_K5()
    var
        Log: Codeunit "LT TX Mx Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX K5";
    begin
        Row.DeleteAll();
        Row.Init(); Row."No." := 1; Row.Name := 'a'; Log.Take();
        Row.Insert(true); Observer.Observe('insert', Log.Take());
        Row.Name := 'b'; Row.Modify(true); Observer.Observe('modify', Log.Take());
        Row.Validate(Name, 'c'); Observer.Observe('validate', Log.Take());
        Row.Rename(2); Observer.Observe('rename', Log.Take());
        Row.Delete(true); Observer.Observe('delete', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure Publisher_MicrosoftAppBetweenS1AndS2_K6()
    var
        Log: Codeunit "LT TX Mx Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX K6";
    begin
        Row.DeleteAll();
        Row.Init(); Row."No." := 1; Row.Name := 'a'; Log.Take();
        Row.Insert(true); Observer.Observe('insert', Log.Take());
        Row.Name := 'b'; Row.Modify(true); Observer.Observe('modify', Log.Take());
        Row.Validate(Name, 'c'); Observer.Observe('validate', Log.Take());
        Row.Rename(2); Observer.Observe('rename', Log.Take());
        Row.Delete(true); Observer.Observe('delete', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure TwoExtensionsPerApp_InterleavedObjectIds_K7()
    var
        Log: Codeunit "LT TX Mx Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX K7";
    begin
        Row.DeleteAll();
        Row.Init(); Row."No." := 1; Row.Name := 'a'; Log.Take();
        Row.Insert(true); Observer.Observe('insert', Log.Take());
        Row.Name := 'b'; Row.Modify(true); Observer.Observe('modify', Log.Take());
        Row.Validate(Name, 'c'); Observer.Observe('validate', Log.Take());
        Row.Rename(2); Observer.Observe('rename', Log.Take());
        Row.Delete(true); Observer.Observe('delete', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure Validate_ZxDeclaresBeforeValidateOnly_K8()
    var
        Log: Codeunit "LT TX Mx Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX K8";
    begin
        Row.DeleteAll();
        Row.Init(); Row."No." := 1; Row.Name := 'a'; Log.Take();
        Row.Insert(true); Observer.Observe('insert', Log.Take());
        Row.Name := 'b'; Row.Modify(true); Observer.Observe('modify', Log.Take());
        Row.Validate(Name, 'c'); Observer.Observe('validate', Log.Take());
        Row.Rename(2); Observer.Observe('rename', Log.Take());
        Row.Delete(true); Observer.Observe('delete', Log.Take());
        Observer.Finish();
    end;
}
