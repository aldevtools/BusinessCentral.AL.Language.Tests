// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-format-joker-integer-integer-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against a local BC 28.5 service tier. The corpus CI matrix confirms.
// BC 29 counts the DecimalPlaces beside AutoFormatType 10 and 11 with the expression omitted or blank (the four *_DP tests).
// BC versions: 27, 28, 29 (the AutoFormatType 1 settings on 28 and 29 only: below, BC rounds no amount field)
// Probe for al-runner issue 10643 (pull request 10661, review round 8): Format of a Decimal field in a length, for every
// setting of the field (DecimalPlaces forms; AutoFormatType 1, 2, 10, 11 with the expression omitted, blank or set, with and
// without DecimalPlaces), six values, format numbers 0 and 9 and a format string.
// An observation v<n> is one value (0, 12.3456, -12.3456, 1234567.891, 5, 0.5): for each length (0, text - 1, text,
// text + 1, 1, -(text + 1)) the results of format 0, 9 and the string, each in brackets, or !<error text>.
table 66268 "LT DMR Fld Matrix"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; NoDP; Decimal) { }
        field(3; DP0_0; Decimal) { DecimalPlaces = 0 : 0; }
        field(4; DP0_1; Decimal) { DecimalPlaces = 0 : 1; }
        field(5; DP0_2; Decimal) { DecimalPlaces = 0 : 2; }
        field(6; DP0_5; Decimal) { DecimalPlaces = 0 : 5; }
        field(7; DP1_1; Decimal) { DecimalPlaces = 1 : 1; }
        field(8; DP1_2; Decimal) { DecimalPlaces = 1 : 2; }
        field(9; DP1_5; Decimal) { DecimalPlaces = 1 : 5; }
        field(10; DP2_2; Decimal) { DecimalPlaces = 2 : 2; }
        field(11; DP2_3; Decimal) { DecimalPlaces = 2 : 3; }
        field(12; DP2_5; Decimal) { DecimalPlaces = 2 : 5; }
        field(13; DP3_3; Decimal) { DecimalPlaces = 3 : 3; }
        field(14; DP3_5; Decimal) { DecimalPlaces = 3 : 5; }
        field(15; DP5_5; Decimal) { DecimalPlaces = 5 : 5; }
        field(16; DP0_10; Decimal) { DecimalPlaces = 0 : 10; }
        field(17; DP2_; Decimal) { DecimalPlaces = 2:; }
        field(18; AF1_Om; Decimal) { AutoFormatType = 1; }
        field(19; AF1_Om_DP; Decimal) { AutoFormatType = 1; DecimalPlaces = 3 : 4; }
        field(20; AF1_Bl; Decimal) { AutoFormatType = 1; AutoFormatExpression = ''; }
        field(21; AF1_Bl_DP; Decimal) { AutoFormatType = 1; AutoFormatExpression = ''; DecimalPlaces = 3 : 4; }
        field(22; AF1_Va; Decimal) { AutoFormatType = 1; AutoFormatExpression = 'USD'; }
        field(23; AF1_Va_DP; Decimal) { AutoFormatType = 1; AutoFormatExpression = 'USD'; DecimalPlaces = 3 : 4; }
        field(24; AF2_Om; Decimal) { AutoFormatType = 2; }
        field(25; AF2_Om_DP; Decimal) { AutoFormatType = 2; DecimalPlaces = 3 : 4; }
        field(26; AF2_Bl; Decimal) { AutoFormatType = 2; AutoFormatExpression = ''; }
        field(27; AF2_Bl_DP; Decimal) { AutoFormatType = 2; AutoFormatExpression = ''; DecimalPlaces = 3 : 4; }
        field(28; AF2_Va; Decimal) { AutoFormatType = 2; AutoFormatExpression = 'USD'; }
        field(29; AF2_Va_DP; Decimal) { AutoFormatType = 2; AutoFormatExpression = 'USD'; DecimalPlaces = 3 : 4; }
        field(30; AF10_Om; Decimal) { AutoFormatType = 10; }
        field(31; AF10_Om_DP; Decimal) { AutoFormatType = 10; DecimalPlaces = 3 : 4; }
        field(32; AF10_Bl; Decimal) { AutoFormatType = 10; AutoFormatExpression = ''; }
        field(33; AF10_Bl_DP; Decimal) { AutoFormatType = 10; AutoFormatExpression = ''; DecimalPlaces = 3 : 4; }
        field(34; AF10_Va; Decimal) { AutoFormatType = 10; AutoFormatExpression = '<Precision,1:1><Standard Format,0>'; }
        field(35; AF10_Va_DP; Decimal) { AutoFormatType = 10; AutoFormatExpression = '<Precision,1:1><Standard Format,0>'; DecimalPlaces = 3 : 4; }
        field(36; AF11_Om; Decimal) { AutoFormatType = 11; }
        field(37; AF11_Om_DP; Decimal) { AutoFormatType = 11; DecimalPlaces = 3 : 4; }
        field(38; AF11_Bl; Decimal) { AutoFormatType = 11; AutoFormatExpression = ''; }
        field(39; AF11_Bl_DP; Decimal) { AutoFormatType = 11; AutoFormatExpression = ''; DecimalPlaces = 3 : 4; }
        field(40; AF11_Va; Decimal) { AutoFormatType = 11; AutoFormatExpression = '<Precision,1:1><Standard Format,0>'; }
        field(41; AF11_Va_DP; Decimal) { AutoFormatType = 11; AutoFormatExpression = '<Precision,1:1><Standard Format,0>'; DecimalPlaces = 3 : 4; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 90898 "LT DMR Format Fld Matrix"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure T_NoDP_F0(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.NoDP, 0, 0));
        case Kind of
            0:
                Res := Format(Rec.NoDP, 0, 0);
            1:
                Res := Format(Rec.NoDP, L - 1, 0);
            2:
                Res := Format(Rec.NoDP, L, 0);
            3:
                Res := Format(Rec.NoDP, L + 1, 0);
            4:
                Res := Format(Rec.NoDP, 1, 0);
            5:
                Res := Format(Rec.NoDP, -(L + 1), 0);
        end;
    end;

    [TryFunction]
    local procedure T_NoDP_F9(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.NoDP, 0, 9));
        case Kind of
            0:
                Res := Format(Rec.NoDP, 0, 9);
            1:
                Res := Format(Rec.NoDP, L - 1, 9);
            2:
                Res := Format(Rec.NoDP, L, 9);
            3:
                Res := Format(Rec.NoDP, L + 1, 9);
            4:
                Res := Format(Rec.NoDP, 1, 9);
            5:
                Res := Format(Rec.NoDP, -(L + 1), 9);
        end;
    end;

    [TryFunction]
    local procedure T_NoDP_FS(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.NoDP, 0, '<Precision,2:2><Standard Format,0>'));
        case Kind of
            0:
                Res := Format(Rec.NoDP, 0, '<Precision,2:2><Standard Format,0>');
            1:
                Res := Format(Rec.NoDP, L - 1, '<Precision,2:2><Standard Format,0>');
            2:
                Res := Format(Rec.NoDP, L, '<Precision,2:2><Standard Format,0>');
            3:
                Res := Format(Rec.NoDP, L + 1, '<Precision,2:2><Standard Format,0>');
            4:
                Res := Format(Rec.NoDP, 1, '<Precision,2:2><Standard Format,0>');
            5:
                Res := Format(Rec.NoDP, -(L + 1), '<Precision,2:2><Standard Format,0>');
        end;
    end;

    [Test]
    procedure M_NoDP()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Matrix";
        Line: TextBuilder;
        Res: Text;
        K: Integer;
    begin
        Rec.NoDP := 0;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_NoDP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_NoDP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_NoDP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v0', Line.ToText());
        Rec.NoDP := 12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_NoDP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_NoDP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_NoDP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v1', Line.ToText());
        Rec.NoDP := -12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_NoDP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_NoDP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_NoDP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v2', Line.ToText());
        Rec.NoDP := 1234567.891;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_NoDP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_NoDP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_NoDP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v3', Line.ToText());
        Rec.NoDP := 5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_NoDP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_NoDP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_NoDP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v4', Line.ToText());
        Rec.NoDP := 0.5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_NoDP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_NoDP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_NoDP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v5', Line.ToText());
        Observer.Expect('v0', '[0]|[0]|[0.00]|[0]|[0]|[0.0]|[0]|[0]|[0.00]|[ 0]|[ 0]|[ 0.00]|[0]|[0]|[0]|[0]|[0]|[0.00]|');
        Observer.Expect('v1', '[12.3456]|[12.3456]|[12.35]|[12.345]|[12.345]|[12.3]|[12.3456]|[12.3456]|[12.35]|[ 12.3456]|[ 12.3456]|[ 12.35]|[1]|[1]|[1]|[12.3456]|[12.3456]|[12.35]|');
        Observer.Expect('v2', '[-12.3456]|[-12.3456]|[-12.35]|[-12.345]|[-12.345]|[-12.3]|[-12.3456]|[-12.3456]|[-12.35]|[ -12.3456]|[ -12.3456]|[ -12.35]|[-]|[-]|[-]|[-12.3456]|[-12.3456]|[-12.35]|');
        Observer.Expect('v3', '[1,234,567.891]|[1234567.891]|[1,234,567.89]|[1,234,567.89]|[1234567.89]|[1,234,567.8]|[1,234,567.891]|[1234567.891]|[1,234,567.89]|[ 1,234,567.891]|[ 1234567.891]|[ 1,234,567.89]|[1]|[1]|[1]|[1,234,567.891]|[1234567.891]|[1,234,567.89]|');
        Observer.Expect('v4', '[5]|[5]|[5.00]|[5]|[5]|[5.0]|[5]|[5]|[5.00]|[ 5]|[ 5]|[ 5.00]|[5]|[5]|[5]|[5]|[5]|[5.00]|');
        Observer.Expect('v5', '[0.5]|[0.5]|[0.50]|[0.]|[0.]|[0.5]|[0.5]|[0.5]|[0.50]|[ 0.5]|[ 0.5]|[ 0.50]|[0]|[0]|[0]|[0.5]|[0.5]|[0.50]|');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure T_DP0_0_F0(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.DP0_0, 0, 0));
        case Kind of
            0:
                Res := Format(Rec.DP0_0, 0, 0);
            1:
                Res := Format(Rec.DP0_0, L - 1, 0);
            2:
                Res := Format(Rec.DP0_0, L, 0);
            3:
                Res := Format(Rec.DP0_0, L + 1, 0);
            4:
                Res := Format(Rec.DP0_0, 1, 0);
            5:
                Res := Format(Rec.DP0_0, -(L + 1), 0);
        end;
    end;

    [TryFunction]
    local procedure T_DP0_0_F9(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.DP0_0, 0, 9));
        case Kind of
            0:
                Res := Format(Rec.DP0_0, 0, 9);
            1:
                Res := Format(Rec.DP0_0, L - 1, 9);
            2:
                Res := Format(Rec.DP0_0, L, 9);
            3:
                Res := Format(Rec.DP0_0, L + 1, 9);
            4:
                Res := Format(Rec.DP0_0, 1, 9);
            5:
                Res := Format(Rec.DP0_0, -(L + 1), 9);
        end;
    end;

    [TryFunction]
    local procedure T_DP0_0_FS(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.DP0_0, 0, '<Precision,2:2><Standard Format,0>'));
        case Kind of
            0:
                Res := Format(Rec.DP0_0, 0, '<Precision,2:2><Standard Format,0>');
            1:
                Res := Format(Rec.DP0_0, L - 1, '<Precision,2:2><Standard Format,0>');
            2:
                Res := Format(Rec.DP0_0, L, '<Precision,2:2><Standard Format,0>');
            3:
                Res := Format(Rec.DP0_0, L + 1, '<Precision,2:2><Standard Format,0>');
            4:
                Res := Format(Rec.DP0_0, 1, '<Precision,2:2><Standard Format,0>');
            5:
                Res := Format(Rec.DP0_0, -(L + 1), '<Precision,2:2><Standard Format,0>');
        end;
    end;

    [Test]
    procedure M_DP0_0()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Matrix";
        Line: TextBuilder;
        Res: Text;
        K: Integer;
    begin
        Rec.DP0_0 := 0;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP0_0_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP0_0_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP0_0_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v0', Line.ToText());
        Rec.DP0_0 := 12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP0_0_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP0_0_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP0_0_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v1', Line.ToText());
        Rec.DP0_0 := -12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP0_0_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP0_0_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP0_0_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v2', Line.ToText());
        Rec.DP0_0 := 1234567.891;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP0_0_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP0_0_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP0_0_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v3', Line.ToText());
        Rec.DP0_0 := 5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP0_0_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP0_0_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP0_0_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v4', Line.ToText());
        Rec.DP0_0 := 0.5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP0_0_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP0_0_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP0_0_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v5', Line.ToText());
        Observer.Expect('v0', '[0]|[0]|[0.00]|[0]|[0]|[0.0]|[0]|[0]|[0.00]|[ 0]|[ 0]|[ 0.00]|[0]|[0]|[0]|[0]|[0]|[0.00]|');
        Observer.Expect('v1', '[12]|[12]|[12.35]|[1]|[1]|[12.3]|[12]|[12]|[12.35]|[ 12]|[ 12]|[ 12.35]|[1]|[1]|[1]|[12]|[12]|[12.35]|');
        Observer.Expect('v2', '[-12]|[-12]|[-12.35]|[-1]|[-1]|[-12.3]|[-12]|[-12]|[-12.35]|[ -12]|[ -12]|[ -12.35]|[-]|[-]|[-]|[-12]|[-12]|[-12.35]|');
        Observer.Expect('v3', '[1,234,568]|[1234568]|[1,234,567.89]|[1,234,56]|[123456]|[1,234,567.8]|[1,234,568]|[1234568]|[1,234,567.89]|[ 1,234,568]|[ 1234568]|[ 1,234,567.89]|[1]|[1]|[1]|[1,234,568]|[1234568]|[1,234,567.89]|');
        Observer.Expect('v4', '[5]|[5]|[5.00]|[5]|[5]|[5.0]|[5]|[5]|[5.00]|[ 5]|[ 5]|[ 5.00]|[5]|[5]|[5]|[5]|[5]|[5.00]|');
        Observer.Expect('v5', '[1]|[1]|[0.50]|[1]|[1]|[0.5]|[1]|[1]|[0.50]|[ 1]|[ 1]|[ 0.50]|[1]|[1]|[0]|[1]|[1]|[0.50]|');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure T_DP0_1_F0(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.DP0_1, 0, 0));
        case Kind of
            0:
                Res := Format(Rec.DP0_1, 0, 0);
            1:
                Res := Format(Rec.DP0_1, L - 1, 0);
            2:
                Res := Format(Rec.DP0_1, L, 0);
            3:
                Res := Format(Rec.DP0_1, L + 1, 0);
            4:
                Res := Format(Rec.DP0_1, 1, 0);
            5:
                Res := Format(Rec.DP0_1, -(L + 1), 0);
        end;
    end;

    [TryFunction]
    local procedure T_DP0_1_F9(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.DP0_1, 0, 9));
        case Kind of
            0:
                Res := Format(Rec.DP0_1, 0, 9);
            1:
                Res := Format(Rec.DP0_1, L - 1, 9);
            2:
                Res := Format(Rec.DP0_1, L, 9);
            3:
                Res := Format(Rec.DP0_1, L + 1, 9);
            4:
                Res := Format(Rec.DP0_1, 1, 9);
            5:
                Res := Format(Rec.DP0_1, -(L + 1), 9);
        end;
    end;

    [TryFunction]
    local procedure T_DP0_1_FS(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.DP0_1, 0, '<Precision,2:2><Standard Format,0>'));
        case Kind of
            0:
                Res := Format(Rec.DP0_1, 0, '<Precision,2:2><Standard Format,0>');
            1:
                Res := Format(Rec.DP0_1, L - 1, '<Precision,2:2><Standard Format,0>');
            2:
                Res := Format(Rec.DP0_1, L, '<Precision,2:2><Standard Format,0>');
            3:
                Res := Format(Rec.DP0_1, L + 1, '<Precision,2:2><Standard Format,0>');
            4:
                Res := Format(Rec.DP0_1, 1, '<Precision,2:2><Standard Format,0>');
            5:
                Res := Format(Rec.DP0_1, -(L + 1), '<Precision,2:2><Standard Format,0>');
        end;
    end;

    [Test]
    procedure M_DP0_1()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Matrix";
        Line: TextBuilder;
        Res: Text;
        K: Integer;
    begin
        Rec.DP0_1 := 0;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP0_1_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP0_1_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP0_1_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v0', Line.ToText());
        Rec.DP0_1 := 12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP0_1_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP0_1_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP0_1_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v1', Line.ToText());
        Rec.DP0_1 := -12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP0_1_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP0_1_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP0_1_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v2', Line.ToText());
        Rec.DP0_1 := 1234567.891;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP0_1_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP0_1_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP0_1_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v3', Line.ToText());
        Rec.DP0_1 := 5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP0_1_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP0_1_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP0_1_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v4', Line.ToText());
        Rec.DP0_1 := 0.5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP0_1_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP0_1_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP0_1_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v5', Line.ToText());
        Observer.Expect('v0', '[0]|[0]|[0.00]|[0]|[0]|[0.0]|[0]|[0]|[0.00]|[ 0]|[ 0]|[ 0.00]|[0]|[0]|[0]|[0]|[0]|[0.00]|');
        Observer.Expect('v1', '[12.3]|[12.3]|[12.35]|[12.]|[12.]|[12.3]|[12.3]|[12.3]|[12.35]|[ 12.3]|[ 12.3]|[ 12.35]|[1]|[1]|[1]|[12.3]|[12.3]|[12.35]|');
        Observer.Expect('v2', '[-12.3]|[-12.3]|[-12.35]|[-12.]|[-12.]|[-12.3]|[-12.3]|[-12.3]|[-12.35]|[ -12.3]|[ -12.3]|[ -12.35]|[-]|[-]|[-]|[-12.3]|[-12.3]|[-12.35]|');
        Observer.Expect('v3', '[1,234,567.9]|[1234567.9]|[1,234,567.89]|[1,234,567.]|[1234567.]|[1,234,567.8]|[1,234,567.9]|[1234567.9]|[1,234,567.89]|[ 1,234,567.9]|[ 1234567.9]|[ 1,234,567.89]|[1]|[1]|[1]|[1,234,567.9]|[1234567.9]|[1,234,567.89]|');
        Observer.Expect('v4', '[5]|[5]|[5.00]|[5]|[5]|[5.0]|[5]|[5]|[5.00]|[ 5]|[ 5]|[ 5.00]|[5]|[5]|[5]|[5]|[5]|[5.00]|');
        Observer.Expect('v5', '[0.5]|[0.5]|[0.50]|[0.]|[0.]|[0.5]|[0.5]|[0.5]|[0.50]|[ 0.5]|[ 0.5]|[ 0.50]|[0]|[0]|[0]|[0.5]|[0.5]|[0.50]|');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure T_DP0_2_F0(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.DP0_2, 0, 0));
        case Kind of
            0:
                Res := Format(Rec.DP0_2, 0, 0);
            1:
                Res := Format(Rec.DP0_2, L - 1, 0);
            2:
                Res := Format(Rec.DP0_2, L, 0);
            3:
                Res := Format(Rec.DP0_2, L + 1, 0);
            4:
                Res := Format(Rec.DP0_2, 1, 0);
            5:
                Res := Format(Rec.DP0_2, -(L + 1), 0);
        end;
    end;

    [TryFunction]
    local procedure T_DP0_2_F9(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.DP0_2, 0, 9));
        case Kind of
            0:
                Res := Format(Rec.DP0_2, 0, 9);
            1:
                Res := Format(Rec.DP0_2, L - 1, 9);
            2:
                Res := Format(Rec.DP0_2, L, 9);
            3:
                Res := Format(Rec.DP0_2, L + 1, 9);
            4:
                Res := Format(Rec.DP0_2, 1, 9);
            5:
                Res := Format(Rec.DP0_2, -(L + 1), 9);
        end;
    end;

    [TryFunction]
    local procedure T_DP0_2_FS(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.DP0_2, 0, '<Precision,2:2><Standard Format,0>'));
        case Kind of
            0:
                Res := Format(Rec.DP0_2, 0, '<Precision,2:2><Standard Format,0>');
            1:
                Res := Format(Rec.DP0_2, L - 1, '<Precision,2:2><Standard Format,0>');
            2:
                Res := Format(Rec.DP0_2, L, '<Precision,2:2><Standard Format,0>');
            3:
                Res := Format(Rec.DP0_2, L + 1, '<Precision,2:2><Standard Format,0>');
            4:
                Res := Format(Rec.DP0_2, 1, '<Precision,2:2><Standard Format,0>');
            5:
                Res := Format(Rec.DP0_2, -(L + 1), '<Precision,2:2><Standard Format,0>');
        end;
    end;

    [Test]
    procedure M_DP0_2()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Matrix";
        Line: TextBuilder;
        Res: Text;
        K: Integer;
    begin
        Rec.DP0_2 := 0;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP0_2_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP0_2_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP0_2_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v0', Line.ToText());
        Rec.DP0_2 := 12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP0_2_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP0_2_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP0_2_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v1', Line.ToText());
        Rec.DP0_2 := -12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP0_2_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP0_2_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP0_2_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v2', Line.ToText());
        Rec.DP0_2 := 1234567.891;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP0_2_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP0_2_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP0_2_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v3', Line.ToText());
        Rec.DP0_2 := 5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP0_2_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP0_2_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP0_2_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v4', Line.ToText());
        Rec.DP0_2 := 0.5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP0_2_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP0_2_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP0_2_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v5', Line.ToText());
        Observer.Expect('v0', '[0]|[0]|[0.00]|[0]|[0]|[0.0]|[0]|[0]|[0.00]|[ 0]|[ 0]|[ 0.00]|[0]|[0]|[0]|[0]|[0]|[0.00]|');
        Observer.Expect('v1', '[12.35]|[12.35]|[12.35]|[12.3]|[12.3]|[12.3]|[12.35]|[12.35]|[12.35]|[ 12.35]|[ 12.35]|[ 12.35]|[1]|[1]|[1]|[12.35]|[12.35]|[12.35]|');
        Observer.Expect('v2', '[-12.35]|[-12.35]|[-12.35]|[-12.3]|[-12.3]|[-12.3]|[-12.35]|[-12.35]|[-12.35]|[ -12.35]|[ -12.35]|[ -12.35]|[-]|[-]|[-]|[-12.35]|[-12.35]|[-12.35]|');
        Observer.Expect('v3', '[1,234,567.89]|[1234567.89]|[1,234,567.89]|[1,234,567.8]|[1234567.8]|[1,234,567.8]|[1,234,567.89]|[1234567.89]|[1,234,567.89]|[ 1,234,567.89]|[ 1234567.89]|[ 1,234,567.89]|[1]|[1]|[1]|[1,234,567.89]|[1234567.89]|[1,234,567.89]|');
        Observer.Expect('v4', '[5]|[5]|[5.00]|[5]|[5]|[5.0]|[5]|[5]|[5.00]|[ 5]|[ 5]|[ 5.00]|[5]|[5]|[5]|[5]|[5]|[5.00]|');
        Observer.Expect('v5', '[0.5]|[0.5]|[0.50]|[0.]|[0.]|[0.5]|[0.5]|[0.5]|[0.50]|[ 0.5]|[ 0.5]|[ 0.50]|[0]|[0]|[0]|[0.5]|[0.5]|[0.50]|');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure T_DP0_5_F0(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.DP0_5, 0, 0));
        case Kind of
            0:
                Res := Format(Rec.DP0_5, 0, 0);
            1:
                Res := Format(Rec.DP0_5, L - 1, 0);
            2:
                Res := Format(Rec.DP0_5, L, 0);
            3:
                Res := Format(Rec.DP0_5, L + 1, 0);
            4:
                Res := Format(Rec.DP0_5, 1, 0);
            5:
                Res := Format(Rec.DP0_5, -(L + 1), 0);
        end;
    end;

    [TryFunction]
    local procedure T_DP0_5_F9(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.DP0_5, 0, 9));
        case Kind of
            0:
                Res := Format(Rec.DP0_5, 0, 9);
            1:
                Res := Format(Rec.DP0_5, L - 1, 9);
            2:
                Res := Format(Rec.DP0_5, L, 9);
            3:
                Res := Format(Rec.DP0_5, L + 1, 9);
            4:
                Res := Format(Rec.DP0_5, 1, 9);
            5:
                Res := Format(Rec.DP0_5, -(L + 1), 9);
        end;
    end;

    [TryFunction]
    local procedure T_DP0_5_FS(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.DP0_5, 0, '<Precision,2:2><Standard Format,0>'));
        case Kind of
            0:
                Res := Format(Rec.DP0_5, 0, '<Precision,2:2><Standard Format,0>');
            1:
                Res := Format(Rec.DP0_5, L - 1, '<Precision,2:2><Standard Format,0>');
            2:
                Res := Format(Rec.DP0_5, L, '<Precision,2:2><Standard Format,0>');
            3:
                Res := Format(Rec.DP0_5, L + 1, '<Precision,2:2><Standard Format,0>');
            4:
                Res := Format(Rec.DP0_5, 1, '<Precision,2:2><Standard Format,0>');
            5:
                Res := Format(Rec.DP0_5, -(L + 1), '<Precision,2:2><Standard Format,0>');
        end;
    end;

    [Test]
    procedure M_DP0_5()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Matrix";
        Line: TextBuilder;
        Res: Text;
        K: Integer;
    begin
        Rec.DP0_5 := 0;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP0_5_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP0_5_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP0_5_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v0', Line.ToText());
        Rec.DP0_5 := 12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP0_5_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP0_5_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP0_5_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v1', Line.ToText());
        Rec.DP0_5 := -12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP0_5_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP0_5_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP0_5_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v2', Line.ToText());
        Rec.DP0_5 := 1234567.891;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP0_5_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP0_5_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP0_5_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v3', Line.ToText());
        Rec.DP0_5 := 5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP0_5_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP0_5_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP0_5_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v4', Line.ToText());
        Rec.DP0_5 := 0.5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP0_5_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP0_5_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP0_5_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v5', Line.ToText());
        Observer.Expect('v0', '[0]|[0]|[0.00]|[0]|[0]|[0.0]|[0]|[0]|[0.00]|[ 0]|[ 0]|[ 0.00]|[0]|[0]|[0]|[0]|[0]|[0.00]|');
        Observer.Expect('v1', '[12.3456]|[12.3456]|[12.35]|[12.345]|[12.345]|[12.3]|[12.3456]|[12.3456]|[12.35]|[ 12.3456]|[ 12.3456]|[ 12.35]|[1]|[1]|[1]|[12.3456]|[12.3456]|[12.35]|');
        Observer.Expect('v2', '[-12.3456]|[-12.3456]|[-12.35]|[-12.345]|[-12.345]|[-12.3]|[-12.3456]|[-12.3456]|[-12.35]|[ -12.3456]|[ -12.3456]|[ -12.35]|[-]|[-]|[-]|[-12.3456]|[-12.3456]|[-12.35]|');
        Observer.Expect('v3', '[1,234,567.891]|[1234567.891]|[1,234,567.89]|[1,234,567.89]|[1234567.89]|[1,234,567.8]|[1,234,567.891]|[1234567.891]|[1,234,567.89]|[ 1,234,567.891]|[ 1234567.891]|[ 1,234,567.89]|[1]|[1]|[1]|[1,234,567.891]|[1234567.891]|[1,234,567.89]|');
        Observer.Expect('v4', '[5]|[5]|[5.00]|[5]|[5]|[5.0]|[5]|[5]|[5.00]|[ 5]|[ 5]|[ 5.00]|[5]|[5]|[5]|[5]|[5]|[5.00]|');
        Observer.Expect('v5', '[0.5]|[0.5]|[0.50]|[0.]|[0.]|[0.5]|[0.5]|[0.5]|[0.50]|[ 0.5]|[ 0.5]|[ 0.50]|[0]|[0]|[0]|[0.5]|[0.5]|[0.50]|');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure T_DP1_1_F0(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.DP1_1, 0, 0));
        case Kind of
            0:
                Res := Format(Rec.DP1_1, 0, 0);
            1:
                Res := Format(Rec.DP1_1, L - 1, 0);
            2:
                Res := Format(Rec.DP1_1, L, 0);
            3:
                Res := Format(Rec.DP1_1, L + 1, 0);
            4:
                Res := Format(Rec.DP1_1, 1, 0);
            5:
                Res := Format(Rec.DP1_1, -(L + 1), 0);
        end;
    end;

    [TryFunction]
    local procedure T_DP1_1_F9(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.DP1_1, 0, 9));
        case Kind of
            0:
                Res := Format(Rec.DP1_1, 0, 9);
            1:
                Res := Format(Rec.DP1_1, L - 1, 9);
            2:
                Res := Format(Rec.DP1_1, L, 9);
            3:
                Res := Format(Rec.DP1_1, L + 1, 9);
            4:
                Res := Format(Rec.DP1_1, 1, 9);
            5:
                Res := Format(Rec.DP1_1, -(L + 1), 9);
        end;
    end;

    [TryFunction]
    local procedure T_DP1_1_FS(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.DP1_1, 0, '<Precision,2:2><Standard Format,0>'));
        case Kind of
            0:
                Res := Format(Rec.DP1_1, 0, '<Precision,2:2><Standard Format,0>');
            1:
                Res := Format(Rec.DP1_1, L - 1, '<Precision,2:2><Standard Format,0>');
            2:
                Res := Format(Rec.DP1_1, L, '<Precision,2:2><Standard Format,0>');
            3:
                Res := Format(Rec.DP1_1, L + 1, '<Precision,2:2><Standard Format,0>');
            4:
                Res := Format(Rec.DP1_1, 1, '<Precision,2:2><Standard Format,0>');
            5:
                Res := Format(Rec.DP1_1, -(L + 1), '<Precision,2:2><Standard Format,0>');
        end;
    end;

    [Test]
    procedure M_DP1_1()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Matrix";
        Line: TextBuilder;
        Res: Text;
        K: Integer;
    begin
        Rec.DP1_1 := 0;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP1_1_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP1_1_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP1_1_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v0', Line.ToText());
        Rec.DP1_1 := 12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP1_1_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP1_1_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP1_1_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v1', Line.ToText());
        Rec.DP1_1 := -12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP1_1_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP1_1_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP1_1_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v2', Line.ToText());
        Rec.DP1_1 := 1234567.891;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP1_1_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP1_1_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP1_1_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v3', Line.ToText());
        Rec.DP1_1 := 5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP1_1_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP1_1_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP1_1_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v4', Line.ToText());
        Rec.DP1_1 := 0.5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP1_1_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP1_1_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP1_1_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v5', Line.ToText());
        Observer.Expect('v0', '[0.0]|[0.0]|[0.00]|[0.]|[0.]|[0.0]|[0.0]|[0.0]|[0.00]|[ 0.0]|[ 0.0]|[ 0.00]|[0]|[0]|[0]|[0.0]|[0.0]|[0.00]|');
        Observer.Expect('v1', '[12.3]|[12.3]|[12.35]|[12.]|[12.]|[12.3]|[12.3]|[12.3]|[12.35]|[ 12.3]|[ 12.3]|[ 12.35]|[1]|[1]|[1]|[12.3]|[12.3]|[12.35]|');
        Observer.Expect('v2', '[-12.3]|[-12.3]|[-12.35]|[-12.]|[-12.]|[-12.3]|[-12.3]|[-12.3]|[-12.35]|[ -12.3]|[ -12.3]|[ -12.35]|[-]|[-]|[-]|[-12.3]|[-12.3]|[-12.35]|');
        Observer.Expect('v3', '[1,234,567.9]|[1234567.9]|[1,234,567.89]|[1,234,567.]|[1234567.]|[1,234,567.8]|[1,234,567.9]|[1234567.9]|[1,234,567.89]|[ 1,234,567.9]|[ 1234567.9]|[ 1,234,567.89]|[1]|[1]|[1]|[1,234,567.9]|[1234567.9]|[1,234,567.89]|');
        Observer.Expect('v4', '[5.0]|[5.0]|[5.00]|[5.]|[5.]|[5.0]|[5.0]|[5.0]|[5.00]|[ 5.0]|[ 5.0]|[ 5.00]|[5]|[5]|[5]|[5.0]|[5.0]|[5.00]|');
        Observer.Expect('v5', '[0.5]|[0.5]|[0.50]|[0.]|[0.]|[0.5]|[0.5]|[0.5]|[0.50]|[ 0.5]|[ 0.5]|[ 0.50]|[0]|[0]|[0]|[0.5]|[0.5]|[0.50]|');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure T_DP1_2_F0(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.DP1_2, 0, 0));
        case Kind of
            0:
                Res := Format(Rec.DP1_2, 0, 0);
            1:
                Res := Format(Rec.DP1_2, L - 1, 0);
            2:
                Res := Format(Rec.DP1_2, L, 0);
            3:
                Res := Format(Rec.DP1_2, L + 1, 0);
            4:
                Res := Format(Rec.DP1_2, 1, 0);
            5:
                Res := Format(Rec.DP1_2, -(L + 1), 0);
        end;
    end;

    [TryFunction]
    local procedure T_DP1_2_F9(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.DP1_2, 0, 9));
        case Kind of
            0:
                Res := Format(Rec.DP1_2, 0, 9);
            1:
                Res := Format(Rec.DP1_2, L - 1, 9);
            2:
                Res := Format(Rec.DP1_2, L, 9);
            3:
                Res := Format(Rec.DP1_2, L + 1, 9);
            4:
                Res := Format(Rec.DP1_2, 1, 9);
            5:
                Res := Format(Rec.DP1_2, -(L + 1), 9);
        end;
    end;

    [TryFunction]
    local procedure T_DP1_2_FS(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.DP1_2, 0, '<Precision,2:2><Standard Format,0>'));
        case Kind of
            0:
                Res := Format(Rec.DP1_2, 0, '<Precision,2:2><Standard Format,0>');
            1:
                Res := Format(Rec.DP1_2, L - 1, '<Precision,2:2><Standard Format,0>');
            2:
                Res := Format(Rec.DP1_2, L, '<Precision,2:2><Standard Format,0>');
            3:
                Res := Format(Rec.DP1_2, L + 1, '<Precision,2:2><Standard Format,0>');
            4:
                Res := Format(Rec.DP1_2, 1, '<Precision,2:2><Standard Format,0>');
            5:
                Res := Format(Rec.DP1_2, -(L + 1), '<Precision,2:2><Standard Format,0>');
        end;
    end;

    [Test]
    procedure M_DP1_2()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Matrix";
        Line: TextBuilder;
        Res: Text;
        K: Integer;
    begin
        Rec.DP1_2 := 0;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP1_2_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP1_2_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP1_2_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v0', Line.ToText());
        Rec.DP1_2 := 12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP1_2_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP1_2_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP1_2_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v1', Line.ToText());
        Rec.DP1_2 := -12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP1_2_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP1_2_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP1_2_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v2', Line.ToText());
        Rec.DP1_2 := 1234567.891;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP1_2_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP1_2_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP1_2_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v3', Line.ToText());
        Rec.DP1_2 := 5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP1_2_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP1_2_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP1_2_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v4', Line.ToText());
        Rec.DP1_2 := 0.5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP1_2_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP1_2_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP1_2_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v5', Line.ToText());
        Observer.Expect('v0', '[0.0]|[0.0]|[0.00]|[0.]|[0.]|[0.0]|[0.0]|[0.0]|[0.00]|[ 0.0]|[ 0.0]|[ 0.00]|[0]|[0]|[0]|[0.0]|[0.0]|[0.00]|');
        Observer.Expect('v1', '[12.35]|[12.35]|[12.35]|[12.3]|[12.3]|[12.3]|[12.35]|[12.35]|[12.35]|[ 12.35]|[ 12.35]|[ 12.35]|[1]|[1]|[1]|[12.35]|[12.35]|[12.35]|');
        Observer.Expect('v2', '[-12.35]|[-12.35]|[-12.35]|[-12.3]|[-12.3]|[-12.3]|[-12.35]|[-12.35]|[-12.35]|[ -12.35]|[ -12.35]|[ -12.35]|[-]|[-]|[-]|[-12.35]|[-12.35]|[-12.35]|');
        Observer.Expect('v3', '[1,234,567.89]|[1234567.89]|[1,234,567.89]|[1,234,567.8]|[1234567.8]|[1,234,567.8]|[1,234,567.89]|[1234567.89]|[1,234,567.89]|[ 1,234,567.89]|[ 1234567.89]|[ 1,234,567.89]|[1]|[1]|[1]|[1,234,567.89]|[1234567.89]|[1,234,567.89]|');
        Observer.Expect('v4', '[5.0]|[5.0]|[5.00]|[5.]|[5.]|[5.0]|[5.0]|[5.0]|[5.00]|[ 5.0]|[ 5.0]|[ 5.00]|[5]|[5]|[5]|[5.0]|[5.0]|[5.00]|');
        Observer.Expect('v5', '[0.5]|[0.5]|[0.50]|[0.]|[0.]|[0.5]|[0.5]|[0.5]|[0.50]|[ 0.5]|[ 0.5]|[ 0.50]|[0]|[0]|[0]|[0.5]|[0.5]|[0.50]|');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure T_DP1_5_F0(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.DP1_5, 0, 0));
        case Kind of
            0:
                Res := Format(Rec.DP1_5, 0, 0);
            1:
                Res := Format(Rec.DP1_5, L - 1, 0);
            2:
                Res := Format(Rec.DP1_5, L, 0);
            3:
                Res := Format(Rec.DP1_5, L + 1, 0);
            4:
                Res := Format(Rec.DP1_5, 1, 0);
            5:
                Res := Format(Rec.DP1_5, -(L + 1), 0);
        end;
    end;

    [TryFunction]
    local procedure T_DP1_5_F9(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.DP1_5, 0, 9));
        case Kind of
            0:
                Res := Format(Rec.DP1_5, 0, 9);
            1:
                Res := Format(Rec.DP1_5, L - 1, 9);
            2:
                Res := Format(Rec.DP1_5, L, 9);
            3:
                Res := Format(Rec.DP1_5, L + 1, 9);
            4:
                Res := Format(Rec.DP1_5, 1, 9);
            5:
                Res := Format(Rec.DP1_5, -(L + 1), 9);
        end;
    end;

    [TryFunction]
    local procedure T_DP1_5_FS(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.DP1_5, 0, '<Precision,2:2><Standard Format,0>'));
        case Kind of
            0:
                Res := Format(Rec.DP1_5, 0, '<Precision,2:2><Standard Format,0>');
            1:
                Res := Format(Rec.DP1_5, L - 1, '<Precision,2:2><Standard Format,0>');
            2:
                Res := Format(Rec.DP1_5, L, '<Precision,2:2><Standard Format,0>');
            3:
                Res := Format(Rec.DP1_5, L + 1, '<Precision,2:2><Standard Format,0>');
            4:
                Res := Format(Rec.DP1_5, 1, '<Precision,2:2><Standard Format,0>');
            5:
                Res := Format(Rec.DP1_5, -(L + 1), '<Precision,2:2><Standard Format,0>');
        end;
    end;

    [Test]
    procedure M_DP1_5()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Matrix";
        Line: TextBuilder;
        Res: Text;
        K: Integer;
    begin
        Rec.DP1_5 := 0;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP1_5_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP1_5_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP1_5_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v0', Line.ToText());
        Rec.DP1_5 := 12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP1_5_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP1_5_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP1_5_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v1', Line.ToText());
        Rec.DP1_5 := -12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP1_5_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP1_5_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP1_5_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v2', Line.ToText());
        Rec.DP1_5 := 1234567.891;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP1_5_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP1_5_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP1_5_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v3', Line.ToText());
        Rec.DP1_5 := 5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP1_5_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP1_5_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP1_5_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v4', Line.ToText());
        Rec.DP1_5 := 0.5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP1_5_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP1_5_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP1_5_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v5', Line.ToText());
        Observer.Expect('v0', '[0.0]|[0.0]|[0.00]|[0.]|[0.]|[0.0]|[0.0]|[0.0]|[0.00]|[ 0.0]|[ 0.0]|[ 0.00]|[0]|[0]|[0]|[0.0]|[0.0]|[0.00]|');
        Observer.Expect('v1', '[12.3456]|[12.3456]|[12.35]|[12.345]|[12.345]|[12.3]|[12.3456]|[12.3456]|[12.35]|[ 12.3456]|[ 12.3456]|[ 12.35]|[1]|[1]|[1]|[12.3456]|[12.3456]|[12.35]|');
        Observer.Expect('v2', '[-12.3456]|[-12.3456]|[-12.35]|[-12.345]|[-12.345]|[-12.3]|[-12.3456]|[-12.3456]|[-12.35]|[ -12.3456]|[ -12.3456]|[ -12.35]|[-]|[-]|[-]|[-12.3456]|[-12.3456]|[-12.35]|');
        Observer.Expect('v3', '[1,234,567.891]|[1234567.891]|[1,234,567.89]|[1,234,567.89]|[1234567.89]|[1,234,567.8]|[1,234,567.891]|[1234567.891]|[1,234,567.89]|[ 1,234,567.891]|[ 1234567.891]|[ 1,234,567.89]|[1]|[1]|[1]|[1,234,567.891]|[1234567.891]|[1,234,567.89]|');
        Observer.Expect('v4', '[5.0]|[5.0]|[5.00]|[5.]|[5.]|[5.0]|[5.0]|[5.0]|[5.00]|[ 5.0]|[ 5.0]|[ 5.00]|[5]|[5]|[5]|[5.0]|[5.0]|[5.00]|');
        Observer.Expect('v5', '[0.5]|[0.5]|[0.50]|[0.]|[0.]|[0.5]|[0.5]|[0.5]|[0.50]|[ 0.5]|[ 0.5]|[ 0.50]|[0]|[0]|[0]|[0.5]|[0.5]|[0.50]|');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure T_DP2_2_F0(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.DP2_2, 0, 0));
        case Kind of
            0:
                Res := Format(Rec.DP2_2, 0, 0);
            1:
                Res := Format(Rec.DP2_2, L - 1, 0);
            2:
                Res := Format(Rec.DP2_2, L, 0);
            3:
                Res := Format(Rec.DP2_2, L + 1, 0);
            4:
                Res := Format(Rec.DP2_2, 1, 0);
            5:
                Res := Format(Rec.DP2_2, -(L + 1), 0);
        end;
    end;

    [TryFunction]
    local procedure T_DP2_2_F9(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.DP2_2, 0, 9));
        case Kind of
            0:
                Res := Format(Rec.DP2_2, 0, 9);
            1:
                Res := Format(Rec.DP2_2, L - 1, 9);
            2:
                Res := Format(Rec.DP2_2, L, 9);
            3:
                Res := Format(Rec.DP2_2, L + 1, 9);
            4:
                Res := Format(Rec.DP2_2, 1, 9);
            5:
                Res := Format(Rec.DP2_2, -(L + 1), 9);
        end;
    end;

    [TryFunction]
    local procedure T_DP2_2_FS(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.DP2_2, 0, '<Precision,2:2><Standard Format,0>'));
        case Kind of
            0:
                Res := Format(Rec.DP2_2, 0, '<Precision,2:2><Standard Format,0>');
            1:
                Res := Format(Rec.DP2_2, L - 1, '<Precision,2:2><Standard Format,0>');
            2:
                Res := Format(Rec.DP2_2, L, '<Precision,2:2><Standard Format,0>');
            3:
                Res := Format(Rec.DP2_2, L + 1, '<Precision,2:2><Standard Format,0>');
            4:
                Res := Format(Rec.DP2_2, 1, '<Precision,2:2><Standard Format,0>');
            5:
                Res := Format(Rec.DP2_2, -(L + 1), '<Precision,2:2><Standard Format,0>');
        end;
    end;

    [Test]
    procedure M_DP2_2()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Matrix";
        Line: TextBuilder;
        Res: Text;
        K: Integer;
    begin
        Rec.DP2_2 := 0;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP2_2_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP2_2_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP2_2_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v0', Line.ToText());
        Rec.DP2_2 := 12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP2_2_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP2_2_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP2_2_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v1', Line.ToText());
        Rec.DP2_2 := -12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP2_2_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP2_2_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP2_2_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v2', Line.ToText());
        Rec.DP2_2 := 1234567.891;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP2_2_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP2_2_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP2_2_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v3', Line.ToText());
        Rec.DP2_2 := 5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP2_2_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP2_2_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP2_2_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v4', Line.ToText());
        Rec.DP2_2 := 0.5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP2_2_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP2_2_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP2_2_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v5', Line.ToText());
        Observer.Expect('v0', '[0.00]|[0.00]|[0.00]|[0.0]|[0.0]|[0.0]|[0.00]|[0.00]|[0.00]|[ 0.00]|[ 0.00]|[ 0.00]|[0]|[0]|[0]|[0.00]|[0.00]|[0.00]|');
        Observer.Expect('v1', '[12.35]|[12.35]|[12.35]|[12.3]|[12.3]|[12.3]|[12.35]|[12.35]|[12.35]|[ 12.35]|[ 12.35]|[ 12.35]|[1]|[1]|[1]|[12.35]|[12.35]|[12.35]|');
        Observer.Expect('v2', '[-12.35]|[-12.35]|[-12.35]|[-12.3]|[-12.3]|[-12.3]|[-12.35]|[-12.35]|[-12.35]|[ -12.35]|[ -12.35]|[ -12.35]|[-]|[-]|[-]|[-12.35]|[-12.35]|[-12.35]|');
        Observer.Expect('v3', '[1,234,567.89]|[1234567.89]|[1,234,567.89]|[1,234,567.8]|[1234567.8]|[1,234,567.8]|[1,234,567.89]|[1234567.89]|[1,234,567.89]|[ 1,234,567.89]|[ 1234567.89]|[ 1,234,567.89]|[1]|[1]|[1]|[1,234,567.89]|[1234567.89]|[1,234,567.89]|');
        Observer.Expect('v4', '[5.00]|[5.00]|[5.00]|[5.0]|[5.0]|[5.0]|[5.00]|[5.00]|[5.00]|[ 5.00]|[ 5.00]|[ 5.00]|[5]|[5]|[5]|[5.00]|[5.00]|[5.00]|');
        Observer.Expect('v5', '[0.50]|[0.50]|[0.50]|[0.5]|[0.5]|[0.5]|[0.50]|[0.50]|[0.50]|[ 0.50]|[ 0.50]|[ 0.50]|[0]|[0]|[0]|[0.50]|[0.50]|[0.50]|');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure T_DP2_3_F0(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.DP2_3, 0, 0));
        case Kind of
            0:
                Res := Format(Rec.DP2_3, 0, 0);
            1:
                Res := Format(Rec.DP2_3, L - 1, 0);
            2:
                Res := Format(Rec.DP2_3, L, 0);
            3:
                Res := Format(Rec.DP2_3, L + 1, 0);
            4:
                Res := Format(Rec.DP2_3, 1, 0);
            5:
                Res := Format(Rec.DP2_3, -(L + 1), 0);
        end;
    end;

    [TryFunction]
    local procedure T_DP2_3_F9(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.DP2_3, 0, 9));
        case Kind of
            0:
                Res := Format(Rec.DP2_3, 0, 9);
            1:
                Res := Format(Rec.DP2_3, L - 1, 9);
            2:
                Res := Format(Rec.DP2_3, L, 9);
            3:
                Res := Format(Rec.DP2_3, L + 1, 9);
            4:
                Res := Format(Rec.DP2_3, 1, 9);
            5:
                Res := Format(Rec.DP2_3, -(L + 1), 9);
        end;
    end;

    [TryFunction]
    local procedure T_DP2_3_FS(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.DP2_3, 0, '<Precision,2:2><Standard Format,0>'));
        case Kind of
            0:
                Res := Format(Rec.DP2_3, 0, '<Precision,2:2><Standard Format,0>');
            1:
                Res := Format(Rec.DP2_3, L - 1, '<Precision,2:2><Standard Format,0>');
            2:
                Res := Format(Rec.DP2_3, L, '<Precision,2:2><Standard Format,0>');
            3:
                Res := Format(Rec.DP2_3, L + 1, '<Precision,2:2><Standard Format,0>');
            4:
                Res := Format(Rec.DP2_3, 1, '<Precision,2:2><Standard Format,0>');
            5:
                Res := Format(Rec.DP2_3, -(L + 1), '<Precision,2:2><Standard Format,0>');
        end;
    end;

    [Test]
    procedure M_DP2_3()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Matrix";
        Line: TextBuilder;
        Res: Text;
        K: Integer;
    begin
        Rec.DP2_3 := 0;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP2_3_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP2_3_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP2_3_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v0', Line.ToText());
        Rec.DP2_3 := 12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP2_3_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP2_3_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP2_3_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v1', Line.ToText());
        Rec.DP2_3 := -12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP2_3_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP2_3_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP2_3_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v2', Line.ToText());
        Rec.DP2_3 := 1234567.891;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP2_3_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP2_3_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP2_3_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v3', Line.ToText());
        Rec.DP2_3 := 5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP2_3_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP2_3_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP2_3_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v4', Line.ToText());
        Rec.DP2_3 := 0.5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP2_3_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP2_3_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP2_3_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v5', Line.ToText());
        Observer.Expect('v0', '[0.00]|[0.00]|[0.00]|[0.0]|[0.0]|[0.0]|[0.00]|[0.00]|[0.00]|[ 0.00]|[ 0.00]|[ 0.00]|[0]|[0]|[0]|[0.00]|[0.00]|[0.00]|');
        Observer.Expect('v1', '[12.346]|[12.346]|[12.35]|[12.34]|[12.34]|[12.3]|[12.346]|[12.346]|[12.35]|[ 12.346]|[ 12.346]|[ 12.35]|[1]|[1]|[1]|[12.346]|[12.346]|[12.35]|');
        Observer.Expect('v2', '[-12.346]|[-12.346]|[-12.35]|[-12.34]|[-12.34]|[-12.3]|[-12.346]|[-12.346]|[-12.35]|[ -12.346]|[ -12.346]|[ -12.35]|[-]|[-]|[-]|[-12.346]|[-12.346]|[-12.35]|');
        Observer.Expect('v3', '[1,234,567.891]|[1234567.891]|[1,234,567.89]|[1,234,567.89]|[1234567.89]|[1,234,567.8]|[1,234,567.891]|[1234567.891]|[1,234,567.89]|[ 1,234,567.891]|[ 1234567.891]|[ 1,234,567.89]|[1]|[1]|[1]|[1,234,567.891]|[1234567.891]|[1,234,567.89]|');
        Observer.Expect('v4', '[5.00]|[5.00]|[5.00]|[5.0]|[5.0]|[5.0]|[5.00]|[5.00]|[5.00]|[ 5.00]|[ 5.00]|[ 5.00]|[5]|[5]|[5]|[5.00]|[5.00]|[5.00]|');
        Observer.Expect('v5', '[0.50]|[0.50]|[0.50]|[0.5]|[0.5]|[0.5]|[0.50]|[0.50]|[0.50]|[ 0.50]|[ 0.50]|[ 0.50]|[0]|[0]|[0]|[0.50]|[0.50]|[0.50]|');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure T_DP2_5_F0(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.DP2_5, 0, 0));
        case Kind of
            0:
                Res := Format(Rec.DP2_5, 0, 0);
            1:
                Res := Format(Rec.DP2_5, L - 1, 0);
            2:
                Res := Format(Rec.DP2_5, L, 0);
            3:
                Res := Format(Rec.DP2_5, L + 1, 0);
            4:
                Res := Format(Rec.DP2_5, 1, 0);
            5:
                Res := Format(Rec.DP2_5, -(L + 1), 0);
        end;
    end;

    [TryFunction]
    local procedure T_DP2_5_F9(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.DP2_5, 0, 9));
        case Kind of
            0:
                Res := Format(Rec.DP2_5, 0, 9);
            1:
                Res := Format(Rec.DP2_5, L - 1, 9);
            2:
                Res := Format(Rec.DP2_5, L, 9);
            3:
                Res := Format(Rec.DP2_5, L + 1, 9);
            4:
                Res := Format(Rec.DP2_5, 1, 9);
            5:
                Res := Format(Rec.DP2_5, -(L + 1), 9);
        end;
    end;

    [TryFunction]
    local procedure T_DP2_5_FS(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.DP2_5, 0, '<Precision,2:2><Standard Format,0>'));
        case Kind of
            0:
                Res := Format(Rec.DP2_5, 0, '<Precision,2:2><Standard Format,0>');
            1:
                Res := Format(Rec.DP2_5, L - 1, '<Precision,2:2><Standard Format,0>');
            2:
                Res := Format(Rec.DP2_5, L, '<Precision,2:2><Standard Format,0>');
            3:
                Res := Format(Rec.DP2_5, L + 1, '<Precision,2:2><Standard Format,0>');
            4:
                Res := Format(Rec.DP2_5, 1, '<Precision,2:2><Standard Format,0>');
            5:
                Res := Format(Rec.DP2_5, -(L + 1), '<Precision,2:2><Standard Format,0>');
        end;
    end;

    [Test]
    procedure M_DP2_5()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Matrix";
        Line: TextBuilder;
        Res: Text;
        K: Integer;
    begin
        Rec.DP2_5 := 0;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP2_5_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP2_5_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP2_5_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v0', Line.ToText());
        Rec.DP2_5 := 12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP2_5_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP2_5_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP2_5_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v1', Line.ToText());
        Rec.DP2_5 := -12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP2_5_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP2_5_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP2_5_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v2', Line.ToText());
        Rec.DP2_5 := 1234567.891;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP2_5_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP2_5_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP2_5_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v3', Line.ToText());
        Rec.DP2_5 := 5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP2_5_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP2_5_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP2_5_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v4', Line.ToText());
        Rec.DP2_5 := 0.5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP2_5_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP2_5_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP2_5_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v5', Line.ToText());
        Observer.Expect('v0', '[0.00]|[0.00]|[0.00]|[0.0]|[0.0]|[0.0]|[0.00]|[0.00]|[0.00]|[ 0.00]|[ 0.00]|[ 0.00]|[0]|[0]|[0]|[0.00]|[0.00]|[0.00]|');
        Observer.Expect('v1', '[12.3456]|[12.3456]|[12.35]|[12.345]|[12.345]|[12.3]|[12.3456]|[12.3456]|[12.35]|[ 12.3456]|[ 12.3456]|[ 12.35]|[1]|[1]|[1]|[12.3456]|[12.3456]|[12.35]|');
        Observer.Expect('v2', '[-12.3456]|[-12.3456]|[-12.35]|[-12.345]|[-12.345]|[-12.3]|[-12.3456]|[-12.3456]|[-12.35]|[ -12.3456]|[ -12.3456]|[ -12.35]|[-]|[-]|[-]|[-12.3456]|[-12.3456]|[-12.35]|');
        Observer.Expect('v3', '[1,234,567.891]|[1234567.891]|[1,234,567.89]|[1,234,567.89]|[1234567.89]|[1,234,567.8]|[1,234,567.891]|[1234567.891]|[1,234,567.89]|[ 1,234,567.891]|[ 1234567.891]|[ 1,234,567.89]|[1]|[1]|[1]|[1,234,567.891]|[1234567.891]|[1,234,567.89]|');
        Observer.Expect('v4', '[5.00]|[5.00]|[5.00]|[5.0]|[5.0]|[5.0]|[5.00]|[5.00]|[5.00]|[ 5.00]|[ 5.00]|[ 5.00]|[5]|[5]|[5]|[5.00]|[5.00]|[5.00]|');
        Observer.Expect('v5', '[0.50]|[0.50]|[0.50]|[0.5]|[0.5]|[0.5]|[0.50]|[0.50]|[0.50]|[ 0.50]|[ 0.50]|[ 0.50]|[0]|[0]|[0]|[0.50]|[0.50]|[0.50]|');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure T_DP3_3_F0(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.DP3_3, 0, 0));
        case Kind of
            0:
                Res := Format(Rec.DP3_3, 0, 0);
            1:
                Res := Format(Rec.DP3_3, L - 1, 0);
            2:
                Res := Format(Rec.DP3_3, L, 0);
            3:
                Res := Format(Rec.DP3_3, L + 1, 0);
            4:
                Res := Format(Rec.DP3_3, 1, 0);
            5:
                Res := Format(Rec.DP3_3, -(L + 1), 0);
        end;
    end;

    [TryFunction]
    local procedure T_DP3_3_F9(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.DP3_3, 0, 9));
        case Kind of
            0:
                Res := Format(Rec.DP3_3, 0, 9);
            1:
                Res := Format(Rec.DP3_3, L - 1, 9);
            2:
                Res := Format(Rec.DP3_3, L, 9);
            3:
                Res := Format(Rec.DP3_3, L + 1, 9);
            4:
                Res := Format(Rec.DP3_3, 1, 9);
            5:
                Res := Format(Rec.DP3_3, -(L + 1), 9);
        end;
    end;

    [TryFunction]
    local procedure T_DP3_3_FS(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.DP3_3, 0, '<Precision,2:2><Standard Format,0>'));
        case Kind of
            0:
                Res := Format(Rec.DP3_3, 0, '<Precision,2:2><Standard Format,0>');
            1:
                Res := Format(Rec.DP3_3, L - 1, '<Precision,2:2><Standard Format,0>');
            2:
                Res := Format(Rec.DP3_3, L, '<Precision,2:2><Standard Format,0>');
            3:
                Res := Format(Rec.DP3_3, L + 1, '<Precision,2:2><Standard Format,0>');
            4:
                Res := Format(Rec.DP3_3, 1, '<Precision,2:2><Standard Format,0>');
            5:
                Res := Format(Rec.DP3_3, -(L + 1), '<Precision,2:2><Standard Format,0>');
        end;
    end;

    [Test]
    procedure M_DP3_3()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Matrix";
        Line: TextBuilder;
        Res: Text;
        K: Integer;
    begin
        Rec.DP3_3 := 0;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP3_3_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP3_3_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP3_3_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v0', Line.ToText());
        Rec.DP3_3 := 12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP3_3_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP3_3_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP3_3_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v1', Line.ToText());
        Rec.DP3_3 := -12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP3_3_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP3_3_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP3_3_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v2', Line.ToText());
        Rec.DP3_3 := 1234567.891;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP3_3_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP3_3_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP3_3_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v3', Line.ToText());
        Rec.DP3_3 := 5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP3_3_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP3_3_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP3_3_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v4', Line.ToText());
        Rec.DP3_3 := 0.5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP3_3_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP3_3_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP3_3_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v5', Line.ToText());
        Observer.Expect('v0', '[0.000]|[0.000]|[0.00]|[0.00]|[0.00]|[0.0]|[0.000]|[0.000]|[0.00]|[ 0.000]|[ 0.000]|[ 0.00]|[0]|[0]|[0]|[0.000]|[0.000]|[0.00]|');
        Observer.Expect('v1', '[12.346]|[12.346]|[12.35]|[12.34]|[12.34]|[12.3]|[12.346]|[12.346]|[12.35]|[ 12.346]|[ 12.346]|[ 12.35]|[1]|[1]|[1]|[12.346]|[12.346]|[12.35]|');
        Observer.Expect('v2', '[-12.346]|[-12.346]|[-12.35]|[-12.34]|[-12.34]|[-12.3]|[-12.346]|[-12.346]|[-12.35]|[ -12.346]|[ -12.346]|[ -12.35]|[-]|[-]|[-]|[-12.346]|[-12.346]|[-12.35]|');
        Observer.Expect('v3', '[1,234,567.891]|[1234567.891]|[1,234,567.89]|[1,234,567.89]|[1234567.89]|[1,234,567.8]|[1,234,567.891]|[1234567.891]|[1,234,567.89]|[ 1,234,567.891]|[ 1234567.891]|[ 1,234,567.89]|[1]|[1]|[1]|[1,234,567.891]|[1234567.891]|[1,234,567.89]|');
        Observer.Expect('v4', '[5.000]|[5.000]|[5.00]|[5.00]|[5.00]|[5.0]|[5.000]|[5.000]|[5.00]|[ 5.000]|[ 5.000]|[ 5.00]|[5]|[5]|[5]|[5.000]|[5.000]|[5.00]|');
        Observer.Expect('v5', '[0.500]|[0.500]|[0.50]|[0.50]|[0.50]|[0.5]|[0.500]|[0.500]|[0.50]|[ 0.500]|[ 0.500]|[ 0.50]|[0]|[0]|[0]|[0.500]|[0.500]|[0.50]|');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure T_DP3_5_F0(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.DP3_5, 0, 0));
        case Kind of
            0:
                Res := Format(Rec.DP3_5, 0, 0);
            1:
                Res := Format(Rec.DP3_5, L - 1, 0);
            2:
                Res := Format(Rec.DP3_5, L, 0);
            3:
                Res := Format(Rec.DP3_5, L + 1, 0);
            4:
                Res := Format(Rec.DP3_5, 1, 0);
            5:
                Res := Format(Rec.DP3_5, -(L + 1), 0);
        end;
    end;

    [TryFunction]
    local procedure T_DP3_5_F9(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.DP3_5, 0, 9));
        case Kind of
            0:
                Res := Format(Rec.DP3_5, 0, 9);
            1:
                Res := Format(Rec.DP3_5, L - 1, 9);
            2:
                Res := Format(Rec.DP3_5, L, 9);
            3:
                Res := Format(Rec.DP3_5, L + 1, 9);
            4:
                Res := Format(Rec.DP3_5, 1, 9);
            5:
                Res := Format(Rec.DP3_5, -(L + 1), 9);
        end;
    end;

    [TryFunction]
    local procedure T_DP3_5_FS(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.DP3_5, 0, '<Precision,2:2><Standard Format,0>'));
        case Kind of
            0:
                Res := Format(Rec.DP3_5, 0, '<Precision,2:2><Standard Format,0>');
            1:
                Res := Format(Rec.DP3_5, L - 1, '<Precision,2:2><Standard Format,0>');
            2:
                Res := Format(Rec.DP3_5, L, '<Precision,2:2><Standard Format,0>');
            3:
                Res := Format(Rec.DP3_5, L + 1, '<Precision,2:2><Standard Format,0>');
            4:
                Res := Format(Rec.DP3_5, 1, '<Precision,2:2><Standard Format,0>');
            5:
                Res := Format(Rec.DP3_5, -(L + 1), '<Precision,2:2><Standard Format,0>');
        end;
    end;

    [Test]
    procedure M_DP3_5()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Matrix";
        Line: TextBuilder;
        Res: Text;
        K: Integer;
    begin
        Rec.DP3_5 := 0;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP3_5_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP3_5_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP3_5_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v0', Line.ToText());
        Rec.DP3_5 := 12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP3_5_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP3_5_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP3_5_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v1', Line.ToText());
        Rec.DP3_5 := -12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP3_5_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP3_5_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP3_5_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v2', Line.ToText());
        Rec.DP3_5 := 1234567.891;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP3_5_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP3_5_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP3_5_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v3', Line.ToText());
        Rec.DP3_5 := 5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP3_5_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP3_5_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP3_5_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v4', Line.ToText());
        Rec.DP3_5 := 0.5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP3_5_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP3_5_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP3_5_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v5', Line.ToText());
        Observer.Expect('v0', '[0.000]|[0.000]|[0.00]|[0.00]|[0.00]|[0.0]|[0.000]|[0.000]|[0.00]|[ 0.000]|[ 0.000]|[ 0.00]|[0]|[0]|[0]|[0.000]|[0.000]|[0.00]|');
        Observer.Expect('v1', '[12.3456]|[12.3456]|[12.35]|[12.345]|[12.345]|[12.3]|[12.3456]|[12.3456]|[12.35]|[ 12.3456]|[ 12.3456]|[ 12.35]|[1]|[1]|[1]|[12.3456]|[12.3456]|[12.35]|');
        Observer.Expect('v2', '[-12.3456]|[-12.3456]|[-12.35]|[-12.345]|[-12.345]|[-12.3]|[-12.3456]|[-12.3456]|[-12.35]|[ -12.3456]|[ -12.3456]|[ -12.35]|[-]|[-]|[-]|[-12.3456]|[-12.3456]|[-12.35]|');
        Observer.Expect('v3', '[1,234,567.891]|[1234567.891]|[1,234,567.89]|[1,234,567.89]|[1234567.89]|[1,234,567.8]|[1,234,567.891]|[1234567.891]|[1,234,567.89]|[ 1,234,567.891]|[ 1234567.891]|[ 1,234,567.89]|[1]|[1]|[1]|[1,234,567.891]|[1234567.891]|[1,234,567.89]|');
        Observer.Expect('v4', '[5.000]|[5.000]|[5.00]|[5.00]|[5.00]|[5.0]|[5.000]|[5.000]|[5.00]|[ 5.000]|[ 5.000]|[ 5.00]|[5]|[5]|[5]|[5.000]|[5.000]|[5.00]|');
        Observer.Expect('v5', '[0.500]|[0.500]|[0.50]|[0.50]|[0.50]|[0.5]|[0.500]|[0.500]|[0.50]|[ 0.500]|[ 0.500]|[ 0.50]|[0]|[0]|[0]|[0.500]|[0.500]|[0.50]|');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure T_DP5_5_F0(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.DP5_5, 0, 0));
        case Kind of
            0:
                Res := Format(Rec.DP5_5, 0, 0);
            1:
                Res := Format(Rec.DP5_5, L - 1, 0);
            2:
                Res := Format(Rec.DP5_5, L, 0);
            3:
                Res := Format(Rec.DP5_5, L + 1, 0);
            4:
                Res := Format(Rec.DP5_5, 1, 0);
            5:
                Res := Format(Rec.DP5_5, -(L + 1), 0);
        end;
    end;

    [TryFunction]
    local procedure T_DP5_5_F9(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.DP5_5, 0, 9));
        case Kind of
            0:
                Res := Format(Rec.DP5_5, 0, 9);
            1:
                Res := Format(Rec.DP5_5, L - 1, 9);
            2:
                Res := Format(Rec.DP5_5, L, 9);
            3:
                Res := Format(Rec.DP5_5, L + 1, 9);
            4:
                Res := Format(Rec.DP5_5, 1, 9);
            5:
                Res := Format(Rec.DP5_5, -(L + 1), 9);
        end;
    end;

    [TryFunction]
    local procedure T_DP5_5_FS(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.DP5_5, 0, '<Precision,2:2><Standard Format,0>'));
        case Kind of
            0:
                Res := Format(Rec.DP5_5, 0, '<Precision,2:2><Standard Format,0>');
            1:
                Res := Format(Rec.DP5_5, L - 1, '<Precision,2:2><Standard Format,0>');
            2:
                Res := Format(Rec.DP5_5, L, '<Precision,2:2><Standard Format,0>');
            3:
                Res := Format(Rec.DP5_5, L + 1, '<Precision,2:2><Standard Format,0>');
            4:
                Res := Format(Rec.DP5_5, 1, '<Precision,2:2><Standard Format,0>');
            5:
                Res := Format(Rec.DP5_5, -(L + 1), '<Precision,2:2><Standard Format,0>');
        end;
    end;

    [Test]
    procedure M_DP5_5()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Matrix";
        Line: TextBuilder;
        Res: Text;
        K: Integer;
    begin
        Rec.DP5_5 := 0;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP5_5_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP5_5_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP5_5_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v0', Line.ToText());
        Rec.DP5_5 := 12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP5_5_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP5_5_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP5_5_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v1', Line.ToText());
        Rec.DP5_5 := -12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP5_5_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP5_5_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP5_5_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v2', Line.ToText());
        Rec.DP5_5 := 1234567.891;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP5_5_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP5_5_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP5_5_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v3', Line.ToText());
        Rec.DP5_5 := 5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP5_5_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP5_5_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP5_5_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v4', Line.ToText());
        Rec.DP5_5 := 0.5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP5_5_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP5_5_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP5_5_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v5', Line.ToText());
        Observer.Expect('v0', '[0.00000]|[0.00000]|[0.00]|[0.0000]|[0.0000]|[0.0]|[0.00000]|[0.00000]|[0.00]|[ 0.00000]|[ 0.00000]|[ 0.00]|[0]|[0]|[0]|[0.00000]|[0.00000]|[0.00]|');
        Observer.Expect('v1', '[12.34560]|[12.34560]|[12.35]|[12.3456]|[12.3456]|[12.3]|[12.34560]|[12.34560]|[12.35]|[ 12.34560]|[ 12.34560]|[ 12.35]|[1]|[1]|[1]|[12.34560]|[12.34560]|[12.35]|');
        Observer.Expect('v2', '[-12.34560]|[-12.34560]|[-12.35]|[-12.3456]|[-12.3456]|[-12.3]|[-12.34560]|[-12.34560]|[-12.35]|[ -12.34560]|[ -12.34560]|[ -12.35]|[-]|[-]|[-]|[-12.34560]|[-12.34560]|[-12.35]|');
        Observer.Expect('v3', '[1,234,567.89100]|[1234567.89100]|[1,234,567.89]|[1,234,567.8910]|[1234567.8910]|[1,234,567.8]|[1,234,567.89100]|[1234567.89100]|[1,234,567.89]|[ 1,234,567.89100]|[ 1234567.89100]|[ 1,234,567.89]|[1]|[1]|[1]|[1,234,567.89100]|[1234567.89100]|[1,234,567.89]|');
        Observer.Expect('v4', '[5.00000]|[5.00000]|[5.00]|[5.0000]|[5.0000]|[5.0]|[5.00000]|[5.00000]|[5.00]|[ 5.00000]|[ 5.00000]|[ 5.00]|[5]|[5]|[5]|[5.00000]|[5.00000]|[5.00]|');
        Observer.Expect('v5', '[0.50000]|[0.50000]|[0.50]|[0.5000]|[0.5000]|[0.5]|[0.50000]|[0.50000]|[0.50]|[ 0.50000]|[ 0.50000]|[ 0.50]|[0]|[0]|[0]|[0.50000]|[0.50000]|[0.50]|');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure T_DP0_10_F0(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.DP0_10, 0, 0));
        case Kind of
            0:
                Res := Format(Rec.DP0_10, 0, 0);
            1:
                Res := Format(Rec.DP0_10, L - 1, 0);
            2:
                Res := Format(Rec.DP0_10, L, 0);
            3:
                Res := Format(Rec.DP0_10, L + 1, 0);
            4:
                Res := Format(Rec.DP0_10, 1, 0);
            5:
                Res := Format(Rec.DP0_10, -(L + 1), 0);
        end;
    end;

    [TryFunction]
    local procedure T_DP0_10_F9(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.DP0_10, 0, 9));
        case Kind of
            0:
                Res := Format(Rec.DP0_10, 0, 9);
            1:
                Res := Format(Rec.DP0_10, L - 1, 9);
            2:
                Res := Format(Rec.DP0_10, L, 9);
            3:
                Res := Format(Rec.DP0_10, L + 1, 9);
            4:
                Res := Format(Rec.DP0_10, 1, 9);
            5:
                Res := Format(Rec.DP0_10, -(L + 1), 9);
        end;
    end;

    [TryFunction]
    local procedure T_DP0_10_FS(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.DP0_10, 0, '<Precision,2:2><Standard Format,0>'));
        case Kind of
            0:
                Res := Format(Rec.DP0_10, 0, '<Precision,2:2><Standard Format,0>');
            1:
                Res := Format(Rec.DP0_10, L - 1, '<Precision,2:2><Standard Format,0>');
            2:
                Res := Format(Rec.DP0_10, L, '<Precision,2:2><Standard Format,0>');
            3:
                Res := Format(Rec.DP0_10, L + 1, '<Precision,2:2><Standard Format,0>');
            4:
                Res := Format(Rec.DP0_10, 1, '<Precision,2:2><Standard Format,0>');
            5:
                Res := Format(Rec.DP0_10, -(L + 1), '<Precision,2:2><Standard Format,0>');
        end;
    end;

    [Test]
    procedure M_DP0_10()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Matrix";
        Line: TextBuilder;
        Res: Text;
        K: Integer;
    begin
        Rec.DP0_10 := 0;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP0_10_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP0_10_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP0_10_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v0', Line.ToText());
        Rec.DP0_10 := 12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP0_10_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP0_10_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP0_10_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v1', Line.ToText());
        Rec.DP0_10 := -12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP0_10_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP0_10_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP0_10_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v2', Line.ToText());
        Rec.DP0_10 := 1234567.891;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP0_10_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP0_10_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP0_10_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v3', Line.ToText());
        Rec.DP0_10 := 5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP0_10_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP0_10_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP0_10_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v4', Line.ToText());
        Rec.DP0_10 := 0.5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP0_10_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP0_10_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP0_10_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v5', Line.ToText());
        Observer.Expect('v0', '[0]|[0]|[0.00]|[0]|[0]|[0.0]|[0]|[0]|[0.00]|[ 0]|[ 0]|[ 0.00]|[0]|[0]|[0]|[0]|[0]|[0.00]|');
        Observer.Expect('v1', '[12.3456]|[12.3456]|[12.35]|[12.345]|[12.345]|[12.3]|[12.3456]|[12.3456]|[12.35]|[ 12.3456]|[ 12.3456]|[ 12.35]|[1]|[1]|[1]|[12.3456]|[12.3456]|[12.35]|');
        Observer.Expect('v2', '[-12.3456]|[-12.3456]|[-12.35]|[-12.345]|[-12.345]|[-12.3]|[-12.3456]|[-12.3456]|[-12.35]|[ -12.3456]|[ -12.3456]|[ -12.35]|[-]|[-]|[-]|[-12.3456]|[-12.3456]|[-12.35]|');
        Observer.Expect('v3', '[1,234,567.891]|[1234567.891]|[1,234,567.89]|[1,234,567.89]|[1234567.89]|[1,234,567.8]|[1,234,567.891]|[1234567.891]|[1,234,567.89]|[ 1,234,567.891]|[ 1234567.891]|[ 1,234,567.89]|[1]|[1]|[1]|[1,234,567.891]|[1234567.891]|[1,234,567.89]|');
        Observer.Expect('v4', '[5]|[5]|[5.00]|[5]|[5]|[5.0]|[5]|[5]|[5.00]|[ 5]|[ 5]|[ 5.00]|[5]|[5]|[5]|[5]|[5]|[5.00]|');
        Observer.Expect('v5', '[0.5]|[0.5]|[0.50]|[0.]|[0.]|[0.5]|[0.5]|[0.5]|[0.50]|[ 0.5]|[ 0.5]|[ 0.50]|[0]|[0]|[0]|[0.5]|[0.5]|[0.50]|');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure T_DP2__F0(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.DP2_, 0, 0));
        case Kind of
            0:
                Res := Format(Rec.DP2_, 0, 0);
            1:
                Res := Format(Rec.DP2_, L - 1, 0);
            2:
                Res := Format(Rec.DP2_, L, 0);
            3:
                Res := Format(Rec.DP2_, L + 1, 0);
            4:
                Res := Format(Rec.DP2_, 1, 0);
            5:
                Res := Format(Rec.DP2_, -(L + 1), 0);
        end;
    end;

    [TryFunction]
    local procedure T_DP2__F9(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.DP2_, 0, 9));
        case Kind of
            0:
                Res := Format(Rec.DP2_, 0, 9);
            1:
                Res := Format(Rec.DP2_, L - 1, 9);
            2:
                Res := Format(Rec.DP2_, L, 9);
            3:
                Res := Format(Rec.DP2_, L + 1, 9);
            4:
                Res := Format(Rec.DP2_, 1, 9);
            5:
                Res := Format(Rec.DP2_, -(L + 1), 9);
        end;
    end;

    [TryFunction]
    local procedure T_DP2__FS(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.DP2_, 0, '<Precision,2:2><Standard Format,0>'));
        case Kind of
            0:
                Res := Format(Rec.DP2_, 0, '<Precision,2:2><Standard Format,0>');
            1:
                Res := Format(Rec.DP2_, L - 1, '<Precision,2:2><Standard Format,0>');
            2:
                Res := Format(Rec.DP2_, L, '<Precision,2:2><Standard Format,0>');
            3:
                Res := Format(Rec.DP2_, L + 1, '<Precision,2:2><Standard Format,0>');
            4:
                Res := Format(Rec.DP2_, 1, '<Precision,2:2><Standard Format,0>');
            5:
                Res := Format(Rec.DP2_, -(L + 1), '<Precision,2:2><Standard Format,0>');
        end;
    end;

    [Test]
    procedure M_DP2_()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Matrix";
        Line: TextBuilder;
        Res: Text;
        K: Integer;
    begin
        Rec.DP2_ := 0;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP2__F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP2__F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP2__FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v0', Line.ToText());
        Rec.DP2_ := 12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP2__F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP2__F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP2__FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v1', Line.ToText());
        Rec.DP2_ := -12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP2__F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP2__F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP2__FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v2', Line.ToText());
        Rec.DP2_ := 1234567.891;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP2__F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP2__F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP2__FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v3', Line.ToText());
        Rec.DP2_ := 5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP2__F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP2__F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP2__FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v4', Line.ToText());
        Rec.DP2_ := 0.5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_DP2__F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP2__F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_DP2__FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v5', Line.ToText());
        Observer.Expect('v0', '[0.00]|[0.00]|[0.00]|[0.0]|[0.0]|[0.0]|[0.00]|[0.00]|[0.00]|[ 0.00]|[ 0.00]|[ 0.00]|[0]|[0]|[0]|[0.00]|[0.00]|[0.00]|');
        Observer.Expect('v1', '[12.3456]|[12.3456]|[12.35]|[12.345]|[12.345]|[12.3]|[12.3456]|[12.3456]|[12.35]|[ 12.3456]|[ 12.3456]|[ 12.35]|[1]|[1]|[1]|[12.3456]|[12.3456]|[12.35]|');
        Observer.Expect('v2', '[-12.3456]|[-12.3456]|[-12.35]|[-12.345]|[-12.345]|[-12.3]|[-12.3456]|[-12.3456]|[-12.35]|[ -12.3456]|[ -12.3456]|[ -12.35]|[-]|[-]|[-]|[-12.3456]|[-12.3456]|[-12.35]|');
        Observer.Expect('v3', '[1,234,567.891]|[1234567.891]|[1,234,567.89]|[1,234,567.89]|[1234567.89]|[1,234,567.8]|[1,234,567.891]|[1234567.891]|[1,234,567.89]|[ 1,234,567.891]|[ 1234567.891]|[ 1,234,567.89]|[1]|[1]|[1]|[1,234,567.891]|[1234567.891]|[1,234,567.89]|');
        Observer.Expect('v4', '[5.00]|[5.00]|[5.00]|[5.0]|[5.0]|[5.0]|[5.00]|[5.00]|[5.00]|[ 5.00]|[ 5.00]|[ 5.00]|[5]|[5]|[5]|[5.00]|[5.00]|[5.00]|');
        Observer.Expect('v5', '[0.50]|[0.50]|[0.50]|[0.5]|[0.5]|[0.5]|[0.50]|[0.50]|[0.50]|[ 0.50]|[ 0.50]|[ 0.50]|[0]|[0]|[0]|[0.50]|[0.50]|[0.50]|');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure T_AF1_Om_F0(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF1_Om, 0, 0));
        case Kind of
            0:
                Res := Format(Rec.AF1_Om, 0, 0);
            1:
                Res := Format(Rec.AF1_Om, L - 1, 0);
            2:
                Res := Format(Rec.AF1_Om, L, 0);
            3:
                Res := Format(Rec.AF1_Om, L + 1, 0);
            4:
                Res := Format(Rec.AF1_Om, 1, 0);
            5:
                Res := Format(Rec.AF1_Om, -(L + 1), 0);
        end;
    end;

    [TryFunction]
    local procedure T_AF1_Om_F9(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF1_Om, 0, 9));
        case Kind of
            0:
                Res := Format(Rec.AF1_Om, 0, 9);
            1:
                Res := Format(Rec.AF1_Om, L - 1, 9);
            2:
                Res := Format(Rec.AF1_Om, L, 9);
            3:
                Res := Format(Rec.AF1_Om, L + 1, 9);
            4:
                Res := Format(Rec.AF1_Om, 1, 9);
            5:
                Res := Format(Rec.AF1_Om, -(L + 1), 9);
        end;
    end;

    [TryFunction]
    local procedure T_AF1_Om_FS(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF1_Om, 0, '<Precision,2:2><Standard Format,0>'));
        case Kind of
            0:
                Res := Format(Rec.AF1_Om, 0, '<Precision,2:2><Standard Format,0>');
            1:
                Res := Format(Rec.AF1_Om, L - 1, '<Precision,2:2><Standard Format,0>');
            2:
                Res := Format(Rec.AF1_Om, L, '<Precision,2:2><Standard Format,0>');
            3:
                Res := Format(Rec.AF1_Om, L + 1, '<Precision,2:2><Standard Format,0>');
            4:
                Res := Format(Rec.AF1_Om, 1, '<Precision,2:2><Standard Format,0>');
            5:
                Res := Format(Rec.AF1_Om, -(L + 1), '<Precision,2:2><Standard Format,0>');
        end;
    end;

