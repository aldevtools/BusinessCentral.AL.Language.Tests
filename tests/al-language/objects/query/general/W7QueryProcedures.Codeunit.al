// Batch 7 probes: query variables, OnBeforeOpen with statements, DataAccessIntent, AboutTitle and AboutText on a query. Observe only.
codeunit 68513 "W7 Query Procedures"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure QueryVariables_LiveAsLongAsTheQueryVariable()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "W7 Q Vars";
        Other: Query "W7 Q Vars";
    begin
        Observer.Observe('first bump', Format(Q.Bump()));
        Observer.Observe('second bump', Format(Q.Bump()));
        Observer.Observe('other variable bump', Format(Other.Bump()));
        Clear(Q);
        Observer.Observe('bump after clear', Format(Q.Bump()));
        Observer.Observe('bump again', Format(Q.Bump()));
        Observer.Expect('first bump', '1');
        Observer.Expect('second bump', '2');
        Observer.Expect('other variable bump', '1');
        Observer.Expect('bump after clear', '1');
        Observer.Expect('bump again', '2');
        Observer.Verify();
    end;
}
