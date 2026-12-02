// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-data-type
// Scope: in-scope
// Fixtures used: LT RcA tables and seed codeunit in RcAObjects.al, Probe Observer (69160)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)

codeunit 71501 "LT RcA Iterate"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seed: Codeunit "LT RcA Seed";
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure Next_Steps_Positive()
    var
        R: Record "LT RcA Main";
    begin
        Seed.Main();
        R.FindFirst();
        Observer.Observe('next1', Format(R.Next()));
        Observer.Observe('next1No', Format(R.No));
        Observer.Observe('next2', Format(R.Next(2)));
        Observer.Observe('next2No', Format(R.No));
        Observer.Observe('next0', Format(R.Next(0)));
        Observer.Observe('next0No', Format(R.No));
        Observer.Observe('next3', Format(R.Next(3)));
        Observer.Observe('next3No', Format(R.No));
        Observer.Observe('nextTooMany', Format(R.Next(10)));
        Observer.Observe('nextTooManyNo', Format(R.No));
        Observer.Observe('nextAtEnd', Format(R.Next(1)));
        Observer.Observe('nextAtEndNo', Format(R.No));
        Observer.Expect('next1', '1');
        Observer.Expect('next1No', '20');
        Observer.Expect('next2', '2');
        Observer.Expect('next2No', '40');
        Observer.Expect('next0', '0');
        Observer.Expect('next0No', '40');
        Observer.Expect('next3', '3');
        Observer.Expect('next3No', '70');
        Observer.Expect('nextTooMany', '3');
        Observer.Expect('nextTooManyNo', '100');
        Observer.Expect('nextAtEnd', '0');
        Observer.Expect('nextAtEndNo', '100');
        Observer.Verify();
    end;

    [Test]
    procedure Next_Steps_Negative()
    var
        R: Record "LT RcA Main";
    begin
        Seed.Main();
        R.FindLast();
        Observer.Observe('prev1', Format(R.Next(-1)));
        Observer.Observe('prev1No', Format(R.No));
        Observer.Observe('prev3', Format(R.Next(-3)));
        Observer.Observe('prev3No', Format(R.No));
        Observer.Observe('prevTooMany', Format(R.Next(-20)));
        Observer.Observe('prevTooManyNo', Format(R.No));
        R.FindFirst();
        Observer.Observe('prevAtStart', Format(R.Next(-1)));
        Observer.Observe('prevAtStartNo', Format(R.No));
        Observer.Expect('prev1', '-1');
        Observer.Expect('prev1No', '90');
        Observer.Expect('prev3', '-3');
        Observer.Expect('prev3No', '60');
        Observer.Expect('prevTooMany', '-5');
        Observer.Expect('prevTooManyNo', '10');
        Observer.Expect('prevAtStart', '0');
        Observer.Expect('prevAtStartNo', '10');
        Observer.Verify();
    end;

    [Test]
    procedure Next_Without_Current_Record()
    var
        R: Record "LT RcA Main";
    begin
        Seed.Main();
        Observer.Observe('freshNext', Format(R.Next()));
        Observer.Observe('freshNo', Format(R.No));
        R.No := 35;
        Observer.Observe('keyedNext', Format(R.Next()));
        Observer.Observe('keyedNo', Format(R.No));
        R.No := 35;
        Observer.Observe('keyedPrev', Format(R.Next(-1)));
        Observer.Observe('keyedPrevNo', Format(R.No));
        Observer.Expect('freshNext', '1');
        Observer.Expect('freshNo', '10');
        Observer.Expect('keyedNext', '1');
        Observer.Expect('keyedNo', '40');
        Observer.Expect('keyedPrev', '-1');
        Observer.Expect('keyedPrevNo', '30');
        Observer.Verify();
    end;

    [Test]
    procedure Next_After_Filtered_FindFirst()
    var
        R: Record "LT RcA Main";
    begin
        Seed.Main();
        R.SetFilter(No, '30|50|70');
        R.FindFirst();
        Observer.Observe('n1', Format(R.Next()));
        Observer.Observe('n1No', Format(R.No));
        Observer.Observe('n2', Format(R.Next()));
        Observer.Observe('n2No', Format(R.No));
        Observer.Observe('n3', Format(R.Next()));
        Observer.Observe('n3No', Format(R.No));
        Observer.Observe('p1', Format(R.Next(-1)));
        Observer.Observe('p1No', Format(R.No));
        Observer.Expect('n1', '1');
        Observer.Expect('n1No', '50');
        Observer.Expect('n2', '1');
        Observer.Expect('n2No', '70');
        Observer.Expect('n3', '0');
        Observer.Expect('n3No', '70');
        Observer.Expect('p1', '-1');
        Observer.Expect('p1No', '50');
        Observer.Verify();
    end;

    [Test]
    procedure Next_Descending()
    var
        R: Record "LT RcA Main";
        Log: Text;
    begin
        Seed.Main();
        R.Ascending(false);
        Observer.Observe('isAsc', Format(R.Ascending()));
        if R.FindSet() then
            repeat
                Log += Format(R.No) + ',';
            until R.Next() = 0;
        Observer.Observe('descIter', Log);
        R.FindFirst();
        Observer.Observe('firstNo', Format(R.No));
        Observer.Observe('prev', Format(R.Next(-1)));
        Observer.Observe('prevNo', Format(R.No));
        Observer.Expect('isAsc', 'No');
        Observer.Expect('descIter', '100,90,80,70,60,50,40,30,20,10,');
        Observer.Expect('firstNo', '100');
        Observer.Expect('prev', '0');
        Observer.Expect('prevNo', '100');
        Observer.Verify();
    end;

    [Test]
    procedure Next_Record_Modified_Or_Deleted_Underneath()
    var
        R: Record "LT RcA Main";
        Other: Record "LT RcA Main";
    begin
        Seed.Main();
        R.FindFirst();
        Other.Get(20);
        Other.Delete();
        Observer.Observe('nextSkipsDeleted', Format(R.Next()));
        Observer.Observe('nextNo', Format(R.No));
        R.Get(30);
        Other.Get(30);
        Other.Delete();
        Observer.Observe('nextAfterOwnDeleted', Format(R.Next()));
        Observer.Observe('nextAfterNo', Format(R.No));
        Observer.Expect('nextSkipsDeleted', '1');
        Observer.Expect('nextNo', '30');
        Observer.Expect('nextAfterOwnDeleted', '1');
        Observer.Expect('nextAfterNo', '40');
        Observer.Verify();
    end;

    [Test]
    procedure Next_With_Different_CurrentKey()
    var
        R: Record "LT RcA Main";
        Log: Text;
    begin
        Seed.Main();
        R.SetCurrentKey(Name);
        R.SetRange(Name, 'N1', 'N4');
        if R.FindSet() then
            repeat
                Log += R.Name + '/' + Format(R.No) + ',';
            until R.Next() = 0;
        Observer.Observe('byName', Log);
        Observer.Expect('byName', 'N1/100,N10/10,N2/90,N3/80,N4/70,');
        Observer.Verify();
    end;

    [Test]
    procedure Next_Large_Steps_And_Min_Max()
    var
        R: Record "LT RcA Main";
    begin
        Seed.Main();
        R.FindFirst();
        Observer.Observe('big', Format(R.Next(2147483647)));
        Observer.Observe('bigNo', Format(R.No));
        R.FindLast();
        Observer.Observe('small', Format(R.Next(-2147483647)));
        Observer.Observe('smallNo', Format(R.No));
        Observer.Expect('big', '9');
        Observer.Expect('bigNo', '100');
        Observer.Expect('small', '-9');
        Observer.Expect('smallNo', '10');
        Observer.Verify();
    end;
}