#if BC28PLUS
    [Test]
    procedure M_AF1_Om()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Matrix";
        Line: TextBuilder;
        Res: Text;
        K: Integer;
    begin
        Rec.AF1_Om := 0;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF1_Om_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Om_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Om_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v0', Line.ToText());
        Rec.AF1_Om := 12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF1_Om_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Om_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Om_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v1', Line.ToText());
        Rec.AF1_Om := -12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF1_Om_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Om_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Om_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v2', Line.ToText());
        Rec.AF1_Om := 1234567.891;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF1_Om_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Om_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Om_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v3', Line.ToText());
        Rec.AF1_Om := 5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF1_Om_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Om_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Om_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v4', Line.ToText());
        Rec.AF1_Om := 0.5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF1_Om_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Om_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Om_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v5', Line.ToText());
        Observer.Expect('v0', '[0.00]|[0.00]|[0.00]|[0.0]|[0.0]|[0.0]|[0.00]|[0.00]|[0.00]|[ 0.00]|[ 0.00]|[ 0.00]|[0]|[0]|[0]|[0.00]|[0.00]|[0.00]|');
        Observer.Expect('v1', '[12.35]|[12.35]|[12.35]|[12.3]|[12.3]|[12.3]|[12.35]|[12.35]|[12.35]|[ 12.35]|[ 12.35]|[ 12.35]|[1]|[1]|[1]|[12.35]|[12.35]|[12.35]|');
        Observer.Expect('v2', '[-12.35]|[-12.35]|[-12.35]|[-12.3]|[-12.3]|[-12.3]|[-12.35]|[-12.35]|[-12.35]|[ -12.35]|[ -12.35]|[ -12.35]|[-]|[-]|[-]|[-12.35]|[-12.35]|[-12.35]|');
        Observer.Expect('v3', '[1,234,567.89]|[1234567.89]|[1,234,567.89]|[1,234,567.8]|[1234567.8]|[1,234,567.8]|[1,234,567.89]|[1234567.89]|[1,234,567.89]|[ 1,234,567.89]|[ 1234567.89]|[ 1,234,567.89]|[1]|[1]|[1]|[1,234,567.89]|[1234567.89]|[1,234,567.89]|');
        Observer.Expect('v4', '[5.00]|[5.00]|[5.00]|[5.0]|[5.0]|[5.0]|[5.00]|[5.00]|[5.00]|[ 5.00]|[ 5.00]|[ 5.00]|[5]|[5]|[5]|[5.00]|[5.00]|[5.00]|');
        Observer.Expect('v5', '[0.50]|[0.50]|[0.50]|[0.5]|[0.5]|[0.5]|[0.50]|[0.50]|[0.50]|[ 0.50]|[ 0.50]|[ 0.50]|[0]|[0]|[0]|[0.50]|[0.50]|[0.50]|');
        Observer.Verify();
    end;
