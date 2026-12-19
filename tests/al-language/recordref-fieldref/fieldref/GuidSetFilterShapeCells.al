// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-setfilter-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); table "GSL Row" (94000) and codeunit "GSL Helper" (94001) of GuidSetFilterTextCells.al;
//   own helper codeunits 94021 (Record) and 94022 (FieldRef), test codeunits 94023 (Record) and 94024 (FieldRef)
// local object: the two rows of "GSL Helper".Seed (Id 1 holds the null Guid, Id 2 holds {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}).
// Probe (al-runner issue 6924, round 4 of the runner change for GuidSetFilterTextCells.al): measured on BC 27.5, 28.5 and 29.0 (the same on all).
//   Record.SetFilter(G, ...) and FieldRef.SetFilter(...) on a Guid field give the same result in every cell. Each cell records
//   "ok: <GetFilter of G> n=<Count>" or "E: <GetLastErrorText> | <GetLastErrorCode>" from a TryFunction.
// P1: '%1|%2' where one value is the text XY, held in a Text variable, a Code[50] variable or a text literal, and the other value is a Guid
//   variable, a Text variable, a Code[50] variable, a text literal or another XY (every pair of XY sources except two literals), in either position.
// P2: '%1|%2' with values padded by blanks: two at both ends (B22), one at the start only (B10), one at the end only (B01); Text variable,
//   Code[50] variable, text literal; both values padded, only the first, only the second; B22 next to a Guid variable in both positions.
// P3: '%1|%2' with values without braces (Nb), in lower case with braces (Lo) and in lower case without braces (Ln); Text variable, Code[50]
//   variable, text literal; both values changed, only the first, only the second.
// P4: '%1|%2' with Label values padded by one or two blanks, next to a padded Label, a Guid variable or a Text variable.
// S4: '%1' and '<>%1' with a Label as the single value: the Guid padded by none, one blank at both ends, two at both ends, one at the start,
//   one at the end; the null Guid padded by one blank; the Label XY. S4_LabelLens: StrLen of the padded Labels (the Label keeps its blanks).
// S5: '%1' and '<>%1' with letter or digit texts of other lengths (A, ABC, ABCD, ABCDE, ABCDEFGH, GHIJ, Z, 31 and 33 hex letters, 32 characters
//   with a G, the digits 1, 12, 12345678, 31 hex digits); Text variable, Code[50] variable, text literal.
// S6: '%1' and '<>%1' with 32 hex characters without hyphens or braces in lower case (digits, letters only, a mix); same sources.
// Facts (measured): every pair of the sources above is accepted and gives {null Guid}|{Guid} with both rows counted when the values are the
//   Guid text with braces after any of: blanks at either end or both (any count), no braces, lower case, no braces and lower case, from a
//   Text variable, a Code[50] variable or a text literal, and a Label padded by blanks. As soon as one value of a pair is the text XY (any
//   source, any position, XY next to XY from variables or with one literal) the call raises InvalidGuidFormat. A single Label padded by blanks is read as the Guid (one or two
//   blanks, at the start, the end or both). The Label XY, and every letter or digit text of the S5 list, raise InvalidGuidFormat in '%1' and
//   '<>%1' alike, also 31 and 33 hex letters and 32 characters with a G. 32 hex characters in lower case are read as the Guid whatever the
//   case (digits, mixed); 32 lower-case hex letters give the Guid ABCDEFAB-CDEF-ABCD-EFAB-CDEFABCDEFAB (no error): '%1' selects no row,
//   '<>%1' both rows.
// BC versions: 27, 28, 29 by CI

