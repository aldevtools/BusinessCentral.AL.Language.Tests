// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-setfilter-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own table 94000, shared helper codeunit 94001, test codeunits 94002 and 94003
// local object: a Guid field G of the table and two rows (Id 1 holds the null Guid, Id 2 holds {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}).
// Probe (al-runner issue 6924, a partner suite: Record.SetFilter(GuidField, '<>%1', '{00000000-0000-0000-0000-000000000000}')): observation form,
//   the values are read from the corpus CI matrix.
// Area: a Text or Code value for the placeholder of SetFilter on a Guid field, Record.SetFilter and FieldRef.SetFilter. Sources of the value: a
//   Text variable (a Text parameter), a Code[50] variable (a Code[50] parameter) and a text literal in the call. Values: the null Guid with braces,
//   a Guid with braces, a Guid without braces, a Guid with braces in lower case, a Guid with braces and a blank at each end, the letters XY, and
//   the empty text. Filter texts: '%1' and '<>%1'; one cell per source with '%1|%2' and two values (null Guid and Guid). Each cell runs in a
//   TryFunction on a fresh Record or RecordRef and records "ok: <GetFilter of G> n=<Count>" or "E: <GetLastErrorText> | <GetLastErrorCode>".
// Existing pins: corpus pull request 1977 (open at the time of writing) measures the Text and Code[50] variable cells with braces, the no-braces
//   Text cells, and the letters and the empty text. This file repeats them so that the literal, no-braces Code, blank and lower-case cells sit
//   next to their variable twins.
// Facts (measured; the same for Record.SetFilter and FieldRef.SetFilter, for a Text variable, a Code[50] variable and a text literal): the
//   null Guid, a Guid with braces, without braces, in lower case, and with a blank at each end are all taken as the Guid: GetFilter shows the
//   Guid in upper case with braces and no blank, '<>%1' shows it as <>{Guid}, and the filter selects the same rows. The letters XY and the empty text
//   raise InvalidGuidFormat in '%1' and in '<>%1' alike. '%1|%2' with the null Guid and the Guid gives {null}|{Guid} and both rows.
// BC versions: 27, 28, 29 by CI

