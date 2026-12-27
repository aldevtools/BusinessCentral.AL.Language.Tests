// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-getview-method
// Scope: in-scope
// Fixtures used: Assert (60021); FilterCaptionTextFixtures.al
// Probe: measured on BC 28.5; every literal is what it produced. Other versions by the corpus CI matrix.
// Facts: GetView(true) writes captions (quoted like GetFilter) for every operator, GetView(false) ordinals.
// SetView of either gives the same count and GetFilter. Each test compares Enum and Option, quoted and unquoted captions.
// Output form: F[GetFilter] C[count] T[GetView(true)] back[after SetView] N[GetView(false)] back[after SetView].
// BC versions: 27, 28, 29

codeunit 96603 "PKL View Operators"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Fill: Codeunit "PKL Fill";

    local procedure Op(N: Integer): Text
    begin
        case N of
            1:
                exit('>%1');
            2:
                exit('>=%1');
            3:
                exit('<%1');
            4:
                exit('<=%1');
            5:
                exit('%1..');
            6:
                exit('..%1');
            7:
                exit('%1..%2');
            8:
                exit('<>%1');
            9:
                exit('<>%1&<>%2');
            10:
                exit('%1|%2');
        end;
    end;

    local procedure SetIt(var Row: Record "PKL Row"; N: Integer; IsOption: Boolean; Quote: Boolean)
    begin
        if IsOption then begin
            if Quote then
                Row.SetFilter(OptC, Op(N), Row.OptC::M1, Row.OptC::M3)
            else
                Row.SetFilter(OptC, Op(N), Row.OptC::M0, Row.OptC::M4);
        end else
            if Quote then
                Row.SetFilter(Kind, Op(N), Row.Kind::Paren, Row.Kind::Amp)
            else
                Row.SetFilter(Kind, Op(N), Row.Kind::Dup, Row.Kind::Two);
    end;

    local procedure Back(V: Text; IsOption: Boolean): Text
    var
        Row: Record "PKL Row";
    begin
        Row.SetView(V);
        if IsOption then
            exit('C[' + Format(Row.Count()) + '] F[' + Row.GetFilter(OptC) + ']');
        exit('C[' + Format(Row.Count()) + '] F[' + Row.GetFilter(Kind) + ']');
    end;

    local procedure Observe(N: Integer; IsOption: Boolean; Quote: Boolean) Out: Text
    var
        Row: Record "PKL Row";
    begin
        if IsOption then
            Fill.FillOptions()
        else
            Fill.Fill();
        SetIt(Row, N, IsOption, Quote);
        if IsOption then
            Out := 'F[' + Row.GetFilter(OptC) + ']'
        else
            Out := 'F[' + Row.GetFilter(Kind) + ']';
        Out += ' C[' + Format(Row.Count()) + ']';
        Out += ' T[' + Row.GetView(true) + '] back[' + Back(Row.GetView(true), IsOption) + ']';
        Out += ' N[' + Row.GetView(false) + '] back[' + Back(Row.GetView(false), IsOption) + ']';
    end;

    // the text BC produced: Filter is the caption form, Ordinals the number form, Count the row count
    local procedure Seen(IsOption: Boolean; Filter: Text; "Count": Integer; Ordinals: Text): Text
    var
        Name: Text;
        No: Text;
        Back: Text;
    begin
        Name := 'Kind';
        No := 'Field2';
        if IsOption then begin
            Name := 'OptC';
            No := 'Field3';
        end;
        Back := 'C[' + Format("Count") + '] F[' + Filter + ']';
        exit('F[' + Filter + '] C[' + Format("Count") + ']' +
          ' T[VERSION(1) SORTING(No.) WHERE(' + Name + '=FILTER(' + Filter + '))] back[' + Back + ']' +
          ' N[VERSION(1) SORTING(Field1) WHERE(' + No + '=1(' + Ordinals + '))] back[' + Back + ']');
    end;

    local procedure Check(N: Integer; IsOption: Boolean; Quote: Boolean; Expected: Text)
    begin
        Assert.AreEqual(Expected, Observe(N, IsOption, Quote), 'view result');
    end;

    // [SCENARIO] greater than
    [Test] procedure GreaterThan()
    begin
        Check(1, false, true, Seen(false, '>''Paren (x)''', 37, '>1'));
        Check(1, false, false, Seen(false, '>Open', 18, '>20'));
        Check(1, true, true, Seen(true, '>''Paren (x)''', 13, '>1'));
        Check(1, true, false, Seen(true, '>Plain', 14, '>0'));
    end;

    [Test] procedure GreaterOrEqual()
    begin
        Check(2, false, true, Seen(false, '>=''Paren (x)''', 38, '>=1'));
        Check(2, false, false, Seen(false, '>=Open', 19, '>=20'));
        Check(2, true, true, Seen(true, '>=''Paren (x)''', 14, '>=1'));
        Check(2, true, false, Seen(true, '>=Plain', 15, '>=0'));
    end;

    [Test] procedure LessThan()
    begin
        Check(3, false, true, Seen(false, '<''Paren (x)''', 1, '<1'));
        Check(3, false, false, Seen(false, '<Open', 20, '<20'));
        Check(3, true, true, Seen(true, '<''Paren (x)''', 1, '<1'));
        Check(3, true, false, Seen(true, '<Plain', 0, '<0'));
    end;

    [Test] procedure LessOrEqual()
    begin
        Check(4, false, true, Seen(false, '<=''Paren (x)''', 2, '<=1'));
        Check(4, false, false, Seen(false, '<=Open', 21, '<=20'));
        Check(4, true, true, Seen(true, '<=''Paren (x)''', 2, '<=1'));
        Check(4, true, false, Seen(true, '<=Plain', 1, '<=0'));
    end;

    [Test] procedure RangeFrom()
    begin
        Check(5, false, true, Seen(false, '''Paren (x)''..', 38, '1..'));
        Check(5, false, false, Seen(false, 'Open..', 19, '20..'));
        Check(5, true, true, Seen(true, '''Paren (x)''..', 14, '1..'));
        Check(5, true, false, Seen(true, 'Plain..', 15, '0..'));
    end;

    [Test] procedure RangeTo()
    begin
        Check(6, false, true, Seen(false, '..''Paren (x)''', 2, '..1'));
        Check(6, false, false, Seen(false, '..Open', 21, '..20'));
        Check(6, true, true, Seen(true, '..''Paren (x)''', 2, '..1'));
        Check(6, true, false, Seen(true, '..Plain', 1, '..0'));
    end;

    [Test] procedure Range()
    begin
        Check(7, false, true, Seen(false, '''Paren (x)''..''A&B''', 4, '1..4'));
        Check(7, false, false, Seen(false, 'Open..Two Words', 5, '20..24'));
        Check(7, true, true, Seen(true, '''Paren (x)''..''A&B''', 3, '1..3'));
        Check(7, true, false, Seen(true, 'Plain..It''s', 5, '0..4'));
    end;

    [Test] procedure NotEqual()
    begin
        Check(8, false, true, Seen(false, '<>''Paren (x)''', 38, '<>1'));
        Check(8, false, false, Seen(false, '<>Open', 38, '<>20'));
        Check(8, true, true, Seen(true, '<>''Paren (x)''', 14, '<>1'));
        Check(8, true, false, Seen(true, '<>Plain', 14, '<>0'));
    end;

    [Test] procedure TwoNotEquals()
    begin
        Check(9, false, true, Seen(false, '<>''Paren (x)''&<>''A&B''', 37, '<>1&<>4'));
        Check(9, false, false, Seen(false, '<>Open&<>Two Words', 37, '<>20&<>24'));
        Check(9, true, true, Seen(true, '<>''Paren (x)''&<>''A&B''', 13, '<>1&<>3'));
        Check(9, true, false, Seen(true, '<>Plain&<>It''s', 13, '<>0&<>4'));
    end;

    [Test] procedure Either()
    begin
        Check(10, false, true, Seen(false, '''Paren (x)''|''A&B''', 2, '1|4'));
        Check(10, false, false, Seen(false, 'Open|Two Words', 2, '20|24'));
        Check(10, true, true, Seen(true, '''Paren (x)''|''A&B''', 2, '1|3'));
        Check(10, true, false, Seen(true, 'Plain|It''s', 2, '0|4'));
    end;
}