codeunit 94021 "GSL Shape Record Helper"
{
    local procedure Outcome(Ok: Boolean; Filter: Text; N: Integer): Text
    var
        Result: Text;
    begin
        if Ok then
            Result := 'ok: ' + Filter + ' n=' + Format(N)
        else
            Result := 'E: ' + GetLastErrorText() + ' | ' + GetLastErrorCode();
        ClearLastError();
        exit(Result);
    end;

    local procedure RecOutcome(Ok: Boolean; var R: Record "GSL Row"): Text
    begin
        if Ok then
            exit(Outcome(true, R.GetFilter(G), R.Count()));
        exit(Outcome(false, '', 0));
    end;

    [TryFunction]
    local procedure TryRecP1_XyTxt_GuidVar(var R: Record "GSL Row")
    var
        V1: Text;
        V2: Guid;
    begin
        V1 := 'XY';
        Evaluate(V2, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        R.SetFilter(G, '%1|%2', V1, V2);
    end;

    procedure RecP1_XyTxt_GuidVar(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP1_XyTxt_GuidVar(R), R));
    end;

    [TryFunction]
    local procedure TryRecP1_GuidVar_XyTxt(var R: Record "GSL Row")
    var
        V1: Guid;
        V2: Text;
    begin
        Evaluate(V1, '{00000000-0000-0000-0000-000000000000}');
        V2 := 'XY';
        R.SetFilter(G, '%1|%2', V1, V2);
    end;

    procedure RecP1_GuidVar_XyTxt(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP1_GuidVar_XyTxt(R), R));
    end;

    [TryFunction]
    local procedure TryRecP1_XyTxt_Txt(var R: Record "GSL Row")
    var
        V1: Text;
        V2: Text;
    begin
        V1 := 'XY';
        V2 := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        R.SetFilter(G, '%1|%2', V1, V2);
    end;

    procedure RecP1_XyTxt_Txt(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP1_XyTxt_Txt(R), R));
    end;

    [TryFunction]
    local procedure TryRecP1_Txt_XyTxt(var R: Record "GSL Row")
    var
        V1: Text;
        V2: Text;
    begin
        V1 := '{00000000-0000-0000-0000-000000000000}';
        V2 := 'XY';
        R.SetFilter(G, '%1|%2', V1, V2);
    end;

    procedure RecP1_Txt_XyTxt(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP1_Txt_XyTxt(R), R));
    end;

    [TryFunction]
    local procedure TryRecP1_XyTxt_Code(var R: Record "GSL Row")
    var
        V1: Text;
        V2: Code[50];
    begin
        V1 := 'XY';
        V2 := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        R.SetFilter(G, '%1|%2', V1, V2);
    end;

    procedure RecP1_XyTxt_Code(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP1_XyTxt_Code(R), R));
    end;

    [TryFunction]
    local procedure TryRecP1_Code_XyTxt(var R: Record "GSL Row")
    var
        V1: Code[50];
        V2: Text;
    begin
        V1 := '{00000000-0000-0000-0000-000000000000}';
        V2 := 'XY';
        R.SetFilter(G, '%1|%2', V1, V2);
    end;

    procedure RecP1_Code_XyTxt(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP1_Code_XyTxt(R), R));
    end;

    [TryFunction]
    local procedure TryRecP1_XyTxt_Lit(var R: Record "GSL Row")
    var
        V1: Text;
    begin
        V1 := 'XY';
        R.SetFilter(G, '%1|%2', V1, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
    end;

    procedure RecP1_XyTxt_Lit(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP1_XyTxt_Lit(R), R));
    end;

    [TryFunction]
    local procedure TryRecP1_Lit_XyTxt(var R: Record "GSL Row")
    var
        V2: Text;
    begin
        V2 := 'XY';
        R.SetFilter(G, '%1|%2', '{00000000-0000-0000-0000-000000000000}', V2);
    end;

    procedure RecP1_Lit_XyTxt(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP1_Lit_XyTxt(R), R));
    end;

    [TryFunction]
    local procedure TryRecP1_XyCode_GuidVar(var R: Record "GSL Row")
    var
        V1: Code[50];
        V2: Guid;
    begin
        V1 := 'XY';
        Evaluate(V2, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        R.SetFilter(G, '%1|%2', V1, V2);
    end;

    procedure RecP1_XyCode_GuidVar(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP1_XyCode_GuidVar(R), R));
    end;

    [TryFunction]
    local procedure TryRecP1_GuidVar_XyCode(var R: Record "GSL Row")
    var
        V1: Guid;
        V2: Code[50];
    begin
        Evaluate(V1, '{00000000-0000-0000-0000-000000000000}');
        V2 := 'XY';
        R.SetFilter(G, '%1|%2', V1, V2);
    end;

    procedure RecP1_GuidVar_XyCode(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP1_GuidVar_XyCode(R), R));
    end;

    [TryFunction]
    local procedure TryRecP1_XyCode_Txt(var R: Record "GSL Row")
    var
        V1: Code[50];
        V2: Text;
    begin
        V1 := 'XY';
        V2 := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        R.SetFilter(G, '%1|%2', V1, V2);
    end;

    procedure RecP1_XyCode_Txt(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP1_XyCode_Txt(R), R));
    end;

    [TryFunction]
    local procedure TryRecP1_Txt_XyCode(var R: Record "GSL Row")
    var
        V1: Text;
        V2: Code[50];
    begin
        V1 := '{00000000-0000-0000-0000-000000000000}';
        V2 := 'XY';
        R.SetFilter(G, '%1|%2', V1, V2);
    end;

    procedure RecP1_Txt_XyCode(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP1_Txt_XyCode(R), R));
    end;

    [TryFunction]
    local procedure TryRecP1_XyCode_Code(var R: Record "GSL Row")
    var
        V1: Code[50];
        V2: Code[50];
    begin
        V1 := 'XY';
        V2 := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        R.SetFilter(G, '%1|%2', V1, V2);
    end;

    procedure RecP1_XyCode_Code(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP1_XyCode_Code(R), R));
    end;

    [TryFunction]
    local procedure TryRecP1_Code_XyCode(var R: Record "GSL Row")
    var
        V1: Code[50];
        V2: Code[50];
    begin
        V1 := '{00000000-0000-0000-0000-000000000000}';
        V2 := 'XY';
        R.SetFilter(G, '%1|%2', V1, V2);
    end;

    procedure RecP1_Code_XyCode(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP1_Code_XyCode(R), R));
    end;

    [TryFunction]
    local procedure TryRecP1_XyCode_Lit(var R: Record "GSL Row")
    var
        V1: Code[50];
    begin
        V1 := 'XY';
        R.SetFilter(G, '%1|%2', V1, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
    end;

    procedure RecP1_XyCode_Lit(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP1_XyCode_Lit(R), R));
    end;

    [TryFunction]
    local procedure TryRecP1_Lit_XyCode(var R: Record "GSL Row")
    var
        V2: Code[50];
    begin
        V2 := 'XY';
        R.SetFilter(G, '%1|%2', '{00000000-0000-0000-0000-000000000000}', V2);
    end;

    procedure RecP1_Lit_XyCode(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP1_Lit_XyCode(R), R));
    end;

    [TryFunction]
    local procedure TryRecP1_XyLit_GuidVar(var R: Record "GSL Row")
    var
        V2: Guid;
    begin
        Evaluate(V2, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        R.SetFilter(G, '%1|%2', 'XY', V2);
    end;

    procedure RecP1_XyLit_GuidVar(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP1_XyLit_GuidVar(R), R));
    end;

    [TryFunction]
    local procedure TryRecP1_GuidVar_XyLit(var R: Record "GSL Row")
    var
        V1: Guid;
    begin
        Evaluate(V1, '{00000000-0000-0000-0000-000000000000}');
        R.SetFilter(G, '%1|%2', V1, 'XY');
    end;

    procedure RecP1_GuidVar_XyLit(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP1_GuidVar_XyLit(R), R));
    end;

    [TryFunction]
    local procedure TryRecP1_XyLit_Txt(var R: Record "GSL Row")
    var
        V2: Text;
    begin
        V2 := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        R.SetFilter(G, '%1|%2', 'XY', V2);
    end;

    procedure RecP1_XyLit_Txt(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP1_XyLit_Txt(R), R));
    end;

    [TryFunction]
    local procedure TryRecP1_Txt_XyLit(var R: Record "GSL Row")
    var
        V1: Text;
    begin
        V1 := '{00000000-0000-0000-0000-000000000000}';
        R.SetFilter(G, '%1|%2', V1, 'XY');
    end;

    procedure RecP1_Txt_XyLit(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP1_Txt_XyLit(R), R));
    end;

    [TryFunction]
    local procedure TryRecP1_XyLit_Code(var R: Record "GSL Row")
    var
        V2: Code[50];
    begin
        V2 := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        R.SetFilter(G, '%1|%2', 'XY', V2);
    end;

    procedure RecP1_XyLit_Code(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP1_XyLit_Code(R), R));
    end;

    [TryFunction]
    local procedure TryRecP1_Code_XyLit(var R: Record "GSL Row")
    var
        V1: Code[50];
    begin
        V1 := '{00000000-0000-0000-0000-000000000000}';
        R.SetFilter(G, '%1|%2', V1, 'XY');
    end;

    procedure RecP1_Code_XyLit(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP1_Code_XyLit(R), R));
    end;

    [TryFunction]
    local procedure TryRecP1_XyLit_Lit(var R: Record "GSL Row")
    begin
        R.SetFilter(G, '%1|%2', 'XY', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
    end;

    procedure RecP1_XyLit_Lit(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP1_XyLit_Lit(R), R));
    end;

    [TryFunction]
    local procedure TryRecP1_Lit_XyLit(var R: Record "GSL Row")
    begin
        R.SetFilter(G, '%1|%2', '{00000000-0000-0000-0000-000000000000}', 'XY');
    end;

    procedure RecP1_Lit_XyLit(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP1_Lit_XyLit(R), R));
    end;

    [TryFunction]
    local procedure TryRecP1_XyTxt_XyTxt(var R: Record "GSL Row")
    var
        V1: Text;
        V2: Text;
    begin
        V1 := 'XY';
        V2 := 'XY';
        R.SetFilter(G, '%1|%2', V1, V2);
    end;

    procedure RecP1_XyTxt_XyTxt(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP1_XyTxt_XyTxt(R), R));
    end;

    [TryFunction]
    local procedure TryRecP1_XyTxt_XyCode(var R: Record "GSL Row")
    var
        V1: Text;
        V2: Code[50];
    begin
        V1 := 'XY';
        V2 := 'XY';
        R.SetFilter(G, '%1|%2', V1, V2);
    end;

    procedure RecP1_XyTxt_XyCode(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP1_XyTxt_XyCode(R), R));
    end;

    [TryFunction]
    local procedure TryRecP1_XyTxt_XyLit(var R: Record "GSL Row")
    var
        V1: Text;
    begin
        V1 := 'XY';
        R.SetFilter(G, '%1|%2', V1, 'XY');
    end;

    procedure RecP1_XyTxt_XyLit(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP1_XyTxt_XyLit(R), R));
    end;

    [TryFunction]
    local procedure TryRecP1_XyCode_XyTxt(var R: Record "GSL Row")
    var
        V1: Code[50];
        V2: Text;
    begin
        V1 := 'XY';
        V2 := 'XY';
        R.SetFilter(G, '%1|%2', V1, V2);
    end;

    procedure RecP1_XyCode_XyTxt(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP1_XyCode_XyTxt(R), R));
    end;

    [TryFunction]
    local procedure TryRecP1_XyCode_XyCode(var R: Record "GSL Row")
    var
        V1: Code[50];
        V2: Code[50];
    begin
        V1 := 'XY';
        V2 := 'XY';
        R.SetFilter(G, '%1|%2', V1, V2);
    end;

    procedure RecP1_XyCode_XyCode(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP1_XyCode_XyCode(R), R));
    end;

    [TryFunction]
    local procedure TryRecP1_XyCode_XyLit(var R: Record "GSL Row")
    var
        V1: Code[50];
    begin
        V1 := 'XY';
        R.SetFilter(G, '%1|%2', V1, 'XY');
    end;

    procedure RecP1_XyCode_XyLit(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP1_XyCode_XyLit(R), R));
    end;

    [TryFunction]
    local procedure TryRecP1_XyLit_XyTxt(var R: Record "GSL Row")
    var
        V2: Text;
    begin
        V2 := 'XY';
        R.SetFilter(G, '%1|%2', 'XY', V2);
    end;

    procedure RecP1_XyLit_XyTxt(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP1_XyLit_XyTxt(R), R));
    end;

    [TryFunction]
    local procedure TryRecP1_XyLit_XyCode(var R: Record "GSL Row")
    var
        V2: Code[50];
    begin
        V2 := 'XY';
        R.SetFilter(G, '%1|%2', 'XY', V2);
    end;

    procedure RecP1_XyLit_XyCode(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP1_XyLit_XyCode(R), R));
    end;

    [TryFunction]
    local procedure TryRecP2_TxtB22_TxtB22(var R: Record "GSL Row")
    var
        V1: Text;
        V2: Text;
    begin
        V1 := '  {00000000-0000-0000-0000-000000000000}  ';
        V2 := '  {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}  ';
        R.SetFilter(G, '%1|%2', V1, V2);
    end;

    procedure RecP2_TxtB22_TxtB22(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP2_TxtB22_TxtB22(R), R));
    end;

    [TryFunction]
    local procedure TryRecP2_PlainTxt_TxtB22(var R: Record "GSL Row")
    var
        V1: Text;
        V2: Text;
    begin
        V1 := '{00000000-0000-0000-0000-000000000000}';
        V2 := '  {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}  ';
        R.SetFilter(G, '%1|%2', V1, V2);
    end;

    procedure RecP2_PlainTxt_TxtB22(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP2_PlainTxt_TxtB22(R), R));
    end;

    [TryFunction]
    local procedure TryRecP2_TxtB22_PlainTxt(var R: Record "GSL Row")
    var
        V1: Text;
        V2: Text;
    begin
        V1 := '  {00000000-0000-0000-0000-000000000000}  ';
        V2 := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        R.SetFilter(G, '%1|%2', V1, V2);
    end;

    procedure RecP2_TxtB22_PlainTxt(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP2_TxtB22_PlainTxt(R), R));
    end;

    [TryFunction]
    local procedure TryRecP2_CodeB22_CodeB22(var R: Record "GSL Row")
    var
        V1: Code[50];
        V2: Code[50];
    begin
        V1 := '  {00000000-0000-0000-0000-000000000000}  ';
        V2 := '  {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}  ';
        R.SetFilter(G, '%1|%2', V1, V2);
    end;

    procedure RecP2_CodeB22_CodeB22(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP2_CodeB22_CodeB22(R), R));
    end;

    [TryFunction]
    local procedure TryRecP2_PlainCode_CodeB22(var R: Record "GSL Row")
    var
        V1: Code[50];
        V2: Code[50];
    begin
        V1 := '{00000000-0000-0000-0000-000000000000}';
        V2 := '  {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}  ';
        R.SetFilter(G, '%1|%2', V1, V2);
    end;

    procedure RecP2_PlainCode_CodeB22(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP2_PlainCode_CodeB22(R), R));
    end;

    [TryFunction]
    local procedure TryRecP2_CodeB22_PlainCode(var R: Record "GSL Row")
    var
        V1: Code[50];
        V2: Code[50];
    begin
        V1 := '  {00000000-0000-0000-0000-000000000000}  ';
        V2 := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        R.SetFilter(G, '%1|%2', V1, V2);
    end;

    procedure RecP2_CodeB22_PlainCode(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP2_CodeB22_PlainCode(R), R));
    end;

    [TryFunction]
    local procedure TryRecP2_LitB22_LitB22(var R: Record "GSL Row")
    begin
        R.SetFilter(G, '%1|%2', '  {00000000-0000-0000-0000-000000000000}  ', '  {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}  ');
    end;

    procedure RecP2_LitB22_LitB22(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP2_LitB22_LitB22(R), R));
    end;

    [TryFunction]
    local procedure TryRecP2_PlainLit_LitB22(var R: Record "GSL Row")
    begin
        R.SetFilter(G, '%1|%2', '{00000000-0000-0000-0000-000000000000}', '  {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}  ');
    end;

    procedure RecP2_PlainLit_LitB22(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP2_PlainLit_LitB22(R), R));
    end;

    [TryFunction]
    local procedure TryRecP2_LitB22_PlainLit(var R: Record "GSL Row")
    begin
        R.SetFilter(G, '%1|%2', '  {00000000-0000-0000-0000-000000000000}  ', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
    end;

    procedure RecP2_LitB22_PlainLit(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP2_LitB22_PlainLit(R), R));
    end;

    [TryFunction]
    local procedure TryRecP2_GuidVar_TxtB22(var R: Record "GSL Row")
    var
        V1: Guid;
        V2: Text;
    begin
        Evaluate(V1, '{00000000-0000-0000-0000-000000000000}');
        V2 := '  {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}  ';
        R.SetFilter(G, '%1|%2', V1, V2);
    end;

    procedure RecP2_GuidVar_TxtB22(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP2_GuidVar_TxtB22(R), R));
    end;

    [TryFunction]
    local procedure TryRecP2_TxtB22_GuidVar(var R: Record "GSL Row")
    var
        V1: Text;
        V2: Guid;
    begin
        V1 := '  {00000000-0000-0000-0000-000000000000}  ';
        Evaluate(V2, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        R.SetFilter(G, '%1|%2', V1, V2);
    end;

    procedure RecP2_TxtB22_GuidVar(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP2_TxtB22_GuidVar(R), R));
    end;

    [TryFunction]
    local procedure TryRecP2_GuidVar_CodeB22(var R: Record "GSL Row")
    var
        V1: Guid;
        V2: Code[50];
    begin
        Evaluate(V1, '{00000000-0000-0000-0000-000000000000}');
        V2 := '  {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}  ';
        R.SetFilter(G, '%1|%2', V1, V2);
    end;

    procedure RecP2_GuidVar_CodeB22(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP2_GuidVar_CodeB22(R), R));
    end;

    [TryFunction]
    local procedure TryRecP2_CodeB22_GuidVar(var R: Record "GSL Row")
    var
        V1: Code[50];
        V2: Guid;
    begin
        V1 := '  {00000000-0000-0000-0000-000000000000}  ';
        Evaluate(V2, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        R.SetFilter(G, '%1|%2', V1, V2);
    end;

    procedure RecP2_CodeB22_GuidVar(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP2_CodeB22_GuidVar(R), R));
    end;

    [TryFunction]
    local procedure TryRecP2_GuidVar_LitB22(var R: Record "GSL Row")
    var
        V1: Guid;
    begin
        Evaluate(V1, '{00000000-0000-0000-0000-000000000000}');
        R.SetFilter(G, '%1|%2', V1, '  {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}  ');
    end;

    procedure RecP2_GuidVar_LitB22(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP2_GuidVar_LitB22(R), R));
    end;

    [TryFunction]
    local procedure TryRecP2_LitB22_GuidVar(var R: Record "GSL Row")
    var
        V2: Guid;
    begin
        Evaluate(V2, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        R.SetFilter(G, '%1|%2', '  {00000000-0000-0000-0000-000000000000}  ', V2);
    end;

    procedure RecP2_LitB22_GuidVar(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP2_LitB22_GuidVar(R), R));
    end;

    [TryFunction]
    local procedure TryRecP2_TxtB10_TxtB10(var R: Record "GSL Row")
    var
        V1: Text;
        V2: Text;
    begin
        V1 := ' {00000000-0000-0000-0000-000000000000}';
        V2 := ' {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        R.SetFilter(G, '%1|%2', V1, V2);
    end;

    procedure RecP2_TxtB10_TxtB10(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP2_TxtB10_TxtB10(R), R));
    end;

    [TryFunction]
    local procedure TryRecP2_PlainTxt_TxtB10(var R: Record "GSL Row")
    var
        V1: Text;
        V2: Text;
    begin
        V1 := '{00000000-0000-0000-0000-000000000000}';
        V2 := ' {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        R.SetFilter(G, '%1|%2', V1, V2);
    end;

    procedure RecP2_PlainTxt_TxtB10(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP2_PlainTxt_TxtB10(R), R));
    end;

    [TryFunction]
    local procedure TryRecP2_TxtB10_PlainTxt(var R: Record "GSL Row")
    var
        V1: Text;
        V2: Text;
    begin
        V1 := ' {00000000-0000-0000-0000-000000000000}';
        V2 := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        R.SetFilter(G, '%1|%2', V1, V2);
    end;

    procedure RecP2_TxtB10_PlainTxt(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP2_TxtB10_PlainTxt(R), R));
    end;

    [TryFunction]
    local procedure TryRecP2_TxtB01_TxtB01(var R: Record "GSL Row")
    var
        V1: Text;
        V2: Text;
    begin
        V1 := '{00000000-0000-0000-0000-000000000000} ';
        V2 := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} ';
        R.SetFilter(G, '%1|%2', V1, V2);
    end;

    procedure RecP2_TxtB01_TxtB01(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP2_TxtB01_TxtB01(R), R));
    end;

    [TryFunction]
    local procedure TryRecP2_PlainTxt_TxtB01(var R: Record "GSL Row")
    var
        V1: Text;
        V2: Text;
    begin
        V1 := '{00000000-0000-0000-0000-000000000000}';
        V2 := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} ';
        R.SetFilter(G, '%1|%2', V1, V2);
    end;

    procedure RecP2_PlainTxt_TxtB01(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP2_PlainTxt_TxtB01(R), R));
    end;

    [TryFunction]
    local procedure TryRecP2_TxtB01_PlainTxt(var R: Record "GSL Row")
    var
        V1: Text;
        V2: Text;
    begin
        V1 := '{00000000-0000-0000-0000-000000000000} ';
        V2 := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        R.SetFilter(G, '%1|%2', V1, V2);
    end;

    procedure RecP2_TxtB01_PlainTxt(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP2_TxtB01_PlainTxt(R), R));
    end;

    [TryFunction]
    local procedure TryRecP3_TxtNb_TxtNb(var R: Record "GSL Row")
    var
        V1: Text;
        V2: Text;
    begin
        V1 := '00000000-0000-0000-0000-000000000000';
        V2 := '1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9';
        R.SetFilter(G, '%1|%2', V1, V2);
    end;

    procedure RecP3_TxtNb_TxtNb(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP3_TxtNb_TxtNb(R), R));
    end;

    [TryFunction]
    local procedure TryRecP3_PlainTxt_TxtNb(var R: Record "GSL Row")
    var
        V1: Text;
        V2: Text;
    begin
        V1 := '{00000000-0000-0000-0000-000000000000}';
        V2 := '1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9';
        R.SetFilter(G, '%1|%2', V1, V2);
    end;

    procedure RecP3_PlainTxt_TxtNb(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP3_PlainTxt_TxtNb(R), R));
    end;

    [TryFunction]
    local procedure TryRecP3_TxtNb_PlainTxt(var R: Record "GSL Row")
    var
        V1: Text;
        V2: Text;
    begin
        V1 := '00000000-0000-0000-0000-000000000000';
        V2 := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        R.SetFilter(G, '%1|%2', V1, V2);
    end;

    procedure RecP3_TxtNb_PlainTxt(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP3_TxtNb_PlainTxt(R), R));
    end;

    [TryFunction]
    local procedure TryRecP3_CodeNb_CodeNb(var R: Record "GSL Row")
    var
        V1: Code[50];
        V2: Code[50];
    begin
        V1 := '00000000-0000-0000-0000-000000000000';
        V2 := '1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9';
        R.SetFilter(G, '%1|%2', V1, V2);
    end;

    procedure RecP3_CodeNb_CodeNb(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP3_CodeNb_CodeNb(R), R));
    end;

    [TryFunction]
    local procedure TryRecP3_PlainCode_CodeNb(var R: Record "GSL Row")
    var
        V1: Code[50];
        V2: Code[50];
    begin
        V1 := '{00000000-0000-0000-0000-000000000000}';
        V2 := '1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9';
        R.SetFilter(G, '%1|%2', V1, V2);
    end;

    procedure RecP3_PlainCode_CodeNb(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP3_PlainCode_CodeNb(R), R));
    end;

    [TryFunction]
    local procedure TryRecP3_CodeNb_PlainCode(var R: Record "GSL Row")
    var
        V1: Code[50];
        V2: Code[50];
    begin
        V1 := '00000000-0000-0000-0000-000000000000';
        V2 := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        R.SetFilter(G, '%1|%2', V1, V2);
    end;

    procedure RecP3_CodeNb_PlainCode(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP3_CodeNb_PlainCode(R), R));
    end;

    [TryFunction]
    local procedure TryRecP3_LitNb_LitNb(var R: Record "GSL Row")
    begin
        R.SetFilter(G, '%1|%2', '00000000-0000-0000-0000-000000000000', '1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9');
    end;

    procedure RecP3_LitNb_LitNb(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP3_LitNb_LitNb(R), R));
    end;

    [TryFunction]
    local procedure TryRecP3_PlainLit_LitNb(var R: Record "GSL Row")
    begin
        R.SetFilter(G, '%1|%2', '{00000000-0000-0000-0000-000000000000}', '1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9');
    end;

    procedure RecP3_PlainLit_LitNb(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP3_PlainLit_LitNb(R), R));
    end;

    [TryFunction]
    local procedure TryRecP3_LitNb_PlainLit(var R: Record "GSL Row")
    begin
        R.SetFilter(G, '%1|%2', '00000000-0000-0000-0000-000000000000', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
    end;

    procedure RecP3_LitNb_PlainLit(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP3_LitNb_PlainLit(R), R));
    end;

    [TryFunction]
    local procedure TryRecP3_TxtLo_TxtLo(var R: Record "GSL Row")
    var
        V1: Text;
        V2: Text;
    begin
        V1 := '{00000000-0000-0000-0000-000000000000}';
        V2 := '{1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9}';
        R.SetFilter(G, '%1|%2', V1, V2);
    end;

    procedure RecP3_TxtLo_TxtLo(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP3_TxtLo_TxtLo(R), R));
    end;

    [TryFunction]
    local procedure TryRecP3_PlainTxt_TxtLo(var R: Record "GSL Row")
    var
        V1: Text;
        V2: Text;
    begin
        V1 := '{00000000-0000-0000-0000-000000000000}';
        V2 := '{1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9}';
        R.SetFilter(G, '%1|%2', V1, V2);
    end;

    procedure RecP3_PlainTxt_TxtLo(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP3_PlainTxt_TxtLo(R), R));
    end;

    [TryFunction]
    local procedure TryRecP3_TxtLo_PlainTxt(var R: Record "GSL Row")
    var
        V1: Text;
        V2: Text;
    begin
        V1 := '{00000000-0000-0000-0000-000000000000}';
        V2 := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        R.SetFilter(G, '%1|%2', V1, V2);
    end;

    procedure RecP3_TxtLo_PlainTxt(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP3_TxtLo_PlainTxt(R), R));
    end;

    [TryFunction]
    local procedure TryRecP3_CodeLo_CodeLo(var R: Record "GSL Row")
    var
        V1: Code[50];
        V2: Code[50];
    begin
        V1 := '{00000000-0000-0000-0000-000000000000}';
        V2 := '{1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9}';
        R.SetFilter(G, '%1|%2', V1, V2);
    end;

    procedure RecP3_CodeLo_CodeLo(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP3_CodeLo_CodeLo(R), R));
    end;

    [TryFunction]
    local procedure TryRecP3_PlainCode_CodeLo(var R: Record "GSL Row")
    var
        V1: Code[50];
        V2: Code[50];
    begin
        V1 := '{00000000-0000-0000-0000-000000000000}';
        V2 := '{1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9}';
        R.SetFilter(G, '%1|%2', V1, V2);
    end;

    procedure RecP3_PlainCode_CodeLo(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP3_PlainCode_CodeLo(R), R));
    end;

    [TryFunction]
    local procedure TryRecP3_CodeLo_PlainCode(var R: Record "GSL Row")
    var
        V1: Code[50];
        V2: Code[50];
    begin
        V1 := '{00000000-0000-0000-0000-000000000000}';
        V2 := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        R.SetFilter(G, '%1|%2', V1, V2);
    end;

    procedure RecP3_CodeLo_PlainCode(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP3_CodeLo_PlainCode(R), R));
    end;

    [TryFunction]
    local procedure TryRecP3_LitLo_LitLo(var R: Record "GSL Row")
    begin
        R.SetFilter(G, '%1|%2', '{00000000-0000-0000-0000-000000000000}', '{1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9}');
    end;

    procedure RecP3_LitLo_LitLo(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP3_LitLo_LitLo(R), R));
    end;

    [TryFunction]
    local procedure TryRecP3_PlainLit_LitLo(var R: Record "GSL Row")
    begin
        R.SetFilter(G, '%1|%2', '{00000000-0000-0000-0000-000000000000}', '{1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9}');
    end;

    procedure RecP3_PlainLit_LitLo(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP3_PlainLit_LitLo(R), R));
    end;

    [TryFunction]
    local procedure TryRecP3_LitLo_PlainLit(var R: Record "GSL Row")
    begin
        R.SetFilter(G, '%1|%2', '{00000000-0000-0000-0000-000000000000}', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
    end;

    procedure RecP3_LitLo_PlainLit(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP3_LitLo_PlainLit(R), R));
    end;

    [TryFunction]
    local procedure TryRecP3_TxtLn_TxtLn(var R: Record "GSL Row")
    var
        V1: Text;
        V2: Text;
    begin
        V1 := '00000000-0000-0000-0000-000000000000';
        V2 := '1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9';
        R.SetFilter(G, '%1|%2', V1, V2);
    end;

    procedure RecP3_TxtLn_TxtLn(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP3_TxtLn_TxtLn(R), R));
    end;

    [TryFunction]
    local procedure TryRecP3_PlainTxt_TxtLn(var R: Record "GSL Row")
    var
        V1: Text;
        V2: Text;
    begin
        V1 := '{00000000-0000-0000-0000-000000000000}';
        V2 := '1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9';
        R.SetFilter(G, '%1|%2', V1, V2);
    end;

    procedure RecP3_PlainTxt_TxtLn(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP3_PlainTxt_TxtLn(R), R));
    end;

    [TryFunction]
    local procedure TryRecP3_TxtLn_PlainTxt(var R: Record "GSL Row")
    var
        V1: Text;
        V2: Text;
    begin
        V1 := '00000000-0000-0000-0000-000000000000';
        V2 := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        R.SetFilter(G, '%1|%2', V1, V2);
    end;

    procedure RecP3_TxtLn_PlainTxt(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP3_TxtLn_PlainTxt(R), R));
    end;

    [TryFunction]
    local procedure TryRecP3_CodeLn_CodeLn(var R: Record "GSL Row")
    var
        V1: Code[50];
        V2: Code[50];
    begin
        V1 := '00000000-0000-0000-0000-000000000000';
        V2 := '1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9';
        R.SetFilter(G, '%1|%2', V1, V2);
    end;

    procedure RecP3_CodeLn_CodeLn(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP3_CodeLn_CodeLn(R), R));
    end;

    [TryFunction]
    local procedure TryRecP3_PlainCode_CodeLn(var R: Record "GSL Row")
    var
        V1: Code[50];
        V2: Code[50];
    begin
        V1 := '{00000000-0000-0000-0000-000000000000}';
        V2 := '1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9';
        R.SetFilter(G, '%1|%2', V1, V2);
    end;

    procedure RecP3_PlainCode_CodeLn(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP3_PlainCode_CodeLn(R), R));
    end;

    [TryFunction]
    local procedure TryRecP3_CodeLn_PlainCode(var R: Record "GSL Row")
    var
        V1: Code[50];
        V2: Code[50];
    begin
        V1 := '00000000-0000-0000-0000-000000000000';
        V2 := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        R.SetFilter(G, '%1|%2', V1, V2);
    end;

    procedure RecP3_CodeLn_PlainCode(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP3_CodeLn_PlainCode(R), R));
    end;

    [TryFunction]
    local procedure TryRecP3_LitLn_LitLn(var R: Record "GSL Row")
    begin
        R.SetFilter(G, '%1|%2', '00000000-0000-0000-0000-000000000000', '1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9');
    end;

    procedure RecP3_LitLn_LitLn(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP3_LitLn_LitLn(R), R));
    end;

    [TryFunction]
    local procedure TryRecP3_PlainLit_LitLn(var R: Record "GSL Row")
    begin
        R.SetFilter(G, '%1|%2', '{00000000-0000-0000-0000-000000000000}', '1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9');
    end;

    procedure RecP3_PlainLit_LitLn(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP3_PlainLit_LitLn(R), R));
    end;

    [TryFunction]
    local procedure TryRecP3_LitLn_PlainLit(var R: Record "GSL Row")
    begin
        R.SetFilter(G, '%1|%2', '00000000-0000-0000-0000-000000000000', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
    end;

    procedure RecP3_LitLn_PlainLit(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP3_LitLn_PlainLit(R), R));
    end;

    [TryFunction]
    local procedure TryRecP4_LblB11_LblB11(var R: Record "GSL Row")
    var
        V1: Label ' {00000000-0000-0000-0000-000000000000} ';
        V2: Label ' {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} ';
    begin
        R.SetFilter(G, '%1|%2', V1, V2);
    end;

    procedure RecP4_LblB11_LblB11(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP4_LblB11_LblB11(R), R));
    end;

    [TryFunction]
    local procedure TryRecP4_LblB22_LblB22(var R: Record "GSL Row")
    var
        V1: Label '  {00000000-0000-0000-0000-000000000000}  ';
        V2: Label '  {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}  ';
    begin
        R.SetFilter(G, '%1|%2', V1, V2);
    end;

    procedure RecP4_LblB22_LblB22(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP4_LblB22_LblB22(R), R));
    end;

    [TryFunction]
    local procedure TryRecP4_GuidVar_LblB11(var R: Record "GSL Row")
    var
        V1: Guid;
        V2: Label ' {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} ';
    begin
        Evaluate(V1, '{00000000-0000-0000-0000-000000000000}');
        R.SetFilter(G, '%1|%2', V1, V2);
    end;

    procedure RecP4_GuidVar_LblB11(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP4_GuidVar_LblB11(R), R));
    end;

    [TryFunction]
    local procedure TryRecP4_LblB11_GuidVar(var R: Record "GSL Row")
    var
        V1: Label ' {00000000-0000-0000-0000-000000000000} ';
        V2: Guid;
    begin
        Evaluate(V2, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        R.SetFilter(G, '%1|%2', V1, V2);
    end;

    procedure RecP4_LblB11_GuidVar(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP4_LblB11_GuidVar(R), R));
    end;

    [TryFunction]
    local procedure TryRecP4_Txt_LblB11(var R: Record "GSL Row")
    var
        V1: Text;
        V2: Label ' {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} ';
    begin
        V1 := '{00000000-0000-0000-0000-000000000000}';
        R.SetFilter(G, '%1|%2', V1, V2);
    end;

    procedure RecP4_Txt_LblB11(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecP4_Txt_LblB11(R), R));
    end;

    [TryFunction]
    local procedure TryRecS4_LblGuid(var R: Record "GSL Row"; FilterText: Text)
    var
        V2: Label '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
    begin
        R.SetFilter(G, FilterText, V2);
    end;

    procedure RecS4_LblGuid(FilterText: Text): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecS4_LblGuid(R, FilterText), R));
    end;

    [TryFunction]
    local procedure TryRecS4_LblGuidB11(var R: Record "GSL Row"; FilterText: Text)
    var
        V2: Label ' {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} ';
    begin
        R.SetFilter(G, FilterText, V2);
    end;

    procedure RecS4_LblGuidB11(FilterText: Text): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecS4_LblGuidB11(R, FilterText), R));
    end;

    [TryFunction]
    local procedure TryRecS4_LblGuidB22(var R: Record "GSL Row"; FilterText: Text)
    var
        V2: Label '  {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}  ';
    begin
        R.SetFilter(G, FilterText, V2);
    end;

    procedure RecS4_LblGuidB22(FilterText: Text): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecS4_LblGuidB22(R, FilterText), R));
    end;

    [TryFunction]
    local procedure TryRecS4_LblNullB11(var R: Record "GSL Row"; FilterText: Text)
    var
        V1: Label ' {00000000-0000-0000-0000-000000000000} ';
    begin
        R.SetFilter(G, FilterText, V1);
    end;

    procedure RecS4_LblNullB11(FilterText: Text): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecS4_LblNullB11(R, FilterText), R));
    end;

    [TryFunction]
    local procedure TryRecS4_LblGuidB10(var R: Record "GSL Row"; FilterText: Text)
    var
        V2: Label ' {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
    begin
        R.SetFilter(G, FilterText, V2);
    end;

    procedure RecS4_LblGuidB10(FilterText: Text): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecS4_LblGuidB10(R, FilterText), R));
    end;

    [TryFunction]
    local procedure TryRecS4_LblGuidB01(var R: Record "GSL Row"; FilterText: Text)
    var
        V2: Label '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} ';
    begin
        R.SetFilter(G, FilterText, V2);
    end;

    procedure RecS4_LblGuidB01(FilterText: Text): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecS4_LblGuidB01(R, FilterText), R));
    end;

    [TryFunction]
    local procedure TryRecS4_LblXy(var R: Record "GSL Row"; FilterText: Text)
    var
        V2: Label 'XY';
    begin
        R.SetFilter(G, FilterText, V2);
    end;

    procedure RecS4_LblXy(FilterText: Text): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecS4_LblXy(R, FilterText), R));
    end;

    [TryFunction]
    local procedure TryRecS5_A_Txt(var R: Record "GSL Row"; FilterText: Text)
    var
        V2: Text;
    begin
        V2 := 'A';
        R.SetFilter(G, FilterText, V2);
    end;

    procedure RecS5_A_Txt(FilterText: Text): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecS5_A_Txt(R, FilterText), R));
    end;

    [TryFunction]
    local procedure TryRecS5_A_Code(var R: Record "GSL Row"; FilterText: Text)
    var
        V2: Code[50];
    begin
        V2 := 'A';
        R.SetFilter(G, FilterText, V2);
    end;

    procedure RecS5_A_Code(FilterText: Text): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecS5_A_Code(R, FilterText), R));
    end;

    [TryFunction]
    local procedure TryRecS5_A_Lit(var R: Record "GSL Row"; FilterText: Text)
    begin
        R.SetFilter(G, FilterText, 'A');
    end;

    procedure RecS5_A_Lit(FilterText: Text): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecS5_A_Lit(R, FilterText), R));
    end;

    [TryFunction]
    local procedure TryRecS5_Abc_Txt(var R: Record "GSL Row"; FilterText: Text)
    var
        V2: Text;
    begin
        V2 := 'ABC';
        R.SetFilter(G, FilterText, V2);
    end;

    procedure RecS5_Abc_Txt(FilterText: Text): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecS5_Abc_Txt(R, FilterText), R));
    end;

    [TryFunction]
    local procedure TryRecS5_Abc_Code(var R: Record "GSL Row"; FilterText: Text)
    var
        V2: Code[50];
    begin
        V2 := 'ABC';
        R.SetFilter(G, FilterText, V2);
    end;

    procedure RecS5_Abc_Code(FilterText: Text): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecS5_Abc_Code(R, FilterText), R));
    end;

    [TryFunction]
    local procedure TryRecS5_Abc_Lit(var R: Record "GSL Row"; FilterText: Text)
    begin
        R.SetFilter(G, FilterText, 'ABC');
    end;

    procedure RecS5_Abc_Lit(FilterText: Text): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecS5_Abc_Lit(R, FilterText), R));
    end;

    [TryFunction]
    local procedure TryRecS5_Abcd_Txt(var R: Record "GSL Row"; FilterText: Text)
    var
        V2: Text;
    begin
        V2 := 'ABCD';
        R.SetFilter(G, FilterText, V2);
    end;

    procedure RecS5_Abcd_Txt(FilterText: Text): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecS5_Abcd_Txt(R, FilterText), R));
    end;

    [TryFunction]
    local procedure TryRecS5_Abcd_Code(var R: Record "GSL Row"; FilterText: Text)
    var
        V2: Code[50];
    begin
        V2 := 'ABCD';
        R.SetFilter(G, FilterText, V2);
    end;

    procedure RecS5_Abcd_Code(FilterText: Text): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecS5_Abcd_Code(R, FilterText), R));
    end;

    [TryFunction]
    local procedure TryRecS5_Abcd_Lit(var R: Record "GSL Row"; FilterText: Text)
    begin
        R.SetFilter(G, FilterText, 'ABCD');
    end;

    procedure RecS5_Abcd_Lit(FilterText: Text): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecS5_Abcd_Lit(R, FilterText), R));
    end;

    [TryFunction]
    local procedure TryRecS5_Abcde_Txt(var R: Record "GSL Row"; FilterText: Text)
    var
        V2: Text;
    begin
        V2 := 'ABCDE';
        R.SetFilter(G, FilterText, V2);
    end;

    procedure RecS5_Abcde_Txt(FilterText: Text): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecS5_Abcde_Txt(R, FilterText), R));
    end;

    [TryFunction]
    local procedure TryRecS5_Abcde_Code(var R: Record "GSL Row"; FilterText: Text)
    var
        V2: Code[50];
    begin
        V2 := 'ABCDE';
        R.SetFilter(G, FilterText, V2);
    end;

    procedure RecS5_Abcde_Code(FilterText: Text): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecS5_Abcde_Code(R, FilterText), R));
    end;

    [TryFunction]
    local procedure TryRecS5_Abcde_Lit(var R: Record "GSL Row"; FilterText: Text)
    begin
        R.SetFilter(G, FilterText, 'ABCDE');
    end;

    procedure RecS5_Abcde_Lit(FilterText: Text): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecS5_Abcde_Lit(R, FilterText), R));
    end;

    [TryFunction]
    local procedure TryRecS5_Abcdefgh_Txt(var R: Record "GSL Row"; FilterText: Text)
    var
        V2: Text;
    begin
        V2 := 'ABCDEFGH';
        R.SetFilter(G, FilterText, V2);
    end;

    procedure RecS5_Abcdefgh_Txt(FilterText: Text): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecS5_Abcdefgh_Txt(R, FilterText), R));
    end;

    [TryFunction]
    local procedure TryRecS5_Abcdefgh_Code(var R: Record "GSL Row"; FilterText: Text)
    var
        V2: Code[50];
    begin
        V2 := 'ABCDEFGH';
        R.SetFilter(G, FilterText, V2);
    end;

    procedure RecS5_Abcdefgh_Code(FilterText: Text): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecS5_Abcdefgh_Code(R, FilterText), R));
    end;

    [TryFunction]
    local procedure TryRecS5_Abcdefgh_Lit(var R: Record "GSL Row"; FilterText: Text)
    begin
        R.SetFilter(G, FilterText, 'ABCDEFGH');
    end;

    procedure RecS5_Abcdefgh_Lit(FilterText: Text): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecS5_Abcdefgh_Lit(R, FilterText), R));
    end;

    [TryFunction]
    local procedure TryRecS5_Ghij_Txt(var R: Record "GSL Row"; FilterText: Text)
    var
        V2: Text;
    begin
        V2 := 'GHIJ';
        R.SetFilter(G, FilterText, V2);
    end;

    procedure RecS5_Ghij_Txt(FilterText: Text): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecS5_Ghij_Txt(R, FilterText), R));
    end;

    [TryFunction]
    local procedure TryRecS5_Ghij_Code(var R: Record "GSL Row"; FilterText: Text)
    var
        V2: Code[50];
    begin
        V2 := 'GHIJ';
        R.SetFilter(G, FilterText, V2);
    end;

    procedure RecS5_Ghij_Code(FilterText: Text): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecS5_Ghij_Code(R, FilterText), R));
    end;

    [TryFunction]
    local procedure TryRecS5_Ghij_Lit(var R: Record "GSL Row"; FilterText: Text)
    begin
        R.SetFilter(G, FilterText, 'GHIJ');
    end;

    procedure RecS5_Ghij_Lit(FilterText: Text): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecS5_Ghij_Lit(R, FilterText), R));
    end;

    [TryFunction]
    local procedure TryRecS5_Z_Txt(var R: Record "GSL Row"; FilterText: Text)
    var
        V2: Text;
    begin
        V2 := 'Z';
        R.SetFilter(G, FilterText, V2);
    end;

    procedure RecS5_Z_Txt(FilterText: Text): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecS5_Z_Txt(R, FilterText), R));
    end;

    [TryFunction]
    local procedure TryRecS5_Z_Code(var R: Record "GSL Row"; FilterText: Text)
    var
        V2: Code[50];
    begin
        V2 := 'Z';
        R.SetFilter(G, FilterText, V2);
    end;

    procedure RecS5_Z_Code(FilterText: Text): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecS5_Z_Code(R, FilterText), R));
    end;

    [TryFunction]
    local procedure TryRecS5_Z_Lit(var R: Record "GSL Row"; FilterText: Text)
    begin
        R.SetFilter(G, FilterText, 'Z');
    end;

    procedure RecS5_Z_Lit(FilterText: Text): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecS5_Z_Lit(R, FilterText), R));
    end;

    [TryFunction]
    local procedure TryRecS5_Hex31_Txt(var R: Record "GSL Row"; FilterText: Text)
    var
        V2: Text;
    begin
        V2 := 'ABCDEFABCDEFABCDEFABCDEFABCDEFA';
        R.SetFilter(G, FilterText, V2);
    end;

    procedure RecS5_Hex31_Txt(FilterText: Text): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecS5_Hex31_Txt(R, FilterText), R));
    end;

    [TryFunction]
    local procedure TryRecS5_Hex31_Code(var R: Record "GSL Row"; FilterText: Text)
    var
        V2: Code[50];
    begin
        V2 := 'ABCDEFABCDEFABCDEFABCDEFABCDEFA';
        R.SetFilter(G, FilterText, V2);
    end;

    procedure RecS5_Hex31_Code(FilterText: Text): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecS5_Hex31_Code(R, FilterText), R));
    end;

    [TryFunction]
    local procedure TryRecS5_Hex31_Lit(var R: Record "GSL Row"; FilterText: Text)
    begin
        R.SetFilter(G, FilterText, 'ABCDEFABCDEFABCDEFABCDEFABCDEFA');
    end;

    procedure RecS5_Hex31_Lit(FilterText: Text): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecS5_Hex31_Lit(R, FilterText), R));
    end;

    [TryFunction]
    local procedure TryRecS5_Hex33_Txt(var R: Record "GSL Row"; FilterText: Text)
    var
        V2: Text;
    begin
        V2 := 'ABCDEFABCDEFABCDEFABCDEFABCDEFABC';
        R.SetFilter(G, FilterText, V2);
    end;

    procedure RecS5_Hex33_Txt(FilterText: Text): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecS5_Hex33_Txt(R, FilterText), R));
    end;

    [TryFunction]
    local procedure TryRecS5_Hex33_Code(var R: Record "GSL Row"; FilterText: Text)
    var
        V2: Code[50];
    begin
        V2 := 'ABCDEFABCDEFABCDEFABCDEFABCDEFABC';
        R.SetFilter(G, FilterText, V2);
    end;

    procedure RecS5_Hex33_Code(FilterText: Text): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecS5_Hex33_Code(R, FilterText), R));
    end;

    [TryFunction]
    local procedure TryRecS5_Hex33_Lit(var R: Record "GSL Row"; FilterText: Text)
    begin
        R.SetFilter(G, FilterText, 'ABCDEFABCDEFABCDEFABCDEFABCDEFABC');
    end;

    procedure RecS5_Hex33_Lit(FilterText: Text): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecS5_Hex33_Lit(R, FilterText), R));
    end;

    [TryFunction]
    local procedure TryRecS5_G32_Txt(var R: Record "GSL Row"; FilterText: Text)
    var
        V2: Text;
    begin
        V2 := 'GBCDEFABCDEFABCDEFABCDEFABCDEFAB';
        R.SetFilter(G, FilterText, V2);
    end;

    procedure RecS5_G32_Txt(FilterText: Text): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecS5_G32_Txt(R, FilterText), R));
    end;

    [TryFunction]
    local procedure TryRecS5_G32_Code(var R: Record "GSL Row"; FilterText: Text)
    var
        V2: Code[50];
    begin
        V2 := 'GBCDEFABCDEFABCDEFABCDEFABCDEFAB';
        R.SetFilter(G, FilterText, V2);
    end;

    procedure RecS5_G32_Code(FilterText: Text): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecS5_G32_Code(R, FilterText), R));
    end;

    [TryFunction]
    local procedure TryRecS5_G32_Lit(var R: Record "GSL Row"; FilterText: Text)
    begin
        R.SetFilter(G, FilterText, 'GBCDEFABCDEFABCDEFABCDEFABCDEFAB');
    end;

    procedure RecS5_G32_Lit(FilterText: Text): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecS5_G32_Lit(R, FilterText), R));
    end;

    [TryFunction]
    local procedure TryRecS5_D1_Txt(var R: Record "GSL Row"; FilterText: Text)
    var
        V2: Text;
    begin
        V2 := '1';
        R.SetFilter(G, FilterText, V2);
    end;

    procedure RecS5_D1_Txt(FilterText: Text): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecS5_D1_Txt(R, FilterText), R));
    end;

    [TryFunction]
    local procedure TryRecS5_D1_Code(var R: Record "GSL Row"; FilterText: Text)
    var
        V2: Code[50];
    begin
        V2 := '1';
        R.SetFilter(G, FilterText, V2);
    end;

    procedure RecS5_D1_Code(FilterText: Text): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecS5_D1_Code(R, FilterText), R));
    end;

    [TryFunction]
    local procedure TryRecS5_D1_Lit(var R: Record "GSL Row"; FilterText: Text)
    begin
        R.SetFilter(G, FilterText, '1');
    end;

    procedure RecS5_D1_Lit(FilterText: Text): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecS5_D1_Lit(R, FilterText), R));
    end;

    [TryFunction]
    local procedure TryRecS5_D2_Txt(var R: Record "GSL Row"; FilterText: Text)
    var
        V2: Text;
    begin
        V2 := '12';
        R.SetFilter(G, FilterText, V2);
    end;

    procedure RecS5_D2_Txt(FilterText: Text): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecS5_D2_Txt(R, FilterText), R));
    end;

    [TryFunction]
    local procedure TryRecS5_D2_Code(var R: Record "GSL Row"; FilterText: Text)
    var
        V2: Code[50];
    begin
        V2 := '12';
        R.SetFilter(G, FilterText, V2);
    end;

    procedure RecS5_D2_Code(FilterText: Text): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecS5_D2_Code(R, FilterText), R));
    end;

    [TryFunction]
    local procedure TryRecS5_D2_Lit(var R: Record "GSL Row"; FilterText: Text)
    begin
        R.SetFilter(G, FilterText, '12');
    end;

    procedure RecS5_D2_Lit(FilterText: Text): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecS5_D2_Lit(R, FilterText), R));
    end;

    [TryFunction]
    local procedure TryRecS5_D8_Txt(var R: Record "GSL Row"; FilterText: Text)
    var
        V2: Text;
    begin
        V2 := '12345678';
        R.SetFilter(G, FilterText, V2);
    end;

    procedure RecS5_D8_Txt(FilterText: Text): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecS5_D8_Txt(R, FilterText), R));
    end;

    [TryFunction]
    local procedure TryRecS5_D8_Code(var R: Record "GSL Row"; FilterText: Text)
    var
        V2: Code[50];
    begin
        V2 := '12345678';
        R.SetFilter(G, FilterText, V2);
    end;

    procedure RecS5_D8_Code(FilterText: Text): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecS5_D8_Code(R, FilterText), R));
    end;

    [TryFunction]
    local procedure TryRecS5_D8_Lit(var R: Record "GSL Row"; FilterText: Text)
    begin
        R.SetFilter(G, FilterText, '12345678');
    end;

    procedure RecS5_D8_Lit(FilterText: Text): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecS5_D8_Lit(R, FilterText), R));
    end;

    [TryFunction]
    local procedure TryRecS5_D31_Txt(var R: Record "GSL Row"; FilterText: Text)
    var
        V2: Text;
    begin
        V2 := '1F2E3D4C5B6A49788695A4B3C2D1E0F';
        R.SetFilter(G, FilterText, V2);
    end;

    procedure RecS5_D31_Txt(FilterText: Text): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecS5_D31_Txt(R, FilterText), R));
    end;

    [TryFunction]
    local procedure TryRecS5_D31_Code(var R: Record "GSL Row"; FilterText: Text)
    var
        V2: Code[50];
    begin
        V2 := '1F2E3D4C5B6A49788695A4B3C2D1E0F';
        R.SetFilter(G, FilterText, V2);
    end;

    procedure RecS5_D31_Code(FilterText: Text): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecS5_D31_Code(R, FilterText), R));
    end;

    [TryFunction]
    local procedure TryRecS5_D31_Lit(var R: Record "GSL Row"; FilterText: Text)
    begin
        R.SetFilter(G, FilterText, '1F2E3D4C5B6A49788695A4B3C2D1E0F');
    end;

    procedure RecS5_D31_Lit(FilterText: Text): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecS5_D31_Lit(R, FilterText), R));
    end;

    [TryFunction]
    local procedure TryRecS6_LoHexDigits_Txt(var R: Record "GSL Row"; FilterText: Text)
    var
        V2: Text;
    begin
        V2 := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        R.SetFilter(G, FilterText, V2);
    end;

    procedure RecS6_LoHexDigits_Txt(FilterText: Text): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecS6_LoHexDigits_Txt(R, FilterText), R));
    end;

    [TryFunction]
    local procedure TryRecS6_LoHexDigits_Code(var R: Record "GSL Row"; FilterText: Text)
    var
        V2: Code[50];
    begin
        V2 := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        R.SetFilter(G, FilterText, V2);
    end;

    procedure RecS6_LoHexDigits_Code(FilterText: Text): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecS6_LoHexDigits_Code(R, FilterText), R));
    end;

    [TryFunction]
    local procedure TryRecS6_LoHexDigits_Lit(var R: Record "GSL Row"; FilterText: Text)
    begin
        R.SetFilter(G, FilterText, '1f2e3d4c5b6a49788695a4b3c2d1e0f9');
    end;

    procedure RecS6_LoHexDigits_Lit(FilterText: Text): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecS6_LoHexDigits_Lit(R, FilterText), R));
    end;

    [TryFunction]
    local procedure TryRecS6_LoHexLetters_Txt(var R: Record "GSL Row"; FilterText: Text)
    var
        V2: Text;
    begin
        V2 := 'abcdefabcdefabcdefabcdefabcdefab';
        R.SetFilter(G, FilterText, V2);
    end;

    procedure RecS6_LoHexLetters_Txt(FilterText: Text): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecS6_LoHexLetters_Txt(R, FilterText), R));
    end;

    [TryFunction]
    local procedure TryRecS6_LoHexLetters_Code(var R: Record "GSL Row"; FilterText: Text)
    var
        V2: Code[50];
    begin
        V2 := 'abcdefabcdefabcdefabcdefabcdefab';
        R.SetFilter(G, FilterText, V2);
    end;

    procedure RecS6_LoHexLetters_Code(FilterText: Text): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecS6_LoHexLetters_Code(R, FilterText), R));
    end;

    [TryFunction]
    local procedure TryRecS6_LoHexLetters_Lit(var R: Record "GSL Row"; FilterText: Text)
    begin
        R.SetFilter(G, FilterText, 'abcdefabcdefabcdefabcdefabcdefab');
    end;

    procedure RecS6_LoHexLetters_Lit(FilterText: Text): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecS6_LoHexLetters_Lit(R, FilterText), R));
    end;

    [TryFunction]
    local procedure TryRecS6_MixHex_Txt(var R: Record "GSL Row"; FilterText: Text)
    var
        V2: Text;
    begin
        V2 := '1F2E3D4C5B6A49788695a4b3c2d1e0f9';
        R.SetFilter(G, FilterText, V2);
    end;

    procedure RecS6_MixHex_Txt(FilterText: Text): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecS6_MixHex_Txt(R, FilterText), R));
    end;

    [TryFunction]
    local procedure TryRecS6_MixHex_Code(var R: Record "GSL Row"; FilterText: Text)
    var
        V2: Code[50];
    begin
        V2 := '1F2E3D4C5B6A49788695a4b3c2d1e0f9';
        R.SetFilter(G, FilterText, V2);
    end;

    procedure RecS6_MixHex_Code(FilterText: Text): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecS6_MixHex_Code(R, FilterText), R));
    end;

    [TryFunction]
    local procedure TryRecS6_MixHex_Lit(var R: Record "GSL Row"; FilterText: Text)
    begin
        R.SetFilter(G, FilterText, '1F2E3D4C5B6A49788695a4b3c2d1e0f9');
    end;

    procedure RecS6_MixHex_Lit(FilterText: Text): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecS6_MixHex_Lit(R, FilterText), R));
    end;

    procedure LabelLens(): Text
    var
        B11: Label ' {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} ';
        B22: Label '  {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}  ';
    begin
        exit('B11 ' + Format(StrLen(B11)) + ' B22 ' + Format(StrLen(B22)));
    end;
}