#endif

    [TryFunction]
    local procedure T_AF1_Om_DP_F0(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF1_Om_DP, 0, 0));
        case Kind of
            0:
                Res := Format(Rec.AF1_Om_DP, 0, 0);
            1:
                Res := Format(Rec.AF1_Om_DP, L - 1, 0);
            2:
                Res := Format(Rec.AF1_Om_DP, L, 0);
            3:
                Res := Format(Rec.AF1_Om_DP, L + 1, 0);
            4:
                Res := Format(Rec.AF1_Om_DP, 1, 0);
            5:
                Res := Format(Rec.AF1_Om_DP, -(L + 1), 0);
        end;
    end;

    [TryFunction]
    local procedure T_AF1_Om_DP_F9(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF1_Om_DP, 0, 9));
        case Kind of
            0:
                Res := Format(Rec.AF1_Om_DP, 0, 9);
            1:
                Res := Format(Rec.AF1_Om_DP, L - 1, 9);
            2:
                Res := Format(Rec.AF1_Om_DP, L, 9);
            3:
                Res := Format(Rec.AF1_Om_DP, L + 1, 9);
            4:
                Res := Format(Rec.AF1_Om_DP, 1, 9);
            5:
                Res := Format(Rec.AF1_Om_DP, -(L + 1), 9);
        end;
    end;

    [TryFunction]
    local procedure T_AF1_Om_DP_FS(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF1_Om_DP, 0, '<Precision,2:2><Standard Format,0>'));
        case Kind of
            0:
                Res := Format(Rec.AF1_Om_DP, 0, '<Precision,2:2><Standard Format,0>');
            1:
                Res := Format(Rec.AF1_Om_DP, L - 1, '<Precision,2:2><Standard Format,0>');
            2:
                Res := Format(Rec.AF1_Om_DP, L, '<Precision,2:2><Standard Format,0>');
            3:
                Res := Format(Rec.AF1_Om_DP, L + 1, '<Precision,2:2><Standard Format,0>');
            4:
                Res := Format(Rec.AF1_Om_DP, 1, '<Precision,2:2><Standard Format,0>');
            5:
                Res := Format(Rec.AF1_Om_DP, -(L + 1), '<Precision,2:2><Standard Format,0>');
        end;
    end;

