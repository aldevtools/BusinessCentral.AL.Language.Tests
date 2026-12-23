// Split from ProbeTypeFormsAndFilters.al (corpus restructure): the tests of this file that belong to language/operators/relational.

codeunit 50145 "Probe Type Forms Lang"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure OptionArray_DefaultAssignCompare()
    var
        Kinds: array[3] of Option "None",Released,FirmPlanned,Purchase;
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('untouched1', Format(Kinds[1]));
        Observer.Observe('untouched1Int', Format(Kinds[1], 0, 2));
        Kinds[2] := Kinds[2]::Purchase;
        Observer.Observe('assigned2', Format(Kinds[2]));
        Observer.Observe('assigned2Int', Format(Kinds[2], 0, 2));
        Observer.Observe('equalsMember', Format(Kinds[2] = Kinds[2]::Purchase));
        Observer.Observe('differs', Format(Kinds[1] = Kinds[2]));
        Kinds[3] := Kinds[2];
        Observer.Observe('copied3', Format(Kinds[3]));
        Observer.Expect('untouched1', 'None');
        Observer.Expect('untouched1Int', '0');
        Observer.Expect('assigned2', 'Purchase');
        Observer.Expect('assigned2Int', '3');
        Observer.Expect('equalsMember', 'Yes');
        Observer.Expect('differs', 'No');
        Observer.Expect('copied3', 'Purchase');
        Observer.Verify();
    end;
}