codeunit 94022 "GSL Shape FieldRef Helper"
{
    local procedure Outcome(Ok: Boolean; Filter: Text; N: Integer): Text
    var
        Result: Text;
    begin
        if Ok then
            Result := 'ok: ' + Filter + ' n=' + Format(N)
        else
            Result := 'E: ' + GetLastErrorText() + ' | ' + GetLastErrorCode();
        ClearLastError();
        exit(Result);
    end;

    local procedure FrOutcome(Ok: Boolean; var F: FieldRef; var RecRef: RecordRef): Text
    begin
        if Ok then
            exit(Outcome(true, F.GetFilter(), RecRef.Count()));
        exit(Outcome(false, '', 0));
    end;

    [TryFunction]
    local procedure TryFrP1_XyTxt_GuidVar(var F: FieldRef)
    var
        V1: Text;
        V2: Guid;
    begin
        V1 := 'XY';
        Evaluate(V2, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F.SetFilter('%1|%2', V1, V2);
    end;

    procedure FrP1_XyTxt_GuidVar(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP1_XyTxt_GuidVar(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP1_GuidVar_XyTxt(var F: FieldRef)
    var
        V1: Guid;
        V2: Text;
    begin
        Evaluate(V1, '{00000000-0000-0000-0000-000000000000}');
        V2 := 'XY';
        F.SetFilter('%1|%2', V1, V2);
    end;

    procedure FrP1_GuidVar_XyTxt(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP1_GuidVar_XyTxt(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP1_XyTxt_Txt(var F: FieldRef)
    var
        V1: Text;
        V2: Text;
    begin
        V1 := 'XY';
        V2 := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        F.SetFilter('%1|%2', V1, V2);
    end;

    procedure FrP1_XyTxt_Txt(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP1_XyTxt_Txt(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP1_Txt_XyTxt(var F: FieldRef)
    var
        V1: Text;
        V2: Text;
    begin
        V1 := '{00000000-0000-0000-0000-000000000000}';
        V2 := 'XY';
        F.SetFilter('%1|%2', V1, V2);
    end;

    procedure FrP1_Txt_XyTxt(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP1_Txt_XyTxt(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP1_XyTxt_Code(var F: FieldRef)
    var
        V1: Text;
        V2: Code[50];
    begin
        V1 := 'XY';
        V2 := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        F.SetFilter('%1|%2', V1, V2);
    end;

    procedure FrP1_XyTxt_Code(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP1_XyTxt_Code(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP1_Code_XyTxt(var F: FieldRef)
    var
        V1: Code[50];
        V2: Text;
    begin
        V1 := '{00000000-0000-0000-0000-000000000000}';
        V2 := 'XY';
        F.SetFilter('%1|%2', V1, V2);
    end;

    procedure FrP1_Code_XyTxt(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP1_Code_XyTxt(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP1_XyTxt_Lit(var F: FieldRef)
    var
        V1: Text;
    begin
        V1 := 'XY';
        F.SetFilter('%1|%2', V1, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
    end;

    procedure FrP1_XyTxt_Lit(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP1_XyTxt_Lit(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP1_Lit_XyTxt(var F: FieldRef)
    var
        V2: Text;
    begin
        V2 := 'XY';
        F.SetFilter('%1|%2', '{00000000-0000-0000-0000-000000000000}', V2);
    end;

    procedure FrP1_Lit_XyTxt(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP1_Lit_XyTxt(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP1_XyCode_GuidVar(var F: FieldRef)
    var
        V1: Code[50];
        V2: Guid;
    begin
        V1 := 'XY';
        Evaluate(V2, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F.SetFilter('%1|%2', V1, V2);
    end;

    procedure FrP1_XyCode_GuidVar(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP1_XyCode_GuidVar(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP1_GuidVar_XyCode(var F: FieldRef)
    var
        V1: Guid;
        V2: Code[50];
    begin
        Evaluate(V1, '{00000000-0000-0000-0000-000000000000}');
        V2 := 'XY';
        F.SetFilter('%1|%2', V1, V2);
    end;

    procedure FrP1_GuidVar_XyCode(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP1_GuidVar_XyCode(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP1_XyCode_Txt(var F: FieldRef)
    var
        V1: Code[50];
        V2: Text;
    begin
        V1 := 'XY';
        V2 := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        F.SetFilter('%1|%2', V1, V2);
    end;

    procedure FrP1_XyCode_Txt(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP1_XyCode_Txt(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP1_Txt_XyCode(var F: FieldRef)
    var
        V1: Text;
        V2: Code[50];
    begin
        V1 := '{00000000-0000-0000-0000-000000000000}';
        V2 := 'XY';
        F.SetFilter('%1|%2', V1, V2);
    end;

    procedure FrP1_Txt_XyCode(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP1_Txt_XyCode(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP1_XyCode_Code(var F: FieldRef)
    var
        V1: Code[50];
        V2: Code[50];
    begin
        V1 := 'XY';
        V2 := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        F.SetFilter('%1|%2', V1, V2);
    end;

    procedure FrP1_XyCode_Code(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP1_XyCode_Code(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP1_Code_XyCode(var F: FieldRef)
    var
        V1: Code[50];
        V2: Code[50];
    begin
        V1 := '{00000000-0000-0000-0000-000000000000}';
        V2 := 'XY';
        F.SetFilter('%1|%2', V1, V2);
    end;

    procedure FrP1_Code_XyCode(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP1_Code_XyCode(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP1_XyCode_Lit(var F: FieldRef)
    var
        V1: Code[50];
    begin
        V1 := 'XY';
        F.SetFilter('%1|%2', V1, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
    end;

    procedure FrP1_XyCode_Lit(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP1_XyCode_Lit(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP1_Lit_XyCode(var F: FieldRef)
    var
        V2: Code[50];
    begin
        V2 := 'XY';
        F.SetFilter('%1|%2', '{00000000-0000-0000-0000-000000000000}', V2);
    end;

    procedure FrP1_Lit_XyCode(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP1_Lit_XyCode(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP1_XyLit_GuidVar(var F: FieldRef)
    var
        V2: Guid;
    begin
        Evaluate(V2, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F.SetFilter('%1|%2', 'XY', V2);
    end;

    procedure FrP1_XyLit_GuidVar(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP1_XyLit_GuidVar(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP1_GuidVar_XyLit(var F: FieldRef)
    var
        V1: Guid;
    begin
        Evaluate(V1, '{00000000-0000-0000-0000-000000000000}');
        F.SetFilter('%1|%2', V1, 'XY');
    end;

    procedure FrP1_GuidVar_XyLit(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP1_GuidVar_XyLit(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP1_XyLit_Txt(var F: FieldRef)
    var
        V2: Text;
    begin
        V2 := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        F.SetFilter('%1|%2', 'XY', V2);
    end;

    procedure FrP1_XyLit_Txt(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP1_XyLit_Txt(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP1_Txt_XyLit(var F: FieldRef)
    var
        V1: Text;
    begin
        V1 := '{00000000-0000-0000-0000-000000000000}';
        F.SetFilter('%1|%2', V1, 'XY');
    end;

    procedure FrP1_Txt_XyLit(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP1_Txt_XyLit(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP1_XyLit_Code(var F: FieldRef)
    var
        V2: Code[50];
    begin
        V2 := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        F.SetFilter('%1|%2', 'XY', V2);
    end;

    procedure FrP1_XyLit_Code(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP1_XyLit_Code(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP1_Code_XyLit(var F: FieldRef)
    var
        V1: Code[50];
    begin
        V1 := '{00000000-0000-0000-0000-000000000000}';
        F.SetFilter('%1|%2', V1, 'XY');
    end;

    procedure FrP1_Code_XyLit(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP1_Code_XyLit(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP1_XyLit_Lit(var F: FieldRef)
    begin
        F.SetFilter('%1|%2', 'XY', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
    end;

    procedure FrP1_XyLit_Lit(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP1_XyLit_Lit(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP1_Lit_XyLit(var F: FieldRef)
    begin
        F.SetFilter('%1|%2', '{00000000-0000-0000-0000-000000000000}', 'XY');
    end;

    procedure FrP1_Lit_XyLit(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP1_Lit_XyLit(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP1_XyTxt_XyTxt(var F: FieldRef)
    var
        V1: Text;
        V2: Text;
    begin
        V1 := 'XY';
        V2 := 'XY';
        F.SetFilter('%1|%2', V1, V2);
    end;

    procedure FrP1_XyTxt_XyTxt(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP1_XyTxt_XyTxt(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP1_XyTxt_XyCode(var F: FieldRef)
    var
        V1: Text;
        V2: Code[50];
    begin
        V1 := 'XY';
        V2 := 'XY';
        F.SetFilter('%1|%2', V1, V2);
    end;

    procedure FrP1_XyTxt_XyCode(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP1_XyTxt_XyCode(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP1_XyTxt_XyLit(var F: FieldRef)
    var
        V1: Text;
    begin
        V1 := 'XY';
        F.SetFilter('%1|%2', V1, 'XY');
    end;

    procedure FrP1_XyTxt_XyLit(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP1_XyTxt_XyLit(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP1_XyCode_XyTxt(var F: FieldRef)
    var
        V1: Code[50];
        V2: Text;
    begin
        V1 := 'XY';
        V2 := 'XY';
        F.SetFilter('%1|%2', V1, V2);
    end;

    procedure FrP1_XyCode_XyTxt(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP1_XyCode_XyTxt(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP1_XyCode_XyCode(var F: FieldRef)
    var
        V1: Code[50];
        V2: Code[50];
    begin
        V1 := 'XY';
        V2 := 'XY';
        F.SetFilter('%1|%2', V1, V2);
    end;

    procedure FrP1_XyCode_XyCode(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP1_XyCode_XyCode(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP1_XyCode_XyLit(var F: FieldRef)
    var
        V1: Code[50];
    begin
        V1 := 'XY';
        F.SetFilter('%1|%2', V1, 'XY');
    end;

    procedure FrP1_XyCode_XyLit(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP1_XyCode_XyLit(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP1_XyLit_XyTxt(var F: FieldRef)
    var
        V2: Text;
    begin
        V2 := 'XY';
        F.SetFilter('%1|%2', 'XY', V2);
    end;

    procedure FrP1_XyLit_XyTxt(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP1_XyLit_XyTxt(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP1_XyLit_XyCode(var F: FieldRef)
    var
        V2: Code[50];
    begin
        V2 := 'XY';
        F.SetFilter('%1|%2', 'XY', V2);
    end;

    procedure FrP1_XyLit_XyCode(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP1_XyLit_XyCode(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP2_TxtB22_TxtB22(var F: FieldRef)
    var
        V1: Text;
        V2: Text;
    begin
        V1 := '  {00000000-0000-0000-0000-000000000000}  ';
        V2 := '  {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}  ';
        F.SetFilter('%1|%2', V1, V2);
    end;

    procedure FrP2_TxtB22_TxtB22(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP2_TxtB22_TxtB22(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP2_PlainTxt_TxtB22(var F: FieldRef)
    var
        V1: Text;
        V2: Text;
    begin
        V1 := '{00000000-0000-0000-0000-000000000000}';
        V2 := '  {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}  ';
        F.SetFilter('%1|%2', V1, V2);
    end;

    procedure FrP2_PlainTxt_TxtB22(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP2_PlainTxt_TxtB22(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP2_TxtB22_PlainTxt(var F: FieldRef)
    var
        V1: Text;
        V2: Text;
    begin
        V1 := '  {00000000-0000-0000-0000-000000000000}  ';
        V2 := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        F.SetFilter('%1|%2', V1, V2);
    end;

    procedure FrP2_TxtB22_PlainTxt(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP2_TxtB22_PlainTxt(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP2_CodeB22_CodeB22(var F: FieldRef)
    var
        V1: Code[50];
        V2: Code[50];
    begin
        V1 := '  {00000000-0000-0000-0000-000000000000}  ';
        V2 := '  {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}  ';
        F.SetFilter('%1|%2', V1, V2);
    end;

    procedure FrP2_CodeB22_CodeB22(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP2_CodeB22_CodeB22(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP2_PlainCode_CodeB22(var F: FieldRef)
    var
        V1: Code[50];
        V2: Code[50];
    begin
        V1 := '{00000000-0000-0000-0000-000000000000}';
        V2 := '  {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}  ';
        F.SetFilter('%1|%2', V1, V2);
    end;

    procedure FrP2_PlainCode_CodeB22(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP2_PlainCode_CodeB22(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP2_CodeB22_PlainCode(var F: FieldRef)
    var
        V1: Code[50];
        V2: Code[50];
    begin
        V1 := '  {00000000-0000-0000-0000-000000000000}  ';
        V2 := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        F.SetFilter('%1|%2', V1, V2);
    end;

    procedure FrP2_CodeB22_PlainCode(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP2_CodeB22_PlainCode(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP2_LitB22_LitB22(var F: FieldRef)
    begin
        F.SetFilter('%1|%2', '  {00000000-0000-0000-0000-000000000000}  ', '  {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}  ');
    end;

    procedure FrP2_LitB22_LitB22(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP2_LitB22_LitB22(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP2_PlainLit_LitB22(var F: FieldRef)
    begin
        F.SetFilter('%1|%2', '{00000000-0000-0000-0000-000000000000}', '  {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}  ');
    end;

    procedure FrP2_PlainLit_LitB22(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP2_PlainLit_LitB22(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP2_LitB22_PlainLit(var F: FieldRef)
    begin
        F.SetFilter('%1|%2', '  {00000000-0000-0000-0000-000000000000}  ', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
    end;

    procedure FrP2_LitB22_PlainLit(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP2_LitB22_PlainLit(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP2_GuidVar_TxtB22(var F: FieldRef)
    var
        V1: Guid;
        V2: Text;
    begin
        Evaluate(V1, '{00000000-0000-0000-0000-000000000000}');
        V2 := '  {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}  ';
        F.SetFilter('%1|%2', V1, V2);
    end;

    procedure FrP2_GuidVar_TxtB22(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP2_GuidVar_TxtB22(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP2_TxtB22_GuidVar(var F: FieldRef)
    var
        V1: Text;
        V2: Guid;
    begin
        V1 := '  {00000000-0000-0000-0000-000000000000}  ';
        Evaluate(V2, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F.SetFilter('%1|%2', V1, V2);
    end;

    procedure FrP2_TxtB22_GuidVar(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP2_TxtB22_GuidVar(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP2_GuidVar_CodeB22(var F: FieldRef)
    var
        V1: Guid;
        V2: Code[50];
    begin
        Evaluate(V1, '{00000000-0000-0000-0000-000000000000}');
        V2 := '  {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}  ';
        F.SetFilter('%1|%2', V1, V2);
    end;

    procedure FrP2_GuidVar_CodeB22(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP2_GuidVar_CodeB22(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP2_CodeB22_GuidVar(var F: FieldRef)
    var
        V1: Code[50];
        V2: Guid;
    begin
        V1 := '  {00000000-0000-0000-0000-000000000000}  ';
        Evaluate(V2, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F.SetFilter('%1|%2', V1, V2);
    end;

    procedure FrP2_CodeB22_GuidVar(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP2_CodeB22_GuidVar(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP2_GuidVar_LitB22(var F: FieldRef)
    var
        V1: Guid;
    begin
        Evaluate(V1, '{00000000-0000-0000-0000-000000000000}');
        F.SetFilter('%1|%2', V1, '  {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}  ');
    end;

    procedure FrP2_GuidVar_LitB22(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP2_GuidVar_LitB22(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP2_LitB22_GuidVar(var F: FieldRef)
    var
        V2: Guid;
    begin
        Evaluate(V2, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F.SetFilter('%1|%2', '  {00000000-0000-0000-0000-000000000000}  ', V2);
    end;

    procedure FrP2_LitB22_GuidVar(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP2_LitB22_GuidVar(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP2_TxtB10_TxtB10(var F: FieldRef)
    var
        V1: Text;
        V2: Text;
    begin
        V1 := ' {00000000-0000-0000-0000-000000000000}';
        V2 := ' {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        F.SetFilter('%1|%2', V1, V2);
    end;

    procedure FrP2_TxtB10_TxtB10(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP2_TxtB10_TxtB10(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP2_PlainTxt_TxtB10(var F: FieldRef)
    var
        V1: Text;
        V2: Text;
    begin
        V1 := '{00000000-0000-0000-0000-000000000000}';
        V2 := ' {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        F.SetFilter('%1|%2', V1, V2);
    end;

    procedure FrP2_PlainTxt_TxtB10(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP2_PlainTxt_TxtB10(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP2_TxtB10_PlainTxt(var F: FieldRef)
    var
        V1: Text;
        V2: Text;
    begin
        V1 := ' {00000000-0000-0000-0000-000000000000}';
        V2 := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        F.SetFilter('%1|%2', V1, V2);
    end;

    procedure FrP2_TxtB10_PlainTxt(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP2_TxtB10_PlainTxt(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP2_TxtB01_TxtB01(var F: FieldRef)
    var
        V1: Text;
        V2: Text;
    begin
        V1 := '{00000000-0000-0000-0000-000000000000} ';
        V2 := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} ';
        F.SetFilter('%1|%2', V1, V2);
    end;

    procedure FrP2_TxtB01_TxtB01(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP2_TxtB01_TxtB01(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP2_PlainTxt_TxtB01(var F: FieldRef)
    var
        V1: Text;
        V2: Text;
    begin
        V1 := '{00000000-0000-0000-0000-000000000000}';
        V2 := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} ';
        F.SetFilter('%1|%2', V1, V2);
    end;

    procedure FrP2_PlainTxt_TxtB01(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP2_PlainTxt_TxtB01(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP2_TxtB01_PlainTxt(var F: FieldRef)
    var
        V1: Text;
        V2: Text;
    begin
        V1 := '{00000000-0000-0000-0000-000000000000} ';
        V2 := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        F.SetFilter('%1|%2', V1, V2);
    end;

    procedure FrP2_TxtB01_PlainTxt(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP2_TxtB01_PlainTxt(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP3_TxtNb_TxtNb(var F: FieldRef)
    var
        V1: Text;
        V2: Text;
    begin
        V1 := '00000000-0000-0000-0000-000000000000';
        V2 := '1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9';
        F.SetFilter('%1|%2', V1, V2);
    end;

    procedure FrP3_TxtNb_TxtNb(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP3_TxtNb_TxtNb(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP3_PlainTxt_TxtNb(var F: FieldRef)
    var
        V1: Text;
        V2: Text;
    begin
        V1 := '{00000000-0000-0000-0000-000000000000}';
        V2 := '1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9';
        F.SetFilter('%1|%2', V1, V2);
    end;

    procedure FrP3_PlainTxt_TxtNb(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP3_PlainTxt_TxtNb(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP3_TxtNb_PlainTxt(var F: FieldRef)
    var
        V1: Text;
        V2: Text;
    begin
        V1 := '00000000-0000-0000-0000-000000000000';
        V2 := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        F.SetFilter('%1|%2', V1, V2);
    end;

    procedure FrP3_TxtNb_PlainTxt(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP3_TxtNb_PlainTxt(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP3_CodeNb_CodeNb(var F: FieldRef)
    var
        V1: Code[50];
        V2: Code[50];
    begin
        V1 := '00000000-0000-0000-0000-000000000000';
        V2 := '1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9';
        F.SetFilter('%1|%2', V1, V2);
    end;

    procedure FrP3_CodeNb_CodeNb(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP3_CodeNb_CodeNb(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP3_PlainCode_CodeNb(var F: FieldRef)
    var
        V1: Code[50];
        V2: Code[50];
    begin
        V1 := '{00000000-0000-0000-0000-000000000000}';
        V2 := '1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9';
        F.SetFilter('%1|%2', V1, V2);
    end;

    procedure FrP3_PlainCode_CodeNb(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP3_PlainCode_CodeNb(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP3_CodeNb_PlainCode(var F: FieldRef)
    var
        V1: Code[50];
        V2: Code[50];
    begin
        V1 := '00000000-0000-0000-0000-000000000000';
        V2 := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        F.SetFilter('%1|%2', V1, V2);
    end;

    procedure FrP3_CodeNb_PlainCode(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP3_CodeNb_PlainCode(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP3_LitNb_LitNb(var F: FieldRef)
    begin
        F.SetFilter('%1|%2', '00000000-0000-0000-0000-000000000000', '1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9');
    end;

    procedure FrP3_LitNb_LitNb(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP3_LitNb_LitNb(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP3_PlainLit_LitNb(var F: FieldRef)
    begin
        F.SetFilter('%1|%2', '{00000000-0000-0000-0000-000000000000}', '1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9');
    end;

    procedure FrP3_PlainLit_LitNb(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP3_PlainLit_LitNb(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP3_LitNb_PlainLit(var F: FieldRef)
    begin
        F.SetFilter('%1|%2', '00000000-0000-0000-0000-000000000000', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
    end;

    procedure FrP3_LitNb_PlainLit(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP3_LitNb_PlainLit(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP3_TxtLo_TxtLo(var F: FieldRef)
    var
        V1: Text;
        V2: Text;
    begin
        V1 := '{00000000-0000-0000-0000-000000000000}';
        V2 := '{1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9}';
        F.SetFilter('%1|%2', V1, V2);
    end;

    procedure FrP3_TxtLo_TxtLo(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP3_TxtLo_TxtLo(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP3_PlainTxt_TxtLo(var F: FieldRef)
    var
        V1: Text;
        V2: Text;
    begin
        V1 := '{00000000-0000-0000-0000-000000000000}';
        V2 := '{1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9}';
        F.SetFilter('%1|%2', V1, V2);
    end;

    procedure FrP3_PlainTxt_TxtLo(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP3_PlainTxt_TxtLo(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP3_TxtLo_PlainTxt(var F: FieldRef)
    var
        V1: Text;
        V2: Text;
    begin
        V1 := '{00000000-0000-0000-0000-000000000000}';
        V2 := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        F.SetFilter('%1|%2', V1, V2);
    end;

    procedure FrP3_TxtLo_PlainTxt(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP3_TxtLo_PlainTxt(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP3_CodeLo_CodeLo(var F: FieldRef)
    var
        V1: Code[50];
        V2: Code[50];
    begin
        V1 := '{00000000-0000-0000-0000-000000000000}';
        V2 := '{1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9}';
        F.SetFilter('%1|%2', V1, V2);
    end;

    procedure FrP3_CodeLo_CodeLo(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP3_CodeLo_CodeLo(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP3_PlainCode_CodeLo(var F: FieldRef)
    var
        V1: Code[50];
        V2: Code[50];
    begin
        V1 := '{00000000-0000-0000-0000-000000000000}';
        V2 := '{1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9}';
        F.SetFilter('%1|%2', V1, V2);
    end;

    procedure FrP3_PlainCode_CodeLo(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP3_PlainCode_CodeLo(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP3_CodeLo_PlainCode(var F: FieldRef)
    var
        V1: Code[50];
        V2: Code[50];
    begin
        V1 := '{00000000-0000-0000-0000-000000000000}';
        V2 := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        F.SetFilter('%1|%2', V1, V2);
    end;

    procedure FrP3_CodeLo_PlainCode(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP3_CodeLo_PlainCode(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP3_LitLo_LitLo(var F: FieldRef)
    begin
        F.SetFilter('%1|%2', '{00000000-0000-0000-0000-000000000000}', '{1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9}');
    end;

    procedure FrP3_LitLo_LitLo(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP3_LitLo_LitLo(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP3_PlainLit_LitLo(var F: FieldRef)
    begin
        F.SetFilter('%1|%2', '{00000000-0000-0000-0000-000000000000}', '{1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9}');
    end;

    procedure FrP3_PlainLit_LitLo(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP3_PlainLit_LitLo(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP3_LitLo_PlainLit(var F: FieldRef)
    begin
        F.SetFilter('%1|%2', '{00000000-0000-0000-0000-000000000000}', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
    end;

    procedure FrP3_LitLo_PlainLit(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP3_LitLo_PlainLit(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP3_TxtLn_TxtLn(var F: FieldRef)
    var
        V1: Text;
        V2: Text;
    begin
        V1 := '00000000-0000-0000-0000-000000000000';
        V2 := '1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9';
        F.SetFilter('%1|%2', V1, V2);
    end;

    procedure FrP3_TxtLn_TxtLn(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP3_TxtLn_TxtLn(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP3_PlainTxt_TxtLn(var F: FieldRef)
    var
        V1: Text;
        V2: Text;
    begin
        V1 := '{00000000-0000-0000-0000-000000000000}';
        V2 := '1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9';
        F.SetFilter('%1|%2', V1, V2);
    end;

    procedure FrP3_PlainTxt_TxtLn(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP3_PlainTxt_TxtLn(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP3_TxtLn_PlainTxt(var F: FieldRef)
    var
        V1: Text;
        V2: Text;
    begin
        V1 := '00000000-0000-0000-0000-000000000000';
        V2 := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        F.SetFilter('%1|%2', V1, V2);
    end;

    procedure FrP3_TxtLn_PlainTxt(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP3_TxtLn_PlainTxt(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP3_CodeLn_CodeLn(var F: FieldRef)
    var
        V1: Code[50];
        V2: Code[50];
    begin
        V1 := '00000000-0000-0000-0000-000000000000';
        V2 := '1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9';
        F.SetFilter('%1|%2', V1, V2);
    end;

    procedure FrP3_CodeLn_CodeLn(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP3_CodeLn_CodeLn(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP3_PlainCode_CodeLn(var F: FieldRef)
    var
        V1: Code[50];
        V2: Code[50];
    begin
        V1 := '{00000000-0000-0000-0000-000000000000}';
        V2 := '1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9';
        F.SetFilter('%1|%2', V1, V2);
    end;

    procedure FrP3_PlainCode_CodeLn(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP3_PlainCode_CodeLn(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP3_CodeLn_PlainCode(var F: FieldRef)
    var
        V1: Code[50];
        V2: Code[50];
    begin
        V1 := '00000000-0000-0000-0000-000000000000';
        V2 := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        F.SetFilter('%1|%2', V1, V2);
    end;

    procedure FrP3_CodeLn_PlainCode(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP3_CodeLn_PlainCode(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP3_LitLn_LitLn(var F: FieldRef)
    begin
        F.SetFilter('%1|%2', '00000000-0000-0000-0000-000000000000', '1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9');
    end;

    procedure FrP3_LitLn_LitLn(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP3_LitLn_LitLn(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP3_PlainLit_LitLn(var F: FieldRef)
    begin
        F.SetFilter('%1|%2', '{00000000-0000-0000-0000-000000000000}', '1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9');
    end;

    procedure FrP3_PlainLit_LitLn(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP3_PlainLit_LitLn(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP3_LitLn_PlainLit(var F: FieldRef)
    begin
        F.SetFilter('%1|%2', '00000000-0000-0000-0000-000000000000', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
    end;

    procedure FrP3_LitLn_PlainLit(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP3_LitLn_PlainLit(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP4_LblB11_LblB11(var F: FieldRef)
    var
        V1: Label ' {00000000-0000-0000-0000-000000000000} ';
        V2: Label ' {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} ';
    begin
        F.SetFilter('%1|%2', V1, V2);
    end;

    procedure FrP4_LblB11_LblB11(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP4_LblB11_LblB11(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP4_LblB22_LblB22(var F: FieldRef)
    var
        V1: Label '  {00000000-0000-0000-0000-000000000000}  ';
        V2: Label '  {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}  ';
    begin
        F.SetFilter('%1|%2', V1, V2);
    end;

    procedure FrP4_LblB22_LblB22(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP4_LblB22_LblB22(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP4_GuidVar_LblB11(var F: FieldRef)
    var
        V1: Guid;
        V2: Label ' {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} ';
    begin
        Evaluate(V1, '{00000000-0000-0000-0000-000000000000}');
        F.SetFilter('%1|%2', V1, V2);
    end;

    procedure FrP4_GuidVar_LblB11(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP4_GuidVar_LblB11(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP4_LblB11_GuidVar(var F: FieldRef)
    var
        V1: Label ' {00000000-0000-0000-0000-000000000000} ';
        V2: Guid;
    begin
        Evaluate(V2, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F.SetFilter('%1|%2', V1, V2);
    end;

    procedure FrP4_LblB11_GuidVar(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP4_LblB11_GuidVar(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrP4_Txt_LblB11(var F: FieldRef)
    var
        V1: Text;
        V2: Label ' {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} ';
    begin
        V1 := '{00000000-0000-0000-0000-000000000000}';
        F.SetFilter('%1|%2', V1, V2);
    end;

    procedure FrP4_Txt_LblB11(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrP4_Txt_LblB11(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrS4_LblGuid(var F: FieldRef; FilterText: Text)
    var
        V2: Label '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
    begin
        F.SetFilter(FilterText, V2);
    end;

    procedure FrS4_LblGuid(FilterText: Text): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrS4_LblGuid(F, FilterText), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrS4_LblGuidB11(var F: FieldRef; FilterText: Text)
    var
        V2: Label ' {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} ';
    begin
        F.SetFilter(FilterText, V2);
    end;

    procedure FrS4_LblGuidB11(FilterText: Text): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrS4_LblGuidB11(F, FilterText), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrS4_LblGuidB22(var F: FieldRef; FilterText: Text)
    var
        V2: Label '  {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}  ';
    begin
        F.SetFilter(FilterText, V2);
    end;

    procedure FrS4_LblGuidB22(FilterText: Text): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrS4_LblGuidB22(F, FilterText), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrS4_LblNullB11(var F: FieldRef; FilterText: Text)
    var
        V1: Label ' {00000000-0000-0000-0000-000000000000} ';
    begin
        F.SetFilter(FilterText, V1);
    end;

    procedure FrS4_LblNullB11(FilterText: Text): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrS4_LblNullB11(F, FilterText), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrS4_LblGuidB10(var F: FieldRef; FilterText: Text)
    var
        V2: Label ' {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
    begin
        F.SetFilter(FilterText, V2);
    end;

    procedure FrS4_LblGuidB10(FilterText: Text): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrS4_LblGuidB10(F, FilterText), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrS4_LblGuidB01(var F: FieldRef; FilterText: Text)
    var
        V2: Label '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} ';
    begin
        F.SetFilter(FilterText, V2);
    end;

    procedure FrS4_LblGuidB01(FilterText: Text): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrS4_LblGuidB01(F, FilterText), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrS4_LblXy(var F: FieldRef; FilterText: Text)
    var
        V2: Label 'XY';
    begin
        F.SetFilter(FilterText, V2);
    end;

    procedure FrS4_LblXy(FilterText: Text): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrS4_LblXy(F, FilterText), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrS5_A_Txt(var F: FieldRef; FilterText: Text)
    var
        V2: Text;
    begin
        V2 := 'A';
        F.SetFilter(FilterText, V2);
    end;

    procedure FrS5_A_Txt(FilterText: Text): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrS5_A_Txt(F, FilterText), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrS5_A_Code(var F: FieldRef; FilterText: Text)
    var
        V2: Code[50];
    begin
        V2 := 'A';
        F.SetFilter(FilterText, V2);
    end;

    procedure FrS5_A_Code(FilterText: Text): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrS5_A_Code(F, FilterText), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrS5_A_Lit(var F: FieldRef; FilterText: Text)
    begin
        F.SetFilter(FilterText, 'A');
    end;

    procedure FrS5_A_Lit(FilterText: Text): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrS5_A_Lit(F, FilterText), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrS5_Abc_Txt(var F: FieldRef; FilterText: Text)
    var
        V2: Text;
    begin
        V2 := 'ABC';
        F.SetFilter(FilterText, V2);
    end;

    procedure FrS5_Abc_Txt(FilterText: Text): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrS5_Abc_Txt(F, FilterText), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrS5_Abc_Code(var F: FieldRef; FilterText: Text)
    var
        V2: Code[50];
    begin
        V2 := 'ABC';
        F.SetFilter(FilterText, V2);
    end;

    procedure FrS5_Abc_Code(FilterText: Text): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrS5_Abc_Code(F, FilterText), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrS5_Abc_Lit(var F: FieldRef; FilterText: Text)
    begin
        F.SetFilter(FilterText, 'ABC');
    end;

    procedure FrS5_Abc_Lit(FilterText: Text): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrS5_Abc_Lit(F, FilterText), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrS5_Abcd_Txt(var F: FieldRef; FilterText: Text)
    var
        V2: Text;
    begin
        V2 := 'ABCD';
        F.SetFilter(FilterText, V2);
    end;

    procedure FrS5_Abcd_Txt(FilterText: Text): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrS5_Abcd_Txt(F, FilterText), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrS5_Abcd_Code(var F: FieldRef; FilterText: Text)
    var
        V2: Code[50];
    begin
        V2 := 'ABCD';
        F.SetFilter(FilterText, V2);
    end;

    procedure FrS5_Abcd_Code(FilterText: Text): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrS5_Abcd_Code(F, FilterText), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrS5_Abcd_Lit(var F: FieldRef; FilterText: Text)
    begin
        F.SetFilter(FilterText, 'ABCD');
    end;

    procedure FrS5_Abcd_Lit(FilterText: Text): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrS5_Abcd_Lit(F, FilterText), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrS5_Abcde_Txt(var F: FieldRef; FilterText: Text)
    var
        V2: Text;
    begin
        V2 := 'ABCDE';
        F.SetFilter(FilterText, V2);
    end;

    procedure FrS5_Abcde_Txt(FilterText: Text): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrS5_Abcde_Txt(F, FilterText), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrS5_Abcde_Code(var F: FieldRef; FilterText: Text)
    var
        V2: Code[50];
    begin
        V2 := 'ABCDE';
        F.SetFilter(FilterText, V2);
    end;

    procedure FrS5_Abcde_Code(FilterText: Text): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrS5_Abcde_Code(F, FilterText), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrS5_Abcde_Lit(var F: FieldRef; FilterText: Text)
    begin
        F.SetFilter(FilterText, 'ABCDE');
    end;

    procedure FrS5_Abcde_Lit(FilterText: Text): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrS5_Abcde_Lit(F, FilterText), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrS5_Abcdefgh_Txt(var F: FieldRef; FilterText: Text)
    var
        V2: Text;
    begin
        V2 := 'ABCDEFGH';
        F.SetFilter(FilterText, V2);
    end;

    procedure FrS5_Abcdefgh_Txt(FilterText: Text): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrS5_Abcdefgh_Txt(F, FilterText), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrS5_Abcdefgh_Code(var F: FieldRef; FilterText: Text)
    var
        V2: Code[50];
    begin
        V2 := 'ABCDEFGH';
        F.SetFilter(FilterText, V2);
    end;

    procedure FrS5_Abcdefgh_Code(FilterText: Text): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrS5_Abcdefgh_Code(F, FilterText), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrS5_Abcdefgh_Lit(var F: FieldRef; FilterText: Text)
    begin
        F.SetFilter(FilterText, 'ABCDEFGH');
    end;

    procedure FrS5_Abcdefgh_Lit(FilterText: Text): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrS5_Abcdefgh_Lit(F, FilterText), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrS5_Ghij_Txt(var F: FieldRef; FilterText: Text)
    var
        V2: Text;
    begin
        V2 := 'GHIJ';
        F.SetFilter(FilterText, V2);
    end;

    procedure FrS5_Ghij_Txt(FilterText: Text): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrS5_Ghij_Txt(F, FilterText), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrS5_Ghij_Code(var F: FieldRef; FilterText: Text)
    var
        V2: Code[50];
    begin
        V2 := 'GHIJ';
        F.SetFilter(FilterText, V2);
    end;

    procedure FrS5_Ghij_Code(FilterText: Text): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrS5_Ghij_Code(F, FilterText), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrS5_Ghij_Lit(var F: FieldRef; FilterText: Text)
    begin
        F.SetFilter(FilterText, 'GHIJ');
    end;

    procedure FrS5_Ghij_Lit(FilterText: Text): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrS5_Ghij_Lit(F, FilterText), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrS5_Z_Txt(var F: FieldRef; FilterText: Text)
    var
        V2: Text;
    begin
        V2 := 'Z';
        F.SetFilter(FilterText, V2);
    end;

    procedure FrS5_Z_Txt(FilterText: Text): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrS5_Z_Txt(F, FilterText), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrS5_Z_Code(var F: FieldRef; FilterText: Text)
    var
        V2: Code[50];
    begin
        V2 := 'Z';
        F.SetFilter(FilterText, V2);
    end;

    procedure FrS5_Z_Code(FilterText: Text): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrS5_Z_Code(F, FilterText), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrS5_Z_Lit(var F: FieldRef; FilterText: Text)
    begin
        F.SetFilter(FilterText, 'Z');
    end;

    procedure FrS5_Z_Lit(FilterText: Text): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrS5_Z_Lit(F, FilterText), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrS5_Hex31_Txt(var F: FieldRef; FilterText: Text)
    var
        V2: Text;
    begin
        V2 := 'ABCDEFABCDEFABCDEFABCDEFABCDEFA';
        F.SetFilter(FilterText, V2);
    end;

    procedure FrS5_Hex31_Txt(FilterText: Text): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrS5_Hex31_Txt(F, FilterText), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrS5_Hex31_Code(var F: FieldRef; FilterText: Text)
    var
        V2: Code[50];
    begin
        V2 := 'ABCDEFABCDEFABCDEFABCDEFABCDEFA';
        F.SetFilter(FilterText, V2);
    end;

    procedure FrS5_Hex31_Code(FilterText: Text): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrS5_Hex31_Code(F, FilterText), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrS5_Hex31_Lit(var F: FieldRef; FilterText: Text)
    begin
        F.SetFilter(FilterText, 'ABCDEFABCDEFABCDEFABCDEFABCDEFA');
    end;

    procedure FrS5_Hex31_Lit(FilterText: Text): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrS5_Hex31_Lit(F, FilterText), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrS5_Hex33_Txt(var F: FieldRef; FilterText: Text)
    var
        V2: Text;
    begin
        V2 := 'ABCDEFABCDEFABCDEFABCDEFABCDEFABC';
        F.SetFilter(FilterText, V2);
    end;

    procedure FrS5_Hex33_Txt(FilterText: Text): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrS5_Hex33_Txt(F, FilterText), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrS5_Hex33_Code(var F: FieldRef; FilterText: Text)
    var
        V2: Code[50];
    begin
        V2 := 'ABCDEFABCDEFABCDEFABCDEFABCDEFABC';
        F.SetFilter(FilterText, V2);
    end;

    procedure FrS5_Hex33_Code(FilterText: Text): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrS5_Hex33_Code(F, FilterText), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrS5_Hex33_Lit(var F: FieldRef; FilterText: Text)
    begin
        F.SetFilter(FilterText, 'ABCDEFABCDEFABCDEFABCDEFABCDEFABC');
    end;

    procedure FrS5_Hex33_Lit(FilterText: Text): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrS5_Hex33_Lit(F, FilterText), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrS5_G32_Txt(var F: FieldRef; FilterText: Text)
    var
        V2: Text;
    begin
        V2 := 'GBCDEFABCDEFABCDEFABCDEFABCDEFAB';
        F.SetFilter(FilterText, V2);
    end;

    procedure FrS5_G32_Txt(FilterText: Text): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrS5_G32_Txt(F, FilterText), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrS5_G32_Code(var F: FieldRef; FilterText: Text)
    var
        V2: Code[50];
    begin
        V2 := 'GBCDEFABCDEFABCDEFABCDEFABCDEFAB';
        F.SetFilter(FilterText, V2);
    end;

    procedure FrS5_G32_Code(FilterText: Text): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrS5_G32_Code(F, FilterText), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrS5_G32_Lit(var F: FieldRef; FilterText: Text)
    begin
        F.SetFilter(FilterText, 'GBCDEFABCDEFABCDEFABCDEFABCDEFAB');
    end;

    procedure FrS5_G32_Lit(FilterText: Text): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrS5_G32_Lit(F, FilterText), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrS5_D1_Txt(var F: FieldRef; FilterText: Text)
    var
        V2: Text;
    begin
        V2 := '1';
        F.SetFilter(FilterText, V2);
    end;

    procedure FrS5_D1_Txt(FilterText: Text): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrS5_D1_Txt(F, FilterText), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrS5_D1_Code(var F: FieldRef; FilterText: Text)
    var
        V2: Code[50];
    begin
        V2 := '1';
        F.SetFilter(FilterText, V2);
    end;

    procedure FrS5_D1_Code(FilterText: Text): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrS5_D1_Code(F, FilterText), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrS5_D1_Lit(var F: FieldRef; FilterText: Text)
    begin
        F.SetFilter(FilterText, '1');
    end;

    procedure FrS5_D1_Lit(FilterText: Text): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrS5_D1_Lit(F, FilterText), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrS5_D2_Txt(var F: FieldRef; FilterText: Text)
    var
        V2: Text;
    begin
        V2 := '12';
        F.SetFilter(FilterText, V2);
    end;

    procedure FrS5_D2_Txt(FilterText: Text): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrS5_D2_Txt(F, FilterText), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrS5_D2_Code(var F: FieldRef; FilterText: Text)
    var
        V2: Code[50];
    begin
        V2 := '12';
        F.SetFilter(FilterText, V2);
    end;

    procedure FrS5_D2_Code(FilterText: Text): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrS5_D2_Code(F, FilterText), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrS5_D2_Lit(var F: FieldRef; FilterText: Text)
    begin
        F.SetFilter(FilterText, '12');
    end;

    procedure FrS5_D2_Lit(FilterText: Text): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrS5_D2_Lit(F, FilterText), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrS5_D8_Txt(var F: FieldRef; FilterText: Text)
    var
        V2: Text;
    begin
        V2 := '12345678';
        F.SetFilter(FilterText, V2);
    end;

    procedure FrS5_D8_Txt(FilterText: Text): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrS5_D8_Txt(F, FilterText), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrS5_D8_Code(var F: FieldRef; FilterText: Text)
    var
        V2: Code[50];
    begin
        V2 := '12345678';
        F.SetFilter(FilterText, V2);
    end;

    procedure FrS5_D8_Code(FilterText: Text): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrS5_D8_Code(F, FilterText), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrS5_D8_Lit(var F: FieldRef; FilterText: Text)
    begin
        F.SetFilter(FilterText, '12345678');
    end;

    procedure FrS5_D8_Lit(FilterText: Text): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrS5_D8_Lit(F, FilterText), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrS5_D31_Txt(var F: FieldRef; FilterText: Text)
    var
        V2: Text;
    begin
        V2 := '1F2E3D4C5B6A49788695A4B3C2D1E0F';
        F.SetFilter(FilterText, V2);
    end;

    procedure FrS5_D31_Txt(FilterText: Text): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrS5_D31_Txt(F, FilterText), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrS5_D31_Code(var F: FieldRef; FilterText: Text)
    var
        V2: Code[50];
    begin
        V2 := '1F2E3D4C5B6A49788695A4B3C2D1E0F';
        F.SetFilter(FilterText, V2);
    end;

    procedure FrS5_D31_Code(FilterText: Text): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrS5_D31_Code(F, FilterText), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrS5_D31_Lit(var F: FieldRef; FilterText: Text)
    begin
        F.SetFilter(FilterText, '1F2E3D4C5B6A49788695A4B3C2D1E0F');
    end;

    procedure FrS5_D31_Lit(FilterText: Text): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrS5_D31_Lit(F, FilterText), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrS6_LoHexDigits_Txt(var F: FieldRef; FilterText: Text)
    var
        V2: Text;
    begin
        V2 := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        F.SetFilter(FilterText, V2);
    end;

    procedure FrS6_LoHexDigits_Txt(FilterText: Text): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrS6_LoHexDigits_Txt(F, FilterText), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrS6_LoHexDigits_Code(var F: FieldRef; FilterText: Text)
    var
        V2: Code[50];
    begin
        V2 := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        F.SetFilter(FilterText, V2);
    end;

    procedure FrS6_LoHexDigits_Code(FilterText: Text): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrS6_LoHexDigits_Code(F, FilterText), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrS6_LoHexDigits_Lit(var F: FieldRef; FilterText: Text)
    begin
        F.SetFilter(FilterText, '1f2e3d4c5b6a49788695a4b3c2d1e0f9');
    end;

    procedure FrS6_LoHexDigits_Lit(FilterText: Text): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrS6_LoHexDigits_Lit(F, FilterText), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrS6_LoHexLetters_Txt(var F: FieldRef; FilterText: Text)
    var
        V2: Text;
    begin
        V2 := 'abcdefabcdefabcdefabcdefabcdefab';
        F.SetFilter(FilterText, V2);
    end;

    procedure FrS6_LoHexLetters_Txt(FilterText: Text): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrS6_LoHexLetters_Txt(F, FilterText), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrS6_LoHexLetters_Code(var F: FieldRef; FilterText: Text)
    var
        V2: Code[50];
    begin
        V2 := 'abcdefabcdefabcdefabcdefabcdefab';
        F.SetFilter(FilterText, V2);
    end;

    procedure FrS6_LoHexLetters_Code(FilterText: Text): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrS6_LoHexLetters_Code(F, FilterText), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrS6_LoHexLetters_Lit(var F: FieldRef; FilterText: Text)
    begin
        F.SetFilter(FilterText, 'abcdefabcdefabcdefabcdefabcdefab');
    end;

    procedure FrS6_LoHexLetters_Lit(FilterText: Text): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrS6_LoHexLetters_Lit(F, FilterText), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrS6_MixHex_Txt(var F: FieldRef; FilterText: Text)
    var
        V2: Text;
    begin
        V2 := '1F2E3D4C5B6A49788695a4b3c2d1e0f9';
        F.SetFilter(FilterText, V2);
    end;

    procedure FrS6_MixHex_Txt(FilterText: Text): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrS6_MixHex_Txt(F, FilterText), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrS6_MixHex_Code(var F: FieldRef; FilterText: Text)
    var
        V2: Code[50];
    begin
        V2 := '1F2E3D4C5B6A49788695a4b3c2d1e0f9';
        F.SetFilter(FilterText, V2);
    end;

    procedure FrS6_MixHex_Code(FilterText: Text): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrS6_MixHex_Code(F, FilterText), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrS6_MixHex_Lit(var F: FieldRef; FilterText: Text)
    begin
        F.SetFilter(FilterText, '1F2E3D4C5B6A49788695a4b3c2d1e0f9');
    end;

    procedure FrS6_MixHex_Lit(FilterText: Text): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrS6_MixHex_Lit(F, FilterText), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;
}

codeunit 94023 "GSL Shape Record Tests"
{
    Subtype = Test;

    [Test]
    procedure Rec_P1_XyTxt_GuidVar()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP1_XyTxt_GuidVar());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P1_GuidVar_XyTxt()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP1_GuidVar_XyTxt());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P1_XyTxt_Txt()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP1_XyTxt_Txt());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P1_Txt_XyTxt()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP1_Txt_XyTxt());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P1_XyTxt_Code()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP1_XyTxt_Code());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P1_Code_XyTxt()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP1_Code_XyTxt());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P1_XyTxt_Lit()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP1_XyTxt_Lit());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P1_Lit_XyTxt()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP1_Lit_XyTxt());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P1_XyCode_GuidVar()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP1_XyCode_GuidVar());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P1_GuidVar_XyCode()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP1_GuidVar_XyCode());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P1_XyCode_Txt()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP1_XyCode_Txt());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P1_Txt_XyCode()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP1_Txt_XyCode());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P1_XyCode_Code()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP1_XyCode_Code());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P1_Code_XyCode()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP1_Code_XyCode());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P1_XyCode_Lit()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP1_XyCode_Lit());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P1_Lit_XyCode()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP1_Lit_XyCode());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P1_XyLit_GuidVar()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP1_XyLit_GuidVar());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P1_GuidVar_XyLit()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP1_GuidVar_XyLit());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P1_XyLit_Txt()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP1_XyLit_Txt());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P1_Txt_XyLit()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP1_Txt_XyLit());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P1_XyLit_Code()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP1_XyLit_Code());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P1_Code_XyLit()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP1_Code_XyLit());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P1_XyLit_Lit()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP1_XyLit_Lit());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P1_Lit_XyLit()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP1_Lit_XyLit());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P1_XyTxt_XyTxt()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP1_XyTxt_XyTxt());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P1_XyTxt_XyCode()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP1_XyTxt_XyCode());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P1_XyTxt_XyLit()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP1_XyTxt_XyLit());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P1_XyCode_XyTxt()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP1_XyCode_XyTxt());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P1_XyCode_XyCode()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP1_XyCode_XyCode());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P1_XyCode_XyLit()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP1_XyCode_XyLit());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P1_XyLit_XyTxt()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP1_XyLit_XyTxt());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P1_XyLit_XyCode()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP1_XyLit_XyCode());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P2_TxtB22_TxtB22()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP2_TxtB22_TxtB22());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P2_PlainTxt_TxtB22()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP2_PlainTxt_TxtB22());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P2_TxtB22_PlainTxt()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP2_TxtB22_PlainTxt());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P2_CodeB22_CodeB22()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP2_CodeB22_CodeB22());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P2_PlainCode_CodeB22()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP2_PlainCode_CodeB22());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P2_CodeB22_PlainCode()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP2_CodeB22_PlainCode());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P2_LitB22_LitB22()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP2_LitB22_LitB22());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P2_PlainLit_LitB22()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP2_PlainLit_LitB22());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P2_LitB22_PlainLit()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP2_LitB22_PlainLit());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P2_GuidVar_TxtB22()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP2_GuidVar_TxtB22());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P2_TxtB22_GuidVar()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP2_TxtB22_GuidVar());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P2_GuidVar_CodeB22()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP2_GuidVar_CodeB22());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P2_CodeB22_GuidVar()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP2_CodeB22_GuidVar());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P2_GuidVar_LitB22()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP2_GuidVar_LitB22());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P2_LitB22_GuidVar()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP2_LitB22_GuidVar());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P2_TxtB10_TxtB10()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP2_TxtB10_TxtB10());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P2_PlainTxt_TxtB10()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP2_PlainTxt_TxtB10());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P2_TxtB10_PlainTxt()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP2_TxtB10_PlainTxt());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P2_TxtB01_TxtB01()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP2_TxtB01_TxtB01());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P2_PlainTxt_TxtB01()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP2_PlainTxt_TxtB01());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P2_TxtB01_PlainTxt()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP2_TxtB01_PlainTxt());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P3_TxtNb_TxtNb()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP3_TxtNb_TxtNb());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P3_PlainTxt_TxtNb()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP3_PlainTxt_TxtNb());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P3_TxtNb_PlainTxt()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP3_TxtNb_PlainTxt());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P3_CodeNb_CodeNb()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP3_CodeNb_CodeNb());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P3_PlainCode_CodeNb()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP3_PlainCode_CodeNb());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P3_CodeNb_PlainCode()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP3_CodeNb_PlainCode());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P3_LitNb_LitNb()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP3_LitNb_LitNb());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P3_PlainLit_LitNb()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP3_PlainLit_LitNb());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P3_LitNb_PlainLit()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP3_LitNb_PlainLit());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P3_TxtLo_TxtLo()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP3_TxtLo_TxtLo());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P3_PlainTxt_TxtLo()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP3_PlainTxt_TxtLo());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P3_TxtLo_PlainTxt()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP3_TxtLo_PlainTxt());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P3_CodeLo_CodeLo()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP3_CodeLo_CodeLo());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P3_PlainCode_CodeLo()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP3_PlainCode_CodeLo());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P3_CodeLo_PlainCode()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP3_CodeLo_PlainCode());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P3_LitLo_LitLo()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP3_LitLo_LitLo());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P3_PlainLit_LitLo()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP3_PlainLit_LitLo());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P3_LitLo_PlainLit()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP3_LitLo_PlainLit());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P3_TxtLn_TxtLn()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP3_TxtLn_TxtLn());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P3_PlainTxt_TxtLn()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP3_PlainTxt_TxtLn());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P3_TxtLn_PlainTxt()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP3_TxtLn_PlainTxt());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P3_CodeLn_CodeLn()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP3_CodeLn_CodeLn());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P3_PlainCode_CodeLn()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP3_PlainCode_CodeLn());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P3_CodeLn_PlainCode()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP3_CodeLn_PlainCode());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P3_LitLn_LitLn()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP3_LitLn_LitLn());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P3_PlainLit_LitLn()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP3_PlainLit_LitLn());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P3_LitLn_PlainLit()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP3_LitLn_PlainLit());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P4_LblB11_LblB11()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP4_LblB11_LblB11());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P4_LblB22_LblB22()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP4_LblB22_LblB22());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P4_GuidVar_LblB11()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP4_GuidVar_LblB11());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P4_LblB11_GuidVar()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP4_LblB11_GuidVar());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_P4_Txt_LblB11()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.RecP4_Txt_LblB11());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_S4_LblGuid()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Shape.RecS4_LblGuid('%1'));
        Probe.Observe('ne', Shape.RecS4_LblGuid('<>%1'));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_S4_LblGuidB11()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Shape.RecS4_LblGuidB11('%1'));
        Probe.Observe('ne', Shape.RecS4_LblGuidB11('<>%1'));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_S4_LblGuidB22()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Shape.RecS4_LblGuidB22('%1'));
        Probe.Observe('ne', Shape.RecS4_LblGuidB22('<>%1'));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_S4_LblNullB11()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Shape.RecS4_LblNullB11('%1'));
        Probe.Observe('ne', Shape.RecS4_LblNullB11('<>%1'));
        Probe.Expect('eq', 'ok: {00000000-0000-0000-0000-000000000000} n=1');
        Probe.Expect('ne', 'ok: <>{00000000-0000-0000-0000-000000000000} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_S4_LblGuidB10()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Shape.RecS4_LblGuidB10('%1'));
        Probe.Observe('ne', Shape.RecS4_LblGuidB10('<>%1'));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_S4_LblGuidB01()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Shape.RecS4_LblGuidB01('%1'));
        Probe.Observe('ne', Shape.RecS4_LblGuidB01('<>%1'));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_S4_LblXy()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Shape.RecS4_LblXy('%1'));
        Probe.Observe('ne', Shape.RecS4_LblXy('<>%1'));
        Probe.Expect('eq', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_S5_A()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq_Txt', Shape.RecS5_A_Txt('%1'));
        Probe.Observe('ne_Txt', Shape.RecS5_A_Txt('<>%1'));
        Probe.Observe('eq_Code', Shape.RecS5_A_Code('%1'));
        Probe.Observe('ne_Code', Shape.RecS5_A_Code('<>%1'));
        Probe.Observe('eq_Lit', Shape.RecS5_A_Lit('%1'));
        Probe.Observe('ne_Lit', Shape.RecS5_A_Lit('<>%1'));
        Probe.Expect('eq_Txt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Txt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('eq_Code', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Code', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('eq_Lit', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Lit', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_S5_Abc()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq_Txt', Shape.RecS5_Abc_Txt('%1'));
        Probe.Observe('ne_Txt', Shape.RecS5_Abc_Txt('<>%1'));
        Probe.Observe('eq_Code', Shape.RecS5_Abc_Code('%1'));
        Probe.Observe('ne_Code', Shape.RecS5_Abc_Code('<>%1'));
        Probe.Observe('eq_Lit', Shape.RecS5_Abc_Lit('%1'));
        Probe.Observe('ne_Lit', Shape.RecS5_Abc_Lit('<>%1'));
        Probe.Expect('eq_Txt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Txt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('eq_Code', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Code', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('eq_Lit', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Lit', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_S5_Abcd()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq_Txt', Shape.RecS5_Abcd_Txt('%1'));
        Probe.Observe('ne_Txt', Shape.RecS5_Abcd_Txt('<>%1'));
        Probe.Observe('eq_Code', Shape.RecS5_Abcd_Code('%1'));
        Probe.Observe('ne_Code', Shape.RecS5_Abcd_Code('<>%1'));
        Probe.Observe('eq_Lit', Shape.RecS5_Abcd_Lit('%1'));
        Probe.Observe('ne_Lit', Shape.RecS5_Abcd_Lit('<>%1'));
        Probe.Expect('eq_Txt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Txt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('eq_Code', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Code', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('eq_Lit', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Lit', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_S5_Abcde()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq_Txt', Shape.RecS5_Abcde_Txt('%1'));
        Probe.Observe('ne_Txt', Shape.RecS5_Abcde_Txt('<>%1'));
        Probe.Observe('eq_Code', Shape.RecS5_Abcde_Code('%1'));
        Probe.Observe('ne_Code', Shape.RecS5_Abcde_Code('<>%1'));
        Probe.Observe('eq_Lit', Shape.RecS5_Abcde_Lit('%1'));
        Probe.Observe('ne_Lit', Shape.RecS5_Abcde_Lit('<>%1'));
        Probe.Expect('eq_Txt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Txt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('eq_Code', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Code', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('eq_Lit', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Lit', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_S5_Abcdefgh()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq_Txt', Shape.RecS5_Abcdefgh_Txt('%1'));
        Probe.Observe('ne_Txt', Shape.RecS5_Abcdefgh_Txt('<>%1'));
        Probe.Observe('eq_Code', Shape.RecS5_Abcdefgh_Code('%1'));
        Probe.Observe('ne_Code', Shape.RecS5_Abcdefgh_Code('<>%1'));
        Probe.Observe('eq_Lit', Shape.RecS5_Abcdefgh_Lit('%1'));
        Probe.Observe('ne_Lit', Shape.RecS5_Abcdefgh_Lit('<>%1'));
        Probe.Expect('eq_Txt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Txt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('eq_Code', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Code', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('eq_Lit', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Lit', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_S5_Ghij()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq_Txt', Shape.RecS5_Ghij_Txt('%1'));
        Probe.Observe('ne_Txt', Shape.RecS5_Ghij_Txt('<>%1'));
        Probe.Observe('eq_Code', Shape.RecS5_Ghij_Code('%1'));
        Probe.Observe('ne_Code', Shape.RecS5_Ghij_Code('<>%1'));
        Probe.Observe('eq_Lit', Shape.RecS5_Ghij_Lit('%1'));
        Probe.Observe('ne_Lit', Shape.RecS5_Ghij_Lit('<>%1'));
        Probe.Expect('eq_Txt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Txt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('eq_Code', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Code', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('eq_Lit', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Lit', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_S5_Z()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq_Txt', Shape.RecS5_Z_Txt('%1'));
        Probe.Observe('ne_Txt', Shape.RecS5_Z_Txt('<>%1'));
        Probe.Observe('eq_Code', Shape.RecS5_Z_Code('%1'));
        Probe.Observe('ne_Code', Shape.RecS5_Z_Code('<>%1'));
        Probe.Observe('eq_Lit', Shape.RecS5_Z_Lit('%1'));
        Probe.Observe('ne_Lit', Shape.RecS5_Z_Lit('<>%1'));
        Probe.Expect('eq_Txt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Txt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('eq_Code', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Code', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('eq_Lit', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Lit', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_S5_Hex31()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq_Txt', Shape.RecS5_Hex31_Txt('%1'));
        Probe.Observe('ne_Txt', Shape.RecS5_Hex31_Txt('<>%1'));
        Probe.Observe('eq_Code', Shape.RecS5_Hex31_Code('%1'));
        Probe.Observe('ne_Code', Shape.RecS5_Hex31_Code('<>%1'));
        Probe.Observe('eq_Lit', Shape.RecS5_Hex31_Lit('%1'));
        Probe.Observe('ne_Lit', Shape.RecS5_Hex31_Lit('<>%1'));
        Probe.Expect('eq_Txt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Txt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('eq_Code', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Code', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('eq_Lit', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Lit', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_S5_Hex33()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq_Txt', Shape.RecS5_Hex33_Txt('%1'));
        Probe.Observe('ne_Txt', Shape.RecS5_Hex33_Txt('<>%1'));
        Probe.Observe('eq_Code', Shape.RecS5_Hex33_Code('%1'));
        Probe.Observe('ne_Code', Shape.RecS5_Hex33_Code('<>%1'));
        Probe.Observe('eq_Lit', Shape.RecS5_Hex33_Lit('%1'));
        Probe.Observe('ne_Lit', Shape.RecS5_Hex33_Lit('<>%1'));
        Probe.Expect('eq_Txt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Txt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('eq_Code', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Code', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('eq_Lit', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Lit', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_S5_G32()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq_Txt', Shape.RecS5_G32_Txt('%1'));
        Probe.Observe('ne_Txt', Shape.RecS5_G32_Txt('<>%1'));
        Probe.Observe('eq_Code', Shape.RecS5_G32_Code('%1'));
        Probe.Observe('ne_Code', Shape.RecS5_G32_Code('<>%1'));
        Probe.Observe('eq_Lit', Shape.RecS5_G32_Lit('%1'));
        Probe.Observe('ne_Lit', Shape.RecS5_G32_Lit('<>%1'));
        Probe.Expect('eq_Txt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Txt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('eq_Code', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Code', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('eq_Lit', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Lit', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_S5_D1()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq_Txt', Shape.RecS5_D1_Txt('%1'));
        Probe.Observe('ne_Txt', Shape.RecS5_D1_Txt('<>%1'));
        Probe.Observe('eq_Code', Shape.RecS5_D1_Code('%1'));
        Probe.Observe('ne_Code', Shape.RecS5_D1_Code('<>%1'));
        Probe.Observe('eq_Lit', Shape.RecS5_D1_Lit('%1'));
        Probe.Observe('ne_Lit', Shape.RecS5_D1_Lit('<>%1'));
        Probe.Expect('eq_Txt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Txt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('eq_Code', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Code', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('eq_Lit', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Lit', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_S5_D2()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq_Txt', Shape.RecS5_D2_Txt('%1'));
        Probe.Observe('ne_Txt', Shape.RecS5_D2_Txt('<>%1'));
        Probe.Observe('eq_Code', Shape.RecS5_D2_Code('%1'));
        Probe.Observe('ne_Code', Shape.RecS5_D2_Code('<>%1'));
        Probe.Observe('eq_Lit', Shape.RecS5_D2_Lit('%1'));
        Probe.Observe('ne_Lit', Shape.RecS5_D2_Lit('<>%1'));
        Probe.Expect('eq_Txt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Txt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('eq_Code', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Code', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('eq_Lit', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Lit', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_S5_D8()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq_Txt', Shape.RecS5_D8_Txt('%1'));
        Probe.Observe('ne_Txt', Shape.RecS5_D8_Txt('<>%1'));
        Probe.Observe('eq_Code', Shape.RecS5_D8_Code('%1'));
        Probe.Observe('ne_Code', Shape.RecS5_D8_Code('<>%1'));
        Probe.Observe('eq_Lit', Shape.RecS5_D8_Lit('%1'));
        Probe.Observe('ne_Lit', Shape.RecS5_D8_Lit('<>%1'));
        Probe.Expect('eq_Txt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Txt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('eq_Code', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Code', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('eq_Lit', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Lit', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_S5_D31()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq_Txt', Shape.RecS5_D31_Txt('%1'));
        Probe.Observe('ne_Txt', Shape.RecS5_D31_Txt('<>%1'));
        Probe.Observe('eq_Code', Shape.RecS5_D31_Code('%1'));
        Probe.Observe('ne_Code', Shape.RecS5_D31_Code('<>%1'));
        Probe.Observe('eq_Lit', Shape.RecS5_D31_Lit('%1'));
        Probe.Observe('ne_Lit', Shape.RecS5_D31_Lit('<>%1'));
        Probe.Expect('eq_Txt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Txt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('eq_Code', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Code', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('eq_Lit', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Lit', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_S6_LoHexDigits()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq_Txt', Shape.RecS6_LoHexDigits_Txt('%1'));
        Probe.Observe('ne_Txt', Shape.RecS6_LoHexDigits_Txt('<>%1'));
        Probe.Observe('eq_Code', Shape.RecS6_LoHexDigits_Code('%1'));
        Probe.Observe('ne_Code', Shape.RecS6_LoHexDigits_Code('<>%1'));
        Probe.Observe('eq_Lit', Shape.RecS6_LoHexDigits_Lit('%1'));
        Probe.Observe('ne_Lit', Shape.RecS6_LoHexDigits_Lit('<>%1'));
        Probe.Expect('eq_Txt', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne_Txt', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('eq_Code', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne_Code', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('eq_Lit', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne_Lit', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_S6_LoHexLetters()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq_Txt', Shape.RecS6_LoHexLetters_Txt('%1'));
        Probe.Observe('ne_Txt', Shape.RecS6_LoHexLetters_Txt('<>%1'));
        Probe.Observe('eq_Code', Shape.RecS6_LoHexLetters_Code('%1'));
        Probe.Observe('ne_Code', Shape.RecS6_LoHexLetters_Code('<>%1'));
        Probe.Observe('eq_Lit', Shape.RecS6_LoHexLetters_Lit('%1'));
        Probe.Observe('ne_Lit', Shape.RecS6_LoHexLetters_Lit('<>%1'));
        Probe.Expect('eq_Txt', 'ok: {ABCDEFAB-CDEF-ABCD-EFAB-CDEFABCDEFAB} n=0');
        Probe.Expect('ne_Txt', 'ok: <>{ABCDEFAB-CDEF-ABCD-EFAB-CDEFABCDEFAB} n=2');
        Probe.Expect('eq_Code', 'ok: {ABCDEFAB-CDEF-ABCD-EFAB-CDEFABCDEFAB} n=0');
        Probe.Expect('ne_Code', 'ok: <>{ABCDEFAB-CDEF-ABCD-EFAB-CDEFABCDEFAB} n=2');
        Probe.Expect('eq_Lit', 'ok: {ABCDEFAB-CDEF-ABCD-EFAB-CDEFABCDEFAB} n=0');
        Probe.Expect('ne_Lit', 'ok: <>{ABCDEFAB-CDEF-ABCD-EFAB-CDEFABCDEFAB} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_S6_MixHex()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq_Txt', Shape.RecS6_MixHex_Txt('%1'));
        Probe.Observe('ne_Txt', Shape.RecS6_MixHex_Txt('<>%1'));
        Probe.Observe('eq_Code', Shape.RecS6_MixHex_Code('%1'));
        Probe.Observe('ne_Code', Shape.RecS6_MixHex_Code('<>%1'));
        Probe.Observe('eq_Lit', Shape.RecS6_MixHex_Lit('%1'));
        Probe.Observe('ne_Lit', Shape.RecS6_MixHex_Lit('<>%1'));
        Probe.Expect('eq_Txt', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne_Txt', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('eq_Code', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne_Code', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('eq_Lit', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne_Lit', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_S4_LabelLens()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape Record Helper";
    begin
        Helper.Seed();
        Probe.Observe('len', Shape.LabelLens());
        Probe.Expect('len', 'B11 40 B22 42');
        Probe.Verify();
    end;
}

codeunit 94024 "GSL Shape FieldRef Tests"
{
    Subtype = Test;

    [Test]
    procedure Fr_P1_XyTxt_GuidVar()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP1_XyTxt_GuidVar());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P1_GuidVar_XyTxt()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP1_GuidVar_XyTxt());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P1_XyTxt_Txt()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP1_XyTxt_Txt());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P1_Txt_XyTxt()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP1_Txt_XyTxt());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P1_XyTxt_Code()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP1_XyTxt_Code());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P1_Code_XyTxt()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP1_Code_XyTxt());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P1_XyTxt_Lit()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP1_XyTxt_Lit());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P1_Lit_XyTxt()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP1_Lit_XyTxt());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P1_XyCode_GuidVar()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP1_XyCode_GuidVar());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P1_GuidVar_XyCode()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP1_GuidVar_XyCode());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P1_XyCode_Txt()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP1_XyCode_Txt());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P1_Txt_XyCode()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP1_Txt_XyCode());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P1_XyCode_Code()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP1_XyCode_Code());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P1_Code_XyCode()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP1_Code_XyCode());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P1_XyCode_Lit()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP1_XyCode_Lit());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P1_Lit_XyCode()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP1_Lit_XyCode());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P1_XyLit_GuidVar()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP1_XyLit_GuidVar());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P1_GuidVar_XyLit()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP1_GuidVar_XyLit());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P1_XyLit_Txt()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP1_XyLit_Txt());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P1_Txt_XyLit()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP1_Txt_XyLit());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P1_XyLit_Code()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP1_XyLit_Code());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P1_Code_XyLit()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP1_Code_XyLit());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P1_XyLit_Lit()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP1_XyLit_Lit());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P1_Lit_XyLit()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP1_Lit_XyLit());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P1_XyTxt_XyTxt()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP1_XyTxt_XyTxt());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P1_XyTxt_XyCode()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP1_XyTxt_XyCode());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P1_XyTxt_XyLit()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP1_XyTxt_XyLit());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P1_XyCode_XyTxt()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP1_XyCode_XyTxt());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P1_XyCode_XyCode()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP1_XyCode_XyCode());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P1_XyCode_XyLit()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP1_XyCode_XyLit());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P1_XyLit_XyTxt()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP1_XyLit_XyTxt());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P1_XyLit_XyCode()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP1_XyLit_XyCode());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P2_TxtB22_TxtB22()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP2_TxtB22_TxtB22());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P2_PlainTxt_TxtB22()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP2_PlainTxt_TxtB22());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P2_TxtB22_PlainTxt()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP2_TxtB22_PlainTxt());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P2_CodeB22_CodeB22()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP2_CodeB22_CodeB22());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P2_PlainCode_CodeB22()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP2_PlainCode_CodeB22());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P2_CodeB22_PlainCode()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP2_CodeB22_PlainCode());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P2_LitB22_LitB22()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP2_LitB22_LitB22());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P2_PlainLit_LitB22()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP2_PlainLit_LitB22());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P2_LitB22_PlainLit()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP2_LitB22_PlainLit());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P2_GuidVar_TxtB22()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP2_GuidVar_TxtB22());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P2_TxtB22_GuidVar()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP2_TxtB22_GuidVar());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P2_GuidVar_CodeB22()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP2_GuidVar_CodeB22());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P2_CodeB22_GuidVar()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP2_CodeB22_GuidVar());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P2_GuidVar_LitB22()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP2_GuidVar_LitB22());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P2_LitB22_GuidVar()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP2_LitB22_GuidVar());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P2_TxtB10_TxtB10()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP2_TxtB10_TxtB10());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P2_PlainTxt_TxtB10()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP2_PlainTxt_TxtB10());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P2_TxtB10_PlainTxt()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP2_TxtB10_PlainTxt());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P2_TxtB01_TxtB01()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP2_TxtB01_TxtB01());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P2_PlainTxt_TxtB01()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP2_PlainTxt_TxtB01());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P2_TxtB01_PlainTxt()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP2_TxtB01_PlainTxt());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P3_TxtNb_TxtNb()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP3_TxtNb_TxtNb());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P3_PlainTxt_TxtNb()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP3_PlainTxt_TxtNb());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P3_TxtNb_PlainTxt()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP3_TxtNb_PlainTxt());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P3_CodeNb_CodeNb()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP3_CodeNb_CodeNb());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P3_PlainCode_CodeNb()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP3_PlainCode_CodeNb());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P3_CodeNb_PlainCode()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP3_CodeNb_PlainCode());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P3_LitNb_LitNb()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP3_LitNb_LitNb());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P3_PlainLit_LitNb()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP3_PlainLit_LitNb());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P3_LitNb_PlainLit()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP3_LitNb_PlainLit());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P3_TxtLo_TxtLo()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP3_TxtLo_TxtLo());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P3_PlainTxt_TxtLo()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP3_PlainTxt_TxtLo());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P3_TxtLo_PlainTxt()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP3_TxtLo_PlainTxt());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P3_CodeLo_CodeLo()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP3_CodeLo_CodeLo());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P3_PlainCode_CodeLo()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP3_PlainCode_CodeLo());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P3_CodeLo_PlainCode()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP3_CodeLo_PlainCode());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P3_LitLo_LitLo()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP3_LitLo_LitLo());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P3_PlainLit_LitLo()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP3_PlainLit_LitLo());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P3_LitLo_PlainLit()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP3_LitLo_PlainLit());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P3_TxtLn_TxtLn()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP3_TxtLn_TxtLn());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P3_PlainTxt_TxtLn()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP3_PlainTxt_TxtLn());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P3_TxtLn_PlainTxt()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP3_TxtLn_PlainTxt());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P3_CodeLn_CodeLn()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP3_CodeLn_CodeLn());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P3_PlainCode_CodeLn()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP3_PlainCode_CodeLn());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P3_CodeLn_PlainCode()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP3_CodeLn_PlainCode());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P3_LitLn_LitLn()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP3_LitLn_LitLn());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P3_PlainLit_LitLn()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP3_PlainLit_LitLn());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P3_LitLn_PlainLit()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP3_LitLn_PlainLit());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P4_LblB11_LblB11()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP4_LblB11_LblB11());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P4_LblB22_LblB22()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP4_LblB22_LblB22());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P4_GuidVar_LblB11()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP4_GuidVar_LblB11());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P4_LblB11_GuidVar()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP4_LblB11_GuidVar());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_P4_Txt_LblB11()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Shape.FrP4_Txt_LblB11());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_S4_LblGuid()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Shape.FrS4_LblGuid('%1'));
        Probe.Observe('ne', Shape.FrS4_LblGuid('<>%1'));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_S4_LblGuidB11()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Shape.FrS4_LblGuidB11('%1'));
        Probe.Observe('ne', Shape.FrS4_LblGuidB11('<>%1'));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_S4_LblGuidB22()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Shape.FrS4_LblGuidB22('%1'));
        Probe.Observe('ne', Shape.FrS4_LblGuidB22('<>%1'));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_S4_LblNullB11()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Shape.FrS4_LblNullB11('%1'));
        Probe.Observe('ne', Shape.FrS4_LblNullB11('<>%1'));
        Probe.Expect('eq', 'ok: {00000000-0000-0000-0000-000000000000} n=1');
        Probe.Expect('ne', 'ok: <>{00000000-0000-0000-0000-000000000000} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_S4_LblGuidB10()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Shape.FrS4_LblGuidB10('%1'));
        Probe.Observe('ne', Shape.FrS4_LblGuidB10('<>%1'));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_S4_LblGuidB01()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Shape.FrS4_LblGuidB01('%1'));
        Probe.Observe('ne', Shape.FrS4_LblGuidB01('<>%1'));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_S4_LblXy()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Shape.FrS4_LblXy('%1'));
        Probe.Observe('ne', Shape.FrS4_LblXy('<>%1'));
        Probe.Expect('eq', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_S5_A()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq_Txt', Shape.FrS5_A_Txt('%1'));
        Probe.Observe('ne_Txt', Shape.FrS5_A_Txt('<>%1'));
        Probe.Observe('eq_Code', Shape.FrS5_A_Code('%1'));
        Probe.Observe('ne_Code', Shape.FrS5_A_Code('<>%1'));
        Probe.Observe('eq_Lit', Shape.FrS5_A_Lit('%1'));
        Probe.Observe('ne_Lit', Shape.FrS5_A_Lit('<>%1'));
        Probe.Expect('eq_Txt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Txt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('eq_Code', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Code', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('eq_Lit', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Lit', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_S5_Abc()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq_Txt', Shape.FrS5_Abc_Txt('%1'));
        Probe.Observe('ne_Txt', Shape.FrS5_Abc_Txt('<>%1'));
        Probe.Observe('eq_Code', Shape.FrS5_Abc_Code('%1'));
        Probe.Observe('ne_Code', Shape.FrS5_Abc_Code('<>%1'));
        Probe.Observe('eq_Lit', Shape.FrS5_Abc_Lit('%1'));
        Probe.Observe('ne_Lit', Shape.FrS5_Abc_Lit('<>%1'));
        Probe.Expect('eq_Txt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Txt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('eq_Code', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Code', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('eq_Lit', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Lit', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_S5_Abcd()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq_Txt', Shape.FrS5_Abcd_Txt('%1'));
        Probe.Observe('ne_Txt', Shape.FrS5_Abcd_Txt('<>%1'));
        Probe.Observe('eq_Code', Shape.FrS5_Abcd_Code('%1'));
        Probe.Observe('ne_Code', Shape.FrS5_Abcd_Code('<>%1'));
        Probe.Observe('eq_Lit', Shape.FrS5_Abcd_Lit('%1'));
        Probe.Observe('ne_Lit', Shape.FrS5_Abcd_Lit('<>%1'));
        Probe.Expect('eq_Txt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Txt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('eq_Code', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Code', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('eq_Lit', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Lit', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_S5_Abcde()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq_Txt', Shape.FrS5_Abcde_Txt('%1'));
        Probe.Observe('ne_Txt', Shape.FrS5_Abcde_Txt('<>%1'));
        Probe.Observe('eq_Code', Shape.FrS5_Abcde_Code('%1'));
        Probe.Observe('ne_Code', Shape.FrS5_Abcde_Code('<>%1'));
        Probe.Observe('eq_Lit', Shape.FrS5_Abcde_Lit('%1'));
        Probe.Observe('ne_Lit', Shape.FrS5_Abcde_Lit('<>%1'));
        Probe.Expect('eq_Txt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Txt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('eq_Code', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Code', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('eq_Lit', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Lit', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_S5_Abcdefgh()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq_Txt', Shape.FrS5_Abcdefgh_Txt('%1'));
        Probe.Observe('ne_Txt', Shape.FrS5_Abcdefgh_Txt('<>%1'));
        Probe.Observe('eq_Code', Shape.FrS5_Abcdefgh_Code('%1'));
        Probe.Observe('ne_Code', Shape.FrS5_Abcdefgh_Code('<>%1'));
        Probe.Observe('eq_Lit', Shape.FrS5_Abcdefgh_Lit('%1'));
        Probe.Observe('ne_Lit', Shape.FrS5_Abcdefgh_Lit('<>%1'));
        Probe.Expect('eq_Txt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Txt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('eq_Code', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Code', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('eq_Lit', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Lit', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_S5_Ghij()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq_Txt', Shape.FrS5_Ghij_Txt('%1'));
        Probe.Observe('ne_Txt', Shape.FrS5_Ghij_Txt('<>%1'));
        Probe.Observe('eq_Code', Shape.FrS5_Ghij_Code('%1'));
        Probe.Observe('ne_Code', Shape.FrS5_Ghij_Code('<>%1'));
        Probe.Observe('eq_Lit', Shape.FrS5_Ghij_Lit('%1'));
        Probe.Observe('ne_Lit', Shape.FrS5_Ghij_Lit('<>%1'));
        Probe.Expect('eq_Txt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Txt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('eq_Code', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Code', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('eq_Lit', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Lit', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_S5_Z()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq_Txt', Shape.FrS5_Z_Txt('%1'));
        Probe.Observe('ne_Txt', Shape.FrS5_Z_Txt('<>%1'));
        Probe.Observe('eq_Code', Shape.FrS5_Z_Code('%1'));
        Probe.Observe('ne_Code', Shape.FrS5_Z_Code('<>%1'));
        Probe.Observe('eq_Lit', Shape.FrS5_Z_Lit('%1'));
        Probe.Observe('ne_Lit', Shape.FrS5_Z_Lit('<>%1'));
        Probe.Expect('eq_Txt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Txt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('eq_Code', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Code', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('eq_Lit', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Lit', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_S5_Hex31()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq_Txt', Shape.FrS5_Hex31_Txt('%1'));
        Probe.Observe('ne_Txt', Shape.FrS5_Hex31_Txt('<>%1'));
        Probe.Observe('eq_Code', Shape.FrS5_Hex31_Code('%1'));
        Probe.Observe('ne_Code', Shape.FrS5_Hex31_Code('<>%1'));
        Probe.Observe('eq_Lit', Shape.FrS5_Hex31_Lit('%1'));
        Probe.Observe('ne_Lit', Shape.FrS5_Hex31_Lit('<>%1'));
        Probe.Expect('eq_Txt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Txt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('eq_Code', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Code', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('eq_Lit', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Lit', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_S5_Hex33()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq_Txt', Shape.FrS5_Hex33_Txt('%1'));
        Probe.Observe('ne_Txt', Shape.FrS5_Hex33_Txt('<>%1'));
        Probe.Observe('eq_Code', Shape.FrS5_Hex33_Code('%1'));
        Probe.Observe('ne_Code', Shape.FrS5_Hex33_Code('<>%1'));
        Probe.Observe('eq_Lit', Shape.FrS5_Hex33_Lit('%1'));
        Probe.Observe('ne_Lit', Shape.FrS5_Hex33_Lit('<>%1'));
        Probe.Expect('eq_Txt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Txt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('eq_Code', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Code', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('eq_Lit', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Lit', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_S5_G32()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq_Txt', Shape.FrS5_G32_Txt('%1'));
        Probe.Observe('ne_Txt', Shape.FrS5_G32_Txt('<>%1'));
        Probe.Observe('eq_Code', Shape.FrS5_G32_Code('%1'));
        Probe.Observe('ne_Code', Shape.FrS5_G32_Code('<>%1'));
        Probe.Observe('eq_Lit', Shape.FrS5_G32_Lit('%1'));
        Probe.Observe('ne_Lit', Shape.FrS5_G32_Lit('<>%1'));
        Probe.Expect('eq_Txt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Txt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('eq_Code', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Code', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('eq_Lit', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Lit', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_S5_D1()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq_Txt', Shape.FrS5_D1_Txt('%1'));
        Probe.Observe('ne_Txt', Shape.FrS5_D1_Txt('<>%1'));
        Probe.Observe('eq_Code', Shape.FrS5_D1_Code('%1'));
        Probe.Observe('ne_Code', Shape.FrS5_D1_Code('<>%1'));
        Probe.Observe('eq_Lit', Shape.FrS5_D1_Lit('%1'));
        Probe.Observe('ne_Lit', Shape.FrS5_D1_Lit('<>%1'));
        Probe.Expect('eq_Txt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Txt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('eq_Code', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Code', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('eq_Lit', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Lit', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_S5_D2()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq_Txt', Shape.FrS5_D2_Txt('%1'));
        Probe.Observe('ne_Txt', Shape.FrS5_D2_Txt('<>%1'));
        Probe.Observe('eq_Code', Shape.FrS5_D2_Code('%1'));
        Probe.Observe('ne_Code', Shape.FrS5_D2_Code('<>%1'));
        Probe.Observe('eq_Lit', Shape.FrS5_D2_Lit('%1'));
        Probe.Observe('ne_Lit', Shape.FrS5_D2_Lit('<>%1'));
        Probe.Expect('eq_Txt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Txt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('eq_Code', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Code', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('eq_Lit', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Lit', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_S5_D8()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq_Txt', Shape.FrS5_D8_Txt('%1'));
        Probe.Observe('ne_Txt', Shape.FrS5_D8_Txt('<>%1'));
        Probe.Observe('eq_Code', Shape.FrS5_D8_Code('%1'));
        Probe.Observe('ne_Code', Shape.FrS5_D8_Code('<>%1'));
        Probe.Observe('eq_Lit', Shape.FrS5_D8_Lit('%1'));
        Probe.Observe('ne_Lit', Shape.FrS5_D8_Lit('<>%1'));
        Probe.Expect('eq_Txt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Txt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('eq_Code', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Code', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('eq_Lit', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Lit', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_S5_D31()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq_Txt', Shape.FrS5_D31_Txt('%1'));
        Probe.Observe('ne_Txt', Shape.FrS5_D31_Txt('<>%1'));
        Probe.Observe('eq_Code', Shape.FrS5_D31_Code('%1'));
        Probe.Observe('ne_Code', Shape.FrS5_D31_Code('<>%1'));
        Probe.Observe('eq_Lit', Shape.FrS5_D31_Lit('%1'));
        Probe.Observe('ne_Lit', Shape.FrS5_D31_Lit('<>%1'));
        Probe.Expect('eq_Txt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Txt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('eq_Code', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Code', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('eq_Lit', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne_Lit', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_S6_LoHexDigits()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq_Txt', Shape.FrS6_LoHexDigits_Txt('%1'));
        Probe.Observe('ne_Txt', Shape.FrS6_LoHexDigits_Txt('<>%1'));
        Probe.Observe('eq_Code', Shape.FrS6_LoHexDigits_Code('%1'));
        Probe.Observe('ne_Code', Shape.FrS6_LoHexDigits_Code('<>%1'));
        Probe.Observe('eq_Lit', Shape.FrS6_LoHexDigits_Lit('%1'));
        Probe.Observe('ne_Lit', Shape.FrS6_LoHexDigits_Lit('<>%1'));
        Probe.Expect('eq_Txt', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne_Txt', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('eq_Code', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne_Code', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('eq_Lit', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne_Lit', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_S6_LoHexLetters()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq_Txt', Shape.FrS6_LoHexLetters_Txt('%1'));
        Probe.Observe('ne_Txt', Shape.FrS6_LoHexLetters_Txt('<>%1'));
        Probe.Observe('eq_Code', Shape.FrS6_LoHexLetters_Code('%1'));
        Probe.Observe('ne_Code', Shape.FrS6_LoHexLetters_Code('<>%1'));
        Probe.Observe('eq_Lit', Shape.FrS6_LoHexLetters_Lit('%1'));
        Probe.Observe('ne_Lit', Shape.FrS6_LoHexLetters_Lit('<>%1'));
        Probe.Expect('eq_Txt', 'ok: {ABCDEFAB-CDEF-ABCD-EFAB-CDEFABCDEFAB} n=0');
        Probe.Expect('ne_Txt', 'ok: <>{ABCDEFAB-CDEF-ABCD-EFAB-CDEFABCDEFAB} n=2');
        Probe.Expect('eq_Code', 'ok: {ABCDEFAB-CDEF-ABCD-EFAB-CDEFABCDEFAB} n=0');
        Probe.Expect('ne_Code', 'ok: <>{ABCDEFAB-CDEF-ABCD-EFAB-CDEFABCDEFAB} n=2');
        Probe.Expect('eq_Lit', 'ok: {ABCDEFAB-CDEF-ABCD-EFAB-CDEFABCDEFAB} n=0');
        Probe.Expect('ne_Lit', 'ok: <>{ABCDEFAB-CDEF-ABCD-EFAB-CDEFABCDEFAB} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_S6_MixHex()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Shape: Codeunit "GSL Shape FieldRef Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq_Txt', Shape.FrS6_MixHex_Txt('%1'));
        Probe.Observe('ne_Txt', Shape.FrS6_MixHex_Txt('<>%1'));
        Probe.Observe('eq_Code', Shape.FrS6_MixHex_Code('%1'));
        Probe.Observe('ne_Code', Shape.FrS6_MixHex_Code('<>%1'));
        Probe.Observe('eq_Lit', Shape.FrS6_MixHex_Lit('%1'));
        Probe.Observe('ne_Lit', Shape.FrS6_MixHex_Lit('<>%1'));
        Probe.Expect('eq_Txt', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne_Txt', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('eq_Code', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne_Code', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('eq_Lit', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne_Lit', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;
}
