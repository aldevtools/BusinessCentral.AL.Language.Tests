// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-setfilter-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); table "GTF Row" (97970) of GuidFieldTextFilter.al; own table 97131, test codeunits 97132 to 97139
// Probe (al-runner issue 9656, review of corpus PR 2022), a Guid field filtered with a Text or Code value, the shapes GuidFieldTextFilter.al
//   does not run. (1) A temporary record: Record.SetFilter '%1' and '>%1', Record.SetRange, FieldRef.SetFilter '<>%1' and '>%1' on a
//   RecordRef of RecordRef.GetTable(temporary record) and of RecordRef.Open(table, true), from a literal, a Text[100] variable, a Label and
//   a Code[50] variable, with the Guid in braces, as 32 hexadecimal digits in upper and in lower case, '' and 'XY'. (2) The same 32
//   hexadecimal digits in lower case in the six calls on a stored record. (3) Sources a Text field of a record, a Code field of a record
//   and the result of a function, the six calls on a stored record. (4) A value read with FieldRef.Value() of a Text or Code field:
//   Record.SetFilter(G, '%1' | '<>%1' | '>%1', FR.Value()), Record.SetRange(G, FR.Value()) and FieldRef.SetFilter('<>%1' | '>%1', FR.Value()). Rows as in
//   GuidFieldTextFilter.al: Id 1 with the null Guid, Id 2 with the Guid. Each cell records "ok: <GetFilter of G> n=<Count>" or the error
//   text with its code; the FieldRef and temporary cells raise Error('FR:<filter> n=<count>') inside a TryFunction to read both.
//   Not measured here: filter groups other than 0, session languages other than en-US, two values.
// BC versions: 27, 28, 29 by CI
table 97131 "GTF Src"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; T; Text[100]) { }
        field(3; C; Code[50]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 97132 "GTF More Literal Tests"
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
        exit('E: ' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    [TryFunction]
    local procedure T_low32_eq(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '%1', '1f2e3d4c5b6a49788695a4b3c2d1e0f9');
    end;

    [TryFunction]
    local procedure T_low32_ne(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '<>%1', '1f2e3d4c5b6a49788695a4b3c2d1e0f9');
    end;

    [TryFunction]
    local procedure T_low32_gt(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '>%1', '1f2e3d4c5b6a49788695a4b3c2d1e0f9');
    end;

    [TryFunction]
    local procedure T_low32_range(var R: Record "GTF Row")
    begin
        R.SetRange(G, '1f2e3d4c5b6a49788695a4b3c2d1e0f9');
    end;

    [TryFunction]
    local procedure T_low32_frne(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', '1f2e3d4c5b6a49788695a4b3c2d1e0f9');
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_low32_frgt(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', '1f2e3d4c5b6a49788695a4b3c2d1e0f9');
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_gb_eq_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '%1', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_gb_gt_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '>%1', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_gb_range_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetRange(G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_gb_frne_get_temp(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('<>%1', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_gb_frgt_get_temp(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('>%1', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_gb_frne_open_temp(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('<>%1', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_gb_frgt_open_temp(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('>%1', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_hex32_eq_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '%1', '1F2E3D4C5B6A49788695A4B3C2D1E0F9');
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_hex32_gt_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '>%1', '1F2E3D4C5B6A49788695A4B3C2D1E0F9');
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_hex32_range_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetRange(G, '1F2E3D4C5B6A49788695A4B3C2D1E0F9');
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_hex32_frne_get_temp(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('<>%1', '1F2E3D4C5B6A49788695A4B3C2D1E0F9');
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_hex32_frgt_get_temp(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('>%1', '1F2E3D4C5B6A49788695A4B3C2D1E0F9');
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_hex32_frne_open_temp(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('<>%1', '1F2E3D4C5B6A49788695A4B3C2D1E0F9');
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_hex32_frgt_open_temp(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('>%1', '1F2E3D4C5B6A49788695A4B3C2D1E0F9');
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_low32_eq_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '%1', '1f2e3d4c5b6a49788695a4b3c2d1e0f9');
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_low32_gt_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '>%1', '1f2e3d4c5b6a49788695a4b3c2d1e0f9');
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_low32_range_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetRange(G, '1f2e3d4c5b6a49788695a4b3c2d1e0f9');
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_low32_frne_get_temp(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('<>%1', '1f2e3d4c5b6a49788695a4b3c2d1e0f9');
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_low32_frgt_get_temp(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('>%1', '1f2e3d4c5b6a49788695a4b3c2d1e0f9');
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_low32_frne_open_temp(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('<>%1', '1f2e3d4c5b6a49788695a4b3c2d1e0f9');
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_low32_frgt_open_temp(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('>%1', '1f2e3d4c5b6a49788695a4b3c2d1e0f9');
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_empty_eq_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '%1', '');
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_empty_gt_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '>%1', '');
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_empty_range_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetRange(G, '');
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_empty_frne_get_temp(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('<>%1', '');
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_empty_frgt_get_temp(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('>%1', '');
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_empty_frne_open_temp(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('<>%1', '');
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_empty_frgt_open_temp(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('>%1', '');
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_xy_eq_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '%1', 'XY');
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_xy_gt_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '>%1', 'XY');
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_xy_range_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetRange(G, 'XY');
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_xy_frne_get_temp(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('<>%1', 'XY');
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_xy_frgt_get_temp(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('>%1', 'XY');
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_xy_frne_open_temp(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('<>%1', 'XY');
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_xy_frgt_open_temp(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('>%1', 'XY');
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [Test]
    procedure Temp_gb()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        if T_gb_eq_temp(R) then Obs.Observe('eq', 'noerr') else Obs.Observe('eq', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gb_gt_temp(R) then Obs.Observe('gt', 'noerr') else Obs.Observe('gt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gb_range_temp(R) then Obs.Observe('range', 'noerr') else Obs.Observe('range', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gb_frne_get_temp(R) then Obs.Observe('frne_get', 'noerr') else Obs.Observe('frne_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gb_frgt_get_temp(R) then Obs.Observe('frgt_get', 'noerr') else Obs.Observe('frgt_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gb_frne_open_temp(R) then Obs.Observe('frne_open', 'noerr') else Obs.Observe('frne_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gb_frgt_open_temp(R) then Obs.Observe('frgt_open', 'noerr') else Obs.Observe('frgt_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'TMP:{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('gt', 'TMP:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Expect('range', 'TMP:{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frne_get', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt_get', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Expect('frne_open', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt_open', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Verify();
    end;

    [Test]
    procedure Temp_hex32()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        if T_hex32_eq_temp(R) then Obs.Observe('eq', 'noerr') else Obs.Observe('eq', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_hex32_gt_temp(R) then Obs.Observe('gt', 'noerr') else Obs.Observe('gt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_hex32_range_temp(R) then Obs.Observe('range', 'noerr') else Obs.Observe('range', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_hex32_frne_get_temp(R) then Obs.Observe('frne_get', 'noerr') else Obs.Observe('frne_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_hex32_frgt_get_temp(R) then Obs.Observe('frgt_get', 'noerr') else Obs.Observe('frgt_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_hex32_frne_open_temp(R) then Obs.Observe('frne_open', 'noerr') else Obs.Observe('frne_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_hex32_frgt_open_temp(R) then Obs.Observe('frgt_open', 'noerr') else Obs.Observe('frgt_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'TMP:{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('gt', 'TMP:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Expect('range', 'TMP:{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frne_get', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt_get', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Expect('frne_open', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt_open', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Verify();
    end;

    [Test]
    procedure low32()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        Seed();
        Clear(R);
        if T_low32_eq(R) then Obs.Observe('eq', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq', Err());
        ClearLastError();
        Clear(R);
        if T_low32_ne(R) then Obs.Observe('ne', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne', Err());
        ClearLastError();
        Clear(R);
        if T_low32_gt(R) then Obs.Observe('gt', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt', Err());
        ClearLastError();
        Clear(R);
        if T_low32_range(R) then Obs.Observe('range', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range', Err());
        ClearLastError();
        if T_low32_frne(R) then Obs.Observe('frne', 'noerr') else Obs.Observe('frne', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_low32_frgt(R) then Obs.Observe('frgt', 'noerr') else Obs.Observe('frgt', GetLastErrorText() + '|' + GetLastErrorCode());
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
    procedure Temp_low32()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        if T_low32_eq_temp(R) then Obs.Observe('eq', 'noerr') else Obs.Observe('eq', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_low32_gt_temp(R) then Obs.Observe('gt', 'noerr') else Obs.Observe('gt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_low32_range_temp(R) then Obs.Observe('range', 'noerr') else Obs.Observe('range', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_low32_frne_get_temp(R) then Obs.Observe('frne_get', 'noerr') else Obs.Observe('frne_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_low32_frgt_get_temp(R) then Obs.Observe('frgt_get', 'noerr') else Obs.Observe('frgt_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_low32_frne_open_temp(R) then Obs.Observe('frne_open', 'noerr') else Obs.Observe('frne_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_low32_frgt_open_temp(R) then Obs.Observe('frgt_open', 'noerr') else Obs.Observe('frgt_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'TMP:{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('gt', 'TMP:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Expect('range', 'TMP:{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frne_get', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt_get', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Expect('frne_open', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt_open', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Verify();
    end;

    [Test]
    procedure Temp_empty()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        if T_empty_eq_temp(R) then Obs.Observe('eq', 'noerr') else Obs.Observe('eq', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_empty_gt_temp(R) then Obs.Observe('gt', 'noerr') else Obs.Observe('gt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_empty_range_temp(R) then Obs.Observe('range', 'noerr') else Obs.Observe('range', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_empty_frne_get_temp(R) then Obs.Observe('frne_get', 'noerr') else Obs.Observe('frne_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_empty_frgt_get_temp(R) then Obs.Observe('frgt_get', 'noerr') else Obs.Observe('frgt_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_empty_frne_open_temp(R) then Obs.Observe('frne_open', 'noerr') else Obs.Observe('frne_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_empty_frgt_open_temp(R) then Obs.Observe('frgt_open', 'noerr') else Obs.Observe('frgt_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('gt', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('range', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frne_get', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frgt_get', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frne_open', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frgt_open', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Verify();
    end;

    [Test]
    procedure Temp_xy()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        if T_xy_eq_temp(R) then Obs.Observe('eq', 'noerr') else Obs.Observe('eq', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_xy_gt_temp(R) then Obs.Observe('gt', 'noerr') else Obs.Observe('gt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_xy_range_temp(R) then Obs.Observe('range', 'noerr') else Obs.Observe('range', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_xy_frne_get_temp(R) then Obs.Observe('frne_get', 'noerr') else Obs.Observe('frne_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_xy_frgt_get_temp(R) then Obs.Observe('frgt_get', 'noerr') else Obs.Observe('frgt_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_xy_frne_open_temp(R) then Obs.Observe('frne_open', 'noerr') else Obs.Observe('frne_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_xy_frgt_open_temp(R) then Obs.Observe('frgt_open', 'noerr') else Obs.Observe('frgt_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('gt', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('range', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frne_get', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frgt_get', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frne_open', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frgt_open', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Verify();
    end;
}

codeunit 97133 "GTF More Text Var Tests"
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
        exit('E: ' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    [TryFunction]
    local procedure T_low32_eq(var R: Record "GTF Row"; X: Text[100])
    begin
        R.SetFilter(G, '%1', X);
    end;

    [TryFunction]
    local procedure T_low32_ne(var R: Record "GTF Row"; X: Text[100])
    begin
        R.SetFilter(G, '<>%1', X);
    end;

    [TryFunction]
    local procedure T_low32_gt(var R: Record "GTF Row"; X: Text[100])
    begin
        R.SetFilter(G, '>%1', X);
    end;

    [TryFunction]
    local procedure T_low32_range(var R: Record "GTF Row"; X: Text[100])
    begin
        R.SetRange(G, X);
    end;

    [TryFunction]
    local procedure T_low32_frne(var R: Record "GTF Row"; X: Text[100])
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
    local procedure T_low32_frgt(var R: Record "GTF Row"; X: Text[100])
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
    local procedure T_gb_eq_temp(var R: Record "GTF Row"; X: Text[100])
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '%1', X);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_gb_gt_temp(var R: Record "GTF Row"; X: Text[100])
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '>%1', X);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_gb_range_temp(var R: Record "GTF Row"; X: Text[100])
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetRange(G, X);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_gb_frne_get_temp(var R: Record "GTF Row"; X: Text[100])
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('<>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_gb_frgt_get_temp(var R: Record "GTF Row"; X: Text[100])
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_gb_frne_open_temp(var R: Record "GTF Row"; X: Text[100])
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('<>%1', X);
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_gb_frgt_open_temp(var R: Record "GTF Row"; X: Text[100])
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('>%1', X);
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_hex32_eq_temp(var R: Record "GTF Row"; X: Text[100])
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '%1', X);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_hex32_gt_temp(var R: Record "GTF Row"; X: Text[100])
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '>%1', X);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_hex32_range_temp(var R: Record "GTF Row"; X: Text[100])
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetRange(G, X);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_hex32_frne_get_temp(var R: Record "GTF Row"; X: Text[100])
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('<>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_hex32_frgt_get_temp(var R: Record "GTF Row"; X: Text[100])
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_hex32_frne_open_temp(var R: Record "GTF Row"; X: Text[100])
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('<>%1', X);
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_hex32_frgt_open_temp(var R: Record "GTF Row"; X: Text[100])
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('>%1', X);
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_low32_eq_temp(var R: Record "GTF Row"; X: Text[100])
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '%1', X);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_low32_gt_temp(var R: Record "GTF Row"; X: Text[100])
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '>%1', X);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_low32_range_temp(var R: Record "GTF Row"; X: Text[100])
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetRange(G, X);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_low32_frne_get_temp(var R: Record "GTF Row"; X: Text[100])
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('<>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_low32_frgt_get_temp(var R: Record "GTF Row"; X: Text[100])
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_low32_frne_open_temp(var R: Record "GTF Row"; X: Text[100])
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('<>%1', X);
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_low32_frgt_open_temp(var R: Record "GTF Row"; X: Text[100])
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('>%1', X);
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_empty_eq_temp(var R: Record "GTF Row"; X: Text[100])
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '%1', X);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_empty_gt_temp(var R: Record "GTF Row"; X: Text[100])
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '>%1', X);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_empty_range_temp(var R: Record "GTF Row"; X: Text[100])
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetRange(G, X);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_empty_frne_get_temp(var R: Record "GTF Row"; X: Text[100])
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('<>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_empty_frgt_get_temp(var R: Record "GTF Row"; X: Text[100])
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_empty_frne_open_temp(var R: Record "GTF Row"; X: Text[100])
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('<>%1', X);
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_empty_frgt_open_temp(var R: Record "GTF Row"; X: Text[100])
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('>%1', X);
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_xy_eq_temp(var R: Record "GTF Row"; X: Text[100])
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '%1', X);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_xy_gt_temp(var R: Record "GTF Row"; X: Text[100])
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '>%1', X);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_xy_range_temp(var R: Record "GTF Row"; X: Text[100])
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetRange(G, X);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_xy_frne_get_temp(var R: Record "GTF Row"; X: Text[100])
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('<>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_xy_frgt_get_temp(var R: Record "GTF Row"; X: Text[100])
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_xy_frne_open_temp(var R: Record "GTF Row"; X: Text[100])
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('<>%1', X);
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_xy_frgt_open_temp(var R: Record "GTF Row"; X: Text[100])
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('>%1', X);
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [Test]
    procedure Temp_gb()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        X: Text[100];
    begin
        X := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        if T_gb_eq_temp(R, X) then Obs.Observe('eq', 'noerr') else Obs.Observe('eq', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gb_gt_temp(R, X) then Obs.Observe('gt', 'noerr') else Obs.Observe('gt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gb_range_temp(R, X) then Obs.Observe('range', 'noerr') else Obs.Observe('range', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gb_frne_get_temp(R, X) then Obs.Observe('frne_get', 'noerr') else Obs.Observe('frne_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gb_frgt_get_temp(R, X) then Obs.Observe('frgt_get', 'noerr') else Obs.Observe('frgt_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gb_frne_open_temp(R, X) then Obs.Observe('frne_open', 'noerr') else Obs.Observe('frne_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gb_frgt_open_temp(R, X) then Obs.Observe('frgt_open', 'noerr') else Obs.Observe('frgt_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'TMP:{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('gt', 'TMP:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Expect('range', 'TMP:{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frne_get', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt_get', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Expect('frne_open', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt_open', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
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
        if T_hex32_eq_temp(R, X) then Obs.Observe('eq', 'noerr') else Obs.Observe('eq', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_hex32_gt_temp(R, X) then Obs.Observe('gt', 'noerr') else Obs.Observe('gt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_hex32_range_temp(R, X) then Obs.Observe('range', 'noerr') else Obs.Observe('range', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_hex32_frne_get_temp(R, X) then Obs.Observe('frne_get', 'noerr') else Obs.Observe('frne_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_hex32_frgt_get_temp(R, X) then Obs.Observe('frgt_get', 'noerr') else Obs.Observe('frgt_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_hex32_frne_open_temp(R, X) then Obs.Observe('frne_open', 'noerr') else Obs.Observe('frne_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_hex32_frgt_open_temp(R, X) then Obs.Observe('frgt_open', 'noerr') else Obs.Observe('frgt_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'TMP:{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('gt', 'TMP:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Expect('range', 'TMP:{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frne_get', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt_get', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Expect('frne_open', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt_open', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Verify();
    end;

    [Test]
    procedure low32()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        X: Text[100];
    begin
        X := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        Seed();
        Clear(R);
        if T_low32_eq(R, X) then Obs.Observe('eq', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq', Err());
        ClearLastError();
        Clear(R);
        if T_low32_ne(R, X) then Obs.Observe('ne', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne', Err());
        ClearLastError();
        Clear(R);
        if T_low32_gt(R, X) then Obs.Observe('gt', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt', Err());
        ClearLastError();
        Clear(R);
        if T_low32_range(R, X) then Obs.Observe('range', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range', Err());
        ClearLastError();
        if T_low32_frne(R, X) then Obs.Observe('frne', 'noerr') else Obs.Observe('frne', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_low32_frgt(R, X) then Obs.Observe('frgt', 'noerr') else Obs.Observe('frgt', GetLastErrorText() + '|' + GetLastErrorCode());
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
    procedure Temp_low32()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        X: Text[100];
    begin
        X := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        if T_low32_eq_temp(R, X) then Obs.Observe('eq', 'noerr') else Obs.Observe('eq', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_low32_gt_temp(R, X) then Obs.Observe('gt', 'noerr') else Obs.Observe('gt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_low32_range_temp(R, X) then Obs.Observe('range', 'noerr') else Obs.Observe('range', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_low32_frne_get_temp(R, X) then Obs.Observe('frne_get', 'noerr') else Obs.Observe('frne_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_low32_frgt_get_temp(R, X) then Obs.Observe('frgt_get', 'noerr') else Obs.Observe('frgt_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_low32_frne_open_temp(R, X) then Obs.Observe('frne_open', 'noerr') else Obs.Observe('frne_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_low32_frgt_open_temp(R, X) then Obs.Observe('frgt_open', 'noerr') else Obs.Observe('frgt_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'TMP:{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('gt', 'TMP:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Expect('range', 'TMP:{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frne_get', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt_get', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Expect('frne_open', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt_open', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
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
        if T_empty_eq_temp(R, X) then Obs.Observe('eq', 'noerr') else Obs.Observe('eq', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_empty_gt_temp(R, X) then Obs.Observe('gt', 'noerr') else Obs.Observe('gt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_empty_range_temp(R, X) then Obs.Observe('range', 'noerr') else Obs.Observe('range', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_empty_frne_get_temp(R, X) then Obs.Observe('frne_get', 'noerr') else Obs.Observe('frne_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_empty_frgt_get_temp(R, X) then Obs.Observe('frgt_get', 'noerr') else Obs.Observe('frgt_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_empty_frne_open_temp(R, X) then Obs.Observe('frne_open', 'noerr') else Obs.Observe('frne_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_empty_frgt_open_temp(R, X) then Obs.Observe('frgt_open', 'noerr') else Obs.Observe('frgt_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('gt', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('range', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frne_get', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frgt_get', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frne_open', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frgt_open', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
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
        if T_xy_eq_temp(R, X) then Obs.Observe('eq', 'noerr') else Obs.Observe('eq', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_xy_gt_temp(R, X) then Obs.Observe('gt', 'noerr') else Obs.Observe('gt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_xy_range_temp(R, X) then Obs.Observe('range', 'noerr') else Obs.Observe('range', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_xy_frne_get_temp(R, X) then Obs.Observe('frne_get', 'noerr') else Obs.Observe('frne_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_xy_frgt_get_temp(R, X) then Obs.Observe('frgt_get', 'noerr') else Obs.Observe('frgt_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_xy_frne_open_temp(R, X) then Obs.Observe('frne_open', 'noerr') else Obs.Observe('frne_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_xy_frgt_open_temp(R, X) then Obs.Observe('frgt_open', 'noerr') else Obs.Observe('frgt_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('gt', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('range', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frne_get', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frgt_get', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frne_open', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frgt_open', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Verify();
    end;
}

codeunit 97134 "GTF More Label Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        L_gb: Label '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}', Locked = true;
        L_hex32: Label '1F2E3D4C5B6A49788695A4B3C2D1E0F9', Locked = true;
        L_low32: Label '1f2e3d4c5b6a49788695a4b3c2d1e0f9', Locked = true;
        L_empty: Label '', Locked = true;
        L_xy: Label 'XY', Locked = true;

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
        exit('E: ' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    [TryFunction]
    local procedure T_low32_eq(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '%1', L_low32);
    end;

    [TryFunction]
    local procedure T_low32_ne(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '<>%1', L_low32);
    end;

    [TryFunction]
    local procedure T_low32_gt(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '>%1', L_low32);
    end;

    [TryFunction]
    local procedure T_low32_range(var R: Record "GTF Row")
    begin
        R.SetRange(G, L_low32);
    end;

    [TryFunction]
    local procedure T_low32_frne(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', L_low32);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_low32_frgt(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', L_low32);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_gb_eq_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '%1', L_gb);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_gb_gt_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '>%1', L_gb);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_gb_range_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetRange(G, L_gb);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_gb_frne_get_temp(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('<>%1', L_gb);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_gb_frgt_get_temp(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('>%1', L_gb);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_gb_frne_open_temp(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('<>%1', L_gb);
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_gb_frgt_open_temp(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('>%1', L_gb);
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_hex32_eq_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '%1', L_hex32);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_hex32_gt_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '>%1', L_hex32);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_hex32_range_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetRange(G, L_hex32);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_hex32_frne_get_temp(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('<>%1', L_hex32);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_hex32_frgt_get_temp(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('>%1', L_hex32);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_hex32_frne_open_temp(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('<>%1', L_hex32);
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_hex32_frgt_open_temp(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('>%1', L_hex32);
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_low32_eq_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '%1', L_low32);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_low32_gt_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '>%1', L_low32);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_low32_range_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetRange(G, L_low32);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_low32_frne_get_temp(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('<>%1', L_low32);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_low32_frgt_get_temp(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('>%1', L_low32);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_low32_frne_open_temp(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('<>%1', L_low32);
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_low32_frgt_open_temp(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('>%1', L_low32);
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_empty_eq_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '%1', L_empty);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_empty_gt_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '>%1', L_empty);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_empty_range_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetRange(G, L_empty);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_empty_frne_get_temp(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('<>%1', L_empty);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_empty_frgt_get_temp(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('>%1', L_empty);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_empty_frne_open_temp(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('<>%1', L_empty);
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_empty_frgt_open_temp(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('>%1', L_empty);
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_xy_eq_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '%1', L_xy);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_xy_gt_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '>%1', L_xy);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_xy_range_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetRange(G, L_xy);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_xy_frne_get_temp(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('<>%1', L_xy);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_xy_frgt_get_temp(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('>%1', L_xy);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_xy_frne_open_temp(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('<>%1', L_xy);
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_xy_frgt_open_temp(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('>%1', L_xy);
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [Test]
    procedure Temp_gb()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        if T_gb_eq_temp(R) then Obs.Observe('eq', 'noerr') else Obs.Observe('eq', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gb_gt_temp(R) then Obs.Observe('gt', 'noerr') else Obs.Observe('gt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gb_range_temp(R) then Obs.Observe('range', 'noerr') else Obs.Observe('range', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gb_frne_get_temp(R) then Obs.Observe('frne_get', 'noerr') else Obs.Observe('frne_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gb_frgt_get_temp(R) then Obs.Observe('frgt_get', 'noerr') else Obs.Observe('frgt_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gb_frne_open_temp(R) then Obs.Observe('frne_open', 'noerr') else Obs.Observe('frne_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gb_frgt_open_temp(R) then Obs.Observe('frgt_open', 'noerr') else Obs.Observe('frgt_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'TMP:{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('gt', 'TMP:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Expect('range', 'TMP:{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frne_get', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt_get', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Expect('frne_open', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt_open', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Verify();
    end;

    [Test]
    procedure Temp_hex32()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        if T_hex32_eq_temp(R) then Obs.Observe('eq', 'noerr') else Obs.Observe('eq', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_hex32_gt_temp(R) then Obs.Observe('gt', 'noerr') else Obs.Observe('gt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_hex32_range_temp(R) then Obs.Observe('range', 'noerr') else Obs.Observe('range', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_hex32_frne_get_temp(R) then Obs.Observe('frne_get', 'noerr') else Obs.Observe('frne_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_hex32_frgt_get_temp(R) then Obs.Observe('frgt_get', 'noerr') else Obs.Observe('frgt_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_hex32_frne_open_temp(R) then Obs.Observe('frne_open', 'noerr') else Obs.Observe('frne_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_hex32_frgt_open_temp(R) then Obs.Observe('frgt_open', 'noerr') else Obs.Observe('frgt_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'TMP:{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('gt', 'TMP:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Expect('range', 'TMP:{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frne_get', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt_get', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Expect('frne_open', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt_open', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Verify();
    end;

    [Test]
    procedure low32()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        Seed();
        Clear(R);
        if T_low32_eq(R) then Obs.Observe('eq', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq', Err());
        ClearLastError();
        Clear(R);
        if T_low32_ne(R) then Obs.Observe('ne', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne', Err());
        ClearLastError();
        Clear(R);
        if T_low32_gt(R) then Obs.Observe('gt', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt', Err());
        ClearLastError();
        Clear(R);
        if T_low32_range(R) then Obs.Observe('range', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range', Err());
        ClearLastError();
        if T_low32_frne(R) then Obs.Observe('frne', 'noerr') else Obs.Observe('frne', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_low32_frgt(R) then Obs.Observe('frgt', 'noerr') else Obs.Observe('frgt', GetLastErrorText() + '|' + GetLastErrorCode());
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
    procedure Temp_low32()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        if T_low32_eq_temp(R) then Obs.Observe('eq', 'noerr') else Obs.Observe('eq', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_low32_gt_temp(R) then Obs.Observe('gt', 'noerr') else Obs.Observe('gt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_low32_range_temp(R) then Obs.Observe('range', 'noerr') else Obs.Observe('range', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_low32_frne_get_temp(R) then Obs.Observe('frne_get', 'noerr') else Obs.Observe('frne_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_low32_frgt_get_temp(R) then Obs.Observe('frgt_get', 'noerr') else Obs.Observe('frgt_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_low32_frne_open_temp(R) then Obs.Observe('frne_open', 'noerr') else Obs.Observe('frne_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_low32_frgt_open_temp(R) then Obs.Observe('frgt_open', 'noerr') else Obs.Observe('frgt_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'TMP:{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('gt', 'TMP:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Expect('range', 'TMP:{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frne_get', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt_get', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Expect('frne_open', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt_open', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Verify();
    end;

    [Test]
    procedure Temp_empty()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        if T_empty_eq_temp(R) then Obs.Observe('eq', 'noerr') else Obs.Observe('eq', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_empty_gt_temp(R) then Obs.Observe('gt', 'noerr') else Obs.Observe('gt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_empty_range_temp(R) then Obs.Observe('range', 'noerr') else Obs.Observe('range', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_empty_frne_get_temp(R) then Obs.Observe('frne_get', 'noerr') else Obs.Observe('frne_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_empty_frgt_get_temp(R) then Obs.Observe('frgt_get', 'noerr') else Obs.Observe('frgt_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_empty_frne_open_temp(R) then Obs.Observe('frne_open', 'noerr') else Obs.Observe('frne_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_empty_frgt_open_temp(R) then Obs.Observe('frgt_open', 'noerr') else Obs.Observe('frgt_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('gt', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('range', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frne_get', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frgt_get', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frne_open', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frgt_open', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Verify();
    end;

    [Test]
    procedure Temp_xy()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        if T_xy_eq_temp(R) then Obs.Observe('eq', 'noerr') else Obs.Observe('eq', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_xy_gt_temp(R) then Obs.Observe('gt', 'noerr') else Obs.Observe('gt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_xy_range_temp(R) then Obs.Observe('range', 'noerr') else Obs.Observe('range', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_xy_frne_get_temp(R) then Obs.Observe('frne_get', 'noerr') else Obs.Observe('frne_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_xy_frgt_get_temp(R) then Obs.Observe('frgt_get', 'noerr') else Obs.Observe('frgt_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_xy_frne_open_temp(R) then Obs.Observe('frne_open', 'noerr') else Obs.Observe('frne_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_xy_frgt_open_temp(R) then Obs.Observe('frgt_open', 'noerr') else Obs.Observe('frgt_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('gt', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('range', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frne_get', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frgt_get', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frne_open', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frgt_open', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Verify();
    end;
}

codeunit 97135 "GTF More Code Var Tests"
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
        exit('E: ' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    [TryFunction]
    local procedure T_low32_eq(var R: Record "GTF Row"; X: Code[50])
    begin
        R.SetFilter(G, '%1', X);
    end;

    [TryFunction]
    local procedure T_low32_ne(var R: Record "GTF Row"; X: Code[50])
    begin
        R.SetFilter(G, '<>%1', X);
    end;

    [TryFunction]
    local procedure T_low32_gt(var R: Record "GTF Row"; X: Code[50])
    begin
        R.SetFilter(G, '>%1', X);
    end;

    [TryFunction]
    local procedure T_low32_range(var R: Record "GTF Row"; X: Code[50])
    begin
        R.SetRange(G, X);
    end;

    [TryFunction]
    local procedure T_low32_frne(var R: Record "GTF Row"; X: Code[50])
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
    local procedure T_low32_frgt(var R: Record "GTF Row"; X: Code[50])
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
    local procedure T_gb_eq_temp(var R: Record "GTF Row"; X: Code[50])
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '%1', X);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_gb_gt_temp(var R: Record "GTF Row"; X: Code[50])
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '>%1', X);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_gb_range_temp(var R: Record "GTF Row"; X: Code[50])
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetRange(G, X);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_gb_frne_get_temp(var R: Record "GTF Row"; X: Code[50])
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('<>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_gb_frgt_get_temp(var R: Record "GTF Row"; X: Code[50])
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_gb_frne_open_temp(var R: Record "GTF Row"; X: Code[50])
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('<>%1', X);
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_gb_frgt_open_temp(var R: Record "GTF Row"; X: Code[50])
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('>%1', X);
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_hex32_eq_temp(var R: Record "GTF Row"; X: Code[50])
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '%1', X);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_hex32_gt_temp(var R: Record "GTF Row"; X: Code[50])
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '>%1', X);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_hex32_range_temp(var R: Record "GTF Row"; X: Code[50])
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetRange(G, X);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_hex32_frne_get_temp(var R: Record "GTF Row"; X: Code[50])
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('<>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_hex32_frgt_get_temp(var R: Record "GTF Row"; X: Code[50])
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_hex32_frne_open_temp(var R: Record "GTF Row"; X: Code[50])
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('<>%1', X);
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_hex32_frgt_open_temp(var R: Record "GTF Row"; X: Code[50])
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('>%1', X);
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_low32_eq_temp(var R: Record "GTF Row"; X: Code[50])
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '%1', X);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_low32_gt_temp(var R: Record "GTF Row"; X: Code[50])
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '>%1', X);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_low32_range_temp(var R: Record "GTF Row"; X: Code[50])
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetRange(G, X);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_low32_frne_get_temp(var R: Record "GTF Row"; X: Code[50])
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('<>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_low32_frgt_get_temp(var R: Record "GTF Row"; X: Code[50])
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_low32_frne_open_temp(var R: Record "GTF Row"; X: Code[50])
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('<>%1', X);
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_low32_frgt_open_temp(var R: Record "GTF Row"; X: Code[50])
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('>%1', X);
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_empty_eq_temp(var R: Record "GTF Row"; X: Code[50])
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '%1', X);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_empty_gt_temp(var R: Record "GTF Row"; X: Code[50])
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '>%1', X);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_empty_range_temp(var R: Record "GTF Row"; X: Code[50])
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetRange(G, X);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_empty_frne_get_temp(var R: Record "GTF Row"; X: Code[50])
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('<>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_empty_frgt_get_temp(var R: Record "GTF Row"; X: Code[50])
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_empty_frne_open_temp(var R: Record "GTF Row"; X: Code[50])
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('<>%1', X);
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_empty_frgt_open_temp(var R: Record "GTF Row"; X: Code[50])
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('>%1', X);
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_xy_eq_temp(var R: Record "GTF Row"; X: Code[50])
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '%1', X);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_xy_gt_temp(var R: Record "GTF Row"; X: Code[50])
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '>%1', X);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_xy_range_temp(var R: Record "GTF Row"; X: Code[50])
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetRange(G, X);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_xy_frne_get_temp(var R: Record "GTF Row"; X: Code[50])
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('<>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_xy_frgt_get_temp(var R: Record "GTF Row"; X: Code[50])
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('>%1', X);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_xy_frne_open_temp(var R: Record "GTF Row"; X: Code[50])
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('<>%1', X);
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_xy_frgt_open_temp(var R: Record "GTF Row"; X: Code[50])
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('>%1', X);
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [Test]
    procedure Temp_gb()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        X: Code[50];
    begin
        X := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        if T_gb_eq_temp(R, X) then Obs.Observe('eq', 'noerr') else Obs.Observe('eq', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gb_gt_temp(R, X) then Obs.Observe('gt', 'noerr') else Obs.Observe('gt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gb_range_temp(R, X) then Obs.Observe('range', 'noerr') else Obs.Observe('range', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gb_frne_get_temp(R, X) then Obs.Observe('frne_get', 'noerr') else Obs.Observe('frne_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gb_frgt_get_temp(R, X) then Obs.Observe('frgt_get', 'noerr') else Obs.Observe('frgt_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gb_frne_open_temp(R, X) then Obs.Observe('frne_open', 'noerr') else Obs.Observe('frne_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gb_frgt_open_temp(R, X) then Obs.Observe('frgt_open', 'noerr') else Obs.Observe('frgt_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'TMP:{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('gt', 'TMP:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Expect('range', 'TMP:{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frne_get', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt_get', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Expect('frne_open', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt_open', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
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
        if T_hex32_eq_temp(R, X) then Obs.Observe('eq', 'noerr') else Obs.Observe('eq', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_hex32_gt_temp(R, X) then Obs.Observe('gt', 'noerr') else Obs.Observe('gt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_hex32_range_temp(R, X) then Obs.Observe('range', 'noerr') else Obs.Observe('range', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_hex32_frne_get_temp(R, X) then Obs.Observe('frne_get', 'noerr') else Obs.Observe('frne_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_hex32_frgt_get_temp(R, X) then Obs.Observe('frgt_get', 'noerr') else Obs.Observe('frgt_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_hex32_frne_open_temp(R, X) then Obs.Observe('frne_open', 'noerr') else Obs.Observe('frne_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_hex32_frgt_open_temp(R, X) then Obs.Observe('frgt_open', 'noerr') else Obs.Observe('frgt_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'TMP:{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('gt', 'TMP:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Expect('range', 'TMP:{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frne_get', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt_get', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Expect('frne_open', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt_open', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Verify();
    end;

    [Test]
    procedure low32()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        X: Code[50];
    begin
        X := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        Seed();
        Clear(R);
        if T_low32_eq(R, X) then Obs.Observe('eq', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq', Err());
        ClearLastError();
        Clear(R);
        if T_low32_ne(R, X) then Obs.Observe('ne', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne', Err());
        ClearLastError();
        Clear(R);
        if T_low32_gt(R, X) then Obs.Observe('gt', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt', Err());
        ClearLastError();
        Clear(R);
        if T_low32_range(R, X) then Obs.Observe('range', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range', Err());
        ClearLastError();
        if T_low32_frne(R, X) then Obs.Observe('frne', 'noerr') else Obs.Observe('frne', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_low32_frgt(R, X) then Obs.Observe('frgt', 'noerr') else Obs.Observe('frgt', GetLastErrorText() + '|' + GetLastErrorCode());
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
    procedure Temp_low32()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        X: Code[50];
    begin
        X := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        if T_low32_eq_temp(R, X) then Obs.Observe('eq', 'noerr') else Obs.Observe('eq', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_low32_gt_temp(R, X) then Obs.Observe('gt', 'noerr') else Obs.Observe('gt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_low32_range_temp(R, X) then Obs.Observe('range', 'noerr') else Obs.Observe('range', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_low32_frne_get_temp(R, X) then Obs.Observe('frne_get', 'noerr') else Obs.Observe('frne_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_low32_frgt_get_temp(R, X) then Obs.Observe('frgt_get', 'noerr') else Obs.Observe('frgt_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_low32_frne_open_temp(R, X) then Obs.Observe('frne_open', 'noerr') else Obs.Observe('frne_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_low32_frgt_open_temp(R, X) then Obs.Observe('frgt_open', 'noerr') else Obs.Observe('frgt_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'TMP:{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('gt', 'TMP:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Expect('range', 'TMP:{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frne_get', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt_get', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Expect('frne_open', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt_open', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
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
        if T_empty_eq_temp(R, X) then Obs.Observe('eq', 'noerr') else Obs.Observe('eq', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_empty_gt_temp(R, X) then Obs.Observe('gt', 'noerr') else Obs.Observe('gt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_empty_range_temp(R, X) then Obs.Observe('range', 'noerr') else Obs.Observe('range', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_empty_frne_get_temp(R, X) then Obs.Observe('frne_get', 'noerr') else Obs.Observe('frne_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_empty_frgt_get_temp(R, X) then Obs.Observe('frgt_get', 'noerr') else Obs.Observe('frgt_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_empty_frne_open_temp(R, X) then Obs.Observe('frne_open', 'noerr') else Obs.Observe('frne_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_empty_frgt_open_temp(R, X) then Obs.Observe('frgt_open', 'noerr') else Obs.Observe('frgt_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('gt', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('range', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frne_get', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frgt_get', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frne_open', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frgt_open', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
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
        if T_xy_eq_temp(R, X) then Obs.Observe('eq', 'noerr') else Obs.Observe('eq', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_xy_gt_temp(R, X) then Obs.Observe('gt', 'noerr') else Obs.Observe('gt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_xy_range_temp(R, X) then Obs.Observe('range', 'noerr') else Obs.Observe('range', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_xy_frne_get_temp(R, X) then Obs.Observe('frne_get', 'noerr') else Obs.Observe('frne_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_xy_frgt_get_temp(R, X) then Obs.Observe('frgt_get', 'noerr') else Obs.Observe('frgt_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_xy_frne_open_temp(R, X) then Obs.Observe('frne_open', 'noerr') else Obs.Observe('frne_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_xy_frgt_open_temp(R, X) then Obs.Observe('frgt_open', 'noerr') else Obs.Observe('frgt_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('gt', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('range', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frne_get', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frgt_get', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frne_open', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frgt_open', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Verify();
    end;
}

codeunit 97136 "GTF Text Field Tests"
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
        exit('E: ' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    [TryFunction]
    local procedure T_gb_eq(var R: Record "GTF Row"; var S: Record "GTF Src")
    begin
        R.SetFilter(G, '%1', S.T);
    end;

    [TryFunction]
    local procedure T_gb_ne(var R: Record "GTF Row"; var S: Record "GTF Src")
    begin
        R.SetFilter(G, '<>%1', S.T);
    end;

    [TryFunction]
    local procedure T_gb_gt(var R: Record "GTF Row"; var S: Record "GTF Src")
    begin
        R.SetFilter(G, '>%1', S.T);
    end;

    [TryFunction]
    local procedure T_gb_range(var R: Record "GTF Row"; var S: Record "GTF Src")
    begin
        R.SetRange(G, S.T);
    end;

    [TryFunction]
    local procedure T_gb_frne(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', S.T);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_gb_frgt(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', S.T);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_hex32_eq(var R: Record "GTF Row"; var S: Record "GTF Src")
    begin
        R.SetFilter(G, '%1', S.T);
    end;

    [TryFunction]
    local procedure T_hex32_ne(var R: Record "GTF Row"; var S: Record "GTF Src")
    begin
        R.SetFilter(G, '<>%1', S.T);
    end;

    [TryFunction]
    local procedure T_hex32_gt(var R: Record "GTF Row"; var S: Record "GTF Src")
    begin
        R.SetFilter(G, '>%1', S.T);
    end;

    [TryFunction]
    local procedure T_hex32_range(var R: Record "GTF Row"; var S: Record "GTF Src")
    begin
        R.SetRange(G, S.T);
    end;

    [TryFunction]
    local procedure T_hex32_frne(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', S.T);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_hex32_frgt(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', S.T);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_low32_eq(var R: Record "GTF Row"; var S: Record "GTF Src")
    begin
        R.SetFilter(G, '%1', S.T);
    end;

    [TryFunction]
    local procedure T_low32_ne(var R: Record "GTF Row"; var S: Record "GTF Src")
    begin
        R.SetFilter(G, '<>%1', S.T);
    end;

    [TryFunction]
    local procedure T_low32_gt(var R: Record "GTF Row"; var S: Record "GTF Src")
    begin
        R.SetFilter(G, '>%1', S.T);
    end;

    [TryFunction]
    local procedure T_low32_range(var R: Record "GTF Row"; var S: Record "GTF Src")
    begin
        R.SetRange(G, S.T);
    end;

    [TryFunction]
    local procedure T_low32_frne(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', S.T);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_low32_frgt(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', S.T);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_empty_eq(var R: Record "GTF Row"; var S: Record "GTF Src")
    begin
        R.SetFilter(G, '%1', S.T);
    end;

    [TryFunction]
    local procedure T_empty_ne(var R: Record "GTF Row"; var S: Record "GTF Src")
    begin
        R.SetFilter(G, '<>%1', S.T);
    end;

    [TryFunction]
    local procedure T_empty_gt(var R: Record "GTF Row"; var S: Record "GTF Src")
    begin
        R.SetFilter(G, '>%1', S.T);
    end;

    [TryFunction]
    local procedure T_empty_range(var R: Record "GTF Row"; var S: Record "GTF Src")
    begin
        R.SetRange(G, S.T);
    end;

    [TryFunction]
    local procedure T_empty_frne(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', S.T);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_empty_frgt(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', S.T);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_xy_eq(var R: Record "GTF Row"; var S: Record "GTF Src")
    begin
        R.SetFilter(G, '%1', S.T);
    end;

    [TryFunction]
    local procedure T_xy_ne(var R: Record "GTF Row"; var S: Record "GTF Src")
    begin
        R.SetFilter(G, '<>%1', S.T);
    end;

    [TryFunction]
    local procedure T_xy_gt(var R: Record "GTF Row"; var S: Record "GTF Src")
    begin
        R.SetFilter(G, '>%1', S.T);
    end;

    [TryFunction]
    local procedure T_xy_range(var R: Record "GTF Row"; var S: Record "GTF Src")
    begin
        R.SetRange(G, S.T);
    end;

    [TryFunction]
    local procedure T_xy_frne(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', S.T);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_xy_frgt(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', S.T);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_gb_eq_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '%1', S.T);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_gb_gt_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '>%1', S.T);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_gb_range_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetRange(G, S.T);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_gb_frne_get_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('<>%1', S.T);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_gb_frgt_get_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('>%1', S.T);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_gb_frne_open_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('<>%1', S.T);
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_gb_frgt_open_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('>%1', S.T);
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_hex32_eq_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '%1', S.T);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_hex32_gt_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '>%1', S.T);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_hex32_range_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetRange(G, S.T);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_hex32_frne_get_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('<>%1', S.T);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_hex32_frgt_get_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('>%1', S.T);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_hex32_frne_open_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('<>%1', S.T);
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_hex32_frgt_open_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('>%1', S.T);
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_low32_eq_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '%1', S.T);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_low32_gt_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '>%1', S.T);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_low32_range_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetRange(G, S.T);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_low32_frne_get_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('<>%1', S.T);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_low32_frgt_get_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('>%1', S.T);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_low32_frne_open_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('<>%1', S.T);
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_low32_frgt_open_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('>%1', S.T);
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_empty_eq_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '%1', S.T);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_empty_gt_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '>%1', S.T);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_empty_range_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetRange(G, S.T);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_empty_frne_get_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('<>%1', S.T);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_empty_frgt_get_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('>%1', S.T);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_empty_frne_open_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('<>%1', S.T);
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_empty_frgt_open_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('>%1', S.T);
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_xy_eq_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '%1', S.T);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_xy_gt_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '>%1', S.T);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_xy_range_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetRange(G, S.T);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_xy_frne_get_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('<>%1', S.T);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_xy_frgt_get_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('>%1', S.T);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_xy_frne_open_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('<>%1', S.T);
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_xy_frgt_open_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('>%1', S.T);
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [Test]
    procedure gb()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        S: Record "GTF Src";
    begin
        S.T := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        Seed();
        Clear(R);
        if T_gb_eq(R, S) then Obs.Observe('eq', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq', Err());
        ClearLastError();
        Clear(R);
        if T_gb_ne(R, S) then Obs.Observe('ne', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne', Err());
        ClearLastError();
        Clear(R);
        if T_gb_gt(R, S) then Obs.Observe('gt', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt', Err());
        ClearLastError();
        Clear(R);
        if T_gb_range(R, S) then Obs.Observe('range', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range', Err());
        ClearLastError();
        if T_gb_frne(R, S) then Obs.Observe('frne', 'noerr') else Obs.Observe('frne', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gb_frgt(R, S) then Obs.Observe('frgt', 'noerr') else Obs.Observe('frgt', GetLastErrorText() + '|' + GetLastErrorCode());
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
        S: Record "GTF Src";
    begin
        S.T := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        if T_gb_eq_temp(R, S) then Obs.Observe('eq', 'noerr') else Obs.Observe('eq', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gb_gt_temp(R, S) then Obs.Observe('gt', 'noerr') else Obs.Observe('gt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gb_range_temp(R, S) then Obs.Observe('range', 'noerr') else Obs.Observe('range', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gb_frne_get_temp(R, S) then Obs.Observe('frne_get', 'noerr') else Obs.Observe('frne_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gb_frgt_get_temp(R, S) then Obs.Observe('frgt_get', 'noerr') else Obs.Observe('frgt_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gb_frne_open_temp(R, S) then Obs.Observe('frne_open', 'noerr') else Obs.Observe('frne_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gb_frgt_open_temp(R, S) then Obs.Observe('frgt_open', 'noerr') else Obs.Observe('frgt_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'TMP:{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('gt', 'TMP:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Expect('range', 'TMP:{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frne_get', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt_get', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Expect('frne_open', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt_open', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Verify();
    end;

    [Test]
    procedure hex32()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        S: Record "GTF Src";
    begin
        S.T := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        Seed();
        Clear(R);
        if T_hex32_eq(R, S) then Obs.Observe('eq', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq', Err());
        ClearLastError();
        Clear(R);
        if T_hex32_ne(R, S) then Obs.Observe('ne', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne', Err());
        ClearLastError();
        Clear(R);
        if T_hex32_gt(R, S) then Obs.Observe('gt', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt', Err());
        ClearLastError();
        Clear(R);
        if T_hex32_range(R, S) then Obs.Observe('range', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range', Err());
        ClearLastError();
        if T_hex32_frne(R, S) then Obs.Observe('frne', 'noerr') else Obs.Observe('frne', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_hex32_frgt(R, S) then Obs.Observe('frgt', 'noerr') else Obs.Observe('frgt', GetLastErrorText() + '|' + GetLastErrorCode());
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
        S: Record "GTF Src";
    begin
        S.T := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        if T_hex32_eq_temp(R, S) then Obs.Observe('eq', 'noerr') else Obs.Observe('eq', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_hex32_gt_temp(R, S) then Obs.Observe('gt', 'noerr') else Obs.Observe('gt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_hex32_range_temp(R, S) then Obs.Observe('range', 'noerr') else Obs.Observe('range', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_hex32_frne_get_temp(R, S) then Obs.Observe('frne_get', 'noerr') else Obs.Observe('frne_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_hex32_frgt_get_temp(R, S) then Obs.Observe('frgt_get', 'noerr') else Obs.Observe('frgt_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_hex32_frne_open_temp(R, S) then Obs.Observe('frne_open', 'noerr') else Obs.Observe('frne_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_hex32_frgt_open_temp(R, S) then Obs.Observe('frgt_open', 'noerr') else Obs.Observe('frgt_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'TMP:{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('gt', 'TMP:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Expect('range', 'TMP:{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frne_get', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt_get', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Expect('frne_open', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt_open', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Verify();
    end;

    [Test]
    procedure low32()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        S: Record "GTF Src";
    begin
        S.T := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        Seed();
        Clear(R);
        if T_low32_eq(R, S) then Obs.Observe('eq', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq', Err());
        ClearLastError();
        Clear(R);
        if T_low32_ne(R, S) then Obs.Observe('ne', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne', Err());
        ClearLastError();
        Clear(R);
        if T_low32_gt(R, S) then Obs.Observe('gt', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt', Err());
        ClearLastError();
        Clear(R);
        if T_low32_range(R, S) then Obs.Observe('range', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range', Err());
        ClearLastError();
        if T_low32_frne(R, S) then Obs.Observe('frne', 'noerr') else Obs.Observe('frne', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_low32_frgt(R, S) then Obs.Observe('frgt', 'noerr') else Obs.Observe('frgt', GetLastErrorText() + '|' + GetLastErrorCode());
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
    procedure Temp_low32()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        S: Record "GTF Src";
    begin
        S.T := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        if T_low32_eq_temp(R, S) then Obs.Observe('eq', 'noerr') else Obs.Observe('eq', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_low32_gt_temp(R, S) then Obs.Observe('gt', 'noerr') else Obs.Observe('gt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_low32_range_temp(R, S) then Obs.Observe('range', 'noerr') else Obs.Observe('range', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_low32_frne_get_temp(R, S) then Obs.Observe('frne_get', 'noerr') else Obs.Observe('frne_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_low32_frgt_get_temp(R, S) then Obs.Observe('frgt_get', 'noerr') else Obs.Observe('frgt_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_low32_frne_open_temp(R, S) then Obs.Observe('frne_open', 'noerr') else Obs.Observe('frne_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_low32_frgt_open_temp(R, S) then Obs.Observe('frgt_open', 'noerr') else Obs.Observe('frgt_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'TMP:{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('gt', 'TMP:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Expect('range', 'TMP:{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frne_get', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt_get', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Expect('frne_open', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt_open', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Verify();
    end;

    [Test]
    procedure empty()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        S: Record "GTF Src";
    begin
        S.T := '';
        Seed();
        Clear(R);
        if T_empty_eq(R, S) then Obs.Observe('eq', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq', Err());
        ClearLastError();
        Clear(R);
        if T_empty_ne(R, S) then Obs.Observe('ne', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne', Err());
        ClearLastError();
        Clear(R);
        if T_empty_gt(R, S) then Obs.Observe('gt', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt', Err());
        ClearLastError();
        Clear(R);
        if T_empty_range(R, S) then Obs.Observe('range', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range', Err());
        ClearLastError();
        if T_empty_frne(R, S) then Obs.Observe('frne', 'noerr') else Obs.Observe('frne', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_empty_frgt(R, S) then Obs.Observe('frgt', 'noerr') else Obs.Observe('frgt', GetLastErrorText() + '|' + GetLastErrorCode());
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
        S: Record "GTF Src";
    begin
        S.T := '';
        if T_empty_eq_temp(R, S) then Obs.Observe('eq', 'noerr') else Obs.Observe('eq', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_empty_gt_temp(R, S) then Obs.Observe('gt', 'noerr') else Obs.Observe('gt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_empty_range_temp(R, S) then Obs.Observe('range', 'noerr') else Obs.Observe('range', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_empty_frne_get_temp(R, S) then Obs.Observe('frne_get', 'noerr') else Obs.Observe('frne_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_empty_frgt_get_temp(R, S) then Obs.Observe('frgt_get', 'noerr') else Obs.Observe('frgt_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_empty_frne_open_temp(R, S) then Obs.Observe('frne_open', 'noerr') else Obs.Observe('frne_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_empty_frgt_open_temp(R, S) then Obs.Observe('frgt_open', 'noerr') else Obs.Observe('frgt_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('gt', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('range', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frne_get', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frgt_get', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frne_open', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frgt_open', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Verify();
    end;

    [Test]
    procedure xy()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        S: Record "GTF Src";
    begin
        S.T := 'XY';
        Seed();
        Clear(R);
        if T_xy_eq(R, S) then Obs.Observe('eq', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq', Err());
        ClearLastError();
        Clear(R);
        if T_xy_ne(R, S) then Obs.Observe('ne', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne', Err());
        ClearLastError();
        Clear(R);
        if T_xy_gt(R, S) then Obs.Observe('gt', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt', Err());
        ClearLastError();
        Clear(R);
        if T_xy_range(R, S) then Obs.Observe('range', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range', Err());
        ClearLastError();
        if T_xy_frne(R, S) then Obs.Observe('frne', 'noerr') else Obs.Observe('frne', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_xy_frgt(R, S) then Obs.Observe('frgt', 'noerr') else Obs.Observe('frgt', GetLastErrorText() + '|' + GetLastErrorCode());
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
        S: Record "GTF Src";
    begin
        S.T := 'XY';
        if T_xy_eq_temp(R, S) then Obs.Observe('eq', 'noerr') else Obs.Observe('eq', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_xy_gt_temp(R, S) then Obs.Observe('gt', 'noerr') else Obs.Observe('gt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_xy_range_temp(R, S) then Obs.Observe('range', 'noerr') else Obs.Observe('range', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_xy_frne_get_temp(R, S) then Obs.Observe('frne_get', 'noerr') else Obs.Observe('frne_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_xy_frgt_get_temp(R, S) then Obs.Observe('frgt_get', 'noerr') else Obs.Observe('frgt_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_xy_frne_open_temp(R, S) then Obs.Observe('frne_open', 'noerr') else Obs.Observe('frne_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_xy_frgt_open_temp(R, S) then Obs.Observe('frgt_open', 'noerr') else Obs.Observe('frgt_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('gt', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('range', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frne_get', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frgt_get', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frne_open', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frgt_open', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Verify();
    end;
}

codeunit 97137 "GTF Code Field Tests"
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
        exit('E: ' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    [TryFunction]
    local procedure T_gb_eq(var R: Record "GTF Row"; var S: Record "GTF Src")
    begin
        R.SetFilter(G, '%1', S.C);
    end;

    [TryFunction]
    local procedure T_gb_ne(var R: Record "GTF Row"; var S: Record "GTF Src")
    begin
        R.SetFilter(G, '<>%1', S.C);
    end;

    [TryFunction]
    local procedure T_gb_gt(var R: Record "GTF Row"; var S: Record "GTF Src")
    begin
        R.SetFilter(G, '>%1', S.C);
    end;

    [TryFunction]
    local procedure T_gb_range(var R: Record "GTF Row"; var S: Record "GTF Src")
    begin
        R.SetRange(G, S.C);
    end;

    [TryFunction]
    local procedure T_gb_frne(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', S.C);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_gb_frgt(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', S.C);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_hex32_eq(var R: Record "GTF Row"; var S: Record "GTF Src")
    begin
        R.SetFilter(G, '%1', S.C);
    end;

    [TryFunction]
    local procedure T_hex32_ne(var R: Record "GTF Row"; var S: Record "GTF Src")
    begin
        R.SetFilter(G, '<>%1', S.C);
    end;

    [TryFunction]
    local procedure T_hex32_gt(var R: Record "GTF Row"; var S: Record "GTF Src")
    begin
        R.SetFilter(G, '>%1', S.C);
    end;

    [TryFunction]
    local procedure T_hex32_range(var R: Record "GTF Row"; var S: Record "GTF Src")
    begin
        R.SetRange(G, S.C);
    end;

    [TryFunction]
    local procedure T_hex32_frne(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', S.C);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_hex32_frgt(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', S.C);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_low32_eq(var R: Record "GTF Row"; var S: Record "GTF Src")
    begin
        R.SetFilter(G, '%1', S.C);
    end;

    [TryFunction]
    local procedure T_low32_ne(var R: Record "GTF Row"; var S: Record "GTF Src")
    begin
        R.SetFilter(G, '<>%1', S.C);
    end;

    [TryFunction]
    local procedure T_low32_gt(var R: Record "GTF Row"; var S: Record "GTF Src")
    begin
        R.SetFilter(G, '>%1', S.C);
    end;

    [TryFunction]
    local procedure T_low32_range(var R: Record "GTF Row"; var S: Record "GTF Src")
    begin
        R.SetRange(G, S.C);
    end;

    [TryFunction]
    local procedure T_low32_frne(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', S.C);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_low32_frgt(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', S.C);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_empty_eq(var R: Record "GTF Row"; var S: Record "GTF Src")
    begin
        R.SetFilter(G, '%1', S.C);
    end;

    [TryFunction]
    local procedure T_empty_ne(var R: Record "GTF Row"; var S: Record "GTF Src")
    begin
        R.SetFilter(G, '<>%1', S.C);
    end;

    [TryFunction]
    local procedure T_empty_gt(var R: Record "GTF Row"; var S: Record "GTF Src")
    begin
        R.SetFilter(G, '>%1', S.C);
    end;

    [TryFunction]
    local procedure T_empty_range(var R: Record "GTF Row"; var S: Record "GTF Src")
    begin
        R.SetRange(G, S.C);
    end;

    [TryFunction]
    local procedure T_empty_frne(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', S.C);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_empty_frgt(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', S.C);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_xy_eq(var R: Record "GTF Row"; var S: Record "GTF Src")
    begin
        R.SetFilter(G, '%1', S.C);
    end;

    [TryFunction]
    local procedure T_xy_ne(var R: Record "GTF Row"; var S: Record "GTF Src")
    begin
        R.SetFilter(G, '<>%1', S.C);
    end;

    [TryFunction]
    local procedure T_xy_gt(var R: Record "GTF Row"; var S: Record "GTF Src")
    begin
        R.SetFilter(G, '>%1', S.C);
    end;

    [TryFunction]
    local procedure T_xy_range(var R: Record "GTF Row"; var S: Record "GTF Src")
    begin
        R.SetRange(G, S.C);
    end;

    [TryFunction]
    local procedure T_xy_frne(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', S.C);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_xy_frgt(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', S.C);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_gb_eq_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '%1', S.C);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_gb_gt_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '>%1', S.C);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_gb_range_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetRange(G, S.C);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_gb_frne_get_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('<>%1', S.C);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_gb_frgt_get_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('>%1', S.C);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_gb_frne_open_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('<>%1', S.C);
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_gb_frgt_open_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('>%1', S.C);
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_hex32_eq_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '%1', S.C);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_hex32_gt_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '>%1', S.C);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_hex32_range_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetRange(G, S.C);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_hex32_frne_get_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('<>%1', S.C);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_hex32_frgt_get_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('>%1', S.C);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_hex32_frne_open_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('<>%1', S.C);
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_hex32_frgt_open_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('>%1', S.C);
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_low32_eq_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '%1', S.C);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_low32_gt_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '>%1', S.C);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_low32_range_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetRange(G, S.C);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_low32_frne_get_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('<>%1', S.C);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_low32_frgt_get_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('>%1', S.C);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_low32_frne_open_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('<>%1', S.C);
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_low32_frgt_open_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('>%1', S.C);
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_empty_eq_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '%1', S.C);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_empty_gt_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '>%1', S.C);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_empty_range_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetRange(G, S.C);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_empty_frne_get_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('<>%1', S.C);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_empty_frgt_get_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('>%1', S.C);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_empty_frne_open_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('<>%1', S.C);
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_empty_frgt_open_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('>%1', S.C);
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_xy_eq_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '%1', S.C);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_xy_gt_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '>%1', S.C);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_xy_range_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetRange(G, S.C);
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_xy_frne_get_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('<>%1', S.C);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_xy_frgt_get_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('>%1', S.C);
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_xy_frne_open_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('<>%1', S.C);
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_xy_frgt_open_temp(var R: Record "GTF Row"; var S: Record "GTF Src")
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('>%1', S.C);
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [Test]
    procedure gb()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        S: Record "GTF Src";
    begin
        S.C := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        Seed();
        Clear(R);
        if T_gb_eq(R, S) then Obs.Observe('eq', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq', Err());
        ClearLastError();
        Clear(R);
        if T_gb_ne(R, S) then Obs.Observe('ne', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne', Err());
        ClearLastError();
        Clear(R);
        if T_gb_gt(R, S) then Obs.Observe('gt', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt', Err());
        ClearLastError();
        Clear(R);
        if T_gb_range(R, S) then Obs.Observe('range', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range', Err());
        ClearLastError();
        if T_gb_frne(R, S) then Obs.Observe('frne', 'noerr') else Obs.Observe('frne', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gb_frgt(R, S) then Obs.Observe('frgt', 'noerr') else Obs.Observe('frgt', GetLastErrorText() + '|' + GetLastErrorCode());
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
        S: Record "GTF Src";
    begin
        S.C := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        if T_gb_eq_temp(R, S) then Obs.Observe('eq', 'noerr') else Obs.Observe('eq', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gb_gt_temp(R, S) then Obs.Observe('gt', 'noerr') else Obs.Observe('gt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gb_range_temp(R, S) then Obs.Observe('range', 'noerr') else Obs.Observe('range', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gb_frne_get_temp(R, S) then Obs.Observe('frne_get', 'noerr') else Obs.Observe('frne_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gb_frgt_get_temp(R, S) then Obs.Observe('frgt_get', 'noerr') else Obs.Observe('frgt_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gb_frne_open_temp(R, S) then Obs.Observe('frne_open', 'noerr') else Obs.Observe('frne_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gb_frgt_open_temp(R, S) then Obs.Observe('frgt_open', 'noerr') else Obs.Observe('frgt_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'TMP:{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('gt', 'TMP:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Expect('range', 'TMP:{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frne_get', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt_get', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Expect('frne_open', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt_open', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Verify();
    end;

    [Test]
    procedure hex32()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        S: Record "GTF Src";
    begin
        S.C := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        Seed();
        Clear(R);
        if T_hex32_eq(R, S) then Obs.Observe('eq', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq', Err());
        ClearLastError();
        Clear(R);
        if T_hex32_ne(R, S) then Obs.Observe('ne', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne', Err());
        ClearLastError();
        Clear(R);
        if T_hex32_gt(R, S) then Obs.Observe('gt', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt', Err());
        ClearLastError();
        Clear(R);
        if T_hex32_range(R, S) then Obs.Observe('range', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range', Err());
        ClearLastError();
        if T_hex32_frne(R, S) then Obs.Observe('frne', 'noerr') else Obs.Observe('frne', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_hex32_frgt(R, S) then Obs.Observe('frgt', 'noerr') else Obs.Observe('frgt', GetLastErrorText() + '|' + GetLastErrorCode());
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
        S: Record "GTF Src";
    begin
        S.C := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        if T_hex32_eq_temp(R, S) then Obs.Observe('eq', 'noerr') else Obs.Observe('eq', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_hex32_gt_temp(R, S) then Obs.Observe('gt', 'noerr') else Obs.Observe('gt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_hex32_range_temp(R, S) then Obs.Observe('range', 'noerr') else Obs.Observe('range', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_hex32_frne_get_temp(R, S) then Obs.Observe('frne_get', 'noerr') else Obs.Observe('frne_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_hex32_frgt_get_temp(R, S) then Obs.Observe('frgt_get', 'noerr') else Obs.Observe('frgt_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_hex32_frne_open_temp(R, S) then Obs.Observe('frne_open', 'noerr') else Obs.Observe('frne_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_hex32_frgt_open_temp(R, S) then Obs.Observe('frgt_open', 'noerr') else Obs.Observe('frgt_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'TMP:{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('gt', 'TMP:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Expect('range', 'TMP:{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frne_get', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt_get', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Expect('frne_open', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt_open', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Verify();
    end;

    [Test]
    procedure low32()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        S: Record "GTF Src";
    begin
        S.C := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        Seed();
        Clear(R);
        if T_low32_eq(R, S) then Obs.Observe('eq', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq', Err());
        ClearLastError();
        Clear(R);
        if T_low32_ne(R, S) then Obs.Observe('ne', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne', Err());
        ClearLastError();
        Clear(R);
        if T_low32_gt(R, S) then Obs.Observe('gt', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt', Err());
        ClearLastError();
        Clear(R);
        if T_low32_range(R, S) then Obs.Observe('range', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range', Err());
        ClearLastError();
        if T_low32_frne(R, S) then Obs.Observe('frne', 'noerr') else Obs.Observe('frne', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_low32_frgt(R, S) then Obs.Observe('frgt', 'noerr') else Obs.Observe('frgt', GetLastErrorText() + '|' + GetLastErrorCode());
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
    procedure Temp_low32()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        S: Record "GTF Src";
    begin
        S.C := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        if T_low32_eq_temp(R, S) then Obs.Observe('eq', 'noerr') else Obs.Observe('eq', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_low32_gt_temp(R, S) then Obs.Observe('gt', 'noerr') else Obs.Observe('gt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_low32_range_temp(R, S) then Obs.Observe('range', 'noerr') else Obs.Observe('range', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_low32_frne_get_temp(R, S) then Obs.Observe('frne_get', 'noerr') else Obs.Observe('frne_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_low32_frgt_get_temp(R, S) then Obs.Observe('frgt_get', 'noerr') else Obs.Observe('frgt_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_low32_frne_open_temp(R, S) then Obs.Observe('frne_open', 'noerr') else Obs.Observe('frne_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_low32_frgt_open_temp(R, S) then Obs.Observe('frgt_open', 'noerr') else Obs.Observe('frgt_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'TMP:{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('gt', 'TMP:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Expect('range', 'TMP:{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frne_get', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt_get', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Expect('frne_open', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt_open', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Verify();
    end;

    [Test]
    procedure empty()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        S: Record "GTF Src";
    begin
        S.C := '';
        Seed();
        Clear(R);
        if T_empty_eq(R, S) then Obs.Observe('eq', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq', Err());
        ClearLastError();
        Clear(R);
        if T_empty_ne(R, S) then Obs.Observe('ne', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne', Err());
        ClearLastError();
        Clear(R);
        if T_empty_gt(R, S) then Obs.Observe('gt', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt', Err());
        ClearLastError();
        Clear(R);
        if T_empty_range(R, S) then Obs.Observe('range', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range', Err());
        ClearLastError();
        if T_empty_frne(R, S) then Obs.Observe('frne', 'noerr') else Obs.Observe('frne', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_empty_frgt(R, S) then Obs.Observe('frgt', 'noerr') else Obs.Observe('frgt', GetLastErrorText() + '|' + GetLastErrorCode());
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
        S: Record "GTF Src";
    begin
        S.C := '';
        if T_empty_eq_temp(R, S) then Obs.Observe('eq', 'noerr') else Obs.Observe('eq', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_empty_gt_temp(R, S) then Obs.Observe('gt', 'noerr') else Obs.Observe('gt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_empty_range_temp(R, S) then Obs.Observe('range', 'noerr') else Obs.Observe('range', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_empty_frne_get_temp(R, S) then Obs.Observe('frne_get', 'noerr') else Obs.Observe('frne_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_empty_frgt_get_temp(R, S) then Obs.Observe('frgt_get', 'noerr') else Obs.Observe('frgt_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_empty_frne_open_temp(R, S) then Obs.Observe('frne_open', 'noerr') else Obs.Observe('frne_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_empty_frgt_open_temp(R, S) then Obs.Observe('frgt_open', 'noerr') else Obs.Observe('frgt_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('gt', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('range', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frne_get', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frgt_get', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frne_open', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frgt_open', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Verify();
    end;

    [Test]
    procedure xy()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
        S: Record "GTF Src";
    begin
        S.C := 'XY';
        Seed();
        Clear(R);
        if T_xy_eq(R, S) then Obs.Observe('eq', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq', Err());
        ClearLastError();
        Clear(R);
        if T_xy_ne(R, S) then Obs.Observe('ne', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne', Err());
        ClearLastError();
        Clear(R);
        if T_xy_gt(R, S) then Obs.Observe('gt', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt', Err());
        ClearLastError();
        Clear(R);
        if T_xy_range(R, S) then Obs.Observe('range', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range', Err());
        ClearLastError();
        if T_xy_frne(R, S) then Obs.Observe('frne', 'noerr') else Obs.Observe('frne', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_xy_frgt(R, S) then Obs.Observe('frgt', 'noerr') else Obs.Observe('frgt', GetLastErrorText() + '|' + GetLastErrorCode());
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
        S: Record "GTF Src";
    begin
        S.C := 'XY';
        if T_xy_eq_temp(R, S) then Obs.Observe('eq', 'noerr') else Obs.Observe('eq', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_xy_gt_temp(R, S) then Obs.Observe('gt', 'noerr') else Obs.Observe('gt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_xy_range_temp(R, S) then Obs.Observe('range', 'noerr') else Obs.Observe('range', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_xy_frne_get_temp(R, S) then Obs.Observe('frne_get', 'noerr') else Obs.Observe('frne_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_xy_frgt_get_temp(R, S) then Obs.Observe('frgt_get', 'noerr') else Obs.Observe('frgt_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_xy_frne_open_temp(R, S) then Obs.Observe('frne_open', 'noerr') else Obs.Observe('frne_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_xy_frgt_open_temp(R, S) then Obs.Observe('frgt_open', 'noerr') else Obs.Observe('frgt_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('gt', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('range', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frne_get', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frgt_get', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frne_open', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frgt_open', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Verify();
    end;
}

codeunit 97138 "GTF Function Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        CurValue: Text;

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
        exit('E: ' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    local procedure Cur(): Text
    begin
        exit(CurValue);
    end;

    [TryFunction]
    local procedure T_gb_eq(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '%1', Cur());
    end;

    [TryFunction]
    local procedure T_gb_ne(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '<>%1', Cur());
    end;

    [TryFunction]
    local procedure T_gb_gt(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '>%1', Cur());
    end;

    [TryFunction]
    local procedure T_gb_range(var R: Record "GTF Row")
    begin
        R.SetRange(G, Cur());
    end;

    [TryFunction]
    local procedure T_gb_frne(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', Cur());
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
        F.SetFilter('>%1', Cur());
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_hex32_eq(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '%1', Cur());
    end;

    [TryFunction]
    local procedure T_hex32_ne(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '<>%1', Cur());
    end;

    [TryFunction]
    local procedure T_hex32_gt(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '>%1', Cur());
    end;

    [TryFunction]
    local procedure T_hex32_range(var R: Record "GTF Row")
    begin
        R.SetRange(G, Cur());
    end;

    [TryFunction]
    local procedure T_hex32_frne(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', Cur());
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
        F.SetFilter('>%1', Cur());
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_low32_eq(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '%1', Cur());
    end;

    [TryFunction]
    local procedure T_low32_ne(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '<>%1', Cur());
    end;

    [TryFunction]
    local procedure T_low32_gt(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '>%1', Cur());
    end;

    [TryFunction]
    local procedure T_low32_range(var R: Record "GTF Row")
    begin
        R.SetRange(G, Cur());
    end;

    [TryFunction]
    local procedure T_low32_frne(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', Cur());
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_low32_frgt(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', Cur());
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_empty_eq(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '%1', Cur());
    end;

    [TryFunction]
    local procedure T_empty_ne(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '<>%1', Cur());
    end;

    [TryFunction]
    local procedure T_empty_gt(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '>%1', Cur());
    end;

    [TryFunction]
    local procedure T_empty_range(var R: Record "GTF Row")
    begin
        R.SetRange(G, Cur());
    end;

    [TryFunction]
    local procedure T_empty_frne(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', Cur());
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
        F.SetFilter('>%1', Cur());
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_xy_eq(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '%1', Cur());
    end;

    [TryFunction]
    local procedure T_xy_ne(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '<>%1', Cur());
    end;

    [TryFunction]
    local procedure T_xy_gt(var R: Record "GTF Row")
    begin
        R.SetFilter(G, '>%1', Cur());
    end;

    [TryFunction]
    local procedure T_xy_range(var R: Record "GTF Row")
    begin
        R.SetRange(G, Cur());
    end;

    [TryFunction]
    local procedure T_xy_frne(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
    begin
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', Cur());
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
        F.SetFilter('>%1', Cur());
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_gb_eq_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '%1', Cur());
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_gb_gt_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '>%1', Cur());
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_gb_range_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetRange(G, Cur());
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_gb_frne_get_temp(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('<>%1', Cur());
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_gb_frgt_get_temp(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('>%1', Cur());
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_gb_frne_open_temp(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('<>%1', Cur());
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_gb_frgt_open_temp(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('>%1', Cur());
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_hex32_eq_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '%1', Cur());
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_hex32_gt_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '>%1', Cur());
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_hex32_range_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetRange(G, Cur());
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_hex32_frne_get_temp(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('<>%1', Cur());
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_hex32_frgt_get_temp(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('>%1', Cur());
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_hex32_frne_open_temp(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('<>%1', Cur());
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_hex32_frgt_open_temp(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('>%1', Cur());
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_low32_eq_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '%1', Cur());
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_low32_gt_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '>%1', Cur());
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_low32_range_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetRange(G, Cur());
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_low32_frne_get_temp(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('<>%1', Cur());
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_low32_frgt_get_temp(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('>%1', Cur());
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_low32_frne_open_temp(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('<>%1', Cur());
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_low32_frgt_open_temp(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('>%1', Cur());
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_empty_eq_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '%1', Cur());
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_empty_gt_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '>%1', Cur());
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_empty_range_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetRange(G, Cur());
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_empty_frne_get_temp(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('<>%1', Cur());
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_empty_frgt_get_temp(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('>%1', Cur());
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_empty_frne_open_temp(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('<>%1', Cur());
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_empty_frgt_open_temp(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('>%1', Cur());
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_xy_eq_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '%1', Cur());
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_xy_gt_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '>%1', Cur());
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_xy_range_temp(var R: Record "GTF Row")
    var
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetRange(G, Cur());
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_xy_frne_get_temp(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('<>%1', Cur());
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_xy_frgt_get_temp(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('>%1', Cur());
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_xy_frne_open_temp(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('<>%1', Cur());
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_xy_frgt_open_temp(var R: Record "GTF Row")
    var
        RR: RecordRef;
        F1: FieldRef;
        F8: FieldRef;
        Gd: Guid;
    begin
        RR.Open(97970, true);
        F1 := RR.Field(1);
        F8 := RR.Field(8);
        RR.Init();
        F1.Value := 1;
        RR.Insert();
        RR.Init();
        F1.Value := 2;
        Evaluate(Gd, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        F8.Value := Gd;
        RR.Insert();
        F8.SetFilter('>%1', Cur());
        Error('FR:%1 n=%2', F8.GetFilter(), RR.Count());
    end;

    [Test]
    procedure gb()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        CurValue := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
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
        CurValue := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        if T_gb_eq_temp(R) then Obs.Observe('eq', 'noerr') else Obs.Observe('eq', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gb_gt_temp(R) then Obs.Observe('gt', 'noerr') else Obs.Observe('gt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gb_range_temp(R) then Obs.Observe('range', 'noerr') else Obs.Observe('range', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gb_frne_get_temp(R) then Obs.Observe('frne_get', 'noerr') else Obs.Observe('frne_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gb_frgt_get_temp(R) then Obs.Observe('frgt_get', 'noerr') else Obs.Observe('frgt_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gb_frne_open_temp(R) then Obs.Observe('frne_open', 'noerr') else Obs.Observe('frne_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gb_frgt_open_temp(R) then Obs.Observe('frgt_open', 'noerr') else Obs.Observe('frgt_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'TMP:{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('gt', 'TMP:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Expect('range', 'TMP:{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frne_get', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt_get', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Expect('frne_open', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt_open', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Verify();
    end;

    [Test]
    procedure hex32()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        CurValue := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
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
        CurValue := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        if T_hex32_eq_temp(R) then Obs.Observe('eq', 'noerr') else Obs.Observe('eq', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_hex32_gt_temp(R) then Obs.Observe('gt', 'noerr') else Obs.Observe('gt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_hex32_range_temp(R) then Obs.Observe('range', 'noerr') else Obs.Observe('range', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_hex32_frne_get_temp(R) then Obs.Observe('frne_get', 'noerr') else Obs.Observe('frne_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_hex32_frgt_get_temp(R) then Obs.Observe('frgt_get', 'noerr') else Obs.Observe('frgt_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_hex32_frne_open_temp(R) then Obs.Observe('frne_open', 'noerr') else Obs.Observe('frne_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_hex32_frgt_open_temp(R) then Obs.Observe('frgt_open', 'noerr') else Obs.Observe('frgt_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'TMP:{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('gt', 'TMP:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Expect('range', 'TMP:{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frne_get', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt_get', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Expect('frne_open', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt_open', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Verify();
    end;

    [Test]
    procedure low32()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        CurValue := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        Seed();
        Clear(R);
        if T_low32_eq(R) then Obs.Observe('eq', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq', Err());
        ClearLastError();
        Clear(R);
        if T_low32_ne(R) then Obs.Observe('ne', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne', Err());
        ClearLastError();
        Clear(R);
        if T_low32_gt(R) then Obs.Observe('gt', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt', Err());
        ClearLastError();
        Clear(R);
        if T_low32_range(R) then Obs.Observe('range', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range', Err());
        ClearLastError();
        if T_low32_frne(R) then Obs.Observe('frne', 'noerr') else Obs.Observe('frne', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_low32_frgt(R) then Obs.Observe('frgt', 'noerr') else Obs.Observe('frgt', GetLastErrorText() + '|' + GetLastErrorCode());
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
    procedure Temp_low32()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        CurValue := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        if T_low32_eq_temp(R) then Obs.Observe('eq', 'noerr') else Obs.Observe('eq', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_low32_gt_temp(R) then Obs.Observe('gt', 'noerr') else Obs.Observe('gt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_low32_range_temp(R) then Obs.Observe('range', 'noerr') else Obs.Observe('range', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_low32_frne_get_temp(R) then Obs.Observe('frne_get', 'noerr') else Obs.Observe('frne_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_low32_frgt_get_temp(R) then Obs.Observe('frgt_get', 'noerr') else Obs.Observe('frgt_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_low32_frne_open_temp(R) then Obs.Observe('frne_open', 'noerr') else Obs.Observe('frne_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_low32_frgt_open_temp(R) then Obs.Observe('frgt_open', 'noerr') else Obs.Observe('frgt_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'TMP:{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('gt', 'TMP:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Expect('range', 'TMP:{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frne_get', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt_get', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Expect('frne_open', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt_open', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Verify();
    end;

    [Test]
    procedure empty()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        CurValue := '';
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
        CurValue := '';
        if T_empty_eq_temp(R) then Obs.Observe('eq', 'noerr') else Obs.Observe('eq', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_empty_gt_temp(R) then Obs.Observe('gt', 'noerr') else Obs.Observe('gt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_empty_range_temp(R) then Obs.Observe('range', 'noerr') else Obs.Observe('range', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_empty_frne_get_temp(R) then Obs.Observe('frne_get', 'noerr') else Obs.Observe('frne_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_empty_frgt_get_temp(R) then Obs.Observe('frgt_get', 'noerr') else Obs.Observe('frgt_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_empty_frne_open_temp(R) then Obs.Observe('frne_open', 'noerr') else Obs.Observe('frne_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_empty_frgt_open_temp(R) then Obs.Observe('frgt_open', 'noerr') else Obs.Observe('frgt_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('gt', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('range', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frne_get', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frgt_get', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frne_open', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frgt_open', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Verify();
    end;

    [Test]
    procedure xy()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        CurValue := 'XY';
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
        CurValue := 'XY';
        if T_xy_eq_temp(R) then Obs.Observe('eq', 'noerr') else Obs.Observe('eq', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_xy_gt_temp(R) then Obs.Observe('gt', 'noerr') else Obs.Observe('gt', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_xy_range_temp(R) then Obs.Observe('range', 'noerr') else Obs.Observe('range', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_xy_frne_get_temp(R) then Obs.Observe('frne_get', 'noerr') else Obs.Observe('frne_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_xy_frgt_get_temp(R) then Obs.Observe('frgt_get', 'noerr') else Obs.Observe('frgt_get', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_xy_frne_open_temp(R) then Obs.Observe('frne_open', 'noerr') else Obs.Observe('frne_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_xy_frgt_open_temp(R) then Obs.Observe('frgt_open', 'noerr') else Obs.Observe('frgt_open', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('gt', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('range', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frne_get', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frgt_get', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frne_open', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frgt_open', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Verify();
    end;
}

codeunit 97139 "GTF FieldRef Value Tests"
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
        exit('E: ' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    [TryFunction]
    local procedure T_gb_eq_t(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
    begin
        S.Id := 1;
        S.T := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        S.C := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        SR.GetTable(S);
        FR := SR.Field(2);
        R.SetFilter(G, '%1', FR.Value());
    end;

    [TryFunction]
    local procedure T_gb_ne_t(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
    begin
        S.Id := 1;
        S.T := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        S.C := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        SR.GetTable(S);
        FR := SR.Field(2);
        R.SetFilter(G, '<>%1', FR.Value());
    end;

    [TryFunction]
    local procedure T_gb_gt_t(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
    begin
        S.Id := 1;
        S.T := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        S.C := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        SR.GetTable(S);
        FR := SR.Field(2);
        R.SetFilter(G, '>%1', FR.Value());
    end;

    [TryFunction]
    local procedure T_gb_range_t(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
    begin
        S.Id := 1;
        S.T := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        S.C := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        SR.GetTable(S);
        FR := SR.Field(2);
        R.SetRange(G, FR.Value());
    end;

    [TryFunction]
    local procedure T_gb_eq_c(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
    begin
        S.Id := 1;
        S.T := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        S.C := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        SR.GetTable(S);
        FR := SR.Field(3);
        R.SetFilter(G, '%1', FR.Value());
    end;

    [TryFunction]
    local procedure T_gb_ne_c(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
    begin
        S.Id := 1;
        S.T := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        S.C := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        SR.GetTable(S);
        FR := SR.Field(3);
        R.SetFilter(G, '<>%1', FR.Value());
    end;

    [TryFunction]
    local procedure T_gb_gt_c(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
    begin
        S.Id := 1;
        S.T := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        S.C := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        SR.GetTable(S);
        FR := SR.Field(3);
        R.SetFilter(G, '>%1', FR.Value());
    end;

    [TryFunction]
    local procedure T_gb_range_c(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
    begin
        S.Id := 1;
        S.T := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        S.C := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        SR.GetTable(S);
        FR := SR.Field(3);
        R.SetRange(G, FR.Value());
    end;

    [TryFunction]
    local procedure T_gb_frne_t(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        RR: RecordRef;
        F: FieldRef;
    begin
        S.Id := 1;
        S.T := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        S.C := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        SR.GetTable(S);
        FR := SR.Field(2);
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', FR.Value());
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_gb_frgt_t(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        RR: RecordRef;
        F: FieldRef;
    begin
        S.Id := 1;
        S.T := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        S.C := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        SR.GetTable(S);
        FR := SR.Field(2);
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', FR.Value());
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_gb_frne_c(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        RR: RecordRef;
        F: FieldRef;
    begin
        S.Id := 1;
        S.T := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        S.C := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        SR.GetTable(S);
        FR := SR.Field(3);
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', FR.Value());
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_gb_frgt_c(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        RR: RecordRef;
        F: FieldRef;
    begin
        S.Id := 1;
        S.T := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        S.C := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        SR.GetTable(S);
        FR := SR.Field(3);
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', FR.Value());
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [Test]
    procedure Text_gb()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        Seed();
        Clear(R);
        if T_gb_eq_t(R) then Obs.Observe('eq_t', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq_t', Err());
        ClearLastError();
        Clear(R);
        if T_gb_ne_t(R) then Obs.Observe('ne_t', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne_t', Err());
        ClearLastError();
        Clear(R);
        if T_gb_gt_t(R) then Obs.Observe('gt_t', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt_t', Err());
        ClearLastError();
        Clear(R);
        if T_gb_range_t(R) then Obs.Observe('range_t', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range_t', Err());
        ClearLastError();
        if T_gb_frne_t(R) then Obs.Observe('frne_t', 'noerr') else Obs.Observe('frne_t', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gb_frgt_t(R) then Obs.Observe('frgt_t', 'noerr') else Obs.Observe('frgt_t', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq_t', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('ne_t', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('gt_t', 'ok: >{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0');
        Obs.Expect('range_t', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('frne_t', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt_t', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Verify();
    end;

    [Test]
    procedure Code_gb()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        Seed();
        Clear(R);
        if T_gb_eq_c(R) then Obs.Observe('eq_c', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq_c', Err());
        ClearLastError();
        Clear(R);
        if T_gb_ne_c(R) then Obs.Observe('ne_c', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne_c', Err());
        ClearLastError();
        Clear(R);
        if T_gb_gt_c(R) then Obs.Observe('gt_c', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt_c', Err());
        ClearLastError();
        Clear(R);
        if T_gb_range_c(R) then Obs.Observe('range_c', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range_c', Err());
        ClearLastError();
        if T_gb_frne_c(R) then Obs.Observe('frne_c', 'noerr') else Obs.Observe('frne_c', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gb_frgt_c(R) then Obs.Observe('frgt_c', 'noerr') else Obs.Observe('frgt_c', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq_c', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('ne_c', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('gt_c', 'ok: >{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0');
        Obs.Expect('range_c', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('frne_c', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt_c', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Verify();
    end;

    [TryFunction]
    local procedure T_gb_eq_t_temp(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        S.Id := 1;
        S.T := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        S.C := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        SR.GetTable(S);
        FR := SR.Field(2);
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '%1', FR.Value());
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_gb_ne_t_temp(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        S.Id := 1;
        S.T := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        S.C := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        SR.GetTable(S);
        FR := SR.Field(2);
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '<>%1', FR.Value());
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_gb_gt_t_temp(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        S.Id := 1;
        S.T := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        S.C := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        SR.GetTable(S);
        FR := SR.Field(2);
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '>%1', FR.Value());
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_gb_range_t_temp(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        S.Id := 1;
        S.T := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        S.C := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        SR.GetTable(S);
        FR := SR.Field(2);
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetRange(G, FR.Value());
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_gb_eq_c_temp(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        S.Id := 1;
        S.T := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        S.C := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        SR.GetTable(S);
        FR := SR.Field(3);
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '%1', FR.Value());
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_gb_ne_c_temp(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        S.Id := 1;
        S.T := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        S.C := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        SR.GetTable(S);
        FR := SR.Field(3);
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '<>%1', FR.Value());
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_gb_gt_c_temp(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        S.Id := 1;
        S.T := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        S.C := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        SR.GetTable(S);
        FR := SR.Field(3);
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '>%1', FR.Value());
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_gb_range_c_temp(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        S.Id := 1;
        S.T := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        S.C := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        SR.GetTable(S);
        FR := SR.Field(3);
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetRange(G, FR.Value());
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_gb_frne_t_temp(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        Tmp: Record "GTF Row" temporary;
        RR: RecordRef;
        F: FieldRef;
    begin
        S.Id := 1;
        S.T := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        S.C := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        SR.GetTable(S);
        FR := SR.Field(2);
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('<>%1', FR.Value());
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_gb_frgt_t_temp(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        Tmp: Record "GTF Row" temporary;
        RR: RecordRef;
        F: FieldRef;
    begin
        S.Id := 1;
        S.T := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        S.C := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        SR.GetTable(S);
        FR := SR.Field(2);
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('>%1', FR.Value());
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_gb_frne_c_temp(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        Tmp: Record "GTF Row" temporary;
        RR: RecordRef;
        F: FieldRef;
    begin
        S.Id := 1;
        S.T := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        S.C := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        SR.GetTable(S);
        FR := SR.Field(3);
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('<>%1', FR.Value());
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_gb_frgt_c_temp(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        Tmp: Record "GTF Row" temporary;
        RR: RecordRef;
        F: FieldRef;
    begin
        S.Id := 1;
        S.T := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        S.C := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        SR.GetTable(S);
        FR := SR.Field(3);
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('>%1', FR.Value());
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [Test]
    procedure TempText_gb()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        if T_gb_eq_t_temp(R) then Obs.Observe('eq_t', 'noerr') else Obs.Observe('eq_t', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gb_ne_t_temp(R) then Obs.Observe('ne_t', 'noerr') else Obs.Observe('ne_t', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gb_gt_t_temp(R) then Obs.Observe('gt_t', 'noerr') else Obs.Observe('gt_t', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gb_range_t_temp(R) then Obs.Observe('range_t', 'noerr') else Obs.Observe('range_t', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gb_frne_t_temp(R) then Obs.Observe('frne_t', 'noerr') else Obs.Observe('frne_t', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gb_frgt_t_temp(R) then Obs.Observe('frgt_t', 'noerr') else Obs.Observe('frgt_t', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq_t', 'TMP:{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('ne_t', 'TMP:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('gt_t', 'TMP:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Expect('range_t', 'TMP:{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frne_t', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt_t', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Verify();
    end;

    [Test]
    procedure TempCode_gb()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        if T_gb_eq_c_temp(R) then Obs.Observe('eq_c', 'noerr') else Obs.Observe('eq_c', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gb_ne_c_temp(R) then Obs.Observe('ne_c', 'noerr') else Obs.Observe('ne_c', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gb_gt_c_temp(R) then Obs.Observe('gt_c', 'noerr') else Obs.Observe('gt_c', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gb_range_c_temp(R) then Obs.Observe('range_c', 'noerr') else Obs.Observe('range_c', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gb_frne_c_temp(R) then Obs.Observe('frne_c', 'noerr') else Obs.Observe('frne_c', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_gb_frgt_c_temp(R) then Obs.Observe('frgt_c', 'noerr') else Obs.Observe('frgt_c', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq_c', 'TMP:{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('ne_c', 'TMP:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('gt_c', 'TMP:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Expect('range_c', 'TMP:{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frne_c', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt_c', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Verify();
    end;

    [TryFunction]
    local procedure T_hex32_eq_t(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
    begin
        S.Id := 1;
        S.T := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        S.C := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        SR.GetTable(S);
        FR := SR.Field(2);
        R.SetFilter(G, '%1', FR.Value());
    end;

    [TryFunction]
    local procedure T_hex32_ne_t(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
    begin
        S.Id := 1;
        S.T := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        S.C := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        SR.GetTable(S);
        FR := SR.Field(2);
        R.SetFilter(G, '<>%1', FR.Value());
    end;

    [TryFunction]
    local procedure T_hex32_gt_t(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
    begin
        S.Id := 1;
        S.T := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        S.C := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        SR.GetTable(S);
        FR := SR.Field(2);
        R.SetFilter(G, '>%1', FR.Value());
    end;

    [TryFunction]
    local procedure T_hex32_range_t(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
    begin
        S.Id := 1;
        S.T := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        S.C := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        SR.GetTable(S);
        FR := SR.Field(2);
        R.SetRange(G, FR.Value());
    end;

    [TryFunction]
    local procedure T_hex32_eq_c(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
    begin
        S.Id := 1;
        S.T := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        S.C := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        SR.GetTable(S);
        FR := SR.Field(3);
        R.SetFilter(G, '%1', FR.Value());
    end;

    [TryFunction]
    local procedure T_hex32_ne_c(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
    begin
        S.Id := 1;
        S.T := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        S.C := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        SR.GetTable(S);
        FR := SR.Field(3);
        R.SetFilter(G, '<>%1', FR.Value());
    end;

    [TryFunction]
    local procedure T_hex32_gt_c(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
    begin
        S.Id := 1;
        S.T := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        S.C := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        SR.GetTable(S);
        FR := SR.Field(3);
        R.SetFilter(G, '>%1', FR.Value());
    end;

    [TryFunction]
    local procedure T_hex32_range_c(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
    begin
        S.Id := 1;
        S.T := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        S.C := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        SR.GetTable(S);
        FR := SR.Field(3);
        R.SetRange(G, FR.Value());
    end;

    [TryFunction]
    local procedure T_hex32_frne_t(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        RR: RecordRef;
        F: FieldRef;
    begin
        S.Id := 1;
        S.T := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        S.C := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        SR.GetTable(S);
        FR := SR.Field(2);
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', FR.Value());
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_hex32_frgt_t(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        RR: RecordRef;
        F: FieldRef;
    begin
        S.Id := 1;
        S.T := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        S.C := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        SR.GetTable(S);
        FR := SR.Field(2);
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', FR.Value());
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_hex32_frne_c(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        RR: RecordRef;
        F: FieldRef;
    begin
        S.Id := 1;
        S.T := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        S.C := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        SR.GetTable(S);
        FR := SR.Field(3);
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', FR.Value());
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_hex32_frgt_c(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        RR: RecordRef;
        F: FieldRef;
    begin
        S.Id := 1;
        S.T := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        S.C := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        SR.GetTable(S);
        FR := SR.Field(3);
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', FR.Value());
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [Test]
    procedure Text_hex32()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        Seed();
        Clear(R);
        if T_hex32_eq_t(R) then Obs.Observe('eq_t', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq_t', Err());
        ClearLastError();
        Clear(R);
        if T_hex32_ne_t(R) then Obs.Observe('ne_t', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne_t', Err());
        ClearLastError();
        Clear(R);
        if T_hex32_gt_t(R) then Obs.Observe('gt_t', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt_t', Err());
        ClearLastError();
        Clear(R);
        if T_hex32_range_t(R) then Obs.Observe('range_t', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range_t', Err());
        ClearLastError();
        if T_hex32_frne_t(R) then Obs.Observe('frne_t', 'noerr') else Obs.Observe('frne_t', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_hex32_frgt_t(R) then Obs.Observe('frgt_t', 'noerr') else Obs.Observe('frgt_t', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq_t', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('ne_t', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('gt_t', 'ok: >{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0');
        Obs.Expect('range_t', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('frne_t', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt_t', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Verify();
    end;

    [Test]
    procedure Code_hex32()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        Seed();
        Clear(R);
        if T_hex32_eq_c(R) then Obs.Observe('eq_c', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq_c', Err());
        ClearLastError();
        Clear(R);
        if T_hex32_ne_c(R) then Obs.Observe('ne_c', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne_c', Err());
        ClearLastError();
        Clear(R);
        if T_hex32_gt_c(R) then Obs.Observe('gt_c', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt_c', Err());
        ClearLastError();
        Clear(R);
        if T_hex32_range_c(R) then Obs.Observe('range_c', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range_c', Err());
        ClearLastError();
        if T_hex32_frne_c(R) then Obs.Observe('frne_c', 'noerr') else Obs.Observe('frne_c', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_hex32_frgt_c(R) then Obs.Observe('frgt_c', 'noerr') else Obs.Observe('frgt_c', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq_c', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('ne_c', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('gt_c', 'ok: >{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0');
        Obs.Expect('range_c', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('frne_c', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt_c', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Verify();
    end;

    [TryFunction]
    local procedure T_hex32_eq_t_temp(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        S.Id := 1;
        S.T := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        S.C := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        SR.GetTable(S);
        FR := SR.Field(2);
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '%1', FR.Value());
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_hex32_ne_t_temp(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        S.Id := 1;
        S.T := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        S.C := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        SR.GetTable(S);
        FR := SR.Field(2);
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '<>%1', FR.Value());
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_hex32_gt_t_temp(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        S.Id := 1;
        S.T := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        S.C := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        SR.GetTable(S);
        FR := SR.Field(2);
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '>%1', FR.Value());
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_hex32_range_t_temp(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        S.Id := 1;
        S.T := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        S.C := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        SR.GetTable(S);
        FR := SR.Field(2);
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetRange(G, FR.Value());
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_hex32_eq_c_temp(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        S.Id := 1;
        S.T := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        S.C := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        SR.GetTable(S);
        FR := SR.Field(3);
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '%1', FR.Value());
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_hex32_ne_c_temp(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        S.Id := 1;
        S.T := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        S.C := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        SR.GetTable(S);
        FR := SR.Field(3);
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '<>%1', FR.Value());
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_hex32_gt_c_temp(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        S.Id := 1;
        S.T := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        S.C := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        SR.GetTable(S);
        FR := SR.Field(3);
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '>%1', FR.Value());
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_hex32_range_c_temp(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        S.Id := 1;
        S.T := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        S.C := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        SR.GetTable(S);
        FR := SR.Field(3);
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetRange(G, FR.Value());
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_hex32_frne_t_temp(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        Tmp: Record "GTF Row" temporary;
        RR: RecordRef;
        F: FieldRef;
    begin
        S.Id := 1;
        S.T := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        S.C := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        SR.GetTable(S);
        FR := SR.Field(2);
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('<>%1', FR.Value());
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_hex32_frgt_t_temp(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        Tmp: Record "GTF Row" temporary;
        RR: RecordRef;
        F: FieldRef;
    begin
        S.Id := 1;
        S.T := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        S.C := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        SR.GetTable(S);
        FR := SR.Field(2);
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('>%1', FR.Value());
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_hex32_frne_c_temp(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        Tmp: Record "GTF Row" temporary;
        RR: RecordRef;
        F: FieldRef;
    begin
        S.Id := 1;
        S.T := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        S.C := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        SR.GetTable(S);
        FR := SR.Field(3);
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('<>%1', FR.Value());
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_hex32_frgt_c_temp(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        Tmp: Record "GTF Row" temporary;
        RR: RecordRef;
        F: FieldRef;
    begin
        S.Id := 1;
        S.T := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        S.C := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        SR.GetTable(S);
        FR := SR.Field(3);
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('>%1', FR.Value());
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [Test]
    procedure TempText_hex32()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        if T_hex32_eq_t_temp(R) then Obs.Observe('eq_t', 'noerr') else Obs.Observe('eq_t', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_hex32_ne_t_temp(R) then Obs.Observe('ne_t', 'noerr') else Obs.Observe('ne_t', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_hex32_gt_t_temp(R) then Obs.Observe('gt_t', 'noerr') else Obs.Observe('gt_t', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_hex32_range_t_temp(R) then Obs.Observe('range_t', 'noerr') else Obs.Observe('range_t', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_hex32_frne_t_temp(R) then Obs.Observe('frne_t', 'noerr') else Obs.Observe('frne_t', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_hex32_frgt_t_temp(R) then Obs.Observe('frgt_t', 'noerr') else Obs.Observe('frgt_t', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq_t', 'TMP:{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('ne_t', 'TMP:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('gt_t', 'TMP:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Expect('range_t', 'TMP:{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frne_t', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt_t', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Verify();
    end;

    [Test]
    procedure TempCode_hex32()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        if T_hex32_eq_c_temp(R) then Obs.Observe('eq_c', 'noerr') else Obs.Observe('eq_c', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_hex32_ne_c_temp(R) then Obs.Observe('ne_c', 'noerr') else Obs.Observe('ne_c', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_hex32_gt_c_temp(R) then Obs.Observe('gt_c', 'noerr') else Obs.Observe('gt_c', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_hex32_range_c_temp(R) then Obs.Observe('range_c', 'noerr') else Obs.Observe('range_c', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_hex32_frne_c_temp(R) then Obs.Observe('frne_c', 'noerr') else Obs.Observe('frne_c', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_hex32_frgt_c_temp(R) then Obs.Observe('frgt_c', 'noerr') else Obs.Observe('frgt_c', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq_c', 'TMP:{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('ne_c', 'TMP:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('gt_c', 'TMP:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Expect('range_c', 'TMP:{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frne_c', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt_c', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Verify();
    end;

    [TryFunction]
    local procedure T_low32_eq_t(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
    begin
        S.Id := 1;
        S.T := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        S.C := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        SR.GetTable(S);
        FR := SR.Field(2);
        R.SetFilter(G, '%1', FR.Value());
    end;

    [TryFunction]
    local procedure T_low32_ne_t(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
    begin
        S.Id := 1;
        S.T := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        S.C := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        SR.GetTable(S);
        FR := SR.Field(2);
        R.SetFilter(G, '<>%1', FR.Value());
    end;

    [TryFunction]
    local procedure T_low32_gt_t(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
    begin
        S.Id := 1;
        S.T := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        S.C := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        SR.GetTable(S);
        FR := SR.Field(2);
        R.SetFilter(G, '>%1', FR.Value());
    end;

    [TryFunction]
    local procedure T_low32_range_t(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
    begin
        S.Id := 1;
        S.T := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        S.C := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        SR.GetTable(S);
        FR := SR.Field(2);
        R.SetRange(G, FR.Value());
    end;

    [TryFunction]
    local procedure T_low32_eq_c(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
    begin
        S.Id := 1;
        S.T := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        S.C := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        SR.GetTable(S);
        FR := SR.Field(3);
        R.SetFilter(G, '%1', FR.Value());
    end;

    [TryFunction]
    local procedure T_low32_ne_c(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
    begin
        S.Id := 1;
        S.T := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        S.C := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        SR.GetTable(S);
        FR := SR.Field(3);
        R.SetFilter(G, '<>%1', FR.Value());
    end;

    [TryFunction]
    local procedure T_low32_gt_c(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
    begin
        S.Id := 1;
        S.T := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        S.C := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        SR.GetTable(S);
        FR := SR.Field(3);
        R.SetFilter(G, '>%1', FR.Value());
    end;

    [TryFunction]
    local procedure T_low32_range_c(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
    begin
        S.Id := 1;
        S.T := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        S.C := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        SR.GetTable(S);
        FR := SR.Field(3);
        R.SetRange(G, FR.Value());
    end;

    [TryFunction]
    local procedure T_low32_frne_t(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        RR: RecordRef;
        F: FieldRef;
    begin
        S.Id := 1;
        S.T := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        S.C := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        SR.GetTable(S);
        FR := SR.Field(2);
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', FR.Value());
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_low32_frgt_t(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        RR: RecordRef;
        F: FieldRef;
    begin
        S.Id := 1;
        S.T := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        S.C := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        SR.GetTable(S);
        FR := SR.Field(2);
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', FR.Value());
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_low32_frne_c(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        RR: RecordRef;
        F: FieldRef;
    begin
        S.Id := 1;
        S.T := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        S.C := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        SR.GetTable(S);
        FR := SR.Field(3);
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', FR.Value());
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_low32_frgt_c(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        RR: RecordRef;
        F: FieldRef;
    begin
        S.Id := 1;
        S.T := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        S.C := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        SR.GetTable(S);
        FR := SR.Field(3);
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', FR.Value());
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [Test]
    procedure Text_low32()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        Seed();
        Clear(R);
        if T_low32_eq_t(R) then Obs.Observe('eq_t', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq_t', Err());
        ClearLastError();
        Clear(R);
        if T_low32_ne_t(R) then Obs.Observe('ne_t', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne_t', Err());
        ClearLastError();
        Clear(R);
        if T_low32_gt_t(R) then Obs.Observe('gt_t', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt_t', Err());
        ClearLastError();
        Clear(R);
        if T_low32_range_t(R) then Obs.Observe('range_t', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range_t', Err());
        ClearLastError();
        if T_low32_frne_t(R) then Obs.Observe('frne_t', 'noerr') else Obs.Observe('frne_t', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_low32_frgt_t(R) then Obs.Observe('frgt_t', 'noerr') else Obs.Observe('frgt_t', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq_t', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('ne_t', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('gt_t', 'ok: >{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0');
        Obs.Expect('range_t', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('frne_t', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt_t', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Verify();
    end;

    [Test]
    procedure Code_low32()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        Seed();
        Clear(R);
        if T_low32_eq_c(R) then Obs.Observe('eq_c', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq_c', Err());
        ClearLastError();
        Clear(R);
        if T_low32_ne_c(R) then Obs.Observe('ne_c', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne_c', Err());
        ClearLastError();
        Clear(R);
        if T_low32_gt_c(R) then Obs.Observe('gt_c', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt_c', Err());
        ClearLastError();
        Clear(R);
        if T_low32_range_c(R) then Obs.Observe('range_c', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range_c', Err());
        ClearLastError();
        if T_low32_frne_c(R) then Obs.Observe('frne_c', 'noerr') else Obs.Observe('frne_c', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_low32_frgt_c(R) then Obs.Observe('frgt_c', 'noerr') else Obs.Observe('frgt_c', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq_c', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('ne_c', 'ok: <>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('gt_c', 'ok: >{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0');
        Obs.Expect('range_c', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1');
        Obs.Expect('frne_c', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt_c', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Verify();
    end;

    [TryFunction]
    local procedure T_low32_eq_t_temp(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        S.Id := 1;
        S.T := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        S.C := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        SR.GetTable(S);
        FR := SR.Field(2);
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '%1', FR.Value());
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_low32_ne_t_temp(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        S.Id := 1;
        S.T := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        S.C := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        SR.GetTable(S);
        FR := SR.Field(2);
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '<>%1', FR.Value());
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_low32_gt_t_temp(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        S.Id := 1;
        S.T := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        S.C := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        SR.GetTable(S);
        FR := SR.Field(2);
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '>%1', FR.Value());
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_low32_range_t_temp(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        S.Id := 1;
        S.T := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        S.C := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        SR.GetTable(S);
        FR := SR.Field(2);
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetRange(G, FR.Value());
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_low32_eq_c_temp(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        S.Id := 1;
        S.T := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        S.C := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        SR.GetTable(S);
        FR := SR.Field(3);
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '%1', FR.Value());
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_low32_ne_c_temp(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        S.Id := 1;
        S.T := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        S.C := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        SR.GetTable(S);
        FR := SR.Field(3);
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '<>%1', FR.Value());
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_low32_gt_c_temp(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        S.Id := 1;
        S.T := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        S.C := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        SR.GetTable(S);
        FR := SR.Field(3);
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '>%1', FR.Value());
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_low32_range_c_temp(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        S.Id := 1;
        S.T := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        S.C := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        SR.GetTable(S);
        FR := SR.Field(3);
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetRange(G, FR.Value());
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_low32_frne_t_temp(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        Tmp: Record "GTF Row" temporary;
        RR: RecordRef;
        F: FieldRef;
    begin
        S.Id := 1;
        S.T := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        S.C := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        SR.GetTable(S);
        FR := SR.Field(2);
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('<>%1', FR.Value());
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_low32_frgt_t_temp(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        Tmp: Record "GTF Row" temporary;
        RR: RecordRef;
        F: FieldRef;
    begin
        S.Id := 1;
        S.T := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        S.C := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        SR.GetTable(S);
        FR := SR.Field(2);
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('>%1', FR.Value());
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_low32_frne_c_temp(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        Tmp: Record "GTF Row" temporary;
        RR: RecordRef;
        F: FieldRef;
    begin
        S.Id := 1;
        S.T := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        S.C := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        SR.GetTable(S);
        FR := SR.Field(3);
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('<>%1', FR.Value());
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_low32_frgt_c_temp(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        Tmp: Record "GTF Row" temporary;
        RR: RecordRef;
        F: FieldRef;
    begin
        S.Id := 1;
        S.T := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        S.C := '1f2e3d4c5b6a49788695a4b3c2d1e0f9';
        SR.GetTable(S);
        FR := SR.Field(3);
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('>%1', FR.Value());
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [Test]
    procedure TempText_low32()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        if T_low32_eq_t_temp(R) then Obs.Observe('eq_t', 'noerr') else Obs.Observe('eq_t', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_low32_ne_t_temp(R) then Obs.Observe('ne_t', 'noerr') else Obs.Observe('ne_t', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_low32_gt_t_temp(R) then Obs.Observe('gt_t', 'noerr') else Obs.Observe('gt_t', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_low32_range_t_temp(R) then Obs.Observe('range_t', 'noerr') else Obs.Observe('range_t', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_low32_frne_t_temp(R) then Obs.Observe('frne_t', 'noerr') else Obs.Observe('frne_t', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_low32_frgt_t_temp(R) then Obs.Observe('frgt_t', 'noerr') else Obs.Observe('frgt_t', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq_t', 'TMP:{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('ne_t', 'TMP:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('gt_t', 'TMP:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Expect('range_t', 'TMP:{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frne_t', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt_t', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Verify();
    end;

    [Test]
    procedure TempCode_low32()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        if T_low32_eq_c_temp(R) then Obs.Observe('eq_c', 'noerr') else Obs.Observe('eq_c', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_low32_ne_c_temp(R) then Obs.Observe('ne_c', 'noerr') else Obs.Observe('ne_c', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_low32_gt_c_temp(R) then Obs.Observe('gt_c', 'noerr') else Obs.Observe('gt_c', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_low32_range_c_temp(R) then Obs.Observe('range_c', 'noerr') else Obs.Observe('range_c', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_low32_frne_c_temp(R) then Obs.Observe('frne_c', 'noerr') else Obs.Observe('frne_c', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_low32_frgt_c_temp(R) then Obs.Observe('frgt_c', 'noerr') else Obs.Observe('frgt_c', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq_c', 'TMP:{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('ne_c', 'TMP:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('gt_c', 'TMP:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Expect('range_c', 'TMP:{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frne_c', 'FR:<>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=1|Dialog');
        Obs.Expect('frgt_c', 'FR:>{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} n=0|Dialog');
        Obs.Verify();
    end;

    [TryFunction]
    local procedure T_empty_eq_t(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
    begin
        S.Id := 1;
        S.T := '';
        S.C := '';
        SR.GetTable(S);
        FR := SR.Field(2);
        R.SetFilter(G, '%1', FR.Value());
    end;

    [TryFunction]
    local procedure T_empty_ne_t(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
    begin
        S.Id := 1;
        S.T := '';
        S.C := '';
        SR.GetTable(S);
        FR := SR.Field(2);
        R.SetFilter(G, '<>%1', FR.Value());
    end;

    [TryFunction]
    local procedure T_empty_gt_t(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
    begin
        S.Id := 1;
        S.T := '';
        S.C := '';
        SR.GetTable(S);
        FR := SR.Field(2);
        R.SetFilter(G, '>%1', FR.Value());
    end;

    [TryFunction]
    local procedure T_empty_range_t(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
    begin
        S.Id := 1;
        S.T := '';
        S.C := '';
        SR.GetTable(S);
        FR := SR.Field(2);
        R.SetRange(G, FR.Value());
    end;

    [TryFunction]
    local procedure T_empty_eq_c(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
    begin
        S.Id := 1;
        S.T := '';
        S.C := '';
        SR.GetTable(S);
        FR := SR.Field(3);
        R.SetFilter(G, '%1', FR.Value());
    end;

    [TryFunction]
    local procedure T_empty_ne_c(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
    begin
        S.Id := 1;
        S.T := '';
        S.C := '';
        SR.GetTable(S);
        FR := SR.Field(3);
        R.SetFilter(G, '<>%1', FR.Value());
    end;

    [TryFunction]
    local procedure T_empty_gt_c(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
    begin
        S.Id := 1;
        S.T := '';
        S.C := '';
        SR.GetTable(S);
        FR := SR.Field(3);
        R.SetFilter(G, '>%1', FR.Value());
    end;

    [TryFunction]
    local procedure T_empty_range_c(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
    begin
        S.Id := 1;
        S.T := '';
        S.C := '';
        SR.GetTable(S);
        FR := SR.Field(3);
        R.SetRange(G, FR.Value());
    end;

    [TryFunction]
    local procedure T_empty_frne_t(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        RR: RecordRef;
        F: FieldRef;
    begin
        S.Id := 1;
        S.T := '';
        S.C := '';
        SR.GetTable(S);
        FR := SR.Field(2);
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', FR.Value());
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_empty_frgt_t(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        RR: RecordRef;
        F: FieldRef;
    begin
        S.Id := 1;
        S.T := '';
        S.C := '';
        SR.GetTable(S);
        FR := SR.Field(2);
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', FR.Value());
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_empty_frne_c(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        RR: RecordRef;
        F: FieldRef;
    begin
        S.Id := 1;
        S.T := '';
        S.C := '';
        SR.GetTable(S);
        FR := SR.Field(3);
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', FR.Value());
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_empty_frgt_c(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        RR: RecordRef;
        F: FieldRef;
    begin
        S.Id := 1;
        S.T := '';
        S.C := '';
        SR.GetTable(S);
        FR := SR.Field(3);
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', FR.Value());
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [Test]
    procedure Text_empty()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        Seed();
        Clear(R);
        if T_empty_eq_t(R) then Obs.Observe('eq_t', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq_t', Err());
        ClearLastError();
        Clear(R);
        if T_empty_ne_t(R) then Obs.Observe('ne_t', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne_t', Err());
        ClearLastError();
        Clear(R);
        if T_empty_gt_t(R) then Obs.Observe('gt_t', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt_t', Err());
        ClearLastError();
        Clear(R);
        if T_empty_range_t(R) then Obs.Observe('range_t', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range_t', Err());
        ClearLastError();
        if T_empty_frne_t(R) then Obs.Observe('frne_t', 'noerr') else Obs.Observe('frne_t', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_empty_frgt_t(R) then Obs.Observe('frgt_t', 'noerr') else Obs.Observe('frgt_t', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq_t', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('ne_t', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('gt_t', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('range_t', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frne_t', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frgt_t', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Verify();
    end;

    [Test]
    procedure Code_empty()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        Seed();
        Clear(R);
        if T_empty_eq_c(R) then Obs.Observe('eq_c', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq_c', Err());
        ClearLastError();
        Clear(R);
        if T_empty_ne_c(R) then Obs.Observe('ne_c', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne_c', Err());
        ClearLastError();
        Clear(R);
        if T_empty_gt_c(R) then Obs.Observe('gt_c', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt_c', Err());
        ClearLastError();
        Clear(R);
        if T_empty_range_c(R) then Obs.Observe('range_c', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range_c', Err());
        ClearLastError();
        if T_empty_frne_c(R) then Obs.Observe('frne_c', 'noerr') else Obs.Observe('frne_c', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_empty_frgt_c(R) then Obs.Observe('frgt_c', 'noerr') else Obs.Observe('frgt_c', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq_c', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('ne_c', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('gt_c', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('range_c', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frne_c', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frgt_c', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Verify();
    end;

    [TryFunction]
    local procedure T_empty_eq_t_temp(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        S.Id := 1;
        S.T := '';
        S.C := '';
        SR.GetTable(S);
        FR := SR.Field(2);
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '%1', FR.Value());
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_empty_ne_t_temp(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        S.Id := 1;
        S.T := '';
        S.C := '';
        SR.GetTable(S);
        FR := SR.Field(2);
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '<>%1', FR.Value());
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_empty_gt_t_temp(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        S.Id := 1;
        S.T := '';
        S.C := '';
        SR.GetTable(S);
        FR := SR.Field(2);
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '>%1', FR.Value());
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_empty_range_t_temp(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        S.Id := 1;
        S.T := '';
        S.C := '';
        SR.GetTable(S);
        FR := SR.Field(2);
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetRange(G, FR.Value());
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_empty_eq_c_temp(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        S.Id := 1;
        S.T := '';
        S.C := '';
        SR.GetTable(S);
        FR := SR.Field(3);
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '%1', FR.Value());
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_empty_ne_c_temp(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        S.Id := 1;
        S.T := '';
        S.C := '';
        SR.GetTable(S);
        FR := SR.Field(3);
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '<>%1', FR.Value());
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_empty_gt_c_temp(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        S.Id := 1;
        S.T := '';
        S.C := '';
        SR.GetTable(S);
        FR := SR.Field(3);
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '>%1', FR.Value());
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_empty_range_c_temp(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        S.Id := 1;
        S.T := '';
        S.C := '';
        SR.GetTable(S);
        FR := SR.Field(3);
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetRange(G, FR.Value());
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_empty_frne_t_temp(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        Tmp: Record "GTF Row" temporary;
        RR: RecordRef;
        F: FieldRef;
    begin
        S.Id := 1;
        S.T := '';
        S.C := '';
        SR.GetTable(S);
        FR := SR.Field(2);
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('<>%1', FR.Value());
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_empty_frgt_t_temp(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        Tmp: Record "GTF Row" temporary;
        RR: RecordRef;
        F: FieldRef;
    begin
        S.Id := 1;
        S.T := '';
        S.C := '';
        SR.GetTable(S);
        FR := SR.Field(2);
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('>%1', FR.Value());
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_empty_frne_c_temp(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        Tmp: Record "GTF Row" temporary;
        RR: RecordRef;
        F: FieldRef;
    begin
        S.Id := 1;
        S.T := '';
        S.C := '';
        SR.GetTable(S);
        FR := SR.Field(3);
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('<>%1', FR.Value());
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_empty_frgt_c_temp(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        Tmp: Record "GTF Row" temporary;
        RR: RecordRef;
        F: FieldRef;
    begin
        S.Id := 1;
        S.T := '';
        S.C := '';
        SR.GetTable(S);
        FR := SR.Field(3);
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('>%1', FR.Value());
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [Test]
    procedure TempText_empty()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        if T_empty_eq_t_temp(R) then Obs.Observe('eq_t', 'noerr') else Obs.Observe('eq_t', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_empty_ne_t_temp(R) then Obs.Observe('ne_t', 'noerr') else Obs.Observe('ne_t', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_empty_gt_t_temp(R) then Obs.Observe('gt_t', 'noerr') else Obs.Observe('gt_t', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_empty_range_t_temp(R) then Obs.Observe('range_t', 'noerr') else Obs.Observe('range_t', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_empty_frne_t_temp(R) then Obs.Observe('frne_t', 'noerr') else Obs.Observe('frne_t', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_empty_frgt_t_temp(R) then Obs.Observe('frgt_t', 'noerr') else Obs.Observe('frgt_t', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq_t', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('ne_t', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('gt_t', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('range_t', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frne_t', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frgt_t', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Verify();
    end;

    [Test]
    procedure TempCode_empty()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        if T_empty_eq_c_temp(R) then Obs.Observe('eq_c', 'noerr') else Obs.Observe('eq_c', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_empty_ne_c_temp(R) then Obs.Observe('ne_c', 'noerr') else Obs.Observe('ne_c', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_empty_gt_c_temp(R) then Obs.Observe('gt_c', 'noerr') else Obs.Observe('gt_c', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_empty_range_c_temp(R) then Obs.Observe('range_c', 'noerr') else Obs.Observe('range_c', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_empty_frne_c_temp(R) then Obs.Observe('frne_c', 'noerr') else Obs.Observe('frne_c', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_empty_frgt_c_temp(R) then Obs.Observe('frgt_c', 'noerr') else Obs.Observe('frgt_c', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq_c', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('ne_c', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('gt_c', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('range_c', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frne_c', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frgt_c', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Verify();
    end;

    [TryFunction]
    local procedure T_xy_eq_t(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
    begin
        S.Id := 1;
        S.T := 'XY';
        S.C := 'XY';
        SR.GetTable(S);
        FR := SR.Field(2);
        R.SetFilter(G, '%1', FR.Value());
    end;

    [TryFunction]
    local procedure T_xy_ne_t(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
    begin
        S.Id := 1;
        S.T := 'XY';
        S.C := 'XY';
        SR.GetTable(S);
        FR := SR.Field(2);
        R.SetFilter(G, '<>%1', FR.Value());
    end;

    [TryFunction]
    local procedure T_xy_gt_t(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
    begin
        S.Id := 1;
        S.T := 'XY';
        S.C := 'XY';
        SR.GetTable(S);
        FR := SR.Field(2);
        R.SetFilter(G, '>%1', FR.Value());
    end;

    [TryFunction]
    local procedure T_xy_range_t(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
    begin
        S.Id := 1;
        S.T := 'XY';
        S.C := 'XY';
        SR.GetTable(S);
        FR := SR.Field(2);
        R.SetRange(G, FR.Value());
    end;

    [TryFunction]
    local procedure T_xy_eq_c(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
    begin
        S.Id := 1;
        S.T := 'XY';
        S.C := 'XY';
        SR.GetTable(S);
        FR := SR.Field(3);
        R.SetFilter(G, '%1', FR.Value());
    end;

    [TryFunction]
    local procedure T_xy_ne_c(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
    begin
        S.Id := 1;
        S.T := 'XY';
        S.C := 'XY';
        SR.GetTable(S);
        FR := SR.Field(3);
        R.SetFilter(G, '<>%1', FR.Value());
    end;

    [TryFunction]
    local procedure T_xy_gt_c(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
    begin
        S.Id := 1;
        S.T := 'XY';
        S.C := 'XY';
        SR.GetTable(S);
        FR := SR.Field(3);
        R.SetFilter(G, '>%1', FR.Value());
    end;

    [TryFunction]
    local procedure T_xy_range_c(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
    begin
        S.Id := 1;
        S.T := 'XY';
        S.C := 'XY';
        SR.GetTable(S);
        FR := SR.Field(3);
        R.SetRange(G, FR.Value());
    end;

    [TryFunction]
    local procedure T_xy_frne_t(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        RR: RecordRef;
        F: FieldRef;
    begin
        S.Id := 1;
        S.T := 'XY';
        S.C := 'XY';
        SR.GetTable(S);
        FR := SR.Field(2);
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', FR.Value());
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_xy_frgt_t(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        RR: RecordRef;
        F: FieldRef;
    begin
        S.Id := 1;
        S.T := 'XY';
        S.C := 'XY';
        SR.GetTable(S);
        FR := SR.Field(2);
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', FR.Value());
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_xy_frne_c(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        RR: RecordRef;
        F: FieldRef;
    begin
        S.Id := 1;
        S.T := 'XY';
        S.C := 'XY';
        SR.GetTable(S);
        FR := SR.Field(3);
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('<>%1', FR.Value());
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_xy_frgt_c(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        RR: RecordRef;
        F: FieldRef;
    begin
        S.Id := 1;
        S.T := 'XY';
        S.C := 'XY';
        SR.GetTable(S);
        FR := SR.Field(3);
        RR.Open(97970);
        F := RR.Field(8);
        F.SetFilter('>%1', FR.Value());
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [Test]
    procedure Text_xy()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        Seed();
        Clear(R);
        if T_xy_eq_t(R) then Obs.Observe('eq_t', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq_t', Err());
        ClearLastError();
        Clear(R);
        if T_xy_ne_t(R) then Obs.Observe('ne_t', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne_t', Err());
        ClearLastError();
        Clear(R);
        if T_xy_gt_t(R) then Obs.Observe('gt_t', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt_t', Err());
        ClearLastError();
        Clear(R);
        if T_xy_range_t(R) then Obs.Observe('range_t', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range_t', Err());
        ClearLastError();
        if T_xy_frne_t(R) then Obs.Observe('frne_t', 'noerr') else Obs.Observe('frne_t', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_xy_frgt_t(R) then Obs.Observe('frgt_t', 'noerr') else Obs.Observe('frgt_t', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq_t', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('ne_t', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('gt_t', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('range_t', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frne_t', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frgt_t', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Verify();
    end;

    [Test]
    procedure Code_xy()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        Seed();
        Clear(R);
        if T_xy_eq_c(R) then Obs.Observe('eq_c', Out(R.GetFilter(G), R.Count())) else Obs.Observe('eq_c', Err());
        ClearLastError();
        Clear(R);
        if T_xy_ne_c(R) then Obs.Observe('ne_c', Out(R.GetFilter(G), R.Count())) else Obs.Observe('ne_c', Err());
        ClearLastError();
        Clear(R);
        if T_xy_gt_c(R) then Obs.Observe('gt_c', Out(R.GetFilter(G), R.Count())) else Obs.Observe('gt_c', Err());
        ClearLastError();
        Clear(R);
        if T_xy_range_c(R) then Obs.Observe('range_c', Out(R.GetFilter(G), R.Count())) else Obs.Observe('range_c', Err());
        ClearLastError();
        if T_xy_frne_c(R) then Obs.Observe('frne_c', 'noerr') else Obs.Observe('frne_c', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_xy_frgt_c(R) then Obs.Observe('frgt_c', 'noerr') else Obs.Observe('frgt_c', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq_c', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('ne_c', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('gt_c', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('range_c', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frne_c', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frgt_c', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Verify();
    end;

    [TryFunction]
    local procedure T_xy_eq_t_temp(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        S.Id := 1;
        S.T := 'XY';
        S.C := 'XY';
        SR.GetTable(S);
        FR := SR.Field(2);
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '%1', FR.Value());
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_xy_ne_t_temp(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        S.Id := 1;
        S.T := 'XY';
        S.C := 'XY';
        SR.GetTable(S);
        FR := SR.Field(2);
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '<>%1', FR.Value());
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_xy_gt_t_temp(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        S.Id := 1;
        S.T := 'XY';
        S.C := 'XY';
        SR.GetTable(S);
        FR := SR.Field(2);
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '>%1', FR.Value());
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_xy_range_t_temp(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        S.Id := 1;
        S.T := 'XY';
        S.C := 'XY';
        SR.GetTable(S);
        FR := SR.Field(2);
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetRange(G, FR.Value());
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_xy_eq_c_temp(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        S.Id := 1;
        S.T := 'XY';
        S.C := 'XY';
        SR.GetTable(S);
        FR := SR.Field(3);
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '%1', FR.Value());
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_xy_ne_c_temp(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        S.Id := 1;
        S.T := 'XY';
        S.C := 'XY';
        SR.GetTable(S);
        FR := SR.Field(3);
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '<>%1', FR.Value());
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_xy_gt_c_temp(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        S.Id := 1;
        S.T := 'XY';
        S.C := 'XY';
        SR.GetTable(S);
        FR := SR.Field(3);
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetFilter(G, '>%1', FR.Value());
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_xy_range_c_temp(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        Tmp: Record "GTF Row" temporary;
    begin
        S.Id := 1;
        S.T := 'XY';
        S.C := 'XY';
        SR.GetTable(S);
        FR := SR.Field(3);
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        Tmp.SetRange(G, FR.Value());
        Error('TMP:%1 n=%2', Tmp.GetFilter(G), Tmp.Count());
    end;

    [TryFunction]
    local procedure T_xy_frne_t_temp(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        Tmp: Record "GTF Row" temporary;
        RR: RecordRef;
        F: FieldRef;
    begin
        S.Id := 1;
        S.T := 'XY';
        S.C := 'XY';
        SR.GetTable(S);
        FR := SR.Field(2);
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('<>%1', FR.Value());
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_xy_frgt_t_temp(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        Tmp: Record "GTF Row" temporary;
        RR: RecordRef;
        F: FieldRef;
    begin
        S.Id := 1;
        S.T := 'XY';
        S.C := 'XY';
        SR.GetTable(S);
        FR := SR.Field(2);
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('>%1', FR.Value());
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_xy_frne_c_temp(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        Tmp: Record "GTF Row" temporary;
        RR: RecordRef;
        F: FieldRef;
    begin
        S.Id := 1;
        S.T := 'XY';
        S.C := 'XY';
        SR.GetTable(S);
        FR := SR.Field(3);
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('<>%1', FR.Value());
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [TryFunction]
    local procedure T_xy_frgt_c_temp(var R: Record "GTF Row")
    var
        S: Record "GTF Src";
        SR: RecordRef;
        FR: FieldRef;
        Tmp: Record "GTF Row" temporary;
        RR: RecordRef;
        F: FieldRef;
    begin
        S.Id := 1;
        S.T := 'XY';
        S.C := 'XY';
        SR.GetTable(S);
        FR := SR.Field(3);
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Evaluate(Tmp.G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Tmp.Insert();
        RR.GetTable(Tmp);
        F := RR.Field(8);
        F.SetFilter('>%1', FR.Value());
        Error('FR:%1 n=%2', F.GetFilter(), RR.Count());
    end;

    [Test]
    procedure TempText_xy()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        if T_xy_eq_t_temp(R) then Obs.Observe('eq_t', 'noerr') else Obs.Observe('eq_t', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_xy_ne_t_temp(R) then Obs.Observe('ne_t', 'noerr') else Obs.Observe('ne_t', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_xy_gt_t_temp(R) then Obs.Observe('gt_t', 'noerr') else Obs.Observe('gt_t', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_xy_range_t_temp(R) then Obs.Observe('range_t', 'noerr') else Obs.Observe('range_t', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_xy_frne_t_temp(R) then Obs.Observe('frne_t', 'noerr') else Obs.Observe('frne_t', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_xy_frgt_t_temp(R) then Obs.Observe('frgt_t', 'noerr') else Obs.Observe('frgt_t', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq_t', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('ne_t', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('gt_t', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('range_t', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frne_t', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frgt_t', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Verify();
    end;

    [Test]
    procedure TempCode_xy()
    var
        Obs: Codeunit "Probe Observer";
        R: Record "GTF Row";
    begin
        if T_xy_eq_c_temp(R) then Obs.Observe('eq_c', 'noerr') else Obs.Observe('eq_c', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_xy_ne_c_temp(R) then Obs.Observe('ne_c', 'noerr') else Obs.Observe('ne_c', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_xy_gt_c_temp(R) then Obs.Observe('gt_c', 'noerr') else Obs.Observe('gt_c', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_xy_range_c_temp(R) then Obs.Observe('range_c', 'noerr') else Obs.Observe('range_c', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_xy_frne_c_temp(R) then Obs.Observe('frne_c', 'noerr') else Obs.Observe('frne_c', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        if T_xy_frgt_c_temp(R) then Obs.Observe('frgt_c', 'noerr') else Obs.Observe('frgt_c', GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
        Obs.Expect('eq_c', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('ne_c', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('gt_c', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('range_c', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frne_c', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Expect('frgt_c', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat');
        Obs.Verify();
    end;
}
