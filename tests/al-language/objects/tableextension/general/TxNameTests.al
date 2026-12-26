// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-extension-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); cross-app fixtures tests/al-language-tx-* (T holds the tables N0 to N10 and the log; S1 (lower app id) and S2
//   (higher app id) extend them; T extends some of them too)
// Probe: measured on a local BC 28.5 service tier with standalone apps of the same shapes (al-runner pull request 10793).
// Facts: the names of the table extensions of one app do not change the order of their triggers; the object id does. In a tag, T, S and Z are the app of the
//   extension (the table's app, S1, S2) and the letter a to e follows the names, so "Sc Sb Sa" means the names run against the object ids. Apps run in the
//   order T, S1, S2; the extensions of one app run by ascending object id, also in the table's own app, with up to five in one app. The field triggers of
//   Validate follow the same list.
// BC versions: 27, 28, 29

codeunit 65222 "LT TX Name Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure OneApp_NamesAgainstIds_N0()
    var
        Log: Codeunit "LT TX Name Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX N0";
    begin
        Row.DeleteAll();
        Row.Init(); Row."No." := 1; Row.Name := 'a'; Log.Take();
        Row.Validate(Name, 'b'); Observer.Observe('validate', Log.Take());
        Row.Insert(true); Observer.Observe('insert', Log.Take());
        Row.Modify(true); Observer.Observe('modify', Log.Take());
        Row.Rename(2); Observer.Observe('rename', Log.Take());
        Row.Delete(true); Observer.Observe('delete', Log.Take());
        Observer.Expect('validate', '<Sc <Sb <Sa >Sc >Sb >Sa');
        Observer.Expect('insert', 'Sc Sb Sa');
        Observer.Expect('modify', 'Sc Sb Sa');
        Observer.Expect('rename', 'Sc Sb Sa');
        Observer.Expect('delete', 'Sc Sb Sa');
        Observer.Verify();
    end;

    [Test]
    procedure NamesAgainstIds_TwoAndOne_Between_N1()
    var
        Log: Codeunit "LT TX Name Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX N1";
    begin
        Row.DeleteAll();
        Row.Init(); Row."No." := 1; Row.Name := 'a'; Log.Take();
        Row.Validate(Name, 'b'); Observer.Observe('validate', Log.Take());
        Row.Insert(true); Observer.Observe('insert', Log.Take());
        Row.Modify(true); Observer.Observe('modify', Log.Take());
        Row.Rename(2); Observer.Observe('rename', Log.Take());
        Row.Delete(true); Observer.Observe('delete', Log.Take());
        Observer.Expect('validate', '<Sb <Sa <Za >Sb >Sa >Za');
        Observer.Expect('insert', 'Sb Sa Za');
        Observer.Expect('modify', 'Sb Sa Za');
        Observer.Expect('rename', 'Sb Sa Za');
        Observer.Expect('delete', 'Sb Sa Za');
        Observer.Verify();
    end;

    [Test]
    procedure NamesAgainstIds_TwoAndOne_OtherBelow_N2()
    var
        Log: Codeunit "LT TX Name Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX N2";
    begin
        Row.DeleteAll();
        Row.Init(); Row."No." := 1; Row.Name := 'a'; Log.Take();
        Row.Validate(Name, 'b'); Observer.Observe('validate', Log.Take());
        Row.Insert(true); Observer.Observe('insert', Log.Take());
        Row.Modify(true); Observer.Observe('modify', Log.Take());
        Row.Rename(2); Observer.Observe('rename', Log.Take());
        Row.Delete(true); Observer.Observe('delete', Log.Take());
        Observer.Expect('validate', '<Sb <Sa <Za >Sb >Sa >Za');
        Observer.Expect('insert', 'Sb Sa Za');
        Observer.Expect('modify', 'Sb Sa Za');
        Observer.Expect('rename', 'Sb Sa Za');
        Observer.Expect('delete', 'Sb Sa Za');
        Observer.Verify();
    end;

    [Test]
    procedure NamesAgainstIds_ThreeAndOne_Between_N3()
    var
        Log: Codeunit "LT TX Name Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX N3";
    begin
        Row.DeleteAll();
        Row.Init(); Row."No." := 1; Row.Name := 'a'; Log.Take();
        Row.Validate(Name, 'b'); Observer.Observe('validate', Log.Take());
        Row.Insert(true); Observer.Observe('insert', Log.Take());
        Row.Modify(true); Observer.Observe('modify', Log.Take());
        Row.Rename(2); Observer.Observe('rename', Log.Take());
        Row.Delete(true); Observer.Observe('delete', Log.Take());
        Observer.Expect('validate', '<Sc <Sb <Sa <Za >Sc >Sb >Sa >Za');
        Observer.Expect('insert', 'Sc Sb Sa Za');
        Observer.Expect('modify', 'Sc Sb Sa Za');
        Observer.Expect('rename', 'Sc Sb Sa Za');
        Observer.Expect('delete', 'Sc Sb Sa Za');
        Observer.Verify();
    end;

    [Test]
    procedure NamesAgainstIds_ThreeAndOne_OtherBelow_N4()
    var
        Log: Codeunit "LT TX Name Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX N4";
    begin
        Row.DeleteAll();
        Row.Init(); Row."No." := 1; Row.Name := 'a'; Log.Take();
        Row.Validate(Name, 'b'); Observer.Observe('validate', Log.Take());
        Row.Insert(true); Observer.Observe('insert', Log.Take());
        Row.Modify(true); Observer.Observe('modify', Log.Take());
        Row.Rename(2); Observer.Observe('rename', Log.Take());
        Row.Delete(true); Observer.Observe('delete', Log.Take());
        Observer.Expect('validate', '<Sc <Sb <Sa <Za >Sc >Sb >Sa >Za');
        Observer.Expect('insert', 'Sc Sb Sa Za');
        Observer.Expect('modify', 'Sc Sb Sa Za');
        Observer.Expect('rename', 'Sc Sb Sa Za');
        Observer.Expect('delete', 'Sc Sb Sa Za');
        Observer.Verify();
    end;

    [Test]
    procedure TableApp_OneAndOtherLowerId_N5()
    var
        Log: Codeunit "LT TX Name Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX N5";
    begin
        Row.DeleteAll();
        Row.Init(); Row."No." := 1; Row.Name := 'a'; Log.Take();
        Row.Validate(Name, 'b'); Observer.Observe('validate', Log.Take());
        Row.Insert(true); Observer.Observe('insert', Log.Take());
        Row.Modify(true); Observer.Observe('modify', Log.Take());
        Row.Rename(2); Observer.Observe('rename', Log.Take());
        Row.Delete(true); Observer.Observe('delete', Log.Take());
        Observer.Expect('validate', '<Ta <Za >Ta >Za');
        Observer.Expect('insert', 'Ta Za');
        Observer.Expect('modify', 'Ta Za');
        Observer.Expect('rename', 'Ta Za');
        Observer.Expect('delete', 'Ta Za');
        Observer.Verify();
    end;

    [Test]
    procedure TableApp_TwoAgainstAndOther_N6()
    var
        Log: Codeunit "LT TX Name Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX N6";
    begin
        Row.DeleteAll();
        Row.Init(); Row."No." := 1; Row.Name := 'a'; Log.Take();
        Row.Validate(Name, 'b'); Observer.Observe('validate', Log.Take());
        Row.Insert(true); Observer.Observe('insert', Log.Take());
        Row.Modify(true); Observer.Observe('modify', Log.Take());
        Row.Rename(2); Observer.Observe('rename', Log.Take());
        Row.Delete(true); Observer.Observe('delete', Log.Take());
        Observer.Expect('validate', '<Tb <Ta <Za >Tb >Ta >Za');
        Observer.Expect('insert', 'Tb Ta Za');
        Observer.Expect('modify', 'Tb Ta Za');
        Observer.Expect('rename', 'Tb Ta Za');
        Observer.Expect('delete', 'Tb Ta Za');
        Observer.Verify();
    end;

    [Test]
    procedure TableApp_ThreeAgainstAndOther_N7()
    var
        Log: Codeunit "LT TX Name Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX N7";
    begin
        Row.DeleteAll();
        Row.Init(); Row."No." := 1; Row.Name := 'a'; Log.Take();
        Row.Validate(Name, 'b'); Observer.Observe('validate', Log.Take());
        Row.Insert(true); Observer.Observe('insert', Log.Take());
        Row.Modify(true); Observer.Observe('modify', Log.Take());
        Row.Rename(2); Observer.Observe('rename', Log.Take());
        Row.Delete(true); Observer.Observe('delete', Log.Take());
        Observer.Expect('validate', '<Tc <Tb <Ta <Za >Tc >Tb >Ta >Za');
        Observer.Expect('insert', 'Tc Tb Ta Za');
        Observer.Expect('modify', 'Tc Tb Ta Za');
        Observer.Expect('rename', 'Tc Tb Ta Za');
        Observer.Expect('delete', 'Tc Tb Ta Za');
        Observer.Verify();
    end;

    [Test]
    procedure TableApp_TwoWithIdsAndOther_N8()
    var
        Log: Codeunit "LT TX Name Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX N8";
    begin
        Row.DeleteAll();
        Row.Init(); Row."No." := 1; Row.Name := 'a'; Log.Take();
        Row.Validate(Name, 'b'); Observer.Observe('validate', Log.Take());
        Row.Insert(true); Observer.Observe('insert', Log.Take());
        Row.Modify(true); Observer.Observe('modify', Log.Take());
        Row.Rename(2); Observer.Observe('rename', Log.Take());
        Row.Delete(true); Observer.Observe('delete', Log.Take());
        Observer.Expect('validate', '<Ta <Tb <Za >Ta >Tb >Za');
        Observer.Expect('insert', 'Ta Tb Za');
        Observer.Expect('modify', 'Ta Tb Za');
        Observer.Expect('rename', 'Ta Tb Za');
        Observer.Expect('delete', 'Ta Tb Za');
        Observer.Verify();
    end;

    [Test]
    procedure TableApp_FourAlone_N9()
    var
        Log: Codeunit "LT TX Name Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX N9";
    begin
        Row.DeleteAll();
        Row.Init(); Row."No." := 1; Row.Name := 'a'; Log.Take();
        Row.Validate(Name, 'b'); Observer.Observe('validate', Log.Take());
        Row.Insert(true); Observer.Observe('insert', Log.Take());
        Row.Modify(true); Observer.Observe('modify', Log.Take());
        Row.Rename(2); Observer.Observe('rename', Log.Take());
        Row.Delete(true); Observer.Observe('delete', Log.Take());
        Observer.Expect('validate', '<Td <Tc <Tb <Ta >Td >Tc >Tb >Ta');
        Observer.Expect('insert', 'Td Tc Tb Ta');
        Observer.Expect('modify', 'Td Tc Tb Ta');
        Observer.Expect('rename', 'Td Tc Tb Ta');
        Observer.Expect('delete', 'Td Tc Tb Ta');
        Observer.Verify();
    end;

    [Test]
    procedure OneAppFive_NamesAgainstIds_AndOne_N10()
    var
        Log: Codeunit "LT TX Name Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX N10";
    begin
        Row.DeleteAll();
        Row.Init(); Row."No." := 1; Row.Name := 'a'; Log.Take();
        Row.Validate(Name, 'b'); Observer.Observe('validate', Log.Take());
        Row.Insert(true); Observer.Observe('insert', Log.Take());
        Row.Modify(true); Observer.Observe('modify', Log.Take());
        Row.Rename(2); Observer.Observe('rename', Log.Take());
        Row.Delete(true); Observer.Observe('delete', Log.Take());
        Observer.Expect('validate', '<Se <Sd <Sc <Sb <Sa <Za >Se >Sd >Sc >Sb >Sa >Za');
        Observer.Expect('insert', 'Se Sd Sc Sb Sa Za');
        Observer.Expect('modify', 'Se Sd Sc Sb Sa Za');
        Observer.Expect('rename', 'Se Sd Sc Sb Sa Za');
        Observer.Expect('delete', 'Se Sd Sc Sb Sa Za');
        Observer.Verify();
    end;
}