#if BC28PLUS
    [Test]
    procedure M_AF1_Om_DP()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Matrix";
        Line: TextBuilder;
        Res: Text;
        K: Integer;
    begin
        Rec.AF1_Om_DP := 0;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF1_Om_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Om_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Om_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v0', Line.ToText());
        Rec.AF1_Om_DP := 12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF1_Om_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Om_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Om_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v1', Line.ToText());
        Rec.AF1_Om_DP := -12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF1_Om_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Om_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Om_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v2', Line.ToText());
        Rec.AF1_Om_DP := 1234567.891;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF1_Om_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Om_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Om_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v3', Line.ToText());
        Rec.AF1_Om_DP := 5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF1_Om_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Om_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Om_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v4', Line.ToText());
        Rec.AF1_Om_DP := 0.5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF1_Om_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Om_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Om_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v5', Line.ToText());
        Observer.Expect('v0', '[0.00]|[0.00]|[0.00]|[0.0]|[0.0]|[0.0]|[0.00]|[0.00]|[0.00]|[ 0.00]|[ 0.00]|[ 0.00]|[0]|[0]|[0]|[0.00]|[0.00]|[0.00]|');
        Observer.Expect('v1', '[12.35]|[12.35]|[12.35]|[12.3]|[12.3]|[12.3]|[12.35]|[12.35]|[12.35]|[ 12.35]|[ 12.35]|[ 12.35]|[1]|[1]|[1]|[12.35]|[12.35]|[12.35]|');
        Observer.Expect('v2', '[-12.35]|[-12.35]|[-12.35]|[-12.3]|[-12.3]|[-12.3]|[-12.35]|[-12.35]|[-12.35]|[ -12.35]|[ -12.35]|[ -12.35]|[-]|[-]|[-]|[-12.35]|[-12.35]|[-12.35]|');
        Observer.Expect('v3', '[1,234,567.89]|[1234567.89]|[1,234,567.89]|[1,234,567.8]|[1234567.8]|[1,234,567.8]|[1,234,567.89]|[1234567.89]|[1,234,567.89]|[ 1,234,567.89]|[ 1234567.89]|[ 1,234,567.89]|[1]|[1]|[1]|[1,234,567.89]|[1234567.89]|[1,234,567.89]|');
        Observer.Expect('v4', '[5.00]|[5.00]|[5.00]|[5.0]|[5.0]|[5.0]|[5.00]|[5.00]|[5.00]|[ 5.00]|[ 5.00]|[ 5.00]|[5]|[5]|[5]|[5.00]|[5.00]|[5.00]|');
        Observer.Expect('v5', '[0.50]|[0.50]|[0.50]|[0.5]|[0.5]|[0.5]|[0.50]|[0.50]|[0.50]|[ 0.50]|[ 0.50]|[ 0.50]|[0]|[0]|[0]|[0.50]|[0.50]|[0.50]|');
        Observer.Verify();
    end;
#endif

    [TryFunction]
    local procedure T_AF1_Bl_F0(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF1_Bl, 0, 0));
        case Kind of
            0:
                Res := Format(Rec.AF1_Bl, 0, 0);
            1:
                Res := Format(Rec.AF1_Bl, L - 1, 0);
            2:
                Res := Format(Rec.AF1_Bl, L, 0);
            3:
                Res := Format(Rec.AF1_Bl, L + 1, 0);
            4:
                Res := Format(Rec.AF1_Bl, 1, 0);
            5:
                Res := Format(Rec.AF1_Bl, -(L + 1), 0);
        end;
    end;

    [TryFunction]
    local procedure T_AF1_Bl_F9(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF1_Bl, 0, 9));
        case Kind of
            0:
                Res := Format(Rec.AF1_Bl, 0, 9);
            1:
                Res := Format(Rec.AF1_Bl, L - 1, 9);
            2:
                Res := Format(Rec.AF1_Bl, L, 9);
            3:
                Res := Format(Rec.AF1_Bl, L + 1, 9);
            4:
                Res := Format(Rec.AF1_Bl, 1, 9);
            5:
                Res := Format(Rec.AF1_Bl, -(L + 1), 9);
        end;
    end;

    [TryFunction]
    local procedure T_AF1_Bl_FS(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF1_Bl, 0, '<Precision,2:2><Standard Format,0>'));
        case Kind of
            0:
                Res := Format(Rec.AF1_Bl, 0, '<Precision,2:2><Standard Format,0>');
            1:
                Res := Format(Rec.AF1_Bl, L - 1, '<Precision,2:2><Standard Format,0>');
            2:
                Res := Format(Rec.AF1_Bl, L, '<Precision,2:2><Standard Format,0>');
            3:
                Res := Format(Rec.AF1_Bl, L + 1, '<Precision,2:2><Standard Format,0>');
            4:
                Res := Format(Rec.AF1_Bl, 1, '<Precision,2:2><Standard Format,0>');
            5:
                Res := Format(Rec.AF1_Bl, -(L + 1), '<Precision,2:2><Standard Format,0>');
        end;
    end;

#if BC28PLUS
    [Test]
    procedure M_AF1_Bl()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Matrix";
        Line: TextBuilder;
        Res: Text;
        K: Integer;
    begin
        Rec.AF1_Bl := 0;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF1_Bl_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Bl_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Bl_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v0', Line.ToText());
        Rec.AF1_Bl := 12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF1_Bl_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Bl_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Bl_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v1', Line.ToText());
        Rec.AF1_Bl := -12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF1_Bl_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Bl_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Bl_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v2', Line.ToText());
        Rec.AF1_Bl := 1234567.891;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF1_Bl_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Bl_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Bl_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v3', Line.ToText());
        Rec.AF1_Bl := 5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF1_Bl_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Bl_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Bl_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v4', Line.ToText());
        Rec.AF1_Bl := 0.5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF1_Bl_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Bl_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Bl_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v5', Line.ToText());
        Observer.Expect('v0', '[0.00]|[0.00]|[0.00]|[0.0]|[0.0]|[0.0]|[0.00]|[0.00]|[0.00]|[ 0.00]|[ 0.00]|[ 0.00]|[0]|[0]|[0]|[0.00]|[0.00]|[0.00]|');
        Observer.Expect('v1', '[12.35]|[12.35]|[12.35]|[12.3]|[12.3]|[12.3]|[12.35]|[12.35]|[12.35]|[ 12.35]|[ 12.35]|[ 12.35]|[1]|[1]|[1]|[12.35]|[12.35]|[12.35]|');
        Observer.Expect('v2', '[-12.35]|[-12.35]|[-12.35]|[-12.3]|[-12.3]|[-12.3]|[-12.35]|[-12.35]|[-12.35]|[ -12.35]|[ -12.35]|[ -12.35]|[-]|[-]|[-]|[-12.35]|[-12.35]|[-12.35]|');
        Observer.Expect('v3', '[1,234,567.89]|[1234567.89]|[1,234,567.89]|[1,234,567.8]|[1234567.8]|[1,234,567.8]|[1,234,567.89]|[1234567.89]|[1,234,567.89]|[ 1,234,567.89]|[ 1234567.89]|[ 1,234,567.89]|[1]|[1]|[1]|[1,234,567.89]|[1234567.89]|[1,234,567.89]|');
        Observer.Expect('v4', '[5.00]|[5.00]|[5.00]|[5.0]|[5.0]|[5.0]|[5.00]|[5.00]|[5.00]|[ 5.00]|[ 5.00]|[ 5.00]|[5]|[5]|[5]|[5.00]|[5.00]|[5.00]|');
        Observer.Expect('v5', '[0.50]|[0.50]|[0.50]|[0.5]|[0.5]|[0.5]|[0.50]|[0.50]|[0.50]|[ 0.50]|[ 0.50]|[ 0.50]|[0]|[0]|[0]|[0.50]|[0.50]|[0.50]|');
        Observer.Verify();
    end;
#endif

    [TryFunction]
    local procedure T_AF1_Bl_DP_F0(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF1_Bl_DP, 0, 0));
        case Kind of
            0:
                Res := Format(Rec.AF1_Bl_DP, 0, 0);
            1:
                Res := Format(Rec.AF1_Bl_DP, L - 1, 0);
            2:
                Res := Format(Rec.AF1_Bl_DP, L, 0);
            3:
                Res := Format(Rec.AF1_Bl_DP, L + 1, 0);
            4:
                Res := Format(Rec.AF1_Bl_DP, 1, 0);
            5:
                Res := Format(Rec.AF1_Bl_DP, -(L + 1), 0);
        end;
    end;

    [TryFunction]
    local procedure T_AF1_Bl_DP_F9(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF1_Bl_DP, 0, 9));
        case Kind of
            0:
                Res := Format(Rec.AF1_Bl_DP, 0, 9);
            1:
                Res := Format(Rec.AF1_Bl_DP, L - 1, 9);
            2:
                Res := Format(Rec.AF1_Bl_DP, L, 9);
            3:
                Res := Format(Rec.AF1_Bl_DP, L + 1, 9);
            4:
                Res := Format(Rec.AF1_Bl_DP, 1, 9);
            5:
                Res := Format(Rec.AF1_Bl_DP, -(L + 1), 9);
        end;
    end;

    [TryFunction]
    local procedure T_AF1_Bl_DP_FS(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF1_Bl_DP, 0, '<Precision,2:2><Standard Format,0>'));
        case Kind of
            0:
                Res := Format(Rec.AF1_Bl_DP, 0, '<Precision,2:2><Standard Format,0>');
            1:
                Res := Format(Rec.AF1_Bl_DP, L - 1, '<Precision,2:2><Standard Format,0>');
            2:
                Res := Format(Rec.AF1_Bl_DP, L, '<Precision,2:2><Standard Format,0>');
            3:
                Res := Format(Rec.AF1_Bl_DP, L + 1, '<Precision,2:2><Standard Format,0>');
            4:
                Res := Format(Rec.AF1_Bl_DP, 1, '<Precision,2:2><Standard Format,0>');
            5:
                Res := Format(Rec.AF1_Bl_DP, -(L + 1), '<Precision,2:2><Standard Format,0>');
        end;
    end;

#if BC28PLUS
    [Test]
    procedure M_AF1_Bl_DP()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Matrix";
        Line: TextBuilder;
        Res: Text;
        K: Integer;
    begin
        Rec.AF1_Bl_DP := 0;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF1_Bl_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Bl_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Bl_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v0', Line.ToText());
        Rec.AF1_Bl_DP := 12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF1_Bl_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Bl_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Bl_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v1', Line.ToText());
        Rec.AF1_Bl_DP := -12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF1_Bl_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Bl_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Bl_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v2', Line.ToText());
        Rec.AF1_Bl_DP := 1234567.891;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF1_Bl_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Bl_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Bl_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v3', Line.ToText());
        Rec.AF1_Bl_DP := 5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF1_Bl_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Bl_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Bl_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v4', Line.ToText());
        Rec.AF1_Bl_DP := 0.5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF1_Bl_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Bl_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Bl_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v5', Line.ToText());
        Observer.Expect('v0', '[0.00]|[0.00]|[0.00]|[0.0]|[0.0]|[0.0]|[0.00]|[0.00]|[0.00]|[ 0.00]|[ 0.00]|[ 0.00]|[0]|[0]|[0]|[0.00]|[0.00]|[0.00]|');
        Observer.Expect('v1', '[12.35]|[12.35]|[12.35]|[12.3]|[12.3]|[12.3]|[12.35]|[12.35]|[12.35]|[ 12.35]|[ 12.35]|[ 12.35]|[1]|[1]|[1]|[12.35]|[12.35]|[12.35]|');
        Observer.Expect('v2', '[-12.35]|[-12.35]|[-12.35]|[-12.3]|[-12.3]|[-12.3]|[-12.35]|[-12.35]|[-12.35]|[ -12.35]|[ -12.35]|[ -12.35]|[-]|[-]|[-]|[-12.35]|[-12.35]|[-12.35]|');
        Observer.Expect('v3', '[1,234,567.89]|[1234567.89]|[1,234,567.89]|[1,234,567.8]|[1234567.8]|[1,234,567.8]|[1,234,567.89]|[1234567.89]|[1,234,567.89]|[ 1,234,567.89]|[ 1234567.89]|[ 1,234,567.89]|[1]|[1]|[1]|[1,234,567.89]|[1234567.89]|[1,234,567.89]|');
        Observer.Expect('v4', '[5.00]|[5.00]|[5.00]|[5.0]|[5.0]|[5.0]|[5.00]|[5.00]|[5.00]|[ 5.00]|[ 5.00]|[ 5.00]|[5]|[5]|[5]|[5.00]|[5.00]|[5.00]|');
        Observer.Expect('v5', '[0.50]|[0.50]|[0.50]|[0.5]|[0.5]|[0.5]|[0.50]|[0.50]|[0.50]|[ 0.50]|[ 0.50]|[ 0.50]|[0]|[0]|[0]|[0.50]|[0.50]|[0.50]|');
        Observer.Verify();
    end;
