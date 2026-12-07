// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-setfilter-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own table 97970, test codeunits 97971 to 97974
// Probe (al-runner issue 9656, a private ISV app: Rec.SetFilter(GuidField, '<>%1', NullGuidLbl) with a Label of the null Guid in braces): a
//   Guid field filtered with a Text or Code value from four sources, written as a literal (97971), a Text[100] variable (97972), a Label
//   (97973) and a Code[50] variable (97974). Values: the null Guid with and without braces, a Guid with braces and without braces,
//   in lower case with and without braces, the same Guid as 32 hexadecimal digits without hyphens, the empty text, 'XY', 'ABC', '123'.
//   Cells: Record.SetFilter(G, '%1', X), '<>%1' and '>%1'; Record.SetRange(G, X); FieldRef.SetFilter('<>%1', X) and '>%1' (a RecordRef
//   opened on the table); Record.SetFilter(G, '<>%1', X) on a temporary record (own test <Value>_Temp). Two rows: Id 1 with the null Guid,
//   Id 2 with the Guid. Each cell records "ok: <GetFilter of G> n=<Count>" or "E: <GetLastErrorText> | <GetLastErrorCode>"; the FieldRef and
//   temporary cells raise Error('FR:<filter> n=<count>') inside a TryFunction to read both, and record that text and the code (Dialog).
//   Companion of SrcFilterConvertKinds.al Gsf_* (corpus PR 1977: Text and Code[50] parameters, '%1' and '<>%1').
//   Not measured here: filter groups other than 0, a Variant value, two values, other filter texts, session languages other than en-US.
// BC versions: 27, 28, 29 by CI

