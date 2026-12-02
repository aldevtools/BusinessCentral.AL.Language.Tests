codeunit 56908 "Test BigText Clear"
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

    local procedure ShText(var Value: BigText): Text
    var
        Sub: Text;
    begin
        Value.GetSubText(Sub, 1);
        exit(Sub);
    end;

    [Test]
    procedure BigText_ClearOfACopy_KeepsTheOriginal()
    var
        Observer: Codeunit "Probe Observer";
        BigA: BigText;
        BigB: BigText;
        BigC: BigText;
    begin
        // The reporter's sequence (al-runner issue 5940).
        BigA.AddText('a');
        BigB := BigA;
        BigA.AddText('b');
        ShAddByValue(BigA);
        BigC := BigA;
        Clear(BigC);
        Observer.Observe('lengths', StrSubstNo('A=%1;B=%2;C=%3', BigA.Length(), BigB.Length(), BigC.Length()));
        Clear(BigA);
        Observer.Observe('B after Clear of A', ShText(BigB));
        Observer.Expect('lengths', 'A=2;B=1;C=0');
        Observer.Expect('B after Clear of A', 'a');
        Observer.Verify();
    end;
}
