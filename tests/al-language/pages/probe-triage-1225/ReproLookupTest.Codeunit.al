codeunit 99950 "Repro Lookup Where Test"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit "Assert";
        OfferedCodes: Text;

    [Test]
    [HandlerFunctions('PickFirstHandler')]
    procedure TheLookupOffersTheUnitsOfTheItemOnly()
    var
        Line: Record "Repro Unit Line";
        LineCard: TestPage "Repro Unit Line Card";
    begin
        AddRows();
        LineCard.OpenEdit();
        LineCard.GoToKey('LINE');

        LineCard."Unit Code".Lookup();
        LineCard.OK().Invoke();

        Assert.AreEqual('BOX;PALLET;', OfferedCodes, 'Offered codes');
        Line.Get('LINE');
        Assert.AreEqual('BOX', Line."Unit Code", 'Unit Code');
    end;

    local procedure AddRows()
    var
        Line: Record "Repro Unit Line";
    begin
        AddUnit('BIKE', 'BOX');
        AddUnit('BIKE', 'PALLET');
        AddUnit('CAR', 'CRATE');
        Line."No." := 'LINE';
        Line."Item No." := 'BIKE';
        Line.Insert();
    end;

    local procedure AddUnit(ItemNo: Code[20]; UnitCode: Code[10])
    var
        ReproUnit: Record "Repro Unit";
    begin
        ReproUnit."Item No." := ItemNo;
        ReproUnit."Code" := UnitCode;
        ReproUnit.Insert();
    end;

    [ModalPageHandler]
    procedure PickFirstHandler(var ReproUnits: TestPage "Repro Units")
    begin
        OfferedCodes := '';
        if ReproUnits.First() then
            repeat
                OfferedCodes += ReproUnits."Code".Value() + ';';
            until not ReproUnits.Next();
        ReproUnits.First();
        ReproUnits.OK().Invoke();
    end;
}
