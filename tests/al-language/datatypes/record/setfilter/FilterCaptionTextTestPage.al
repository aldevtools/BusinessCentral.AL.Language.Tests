// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfilter/testfilter-setfilter-method
// Scope: in-scope
// Fixtures used: Assert (60021); FilterCaptionTextFixtures.al
// Probe: measured on BC 28.5; every literal is what it produced. Other versions by the corpus CI matrix.
// Facts: TestPage Filter.SetFilter on an Enum or Option field with a caption text. A quoted caption, 'A,B' and 'Ext (x)'
// set no filter. 'Paren (x)' and 'Plain' unquoted filter. The Option caption ' Lead' filters. The page route does not change this.
// Output form: F[GetFilter] cur[current "No." (card only)] R[the "No." values from First() and Next()].
// BC versions: 27, 28, 29

codeunit 96600 "PKL TestFilter Captions"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Fill: Codeunit "PKL Fill";
        ModalCase: Integer;
        ModalOut: Text;

    local procedure CaseText(C: Integer): Text
    begin
        case C of
            1, 7, 11:
                exit('''Paren (x)''');
            2, 8:
                exit('Paren (x)');
            3, 9:
                exit('Plain');
            4:
                exit('A,B');
            5:
                exit('''Ext (x)''');
            6:
                exit('Ext (x)');
            10:
                exit(' Lead');
        end;
    end;

    local procedure AllRows(): Text
    begin
        exit('1;2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;20;21;22;23;24;25;26;27;28;29;30;32;33;34;35;36;37;38;101;102;');
    end;

    local procedure PlainRows(): Text
    begin
        exit('1;16;17;18;19;20;21;22;23;24;25;26;27;28;29;30;32;33;34;35;36;37;38;101;102;');
    end;

    local procedure ReadCard(var P: TestPage "PKL Card"; C: Integer) Out: Text
    var
        n: Integer;
    begin
        case C of
            1 .. 6:
                begin
                    P.Filter.SetFilter(Kind, CaseText(C));
                    Out := 'F[' + P.Filter.GetFilter(Kind) + ']';
                end;
            7 .. 10:
                begin
                    P.Filter.SetFilter(OptC, CaseText(C));
                    Out := 'F[' + P.Filter.GetFilter(OptC) + ']';
                end;
            11:
                begin
                    P.Filter.SetFilter(OptN, CaseText(C));
                    Out := 'F[' + P.Filter.GetFilter(OptN) + ']';
                end;
        end;
        Out += ' cur[' + P."No.".Value + ']';
        if P.First() then begin
            Out += ' R[';
            repeat
                Out += P."No.".Value + ';';
                n += 1;
            until (not P.Next()) or (n > 60);
            Out += ']';
        end else
            Out += ' R[none]';
    end;

    // the other routes use quoted and unquoted 'Paren (x)' on the Enum field (cases 1 and 2)
    local procedure ReadList(var P: TestPage "PKL List"; C: Integer) Out: Text
    var
        n: Integer;
    begin
        P.Filter.SetFilter(Kind, CaseText(C));
        Out := 'F[' + P.Filter.GetFilter(Kind) + ']';
        if P.First() then begin
            Out += ' R[';
            repeat
                Out += P."No.".Value + ';';
                n += 1;
            until (not P.Next()) or (n > 60);
            Out += ']';
        end else
            Out += ' R[none]';
    end;

    local procedure ReadPart(var P: TestPage "PKL Host"; C: Integer) Out: Text
    var
        n: Integer;
    begin
        P.Lines.Filter.SetFilter(Kind, CaseText(C));
        Out := 'F[' + P.Lines.Filter.GetFilter(Kind) + ']';
        if P.Lines.First() then begin
            Out += ' R[';
            repeat
                Out += P.Lines."No.".Value + ';';
                n += 1;
            until (not P.Lines.Next()) or (n > 60);
            Out += ']';
        end else
            Out += ' R[none]';
    end;

    local procedure ReadModal(var P: TestPage "PKL Modal"; C: Integer) Out: Text
    var
        n: Integer;
    begin
        P.Filter.SetFilter(Kind, CaseText(C));
        Out := 'F[' + P.Filter.GetFilter(Kind) + ']';
        if P.First() then begin
            Out += ' R[';
            repeat
                Out += P."No.".Value + ';';
                n += 1;
            until (not P.Next()) or (n > 60);
            Out += ']';
        end else
            Out += ' R[none]';
    end;

    local procedure ReadFind(var P: TestPage "PKL Find List"; C: Integer) Out: Text
    var
        n: Integer;
    begin
        P.Filter.SetFilter(Kind, CaseText(C));
        Out := 'F[' + P.Filter.GetFilter(Kind) + ']';
        if P.First() then begin
            Out += ' R[';
            repeat
                Out += P."No.".Value + ';';
                n += 1;
            until (not P.Next()) or (n > 60);
            Out += ']';
        end else
            Out += ' R[none]';
    end;

    local procedure ReadNoCtl(var P: TestPage "PKL NoCtl List"; C: Integer) Out: Text
    var
        n: Integer;
    begin
        P.Filter.SetFilter(Kind, CaseText(C));
        Out := 'F[' + P.Filter.GetFilter(Kind) + ']';
        if P.First() then begin
            Out += ' R[';
            repeat
                Out += P."No.".Value + ';';
                n += 1;
            until (not P.Next()) or (n > 60);
            Out += ']';
        end else
            Out += ' R[none]';
    end;

    // routes: 1 card view, 2 card edit, 3 card new, 4 part view, 5 part edit, 6 modal, 7 list edit, 8 list new,
    // 9 list with OnFindRecord view, 10 the same edit, 11 list without a control on the field
    local procedure Check(Route: Integer; C: Integer; Expected: Text)
    var
        Card: TestPage "PKL Card";
        List: TestPage "PKL List";
        Host: TestPage "PKL Host";
        Find: TestPage "PKL Find List";
        NoCtl: TestPage "PKL NoCtl List";
        Out: Text;
    begin
        Fill.FillMixed();
        case Route of
            1:
                begin
                    Card.OpenView();
                    Out := ReadCard(Card, C);
                end;
            2:
                begin
                    Card.OpenEdit();
                    Out := ReadCard(Card, C);
                end;
            3:
                begin
                    Card.OpenNew();
                    Out := ReadCard(Card, C);
                end;
            4:
                begin
                    Host.OpenView();
                    Out := ReadPart(Host, C);
                end;
            5:
                begin
                    Host.OpenEdit();
                    Out := ReadPart(Host, C);
                end;
            6:
                begin
                    ModalCase := C;
                    Page.RunModal(Page::"PKL Modal");
                    Out := ModalOut;
                end;
            7:
                begin
                    List.OpenEdit();
                    Out := ReadList(List, C);
                end;
            8:
                begin
                    List.OpenNew();
                    Out := ReadList(List, C);
                end;
            9:
                begin
                    Find.OpenView();
                    Out := ReadFind(Find, C);
                end;
            10:
                begin
                    Find.OpenEdit();
                    Out := ReadFind(Find, C);
                end;
            11:
                begin
                    NoCtl.OpenView();
                    Out := ReadNoCtl(NoCtl, C);
                end;
        end;
        Assert.AreEqual(Expected, Out, 'TestPage filter result');
    end;

    [ModalPageHandler]
    procedure ModalHandler(var P: TestPage "PKL Modal")
    begin
        ModalOut := ReadModal(P, ModalCase);
    end;

    // [SCENARIO] card in view mode: every caption text
    [Test] procedure CardViewQuotedEnumParenSetsNoFilter()
    begin Check(1, 1, 'F[] cur[1] R[' + AllRows() + ']'); end;

    [Test] procedure CardViewUnquotedEnumParenFilters()
    begin Check(1, 2, 'F[''Paren (x)''] cur[2] R[2;]'); end;

    [Test] procedure CardViewUnquotedEnumPlainFilters()
    begin Check(1, 3, 'F[Plain] cur[1] R[1;]'); end;

    [Test] procedure CardViewUnquotedEnumCommaSetsNoFilter()
    begin Check(1, 4, 'F[] cur[1] R[' + AllRows() + ']'); end;

    [Test] procedure CardViewQuotedExtensionValueSetsNoFilter()
    begin Check(1, 5, 'F[] cur[1] R[' + AllRows() + ']'); end;

    [Test] procedure CardViewUnquotedExtensionValueSetsNoFilter()
    begin Check(1, 6, 'F[] cur[1] R[' + AllRows() + ']'); end;

    [Test] procedure CardViewQuotedOptionParenSetsNoFilter()
    begin Check(1, 7, 'F[] cur[1] R[' + AllRows() + ']'); end;

    [Test] procedure CardViewUnquotedOptionParenFilters()
    begin Check(1, 8, 'F[''Paren (x)''] cur[2] R[2;]'); end;

    [Test] procedure CardViewUnquotedOptionPlainFilters()
    begin Check(1, 9, 'F[Plain] cur[1] R[' + PlainRows() + ']'); end;

    [Test] procedure CardViewOptionLeadingBlankFilters()
    begin Check(1, 10, 'F[ Lead] cur[8] R[8;]'); end;

    [Test] procedure CardViewQuotedMemberNamedParenSetsNoFilter()
    begin Check(1, 11, 'F[] cur[1] R[' + AllRows() + ']'); end;

    // [SCENARIO] every other route: quoted 'Paren (x)' sets no filter, unquoted filters
    [Test] procedure CardEditQuotedParenSetsNoFilter()
    begin Check(2, 1, 'F[] cur[1] R[' + AllRows() + ']'); end;

    [Test] procedure CardEditUnquotedParenFilters()
    begin Check(2, 2, 'F[''Paren (x)''] cur[2] R[2;]'); end;

    [Test] procedure CardNewQuotedParenSetsNoFilter()
    begin Check(3, 1, 'F[] cur[1] R[' + AllRows() + ']'); end;

    [Test] procedure CardNewUnquotedParenFilters()
    begin Check(3, 2, 'F[''Paren (x)''] cur[2] R[2;]'); end;

    [Test] procedure PartViewQuotedParenSetsNoFilter()
    begin Check(4, 1, 'F[] R[' + AllRows() + '0;]'); end;

    [Test] procedure PartViewUnquotedParenFilters()
    begin Check(4, 2, 'F[''Paren (x)''] R[2;0;]'); end;

    [Test] procedure PartEditQuotedParenSetsNoFilter()
    begin Check(5, 1, 'F[] R[' + AllRows() + '0;]'); end;

    [Test] procedure PartEditUnquotedParenFilters()
    begin Check(5, 2, 'F[''Paren (x)''] R[2;0;]'); end;

    [Test] [HandlerFunctions('ModalHandler')] procedure ModalQuotedParenSetsNoFilter()
    begin Check(6, 1, 'F[] R[' + AllRows() + '0;]'); end;

    [Test] [HandlerFunctions('ModalHandler')] procedure ModalUnquotedParenFilters()
    begin Check(6, 2, 'F[''Paren (x)''] R[2;0;]'); end;

    [Test] procedure ListEditQuotedParenSetsNoFilter()
    begin Check(7, 1, 'F[] R[' + AllRows() + '0;]'); end;

    [Test] procedure ListEditUnquotedParenFilters()
    begin Check(7, 2, 'F[''Paren (x)''] R[2;0;]'); end;

    [Test] procedure ListNewQuotedParenSetsNoFilter()
    begin Check(8, 1, 'F[] R[' + AllRows() + '0;]'); end;

    [Test] procedure ListNewUnquotedParenFilters()
    begin Check(8, 2, 'F[''Paren (x)''] R[2;0;]'); end;

    [Test] procedure FindListViewQuotedParenSetsNoFilter()
    begin Check(9, 1, 'F[] R[' + AllRows() + ']'); end;

    [Test] procedure FindListViewUnquotedParenFilters()
    begin Check(9, 2, 'F[''Paren (x)''] R[2;]'); end;

    [Test] procedure FindListEditQuotedParenSetsNoFilter()
    begin Check(10, 1, 'F[] R[' + AllRows() + '0;]'); end;

    [Test] procedure FindListEditUnquotedParenFilters()
    begin Check(10, 2, 'F[''Paren (x)''] R[2;0;]'); end;

    [Test] procedure NoControlQuotedParenSetsNoFilter()
    begin Check(11, 1, 'F[] R[' + AllRows() + ']'); end;

    [Test] procedure NoControlUnquotedParenFilters()
    begin Check(11, 2, 'F[''Paren (x)''] R[2;]'); end;
}