#endif

    [TryFunction]
    local procedure T_AF1_Va_F0(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF1_Va, 0, 0));
        case Kind of
            0:
                Res := Format(Rec.AF1_Va, 0, 0);
            1:
                Res := Format(Rec.AF1_Va, L - 1, 0);
            2:
                Res := Format(Rec.AF1_Va, L, 0);
            3:
                Res := Format(Rec.AF1_Va, L + 1, 0);
            4:
                Res := Format(Rec.AF1_Va, 1, 0);
            5:
                Res := Format(Rec.AF1_Va, -(L + 1), 0);
        end;
    end;

    [TryFunction]
    local procedure T_AF1_Va_F9(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF1_Va, 0, 9));
        case Kind of
            0:
                Res := Format(Rec.AF1_Va, 0, 9);
            1:
                Res := Format(Rec.AF1_Va, L - 1, 9);
            2:
                Res := Format(Rec.AF1_Va, L, 9);
            3:
                Res := Format(Rec.AF1_Va, L + 1, 9);
            4:
                Res := Format(Rec.AF1_Va, 1, 9);
            5:
                Res := Format(Rec.AF1_Va, -(L + 1), 9);
        end;
    end;

    [TryFunction]
    local procedure T_AF1_Va_FS(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF1_Va, 0, '<Precision,2:2><Standard Format,0>'));
        case Kind of
            0:
                Res := Format(Rec.AF1_Va, 0, '<Precision,2:2><Standard Format,0>');
            1:
                Res := Format(Rec.AF1_Va, L - 1, '<Precision,2:2><Standard Format,0>');
            2:
                Res := Format(Rec.AF1_Va, L, '<Precision,2:2><Standard Format,0>');
            3:
                Res := Format(Rec.AF1_Va, L + 1, '<Precision,2:2><Standard Format,0>');
            4:
                Res := Format(Rec.AF1_Va, 1, '<Precision,2:2><Standard Format,0>');
            5:
                Res := Format(Rec.AF1_Va, -(L + 1), '<Precision,2:2><Standard Format,0>');
        end;
    end;

#if BC28PLUS
    [Test]
    procedure M_AF1_Va()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Matrix";
        Line: TextBuilder;
        Res: Text;
        K: Integer;
    begin
        Rec.AF1_Va := 0;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF1_Va_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Va_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Va_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v0', Line.ToText());
        Rec.AF1_Va := 12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF1_Va_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Va_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Va_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v1', Line.ToText());
        Rec.AF1_Va := -12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF1_Va_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Va_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Va_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v2', Line.ToText());
        Rec.AF1_Va := 1234567.891;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF1_Va_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Va_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Va_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v3', Line.ToText());
        Rec.AF1_Va := 5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF1_Va_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Va_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Va_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v4', Line.ToText());
        Rec.AF1_Va := 0.5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF1_Va_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Va_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Va_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v5', Line.ToText());
        Observer.Expect('v0', '[0.00]|[0.00]|[0.00]|[0.0]|[0.0]|[0.0]|[0.00]|[0.00]|[0.00]|[ 0.00]|[ 0.00]|[ 0.00]|[0]|[0]|[0]|[0.00]|[0.00]|[0.00]|');
        Observer.Expect('v1', '[12.35]|[12.35]|[12.35]|[12.3]|[12.3]|[12.3]|[12.35]|[12.35]|[12.35]|[ 12.35]|[ 12.35]|[ 12.35]|[1]|[1]|[1]|[12.35]|[12.35]|[12.35]|');
        Observer.Expect('v2', '[-12.35]|[-12.35]|[-12.35]|[-12.3]|[-12.3]|[-12.3]|[-12.35]|[-12.35]|[-12.35]|[ -12.35]|[ -12.35]|[ -12.35]|[-]|[-]|[-]|[-12.35]|[-12.35]|[-12.35]|');
        Observer.Expect('v3', '[1,234,567.89]|[1234567.89]|[1,234,567.89]|[1,234,567.8]|[1234567.8]|[1,234,567.8]|[1,234,567.89]|[1234567.89]|[1,234,567.89]|[ 1,234,567.89]|[ 1234567.89]|[ 1,234,567.89]|[1]|[1]|[1]|[1,234,567.89]|[1234567.89]|[1,234,567.89]|');
        Observer.Expect('v4', '[5.00]|[5.00]|[5.00]|[5.0]|[5.0]|[5.0]|[5.00]|[5.00]|[5.00]|[ 5.00]|[ 5.00]|[ 5.00]|[5]|[5]|[5]|[5.00]|[5.00]|[5.00]|');
        Observer.Expect('v5', '[0.50]|[0.50]|[0.50]|[0.5]|[0.5]|[0.5]|[0.50]|[0.50]|[0.50]|[ 0.50]|[ 0.50]|[ 0.50]|[0]|[0]|[0]|[0.50]|[0.50]|[0.50]|');
        Observer.Verify();
    end;
#endif

    [TryFunction]
    local procedure T_AF1_Va_DP_F0(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF1_Va_DP, 0, 0));
        case Kind of
            0:
                Res := Format(Rec.AF1_Va_DP, 0, 0);
            1:
                Res := Format(Rec.AF1_Va_DP, L - 1, 0);
            2:
                Res := Format(Rec.AF1_Va_DP, L, 0);
            3:
                Res := Format(Rec.AF1_Va_DP, L + 1, 0);
            4:
                Res := Format(Rec.AF1_Va_DP, 1, 0);
            5:
                Res := Format(Rec.AF1_Va_DP, -(L + 1), 0);
        end;
    end;

    [TryFunction]
    local procedure T_AF1_Va_DP_F9(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF1_Va_DP, 0, 9));
        case Kind of
            0:
                Res := Format(Rec.AF1_Va_DP, 0, 9);
            1:
                Res := Format(Rec.AF1_Va_DP, L - 1, 9);
            2:
                Res := Format(Rec.AF1_Va_DP, L, 9);
            3:
                Res := Format(Rec.AF1_Va_DP, L + 1, 9);
            4:
                Res := Format(Rec.AF1_Va_DP, 1, 9);
            5:
                Res := Format(Rec.AF1_Va_DP, -(L + 1), 9);
        end;
    end;

    [TryFunction]
    local procedure T_AF1_Va_DP_FS(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF1_Va_DP, 0, '<Precision,2:2><Standard Format,0>'));
        case Kind of
            0:
                Res := Format(Rec.AF1_Va_DP, 0, '<Precision,2:2><Standard Format,0>');
            1:
                Res := Format(Rec.AF1_Va_DP, L - 1, '<Precision,2:2><Standard Format,0>');
            2:
                Res := Format(Rec.AF1_Va_DP, L, '<Precision,2:2><Standard Format,0>');
            3:
                Res := Format(Rec.AF1_Va_DP, L + 1, '<Precision,2:2><Standard Format,0>');
            4:
                Res := Format(Rec.AF1_Va_DP, 1, '<Precision,2:2><Standard Format,0>');
            5:
                Res := Format(Rec.AF1_Va_DP, -(L + 1), '<Precision,2:2><Standard Format,0>');
        end;
    end;

#if BC28PLUS
    [Test]
    procedure M_AF1_Va_DP()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Matrix";
        Line: TextBuilder;
        Res: Text;
        K: Integer;
    begin
        Rec.AF1_Va_DP := 0;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF1_Va_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Va_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Va_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v0', Line.ToText());
        Rec.AF1_Va_DP := 12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF1_Va_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Va_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Va_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v1', Line.ToText());
        Rec.AF1_Va_DP := -12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF1_Va_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Va_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Va_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v2', Line.ToText());
        Rec.AF1_Va_DP := 1234567.891;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF1_Va_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Va_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Va_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v3', Line.ToText());
        Rec.AF1_Va_DP := 5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF1_Va_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Va_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Va_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v4', Line.ToText());
        Rec.AF1_Va_DP := 0.5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF1_Va_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Va_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF1_Va_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v5', Line.ToText());
        Observer.Expect('v0', '[0.00]|[0.00]|[0.00]|[0.0]|[0.0]|[0.0]|[0.00]|[0.00]|[0.00]|[ 0.00]|[ 0.00]|[ 0.00]|[0]|[0]|[0]|[0.00]|[0.00]|[0.00]|');
        Observer.Expect('v1', '[12.35]|[12.35]|[12.35]|[12.3]|[12.3]|[12.3]|[12.35]|[12.35]|[12.35]|[ 12.35]|[ 12.35]|[ 12.35]|[1]|[1]|[1]|[12.35]|[12.35]|[12.35]|');
        Observer.Expect('v2', '[-12.35]|[-12.35]|[-12.35]|[-12.3]|[-12.3]|[-12.3]|[-12.35]|[-12.35]|[-12.35]|[ -12.35]|[ -12.35]|[ -12.35]|[-]|[-]|[-]|[-12.35]|[-12.35]|[-12.35]|');
        Observer.Expect('v3', '[1,234,567.89]|[1234567.89]|[1,234,567.89]|[1,234,567.8]|[1234567.8]|[1,234,567.8]|[1,234,567.89]|[1234567.89]|[1,234,567.89]|[ 1,234,567.89]|[ 1234567.89]|[ 1,234,567.89]|[1]|[1]|[1]|[1,234,567.89]|[1234567.89]|[1,234,567.89]|');
        Observer.Expect('v4', '[5.00]|[5.00]|[5.00]|[5.0]|[5.0]|[5.0]|[5.00]|[5.00]|[5.00]|[ 5.00]|[ 5.00]|[ 5.00]|[5]|[5]|[5]|[5.00]|[5.00]|[5.00]|');
        Observer.Expect('v5', '[0.50]|[0.50]|[0.50]|[0.5]|[0.5]|[0.5]|[0.50]|[0.50]|[0.50]|[ 0.50]|[ 0.50]|[ 0.50]|[0]|[0]|[0]|[0.50]|[0.50]|[0.50]|');
        Observer.Verify();
    end;
