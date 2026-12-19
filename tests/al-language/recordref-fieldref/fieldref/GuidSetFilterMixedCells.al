// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-setfilter-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); table "GSL Row" (94000) and codeunit "GSL Helper" (94001) of GuidSetFilterTextCells.al;
//   own helper codeunit 94004, test codeunits 94005 (Record) and 94006 (FieldRef)
// local object: the two rows of "GSL Helper".Seed (Id 1 holds the null Guid, Id 2 holds {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}).
// Probe (al-runner issue 6924, review of the runner change for GuidSetFilterTextCells.al): measured on BC 27.5, 28.5 and 29.0 (same on all).
// Area 1 (mixed sources in one call): Record.SetFilter(G, '%1|%2', X1, X2) and FieldRef.SetFilter('%1|%2', X1, X2) on a Guid field, where X1 and X2
//   come from different sources: a Guid variable, a Text variable, a Code[50] variable, a Text literal holding a Guid with braces, and the
//   Text literal 'XY'. X1 holds the null Guid and X2 holds {1F2E3D4C-...} where the source has a Guid value. Every ordered pair of sources, except
//   two equal literals, is a cell. Each cell records "ok: <GetFilter of G> n=<Count>" or "E: <GetLastErrorText> | <GetLastErrorCode>".
// Area 2 (blanks): '%1' and '<>%1' with {1F2E3D4C-...} padded with two blanks at both ends, one blank at the start only, one at the end only, two at the
//   start only, two at the end only. Sources: Text variable, Code[50] variable, text literal.
// Area 3 (no hyphens): '%1' and '<>%1' with the 32 hex digits of the Guid without hyphens and braces, and with 32 hex letters A to F only. Sources as in area 2.
// Facts (measured; the same for Record.SetFilter and FieldRef.SetFilter): in '%1|%2' every pair of sources that holds valid Guid text or a Guid is
//   accepted, with a Guid variable, Text variable, Code[50] variable or text literal in either position; GetFilter shows {null Guid}|{Guid} and both rows
//   are counted. As soon as one value is the Text 'XY', whatever the other source and position, the call raises InvalidGuidFormat. Blanks: any number
//   of blanks, at either end or both, are dropped; the filter selects the same row as the unpadded Guid. 32 hex digits without hyphens or braces
//   are read as a Guid (digits or letters A to F only): '%1' selects the matching row, '<>%1' the other rows, GetFilter shows the Guid with hyphens
//   and braces in upper case.
// BC versions: 27, 28, 29 by CI