table 94000 "GSL Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; G; Guid) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 94001 "GSL Helper"
{
    procedure Seed()
    var
        R: Record "GSL Row";
    begin
        R.DeleteAll();
        R.Init();
        R.Id := 1;
        R.Insert();
        R.Init();
        R.Id := 2;
        Evaluate(R.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        R.Insert();
    end;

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

    [TryFunction]
    local procedure TryRecTxt(var R: Record "GSL Row"; FilterText: Text; X: Text)
    begin
        R.SetFilter(G, FilterText, X);
    end;

    [TryFunction]
    local procedure TryRecCode(var R: Record "GSL Row"; FilterText: Text; X: Code[50])
    begin
        R.SetFilter(G, FilterText, X);
    end;

    [TryFunction]
    local procedure TryRecTwoTxt(var R: Record "GSL Row"; X1: Text; X2: Text)
    begin
        R.SetFilter(G, '%1|%2', X1, X2);
    end;

    [TryFunction]
    local procedure TryRecTwoCode(var R: Record "GSL Row"; X1: Code[50]; X2: Code[50])
    begin
        R.SetFilter(G, '%1|%2', X1, X2);
    end;

    [TryFunction]
    local procedure TryFrTxt(var F: FieldRef; FilterText: Text; X: Text)
    begin
        F.SetFilter(FilterText, X);
    end;

    [TryFunction]
    local procedure TryFrCode(var F: FieldRef; FilterText: Text; X: Code[50])
    begin
        F.SetFilter(FilterText, X);
    end;

    [TryFunction]
    local procedure TryFrTwoTxt(var F: FieldRef; X1: Text; X2: Text)
    begin
        F.SetFilter('%1|%2', X1, X2);
    end;

    [TryFunction]
    local procedure TryFrTwoCode(var F: FieldRef; X1: Code[50]; X2: Code[50])
    begin
        F.SetFilter('%1|%2', X1, X2);
    end;

    [TryFunction]
    local procedure TryRecLit(var R: Record "GSL Row"; Cell: Integer)
    begin
        case Cell of
            1:
                R.SetFilter(G, '%1', '{00000000-0000-0000-0000-000000000000}');
            2:
                R.SetFilter(G, '<>%1', '{00000000-0000-0000-0000-000000000000}');
            3:
                R.SetFilter(G, '%1', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
            4:
                R.SetFilter(G, '<>%1', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
            5:
                R.SetFilter(G, '%1', '1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9');
            6:
                R.SetFilter(G, '<>%1', '1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9');
            7:
                R.SetFilter(G, '%1', '{1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9}');
            8:
                R.SetFilter(G, '<>%1', '{1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9}');
            9:
                R.SetFilter(G, '%1', ' {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} ');
            10:
                R.SetFilter(G, '<>%1', ' {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} ');
            11:
                R.SetFilter(G, '%1', 'XY');
            12:
                R.SetFilter(G, '<>%1', 'XY');
            13:
                R.SetFilter(G, '%1', '');
            14:
                R.SetFilter(G, '<>%1', '');
            15:
                R.SetFilter(G, '%1|%2', '{00000000-0000-0000-0000-000000000000}', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        end;
    end;

    [TryFunction]
    local procedure TryFrLit(var F: FieldRef; Cell: Integer)
    begin
        case Cell of
            1:
                F.SetFilter('%1', '{00000000-0000-0000-0000-000000000000}');
            2:
                F.SetFilter('<>%1', '{00000000-0000-0000-0000-000000000000}');
            3:
                F.SetFilter('%1', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
            4:
                F.SetFilter('<>%1', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
            5:
                F.SetFilter('%1', '1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9');
            6:
                F.SetFilter('<>%1', '1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9');
            7:
                F.SetFilter('%1', '{1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9}');
            8:
                F.SetFilter('<>%1', '{1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9}');
            9:
                F.SetFilter('%1', ' {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} ');
            10:
                F.SetFilter('<>%1', ' {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} ');
            11:
                F.SetFilter('%1', 'XY');
            12:
                F.SetFilter('<>%1', 'XY');
            13:
                F.SetFilter('%1', '');
            14:
                F.SetFilter('<>%1', '');
            15:
                F.SetFilter('%1|%2', '{00000000-0000-0000-0000-000000000000}', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        end;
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

    procedure RecTxt(FilterText: Text; X: Text): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecTxt(R, FilterText, X), R));
    end;

    procedure RecCode(FilterText: Text; X: Code[50]): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecCode(R, FilterText, X), R));
    end;

    procedure RecLit(Cell: Integer): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecLit(R, Cell), R));
    end;

    procedure RecTwoTxt(X1: Text; X2: Text): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecTwoTxt(R, X1, X2), R));
    end;

    procedure RecTwoCode(X1: Code[50]; X2: Code[50]): Text
    var
        R: Record "GSL Row";
    begin
        exit(RecOutcome(TryRecTwoCode(R, X1, X2), R));
    end;

    procedure FrTxt(FilterText: Text; X: Text): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrTxt(F, FilterText, X), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    procedure FrCode(FilterText: Text; X: Code[50]): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrCode(F, FilterText, X), F, RecRef);
        RecRef.Close();
        exit(Result);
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

    procedure FrTwoTxt(X1: Text; X2: Text): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrTwoTxt(F, X1, X2), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;

    procedure FrTwoCode(X1: Code[50]; X2: Code[50]): Text
    var
        RecRef: RecordRef;
        F: FieldRef;
        Result: Text;
    begin
        RecRef.Open(Database::"GSL Row");
        F := RecRef.Field(2);
        Result := FrOutcome(TryFrTwoCode(F, X1, X2), F, RecRef);
        RecRef.Close();
        exit(Result);
    end;
}
codeunit 94002 "GSL Record Tests"
{
    Subtype = Test;
    [Test]
    procedure Rec_Txt_Null()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.RecTxt('%1', '{00000000-0000-0000-0000-000000000000}'));
        Probe.Observe('ne', Helper.RecTxt('<>%1', '{00000000-0000-0000-0000-000000000000}'));
        Probe.Expect('eq', 'ok: {00000000-0000-0000-0000-000000000000} n=1');
        Probe.Expect('ne', 'ok: <>{00000000-0000-0000-0000-000000000000} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_Txt_Guid()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.RecTxt('%1', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'));
        Probe.Observe('ne', Helper.RecTxt('<>%1', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_Txt_NoBraces()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.RecTxt('%1', '1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9'));
        Probe.Observe('ne', Helper.RecTxt('<>%1', '1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9'));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_Txt_Lower()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.RecTxt('%1', '{1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9}'));
        Probe.Observe('ne', Helper.RecTxt('<>%1', '{1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9}'));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_Txt_Padded()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.RecTxt('%1', ' {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} '));
        Probe.Observe('ne', Helper.RecTxt('<>%1', ' {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} '));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_Txt_Letters()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.RecTxt('%1', 'XY'));
        Probe.Observe('ne', Helper.RecTxt('<>%1', 'XY'));
        Probe.Expect('eq', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_Txt_Empty()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.RecTxt('%1', ''));
        Probe.Observe('ne', Helper.RecTxt('<>%1', ''));
        Probe.Expect('eq', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_Code_Null()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.RecCode('%1', '{00000000-0000-0000-0000-000000000000}'));
        Probe.Observe('ne', Helper.RecCode('<>%1', '{00000000-0000-0000-0000-000000000000}'));
        Probe.Expect('eq', 'ok: {00000000-0000-0000-0000-000000000000} n=1');
        Probe.Expect('ne', 'ok: <>{00000000-0000-0000-0000-000000000000} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_Code_Guid()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.RecCode('%1', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'));
        Probe.Observe('ne', Helper.RecCode('<>%1', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_Code_NoBraces()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.RecCode('%1', '1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9'));
        Probe.Observe('ne', Helper.RecCode('<>%1', '1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9'));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_Code_Lower()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.RecCode('%1', '{1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9}'));
        Probe.Observe('ne', Helper.RecCode('<>%1', '{1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9}'));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_Code_Padded()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.RecCode('%1', ' {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} '));
        Probe.Observe('ne', Helper.RecCode('<>%1', ' {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} '));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_Code_Letters()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.RecCode('%1', 'XY'));
        Probe.Observe('ne', Helper.RecCode('<>%1', 'XY'));
        Probe.Expect('eq', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_Code_Empty()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.RecCode('%1', ''));
        Probe.Observe('ne', Helper.RecCode('<>%1', ''));
        Probe.Expect('eq', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_Lit_Null()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.RecLit(1));
        Probe.Observe('ne', Helper.RecLit(2));
        Probe.Expect('eq', 'ok: {00000000-0000-0000-0000-000000000000} n=1');
        Probe.Expect('ne', 'ok: <>{00000000-0000-0000-0000-000000000000} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_Lit_Guid()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.RecLit(3));
        Probe.Observe('ne', Helper.RecLit(4));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_Lit_NoBraces()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.RecLit(5));
        Probe.Observe('ne', Helper.RecLit(6));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_Lit_Lower()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.RecLit(7));
        Probe.Observe('ne', Helper.RecLit(8));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_Lit_Padded()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.RecLit(9));
        Probe.Observe('ne', Helper.RecLit(10));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_Lit_Letters()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.RecLit(11));
        Probe.Observe('ne', Helper.RecLit(12));
        Probe.Expect('eq', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_Lit_Empty()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.RecLit(13));
        Probe.Observe('ne', Helper.RecLit(14));
        Probe.Expect('eq', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_Txt_TwoValuesOr()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Helper.RecTwoTxt('{00000000-0000-0000-0000-000000000000}', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'));
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_Code_TwoValuesOr()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Helper.RecTwoCode('{00000000-0000-0000-0000-000000000000}', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'));
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Rec_Lit_TwoValuesOr()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Helper.RecLit(15));
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;
}

codeunit 94003 "GSL FieldRef Tests"
{
    Subtype = Test;
    [Test]
    procedure Fr_Txt_Null()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.FrTxt('%1', '{00000000-0000-0000-0000-000000000000}'));
        Probe.Observe('ne', Helper.FrTxt('<>%1', '{00000000-0000-0000-0000-000000000000}'));
        Probe.Expect('eq', 'ok: {00000000-0000-0000-0000-000000000000} n=1');
        Probe.Expect('ne', 'ok: <>{00000000-0000-0000-0000-000000000000} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_Txt_Guid()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.FrTxt('%1', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'));
        Probe.Observe('ne', Helper.FrTxt('<>%1', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_Txt_NoBraces()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.FrTxt('%1', '1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9'));
        Probe.Observe('ne', Helper.FrTxt('<>%1', '1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9'));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_Txt_Lower()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.FrTxt('%1', '{1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9}'));
        Probe.Observe('ne', Helper.FrTxt('<>%1', '{1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9}'));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_Txt_Padded()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.FrTxt('%1', ' {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} '));
        Probe.Observe('ne', Helper.FrTxt('<>%1', ' {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} '));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_Txt_Letters()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.FrTxt('%1', 'XY'));
        Probe.Observe('ne', Helper.FrTxt('<>%1', 'XY'));
        Probe.Expect('eq', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_Txt_Empty()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.FrTxt('%1', ''));
        Probe.Observe('ne', Helper.FrTxt('<>%1', ''));
        Probe.Expect('eq', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_Code_Null()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.FrCode('%1', '{00000000-0000-0000-0000-000000000000}'));
        Probe.Observe('ne', Helper.FrCode('<>%1', '{00000000-0000-0000-0000-000000000000}'));
        Probe.Expect('eq', 'ok: {00000000-0000-0000-0000-000000000000} n=1');
        Probe.Expect('ne', 'ok: <>{00000000-0000-0000-0000-000000000000} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_Code_Guid()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.FrCode('%1', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'));
        Probe.Observe('ne', Helper.FrCode('<>%1', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_Code_NoBraces()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.FrCode('%1', '1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9'));
        Probe.Observe('ne', Helper.FrCode('<>%1', '1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9'));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_Code_Lower()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.FrCode('%1', '{1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9}'));
        Probe.Observe('ne', Helper.FrCode('<>%1', '{1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9}'));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_Code_Padded()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.FrCode('%1', ' {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} '));
        Probe.Observe('ne', Helper.FrCode('<>%1', ' {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} '));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_Code_Letters()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.FrCode('%1', 'XY'));
        Probe.Observe('ne', Helper.FrCode('<>%1', 'XY'));
        Probe.Expect('eq', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_Code_Empty()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.FrCode('%1', ''));
        Probe.Observe('ne', Helper.FrCode('<>%1', ''));
        Probe.Expect('eq', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_Lit_Null()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.FrLit(1));
        Probe.Observe('ne', Helper.FrLit(2));
        Probe.Expect('eq', 'ok: {00000000-0000-0000-0000-000000000000} n=1');
        Probe.Expect('ne', 'ok: <>{00000000-0000-0000-0000-000000000000} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_Lit_Guid()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.FrLit(3));
        Probe.Observe('ne', Helper.FrLit(4));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_Lit_NoBraces()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.FrLit(5));
        Probe.Observe('ne', Helper.FrLit(6));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_Lit_Lower()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.FrLit(7));
        Probe.Observe('ne', Helper.FrLit(8));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_Lit_Padded()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.FrLit(9));
        Probe.Observe('ne', Helper.FrLit(10));
        Probe.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_Lit_Letters()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.FrLit(11));
        Probe.Observe('ne', Helper.FrLit(12));
        Probe.Expect('eq', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_Lit_Empty()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
    begin
        Helper.Seed();
        Probe.Observe('eq', Helper.FrLit(13));
        Probe.Observe('ne', Helper.FrLit(14));
        Probe.Expect('eq', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Expect('ne', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_Txt_TwoValuesOr()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Helper.FrTwoTxt('{00000000-0000-0000-0000-000000000000}', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'));
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_Code_TwoValuesOr()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Helper.FrTwoCode('{00000000-0000-0000-0000-000000000000}', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'));
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;

    [Test]
    procedure Fr_Lit_TwoValuesOr()
    var
        Probe: Codeunit "Probe Observer";
        Helper: Codeunit "GSL Helper";
    begin
        Helper.Seed();
        Probe.Observe('or', Helper.FrLit(15));
        Probe.Expect('or', 'ok: {00000000-0000-0000-0000-000000000000}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=2');
        Probe.Verify();
    end;
}