#endif

    [TryFunction]
    local procedure T_AF2_Om_F0(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF2_Om, 0, 0));
        case Kind of
            0:
                Res := Format(Rec.AF2_Om, 0, 0);
            1:
                Res := Format(Rec.AF2_Om, L - 1, 0);
            2:
                Res := Format(Rec.AF2_Om, L, 0);
            3:
                Res := Format(Rec.AF2_Om, L + 1, 0);
            4:
                Res := Format(Rec.AF2_Om, 1, 0);
            5:
                Res := Format(Rec.AF2_Om, -(L + 1), 0);
        end;
    end;

    [TryFunction]
    local procedure T_AF2_Om_F9(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF2_Om, 0, 9));
        case Kind of
            0:
                Res := Format(Rec.AF2_Om, 0, 9);
            1:
                Res := Format(Rec.AF2_Om, L - 1, 9);
            2:
                Res := Format(Rec.AF2_Om, L, 9);
            3:
                Res := Format(Rec.AF2_Om, L + 1, 9);
            4:
                Res := Format(Rec.AF2_Om, 1, 9);
            5:
                Res := Format(Rec.AF2_Om, -(L + 1), 9);
        end;
    end;

    [TryFunction]
    local procedure T_AF2_Om_FS(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF2_Om, 0, '<Precision,2:2><Standard Format,0>'));
        case Kind of
            0:
                Res := Format(Rec.AF2_Om, 0, '<Precision,2:2><Standard Format,0>');
            1:
                Res := Format(Rec.AF2_Om, L - 1, '<Precision,2:2><Standard Format,0>');
            2:
                Res := Format(Rec.AF2_Om, L, '<Precision,2:2><Standard Format,0>');
            3:
                Res := Format(Rec.AF2_Om, L + 1, '<Precision,2:2><Standard Format,0>');
            4:
                Res := Format(Rec.AF2_Om, 1, '<Precision,2:2><Standard Format,0>');
            5:
                Res := Format(Rec.AF2_Om, -(L + 1), '<Precision,2:2><Standard Format,0>');
        end;
    end;

    [Test]
    procedure M_AF2_Om()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Matrix";
        Line: TextBuilder;
        Res: Text;
        K: Integer;
    begin
        Rec.AF2_Om := 0;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF2_Om_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Om_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Om_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v0', Line.ToText());
        Rec.AF2_Om := 12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF2_Om_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Om_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Om_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v1', Line.ToText());
        Rec.AF2_Om := -12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF2_Om_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Om_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Om_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v2', Line.ToText());
        Rec.AF2_Om := 1234567.891;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF2_Om_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Om_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Om_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v3', Line.ToText());
        Rec.AF2_Om := 5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF2_Om_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Om_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Om_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v4', Line.ToText());
        Rec.AF2_Om := 0.5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF2_Om_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Om_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Om_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v5', Line.ToText());
        Observer.Expect('v0', '[0.00]|[0.00]|[0.00]|[0.0]|[0.0]|[0.0]|[0.00]|[0.00]|[0.00]|[ 0.00]|[ 0.00]|[ 0.00]|[0]|[0]|[0]|[0.00]|[0.00]|[0.00]|');
        Observer.Expect('v1', '[12.3456]|[12.3456]|[12.35]|[12.345]|[12.345]|[12.3]|[12.3456]|[12.3456]|[12.35]|[ 12.3456]|[ 12.3456]|[ 12.35]|[1]|[1]|[1]|[12.3456]|[12.3456]|[12.35]|');
        Observer.Expect('v2', '[-12.3456]|[-12.3456]|[-12.35]|[-12.345]|[-12.345]|[-12.3]|[-12.3456]|[-12.3456]|[-12.35]|[ -12.3456]|[ -12.3456]|[ -12.35]|[-]|[-]|[-]|[-12.3456]|[-12.3456]|[-12.35]|');
        Observer.Expect('v3', '[1,234,567.891]|[1234567.891]|[1,234,567.89]|[1,234,567.89]|[1234567.89]|[1,234,567.8]|[1,234,567.891]|[1234567.891]|[1,234,567.89]|[ 1,234,567.891]|[ 1234567.891]|[ 1,234,567.89]|[1]|[1]|[1]|[1,234,567.891]|[1234567.891]|[1,234,567.89]|');
        Observer.Expect('v4', '[5.00]|[5.00]|[5.00]|[5.0]|[5.0]|[5.0]|[5.00]|[5.00]|[5.00]|[ 5.00]|[ 5.00]|[ 5.00]|[5]|[5]|[5]|[5.00]|[5.00]|[5.00]|');
        Observer.Expect('v5', '[0.50]|[0.50]|[0.50]|[0.5]|[0.5]|[0.5]|[0.50]|[0.50]|[0.50]|[ 0.50]|[ 0.50]|[ 0.50]|[0]|[0]|[0]|[0.50]|[0.50]|[0.50]|');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure T_AF2_Om_DP_F0(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF2_Om_DP, 0, 0));
        case Kind of
            0:
                Res := Format(Rec.AF2_Om_DP, 0, 0);
            1:
                Res := Format(Rec.AF2_Om_DP, L - 1, 0);
            2:
                Res := Format(Rec.AF2_Om_DP, L, 0);
            3:
                Res := Format(Rec.AF2_Om_DP, L + 1, 0);
            4:
                Res := Format(Rec.AF2_Om_DP, 1, 0);
            5:
                Res := Format(Rec.AF2_Om_DP, -(L + 1), 0);
        end;
    end;

    [TryFunction]
    local procedure T_AF2_Om_DP_F9(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF2_Om_DP, 0, 9));
        case Kind of
            0:
                Res := Format(Rec.AF2_Om_DP, 0, 9);
            1:
                Res := Format(Rec.AF2_Om_DP, L - 1, 9);
            2:
                Res := Format(Rec.AF2_Om_DP, L, 9);
            3:
                Res := Format(Rec.AF2_Om_DP, L + 1, 9);
            4:
                Res := Format(Rec.AF2_Om_DP, 1, 9);
            5:
                Res := Format(Rec.AF2_Om_DP, -(L + 1), 9);
        end;
    end;

    [TryFunction]
    local procedure T_AF2_Om_DP_FS(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF2_Om_DP, 0, '<Precision,2:2><Standard Format,0>'));
        case Kind of
            0:
                Res := Format(Rec.AF2_Om_DP, 0, '<Precision,2:2><Standard Format,0>');
            1:
                Res := Format(Rec.AF2_Om_DP, L - 1, '<Precision,2:2><Standard Format,0>');
            2:
                Res := Format(Rec.AF2_Om_DP, L, '<Precision,2:2><Standard Format,0>');
            3:
                Res := Format(Rec.AF2_Om_DP, L + 1, '<Precision,2:2><Standard Format,0>');
            4:
                Res := Format(Rec.AF2_Om_DP, 1, '<Precision,2:2><Standard Format,0>');
            5:
                Res := Format(Rec.AF2_Om_DP, -(L + 1), '<Precision,2:2><Standard Format,0>');
        end;
    end;

    [Test]
    procedure M_AF2_Om_DP()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Matrix";
        Line: TextBuilder;
        Res: Text;
        K: Integer;
    begin
        Rec.AF2_Om_DP := 0;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF2_Om_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Om_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Om_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v0', Line.ToText());
        Rec.AF2_Om_DP := 12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF2_Om_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Om_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Om_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v1', Line.ToText());
        Rec.AF2_Om_DP := -12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF2_Om_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Om_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Om_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v2', Line.ToText());
        Rec.AF2_Om_DP := 1234567.891;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF2_Om_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Om_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Om_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v3', Line.ToText());
        Rec.AF2_Om_DP := 5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF2_Om_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Om_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Om_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v4', Line.ToText());
        Rec.AF2_Om_DP := 0.5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF2_Om_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Om_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Om_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v5', Line.ToText());
        Observer.Expect('v0', '[0.00]|[0.00]|[0.00]|[0.0]|[0.0]|[0.0]|[0.00]|[0.00]|[0.00]|[ 0.00]|[ 0.00]|[ 0.00]|[0]|[0]|[0]|[0.00]|[0.00]|[0.00]|');
        Observer.Expect('v1', '[12.3456]|[12.3456]|[12.35]|[12.345]|[12.345]|[12.3]|[12.3456]|[12.3456]|[12.35]|[ 12.3456]|[ 12.3456]|[ 12.35]|[1]|[1]|[1]|[12.3456]|[12.3456]|[12.35]|');
        Observer.Expect('v2', '[-12.3456]|[-12.3456]|[-12.35]|[-12.345]|[-12.345]|[-12.3]|[-12.3456]|[-12.3456]|[-12.35]|[ -12.3456]|[ -12.3456]|[ -12.35]|[-]|[-]|[-]|[-12.3456]|[-12.3456]|[-12.35]|');
        Observer.Expect('v3', '[1,234,567.891]|[1234567.891]|[1,234,567.89]|[1,234,567.89]|[1234567.89]|[1,234,567.8]|[1,234,567.891]|[1234567.891]|[1,234,567.89]|[ 1,234,567.891]|[ 1234567.891]|[ 1,234,567.89]|[1]|[1]|[1]|[1,234,567.891]|[1234567.891]|[1,234,567.89]|');
        Observer.Expect('v4', '[5.00]|[5.00]|[5.00]|[5.0]|[5.0]|[5.0]|[5.00]|[5.00]|[5.00]|[ 5.00]|[ 5.00]|[ 5.00]|[5]|[5]|[5]|[5.00]|[5.00]|[5.00]|');
        Observer.Expect('v5', '[0.50]|[0.50]|[0.50]|[0.5]|[0.5]|[0.5]|[0.50]|[0.50]|[0.50]|[ 0.50]|[ 0.50]|[ 0.50]|[0]|[0]|[0]|[0.50]|[0.50]|[0.50]|');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure T_AF2_Bl_F0(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF2_Bl, 0, 0));
        case Kind of
            0:
                Res := Format(Rec.AF2_Bl, 0, 0);
            1:
                Res := Format(Rec.AF2_Bl, L - 1, 0);
            2:
                Res := Format(Rec.AF2_Bl, L, 0);
            3:
                Res := Format(Rec.AF2_Bl, L + 1, 0);
            4:
                Res := Format(Rec.AF2_Bl, 1, 0);
            5:
                Res := Format(Rec.AF2_Bl, -(L + 1), 0);
        end;
    end;

    [TryFunction]
    local procedure T_AF2_Bl_F9(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF2_Bl, 0, 9));
        case Kind of
            0:
                Res := Format(Rec.AF2_Bl, 0, 9);
            1:
                Res := Format(Rec.AF2_Bl, L - 1, 9);
            2:
                Res := Format(Rec.AF2_Bl, L, 9);
            3:
                Res := Format(Rec.AF2_Bl, L + 1, 9);
            4:
                Res := Format(Rec.AF2_Bl, 1, 9);
            5:
                Res := Format(Rec.AF2_Bl, -(L + 1), 9);
        end;
    end;

    [TryFunction]
    local procedure T_AF2_Bl_FS(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF2_Bl, 0, '<Precision,2:2><Standard Format,0>'));
        case Kind of
            0:
                Res := Format(Rec.AF2_Bl, 0, '<Precision,2:2><Standard Format,0>');
            1:
                Res := Format(Rec.AF2_Bl, L - 1, '<Precision,2:2><Standard Format,0>');
            2:
                Res := Format(Rec.AF2_Bl, L, '<Precision,2:2><Standard Format,0>');
            3:
                Res := Format(Rec.AF2_Bl, L + 1, '<Precision,2:2><Standard Format,0>');
            4:
                Res := Format(Rec.AF2_Bl, 1, '<Precision,2:2><Standard Format,0>');
            5:
                Res := Format(Rec.AF2_Bl, -(L + 1), '<Precision,2:2><Standard Format,0>');
        end;
    end;

    [Test]
    procedure M_AF2_Bl()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Matrix";
        Line: TextBuilder;
        Res: Text;
        K: Integer;
    begin
        Rec.AF2_Bl := 0;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF2_Bl_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Bl_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Bl_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v0', Line.ToText());
        Rec.AF2_Bl := 12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF2_Bl_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Bl_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Bl_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v1', Line.ToText());
        Rec.AF2_Bl := -12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF2_Bl_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Bl_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Bl_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v2', Line.ToText());
        Rec.AF2_Bl := 1234567.891;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF2_Bl_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Bl_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Bl_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v3', Line.ToText());
        Rec.AF2_Bl := 5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF2_Bl_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Bl_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Bl_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v4', Line.ToText());
        Rec.AF2_Bl := 0.5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF2_Bl_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Bl_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Bl_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v5', Line.ToText());
        Observer.Expect('v0', '[0.00]|[0.00]|[0.00]|[0.0]|[0.0]|[0.0]|[0.00]|[0.00]|[0.00]|[ 0.00]|[ 0.00]|[ 0.00]|[0]|[0]|[0]|[0.00]|[0.00]|[0.00]|');
        Observer.Expect('v1', '[12.3456]|[12.3456]|[12.35]|[12.345]|[12.345]|[12.3]|[12.3456]|[12.3456]|[12.35]|[ 12.3456]|[ 12.3456]|[ 12.35]|[1]|[1]|[1]|[12.3456]|[12.3456]|[12.35]|');
        Observer.Expect('v2', '[-12.3456]|[-12.3456]|[-12.35]|[-12.345]|[-12.345]|[-12.3]|[-12.3456]|[-12.3456]|[-12.35]|[ -12.3456]|[ -12.3456]|[ -12.35]|[-]|[-]|[-]|[-12.3456]|[-12.3456]|[-12.35]|');
        Observer.Expect('v3', '[1,234,567.891]|[1234567.891]|[1,234,567.89]|[1,234,567.89]|[1234567.89]|[1,234,567.8]|[1,234,567.891]|[1234567.891]|[1,234,567.89]|[ 1,234,567.891]|[ 1234567.891]|[ 1,234,567.89]|[1]|[1]|[1]|[1,234,567.891]|[1234567.891]|[1,234,567.89]|');
        Observer.Expect('v4', '[5.00]|[5.00]|[5.00]|[5.0]|[5.0]|[5.0]|[5.00]|[5.00]|[5.00]|[ 5.00]|[ 5.00]|[ 5.00]|[5]|[5]|[5]|[5.00]|[5.00]|[5.00]|');
        Observer.Expect('v5', '[0.50]|[0.50]|[0.50]|[0.5]|[0.5]|[0.5]|[0.50]|[0.50]|[0.50]|[ 0.50]|[ 0.50]|[ 0.50]|[0]|[0]|[0]|[0.50]|[0.50]|[0.50]|');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure T_AF2_Bl_DP_F0(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF2_Bl_DP, 0, 0));
        case Kind of
            0:
                Res := Format(Rec.AF2_Bl_DP, 0, 0);
            1:
                Res := Format(Rec.AF2_Bl_DP, L - 1, 0);
            2:
                Res := Format(Rec.AF2_Bl_DP, L, 0);
            3:
                Res := Format(Rec.AF2_Bl_DP, L + 1, 0);
            4:
                Res := Format(Rec.AF2_Bl_DP, 1, 0);
            5:
                Res := Format(Rec.AF2_Bl_DP, -(L + 1), 0);
        end;
    end;

    [TryFunction]
    local procedure T_AF2_Bl_DP_F9(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF2_Bl_DP, 0, 9));
        case Kind of
            0:
                Res := Format(Rec.AF2_Bl_DP, 0, 9);
            1:
                Res := Format(Rec.AF2_Bl_DP, L - 1, 9);
            2:
                Res := Format(Rec.AF2_Bl_DP, L, 9);
            3:
                Res := Format(Rec.AF2_Bl_DP, L + 1, 9);
            4:
                Res := Format(Rec.AF2_Bl_DP, 1, 9);
            5:
                Res := Format(Rec.AF2_Bl_DP, -(L + 1), 9);
        end;
    end;

    [TryFunction]
    local procedure T_AF2_Bl_DP_FS(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF2_Bl_DP, 0, '<Precision,2:2><Standard Format,0>'));
        case Kind of
            0:
                Res := Format(Rec.AF2_Bl_DP, 0, '<Precision,2:2><Standard Format,0>');
            1:
                Res := Format(Rec.AF2_Bl_DP, L - 1, '<Precision,2:2><Standard Format,0>');
            2:
                Res := Format(Rec.AF2_Bl_DP, L, '<Precision,2:2><Standard Format,0>');
            3:
                Res := Format(Rec.AF2_Bl_DP, L + 1, '<Precision,2:2><Standard Format,0>');
            4:
                Res := Format(Rec.AF2_Bl_DP, 1, '<Precision,2:2><Standard Format,0>');
            5:
                Res := Format(Rec.AF2_Bl_DP, -(L + 1), '<Precision,2:2><Standard Format,0>');
        end;
    end;

    [Test]
    procedure M_AF2_Bl_DP()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Matrix";
        Line: TextBuilder;
        Res: Text;
        K: Integer;
    begin
        Rec.AF2_Bl_DP := 0;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF2_Bl_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Bl_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Bl_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v0', Line.ToText());
        Rec.AF2_Bl_DP := 12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF2_Bl_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Bl_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Bl_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v1', Line.ToText());
        Rec.AF2_Bl_DP := -12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF2_Bl_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Bl_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Bl_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v2', Line.ToText());
        Rec.AF2_Bl_DP := 1234567.891;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF2_Bl_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Bl_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Bl_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v3', Line.ToText());
        Rec.AF2_Bl_DP := 5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF2_Bl_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Bl_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Bl_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v4', Line.ToText());
        Rec.AF2_Bl_DP := 0.5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF2_Bl_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Bl_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Bl_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v5', Line.ToText());
        Observer.Expect('v0', '[0.00]|[0.00]|[0.00]|[0.0]|[0.0]|[0.0]|[0.00]|[0.00]|[0.00]|[ 0.00]|[ 0.00]|[ 0.00]|[0]|[0]|[0]|[0.00]|[0.00]|[0.00]|');
        Observer.Expect('v1', '[12.3456]|[12.3456]|[12.35]|[12.345]|[12.345]|[12.3]|[12.3456]|[12.3456]|[12.35]|[ 12.3456]|[ 12.3456]|[ 12.35]|[1]|[1]|[1]|[12.3456]|[12.3456]|[12.35]|');
        Observer.Expect('v2', '[-12.3456]|[-12.3456]|[-12.35]|[-12.345]|[-12.345]|[-12.3]|[-12.3456]|[-12.3456]|[-12.35]|[ -12.3456]|[ -12.3456]|[ -12.35]|[-]|[-]|[-]|[-12.3456]|[-12.3456]|[-12.35]|');
        Observer.Expect('v3', '[1,234,567.891]|[1234567.891]|[1,234,567.89]|[1,234,567.89]|[1234567.89]|[1,234,567.8]|[1,234,567.891]|[1234567.891]|[1,234,567.89]|[ 1,234,567.891]|[ 1234567.891]|[ 1,234,567.89]|[1]|[1]|[1]|[1,234,567.891]|[1234567.891]|[1,234,567.89]|');
        Observer.Expect('v4', '[5.00]|[5.00]|[5.00]|[5.0]|[5.0]|[5.0]|[5.00]|[5.00]|[5.00]|[ 5.00]|[ 5.00]|[ 5.00]|[5]|[5]|[5]|[5.00]|[5.00]|[5.00]|');
        Observer.Expect('v5', '[0.50]|[0.50]|[0.50]|[0.5]|[0.5]|[0.5]|[0.50]|[0.50]|[0.50]|[ 0.50]|[ 0.50]|[ 0.50]|[0]|[0]|[0]|[0.50]|[0.50]|[0.50]|');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure T_AF2_Va_F0(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF2_Va, 0, 0));
        case Kind of
            0:
                Res := Format(Rec.AF2_Va, 0, 0);
            1:
                Res := Format(Rec.AF2_Va, L - 1, 0);
            2:
                Res := Format(Rec.AF2_Va, L, 0);
            3:
                Res := Format(Rec.AF2_Va, L + 1, 0);
            4:
                Res := Format(Rec.AF2_Va, 1, 0);
            5:
                Res := Format(Rec.AF2_Va, -(L + 1), 0);
        end;
    end;

    [TryFunction]
    local procedure T_AF2_Va_F9(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF2_Va, 0, 9));
        case Kind of
            0:
                Res := Format(Rec.AF2_Va, 0, 9);
            1:
                Res := Format(Rec.AF2_Va, L - 1, 9);
            2:
                Res := Format(Rec.AF2_Va, L, 9);
            3:
                Res := Format(Rec.AF2_Va, L + 1, 9);
            4:
                Res := Format(Rec.AF2_Va, 1, 9);
            5:
                Res := Format(Rec.AF2_Va, -(L + 1), 9);
        end;
    end;

    [TryFunction]
    local procedure T_AF2_Va_FS(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF2_Va, 0, '<Precision,2:2><Standard Format,0>'));
        case Kind of
            0:
                Res := Format(Rec.AF2_Va, 0, '<Precision,2:2><Standard Format,0>');
            1:
                Res := Format(Rec.AF2_Va, L - 1, '<Precision,2:2><Standard Format,0>');
            2:
                Res := Format(Rec.AF2_Va, L, '<Precision,2:2><Standard Format,0>');
            3:
                Res := Format(Rec.AF2_Va, L + 1, '<Precision,2:2><Standard Format,0>');
            4:
                Res := Format(Rec.AF2_Va, 1, '<Precision,2:2><Standard Format,0>');
            5:
                Res := Format(Rec.AF2_Va, -(L + 1), '<Precision,2:2><Standard Format,0>');
        end;
    end;

    [Test]
    procedure M_AF2_Va()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Matrix";
        Line: TextBuilder;
        Res: Text;
        K: Integer;
    begin
        Rec.AF2_Va := 0;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF2_Va_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Va_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Va_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v0', Line.ToText());
        Rec.AF2_Va := 12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF2_Va_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Va_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Va_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v1', Line.ToText());
        Rec.AF2_Va := -12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF2_Va_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Va_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Va_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v2', Line.ToText());
        Rec.AF2_Va := 1234567.891;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF2_Va_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Va_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Va_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v3', Line.ToText());
        Rec.AF2_Va := 5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF2_Va_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Va_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Va_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v4', Line.ToText());
        Rec.AF2_Va := 0.5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF2_Va_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Va_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Va_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v5', Line.ToText());
        Observer.Expect('v0', '[0.00]|[0.00]|[0.00]|[0.0]|[0.0]|[0.0]|[0.00]|[0.00]|[0.00]|[ 0.00]|[ 0.00]|[ 0.00]|[0]|[0]|[0]|[0.00]|[0.00]|[0.00]|');
        Observer.Expect('v1', '[12.3456]|[12.3456]|[12.35]|[12.345]|[12.345]|[12.3]|[12.3456]|[12.3456]|[12.35]|[ 12.3456]|[ 12.3456]|[ 12.35]|[1]|[1]|[1]|[12.3456]|[12.3456]|[12.35]|');
        Observer.Expect('v2', '[-12.3456]|[-12.3456]|[-12.35]|[-12.345]|[-12.345]|[-12.3]|[-12.3456]|[-12.3456]|[-12.35]|[ -12.3456]|[ -12.3456]|[ -12.35]|[-]|[-]|[-]|[-12.3456]|[-12.3456]|[-12.35]|');
        Observer.Expect('v3', '[1,234,567.891]|[1234567.891]|[1,234,567.89]|[1,234,567.89]|[1234567.89]|[1,234,567.8]|[1,234,567.891]|[1234567.891]|[1,234,567.89]|[ 1,234,567.891]|[ 1234567.891]|[ 1,234,567.89]|[1]|[1]|[1]|[1,234,567.891]|[1234567.891]|[1,234,567.89]|');
        Observer.Expect('v4', '[5.00]|[5.00]|[5.00]|[5.0]|[5.0]|[5.0]|[5.00]|[5.00]|[5.00]|[ 5.00]|[ 5.00]|[ 5.00]|[5]|[5]|[5]|[5.00]|[5.00]|[5.00]|');
        Observer.Expect('v5', '[0.50]|[0.50]|[0.50]|[0.5]|[0.5]|[0.5]|[0.50]|[0.50]|[0.50]|[ 0.50]|[ 0.50]|[ 0.50]|[0]|[0]|[0]|[0.50]|[0.50]|[0.50]|');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure T_AF2_Va_DP_F0(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF2_Va_DP, 0, 0));
        case Kind of
            0:
                Res := Format(Rec.AF2_Va_DP, 0, 0);
            1:
                Res := Format(Rec.AF2_Va_DP, L - 1, 0);
            2:
                Res := Format(Rec.AF2_Va_DP, L, 0);
            3:
                Res := Format(Rec.AF2_Va_DP, L + 1, 0);
            4:
                Res := Format(Rec.AF2_Va_DP, 1, 0);
            5:
                Res := Format(Rec.AF2_Va_DP, -(L + 1), 0);
        end;
    end;

    [TryFunction]
    local procedure T_AF2_Va_DP_F9(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF2_Va_DP, 0, 9));
        case Kind of
            0:
                Res := Format(Rec.AF2_Va_DP, 0, 9);
            1:
                Res := Format(Rec.AF2_Va_DP, L - 1, 9);
            2:
                Res := Format(Rec.AF2_Va_DP, L, 9);
            3:
                Res := Format(Rec.AF2_Va_DP, L + 1, 9);
            4:
                Res := Format(Rec.AF2_Va_DP, 1, 9);
            5:
                Res := Format(Rec.AF2_Va_DP, -(L + 1), 9);
        end;
    end;

    [TryFunction]
    local procedure T_AF2_Va_DP_FS(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF2_Va_DP, 0, '<Precision,2:2><Standard Format,0>'));
        case Kind of
            0:
                Res := Format(Rec.AF2_Va_DP, 0, '<Precision,2:2><Standard Format,0>');
            1:
                Res := Format(Rec.AF2_Va_DP, L - 1, '<Precision,2:2><Standard Format,0>');
            2:
                Res := Format(Rec.AF2_Va_DP, L, '<Precision,2:2><Standard Format,0>');
            3:
                Res := Format(Rec.AF2_Va_DP, L + 1, '<Precision,2:2><Standard Format,0>');
            4:
                Res := Format(Rec.AF2_Va_DP, 1, '<Precision,2:2><Standard Format,0>');
            5:
                Res := Format(Rec.AF2_Va_DP, -(L + 1), '<Precision,2:2><Standard Format,0>');
        end;
    end;

    [Test]
    procedure M_AF2_Va_DP()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Matrix";
        Line: TextBuilder;
        Res: Text;
        K: Integer;
    begin
        Rec.AF2_Va_DP := 0;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF2_Va_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Va_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Va_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v0', Line.ToText());
        Rec.AF2_Va_DP := 12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF2_Va_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Va_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Va_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v1', Line.ToText());
        Rec.AF2_Va_DP := -12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF2_Va_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Va_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Va_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v2', Line.ToText());
        Rec.AF2_Va_DP := 1234567.891;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF2_Va_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Va_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Va_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v3', Line.ToText());
        Rec.AF2_Va_DP := 5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF2_Va_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Va_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Va_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v4', Line.ToText());
        Rec.AF2_Va_DP := 0.5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF2_Va_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Va_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF2_Va_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v5', Line.ToText());
        Observer.Expect('v0', '[0.00]|[0.00]|[0.00]|[0.0]|[0.0]|[0.0]|[0.00]|[0.00]|[0.00]|[ 0.00]|[ 0.00]|[ 0.00]|[0]|[0]|[0]|[0.00]|[0.00]|[0.00]|');
        Observer.Expect('v1', '[12.3456]|[12.3456]|[12.35]|[12.345]|[12.345]|[12.3]|[12.3456]|[12.3456]|[12.35]|[ 12.3456]|[ 12.3456]|[ 12.35]|[1]|[1]|[1]|[12.3456]|[12.3456]|[12.35]|');
        Observer.Expect('v2', '[-12.3456]|[-12.3456]|[-12.35]|[-12.345]|[-12.345]|[-12.3]|[-12.3456]|[-12.3456]|[-12.35]|[ -12.3456]|[ -12.3456]|[ -12.35]|[-]|[-]|[-]|[-12.3456]|[-12.3456]|[-12.35]|');
        Observer.Expect('v3', '[1,234,567.891]|[1234567.891]|[1,234,567.89]|[1,234,567.89]|[1234567.89]|[1,234,567.8]|[1,234,567.891]|[1234567.891]|[1,234,567.89]|[ 1,234,567.891]|[ 1234567.891]|[ 1,234,567.89]|[1]|[1]|[1]|[1,234,567.891]|[1234567.891]|[1,234,567.89]|');
        Observer.Expect('v4', '[5.00]|[5.00]|[5.00]|[5.0]|[5.0]|[5.0]|[5.00]|[5.00]|[5.00]|[ 5.00]|[ 5.00]|[ 5.00]|[5]|[5]|[5]|[5.00]|[5.00]|[5.00]|');
        Observer.Expect('v5', '[0.50]|[0.50]|[0.50]|[0.5]|[0.5]|[0.5]|[0.50]|[0.50]|[0.50]|[ 0.50]|[ 0.50]|[ 0.50]|[0]|[0]|[0]|[0.50]|[0.50]|[0.50]|');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure T_AF10_Om_F0(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF10_Om, 0, 0));
        case Kind of
            0:
                Res := Format(Rec.AF10_Om, 0, 0);
            1:
                Res := Format(Rec.AF10_Om, L - 1, 0);
            2:
                Res := Format(Rec.AF10_Om, L, 0);
            3:
                Res := Format(Rec.AF10_Om, L + 1, 0);
            4:
                Res := Format(Rec.AF10_Om, 1, 0);
            5:
                Res := Format(Rec.AF10_Om, -(L + 1), 0);
        end;
    end;

    [TryFunction]
    local procedure T_AF10_Om_F9(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF10_Om, 0, 9));
        case Kind of
            0:
                Res := Format(Rec.AF10_Om, 0, 9);
            1:
                Res := Format(Rec.AF10_Om, L - 1, 9);
            2:
                Res := Format(Rec.AF10_Om, L, 9);
            3:
                Res := Format(Rec.AF10_Om, L + 1, 9);
            4:
                Res := Format(Rec.AF10_Om, 1, 9);
            5:
                Res := Format(Rec.AF10_Om, -(L + 1), 9);
        end;
    end;

    [TryFunction]
    local procedure T_AF10_Om_FS(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF10_Om, 0, '<Precision,2:2><Standard Format,0>'));
        case Kind of
            0:
                Res := Format(Rec.AF10_Om, 0, '<Precision,2:2><Standard Format,0>');
            1:
                Res := Format(Rec.AF10_Om, L - 1, '<Precision,2:2><Standard Format,0>');
            2:
                Res := Format(Rec.AF10_Om, L, '<Precision,2:2><Standard Format,0>');
            3:
                Res := Format(Rec.AF10_Om, L + 1, '<Precision,2:2><Standard Format,0>');
            4:
                Res := Format(Rec.AF10_Om, 1, '<Precision,2:2><Standard Format,0>');
            5:
                Res := Format(Rec.AF10_Om, -(L + 1), '<Precision,2:2><Standard Format,0>');
        end;
    end;

    [Test]
    procedure M_AF10_Om()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Matrix";
        Line: TextBuilder;
        Res: Text;
        K: Integer;
    begin
        Rec.AF10_Om := 0;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF10_Om_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Om_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Om_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v0', Line.ToText());
        Rec.AF10_Om := 12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF10_Om_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Om_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Om_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v1', Line.ToText());
        Rec.AF10_Om := -12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF10_Om_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Om_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Om_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v2', Line.ToText());
        Rec.AF10_Om := 1234567.891;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF10_Om_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Om_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Om_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v3', Line.ToText());
        Rec.AF10_Om := 5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF10_Om_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Om_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Om_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v4', Line.ToText());
        Rec.AF10_Om := 0.5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF10_Om_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Om_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Om_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v5', Line.ToText());
        Observer.Expect('v0', '[0]|[0]|[0.00]|[0]|[0]|[0.0]|[0]|[0]|[0.00]|[ 0]|[ 0]|[ 0.00]|[0]|[0]|[0]|[0]|[0]|[0.00]|');
        Observer.Expect('v1', '[12.3456]|[12.3456]|[12.35]|[12.345]|[12.345]|[12.3]|[12.3456]|[12.3456]|[12.35]|[ 12.3456]|[ 12.3456]|[ 12.35]|[1]|[1]|[1]|[12.3456]|[12.3456]|[12.35]|');
        Observer.Expect('v2', '[-12.3456]|[-12.3456]|[-12.35]|[-12.345]|[-12.345]|[-12.3]|[-12.3456]|[-12.3456]|[-12.35]|[ -12.3456]|[ -12.3456]|[ -12.35]|[-]|[-]|[-]|[-12.3456]|[-12.3456]|[-12.35]|');
        Observer.Expect('v3', '[1,234,567.891]|[1234567.891]|[1,234,567.89]|[1,234,567.89]|[1234567.89]|[1,234,567.8]|[1,234,567.891]|[1234567.891]|[1,234,567.89]|[ 1,234,567.891]|[ 1234567.891]|[ 1,234,567.89]|[1]|[1]|[1]|[1,234,567.891]|[1234567.891]|[1,234,567.89]|');
        Observer.Expect('v4', '[5]|[5]|[5.00]|[5]|[5]|[5.0]|[5]|[5]|[5.00]|[ 5]|[ 5]|[ 5.00]|[5]|[5]|[5]|[5]|[5]|[5.00]|');
        Observer.Expect('v5', '[0.5]|[0.5]|[0.50]|[0.]|[0.]|[0.5]|[0.5]|[0.5]|[0.50]|[ 0.5]|[ 0.5]|[ 0.50]|[0]|[0]|[0]|[0.5]|[0.5]|[0.50]|');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure T_AF10_Om_DP_F0(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF10_Om_DP, 0, 0));
        case Kind of
            0:
                Res := Format(Rec.AF10_Om_DP, 0, 0);
            1:
                Res := Format(Rec.AF10_Om_DP, L - 1, 0);
            2:
                Res := Format(Rec.AF10_Om_DP, L, 0);
            3:
                Res := Format(Rec.AF10_Om_DP, L + 1, 0);
            4:
                Res := Format(Rec.AF10_Om_DP, 1, 0);
            5:
                Res := Format(Rec.AF10_Om_DP, -(L + 1), 0);
        end;
    end;

    [TryFunction]
    local procedure T_AF10_Om_DP_F9(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF10_Om_DP, 0, 9));
        case Kind of
            0:
                Res := Format(Rec.AF10_Om_DP, 0, 9);
            1:
                Res := Format(Rec.AF10_Om_DP, L - 1, 9);
            2:
                Res := Format(Rec.AF10_Om_DP, L, 9);
            3:
                Res := Format(Rec.AF10_Om_DP, L + 1, 9);
            4:
                Res := Format(Rec.AF10_Om_DP, 1, 9);
            5:
                Res := Format(Rec.AF10_Om_DP, -(L + 1), 9);
        end;
    end;

    [TryFunction]
    local procedure T_AF10_Om_DP_FS(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF10_Om_DP, 0, '<Precision,2:2><Standard Format,0>'));
        case Kind of
            0:
                Res := Format(Rec.AF10_Om_DP, 0, '<Precision,2:2><Standard Format,0>');
            1:
                Res := Format(Rec.AF10_Om_DP, L - 1, '<Precision,2:2><Standard Format,0>');
            2:
                Res := Format(Rec.AF10_Om_DP, L, '<Precision,2:2><Standard Format,0>');
            3:
                Res := Format(Rec.AF10_Om_DP, L + 1, '<Precision,2:2><Standard Format,0>');
            4:
                Res := Format(Rec.AF10_Om_DP, 1, '<Precision,2:2><Standard Format,0>');
            5:
                Res := Format(Rec.AF10_Om_DP, -(L + 1), '<Precision,2:2><Standard Format,0>');
        end;
    end;

    [Test]
    procedure M_AF10_Om_DP()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Matrix";
        Line: TextBuilder;
        Res: Text;
        K: Integer;
    begin
        Rec.AF10_Om_DP := 0;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF10_Om_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Om_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Om_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v0', Line.ToText());
        Rec.AF10_Om_DP := 12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF10_Om_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Om_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Om_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v1', Line.ToText());
        Rec.AF10_Om_DP := -12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF10_Om_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Om_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Om_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v2', Line.ToText());
        Rec.AF10_Om_DP := 1234567.891;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF10_Om_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Om_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Om_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v3', Line.ToText());
        Rec.AF10_Om_DP := 5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF10_Om_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Om_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Om_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v4', Line.ToText());
        Rec.AF10_Om_DP := 0.5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF10_Om_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Om_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Om_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v5', Line.ToText());
#if BC29PLUS
        Observer.Expect('v0', '[0.000]|[0.000]|[0.00]|[0.00]|[0.00]|[0.0]|[0.000]|[0.000]|[0.00]|[ 0.000]|[ 0.000]|[ 0.00]|[0]|[0]|[0]|[0.000]|[0.000]|[0.00]|');
#else
        Observer.Expect('v0', '[0]|[0]|[0.00]|[0]|[0]|[0.0]|[0]|[0]|[0.00]|[ 0]|[ 0]|[ 0.00]|[0]|[0]|[0]|[0]|[0]|[0.00]|');
#endif
        Observer.Expect('v1', '[12.3456]|[12.3456]|[12.35]|[12.345]|[12.345]|[12.3]|[12.3456]|[12.3456]|[12.35]|[ 12.3456]|[ 12.3456]|[ 12.35]|[1]|[1]|[1]|[12.3456]|[12.3456]|[12.35]|');
        Observer.Expect('v2', '[-12.3456]|[-12.3456]|[-12.35]|[-12.345]|[-12.345]|[-12.3]|[-12.3456]|[-12.3456]|[-12.35]|[ -12.3456]|[ -12.3456]|[ -12.35]|[-]|[-]|[-]|[-12.3456]|[-12.3456]|[-12.35]|');
        Observer.Expect('v3', '[1,234,567.891]|[1234567.891]|[1,234,567.89]|[1,234,567.89]|[1234567.89]|[1,234,567.8]|[1,234,567.891]|[1234567.891]|[1,234,567.89]|[ 1,234,567.891]|[ 1234567.891]|[ 1,234,567.89]|[1]|[1]|[1]|[1,234,567.891]|[1234567.891]|[1,234,567.89]|');
#if BC29PLUS
        Observer.Expect('v4', '[5.000]|[5.000]|[5.00]|[5.00]|[5.00]|[5.0]|[5.000]|[5.000]|[5.00]|[ 5.000]|[ 5.000]|[ 5.00]|[5]|[5]|[5]|[5.000]|[5.000]|[5.00]|');
#else
        Observer.Expect('v4', '[5]|[5]|[5.00]|[5]|[5]|[5.0]|[5]|[5]|[5.00]|[ 5]|[ 5]|[ 5.00]|[5]|[5]|[5]|[5]|[5]|[5.00]|');
#endif
#if BC29PLUS
        Observer.Expect('v5', '[0.500]|[0.500]|[0.50]|[0.50]|[0.50]|[0.5]|[0.500]|[0.500]|[0.50]|[ 0.500]|[ 0.500]|[ 0.50]|[0]|[0]|[0]|[0.500]|[0.500]|[0.50]|');
#else
        Observer.Expect('v5', '[0.5]|[0.5]|[0.50]|[0.]|[0.]|[0.5]|[0.5]|[0.5]|[0.50]|[ 0.5]|[ 0.5]|[ 0.50]|[0]|[0]|[0]|[0.5]|[0.5]|[0.50]|');