codeunit 94004 "GSL Mixed Helper"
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

    local procedure FrOutcome(Ok: Boolean; var F: FieldRef; var RecRef: RecordRef): Text
    begin
        if Ok then
            exit(Outcome(true, F.GetFilter(), RecRef.Count()));
        exit(Outcome(false, '', 0));
    end;
    [TryFunction]
    local procedure TryRecMix_GuidVar_GuidVar(var R: Record "GSL Row")
    var
        G1: Guid;
        G2: Guid;
    begin
        Evaluate(G1, '{00000000-0000-0000-0000-000000000000}');
        Evaluate(G2, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        R.SetFilter(G, '%1|%2', G1, G2);
    end;

    procedure RecMix_GuidVar_GuidVar(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecMix_GuidVar_GuidVar(R), R));
    end;

    [TryFunction]
    local procedure TryRecMix_GuidVar_TextVar(var R: Record "GSL Row")
    var
        G1: Guid;
        T2: Text;
    begin
        Evaluate(G1, '{00000000-0000-0000-0000-000000000000}');
        T2 := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        R.SetFilter(G, '%1|%2', G1, T2);
    end;

    procedure RecMix_GuidVar_TextVar(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecMix_GuidVar_TextVar(R), R));
    end;

    [TryFunction]
    local procedure TryRecMix_GuidVar_CodeVar(var R: Record "GSL Row")
    var
        G1: Guid;
        C2: Code[50];
    begin
        Evaluate(G1, '{00000000-0000-0000-0000-000000000000}');
        C2 := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        R.SetFilter(G, '%1|%2', G1, C2);
    end;

    procedure RecMix_GuidVar_CodeVar(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecMix_GuidVar_CodeVar(R), R));
    end;

    [TryFunction]
    local procedure TryRecMix_GuidVar_TextLit(var R: Record "GSL Row")
    var
        G1: Guid;
    begin
        Evaluate(G1, '{00000000-0000-0000-0000-000000000000}');
        R.SetFilter(G, '%1|%2', G1, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
    end;

    procedure RecMix_GuidVar_TextLit(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecMix_GuidVar_TextLit(R), R));
    end;

    [TryFunction]
    local procedure TryRecMix_GuidVar_XyLit(var R: Record "GSL Row")
    var
        G1: Guid;
    begin
        Evaluate(G1, '{00000000-0000-0000-0000-000000000000}');
        R.SetFilter(G, '%1|%2', G1, 'XY');
    end;

    procedure RecMix_GuidVar_XyLit(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecMix_GuidVar_XyLit(R), R));
    end;

    [TryFunction]
    local procedure TryRecMix_TextVar_GuidVar(var R: Record "GSL Row")
    var
        T1: Text;
        G2: Guid;
    begin
        T1 := '{00000000-0000-0000-0000-000000000000}';
        Evaluate(G2, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        R.SetFilter(G, '%1|%2', T1, G2);
    end;

    procedure RecMix_TextVar_GuidVar(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecMix_TextVar_GuidVar(R), R));
    end;

    [TryFunction]
    local procedure TryRecMix_TextVar_TextVar(var R: Record "GSL Row")
    var
        T1: Text;
        T2: Text;
    begin
        T1 := '{00000000-0000-0000-0000-000000000000}';
        T2 := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        R.SetFilter(G, '%1|%2', T1, T2);
    end;

    procedure RecMix_TextVar_TextVar(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecMix_TextVar_TextVar(R), R));
    end;

    [TryFunction]
    local procedure TryRecMix_TextVar_CodeVar(var R: Record "GSL Row")
    var
        T1: Text;
        C2: Code[50];
    begin
        T1 := '{00000000-0000-0000-0000-000000000000}';
        C2 := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        R.SetFilter(G, '%1|%2', T1, C2);
    end;

    procedure RecMix_TextVar_CodeVar(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecMix_TextVar_CodeVar(R), R));
    end;

    [TryFunction]
    local procedure TryRecMix_TextVar_TextLit(var R: Record "GSL Row")
    var
        T1: Text;
    begin
        T1 := '{00000000-0000-0000-0000-000000000000}';
        R.SetFilter(G, '%1|%2', T1, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
    end;

    procedure RecMix_TextVar_TextLit(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecMix_TextVar_TextLit(R), R));
    end;

    [TryFunction]
    local procedure TryRecMix_TextVar_XyLit(var R: Record "GSL Row")
    var
        T1: Text;
    begin
        T1 := '{00000000-0000-0000-0000-000000000000}';
        R.SetFilter(G, '%1|%2', T1, 'XY');
    end;

    procedure RecMix_TextVar_XyLit(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecMix_TextVar_XyLit(R), R));
    end;

    [TryFunction]
    local procedure TryRecMix_CodeVar_GuidVar(var R: Record "GSL Row")
    var
        C1: Code[50];
        G2: Guid;
    begin
        C1 := '{00000000-0000-0000-0000-000000000000}';
        Evaluate(G2, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        R.SetFilter(G, '%1|%2', C1, G2);
    end;

    procedure RecMix_CodeVar_GuidVar(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecMix_CodeVar_GuidVar(R), R));
    end;

    [TryFunction]
    local procedure TryRecMix_CodeVar_TextVar(var R: Record "GSL Row")
    var
        C1: Code[50];
        T2: Text;
    begin
        C1 := '{00000000-0000-0000-0000-000000000000}';
        T2 := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        R.SetFilter(G, '%1|%2', C1, T2);
    end;

    procedure RecMix_CodeVar_TextVar(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecMix_CodeVar_TextVar(R), R));
    end;

    [TryFunction]
    local procedure TryRecMix_CodeVar_CodeVar(var R: Record "GSL Row")
    var
        C1: Code[50];
        C2: Code[50];
    begin
        C1 := '{00000000-0000-0000-0000-000000000000}';
        C2 := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        R.SetFilter(G, '%1|%2', C1, C2);
    end;

    procedure RecMix_CodeVar_CodeVar(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecMix_CodeVar_CodeVar(R), R));
    end;

    [TryFunction]
    local procedure TryRecMix_CodeVar_TextLit(var R: Record "GSL Row")
    var
        C1: Code[50];
    begin
        C1 := '{00000000-0000-0000-0000-000000000000}';
        R.SetFilter(G, '%1|%2', C1, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
    end;

    procedure RecMix_CodeVar_TextLit(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecMix_CodeVar_TextLit(R), R));
    end;

    [TryFunction]
    local procedure TryRecMix_CodeVar_XyLit(var R: Record "GSL Row")
    var
        C1: Code[50];
    begin
        C1 := '{00000000-0000-0000-0000-000000000000}';
        R.SetFilter(G, '%1|%2', C1, 'XY');
    end;

    procedure RecMix_CodeVar_XyLit(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecMix_CodeVar_XyLit(R), R));
    end;

    [TryFunction]
    local procedure TryRecMix_TextLit_GuidVar(var R: Record "GSL Row")
    var
        G2: Guid;
    begin
        Evaluate(G2, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        R.SetFilter(G, '%1|%2', '{00000000-0000-0000-0000-000000000000}', G2);
    end;

    procedure RecMix_TextLit_GuidVar(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecMix_TextLit_GuidVar(R), R));
    end;

    [TryFunction]
    local procedure TryRecMix_TextLit_TextVar(var R: Record "GSL Row")
    var
        T2: Text;
    begin
        T2 := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        R.SetFilter(G, '%1|%2', '{00000000-0000-0000-0000-000000000000}', T2);
    end;

    procedure RecMix_TextLit_TextVar(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecMix_TextLit_TextVar(R), R));
    end;

    [TryFunction]
    local procedure TryRecMix_TextLit_CodeVar(var R: Record "GSL Row")
    var
        C2: Code[50];
    begin
        C2 := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        R.SetFilter(G, '%1|%2', '{00000000-0000-0000-0000-000000000000}', C2);
    end;

    procedure RecMix_TextLit_CodeVar(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecMix_TextLit_CodeVar(R), R));
    end;

    [TryFunction]
    local procedure TryRecMix_TextLit_XyLit(var R: Record "GSL Row")
    begin
        R.SetFilter(G, '%1|%2', '{00000000-0000-0000-0000-000000000000}', 'XY');
    end;

    procedure RecMix_TextLit_XyLit(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecMix_TextLit_XyLit(R), R));
    end;

    [TryFunction]
    local procedure TryRecMix_XyLit_GuidVar(var R: Record "GSL Row")
    var
        G2: Guid;
    begin
        Evaluate(G2, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        R.SetFilter(G, '%1|%2', 'XY', G2);
    end;

    procedure RecMix_XyLit_GuidVar(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecMix_XyLit_GuidVar(R), R));
    end;

    [TryFunction]
    local procedure TryRecMix_XyLit_TextVar(var R: Record "GSL Row")
    var
        T2: Text;
    begin
        T2 := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        R.SetFilter(G, '%1|%2', 'XY', T2);
    end;

    procedure RecMix_XyLit_TextVar(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecMix_XyLit_TextVar(R), R));
    end;

    [TryFunction]
    local procedure TryRecMix_XyLit_CodeVar(var R: Record "GSL Row")
    var
        C2: Code[50];
    begin
        C2 := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        R.SetFilter(G, '%1|%2', 'XY', C2);
    end;

    procedure RecMix_XyLit_CodeVar(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecMix_XyLit_CodeVar(R), R));
    end;

    [TryFunction]
    local procedure TryRecMix_XyLit_TextLit(var R: Record "GSL Row")
    begin
        R.SetFilter(G, '%1|%2', 'XY', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
    end;

    procedure RecMix_XyLit_TextLit(): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecMix_XyLit_TextLit(R), R));
    end;

    [TryFunction]
    local procedure TryRecLit(var R: Record "GSL Row"; Cell: Integer)
    begin
        case Cell of
            1:
                R.SetFilter(G, '%1', '  {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}  ');
            2:
                R.SetFilter(G, '<>%1', '  {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}  ');
            3:
                R.SetFilter(G, '%1', ' {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
            4:
                R.SetFilter(G, '<>%1', ' {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
            5:
                R.SetFilter(G, '%1', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} ');
            6:
                R.SetFilter(G, '<>%1', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} ');
            7:
                R.SetFilter(G, '%1', '  {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
            8:
                R.SetFilter(G, '<>%1', '  {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
            9:
                R.SetFilter(G, '%1', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}  ');
            10:
                R.SetFilter(G, '<>%1', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}  ');
            11:
                R.SetFilter(G, '%1', '1F2E3D4C5B6A49788695A4B3C2D1E0F9');
            12:
                R.SetFilter(G, '<>%1', '1F2E3D4C5B6A49788695A4B3C2D1E0F9');
            13:
                R.SetFilter(G, '%1', 'ABCDEFABCDEFABCDEFABCDEFABCDEFAB');
            14:
                R.SetFilter(G, '<>%1', 'ABCDEFABCDEFABCDEFABCDEFABCDEFAB');
        end;
    end;

    procedure RecLit(Cell: Integer): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecLit(R, Cell), R));
    end;

    [TryFunction]
    local procedure TryFrMix_GuidVar_GuidVar(var F: FieldRef)
    var
        G1: Guid;
        G2: Guid;
    begin
        Evaluate(G1, '{00000000-0000-0000-0000-000000000000}');
        Evaluate(G2, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F.SetFilter('%1|%2', G1, G2);
    end;

    procedure FrMix_GuidVar_GuidVar(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrMix_GuidVar_GuidVar(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrMix_GuidVar_TextVar(var F: FieldRef)
    var
        G1: Guid;
        T2: Text;
    begin
        Evaluate(G1, '{00000000-0000-0000-0000-000000000000}');
        T2 := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        F.SetFilter('%1|%2', G1, T2);
    end;

    procedure FrMix_GuidVar_TextVar(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrMix_GuidVar_TextVar(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrMix_GuidVar_CodeVar(var F: FieldRef)
    var
        G1: Guid;
        C2: Code[50];
    begin
        Evaluate(G1, '{00000000-0000-0000-0000-000000000000}');
        C2 := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        F.SetFilter('%1|%2', G1, C2);
    end;

    procedure FrMix_GuidVar_CodeVar(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrMix_GuidVar_CodeVar(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrMix_GuidVar_TextLit(var F: FieldRef)
    var
        G1: Guid;
    begin
        Evaluate(G1, '{00000000-0000-0000-0000-000000000000}');
        F.SetFilter('%1|%2', G1, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
    end;

    procedure FrMix_GuidVar_TextLit(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrMix_GuidVar_TextLit(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrMix_GuidVar_XyLit(var F: FieldRef)
    var
        G1: Guid;
    begin
        Evaluate(G1, '{00000000-0000-0000-0000-000000000000}');
        F.SetFilter('%1|%2', G1, 'XY');
    end;

    procedure FrMix_GuidVar_XyLit(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrMix_GuidVar_XyLit(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrMix_TextVar_GuidVar(var F: FieldRef)
    var
        T1: Text;
        G2: Guid;
    begin
        T1 := '{00000000-0000-0000-0000-000000000000}';
        Evaluate(G2, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F.SetFilter('%1|%2', T1, G2);
    end;

    procedure FrMix_TextVar_GuidVar(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrMix_TextVar_GuidVar(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrMix_TextVar_TextVar(var F: FieldRef)
    var
        T1: Text;
        T2: Text;
    begin
        T1 := '{00000000-0000-0000-0000-000000000000}';
        T2 := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        F.SetFilter('%1|%2', T1, T2);
    end;

    procedure FrMix_TextVar_TextVar(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrMix_TextVar_TextVar(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrMix_TextVar_CodeVar(var F: FieldRef)
    var
        T1: Text;
        C2: Code[50];
    begin
        T1 := '{00000000-0000-0000-0000-000000000000}';
        C2 := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        F.SetFilter('%1|%2', T1, C2);
    end;

    procedure FrMix_TextVar_CodeVar(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrMix_TextVar_CodeVar(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrMix_TextVar_TextLit(var F: FieldRef)
    var
        T1: Text;
    begin
        T1 := '{00000000-0000-0000-0000-000000000000}';
        F.SetFilter('%1|%2', T1, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
    end;

    procedure FrMix_TextVar_TextLit(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrMix_TextVar_TextLit(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrMix_TextVar_XyLit(var F: FieldRef)
    var
        T1: Text;
    begin
        T1 := '{00000000-0000-0000-0000-000000000000}';
        F.SetFilter('%1|%2', T1, 'XY');
    end;

    procedure FrMix_TextVar_XyLit(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrMix_TextVar_XyLit(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrMix_CodeVar_GuidVar(var F: FieldRef)
    var
        C1: Code[50];
        G2: Guid;
    begin
        C1 := '{00000000-0000-0000-0000-000000000000}';
        Evaluate(G2, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F.SetFilter('%1|%2', C1, G2);
    end;

    procedure FrMix_CodeVar_GuidVar(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrMix_CodeVar_GuidVar(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrMix_CodeVar_TextVar(var F: FieldRef)
    var
        C1: Code[50];
        T2: Text;
    begin
        C1 := '{00000000-0000-0000-0000-000000000000}';
        T2 := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        F.SetFilter('%1|%2', C1, T2);
    end;

    procedure FrMix_CodeVar_TextVar(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrMix_CodeVar_TextVar(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrMix_CodeVar_CodeVar(var F: FieldRef)
    var
        C1: Code[50];
        C2: Code[50];
    begin
        C1 := '{00000000-0000-0000-0000-000000000000}';
        C2 := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        F.SetFilter('%1|%2', C1, C2);
    end;

    procedure FrMix_CodeVar_CodeVar(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrMix_CodeVar_CodeVar(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrMix_CodeVar_TextLit(var F: FieldRef)
    var
        C1: Code[50];
    begin
        C1 := '{00000000-0000-0000-0000-000000000000}';
        F.SetFilter('%1|%2', C1, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
    end;

    procedure FrMix_CodeVar_TextLit(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrMix_CodeVar_TextLit(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrMix_CodeVar_XyLit(var F: FieldRef)
    var
        C1: Code[50];
    begin
        C1 := '{00000000-0000-0000-0000-000000000000}';
        F.SetFilter('%1|%2', C1, 'XY');
    end;

    procedure FrMix_CodeVar_XyLit(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrMix_CodeVar_XyLit(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrMix_TextLit_GuidVar(var F: FieldRef)
    var
        G2: Guid;
    begin
        Evaluate(G2, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F.SetFilter('%1|%2', '{00000000-0000-0000-0000-000000000000}', G2);
    end;

    procedure FrMix_TextLit_GuidVar(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrMix_TextLit_GuidVar(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrMix_TextLit_TextVar(var F: FieldRef)
    var
        T2: Text;
    begin
        T2 := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        F.SetFilter('%1|%2', '{00000000-0000-0000-0000-000000000000}', T2);
    end;

    procedure FrMix_TextLit_TextVar(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrMix_TextLit_TextVar(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrMix_TextLit_CodeVar(var F: FieldRef)
    var
        C2: Code[50];
    begin
        C2 := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        F.SetFilter('%1|%2', '{00000000-0000-0000-0000-000000000000}', C2);
    end;

    procedure FrMix_TextLit_CodeVar(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrMix_TextLit_CodeVar(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrMix_TextLit_XyLit(var F: FieldRef)
    begin
        F.SetFilter('%1|%2', '{00000000-0000-0000-0000-000000000000}', 'XY');
    end;

    procedure FrMix_TextLit_XyLit(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrMix_TextLit_XyLit(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrMix_XyLit_GuidVar(var F: FieldRef)
    var
        G2: Guid;
    begin
        Evaluate(G2, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F.SetFilter('%1|%2', 'XY', G2);
    end;

    procedure FrMix_XyLit_GuidVar(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrMix_XyLit_GuidVar(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrMix_XyLit_TextVar(var F: FieldRef)
    var
        T2: Text;
    begin
        T2 := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        F.SetFilter('%1|%2', 'XY', T2);
    end;

    procedure FrMix_XyLit_TextVar(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrMix_XyLit_TextVar(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrMix_XyLit_CodeVar(var F: FieldRef)
    var
        C2: Code[50];
    begin
        C2 := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        F.SetFilter('%1|%2', 'XY', C2);
    end;

    procedure FrMix_XyLit_CodeVar(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrMix_XyLit_CodeVar(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrMix_XyLit_TextLit(var F: FieldRef)
    begin
        F.SetFilter('%1|%2', 'XY', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
    end;

    procedure FrMix_XyLit_TextLit(): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrMix_XyLit_TextLit(F), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFrLit(var F: FieldRef; Cell: Integer)
    begin
        case Cell of
            1:
                F.SetFilter('%1', '  {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}  ');
            2:
                F.SetFilter('<>%1', '  {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}  ');
            3:
                F.SetFilter('%1', ' {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
            4:
                F.SetFilter('<>%1', ' {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
            5:
                F.SetFilter('%1', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} ');
            6:
                F.SetFilter('<>%1', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} ');
            7:
                F.SetFilter('%1', '  {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
            8:
                F.SetFilter('<>%1', '  {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
            9:
                F.SetFilter('%1', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}  ');
            10:
                F.SetFilter('<>%1', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}  ');
            11:
                F.SetFilter('%1', '1F2E3D4C5B6A49788695A4B3C2D1E0F9');
            12:
                F.SetFilter('<>%1', '1F2E3D4C5B6A49788695A4B3C2D1E0F9');
            13:
                F.SetFilter('%1', 'ABCDEFABCDEFABCDEFABCDEFABCDEFAB');
            14:
                F.SetFilter('<>%1', 'ABCDEFABCDEFABCDEFABCDEFABCDEFAB');
        end;
    end;


    procedure FrLit(Cell: Integer): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrLit(F, Cell), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;
}

codeunit 94005 "GSL Mixed Record Tests"
{
    Subtype = Test;

    [Test]
    procedure Rec_Mix_GuidVar_GuidVar()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Mixed.RecMix_GuidVar_GuidVar());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_Mix_GuidVar_TextVar()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Mixed.RecMix_GuidVar_TextVar());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_Mix_GuidVar_CodeVar()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Mixed.RecMix_GuidVar_CodeVar());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_Mix_GuidVar_TextLit()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Mixed.RecMix_GuidVar_TextLit());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_Mix_GuidVar_XyLit()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Mixed.RecMix_GuidVar_XyLit());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_Mix_TextVar_GuidVar()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Mixed.RecMix_TextVar_GuidVar());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_Mix_TextVar_TextVar()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Mixed.RecMix_TextVar_TextVar());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_Mix_TextVar_CodeVar()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Mixed.RecMix_TextVar_CodeVar());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_Mix_TextVar_TextLit()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Mixed.RecMix_TextVar_TextLit());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_Mix_TextVar_XyLit()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Mixed.RecMix_TextVar_XyLit());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_Mix_CodeVar_GuidVar()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Mixed.RecMix_CodeVar_GuidVar());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_Mix_CodeVar_TextVar()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Mixed.RecMix_CodeVar_TextVar());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_Mix_CodeVar_CodeVar()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Mixed.RecMix_CodeVar_CodeVar());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_Mix_CodeVar_TextLit()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Mixed.RecMix_CodeVar_TextLit());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_Mix_CodeVar_XyLit()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Mixed.RecMix_CodeVar_XyLit());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_Mix_TextLit_GuidVar()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Mixed.RecMix_TextLit_GuidVar());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_Mix_TextLit_TextVar()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Mixed.RecMix_TextLit_TextVar());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_Mix_TextLit_CodeVar()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Mixed.RecMix_TextLit_CodeVar());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_Mix_TextLit_XyLit()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Mixed.RecMix_TextLit_XyLit());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_Mix_XyLit_GuidVar()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Mixed.RecMix_XyLit_GuidVar());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_Mix_XyLit_TextVar()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Mixed.RecMix_XyLit_TextVar());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_Mix_XyLit_CodeVar()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Mixed.RecMix_XyLit_CodeVar());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_Mix_XyLit_TextLit()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Mixed.RecMix_XyLit_TextLit());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_B22_Txt()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.RecTxt('%1', '  {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}  '));
        Probe.Observe('ne', Helper.RecTxt('<>%1', '  {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}  '));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_B10_Txt()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.RecTxt('%1', ' {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'));
        Probe.Observe('ne', Helper.RecTxt('<>%1', ' {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_B01_Txt()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.RecTxt('%1', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} '));
        Probe.Observe('ne', Helper.RecTxt('<>%1', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} '));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_B20_Txt()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.RecTxt('%1', '  {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'));
        Probe.Observe('ne', Helper.RecTxt('<>%1', '  {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_B02_Txt()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.RecTxt('%1', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}  '));
        Probe.Observe('ne', Helper.RecTxt('<>%1', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}  '));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_Hex32_Txt()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.RecTxt('%1', '1F2E3D4C5B6A49788695A4B3C2D1E0F9'));
        Probe.Observe('ne', Helper.RecTxt('<>%1', '1F2E3D4C5B6A49788695A4B3C2D1E0F9'));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_Hex32Letters_Txt()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.RecTxt('%1', 'ABCDEFABCDEFABCDEFABCDEFABCDEFAB'));
        Probe.Observe('ne', Helper.RecTxt('<>%1', 'ABCDEFABCDEFABCDEFABCDEFABCDEFAB'));
        Probe.Expect('eq', 'ok: {ABCDEFAB-CDEF-ABCD-EFAB-CDEFABCDEFAB} n=0');
        Probe.Expect('ne', 'ok: <>{ABCDEFAB-CDEF-ABCD-EFAB-CDEFABCDEFAB} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_B22_Code()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.RecCode('%1', '  {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}  '));
        Probe.Observe('ne', Helper.RecCode('<>%1', '  {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}  '));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_B10_Code()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.RecCode('%1', ' {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'));
        Probe.Observe('ne', Helper.RecCode('<>%1', ' {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_B01_Code()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.RecCode('%1', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} '));
        Probe.Observe('ne', Helper.RecCode('<>%1', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} '));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_B20_Code()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.RecCode('%1', '  {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'));
        Probe.Observe('ne', Helper.RecCode('<>%1', '  {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_B02_Code()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.RecCode('%1', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}  '));
        Probe.Observe('ne', Helper.RecCode('<>%1', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}  '));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_Hex32_Code()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.RecCode('%1', '1F2E3D4C5B6A49788695A4B3C2D1E0F9'));
        Probe.Observe('ne', Helper.RecCode('<>%1', '1F2E3D4C5B6A49788695A4B3C2D1E0F9'));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_Hex32Letters_Code()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.RecCode('%1', 'ABCDEFABCDEFABCDEFABCDEFABCDEFAB'));
        Probe.Observe('ne', Helper.RecCode('<>%1', 'ABCDEFABCDEFABCDEFABCDEFABCDEFAB'));
        Probe.Expect('eq', 'ok: {ABCDEFAB-CDEF-ABCD-EFAB-CDEFABCDEFAB} n=0');
        Probe.Expect('ne', 'ok: <>{ABCDEFAB-CDEF-ABCD-EFAB-CDEFABCDEFAB} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_B22_Lit()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Mixed.RecLit(1));
        Probe.Observe('ne', Mixed.RecLit(2));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_B10_Lit()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Mixed.RecLit(3));
        Probe.Observe('ne', Mixed.RecLit(4));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_B01_Lit()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Mixed.RecLit(5));
        Probe.Observe('ne', Mixed.RecLit(6));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_B20_Lit()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Mixed.RecLit(7));
        Probe.Observe('ne', Mixed.RecLit(8));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_B02_Lit()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Mixed.RecLit(9));
        Probe.Observe('ne', Mixed.RecLit(10));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_Hex32_Lit()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Mixed.RecLit(11));
        Probe.Observe('ne', Mixed.RecLit(12));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_Hex32Letters_Lit()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Mixed.RecLit(13));
        Probe.Observe('ne', Mixed.RecLit(14));
        Probe.Expect('eq', 'ok: {ABCDEFAB-CDEF-ABCD-EFAB-CDEFABCDEFAB} n=0');
        Probe.Expect('ne', 'ok: <>{ABCDEFAB-CDEF-ABCD-EFAB-CDEFABCDEFAB} n=2');
        Probe.Verify();
    end;
}

codeunit 94006 "GSL Mixed FieldRef Tests"
{
    Subtype = Test;

    [Test]
    procedure Fr_Mix_GuidVar_GuidVar()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Mixed.FrMix_GuidVar_GuidVar());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_Mix_GuidVar_TextVar()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Mixed.FrMix_GuidVar_TextVar());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_Mix_GuidVar_CodeVar()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Mixed.FrMix_GuidVar_CodeVar());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_Mix_GuidVar_TextLit()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Mixed.FrMix_GuidVar_TextLit());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_Mix_GuidVar_XyLit()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Mixed.FrMix_GuidVar_XyLit());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_Mix_TextVar_GuidVar()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Mixed.FrMix_TextVar_GuidVar());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_Mix_TextVar_TextVar()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Mixed.FrMix_TextVar_TextVar());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_Mix_TextVar_CodeVar()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Mixed.FrMix_TextVar_CodeVar());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_Mix_TextVar_TextLit()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Mixed.FrMix_TextVar_TextLit());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_Mix_TextVar_XyLit()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Mixed.FrMix_TextVar_XyLit());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_Mix_CodeVar_GuidVar()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Mixed.FrMix_CodeVar_GuidVar());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_Mix_CodeVar_TextVar()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Mixed.FrMix_CodeVar_TextVar());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_Mix_CodeVar_CodeVar()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Mixed.FrMix_CodeVar_CodeVar());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_Mix_CodeVar_TextLit()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Mixed.FrMix_CodeVar_TextLit());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_Mix_CodeVar_XyLit()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Mixed.FrMix_CodeVar_XyLit());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_Mix_TextLit_GuidVar()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Mixed.FrMix_TextLit_GuidVar());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_Mix_TextLit_TextVar()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Mixed.FrMix_TextLit_TextVar());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_Mix_TextLit_CodeVar()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Mixed.FrMix_TextLit_CodeVar());
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_Mix_TextLit_XyLit()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Mixed.FrMix_TextLit_XyLit());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_Mix_XyLit_GuidVar()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Mixed.FrMix_XyLit_GuidVar());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_Mix_XyLit_TextVar()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Mixed.FrMix_XyLit_TextVar());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_Mix_XyLit_CodeVar()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Mixed.FrMix_XyLit_CodeVar());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_Mix_XyLit_TextLit()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Mixed.FrMix_XyLit_TextLit());
        Probe.Expect('or', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_B22_Txt()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.FrTxt('%1', '  {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}  '));
        Probe.Observe('ne', Helper.FrTxt('<>%1', '  {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}  '));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_B10_Txt()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.FrTxt('%1', ' {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'));
        Probe.Observe('ne', Helper.FrTxt('<>%1', ' {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_B01_Txt()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.FrTxt('%1', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} '));
        Probe.Observe('ne', Helper.FrTxt('<>%1', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} '));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_B20_Txt()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.FrTxt('%1', '  {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'));
        Probe.Observe('ne', Helper.FrTxt('<>%1', '  {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_B02_Txt()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.FrTxt('%1', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}  '));
        Probe.Observe('ne', Helper.FrTxt('<>%1', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}  '));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_Hex32_Txt()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.FrTxt('%1', '1F2E3D4C5B6A49788695A4B3C2D1E0F9'));
        Probe.Observe('ne', Helper.FrTxt('<>%1', '1F2E3D4C5B6A49788695A4B3C2D1E0F9'));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_Hex32Letters_Txt()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.FrTxt('%1', 'ABCDEFABCDEFABCDEFABCDEFABCDEFAB'));
        Probe.Observe('ne', Helper.FrTxt('<>%1', 'ABCDEFABCDEFABCDEFABCDEFABCDEFAB'));
        Probe.Expect('eq', 'ok: {ABCDEFAB-CDEF-ABCD-EFAB-CDEFABCDEFAB} n=0');
        Probe.Expect('ne', 'ok: <>{ABCDEFAB-CDEF-ABCD-EFAB-CDEFABCDEFAB} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_B22_Code()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.FrCode('%1', '  {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}  '));
        Probe.Observe('ne', Helper.FrCode('<>%1', '  {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}  '));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_B10_Code()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.FrCode('%1', ' {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'));
        Probe.Observe('ne', Helper.FrCode('<>%1', ' {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_B01_Code()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.FrCode('%1', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} '));
        Probe.Observe('ne', Helper.FrCode('<>%1', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} '));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_B20_Code()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.FrCode('%1', '  {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'));
        Probe.Observe('ne', Helper.FrCode('<>%1', '  {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_B02_Code()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.FrCode('%1', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}  '));
        Probe.Observe('ne', Helper.FrCode('<>%1', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}  '));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_Hex32_Code()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.FrCode('%1', '1F2E3D4C5B6A49788695A4B3C2D1E0F9'));
        Probe.Observe('ne', Helper.FrCode('<>%1', '1F2E3D4C5B6A49788695A4B3C2D1E0F9'));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_Hex32Letters_Code()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.FrCode('%1', 'ABCDEFABCDEFABCDEFABCDEFABCDEFAB'));
        Probe.Observe('ne', Helper.FrCode('<>%1', 'ABCDEFABCDEFABCDEFABCDEFABCDEFAB'));
        Probe.Expect('eq', 'ok: {ABCDEFAB-CDEF-ABCD-EFAB-CDEFABCDEFAB} n=0');
        Probe.Expect('ne', 'ok: <>{ABCDEFAB-CDEF-ABCD-EFAB-CDEFABCDEFAB} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_B22_Lit()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Mixed.FrLit(1));
        Probe.Observe('ne', Mixed.FrLit(2));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_B10_Lit()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Mixed.FrLit(3));
        Probe.Observe('ne', Mixed.FrLit(4));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_B01_Lit()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Mixed.FrLit(5));
        Probe.Observe('ne', Mixed.FrLit(6));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_B20_Lit()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Mixed.FrLit(7));
        Probe.Observe('ne', Mixed.FrLit(8));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_B02_Lit()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Mixed.FrLit(9));
        Probe.Observe('ne', Mixed.FrLit(10));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_Hex32_Lit()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Mixed.FrLit(11));
        Probe.Observe('ne', Mixed.FrLit(12));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_Hex32Letters_Lit()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
        Mixed: Codeunit "GSL Mixed Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Mixed.FrLit(13));
        Probe.Observe('ne', Mixed.FrLit(14));
        Probe.Expect('eq', 'ok: {ABCDEFAB-CDEF-ABCD-EFAB-CDEFABCDEFAB} n=0');
        Probe.Expect('ne', 'ok: <>{ABCDEFAB-CDEF-ABCD-EFAB-CDEFABCDEFAB} n=2');
        Probe.Verify();
    end;
}
