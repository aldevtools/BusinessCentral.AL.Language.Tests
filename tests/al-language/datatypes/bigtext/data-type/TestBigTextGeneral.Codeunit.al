codeunit 56906 "Test BigText General"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;


    // ---- Writer SH, al-runner issue 5940: is BigText copied on assignment and on a by-value parameter?

    local procedure ShAddByValue(Value: BigText)
    begin
        Value.AddText('c');
    end;

    local procedure ShAddByVar(var Value: BigText)
    begin
        Value.AddText('v');
    end;

    local procedure ShText(var Value: BigText): Text
    var
        Sub: Text;
    begin
        Value.GetSubText(Sub, 1);
        exit(Sub);
    end;

    [Test]
    procedure BigText_Assign_CopiesTheValue()
    var
        Observer: Codeunit "Probe Observer";
        BigA: BigText;
        BigB: BigText;
    begin
        BigA.AddText('a');
        BigB := BigA;
        BigA.AddText('b');
        Observer.Observe('after A grows: A', ShText(BigA));
        Observer.Observe('after A grows: B', ShText(BigB));
        BigB.AddText('xyz');
        Observer.Observe('after B grows: A', ShText(BigA));
        Observer.Observe('after B grows: B', ShText(BigB));
        Observer.Expect('after A grows: A', 'ab');
        Observer.Expect('after A grows: B', 'a');
        Observer.Expect('after B grows: A', 'ab');
        Observer.Expect('after B grows: B', 'axyz');
        Observer.Verify();
    end;

    [Test]
    procedure BigText_Parameters_ByValueCopies_VarShares()
    var
        Observer: Codeunit "Probe Observer";
        BigA: BigText;
    begin
        BigA.AddText('a');
        ShAddByValue(BigA);
        Observer.Observe('after by-value call', ShText(BigA));
        ShAddByVar(BigA);
        Observer.Observe('after var call', ShText(BigA));
        Observer.Expect('after by-value call', 'a');
        Observer.Expect('after var call', 'av');
        Observer.Verify();
    end;
}
