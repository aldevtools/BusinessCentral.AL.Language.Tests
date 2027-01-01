// Split from P79RecordId.al (corpus restructure): the tests of this file that belong to language/operators/relational.

codeunit 50192 "LT P79 RId In Messages Lang"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure RecordId_Comparison()
    var
        Observer: Codeunit "Probe Observer";
        A: Record "LT P79 RId Code";
        B: Record "LT P79 RId Code";
        I: Record "LT P79 RId Int";
    begin
        A.DeleteAll();
        A.Code := 'A';
        A.Insert();
        B.Code := 'B';
        B.Insert();
        I.DeleteAll();
        I.No := 1;
        I.Insert();
        Observer.Observe('eq-self', Format(A.RecordId = A.RecordId));
        Observer.Observe('eq-other', Format(A.RecordId = B.RecordId));
        Observer.Observe('ne', Format(A.RecordId <> B.RecordId));
        Observer.Observe('diff-tables', Format(A.RecordId = I.RecordId));
        A.DeleteAll();
        I.DeleteAll();
        Observer.Expect('eq-self', 'Yes');
        Observer.Expect('eq-other', 'No');
        Observer.Expect('ne', 'Yes');
        Observer.Expect('diff-tables', 'No');
        Observer.Verify();
    end;
}
