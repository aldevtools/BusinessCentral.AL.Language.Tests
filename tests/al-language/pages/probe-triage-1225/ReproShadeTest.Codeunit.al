codeunit 99953 "Repro Variable Lookup Test"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit "Assert";

    [Test]
    [HandlerFunctions('PickFirstHandler')]
    procedure TheLookupOnAVariableFillsTheControl()
    var
        ShadePicker: TestPage "Repro Shade Picker";
    begin
        AddShade('BLUE');
        AddShade('RED');
        ShadePicker.OpenEdit();

        ShadePicker.ShadeCode.Lookup();

        Assert.AreEqual('BLUE', ShadePicker.ShadeCode.Value(), 'Shade code');
        ShadePicker.Close();
    end;

    local procedure AddShade(ShadeCode: Code[10])
    var
        Shade: Record "Repro Shade";
    begin
        Shade."Code" := ShadeCode;
        Shade.Insert();
    end;

    [ModalPageHandler]
    procedure PickFirstHandler(var ReproShades: TestPage "Repro Shades")
    begin
        ReproShades.First();
        ReproShades.OK().Invoke();
    end;
}