#endif
        Observer.Verify();
    end;

    [TryFunction]
    local procedure T_AF10_Bl_F0(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF10_Bl, 0, 0));
        case Kind of
            0:
                Res := Format(Rec.AF10_Bl, 0, 0);
            1:
                Res := Format(Rec.AF10_Bl, L - 1, 0);
            2:
                Res := Format(Rec.AF10_Bl, L, 0);
            3:
                Res := Format(Rec.AF10_Bl, L + 1, 0);
            4:
                Res := Format(Rec.AF10_Bl, 1, 0);
            5:
                Res := Format(Rec.AF10_Bl, -(L + 1), 0);
        end;
    end;

    [TryFunction]
    local procedure T_AF10_Bl_F9(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF10_Bl, 0, 9));
        case Kind of
            0:
                Res := Format(Rec.AF10_Bl, 0, 9);
            1:
                Res := Format(Rec.AF10_Bl, L - 1, 9);
            2:
                Res := Format(Rec.AF10_Bl, L, 9);
            3:
                Res := Format(Rec.AF10_Bl, L + 1, 9);
            4:
                Res := Format(Rec.AF10_Bl, 1, 9);
            5:
                Res := Format(Rec.AF10_Bl, -(L + 1), 9);
        end;
    end;

    [TryFunction]
    local procedure T_AF10_Bl_FS(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF10_Bl, 0, '<Precision,2:2><Standard Format,0>'));
        case Kind of
            0:
                Res := Format(Rec.AF10_Bl, 0, '<Precision,2:2><Standard Format,0>');
            1:
                Res := Format(Rec.AF10_Bl, L - 1, '<Precision,2:2><Standard Format,0>');
            2:
                Res := Format(Rec.AF10_Bl, L, '<Precision,2:2><Standard Format,0>');
            3:
                Res := Format(Rec.AF10_Bl, L + 1, '<Precision,2:2><Standard Format,0>');
            4:
                Res := Format(Rec.AF10_Bl, 1, '<Precision,2:2><Standard Format,0>');
            5:
                Res := Format(Rec.AF10_Bl, -(L + 1), '<Precision,2:2><Standard Format,0>');
        end;
    end;

    [Test]
    procedure M_AF10_Bl()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Matrix";
        Line: TextBuilder;
        Res: Text;
        K: Integer;
    begin
        Rec.AF10_Bl := 0;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF10_Bl_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Bl_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Bl_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v0', Line.ToText());
        Rec.AF10_Bl := 12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF10_Bl_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Bl_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Bl_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v1', Line.ToText());
        Rec.AF10_Bl := -12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF10_Bl_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Bl_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Bl_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v2', Line.ToText());
        Rec.AF10_Bl := 1234567.891;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF10_Bl_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Bl_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Bl_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v3', Line.ToText());
        Rec.AF10_Bl := 5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF10_Bl_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Bl_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Bl_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v4', Line.ToText());
        Rec.AF10_Bl := 0.5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF10_Bl_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Bl_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Bl_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v5', Line.ToText());
        Observer.Expect('v0', '[0]|[0]|[0.00]|[0]|[0]|[0.0]|[0]|[0]|[0.00]|[ 0]|[ 0]|[ 0.00]|[0]|[0]|[0]|[0]|[0]|[0.00]|');
        Observer.Expect('v1', '[12.3456]|[12.3456]|[12.35]|[12.345]|[12.345]|[12.3]|[12.3456]|[12.3456]|[12.35]|[ 12.3456]|[ 12.3456]|[ 12.35]|[1]|[1]|[1]|[12.3456]|[12.3456]|[12.35]|');
        Observer.Expect('v2', '[-12.3456]|[-12.3456]|[-12.35]|[-12.345]|[-12.345]|[-12.3]|[-12.3456]|[-12.3456]|[-12.35]|[ -12.3456]|[ -12.3456]|[ -12.35]|[-]|[-]|[-]|[-12.3456]|[-12.3456]|[-12.35]|');
        Observer.Expect('v3', '[1,234,567.891]|[1234567.891]|[1,234,567.89]|[1,234,567.89]|[1234567.89]|[1,234,567.8]|[1,234,567.891]|[1234567.891]|[1,234,567.89]|[ 1,234,567.891]|[ 1234567.891]|[ 1,234,567.89]|[1]|[1]|[1]|[1,234,567.891]|[1234567.891]|[1,234,567.89]|');
        Observer.Expect('v4', '[5]|[5]|[5.00]|[5]|[5]|[5.0]|[5]|[5]|[5.00]|[ 5]|[ 5]|[ 5.00]|[5]|[5]|[5]|[5]|[5]|[5.00]|');
        Observer.Expect('v5', '[0.5]|[0.5]|[0.50]|[0.]|[0.]|[0.5]|[0.5]|[0.5]|[0.50]|[ 0.5]|[ 0.5]|[ 0.50]|[0]|[0]|[0]|[0.5]|[0.5]|[0.50]|');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure T_AF10_Bl_DP_F0(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF10_Bl_DP, 0, 0));
        case Kind of
            0:
                Res := Format(Rec.AF10_Bl_DP, 0, 0);
            1:
                Res := Format(Rec.AF10_Bl_DP, L - 1, 0);
            2:
                Res := Format(Rec.AF10_Bl_DP, L, 0);
            3:
                Res := Format(Rec.AF10_Bl_DP, L + 1, 0);
            4:
                Res := Format(Rec.AF10_Bl_DP, 1, 0);
            5:
                Res := Format(Rec.AF10_Bl_DP, -(L + 1), 0);
        end;
    end;

    [TryFunction]
    local procedure T_AF10_Bl_DP_F9(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF10_Bl_DP, 0, 9));
        case Kind of
            0:
                Res := Format(Rec.AF10_Bl_DP, 0, 9);
            1:
                Res := Format(Rec.AF10_Bl_DP, L - 1, 9);
            2:
                Res := Format(Rec.AF10_Bl_DP, L, 9);
            3:
                Res := Format(Rec.AF10_Bl_DP, L + 1, 9);
            4:
                Res := Format(Rec.AF10_Bl_DP, 1, 9);
            5:
                Res := Format(Rec.AF10_Bl_DP, -(L + 1), 9);
        end;
    end;

    [TryFunction]
    local procedure T_AF10_Bl_DP_FS(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF10_Bl_DP, 0, '<Precision,2:2><Standard Format,0>'));
        case Kind of
            0:
                Res := Format(Rec.AF10_Bl_DP, 0, '<Precision,2:2><Standard Format,0>');
            1:
                Res := Format(Rec.AF10_Bl_DP, L - 1, '<Precision,2:2><Standard Format,0>');
            2:
                Res := Format(Rec.AF10_Bl_DP, L, '<Precision,2:2><Standard Format,0>');
            3:
                Res := Format(Rec.AF10_Bl_DP, L + 1, '<Precision,2:2><Standard Format,0>');
            4:
                Res := Format(Rec.AF10_Bl_DP, 1, '<Precision,2:2><Standard Format,0>');
            5:
                Res := Format(Rec.AF10_Bl_DP, -(L + 1), '<Precision,2:2><Standard Format,0>');
        end;
    end;

    [Test]
    procedure M_AF10_Bl_DP()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Matrix";
        Line: TextBuilder;
        Res: Text;
        K: Integer;
    begin
        Rec.AF10_Bl_DP := 0;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF10_Bl_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Bl_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Bl_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v0', Line.ToText());
        Rec.AF10_Bl_DP := 12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF10_Bl_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Bl_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Bl_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v1', Line.ToText());
        Rec.AF10_Bl_DP := -12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF10_Bl_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Bl_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Bl_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v2', Line.ToText());
        Rec.AF10_Bl_DP := 1234567.891;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF10_Bl_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Bl_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Bl_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v3', Line.ToText());
        Rec.AF10_Bl_DP := 5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF10_Bl_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Bl_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Bl_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v4', Line.ToText());
        Rec.AF10_Bl_DP := 0.5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF10_Bl_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Bl_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Bl_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v5', Line.ToText());
#if BC29PLUS
        Observer.Expect('v0', '[0.000]|[0.000]|[0.00]|[0.00]|[0.00]|[0.0]|[0.000]|[0.000]|[0.00]|[ 0.000]|[ 0.000]|[ 0.00]|[0]|[0]|[0]|[0.000]|[0.000]|[0.00]|');
#else
        Observer.Expect('v0', '[0]|[0]|[0.00]|[0]|[0]|[0.0]|[0]|[0]|[0.00]|[ 0]|[ 0]|[ 0.00]|[0]|[0]|[0]|[0]|[0]|[0.00]|');
#endif
        Observer.Expect('v1', '[12.3456]|[12.3456]|[12.35]|[12.345]|[12.345]|[12.3]|[12.3456]|[12.3456]|[12.35]|[ 12.3456]|[ 12.3456]|[ 12.35]|[1]|[1]|[1]|[12.3456]|[12.3456]|[12.35]|');
        Observer.Expect('v2', '[-12.3456]|[-12.3456]|[-12.35]|[-12.345]|[-12.345]|[-12.3]|[-12.3456]|[-12.3456]|[-12.35]|[ -12.3456]|[ -12.3456]|[ -12.35]|[-]|[-]|[-]|[-12.3456]|[-12.3456]|[-12.35]|');
        Observer.Expect('v3', '[1,234,567.891]|[1234567.891]|[1,234,567.89]|[1,234,567.89]|[1234567.89]|[1,234,567.8]|[1,234,567.891]|[1234567.891]|[1,234,567.89]|[ 1,234,567.891]|[ 1234567.891]|[ 1,234,567.89]|[1]|[1]|[1]|[1,234,567.891]|[1234567.891]|[1,234,567.89]|');
#if BC29PLUS
        Observer.Expect('v4', '[5.000]|[5.000]|[5.00]|[5.00]|[5.00]|[5.0]|[5.000]|[5.000]|[5.00]|[ 5.000]|[ 5.000]|[ 5.00]|[5]|[5]|[5]|[5.000]|[5.000]|[5.00]|');
#else
        Observer.Expect('v4', '[5]|[5]|[5.00]|[5]|[5]|[5.0]|[5]|[5]|[5.00]|[ 5]|[ 5]|[ 5.00]|[5]|[5]|[5]|[5]|[5]|[5.00]|');
#endif
#if BC29PLUS
        Observer.Expect('v5', '[0.500]|[0.500]|[0.50]|[0.50]|[0.50]|[0.5]|[0.500]|[0.500]|[0.50]|[ 0.500]|[ 0.500]|[ 0.50]|[0]|[0]|[0]|[0.500]|[0.500]|[0.50]|');
#else
        Observer.Expect('v5', '[0.5]|[0.5]|[0.50]|[0.]|[0.]|[0.5]|[0.5]|[0.5]|[0.50]|[ 0.5]|[ 0.5]|[ 0.50]|[0]|[0]|[0]|[0.5]|[0.5]|[0.50]|');
#endif
        Observer.Verify();
    end;

    [TryFunction]
    local procedure T_AF10_Va_F0(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF10_Va, 0, 0));
        case Kind of
            0:
                Res := Format(Rec.AF10_Va, 0, 0);
            1:
                Res := Format(Rec.AF10_Va, L - 1, 0);
            2:
                Res := Format(Rec.AF10_Va, L, 0);
            3:
                Res := Format(Rec.AF10_Va, L + 1, 0);
            4:
                Res := Format(Rec.AF10_Va, 1, 0);
            5:
                Res := Format(Rec.AF10_Va, -(L + 1), 0);
        end;
    end;

    [TryFunction]
    local procedure T_AF10_Va_F9(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF10_Va, 0, 9));
        case Kind of
            0:
                Res := Format(Rec.AF10_Va, 0, 9);
            1:
                Res := Format(Rec.AF10_Va, L - 1, 9);
            2:
                Res := Format(Rec.AF10_Va, L, 9);
            3:
                Res := Format(Rec.AF10_Va, L + 1, 9);
            4:
                Res := Format(Rec.AF10_Va, 1, 9);
            5:
                Res := Format(Rec.AF10_Va, -(L + 1), 9);
        end;
    end;

    [TryFunction]
    local procedure T_AF10_Va_FS(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF10_Va, 0, '<Precision,2:2><Standard Format,0>'));
        case Kind of
            0:
                Res := Format(Rec.AF10_Va, 0, '<Precision,2:2><Standard Format,0>');
            1:
                Res := Format(Rec.AF10_Va, L - 1, '<Precision,2:2><Standard Format,0>');
            2:
                Res := Format(Rec.AF10_Va, L, '<Precision,2:2><Standard Format,0>');
            3:
                Res := Format(Rec.AF10_Va, L + 1, '<Precision,2:2><Standard Format,0>');
            4:
                Res := Format(Rec.AF10_Va, 1, '<Precision,2:2><Standard Format,0>');
            5:
                Res := Format(Rec.AF10_Va, -(L + 1), '<Precision,2:2><Standard Format,0>');
        end;
    end;

    [Test]
    procedure M_AF10_Va()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Matrix";
        Line: TextBuilder;
        Res: Text;
        K: Integer;
    begin
        Rec.AF10_Va := 0;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF10_Va_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Va_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Va_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v0', Line.ToText());
        Rec.AF10_Va := 12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF10_Va_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Va_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Va_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v1', Line.ToText());
        Rec.AF10_Va := -12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF10_Va_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Va_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Va_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v2', Line.ToText());
        Rec.AF10_Va := 1234567.891;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF10_Va_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Va_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Va_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v3', Line.ToText());
        Rec.AF10_Va := 5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF10_Va_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Va_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Va_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v4', Line.ToText());
        Rec.AF10_Va := 0.5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF10_Va_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Va_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Va_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v5', Line.ToText());
        Observer.Expect('v0', '[0.0]|[0.0]|[0.00]|[0.]|[0.]|[0.0]|[0.0]|[0.0]|[0.00]|[ 0.0]|[ 0.0]|[ 0.00]|[0]|[0]|[0]|[0.0]|[0.0]|[0.00]|');
        Observer.Expect('v1', '[12.3]|[12.3]|[12.35]|[12.]|[12.]|[12.3]|[12.3]|[12.3]|[12.35]|[ 12.3]|[ 12.3]|[ 12.35]|[1]|[1]|[1]|[12.3]|[12.3]|[12.35]|');
        Observer.Expect('v2', '[-12.3]|[-12.3]|[-12.35]|[-12.]|[-12.]|[-12.3]|[-12.3]|[-12.3]|[-12.35]|[ -12.3]|[ -12.3]|[ -12.35]|[-]|[-]|[-]|[-12.3]|[-12.3]|[-12.35]|');
        Observer.Expect('v3', '[1,234,567.9]|[1234567.9]|[1,234,567.89]|[1,234,567.]|[1234567.]|[1,234,567.8]|[1,234,567.9]|[1234567.9]|[1,234,567.89]|[ 1,234,567.9]|[ 1234567.9]|[ 1,234,567.89]|[1]|[1]|[1]|[1,234,567.9]|[1234567.9]|[1,234,567.89]|');
        Observer.Expect('v4', '[5.0]|[5.0]|[5.00]|[5.]|[5.]|[5.0]|[5.0]|[5.0]|[5.00]|[ 5.0]|[ 5.0]|[ 5.00]|[5]|[5]|[5]|[5.0]|[5.0]|[5.00]|');
        Observer.Expect('v5', '[0.5]|[0.5]|[0.50]|[0.]|[0.]|[0.5]|[0.5]|[0.5]|[0.50]|[ 0.5]|[ 0.5]|[ 0.50]|[0]|[0]|[0]|[0.5]|[0.5]|[0.50]|');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure T_AF10_Va_DP_F0(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF10_Va_DP, 0, 0));
        case Kind of
            0:
                Res := Format(Rec.AF10_Va_DP, 0, 0);
            1:
                Res := Format(Rec.AF10_Va_DP, L - 1, 0);
            2:
                Res := Format(Rec.AF10_Va_DP, L, 0);
            3:
                Res := Format(Rec.AF10_Va_DP, L + 1, 0);
            4:
                Res := Format(Rec.AF10_Va_DP, 1, 0);
            5:
                Res := Format(Rec.AF10_Va_DP, -(L + 1), 0);
        end;
    end;

    [TryFunction]
    local procedure T_AF10_Va_DP_F9(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF10_Va_DP, 0, 9));
        case Kind of
            0:
                Res := Format(Rec.AF10_Va_DP, 0, 9);
            1:
                Res := Format(Rec.AF10_Va_DP, L - 1, 9);
            2:
                Res := Format(Rec.AF10_Va_DP, L, 9);
            3:
                Res := Format(Rec.AF10_Va_DP, L + 1, 9);
            4:
                Res := Format(Rec.AF10_Va_DP, 1, 9);
            5:
                Res := Format(Rec.AF10_Va_DP, -(L + 1), 9);
        end;
    end;

    [TryFunction]
    local procedure T_AF10_Va_DP_FS(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF10_Va_DP, 0, '<Precision,2:2><Standard Format,0>'));
        case Kind of
            0:
                Res := Format(Rec.AF10_Va_DP, 0, '<Precision,2:2><Standard Format,0>');
            1:
                Res := Format(Rec.AF10_Va_DP, L - 1, '<Precision,2:2><Standard Format,0>');
            2:
                Res := Format(Rec.AF10_Va_DP, L, '<Precision,2:2><Standard Format,0>');
            3:
                Res := Format(Rec.AF10_Va_DP, L + 1, '<Precision,2:2><Standard Format,0>');
            4:
                Res := Format(Rec.AF10_Va_DP, 1, '<Precision,2:2><Standard Format,0>');
            5:
                Res := Format(Rec.AF10_Va_DP, -(L + 1), '<Precision,2:2><Standard Format,0>');
        end;
    end;

    [Test]
    procedure M_AF10_Va_DP()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Matrix";
        Line: TextBuilder;
        Res: Text;
        K: Integer;
    begin
        Rec.AF10_Va_DP := 0;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF10_Va_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Va_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Va_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v0', Line.ToText());
        Rec.AF10_Va_DP := 12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF10_Va_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Va_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Va_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v1', Line.ToText());
        Rec.AF10_Va_DP := -12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF10_Va_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Va_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Va_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v2', Line.ToText());
        Rec.AF10_Va_DP := 1234567.891;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF10_Va_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Va_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Va_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v3', Line.ToText());
        Rec.AF10_Va_DP := 5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF10_Va_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Va_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Va_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v4', Line.ToText());
        Rec.AF10_Va_DP := 0.5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF10_Va_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Va_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF10_Va_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v5', Line.ToText());
        Observer.Expect('v0', '[0.0]|[0.0]|[0.00]|[0.]|[0.]|[0.0]|[0.0]|[0.0]|[0.00]|[ 0.0]|[ 0.0]|[ 0.00]|[0]|[0]|[0]|[0.0]|[0.0]|[0.00]|');
        Observer.Expect('v1', '[12.3]|[12.3]|[12.35]|[12.]|[12.]|[12.3]|[12.3]|[12.3]|[12.35]|[ 12.3]|[ 12.3]|[ 12.35]|[1]|[1]|[1]|[12.3]|[12.3]|[12.35]|');
        Observer.Expect('v2', '[-12.3]|[-12.3]|[-12.35]|[-12.]|[-12.]|[-12.3]|[-12.3]|[-12.3]|[-12.35]|[ -12.3]|[ -12.3]|[ -12.35]|[-]|[-]|[-]|[-12.3]|[-12.3]|[-12.35]|');
        Observer.Expect('v3', '[1,234,567.9]|[1234567.9]|[1,234,567.89]|[1,234,567.]|[1234567.]|[1,234,567.8]|[1,234,567.9]|[1234567.9]|[1,234,567.89]|[ 1,234,567.9]|[ 1234567.9]|[ 1,234,567.89]|[1]|[1]|[1]|[1,234,567.9]|[1234567.9]|[1,234,567.89]|');
        Observer.Expect('v4', '[5.0]|[5.0]|[5.00]|[5.]|[5.]|[5.0]|[5.0]|[5.0]|[5.00]|[ 5.0]|[ 5.0]|[ 5.00]|[5]|[5]|[5]|[5.0]|[5.0]|[5.00]|');
        Observer.Expect('v5', '[0.5]|[0.5]|[0.50]|[0.]|[0.]|[0.5]|[0.5]|[0.5]|[0.50]|[ 0.5]|[ 0.5]|[ 0.50]|[0]|[0]|[0]|[0.5]|[0.5]|[0.50]|');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure T_AF11_Om_F0(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF11_Om, 0, 0));
        case Kind of
            0:
                Res := Format(Rec.AF11_Om, 0, 0);
            1:
                Res := Format(Rec.AF11_Om, L - 1, 0);
            2:
                Res := Format(Rec.AF11_Om, L, 0);
            3:
                Res := Format(Rec.AF11_Om, L + 1, 0);
            4:
                Res := Format(Rec.AF11_Om, 1, 0);
            5:
                Res := Format(Rec.AF11_Om, -(L + 1), 0);
        end;
    end;

    [TryFunction]
    local procedure T_AF11_Om_F9(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF11_Om, 0, 9));
        case Kind of
            0:
                Res := Format(Rec.AF11_Om, 0, 9);
            1:
                Res := Format(Rec.AF11_Om, L - 1, 9);
            2:
                Res := Format(Rec.AF11_Om, L, 9);
            3:
                Res := Format(Rec.AF11_Om, L + 1, 9);
            4:
                Res := Format(Rec.AF11_Om, 1, 9);
            5:
                Res := Format(Rec.AF11_Om, -(L + 1), 9);
        end;
    end;

    [TryFunction]
    local procedure T_AF11_Om_FS(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF11_Om, 0, '<Precision,2:2><Standard Format,0>'));
        case Kind of
            0:
                Res := Format(Rec.AF11_Om, 0, '<Precision,2:2><Standard Format,0>');
            1:
                Res := Format(Rec.AF11_Om, L - 1, '<Precision,2:2><Standard Format,0>');
            2:
                Res := Format(Rec.AF11_Om, L, '<Precision,2:2><Standard Format,0>');
            3:
                Res := Format(Rec.AF11_Om, L + 1, '<Precision,2:2><Standard Format,0>');
            4:
                Res := Format(Rec.AF11_Om, 1, '<Precision,2:2><Standard Format,0>');
            5:
                Res := Format(Rec.AF11_Om, -(L + 1), '<Precision,2:2><Standard Format,0>');
        end;
    end;

    [Test]
    procedure M_AF11_Om()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Matrix";
        Line: TextBuilder;
        Res: Text;
        K: Integer;
    begin
        Rec.AF11_Om := 0;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF11_Om_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Om_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Om_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v0', Line.ToText());
        Rec.AF11_Om := 12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF11_Om_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Om_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Om_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v1', Line.ToText());
        Rec.AF11_Om := -12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF11_Om_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Om_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Om_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v2', Line.ToText());
        Rec.AF11_Om := 1234567.891;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF11_Om_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Om_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Om_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v3', Line.ToText());
        Rec.AF11_Om := 5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF11_Om_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Om_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Om_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v4', Line.ToText());
        Rec.AF11_Om := 0.5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF11_Om_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Om_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Om_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v5', Line.ToText());
        Observer.Expect('v0', '[0]|[0]|[0.00]|[0]|[0]|[0.0]|[0]|[0]|[0.00]|[ 0]|[ 0]|[ 0.00]|[0]|[0]|[0]|[0]|[0]|[0.00]|');
        Observer.Expect('v1', '[12.3456]|[12.3456]|[12.35]|[12.345]|[12.345]|[12.3]|[12.3456]|[12.3456]|[12.35]|[ 12.3456]|[ 12.3456]|[ 12.35]|[1]|[1]|[1]|[12.3456]|[12.3456]|[12.35]|');
        Observer.Expect('v2', '[-12.3456]|[-12.3456]|[-12.35]|[-12.345]|[-12.345]|[-12.3]|[-12.3456]|[-12.3456]|[-12.35]|[ -12.3456]|[ -12.3456]|[ -12.35]|[-]|[-]|[-]|[-12.3456]|[-12.3456]|[-12.35]|');
        Observer.Expect('v3', '[1,234,567.891]|[1234567.891]|[1,234,567.89]|[1,234,567.89]|[1234567.89]|[1,234,567.8]|[1,234,567.891]|[1234567.891]|[1,234,567.89]|[ 1,234,567.891]|[ 1234567.891]|[ 1,234,567.89]|[1]|[1]|[1]|[1,234,567.891]|[1234567.891]|[1,234,567.89]|');
        Observer.Expect('v4', '[5]|[5]|[5.00]|[5]|[5]|[5.0]|[5]|[5]|[5.00]|[ 5]|[ 5]|[ 5.00]|[5]|[5]|[5]|[5]|[5]|[5.00]|');
        Observer.Expect('v5', '[0.5]|[0.5]|[0.50]|[0.]|[0.]|[0.5]|[0.5]|[0.5]|[0.50]|[ 0.5]|[ 0.5]|[ 0.50]|[0]|[0]|[0]|[0.5]|[0.5]|[0.50]|');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure T_AF11_Om_DP_F0(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF11_Om_DP, 0, 0));
        case Kind of
            0:
                Res := Format(Rec.AF11_Om_DP, 0, 0);
            1:
                Res := Format(Rec.AF11_Om_DP, L - 1, 0);
            2:
                Res := Format(Rec.AF11_Om_DP, L, 0);
            3:
                Res := Format(Rec.AF11_Om_DP, L + 1, 0);
            4:
                Res := Format(Rec.AF11_Om_DP, 1, 0);
            5:
                Res := Format(Rec.AF11_Om_DP, -(L + 1), 0);
        end;
    end;

    [TryFunction]
    local procedure T_AF11_Om_DP_F9(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF11_Om_DP, 0, 9));
        case Kind of
            0:
                Res := Format(Rec.AF11_Om_DP, 0, 9);
            1:
                Res := Format(Rec.AF11_Om_DP, L - 1, 9);
            2:
                Res := Format(Rec.AF11_Om_DP, L, 9);
            3:
                Res := Format(Rec.AF11_Om_DP, L + 1, 9);
            4:
                Res := Format(Rec.AF11_Om_DP, 1, 9);
            5:
                Res := Format(Rec.AF11_Om_DP, -(L + 1), 9);
        end;
    end;

    [TryFunction]
    local procedure T_AF11_Om_DP_FS(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF11_Om_DP, 0, '<Precision,2:2><Standard Format,0>'));
        case Kind of
            0:
                Res := Format(Rec.AF11_Om_DP, 0, '<Precision,2:2><Standard Format,0>');
            1:
                Res := Format(Rec.AF11_Om_DP, L - 1, '<Precision,2:2><Standard Format,0>');
            2:
                Res := Format(Rec.AF11_Om_DP, L, '<Precision,2:2><Standard Format,0>');
            3:
                Res := Format(Rec.AF11_Om_DP, L + 1, '<Precision,2:2><Standard Format,0>');
            4:
                Res := Format(Rec.AF11_Om_DP, 1, '<Precision,2:2><Standard Format,0>');
            5:
                Res := Format(Rec.AF11_Om_DP, -(L + 1), '<Precision,2:2><Standard Format,0>');
        end;
    end;

    [Test]
    procedure M_AF11_Om_DP()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Matrix";
        Line: TextBuilder;
        Res: Text;
        K: Integer;
    begin
        Rec.AF11_Om_DP := 0;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF11_Om_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Om_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Om_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v0', Line.ToText());
        Rec.AF11_Om_DP := 12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF11_Om_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Om_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Om_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v1', Line.ToText());
        Rec.AF11_Om_DP := -12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF11_Om_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Om_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Om_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v2', Line.ToText());
        Rec.AF11_Om_DP := 1234567.891;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF11_Om_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Om_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Om_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v3', Line.ToText());
        Rec.AF11_Om_DP := 5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF11_Om_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Om_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Om_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v4', Line.ToText());
        Rec.AF11_Om_DP := 0.5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF11_Om_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Om_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Om_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v5', Line.ToText());
