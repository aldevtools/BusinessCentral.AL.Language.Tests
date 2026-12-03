// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-data-type
// Scope: in-scope
// Fixtures used: LT RcA tables and seed codeunit in RcAObjects.al, Probe Observer (69160)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)

codeunit 56580 "LT RcA Iterate FindSet"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seed: Codeunit "LT RcA Seed";
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure FindSet_Iteration()
    var
        R: Record "LT RcA Main";
        Log: Text;
    begin
        Seed.Main();
        if R.FindSet() then
            repeat
                Log += Format(R.No) + ',';
            until R.Next() = 0;
        Observer.Observe('all', Log);
        Observer.Observe('nextAtEnd', Format(R.Next()));
        Observer.Observe('noAtEnd', Format(R.No));
        Observer.Observe('nextAtEndAgain', Format(R.Next()));
        Observer.Expect('all', '10,20,30,40,50,60,70,80,90,100,');
        Observer.Expect('nextAtEnd', '0');
        Observer.Expect('noAtEnd', '100');
        Observer.Expect('nextAtEndAgain', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FindSet_ForUpdate_Modify_While_Iterating()
    var
        R: Record "LT RcA Main";
        Log: Text;
    begin
        Seed.Main();
        R.SetRange(No, 20, 60);
        if R.FindSet(true) then
            repeat
                R.Amt := R.No;
                R.Modify();
                Log += Format(R.No) + ',';
            until R.Next() = 0;
        Observer.Observe('iterated', Log);
        R.Reset();
        R.SetRange(Amt, 20, 60);
        Observer.Observe('modifiedCount', Format(R.Count()));
        Observer.Expect('iterated', '20,30,40,50,60,');
        Observer.Expect('modifiedCount', '5');
        Observer.Verify();
    end;

    [Test]
    procedure FindSet_ForUpdate_Changing_Key_Field_Of_Filtered_Set()
    var
        R: Record "LT RcA Main";
        Log: Text;
    begin
        Seed.Main();
        R.SetRange(Name, 'N1', 'N5');
        if R.FindSet(true) then
            repeat
                Log += R.Name + ',';
                R.Tx := 'seen';
                R.Modify();
            until R.Next() = 0;
        Observer.Observe('iterated', Log);
        R.Reset();
        R.SetRange(Tx, 'seen');
        Observer.Observe('seen', Format(R.Count()));
        Observer.Expect('iterated', 'N10,N5,N4,N3,N2,N1,');
        Observer.Expect('seen', '6');
        Observer.Verify();
    end;

    [Test]
    procedure FindSet_Both_Args()
    var
        R: Record "LT RcA Main";
    begin
        Seed.Main();
        Observer.Observe('set', Format(R.FindSet()));
        Observer.Observe('setNo', Format(R.No));
        Observer.Observe('setTrue', Format(R.FindSet(true)));
        Observer.Observe('setTrueNo', Format(R.No));
        Observer.Observe('setFalse', Format(R.FindSet(false)));
        Observer.Observe('setFalseNo', Format(R.No));
        Observer.Expect('set', 'Yes');
        Observer.Expect('setNo', '10');
        Observer.Expect('setTrue', 'Yes');
        Observer.Expect('setTrueNo', '10');
        Observer.Expect('setFalse', 'Yes');
        Observer.Expect('setFalseNo', '10');
        Observer.Verify();
    end;
}
