// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-setfilter-method
// Scope: in-scope
// Fixtures used: Assert (60021); FilterCaptionTextFixtures.al
// Probe: measured on BC 28.5; every literal is what it produced. Other versions by the corpus CI matrix.
// Facts: captions with wildcards, @, commas and digits. A quoted caption on a TestPage filter sets no filter.
// Record.SetFilter takes an exact caption before wildcard, @ and ordinal reading, quoted or not.
// BC versions: 27, 28, 29

codeunit 96601 "PKL Wildcard Captions"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Fill: Codeunit "PKL Fill";

    // captions 1..8 are on the Enum field, 9..12 on the Option field
    local procedure Cap(C: Integer): Text
    begin
        case C of
            1, 9:
                exit('A*B');
            2, 10:
                exit('A?');
            3, 11:
                exit('a@b');
            4, 12:
                exit('12');
            5:
                exit('A,B*');
            6:
                exit('A,B?');
            7:
                exit('A,@b');
            8:
                exit('1,2');
        end;
    end;

    local procedure AllRows(): Text
    begin
        exit('1;2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;20;21;22;23;24;25;26;27;28;29;30;32;33;34;35;36;37;38;101;102;');
    end;

    local procedure OptionRows(): Text
    begin
        exit('1;2;3;4;5;6;7;8;9;10;11;12;13;14;15;');
    end;

    local procedure ReadPage(var P: TestPage "PKL List"; C: Integer; T: Text) Out: Text
    var
        n: Integer;
    begin
        if C <= 8 then begin
            P.Filter.SetFilter(Kind, T);
            Out := 'F[' + P.Filter.GetFilter(Kind) + ']';
        end else begin
            P.Filter.SetFilter(OptC, T);
            Out := 'F[' + P.Filter.GetFilter(OptC) + ']';
        end;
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

    local procedure Check(C: Integer; Quoted: Boolean; ViaPage: Boolean; Expected: Text)
    var
        Row: Record "PKL Row";
        P: TestPage "PKL List";
        T: Text;
        Out: Text;
    begin
        if C <= 8 then
            Fill.Fill()
        else
            Fill.FillOptions();
        T := Cap(C);
        if Quoted then
            T := '''' + T + '''';
        if ViaPage then begin
            P.OpenView();
            Out := ReadPage(P, C, T);
        end else begin
            if C <= 8 then begin
                Row.SetFilter(Kind, T);
                Out := 'F[' + Row.GetFilter(Kind) + ']';
            end else begin
                Row.SetFilter(OptC, T);
                Out := 'F[' + Row.GetFilter(OptC) + ']';
            end;
            Out += ' R[' + Fill.Nos(Row) + ']';
        end;
        Assert.AreEqual(Expected, Out, 'filter result');
    end;

    // [SCENARIO] TestPage, quoted caption
    [Test] procedure PageQuotedStarSetsNoFilter()
    begin Check(1, true, true, 'F[] R[' + AllRows() + ']'); end;

    [Test] procedure PageQuotedDigitsSetsNoFilter()
    begin Check(4, true, true, 'F[] R[' + AllRows() + ']'); end;

    [Test] procedure PageQuotedCommaStarSetsNoFilter()
    begin Check(5, true, true, 'F[] R[' + AllRows() + ']'); end;

    [Test] procedure PageQuotedOptionStarSetsNoFilter()
    begin Check(9, true, true, 'F[] R[' + OptionRows() + ']'); end;

    // [SCENARIO] TestPage, unquoted caption
    [Test] procedure PageUnquotedStar()
    begin Check(1, false, true, 'F[A*B] R[11;]'); end;

    [Test] procedure PageUnquotedQuestionMark()
    begin Check(2, false, true, 'F[A?] R[33;]'); end;

    [Test] procedure PageUnquotedAtSign()
    begin Check(3, false, true, 'F[a@b] R[34;]'); end;

    [Test] procedure PageUnquotedDigits()
    begin Check(4, false, true, 'F[33] R[34;]'); end;

    [Test] procedure PageUnquotedCommaStarSetsNoFilter()
    begin Check(5, false, true, 'F[] R[' + AllRows() + ']'); end;

    [Test] procedure PageUnquotedCommaDigitsSetsNoFilter()
    begin Check(8, false, true, 'F[] R[' + AllRows() + ']'); end;

    [Test] procedure PageUnquotedOptionStar()
    begin Check(9, false, true, 'F[A*B] R[10;]'); end;

    [Test] procedure PageUnquotedOptionQuestionMark()
    begin Check(10, false, true, 'F[14] R[15;]'); end;

    [Test] procedure PageUnquotedOptionAtSign()
    begin Check(11, false, true, 'F[a@b] R[14;]'); end;

    [Test] procedure PageUnquotedOptionDigits()
    begin Check(12, false, true, 'F[14] R[15;]'); end;

    // [SCENARIO] Record.SetFilter, quoted caption
    [Test] procedure RecordQuotedStarMatchesCaption()
    begin Check(1, true, false, 'F[A*B] R[11;]'); end;

    [Test] procedure RecordQuotedAtSignMatchesFirstCaseInsensitive()
    begin Check(3, true, false, 'F[A@B] R[13;]'); end;

    [Test] procedure RecordQuotedDigitsMatchesCaption()
    begin Check(4, true, false, 'F[12] R[34;]'); end;

    [Test] procedure RecordQuotedOptionStarMatchesCaption()
    begin Check(9, true, false, 'F[A*B] R[10;]'); end;

    [Test] procedure RecordQuotedOptionDigitsMatchesCaption()
    begin Check(12, true, false, 'F[12] R[15;]'); end;

    // [SCENARIO] Record.SetFilter, unquoted caption
    [Test] procedure RecordUnquotedAtSignMatchesFirstCaseInsensitive()
    begin Check(3, false, false, 'F[A@B] R[13;]'); end;

    [Test] procedure RecordUnquotedDigitsMatchesCaption()
    begin Check(4, false, false, 'F[12] R[34;]'); end;

    [Test] procedure RecordUnquotedCommaStarMatchesCaption()
    begin Check(5, false, false, 'F[A,B*] R[35;]'); end;

    [Test] procedure RecordUnquotedCommaDigitsMatchesCaption()
    begin Check(8, false, false, 'F[1,2] R[38;]'); end;

    [Test] procedure RecordUnquotedOptionDigitsMatchesCaption()
    begin Check(12, false, false, 'F[12] R[15;]'); end;
}