table 97970 "GTF Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(8; G; Guid) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 97971 "GTF Literal Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Seed()
    var
        R: Record "GTF Row";
    begin
        R.DeleteAll();
        Clear(R);
        R.Id := 1;
        R.Insert();
        Clear(R);
        R.Id := 2;
        Evaluate(R.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        R.Insert();
    end;

    local procedure Out(Filter: Text; N: Integer): Text
    begin
        exit('ok: ' + Filter + ' n=' + Format(N));
    end;

    local procedure Err(): Text
    begin
        exit('E: ' + GetLastErrorText() + ' | ' + GetLastErrorCode());
    end;

    [TryFunction]
    local procedure T_nullb_eq(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '%1', '{00000000-0000-0000-0000-000000000000}');
    end;

    [TryFunction]
    local procedure T_nullb_ne(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '<>%1', '{00000000-0000-0000-0000-000000000000}');
    end;

    [TryFunction]
    local procedure T_nullb_gt(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '>%1', '{00000000-0000-0000-0000-000000000000}');
    end;

    [TryFunction]
    local procedure T_nullb_range(var R: Record "GTF Row")
    begin
        R.SetRange(G, '{00000000-0000-0000-0000-000000000000}');
    end;

    [TryFunction]
    local procedure T_nullb_frne(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', '{00000000-0000-0000-0000-000000000000}');
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_nullb_frgt(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', '{00000000-0000-0000-0000-000000000000}');
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_nullb_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '<>%1', '{00000000-0000-0000-0000-000000000000}');
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [Test]
    procedure nullb()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        Seed();
        Clear(R);
        if T_nullb_eq(R) then Obs.Observe('eq', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq', Err());
        ClearLastError();
        Clear(R);
        if T_nullb_ne(R) then Obs.Observe('ne', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne', Err());
        ClearLastError();
        Clear(R);
        if T_nullb_gt(R) then Obs.Observe('gt', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt', Err());
        ClearLastError();
        Clear(R);
        if T_nullb_range(R) then Obs.Observe('range', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range', Err());
        ClearLastError();
        if T_nullb_frne(R) then Obs.Observe('frne', 'noerr') else Obs.Observe('frne', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_nullb_frgt(R) then Obs.Observe('frgt', 'noerr') else Obs.Observe('frgt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'ok: {00000000-0000-0000-0000-000000000000} n=1');
        Obs.Expect('ne', 'ok: <>{00000000-0000-0000-0000-000000000000} n=1');
        Obs.Expect('gt', 'ok: >{00000000-0000-0000-0000-000000000000} n=1');
        Obs.Expect('range', 'ok: {00000000-0000-0000-0000-000000000000} n=1');
        Obs.Expect('frne', 'FR:<>{00000000-0000-0000-0000-000000000000} n=1|Dialog');
        Obs.Expect('frgt', 'FR:>{00000000-0000-0000-0000-000000000000} n=1|Dialog');
        Obs.Verify();
    end;

    [Test]
    procedure Temp_nullb()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        Seed();
        if T_nullb_temp(R) then Obs.Observe('temp', 'noerr') else Obs.Observe('temp', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('temp', 'TMP:<>{00000000-0000-0000-0000-000000000000} n=1|Dialog');
        Obs.Verify();
    end;

    [TryFunction]
    local procedure T_nulln_eq(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '%1', '00000000-0000-0000-0000-000000000000');
    end;

    [TryFunction]
    local procedure T_nulln_ne(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '<>%1', '00000000-0000-0000-0000-000000000000');
    end;

    [TryFunction]
    local procedure T_nulln_gt(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '>%1', '00000000-0000-0000-0000-000000000000');
    end;

    [TryFunction]
    local procedure T_nulln_range(var R: Record "GTF Row")
    begin
        R.SetRange(G, '00000000-0000-0000-0000-000000000000');
    end;

    [TryFunction]
    local procedure T_nulln_frne(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', '00000000-0000-0000-0000-000000000000');
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_nulln_frgt(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', '00000000-0000-0000-0000-000000000000');
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_nulln_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '<>%1', '00000000-0000-0000-0000-000000000000');
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [Test]
    procedure nulln()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        Seed();
        Clear(R);
        if T_nulln_eq(R) then Obs.Observe('eq', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq', Err());
        ClearLastError();
        Clear(R);
        if T_nulln_ne(R) then Obs.Observe('ne', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne', Err());
        ClearLastError();
        Clear(R);
        if T_nulln_gt(R) then Obs.Observe('gt', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt', Err());
        ClearLastError();
        Clear(R);
        if T_nulln_range(R) then Obs.Observe('range', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range', Err());
        ClearLastError();
        if T_nulln_frne(R) then Obs.Observe('frne', 'noerr') else Obs.Observe('frne', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_nulln_frgt(R) then Obs.Observe('frgt', 'noerr') else Obs.Observe('frgt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'ok: {00000000-0000-0000-0000-000000000000} n=1');
        Obs.Expect('ne', 'ok: <>{00000000-0000-0000-0000-000000000000} n=1');
        Obs.Expect('gt', 'ok: >{00000000-0000-0000-0000-000000000000} n=1');
        Obs.Expect('range', 'ok: {00000000-0000-0000-0000-000000000000} n=1');
        Obs.Expect('frne', 'FR:<>{00000000-0000-0000-0000-000000000000} n=1|Dialog');
        Obs.Expect('frgt', 'FR:>{00000000-0000-0000-0000-000000000000} n=1|Dialog');
        Obs.Verify();
    end;

    [Test]
    procedure Temp_nulln()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        Seed();
        if T_nulln_temp(R) then Obs.Observe('temp', 'noerr') else Obs.Observe('temp', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('temp', 'TMP:<>{00000000-0000-0000-0000-000000000000} n=1|Dialog');
        Obs.Verify();
    end;

    [TryFunction]
    local procedure T_gb_eq(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '%1', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
    end;

    [TryFunction]
    local procedure T_gb_ne(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '<>%1', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
    end;

    [TryFunction]
    local procedure T_gb_gt(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '>%1', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
    end;

    [TryFunction]
    local procedure T_gb_range(var R: Record "GTF Row")
    begin
        R.SetRange(G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
    end;

    [TryFunction]
    local procedure T_gb_frne(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_gb_frgt(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_gb_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '<>%1', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [Test]
    procedure gb()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        Seed();
        Clear(R);
        if T_gb_eq(R) then Obs.Observe('eq', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq', Err());
        ClearLastError();
        Clear(R);
        if T_gb_ne(R) then Obs.Observe('ne', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne', Err());
        ClearLastError();
        Clear(R);
        if T_gb_gt(R) then Obs.Observe('gt', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt', Err());
        ClearLastError();
        Clear(R);
        if T_gb_range(R) then Obs.Observe('range', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range', Err());
        ClearLastError();
        if T_gb_frne(R) then Obs.Observe('frne', 'noerr') else Obs.Observe('frne', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gb_frgt(R) then Obs.Observe('frgt', 'noerr') else Obs.Observe('frgt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('gt', 'ok: >{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0');
        Obs.Expect('range', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('frne', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Verify();
    end;

    [Test]
    procedure Temp_gb()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        Seed();
        if T_gb_temp(R) then Obs.Observe('temp', 'noerr') else Obs.Observe('temp', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('temp', 'TMP:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Verify();
    end;

    [TryFunction]
    local procedure T_gn_eq(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '%1', '1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9');
    end;

    [TryFunction]
    local procedure T_gn_ne(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '<>%1', '1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9');
    end;

    [TryFunction]
    local procedure T_gn_gt(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '>%1', '1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9');
    end;

    [TryFunction]
    local procedure T_gn_range(var R: Record "GTF Row")
    begin
        R.SetRange(G, '1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9');
    end;

    [TryFunction]
    local procedure T_gn_frne(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', '1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9');
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_gn_frgt(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', '1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9');
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_gn_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '<>%1', '1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9');
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [Test]
    procedure gn()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        Seed();
        Clear(R);
        if T_gn_eq(R) then Obs.Observe('eq', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq', Err());
        ClearLastError();
        Clear(R);
        if T_gn_ne(R) then Obs.Observe('ne', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne', Err());
        ClearLastError();
        Clear(R);
        if T_gn_gt(R) then Obs.Observe('gt', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt', Err());
        ClearLastError();
        Clear(R);
        if T_gn_range(R) then Obs.Observe('range', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range', Err());
        ClearLastError();
        if T_gn_frne(R) then Obs.Observe('frne', 'noerr') else Obs.Observe('frne', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gn_frgt(R) then Obs.Observe('frgt', 'noerr') else Obs.Observe('frgt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('gt', 'ok: >{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0');
        Obs.Expect('range', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('frne', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Verify();
    end;

    [Test]
    procedure Temp_gn()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        Seed();
        if T_gn_temp(R) then Obs.Observe('temp', 'noerr') else Obs.Observe('temp', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('temp', 'TMP:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Verify();
    end;

    [TryFunction]
    local procedure T_lowb_eq(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '%1', '{1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9}');
    end;

    [TryFunction]
    local procedure T_lowb_ne(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '<>%1', '{1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9}');
    end;

    [TryFunction]
    local procedure T_lowb_gt(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '>%1', '{1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9}');
    end;

    [TryFunction]
    local procedure T_lowb_range(var R: Record "GTF Row")
    begin
        R.SetRange(G, '{1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9}');
    end;

    [TryFunction]
    local procedure T_lowb_frne(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', '{1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9}');
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_lowb_frgt(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', '{1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9}');
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_lowb_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '<>%1', '{1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9}');
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [Test]
    procedure lowb()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        Seed();
        Clear(R);
        if T_lowb_eq(R) then Obs.Observe('eq', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq', Err());
        ClearLastError();
        Clear(R);
        if T_lowb_ne(R) then Obs.Observe('ne', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne', Err());
        ClearLastError();
        Clear(R);
        if T_lowb_gt(R) then Obs.Observe('gt', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt', Err());
        ClearLastError();
        Clear(R);
        if T_lowb_range(R) then Obs.Observe('range', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range', Err());
        ClearLastError();
        if T_lowb_frne(R) then Obs.Observe('frne', 'noerr') else Obs.Observe('frne', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_lowb_frgt(R) then Obs.Observe('frgt', 'noerr') else Obs.Observe('frgt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('gt', 'ok: >{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0');
        Obs.Expect('range', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('frne', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Verify();
    end;

    [Test]
    procedure Temp_lowb()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        Seed();
        if T_lowb_temp(R) then Obs.Observe('temp', 'noerr') else Obs.Observe('temp', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('temp', 'TMP:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Verify();
    end;

    [TryFunction]
    local procedure T_lown_eq(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '%1', '1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9');
    end;

    [TryFunction]
    local procedure T_lown_ne(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '<>%1', '1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9');
    end;

    [TryFunction]
    local procedure T_lown_gt(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '>%1', '1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9');
    end;

    [TryFunction]
    local procedure T_lown_range(var R: Record "GTF Row")
    begin
        R.SetRange(G, '1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9');
    end;

    [TryFunction]
    local procedure T_lown_frne(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', '1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9');
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_lown_frgt(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', '1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9');
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_lown_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '<>%1', '1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9');
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [Test]
    procedure lown()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        Seed();
        Clear(R);
        if T_lown_eq(R) then Obs.Observe('eq', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq', Err());
        ClearLastError();
        Clear(R);
        if T_lown_ne(R) then Obs.Observe('ne', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne', Err());
        ClearLastError();
        Clear(R);
        if T_lown_gt(R) then Obs.Observe('gt', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt', Err());
        ClearLastError();
        Clear(R);
        if T_lown_range(R) then Obs.Observe('range', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range', Err());
        ClearLastError();
        if T_lown_frne(R) then Obs.Observe('frne', 'noerr') else Obs.Observe('frne', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_lown_frgt(R) then Obs.Observe('frgt', 'noerr') else Obs.Observe('frgt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('gt', 'ok: >{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0');
        Obs.Expect('range', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('frne', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Verify();
    end;

    [Test]
    procedure Temp_lown()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        Seed();
        if T_lown_temp(R) then Obs.Observe('temp', 'noerr') else Obs.Observe('temp', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('temp', 'TMP:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Verify();
    end;

    [TryFunction]
    local procedure T_hex32_eq(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '%1', '1F2E3D4C5B6A49788695A4B3C2D1E0F9');
    end;

    [TryFunction]
    local procedure T_hex32_ne(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '<>%1', '1F2E3D4C5B6A49788695A4B3C2D1E0F9');
    end;

    [TryFunction]
    local procedure T_hex32_gt(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '>%1', '1F2E3D4C5B6A49788695A4B3C2D1E0F9');
    end;

    [TryFunction]
    local procedure T_hex32_range(var R: Record "GTF Row")
    begin
        R.SetRange(G, '1F2E3D4C5B6A49788695A4B3C2D1E0F9');
    end;

    [TryFunction]
    local procedure T_hex32_frne(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', '1F2E3D4C5B6A49788695A4B3C2D1E0F9');
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_hex32_frgt(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', '1F2E3D4C5B6A49788695A4B3C2D1E0F9');
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_hex32_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '<>%1', '1F2E3D4C5B6A49788695A4B3C2D1E0F9');
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [Test]
    procedure hex32()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        Seed();
        Clear(R);
        if T_hex32_eq(R) then Obs.Observe('eq', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq', Err());
        ClearLastError();
        Clear(R);
        if T_hex32_ne(R) then Obs.Observe('ne', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne', Err());
        ClearLastError();
        Clear(R);
        if T_hex32_gt(R) then Obs.Observe('gt', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt', Err());
        ClearLastError();
        Clear(R);
        if T_hex32_range(R) then Obs.Observe('range', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range', Err());
        ClearLastError();
        if T_hex32_frne(R) then Obs.Observe('frne', 'noerr') else Obs.Observe('frne', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_hex32_frgt(R) then Obs.Observe('frgt', 'noerr') else Obs.Observe('frgt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('gt', 'ok: >{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0');
        Obs.Expect('range', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('frne', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Verify();
    end;

    [Test]
    procedure Temp_hex32()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        Seed();
        if T_hex32_temp(R) then Obs.Observe('temp', 'noerr') else Obs.Observe('temp', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('temp', 'TMP:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Verify();
    end;

    [TryFunction]
    local procedure T_empty_eq(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '%1', '');
    end;

    [TryFunction]
    local procedure T_empty_ne(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '<>%1', '');
    end;

    [TryFunction]
    local procedure T_empty_gt(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '>%1', '');
    end;

    [TryFunction]
    local procedure T_empty_range(var R: Record "GTF Row")
    begin
        R.SetRange(G, '');
    end;

    [TryFunction]
    local procedure T_empty_frne(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', '');
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_empty_frgt(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', '');
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_empty_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '<>%1', '');
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [Test]
    procedure empty()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        Seed();
        Clear(R);
        if T_empty_eq(R) then Obs.Observe('eq', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq', Err());
        ClearLastError();
        Clear(R);
        if T_empty_ne(R) then Obs.Observe('ne', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne', Err());
        ClearLastError();
        Clear(R);
        if T_empty_gt(R) then Obs.Observe('gt', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt', Err());
        ClearLastError();
        Clear(R);
        if T_empty_range(R) then Obs.Observe('range', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range', Err());
        ClearLastError();
        if T_empty_frne(R) then Obs.Observe('frne', 'noerr') else Obs.Observe('frne', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_empty_frgt(R) then Obs.Observe('frgt', 'noerr') else Obs.Observe('frgt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('ne', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('gt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('range', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frne', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frgt', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Verify();
    end;

    [Test]
    procedure Temp_empty()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        Seed();
        if T_empty_temp(R) then Obs.Observe('temp', 'noerr') else Obs.Observe('temp', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('temp', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Verify();
    end;

    [TryFunction]
    local procedure T_xy_eq(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '%1', 'XY');
    end;

    [TryFunction]
    local procedure T_xy_ne(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '<>%1', 'XY');
    end;

    [TryFunction]
    local procedure T_xy_gt(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '>%1', 'XY');
    end;

    [TryFunction]
    local procedure T_xy_range(var R: Record "GTF Row")
    begin
        R.SetRange(G, 'XY');
    end;

    [TryFunction]
    local procedure T_xy_frne(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', 'XY');
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_xy_frgt(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', 'XY');
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_xy_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '<>%1', 'XY');
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [Test]
    procedure xy()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        Seed();
        Clear(R);
        if T_xy_eq(R) then Obs.Observe('eq', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq', Err());
        ClearLastError();
        Clear(R);
        if T_xy_ne(R) then Obs.Observe('ne', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne', Err());
        ClearLastError();
        Clear(R);
        if T_xy_gt(R) then Obs.Observe('gt', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt', Err());
        ClearLastError();
        Clear(R);
        if T_xy_range(R) then Obs.Observe('range', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range', Err());
        ClearLastError();
        if T_xy_frne(R) then Obs.Observe('frne', 'noerr') else Obs.Observe('frne', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_xy_frgt(R) then Obs.Observe('frgt', 'noerr') else Obs.Observe('frgt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('ne', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('gt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('range', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frne', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frgt', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Verify();
    end;

    [Test]
    procedure Temp_xy()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        Seed();
        if T_xy_temp(R) then Obs.Observe('temp', 'noerr') else Obs.Observe('temp', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('temp', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Verify();
    end;

    [TryFunction]
    local procedure T_abc_eq(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '%1', 'ABC');
    end;

    [TryFunction]
    local procedure T_abc_ne(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '<>%1', 'ABC');
    end;

    [TryFunction]
    local procedure T_abc_gt(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '>%1', 'ABC');
    end;

    [TryFunction]
    local procedure T_abc_range(var R: Record "GTF Row")
    begin
        R.SetRange(G, 'ABC');
    end;

    [TryFunction]
    local procedure T_abc_frne(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', 'ABC');
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_abc_frgt(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', 'ABC');
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_abc_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '<>%1', 'ABC');
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [Test]
    procedure abc()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        Seed();
        Clear(R);
        if T_abc_eq(R) then Obs.Observe('eq', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq', Err());
        ClearLastError();
        Clear(R);
        if T_abc_ne(R) then Obs.Observe('ne', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne', Err());
        ClearLastError();
        Clear(R);
        if T_abc_gt(R) then Obs.Observe('gt', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt', Err());
        ClearLastError();
        Clear(R);
        if T_abc_range(R) then Obs.Observe('range', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range', Err());
        ClearLastError();
        if T_abc_frne(R) then Obs.Observe('frne', 'noerr') else Obs.Observe('frne', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_abc_frgt(R) then Obs.Observe('frgt', 'noerr') else Obs.Observe('frgt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('ne', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('gt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('range', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frne', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frgt', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Verify();
    end;

    [Test]
    procedure Temp_abc()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        Seed();
        if T_abc_temp(R) then Obs.Observe('temp', 'noerr') else Obs.Observe('temp', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('temp', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Verify();
    end;

    [TryFunction]
    local procedure T_dig_eq(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '%1', '123');
    end;

    [TryFunction]
    local procedure T_dig_ne(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '<>%1', '123');
    end;

    [TryFunction]
    local procedure T_dig_gt(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '>%1', '123');
    end;

    [TryFunction]
    local procedure T_dig_range(var R: Record "GTF Row")
    begin
        R.SetRange(G, '123');
    end;

    [TryFunction]
    local procedure T_dig_frne(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', '123');
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_dig_frgt(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', '123');
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_dig_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '<>%1', '123');
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [Test]
    procedure dig()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        Seed();
        Clear(R);
        if T_dig_eq(R) then Obs.Observe('eq', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq', Err());
        ClearLastError();
        Clear(R);
        if T_dig_ne(R) then Obs.Observe('ne', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne', Err());
        ClearLastError();
        Clear(R);
        if T_dig_gt(R) then Obs.Observe('gt', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt', Err());
        ClearLastError();
        Clear(R);
        if T_dig_range(R) then Obs.Observe('range', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range', Err());
        ClearLastError();
        if T_dig_frne(R) then Obs.Observe('frne', 'noerr') else Obs.Observe('frne', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_dig_frgt(R) then Obs.Observe('frgt', 'noerr') else Obs.Observe('frgt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('ne', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('gt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('range', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frne', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frgt', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Verify();
    end;

    [Test]
    procedure Temp_dig()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        Seed();
        if T_dig_temp(R) then Obs.Observe('temp', 'noerr') else Obs.Observe('temp', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('temp', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Verify();
    end;
}

codeunit 97972 "GTF Text Var Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Seed()
    var
        R: Record "GTF Row";
    begin
        R.DeleteAll();
        Clear(R);
        R.Id := 1;
        R.Insert();
        Clear(R);
        R.Id := 2;
        Evaluate(R.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        R.Insert();
    end;

    local procedure Out(Filter: Text; N: Integer): Text
    begin
        exit('ok: ' + Filter + ' n=' + Format(N));
    end;

    local procedure Err(): Text
    begin
        exit('E: ' + GetLastErrorText() + ' | ' + GetLastErrorCode());
    end;

    [TryFunction]
    local procedure T_nullb_eq(var R: Record "GTF Row"; X: Text[100])
    begin
        R.SetFilter(G, '%1', X);
    end;

    [TryFunction]
    local procedure T_nullb_ne(var R: Record "GTF Row"; X: Text[100])
    begin
        R.SetFilter(G, '<>%1', X);
    end;

    [TryFunction]
    local procedure T_nullb_gt(var R: Record "GTF Row"; X: Text[100])
    begin
        R.SetFilter(G, '>%1', X);
    end;

    [TryFunction]
    local procedure T_nullb_range(var R: Record "GTF Row"; X: Text[100])
    begin
        R.SetRange(G, X);
    end;

    [TryFunction]
    local procedure T_nullb_frne(var R: Record "GTF Row"; X: Text[100])
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_nullb_frgt(var R: Record "GTF Row"; X: Text[100])
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_nullb_temp(var R: Record "GTF Row"; X: Text[100])
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '<>%1', X);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [Test]
    procedure nullb()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        X: Text[100];
    begin
        X := '{00000000-0000-0000-0000-000000000000}';
        Seed();
        Clear(R);
        if T_nullb_eq(R, X) then Obs.Observe('eq', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq', Err());
        ClearLastError();
        Clear(R);
        if T_nullb_ne(R, X) then Obs.Observe('ne', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne', Err());
        ClearLastError();
        Clear(R);
        if T_nullb_gt(R, X) then Obs.Observe('gt', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt', Err());
        ClearLastError();
        Clear(R);
        if T_nullb_range(R, X) then Obs.Observe('range', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range', Err());
        ClearLastError();
        if T_nullb_frne(R, X) then Obs.Observe('frne', 'noerr') else Obs.Observe('frne', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_nullb_frgt(R, X) then Obs.Observe('frgt', 'noerr') else Obs.Observe('frgt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'ok: {00000000-0000-0000-0000-000000000000} n=1');
        Obs.Expect('ne', 'ok: <>{00000000-0000-0000-0000-000000000000} n=1');
        Obs.Expect('gt', 'ok: >{00000000-0000-0000-0000-000000000000} n=1');
        Obs.Expect('range', 'ok: {00000000-0000-0000-0000-000000000000} n=1');
        Obs.Expect('frne', 'FR:<>{00000000-0000-0000-0000-000000000000} n=1|Dialog');
        Obs.Expect('frgt', 'FR:>{00000000-0000-0000-0000-000000000000} n=1|Dialog');
        Obs.Verify();
    end;

    [Test]
    procedure Temp_nullb()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        X: Text[100];
    begin
        X := '{00000000-0000-0000-0000-000000000000}';
        Seed();
        if T_nullb_temp(R, X) then Obs.Observe('temp', 'noerr') else Obs.Observe('temp', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('temp', 'TMP:<>{00000000-0000-0000-0000-000000000000} n=1|Dialog');
        Obs.Verify();
    end;

    [TryFunction]
    local procedure T_nulln_eq(var R: Record "GTF Row"; X: Text[100])
    begin
        R.SetFilter(G, '%1', X);
    end;

    [TryFunction]
    local procedure T_nulln_ne(var R: Record "GTF Row"; X: Text[100])
    begin
        R.SetFilter(G, '<>%1', X);
    end;

    [TryFunction]
    local procedure T_nulln_gt(var R: Record "GTF Row"; X: Text[100])
    begin
        R.SetFilter(G, '>%1', X);
    end;

    [TryFunction]
    local procedure T_nulln_range(var R: Record "GTF Row"; X: Text[100])
    begin
        R.SetRange(G, X);
    end;

    [TryFunction]
    local procedure T_nulln_frne(var R: Record "GTF Row"; X: Text[100])
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_nulln_frgt(var R: Record "GTF Row"; X: Text[100])
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_nulln_temp(var R: Record "GTF Row"; X: Text[100])
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '<>%1', X);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [Test]
    procedure nulln()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        X: Text[100];
    begin
        X := '00000000-0000-0000-0000-000000000000';
        Seed();
        Clear(R);
        if T_nulln_eq(R, X) then Obs.Observe('eq', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq', Err());
        ClearLastError();
        Clear(R);
        if T_nulln_ne(R, X) then Obs.Observe('ne', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne', Err());
        ClearLastError();
        Clear(R);
        if T_nulln_gt(R, X) then Obs.Observe('gt', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt', Err());
        ClearLastError();
        Clear(R);
        if T_nulln_range(R, X) then Obs.Observe('range', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range', Err());
        ClearLastError();
        if T_nulln_frne(R, X) then Obs.Observe('frne', 'noerr') else Obs.Observe('frne', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_nulln_frgt(R, X) then Obs.Observe('frgt', 'noerr') else Obs.Observe('frgt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'ok: {00000000-0000-0000-0000-000000000000} n=1');
        Obs.Expect('ne', 'ok: <>{00000000-0000-0000-0000-000000000000} n=1');
        Obs.Expect('gt', 'ok: >{00000000-0000-0000-0000-000000000000} n=1');
        Obs.Expect('range', 'ok: {00000000-0000-0000-0000-000000000000} n=1');
        Obs.Expect('frne', 'FR:<>{00000000-0000-0000-0000-000000000000} n=1|Dialog');
        Obs.Expect('frgt', 'FR:>{00000000-0000-0000-0000-000000000000} n=1|Dialog');
        Obs.Verify();
    end;

    [Test]
    procedure Temp_nulln()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        X: Text[100];
    begin
        X := '00000000-0000-0000-0000-000000000000';
        Seed();
        if T_nulln_temp(R, X) then Obs.Observe('temp', 'noerr') else Obs.Observe('temp', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('temp', 'TMP:<>{00000000-0000-0000-0000-000000000000} n=1|Dialog');
        Obs.Verify();
    end;

    [TryFunction]
    local procedure T_gb_eq(var R: Record "GTF Row"; X: Text[100])
    begin
        R.SetFilter(G, '%1', X);
    end;

    [TryFunction]
    local procedure T_gb_ne(var R: Record "GTF Row"; X: Text[100])
    begin
        R.SetFilter(G, '<>%1', X);
    end;

    [TryFunction]
    local procedure T_gb_gt(var R: Record "GTF Row"; X: Text[100])
    begin
        R.SetFilter(G, '>%1', X);
    end;

    [TryFunction]
    local procedure T_gb_range(var R: Record "GTF Row"; X: Text[100])
    begin
        R.SetRange(G, X);
    end;

    [TryFunction]
    local procedure T_gb_frne(var R: Record "GTF Row"; X: Text[100])
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_gb_frgt(var R: Record "GTF Row"; X: Text[100])
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_gb_temp(var R: Record "GTF Row"; X: Text[100])
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '<>%1', X);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [Test]
    procedure gb()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        X: Text[100];
    begin
        X := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        Seed();
        Clear(R);
        if T_gb_eq(R, X) then Obs.Observe('eq', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq', Err());
        ClearLastError();
        Clear(R);
        if T_gb_ne(R, X) then Obs.Observe('ne', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne', Err());
        ClearLastError();
        Clear(R);
        if T_gb_gt(R, X) then Obs.Observe('gt', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt', Err());
        ClearLastError();
        Clear(R);
        if T_gb_range(R, X) then Obs.Observe('range', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range', Err());
        ClearLastError();
        if T_gb_frne(R, X) then Obs.Observe('frne', 'noerr') else Obs.Observe('frne', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gb_frgt(R, X) then Obs.Observe('frgt', 'noerr') else Obs.Observe('frgt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('gt', 'ok: >{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0');
        Obs.Expect('range', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('frne', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Verify();
    end;

    [Test]
    procedure Temp_gb()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        X: Text[100];
    begin
        X := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        Seed();
        if T_gb_temp(R, X) then Obs.Observe('temp', 'noerr') else Obs.Observe('temp', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('temp', 'TMP:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Verify();
    end;

    [TryFunction]
    local procedure T_gn_eq(var R: Record "GTF Row"; X: Text[100])
    begin
        R.SetFilter(G, '%1', X);
    end;

    [TryFunction]
    local procedure T_gn_ne(var R: Record "GTF Row"; X: Text[100])
    begin
        R.SetFilter(G, '<>%1', X);
    end;

    [TryFunction]
    local procedure T_gn_gt(var R: Record "GTF Row"; X: Text[100])
    begin
        R.SetFilter(G, '>%1', X);
    end;

    [TryFunction]
    local procedure T_gn_range(var R: Record "GTF Row"; X: Text[100])
    begin
        R.SetRange(G, X);
    end;

    [TryFunction]
    local procedure T_gn_frne(var R: Record "GTF Row"; X: Text[100])
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_gn_frgt(var R: Record "GTF Row"; X: Text[100])
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_gn_temp(var R: Record "GTF Row"; X: Text[100])
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '<>%1', X);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [Test]
    procedure gn()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        X: Text[100];
    begin
        X := '1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9';
        Seed();
        Clear(R);
        if T_gn_eq(R, X) then Obs.Observe('eq', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq', Err());
        ClearLastError();
        Clear(R);
        if T_gn_ne(R, X) then Obs.Observe('ne', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne', Err());
        ClearLastError();
        Clear(R);
        if T_gn_gt(R, X) then Obs.Observe('gt', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt', Err());
        ClearLastError();
        Clear(R);
        if T_gn_range(R, X) then Obs.Observe('range', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range', Err());
        ClearLastError();
        if T_gn_frne(R, X) then Obs.Observe('frne', 'noerr') else Obs.Observe('frne', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gn_frgt(R, X) then Obs.Observe('frgt', 'noerr') else Obs.Observe('frgt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('gt', 'ok: >{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0');
        Obs.Expect('range', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('frne', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Verify();
    end;

    [Test]
    procedure Temp_gn()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        X: Text[100];
    begin
        X := '1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9';
        Seed();
        if T_gn_temp(R, X) then Obs.Observe('temp', 'noerr') else Obs.Observe('temp', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('temp', 'TMP:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Verify();
    end;

    [TryFunction]
    local procedure T_lowb_eq(var R: Record "GTF Row"; X: Text[100])
    begin
        R.SetFilter(G, '%1', X);
    end;

    [TryFunction]
    local procedure T_lowb_ne(var R: Record "GTF Row"; X: Text[100])
    begin
        R.SetFilter(G, '<>%1', X);
    end;

    [TryFunction]
    local procedure T_lowb_gt(var R: Record "GTF Row"; X: Text[100])
    begin
        R.SetFilter(G, '>%1', X);
    end;

    [TryFunction]
    local procedure T_lowb_range(var R: Record "GTF Row"; X: Text[100])
    begin
        R.SetRange(G, X);
    end;

    [TryFunction]
    local procedure T_lowb_frne(var R: Record "GTF Row"; X: Text[100])
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_lowb_frgt(var R: Record "GTF Row"; X: Text[100])
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_lowb_temp(var R: Record "GTF Row"; X: Text[100])
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '<>%1', X);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [Test]
    procedure lowb()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        X: Text[100];
    begin
        X := '{1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9}';
        Seed();
        Clear(R);
        if T_lowb_eq(R, X) then Obs.Observe('eq', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq', Err());
        ClearLastError();
        Clear(R);
        if T_lowb_ne(R, X) then Obs.Observe('ne', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne', Err());
        ClearLastError();
        Clear(R);
        if T_lowb_gt(R, X) then Obs.Observe('gt', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt', Err());
        ClearLastError();
        Clear(R);
        if T_lowb_range(R, X) then Obs.Observe('range', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range', Err());
        ClearLastError();
        if T_lowb_frne(R, X) then Obs.Observe('frne', 'noerr') else Obs.Observe('frne', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_lowb_frgt(R, X) then Obs.Observe('frgt', 'noerr') else Obs.Observe('frgt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('gt', 'ok: >{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0');
        Obs.Expect('range', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('frne', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Verify();
    end;

    [Test]
    procedure Temp_lowb()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        X: Text[100];
    begin
        X := '{1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9}';
        Seed();
        if T_lowb_temp(R, X) then Obs.Observe('temp', 'noerr') else Obs.Observe('temp', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('temp', 'TMP:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Verify();
    end;

    [TryFunction]
    local procedure T_lown_eq(var R: Record "GTF Row"; X: Text[100])
    begin
        R.SetFilter(G, '%1', X);
    end;

    [TryFunction]
    local procedure T_lown_ne(var R: Record "GTF Row"; X: Text[100])
    begin
        R.SetFilter(G, '<>%1', X);
    end;

    [TryFunction]
    local procedure T_lown_gt(var R: Record "GTF Row"; X: Text[100])
    begin
        R.SetFilter(G, '>%1', X);
    end;

    [TryFunction]
    local procedure T_lown_range(var R: Record "GTF Row"; X: Text[100])
    begin
        R.SetRange(G, X);
    end;

    [TryFunction]
    local procedure T_lown_frne(var R: Record "GTF Row"; X: Text[100])
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_lown_frgt(var R: Record "GTF Row"; X: Text[100])
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_lown_temp(var R: Record "GTF Row"; X: Text[100])
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '<>%1', X);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [Test]
    procedure lown()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        X: Text[100];
    begin
        X := '1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9';
        Seed();
        Clear(R);
        if T_lown_eq(R, X) then Obs.Observe('eq', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq', Err());
        ClearLastError();
        Clear(R);
        if T_lown_ne(R, X) then Obs.Observe('ne', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne', Err());
        ClearLastError();
        Clear(R);
        if T_lown_gt(R, X) then Obs.Observe('gt', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt', Err());
        ClearLastError();
        Clear(R);
        if T_lown_range(R, X) then Obs.Observe('range', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range', Err());
        ClearLastError();
        if T_lown_frne(R, X) then Obs.Observe('frne', 'noerr') else Obs.Observe('frne', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_lown_frgt(R, X) then Obs.Observe('frgt', 'noerr') else Obs.Observe('frgt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('gt', 'ok: >{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0');
        Obs.Expect('range', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('frne', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Verify();
    end;

    [Test]
    procedure Temp_lown()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        X: Text[100];
    begin
        X := '1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9';
        Seed();
        if T_lown_temp(R, X) then Obs.Observe('temp', 'noerr') else Obs.Observe('temp', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('temp', 'TMP:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Verify();
    end;

    [TryFunction]
    local procedure T_hex32_eq(var R: Record "GTF Row"; X: Text[100])
    begin
        R.SetFilter(G, '%1', X);
    end;

    [TryFunction]
    local procedure T_hex32_ne(var R: Record "GTF Row"; X: Text[100])
    begin
        R.SetFilter(G, '<>%1', X);
    end;

    [TryFunction]
    local procedure T_hex32_gt(var R: Record "GTF Row"; X: Text[100])
    begin
        R.SetFilter(G, '>%1', X);
    end;

    [TryFunction]
    local procedure T_hex32_range(var R: Record "GTF Row"; X: Text[100])
    begin
        R.SetRange(G, X);
    end;

    [TryFunction]
    local procedure T_hex32_frne(var R: Record "GTF Row"; X: Text[100])
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_hex32_frgt(var R: Record "GTF Row"; X: Text[100])
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_hex32_temp(var R: Record "GTF Row"; X: Text[100])
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '<>%1', X);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [Test]
    procedure hex32()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        X: Text[100];
    begin
        X := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        Seed();
        Clear(R);
        if T_hex32_eq(R, X) then Obs.Observe('eq', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq', Err());
        ClearLastError();
        Clear(R);
        if T_hex32_ne(R, X) then Obs.Observe('ne', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne', Err());
        ClearLastError();
        Clear(R);
        if T_hex32_gt(R, X) then Obs.Observe('gt', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt', Err());
        ClearLastError();
        Clear(R);
        if T_hex32_range(R, X) then Obs.Observe('range', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range', Err());
        ClearLastError();
        if T_hex32_frne(R, X) then Obs.Observe('frne', 'noerr') else Obs.Observe('frne', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_hex32_frgt(R, X) then Obs.Observe('frgt', 'noerr') else Obs.Observe('frgt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('gt', 'ok: >{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0');
        Obs.Expect('range', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('frne', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Verify();
    end;

    [Test]
    procedure Temp_hex32()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        X: Text[100];
    begin
        X := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        Seed();
        if T_hex32_temp(R, X) then Obs.Observe('temp', 'noerr') else Obs.Observe('temp', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('temp', 'TMP:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Verify();
    end;

    [TryFunction]
    local procedure T_empty_eq(var R: Record "GTF Row"; X: Text[100])
    begin
        R.SetFilter(G, '%1', X);
    end;

    [TryFunction]
    local procedure T_empty_ne(var R: Record "GTF Row"; X: Text[100])
    begin
        R.SetFilter(G, '<>%1', X);
    end;

    [TryFunction]
    local procedure T_empty_gt(var R: Record "GTF Row"; X: Text[100])
    begin
        R.SetFilter(G, '>%1', X);
    end;

    [TryFunction]
    local procedure T_empty_range(var R: Record "GTF Row"; X: Text[100])
    begin
        R.SetRange(G, X);
    end;

    [TryFunction]
    local procedure T_empty_frne(var R: Record "GTF Row"; X: Text[100])
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_empty_frgt(var R: Record "GTF Row"; X: Text[100])
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_empty_temp(var R: Record "GTF Row"; X: Text[100])
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '<>%1', X);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [Test]
    procedure empty()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        X: Text[100];
    begin
        X := '';
        Seed();
        Clear(R);
        if T_empty_eq(R, X) then Obs.Observe('eq', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq', Err());
        ClearLastError();
        Clear(R);
        if T_empty_ne(R, X) then Obs.Observe('ne', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne', Err());
        ClearLastError();
        Clear(R);
        if T_empty_gt(R, X) then Obs.Observe('gt', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt', Err());
        ClearLastError();
        Clear(R);
        if T_empty_range(R, X) then Obs.Observe('range', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range', Err());
        ClearLastError();
        if T_empty_frne(R, X) then Obs.Observe('frne', 'noerr') else Obs.Observe('frne', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_empty_frgt(R, X) then Obs.Observe('frgt', 'noerr') else Obs.Observe('frgt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('ne', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('gt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('range', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frne', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frgt', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Verify();
    end;

    [Test]
    procedure Temp_empty()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        X: Text[100];
    begin
        X := '';
        Seed();
        if T_empty_temp(R, X) then Obs.Observe('temp', 'noerr') else Obs.Observe('temp', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('temp', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Verify();
    end;

    [TryFunction]
    local procedure T_xy_eq(var R: Record "GTF Row"; X: Text[100])
    begin
        R.SetFilter(G, '%1', X);
    end;

    [TryFunction]
    local procedure T_xy_ne(var R: Record "GTF Row"; X: Text[100])
    begin
        R.SetFilter(G, '<>%1', X);
    end;

    [TryFunction]
    local procedure T_xy_gt(var R: Record "GTF Row"; X: Text[100])
    begin
        R.SetFilter(G, '>%1', X);
    end;

    [TryFunction]
    local procedure T_xy_range(var R: Record "GTF Row"; X: Text[100])
    begin
        R.SetRange(G, X);
    end;

    [TryFunction]
    local procedure T_xy_frne(var R: Record "GTF Row"; X: Text[100])
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_xy_frgt(var R: Record "GTF Row"; X: Text[100])
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_xy_temp(var R: Record "GTF Row"; X: Text[100])
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '<>%1', X);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [Test]
    procedure xy()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        X: Text[100];
    begin
        X := 'XY';
        Seed();
        Clear(R);
        if T_xy_eq(R, X) then Obs.Observe('eq', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq', Err());
        ClearLastError();
        Clear(R);
        if T_xy_ne(R, X) then Obs.Observe('ne', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne', Err());
        ClearLastError();
        Clear(R);
        if T_xy_gt(R, X) then Obs.Observe('gt', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt', Err());
        ClearLastError();
        Clear(R);
        if T_xy_range(R, X) then Obs.Observe('range', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range', Err());
        ClearLastError();
        if T_xy_frne(R, X) then Obs.Observe('frne', 'noerr') else Obs.Observe('frne', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_xy_frgt(R, X) then Obs.Observe('frgt', 'noerr') else Obs.Observe('frgt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('ne', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('gt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('range', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frne', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frgt', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Verify();
    end;

    [Test]
    procedure Temp_xy()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        X: Text[100];
    begin
        X := 'XY';
        Seed();
        if T_xy_temp(R, X) then Obs.Observe('temp', 'noerr') else Obs.Observe('temp', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('temp', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Verify();
    end;

    [TryFunction]
    local procedure T_abc_eq(var R: Record "GTF Row"; X: Text[100])
    begin
        R.SetFilter(G, '%1', X);
    end;

    [TryFunction]
    local procedure T_abc_ne(var R: Record "GTF Row"; X: Text[100])
    begin
        R.SetFilter(G, '<>%1', X);
    end;

    [TryFunction]
    local procedure T_abc_gt(var R: Record "GTF Row"; X: Text[100])
    begin
        R.SetFilter(G, '>%1', X);
    end;

    [TryFunction]
    local procedure T_abc_range(var R: Record "GTF Row"; X: Text[100])
    begin
        R.SetRange(G, X);
    end;

    [TryFunction]
    local procedure T_abc_frne(var R: Record "GTF Row"; X: Text[100])
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_abc_frgt(var R: Record "GTF Row"; X: Text[100])
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_abc_temp(var R: Record "GTF Row"; X: Text[100])
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '<>%1', X);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [Test]
    procedure abc()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        X: Text[100];
    begin
        X := 'ABC';
        Seed();
        Clear(R);
        if T_abc_eq(R, X) then Obs.Observe('eq', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq', Err());
        ClearLastError();
        Clear(R);
        if T_abc_ne(R, X) then Obs.Observe('ne', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne', Err());
        ClearLastError();
        Clear(R);
        if T_abc_gt(R, X) then Obs.Observe('gt', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt', Err());
        ClearLastError();
        Clear(R);
        if T_abc_range(R, X) then Obs.Observe('range', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range', Err());
        ClearLastError();
        if T_abc_frne(R, X) then Obs.Observe('frne', 'noerr') else Obs.Observe('frne', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_abc_frgt(R, X) then Obs.Observe('frgt', 'noerr') else Obs.Observe('frgt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('ne', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('gt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('range', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frne', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frgt', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Verify();
    end;

    [Test]
    procedure Temp_abc()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        X: Text[100];
    begin
        X := 'ABC';
        Seed();
        if T_abc_temp(R, X) then Obs.Observe('temp', 'noerr') else Obs.Observe('temp', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('temp', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Verify();
    end;

    [TryFunction]
    local procedure T_dig_eq(var R: Record "GTF Row"; X: Text[100])
    begin
        R.SetFilter(G, '%1', X);
    end;

    [TryFunction]
    local procedure T_dig_ne(var R: Record "GTF Row"; X: Text[100])
    begin
        R.SetFilter(G, '<>%1', X);
    end;

    [TryFunction]
    local procedure T_dig_gt(var R: Record "GTF Row"; X: Text[100])
    begin
        R.SetFilter(G, '>%1', X);
    end;

    [TryFunction]
    local procedure T_dig_range(var R: Record "GTF Row"; X: Text[100])
    begin
        R.SetRange(G, X);
    end;

    [TryFunction]
    local procedure T_dig_frne(var R: Record "GTF Row"; X: Text[100])
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_dig_frgt(var R: Record "GTF Row"; X: Text[100])
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_dig_temp(var R: Record "GTF Row"; X: Text[100])
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '<>%1', X);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [Test]
    procedure dig()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        X: Text[100];
    begin
        X := '123';
        Seed();
        Clear(R);
        if T_dig_eq(R, X) then Obs.Observe('eq', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq', Err());
        ClearLastError();
        Clear(R);
        if T_dig_ne(R, X) then Obs.Observe('ne', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne', Err());
        ClearLastError();
        Clear(R);
        if T_dig_gt(R, X) then Obs.Observe('gt', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt', Err());
        ClearLastError();
        Clear(R);
        if T_dig_range(R, X) then Obs.Observe('range', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range', Err());
        ClearLastError();
        if T_dig_frne(R, X) then Obs.Observe('frne', 'noerr') else Obs.Observe('frne', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_dig_frgt(R, X) then Obs.Observe('frgt', 'noerr') else Obs.Observe('frgt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('ne', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('gt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('range', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frne', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frgt', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Verify();
    end;

    [Test]
    procedure Temp_dig()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        X: Text[100];
    begin
        X := '123';
        Seed();
        if T_dig_temp(R, X) then Obs.Observe('temp', 'noerr') else Obs.Observe('temp', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('temp', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Verify();
    end;
}

codeunit 97973 "GTF Label Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        L_nullb: Label '{00000000-0000-0000-0000-000000000000}', Locked = true;
        L_nulln: Label '00000000-0000-0000-0000-000000000000', Locked = true;
        L_gb: Label '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}', Locked = true;
        L_gn: Label '1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9', Locked = true;
        L_lowb: Label '{1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9}', Locked = true;
        L_lown: Label '1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9', Locked = true;
        L_hex32: Label '1F2E3D4C5B6A49788695A4B3C2D1E0F9', Locked = true;
        L_empty: Label '', Locked = true;
        L_xy: Label 'XY', Locked = true;
        L_abc: Label 'ABC', Locked = true;
        L_dig: Label '123', Locked = true;

    local procedure Seed()
    var
        R: Record "GTF Row";
    begin
        R.DeleteAll();
        Clear(R);
        R.Id := 1;
        R.Insert();
        Clear(R);
        R.Id := 2;
        Evaluate(R.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        R.Insert();
    end;

    local procedure Out(Filter: Text; N: Integer): Text
    begin
        exit('ok: ' + Filter + ' n=' + Format(N));
    end;

    local procedure Err(): Text
    begin
        exit('E: ' + GetLastErrorText() + ' | ' + GetLastErrorCode());
    end;

    [TryFunction]
    local procedure T_nullb_eq(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '%1', L_nullb);
    end;

    [TryFunction]
    local procedure T_nullb_ne(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '<>%1', L_nullb);
    end;

    [TryFunction]
    local procedure T_nullb_gt(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '>%1', L_nullb);
    end;

    [TryFunction]
    local procedure T_nullb_range(var R: Record "GTF Row")
    begin
        R.SetRange(G, L_nullb);
    end;

    [TryFunction]
    local procedure T_nullb_frne(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', L_nullb);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_nullb_frgt(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', L_nullb);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_nullb_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '<>%1', L_nullb);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [Test]
    procedure nullb()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        Seed();
        Clear(R);
        if T_nullb_eq(R) then Obs.Observe('eq', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq', Err());
        ClearLastError();
        Clear(R);
        if T_nullb_ne(R) then Obs.Observe('ne', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne', Err());
        ClearLastError();
        Clear(R);
        if T_nullb_gt(R) then Obs.Observe('gt', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt', Err());
        ClearLastError();
        Clear(R);
        if T_nullb_range(R) then Obs.Observe('range', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range', Err());
        ClearLastError();
        if T_nullb_frne(R) then Obs.Observe('frne', 'noerr') else Obs.Observe('frne', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_nullb_frgt(R) then Obs.Observe('frgt', 'noerr') else Obs.Observe('frgt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'ok: {00000000-0000-0000-0000-000000000000} n=1');
        Obs.Expect('ne', 'ok: <>{00000000-0000-0000-0000-000000000000} n=1');
        Obs.Expect('gt', 'ok: >{00000000-0000-0000-0000-000000000000} n=1');
        Obs.Expect('range', 'ok: {00000000-0000-0000-0000-000000000000} n=1');
        Obs.Expect('frne', 'FR:<>{00000000-0000-0000-0000-000000000000} n=1|Dialog');
        Obs.Expect('frgt', 'FR:>{00000000-0000-0000-0000-000000000000} n=1|Dialog');
        Obs.Verify();
    end;

    [Test]
    procedure Temp_nullb()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        Seed();
        if T_nullb_temp(R) then Obs.Observe('temp', 'noerr') else Obs.Observe('temp', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('temp', 'TMP:<>{00000000-0000-0000-0000-000000000000} n=1|Dialog');
        Obs.Verify();
    end;

    [TryFunction]
    local procedure T_nulln_eq(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '%1', L_nulln);
    end;

    [TryFunction]
    local procedure T_nulln_ne(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '<>%1', L_nulln);
    end;

    [TryFunction]
    local procedure T_nulln_gt(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '>%1', L_nulln);
    end;

    [TryFunction]
    local procedure T_nulln_range(var R: Record "GTF Row")
    begin
        R.SetRange(G, L_nulln);
    end;

    [TryFunction]
    local procedure T_nulln_frne(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', L_nulln);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_nulln_frgt(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', L_nulln);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_nulln_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '<>%1', L_nulln);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [Test]
    procedure nulln()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        Seed();
        Clear(R);
        if T_nulln_eq(R) then Obs.Observe('eq', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq', Err());
        ClearLastError();
        Clear(R);
        if T_nulln_ne(R) then Obs.Observe('ne', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne', Err());
        ClearLastError();
        Clear(R);
        if T_nulln_gt(R) then Obs.Observe('gt', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt', Err());
        ClearLastError();
        Clear(R);
        if T_nulln_range(R) then Obs.Observe('range', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range', Err());
        ClearLastError();
        if T_nulln_frne(R) then Obs.Observe('frne', 'noerr') else Obs.Observe('frne', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_nulln_frgt(R) then Obs.Observe('frgt', 'noerr') else Obs.Observe('frgt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'ok: {00000000-0000-0000-0000-000000000000} n=1');
        Obs.Expect('ne', 'ok: <>{00000000-0000-0000-0000-000000000000} n=1');
        Obs.Expect('gt', 'ok: >{00000000-0000-0000-0000-000000000000} n=1');
        Obs.Expect('range', 'ok: {00000000-0000-0000-0000-000000000000} n=1');
        Obs.Expect('frne', 'FR:<>{00000000-0000-0000-0000-000000000000} n=1|Dialog');
        Obs.Expect('frgt', 'FR:>{00000000-0000-0000-0000-000000000000} n=1|Dialog');
        Obs.Verify();
    end;

    [Test]
    procedure Temp_nulln()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        Seed();
        if T_nulln_temp(R) then Obs.Observe('temp', 'noerr') else Obs.Observe('temp', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('temp', 'TMP:<>{00000000-0000-0000-0000-000000000000} n=1|Dialog');
        Obs.Verify();
    end;

    [TryFunction]
    local procedure T_gb_eq(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '%1', L_gb);
    end;

    [TryFunction]
    local procedure T_gb_ne(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '<>%1', L_gb);
    end;

    [TryFunction]
    local procedure T_gb_gt(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '>%1', L_gb);
    end;

    [TryFunction]
    local procedure T_gb_range(var R: Record "GTF Row")
    begin
        R.SetRange(G, L_gb);
    end;

    [TryFunction]
    local procedure T_gb_frne(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', L_gb);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_gb_frgt(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', L_gb);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_gb_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '<>%1', L_gb);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [Test]
    procedure gb()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        Seed();
        Clear(R);
        if T_gb_eq(R) then Obs.Observe('eq', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq', Err());
        ClearLastError();
        Clear(R);
        if T_gb_ne(R) then Obs.Observe('ne', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne', Err());
        ClearLastError();
        Clear(R);
        if T_gb_gt(R) then Obs.Observe('gt', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt', Err());
        ClearLastError();
        Clear(R);
        if T_gb_range(R) then Obs.Observe('range', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range', Err());
        ClearLastError();
        if T_gb_frne(R) then Obs.Observe('frne', 'noerr') else Obs.Observe('frne', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gb_frgt(R) then Obs.Observe('frgt', 'noerr') else Obs.Observe('frgt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('gt', 'ok: >{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0');
        Obs.Expect('range', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('frne', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Verify();
    end;

    [Test]
    procedure Temp_gb()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        Seed();
        if T_gb_temp(R) then Obs.Observe('temp', 'noerr') else Obs.Observe('temp', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('temp', 'TMP:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Verify();
    end;

    [TryFunction]
    local procedure T_gn_eq(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '%1', L_gn);
    end;

    [TryFunction]
    local procedure T_gn_ne(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '<>%1', L_gn);
    end;

    [TryFunction]
    local procedure T_gn_gt(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '>%1', L_gn);
    end;

    [TryFunction]
    local procedure T_gn_range(var R: Record "GTF Row")
    begin
        R.SetRange(G, L_gn);
    end;

    [TryFunction]
    local procedure T_gn_frne(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', L_gn);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_gn_frgt(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', L_gn);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_gn_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '<>%1', L_gn);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [Test]
    procedure gn()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        Seed();
        Clear(R);
        if T_gn_eq(R) then Obs.Observe('eq', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq', Err());
        ClearLastError();
        Clear(R);
        if T_gn_ne(R) then Obs.Observe('ne', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne', Err());
        ClearLastError();
        Clear(R);
        if T_gn_gt(R) then Obs.Observe('gt', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt', Err());
        ClearLastError();
        Clear(R);
        if T_gn_range(R) then Obs.Observe('range', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range', Err());
        ClearLastError();
        if T_gn_frne(R) then Obs.Observe('frne', 'noerr') else Obs.Observe('frne', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gn_frgt(R) then Obs.Observe('frgt', 'noerr') else Obs.Observe('frgt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('gt', 'ok: >{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0');
        Obs.Expect('range', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('frne', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Verify();
    end;

    [Test]
    procedure Temp_gn()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        Seed();
        if T_gn_temp(R) then Obs.Observe('temp', 'noerr') else Obs.Observe('temp', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('temp', 'TMP:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Verify();
    end;

    [TryFunction]
    local procedure T_lowb_eq(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '%1', L_lowb);
    end;

    [TryFunction]
    local procedure T_lowb_ne(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '<>%1', L_lowb);
    end;

    [TryFunction]
    local procedure T_lowb_gt(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '>%1', L_lowb);
    end;

    [TryFunction]
    local procedure T_lowb_range(var R: Record "GTF Row")
    begin
        R.SetRange(G, L_lowb);
    end;

    [TryFunction]
    local procedure T_lowb_frne(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', L_lowb);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_lowb_frgt(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', L_lowb);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_lowb_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '<>%1', L_lowb);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [Test]
    procedure lowb()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        Seed();
        Clear(R);
        if T_lowb_eq(R) then Obs.Observe('eq', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq', Err());
        ClearLastError();
        Clear(R);
        if T_lowb_ne(R) then Obs.Observe('ne', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne', Err());
        ClearLastError();
        Clear(R);
        if T_lowb_gt(R) then Obs.Observe('gt', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt', Err());
        ClearLastError();
        Clear(R);
        if T_lowb_range(R) then Obs.Observe('range', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range', Err());
        ClearLastError();
        if T_lowb_frne(R) then Obs.Observe('frne', 'noerr') else Obs.Observe('frne', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_lowb_frgt(R) then Obs.Observe('frgt', 'noerr') else Obs.Observe('frgt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('gt', 'ok: >{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0');
        Obs.Expect('range', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('frne', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Verify();
    end;

    [Test]
    procedure Temp_lowb()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        Seed();
        if T_lowb_temp(R) then Obs.Observe('temp', 'noerr') else Obs.Observe('temp', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('temp', 'TMP:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Verify();
    end;

    [TryFunction]
    local procedure T_lown_eq(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '%1', L_lown);
    end;

    [TryFunction]
    local procedure T_lown_ne(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '<>%1', L_lown);
    end;

    [TryFunction]
    local procedure T_lown_gt(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '>%1', L_lown);
    end;

    [TryFunction]
    local procedure T_lown_range(var R: Record "GTF Row")
    begin
        R.SetRange(G, L_lown);
    end;

    [TryFunction]
    local procedure T_lown_frne(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', L_lown);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_lown_frgt(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', L_lown);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_lown_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '<>%1', L_lown);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [Test]
    procedure lown()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        Seed();
        Clear(R);
        if T_lown_eq(R) then Obs.Observe('eq', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq', Err());
        ClearLastError();
        Clear(R);
        if T_lown_ne(R) then Obs.Observe('ne', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne', Err());
        ClearLastError();
        Clear(R);
        if T_lown_gt(R) then Obs.Observe('gt', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt', Err());
        ClearLastError();
        Clear(R);
        if T_lown_range(R) then Obs.Observe('range', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range', Err());
        ClearLastError();
        if T_lown_frne(R) then Obs.Observe('frne', 'noerr') else Obs.Observe('frne', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_lown_frgt(R) then Obs.Observe('frgt', 'noerr') else Obs.Observe('frgt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('gt', 'ok: >{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0');
        Obs.Expect('range', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('frne', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Verify();
    end;

    [Test]
    procedure Temp_lown()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        Seed();
        if T_lown_temp(R) then Obs.Observe('temp', 'noerr') else Obs.Observe('temp', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('temp', 'TMP:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Verify();
    end;

    [TryFunction]
    local procedure T_hex32_eq(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '%1', L_hex32);
    end;

    [TryFunction]
    local procedure T_hex32_ne(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '<>%1', L_hex32);
    end;

    [TryFunction]
    local procedure T_hex32_gt(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '>%1', L_hex32);
    end;

    [TryFunction]
    local procedure T_hex32_range(var R: Record "GTF Row")
    begin
        R.SetRange(G, L_hex32);
    end;

    [TryFunction]
    local procedure T_hex32_frne(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', L_hex32);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_hex32_frgt(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', L_hex32);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_hex32_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '<>%1', L_hex32);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [Test]
    procedure hex32()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        Seed();
        Clear(R);
        if T_hex32_eq(R) then Obs.Observe('eq', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq', Err());
        ClearLastError();
        Clear(R);
        if T_hex32_ne(R) then Obs.Observe('ne', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne', Err());
        ClearLastError();
        Clear(R);
        if T_hex32_gt(R) then Obs.Observe('gt', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt', Err());
        ClearLastError();
        Clear(R);
        if T_hex32_range(R) then Obs.Observe('range', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range', Err());
        ClearLastError();
        if T_hex32_frne(R) then Obs.Observe('frne', 'noerr') else Obs.Observe('frne', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_hex32_frgt(R) then Obs.Observe('frgt', 'noerr') else Obs.Observe('frgt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('gt', 'ok: >{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0');
        Obs.Expect('range', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('frne', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Verify();
    end;

    [Test]
    procedure Temp_hex32()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        Seed();
        if T_hex32_temp(R) then Obs.Observe('temp', 'noerr') else Obs.Observe('temp', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('temp', 'TMP:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Verify();
    end;

    [TryFunction]
    local procedure T_empty_eq(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '%1', L_empty);
    end;

    [TryFunction]
    local procedure T_empty_ne(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '<>%1', L_empty);
    end;

    [TryFunction]
    local procedure T_empty_gt(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '>%1', L_empty);
    end;

    [TryFunction]
    local procedure T_empty_range(var R: Record "GTF Row")
    begin
        R.SetRange(G, L_empty);
    end;

    [TryFunction]
    local procedure T_empty_frne(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', L_empty);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_empty_frgt(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', L_empty);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_empty_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '<>%1', L_empty);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [Test]
    procedure empty()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        Seed();
        Clear(R);
        if T_empty_eq(R) then Obs.Observe('eq', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq', Err());
        ClearLastError();
        Clear(R);
        if T_empty_ne(R) then Obs.Observe('ne', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne', Err());
        ClearLastError();
        Clear(R);
        if T_empty_gt(R) then Obs.Observe('gt', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt', Err());
        ClearLastError();
        Clear(R);
        if T_empty_range(R) then Obs.Observe('range', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range', Err());
        ClearLastError();
        if T_empty_frne(R) then Obs.Observe('frne', 'noerr') else Obs.Observe('frne', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_empty_frgt(R) then Obs.Observe('frgt', 'noerr') else Obs.Observe('frgt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('ne', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('gt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('range', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frne', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frgt', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Verify();
    end;

    [Test]
    procedure Temp_empty()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        Seed();
        if T_empty_temp(R) then Obs.Observe('temp', 'noerr') else Obs.Observe('temp', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('temp', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Verify();
    end;

    [TryFunction]
    local procedure T_xy_eq(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '%1', L_xy);
    end;

    [TryFunction]
    local procedure T_xy_ne(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '<>%1', L_xy);
    end;

    [TryFunction]
    local procedure T_xy_gt(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '>%1', L_xy);
    end;

    [TryFunction]
    local procedure T_xy_range(var R: Record "GTF Row")
    begin
        R.SetRange(G, L_xy);
    end;

    [TryFunction]
    local procedure T_xy_frne(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', L_xy);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_xy_frgt(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', L_xy);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_xy_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '<>%1', L_xy);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [Test]
    procedure xy()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        Seed();
        Clear(R);
        if T_xy_eq(R) then Obs.Observe('eq', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq', Err());
        ClearLastError();
        Clear(R);
        if T_xy_ne(R) then Obs.Observe('ne', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne', Err());
        ClearLastError();
        Clear(R);
        if T_xy_gt(R) then Obs.Observe('gt', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt', Err());
        ClearLastError();
        Clear(R);
        if T_xy_range(R) then Obs.Observe('range', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range', Err());
        ClearLastError();
        if T_xy_frne(R) then Obs.Observe('frne', 'noerr') else Obs.Observe('frne', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_xy_frgt(R) then Obs.Observe('frgt', 'noerr') else Obs.Observe('frgt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('ne', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('gt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('range', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frne', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frgt', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Verify();
    end;

    [Test]
    procedure Temp_xy()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        Seed();
        if T_xy_temp(R) then Obs.Observe('temp', 'noerr') else Obs.Observe('temp', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('temp', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Verify();
    end;

    [TryFunction]
    local procedure T_abc_eq(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '%1', L_abc);
    end;

    [TryFunction]
    local procedure T_abc_ne(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '<>%1', L_abc);
    end;

    [TryFunction]
    local procedure T_abc_gt(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '>%1', L_abc);
    end;

    [TryFunction]
    local procedure T_abc_range(var R: Record "GTF Row")
    begin
        R.SetRange(G, L_abc);
    end;

    [TryFunction]
    local procedure T_abc_frne(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', L_abc);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_abc_frgt(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', L_abc);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_abc_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '<>%1', L_abc);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [Test]
    procedure abc()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        Seed();
        Clear(R);
        if T_abc_eq(R) then Obs.Observe('eq', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq', Err());
        ClearLastError();
        Clear(R);
        if T_abc_ne(R) then Obs.Observe('ne', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne', Err());
        ClearLastError();
        Clear(R);
        if T_abc_gt(R) then Obs.Observe('gt', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt', Err());
        ClearLastError();
        Clear(R);
        if T_abc_range(R) then Obs.Observe('range', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range', Err());
        ClearLastError();
        if T_abc_frne(R) then Obs.Observe('frne', 'noerr') else Obs.Observe('frne', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_abc_frgt(R) then Obs.Observe('frgt', 'noerr') else Obs.Observe('frgt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('ne', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('gt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('range', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frne', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frgt', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Verify();
    end;

    [Test]
    procedure Temp_abc()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        Seed();
        if T_abc_temp(R) then Obs.Observe('temp', 'noerr') else Obs.Observe('temp', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('temp', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Verify();
    end;

    [TryFunction]
    local procedure T_dig_eq(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '%1', L_dig);
    end;

    [TryFunction]
    local procedure T_dig_ne(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '<>%1', L_dig);
    end;

    [TryFunction]
    local procedure T_dig_gt(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '>%1', L_dig);
    end;

    [TryFunction]
    local procedure T_dig_range(var R: Record "GTF Row")
    begin
        R.SetRange(G, L_dig);
    end;

    [TryFunction]
    local procedure T_dig_frne(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', L_dig);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_dig_frgt(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', L_dig);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_dig_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '<>%1', L_dig);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [Test]
    procedure dig()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        Seed();
        Clear(R);
        if T_dig_eq(R) then Obs.Observe('eq', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq', Err());
        ClearLastError();
        Clear(R);
        if T_dig_ne(R) then Obs.Observe('ne', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne', Err());
        ClearLastError();
        Clear(R);
        if T_dig_gt(R) then Obs.Observe('gt', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt', Err());
        ClearLastError();
        Clear(R);
        if T_dig_range(R) then Obs.Observe('range', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range', Err());
        ClearLastError();
        if T_dig_frne(R) then Obs.Observe('frne', 'noerr') else Obs.Observe('frne', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_dig_frgt(R) then Obs.Observe('frgt', 'noerr') else Obs.Observe('frgt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('ne', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('gt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('range', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frne', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frgt', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Verify();
    end;

    [Test]
    procedure Temp_dig()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        Seed();
        if T_dig_temp(R) then Obs.Observe('temp', 'noerr') else Obs.Observe('temp', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('temp', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Verify();
    end;
}

codeunit 97974 "GTF Code Var Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Seed()
    var
        R: Record "GTF Row";
    begin
        R.DeleteAll();
        Clear(R);
        R.Id := 1;
        R.Insert();
        Clear(R);
        R.Id := 2;
        Evaluate(R.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        R.Insert();
    end;

    local procedure Out(Filter: Text; N: Integer): Text
    begin
        exit('ok: ' + Filter + ' n=' + Format(N));
    end;

    local procedure Err(): Text
    begin
        exit('E: ' + GetLastErrorText() + ' | ' + GetLastErrorCode());
    end;

    [TryFunction]
    local procedure T_nullb_eq(var R: Record "GTF Row"; X: Code[50])
    begin
        R.SetFilter(G, '%1', X);
    end;

    [TryFunction]
    local procedure T_nullb_ne(var R: Record "GTF Row"; X: Code[50])
    begin
        R.SetFilter(G, '<>%1', X);
    end;

    [TryFunction]
    local procedure T_nullb_gt(var R: Record "GTF Row"; X: Code[50])
    begin
        R.SetFilter(G, '>%1', X);
    end;

    [TryFunction]
    local procedure T_nullb_range(var R: Record "GTF Row"; X: Code[50])
    begin
        R.SetRange(G, X);
    end;

    [TryFunction]
    local procedure T_nullb_frne(var R: Record "GTF Row"; X: Code[50])
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_nullb_frgt(var R: Record "GTF Row"; X: Code[50])
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_nullb_temp(var R: Record "GTF Row"; X: Code[50])
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '<>%1', X);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [Test]
    procedure nullb()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        X: Code[50];
    begin
        X := '{00000000-0000-0000-0000-000000000000}';
        Seed();
        Clear(R);
        if T_nullb_eq(R, X) then Obs.Observe('eq', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq', Err());
        ClearLastError();
        Clear(R);
        if T_nullb_ne(R, X) then Obs.Observe('ne', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne', Err());
        ClearLastError();
        Clear(R);
        if T_nullb_gt(R, X) then Obs.Observe('gt', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt', Err());
        ClearLastError();
        Clear(R);
        if T_nullb_range(R, X) then Obs.Observe('range', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range', Err());
        ClearLastError();
        if T_nullb_frne(R, X) then Obs.Observe('frne', 'noerr') else Obs.Observe('frne', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_nullb_frgt(R, X) then Obs.Observe('frgt', 'noerr') else Obs.Observe('frgt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'ok: {00000000-0000-0000-0000-000000000000} n=1');
        Obs.Expect('ne', 'ok: <>{00000000-0000-0000-0000-000000000000} n=1');
        Obs.Expect('gt', 'ok: >{00000000-0000-0000-0000-000000000000} n=1');
        Obs.Expect('range', 'ok: {00000000-0000-0000-0000-000000000000} n=1');
        Obs.Expect('frne', 'FR:<>{00000000-0000-0000-0000-000000000000} n=1|Dialog');
        Obs.Expect('frgt', 'FR:>{00000000-0000-0000-0000-000000000000} n=1|Dialog');
        Obs.Verify();
    end;

    [Test]
    procedure Temp_nullb()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        X: Code[50];
    begin
        X := '{00000000-0000-0000-0000-000000000000}';
        Seed();
        if T_nullb_temp(R, X) then Obs.Observe('temp', 'noerr') else Obs.Observe('temp', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('temp', 'TMP:<>{00000000-0000-0000-0000-000000000000} n=1|Dialog');
        Obs.Verify();
    end;

    [TryFunction]
    local procedure T_nulln_eq(var R: Record "GTF Row"; X: Code[50])
    begin
        R.SetFilter(G, '%1', X);
    end;

    [TryFunction]
    local procedure T_nulln_ne(var R: Record "GTF Row"; X: Code[50])
    begin
        R.SetFilter(G, '<>%1', X);
    end;

    [TryFunction]
    local procedure T_nulln_gt(var R: Record "GTF Row"; X: Code[50])
    begin
        R.SetFilter(G, '>%1', X);
    end;

    [TryFunction]
    local procedure T_nulln_range(var R: Record "GTF Row"; X: Code[50])
    begin
        R.SetRange(G, X);
    end;

    [TryFunction]
    local procedure T_nulln_frne(var R: Record "GTF Row"; X: Code[50])
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_nulln_frgt(var R: Record "GTF Row"; X: Code[50])
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_nulln_temp(var R: Record "GTF Row"; X: Code[50])
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '<>%1', X);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [Test]
    procedure nulln()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        X: Code[50];
    begin
        X := '00000000-0000-0000-0000-000000000000';
        Seed();
        Clear(R);
        if T_nulln_eq(R, X) then Obs.Observe('eq', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq', Err());
        ClearLastError();
        Clear(R);
        if T_nulln_ne(R, X) then Obs.Observe('ne', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne', Err());
        ClearLastError();
        Clear(R);
        if T_nulln_gt(R, X) then Obs.Observe('gt', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt', Err());
        ClearLastError();
        Clear(R);
        if T_nulln_range(R, X) then Obs.Observe('range', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range', Err());
        ClearLastError();
        if T_nulln_frne(R, X) then Obs.Observe('frne', 'noerr') else Obs.Observe('frne', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_nulln_frgt(R, X) then Obs.Observe('frgt', 'noerr') else Obs.Observe('frgt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'ok: {00000000-0000-0000-0000-000000000000} n=1');
        Obs.Expect('ne', 'ok: <>{00000000-0000-0000-0000-000000000000} n=1');
        Obs.Expect('gt', 'ok: >{00000000-0000-0000-0000-000000000000} n=1');
        Obs.Expect('range', 'ok: {00000000-0000-0000-0000-000000000000} n=1');
        Obs.Expect('frne', 'FR:<>{00000000-0000-0000-0000-000000000000} n=1|Dialog');
        Obs.Expect('frgt', 'FR:>{00000000-0000-0000-0000-000000000000} n=1|Dialog');
        Obs.Verify();
    end;

    [Test]
    procedure Temp_nulln()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        X: Code[50];
    begin
        X := '00000000-0000-0000-0000-000000000000';
        Seed();
        if T_nulln_temp(R, X) then Obs.Observe('temp', 'noerr') else Obs.Observe('temp', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('temp', 'TMP:<>{00000000-0000-0000-0000-000000000000} n=1|Dialog');
        Obs.Verify();
    end;

    [TryFunction]
    local procedure T_gb_eq(var R: Record "GTF Row"; X: Code[50])
    begin
        R.SetFilter(G, '%1', X);
    end;

    [TryFunction]
    local procedure T_gb_ne(var R: Record "GTF Row"; X: Code[50])
    begin
        R.SetFilter(G, '<>%1', X);
    end;

    [TryFunction]
    local procedure T_gb_gt(var R: Record "GTF Row"; X: Code[50])
    begin
        R.SetFilter(G, '>%1', X);
    end;

    [TryFunction]
    local procedure T_gb_range(var R: Record "GTF Row"; X: Code[50])
    begin
        R.SetRange(G, X);
    end;

    [TryFunction]
    local procedure T_gb_frne(var R: Record "GTF Row"; X: Code[50])
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_gb_frgt(var R: Record "GTF Row"; X: Code[50])
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_gb_temp(var R: Record "GTF Row"; X: Code[50])
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '<>%1', X);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [Test]
    procedure gb()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        X: Code[50];
    begin
        X := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        Seed();
        Clear(R);
        if T_gb_eq(R, X) then Obs.Observe('eq', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq', Err());
        ClearLastError();
        Clear(R);
        if T_gb_ne(R, X) then Obs.Observe('ne', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne', Err());
        ClearLastError();
        Clear(R);
        if T_gb_gt(R, X) then Obs.Observe('gt', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt', Err());
        ClearLastError();
        Clear(R);
        if T_gb_range(R, X) then Obs.Observe('range', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range', Err());
        ClearLastError();
        if T_gb_frne(R, X) then Obs.Observe('frne', 'noerr') else Obs.Observe('frne', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gb_frgt(R, X) then Obs.Observe('frgt', 'noerr') else Obs.Observe('frgt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('gt', 'ok: >{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0');
        Obs.Expect('range', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('frne', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Verify();
    end;

    [Test]
    procedure Temp_gb()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        X: Code[50];
    begin
        X := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        Seed();
        if T_gb_temp(R, X) then Obs.Observe('temp', 'noerr') else Obs.Observe('temp', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('temp', 'TMP:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Verify();
    end;

    [TryFunction]
    local procedure T_gn_eq(var R: Record "GTF Row"; X: Code[50])
    begin
        R.SetFilter(G, '%1', X);
    end;

    [TryFunction]
    local procedure T_gn_ne(var R: Record "GTF Row"; X: Code[50])
    begin
        R.SetFilter(G, '<>%1', X);
    end;

    [TryFunction]
    local procedure T_gn_gt(var R: Record "GTF Row"; X: Code[50])
    begin
        R.SetFilter(G, '>%1', X);
    end;

    [TryFunction]
    local procedure T_gn_range(var R: Record "GTF Row"; X: Code[50])
    begin
        R.SetRange(G, X);
    end;

    [TryFunction]
    local procedure T_gn_frne(var R: Record "GTF Row"; X: Code[50])
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_gn_frgt(var R: Record "GTF Row"; X: Code[50])
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_gn_temp(var R: Record "GTF Row"; X: Code[50])
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '<>%1', X);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [Test]
    procedure gn()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        X: Code[50];
    begin
        X := '1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9';
        Seed();
        Clear(R);
        if T_gn_eq(R, X) then Obs.Observe('eq', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq', Err());
        ClearLastError();
        Clear(R);
        if T_gn_ne(R, X) then Obs.Observe('ne', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne', Err());
        ClearLastError();
        Clear(R);
        if T_gn_gt(R, X) then Obs.Observe('gt', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt', Err());
        ClearLastError();
        Clear(R);
        if T_gn_range(R, X) then Obs.Observe('range', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range', Err());
        ClearLastError();
        if T_gn_frne(R, X) then Obs.Observe('frne', 'noerr') else Obs.Observe('frne', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gn_frgt(R, X) then Obs.Observe('frgt', 'noerr') else Obs.Observe('frgt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('gt', 'ok: >{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0');
        Obs.Expect('range', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('frne', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Verify();
    end;

    [Test]
    procedure Temp_gn()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        X: Code[50];
    begin
        X := '1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9';
        Seed();
        if T_gn_temp(R, X) then Obs.Observe('temp', 'noerr') else Obs.Observe('temp', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('temp', 'TMP:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Verify();
    end;

    [TryFunction]
    local procedure T_lowb_eq(var R: Record "GTF Row"; X: Code[50])
    begin
        R.SetFilter(G, '%1', X);
    end;

    [TryFunction]
    local procedure T_lowb_ne(var R: Record "GTF Row"; X: Code[50])
    begin
        R.SetFilter(G, '<>%1', X);
    end;

    [TryFunction]
    local procedure T_lowb_gt(var R: Record "GTF Row"; X: Code[50])
    begin
        R.SetFilter(G, '>%1', X);
    end;

    [TryFunction]
    local procedure T_lowb_range(var R: Record "GTF Row"; X: Code[50])
    begin
        R.SetRange(G, X);
    end;

    [TryFunction]
    local procedure T_lowb_frne(var R: Record "GTF Row"; X: Code[50])
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_lowb_frgt(var R: Record "GTF Row"; X: Code[50])
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_lowb_temp(var R: Record "GTF Row"; X: Code[50])
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '<>%1', X);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [Test]
    procedure lowb()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        X: Code[50];
    begin
        X := '{1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9}';
        Seed();
        Clear(R);
        if T_lowb_eq(R, X) then Obs.Observe('eq', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq', Err());
        ClearLastError();
        Clear(R);
        if T_lowb_ne(R, X) then Obs.Observe('ne', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne', Err());
        ClearLastError();
        Clear(R);
        if T_lowb_gt(R, X) then Obs.Observe('gt', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt', Err());
        ClearLastError();
        Clear(R);
        if T_lowb_range(R, X) then Obs.Observe('range', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range', Err());
        ClearLastError();
        if T_lowb_frne(R, X) then Obs.Observe('frne', 'noerr') else Obs.Observe('frne', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_lowb_frgt(R, X) then Obs.Observe('frgt', 'noerr') else Obs.Observe('frgt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('gt', 'ok: >{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0');
        Obs.Expect('range', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('frne', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Verify();
    end;

    [Test]
    procedure Temp_lowb()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        X: Code[50];
    begin
        X := '{1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9}';
        Seed();
        if T_lowb_temp(R, X) then Obs.Observe('temp', 'noerr') else Obs.Observe('temp', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('temp', 'TMP:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Verify();
    end;

    [TryFunction]
    local procedure T_lown_eq(var R: Record "GTF Row"; X: Code[50])
    begin
        R.SetFilter(G, '%1', X);
    end;

    [TryFunction]
    local procedure T_lown_ne(var R: Record "GTF Row"; X: Code[50])
    begin
        R.SetFilter(G, '<>%1', X);
    end;

    [TryFunction]
    local procedure T_lown_gt(var R: Record "GTF Row"; X: Code[50])
    begin
        R.SetFilter(G, '>%1', X);
    end;

    [TryFunction]
    local procedure T_lown_range(var R: Record "GTF Row"; X: Code[50])
    begin
        R.SetRange(G, X);
    end;

    [TryFunction]
    local procedure T_lown_frne(var R: Record "GTF Row"; X: Code[50])
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_lown_frgt(var R: Record "GTF Row"; X: Code[50])
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_lown_temp(var R: Record "GTF Row"; X: Code[50])
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '<>%1', X);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [Test]
    procedure lown()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        X: Code[50];
    begin
        X := '1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9';
        Seed();
        Clear(R);
        if T_lown_eq(R, X) then Obs.Observe('eq', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq', Err());
        ClearLastError();
        Clear(R);
        if T_lown_ne(R, X) then Obs.Observe('ne', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne', Err());
        ClearLastError();
        Clear(R);
        if T_lown_gt(R, X) then Obs.Observe('gt', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt', Err());
        ClearLastError();
        Clear(R);
        if T_lown_range(R, X) then Obs.Observe('range', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range', Err());
        ClearLastError();
        if T_lown_frne(R, X) then Obs.Observe('frne', 'noerr') else Obs.Observe('frne', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_lown_frgt(R, X) then Obs.Observe('frgt', 'noerr') else Obs.Observe('frgt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('gt', 'ok: >{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0');
        Obs.Expect('range', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('frne', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Verify();
    end;

    [Test]
    procedure Temp_lown()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        X: Code[50];
    begin
        X := '1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9';
        Seed();
        if T_lown_temp(R, X) then Obs.Observe('temp', 'noerr') else Obs.Observe('temp', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('temp', 'TMP:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Verify();
    end;

    [TryFunction]
    local procedure T_hex32_eq(var R: Record "GTF Row"; X: Code[50])
    begin
        R.SetFilter(G, '%1', X);
    end;

    [TryFunction]
    local procedure T_hex32_ne(var R: Record "GTF Row"; X: Code[50])
    begin
        R.SetFilter(G, '<>%1', X);
    end;

    [TryFunction]
    local procedure T_hex32_gt(var R: Record "GTF Row"; X: Code[50])
    begin
        R.SetFilter(G, '>%1', X);
    end;

    [TryFunction]
    local procedure T_hex32_range(var R: Record "GTF Row"; X: Code[50])
    begin
        R.SetRange(G, X);
    end;

    [TryFunction]
    local procedure T_hex32_frne(var R: Record "GTF Row"; X: Code[50])
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_hex32_frgt(var R: Record "GTF Row"; X: Code[50])
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_hex32_temp(var R: Record "GTF Row"; X: Code[50])
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '<>%1', X);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [Test]
    procedure hex32()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        X: Code[50];
    begin
        X := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        Seed();
        Clear(R);
        if T_hex32_eq(R, X) then Obs.Observe('eq', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq', Err());
        ClearLastError();
        Clear(R);
        if T_hex32_ne(R, X) then Obs.Observe('ne', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne', Err());
        ClearLastError();
        Clear(R);
        if T_hex32_gt(R, X) then Obs.Observe('gt', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt', Err());
        ClearLastError();
        Clear(R);
        if T_hex32_range(R, X) then Obs.Observe('range', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range', Err());
        ClearLastError();
        if T_hex32_frne(R, X) then Obs.Observe('frne', 'noerr') else Obs.Observe('frne', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_hex32_frgt(R, X) then Obs.Observe('frgt', 'noerr') else Obs.Observe('frgt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('ne', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('gt', 'ok: >{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0');
        Obs.Expect('range', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('frne', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Verify();
    end;

    [Test]
    procedure Temp_hex32()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        X: Code[50];
    begin
        X := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        Seed();
        if T_hex32_temp(R, X) then Obs.Observe('temp', 'noerr') else Obs.Observe('temp', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('temp', 'TMP:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Verify();
    end;

    [TryFunction]
    local procedure T_empty_eq(var R: Record "GTF Row"; X: Code[50])
    begin
        R.SetFilter(G, '%1', X);
    end;

    [TryFunction]
    local procedure T_empty_ne(var R: Record "GTF Row"; X: Code[50])
    begin
        R.SetFilter(G, '<>%1', X);
    end;

    [TryFunction]
    local procedure T_empty_gt(var R: Record "GTF Row"; X: Code[50])
    begin
        R.SetFilter(G, '>%1', X);
    end;

    [TryFunction]
    local procedure T_empty_range(var R: Record "GTF Row"; X: Code[50])
    begin
        R.SetRange(G, X);
    end;

    [TryFunction]
    local procedure T_empty_frne(var R: Record "GTF Row"; X: Code[50])
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_empty_frgt(var R: Record "GTF Row"; X: Code[50])
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_empty_temp(var R: Record "GTF Row"; X: Code[50])
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '<>%1', X);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [Test]
    procedure empty()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        X: Code[50];
    begin
        X := '';
        Seed();
        Clear(R);
        if T_empty_eq(R, X) then Obs.Observe('eq', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq', Err());
        ClearLastError();
        Clear(R);
        if T_empty_ne(R, X) then Obs.Observe('ne', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne', Err());
        ClearLastError();
        Clear(R);
        if T_empty_gt(R, X) then Obs.Observe('gt', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt', Err());
        ClearLastError();
        Clear(R);
        if T_empty_range(R, X) then Obs.Observe('range', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range', Err());
        ClearLastError();
        if T_empty_frne(R, X) then Obs.Observe('frne', 'noerr') else Obs.Observe('frne', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_empty_frgt(R, X) then Obs.Observe('frgt', 'noerr') else Obs.Observe('frgt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('ne', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('gt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('range', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frne', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frgt', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Verify();
    end;

    [Test]
    procedure Temp_empty()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        X: Code[50];
    begin
        X := '';
        Seed();
        if T_empty_temp(R, X) then Obs.Observe('temp', 'noerr') else Obs.Observe('temp', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('temp', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Verify();
    end;

    [TryFunction]
    local procedure T_xy_eq(var R: Record "GTF Row"; X: Code[50])
    begin
        R.SetFilter(G, '%1', X);
    end;

    [TryFunction]
    local procedure T_xy_ne(var R: Record "GTF Row"; X: Code[50])
    begin
        R.SetFilter(G, '<>%1', X);
    end;

    [TryFunction]
    local procedure T_xy_gt(var R: Record "GTF Row"; X: Code[50])
    begin
        R.SetFilter(G, '>%1', X);
    end;

    [TryFunction]
    local procedure T_xy_range(var R: Record "GTF Row"; X: Code[50])
    begin
        R.SetRange(G, X);
    end;

    [TryFunction]
    local procedure T_xy_frne(var R: Record "GTF Row"; X: Code[50])
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_xy_frgt(var R: Record "GTF Row"; X: Code[50])
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_xy_temp(var R: Record "GTF Row"; X: Code[50])
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '<>%1', X);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [Test]
    procedure xy()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        X: Code[50];
    begin
        X := 'XY';
        Seed();
        Clear(R);
        if T_xy_eq(R, X) then Obs.Observe('eq', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq', Err());
        ClearLastError();
        Clear(R);
        if T_xy_ne(R, X) then Obs.Observe('ne', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne', Err());
        ClearLastError();
        Clear(R);
        if T_xy_gt(R, X) then Obs.Observe('gt', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt', Err());
        ClearLastError();
        Clear(R);
        if T_xy_range(R, X) then Obs.Observe('range', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range', Err());
        ClearLastError();
        if T_xy_frne(R, X) then Obs.Observe('frne', 'noerr') else Obs.Observe('frne', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_xy_frgt(R, X) then Obs.Observe('frgt', 'noerr') else Obs.Observe('frgt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('ne', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('gt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('range', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frne', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frgt', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Verify();
    end;

    [Test]
    procedure Temp_xy()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        X: Code[50];
    begin
        X := 'XY';
        Seed();
        if T_xy_temp(R, X) then Obs.Observe('temp', 'noerr') else Obs.Observe('temp', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('temp', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Verify();
    end;

    [TryFunction]
    local procedure T_abc_eq(var R: Record "GTF Row"; X: Code[50])
    begin
        R.SetFilter(G, '%1', X);
    end;

    [TryFunction]
    local procedure T_abc_ne(var R: Record "GTF Row"; X: Code[50])
    begin
        R.SetFilter(G, '<>%1', X);
    end;

    [TryFunction]
    local procedure T_abc_gt(var R: Record "GTF Row"; X: Code[50])
    begin
        R.SetFilter(G, '>%1', X);
    end;

    [TryFunction]
    local procedure T_abc_range(var R: Record "GTF Row"; X: Code[50])
    begin
        R.SetRange(G, X);
    end;

    [TryFunction]
    local procedure T_abc_frne(var R: Record "GTF Row"; X: Code[50])
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_abc_frgt(var R: Record "GTF Row"; X: Code[50])
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_abc_temp(var R: Record "GTF Row"; X: Code[50])
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '<>%1', X);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [Test]
    procedure abc()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        X: Code[50];
    begin
        X := 'ABC';
        Seed();
        Clear(R);
        if T_abc_eq(R, X) then Obs.Observe('eq', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq', Err());
        ClearLastError();
        Clear(R);
        if T_abc_ne(R, X) then Obs.Observe('ne', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne', Err());
        ClearLastError();
        Clear(R);
        if T_abc_gt(R, X) then Obs.Observe('gt', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt', Err());
        ClearLastError();
        Clear(R);
        if T_abc_range(R, X) then Obs.Observe('range', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range', Err());
        ClearLastError();
        if T_abc_frne(R, X) then Obs.Observe('frne', 'noerr') else Obs.Observe('frne', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_abc_frgt(R, X) then Obs.Observe('frgt', 'noerr') else Obs.Observe('frgt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('ne', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('gt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('range', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frne', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frgt', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Verify();
    end;

    [Test]
    procedure Temp_abc()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        X: Code[50];
    begin
        X := 'ABC';
        Seed();
        if T_abc_temp(R, X) then Obs.Observe('temp', 'noerr') else Obs.Observe('temp', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('temp', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Verify();
    end;

    [TryFunction]
    local procedure T_dig_eq(var R: Record "GTF Row"; X: Code[50])
    begin
        R.SetFilter(G, '%1', X);
    end;

    [TryFunction]
    local procedure T_dig_ne(var R: Record "GTF Row"; X: Code[50])
    begin
        R.SetFilter(G, '<>%1', X);
    end;

    [TryFunction]
    local procedure T_dig_gt(var R: Record "GTF Row"; X: Code[50])
    begin
        R.SetFilter(G, '>%1', X);
    end;

    [TryFunction]
    local procedure T_dig_range(var R: Record "GTF Row"; X: Code[50])
    begin
        R.SetRange(G, X);
    end;

    [TryFunction]
    local procedure T_dig_frne(var R: Record "GTF Row"; X: Code[50])
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_dig_frgt(var R: Record "GTF Row"; X: Code[50])
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_dig_temp(var R: Record "GTF Row"; X: Code[50])
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '<>%1', X);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [Test]
    procedure dig()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        X: Code[50];
    begin
        X := '123';
        Seed();
        Clear(R);
        if T_dig_eq(R, X) then Obs.Observe('eq', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq', Err());
        ClearLastError();
        Clear(R);
        if T_dig_ne(R, X) then Obs.Observe('ne', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne', Err());
        ClearLastError();
        Clear(R);
        if T_dig_gt(R, X) then Obs.Observe('gt', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt', Err());
        ClearLastError();
        Clear(R);
        if T_dig_range(R, X) then Obs.Observe('range', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range', Err());
        ClearLastError();
        if T_dig_frne(R, X) then Obs.Observe('frne', 'noerr') else Obs.Observe('frne', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_dig_frgt(R, X) then Obs.Observe('frgt', 'noerr') else Obs.Observe('frgt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('ne', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('gt', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('range', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frne', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frgt', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Verify();
    end;

    [Test]
    procedure Temp_dig()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        X: Code[50];
    begin
        X := '123';
        Seed();
        if T_dig_temp(R, X) then Obs.Observe('temp', 'noerr') else Obs.Observe('temp', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('temp', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Verify();
    end;
}
