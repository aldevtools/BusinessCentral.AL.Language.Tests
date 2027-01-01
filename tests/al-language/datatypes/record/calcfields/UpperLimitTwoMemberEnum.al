// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-calcformula-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// local object: the CalcFormula with upperlimit() and the number of members of the Enum are what the test measures.
// Area: field(upperlimit(F)) over an Enum FlowFilter whose Enum has two members only, so that a list of both names the whole Enum.
// Nearby: objects/table/properties/calcformula/FFMSumAvgTests.Codeunit.al (an Enum of three members, one of them filtered)

enum 93007 "REC UpperLimit Two"
{
    Extensible = false;
    value(0; First) { }
    value(1; Second) { }
}

table 93007 "REC UpperLimit Detail"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Kind; Enum "REC UpperLimit Two") { }
        field(3; Amt; Decimal) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

table 93008 "REC UpperLimit Header"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; Code; Code[10]) { }
        field(2; KindF; Enum "REC UpperLimit Two") { FieldClass = FlowFilter; }
        field(3; Total; Decimal) { FieldClass = FlowField; CalcFormula = sum("REC UpperLimit Detail".Amt where(Kind = field(upperlimit(KindF)))); }
    }

    keys
    {
        key(PK; Code) { Clustered = true; }
    }
}

codeunit 93007 "REC UpperLimit Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure FlowFieldSum_UpperLimitOfTwoMemberEnum_EveryFilter()
    // CLAIM: the sum of a FlowField with field(upperlimit(F)), F of an Enum of two members, for no filter, each member, both members and none.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-calcformula-property
    var
        H: Record "REC UpperLimit Header";
    begin
        Initialize();
        H.Get('H1');
        Observer.Observe('not set', Total(H));
        H.SetRange(KindF, H.KindF::First);
        Observer.Observe('First', Total(H));
        H.SetRange(KindF, H.KindF::Second);
        Observer.Observe('Second', Total(H));
        H.SetFilter(KindF, '%1|%2', H.KindF::First, H.KindF::Second);
        Observer.Observe('First|Second', Total(H));
        H.SetRange(KindF, H.KindF::First, H.KindF::Second);
        Observer.Observe('First..Second', Total(H));
        H.SetFilter(KindF, '<>%1', H.KindF::First);
        Observer.Observe('<>First', Total(H));
        H.SetFilter(KindF, '<>%1', H.KindF::Second);
        Observer.Observe('<>Second', Total(H));
        Observer.Expect('not set', '3');
        Observer.Expect('First', '1');
        Observer.Expect('Second', '3');
        Observer.Expect('First|Second', '3');
        Observer.Expect('First..Second', '3');
        Observer.Expect('<>First', 'Error: The filter expression "<>First" applied to the field KindF in the REC UpperLimit Header table results in more than one range.');
        Observer.Expect('<>Second', 'Error: The filter expression "<>Second" applied to the field KindF in the REC UpperLimit Header table results in more than one range.');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSum_UpperLimitOfTwoMemberEnum_ReversedList()
    // CLAIM: the same sum when the filter names both members, the second one first.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-calcformula-property
    var
        H: Record "REC UpperLimit Header";
    begin
        Initialize();
        H.Get('H1');
        H.SetFilter(KindF, '%1|%2', H.KindF::Second, H.KindF::First);
        Observer.Observe('Second|First', Total(H));
        Observer.Expect('Second|First', '3');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryCalc(var H: Record "REC UpperLimit Header")
    begin
        H.CalcFields(Total);
    end;

    local procedure Total(var H: Record "REC UpperLimit Header"): Text
    begin
        ClearLastError();
        if not TryCalc(H) then
            exit('Error: ' + GetLastErrorText());
        exit(Format(H.Total, 0, 9));
    end;

    local procedure Initialize()
    var
        D: Record "REC UpperLimit Detail";
        H: Record "REC UpperLimit Header";
    begin
        D.DeleteAll();
        H.DeleteAll();
        D."Entry No." := 1;
        D.Kind := D.Kind::First;
        D.Amt := 1;
        D.Insert();
        D."Entry No." := 2;
        D.Kind := D.Kind::Second;
        D.Amt := 2;
        D.Insert();
        H.Code := 'H1';
        H.Insert();
    end;
}
