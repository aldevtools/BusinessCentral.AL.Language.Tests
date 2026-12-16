// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-extension-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); cross-app fixtures tests/al-language-tx-* (T holds the tables C0 to C6 and the log; S1 (lower app id) and S2
//   (higher app id) extend them; S1, S2 and SUB each subscribe to the events of the tables)
// Probe: measured on a local BC 27.5, 28.5 and 29.0 service tier (al-runner pull request 10793).
// Facts: how many table extensions one app holds does not change the order. The extensions of one app stand side by side in ascending object id, the
//   apps in ascending app id, whatever the object ids of the other app are (they interleave on purpose). Every extension trigger and the field triggers
//   of Validate follow this list. The Before event subscribers of all apps run before the first extension trigger of that statement and the After ones
//   after the last, in the order S2 S1 SUB (the order of the subscriber apps is as measured, not derived from the app ids). Cells: three in one app alone (C0), one and one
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
        Log: Codeunit "LT TX Count Log";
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
        Observer.Expect('insert', 'S2s.BI S1s.BI SUBs.BI S1a.BI S1b.BI S1c.BI S1a.I S1b.I S1c.I S1a.AI S1b.AI S1c.AI S2s.AI S1s.AI SUBs.AI');
        Observer.Expect('modify', 'S2s.BM S1s.BM SUBs.BM S1a.BM S1b.BM S1c.BM S1a.M S1b.M S1c.M S1a.AM S1b.AM S1c.AM S2s.AM S1s.AM SUBs.AM');
        Observer.Expect('validate', 'S2s.BV S1s.BV SUBs.BV S1a.BV S1b.BV S1c.BV S1a.AV S1b.AV S1c.AV S2s.AV S1s.AV SUBs.AV');
        Observer.Expect('rename', 'S2s.BR S1s.BR SUBs.BR S1a.BR S1b.BR S1c.BR S1a.R S1b.R S1c.R S1a.AR S1b.AR S1c.AR S2s.AR S1s.AR SUBs.AR');
        Observer.Expect('delete', 'S2s.BD S1s.BD SUBs.BD S1a.BD S1b.BD S1c.BD S1a.D S1b.D S1c.D S1a.AD S1b.AD S1c.AD S2s.AD S1s.AD SUBs.AD');
        Observer.Verify();
    end;

    [Test]
    procedure Mixed_OneAndOne_C1()
    var
        Log: Codeunit "LT TX Count Log";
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
        Observer.Expect('insert', 'S2s.BI S1s.BI SUBs.BI S1a.BI S2a.BI S1a.I S2a.I S1a.AI S2a.AI S2s.AI S1s.AI SUBs.AI');
        Observer.Expect('modify', 'S2s.BM S1s.BM SUBs.BM S1a.BM S2a.BM S1a.M S2a.M S1a.AM S2a.AM S2s.AM S1s.AM SUBs.AM');
        Observer.Expect('validate', 'S2s.BV S1s.BV SUBs.BV S1a.BV S2a.BV S1a.AV S2a.AV S2s.AV S1s.AV SUBs.AV');
        Observer.Expect('rename', 'S2s.BR S1s.BR SUBs.BR S1a.BR S2a.BR S1a.R S2a.R S1a.AR S2a.AR S2s.AR S1s.AR SUBs.AR');
        Observer.Expect('delete', 'S2s.BD S1s.BD SUBs.BD S1a.BD S2a.BD S1a.D S2a.D S1a.AD S2a.AD S2s.AD S1s.AD SUBs.AD');
        Observer.Verify();
    end;

    [Test]
    procedure Mixed_TwoAndOne_C2()
    var
        Log: Codeunit "LT TX Count Log";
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
        Observer.Expect('insert', 'S2s.BI S1s.BI SUBs.BI S1a.BI S1b.BI S2a.BI S1a.I S1b.I S2a.I S1a.AI S1b.AI S2a.AI S2s.AI S1s.AI SUBs.AI');
        Observer.Expect('modify', 'S2s.BM S1s.BM SUBs.BM S1a.BM S1b.BM S2a.BM S1a.M S1b.M S2a.M S1a.AM S1b.AM S2a.AM S2s.AM S1s.AM SUBs.AM');
        Observer.Expect('validate', 'S2s.BV S1s.BV SUBs.BV S1a.BV S1b.BV S2a.BV S1a.AV S1b.AV S2a.AV S2s.AV S1s.AV SUBs.AV');
        Observer.Expect('rename', 'S2s.BR S1s.BR SUBs.BR S1a.BR S1b.BR S2a.BR S1a.R S1b.R S2a.R S1a.AR S1b.AR S2a.AR S2s.AR S1s.AR SUBs.AR');
        Observer.Expect('delete', 'S2s.BD S1s.BD SUBs.BD S1a.BD S1b.BD S2a.BD S1a.D S1b.D S2a.D S1a.AD S1b.AD S2a.AD S2s.AD S1s.AD SUBs.AD');
        Observer.Verify();
    end;

    [Test]
    procedure ThreeInOneApp_OneInOtherApp_C3()
    var
        Log: Codeunit "LT TX Count Log";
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
        Observer.Expect('insert', 'S2s.BI S1s.BI SUBs.BI S1a.BI S1b.BI S1c.BI S2a.BI S1a.I S1b.I S1c.I S2a.I S1a.AI S1b.AI S1c.AI S2a.AI S2s.AI S1s.AI SUBs.AI');
        Observer.Expect('modify', 'S2s.BM S1s.BM SUBs.BM S1a.BM S1b.BM S1c.BM S2a.BM S1a.M S1b.M S1c.M S2a.M S1a.AM S1b.AM S1c.AM S2a.AM S2s.AM S1s.AM SUBs.AM');
        Observer.Expect('validate', 'S2s.BV S1s.BV SUBs.BV S1a.BV S1b.BV S1c.BV S2a.BV S1a.AV S1b.AV S1c.AV S2a.AV S2s.AV S1s.AV SUBs.AV');
        Observer.Expect('rename', 'S2s.BR S1s.BR SUBs.BR S1a.BR S1b.BR S1c.BR S2a.BR S1a.R S1b.R S1c.R S2a.R S1a.AR S1b.AR S1c.AR S2a.AR S2s.AR S1s.AR SUBs.AR');
        Observer.Expect('delete', 'S2s.BD S1s.BD SUBs.BD S1a.BD S1b.BD S1c.BD S2a.BD S1a.D S1b.D S1c.D S2a.D S1a.AD S1b.AD S1c.AD S2a.AD S2s.AD S1s.AD SUBs.AD');
        Observer.Verify();
    end;

    [Test]
    procedure ThreeInOneApp_InSecondApp_C4()
    var
        Log: Codeunit "LT TX Count Log";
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
        Observer.Expect('insert', 'S2s.BI S1s.BI SUBs.BI S1a.BI S2a.BI S2b.BI S2c.BI S1a.I S2a.I S2b.I S2c.I S1a.AI S2a.AI S2b.AI S2c.AI S2s.AI S1s.AI SUBs.AI');
        Observer.Expect('modify', 'S2s.BM S1s.BM SUBs.BM S1a.BM S2a.BM S2b.BM S2c.BM S1a.M S2a.M S2b.M S2c.M S1a.AM S2a.AM S2b.AM S2c.AM S2s.AM S1s.AM SUBs.AM');
        Observer.Expect('validate', 'S2s.BV S1s.BV SUBs.BV S1a.BV S2a.BV S2b.BV S2c.BV S1a.AV S2a.AV S2b.AV S2c.AV S2s.AV S1s.AV SUBs.AV');
        Observer.Expect('rename', 'S2s.BR S1s.BR SUBs.BR S1a.BR S2a.BR S2b.BR S2c.BR S1a.R S2a.R S2b.R S2c.R S1a.AR S2a.AR S2b.AR S2c.AR S2s.AR S1s.AR SUBs.AR');
        Observer.Expect('delete', 'S2s.BD S1s.BD SUBs.BD S1a.BD S2a.BD S2b.BD S2c.BD S1a.D S2a.D S2b.D S2c.D S1a.AD S2a.AD S2b.AD S2c.AD S2s.AD S1s.AD SUBs.AD');
        Observer.Verify();
    end;

    [Test]
    procedure Mixed_TwoAndThree_C5()
    var
        Log: Codeunit "LT TX Count Log";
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
        Observer.Expect('insert', 'S2s.BI S1s.BI SUBs.BI S1a.BI S1b.BI S2a.BI S2b.BI S2c.BI S1a.I S1b.I S2a.I S2b.I S2c.I S1a.AI S1b.AI S2a.AI S2b.AI S2c.AI S2s.AI S1s.AI SUBs.AI');
        Observer.Expect('modify', 'S2s.BM S1s.BM SUBs.BM S1a.BM S1b.BM S2a.BM S2b.BM S2c.BM S1a.M S1b.M S2a.M S2b.M S2c.M S1a.AM S1b.AM S2a.AM S2b.AM S2c.AM S2s.AM S1s.AM SUBs.AM');
        Observer.Expect('validate', 'S2s.BV S1s.BV SUBs.BV S1a.BV S1b.BV S2a.BV S2b.BV S2c.BV S1a.AV S1b.AV S2a.AV S2b.AV S2c.AV S2s.AV S1s.AV SUBs.AV');
        Observer.Expect('rename', 'S2s.BR S1s.BR SUBs.BR S1a.BR S1b.BR S2a.BR S2b.BR S2c.BR S1a.R S1b.R S2a.R S2b.R S2c.R S1a.AR S1b.AR S2a.AR S2b.AR S2c.AR S2s.AR S1s.AR SUBs.AR');
        Observer.Expect('delete', 'S2s.BD S1s.BD SUBs.BD S1a.BD S1b.BD S2a.BD S2b.BD S2c.BD S1a.D S1b.D S2a.D S2b.D S2c.D S1a.AD S1b.AD S2a.AD S2b.AD S2c.AD S2s.AD S1s.AD SUBs.AD');
        Observer.Verify();
    end;

    [Test]
    procedure Mixed_ThreeAndThree_C6()
    var
        Log: Codeunit "LT TX Count Log";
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
        Observer.Expect('insert', 'S2s.BI S1s.BI SUBs.BI S1a.BI S1b.BI S1c.BI S2a.BI S2b.BI S2c.BI S1a.I S1b.I S1c.I S2a.I S2b.I S2c.I S1a.AI S1b.AI S1c.AI S2a.AI S2b.AI S2c.AI S2s.AI S1s.AI SUBs.AI');
        Observer.Expect('modify', 'S2s.BM S1s.BM SUBs.BM S1a.BM S1b.BM S1c.BM S2a.BM S2b.BM S2c.BM S1a.M S1b.M S1c.M S2a.M S2b.M S2c.M S1a.AM S1b.AM S1c.AM S2a.AM S2b.AM S2c.AM S2s.AM S1s.AM SUBs.AM');
        Observer.Expect('validate', 'S2s.BV S1s.BV SUBs.BV S1a.BV S1b.BV S1c.BV S2a.BV S2b.BV S2c.BV S1a.AV S1b.AV S1c.AV S2a.AV S2b.AV S2c.AV S2s.AV S1s.AV SUBs.AV');
        Observer.Expect('rename', 'S2s.BR S1s.BR SUBs.BR S1a.BR S1b.BR S1c.BR S2a.BR S2b.BR S2c.BR S1a.R S1b.R S1c.R S2a.R S2b.R S2c.R S1a.AR S1b.AR S1c.AR S2a.AR S2b.AR S2c.AR S2s.AR S1s.AR SUBs.AR');
        Observer.Expect('delete', 'S2s.BD S1s.BD SUBs.BD S1a.BD S1b.BD S1c.BD S2a.BD S2b.BD S2c.BD S1a.D S1b.D S1c.D S2a.D S2b.D S2c.D S1a.AD S1b.AD S1c.AD S2a.AD S2b.AD S2c.AD S2s.AD S1s.AD SUBs.AD');
        Observer.Verify();
    end;

}
