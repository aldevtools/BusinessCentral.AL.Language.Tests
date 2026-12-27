// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-setfilter-method
// Scope: in-scope
// Fixtures used: Assert (60021); FilterCaptionTextFixtures.al
// Probe: measured on BC 28.5; every literal is what it produced. Other versions by the corpus CI matrix.
// Facts: GetFilter writes the caption ' Lead' unquoted. Record.SetFilter trims it: it matches 'Lead' when that member
// exists, else ' Lead'. Only GetView(false) (ordinals) keeps ' Lead'.
// Output form: T[the source filter text] V[view] C[count] M[matching "No."] F[GetFilter].
// BC versions: 27, 28, 29

codeunit 96602 "PKL Leading Blank Captions"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Fill: Codeunit "PKL Fill";

    // sources: 1 OnlyE ' Lead', 2 BothE ' Lead', 3 BothE 'Lead', 4 OnlyO ' Lead', 5 BothO ' Lead', 6 BothO 'Lead'
    local procedure FieldNo(S: Integer): Integer
    begin
        case S of
            1:
                exit(2);
            2, 3:
                exit(3);
            4:
                exit(4);
            5, 6:
                exit(5);
        end;
    end;

    local procedure Value(S: Integer): Integer
    begin
        case S of
            1, 3, 4, 6:
                exit(1);
            2, 5:
                exit(2);
        end;
    end;

    local procedure SetIt(var Row: Record "PKL Lead Row"; S: Integer; Way: Integer; T: Text)
    begin
        case FieldNo(S) of
            2:
                case Way of
                    1, 8:
                        Row.SetFilter(OnlyE, T);
                    2:
                        Row.SetFilter(OnlyE, T, Row.OnlyE::Plain);
                    3:
                        Row.SetFilter(OnlyE, '%1|' + T, Row.OnlyE::Plain);
                end;
            3:
                case Way of
                    1, 8:
                        Row.SetFilter(BothE, T);
                    2:
                        Row.SetFilter(BothE, T, Row.BothE::Plain);
                    3:
                        Row.SetFilter(BothE, '%1|' + T, Row.BothE::Plain);
                end;
            4:
                case Way of
                    1, 8:
                        Row.SetFilter(OnlyO, T);
                    2:
                        Row.SetFilter(OnlyO, T, Row.OnlyO::M0);
                    3:
                        Row.SetFilter(OnlyO, '%1|' + T, Row.OnlyO::M0);
                end;
            5:
                case Way of
                    1, 8:
                        Row.SetFilter(BothO, T);
                    2:
                        Row.SetFilter(BothO, T, Row.BothO::M0);
                    3:
                        Row.SetFilter(BothO, '%1|' + T, Row.BothO::M0);
                end;
        end;
    end;

    local procedure Show(var Row: Record "PKL Lead Row"; S: Integer): Text
    var
        Ref: RecordRef;
        Out: Text;
    begin
        Out := 'C[' + Format(Row.Count()) + '] M[';
        if Row.FindSet() then
            repeat
                Out += Format(Row."No.") + ';';
            until Row.Next() = 0;
        Ref.GetTable(Row);
        exit(Out + '] F[' + Ref.Field(FieldNo(S)).GetFilter() + ']');
    end;

    // ways: 1 SetFilter(T), 2 with an unused argument, 3 '%1|' + T, 4 another FieldRef.SetFilter(T), 5 the same
    // FieldRef.SetFilter(FieldRef.GetFilter()), 6 SetView(GetView()), 7 SetView(GetView(false)), 8 quoted caption
    local procedure Check(S: Integer; Way: Integer; Expected: Text)
    var
        Row: Record "PKL Lead Row";
        Ref: RecordRef;
        Ref2: RecordRef;
        F: FieldRef;
        F2: FieldRef;
        T: Text;
        Out: Text;
    begin
        Fill.FillLead();
        Ref.Open(Database::"PKL Lead Row");
        F := Ref.Field(FieldNo(S));
        F.SetRange(Value(S));
        T := F.GetFilter();
        Out := 'T[' + T + '] ';
        case Way of
            1, 2, 3:
                SetIt(Row, S, Way, T);
            4:
                begin
                    Ref2.Open(Database::"PKL Lead Row");
                    F2 := Ref2.Field(FieldNo(S));
                    F2.SetFilter(T);
                    Ref2.SetTable(Row);
                    Row.SetView(Ref2.GetView());
                    Out += 'C[' + Format(Ref2.Count()) + '] F[' + F2.GetFilter() + ']';
                end;
            5:
                begin
                    F.SetFilter(F.GetFilter());
                    Out += 'C[' + Format(Ref.Count()) + '] F[' + F.GetFilter() + ']';
                end;
            6:
                begin
                    Out += 'V[' + Ref.GetView() + '] ';
                    Row.SetView(Ref.GetView());
                end;
            7:
                begin
                    Out += 'V[' + Ref.GetView(false) + '] ';
                    Row.SetView(Ref.GetView(false));
                end;
            8:
                begin
                    case S of
                        3, 6:
                            T := '''Lead''';
                        else
                            T := ''' Lead''';
                    end;
                    SetIt(Row, S, Way, T);
                end;
        end;
        if not (Way in [4, 5]) then
            Out += Show(Row, S);
        Assert.AreEqual(Expected, Out, 'filter result');
    end;

    // [SCENARIO] both an enum value 'Lead' and ' Lead' exist: every way of passing the text
    [Test] procedure EnumBothSetFilterTrimsToLead()
    begin Check(2, 1, 'T[ Lead] C[1] M[2;] F[Lead]'); end;

    [Test] procedure EnumBothSetFilterWithUnusedArgumentTrims()
    begin Check(2, 2, 'T[ Lead] C[1] M[2;] F[Lead]'); end;

    [Test] procedure EnumBothSetFilterAfterPlaceholderTrims()
    begin Check(2, 3, 'T[ Lead] C[2] M[1;2;] F[Plain|Lead]'); end;

    [Test] procedure EnumBothFieldRefSetFilterTrims()
    begin Check(2, 4, 'T[ Lead] C[1] F[Lead]'); end;

    [Test] procedure EnumBothFieldRefRoundTripTrims()
    begin Check(2, 5, 'T[ Lead] C[1] F[Lead]'); end;

    [Test] procedure EnumBothSetViewRoundTripTrims()
    begin Check(2, 6, 'T[ Lead] V[VERSION(1) SORTING(No.) WHERE(BothE=FILTER( Lead))] C[1] M[2;] F[Lead]'); end;

    [Test] procedure EnumBothOrdinalViewKeepsLeadingBlank()
    begin Check(2, 7, 'T[ Lead] V[VERSION(1) SORTING(Field1) WHERE(Field3=1(2))] C[1] M[3;] F[ Lead]'); end;

    [Test] procedure EnumBothQuotedCaptionTrims()
    begin Check(2, 8, 'T[ Lead] C[1] M[2;] F[Lead]'); end;

    // [SCENARIO] only ' Lead' exists, and the other sources
    [Test] procedure EnumOnlyLeadSetFilterMatches()
    begin Check(1, 1, 'T[ Lead] C[2] M[2;3;] F[ Lead]'); end;

    [Test] procedure EnumOnlyLeadOrdinalView()
    begin Check(1, 7, 'T[ Lead] V[VERSION(1) SORTING(Field1) WHERE(Field2=1(1))] C[2] M[2;3;] F[ Lead]'); end;

    [Test] procedure EnumLeadWithoutBlankSetFilter()
    begin Check(3, 1, 'T[Lead] C[1] M[2;] F[Lead]'); end;

    [Test] procedure OptionOnlyLeadSetFilterMatches()
    begin Check(4, 1, 'T[ Lead] C[2] M[2;3;] F[ Lead]'); end;

    [Test] procedure OptionBothSetFilterTrimsToLead()
    begin Check(5, 1, 'T[ Lead] C[1] M[2;] F[Lead]'); end;

    [Test] procedure OptionBothSetViewRoundTripTrims()
    begin Check(5, 6, 'T[ Lead] V[VERSION(1) SORTING(No.) WHERE(BothO=FILTER( Lead))] C[1] M[2;] F[Lead]'); end;

    [Test] procedure OptionBothOrdinalViewKeepsLeadingBlank()
    begin Check(5, 7, 'T[ Lead] V[VERSION(1) SORTING(Field1) WHERE(Field5=1(2))] C[1] M[3;] F[ Lead]'); end;

    [Test] procedure OptionLeadWithoutBlankSetFilter()
    begin Check(6, 1, 'T[Lead] C[1] M[2;] F[Lead]'); end;
}
