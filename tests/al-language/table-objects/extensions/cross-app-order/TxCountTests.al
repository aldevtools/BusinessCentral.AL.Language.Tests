// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-extension-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); cross-app fixtures tests/al-language-tx-* (T holds the tables C0 to C6 and the log; S1 (lower app id) and S2
//   (higher app id) extend them; S1, S2 and SUB each subscribe to the events of the tables)
// Probe: measured on a local BC 27.5, 28.5 and 29.0 service tier (al-runner pull request 10793).
// Facts: how many table extensions one app holds does not change the order. The extensions of one app stand side by side in ascending object id, the
//   apps in ascending app id, whatever the object ids of the other app are (they interleave on purpose). Every extension trigger and the field triggers
//   of Validate follow this list; so do the table event subscribers, which run in the log next to them. Cells: three in one app alone (C0), one and one
//   (C1), two and one (C2), three and one (C3), one and three (C4), two and three (C5), three and three (C6). Every test runs insert, modify,
//   validate, rename and delete on one row and records the log of each statement.
// BC versions: 27, 28, 29

codeunit 65142 "LT TX Count Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure ThreeInOneApp_NoOtherApp_C0()
    var
        Log: Codeunit "LT TX Mx Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX C0";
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
    procedure Mixed_OneAndOne_C1()
    var
        Log: Codeunit "LT TX Mx Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX C1";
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
    procedure Mixed_TwoAndOne_C2()
    var
        Log: Codeunit "LT TX Mx Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX C2";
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
    procedure ThreeInOneApp_OneInOtherApp_C3()
    var
        Log: Codeunit "LT TX Mx Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX C3";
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
    procedure ThreeInOneApp_InSecondApp_C4()
    var
        Log: Codeunit "LT TX Mx Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX C4";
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
    procedure Mixed_TwoAndThree_C5()
    var
        Log: Codeunit "LT TX Mx Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX C5";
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
    procedure Mixed_ThreeAndThree_C6()
    var
        Log: Codeunit "LT TX Mx Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX C6";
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