#if BC29PLUS
        Observer.Expect('v0', '[0.000]|[0.000]|[0.00]|[0.00]|[0.00]|[0.0]|[0.000]|[0.000]|[0.00]|[ 0.000]|[ 0.000]|[ 0.00]|[0]|[0]|[0]|[0.000]|[0.000]|[0.00]|');
#else
        Observer.Expect('v0', '[0]|[0]|[0.00]|[0]|[0]|[0.0]|[0]|[0]|[0.00]|[ 0]|[ 0]|[ 0.00]|[0]|[0]|[0]|[0]|[0]|[0.00]|');
#endif
        Observer.Expect('v1', '[12.3456]|[12.3456]|[12.35]|[12.345]|[12.345]|[12.3]|[12.3456]|[12.3456]|[12.35]|[ 12.3456]|[ 12.3456]|[ 12.35]|[1]|[1]|[1]|[12.3456]|[12.3456]|[12.35]|');
        Observer.Expect('v2', '[-12.3456]|[-12.3456]|[-12.35]|[-12.345]|[-12.345]|[-12.3]|[-12.3456]|[-12.3456]|[-12.35]|[ -12.3456]|[ -12.3456]|[ -12.35]|[-]|[-]|[-]|[-12.3456]|[-12.3456]|[-12.35]|');
        Observer.Expect('v3', '[1,234,567.891]|[1234567.891]|[1,234,567.89]|[1,234,567.89]|[1234567.89]|[1,234,567.8]|[1,234,567.891]|[1234567.891]|[1,234,567.89]|[ 1,234,567.891]|[ 1234567.891]|[ 1,234,567.89]|[1]|[1]|[1]|[1,234,567.891]|[1234567.891]|[1,234,567.89]|');
#if BC29PLUS
        Observer.Expect('v4', '[5.000]|[5.000]|[5.00]|[5.00]|[5.00]|[5.0]|[5.000]|[5.000]|[5.00]|[ 5.000]|[ 5.000]|[ 5.00]|[5]|[5]|[5]|[5.000]|[5.000]|[5.00]|');
#else
        Observer.Expect('v4', '[5]|[5]|[5.00]|[5]|[5]|[5.0]|[5]|[5]|[5.00]|[ 5]|[ 5]|[ 5.00]|[5]|[5]|[5]|[5]|[5]|[5.00]|');
#endif
#if BC29PLUS
        Observer.Expect('v5', '[0.500]|[0.500]|[0.50]|[0.50]|[0.50]|[0.5]|[0.500]|[0.500]|[0.50]|[ 0.500]|[ 0.500]|[ 0.50]|[0]|[0]|[0]|[0.500]|[0.500]|[0.50]|');
#else
        Observer.Expect('v5', '[0.5]|[0.5]|[0.50]|[0.]|[0.]|[0.5]|[0.5]|[0.5]|[0.50]|[ 0.5]|[ 0.5]|[ 0.50]|[0]|[0]|[0]|[0.5]|[0.5]|[0.50]|');
#endif
        Observer.Verify();
    end;

    [TryFunction]
    local procedure T_AF11_Bl_F0(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF11_Bl, 0, 0));
        case Kind of
            0:
                Res := Format(Rec.AF11_Bl, 0, 0);
            1:
                Res := Format(Rec.AF11_Bl, L - 1, 0);
            2:
                Res := Format(Rec.AF11_Bl, L, 0);
            3:
                Res := Format(Rec.AF11_Bl, L + 1, 0);
            4:
                Res := Format(Rec.AF11_Bl, 1, 0);
            5:
                Res := Format(Rec.AF11_Bl, -(L + 1), 0);
        end;
    end;

    [TryFunction]
    local procedure T_AF11_Bl_F9(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF11_Bl, 0, 9));
        case Kind of
            0:
                Res := Format(Rec.AF11_Bl, 0, 9);
            1:
                Res := Format(Rec.AF11_Bl, L - 1, 9);
            2:
                Res := Format(Rec.AF11_Bl, L, 9);
            3:
                Res := Format(Rec.AF11_Bl, L + 1, 9);
            4:
                Res := Format(Rec.AF11_Bl, 1, 9);
            5:
                Res := Format(Rec.AF11_Bl, -(L + 1), 9);
        end;
    end;

    [TryFunction]
    local procedure T_AF11_Bl_FS(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF11_Bl, 0, '<Precision,2:2><Standard Format,0>'));
        case Kind of
            0:
                Res := Format(Rec.AF11_Bl, 0, '<Precision,2:2><Standard Format,0>');
            1:
                Res := Format(Rec.AF11_Bl, L - 1, '<Precision,2:2><Standard Format,0>');
            2:
                Res := Format(Rec.AF11_Bl, L, '<Precision,2:2><Standard Format,0>');
            3:
                Res := Format(Rec.AF11_Bl, L + 1, '<Precision,2:2><Standard Format,0>');
            4:
                Res := Format(Rec.AF11_Bl, 1, '<Precision,2:2><Standard Format,0>');
            5:
                Res := Format(Rec.AF11_Bl, -(L + 1), '<Precision,2:2><Standard Format,0>');
        end;
    end;

    [Test]
    procedure M_AF11_Bl()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Matrix";
        Line: TextBuilder;
        Res: Text;
        K: Integer;
    begin
        Rec.AF11_Bl := 0;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF11_Bl_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Bl_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Bl_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v0', Line.ToText());
        Rec.AF11_Bl := 12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF11_Bl_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Bl_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Bl_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v1', Line.ToText());
        Rec.AF11_Bl := -12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF11_Bl_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Bl_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Bl_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v2', Line.ToText());
        Rec.AF11_Bl := 1234567.891;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF11_Bl_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Bl_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Bl_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v3', Line.ToText());
        Rec.AF11_Bl := 5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF11_Bl_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Bl_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Bl_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v4', Line.ToText());
        Rec.AF11_Bl := 0.5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF11_Bl_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Bl_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Bl_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v5', Line.ToText());
        Observer.Expect('v0', '[0]|[0]|[0.00]|[0]|[0]|[0.0]|[0]|[0]|[0.00]|[ 0]|[ 0]|[ 0.00]|[0]|[0]|[0]|[0]|[0]|[0.00]|');
        Observer.Expect('v1', '[12.3456]|[12.3456]|[12.35]|[12.345]|[12.345]|[12.3]|[12.3456]|[12.3456]|[12.35]|[ 12.3456]|[ 12.3456]|[ 12.35]|[1]|[1]|[1]|[12.3456]|[12.3456]|[12.35]|');
        Observer.Expect('v2', '[-12.3456]|[-12.3456]|[-12.35]|[-12.345]|[-12.345]|[-12.3]|[-12.3456]|[-12.3456]|[-12.35]|[ -12.3456]|[ -12.3456]|[ -12.35]|[-]|[-]|[-]|[-12.3456]|[-12.3456]|[-12.35]|');
        Observer.Expect('v3', '[1,234,567.891]|[1234567.891]|[1,234,567.89]|[1,234,567.89]|[1234567.89]|[1,234,567.8]|[1,234,567.891]|[1234567.891]|[1,234,567.89]|[ 1,234,567.891]|[ 1234567.891]|[ 1,234,567.89]|[1]|[1]|[1]|[1,234,567.891]|[1234567.891]|[1,234,567.89]|');
        Observer.Expect('v4', '[5]|[5]|[5.00]|[5]|[5]|[5.0]|[5]|[5]|[5.00]|[ 5]|[ 5]|[ 5.00]|[5]|[5]|[5]|[5]|[5]|[5.00]|');
        Observer.Expect('v5', '[0.5]|[0.5]|[0.50]|[0.]|[0.]|[0.5]|[0.5]|[0.5]|[0.50]|[ 0.5]|[ 0.5]|[ 0.50]|[0]|[0]|[0]|[0.5]|[0.5]|[0.50]|');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure T_AF11_Bl_DP_F0(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF11_Bl_DP, 0, 0));
        case Kind of
            0:
                Res := Format(Rec.AF11_Bl_DP, 0, 0);
            1:
                Res := Format(Rec.AF11_Bl_DP, L - 1, 0);
            2:
                Res := Format(Rec.AF11_Bl_DP, L, 0);
            3:
                Res := Format(Rec.AF11_Bl_DP, L + 1, 0);
            4:
                Res := Format(Rec.AF11_Bl_DP, 1, 0);
            5:
                Res := Format(Rec.AF11_Bl_DP, -(L + 1), 0);
        end;
    end;

    [TryFunction]
    local procedure T_AF11_Bl_DP_F9(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF11_Bl_DP, 0, 9));
        case Kind of
            0:
                Res := Format(Rec.AF11_Bl_DP, 0, 9);
            1:
                Res := Format(Rec.AF11_Bl_DP, L - 1, 9);
            2:
                Res := Format(Rec.AF11_Bl_DP, L, 9);
            3:
                Res := Format(Rec.AF11_Bl_DP, L + 1, 9);
            4:
                Res := Format(Rec.AF11_Bl_DP, 1, 9);
            5:
                Res := Format(Rec.AF11_Bl_DP, -(L + 1), 9);
        end;
    end;

    [TryFunction]
    local procedure T_AF11_Bl_DP_FS(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF11_Bl_DP, 0, '<Precision,2:2><Standard Format,0>'));
        case Kind of
            0:
                Res := Format(Rec.AF11_Bl_DP, 0, '<Precision,2:2><Standard Format,0>');
            1:
                Res := Format(Rec.AF11_Bl_DP, L - 1, '<Precision,2:2><Standard Format,0>');
            2:
                Res := Format(Rec.AF11_Bl_DP, L, '<Precision,2:2><Standard Format,0>');
            3:
                Res := Format(Rec.AF11_Bl_DP, L + 1, '<Precision,2:2><Standard Format,0>');
            4:
                Res := Format(Rec.AF11_Bl_DP, 1, '<Precision,2:2><Standard Format,0>');
            5:
                Res := Format(Rec.AF11_Bl_DP, -(L + 1), '<Precision,2:2><Standard Format,0>');
        end;
    end;

    [Test]
    procedure M_AF11_Bl_DP()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Matrix";
        Line: TextBuilder;
        Res: Text;
        K: Integer;
    begin
        Rec.AF11_Bl_DP := 0;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF11_Bl_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Bl_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Bl_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v0', Line.ToText());
        Rec.AF11_Bl_DP := 12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF11_Bl_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Bl_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Bl_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v1', Line.ToText());
        Rec.AF11_Bl_DP := -12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF11_Bl_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Bl_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Bl_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v2', Line.ToText());
        Rec.AF11_Bl_DP := 1234567.891;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF11_Bl_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Bl_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Bl_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v3', Line.ToText());
        Rec.AF11_Bl_DP := 5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF11_Bl_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Bl_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Bl_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v4', Line.ToText());
        Rec.AF11_Bl_DP := 0.5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF11_Bl_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Bl_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Bl_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v5', Line.ToText());
#if BC29PLUS
        Observer.Expect('v0', '[0.000]|[0.000]|[0.00]|[0.00]|[0.00]|[0.0]|[0.000]|[0.000]|[0.00]|[ 0.000]|[ 0.000]|[ 0.00]|[0]|[0]|[0]|[0.000]|[0.000]|[0.00]|');
#else
        Observer.Expect('v0', '[0]|[0]|[0.00]|[0]|[0]|[0.0]|[0]|[0]|[0.00]|[ 0]|[ 0]|[ 0.00]|[0]|[0]|[0]|[0]|[0]|[0.00]|');
#endif
        Observer.Expect('v1', '[12.3456]|[12.3456]|[12.35]|[12.345]|[12.345]|[12.3]|[12.3456]|[12.3456]|[12.35]|[ 12.3456]|[ 12.3456]|[ 12.35]|[1]|[1]|[1]|[12.3456]|[12.3456]|[12.35]|');
        Observer.Expect('v2', '[-12.3456]|[-12.3456]|[-12.35]|[-12.345]|[-12.345]|[-12.3]|[-12.3456]|[-12.3456]|[-12.35]|[ -12.3456]|[ -12.3456]|[ -12.35]|[-]|[-]|[-]|[-12.3456]|[-12.3456]|[-12.35]|');
        Observer.Expect('v3', '[1,234,567.891]|[1234567.891]|[1,234,567.89]|[1,234,567.89]|[1234567.89]|[1,234,567.8]|[1,234,567.891]|[1234567.891]|[1,234,567.89]|[ 1,234,567.891]|[ 1234567.891]|[ 1,234,567.89]|[1]|[1]|[1]|[1,234,567.891]|[1234567.891]|[1,234,567.89]|');
#if BC29PLUS
        Observer.Expect('v4', '[5.000]|[5.000]|[5.00]|[5.00]|[5.00]|[5.0]|[5.000]|[5.000]|[5.00]|[ 5.000]|[ 5.000]|[ 5.00]|[5]|[5]|[5]|[5.000]|[5.000]|[5.00]|');
#else
        Observer.Expect('v4', '[5]|[5]|[5.00]|[5]|[5]|[5.0]|[5]|[5]|[5.00]|[ 5]|[ 5]|[ 5.00]|[5]|[5]|[5]|[5]|[5]|[5.00]|');
#endif
#if BC29PLUS
        Observer.Expect('v5', '[0.500]|[0.500]|[0.50]|[0.50]|[0.50]|[0.5]|[0.500]|[0.500]|[0.50]|[ 0.500]|[ 0.500]|[ 0.50]|[0]|[0]|[0]|[0.500]|[0.500]|[0.50]|');
#else
        Observer.Expect('v5', '[0.5]|[0.5]|[0.50]|[0.]|[0.]|[0.5]|[0.5]|[0.5]|[0.50]|[ 0.5]|[ 0.5]|[ 0.50]|[0]|[0]|[0]|[0.5]|[0.5]|[0.50]|');
#endif
        Observer.Verify();
    end;

    [TryFunction]
    local procedure T_AF11_Va_F0(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF11_Va, 0, 0));
        case Kind of
            0:
                Res := Format(Rec.AF11_Va, 0, 0);
            1:
                Res := Format(Rec.AF11_Va, L - 1, 0);
            2:
                Res := Format(Rec.AF11_Va, L, 0);
            3:
                Res := Format(Rec.AF11_Va, L + 1, 0);
            4:
                Res := Format(Rec.AF11_Va, 1, 0);
            5:
                Res := Format(Rec.AF11_Va, -(L + 1), 0);
        end;
    end;

    [TryFunction]
    local procedure T_AF11_Va_F9(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF11_Va, 0, 9));
        case Kind of
            0:
                Res := Format(Rec.AF11_Va, 0, 9);
            1:
                Res := Format(Rec.AF11_Va, L - 1, 9);
            2:
                Res := Format(Rec.AF11_Va, L, 9);
            3:
                Res := Format(Rec.AF11_Va, L + 1, 9);
            4:
                Res := Format(Rec.AF11_Va, 1, 9);
            5:
                Res := Format(Rec.AF11_Va, -(L + 1), 9);
        end;
    end;

    [TryFunction]
    local procedure T_AF11_Va_FS(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF11_Va, 0, '<Precision,2:2><Standard Format,0>'));
        case Kind of
            0:
                Res := Format(Rec.AF11_Va, 0, '<Precision,2:2><Standard Format,0>');
            1:
                Res := Format(Rec.AF11_Va, L - 1, '<Precision,2:2><Standard Format,0>');
            2:
                Res := Format(Rec.AF11_Va, L, '<Precision,2:2><Standard Format,0>');
            3:
                Res := Format(Rec.AF11_Va, L + 1, '<Precision,2:2><Standard Format,0>');
            4:
                Res := Format(Rec.AF11_Va, 1, '<Precision,2:2><Standard Format,0>');
            5:
                Res := Format(Rec.AF11_Va, -(L + 1), '<Precision,2:2><Standard Format,0>');
        end;
    end;

    [Test]
    procedure M_AF11_Va()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Matrix";
        Line: TextBuilder;
        Res: Text;
        K: Integer;
    begin
        Rec.AF11_Va := 0;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF11_Va_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Va_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Va_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v0', Line.ToText());
        Rec.AF11_Va := 12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF11_Va_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Va_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Va_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v1', Line.ToText());
        Rec.AF11_Va := -12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF11_Va_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Va_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Va_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v2', Line.ToText());
        Rec.AF11_Va := 1234567.891;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF11_Va_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Va_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Va_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v3', Line.ToText());
        Rec.AF11_Va := 5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF11_Va_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Va_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Va_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v4', Line.ToText());
        Rec.AF11_Va := 0.5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF11_Va_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Va_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Va_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v5', Line.ToText());
        Observer.Expect('v0', '[0.0]|[0.0]|[0.00]|[0.]|[0.]|[0.0]|[0.0]|[0.0]|[0.00]|[ 0.0]|[ 0.0]|[ 0.00]|[0]|[0]|[0]|[0.0]|[0.0]|[0.00]|');
        Observer.Expect('v1', '[12.3]|[12.3]|[12.35]|[12.]|[12.]|[12.3]|[12.3]|[12.3]|[12.35]|[ 12.3]|[ 12.3]|[ 12.35]|[1]|[1]|[1]|[12.3]|[12.3]|[12.35]|');
        Observer.Expect('v2', '[-12.3]|[-12.3]|[-12.35]|[-12.]|[-12.]|[-12.3]|[-12.3]|[-12.3]|[-12.35]|[ -12.3]|[ -12.3]|[ -12.35]|[-]|[-]|[-]|[-12.3]|[-12.3]|[-12.35]|');
        Observer.Expect('v3', '[1,234,567.9]|[1234567.9]|[1,234,567.89]|[1,234,567.]|[1234567.]|[1,234,567.8]|[1,234,567.9]|[1234567.9]|[1,234,567.89]|[ 1,234,567.9]|[ 1234567.9]|[ 1,234,567.89]|[1]|[1]|[1]|[1,234,567.9]|[1234567.9]|[1,234,567.89]|');
        Observer.Expect('v4', '[5.0]|[5.0]|[5.00]|[5.]|[5.]|[5.0]|[5.0]|[5.0]|[5.00]|[ 5.0]|[ 5.0]|[ 5.00]|[5]|[5]|[5]|[5.0]|[5.0]|[5.00]|');
        Observer.Expect('v5', '[0.5]|[0.5]|[0.50]|[0.]|[0.]|[0.5]|[0.5]|[0.5]|[0.50]|[ 0.5]|[ 0.5]|[ 0.50]|[0]|[0]|[0]|[0.5]|[0.5]|[0.50]|');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure T_AF11_Va_DP_F0(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF11_Va_DP, 0, 0));
        case Kind of
            0:
                Res := Format(Rec.AF11_Va_DP, 0, 0);
            1:
                Res := Format(Rec.AF11_Va_DP, L - 1, 0);
            2:
                Res := Format(Rec.AF11_Va_DP, L, 0);
            3:
                Res := Format(Rec.AF11_Va_DP, L + 1, 0);
            4:
                Res := Format(Rec.AF11_Va_DP, 1, 0);
            5:
                Res := Format(Rec.AF11_Va_DP, -(L + 1), 0);
        end;
    end;

    [TryFunction]
    local procedure T_AF11_Va_DP_F9(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF11_Va_DP, 0, 9));
        case Kind of
            0:
                Res := Format(Rec.AF11_Va_DP, 0, 9);
            1:
                Res := Format(Rec.AF11_Va_DP, L - 1, 9);
            2:
                Res := Format(Rec.AF11_Va_DP, L, 9);
            3:
                Res := Format(Rec.AF11_Va_DP, L + 1, 9);
            4:
                Res := Format(Rec.AF11_Va_DP, 1, 9);
            5:
                Res := Format(Rec.AF11_Va_DP, -(L + 1), 9);
        end;
    end;

    [TryFunction]
    local procedure T_AF11_Va_DP_FS(var Rec: Record "LT DMR Fld Matrix"; Kind: Integer; var Res: Text)
    var
        L: Integer;
    begin
        L := StrLen(Format(Rec.AF11_Va_DP, 0, '<Precision,2:2><Standard Format,0>'));
        case Kind of
            0:
                Res := Format(Rec.AF11_Va_DP, 0, '<Precision,2:2><Standard Format,0>');
            1:
                Res := Format(Rec.AF11_Va_DP, L - 1, '<Precision,2:2><Standard Format,0>');
            2:
                Res := Format(Rec.AF11_Va_DP, L, '<Precision,2:2><Standard Format,0>');
            3:
                Res := Format(Rec.AF11_Va_DP, L + 1, '<Precision,2:2><Standard Format,0>');
            4:
                Res := Format(Rec.AF11_Va_DP, 1, '<Precision,2:2><Standard Format,0>');
            5:
                Res := Format(Rec.AF11_Va_DP, -(L + 1), '<Precision,2:2><Standard Format,0>');
        end;
    end;

    [Test]
    procedure M_AF11_Va_DP()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Matrix";
        Line: TextBuilder;
        Res: Text;
        K: Integer;
    begin
        Rec.AF11_Va_DP := 0;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF11_Va_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Va_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Va_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v0', Line.ToText());
        Rec.AF11_Va_DP := 12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF11_Va_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Va_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Va_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v1', Line.ToText());
        Rec.AF11_Va_DP := -12.3456;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF11_Va_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Va_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Va_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v2', Line.ToText());
        Rec.AF11_Va_DP := 1234567.891;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF11_Va_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Va_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Va_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v3', Line.ToText());
        Rec.AF11_Va_DP := 5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF11_Va_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Va_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Va_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v4', Line.ToText());
        Rec.AF11_Va_DP := 0.5;
        Line.Clear();
        for K := 0 to 5 do begin
            Clear(Res);
            if T_AF11_Va_DP_F0(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Va_DP_F9(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
            Clear(Res);
            if T_AF11_Va_DP_FS(Rec, K, Res) then
                Line.Append('[' + Res + ']|')
            else
                Line.Append('!' + GetLastErrorText() + '|');
        end;
        Observer.Observe('v5', Line.ToText());
        Observer.Expect('v0', '[0.0]|[0.0]|[0.00]|[0.]|[0.]|[0.0]|[0.0]|[0.0]|[0.00]|[ 0.0]|[ 0.0]|[ 0.00]|[0]|[0]|[0]|[0.0]|[0.0]|[0.00]|');
        Observer.Expect('v1', '[12.3]|[12.3]|[12.35]|[12.]|[12.]|[12.3]|[12.3]|[12.3]|[12.35]|[ 12.3]|[ 12.3]|[ 12.35]|[1]|[1]|[1]|[12.3]|[12.3]|[12.35]|');
        Observer.Expect('v2', '[-12.3]|[-12.3]|[-12.35]|[-12.]|[-12.]|[-12.3]|[-12.3]|[-12.3]|[-12.35]|[ -12.3]|[ -12.3]|[ -12.35]|[-]|[-]|[-]|[-12.3]|[-12.3]|[-12.35]|');
        Observer.Expect('v3', '[1,234,567.9]|[1234567.9]|[1,234,567.89]|[1,234,567.]|[1234567.]|[1,234,567.8]|[1,234,567.9]|[1234567.9]|[1,234,567.89]|[ 1,234,567.9]|[ 1234567.9]|[ 1,234,567.89]|[1]|[1]|[1]|[1,234,567.9]|[1234567.9]|[1,234,567.89]|');
        Observer.Expect('v4', '[5.0]|[5.0]|[5.00]|[5.]|[5.]|[5.0]|[5.0]|[5.0]|[5.00]|[ 5.0]|[ 5.0]|[ 5.00]|[5]|[5]|[5]|[5.0]|[5.0]|[5.00]|');
        Observer.Expect('v5', '[0.5]|[0.5]|[0.50]|[0.]|[0.]|[0.5]|[0.5]|[0.5]|[0.50]|[ 0.5]|[ 0.5]|[ 0.50]|[0]|[0]|[0]|[0.5]|[0.5]|[0.50]|');
        Observer.Verify();
    end;
}
