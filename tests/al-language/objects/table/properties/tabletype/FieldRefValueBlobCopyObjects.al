// Split from FieldRefValueBlobCopy.al (corpus restructure): the tests of this file that belong to objects/table/properties/tabletype.

codeunit 50115 "LT FieldRef Blob Copy Obj"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Reporter_TableTypeTemporary_SameHolderTwoAdds()
    var
        Observer: Codeunit "Probe Observer";
        L: Codeunit "LT BFR Lst";
        H: Codeunit "LT BFR Hold";
    begin
        H.Fill('alpha');
        L.Add(H);
        H.Fill('beta');
        L.Add(H);
        Observer.Observe('r1', L.Text(1));
        Observer.Observe('r2', L.Text(2));
        H.Fill('gamma');
        Observer.Observe('refill r1', L.Text(1));
        Observer.Observe('refill r2', L.Text(2));
        L.Add(H);
        Observer.Observe('add3 r1', L.Text(1));
        Observer.Observe('add3 r2', L.Text(2));
        Observer.Observe('add3 r3', L.Text(3));
        Observer.Expect('r1', 'hv:alpha');
        Observer.Expect('r2', 'hv:betaa');
        Observer.Expect('refill r1', 'hv:alpha');
        Observer.Expect('refill r2', 'hv:betaa');
        Observer.Expect('add3 r1', 'hv:alpha');
        Observer.Expect('add3 r2', 'hv:betaa');
        Observer.Expect('add3 r3', 'hv:gamma');
        Observer.Verify();
    end;
}
